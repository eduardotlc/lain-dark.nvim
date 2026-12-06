---Standard Vim syntax highlight groups.

local util = require("laindark.util")

---Build the base syntax highlight groups.
---
---@param c LainColors
---@param configs LainDarkConfig
---@return LainHighlightGroups
return function(c, configs)
  local styles = configs.styles or {}

  return {
    Comment = util.style({ fg = c.brown_fg }, styles.comments),
    Constant = { fg = c.yellow },
    String = util.style({ fg = c.green_fg }, styles.strings),
    Character = { fg = c.blue_fg },
    Number = { fg = c.red1 },
    Boolean = util.style({ fg = c.orange_fg }, styles.booleans),
    Float = { fg = c.blue_fg },
    Operator = { fg = c.yellow },
    Keyword = util.style({ fg = c.orange_fg }, styles.keywords),
    Keywords = util.style({ fg = c.orange_fg }, styles.keywords),
    Identifier = util.style({ fg = c.purple }, styles.variables),
    Function = util.style({ fg = c.pink }, styles.functions),
    Statement = { fg = c.red1 },
    Conditional = util.style({ fg = c.orange_fg }, styles.keywords),
    Repeat = util.style({ fg = c.orange_fg }, styles.keywords),
    Label = { fg = c.pink },
    Exception = util.style({ fg = c.purple }, styles.keywords),
    PreProc = { fg = c.red1 },
    Define = { fg = c.yellow },
    Title = { fg = c.red2 },
    Macro = { fg = c.red1 },
    PreCondit = { fg = c.blue_fg },
    Type = util.style({ fg = c.blue_fg }, styles.types),
    Include = { fg = c.red1 },
    StorageClass = util.style({ fg = c.opaque }, styles.types),
    Structure = util.style({ fg = c.opaque }, styles.types),
    Typedef = util.style({ fg = c.opaque }, styles.types),
    Special = { fg = c.peru },
    SpecialChar = { fg = c.peru },
    SpecialComment = { fg = c.opaque },
    Delimiter = { fg = c.green_fg },
    Debug = { fg = c.red2 },
    Tag = { fg = c.red1 },
    Error = { fg = c.red2 },
    Todo = { fg = c.yellow, bold = true, italic = true },
    Underlined = { fg = c.blue_fg, underline = true },
    Bold = { bold = true },
    Italic = { italic = true },
  }
end
