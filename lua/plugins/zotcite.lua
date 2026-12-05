return {
  -- My fork, until the PRs land upstream
  'sulyabtv/zotcite',
  version = 'sulyab-staging',
  ft = { 'org', 'tex', 'markdown', 'pandoc', 'quarto', 'rmd', 'rnoweb', 'typst', 'vimwiki' }, -- zotcite's own list
  config = function()
    require('zotcite').setup {
      zotero_sqlite_path = vim.fn.expand '~/syncthing/zotero/zotero.sqlite', -- zotcite doesn't expand ~
      key_type = 'better-bibtex',
      citation_template = '{author}_{title}_{Year}', -- only for items without a BBT key
      open_in_zotero = true,
    }

    local function ready()
      if require('zotcite.config').inited() then return true end
      vim.notify('zotcite: open an org or tex buffer first', vim.log.levels.WARN)
    end

    vim.keymap.set('n', '<leader>sz', function()
      if not ready() then return end
      require('zotcite.seek').refs('', function(ref)
        if not ref then return end
        local zotero_keys = require('zotcite.config').get_key_type(vim.api.nvim_get_current_buf()) == 'zotero'
        vim.api.nvim_put({ '@' .. (zotero_keys and ref.value.key or ref.value.cite) }, 'c', true, true)
        vim.schedule(require('zotcite.hl').citations)
      end)
    end, { desc = 'Zotero library' })

    local function on_key(cmd)
      return function()
        if ready() then vim.cmd(cmd .. ' ' .. require('zotcite.get').citation_key()) end
      end
    end

    vim.keymap.set('n', '<leader>zn', on_key 'Znote', { desc = 'Insert Zotero notes' })
    vim.keymap.set('n', '<leader>zh', on_key 'Zannotations', { desc = 'Insert Zotero highlights' })
    vim.keymap.set('n', '<leader>zH', on_key 'Zselectannotations', { desc = 'Pick Zotero highlights' })
  end,
}
