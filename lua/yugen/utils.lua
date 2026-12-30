local utils = {}

local function byte(value, offset)
  return bit.band(bit.rshift(value, offset), 0xFF)
end

local function rgb(color)
  color = vim.api.nvim_get_color_by_name(color)

  if color == -1 then
    color = vim.opt.background:get() == 'dark' and 000 or 255255255
  end

  return { byte(color, 16), byte(color, 8), byte(color, 0) }
end

local function parse_color(color, palette)
  palette = palette or require 'yugen.palette'
  local value = palette[color:lower()] or color
  if value:lower() == 'none' then
    return 'NONE'
  end
  if value:match('^#%x%x%x%x%x%x$') then
    return value
  end
  local code = vim.api.nvim_get_color_by_name(value)
  assert(code >= 0, 'yugen: invalid color ' .. value)
  return string.format('#%06X', code)
end

---@param fg string foreground color
---@param bg string background color
---@param alpha number number between 0 (background) and 1 (foreground)
utils.blend = function(fg, bg, alpha)
  fg = rgb(parse_color(fg))
  bg = rgb(parse_color(bg))

  local function blend_channel(i)
    local ret = (alpha * fg[i] + ((1 - alpha) * bg[i]))
    return math.floor(math.min(math.max(0, ret), 255) + 0.5)
  end

  return string.format('#%02X%02X%02X', blend_channel(1), blend_channel(2), blend_channel(3))
end

local attributes = {
  bold = true, italic = true, reverse = true, inverse = true, standout = true, none = true,
  underline = true, undercurl = true, underdouble = true, underdotted = true, underdashed = true,
  strikethrough = true, nocombine = true,
}

-- Keep :highlight semantics, including the default terminal attributes.
function utils.highlight_command(group, color, p)
  assert(group:match('^[@%w_.-]+$'), 'yugen: invalid highlight group ' .. group)
  if color.link then
    assert(color.link:match('^[@%w_.-]+$'), 'yugen: invalid highlight link ' .. color.link)
  end
  local style = color.style or 'NONE'
  for attribute in (style .. ','):gmatch('([^,]*),') do
    assert(attributes[attribute:lower()], 'yugen: invalid attribute ' .. attribute)
  end
  local fg = color.fg and parse_color(color.fg, p) or 'NONE'
  local bg = color.bg and parse_color(color.bg, p) or 'NONE'
  local sp = color.sp and ' guisp=' .. parse_color(color.sp, p) or ''
  local command = ('highlight %s gui=%s guifg=%s guibg=%s%s'):format(group, style, fg, bg, sp)
  if color.link then
    command = command .. ('\nhighlight! link %s %s'):format(group, color.link)
  end
  return command
end

function utils.highlight(group, color)
  vim.cmd(utils.highlight_command(group, color))
end

return utils
