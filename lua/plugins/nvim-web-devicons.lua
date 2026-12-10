-- Pretty icons, only if we have a Nerd Font (otherwise they won't display properly)
return { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font == true }
