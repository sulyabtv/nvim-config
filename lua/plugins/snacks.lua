vim.pack.add {
  'https://github.com/folke/snacks.nvim',
}

-- did we toggle gitsigns margin indicator on zen entry?
local gs_toggle_on_exit = false
-- what window were we on when we entered zen?
local pre_zen_win

require('snacks').setup {
  animate = { enabled = true },
  bigfile = { enabled = true },
  bufdelete = { enabled = true },
  explorer = { enabled = true, replace_netrw = true, trash = false },
  indent = { enabled = true },
  input = { enabled = true },
  lazygit = {
    enabled = true,
    configure = true,
    config = {
      os = {
        -- do not open a new tabpage for editing
        edit = '[ -z "$NVIM" ] && (nvim -- {{filename}}) || (nvim --server "$NVIM" --remote-send "q" && nvim --server "$NVIM" --remote {{filename}})',
        editAtLine = '[ -z "$NVIM" ] && (nvim +{{line}} -- {{filename}}) || (nvim --server "$NVIM" --remote-send "q" && nvim --server "$NVIM" --remote {{filename}} && nvim --server "$NVIM" --remote-send ":{{line}}<CR>")',
      },
    },
    theme = {
      activeBorderColor = { fg = 'Special' },
      inactiveBorderColor = { fg = 'NonText' },
      optionsTextColor = { fg = 'Field' },
    },
    win = { position = 'float', width = 0.9, height = 0.9 },
  },
  notifier = { enabled = true },
  picker = {
    enabled = true,
    actions = {
      -- Move a fifth of the list at a time, like the global <M-Up>/<M-Down> maps.
      list_few_up = function(picker) picker.list:move(-math.max(1, math.floor(picker.list:height() / 5))) end,
      list_few_down = function(picker) picker.list:move(math.max(1, math.floor(picker.list:height() / 5))) end,
    },
    win = {
      input = {
        keys = {
          -- <C-L> to send results to the location list
          ['<C-l>'] = { 'loclist', mode = { 'i', 'n' } },
          ['<M-Up>'] = { 'list_few_up', mode = { 'i', 'n' } },
          ['<M-Down>'] = { 'list_few_down', mode = { 'i', 'n' } },
        },
      },
      list = {
        keys = {
          -- <C-L> to send results to the location list
          ['<C-l>'] = 'loclist',
          ['<M-Up>'] = 'list_few_up',
          ['<M-Down>'] = 'list_few_down',
        },
      },
    },
    sources = {
      explorer = {
        exclude = { '.git' },
        layout = {
          layout = {
            width = 40,
          },
        },
        win = {
          input = {
            keys = {
              ['<c-p>'] = false, -- use to toggle windows (global keymap)
              ['<Esc>'] = { '', mode = 'n' }, -- do nothing on Esc
            },
          },
          list = {
            keys = {
              ['<BS>'] = 'explorer_close', -- close (fold) directory
              ['h'] = 'explorer_up', -- go up in path
              ['<c-p>'] = false, -- use to toggle windows (global keymap)
              ['<Esc>'] = { '', mode = 'n' }, -- do nothing on Esc
            },
          },
        },
      },
      files = {
        hidden = true,
        ignored = true,
      },
      grep = {
        hidden = true,
        ignored = true,
      },
    },
  },
  quickfile = { enabled = true },
  rename = { enabled = true },
  scope = { enabled = true },
  terminal = { enabled = true, win = { position = 'float' } },
  toggle = { enabled = true },
  words = { enabled = true },
  zen = {
    enabled = true,
    toggles = {
      -- NOTE: this table is NOT merged
      dim = false,
      git_signs = false,
      mini_diff_signs = false,
      line_number = false,
    },
    show = {
      -- statusline = true,
    },
    win = {
      width = 105,
      backdrop = {
        transparent = false, -- hide stuff in the background
        blend = 99, -- but use the bg color
      },
    },
    on_open = function()
      vim.schedule(function()
        -- fix for which-key sometimes not working in zen mode
        -- re-arm which-key's triggers for the new zen window
        pcall(function() require('which-key.state').setup() end)
        -- turn off gitsigns margin change indicator if not already off
        local gs = require 'gitsigns'
        local is_on = require('gitsigns.config').config.signcolumn
        if is_on then
          gs.toggle_signs(false)
          gs_toggle_on_exit = true
        else
          gs_toggle_on_exit = false
        end
      end)
    end,
    on_close = function()
      -- re-enable gitsigns margin change indicator if needed
      if gs_toggle_on_exit then
        require('gitsigns').toggle_signs(true)
        gs_toggle_on_exit = false
      end
      -- re-focus window active prior to entering zen
      if pre_zen_win then
        vim.schedule(function()
          if vim.api.nvim_win_is_valid(pre_zen_win) then vim.api.nvim_set_current_win(pre_zen_win) end
          pre_zen_win = nil
        end)
      end
    end,
  },
}

