local M = {}

-- Maps palette colours to the syntax roles the theme uses. A variant overrides
-- these roles and nothing else, so the UI keeps Yugen's greys.
function M.get(p, variant)
  local spec = {
    syntax = {
      type = p.color300,
      constructor = p.color500,
      keyword = p.color400,
      -- `function` and `return`
      keyword_flow = p.color300,
    },
    styles = {
      -- style for types and constructors, e.g. 'italic'
      type = nil,
    },
  }

  return vim.tbl_deep_extend('force', spec, variant or {})
end

return M
