return {
  'Aasim-A/scrollEOF.nvim',
  config = function()
    -- Configure scrolloff here because this plugin relies on the scrolloff value
    -- at plugin initialization
    vim.o.scrolloff = 10

    require('scrollEOF').setup {
      -- Keep scrolloff active in insert mode as well
      insert_mode = true,
    }

    -- Hack to make scrollEOF work cleanly with Telescope and session restore
    vim.api.nvim_clear_autocmds { group = 'ScrollEOF', event = { 'WinResized', 'WinEnter' } }
    local function cap_scrolloff(ev)
      if vim.g.SessionLoad then return end
      local wins
      if ev and ev.event == 'WinResized' then
        wins = vim.v.event.windows
      elseif ev and ev.event == 'SessionLoadPost' then
        wins = vim.api.nvim_list_wins()
      else
        wins = { vim.api.nvim_get_current_win() }
      end
      for _, win in ipairs(wins) do
        if vim.api.nvim_win_is_valid(win) then
          local height = vim.fn.winheight(win)
          local half = math.floor(height / 2)
          local so = vim.go.scrolloff
          if so >= half then so = (height % 2 == 0 and half > 0) and half - 1 or half end
          vim.wo[win].scrolloff = so
        end
      end
    end
    vim.api.nvim_create_autocmd({ 'WinResized', 'WinEnter', 'SessionLoadPost' }, {
      group = vim.api.nvim_create_augroup('scrolleof-cap-scrolloff', { clear = true }),
      callback = cap_scrolloff,
    })
    cap_scrolloff()
  end,
}
