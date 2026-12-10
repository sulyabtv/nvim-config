return {
  'folke/snacks.nvim',
  config = function()
    require('snacks').setup {
      animate = { enabled = true },
      bigfile = { enabled = true },
      bufdelete = { enabled = true },
      image = {
        enabled = true,
        doc = {
          enabled = true,
          inline = true, -- render directly in buffer
          float = true, -- fallback floating window if inline is disabled
        },
      },
      indent = { enabled = true },
      input = { enabled = true },
      lazygit = {
        enabled = true,
        configure = true,
        config = {
          os = {
            -- If called from within nvim, edit in the window lazygit was opened from
            -- Otherwise, plain nvim
            edit = [=[[ -z "$NVIM" ] && (nvim -- {{filename}}) || nvim --server "$NVIM" --remote-expr 'v:lua.LazygitEdit({{filename}})']=],
            editAtLine = [=[[ -z "$NVIM" ] && (nvim +{{line}} -- {{filename}}) || nvim --server "$NVIM" --remote-expr 'v:lua.LazygitEdit({{filename}}, {{line}})']=],
          },
        },
        theme = {
          activeBorderColor = { fg = 'Special' },
          inactiveBorderColor = { fg = 'NonText' },
          optionsTextColor = { fg = 'Field' },
        },
        win = { position = 'float', width = 0.9, height = 0.9 },
      },
      notifier = { enabled = true },
      picker = { enabled = false },
      quickfile = { enabled = true },
      rename = { enabled = true },
      scope = { enabled = true },
      terminal = { enabled = true, win = { position = 'float' } },
      toggle = { enabled = true },
      words = { enabled = true },
    }

    -- Helper: current file's dir, falling back to cwd
    local function file_dir()
      local f = vim.api.nvim_buf_get_name(0)
      if f == '' then return vim.fn.getcwd() end
      return vim.fs.dirname(f)
    end

    function _G.LazygitEdit(file, line)
      vim.schedule(function()
        if vim.bo.buftype == 'terminal' then vim.cmd.close() end
        vim.cmd.edit(file)
        if line then vim.cmd(tostring(line)) end
      end)
      return ''
    end
    vim.keymap.set('n', '<leader>gg', function() Snacks.lazygit.open { cwd = file_dir() } end, { desc = 'Lazygit' })
    vim.keymap.set('n', '<leader>glr', function() Snacks.lazygit.log { cwd = file_dir() } end, { desc = 'Lazygit Reflog' })
    vim.keymap.set('n', ']r', function() Snacks.words.jump(vim.v.count1) end, { desc = 'Next reference' })
    vim.keymap.set('n', '[r', function() Snacks.words.jump(-vim.v.count1) end, { desc = 'Prev reference' })
    vim.keymap.set('n', '<leader>hn', function() Snacks.notifier.show_history() end, { desc = 'Notification history' })
    vim.keymap.set('n', '<leader>xx', function() Snacks.bufdelete() end, { desc = 'Close current buffer' })
  end,
}
