return {
  'lervag/vimtex',
  ft = { 'tex', 'bib' },
  init = function()
    -- Let treesitter win over vimtex
    vim.g.vimtex_syntax_enabled = 0
    vim.g.vimtex_syntax_conceal_disable = 1
    -- Do not automatically open the quickfix window
    vim.g.vimtex_quickfix_mode = 0

    vim.g.vimtex_toc_config = {
      layers = { 'content' },
      tocdepth = 2,
      show_help = 0,
      show_numbers = 1,
      split_width = 40,
    }

    if vim.env.SSH_CONNECTION ~= nil then
      -- Use sshfs maybe
      vim.g.vimtex_view_enabled = 0
    elseif vim.fn.has 'mac' == 1 then
      vim.g.vimtex_view_method = 'skim'
    else
      vim.g.vimtex_view_method = 'zathura_simple'
    end
  end,
}
