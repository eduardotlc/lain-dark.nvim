---Color helpers used to derive harmonized tones from any LainDark palette.
---
---Every tone produced here is computed from the palette that is currently active, so the
---derived colors (diff backgrounds, blended virtual text, dimmed panes, ...) automatically
---follow the `default`, `soft` and `cold` variants instead of being hardcoded once.

local M = {}

local floor = math.floor
local min = math.min
local max = math.max
local format = string.format

---Clamp a number to the 0-255 channel range.
---
---@param value number
---@return integer
local function clamp(value)
  return floor(min(255, max(0, value)) + 0.5)
end

---Split a hex color into its red, green and blue channels.
---
---@param hex HexColor
---@return integer red
---@return integer green
---@return integer blue
function M.rgb(hex)
  local color = hex:gsub("^#", "")
  if #color == 3 then
    color = color:gsub("(.)", "%1%1")
  end

  local value = #color == 6 and tonumber(color, 16) or nil
  assert(value ~= nil, "laindark: invalid hex color '" .. tostring(hex) .. "'")

  ---@cast value integer
  return floor(value / 0x10000) % 0x100, floor(value / 0x100) % 0x100, value % 0x100
end

---Build a hex color from its red, green and blue channels.
---
---@param r number
---@param g number
---@param b number
---@return HexColor
function M.hex(r, g, b)
  return format("#%02x%02x%02x", clamp(r), clamp(g), clamp(b))
end

---Blend a color on top of a background.
---
---@param fg HexColor color painted on top
---@param bg HexColor color underneath
---@param alpha number opacity of `fg`, from 0.0 to 1.0
---@return HexColor
function M.blend(fg, bg, alpha)
  local fr, fg_, fb = M.rgb(fg)
  local br, bg_, bb = M.rgb(bg)

  return M.hex(
    fr * alpha + br * (1 - alpha),
    fg_ * alpha + bg_ * (1 - alpha),
    fb * alpha + bb * (1 - alpha)
  )
end

---Darken a color towards black.
---
---@param hex HexColor
---@param amount number from 0.0 (unchanged) to 1.0 (black)
---@return HexColor
function M.darken(hex, amount)
  return M.blend("#000000", hex, amount)
end

---Lighten a color towards white.
---
---@param hex HexColor
---@param amount number from 0.0 (unchanged) to 1.0 (white)
---@return HexColor
function M.lighten(hex, amount)
  return M.blend("#ffffff", hex, amount)
end

---Return the relative luminance of a color, from 0.0 (black) to 1.0 (white).
---
---@param hex HexColor
---@return number
function M.luminance(hex)
  local r, g, b = M.rgb(hex)

  ---Linearize a single sRGB channel.
  ---
  ---@param channel number
  ---@return number
  local function linear(channel)
    local c = channel / 255
    if c <= 0.03928 then
      return c / 12.92
    end
    return ((c + 0.055) / 1.055) ^ 2.4
  end

  return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
end

---Pick the most readable of two foregrounds for a given background.
---
---@param bg HexColor
---@param dark HexColor foreground used on light backgrounds
---@param light HexColor foreground used on dark backgrounds
---@return HexColor
function M.readable(bg, dark, light)
  return M.luminance(bg) > 0.35 and dark or light
end

---Return the WCAG contrast ratio between two colors, from 1.0 to 21.0.
---
---@param a HexColor
---@param b HexColor
---@return number
function M.contrast(a, b)
  local la, lb = M.luminance(a), M.luminance(b)
  if la < lb then
    la, lb = lb, la
  end
  return (la + 0.05) / (lb + 0.05)
end

---Lighten a foreground just enough to reach a contrast ratio against a background.
---
---Colors already meeting the target are returned untouched, so palettes that are bright
---enough on their own keep their exact value.
---
---@param fg HexColor
---@param bg HexColor
---@param target number wanted contrast ratio
---@return HexColor
function M.min_contrast(fg, bg, target)
  local color = fg

  for _ = 1, 24 do
    if M.contrast(color, bg) >= target then
      break
    end
    color = M.lighten(color, 0.05)
  end

  return color
