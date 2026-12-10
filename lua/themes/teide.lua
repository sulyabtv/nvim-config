return {
  'serhez/teide.nvim',
  name = 'teide',
  lazy = true, -- loads on `:colorscheme` of one of its schemes
  config = function()
    require('teide').setup {}

    -- vim.cmd.colorscheme 'teide-darker'
  end,
}
