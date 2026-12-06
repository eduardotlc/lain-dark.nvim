---Core editor and user interface highlight groups.

---Build the editor highlight groups.
---
---@param c LainColors
---@param configs LainDarkConfig
---@return LainHighlightGroups
return function(c, configs)
  local transparent = configs.transparent_bg
  local normal_bg = transparent and "NONE" or c.bg
  local float_bg = transparent and "NONE" or c.surface
  local sidebar_bg = transparent and "NONE" or c.dim_bg

  local nc_bg = normal_bg
  if configs.dim_inactive and not transparent then
    nc_bg = c.dim_bg
  end

  return {
    Normal = { fg = c.fg, bg = normal_bg },
    NormalNC = { fg = c.fg, bg = nc_bg },
    NormalFloat = { fg = c.fg, bg = float_bg },
    NormalSB = { fg = c.fg, bg = sidebar_bg },
    FloatBorder = { fg = c.brown, bg = float_bg },
    FloatTitle = { fg = c.red1, bg = float_bg, bold = true },
    FloatFooter = { fg = c.purple, bg = float_bg },

    ErrorMsg = { fg = c.red2 },
    WarningMsg = { fg = c.yellow },
    ModeMsg = { fg = c.blue_fg, bold = true },
    MoreMsg = { fg = c.yellow },
    MsgArea = { fg = c.fg },
    MsgSeparator = { fg = c.border },
    Question = { fg = c.blue_fg },

    VertSplit = { fg = c.border },
    WinSeparator = { fg = c.border },
    Folded = { fg = c.opaque, bg = float_bg },
    FoldColumn = { fg = c.pink, bg = normal_bg },

    Search = { fg = c.bg, bg = c.orange_fg },
    CurSearch = { fg = c.bg, bg = c.yellow, bold = true },
    IncSearch = { fg = c.bg, bg = c.yellow, bold = true },
    Substitute = { fg = c.bg, bg = c.red2 },

    LineNr = { fg = c.brown_fg },
    LineNrAbove = { link = "LineNr" },
    LineNrBelow = { link = "LineNr" },
    CursorLineNr = { fg = c.pink, bold = true },
    MatchParen = { fg = c.fg, underline = true, bold = true },

    SignColumn = { fg = c.brown_fg, bg = normal_bg },
    CursorLine = { bg = c.cursorline_nc },
    CursorColumn = { link = "CursorLine" },
    ColorColumn = { link = "CursorLine" },
    CursorLineSign = { link = "CursorLine" },
    CursorLineFold = { link = "CursorLine" },
    Visual = { bg = c.selection },
    VisualNOS = { link = "Visual" },
    Cursor = { fg = c.bg, bg = c.fg },
    lCursor = { link = "Cursor" },
    CursorIM = { link = "Cursor" },
    TermCursor = { link = "Cursor" },

    Pmenu = { fg = c.fg, bg = float_bg },
    PmenuSel = { fg = c.fg, bg = c.selection, bold = true },
    PmenuKind = { fg = c.opaque, bg = float_bg },
    PmenuKindSel = { fg = c.opaque, bg = c.selection },
    PmenuExtra = { fg = c.brown_fg, bg = float_bg },
    PmenuExtraSel = { fg = c.opaque, bg = c.selection },
    PmenuMatch = { fg = c.match, bg = float_bg, bold = true },
    PmenuMatchSel = { fg = c.match, bg = c.selection, bold = true },
    PmenuBorder = { link = "FloatBorder" },
    ComplMatchIns = { fg = c.brown_fg },
    PreInsert = { fg = c.brown_fg },
    SnippetTabstop = { bg = c.reference },
    SnippetTabstopActive = { bg = c.reference, bold = true },
    WildMenu = { link = "PmenuSel" },
    PmenuSbar = { bg = float_bg },
    PmenuThumb = { bg = c.scrollbar },

    StatusLine = { fg = c.fg, bg = float_bg },
    StatusLineNC = { fg = c.brown_fg, bg = normal_bg },
    TabLine = { fg = c.brown_fg, bg = normal_bg },
    TabLineFill = { bg = normal_bg },
    TabLineSel = { fg = c.fg, bg = c.gray, bold = true },
    WinBar = { fg = c.fg, bg = normal_bg, bold = true },
    WinBarNC = { fg = c.brown_fg, bg = nc_bg },

    DiffAdd = { bg = c.diff_add },
    DiffDelete = { bg = c.diff_delete },
    DiffChange = { bg = c.diff_change },
    DiffText = { bg = c.diff_text },

    Added = { fg = c.green_fg },
    Changed = { fg = c.blue_fg },
    Removed = { fg = c.red2 },
    diffAdded = { link = "Added" },
    diffChanged = { link = "Changed" },
    diffRemoved = { link = "Removed" },
    diffOldFile = { fg = c.red_dark_fg },
    diffNewFile = { fg = c.green_fg },
    diffFile = { fg = c.tan },
    diffLine = { fg = c.purple },
    diffIndexLine = { fg = c.brown_fg },

    QuickFixLine = { bg = c.selection, bold = true },
    qfLineNr = { fg = c.brown_fg },
    qfFileName = { link = "Directory" },

    SpellBad = { undercurl = true, sp = c.error_fg },
    SpellCap = { undercurl = true, sp = c.yellow },
    SpellLocal = { undercurl = true, sp = c.blue_fg },
    SpellRare = { undercurl = true, sp = c.purple },

    OkMsg = { fg = c.green_fg },
    StderrMsg = { link = "ErrorMsg" },
    StdoutMsg = { fg = c.fg },
    StatusLineTerm = { link = "StatusLine" },
    StatusLineTermNC = { link = "StatusLineNC" },
    debugPC = { bg = c.diff_change },
    debugBreakpoint = { fg = c.error_fg, bg = c.error_bg },

    Directory = { fg = c.red1 },
    SpecialKey = { fg = c.brown_fg },
    Conceal = { fg = c.brown_fg },
    Whitespace = { fg = c.gray },
    EndOfBuffer = { fg = configs.show_end_of_buffer and c.brown or c.bg },
    NonText = { fg = c.dim },
    Ignore = { fg = c.gray },
  }
end
