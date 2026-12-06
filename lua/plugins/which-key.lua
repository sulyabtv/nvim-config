return {
  'folke/which-key.nvim',
  config = function()
    require('which-key').setup {
      -- Delay between pressing a key and opening which-key (milliseconds)
      delay = 0,
      icons = { mappings = vim.g.have_nerd_font },
      win = {
        no_overlap = false,
      },
      -- Group names for the leader prefixes
      spec = {
        { '<leader>s', group = 'Search', mode = { 'n', 'x' } },
        { '<leader>so', group = 'Org' },
        { '<leader>S', group = 'Session' },
        { '<leader>d', group = 'Debug' },
        { '<leader>g', group = 'Git', mode = { 'n', 'x' } },
        { '<leader>gl', group = 'Git log', mode = { 'n', 'x' } },
        { '<leader>h', group = 'History' },
        { '<leader>l', group = 'LSP', mode = { 'n', 'x' } },
        { '<leader>o', group = 'Org' },
        { '<leader>p', group = 'Plugins' },
        { '<leader>t', group = 'Toggle' },
        { '<leader>T', group = 'Tab' },
        { '<leader>x', group = 'Close' },
        { '<leader>y', group = 'Yank' },
        { '<leader>z', group = 'Zotero' },
      },
    }
  end,
}
