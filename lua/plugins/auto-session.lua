return {
  'rmagatti/auto-session',
  config = function()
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

    -- Do not restore buffers that were not shown in any window
    local function wipe_unloaded_buffers()
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if not vim.api.nvim_buf_is_loaded(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
      end
    end

    require('auto-session').setup {
      pre_save_cmds = { 'ScopeSaveState' },
      save_extra_cmds = { save_tab_names },
      post_restore_cmds = { 'ScopeLoadState', wipe_unloaded_buffers },
    }

    vim.keymap.set('n', '<leader>Sr', '<cmd>AutoSession search<cr>', { desc = 'Restore a session' })
    vim.keymap.set('n', '<leader>Ss', '<cmd>AutoSession save<cr>', { desc = 'Save session' })
    vim.keymap.set('n', '<leader>ta', '<cmd>AutoSession toggle<cr>', { desc = 'Toggle session autosave' })
  end,
}
