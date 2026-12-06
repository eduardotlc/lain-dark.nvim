---Filetype specific highlight groups for legacy (non tree-sitter) syntax files.
---
---Everything links to the matching tree-sitter capture, so a file looks the same with and without
---a parser installed.

---@type table<string, string>
local LINKS = {
  htmlArg = "@tag.attribute",
  htmlBold = "@markup.strong",
  htmlEndTag = "@tag.delimiter",
  htmlItalic = "@markup.italic",
  htmlLink = "@markup.link.url",
  htmlSpecialChar = "@character.special",
  htmlSpecialTagName = "@tag",
  htmlTag = "@tag.delimiter",
  htmlTagName = "@tag",
  htmlTitle = "@markup.heading",

  markdownBlockquote = "@markup.quote",
  markdownBold = "@markup.strong",
  markdownCode = "@markup.raw",
  markdownCodeBlock = "@markup.raw.block",
  markdownCodeDelimiter = "@tag.delimiter",
  markdownEscape = "@string.escape",
  markdownHeadingDelimiter = "@markup.list",
  markdownHeadingRule = "@tag.delimiter",
  markdownIdDeclaration = "@markup.link.label",
  markdownItalic = "@markup.italic",
  markdownLinkText = "@markup.link.label",
  markdownListMarker = "@markup.list",
  markdownOrderedListMarker = "@markup.list",
  markdownRule = "@tag.delimiter",
  markdownUrl = "@markup.link.url",

  helpCommand = "@markup.raw",
  helpExample = "@markup.raw.block",
  helpHeadline = "@markup.heading",
  helpHyperTextEntry = "@label",
  helpHyperTextJump = "@markup.link",
  helpNote = "@comment.note",
  helpOption = "@variable.parameter",
  helpSectionDelim = "@tag.delimiter",
  helpSpecial = "@punctuation.special",
  helpURL = "@markup.link.url",

  -- LaTeX, as highlighted by vimtex.
  texArg = "@variable.parameter",
  texCmd = "@function.builtin",
  texCmdClass = "@keyword.import",
  texCmdDef = "@keyword",
  texCmdEnv = "@keyword",
  texCmdEnvM = "@keyword",
  texCmdItem = "@markup.list",
  texCmdNewcmd = "@keyword",
  texCmdPackage = "@keyword.import",
  texCmdPart = "@keyword",
  texCmdRef = "@markup.link",
  texCmdTodo = "@comment.todo",
  texComment = "Comment",
  texDelim = "@punctuation.bracket",
  texEnvArgName = "@type",
  texFileArg = "@string.special.path",
  texMathCmd = "@function.builtin",
  texMathDelim = "@punctuation.special",
  texMathOper = "@operator",
  texMathSymbol = "@function.builtin",
  texMathZone = "@markup.math",
  texMathZoneEnv = "@markup.math",
  texOpt = "@variable.parameter",
  texPartArgTitle = "@markup.heading",
  texRefArg = "@markup.link.label",
  texSpecialChar = "@character.special",
  texTitleArg = "@markup.heading",
  texVerbZone = "@markup.raw",
}

---Build the filetype highlight groups.
---
---@return LainHighlightGroups
return function()
  ---@type LainHighlightGroups
  local groups = {}

  for name, target in pairs(LINKS) do
    groups[name] = { link = target }
  end

  for level = 1, 6 do
    groups["htmlH" .. level] = { link = "@markup.heading." .. level }
    groups["markdownH" .. level] = { link = "@markup.heading." .. level }
  end

  return groups
end
