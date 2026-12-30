# Working on Yugen

Edit [dark.json](../palette/dark.json) or [light.json](../palette/light.json). Each file defines named colors, semantic roles and the 16 ANSI slots. Both use the same [schema](../palette/schema.json). Keep application-specific behavior in the renderer. For instance, Neovim Dark preserves its historical terminal palette and Omarchy derives several slots from UI colors.

## Generate and test

Use Python 3.11 or later in a virtual environment. Run these commands from the repository root.

```sh
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install -r requirements-dev.txt
python3 scripts/generate.py
python3 scripts/validate.py
nvim --headless -u NONE -i NONE -n -c 'luafile tests/theme.lua'
```

Commit the JSON change together with its generated Lua and terminal files. Validation checks the data, contrast and generated output. The contrast test records the exceptions for the original Dark greys.

Use `tests/nvim/sumi.lua` with the same Neovim command to check rendered TypeScript and TSX cells. This test needs both parsers and highlight queries in the Neovim data directory. Set `YUGEN_TS_LSP` to the path of `typescript-language-server` to include semantic tokens.

On Linux, `bash tests/integration/ghostty.sh` checks named theme resolution in Ghostty. On Omarchy 4.0.3, `bash tests/integration/omarchy.sh` checks template output. Both use a temporary home directory. To check Rune manually, select each appearance with **Follow chrome**, then check a new pane, an existing pane and a reconnect.

## Packages

With the virtual environment active, run `bash scripts/package.sh` on Linux with GNU tar. The script validates the generated files before packaging. Verify the result with `(cd dist && sha256sum -c SHA256SUMS)`.

| Archive in dist/ | Contents | Extract into |
| --- | --- | --- |
| yugen-ghostty.tar.gz | Two extensionless theme files | ~/.config/ghostty/themes/ |
| yugen-rex-rune.tar.gz | Two native TOML files | ~/.config/rex-rune/themes/ |
| yugen-omarchy.tar.gz | Two directories with colors, wallpaper and preview | ~/.config/omarchy/themes/ |

For a first Omarchy install, check that both destination directories are free.

```sh
mkdir -p "$HOME/.config/omarchy/themes"
tar --keep-old-files -xzf dist/yugen-omarchy.tar.gz -C "$HOME/.config/omarchy/themes"
omarchy theme set yugen-dark
```

The Omarchy updater skips symlinks and extracted directories. Update the linked checkout or replace the extracted theme directories with a verified package. Keep personal modifications separate. To check the release layout without applying a theme to your desktop, run `bash tests/integration/omarchy.sh dist/yugen-omarchy.tar.gz`.

## Omarchy and Neovim

Omarchy 4.0.3 filters Lua files from themes installed through Git. These packages contain only colors and images. To use Yugen in Neovim, register the plugin once. In your existing theme loader, check the active name before reading the generated Neovim configuration.

```lua
local file = vim.fn.expand("~/.local/state/omarchy/current/theme.name")
if vim.fn.filereadable(file) == 1 then
  local name = vim.fn.readfile(file, "", 1)[1]
  if name == "yugen-dark" or name == "yugen-light" then
    vim.cmd.colorscheme(name)
    return
  end
end
-- Continue with the existing loader for all other themes.
```

Run this check at startup and when the active theme changes. Let the colorscheme set the background. With a transparent editor, the terminal supplies the visible background.
