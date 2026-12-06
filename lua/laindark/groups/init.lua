---Assemble every highlight group of the colorscheme.

---@alias LainHighlightGroups table<string, vim.api.keyset.highlight>

local util = require("laindark.util")

---Modules are merged in order, so later entries may refine earlier ones.
---
---@type string[]
local MODULES = {
  "laindark.groups.editor",
  "laindark.groups.syntax",
  "laindark.groups.treesitter",
  "laindark.groups.lsp",
  "laindark.groups.filetypes",
  "laindark.groups.plugins",
}

local M = {}

---Setup highlight groups.
---
---@param configs LainDarkConfig
---@param colors LainColors? already extended palette, derived from `configs.colors` when omitted
---@return LainHighlightGroups
---@nodiscard
function M.setup(configs, colors)
  local palette = configs.colors
  assert(palette ~= nil, "Must pass colors")
  ---@cast palette LainPalette

  local c = colors or util.extend(palette)

  ---@type LainHighlightGroups
  local groups = {}

  for _, module in ipairs(MODULES) do
    for name, setting in pairs(require(module)(c, configs)) do
      groups[name] = setting
    end
  end

  return groups
end

return M
