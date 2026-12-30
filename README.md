<p align="center"><img src="./_assets/brand/header.png" width="900" alt="yugen — a copper sun over misty mountains and a lake"></p>

<p align="center">
  <a href="#neovim">Neovim</a> · <a href="#rex-rune">Rex Rune</a> · <a href="#ghostty">Ghostty</a> · <a href="#omarchy">Omarchy</a>
</p>

Yugen pairs peach with black in Dark and copper with cream in Light.

| Dark | Light |
| --- | --- |
| ![Dark with TypeScript](./_assets/editor/dark.png) | ![Light with TypeScript](./_assets/editor/light.png) |

## Neovim

If you already use `bettervim/yugen.nvim`, keep your plugin spec. The default is still Dark with Classic syntax.

For [lazy.nvim](https://lazy.folke.io/spec), add this spec and run `:Lazy sync`.

```lua
{
  "bettervim/yugen.nvim",
  config = function()
    vim.cmd.colorscheme("yugen")
  end,
}
```

Try `:colorscheme yugen-light` and `:colorscheme yugen-dark` in the same session. Use these commands to switch palettes. Changing `'background'` alone does not select a Yugen palette.

To start in Light, put these lines inside the config function.

```lua
require("yugen").setup({ variant = "light" })
vim.cmd.colorscheme("yugen")
```

### Syntax styles

Suna and Sumi change how the editor highlights types, constructors and keywords. Both keep the original Dark background, UI and diagnostics.

| Suna · 砂 · sand | Sumi · 墨 · ink |
| --- | --- |
| ![Suna with TypeScript](./_assets/editor/suna.png) | ![Sumi with TypeScript](./_assets/editor/sumi.png) |

| Command | Appearance | Types | Keywords |
| --- | --- | --- | --- |
| `:colorscheme yugen` | Configured appearance and style | Classic by default | Classic by default |
| `:colorscheme yugen-dark` | Dark | `#A9A9A9` in Classic | `#696969` in Classic |
| `:colorscheme yugen-light` | Light | `#241F1B` | `#594C42` |
| `:colorscheme yugen-suna` | Dark | `#C6B693` | `#9D7F6E` |
| `:colorscheme yugen-sumi` | Dark | Italic `#FAFAFA` | `#8A8A8A`, with `function` and `return` in `#A9A9A9` |

```lua
require("yugen").setup({
  variant = "dark",
  syntax_style = "suna",
})
vim.cmd.colorscheme("yugen")
```

The explicit Dark and Light commands keep your configured style when supported. Selecting Suna or Sumi with Light warns and uses Classic on cream. In TypeScript, PascalCase references can still look like types without LSP semantic tokens.

### Custom colors

Define a style in `variants` and select it with `syntax_style`. The [syntax spec](./lua/yugen/spec.lua) runs before your `on_colors` callback. Use `highlight_groups` for final overrides.

```lua
require("yugen").setup({
  syntax_style = "mine",
  variants = {
    mine = {
      syntax = { keyword = "#8A8A8A" },
      styles = { type = "italic" },
    },
  },
  on_colors = function(spec)
    spec.syntax.keyword_flow = spec.syntax.keyword
  end,
})
vim.cmd.colorscheme("yugen")
```

Reload with `:colorscheme yugen`. Custom styles share this entry point. The original `dark_variant = "main"` setting still works. The preview syntax `variant = "suna"` also works.

`require("yugen.palette")` exposes the active palette, including `color100` through `color800` and `primary`. The lualine theme is `yugen`. Dark keeps its original Neovim terminal colors. New terminal themes use a broader ANSI palette so command output can distinguish red, green and blue.

## Ghostty

From the repository root, copy both [standalone themes](./ports/ghostty/) into Ghostty's theme directory.

```sh
themes="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/themes"
mkdir -p "$themes"
cp -i "ports/ghostty/Yugen Dark" "ports/ghostty/Yugen Light" "$themes/"
```

Set this line in your Ghostty configuration to follow the system appearance.

```ini
theme = light:Yugen Light,dark:Yugen Dark
```

For a fixed appearance, use `theme = Yugen Dark` or `theme = Yugen Light`. Reload the configuration. Run `ghostty +validate-config` and inspect `ghostty +show-config`. Explicit color settings can override a [Ghostty theme](https://ghostty.org/docs/features/theme). Check for a generated Omarchy include if the colors differ.

## Rex Rune

Copy the two [native TOML files](./ports/rex-rune/) into the `themes` directory beside the active `workspace.json`. These commands use the default location on Linux.

```sh
themes="${XDG_CONFIG_HOME:-$HOME/.config}/rex-rune/themes"
mkdir -p "$themes"
cp -i ports/rex-rune/yugen-dark.toml ports/rex-rune/yugen-light.toml "$themes/"
```

Reopen **Settings → Interface → Appearance** and select **Yugen Dark** or **Yugen Light**. To switch automatically, enable **Match system appearance** and choose both slots. Select **Follow chrome** for the terminal. [Rex Rune](https://github.com/shuv1337/rex-rune/blob/a44db8e/docs/configuration.md#themes) stores these choices as `custom:yugen-dark` and `custom:yugen-light`.

## Omarchy

| Dark | Light |
| --- | --- |
| ![Dark desktop mockup](./ports/omarchy/yugen-dark/preview.png) | ![Light desktop mockup](./ports/omarchy/yugen-light/preview.png) |

Each directory under [ports/omarchy](./ports/omarchy/) is a complete theme. The previews illustrate the palette and wallpaper. From the repository root, link both directories to try a checkout on Linux. Use unused destination names.

```sh
themes="$HOME/.config/omarchy/themes"
mkdir -p "$themes"
ln -sT "$PWD/ports/omarchy/yugen-dark" "$themes/yugen-dark"
ln -sT "$PWD/ports/omarchy/yugen-light" "$themes/yugen-light"
omarchy theme set yugen-light
```

Switch back with `omarchy theme set yugen-dark`. For a standalone installation, extract the [Omarchy archive](./docs/development.md#packages) into the same themes directory instead of creating links. The Git installer expects one theme at the repository root. Pointing it at this repository will not select either subdirectory.

Omarchy 4.0.3 generates an Aether configuration for Neovim from `colors.toml`. For the exact Yugen highlights, install the Neovim plugin and select the matching colorscheme in your editor configuration. [See the integration notes](./docs/development.md#omarchy-and-neovim).

## Development and credits

See [generation, validation and packaging](./docs/development.md). The generated files are committed. You can use every theme without Python.

Yugen started as a fork of [poimandres.nvim](https://github.com/olivercederborg/poimandres.nvim). Iago Laguna contributed the [highlight fixes, syntax roles, Suna, Sumi and documentation](https://github.com/bettervim/yugen.nvim/issues/14). His [original comparison screenshots](./_assets/variants/) show the earlier API. The header landscape and Omarchy wallpapers were generated with OpenAI ImageGen. The header uses [Fraunces](https://github.com/undercasetype/Fraunces).

## License

MIT.
