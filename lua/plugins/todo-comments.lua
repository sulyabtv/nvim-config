return {
  'folke/todo-comments.nvim',
  config = function()
    require('todo-comments').setup {
      signs = false,
      pattern = [[\b(KEYWORDS)\b]],
    }
  end,
}
