-- `vim.pack` installs, updates and locks plugins.
-- zpack adds lazy.nvim-style specs, build hooks and management commands.
--
--  :ZPack update   update plugins (confirm buffer, like vim.pack)
--  :ZPack clean    delete plugins no longer in any spec
--  :ZPack build    re-run a plugin's build hook
--  :checkhealth zpack

vim.pack.add { 'https://github.com/zuqini/zpack.nvim' }

require('zpack').setup {
  { import = 'themes' }, -- Load themes before plugins that define highlights
  { import = 'plugins' },
}
