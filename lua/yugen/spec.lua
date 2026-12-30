local M = {}

-- Each load owns its syntax and style tables, including the Classic defaults.
-- on_colors can edit them without changing the next load.
function M.get(p, style)
  return vim.tbl_deep_extend('force', {
    syntax = vim.deepcopy(p.syntax),
    styles = {},
  }, vim.deepcopy(style or {}))
end

return M
