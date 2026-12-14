local utils = require 'yugen.utils'

local M = {}

local config = {
  bold_vert_split = false,
  -- 'default', a built-in variant ('suna', 'sumi') or a key of `variants`
  variant = 'default',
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
    panel = 'color800',
    border = 'color600',
    comment = 'color500',
    link = 'color200',
    punctuation = 'color500',

    error = 'error',
    hint = 'success',
    info = 'color200',
    warn = 'warning',

    git_add = 'color200',
    git_change = 'color600',
    git_delete = 'color200',
    git_dirty = 'color200',
    git_ignore = 'color600',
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
  opts = opts or {}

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

local function get_variant(name)
  if name == 'default' then
    return {}
  end

  if config.variants[name] then
    return config.variants[name]
  end

  local ok, variant = pcall(require, 'yugen.variants.' .. name)
  if ok then
    return variant
  end

  vim.notify(string.format("yugen: unknown variant '%s'", name), vim.log.levels.WARN)
  return nil
end

---@param variant? string 'default', 'suna', 'sumi' or a custom variant
function M.colorscheme(variant)
  local name = variant or config.variant
  local spec = get_variant(name)
  if spec == nil then
    name, spec = 'default', {}
  end

  if vim.g.colors_name then
    vim.cmd 'hi clear'
  end

  vim.opt.termguicolors = true
  vim.g.colors_name = name == 'default' and 'yugen' or 'yugen-' .. name

  local theme = require('yugen.theme').get(config, spec)

  for group, color in pairs(theme) do
    if config.highlight_groups[group] == nil then
      utils.highlight(group, color)
    end
  end

  for group, color in pairs(config.highlight_groups) do
    utils.highlight(group, color)
  end
end

return M
