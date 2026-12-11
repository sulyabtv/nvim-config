-- Descriptions for built-in commands that which-key's presets leave out
local function builtins()
  local spec = {
    -- g
    { 'ga', desc = 'Show character code' },
    { 'gd', desc = 'Go to local declaration' },
    { 'gD', desc = 'Go to global declaration' },
    { 'gF', desc = 'Go to file:line under cursor' },
    { 'gJ', desc = 'Join lines without spaces' },
    { 'gq', desc = 'Format (operator)', mode = { 'n', 'x' } },
    { 'g&', desc = 'Repeat last :s on all lines' },
    { 'gI', desc = 'Insert at column 1' },
    { 'gR', desc = 'Virtual replace mode' },
    { 'gj', desc = 'Down (display line)', mode = { 'n', 'x', 'o' } },
    { 'gk', desc = 'Up (display line)', mode = { 'n', 'x', 'o' } },
    { 'g0', desc = 'Start of display line', mode = { 'n', 'x', 'o' } },
    { 'g^', desc = 'First non-blank of display line', mode = { 'n', 'x', 'o' } },
    { 'g$', desc = 'End of display line', mode = { 'n', 'x', 'o' } },
    { 'gm', desc = 'Middle of display line', mode = { 'n', 'x', 'o' } },
    { 'gM', desc = 'Middle of text line', mode = { 'n', 'x', 'o' } },
    { 'g_', desc = 'Last non-blank char', mode = { 'n', 'x', 'o' } },
    { 'gE', desc = 'Prev end of WORD', mode = { 'n', 'x', 'o' } },
    { 'g*', desc = 'Search word under cursor (partial)' },
    { 'g#', desc = 'Search word under cursor backward (partial)' },
    { 'g+', desc = 'Newer text state' },
    { 'g-', desc = 'Older text state' },
    { 'g<Tab>', desc = 'Go to last accessed tab page' },
    { 'g<C-g>', desc = 'Word count and cursor position' },
    { 'g<C-a>', desc = 'Increment progressively', mode = 'x' },
    { 'g<C-x>', desc = 'Decrement progressively', mode = 'x' },
    { 'gz', group = 'Surround', mode = { 'n', 'x' } },

    -- LSP
    { 'K', desc = 'Hover documentation' },
    { 'gO', desc = 'Document symbols' },

    -- Macro
    { '@', desc = 'Run macro on each line', mode = 'x' },
    { '@', desc = 'Run macro from register' },
    { '@@', desc = 'Repeat last macro' },
    { '@:', desc = 'Repeat last command line' },

    -- Search
    { '*', desc = 'Search word under cursor', mode = { 'n', 'x', 'o' } },
    { '#', desc = 'Search word under cursor backward', mode = { 'n', 'x', 'o' } },
    { 'n', desc = 'Next match', mode = { 'n', 'x', 'o' } },
    { 'N', desc = 'Prev match', mode = { 'n', 'x', 'o' } },
    { '&', desc = 'Repeat last :s' },
    { '<C-l>', desc = 'Clear search highlight and cursors' },

    -- z
    { 'zj', desc = 'Start of next fold', mode = { 'n', 'x', 'o' } },
    { 'zk', desc = 'End of previous fold', mode = { 'n', 'x', 'o' } },
    { 'zn', desc = 'Fold none (disable folding)' },
    { 'zN', desc = 'Fold normal (enable folding)' },
    { 'zF', desc = 'Create fold for [count] lines' },
    { 'zX', desc = 'Update folds, re-apply foldlevel' },
    { 'z.', desc = 'Center this line (first non-blank)' },
    { 'z-', desc = 'Bottom this line (first non-blank)' },
    { 'zh', desc = 'Scroll left' },
    { 'zl', desc = 'Scroll right' },
    { 'zu', group = 'Undo spell' },
    { 'zuw', desc = 'Undo zw' },
    { 'zug', desc = 'Undo zg' },

    -- [ and ]
    { ']q', desc = 'Next quickfix item' },
    { '[q', desc = 'Prev quickfix item' },
    { ']Q', desc = 'Last quickfix item' },
    { '[Q', desc = 'First quickfix item' },
    { ']<C-q>', desc = 'Next file in quickfix' },
    { '[<C-q>', desc = 'Prev file in quickfix' },
    { ']l', desc = 'Next location item' },
    { '[l', desc = 'Prev location item' },
    { ']L', desc = 'Last location item' },
    { '[L', desc = 'First location item' },
    { ']<C-l>', desc = 'Next file in location list' },
    { '[<C-l>', desc = 'Prev file in location list' },
    { ']a', desc = 'Next file in arglist' },
    { '[a', desc = 'Prev file in arglist' },
    { ']A', desc = 'Last file in arglist' },
    { '[A', desc = 'First file in arglist' },
    { ']B', desc = 'Last buffer' },
    { '[B', desc = 'First buffer' },
    { ']T', desc = 'Last tag match' },
    { '[T', desc = 'First tag match' },
    { ']<C-t>', desc = 'Next tag match in preview' },
    { '[<C-t>', desc = 'Prev tag match in preview' },
    { '[[', desc = 'Prev section start', mode = { 'n', 'x', 'o' } },
    { ']]', desc = 'Next section start', mode = { 'n', 'x', 'o' } },
    { '[]', desc = 'Prev section end', mode = { 'n', 'x', 'o' } },
    { '][', desc = 'Next section end', mode = { 'n', 'x', 'o' } },
    { '[z', desc = 'Start of open fold', mode = { 'n', 'x', 'o' } },
    { ']z', desc = 'End of open fold', mode = { 'n', 'x', 'o' } },
    { '[c', desc = 'Prev diff change', mode = { 'n', 'x', 'o' } },
    { ']c', desc = 'Next diff change', mode = { 'n', 'x', 'o' } },
    { "['", desc = 'Prev mark line', mode = { 'n', 'x', 'o' } },
    { "]'", desc = 'Next mark line', mode = { 'n', 'x', 'o' } },
    { '[`', desc = 'Prev mark', mode = { 'n', 'x', 'o' } },
    { ']`', desc = 'Next mark', mode = { 'n', 'x', 'o' } },
    { '[p', desc = 'Paste before, adjust indent' },
    { ']p', desc = 'Paste after, adjust indent' },
    { '[i', desc = 'Show first line with word under cursor' },
    { ']i', desc = 'Show next line with word under cursor' },
    { '[I', desc = 'List all lines with word under cursor' },

    -- Multicursor
    { 'Q', desc = 'Toggle cursor' },
    { 'Q', desc = 'Cursor on each line', mode = 'x' },
    { 'zq', desc = 'Cursor at each {motion}', mode = { 'n', 'x' } },
    { 'q=', desc = 'Toggle cursor follow mode' },
    { 'gQ', desc = 'Restore last cursors' },

    -- Misc
    { 'Y', desc = 'Yank to end of line' },
  }

  -- mini.ai
  for _, p in ipairs { { 'a', 'a' }, { 'i', 'inner' } } do
    for key, what in pairs {
      f = 'function',
      a = 'argument',
      q = 'quote',
      b = 'bracket',
      ['?'] = 'custom edges (prompt)',
    } do
      spec[#spec + 1] = {
        p[1] .. key,
        desc = p[2] .. ' ' .. what,
        mode = { 'o', 'x' },
      }
    end
    for open, close in pairs { ['('] = ')', ['['] = ']', ['{'] = '}', ['<'] = '>' } do
      local pair = open .. ' ' .. close
      spec[#spec + 1] = {
        p[1] .. open,
        desc = p[2] .. ' ' .. pair .. (p[1] == 'i' and ', trim spaces' or ''),
        mode = { 'o', 'x' },
      }
      spec[#spec + 1] = {
        p[1] .. close,
        desc = p[2] .. ' ' .. pair,
        mode = { 'o', 'x' },
      }
    end
  end

  -- <C-w>
  for key, desc in pairs {
    c = 'Close window',
    n = 'New empty window',
    p = 'Go to previous window',
    r = 'Rotate windows down',
    R = 'Rotate windows up',
    t = 'Go to top window',
    b = 'Go to bottom window',
    f = 'Split and edit file under cursor',
  } do
    spec[#spec + 1] = { '<C-w>' .. key, desc = desc }
  end
  vim.list_extend(spec, {
    { '<C-w>g', group = 'Tabs' },
    { '<C-w>gf', desc = 'Open file under cursor in new tab' },
    { '<C-w>gt', desc = 'Go to next tab page' },
    { '<C-w>gT', desc = 'Go to previous tab page' },
    { '<C-w>g<Tab>', desc = 'Go to last accessed tab page' },
  })
  return spec
end

return {
  'folke/which-key.nvim',
  config = function()
    require('which-key').setup {
      -- Delay between pressing a key and opening which-key (milliseconds)
      delay = 0,
      icons = { mappings = vim.g.have_nerd_font },
      win = {
        no_overlap = false,
      },
      -- Group names for the leader prefixes
      spec = {
        { '<leader>s', group = 'Search', mode = { 'n', 'x' } },
        { '<leader>so', group = 'Org' },
        { '<leader>S', group = 'Session' },
        { '<leader>d', group = 'Debug' },
        { '<leader>g', group = 'Git', mode = { 'n', 'x' } },
        { '<leader>gl', group = 'Git log', mode = { 'n', 'x' } },
        { '<leader>h', group = 'History' },
        { '<leader>l', group = 'LSP', mode = { 'n', 'x' } },
        { '<leader>o', group = 'Org' },
        { '<leader>p', group = 'Plugins' },
        { '<leader>t', group = 'Toggle' },
        { '<leader>T', group = 'Tab' },
        { '<leader>x', group = 'Close' },
        { '<leader>y', group = 'Yank' },
        { '<leader>z', group = 'Zotero' },
      },
    }
    require('which-key').add(builtins())
  end,
}
