---Third party plugin highlight groups.
---
---Colors are assigned by role, so every plugin speaks the same language: `peru` marks what matched
---or which key to press, `red2` titles, `tan` and `red1` files and folders, `brown_fg` secondary
---text. Green, blue and red2 always mean added, changed and removed.

---LSP symbol and completion kinds, shared by every plugin listing them.
---
---@type table<string, string[]> kinds by palette key
local KINDS = {
  fg = { "Text", "Variable", "Operator", "Object" },
  tan = { "Field", "Property", "File", "Key" },
  red1 = { "Constant", "Value", "Number", "Boolean", "EnumMember", "Unit", "Null", "Folder" },
  red2 = { "String" },
  peru = { "Function", "Method", "Constructor" },
  yellow = { "Class", "Struct" },
  opaque = { "Interface", "Enum", "TypeParameter", "Array" },
  orange_fg = { "Keyword" },
  purple = { "Module", "Namespace", "Package" },
  pink = { "Event", "Color" },
  blue_fg = { "Reference" },
  green_fg = { "Snippet" },
}

---Group name of a kind, per plugin.
---
---@type string[]
local KIND_FORMATS = {
  "CmpItemKind%s",
  "BlinkCmpKind%s",
  "NoiceCompletionItemKind%s",
  "TroubleIcon%s",
  "NavicIcons%s",
  "Aerial%sIcon",
  "SnacksPickerIcon%s",
}

---Accent of each todo-comments keyword.
---
---@type table<string, string>
local TODO_KEYWORDS = {
  FIX = "error_fg",
  TODO = "yellow",
  HACK = "peru",
  WARN = "orange_fg",
  PERF = "purple",
  NOTE = "green_fg",
  TEST = "tan",
  HINT = "green_fg",
  DEBUG = "pink",
  CHECK = "opaque",
  INFO = "blue_fg",
}

---Accent of each notification level.
---
---@type table<string, string>
local LEVELS = {
  Error = "error_fg",
  Warn = "orange_fg",
  Info = "blue_fg",
  Debug = "brown_fg",
  Trace = "purple",
}

---Accent of each icon color name, as used by mini.icons and which-key.
---
---@type table<string, string>
local ICONS = {
  Azure = "blue_fg",
  Blue = "blue_fg",
  Cyan = "tan",
  Green = "green_fg",
  Grey = "brown_fg",
  Orange = "peru",
  Purple = "purple",
  Red = "red2",
  Yellow = "yellow",
}

