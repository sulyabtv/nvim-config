-- In TOC, use Tab instead of Space to open heading without closing TOC,
-- and # instead of s to toggle numbering
local buf = vim.api.nvim_get_current_buf()
vim.keymap.set('n', '<Tab>', '<Cmd>call b:toc.activate_current(0)<CR>', { buffer = buf, nowait = true, silent = true, desc = 'Open entry, keep ToC' })
vim.keymap.set('n', '#', '<Cmd>call b:toc.toggle_numbers()<CR>', { buffer = buf, nowait = true, silent = true, desc = 'Toggle numbering' })

-- VimTeX sets its own maps after the FileType event fires, so drop <Space> and s afterwards
vim.schedule(function()
  if not vim.api.nvim_buf_is_valid(buf) then return end
  pcall(vim.keymap.del, 'n', '<Space>', { buffer = buf })
  pcall(vim.keymap.del, 'n', 's', { buffer = buf })
  -- which-key cached this buffer's maps while <Space> was still a nowait map and
  -- so skipped its leader trigger; drop the cache so it re-scans and attaches it
  pcall(function() require('which-key.buf').clear { buf = buf } end)
end)

-- Forcibly change help text to match
vim.cmd [[
  function! VimtexTocPrintHelp() abort dict
    call self.print_help_vimtex()
    for l:lnum in range(max([1, line('$') - self.help_nlines]), line('$'))
      if getline(l:lnum) ==# '<Space>  Jump'
        call setline(l:lnum, '  <Tab>  Jump')
      elseif getline(l:lnum) ==# '      s  Hide numbering'
        call setline(l:lnum, '      #  Hide numbering')
      endif
    endfor
  endfunction

  " VimTeX clears syntax on every re-render; highlight # like the other help keys
  function! VimtexTocSetSyntax() abort dict
    call self.set_syntax_vimtex()
    if self.show_help
      syntax match VimtexTocHelpKey /^\s*#\ze\s/ contained
    endif
  endfunction

  if !has_key(b:toc, 'print_help_vimtex')
    let b:toc.print_help_vimtex = b:toc.print_help
    let b:toc.print_help = function('VimtexTocPrintHelp')
    let b:toc.set_syntax_vimtex = b:toc.set_syntax
    let b:toc.set_syntax = function('VimtexTocSetSyntax')
  endif
]]
