return {
  'neovim/nvim-lspconfig',
  dependencies = {
    'mason-org/mason.nvim',
    'mason-org/mason-lspconfig.nvim',
    'WhoIsSethDaniel/mason-tool-installer.nvim',
  },
  config = function()
    -- Reference highlights and their removal when the client detaches
    local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = true })
    vim.api.nvim_create_autocmd('LspDetach', {
      group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
      callback = function(event)
        vim.lsp.util.buf_clear_references(event.buf)
        vim.api.nvim_clear_autocmds { group = highlight_augroup, buffer = event.buf }
      end,
    })

    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buf = event.buf, desc = desc })
        end

        local client = vim.lsp.get_client_by_id(event.data.client_id)

        map('<leader>ln', vim.lsp.buf.rename, 'LSP rename')
        map('<leader>la', vim.lsp.buf.code_action, 'Code action', { 'n', 'x' })
        map('<leader>lx', vim.lsp.codelens.run, 'Run code lens')
        if client and client:supports_method('textDocument/inlayHint', event.buf) then
          map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, 'Toggle inlay hints')
        end

        -- Highlight references of the word under the cursor
        if client and client:supports_method('textDocument/documentHighlight', event.buf) then
          vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.document_highlight,
          })

          vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.clear_references,
          })
        end
      end,
    })

    -- Enable the following language servers
    ---@type table<string, vim.lsp.Config>
    local servers = {
      basedpyright = {
        settings = {
          basedpyright = {
            analysis = {
              typeCheckingMode = 'standard',
              diagnosticMode = 'openFilesOnly',
            },
          },
        },
      },
      rust_analyzer = {},
      marksman = {},
      texlab = {},
      bashls = {},

      -- Special Lua Config, as recommended by neovim help docs
      lua_ls = {
        on_init = function(client)
          client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

          if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
          end

          local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
          client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
            runtime = {
              version = 'LuaJIT',
            },
            workspace = {
              checkThirdParty = false,
              library = {
                vim.env.VIMRUNTIME,
              },
            },
          })
        end,
        settings = {
          Lua = {
            format = { enable = false }, -- Disable formatting (formatting is done by stylua)
            diagnostics = {
              disable = { 'missing-fields' },
            },
          },
        },
      },
    }

    -- Automatically install LSPs and related tools to stdpath for Neovim
    require('mason').setup {}

    -- Translates between nvim-lspconfig server names and mason.nvim package names (e.g. lua_ls <-> lua-language-server)
    require('mason-lspconfig').setup {
      automatic_enable = true, -- Enable servers installed manually through :Mason
    }
    -- Manually enable rust since we bypass Mason below
    vim.lsp.enable 'rust_analyzer'

    -- Auto-install the above servers and other Mason-provided tools
    -- EXCEPT rust, which should come through rustup
    local ensure_installed = vim.tbl_filter(function(name) return name ~= 'rust_analyzer' end, vim.tbl_keys(servers))
    vim.list_extend(ensure_installed, {
      'ruff',
      'prettier',
      'stylua',
      'markdownlint',
      'tex-fmt',
      'shfmt',
      'shellcheck',
      'bibtex-tidy',
    })

    require('mason-tool-installer').setup { ensure_installed = ensure_installed }

    for name, server in pairs(servers) do
      vim.lsp.config(name, server)
    end
  end,
}
