---Tree-sitter capture highlight groups.
---
---Follows the capture names documented in `:help treesitter-highlight-groups`.

local util = require("laindark.util")

---Build the tree-sitter highlight groups.
---
---@param c LainColors
---@param configs LainDarkConfig
---@return LainHighlightGroups
return function(c, configs)
  local styles = configs.styles or {}

  return {
    ["@keyword"] = util.style({ fg = c.orange_fg }, styles.keywords),
    ["@keyword.import"] = util.style({ fg = c.red1 }, styles.keywords),
    ["@identifier"] = util.style({ fg = c.fg }, styles.variables),
    ["@variable"] = util.style({ fg = c.fg }, styles.variables),
    ["@declaration"] = { fg = c.fg },

    ["@type"] = util.style({ fg = c.opaque }, styles.types),
    ["@type.definition"] = { link = "@type" },
    ["@type.builtin"] = { link = "@type" },

    ["@function"] = util.style({ fg = c.fg }, styles.functions),
    ["@define"] = { fg = c.red1 },

    ["@string"] = util.style({ fg = c.red2 }, styles.strings),
    ["@string.special"] = { fg = c.pink },
    ["@string.regexp"] = { fg = c.green_fg },
    ["@string.regex"] = { link = "@string.regexp" },

    ["@operator"] = { fg = c.fg },
    ["@punctuation.bracket"] = { fg = c.fg },

    ["@comment"] = { link = "Comment" },
    ["@value"] = { fg = c.red1 },
    ["@number"] = { fg = c.red1 },
    ["@boolean"] = util.style({ fg = c.red1 }, styles.booleans),
    ["@constant.builtin"] = { fg = c.red1 },
    ["@character"] = { fg = c.green_fg },

    ["@property"] = { fg = c.fg },
    ["@attribute"] = { fg = c.fg },

    -- Legacy names of "@keyword.import".
    ["@include"] = { link = "@keyword.import" },
    ["@import"] = { link = "@keyword.import" },

    ["@none"] = {},
    ["@conceal"] = { fg = c.red_dark_fg },
    ["@error"] = { fg = c.red2 },

    ["@comment.error"] = { fg = c.error_fg, bold = true },
    ["@comment.warning"] = { fg = c.orange_fg, bold = true },
    ["@comment.note"] = { fg = c.blue_fg, bold = true },
    ["@comment.todo"] = { link = "Todo" },

    ["@string.escape"] = { fg = c.peru },
    ["@string.special.symbol"] = { fg = c.tan },
    ["@string.special.path"] = { fg = c.tan },
    ["@string.special.url"] = { fg = c.blue_fg, underline = true },
    ["@character.special"] = { fg = c.peru },

    ["@constant"] = { fg = c.tan },
    ["@constant.macro"] = { fg = c.red1 },
    ["@module"] = { fg = c.tan },
    ["@label"] = { fg = c.purple },
    ["@attribute.builtin"] = { fg = c.peru },

    ["@function.builtin"] = util.style({ fg = c.peru }, styles.functions),
    ["@function.macro"] = util.style({ fg = c.red1 }, styles.functions),
    ["@constructor"] = { fg = c.opaque },

    ["@keyword.return"] = util.style({ fg = c.red2 }, styles.keywords),
    ["@keyword.exception"] = util.style({ fg = c.purple }, styles.keywords),
    ["@keyword.debug"] = util.style({ fg = c.purple }, styles.keywords),
    ["@keyword.directive"] = util.style({ fg = c.red1 }, styles.keywords),

    ["@variable.builtin"] = util.style({ fg = c.red1 }, styles.variables),
    ["@variable.parameter"] = util.style({ fg = c.tan }, styles.variables),
    ["@variable.member"] = util.style({ fg = c.fg }, styles.variables),

    ["@punctuation.delimiter"] = { fg = c.fg },
    ["@punctuation.special"] = { fg = c.peru },

    ["@markup.strong"] = { bold = true },
    ["@markup.italic"] = { italic = true },
    ["@markup.underline"] = { underline = true },
    ["@markup.strikethrough"] = { fg = c.brown_fg, strikethrough = true },
    ["@markup.heading"] = { fg = c.red2, bold = true },
    ["@markup.heading.1"] = { fg = c.red2, bold = true },
    ["@markup.heading.2"] = { fg = c.peru, bold = true },
    ["@markup.heading.3"] = { fg = c.yellow, bold = true },
    ["@markup.heading.4"] = { fg = c.purple, bold = true },
    ["@markup.heading.5"] = { fg = c.blue_fg, bold = true },
    ["@markup.heading.6"] = { fg = c.opaque, bold = true },
    ["@markup.quote"] = { fg = c.opaque, italic = true },
    ["@markup.math"] = { fg = c.tan },
    ["@markup.link"] = { fg = c.blue_fg },
    ["@markup.link.label"] = { fg = c.purple },
    ["@markup.link.url"] = { fg = c.blue_fg, underline = true },
    ["@markup.raw"] = { fg = c.peru },
    ["@markup.raw.block"] = { fg = c.fg },
    ["@markup.list"] = { fg = c.red1 },
    ["@markup.list.checked"] = { fg = c.green_fg },
    ["@markup.list.unchecked"] = { fg = c.brown_fg },

    ["@diff.plus"] = { link = "Added" },
    ["@diff.minus"] = { link = "Removed" },
    ["@diff.delta"] = { link = "Changed" },

    ["@tag"] = { fg = c.red1 },
    ["@tag.builtin"] = { link = "@tag" },
    ["@tag.attribute"] = { fg = c.opaque },
    ["@tag.delimiter"] = { fg = c.brown_fg },
  }
end
