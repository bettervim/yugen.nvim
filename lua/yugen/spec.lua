local M = {}

-- Maps palette colours to the syntax roles the theme uses.
function M.get(p)
  return {
    syntax = {
      type = p.color300,
      constructor = p.color500,
      keyword = p.color400,
      -- `function` and `return`
      keyword_flow = p.color300,
    },
  }
end

return M
