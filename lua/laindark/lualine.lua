---Lualine theme builder shared by every colorscheme variant.

local M = {}

---Build the lualine theme of a variant.
---
---Only the outer sections carry the color of the mode, which keeps the bar calm. The middle uses
---`lualine_bg_color` when configured, and is see-through when the colorscheme is transparent.
---
---@param variant LainDarkVariant? defaults to the active variant
---@return table<string, table<string, table>>
function M.theme(variant)
  local lain = require("laindark")
  local util = require("laindark.util")
  local c = lain.colors_for(variant)
  local configs = lain.configs()

  local custom = configs.lualine_bg_color
  local middle = custom or (configs.transparent_bg and "NONE" or c.surface)
  local inner = custom or c.gray

  ---Build the sections of a mode from its accent.
  ---
  ---@param accent HexColor
  ---@return table<string, table>
  local function mode(accent)
    local block = { fg = c.bg, bg = util.min_contrast(accent, c.bg, 4.5), gui = "bold" }
    local side = { fg = util.min_contrast(accent, c.gray, 4.5), bg = inner }

    return {
      a = block,
      b = side,
      c = { fg = c.opaque, bg = middle },
      x = { fg = c.opaque, bg = middle },
      y = side,
      z = block,
    }
  end

  local idle = { fg = c.brown_fg, bg = middle }

  return {
    normal = mode(c.red1),
    insert = mode(c.yellow),
    visual = mode(c.purple),
    replace = mode(c.red2),
    command = mode(c.peru),
    terminal = mode(c.blue),
    inactive = { a = idle, b = idle, c = idle, x = idle, y = idle, z = idle },
  }
end

return M
