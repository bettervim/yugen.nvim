-- Update the table that lualine loaded, including references held by aliases.
return function(p, theme)
  for _, mode in ipairs({ 'normal', 'insert', 'visual', 'replace', 'command' }) do
    theme[mode] = {
      a = { fg = p.color800, bg = p.color100, gui = 'bold' },
      b = { fg = p.color100, bg = p.color600 },
    }
  end
  theme.normal.c = { fg = p.color400, bg = p.none }
  theme.inactive = {
    a = { fg = p.color400, bg = p.color700, gui = 'bold' },
    b = { fg = p.color400, bg = p.color700 },
    c = { fg = p.color400, bg = p.none },
  }
  return theme
end
