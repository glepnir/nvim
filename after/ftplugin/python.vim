setl expandtab
setl autoindent
setl smartindent
setl smarttab
setl sw=4
setl softtabstop=4
setl tabstop=4

lua << EOF
local api = vim.api
local arg_kw = {
  ['if'] = true,
  elif = true,
  ['while'] = true,
  ['for'] = true,
  def = true,
  class = true,
  with = true,
  match = true,
  case = true,
}
local bare_kw = { ['else'] = true, try = true, finally = true }
local async_kw = { def = true, ['for'] = true, with = true }

vim.keymap.set('i',';', function()
  local col = api.nvim_win_get_cursor(0)[2]
  if col == 0 then
    return ';'
  end

  local line = api.nvim_get_current_line()
  if line:byte(col) == 58 or line:find('%S', col + 1) then
    return ';'
  end

  local kw, rest = line:match('^%s*(%a+)(.*)')
  if not kw then
    return ';'
  end

  if kw == 'async' then
    kw, rest = rest:match('^%s+(%a+)(.*)')
    if not kw or not async_kw[kw] then
      return ';'
    end
    local b = rest:byte(1)
    return (b == 32 or b == 40 or b == 9) and ':<CR>' or ';'
  end

  if bare_kw[kw] then
    return (rest == '' or not rest:find('%S')) and ':<CR>' or ';'
  end

  if kw == 'except' then
    local b = rest:byte(1)
    return (rest == '' or b == 32 or b == 40 or b == 9 or not rest:find('%S')) and ':<CR>'
      or ';'
  end

  if arg_kw[kw] then
    local b = rest:byte(1)
    -- 32=' ', 40='(', 9='\t'
    return (b == 32 or b == 40 or b == 9) and ':<CR>' or ';'
  end

  return ';'
end, { buffer = 0, expr = true })
EOF
