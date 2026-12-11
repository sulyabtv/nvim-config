return {
  'nvim-lualine/lualine.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    local function macro_recording()
      local reg = vim.fn.reg_recording()
      if reg == '' then return '' end
      return 'recording @' .. reg
    end

    -- Winbar close button: close the clicked window
    local function close_window()
      local win = vim.fn.getmousepos().winid
      if not pcall(vim.api.nvim_win_close, win, false) then vim.notify('Cannot close the last window', vim.log.levels.WARN) end
    end
    local close_button = {
      function() return '\u{f00d}' end,
      on_click = close_window,
      color = 'LualineWinbar',
    }

    -- Winbar zoom button: maximize the clicked window into mini's zoom float
    -- minimize while zoomed
    local zoom_button = {
      function() return vim.g.zoomed and '\u{f066}' or '\u{f065}' end,
      on_click = function() require('util.zoom').toggle_zoom(vim.fn.getmousepos().winid) end,
      color = 'LualineWinbar',
    }

    -- Fancy pants
    local thin_sep = { function() return '\u{e0b3}' end, color = 'LualineSep', padding = 0 }
    local file_symbols = { modified = '●', readonly = '\u{f023}' }

    -- Autocmd to track the cwd to show in winbar for terminal windows
    vim.api.nvim_create_autocmd('TermRequest', {
      desc = 'Track the shell cwd for the winbar',
      group = vim.api.nvim_create_augroup('lualine-term-cwd', { clear = true }),
      callback = function(ev)
        local dir = ev.data.sequence:match '^\027%]7;file://[^/]*(/.*)'
        if not dir then return end
        vim.b[ev.buf].term_cwd = dir
        require('lualine').refresh { scope = 'all', place = { 'winbar' } }
      end,
    })

    local function file_label(name)
      if vim.bo.buftype == 'terminal' then
        name = vim.fn.fnamemodify(vim.b.term_cwd or name:match '^term://(.-)//' or name, ':~')
      elseif vim.bo.filetype == 'qf' then
        local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
        name = (info and info.loclist == 1) and 'Location List' or 'Quickfix List'
      end
      return '%<' .. name -- too long for the window: cut the head, keep the tail and the right side
    end

    require('lualine').setup {
      options = {
        globalstatus = true, -- one global statusline
        disabled_filetypes = {
          -- nvim-dap-view draws its own winbar
          winbar = { 'dap-view', 'dap-repl', 'dap-view-term' },
        },
        component_separators = { left = '%#LualineSep#\u{e0b1}', right = '%#LualineSep#\u{e0b3}' },
        refresh = {
          events = {
            'WinEnter',
            'BufEnter',
            'BufWritePost',
            'SessionLoadPost',
            'FileChangedShellPost',
            'VimResized',
            'Filetype',
            'CursorMoved',
            'CursorMovedI',
            'ModeChanged',
            'RecordingEnter',
            'RecordingLeave',
          },
        },
      },

      winbar = {
        lualine_b = {
          {
            'filename',
            path = 1,
            globalstatus = false,
            shorting_target = 25,
            symbols = file_symbols,
            fmt = file_label,
            color = 'LualineWinbar',
            separator = { left = '', right = '\u{e0b0}' },
          },
        },
        lualine_y = {
          {
            'progress',
            color = 'LualineWinbar',
            separator = '',
          },
          thin_sep,
          {
            '%l:%c', -- custom to remove 'location' padding
            color = 'LualineWinbar',
            separator = '',
          },
          thin_sep,
          zoom_button,
          close_button,
        },
      },

      inactive_winbar = {
        lualine_c = {
          {
            'filename',
            path = 1,
            globalstatus = false,
            shorting_target = 10,
            symbols = file_symbols,
            fmt = file_label,
            color = 'LualineWinbarNC',
          },
        },
        lualine_z = {
          vim.tbl_extend('force', zoom_button, { color = 'LualineWinbarNC' }),
          vim.tbl_extend('force', close_button, { color = 'LualineWinbarNC' }),
        },
      },

      sections = {
        lualine_a = { 'mode' },
        lualine_b = {
          { 'branch' },
          { 'diff' },
          { 'diagnostics' },
        },
        lualine_c = {},
        lualine_x = {
          {
            macro_recording,
            color = function()
              return {
                fg = string.format(
                  '#%06x',
                  vim.api.nvim_get_hl(0, {
                    name = 'WarningMsg',
                    link = false,
                  }).fg
                ),
              }
            end,
            separator = '%#LualineSepFill#\u{e0b3}',
          },
          { 'searchcount', separator = '%#LualineSepFill#\u{e0b3}' },
          { 'lsp_status', separator = '%#LualineSepFill#\u{e0b3}' },
        },
        lualine_y = {
          { 'encoding' },
          { 'fileformat' },
          { 'filetype' },
        },
        lualine_z = {
          {
            'tabs',
            mode = 1,
            symbols = { modified = '●' },
            -- Make unnamed tabs show "Tab N"
            fmt = function(name, tab)
              local ok, tabname = pcall(vim.api.nvim_tabpage_get_var, tab.tabId, 'tabname')
              return (ok and tabname ~= '') and name or ('Tab ' .. tab.tabnr)
            end,
            tabs_color = { active = 'LualineTabActive', inactive = 'LualineTabInactive' },
            separator = { left = '\u{e0b2}', right = '' },
            component_separators = { left = '%#LualineTabSep#\u{e0b1}', right = '%#LualineTabSep#\u{e0b3}' },
          },
        },
      },
    }

    -- Fallbacks for the custom groups nordic defines, so other colorschemes look sane
    local function fallback_groups()
      local ok, theme = pcall(require('lualine.utils.loader').load_theme, 'auto')
      if not ok or not theme.normal then return end
      local a, b, c = theme.normal.a, theme.normal.b, theme.normal.c
      for name, hl in pairs {
        LualineTabActive = { fg = a.fg, bg = a.bg, bold = true },
        LualineTabInactive = { fg = b.fg, bg = b.bg },
        LualineTabSep = { fg = c.bg, bg = b.bg },
        LualineWinbar = { fg = b.fg, bg = b.bg },
        LualineWinbarNC = { fg = c.fg, bg = c.bg },
        LualineSep = { fg = c.bg, bg = b.bg },
        LualineSepFill = { fg = b.bg, bg = c.bg },
      } do
        hl.default = true
        vim.api.nvim_set_hl(0, name, hl)
      end
    end
    fallback_groups()
    vim.api.nvim_create_autocmd('ColorScheme', {
      group = vim.api.nvim_create_augroup('lualine-fallback-groups', { clear = true }),
      callback = fallback_groups,
    })

    -- lualine only sets 'showtabline' when it draws a tabline; hide Neovim's own
    vim.o.showtabline = 0

    -- Winbar toggle
    local winbar_hidden = false
    vim.keymap.set('n', '<leader>tW', function()
      winbar_hidden = not winbar_hidden
      require('lualine').hide { place = { 'winbar' }, unhide = not winbar_hidden }
      if winbar_hidden then
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          vim.wo[win].winbar = ''
        end
      else
        -- Special handling for zoom window because lualine's unhide skips floats
        require('util.zoom').set_zoom_winbar()
      end
    end, { desc = 'Toggle winbar' })

    -- Buffer navigation
    vim.keymap.set('n', ']b', function() vim.cmd.bnext { count = vim.v.count1 } end, { desc = 'Next buffer' })
    vim.keymap.set('n', '[b', function() vim.cmd.bprevious { count = vim.v.count1 } end, { desc = 'Prev buffer' })
  end,
}