end

---@class LainDerived
---@field diff_add HexColor
---@field diff_delete HexColor
---@field diff_change HexColor
---@field diff_text HexColor
---@field surface HexColor
---@field green_fg HexColor
---@field orange_fg HexColor
---@field brown_fg HexColor
---@field blue_fg HexColor
---@field red_dark_fg HexColor
---@field match HexColor
---@field error_fg HexColor
---@field error_bg HexColor
---@field warn_bg HexColor
---@field info_bg HexColor
---@field hint_bg HexColor
---@field ok_bg HexColor
---@field ok HexColor
---@field reference HexColor
---@field inlay_bg HexColor
---@field dim HexColor
---@field dim_bg HexColor
---@field border HexColor
---@field scrollbar HexColor
---@field indent HexColor
---@field indent_scope HexColor
---@field selection HexColor
---@field accent HexColor
---@field cursorline_nc HexColor

---@class LainColors : LainPalette, LainDerived

---Extend a palette with tones derived from its own colors.
---
---The palette module tables are cached by `require`, so a fresh table is always returned and
---the source palette is never mutated.
---
---@param palette LainPalette
---@return LainColors
function M.extend(palette)
  local bg = palette.bg

  ---@type LainDerived
  local derived = {
    -- Diff and git backgrounds, tinted with the palette's own accents.
    diff_add = M.blend(palette.green, bg, 0.28),
    diff_delete = M.blend(palette.red2, bg, 0.14),
    diff_change = M.blend(palette.blue, bg, 0.11),
    diff_text = M.blend(palette.orange, bg, 0.26),

    -- Raised background of floats, popups and code blocks. Plain `gray` is too light for most
    -- accents to stay legible on it, so it is kept for selections and borders.
    surface = M.blend(palette.gray, bg, 0.35),

    -- The dim accents, as text. A color that already reads well keeps its exact palette value.
    green_fg = M.min_contrast(palette.green, bg, 4.0),
    orange_fg = M.min_contrast(palette.orange, bg, 4.0),
    brown_fg = M.min_contrast(palette.brown, bg, 4.0),
    blue_fg = M.min_contrast(palette.blue, bg, 4.0),
    red_dark_fg = M.min_contrast(palette.red_dark, bg, 4.0),

    -- Matched text, which also has to read over the selected row of a menu.
    match = M.min_contrast(palette.peru, palette.gray, 4.0),

    -- Lifted only when a variant (or a custom palette) leaves it too dim to read as text.
    error_fg = M.min_contrast(palette.red2, bg, 4.0),

    -- Diagnostic virtual text backgrounds.
    error_bg = M.blend(palette.red2, bg, 0.16),
    warn_bg = M.blend(palette.orange, bg, 0.14),
    info_bg = M.blend(palette.purple, bg, 0.14),
    hint_bg = M.blend(palette.green, bg, 0.14),
    ok_bg = M.blend(palette.blue, bg, 0.14),
    ok = palette.green,

    -- Editor accents.
    reference = M.blend(palette.purple, bg, 0.24),
    inlay_bg = M.blend(palette.pink, bg, 0.10),
    dim = M.blend(palette.fg, bg, 0.45),
    dim_bg = M.darken(bg, 0.30),
    border = palette.gray,
    scrollbar = M.blend(palette.purple, bg, 0.28),
    indent = M.blend(palette.pink, bg, 0.55),
    indent_scope = palette.orange,
    selection = palette.gray,
    accent = palette.green,
    cursorline_nc = M.blend(palette.gray, bg, 0.55),
  }

  return vim.tbl_extend("force", {}, palette, derived)
end

---Merge a style table into a highlight definition.
---
---@param base vim.api.keyset.highlight
---@param style vim.api.keyset.highlight?
---@return vim.api.keyset.highlight
function M.style(base, style)
  if style == nil or next(style) == nil then
    return base
  end
  return vim.tbl_extend("force", base, style)
end

return M
