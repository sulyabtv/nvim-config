return {
  'nvim-telescope/telescope.nvim',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-telescope/telescope-ui-select.nvim', -- vim.ui.select
    'nvim-telescope/telescope-file-browser.nvim', -- explorer
    'debugloop/telescope-undo.nvim', -- undo history
    'fdschmidt93/telescope-egrepify.nvim', -- live grep
    'nvim-orgmode/telescope-orgmode.nvim', -- org headings/tags/refile/links
    { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make', enabled = vim.fn.executable 'make' == 1 },
  },
  config = function()
    local actions = require 'telescope.actions'

    -- Hack to fix telescope-orgmode's refile ("attempt to index local 'picker'")
    do
      local close = actions.close._func.close
      actions.close._func.close = function(prompt_bufnr)
        if require('telescope.actions.state').get_current_picker(prompt_bufnr) then return close(prompt_bufnr) end
      end
    end

    -- Helper to move a fifth of the results window at a time
    local function few_lines(prompt_bufnr)
      local win = require('telescope.actions.state').get_current_picker(prompt_bufnr).results_win
      return math.max(1, math.floor(vim.api.nvim_win_get_height(win) / 5))
    end

    -- Fixes for sorting + movement
    local function move_few(prompt_bufnr, change)
      local picker = require('telescope.actions.state').get_current_picker(prompt_bufnr)
      local limit = require('telescope.pickers.scroller').create('limit', picker.sorting_strategy)
      picker:set_selection(limit(picker.max_results, picker.manager:num_results(), picker:get_selection_row() + change))
    end
    local function move_few_up(prompt_bufnr)
      local n = few_lines(prompt_bufnr)
      move_few(prompt_bufnr, -n)
    end
    local function move_few_down(prompt_bufnr)
      local n = few_lines(prompt_bufnr)
      move_few(prompt_bufnr, n)
    end
    local function goto_parent_dir(prompt_bufnr)
      local fb = require 'telescope._extensions.file_browser.actions'
      fb.goto_parent_dir(prompt_bufnr)
    end
    local function toggle_hidden(prompt_bufnr)
      local fb = require 'telescope._extensions.file_browser.actions'
      fb.toggle_hidden(prompt_bufnr)
    end

    -- Layout fix: pull the results window up one row so the two borders overlap
    local layout_strategies = require 'telescope.pickers.layout_strategies'
    layout_strategies.horizontal_merged = function(self, max_columns, max_lines, layout_config)
      local layout = layout_strategies.horizontal(self, max_columns, max_lines, layout_config)
      if layout.results and layout.prompt and layout.results.line > layout.prompt.line then
        layout.results.line = layout.results.line - 1
        layout.results.height = layout.results.height + 1
      end
      return layout
    end

    -- Snacks-style paths: dimmed directory, plain file name
    local function path_display(_, path)
      local tail = vim.fs.basename(path)
      local dir_len = #path - #tail
      return path, dir_len > 0 and { { { 0, dir_len }, 'TelescopeResultsComment' } } or {}
    end

    -- Vertical layout with merged borders
    do
      local strategies = require 'telescope.pickers.layout_strategies'
      strategies.vertical_merged = function(self, max_columns, max_lines, override)
        -- Hand our settings to `vertical` under its own key, else its defaults win
        local cfg = vim.tbl_extend('keep', override or {}, (self.layout_config or {}).vertical_merged or {})
        local layout = strategies.vertical(self, max_columns, max_lines, { vertical = cfg })
        if layout.results and layout.prompt and layout.results.line > layout.prompt.line then
          layout.results.line = layout.results.line - 1
          layout.results.height = layout.results.height + 1
        end
        if layout.preview and layout.results and layout.preview.line > layout.results.line then
          layout.preview.line = layout.preview.line - 1
          layout.preview.height = layout.preview.height + 1
        end
        return layout
      end
      strategies._configurations.vertical_merged = strategies._configurations.vertical
    end

    require('telescope').setup {
      defaults = {
        file_ignore_patterns = { '^%.git/' },
        sorting_strategy = 'ascending', -- results top-down, prompt on top
        layout_strategy = 'vertical_merged',
        layout_config = {
          vertical_merged = {
            prompt_position = 'top',
            mirror = true,
            width = 0.7,
            height = 0.9,
            preview_height = 0.4,
            preview_cutoff = 20,
          },
        },
        prompt_prefix = '\u{f002}  ',
        selection_caret = '\u{f054} ',
        entry_prefix = '  ',
        path_display = path_display,
        results_title = false,
        dynamic_preview_title = true,
        -- Merged borders
        borderchars = {
          prompt = { '─', '│', '─', '│', '╭', '╮', '┤', '├' },
          results = { '─', '│', '─', '│', '├', '┤', '┤', '├' },
          preview = { '─', '│', '─', '│', '├', '┤', '╯', '╰' },
        },
        mappings = {
          i = {
            ['<M-Up>'] = move_few_up,
            ['<M-Down>'] = move_few_down,
          },
          n = {
            ['q'] = actions.close,
            ['<M-Up>'] = move_few_up,
            ['<M-Down>'] = move_few_down,
          },
        },
      },
      pickers = {
        live_grep = { additional_args = { '--hidden' } },
        grep_string = { additional_args = { '--hidden' } },
        colorscheme = { enable_preview = true },
      },
      extensions = {
        ['ui-select'] = { require('telescope.themes').get_dropdown {} },
        -- Prompt prefixes:
        -- `#lua,md` file extension, `>src` directory, `&name` file name
        -- <C-z> toggles prefixes, <C-a> AND-matching,
        -- <C-Space> fuzzy refine of the current results.
        egrepify = {},
        orgmode = { location_max_width = 30, tags_max_width = 30 },
        undo = {
          mappings = {
            -- <CR> restores the selected state
            i = {
              ['<CR>'] = require('telescope-undo.actions').restore,
              ['<C-y>'] = require('telescope-undo.actions').yank_additions,
            },
            n = { ['<CR>'] = require('telescope-undo.actions').restore },
          },
        },
        file_browser = {
          path = '%:p:h',
          select_buffer = true,
          initial_mode = 'normal',
          grouped = true, -- directories first
          hidden = { file_browser = true, folder_browser = true },
          mappings = {
            n = {
              ['h'] = goto_parent_dir,
              ['<BS>'] = goto_parent_dir,
              ['l'] = actions.select_default,
              ['H'] = toggle_hidden,
            },
          },
        },
      },
    }

    local telescope = require 'telescope'
    pcall(telescope.load_extension, 'fzf')
    telescope.load_extension 'ui-select'
    telescope.load_extension 'file_browser'
    telescope.load_extension 'undo'
    telescope.load_extension 'egrepify'
    -- Nightly (0.13) moved the treesitter highlighter's parse step into an
    -- `on_start` decoration hook; egrepify's provider only registers on_win and
    -- on_line, so its per-region parsers never parse and the results stay plain.
    -- Parse them ourselves before each redraw. The builtin provider's async parse
    -- can also leave `parsing` stuck on a highlighter egrepify drives by hand, so
    -- reset it. Revisit when egrepify catches up (fdschmidt93/telescope-egrepify.nvim).
    do
      local egrep_ts = require 'telescope._extensions.egrepify.treesitter'
      local setup = egrep_ts.setup
      egrep_ts.setup = function()
        if egrep_ts.did_setup then return end
        setup()
        vim.api.nvim_set_decoration_provider(vim.api.nvim_create_namespace 'egrepify.highlighter.parse', {
          on_start = function()
            for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
              local langs = egrep_ts.cache[vim.api.nvim_win_get_buf(win)]
              for _, hl in pairs(langs or {}) do
                if hl.enabled then
                  hl.parser:parse(true)
                  hl.highlighter.parsing = false
                end
              end
            end
          end,
        })
      end
    end

    local builtin = require 'telescope.builtin'

    -- Helper: current file's dir, falling back to cwd
    local function file_dir()
      local f = vim.api.nvim_buf_get_name(0)
      if f == '' then return vim.fn.getcwd() end
      return vim.fs.dirname(f)
    end

    -- Search
    -- <M-h>/<M-i> toggle hidden/gitignored files inside the file and grep pickers
    local show = { hidden = true, ignored = false }
    local find_files, grep
    local function toggle(reopen, what)
      return function(prompt_bufnr)
        show[what] = not show[what]
        local line = require('telescope.actions.state').get_current_line()
        actions.close(prompt_bufnr)
        reopen { default_text = line }
      end
    end
    local function toggles(reopen)
      return function(_, map)
        map({ 'i', 'n' }, '<M-h>', toggle(reopen, 'hidden'), { desc = 'toggle hidden files' })
        map({ 'i', 'n' }, '<M-i>', toggle(reopen, 'ignored'), { desc = 'toggle gitignored files' })
        return true
      end
    end
    local function title(base)
      local flags = ''
      if show.hidden then flags = flags .. ' +hidden' end
      if show.ignored then flags = flags .. ' +ignored' end
      return base .. flags
    end
    find_files = function(opts)
      builtin.find_files(vim.tbl_extend('force', {
        hidden = show.hidden,
        no_ignore = show.ignored,
        prompt_title = title 'Find Files',
        attach_mappings = toggles(find_files),
      }, opts or {}))
    end
    grep = function(opts)
      local args = vim.deepcopy(require('telescope.config').values.vimgrep_arguments)
      if show.hidden then table.insert(args, '--hidden') end
      if show.ignored then table.insert(args, '--no-ignore') end
      telescope.extensions.egrepify.egrepify(vim.tbl_extend('force', {
        vimgrep_arguments = args,
        prompt_title = title 'Grep',
        attach_mappings = toggles(grep),
      }, opts or {}))
    end
    vim.keymap.set('n', '<leader>sf', function() find_files() end, { desc = 'Find files' })
    vim.keymap.set('n', '<leader>sg', function() grep() end, { desc = 'Grep (live)' })
    vim.keymap.set('n', '<leader>sr', builtin.oldfiles, { desc = 'Recent files' })
    vim.keymap.set({ 'n', 'x' }, '<leader>sw', builtin.grep_string, { desc = 'Grep word under cursor' })
    vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = 'Help pages' })
    vim.keymap.set('n', '<leader>si', builtin.current_buffer_fuzzy_find, { desc = 'Find in buffer' })
    vim.keymap.set('n', '<leader>sb', builtin.buffers, { desc = 'Find buffers' })
    vim.keymap.set('n', '<leader>s:', builtin.commands, { desc = 'Find commands' })
    vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = 'Find keymaps' })
    vim.keymap.set('n', '<leader>sn', function() find_files { cwd = vim.fn.stdpath 'config', follow = true } end, { desc = 'Find nvim config files' })
    vim.keymap.set('n', '<leader>e', function() telescope.extensions.file_browser.file_browser() end, { desc = 'File explorer' })

    -- Git
    vim.keymap.set('n', '<leader>gs', function() builtin.git_status { cwd = file_dir() } end, { desc = 'Git status' })
    vim.keymap.set('n', '<leader>gS', function() builtin.git_stash { cwd = file_dir() } end, { desc = 'Git stash' })
    vim.keymap.set('n', '<leader>gB', function() builtin.git_branches { cwd = file_dir() } end, { desc = 'Git branches' })
    vim.keymap.set('n', '<leader>glc', function() builtin.git_commits { cwd = file_dir() } end, { desc = 'Git log (commits)' })
    vim.keymap.set('n', '<leader>glf', function() builtin.git_bcommits { cwd = file_dir() } end, { desc = 'Git log (file)' })
    vim.keymap.set({ 'n', 'x' }, '<leader>gll', function() builtin.git_bcommits_range { cwd = file_dir() } end, { desc = 'Git log (line / selection)' })

    -- LSP
    vim.keymap.set('n', '<leader>ls', builtin.lsp_document_symbols, { desc = 'Document symbols' })
    vim.keymap.set('n', '<leader>lS', builtin.lsp_dynamic_workspace_symbols, { desc = 'Workspace symbols' })
    vim.keymap.set('n', '<leader>lr', builtin.lsp_references, { desc = 'References' })
    vim.keymap.set('n', '<leader>ld', builtin.lsp_definitions, { desc = 'Definitions' })
    vim.keymap.set('n', '<leader>lt', builtin.lsp_type_definitions, { desc = 'Type Definitions' })
    vim.keymap.set('n', '<leader>lD', vim.lsp.buf.declaration, { desc = 'Declaration' }) -- no picker for this
    vim.keymap.set('n', '<leader>lm', builtin.lsp_implementations, { desc = 'Implementations' })
    vim.keymap.set('n', '<leader>lg', function() builtin.diagnostics { bufnr = 0 } end, { desc = 'Diagnostics (buffer)' })
    vim.keymap.set('n', '<leader>lG', builtin.diagnostics, { desc = 'Diagnostics (workspace)' })
    vim.keymap.set('n', '<leader>li', builtin.lsp_incoming_calls, { desc = 'Incoming calls' })
    vim.keymap.set('n', '<leader>lo', builtin.lsp_outgoing_calls, { desc = 'Outgoing calls' })

    -- History
    vim.keymap.set('n', '<leader>h:', builtin.command_history, { desc = 'Command history' })
    vim.keymap.set('n', '<leader>h/', builtin.search_history, { desc = 'Search history' })

    -- Telescope-undo wiring
    local function hex(group, attr)
      local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
      return hl[attr] and ('#%06x'):format(hl[attr]) or nil
    end
    local function blend(a, b, t)
      local function ch(c, i) return tonumber(c:sub(i, i + 1), 16) end
      local out = {}
      for i = 2, 6, 2 do
        out[#out + 1] = ('%02x'):format(math.floor(ch(a, i) + (ch(b, i) - ch(a, i)) * t + 0.5))
      end
      return '#' .. table.concat(out)
    end
    local function undo_previewer()
      local add_bg, del_bg = hex('DiffAdd', 'bg') or '#3d4745', hex('DiffDelete', 'bg') or '#43343e'
      local add_fg, del_fg = hex('diffAdded', 'fg') or '#a3be8c', hex('diffRemoved', 'fg') or '#bf616a'
      local comment = hex('Comment', 'fg') or '#60728a'
      return require('telescope.previewers').new_termopen_previewer {
        title = 'Diff',
        get_command = function(entry)
          local lines = vim.split(entry.value.diff, '\n')
          if not lines[1]:match '^%-%-%-' then table.remove(lines, 1) end
          local file = vim.fn.tempname()
          vim.fn.writefile(lines, file)
          return {
            'sh',
            '-c',
            'delta "$@" < "$0"; rm -f "$0"; exec cat',
            file,
            '--dark',
            '--true-color=always',
            '--paging=never',
            '--syntax-theme=Nord',
            '--file-style=omit',
            '--hunk-header-style=line-number',
            '--hunk-header-decoration-style=omit',
            '--hunk-header-line-number-style=' .. comment,
            '--plus-style=syntax ' .. add_bg,
            '--plus-emph-style=syntax ' .. blend(add_bg, add_fg, 0.3),
            '--minus-style=syntax ' .. del_bg,
            '--minus-emph-style=syntax ' .. blend(del_bg, del_fg, 0.3),
          }
        end,
      }
    end
    vim.keymap.set('n', '<leader>hu', function() telescope.extensions.undo.undo { previewer = undo_previewer() } end, { desc = 'Undo history' })

    -- Picker
    -- Colorschemes of plugins zpack hasn't loaded yet; :colorscheme loads them
    local function unloaded_colorschemes()
      local colors = {}
      for _, p in ipairs(require('zpack.api').get_plugins()) do
        if p.status == 'pending' and p.path then
          for _, f in ipairs(vim.fn.globpath(p.path, 'colors/*', true, true)) do
            colors[#colors + 1] = vim.fn.fnamemodify(f, ':t:r')
          end
        end
      end
      return colors
    end
    vim.keymap.set('n', '<leader>sc', function() builtin.colorscheme { colors = unloaded_colorschemes() } end, { desc = 'Choose color scheme' })
    vim.keymap.set('n', '<leader>sp', builtin.builtin, { desc = 'Show all pickers' })
    vim.keymap.set('n', '<leader>r', builtin.resume, { desc = 'Resume last picker' })

    -- telescope-orgmode
    local function org_ext()
      if not telescope.extensions.orgmode then telescope.load_extension 'orgmode' end
      return telescope.extensions.orgmode
    end
    vim.keymap.set('n', '<leader>soh', function() org_ext().search_headings() end, { desc = 'Org headings (agenda files)' })
    vim.keymap.set('n', '<leader>sot', function() org_ext().search_tags() end, { desc = 'Org tags' })
    vim.keymap.set('n', '<leader>soo', function() org_ext().search_headings { mode = 'orgfiles' } end, { desc = 'Org files' })
    -- In org buffers, replace orgmode's own refile/insert-link prompts with the pickers
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('telescope-orgmode-keys', { clear = true }),
      pattern = 'org',
      callback = function(ev)
        vim.keymap.set('n', '<leader>or', function() org_ext().refile_heading() end, { buf = ev.buf, desc = 'org refile (picker)' })
        vim.keymap.set('n', '<leader>oli', function() org_ext().insert_link() end, { buf = ev.buf, desc = 'org insert link (picker)' })
        vim.keymap.set(
          'n',
          '<leader>oh',
          function() org_ext().search_headings { only_current_file = true } end,
          { buf = ev.buf, desc = 'org headings (this file)' }
        )
      end,
    })
  end,
}
