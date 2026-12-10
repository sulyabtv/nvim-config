return {
  'catppuccin/nvim',
  name = 'catppuccin',
  lazy = true, -- loads on `:colorscheme` of one of its schemes
  config = function()
    require('catppuccin').setup {
      integrations = {
        snacks = { enabled = true },
      },
    }

    -- vim.cmd.colorscheme 'catppuccin-mocha'
  end,
}
