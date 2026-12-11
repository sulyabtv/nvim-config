-- LaTeX quotes using mini pairs
MiniPairs.map_buf(0, 'i', '`', { action = 'open', pair = "`'" })
MiniPairs.map_buf(0, 'i', "'", { action = 'close', pair = "`'" })

-- Latex reflow using latexindent
vim.api.nvim_buf_create_user_command(0, 'TexReflow', function(a)
  if a.range == 0 then return end

  local lines = vim.api.nvim_buf_get_lines(0, a.line1 - 1, a.line2, false)
  local input = table.concat(lines, '\n')

  local args = {
    '-m',
    '-y',
    table.concat({
      'defaultIndent:"  "',
      'modifyLineBreaks:oneSentencePerLine:manipulateSentences:1',
      'modifyLineBreaks:oneSentencePerLine:removeSentenceLineBreaks:0',
      'modifyLineBreaks:oneSentencePerLine:textWrapSentences:1',
      'modifyLineBreaks:oneSentencePerLine:sentenceIndent:"  "',
      'modifyLineBreaks:textWrapOptions:columns:80',
      'noAdditionalIndent:abstract:1',
      'noAdditionalIndentGlobal:ifElseFi:1',
    }, ','),
  }

  local result = vim
    .system({ 'latexindent', unpack(args) }, {
      stdin = input,
      text = true,
    })
    :wait()

  if result.code ~= 0 then
    vim.notify('latexindent failed: ' .. (result.stderr or ''), vim.log.levels.ERROR)
    return
  end

  local output_lines = vim.split(result.stdout, '\n')
  if output_lines[#output_lines] == '' then table.remove(output_lines) end

  vim.api.nvim_buf_set_lines(0, a.line1 - 1, a.line2, false, output_lines)
end, { range = true })

vim.keymap.set('n', '<leader>lf', function()
  local orig = vim.api.nvim_win_get_cursor(0)
  vim.cmd 'normal! vip'
  vim.cmd 'normal! \27'
  local s = vim.fn.line "'<"
  local e = vim.fn.line "'>"
  vim.cmd(('silent %d,%dTexReflow'):format(s, e))
  pcall(vim.api.nvim_win_set_cursor, 0, orig)
end, { buf = 0, desc = 'Reflow paragraph using latexindent' })

vim.keymap.set('x', '<leader>lf', function()
  vim.cmd 'normal! \27'
  local s = vim.fn.line "'<"
  local e = vim.fn.line "'>"
  vim.cmd(('silent %d,%dTexReflow'):format(s, e))
end, { buf = 0, desc = 'Reflow selection using latexindent' })

-- Which-key labels for vimtex's mappings
local ok, wk = pcall(require, 'which-key')
if ok then
  local motion = { 'n', 'x', 'o' }
  local labels = {
    { ']]', desc = 'Next section start', mode = motion },
    { '][', desc = 'Next section end', mode = motion },
    { '[[', desc = 'Prev section start', mode = motion },
    { '[]', desc = 'Prev section end', mode = motion },
    { ']m', desc = 'Next environment start', mode = motion },
    { ']M', desc = 'Next environment end', mode = motion },
    { '[m', desc = 'Prev environment start', mode = motion },
    { '[M', desc = 'Prev environment end', mode = motion },
    { ']n', desc = 'Next math start', mode = motion },
    { ']N', desc = 'Next math end', mode = motion },
    { '[n', desc = 'Prev math start', mode = motion },
    { '[N', desc = 'Prev math end', mode = motion },
    { ']r', desc = 'Next frame start', mode = motion },
    { ']R', desc = 'Next frame end', mode = motion },
    { '[r', desc = 'Prev frame start', mode = motion },
    { '[R', desc = 'Prev frame end', mode = motion },
    { ']/', desc = 'Next comment start', mode = motion },
    { ']*', desc = 'Next comment end', mode = motion },
    { '[/', desc = 'Prev comment start', mode = motion },
    { '[*', desc = 'Prev comment end', mode = motion },
    { '%', desc = 'Jump to matching pair', mode = motion },
    { 'ie', desc = 'inner environment', mode = { 'x', 'o' } },
    { 'ae', desc = 'environment', mode = { 'x', 'o' } },
    { 'i$', desc = 'inner math', mode = { 'x', 'o' } },
    { 'a$', desc = 'math', mode = { 'x', 'o' } },
    { 'id', desc = 'inner delimiters', mode = { 'x', 'o' } },
    { 'ad', desc = 'delimiters', mode = { 'x', 'o' } },
    { 'im', desc = 'inner item', mode = { 'x', 'o' } },
    { 'am', desc = 'item', mode = { 'x', 'o' } },
    { 'iP', desc = 'inner section', mode = { 'x', 'o' } },
    { 'aP', desc = 'section', mode = { 'x', 'o' } },
    { 'ds', group = 'Delete surrounding' },
    { 'dse', desc = 'Delete surrounding environment' },
    { 'dsc', desc = 'Delete surrounding command' },
    { 'dsd', desc = 'Delete surrounding delimiters' },
    { 'ds$', desc = 'Delete surrounding math' },
    { 'cs', group = 'Change surrounding' },
    { 'cse', desc = 'Change surrounding environment' },
    { 'csc', desc = 'Change surrounding command' },
    { 'csd', desc = 'Change surrounding delimiters' },
    { 'cs$', desc = 'Change surrounding math' },
    { 'ts', group = 'Toggle surrounding' },
    { 'tse', desc = 'Toggle environment' },
    { 'tss', desc = 'Toggle starred environment' },
    { 'ts$', desc = 'Toggle math environment' },
    { 'tsc', desc = 'Toggle starred command' },
    { 'tsf', desc = 'Toggle fraction style', mode = { 'n', 'x' } },
    { 'tsb', desc = 'Toggle line break' },
    { 'tsd', desc = 'Toggle delimiter modifier', mode = { 'n', 'x' } },
    { 'tsD', desc = 'Toggle delimiter modifier (reverse)', mode = { 'n', 'x' } },
    { 'K', desc = 'Package documentation' },
    { '<F6>', desc = 'Surround line with environment' },
    { '<F6>', desc = 'Surround selection with environment', mode = 'x' },
    { '<F7>', desc = 'Create command', mode = { 'n', 'x' } },
    { '<F8>', desc = 'Add delimiter modifiers' },
    { '<localleader>ll', desc = 'Compile' },
    { '<localleader>lL', desc = 'Compile selection', mode = { 'n', 'x' } },
    { '<localleader>lk', desc = 'Stop compiler' },
    { '<localleader>lK', desc = 'Stop all compilers' },
    { '<localleader>lv', desc = 'View PDF' },
    { '<localleader>le', desc = 'Toggle errors' },
    { '<localleader>lq', desc = 'Show log' },
    { '<localleader>lc', desc = 'Clean auxiliary files' },
    { '<localleader>lC', desc = 'Clean all output files' },
    { '<localleader>lT', desc = 'Toggle table of contents' },
    { '<localleader>lp', desc = 'Toggle preview' },
    { '<localleader>la', desc = 'Context menu' },
    { '<localleader>lx', desc = 'Reload vimtex' },
    { '<localleader>lX', desc = 'Reload vimtex state' },
    { '<localleader>lI', desc = 'Full info' },
  }
  for _, l in ipairs(labels) do
    l.buffer = 0
  end
  wk.add(labels)
end
