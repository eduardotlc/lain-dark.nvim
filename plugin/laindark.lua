-- User commands of the LainDark colorscheme.
--
-- Kept free of any require at load time, so installing the plugin costs nothing until the
-- colorscheme or one of its commands is actually used.

if vim.g.loaded_laindark then
  return
end
vim.g.loaded_laindark = true

local VARIANTS = { "default", "soft", "cold" }
local COMPLETIONS = { "default", "soft", "cold", "transparent", "info", "reload" }

---Return the LainDark colorscheme to reload, even while another colorscheme is active.
---
---@return string
local function current_theme()
  local lain = require("laindark")
  local name = vim.g.colors_name

  for _, variant in ipairs(VARIANTS) do
    if name == lain.theme_name(variant) then
      return name
    end
  end

  return lain.theme_name()
end

---Load a variant and remember it for later reloads.
---
---@param variant string
---@return nil
local function switch_variant(variant)
  local lain = require("laindark")

  lain.setup({ variant = variant })
  ---@cast variant LainDarkVariant
  vim.cmd.colorscheme(lain.theme_name(variant))
end

---Toggle the transparent background and redraw the colorscheme.
---
---@return nil
local function toggle_transparent()
  local lain = require("laindark")
  local transparent = not lain.configs().transparent_bg

  lain.setup({ transparent_bg = transparent })
  vim.cmd.colorscheme(current_theme())

  vim.notify(
    ("LainDark: transparent background %s"):format(transparent and "on" or "off"),
    vim.log.levels.INFO
  )
end

---Echo the active variant and the resolved configuration highlights.
---
---@return nil
local function show_info()
  local lain = require("laindark")
  local configs = lain.configs()

  vim.notify(
    table.concat({
      "LainDark",
      "  variant:      " .. tostring(configs.variant),
      "  colorscheme:  " .. tostring(vim.g.colors_name),
      "  transparent:  " .. tostring(configs.transparent_bg),
      "  dim inactive: " .. tostring(configs.dim_inactive),
    }, "\n"),
    vim.log.levels.INFO
  )
end

vim.api.nvim_create_user_command("LainDark", function(opts)
  local argument = opts.fargs[1]

  if argument == nil or argument == "info" then
    return show_info()
  end

  if argument == "transparent" then
    return toggle_transparent()
  end

  if argument == "reload" then
    return vim.cmd.colorscheme(current_theme())
  end

  if vim.tbl_contains(VARIANTS, argument) then
    return switch_variant(argument)
  end

  vim.notify(("LainDark: unknown argument '%s'"):format(argument), vim.log.levels.ERROR)
end, {
  nargs = "?",
  desc = "Switch the LainDark variant, or toggle its options",
  complete = function(lead)
    return vim.tbl_filter(function(candidate)
      return candidate:find(lead, 1, true) == 1
    end, COMPLETIONS)
  end,
})
