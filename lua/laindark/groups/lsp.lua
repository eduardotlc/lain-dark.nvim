---Diagnostic, LSP and semantic token highlight groups.

---Build the LSP related highlight groups.
---
---@param c LainColors
---@param configs LainDarkConfig
---@return LainHighlightGroups
return function(c, configs)
  local transparent = configs.transparent_bg

  ---Return a virtual text background, or nothing when running transparent.
  ---
  ---@param color HexColor
  ---@return HexColor|nil
  local function virt_bg(color)
    if transparent then
      return nil
    end
    return color
  end

  return {
    DiagnosticError = { fg = c.error_fg },
    DiagnosticWarn = { fg = c.orange_fg },
    DiagnosticInfo = { fg = c.blue_fg },
    DiagnosticHint = { fg = c.green_fg },
    DiagnosticOk = { fg = c.yellow },

    DiagnosticVirtualTextError = { fg = c.error_fg, bg = virt_bg(c.error_bg) },
    DiagnosticVirtualTextWarn = { fg = c.orange_fg, bg = virt_bg(c.warn_bg) },
    DiagnosticVirtualTextInfo = { fg = c.blue_fg, bg = virt_bg(c.info_bg) },
    DiagnosticVirtualTextHint = { fg = c.green_fg, bg = virt_bg(c.hint_bg) },
    DiagnosticVirtualTextOk = { fg = c.yellow, bg = virt_bg(c.ok_bg) },

    DiagnosticUnderlineError = { undercurl = true, sp = c.purple },
    DiagnosticUnderlineWarn = { undercurl = true, sp = c.pink },
    DiagnosticUnderlineInfo = { undercurl = true, sp = c.blue_fg },
    DiagnosticUnderlineHint = { undercurl = true, sp = c.green_fg },
    DiagnosticUnderlineOk = { undercurl = true, sp = c.yellow },

    LspReferenceText = { bg = c.reference },
    LspReferenceRead = { link = "LspReferenceText" },
    LspReferenceWrite = { link = "LspReferenceText" },
    LspInlayHint = { fg = c.brown_fg, bg = virt_bg(c.inlay_bg) },

    -- Semantic tokens take priority over tree-sitter, so they link to its captures to keep both
    -- in agreement. A suffix such as "@lsp.type.string.lua" selects a filetype, not a subtype.
    ["@lsp.type.string"] = { link = "@string" },
    ["@lsp.type.operator"] = { link = "@operator" },
    ["@lsp.type.comment"] = {},
    ["@lsp.type.value"] = { link = "@value" },
    ["@lsp.type.number"] = { link = "@number" },
    ["@lsp.type.boolean"] = { link = "@boolean" },
    ["@lsp.type.character"] = { link = "@character" },
    ["@lsp.type.property"] = { link = "@property" },
    ["@lsp.type.attribute"] = { link = "@attribute" },
    ["@lsp.type.include"] = { link = "@include" },
    ["@lsp.type.import"] = { link = "@import" },
    ["@lsp.type.conceal"] = { link = "@conceal" },
    ["@lsp.type.error"] = { link = "@error" },
    ["@lsp.type.none"] = {},

    ["@lsp.type.class"] = { link = "@type" },
    ["@lsp.type.enum"] = { link = "@type" },
    ["@lsp.type.interface"] = { link = "@type" },
    ["@lsp.type.struct"] = { link = "@type" },
    ["@lsp.type.type"] = { link = "@type" },
    ["@lsp.type.typeParameter"] = { link = "@type" },
    ["@lsp.type.enumMember"] = { link = "@constant" },
    ["@lsp.type.decorator"] = { link = "@attribute" },
    ["@lsp.type.event"] = { link = "@label" },
    ["@lsp.type.function"] = { link = "@function" },
    ["@lsp.type.method"] = { link = "@function" },
    ["@lsp.type.macro"] = { link = "@function.macro" },
    ["@lsp.type.keyword"] = {},
    ["@lsp.type.modifier"] = { link = "@keyword" },
    ["@lsp.type.namespace"] = { link = "@module" },
    ["@lsp.type.parameter"] = { link = "@variable.parameter" },
    ["@lsp.type.regexp"] = { link = "@string.regexp" },

    -- Left to tree-sitter, whose captures are finer: builtins, `TODO` markers, return keywords.
    ["@lsp.type.variable"] = {},

    ["@lsp.mod.deprecated"] = { strikethrough = true },
    ["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
    ["@lsp.typemod.method.defaultLibrary"] = { link = "@function.builtin" },
    ["@lsp.typemod.variable.defaultLibrary"] = { link = "@variable.builtin" },

    LspCodeLens = { fg = c.brown_fg },
    LspCodeLensSeparator = { fg = c.border },
    LspSignatureActiveParameter = { fg = c.peru, bold = true, underline = true },
    LspInfoBorder = { link = "FloatBorder" },
    DiagnosticUnnecessary = { fg = c.brown_fg },
    DiagnosticDeprecated = { strikethrough = true, sp = c.brown_fg },
  }
end
