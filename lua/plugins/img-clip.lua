-- Paste images from the clipboard as links
-- macOS needs `pngpaste` to read images from the clipboard
return {
  'HakonHarnes/img-clip.nvim',
  ft = 'org',
  cmd = 'PasteImage',
  keys = {
    { '<leader>op', '<Cmd>PasteImage<CR>', desc = 'Paste image from clipboard' },
  },
  config = function()
    require('img-clip').setup {
      filetypes = {
        org = {
          -- Save next to the note, in ./assets, and link relative to the note
          relative_to_current_file = true,
          template = '[[file:$FILE_PATH]]',
          insert_mode_after_paste = false,
        },
      },
    }
  end,
}
