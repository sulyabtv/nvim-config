-- [[ Basic Keymaps ]]

-- Fix C-i to work with iTerm2
vim.keymap.set('n', '<C-i>', '<C-i>', { desc = 'Jumplist forward' })

-- Ctrl+S saves in normal, insert and visual modes
vim.keymap.set({ 'n', 'i', 'v' }, '<C-s>', '<cmd>w<cr><Esc>', { desc = 'Save and exit to normal mode' })

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Keep selection after indenting in visual mode
vim.keymap.set('v', '<', '<gv', { desc = 'Indent left' })
vim.keymap.set('v', '>', '>gv', { desc = 'Indent right' })

-- M-/ to toggle comment
vim.keymap.set({ 'n', 'v' }, '<M-/>', function() vim.cmd 'normal gcc' end, { desc = 'Toggle comment' })
vim.keymap.set({ 'i' }, '<M-/>', function() require('mini.comment').toggle_lines(vim.fn.line '.', vim.fn.line '.') end, { desc = 'Toggle comment' })

-- Ctrl-Esc to exit terminal mode
vim.keymap.set('t', '<C-Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Terminal
-- <leader>b shows the newest one or starts one
-- <leader>B always starts one
vim.keymap.set('n', '<leader>b', function()
  local shells = vim.tbl_filter(function(b) return vim.bo[b].buftype == 'terminal' and vim.bo[b].filetype == '' end, vim.api.nvim_list_bufs())
  if #shells > 0 then
    vim.api.nvim_win_set_buf(0, shells[#shells])
  else
    vim.cmd.terminal()
  end
  vim.cmd.startinsert()
end, { desc = 'Open terminal here' })
vim.keymap.set('n', '<leader>B', function()
  vim.cmd.terminal()
  vim.cmd.startinsert()
end, { desc = 'Open a new terminal here' })

-- Highlight when yanking (copying) text
local hl_op = vim.hl.hl_op or vim.hl.on_yank -- hl_op is the (new) 0.13 name
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() hl_op() end,
})

-- Toggle tmux status bar
vim.keymap.set('n', '<leader>tx', function()
  if vim.env.TMUX then
    vim.fn.system [[tmux set status #{?status,off,on}]]
  else
    vim.notify('Not in a tmux session', vim.log.levels.WARN)
  end
end, { desc = 'Toggle tmux status bar' })

-- Toggle neovim statusline
vim.keymap.set('n', '<leader>tS', function() vim.o.laststatus = vim.o.laststatus == 0 and 3 or 0 end, { desc = 'Toggle statusline' })

-- Toggle spellcheck
vim.keymap.set('n', '<leader>ts', function() vim.wo.spell = not vim.wo.spell end, { desc = 'Toggle spellcheck' })

-- Copy whole file to clipboard
vim.keymap.set('n', '<C-c>', '<cmd>%y+<cr>', { desc = 'Copy whole file to clipboard' })

-- Only yanks go to the system clipboard.
-- Delete/change/cut operations go to the `c` register instead.
for _, k in ipairs { 'c', 'C', 'd', 'D', 'x', 'X' } do
  vim.keymap.set({ 'n', 'x' }, k, '"c' .. k, { desc = k .. ' into the cut register' })
end
-- gp / gP paste from the cut register
vim.keymap.set('n', 'gp', '"cp', { desc = 'Paste last cut after cursor' })
vim.keymap.set('n', 'gP', '"cP', { desc = 'Paste last cut before cursor' })
-- Pasting over a selection:
-- lowercase `p` / `gp` perform a cut (the replaced text becomes the new cut),
-- uppercase `P` / `gP` discard the replaced text so the cut register is kept.
---@param from_cut boolean paste the cut register instead of the clipboard
local function paste_over_selection(from_cut)
  local mode = vim.fn.mode()
  local replaced = vim.fn.getregion(vim.fn.getpos 'v', vim.fn.getpos '.', { type = mode })
  local regtype = mode == 'V' and 'V' or mode == '\22' and 'b' or 'v'
  vim.cmd('normal! ' .. vim.v.count1 .. '"' .. (from_cut and 'c' or '+') .. 'P')
  vim.fn.setreg('c', replaced, regtype)
end
vim.keymap.set('x', 'p', function() paste_over_selection(false) end, { desc = 'Paste over selection' })
vim.keymap.set('x', 'gp', function() paste_over_selection(true) end, { desc = 'Paste last cut over selection' })
vim.keymap.set('x', 'gP', '"cP', { desc = 'Paste last cut over selection (keep the cut)' })

-- Vim pack shortcuts
vim.keymap.set('n', '<leader>pu', function() vim.pack.update(nil, { force = true }) end, { desc = 'Pack: update plugins' })
vim.keymap.set('n', '<leader>pi', function() vim.pack.update(nil, { offline = true }) end, { desc = 'Pack: list installed plugins' })
vim.keymap.set('n', '<leader>pd', function()
  local names = {}
  for _, p in ipairs(vim.pack.get()) do
    if not p.active then names[#names + 1] = p.spec.name end
  end
  table.sort(names)

  if #names == 0 then
    vim.notify('No inactive plugins to delete.', vim.log.levels.INFO)
    return
  end

  vim.ui.select(names, { prompt = 'Delete plugin:' }, function(choice)
    if not choice then return end
    if vim.fn.confirm('Delete ' .. choice .. '?', '&Yes\n&No', 2) == 1 then
      local ok, err = pcall(vim.pack.del, { choice })
      if not ok then vim.notify('Could not delete ' .. choice .. ': ' .. tostring(err), vim.log.levels.ERROR) end
    end
  end)
end, { desc = 'Delete an inactive plugin' })

-- Yank absolute path of current file
vim.keymap.set('n', '<leader>yp', function()
  local p = vim.fn.expand '%:p'
  vim.fn.setreg('+', p)
  vim.notify(p)
end, { desc = 'Yank absolute path' })

-- Yank path relative to cwd
vim.keymap.set('n', '<leader>yr', function()
  local p = vim.fn.expand '%:.'
  vim.fn.setreg('+', p)
  vim.notify(p)
end, { desc = 'Yank relative path' })

-- Open window splits
vim.keymap.set('n', '<leader>-', '<Cmd>split<CR>', { desc = 'New horizontal split' })
vim.keymap.set('n', '<leader>|', '<Cmd>vsplit<CR>', { desc = 'New vertical split' })

-- Close current tabpage/window
vim.keymap.set('n', '<leader>xt', '<Cmd>tabclose<CR>', { desc = 'Close current tab' })
vim.keymap.set('n', '<leader>xw', '<Cmd>close<CR>', { desc = 'Close current window' })
vim.keymap.set('n', '<leader>xn', '<Cmd>qa<CR>', { desc = 'Close Neovim' })

-- Use q to close certain windows
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('close-with-q', { clear = true }),
  pattern = { 'qf', 'help', 'query', 'gitsigns-blame' },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    -- map after the ftplugin has run, and only if nothing else claimed q
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then return end
      for _, m in ipairs(vim.api.nvim_buf_get_keymap(ev.buf, 'n')) do
        if m.lhs == 'q' then return end
      end
      vim.keymap.set('n', 'q', function()
        if not pcall(vim.cmd.close) then return end -- last window: leave it
        pcall(vim.api.nvim_buf_delete, ev.buf, { force = true })
      end, { buffer = ev.buf, silent = true, desc = 'Close window' })
    end)
  end,
})

-- Tab to toggle fold
---@diagnostic disable-next-line: param-type-mismatch
vim.keymap.set('n', '<Tab>', function() pcall(vim.cmd, 'normal! za') end, { desc = 'Toggle fold' })

-- [[ Row-based motions: paragraphs and closed folds ]]
-- A paragraph is a run of non-blank lines.
-- `}` / `{` jump to the first non-blank character of the next / previous paragraph start,
-- `g}` / `g{` to the last character of the next / previous paragraph end,
-- `]Z` / `[Z` to the next / previous closed fold.
-- Closed folds count as one line.

local function is_blank(row) return vim.fn.getline(row):match '^%s*$' ~= nil end

local function fold_visible_row(row)
  local fold_start = vim.fn.foldclosed(row)
  return fold_start == -1 and row or fold_start
end

-- The next visible row in `direction` (1 or -1), treating a closed fold as a
-- single row. Returns `row` itself at the buffer boundary.
local function advance(row, direction)
  local total = vim.fn.line '$'
  local next_row = math.max(1, math.min(row + direction, total))
  local fold_start = vim.fn.foldclosed(next_row)
  if fold_start == -1 then return next_row end -- not in a fold
  if fold_start ~= row then return fold_start end -- a different fold: land on its first line
  -- next_row is inside the fold we are already on: skip past it
  local fold_end = vim.fn.foldclosedend(next_row)
  if fold_end >= total then return row end
  return fold_end + 1
end

local function is_paragraph_start(row)
  if is_blank(row) then return false end
  local prev = advance(row, -1)
  return prev == row or is_blank(prev)
end

local function is_paragraph_end(row)
  if is_blank(row) then return false end
  local next = advance(row, 1)
  return next == row or is_blank(next)
end

local function is_closed_fold(row) return vim.fn.foldclosed(row) == row end

-- Move at least one row in `direction`, then keep going until `is_boundary`.
-- Returns the boundary row, or nil plus the last row reached (the buffer edge).
local function find_boundary(row, direction, is_boundary)
  local next = advance(row, direction)
  while next ~= row do
    row = next
    if is_boundary(row) then return row end
    next = advance(row, direction)
  end
  return nil, row
end

---@class RowMotionOpts
---@field to_line_end? boolean land on the last character instead of the first non-blank
---@field to_edge? boolean when no boundary is found, go to the buffer edge (like builtin `}`)
---@field not_found? string message to show when no boundary is found and `to_edge` is off

---@param direction 1|-1
---@param is_boundary fun(row: integer): boolean
---@param opts? RowMotionOpts
local function row_motion(direction, is_boundary, opts)
  opts = opts or {}
  return function()
    local operator_pending = vim.api.nvim_get_mode().mode:sub(1, 2) == 'no'
    local start = fold_visible_row(vim.fn.line '.')
    local row = start
    for _ = 1, vim.v.count1 do
      local found, reached = find_boundary(row, direction, is_boundary)
      if not found and opts.to_edge then found = reached end
      if not found or found == row then break end
      row = found
    end

    if row == start then
      if opts.not_found then vim.notify(opts.not_found, vim.log.levels.INFO) end
      return
    end

    vim.cmd "normal! m'" -- jumplist entry
    if opts.to_line_end and operator_pending and direction < 0 then
      -- Backward with an operator: exclusive motion ending just after the
      -- paragraph (`dg{` deletes everything between the previous paragraph
      -- and the cursor, keeping that paragraph intact).
      vim.api.nvim_win_set_cursor(0, { advance(row, 1), 0 })
    elseif opts.to_line_end then
      -- Forward with an operator: inclusive, so `dg}` deletes through the end
      -- of the paragraph, like `d$` does for a line.
      if operator_pending then vim.cmd 'normal! v' end
      local line = vim.fn.getline(row)
      local col = #line == 0 and 0 or vim.fn.byteidx(line, vim.fn.strchars(line) - 1)
      vim.api.nvim_win_set_cursor(0, { row, col })
    else
      vim.api.nvim_win_set_cursor(0, { row, 0 })
      -- With an operator stay in column 0 so Vim's exclusive-linewise rules
      -- apply (`d}` from the start of a line deletes whole lines). See
      -- `:help exclusive-linewise`.
      if not operator_pending then vim.cmd 'normal! ^' end
    end
  end
end

local modes = { 'n', 'x', 'o' }
vim.keymap.set(modes, '}', row_motion(1, is_paragraph_start, { to_edge = true }), { desc = 'Next paragraph start' })
vim.keymap.set(modes, '{', row_motion(-1, is_paragraph_start, { to_edge = true }), { desc = 'Prev paragraph start' })
vim.keymap.set(modes, 'g}', row_motion(1, is_paragraph_end, { to_edge = true, to_line_end = true }), { desc = 'Next paragraph end' })
vim.keymap.set(modes, 'g{', row_motion(-1, is_paragraph_end, { to_edge = true, to_line_end = true }), { desc = 'Prev paragraph end' })
vim.keymap.set(modes, ']Z', row_motion(1, is_closed_fold, { not_found = 'No more closed folds' }), { desc = 'Next closed fold' })
vim.keymap.set(modes, '[Z', row_motion(-1, is_closed_fold, { not_found = 'No more closed folds' }), { desc = 'Prev closed fold' })

-- Navigate display lines using arrow keys, except in operator-pending mode.
local insert_curswant, insert_last_pos
local function insert_display_line(motion)
  return function()
    local cur = vim.api.nvim_win_get_cursor(0)
    -- Any cursor movement since our last move => forget the column
    if insert_last_pos and cur[1] == insert_last_pos[1] and cur[2] == insert_last_pos[2] then vim.fn.winrestview { curswant = insert_curswant } end
    vim.cmd('normal! ' .. motion)
    -- getcurpos() reports curswant one-based, winrestview() takes it zero-based; MAXCOL means "end of line"
    local curswant = vim.fn.getcurpos()[5]
    insert_curswant = curswant >= 2147483647 and curswant or curswant - 1
    -- `normal!` stops on the last character; in insert mode the cursor may sit past it
    local line = vim.api.nvim_get_current_line()
    if insert_curswant >= vim.fn.strdisplaywidth(line) then vim.api.nvim_win_set_cursor(0, { vim.fn.line '.', #line }) end
    insert_last_pos = vim.api.nvim_win_get_cursor(0)
  end
end
-- Forget the remembered column when insert mode is left/entered or text changes
vim.api.nvim_create_autocmd({ 'InsertEnter', 'InsertLeave', 'TextChangedI' }, {
  group = vim.api.nvim_create_augroup('insert-display-line', { clear = true }),
  callback = function() insert_last_pos = nil end,
})
vim.keymap.set({ 'n', 'x' }, '<Down>', 'gj', { desc = 'Down (display line)' })
vim.keymap.set({ 'n', 'x' }, '<Up>', 'gk', { desc = 'Up (display line)' })
vim.keymap.set('i', '<Down>', insert_display_line 'gj', { desc = 'Down (display line)' })
vim.keymap.set('i', '<Up>', insert_display_line 'gk', { desc = 'Up (display line)' })
vim.keymap.set('s', '<Down>', '<C-o>gj', { desc = 'Down (display line)' })
vim.keymap.set('s', '<Up>', '<C-o>gk', { desc = 'Up (display line)' })
vim.keymap.set('n', '<S-Down>', 'vgj<C-g>', { desc = 'Select down (display line)' })
vim.keymap.set('n', '<S-Up>', 'vgk<C-g>', { desc = 'Select up (display line)' })
vim.keymap.set('i', '<S-Down>', '<C-\\><C-o>vgj<C-g>', { desc = 'Select down (display line)' })
vim.keymap.set('i', '<S-Up>', '<C-\\><C-o>vgk<C-g>', { desc = 'Select up (display line)' })
vim.keymap.set('x', '<S-Down>', 'gj', { desc = 'Select down (display line)' })
vim.keymap.set('x', '<S-Up>', 'gk', { desc = 'Select up (display line)' })
vim.keymap.set('s', '<S-Down>', '<C-o>gj', { desc = 'Select down (display line)' })
vim.keymap.set('s', '<S-Up>', '<C-o>gk', { desc = 'Select up (display line)' })

-- Move around faster using M-<Up/Down/Left/Right>
vim.keymap.set({ 'n', 'i', 'x' }, '<M-Right>', function()
  local line_before = vim.fn.line '.'
  local end_col = vim.fn.col { line_before, '$' }
  vim.cmd 'normal! w'
  if vim.fn.line '.' ~= line_before then
    vim.fn.cursor(line_before, end_col) -- don't move past end of line
  end
end, { desc = 'Move one word right' })

vim.keymap.set({ 'n', 'i', 'x' }, '<M-Left>', function()
  local line_before = vim.fn.line '.'
  vim.cmd 'normal! b'
  if vim.fn.line '.' ~= line_before then
    vim.fn.cursor(line_before, 1) -- don't move past beginning of line
  end
end, { desc = 'Move one word left' })

local function few_lines() return math.max(1, math.floor(vim.api.nvim_win_get_height(0) / 5)) end
vim.keymap.set({ 'n', 'x' }, '<M-Up>', function() vim.cmd('normal! ' .. few_lines() .. 'gk') end, { desc = 'Jump up few lines' })
vim.keymap.set({ 'n', 'x' }, '<M-Down>', function() vim.cmd('normal! ' .. few_lines() .. 'gj') end, { desc = 'Jump down few lines' })
vim.keymap.set('i', '<M-Up>', function() insert_display_line(few_lines() .. 'gk')() end, { desc = 'Jump up few lines' })
vim.keymap.set('i', '<M-Down>', function() insert_display_line(few_lines() .. 'gj')() end, { desc = 'Jump down few lines' })

-- M-BS to delete word in insert mode
vim.keymap.set('i', '<M-BS>', '<C-g>u<C-w>', { desc = 'Delete word backward' })

-- Add undo breakpoints at punctuation in insert mode
for _, ch in ipairs { ',', '.', '!', '?', ';', ':' } do
  vim.keymap.set('i', ch, ch .. '<C-g>u')
end

-- Diagnostics
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic quickfix list' })
vim.keymap.set('n', '<leader>td', function() vim.diagnostic.enable(not vim.diagnostic.is_enabled()) end, { desc = 'Toggle diagnostics' })

-- Toggle quickfix / location list windows
vim.keymap.set('n', '<leader>tq', function()
  if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
    vim.cmd.cclose()
  else
    vim.cmd.copen()
  end
end, { desc = 'Toggle quickfix list' })
vim.keymap.set('n', '<leader>tl', function()
  if vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 then
    vim.cmd.lclose()
  else
    pcall(vim.cmd.lopen)
  end
end, { desc = 'Toggle location list' })

-- Consistent indentation in different modes
vim.keymap.set('n', '<C-t>', 'i<C-t><Esc>', { desc = 'Indent line right' })
vim.keymap.set('n', '<C-S-t>', 'i<C-d><Esc>', { desc = 'Indent line left' })
vim.keymap.set('i', '<C-S-t>', '<C-d>', { desc = 'Indent line left' })
vim.keymap.set('x', '<C-t>', '>gv', { desc = 'Indent selection right' })
vim.keymap.set('x', '<C-S-t>', '<gv', { desc = 'Indent selection left' })
