---Render the CSS themes of `extra/` from the Neovim palettes.
---
---The three variants share one template each, so only the `:root` block differs between them.
---Every color, including the blended tones, is computed from `lua/laindark/palette*.lua`,
---which keeps the CSS from drifting away from the editor theme.

local M = {}

---Directory holding this file, so the templates resolve no matter the working directory.
---
---@type string
local HERE = debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./"

---@class LainExtraFile
---@field kind "markdown"|"highlight"
---@field variant LainDarkVariant
---@field name string

---@type LainExtraFile[]
M.FILES = {
  { kind = "markdown", variant = "default", name = "md_laindark.css" },
  { kind = "markdown", variant = "soft", name = "md_laindark_soft.css" },
  { kind = "markdown", variant = "cold", name = "md_laindark_cold.css" },
  { kind = "highlight", variant = "default", name = "hl_laindark.css" },
  { kind = "highlight", variant = "soft", name = "hl_laindark_soft.css" },
  { kind = "highlight", variant = "cold", name = "hl_laindark_cold.css" },
}

---@type table<LainDarkVariant, string>
local TITLES = {
  default = "Lain Dark",
  soft = "Lain Dark Soft",
  cold = "Lain Dark Cold",
}

---Tones that only the CSS themes need, blended from the variant that is being rendered.
---
---@param c LainColors
---@return table<string, HexColor>
local function css_tones(c)
  local util = require("laindark.util")

  local tones = {
    -- Inline code sits on a tinted chip rather than on a flat accent.
    code_bg = util.blend(c.gray, c.bg, 0.70),
    code_fg = c.tan,

    -- Tables, kept a step apart so the striping is actually visible.
    table_head = util.blend(c.gray, c.bg, 0.70),
    table_row = c.bg,
    table_stripe = c.surface,

    -- GitHub style alerts, tinted with the accent of their own title.
    alert_note = util.blend(c.blue, c.bg, 0.12),
    alert_important = util.blend(c.purple, c.bg, 0.10),
    alert_warning = util.blend(c.orange, c.bg, 0.14),
    alert_tip = util.blend(c.green, c.bg, 0.16),
    alert_caution = util.blend(c.error_fg, c.bg, 0.12),

    -- Variables of the mdkite.nvim page, so its own panels follow the theme too.
    accent = c.peru,
    panel = c.surface,
    stroke = c.gray,
    fg_muted = c.brown_fg,
    badge_bg = c.gray,
    badge_fg = c.opaque,
    blockquote_border = c.gray,
    table_border = c.gray,
    table_row_alt = c.surface,
    scroll_thumb = c.scrollbar,
    scroll_thumb_hover = c.purple,
    err_bg = c.error_bg,
    err_border = c.red_dark,
    err_fg = c.error_fg,
  }

  -- Titles are lifted against the tint they actually sit on.
  tones.alert_note_fg = util.min_contrast(c.blue, tones.alert_note, 4.5)
  tones.alert_important_fg = util.min_contrast(c.purple, tones.alert_important, 4.5)
  tones.alert_warning_fg = util.min_contrast(c.orange, tones.alert_warning, 4.5)
  tones.alert_tip_fg = util.min_contrast(c.green, tones.alert_tip, 4.5)
  tones.alert_caution_fg = util.min_contrast(c.error_fg, tones.alert_caution, 4.5)
  tones.color_note = tones.alert_note_fg
  tones.color_important = tones.alert_important_fg
  tones.color_warning = tones.alert_warning_fg
  tones.color_tip = tones.alert_tip_fg
  tones.color_caution = tones.alert_caution_fg

  -- Code blocks sit on `surface`, which is lighter than the page.
  tones.code_meta = util.min_contrast(c.red_dark, c.surface, 4.5)
  tones.code_doc = util.min_contrast(c.brown, c.surface, 4.5)
  tones.code_error = util.min_contrast(c.error_fg, c.surface, 4.5)
  tones.code_link = util.min_contrast(c.blue, c.surface, 4.5)

  -- Body links, lifted against the page background.
  tones.link = util.min_contrast(c.blue, c.bg, 4.5)

  -- Small text of a web page asks for more contrast than the editor does.
  for _, name in ipairs({ "green", "orange", "brown", "blue", "red_dark" }) do
    tones[name .. "_fg"] = util.min_contrast(c[name], c.surface, 4.5)
  end
  tones.fg_muted = tones.brown_fg

  return tones
end

---Render the `:root` block of a variant.
---
---@param c LainColors
---@return string
local function render_palette(c)
  local merged = vim.tbl_extend("force", {}, c, css_tones(c))

  ---@type string[]
  local names = vim.tbl_keys(merged)
  table.sort(names)

  ---@type string[]
  local lines = { ":root {" }
  for _, name in ipairs(names) do
    lines[#lines + 1] = ("  --%s: %s;"):format((name:gsub("_", "-")), merged[name]:lower())
  end
  lines[#lines + 1] = "}"

  return table.concat(lines, "\n")
end

---Render the header comment of a generated file.
---
---@param kind string
---@param variant LainDarkVariant
---@return string
local function render_header(kind, variant)
  local what = kind == "markdown" and "Markdown theme" or "highlight.js theme"

  return table.concat({
    "/*",
    TITLES[variant] .. " -- " .. what,
    "",
    ("Generated from lua/laindark/palette%s.lua by extra/generate.lua."):format(
      variant == "default" and "" or "-" .. variant
    ),
    "Do not edit by hand: edit the palette, or extra/templates/" .. kind .. ".css, then run:",
    "",
    "    nvim -l extra/generate.lua",
    "",
    "Based on github-markdown-css (https://github.com/sindresorhus/github-markdown-css).",
    "*/",
  }, "\n")
end

---Render one CSS file.
---
---@param kind "markdown"|"highlight"
---@param variant LainDarkVariant
---@return string
function M.render(kind, variant)
  local template = table.concat(vim.fn.readfile(HERE .. "templates/" .. kind .. ".css"), "\n")
  local colors = require("laindark").colors_for(variant)

  local rendered = template
    :gsub("/%* @generated%-header %*/", (render_header(kind, variant):gsub("%%", "%%%%")), 1)
    :gsub("/%* @palette %*/", (render_palette(colors):gsub("%%", "%%%%")), 1)

  return rendered:gsub("\n*$", "\n")
end

---Return the on-disk path of a generated file.
---
---@param name string
---@return string
function M.path(name)
  return HERE .. name
end

return M
