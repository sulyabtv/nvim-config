local buf = vim.api.nvim_get_current_buf()

-- Show help lines at the top
local help = {
  'Usage:',
  ':w applies the updates listed under "# Update"',
  ':q discards all updates',
  ']] / [[ next / previous plugin',
  'x skip the plugin under the cursor',
  'D delete the plugin under the cursor',
  'K show the commit',
  '',
}
vim.bo[buf].modifiable = true
vim.api.nvim_buf_set_lines(buf, 0, 0, false, help)
vim.bo[buf].modifiable, vim.bo[buf].modified = false, false
local ns = vim.api.nvim_create_namespace 'nvim-pack-help'
for i = 1, #help - 1 do
  vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, { line_hl_group = 'Comment' })
end

local function action(prefix)
  return function()
    vim.lsp.buf.code_action { filter = function(a) return vim.startswith(a.title, prefix) end, apply = true }
  end
end
vim.keymap.set('n', 'x', action 'Skip updating', { buffer = buf, desc = 'Skip updating this plugin' })
vim.keymap.set('n', 'D', action 'Delete', { buffer = buf, desc = 'Delete this plugin' })
