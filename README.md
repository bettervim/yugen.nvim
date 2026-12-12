# yugen 🌌

**yugen** is a Neovim theme inspired by the profound beauty and depth of the concept of "yūgen." It provides a minimalist and aesthetically pleasing color scheme for coding, highlighting both subtle and profound elements in your workspace.

<p align="center">
  <img src="./_assets/cover.png" />
</p>

<details>
<summary>More screenshots 🖼️ </summary>
  
![Preview 1](./_assets/preview-1.png)
![Preview 2](./_assets/preview-2.png)
![Preview 3](./_assets/preview-3.png)

</details>

## Installation 📦

To use **yugen** in Neovim, follow the installation instructions below based on your preferred plugin manager.


### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

Add the following line to your lazy configuration:

```lua
{
    'bettervim/yugen.nvim',
    config = function()
        vim.cmd.colorscheme('yugen')
    end,
}
```

Then, run the following in Neovim:

```vim
:Lazy sync
```

Add the line to your `init.vim` or `init.lua` to make it your default theme.

## Variants 🎨

Yugen tells syntax apart by shades of grey. The variants keep the grey canvas, the peach accent and the diagnostic colours, and change only types, constructors and keywords.

| Variant | Colorscheme | Types | Keywords |
|---|---|---|---|
| Yugen | `yugen` | `#A9A9A9` | `#696969` |
| Suna (砂, sand) | `yugen-suna` | `#C6B693` | `#9D7F6E` |
| Sumi (墨, ink) | `yugen-sumi` | `#FAFAFA` italic | `#8A8A8A`, `function` and `return` in `#A9A9A9` |

Each screenshot shows part of Yugen's own `lua/yugen/init.lua` next to a TypeScript file with types, enums, classes and imports.

<details>
<summary>Yugen</summary>

![Yugen](./_assets/variants/yugen.png)

</details>

<details>
<summary>Yugen Suna</summary>

![Yugen Suna](./_assets/variants/yugen-suna.png)

</details>

<details>
<summary>Yugen Sumi</summary>

![Yugen Sumi](./_assets/variants/yugen-sumi.png)

</details>

Load a variant by name:

```lua
vim.cmd.colorscheme('yugen-suna')
```

Or pick it in `setup`, so `:colorscheme yugen` loads it:

```lua
require('yugen').setup({
  variant = 'suna',
})
```

### Custom variants

A variant is a table with the roles it changes. The roles are listed in [`lua/yugen/spec.lua`](./lua/yugen/spec.lua).

```lua
require('yugen').setup({
  variant = 'mine',
  variants = {
    mine = {
      -- Yugen with brighter keywords and italic types
      syntax = { keyword = '#8A8A8A' },
      styles = { type = 'italic' },
    },
  },
  -- or change roles of any variant before the highlights are set
  on_colors = function(spec)
    spec.syntax.keyword_flow = spec.syntax.keyword
  end,
})
```

### Adding a variant

Built-in variants live in `lua/yugen/variants/`, with a `colors/yugen-<name>.lua` file that calls `require('yugen').colorscheme '<name>'`. To keep Yugen's identity, a new variant should follow these rules:

- Change only types, constructors and keywords. The greys, the peach and the diagnostic colours stay.
- WCAG contrast of at least 4.5:1 against `#000000`, with keywords darker than the text (`#D4D4D4`).
- No collision with a diagnostic colour (error `#F57A7A`, warning `#FFF2AF`, hint `#7EAB8E`). A colour collides when its OKLab distance (x100) is under 15 and its OKLCH hue is within 25°.
- Low chroma. The peach and the diagnostic colours are the only vivid ones.

## Credits 👤

This theme started as a fork of [poimandres.nvim](https://github.com/olivercederborg/poimandres.nvim), and its foundation is still used by the theme. A big thanks to the original creators for their amazing work and inspiration.


## License ⚖️

yugen is licensed under the MIT License. See the [LICENSE](https://github.com/bettervim/yugen).