---Build the plugin highlight groups.
---
---@param c LainColors
---@param configs LainDarkConfig
---@return LainHighlightGroups
return function(c, configs)
  local util = require("laindark.util")
  local transparent = configs.transparent_bg
  local float_bg = transparent and "NONE" or c.surface
  local sidebar_bg = transparent and "NONE" or c.dim_bg
  local bar_bg = transparent and "NONE" or c.dim_bg
  local tab_bg = transparent and "NONE" or c.bg

  ---Return a solid label, dark text over an accent.
  ---
  ---@param accent HexColor
  ---@return vim.api.keyset.highlight
  local function label(accent)
    return { fg = c.bg, bg = accent, bold = true }
  end

  local title = { fg = c.red2, bold = true }
  local subtitle = { fg = c.tan, bold = true }
  local match = { fg = c.match, bold = true }
  local key = { fg = c.peru }
  local muted = { fg = c.brown_fg }
  local text = { fg = c.fg }
  local folder = { fg = c.red1 }
  local file_icon = { fg = c.tan }
  local added = { fg = c.green_fg }
  local changed = { fg = c.blue_fg }
  local removed = { fg = c.red2 }
  local conflict = { fg = c.orange_fg }
  local line = { fg = c.border }
  local float = { link = "NormalFloat" }
  local border = { link = "FloatBorder" }
  local selected = { bg = c.selection }
  local sidebar = { fg = c.fg, bg = sidebar_bg }

  ---@type LainHighlightGroups
  local groups = {
    -- telescope.nvim --------------------------------------------------------
    TelescopeNormal = float,
    TelescopeBorder = border,
    TelescopeTitle = title,
    TelescopePromptTitle = title,
    TelescopeResultsTitle = subtitle,
    TelescopePreviewTitle = subtitle,
    TelescopePromptPrefix = key,
    TelescopePromptCounter = muted,
    TelescopeSelection = { fg = c.fg, bg = c.selection, bold = true },
    TelescopeSelectionCaret = { fg = c.match, bg = c.selection },
    TelescopeMultiSelection = { fg = c.yellow },
    TelescopeMultiIcon = { fg = c.yellow },
    TelescopeMatching = match,
    TelescopePreviewLine = selected,
    TelescopePreviewMatch = { link = "Search" },
    TelescopeResultsComment = muted,
    TelescopeResultsLineNr = muted,
    TelescopeResultsIdentifier = text,
    TelescopeResultsDiffAdd = added,
    TelescopeResultsDiffChange = changed,
    TelescopeResultsDiffDelete = removed,
    TelescopeResultsDiffUntracked = muted,

    -- fzf-lua ---------------------------------------------------------------
    FzfLuaNormal = float,
    FzfLuaBorder = border,
    FzfLuaTitle = title,
    FzfLuaTitleFlags = { fg = c.fg, bg = c.selection },
    FzfLuaPreviewNormal = float,
    FzfLuaPreviewBorder = border,
    FzfLuaPreviewTitle = subtitle,
    FzfLuaHelpNormal = float,
    FzfLuaHelpBorder = border,
    FzfLuaCursor = { link = "Cursor" },
    FzfLuaCursorLine = { link = "CursorLine" },
    FzfLuaCursorLineNr = { link = "CursorLineNr" },
    FzfLuaSearch = { link = "IncSearch" },
    FzfLuaScrollBorderEmpty = border,
    FzfLuaScrollBorderFull = { fg = c.opaque },
    FzfLuaScrollFloatEmpty = { bg = float_bg },
    FzfLuaScrollFloatFull = { bg = c.scrollbar },
    FzfLuaHeaderBind = key,
    FzfLuaHeaderText = { fg = c.opaque },
    FzfLuaPathColNr = muted,
    FzfLuaPathLineNr = { fg = c.green_fg },
    FzfLuaBufId = muted,
    FzfLuaBufName = { fg = c.tan },
    FzfLuaBufNr = { fg = c.yellow },
    FzfLuaBufLineNr = muted,
    FzfLuaBufFlagCur = { fg = c.red2 },
    FzfLuaBufFlagAlt = { fg = c.blue_fg },
    FzfLuaTabTitle = subtitle,
    FzfLuaTabMarker = match,
    FzfLuaDirIcon = folder,
    FzfLuaDirPart = muted,
    FzfLuaFilePart = text,
    FzfLuaLiveSym = key,
    FzfLuaLivePrompt = key,
    FzfLuaCmdEx = { fg = c.orange_fg },
    FzfLuaCmdBuf = { fg = c.green_fg },
    FzfLuaCmdGlobal = { fg = c.tan },
    FzfLuaFzfNormal = float,
    FzfLuaFzfCursorLine = { fg = c.fg, bg = c.selection },
    FzfLuaFzfMatch = match,
    FzfLuaFzfBorder = border,
    FzfLuaFzfScrollbar = { fg = c.brown_fg },
    FzfLuaFzfSeparator = line,
    FzfLuaFzfGutter = { bg = float_bg },
    FzfLuaFzfHeader = { fg = c.opaque },
    FzfLuaFzfInfo = muted,
    FzfLuaFzfPointer = { fg = c.red2 },
    FzfLuaFzfMarker = { fg = c.yellow },
    FzfLuaFzfSpinner = { fg = c.purple },
    FzfLuaFzfPrompt = key,
    FzfLuaFzfQuery = text,

    -- nvim-cmp --------------------------------------------------------------
    CmpDocumentation = float,
    CmpDocumentationBorder = border,
    CmpItemAbbr = text,
    CmpItemAbbrDeprecated = { fg = c.brown_fg, strikethrough = true },
    CmpItemAbbrMatch = match,
    CmpItemAbbrMatchFuzzy = key,
    CmpItemMenu = muted,
    CmpItemKind = { fg = c.opaque },

    -- blink.cmp -------------------------------------------------------------
    BlinkCmpMenu = { link = "Pmenu" },
    BlinkCmpMenuBorder = border,
    BlinkCmpMenuSelection = { link = "PmenuSel" },
    BlinkCmpScrollBarThumb = { link = "PmenuThumb" },
    BlinkCmpScrollBarGutter = { link = "PmenuSbar" },
    BlinkCmpLabel = text,
    BlinkCmpLabelDeprecated = { fg = c.brown_fg, strikethrough = true },
    BlinkCmpLabelMatch = match,
    BlinkCmpLabelDetail = muted,
    BlinkCmpLabelDescription = muted,
    BlinkCmpKind = { fg = c.opaque },
    BlinkCmpSource = muted,
    BlinkCmpGhostText = muted,
    BlinkCmpDoc = float,
    BlinkCmpDocBorder = border,
    BlinkCmpDocSeparator = line,
    BlinkCmpSignatureHelp = float,
    BlinkCmpSignatureHelpBorder = border,
    BlinkCmpSignatureHelpActiveParameter = { link = "LspSignatureActiveParameter" },

    -- LuaSnip ---------------------------------------------------------------
    LuasnipInsertNodeActive = { bg = c.reference },
    LuasnipChoiceNodeActive = { bg = c.reference, bold = true },

    -- render-markdown.nvim --------------------------------------------------
    RenderMarkdownCode = { bg = float_bg },
    RenderMarkdownCodeBorder = { fg = c.brown_fg, bg = float_bg },
    RenderMarkdownCodeInfo = { fg = c.opaque },
    RenderMarkdownCodeFallback = text,
    RenderMarkdownCodeInline = { fg = c.peru, bg = float_bg },
    RenderMarkdownInlineHighlight = { fg = c.bg, bg = c.yellow },
    RenderMarkdownQuote = { link = "@markup.quote" },
    RenderMarkdownQuote1 = { fg = c.red1 },
    RenderMarkdownQuote2 = { fg = c.peru },
    RenderMarkdownQuote3 = { fg = c.yellow },
    RenderMarkdownQuote4 = { fg = c.purple },
    RenderMarkdownQuote5 = { fg = c.blue_fg },
    RenderMarkdownQuote6 = { fg = c.opaque },
    RenderMarkdownBullet = { fg = c.red1 },
    RenderMarkdownDash = line,
    RenderMarkdownSign = { link = "SignColumn" },
    RenderMarkdownMath = { link = "@markup.math" },
    RenderMarkdownIndent = line,
    RenderMarkdownHtmlComment = { link = "Comment" },
    RenderMarkdownLink = { fg = c.blue_fg, underline = true },
    RenderMarkdownLinkTitle = { fg = c.purple },
    RenderMarkdownWikiLink = { fg = c.purple, underline = true },
    RenderMarkdownChecked = added,
    RenderMarkdownUnchecked = muted,
    RenderMarkdownTodo = { fg = c.yellow },
    RenderMarkdownTableHead = subtitle,
    RenderMarkdownTableRow = { fg = c.brown_fg },
    RenderMarkdownSuccess = { fg = c.green_fg, bold = true },
    RenderMarkdownInfo = { fg = c.blue_fg, bold = true },
    RenderMarkdownHint = { fg = c.purple, bold = true },
    RenderMarkdownWarn = { fg = c.orange_fg, bold = true },
    RenderMarkdownError = { fg = c.error_fg, bold = true },

    -- headlines.nvim --------------------------------------------------------
    CodeBlock = { bg = float_bg },
    Dash = line,
    Quote = { link = "@markup.quote" },

    -- noice.nvim ------------------------------------------------------------
    NoiceCmdline = text,
    NoiceCmdlineIcon = key,
    NoiceCmdlineIconSearch = { fg = c.yellow },
    NoiceCmdlinePrompt = subtitle,
    NoiceCmdlinePopup = float,
    NoiceCmdlinePopupBorder = border,
    NoiceCmdlinePopupBorderSearch = { fg = c.yellow, bg = float_bg },
    NoiceCmdlinePopupTitle = title,
    NoiceConfirm = float,
    NoiceConfirmBorder = border,
    NoiceCursor = { link = "Cursor" },
    NoiceMini = { fg = c.opaque, bg = float_bg },
    NoicePopup = float,
    NoicePopupBorder = border,
    NoicePopupmenu = { link = "Pmenu" },
    NoicePopupmenuBorder = border,
    NoicePopupmenuMatch = match,
    NoicePopupmenuSelected = { link = "PmenuSel" },
    NoiceScrollbar = { link = "PmenuSbar" },
    NoiceScrollbarThumb = { link = "PmenuThumb" },
    NoiceSplit = float,
    NoiceSplitBorder = border,
    NoiceVirtualText = { fg = c.yellow },
    NoiceFormatProgressDone = label(c.peru),
    NoiceFormatProgressTodo = { fg = c.fg, bg = c.gray },
    NoiceFormatEvent = muted,
    NoiceFormatKind = muted,
    NoiceFormatDate = { fg = c.opaque },
    NoiceFormatTitle = title,
    NoiceLspProgressSpinner = { fg = c.purple },
    NoiceLspProgressTitle = muted,
    NoiceLspProgressClient = subtitle,
    NoiceCompletionItemKindDefault = { fg = c.opaque },

    -- nvim-notify -----------------------------------------------------------
    NotifyBackground = { bg = c.bg },
    NotifyLogTime = muted,
    NotifyLogTitle = title,

    -- which-key.nvim --------------------------------------------------------
    WhichKey = key,
    WhichKeyNormal = float,
    WhichKeyBorder = border,
    WhichKeyTitle = { link = "FloatTitle" },
    WhichKeySeparator = muted,
    WhichKeyGroup = { fg = c.red1 },
    WhichKeyDesc = text,
    WhichKeyValue = muted,
    WhichKeyIcon = file_icon,

    -- trouble.nvim ----------------------------------------------------------
    TroubleNormal = float,
    TroubleNormalNC = float,
    TroubleText = text,
    TroublePreview = selected,
    TroubleFilename = { fg = c.tan },
    TroubleBasename = { fg = c.tan },
    TroubleDirectory = folder,
    TroubleIconDirectory = folder,
    TroubleSource = muted,
    TroubleCode = muted,
    TroublePos = muted,
    TroubleCount = { fg = c.match, bg = c.gray, bold = true },
    TroubleIndent = line,
    TroubleIndentFoldClosed = { fg = c.opaque },

    -- bookmarks.nvim --------------------------------------------------------
    BookMarksAdd = { fg = c.peru },
    BookMarksAddNr = { fg = c.peru },
    BookMarksAddLn = { bg = c.warn_bg },
    BookMarksAnn = { fg = c.yellow },
    BookMarksAnnNr = { fg = c.yellow },
    BookMarksAnnLn = { bg = c.warn_bg },
    BookMarksVirtText = muted,

    -- nvim-treesitter-context -----------------------------------------------
    TreesitterContext = { bg = float_bg },
    TreesitterContextLineNumber = { fg = c.brown_fg, bg = float_bg },
    TreesitterContextBottom = { underline = true, sp = c.border },
    TreesitterContextLineNumberBottom = { underline = true, sp = c.border },
    TreesitterContextSeparator = line,

    -- rainbow-delimiters.nvim -----------------------------------------------
    RainbowDelimiterRed = { fg = c.red1 },
    RainbowDelimiterYellow = { fg = c.yellow },
    RainbowDelimiterBlue = { fg = c.blue_fg },
    RainbowDelimiterOrange = { fg = c.peru },
    RainbowDelimiterGreen = { fg = c.green_fg },
    RainbowDelimiterViolet = { fg = c.purple },
    RainbowDelimiterCyan = { fg = c.opaque },

    -- gitsigns.nvim / vim-gitgutter -----------------------------------------
    GitSignsAdd = added,
    GitSignsChange = changed,
    GitSignsDelete = removed,
    GitSignsTopdelete = removed,
    GitSignsChangedelete = conflict,
    GitSignsUntracked = muted,
    GitSignsAddLn = { link = "DiffAdd" },
    GitSignsChangeLn = { link = "DiffChange" },
    GitSignsDeleteLn = { link = "DiffDelete" },
    GitSignsAddInline = { bg = util.blend(c.green, c.bg, 0.35) },
    GitSignsChangeInline = { link = "DiffText" },
    GitSignsDeleteInline = { bg = util.blend(c.red2, c.bg, 0.30) },
    GitSignsAddPreview = { link = "DiffAdd" },
    GitSignsDeletePreview = { link = "DiffDelete" },
    GitSignsCurrentLineBlame = muted,
    GitGutterAdd = added,
    GitGutterChange = changed,
    GitGutterDelete = removed,
    GitGutterChangeDelete = conflict,

    -- diffview.nvim ---------------------------------------------------------
    DiffviewNormal = { link = "NormalSB" },
    DiffviewFilePanelTitle = title,
    DiffviewFilePanelCounter = key,
    DiffviewFilePanelFileName = text,
    DiffviewFilePanelPath = muted,
    DiffviewFilePanelInsertions = added,
    DiffviewFilePanelDeletions = removed,
    DiffviewStatusAdded = added,
    DiffviewStatusModified = changed,
    DiffviewStatusDeleted = removed,
    DiffviewStatusRenamed = { fg = c.purple },
    DiffviewStatusUntracked = muted,
    DiffviewFolderName = folder,
    DiffviewFolderSign = folder,

    -- neogit ----------------------------------------------------------------
    NeogitBranch = title,
    NeogitRemote = { fg = c.green_fg, bold = true },
    NeogitHunkHeader = { fg = c.opaque, bg = c.surface },
    NeogitHunkHeaderHighlight = { fg = c.tan, bg = c.gray, bold = true },
    NeogitDiffContext = text,
    NeogitDiffContextHighlight = { bg = c.surface },
    NeogitDiffAdd = { fg = c.green_fg, bg = c.diff_add },
    NeogitDiffAddHighlight = { fg = c.green_fg, bg = c.diff_add },
    NeogitDiffDelete = { fg = c.red2, bg = c.diff_delete },
    NeogitDiffDeleteHighlight = { fg = c.red2, bg = c.diff_delete },

    -- indent-blankline.nvim -------------------------------------------------
    IblIndent = line,
    IblWhitespace = line,
    IblScope = { fg = c.indent_scope },
    IndentBlanklineChar = line,
    IndentBlanklineContextChar = { fg = c.indent_scope },

    -- vim-illuminate --------------------------------------------------------
    IlluminatedWordText = { link = "LspReferenceText" },
    IlluminatedWordRead = { link = "LspReferenceRead" },
    IlluminatedWordWrite = { link = "LspReferenceWrite" },

    -- flash.nvim / leap.nvim / hop.nvim -------------------------------------
    FlashBackdrop = muted,
    FlashLabel = label(c.peru),
    FlashMatch = { fg = c.fg, bg = c.gray },
    FlashCurrent = { link = "IncSearch" },
    FlashPrompt = float,
    FlashPromptIcon = key,
    LeapBackdrop = muted,
    LeapLabel = label(c.peru),
    LeapLabelPrimary = label(c.peru),
    LeapLabelSecondary = label(c.purple),
    LeapMatch = { fg = c.peru, bold = true, underline = true },
    HopNextKey = match,
    HopNextKey1 = { fg = c.yellow, bold = true },
    HopNextKey2 = { fg = c.opaque },
    HopUnmatched = muted,

    -- nvim-tree.lua ---------------------------------------------------------
    NvimTreeNormal = sidebar,
    NvimTreeNormalNC = sidebar,
    NvimTreeWinSeparator = { fg = c.border, bg = sidebar_bg },
    NvimTreeRootFolder = title,
    NvimTreeFolderName = folder,
    NvimTreeOpenedFolderName = { fg = c.red1, bold = true },
    NvimTreeEmptyFolderName = folder,
    NvimTreeFolderIcon = { fg = c.red2 },
    NvimTreeFileIcon = file_icon,
    NvimTreeOpenedFile = { fg = c.fg, bold = true },
    NvimTreeSpecialFile = { fg = c.opaque, underline = true },
    NvimTreeExecFile = { fg = c.yellow },
    NvimTreeImageFile = { fg = c.purple },
    NvimTreeSymlink = { fg = c.blue_fg },
    NvimTreeIndentMarker = line,
    NvimTreeCursorLine = selected,
    NvimTreeGitDirty = changed,
    NvimTreeGitNew = added,
    NvimTreeGitDeleted = removed,
    NvimTreeGitStaged = added,
    NvimTreeGitMerge = conflict,
    NvimTreeGitRenamed = { fg = c.purple },

    -- neo-tree.nvim ---------------------------------------------------------
    NeoTreeNormal = sidebar,
    NeoTreeNormalNC = sidebar,
    NeoTreeWinSeparator = { fg = c.border, bg = sidebar_bg },
    NeoTreeTitleBar = label(c.red1),
    NeoTreeRootName = title,
    NeoTreeDirectoryName = folder,
    NeoTreeDirectoryIcon = { fg = c.red2 },
    NeoTreeFileName = text,
    NeoTreeFileIcon = file_icon,
    NeoTreeSymbolicLinkTarget = { fg = c.blue_fg },
    NeoTreeIndentMarker = line,
    NeoTreeExpander = muted,
    NeoTreeDimText = muted,
    NeoTreeCursorLine = selected,
    NeoTreeGitAdded = added,
    NeoTreeGitModified = changed,
    NeoTreeGitDeleted = removed,
    NeoTreeGitStaged = added,
    NeoTreeGitUntracked = muted,
    NeoTreeGitConflict = conflict,

    -- NERDTree --------------------------------------------------------------
    NERDTreeDir = folder,
    NERDTreeDirSlash = muted,
    NERDTreeOpenable = muted,
    NERDTreeClosable = { fg = c.red2 },
    NERDTreeFile = text,
    NERDTreeExecFile = { fg = c.yellow },
    NERDTreeUp = muted,
    NERDTreeCWD = title,
    NERDTreeHelp = muted,
    NERDTreeHelpKey = key,
    NERDTreeHelpCommand = { fg = c.tan },
    NERDTreeHelpTitle = title,
    NERDTreeToggleOn = added,
    NERDTreeToggleOff = removed,
    NERDTreeLinkTarget = { fg = c.blue_fg },
    NERDTreeLinkFile = { fg = c.blue_fg },
    NERDTreeLinkDir = { fg = c.blue_fg },
    NERDTreeFlags = { fg = c.peru },
    NERDTreeRO = { fg = c.red_dark_fg },
    NERDTreeBookmark = { fg = c.yellow },
    NERDTreeBookmarkName = { fg = c.yellow },
    NERDTreeBookmarksHeader = subtitle,
    NERDTreePart = line,
    NERDTreePartFile = line,

    -- oil.nvim --------------------------------------------------------------
    OilDir = folder,
    OilDirIcon = { fg = c.red2 },
    OilFile = text,
    OilLink = { fg = c.blue_fg },
    OilLinkTarget = muted,
    OilCreate = added,
    OilDelete = removed,
    OilMove = { fg = c.peru },
    OilCopy = { fg = c.purple },
    OilChange = changed,

    -- bufferline.nvim -------------------------------------------------------
    BufferLineFill = { bg = bar_bg },
    BufferLineBackground = { fg = c.brown_fg, bg = bar_bg },
    BufferLineBufferVisible = { fg = c.opaque, bg = bar_bg },
    BufferLineBufferSelected = { fg = c.fg, bg = tab_bg, bold = true },
    BufferLineIndicatorSelected = { fg = c.peru, bg = tab_bg },
    BufferLineSeparator = { fg = c.dim_bg, bg = bar_bg },
    BufferLineModified = { fg = c.yellow, bg = bar_bg },
    BufferLineModifiedVisible = { fg = c.yellow, bg = bar_bg },
    BufferLineModifiedSelected = { fg = c.yellow, bg = tab_bg },
    BufferLineCloseButton = { fg = c.brown_fg, bg = bar_bg },
    BufferLineCloseButtonSelected = { fg = c.red2, bg = tab_bg },
    BufferLineDuplicate = { fg = c.brown_fg, bg = bar_bg },
    BufferLineDuplicateSelected = { fg = c.opaque, bg = tab_bg },
    BufferLineTab = { fg = c.brown_fg, bg = bar_bg },
    BufferLineTabSelected = { fg = c.peru, bg = tab_bg, bold = true },

    -- lazy.nvim -------------------------------------------------------------
    LazyNormal = float,
    LazyButton = { fg = c.fg, bg = c.gray },
    LazyButtonActive = label(c.red1),
    LazyH1 = label(c.red2),
    LazyH2 = subtitle,
    LazyComment = muted,
    LazyProgressDone = { fg = c.peru },
    LazyProgressTodo = line,
    LazyProp = muted,
    LazyValue = { fg = c.tan },
    LazySpecial = key,
    LazyDir = folder,
    LazyUrl = { fg = c.blue_fg, underline = true },
    LazyCommit = { fg = c.yellow },
    LazyCommitIssue = { fg = c.red2 },
    LazyCommitType = { fg = c.purple, bold = true },
    LazyCommitScope = { fg = c.opaque },
    LazyReasonCmd = { fg = c.peru },
    LazyReasonEvent = { fg = c.yellow },
    LazyReasonFt = { fg = c.green_fg },
    LazyReasonImport = { fg = c.red1 },
    LazyReasonKeys = { fg = c.tan },
    LazyReasonPlugin = { fg = c.purple },
    LazyReasonRuntime = { fg = c.blue_fg },
    LazyReasonSource = { fg = c.opaque },
    LazyReasonStart = { fg = c.red2 },

    -- mason.nvim ------------------------------------------------------------
    MasonNormal = float,
    MasonHeader = label(c.red2),
    MasonHeaderSecondary = label(c.red1),
    MasonHeading = subtitle,
    MasonHighlight = key,
    MasonHighlightBlock = label(c.peru),
    MasonHighlightBlockBold = label(c.peru),
    MasonMuted = muted,
    MasonMutedBlock = { fg = c.fg, bg = c.gray },
    MasonMutedBlockBold = { fg = c.fg, bg = c.gray, bold = true },
    MasonError = { fg = c.error_fg },
    MasonWarning = { fg = c.orange_fg },

    -- nvim-dap / nvim-dap-ui ------------------------------------------------
    DapBreakpoint = { fg = c.error_fg },
    DapBreakpointCondition = { fg = c.peru },
    DapBreakpointRejected = muted,
    DapLogPoint = { fg = c.blue_fg },
    DapStopped = { fg = c.yellow },
    DapStoppedLine = { bg = c.warn_bg },
    DapUIBreakpointsCurrentLine = { fg = c.yellow, bold = true },
    DapUIBreakpointsDisabledLine = muted,
    DapUIBreakpointsInfo = { fg = c.blue_fg },
    DapUIBreakpointsPath = { fg = c.tan },
    DapUIDecoration = muted,
    DapUIFloatBorder = border,
    DapUILineNumber = muted,
    DapUIModifiedValue = match,
    DapUIPlayPause = added,
    DapUIRestart = added,
    DapUIScope = title,
    DapUISource = { fg = c.tan },
    DapUIStepBack = { fg = c.blue_fg },
    DapUIStepInto = { fg = c.blue_fg },
    DapUIStepOut = { fg = c.blue_fg },
    DapUIStepOver = { fg = c.blue_fg },
    DapUIStop = { fg = c.error_fg },
    DapUIStoppedThread = { fg = c.yellow },
    DapUIThread = { fg = c.green_fg },
    DapUIType = { fg = c.opaque },
    DapUIValue = text,
    DapUIVariable = { fg = c.tan },
    DapUIWatchesEmpty = muted,
    DapUIWatchesError = { fg = c.error_fg },
    DapUIWatchesValue = { fg = c.green_fg },

    -- aerial.nvim / nvim-navic ----------------------------------------------
    AerialNormal = sidebar,
    AerialLine = { bg = c.selection, bold = true },
    AerialGuide = line,
    NavicText = { fg = c.opaque },
    NavicSeparator = muted,

    -- mini.nvim -------------------------------------------------------------
    MiniClueBorder = border,
    MiniClueDescGroup = { fg = c.red1 },
    MiniClueDescSingle = text,
    MiniClueNextKey = key,
    MiniClueNextKeyWithPostkeys = { fg = c.red2 },
    MiniClueSeparator = muted,
    MiniClueTitle = { link = "FloatTitle" },
    MiniCompletionActiveParameter = { link = "LspSignatureActiveParameter" },
    MiniCursorword = { link = "LspReferenceText" },
    MiniCursorwordCurrent = { link = "LspReferenceText" },
    MiniDiffSignAdd = added,
    MiniDiffSignChange = changed,
    MiniDiffSignDelete = removed,
    MiniDiffOverAdd = { link = "DiffAdd" },
    MiniDiffOverChange = { link = "DiffText" },
    MiniDiffOverContext = { link = "DiffChange" },
    MiniDiffOverDelete = { link = "DiffDelete" },
    MiniFilesBorder = border,
    MiniFilesBorderModified = { fg = c.peru, bg = float_bg },
    MiniFilesCursorLine = selected,
    MiniFilesDirectory = folder,
    MiniFilesFile = text,
    MiniFilesNormal = float,
    MiniFilesTitle = { fg = c.brown_fg, bg = float_bg },
    MiniFilesTitleFocused = { link = "FloatTitle" },
    MiniHipatternsFixme = label(c.error_fg),
    MiniHipatternsHack = label(c.peru),
    MiniHipatternsNote = label(c.green_fg),
    MiniHipatternsTodo = label(c.yellow),
    MiniIndentscopeSymbol = { fg = c.indent_scope },
    MiniJump = label(c.peru),
    MiniJump2dDim = muted,
    MiniJump2dSpot = match,
    MiniJump2dSpotAhead = { fg = c.opaque },
    MiniJump2dSpotUnique = { fg = c.yellow, bold = true },
    MiniMapNormal = float,
    MiniMapSymbolLine = key,
    MiniMapSymbolView = muted,
    MiniNotifyBorder = border,
    MiniNotifyNormal = float,
    MiniNotifyTitle = { link = "FloatTitle" },
    MiniPickBorder = border,
    MiniPickBorderBusy = { fg = c.peru, bg = float_bg },
    MiniPickBorderText = { link = "FloatTitle" },
    MiniPickHeader = { fg = c.opaque },
    MiniPickIconDirectory = folder,
    MiniPickIconFile = file_icon,
    MiniPickMatchCurrent = selected,
    MiniPickMatchMarked = { bg = c.reference },
    MiniPickMatchRanges = match,
    MiniPickNormal = float,
    MiniPickPreviewLine = selected,
    MiniPickPreviewRegion = { link = "IncSearch" },
    MiniPickPrompt = { fg = c.fg, bg = float_bg },
    MiniPickPromptCaret = { fg = c.peru, bg = float_bg },
    MiniPickPromptPrefix = { fg = c.peru, bg = float_bg },
    MiniStarterFooter = muted,
    MiniStarterHeader = title,
    MiniStarterInactive = muted,
    MiniStarterItem = text,
    MiniStarterItemBullet = line,
    MiniStarterItemPrefix = key,
    MiniStarterSection = subtitle,
    MiniStarterQuery = { fg = c.yellow },
    MiniStatuslineDevinfo = { fg = c.tan, bg = c.gray },
    MiniStatuslineFileinfo = { fg = c.tan, bg = c.gray },
    MiniStatuslineFilename = { fg = c.opaque, bg = float_bg },
    MiniStatuslineInactive = { link = "StatusLineNC" },
    MiniStatuslineModeNormal = label(c.red1),
    MiniStatuslineModeInsert = label(c.yellow),
    MiniStatuslineModeVisual = label(c.purple),
    MiniStatuslineModeReplace = label(c.red2),
    MiniStatuslineModeCommand = label(c.peru),
    MiniStatuslineModeOther = label(c.blue_fg),
    MiniSurround = { link = "IncSearch" },
    MiniTablineCurrent = { fg = c.fg, bg = c.gray, bold = true },
    MiniTablineFill = { bg = bar_bg },
    MiniTablineHidden = { fg = c.brown_fg, bg = bar_bg },
    MiniTablineVisible = { fg = c.opaque, bg = bar_bg },
    MiniTablineModifiedCurrent = { fg = c.yellow, bg = c.gray, bold = true },
    MiniTablineModifiedHidden = { fg = c.peru, bg = bar_bg },
    MiniTablineModifiedVisible = { fg = c.yellow, bg = bar_bg },
    MiniTablineTabpagesection = label(c.red1),
    MiniTestEmphasis = { bold = true },
    MiniTestFail = { fg = c.error_fg, bold = true },
    MiniTestPass = { fg = c.green_fg, bold = true },
    MiniTrailspace = { bg = c.red_dark },

    -- snacks.nvim -----------------------------------------------------------
    SnacksNormal = float,
    SnacksWinBar = { link = "FloatTitle" },
    SnacksBackdrop = { bg = c.dim_bg },
    SnacksIndent = line,
    SnacksIndentScope = { fg = c.indent_scope },
    SnacksIndentChunk = { fg = c.indent_scope },
    SnacksDashboardHeader = title,
    SnacksDashboardTitle = subtitle,
    SnacksDashboardIcon = file_icon,
    SnacksDashboardDesc = text,
    SnacksDashboardKey = key,
    SnacksDashboardFooter = muted,
    SnacksDashboardSpecial = { fg = c.purple },
    SnacksDashboardDir = muted,
    SnacksPickerPrompt = key,
    SnacksPickerMatch = match,
    SnacksPickerDir = muted,
    SnacksPickerFile = text,
    SnacksPickerTitle = { link = "FloatTitle" },
    SnacksPickerListCursorLine = selected,

    -- alpha-nvim / dashboard-nvim -------------------------------------------
    AlphaHeader = title,
    AlphaButtons = text,
    AlphaShortcut = key,
    AlphaFooter = muted,
    DashboardHeader = title,
    DashboardCenter = text,
    DashboardShortCut = key,
    DashboardFooter = muted,
    DashboardKey = key,
    DashboardDesc = text,
    DashboardIcon = file_icon,

    -- vim-startify ----------------------------------------------------------
    StartifyHeader = title,
    StartifySection = subtitle,
    StartifyNumber = key,
    StartifyBracket = muted,
    StartifyFile = text,
    StartifyPath = muted,
    StartifySlash = muted,
    StartifyFooter = muted,
    StartifySelect = { fg = c.yellow },
    StartifySpecial = { fg = c.purple },
    StartifyVar = { fg = c.tan },

    -- vim-better-whitespace -------------------------------------------------
    ExtraWhitespace = { bg = c.red_dark },
  }

  for color, kinds in pairs(KINDS) do
    for _, kind in ipairs(kinds) do
      for _, name in ipairs(KIND_FORMATS) do
        groups[name:format(kind)] = { fg = c[color] }
      end
    end
  end

  for keyword, color in pairs(TODO_KEYWORDS) do
    groups["TodoBg" .. keyword] = label(c[color])
    groups["TodoFg" .. keyword] = { fg = c[color] }
    groups["TodoSign" .. keyword] = { fg = c[color] }
  end

  for level, color in pairs(LEVELS) do
    local upper = level:upper()
    groups["Notify" .. upper .. "Border"] = { fg = util.blend(c[color], c.bg, 0.6) }
    groups["Notify" .. upper .. "Icon"] = { fg = c[color] }
    groups["Notify" .. upper .. "Title"] = { fg = c[color], bold = true }
    groups["Notify" .. upper .. "Body"] = text
    groups["SnacksNotifier" .. level] = text
    groups["SnacksNotifierIcon" .. level] = { fg = c[color] }
    groups["SnacksNotifierTitle" .. level] = { fg = c[color], bold = true }
    groups["SnacksNotifierBorder" .. level] = { fg = util.blend(c[color], c.bg, 0.6) }
  end

  for name, color in pairs(ICONS) do
    groups["MiniIcons" .. name] = { fg = c[color] }
    groups["WhichKeyIcon" .. name] = { fg = c[color] }
  end

  -- Headings read as bands: a faint tint of their own color, brightest at the top level.
  for level, color in ipairs({ "red2", "peru", "yellow", "purple", "blue_fg", "opaque" }) do
    local tint = util.blend(c[color], c.bg, 0.19 - 0.02 * level)

    groups["RenderMarkdownH" .. level] = { link = "@markup.heading." .. level }
    groups["RenderMarkdownH" .. level .. "Bg"] = { bg = transparent and "NONE" or tint }
    groups["Headline" .. level] =
      { fg = c[color], bg = transparent and "NONE" or tint, bold = true }
  end

  return groups
end
