---Lain Dark, a pretty gentle dark Neovim color scheme.

---@alias LainDarkVariant
---| "default"
---| "soft"
---| "cold"

---@alias LainThemeName
---| "laindark"
---| "laindark-soft"
---| "laindark-cold"

---@class LainDarkStyles
---@field comments? vim.api.keyset.highlight
---@field keywords? vim.api.keyset.highlight
---@field functions? vim.api.keyset.highlight
---@field variables? vim.api.keyset.highlight
---@field types? vim.api.keyset.highlight
---@field strings? vim.api.keyset.highlight
---@field booleans? vim.api.keyset.highlight

---@class LainDarkConfig
---@field italic_comment? boolean shorthand for `styles.comments = { italic = true }`
---@field transparent_bg? boolean
---@field show_end_of_buffer? boolean
---@field dim_inactive? boolean darken windows that do not hold the cursor
---@field terminal_colors? boolean export the palette as the builtin terminal colors
---@field sync_terminal_bg? boolean sync the host terminal background, defaults to `transparent_bg`
---@field lualine_bg_color? string?
---@field styles? LainDarkStyles
---@field colors? LainPalette|table<string, HexColor> merged over the variant palette, may be partial
---@field theme? LainThemeName?
---@field variant? LainDarkVariant?
---@field overrides? LainHighlightGroups | fun(colors: LainColors): LainHighlightGroups

local M = {}

local o = vim.o
local g = vim.g
local cmd = vim.cmd
local nvim_set_hl = vim.api.nvim_set_hl
local tbl_deep_extend = vim.tbl_deep_extend

---@type LainDarkConfig
local user_configs = {}

---@type LainDarkConfig
local DEFAULT_CONFIG = {
  italic_comment = false,
  transparent_bg = false,
  show_end_of_buffer = false,
  dim_inactive = false,
  terminal_colors = true,
  sync_terminal_bg = nil,
  lualine_bg_color = nil,
  styles = {},
  colors = nil,
  overrides = {},
  theme = "laindark",
  variant = "default",
}

---@type table<LainDarkVariant, string>
local PALETTE_MODULES = {
  default = "laindark.palette",
  soft = "laindark.palette-soft",
  cold = "laindark.palette-cold",
}

---@type table<LainDarkVariant, LainThemeName>
local THEME_NAMES = {
  default = "laindark",
  soft = "laindark-soft",
  cold = "laindark-cold",
}

---@type table<string, LainDarkVariant>
local THEME_VARIANTS = {
  ["laindark-soft"] = "soft",
  ["laindark-cold"] = "cold",
}

---Return the canonical full colorscheme name for a variant.
---
---@param variant LainDarkVariant
---@return LainThemeName
local function theme_name_from_variant(variant)
  return THEME_NAMES[variant] or "laindark"
end

---Return a variant encoded directly in a theme name, if any.
---
---@param theme string|nil
---@return LainDarkVariant|nil
local function variant_from_theme_name(theme)
  return theme and THEME_VARIANTS[theme] or nil
end

---Resolve the effective variant.
---
---Explicit full theme names win over config.variant. Base theme names use config.variant.
---
---@param theme string|nil
---@param config_variant LainDarkVariant|nil
---@return LainDarkVariant
local function resolve_variant(theme, config_variant)
  return variant_from_theme_name(theme) or config_variant or "default"
end

---Load a palette from the selected variant.
---
---@param variant LainDarkVariant
---@return LainPalette
local function load_palette_for_variant(variant)
  return (require(PALETTE_MODULES[variant] or PALETTE_MODULES.default))
end

---Override highlight groups with user-defined values.
---
---@param groups LainHighlightGroups
---@param overrides LainHighlightGroups
---@return LainHighlightGroups
local function override_groups(groups, overrides)
  for group, setting in pairs(overrides) do
    groups[group] = setting
  end
  return groups
end

---Set terminal colors from the palette.
---
---@param colors LainPalette
---@return nil
local function apply_term_colors(colors)
  g.terminal_color_0 = colors.bg
  g.terminal_color_1 = colors.red2
  g.terminal_color_2 = colors.green
  g.terminal_color_3 = colors.yellow
  g.terminal_color_4 = colors.blue
  g.terminal_color_5 = colors.red1
  g.terminal_color_6 = colors.orange
  g.terminal_color_7 = colors.fg
  -- Bright black is what shells use for hints and comments, so it must not match the background.
  g.terminal_color_8 = colors.brown
  g.terminal_color_9 = colors.red1
  g.terminal_color_10 = colors.green
  g.terminal_color_11 = colors.yellow
  g.terminal_color_12 = colors.blue
  g.terminal_color_13 = colors.pink
  g.terminal_color_14 = colors.orange
  g.terminal_color_15 = colors.fg
  g.terminal_color_background = colors.bg
  g.terminal_color_foreground = colors.fg
end

