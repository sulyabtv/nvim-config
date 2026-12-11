return {
  'nvim-mini/mini.nvim',
  config = function()
    -- If a nerd font is available, load the icons module for pretty icons in various plugins.
    if vim.g.have_nerd_font then require('mini.icons').setup() end

    -- Better Around/Inside textobjects
    --
    -- Examples:
    --  - va)  - [V]isually select [A]round [)]paren
    --  - yaNb - [Y]ank [A]round [N]ext [B]racket
    --  - diLf - [D]elete [I]nside [L]ast [F]unction
    --  - ci'  - [C]hange [I]nside [']quote
    require('mini.ai').setup {
      n_lines = 100,
      custom_textobjects = {
        -- f => treesitter function
        f = require('mini.ai').gen_spec.treesitter { a = '@function.outer', i = '@function.inner' },
      },
      mappings = {
        around_next = 'aN',
        inside_next = 'iN',
        around_last = 'aL',
        inside_last = 'iL',
      },
    }

    -- Add/delete/replace surroundings (brackets, quotes, etc.)
    require('mini.surround').setup {
      -- Use gz* to deconflict with leap
      mappings = {
        add = 'gza',
        delete = 'gzd',
        find = 'gzf',
        find_left = 'gzF',
        highlight = 'gzh',
        replace = 'gzr',
      },
    }

    -- Alt-h/j/k/l to move line or selection
    require('mini.move').setup()

    -- Auto-close brackets and quotes as you type
    require('mini.pairs').setup()

    -- gc{motion} toggles comments; gcc: line; gc in visual;
    -- gc as textobject (dgc deletes a comment block)
    require('mini.comment').setup()

    -- gS toggles between f(a, b, c) on one line and one argument per line
    require('mini.splitjoin').setup()

    -- Highlight TODO/FIXME/HACK/NOTE keywords and #rrggbb colors
    local hi = require 'mini.hipatterns'
    local function kw(word) return '%f[%w]()' .. word .. '()%f[%W]' end
    hi.setup {
      highlighters = {
        fixme = { pattern = kw 'FIXME', group = 'MiniHipatternsFixme' },
        hack = { pattern = kw 'HACK', group = 'MiniHipatternsHack' },
        -- Skip TODO in org
        todo = {
          pattern = function(buf) return vim.bo[buf].filetype ~= 'org' and kw 'TODO' or nil end,
          group = 'MiniHipatternsTodo',
        },
        note = { pattern = kw 'NOTE', group = 'MiniHipatternsNote' },
        hex_color = hi.gen_highlighter.hex_color(),
      },
    }

    -- Use `go` to open URL/file under cursor (`gx` becomes exchange below)
    for _, mode in ipairs { 'n', 'x' } do
      local gx = vim.fn.maparg('gx', mode, false, true)
      vim.keymap.set(mode, 'go', gx.callback, { desc = gx.desc })
    end

    -- gr{motion} replaces text with a register; grr: line.
    -- gx{motion} twice exchanges the two texts; gxx: line.
    -- g={motion} replaces Lua code with its result (2 + 3 * 4 -> 14); g==: line.
    require('mini.operators').setup {
      replace = { prefix = 'gr' },
      evaluate = { prefix = 'g=' },
      exchange = { prefix = 'gx' },
      multiply = { prefix = '' }, -- unused
      sort = { prefix = '' }, -- unused
    }
    vim.keymap.del({ 'n', 'x' }, 'gX') -- we use `go` instead

    vim.keymap.set({ 'n', 'i' }, '<M-z>', function() require('util.zoom').toggle_zoom() end, { desc = 'Toggle zoom' })
  end,
}
