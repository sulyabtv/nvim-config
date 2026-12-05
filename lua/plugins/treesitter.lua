return {
  'nvim-treesitter/nvim-treesitter',
  version = 'main',
  build = ':TSUpdate',
  config = function()
    -- Ensure basic parsers are installed
    local parsers = {
      'bash',
      'c',
      'cpp',
      'diff',
      'html',
      'json',
      'latex',
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'python',
      'query',
      'regex',
      'rust',
      'toml',
      'vim',
      'vimdoc',
      'yaml',
    }
    require('nvim-treesitter').install(parsers)

    -- Do *not* use treesitter for the following languages
    local overrides = {
      'org',
    }

    ---@param buf integer
    ---@param language string
    local function treesitter_try_attach(buf, language)
      -- Check if the buffer is valid (might not be after install completes)
      if not vim.api.nvim_buf_is_valid(buf) then return end

      -- Check if a parser exists and load it
      if not vim.treesitter.language.add(language) then return end

      -- Enable syntax highlighting and other treesitter features
      vim.treesitter.start(buf, language)

      -- Enable treesitter based folds on every window showing this buffer.
      for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        vim.wo[win][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
        vim.wo[win][0].foldmethod = 'expr'
      end

      -- Check if treesitter indentation is available for this language, and if so enable it
      -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
      local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

      -- Enable treesitter based indentation
      if has_indent_query then vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
    end

    local available_parsers = require('nvim-treesitter').get_available()
    vim.api.nvim_create_autocmd('FileType', {
      callback = function(args)
        local buf, filetype = args.buf, args.match

        local language = vim.treesitter.language.get_lang(filetype)
        if not language then return end

        -- If this is an overridden language, do nothing
        if vim.tbl_contains(overrides, language) then return end

        local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

        if vim.tbl_contains(installed_parsers, language) then
          -- Enable the parser if it is already installed
          treesitter_try_attach(buf, language)
        elseif vim.tbl_contains(available_parsers, language) then
          -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
          require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
        else
          -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
          treesitter_try_attach(buf, language)
        end
      end,
    })

    -- use M-o to incrementally select outer treesitter node
    vim.keymap.set({ 'n', 'x', 'o' }, '<M-o>', function()
      if vim.treesitter.get_parser(nil, nil, { error = false }) then
        require('vim.treesitter._select').select_parent(vim.v.count1)
      else
        vim.lsp.buf.selection_range(vim.v.count1)
      end
    end, { desc = 'Incremental select parent node' })

    -- use M-i to incrementally select inner treesitter node
    vim.keymap.set({ 'n', 'x', 'o' }, '<M-i>', function()
      if vim.treesitter.get_parser(nil, nil, { error = false }) then
        require('vim.treesitter._select').select_child(vim.v.count1)
      else
        vim.lsp.buf.selection_range(-vim.v.count1)
      end
    end, { desc = 'Incremental select child node' })
  end,
}
