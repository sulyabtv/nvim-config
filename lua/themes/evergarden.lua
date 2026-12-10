return {
  'https://codeberg.org/evergarden/nvim.git',
  name = 'evergarden',
  lazy = true, -- loads on `:colorscheme` of one of its schemes
  config = function()
    require('evergarden').setup {
      theme = {
        variant = 'winter', -- 'winter'|'fall'|'spring'|'summer'
        accent = 'green',
      },
      style = {
        disable_styles = { 'italic' },
      },
    }

    -- vim.cmd.colorscheme 'evergarden-winter'
  end,
}
