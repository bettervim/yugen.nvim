-- Run with installed TypeScript and TSX parsers and nvim-treesitter queries.
-- nvim --headless -u NONE -i NONE -n -c 'luafile tests/nvim/sumi.lua'
-- Set YUGEN_TS_LSP to the typescript-language-server executable to also test LSP.
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(vim.fn.stdpath('data') .. '/site')
vim.opt.rtp:prepend(root)
vim.opt.rtp:append(root .. '/after')

local function check(row, col, char, fg, italic)
  local cell = vim.api.nvim__inspect_cell(1, row, col)
  local attrs = cell[2]
  assert(cell[1] == char and attrs.foreground == fg and (attrs.italic or false) == italic,
    ('Unexpected cell at %d,%d %s'):format(row, col, vim.inspect(cell)))
end

local function check_language(lang, ft, extension)
  vim.cmd 'enew!'
  vim.cmd.colorscheme('yugen-sumi')
  local buf = vim.api.nvim_get_current_buf()
  vim.bo.filetype = ft
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
    'const Store = "a";',
    'const ACCESS_COOKIE = "b";',
    'export enum Role { Admin = "a" }',
    'const s: Role = Role.Admin;',
    'console.log(Store, ACCESS_COOKIE);',
  })
  vim.treesitter.get_parser(buf, lang):parse()
  vim.treesitter.start(buf, lang)
  assert(#vim.lsp.get_clients({ bufnr = buf }) == 0)
  vim.cmd 'redraw!'
  check(0, 6, 'S', 0x446688, false)
  check(1, 6, 'A', 0x336699, false)
  check(2, 12, 'R', 0xFAFAFA, true)
  check(3, 9, 'R', 0xFAFAFA, true)
  check(4, 19, 'A', 0x336699, false)

  if vim.env.YUGEN_TS_LSP then
    local tmp = vim.fn.tempname()
    vim.fn.mkdir(tmp, 'p')
    vim.api.nvim_buf_set_name(buf, tmp .. '/sumi.' .. extension)
    local id = assert(vim.lsp.start({
      name = 'ts_ls',
      cmd = { vim.env.YUGEN_TS_LSP, '--stdio' },
      root_dir = tmp,
    }))
    assert(vim.wait(10000, function()
      return #(vim.lsp.semantic_tokens.get_at_pos(buf, 4, 12) or {}) > 0
    end, 50), 'No TypeScript semantic tokens')
    vim.cmd 'redraw!'
    -- The server classifies both constants as readonly variables.
    check(0, 6, 'S', 0x446688, false)
    check(1, 6, 'A', 0x446688, false)
    check(2, 12, 'R', 0xFAFAFA, true)
    check(3, 9, 'R', 0xFAFAFA, true)
    check(4, 12, 'S', 0x446688, false)
    check(4, 19, 'A', 0x446688, false)
    vim.lsp.buf_detach_client(buf, id)
    vim.lsp.get_client_by_id(id):stop()
    vim.fn.delete(tmp, 'd')
  end

  -- Other schemes should see the normal ECMA stack on the same buffer.
  vim.cmd.colorscheme('default')
  vim.cmd 'highlight Type guifg=#112233 gui=italic'
  vim.cmd 'highlight! link @type Type'
  vim.cmd 'redraw!'
  check(0, 6, 'S', 0x112233, true)
end

local function test()
  -- Enable cell inspection before the first redraw.
  vim.api.nvim__inspect_cell(1, 0, 0)
  require('yugen').setup({
    highlight_groups = { Constant = { fg = '#336699' }, ['@variable'] = { fg = '#446688' } },
  })
  check_language('typescript', 'typescript', 'ts')
  check_language('tsx', 'typescriptreact', 'tsx')
end

local ok, err = xpcall(test, debug.traceback)
if not ok then
  print(err)
  vim.cmd('cquit 1')
end
print('Yugen Sumi tests passed')
vim.cmd('qa!')
