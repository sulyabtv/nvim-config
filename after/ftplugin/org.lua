vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2
vim.opt_local.softtabstop = 2

-- Custom formatexpr for org buffers to fix `gq` behavior
vim.opt_local.formatexpr = "v:lua.require'util.org_format'()"

-- Map "meta return" in insert mode
vim.keymap.set(
  'i',
  '<S-CR>',
  '<cmd>lua require("orgmode").action("org_mappings.meta_return")<CR>',
  { silent = true, buf = 0, desc = 'Meta return (insert mode)' }
)

-- Convenience mapping to convert md links to org
vim.keymap.set('n', '<leader>olc', function()
  local line = vim.api.nvim_get_current_line()
  local new_line = line:gsub('%[([^%]]+)%]%(([^)]+)%)', '[[%2][%1]]')
  vim.api.nvim_set_current_line(new_line)
end, { buf = 0, desc = 'Convert markdown links on current line' })
