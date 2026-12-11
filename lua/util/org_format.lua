local function paragraph_at(buf, lnum)
  local col = math.max(#vim.fn.getline(lnum) - 1, 0) -- end of line: inside a list item's text
  local node = vim.treesitter.get_node { bufnr = buf, pos = { lnum - 1, col } }
  while node and node:type() ~= 'paragraph' do
    node = node:parent()
  end
  return node
end

return function()
  if vim.fn.mode():match '^[iR]' then return 1 end -- insert mode auto-wrap: Vim's formatting

  local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
  local first, last = vim.v.lnum, vim.v.lnum + vim.v.count - 1
  vim.treesitter.get_parser(buf):parse()

  local ops, l = {}, first -- { first, last, orgmode? }
  while l <= last do
    local para = paragraph_at(buf, l)
    if para then
      local sr, _, er, ec = para:range()
      local e = math.min(ec == 0 and er or er + 1, last)
      table.insert(ops, { math.max(sr + 1, first), e })
      l = e
    elseif vim.fn.getline(l):match '^%*+%s' or vim.fn.getline(l):match '^%s*|' then
      table.insert(ops, { l, l, true })
    end
    l = l + 1
  end

  local indent = require 'orgmode.ui.virtual_indent'
  local saved = { vim.bo[buf].formatexpr, vim.bo[buf].formatoptions, vim.bo[buf].formatlistpat, vim.wo[win].foldenable }
  vim.api.nvim_buf_clear_namespace(buf, indent._ns_id, 0, -1)
  vim.wo[win].foldenable = false -- so the motions below don't jump over closed folds
  vim.bo[buf].formatoptions = saved[2] .. 'n' -- continuation lines align after "- " / "1. "
  vim.bo[buf].formatlistpat = [[^\s*\(\d\+[.)]\|[-+]\|\*\)\s\+]]
  local ok, err = pcall(function()
    for i = #ops, 1, -1 do -- bottom up, so line numbers above stay valid
      local op = ops[i]
      vim.bo[buf].formatexpr = op[3] and 'v:lua.require("orgmode.org.format")()' or ''
      vim.cmd(op[3] and ('keepjumps %dnormal! gqq'):format(op[1]) or ('keepjumps normal! %dGgq%dG'):format(op[1], op[2]))
    end
  end)
  vim.bo[buf].formatexpr, vim.bo[buf].formatoptions, vim.bo[buf].formatlistpat = saved[1], saved[2], saved[3]
  vim.wo[win].foldenable = saved[4]
  if vim.b[buf].org_indent_mode then
    vim.treesitter.get_parser(buf):parse() -- set_indent reads headlines from the tree
    indent:new(buf):set_indent(0, vim.api.nvim_buf_line_count(buf) - 1)
  end
  if not ok then error(err) end
  return 0
end
