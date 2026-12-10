-- [[ Colorscheme ]]
-- You can easily change to a different colorscheme.
-- Change the name of the colorscheme plugin below, and then
-- change the command under that to load whatever the name of that colorscheme is.
--
-- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.

return {
  'folke/tokyonight.nvim',
  lazy = true, -- loads on `:colorscheme` of one of its schemes
  config = function()
    ---@diagnostic disable-next-line: missing-fields
    require('tokyonight').setup {
      styles = {
        comments = { italic = false },
        keywords = { italic = false },
      },
    }

    -- vim.cmd.colorscheme 'tokyonight-night'
  end,
}
