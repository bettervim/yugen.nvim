-- Keep the same public table across colorscheme changes. Never expose the
-- generated modules directly: plugins can edit the returned palette.
return vim.deepcopy(require('yugen.palettes.dark'))