-- helper: current file's dir, falling back to cwd
local function file_dir()
  local f = vim.api.nvim_buf_get_name(0)
  if f == '' then return vim.fn.getcwd() end
  return vim.fs.dirname(f)
end

-- find stuff
vim.keymap.set('n', '<leader>ff', function() Snacks.picker.files() end, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', function() Snacks.picker.grep() end, { desc = 'Grep (live)' })
vim.keymap.set('n', '<leader>fr', function() Snacks.picker.recent() end, { desc = 'Recent files' })
vim.keymap.set({ 'n', 'x' }, '<leader>fw', function() Snacks.picker.grep_word() end, { desc = 'Grep word under cursor' })
vim.keymap.set('n', '<leader>fh', function() Snacks.picker.help() end, { desc = 'Help pages' })
vim.keymap.set('n', '<leader>fi', function() Snacks.picker.lines() end, { desc = 'Find in buffer' })
vim.keymap.set('n', '<leader>fb', function() Snacks.picker.buffers() end, { desc = 'Find buffers' })
vim.keymap.set('n', '<leader>f:', function() Snacks.picker.commands() end, { desc = 'Find commands' })
vim.keymap.set('n', '<leader>fk', function() Snacks.picker.keymaps() end, { desc = 'Find keymaps' })

-- git stuff
vim.keymap.set('n', '<leader>gD', function() Snacks.picker.git_diff { cwd = file_dir() } end, { desc = 'Git diff' })
vim.keymap.set('n', '<leader>gd', function() Snacks.lazygit.open { cwd = file_dir() } end, { desc = 'Lazygit Dashboard' })
vim.keymap.set('n', '<leader>glr', function() Snacks.lazygit.log { cwd = file_dir() } end, { desc = 'Lazygit Reflog' })
vim.keymap.set('n', '<leader>glf', function() Snacks.picker.git_log_file { cwd = file_dir() } end, { desc = 'Git log (file)' })
vim.keymap.set('n', '<leader>gll', function() Snacks.picker.git_log_line { cwd = file_dir() } end, { desc = 'Git log (line)' })
vim.keymap.set('n', '<leader>gs', function() Snacks.picker.git_status { cwd = file_dir() } end, { desc = 'Git status' })
vim.keymap.set('n', '<leader>gS', function() Snacks.picker.git_stash { cwd = file_dir() } end, { desc = 'Git stash' })
vim.keymap.set('n', '<leader>gc', function() Snacks.picker.git_log { cwd = file_dir() } end, { desc = 'Git commits' })
vim.keymap.set('n', '<leader>gB', function() Snacks.picker.git_branches { cwd = file_dir() } end, { desc = 'Git branches' })

-- lsp stuff
vim.keymap.set('n', '<leader>ls', function() Snacks.picker.lsp_symbols() end, { desc = 'Document symbols' })
vim.keymap.set('n', '<leader>lS', function() Snacks.picker.lsp_workspace_symbols() end, { desc = 'Workspace symbols' })
vim.keymap.set('n', '<leader>lr', function() Snacks.picker.lsp_references() end, { desc = 'References' })
vim.keymap.set('n', '<leader>ld', function() Snacks.picker.lsp_definitions() end, { desc = 'Definitions' })
vim.keymap.set('n', '<leader>lt', function() Snacks.picker.lsp_type_definitions() end, { desc = 'Type Definitions' })
vim.keymap.set('n', '<leader>lD', function() Snacks.picker.lsp_declarations() end, { desc = 'Declarations' })
vim.keymap.set('n', '<leader>lg', function() Snacks.picker.diagnostics_buffer() end, { desc = 'Diagnostics (buffer)' })
vim.keymap.set('n', '<leader>lG', function() Snacks.picker.diagnostics() end, { desc = 'Diagnostics (workspace)' })
vim.keymap.set('n', '<leader>li', function() Snacks.picker.lsp_incoming_calls() end, { desc = 'Incoming calls' })
vim.keymap.set('n', '<leader>lo', function() Snacks.picker.lsp_outgoing_calls() end, { desc = 'Outgoing calls' })
vim.keymap.set('n', ']r', function() Snacks.words.jump(vim.v.count1) end, { desc = 'Next reference' })
vim.keymap.set('n', '[r', function() Snacks.words.jump(-vim.v.count1) end, { desc = 'Prev reference' })

-- history
vim.keymap.set('n', '<leader>h:', function() Snacks.picker.command_history() end, { desc = 'Command history' })
vim.keymap.set('n', '<leader>hn', function() Snacks.notifier.show_history() end, { desc = 'Notification history' })
vim.keymap.set('n', '<leader>hs', function() Snacks.picker.search_history() end, { desc = 'Search history' })
vim.keymap.set('n', '<leader>hu', function() Snacks.picker.undo() end, { desc = 'Undo history' })

-- picker
vim.keymap.set('n', '<leader>pc', function() Snacks.picker.colorschemes() end, { desc = 'Choose color scheme' })
vim.keymap.set('n', '<leader>r', function() pcall(Snacks.picker.resume) end, { desc = 'Resume last picker' })
vim.keymap.set('n', '<leader>pp', function() Snacks.picker.pickers() end, { desc = 'Show all pickers' })

-- general
vim.keymap.set('n', '<leader>xx', function() Snacks.bufdelete() end, { desc = 'Close current buffer' })
vim.keymap.set('n', '<leader>.', function() Snacks.scratch() end, { desc = 'Toggle scratch buffer' })
vim.keymap.set('n', '<leader>S', function() Snacks.scratch.select() end, { desc = 'Select scratch buffer' })
vim.keymap.set('n', '<leader>tt', function() Snacks.terminal.toggle() end, { desc = 'Toggle terminal' })

-- explorer
vim.keymap.set('n', '<leader>e', function() Snacks.explorer.open() end, { desc = 'Toggle explorer pane' })

-- zen
vim.keymap.set({ 'n', 'i' }, '<M-z>', function()
  local zen_open = Snacks.zen.win and Snacks.zen.win:valid()
  if not zen_open then pre_zen_win = vim.api.nvim_get_current_win() end
  Snacks.zen.zen()
end, { desc = 'Toggle zen mode' })

-- autocmd to quit if only snacks windows remain
vim.api.nvim_create_autocmd('QuitPre', {
  callback = function()
    local snacks_windows = {}
    local floating_windows = {}
    local windows = vim.api.nvim_list_wins()
    for _, w in ipairs(windows) do
      local filetype = vim.api.nvim_get_option_value('filetype', { buf = vim.api.nvim_win_get_buf(w) })
      if filetype:match 'snacks_' ~= nil then
        table.insert(snacks_windows, w)
      elseif vim.api.nvim_win_get_config(w).relative ~= '' then
        table.insert(floating_windows, w)
      end
    end
    if 1 == #windows - #floating_windows - #snacks_windows then
      -- Should quit, so we close all Snacks windows.
      for _, w in ipairs(snacks_windows) do
        vim.api.nvim_win_close(w, true)
      end
    end
  end,
})
