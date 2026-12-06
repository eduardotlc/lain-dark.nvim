# Lain Dark Theme Nvim


**A comfy dark Neovim color scheme.**

[![v0.13.0](.assets/neovim.svg)](https://neovim.io/)_[![Email-Me](.assets/email.svg)](mailto:eduardotcampos@hotmail.com)_[![License](.assets/license.svg)](https://opensource.org/license/bsd-3-clause-open-mpi)

> [!WARNING]
> Dark only colorscheme!

> [!NOTE]
> Tested on kitty terminal on fedora Linux

![lain-dark.nvim](./.assets/laindark_example.png)

<table>
  <tr>
    <td align="center">
      <strong>Default</strong><br>
      <img src=".assets/laindark_example.png"
           alt="Ipe Midnight default variant" width="100%">
    </td>
    <td align="center">
      <strong>Soft</strong><br>
      <img src=".assets/laindark-soft_example.png"
           alt="Ipe Midnight soft variant" width="100%">
    </td>
    <td align="center">
      <strong>Cold</strong><br>
      <img src=".assets/laindark-cold_example.png"
           alt="Ipe Midnight cold variant" width="100%">
    </td>
  </tr>
</table>

1. [Requirements](#requirements)

2. [Installation](#installation)

3. [Usage](#usage)

   3.1 [Variants](#variants)

4. [Configuration](#configuration)

5. [Commands](#commands)

6. [Lua API](#lua-api)

7. [Plugins](#plugins)

8. [Color Palettes](#color-palettes)

9. [Extras](#extras)

10. [Development](#development)

## Requirements

- Neovim >= `0.8.0`
- A `termguicolors` capable terminal

Help docs available offline through `:help laindark`.

## Installation

**Install via preferred package manager**

**[Vim-plug](https://github.com/junegunn/vim-plug)**

```vim
Plug "eduardotlc/lain-dark.nvim"
```

**[Packer](https://github.com/wbthomason/packer.nvim)**

```lua
use "eduardotlc/lain-dark.nvim"
```

## Usage

**Lua**

add to your `init.lua`

```lua
vim.api.nvim_command("silent! colorscheme laindark")
-- or
-- vim.api.nvim_command("silent! colorscheme laindark-soft")
-- or
-- vim.api.nvim_command("silent! colorscheme laindark-cold")
```

**Vim script**

add to your `init.vim`

```vim
colorscheme laindark
" or
" colorscheme laindark-soft
" or
" colorscheme laindark-cold
```

### Variants

Variants _laindark-soft_ and _laindark-cold_ can be set either by colorscheme name:

```vim
colorscheme laindark-cold
```

or by configuration:

```lua
local ipe = require("laindark")
ipe.setup({
  variant = "cold",
})
```

## Configuration

Only needed if you want to change any default config, in which case, you add only the part
corresponding to this config, of the setup below.

| Config             | Type                    | Default   | Description                        |
| ------------------ | ----------------------- | --------- | ---------------------------------- |
| show_end_of_buffer | `boolean`               | false     | show the `~` past the last line    |
| transparent_bg     | `boolean`               | false     | clear the editor background        |
| dim_inactive       | `boolean`               | false     | darken windows without the cursor  |
| terminal_colors    | `boolean`               | true      | export the palette to `:terminal`  |
| sync_terminal_bg   | `boolean`               | nil       | sync the host terminal background  |
| italic_comment     | `boolean`               | false     | alias for `styles.comments.italic` |
| lualine_bg_color   | `string`                | nil       | lualine `b`/`c`/`x` background     |
| styles             | `table`                 | {}        | extra attributes per group family  |
| colors             | `table`                 | nil       | palette overrides, may be partial  |
| overrides          | `table` / `function`    | {}        | highlight groups applied last      |
| variant            | "default"/"soft"/"cold" | "default" | which palette to load              |

```lua
local lain = require("laindark")
lain.setup({
  -- show the '~' characters after the end of buffers
  show_end_of_buffer = true, -- default false

  -- use transparent background
  transparent_bg = true, -- default false

  -- darken windows that do not hold the cursor
  dim_inactive = true, -- default false

  -- export the palette as the builtin terminal colors
  terminal_colors = true, -- default true

  -- sync the host terminal background, follows transparent_bg when unset
  sync_terminal_bg = nil, -- default nil

  -- set custom lualine background color
  lualine_bg_color = "#44475a", -- default nil

  -- set italic comment
  italic_comment = true, -- default false

  -- extra attributes merged into whole families of groups
  styles = {
    comments = { italic = true },
    keywords = { italic = true },
    functions = { bold = true },
    variables = {},
    types = {},
    strings = {},
    booleans = {},
  },

  colors = {
    bg = "#0e0e0e",
    fg = "#c0bdac",
    gray = "#3d3939",
    red1 = "#cb918c",
    red2 = "#d17389",
    red_dark = "#a95967",
    peru = "#cf9653",
    tan = "#d4aa99",
    opaque = "#c0b592",
    brown = "#7a7360",
    green = "#61695e",
    orange = "#af5f00",
    yellow = "#d1cd73",
    purple = "#c273d1",
    pink = "#d173d1",
    blue = "#6d6db3",
  },

  overrides = {},
  -- You can use overrides as table like this
  -- overrides = {
  --   NonText = { fg = "white" }, -- set NonText fg to white
  --   NvimTreeIndentMarker = { link = "NonText" }, -- link to NonText highlight
  --   Nothing = {} -- clear highlight of Nothing
  -- },
  -- Or you can also use it like a function to get color from theme
  -- overrides = function (colors)
  --   return {
  --     NonText = { fg = colors.white }, -- set NonText fg to white of theme
  --   }
  -- end,
  --
})
```

> [!NOTE]
> The above colors config scheme uses the default `laindark` variant, if you are using
> `laindark-cold` or `laindark-soft`, the color values will be different. Partial palettes
> are merged over the active variant, so include exclusively the colors you want to change.

## Commands

| Command                    | Effect                                        |
| -------------------------- | --------------------------------------------- |
| `:LainDark`             | report the active variant and options         |
| `:LainDark default`     | load the default variant                      |
| `:LainDark soft`        | load the soft variant                         |
| `:LainDark cold`        | load the cold variant                         |
| `:LainDark transparent` | toggle the transparent background             |
| `:LainDark reload`      | reapply the colorscheme, handy while tweaking |

## Lua API

```lua
local lain = require("laindark")

lain.load("cold")        -- a variant, or a full colorscheme name
lain.variant()           -- "default" | "soft" | "cold"
lain.variants()          -- every variant this colorscheme ships
lain.theme_name("soft")  -- "laindark-soft"
lain.colors()            -- active palette, plus the tones derived from it
lain.colors_for("cold")  -- the same, for an arbitrary variant
lain.configs()           -- the resolved configuration
lain.reset()             -- drop every stored user configuration
```

On top of the palette keys, a set of tones is derived at load time **from the active variant**,
so anything built with them stays in tune with whichever palette is in use:

| Derived                                                     | Used for                       |
| ----------------------------------------------------------- | ------------------------------ |
| `diff_add` `diff_delete` `diff_change` `diff_text`          | diff and hunk backgrounds      |
| `error_fg` `error_bg` `warn_bg` `info_bg` `hint_bg` `ok_bg` | diagnostics                    |
| `reference` `inlay_bg`                                      | LSP references and inlay hints |
| `indent` `indent_scope`                                     | indent guides                  |
| `border` `scrollbar` `selection` `accent` `dim` `dim_bg`    | assorted UI tones              |

The helpers behind them are reusable on their own:

```lua
local util = require("laindark.util")

util.blend("#ff0000", "#000000", 0.5)   -- mix two colors
util.darken("#ff0000", 0.2)             -- towards black
util.lighten("#ff0000", 0.2)            -- towards white
util.contrast("#ff0000", "#000000")     -- WCAG contrast ratio
util.min_contrast(fg, bg, 4.5)          -- lift fg until it is readable on bg
```

## Plugins

### Lualine

Lualine theme should be automatically configured, if necessary to manually config it by any reason,
use:

```lua
require("lualine").setup({ options = { theme = "laindark" } })
```

> [!NOTE]
> A lualine theme ships for each variant (`laindark`, `laindark-soft` and
> `laindark-cold`), so `theme = "auto"` resolves whichever one is loaded. The plain
> `laindark` theme follows the active variant on its own.

## Color Palettes

- <details>
    <summary>Lain Dark</summary>

  ![Lain Dark Palette](.assets/laindark_palette.png)

  </details>

- <details>
    <summary>Lain Dark Soft</summary>

  ![Lain Dark Soft Palette](.assets/laindark-soft_palette.png)

  </details>

- <details>
    <summary>Lain Dark Cold</summary>

  ![Lain Dark Cold Palette](.assets/laindark-cold_palette.png)

  </details>

## Extras

The `extra/` directory ships the theme for things outside Neovim. Every file there is generated
from the same palettes as the colorscheme, so they never drift apart.

| File                     | For                                                 |
| ------------------------ | --------------------------------------------------- |
| `md_laindark*.css`   | Markdown body theme, GitHub structure               |
| `hl_laindark*.css`   | Code block theme, highlight.js and pandoc classes   |
| `preview.md`             | A document exercising every styled element          |

### markdown-preview.nvim

```lua
local extra = vim.fn.stdpath("data") .. "/plugged/lain-dark.nvim/extra"

require("mdkite").setup({
  custom_css = "/home/eduardotc/.local/share/nvim/plugged/ipe-midnight.nvim/extra/md_ipe_midnight_cold.css",
})
vim.g.mkdp_markdown_css = extra .. "/md_laindark.css"
vim.g.mkdp_highlight_css = extra .. "/hl_laindark.css"
vim.g.mkdp_theme = "dark"
```

Swap in `_soft` or `_cold` to match the variant you run. Open `extra/preview.md` with
`:MarkdownPreview` to see every element at once.

### Other renderers

The Markdown theme expects the content inside a `.markdown-body` element, the same convention as
[github-markdown-css](https://github.com/sindresorhus/github-markdown-css), so it drops into
pandoc, Quarto or any static site that follows it:

```bash
pandoc README.md -s --css extra/md_laindark.css --css extra/hl_laindark.css \
  -o out.html --metadata title="Lain Dark"
```

The highlight theme covers both highlight.js `.hljs-*` classes and the skylighting `.sourceCode`
classes pandoc emits, so code blocks are colored either way.

#### Markdown

Defined at [md_ipe_midnight.css](extra/md_ipe_midnight.css) and its variants.

- <details>
    <summary>Default</summary>

  ![markdown_ipe_midnight](.assets/md_ipe_midnight_preview.png)

  </details>

- <details>
    <summary>Soft</summary>

  ![markdown_ipe_midnight_soft](.assets/md_ipe_midnight_soft_preview.png)

  </details>

- <details>
    <summary>Cold</summary>

  ![markdown_ipe_midnight_cold](.assets/md_ipe_midnight_cold_preview.png)

  </details>

> [!NOTE]
> The markdown rendering in the images above was done through
> [markdown-preview.nvim](https://github.com/iamcco/markdown-preview.nvim).

### Regenerating

The three variants share one template each, and only their `:root` block differs:

```bash
nvim -l extra/generate.lua           # rewrite the CSS from the palettes
nvim -l extra/generate.lua --check   # fail if a file is out of date
```

Edit `extra/templates/markdown.css` or `extra/templates/highlight.css` and regenerate, never the
generated files themselves.

## Development

The test suite loads every variant, checks that the palettes stay in sync, and verifies that no
highlight group references a color that does not exist:

```bash
nvim -l tests/run.lua
```

The suite also checks that the CSS in `extra/` still matches the palettes, so changing a color
without regenerating fails the build.

Formatting follows [stylua](https://github.com/JohnnyMorganz/StyLua):

```bash
stylua colors lua plugin tests extra
```

