-- Zoom the current buffer into a centered float over a solid backdrop
-- that hides the rest of the layout, except the statusline.
-- Used by mini.lua (<M-z>) and the winbar button in lualine.lua.
local function zoom_geometry()
  local width = math.min(105, vim.o.columns)
  local height = vim.o.lines - vim.o.cmdheight - (vim.o.laststatus == 0 and 0 or 1)
  return width, height, math.floor((vim.o.columns - width) / 2)
end
local zoom_win

-- lualine never refreshes floating windows, so the zoom float evaluates its winbar live
local function set_zoom_winbar()
  if zoom_win and vim.api.nvim_win_is_valid(zoom_win) then vim.wo[zoom_win].winbar = "%{%v:lua.require'util.zoom'.zoom_winbar()%}" end
end

-- `win` (optional) is zoomed instead of the current window
-- used by the winbar button in lualine.lua and <M-z> in mini.lua
local function toggle_zoom(win)
  if win and win ~= 0 and vim.api.nvim_win_is_valid(win) then vim.api.nvim_set_current_win(win) end
  local width, height, col = zoom_geometry()
  vim.g.zoomed = true -- before the float opens, so its winbar renders the minimize glyph
  -- low zindex: previews, hover, pickers etc. must stack on top
  local zoomed = require('mini.misc').zoom(0, {
    width = width,
    height = height,
    col = col,
    border = 'none',
    title = '',
    zindex = 20,
  })
  if not zoomed then
    vim.g.zoomed = nil
    return
  end
  zoom_win = vim.api.nvim_get_current_win()
  set_zoom_winbar()
  vim.wo[zoom_win].winhighlight = 'NormalFloat:Normal'
  local backdrop = vim.api.nvim_open_win(vim.api.nvim_create_buf(false, true), false, {
    relative = 'editor',
    row = 0,
    col = 0,
    width = vim.o.columns,
    height = height,
    style = 'minimal',
    border = 'none', -- 'winborder' would frame it
    focusable = false,
    zindex = 10, -- below the zoom float
  })
  vim.wo[backdrop].winhighlight = 'NormalFloat:Normal'
  local grp = vim.api.nvim_create_augroup('zoom-backdrop', { clear = true })
  vim.api.nvim_create_autocmd('WinClosed', {
    group = grp,
    pattern = tostring(zoom_win),
    once = true,
    callback = function()
      vim.g.zoomed = nil
      zoom_win = nil
      pcall(vim.api.nvim_win_close, backdrop, true)
    end,
  })
  vim.api.nvim_create_autocmd('VimResized', {
    group = grp,
    callback = function()
      if not vim.api.nvim_win_is_valid(backdrop) then return true end
      local w, h, c = zoom_geometry()
      vim.api.nvim_win_set_config(backdrop, {
        relative = 'editor',
        row = 0,
        col = 0,
        width = vim.o.columns,
        height = h,
      })
      vim.api.nvim_win_set_config(zoom_win, {
        relative = 'editor',
        row = 0,
        col = c,
        width = w,
        height = h,
      })
    end,
  })
end

local function zoom_winbar()
  local ok, bar = pcall(require('lualine').winbar, true)
  return ok and bar or ''
end

return { toggle_zoom = toggle_zoom, zoom_winbar = zoom_winbar, set_zoom_winbar = set_zoom_winbar }
