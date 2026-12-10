return {
  'hedyhli/markdown-toc.nvim',
  ft = 'markdown',
  config = function()
    require('mtoc').setup {
      toc_list = {
        markers = '-', -- use hyphens for list
      },
      auto_update = true, -- refresh TOCs on save
    }
  end,
}