---Fold the `italic_comment` shorthand into the styles table.
---
---An explicit `styles.comments.italic` always wins over the shorthand. `tbl_deep_extend` hands
---back nested tables by reference, so every style table is copied before being touched, which
---keeps both `DEFAULT_CONFIG` and the stored user configuration free of any mutation.
---
---@param configs LainDarkConfig
---@return nil
local function resolve_styles(configs)
  ---@type LainDarkStyles
  local styles = {}

  for key, style in pairs(configs.styles or {}) do
    styles[key] = vim.tbl_extend("force", {}, style)
  end

  local comments = styles.comments or {}
  if comments.italic == nil then
    comments.italic = configs.italic_comment or false
  end

  styles.comments = comments
  configs.styles = styles
end

---Resolve the effective configuration.
---
---@return LainDarkConfig
local function get_configs()
  local configs = tbl_deep_extend("force", DEFAULT_CONFIG, user_configs)
  local variant = resolve_variant(g.colors_name, configs.variant)

  configs.variant = variant
  configs.theme = theme_name_from_variant(variant)

  -- User palettes may be partial, so anything left out keeps the variant value. The palette
  -- module is cached by `require`, hence the copy.
  local palette = load_palette_for_variant(variant)
  configs.colors = vim.tbl_extend("force", {}, palette, configs.colors or {})

  resolve_styles(configs)

  return configs
end

---Apply highlight groups and terminal colors.
---
---@param configs LainDarkConfig
---@return nil
local function apply(configs)
  local palette = configs.colors
  if palette == nil then
    return
  end
  ---@cast palette LainPalette

  if configs.terminal_colors then
    apply_term_colors(palette)
  end

  local colors = require("laindark.util").extend(palette)
  local groups = require("laindark.groups").setup(configs, colors)

  local overrides = configs.overrides
  if type(overrides) == "function" then
    groups = override_groups(groups, overrides(colors))
  elseif type(overrides) == "table" then
    ---@cast overrides LainHighlightGroups
    groups = override_groups(groups, overrides)
  end

  for group, setting in pairs(groups) do
    nvim_set_hl(0, group, setting)
  end

  -- Runs last, since it reads the `Normal` group that was just defined.
  local sync_bg = configs.sync_terminal_bg
  if sync_bg == nil then
    sync_bg = configs.transparent_bg
  end
  if sync_bg then
    require("laindark.bg").setup()
  elseif package.loaded["laindark.bg"] then
    require("laindark.bg").disable()
  end
end

---Store user configuration.
---
---@param configs LainDarkConfig?
---@return nil
function M.setup(configs)
  if type(configs) == "table" then
    user_configs = tbl_deep_extend("force", user_configs, configs)
  end
end

---Drop every stored user configuration, restoring the defaults.
---
---@return nil
function M.reset()
  user_configs = {}
end

---Load the colorscheme.
---
---Accepts a full colorscheme name (`"laindark-cold"`) or a bare variant (`"cold"`).
---
---@param theme string?
---@return nil
function M.load(theme)
  if vim.fn.has("nvim-0.8") ~= 1 then
    vim.notify("lain-dark.nvim: you must use neovim 0.8 or higher!", vim.log.levels.ERROR)
    return
  end

  if g.colors_name then
    cmd("hi clear")
  end

  if vim.fn.exists("syntax_on") == 1 then
    cmd("syntax reset")
  end

  local theme_name = theme
  if theme_name ~= nil and PALETTE_MODULES[theme_name] ~= nil then
    ---@cast theme_name LainDarkVariant
    if theme_name == "default" then
      -- "laindark" follows the configured variant, so an explicit request has to replace it.
      user_configs.variant = "default"
    end
    theme_name = theme_name_from_variant(theme_name)
  end

  if theme_name == nil then
    theme_name =
      theme_name_from_variant(user_configs.variant or DEFAULT_CONFIG.variant or "default")
  end

  o.background = "dark"
  o.termguicolors = true
  g.colors_name = theme_name

  apply(get_configs())
end

---Return the effective configuration.
---
---@return LainDarkConfig
function M.configs()
  return get_configs()
end

---Return the active variant.
---
---@return LainDarkVariant
function M.variant()
  return get_configs().variant or "default"
end

---Return the palette of a variant, extended with the tones derived from it.
---
---User overrides from `setup({ colors = ... })` are applied on top of the variant palette.
---
---@param variant LainDarkVariant? defaults to the active variant
---@return LainColors
function M.colors_for(variant)
  local resolved = variant or resolve_variant(g.colors_name, user_configs.variant)
  local palette = load_palette_for_variant(resolved)

  if type(user_configs.colors) == "table" then
    palette = vim.tbl_extend("force", palette, user_configs.colors)
  end

  return require("laindark.util").extend(palette)
end

---Return the active palette, extended with the tones derived from it.
---
---@return LainColors
function M.colors()
  return M.colors_for(nil)
end

---Return the canonical colorscheme name of a variant.
---
---@param variant LainDarkVariant? defaults to the active variant
---@return LainThemeName
function M.theme_name(variant)
  return theme_name_from_variant(variant or M.variant())
end

---Return every variant this colorscheme ships.
---
---@return LainDarkVariant[]
function M.variants()
  return { "default", "soft", "cold" }
end

return M
