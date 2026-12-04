vim.pack.add { 'https://github.com/rmagatti/auto-session' }

-- Save tab names as extra commands that auto-session replays
-- after the tabs have been recreated.
local function save_tab_names()
  local cmds = {}
  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local ok, name = pcall(vim.api.nvim_tabpage_get_var, tab, 'tabname')
    if ok and name ~= '' then
      cmds[#cmds + 1] = ('lua pcall(vim.api.nvim_tabpage_set_var, vim.api.nvim_list_tabpages()[%d], "tabname", %s)'):format(i, vim.json.encode(name))
    end
  end
  return cmds
end

require('auto-session').setup {
  pre_save_cmds = { 'ScopeSaveState' },
  save_extra_cmds = { save_tab_names },
  post_restore_cmds = { 'ScopeLoadState', function() Snacks.explorer.open { focus = false } end },
}

vim.keymap.set('n', '<leader>sr', '<cmd>AutoSession search<cr>', { desc = 'Search sessions' })
vim.keymap.set('n', '<leader>ss', '<cmd>AutoSession save<cr>', { desc = 'Save session' })
vim.keymap.set('n', '<leader>sa', '<cmd>AutoSession toggle<cr>', { desc = 'Toggle autosave' })
