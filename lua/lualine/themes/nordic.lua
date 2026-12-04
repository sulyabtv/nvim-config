-- Shadows nordic.nvim's lualine theme to apply custom theming
local C = require 'nordic.colors'
local plugin_file
for _, f in ipairs(vim.api.nvim_get_runtime_file('lua/lualine/themes/nordic.lua', true)) do
  if not vim.startswith(f, vim.fn.stdpath 'config') then plugin_file = f end
end
local theme = dofile(assert(plugin_file, 'nordic.nvim lualine theme not found'))
for _, mode in pairs(theme) do
  mode.c.bg = C.black1
end
return theme
