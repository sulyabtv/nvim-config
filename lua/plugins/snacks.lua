vim.pack.add {
  'https://github.com/folke/snacks.nvim',
}

require('snacks').setup {
  animate = { enabled = true },
  bigfile = { enabled = true },
  bufdelete = { enabled = true },
  indent = { enabled = true },
  input = { enabled = true },
  lazygit = {
    enabled = true,
    configure = true,
    config = {
      os = {
        -- do not open a new tabpage for editing
        edit = '[ -z "$NVIM" ] && (nvim -- {{filename}}) || (nvim --server "$NVIM" --remote-send "q" && nvim --server "$NVIM" --remote {{filename}})',
        editAtLine = '[ -z "$NVIM" ] && (nvim +{{line}} -- {{filename}}) || (nvim --server "$NVIM" --remote-send "q" && nvim --server "$NVIM" --remote {{filename}} && nvim --server "$NVIM" --remote-send ":{{line}}<CR>")',
      },
    },
    theme = {
      activeBorderColor = { fg = 'Special' },
      inactiveBorderColor = { fg = 'NonText' },
      optionsTextColor = { fg = 'Field' },
    },
    win = { position = 'float', width = 0.9, height = 0.9 },
  },
  notifier = { enabled = true },
  picker = { enabled = false },
  quickfile = { enabled = true },
  rename = { enabled = true },
  scope = { enabled = true },
  terminal = { enabled = true, win = { position = 'float' } },
  toggle = { enabled = true },
  words = { enabled = true },
}

-- Helper: current file's dir, falling back to cwd
local function file_dir()
  local f = vim.api.nvim_buf_get_name(0)
  if f == '' then return vim.fn.getcwd() end
  return vim.fs.dirname(f)
end

vim.keymap.set('n', '<leader>gg', function() Snacks.lazygit.open { cwd = file_dir() } end, { desc = 'Lazygit' })
vim.keymap.set('n', '<leader>glr', function() Snacks.lazygit.log { cwd = file_dir() } end, { desc = 'Lazygit Reflog' })
vim.keymap.set('n', ']r', function() Snacks.words.jump(vim.v.count1) end, { desc = 'Next reference' })
vim.keymap.set('n', '[r', function() Snacks.words.jump(-vim.v.count1) end, { desc = 'Prev reference' })
vim.keymap.set('n', '<leader>hn', function() Snacks.notifier.show_history() end, { desc = 'Notification history' })
vim.keymap.set('n', '<leader>xx', function() Snacks.bufdelete() end, { desc = 'Close current buffer' })
vim.keymap.set('n', '<leader>tt', function() Snacks.terminal.toggle() end, { desc = 'Toggle terminal' })
