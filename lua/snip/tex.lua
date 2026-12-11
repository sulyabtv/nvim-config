local ls = require 'luasnip'
local s = ls.snippet
local i = ls.insert_node
local t = ls.text_node

local cmds = {
  emph = 'emph',
  bf = 'textbf',
  it = 'textit',
  tt = 'texttt',
  sc = 'textsc',
  ul = 'underline',
}

local snips = {}
for trig, cmd in pairs(cmds) do
  table.insert(snips, s(trig, { t('\\' .. cmd .. '{'), i(1), t '}' }))
end
return snips
