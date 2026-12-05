return {
  'tiagovla/scope.nvim',
  config = function()
    require('scope').setup {}

    vim.keymap.set('n', '<leader>Tn', '<Cmd>tabnew<CR>', { desc = 'New tab' })
    vim.keymap.set('n', '<leader>Tm', '<Cmd>ScopeMoveBuf<CR>', { desc = 'Move buffer to tab' })
    vim.keymap.set('n', '<leader>Tc', '<Cmd>tabclose<CR>', { desc = 'Close tab' })
    vim.keymap.set('n', '<leader>Tr', function()
      vim.ui.input({ prompt = 'Tab name: ', default = vim.t.tabname }, function(name)
        -- Empty => clear the tab name
        if name then vim.cmd.LualineRenameTab(name ~= '' and name or nil) end
      end)
    end, { desc = 'Rename tab' })

    -- relative tab moves that wrap around
    local function tab_move(delta)
      local n = vim.fn.tabpagenr '$'
      vim.cmd.tabnext((vim.fn.tabpagenr() - 1 + delta) % n + 1)
    end
    vim.keymap.set('n', ']t', function() tab_move(vim.v.count1) end, { desc = 'Next tab' })
    vim.keymap.set('n', '[t', function() tab_move(-vim.v.count1) end, { desc = 'Prev tab' })
  end,
}
