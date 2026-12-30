-- Run from the repository root with nvim --headless -u NONE -i NONE -n -c 'luafile tests/theme.lua'
vim.opt.rtp:prepend(vim.fn.getcwd())

local function check(name, field, expected)
  local actual = vim.api.nvim_get_hl(0, { name = name, link = field == 'link' })[field]
  assert(actual == expected, ('%s.%s expected %s, got %s'):format(name, field, expected, actual))
end

local function test()
  vim.cmd.colorscheme('yugen')
  local palette = require('yugen.palette')
  local function rgb(key)
    return tonumber(palette[key]:sub(2), 16)
  end

  check('PmenuSbar', 'bg', rgb('color700'))
  check('Character', 'fg', rgb('color200'))
  check('NvimTreeGitDeleted', 'fg', rgb('color200'))
  check('LspReferenceWrite', 'bg', rgb('color800'))
  for _, name in ipairs({ 'SpellCap', 'SpellRare' }) do
    check(name, 'sp', rgb('color300'))
    check(name, 'undercurl', true)
  end
  check('@constant', 'link', 'Constant')
  check('@operator', 'fg', rgb('color400'))
  check('BlinkCmpMenuSelection', 'link', 'PmenuSel')
  check('BlinkCmpLabelDeprecated', 'strikethrough', true)

  local inactive = require('lualine.themes.yugen').inactive
  for _, section in ipairs({ 'a', 'b', 'c' }) do
    assert(inactive[section].fg == palette.color400)
    assert(inactive[section].bg == (section == 'c' and palette.none or palette.color700))
  end
  for i = 0, 15 do
    local key = 'terminal_color_' .. i
    assert((vim.g[key] or ''):match('^#%x%x%x%x%x%x$'), key)
  end

  dofile('tests/nvim/variants.lua')(check)

  -- Give each role a distinct value to detect accidental palette lookups.
  require('yugen.spec').get = function()
    return { syntax = {
      type = '#111111', constructor = '#222222', keyword = '#333333', keyword_flow = '#444444',
    } }
  end
  vim.cmd.colorscheme('yugen')
  for _, name in ipairs({ 'Type', '@type', '@type.builtin' }) do
    check(name, 'fg', 0x111111)
  end
  check('@constructor', 'fg', 0x222222)
  for _, name in ipairs({
    'Keyword', '@keyword', '@keyword.operator', '@keyword.import.tsx', '@keyword.export.tsx',
    '@keyword.import.typescript', '@keyword.export.typescript',
  }) do
    check(name, 'fg', 0x333333)
  end
  check('@keyword.function', 'fg', 0x444444)
  check('@keyword.return', 'fg', 0x444444)
  check('CursorLineNr', 'fg', rgb('color300'))
  check('PmenuSel', 'bg', rgb('color400'))
  package.loaded['yugen.spec'] = nil

  local yugen = require('yugen')
  yugen.setup({
    groups = { git_delete = '#123456' },
    highlight_groups = {
      Normal = { fg = '#112233', bg = '#445566', style = 'bold' },
      PmenuSel = { bg = '#778899' },
    },
  })
  vim.cmd.colorscheme('yugen')
  check('Character', 'fg', 0x112233)
  check('Character', 'bold', nil)
  check('Character', 'bg', nil)
  check('BlinkCmpMenuSelection', 'bg', 0x778899)
  check('NvimTreeGitDeleted', 'fg', 0x123456)

  yugen.setup({ highlight_groups = { Character = { fg = '#abcdef' } } })
  vim.cmd.colorscheme('yugen')
  check('Character', 'fg', 0xabcdef)
end

local ok, err = xpcall(test, debug.traceback)
if not ok then
  print(err)
  vim.cmd('cquit 1')
end
print('Yugen tests passed')
vim.cmd('qa!')
