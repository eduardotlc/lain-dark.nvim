# Lain Dark — preview

A document exercising every element the CSS themes style. Open it with
`:MarkdownPreview` to check a variant end to end.

## Headings

# Heading 1
## Heading 2
### Heading 3
#### Heading 4
##### Heading 5
###### Heading 6

## Text

Regular text with **bold**, *italic*, ***bold italic***, ~~strikethrough~~,
`inline code`, a [link](https://github.com/eduardotlc/lain-dark.nvim),
<mark>highlighted text</mark>, H~2~O and E=mc^2^.

> A blockquote, which the theme tints like the editor does.
>
> With a second paragraph.

## Alerts

> [!NOTE]
> Useful information that users should know.

> [!TIP]
> Helpful advice for doing things better.

> [!IMPORTANT]
> Key information users need to know.

> [!WARNING]
> Urgent info needing immediate attention.

> [!CAUTION]
> Advises about risks or negative outcomes.

## Lists

- Unordered item
- Another item
  - Nested item
    - Deeper item

1. Ordered item
2. Second item

- [x] Completed task
- [ ] Pending task

Term
: Definition of the term

## Table

| Variant | Background | Accent  | Notes                  |
| ------- | ---------- | ------- | ---------------------- |
| default | `#0e0e0e`  | red     | warm, highest contrast   |
| soft    | `#202020`  | red     | muted, lighter page      |
| cold    | `#0e0e0e`  | mauve   | pink and violet shifted  |

## Code

```lua
--- Load the colorscheme.
local M = {}

function M.setup(opts)
  local config = vim.tbl_deep_extend("force", { variant = "cold" }, opts or {})
  vim.g.colors_name = "laindark"
  return config -- returns the merged table
end

return M
```

```python
from pathlib import Path


class Palette:
    """Hold a colour palette."""

    def __init__(self, name: str, colors: dict[str, str]) -> None:
        self.name = name
        self.colors = colors

    @property
    def count(self) -> int:
        return len(self.colors)


if __name__ == "__main__":
    p = Palette("laindark", {"bg": "#0e0e0e"})
    print(f"{p.name}: {p.count} colours", Path.cwd())
```

```bash
#!/usr/bin/env bash
set -euo pipefail

for variant in default soft cold; do
  printf 'building %s\n' "$variant" >&2
  nvim -l extra/generate.lua || exit 1
done
```

```diff
- local old = "#8a4a55"
+ local new = "#a95967"
```

```json
{
  "name": "laindark",
  "dark": true,
  "colors": ["#0e0e0e", "#c0bdac"],
  "version": 2
}
```

## Math

Inline math $E = mc^2$ and a display block:

$$
\int_{-\infty}^{\infty} e^{-x^2}\,dx = \sqrt{\pi}
$$

## Footnotes

A statement needing a source.[^1]

[^1]: The footnote text.

## Rule

---

<kbd>Ctrl</kbd> + <kbd>C</kbd>
