-- Called from tests/theme.lua with the default scheme already loaded.
return function(check)
  local yugen = require 'yugen'
  local palette = require 'yugen.palette'
  local lualine = require 'lualine.themes.yugen'
  local dark = vim.deepcopy(lualine)
  local highlights = vim.api.nvim_get_hl(0, {})
  local warnings = {}
  local notify = vim.notify
  vim.notify = function(msg, level)
    assert(level == vim.log.levels.WARN)
    warnings[#warnings + 1] = msg
  end

  local function load(name, background)
    vim.cmd.colorscheme(name)
    assert(vim.g.colors_name == name and vim.o.background == background, name)
    assert(require('yugen.palette') == palette)
    assert(require('lualine.themes.' .. name) == lualine)
  end

  local function check_ansi(expected)
    for i = 1, 16 do
      local key = 'terminal_color_' .. (i - 1)
      assert(vim.g[key] == expected[i], key)
    end
  end

  local legacy = {
    '#000000', '#FFBE89', '#696969', '#FFF2AF', '#696969', '#FFBE89', '#D4D4D4', '#FAFAFA',
    '#A9A9A9', '#A9A9A9', '#505050', '#A9A9A9', '#FFBE89', '#FFFF00', '#D4D4D4', '#FAFAFA',
  }
  check_ansi(legacy)
  load('yugen-light', 'light')
  check_ansi(require('yugen.palettes.light').ansi)
  assert(palette.primary == '#994D22')
  assert(lualine.normal.a.fg == '#FFF5E6' and lualine.inactive.a.bg == '#F7EBD9')
  check('Normal', 'bg', 0xFFF5E6)
  check('Normal', 'fg', 0x342D29)
  check('Cursor', 'bg', 0x241F1B)
  check('Cursor', 'fg', 0xFFF5E6)
  check('StatusLine', 'bg', 0xF7EBD9)
  check('Visual', 'bg', 0xEFE1CE)
  check('Visual', 'fg', 0x342D29)
  check('LspReferenceWrite', 'bg', 0xEFE1CE)
  check('PmenuSel', 'bg', 0xFFBE89)
  for _, name in ipairs({ 'GitSignsChange', 'NvimTreeGitIgnored', 'Comment',
    'CmpItemAbbrDeprecated', 'BlinkCmpLabelDeprecated' }) do
    check(name, 'fg', 0x726256)
  end
  check('Function', 'fg', 0x994D22)
  check('String', 'fg', 0x994D22)
  check('DiagnosticError', 'fg', 0xAA3939)
  check('DiagnosticHint', 'fg', 0x42664D)
  check('DiagnosticWarn', 'fg', 0x805900)
  check('Type', 'fg', 0x241F1B)
  check('@constructor', 'fg', 0x241F1B)
  check('Keyword', 'fg', 0x594C42)
  check('@keyword.return', 'fg', 0x594C42)

  load('yugen-dark', 'dark')
  check_ansi(legacy)
  assert(palette.primary == '#FFBE89')
  assert(vim.deep_equal(dark, lualine))
  assert(vim.deep_equal(highlights, vim.api.nvim_get_hl(0, {})))
  load('yugen-sumi', 'dark')
  check('Type', 'italic', true)
  check('@constructor', 'italic', true)
  check('Keyword', 'fg', 0x8A8A8A)
  check('@keyword.return', 'fg', 0xA9A9A9)
  check('@lsp.type.variable.typescript', 'nocombine', true)
  check('@lsp.type.variable', 'link', '@variable')
  check('@constant', 'link', 'Constant')
  load('yugen-suna', 'dark')
  check('Type', 'italic', nil)
  check('Type', 'fg', 0xC6B693)
  check('Keyword', 'fg', 0x9D7F6E)
  check('@lsp.type.variable.typescript', 'nocombine', nil)
  load('yugen', 'dark')
  -- :highlight clear retains the names of Sumi's groups, without attributes.
  local restored = vim.api.nvim_get_hl(0, {})
  for name, value in pairs(restored) do
    if not highlights[name] then
      assert(not next(value), name)
      restored[name] = nil
    end
  end
  assert(vim.deep_equal(highlights, restored))

  yugen.setup({ variant = 'light', syntax_style = 'sumi' })
  load('yugen', 'light')
  assert(#warnings == 1 and warnings[1]:find('sumi'))
  check('Type', 'italic', nil)
  check('Type', 'fg', 0x241F1B)
  load('yugen-dark', 'dark')
  check('Type', 'italic', true)
  yugen.setup({ syntax_style = 'unknown' })
  load('yugen', 'light')
  assert(#warnings == 2 and warnings[2]:find('unknown'))
  check('Type', 'fg', 0x241F1B)
  yugen.setup({ dark_variant = 'main', syntax_style = 'classic' })
  load('yugen', 'dark')
  yugen.setup({ variant = 'suna' })
  load('yugen', 'dark')
  check('Type', 'fg', 0xC6B693)

  local mine = { syntax = { keyword = '#123456' }, styles = { type = 'bold,italic' } }
  yugen.setup({
    variant = 'mine',
    variants = { mine = mine },
    on_colors = function(spec)
      spec.syntax.keyword_flow = spec.syntax.keyword
    end,
  })
  load('yugen', 'dark')
  load(vim.g.colors_name, 'dark')
  check('Type', 'bold', true)
  check('Type', 'italic', true)
  check('@keyword.return', 'fg', 0x123456)
  assert(not mine.syntax.keyword_flow)
  vim.o.background = 'light'
  assert(vim.g.colors_name == 'yugen')
  load(vim.g.colors_name, 'dark')
  yugen.setup({ disable_italics = true })
  load('yugen', 'dark')
  check('Type', 'bold', true)
  check('Type', 'italic', nil)
  check('@constructor', 'italic', nil)
  check('@constructor', 'bold', true)

  local before = vim.api.nvim_get_hl(0, {})
  for _, callback in ipairs({
    function() error('bad callback') end,
    function(spec) spec.syntax.keyword = '#invalid' end,
    function(spec) spec.syntax.type = nil end,
    function(spec) spec.styles.type = 'invalid' end,
  }) do
    yugen.setup({ on_colors = callback })
    assert(not pcall(vim.cmd.colorscheme, 'yugen-light'))
    assert(vim.g.colors_name == 'yugen' and vim.o.background == 'dark')
    assert(vim.deep_equal(before, vim.api.nvim_get_hl(0, {})))
    assert(vim.deep_equal(dark, lualine) and palette.primary == '#FFBE89')
    check_ansi(legacy)
  end
  assert(#warnings == 2)
  vim.notify = notify

  yugen.setup({
    syntax_style = 'classic', disable_italics = false, on_colors = function() end,
    transparent = true, transparent_statusline = true,
    groups = { error = 'primary' }, highlight_groups = { Search = { bg = 'color700' } },
  })
  load('yugen-light', 'light')
  check('DiagnosticError', 'fg', 0x994D22)
  check('Search', 'bg', 0xF7EBD9)
  check('Normal', 'bg', nil)
  check('NormalNC', 'bg', nil)
  check('StatusLine', 'bg', nil)
  yugen.setup({ transparent = false, transparent_statusline = false })
  load('yugen', 'dark')
  check('Search', 'bg', 0x151515)
end
