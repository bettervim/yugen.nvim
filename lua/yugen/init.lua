local utils = require 'yugen.utils'

local M = {}

local config = {
  bold_vert_split = false,
  variant = 'dark',
  syntax_style = 'classic',
  -- custom variants, e.g. { mine = { syntax = { type = '#C6B693' } } }
  -- see lua/yugen/spec.lua for the roles a variant can change
  variants = {},
  -- called with the spec before the highlights are set, to change any role
  on_colors = function(spec) end,
  transparent = false,
  transparent_statusline = false,
  disable_italics = false,
  dim_nc_background = false,

  groups = {
    background = 'color800',
    panel = 'panel',
    border = 'color600',
    comment = 'color500',
    link = 'color200',
    punctuation = 'color500',

    error = 'error',
    hint = 'success',
    info = 'color200',
    warn = 'warning',

    git_add = 'color200',
    git_delete = 'color200',
    git_dirty = 'color200',
    git_merge = 'color200',
    git_rename = 'color200',
    git_stage = 'color200',
    git_text = 'color200',

    headings = {
      h1 = 'color400',
      h2 = 'color400',
      h3 = 'color400',
      h4 = 'color400',
      h5 = 'color400',
      h6 = 'color400',
    },
  },
  highlight_groups = {},
}

function M.setup(opts)
  opts = vim.deepcopy(opts or {})
  -- In the original variants preview, variant selected a Dark syntax style.
  if opts.variant and opts.variant ~= 'dark' and opts.variant ~= 'light' then
    local name = opts.variant
    if name == 'default' or name == 'main' then
      name = 'classic'
    end
    opts.syntax_style = opts.syntax_style or name
    opts.variant = 'dark'
  elseif opts.variant == nil and opts.dark_variant == 'main' then
    opts.variant = 'dark'
  end

  if opts.groups and type(opts.groups.headings) == 'string' then
    opts.groups.headings = {
      h1 = opts.groups.headings,
      h2 = opts.groups.headings,
      h3 = opts.groups.headings,
      h4 = opts.groups.headings,
      h5 = opts.groups.headings,
      h6 = opts.groups.headings,
    }
  end

  config = vim.tbl_deep_extend('force', config, opts)
end

local function get_style(appearance, style)
  if style == 'classic' then
    return {}
  end
  if style == 'suna' or style == 'sumi' then
    if appearance == 'dark' then
      return require('yugen.variants.' .. style)
    end
    vim.notify(('yugen: %s is only available in Dark, using Classic'):format(style), vim.log.levels.WARN)
  elseif config.variants[style] then
    return config.variants[style]
  else
    vim.notify(("yugen: unknown syntax style '%s', using Classic"):format(style), vim.log.levels.WARN)
  end
  return {}
end

local function select_theme(entry)
  if entry == 'dark' or entry == 'light' then
    return entry, config.syntax_style, 'yugen-' .. entry
  elseif entry == 'suna' or entry == 'sumi' then
    return 'dark', entry, 'yugen-' .. entry
  end
  return config.variant, entry or config.syntax_style, 'yugen'
end

-- Dark predates the cross-platform terminal palette. Preserve :terminal colors
-- for users of the original scheme and its two syntax styles.
local function legacy_ansi(p)
  return {
    p.color800, p.primary, p.color400, p.warning, p.color400, p.primary, p.color200, p.color100,
    p.color300, p.color300, p.color500, p.color300, p.primary, p.placeholder, p.color200, p.color100,
  }
end

local active
function M.colorscheme(entry)
  local appearance, style, name = select_theme(entry)
  local p = vim.deepcopy(require('yugen.palettes.' .. appearance))
  if appearance == 'dark' then
    p.ansi = legacy_ansi(p)
  end
  local theme = require('yugen.theme').get(config, get_style(appearance, style), p, appearance)
  local commands = {}
  for group, color in pairs(vim.tbl_extend('force', theme, config.highlight_groups)) do
    commands[#commands + 1] = utils.highlight_command(group, color, p)
  end

  -- Keep the previous scheme intact until the callback and validation succeed.
  -- Unset the name before changing background to avoid reloading the old theme.
  local previous = vim.g.colors_name
  vim.g.colors_name = nil
  -- With :set background, Neovim reloads the current file and drops
  -- g:colors_name if that file tries to undo the option change.
  if not (previous == name and active == appearance and vim.o.background ~= appearance) then
    vim.o.background = appearance
    active = appearance
  else
    active = nil
  end
  if previous then
    vim.cmd 'hi clear'
  end
  vim.o.termguicolors = true
  vim.g.colors_name = name

  local palette = require 'yugen.palette'
  for key, value in pairs(p) do
    palette[key] = value
  end
  if package.loaded['lualine.themes.yugen'] then
    require('yugen.lualine')(palette, package.loaded['lualine.themes.yugen'])
  end
  for i, color in ipairs(p.ansi) do
    vim.g['terminal_color_' .. (i - 1)] = color
  end
  for _, command in ipairs(commands) do
    vim.cmd(command)
  end
end

return M
