-- tauceti: the kitty terminal palette on the desktop's near-black surfaces. The accents are the
-- faction colours of Bungie's Marathon (see kitty/tauceti-kitty.conf). Lime marks where you are
-- (cursor, selected item, current tab), not code; Arachne red is only for errors and deletions.

vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end
vim.o.background = "dark"
vim.o.termguicolors = true
vim.g.colors_name = "tauceti"

local c = {
  -- backgrounds (kitty bg + Quickshell Theme.qml)
  bg = "#0e0e11",
  bar = "#101014",
  alt = "#1c1c20",
  hover = "#2a2a30",
  visual = "#35353d",
  border = "#3d3d46",
  black = "#000000",

  focus = "#c0fe04",     -- lime: cursor, selection, current item

  -- kitty palette: color0-7, and color8-15 on the right
  gray = "#6f7288",      gray_l = "#8b8ea6",
  red = "#ff3336",       pink = "#ff4a85",       -- Arachne, NuCaloric
  green = "#12c832",     green_l = "#5fe673",    -- CyberAcme
  orange = "#ff6a13",    orange_l = "#ffa566",   -- Traxus, and lighter
  blue = "#7f8cff",      blue_l = "#b4b8dc",     -- periwinkle, slate
  magenta = "#bd6de2",   magenta_l = "#fc8afd",  -- MIDA
  cyan = "#69eea6",      cyan_l = "#a8f7cc",     -- Sekiguchi
  silver = "#c6c8d6",    white = "#ffffff",
  fg = "#e6e6ea",

  -- greys for text
  dim = "#6f7288",       -- color0
  comment = "#7d8098",
  punct = "#8b8ea6",     -- color8
  prop = "#c6c8d6",      -- color7
  param = "#c6c8d6",     -- color7 (italic)

  -- code roles
  fn = "#fc8afd",        -- functions (MIDA pink); definitions: black on pink
  kw = "#ff6a13",        -- keywords (Traxus orange)
  str = "#69eea6",       -- strings (Sekiguchi mint)
  num = "#ff4a85",       -- numbers / constants (NuCaloric pink-red)
  typ = "#b4b8dc",       -- types (slate)
  mod = "#12c832",       -- modules / namespaces (CyberAcme green)
  bi = "#bd6de2",        -- builtins / macros / attributes (MIDA violet)

  -- diff / tinted backgrounds (12-14% of the color over bg, diff_txt 30%)
  diff_add = "#0f2816",
  diff_del = "#301316",
  diff_chg = "#1d1e30",
  diff_txt = "#303458",
  err_bg = "#301316",
  warn_bg = "#2b201b",
  info_bg = "#1d1e30",
  hint_bg = "#192923",
  ok_bg = "#0f2615",
  mag_bg = "#2d1e30",
  org_bg = "#301b11",
}

local hl = {}
local function set(groups)
  for k, v in pairs(groups) do hl[k] = v end
end

-- Editor UI ---------------------------------------------------------------
set({
  Normal = { fg = c.fg, bg = c.bg },
  NormalNC = { fg = c.fg, bg = c.bg },
  NormalFloat = { fg = c.fg, bg = c.bar },
  FloatBorder = { fg = c.border, bg = c.bar },
  FloatTitle = { fg = c.fg, bg = c.bar, bold = true },
  FloatFooter = { fg = c.dim, bg = c.bar },
  WinSeparator = { fg = c.border },
  VertSplit = { link = "WinSeparator" },
  Cursor = { fg = c.black, bg = c.focus },
  lCursor = { link = "Cursor" },
  TermCursor = { link = "Cursor" },
  CursorLine = { bg = c.alt },
  CursorColumn = { bg = c.alt },
  ColorColumn = { bg = c.alt },
  CursorLineNr = { fg = c.focus, bold = true },
  LineNr = { fg = c.gray },
  LineNrAbove = { link = "LineNr" },
  LineNrBelow = { link = "LineNr" },
  SignColumn = { fg = c.gray },
  FoldColumn = { fg = c.gray },
  Folded = { fg = c.comment, bg = c.alt },
  Visual = { bg = c.visual },
  VisualNOS = { link = "Visual" },
  Search = { fg = c.black, bg = c.orange_l },  -- not pink: that is a function definition
  IncSearch = { fg = c.black, bg = c.orange },
  CurSearch = { link = "IncSearch" },
  Substitute = { fg = c.black, bg = c.pink },
  MatchParen = { fg = c.orange, bold = true, underline = true },
  Pmenu = { fg = c.fg, bg = c.bar },
  PmenuSel = { fg = c.focus, bg = c.hover, bold = true },
  PmenuKind = { fg = c.blue_l, bg = c.bar },
  PmenuKindSel = { fg = c.blue_l, bg = c.hover },
  PmenuExtra = { fg = c.comment, bg = c.bar },
  PmenuExtraSel = { fg = c.gray_l, bg = c.hover },
  PmenuMatch = { fg = c.orange, bold = true },
  PmenuMatchSel = { fg = c.orange, bold = true },
  PmenuSbar = { bg = c.alt },
  PmenuThumb = { bg = c.border },
  StatusLine = { fg = c.fg, bg = c.bar },
  StatusLineNC = { fg = c.dim, bg = c.bar },
  TabLine = { fg = c.dim, bg = c.bar },
  TabLineFill = { bg = c.bar },
  TabLineSel = { fg = c.focus, bg = c.bg, bold = true },
  WinBar = { fg = c.fg },
  WinBarNC = { fg = c.dim },
  Directory = { fg = c.blue_l },
  Title = { fg = c.fg, bold = true },
  NonText = { fg = c.border },
  Whitespace = { fg = c.border },
  SpecialKey = { fg = c.border },
  EndOfBuffer = { fg = c.bg },
  Conceal = { fg = c.gray },
  ModeMsg = { fg = c.fg, bold = true },
  MoreMsg = { fg = c.fg },
  Question = { fg = c.cyan },
  MsgArea = { fg = c.fg },
  ErrorMsg = { fg = c.red, bold = true },
  WarningMsg = { fg = c.orange_l },
  WildMenu = { link = "PmenuSel" },
  QuickFixLine = { bg = c.hover, bold = true },
  SpellBad = { sp = c.red, undercurl = true },
  SpellCap = { sp = c.blue, undercurl = true },
  SpellLocal = { sp = c.cyan, undercurl = true },
  SpellRare = { sp = c.magenta, undercurl = true },
})

-- Function names where they are defined: black on solid pink, so a definition
-- never reads like a call (calls are plain pink text)
hl.FunctionDef = { fg = c.black, bg = c.fn, bold = true }

-- Syntax (legacy) ---------------------------------------------------------
set({
  Comment = { fg = c.comment, italic = true },
  Constant = { fg = c.num },
  String = { fg = c.str },
  Character = { fg = c.str },
  Number = { fg = c.num },
  Boolean = { fg = c.num },
  Float = { fg = c.num },
  Identifier = { fg = c.fg },
  Function = { fg = c.fn },  -- plain: plugins and vim syntax link here for calls/icons too
  Statement = { fg = c.kw },
  Conditional = { fg = c.kw },
  Repeat = { fg = c.kw },
  Label = { fg = c.kw },
  Operator = { fg = c.punct },
  Keyword = { fg = c.kw },
  Exception = { fg = c.kw },
  PreProc = { fg = c.kw },
  Include = { fg = c.kw },
  Define = { fg = c.kw },
  Macro = { fg = c.bi },
  PreCondit = { fg = c.kw },
  Type = { fg = c.typ },
  StorageClass = { fg = c.kw },
  Structure = { fg = c.typ },
  Typedef = { fg = c.typ },
  Special = { fg = c.num },
  SpecialChar = { fg = c.bi },
  Tag = { fg = c.kw },
  Delimiter = { fg = c.punct },
  SpecialComment = { fg = c.comment, bold = true },
  Debug = { fg = c.bi },
  Underlined = { underline = true },
  Ignore = { fg = c.gray },
  Error = { fg = c.red },
  Todo = { fg = c.black, bg = c.orange, bold = true },
  Added = { fg = c.green },
  Changed = { fg = c.blue_l },
  Removed = { fg = c.red },
})

-- Treesitter --------------------------------------------------------------
set({
  ["@variable"] = { fg = c.fg },
  ["@variable.builtin"] = { fg = c.bi, italic = true },
  ["@variable.parameter"] = { fg = c.param, italic = true },
  ["@variable.parameter.builtin"] = { fg = c.bi, italic = true },
  ["@variable.member"] = { fg = c.prop },
  ["@property"] = { fg = c.prop },
  ["@constant"] = { fg = c.num },
  ["@constant.builtin"] = { fg = c.num, italic = true },
  ["@constant.macro"] = { fg = c.num },
  ["@module"] = { fg = c.mod },
  ["@module.builtin"] = { fg = c.mod, italic = true },
  ["@label"] = { fg = c.kw },
  ["@string"] = { fg = c.str },
  ["@string.documentation"] = { fg = c.str, italic = true },
  ["@string.regexp"] = { fg = c.bi },
  ["@string.escape"] = { fg = c.bi, bold = true },
  ["@string.special"] = { fg = c.num },
  ["@string.special.symbol"] = { fg = c.num },
  ["@string.special.url"] = { fg = c.typ, underline = true },
  ["@string.special.path"] = { fg = c.cyan, underline = true },
  ["@character"] = { fg = c.str },
  ["@character.special"] = { fg = c.bi },
  ["@boolean"] = { fg = c.num },
  ["@number"] = { fg = c.num },
  ["@number.float"] = { fg = c.num },
  ["@type"] = { fg = c.typ },
  ["@type.builtin"] = { fg = c.typ, italic = true },
  ["@type.definition"] = { fg = c.typ },
  ["@attribute"] = { fg = c.bi },
  ["@attribute.builtin"] = { fg = c.bi, italic = true },
  ["@function"] = { link = "FunctionDef" },        -- treesitter: definitions
  ["@function.call"] = { fg = c.fn },               -- calls: no background
  ["@function.builtin"] = { fg = c.bi },
  ["@function.macro"] = { fg = c.bi },
  ["@function.method"] = { link = "FunctionDef" },
  ["@function.method.call"] = { fg = c.fn },
  ["@constructor"] = { fg = c.typ },
  ["@operator"] = { fg = c.punct },
  ["@keyword"] = { fg = c.kw },
  ["@keyword.coroutine"] = { fg = c.kw, italic = true },
  ["@keyword.function"] = { fg = c.kw },
  ["@keyword.operator"] = { fg = c.kw },
  ["@keyword.import"] = { fg = c.kw },
  ["@keyword.type"] = { fg = c.kw },
  ["@keyword.modifier"] = { fg = c.kw },
  ["@keyword.repeat"] = { fg = c.kw },
  ["@keyword.return"] = { fg = c.kw, italic = true },
  ["@keyword.debug"] = { fg = c.bi },
  ["@keyword.exception"] = { fg = c.kw },
  ["@keyword.conditional"] = { fg = c.kw },
  ["@keyword.directive"] = { fg = c.kw },
  ["@punctuation.delimiter"] = { fg = c.punct },
  ["@punctuation.bracket"] = { fg = c.punct },
  ["@punctuation.special"] = { fg = c.num },
  ["@comment"] = { link = "Comment" },
  ["@comment.documentation"] = { fg = c.comment, italic = true },
  ["@comment.error"] = { fg = c.black, bg = c.red, bold = true },
  ["@comment.warning"] = { fg = c.black, bg = c.orange_l, bold = true },
  ["@comment.todo"] = { fg = c.black, bg = c.orange, bold = true },
  ["@comment.note"] = { fg = c.black, bg = c.blue_l, bold = true },
  ["@markup.strong"] = { bold = true },
  ["@markup.italic"] = { italic = true },
  ["@markup.strikethrough"] = { strikethrough = true },
  ["@markup.underline"] = { underline = true },
  ["@markup.heading"] = { fg = c.orange, bold = true },
  ["@markup.heading.1"] = { fg = c.orange, bold = true },
  ["@markup.heading.2"] = { fg = c.magenta_l, bold = true },
  ["@markup.heading.3"] = { fg = c.cyan, bold = true },
  ["@markup.heading.4"] = { fg = c.blue_l, bold = true },
  ["@markup.heading.5"] = { fg = c.orange_l, bold = true },
  ["@markup.heading.6"] = { fg = c.pink, bold = true },
  ["@markup.quote"] = { fg = c.comment, italic = true },
  ["@markup.math"] = { fg = c.num },
  ["@markup.link"] = { fg = c.blue_l },
  ["@markup.link.label"] = { fg = c.cyan },
  ["@markup.link.url"] = { fg = c.blue_l, underline = true },
  ["@markup.raw"] = { fg = c.cyan_l },
  ["@markup.raw.block"] = { fg = c.fg },
  ["@markup.list"] = { fg = c.orange },
  ["@markup.list.checked"] = { fg = c.green },
  ["@markup.list.unchecked"] = { fg = c.dim },
  ["@diff.plus"] = { fg = c.green },
  ["@diff.minus"] = { fg = c.red },
  ["@diff.delta"] = { fg = c.blue_l },
  ["@tag"] = { fg = c.kw },
  ["@tag.builtin"] = { fg = c.kw },
  ["@tag.attribute"] = { fg = c.typ, italic = true },
  ["@tag.delimiter"] = { fg = c.punct },
})

-- LSP semantic tokens -----------------------------------------------------
set({
  ["@lsp.type.class"] = { link = "@type" },
  ["@lsp.type.comment"] = {},
  ["@lsp.type.decorator"] = { link = "@attribute" },
  ["@lsp.type.enum"] = { link = "@type" },
  ["@lsp.type.enumMember"] = { link = "@constant" },
  -- function/method: treesitter tells definitions from calls; the LSP only
  -- adds the background where it marks a declaration/definition
  ["@lsp.type.function"] = {},
  ["@lsp.type.interface"] = { link = "@type" },
  ["@lsp.type.macro"] = { link = "@function.macro" },
  ["@lsp.type.method"] = {},
  ["@lsp.type.namespace"] = { link = "@module" },
  ["@lsp.type.parameter"] = { link = "@variable.parameter" },
  ["@lsp.type.property"] = { link = "@property" },
  ["@lsp.type.struct"] = { link = "@type" },
  ["@lsp.type.type"] = { link = "@type" },
  ["@lsp.type.typeParameter"] = { link = "@type.definition" },
  ["@lsp.type.variable"] = {}, -- let treesitter decide
  ["@lsp.mod.readonly"] = { link = "@constant" },
  ["@lsp.typemod.function.declaration"] = { link = "FunctionDef" },
  ["@lsp.typemod.function.definition"] = { link = "FunctionDef" },
  ["@lsp.typemod.method.declaration"] = { link = "FunctionDef" },
  ["@lsp.typemod.method.definition"] = { link = "FunctionDef" },
  ["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
  ["@lsp.typemod.variable.defaultLibrary"] = { link = "@variable.builtin" },
  ["@lsp.typemod.variable.global"] = { link = "@constant" },
  LspReferenceText = { bg = c.hover },
  LspReferenceRead = { bg = c.hover },
  LspReferenceWrite = { bg = c.hover, underline = true },
  LspSignatureActiveParameter = { fg = c.orange, bold = true },
  LspInlayHint = { fg = c.gray, bg = c.bar, italic = true },
  LspCodeLens = { fg = c.gray },
  LspInfoBorder = { link = "FloatBorder" },
})

-- Diagnostics -------------------------------------------------------------
local diag = {
  Error = { c.red, c.red, c.err_bg },
  Warn = { c.orange_l, c.orange_l, c.warn_bg },
  Info = { c.blue_l, c.blue, c.info_bg },
  Hint = { c.cyan, c.cyan, c.hint_bg },
  Ok = { c.green, c.green, c.ok_bg },
}
for name, v in pairs(diag) do
  hl["Diagnostic" .. name] = { fg = v[1] }
  hl["DiagnosticVirtualText" .. name] = { fg = v[1], bg = v[3] }
  hl["DiagnosticUnderline" .. name] = { sp = v[2], undercurl = true }
  hl["DiagnosticFloating" .. name] = { fg = v[1] }
  hl["DiagnosticSign" .. name] = { fg = v[1] }
end
hl.DiagnosticUnnecessary = { fg = c.comment, undercurl = false }
hl.DiagnosticDeprecated = { strikethrough = true }

-- Diff / git --------------------------------------------------------------
set({
  DiffAdd = { bg = c.diff_add },
  DiffDelete = { fg = c.red, bg = c.diff_del },
  DiffChange = { bg = c.diff_chg },
  DiffText = { bg = c.diff_txt },
  diffAdded = { fg = c.green },
  diffRemoved = { fg = c.red },
  diffChanged = { fg = c.blue_l },
  diffFile = { fg = c.magenta_l },
  diffLine = { fg = c.cyan },
  GitSignsAdd = { fg = c.green },
  GitSignsChange = { fg = c.blue_l },
  GitSignsDelete = { fg = c.red },
  GitSignsCurrentLineBlame = { fg = c.gray, italic = true },
})

-- Plugins -----------------------------------------------------------------
set({
  -- snacks
  SnacksNormal = { link = "NormalFloat" },
  SnacksDashboardHeader = { fg = "#a9abb8" },  -- washed out, between silver and gray_l
  MarathonGlyphNew = { fg = c.focus },            -- its dots as they appear
  SnacksDashboardIcon = { fg = c.cyan },
  SnacksDashboardKey = { fg = c.orange, bold = true },
  SnacksDashboardDesc = { fg = c.fg },
  SnacksDashboardFooter = { fg = c.comment, italic = true },
  SnacksDashboardSpecial = { fg = c.magenta_l },
  SnacksIndent = { fg = c.alt },
  SnacksIndentScope = { fg = c.border },
  SnacksPickerMatch = { fg = c.orange, bold = true },
  SnacksPickerDir = { fg = c.comment },
  SnacksPickerTitle = { fg = c.black, bg = c.fg, bold = true },
  SnacksPickerBorder = { link = "FloatBorder" },
  SnacksPickerPrompt = { fg = c.fg },
  SnacksPickerCursorLine = { bg = c.hover },
  SnacksPickerListCursorLine = { bg = c.hover },
  SnacksNotifierInfo = { fg = c.blue_l },
  SnacksNotifierWarn = { fg = c.orange_l },
  SnacksNotifierError = { fg = c.red },
  SnacksNotifierBorderInfo = { fg = c.blue },
  SnacksNotifierBorderWarn = { fg = c.orange_l },
  SnacksNotifierBorderError = { fg = c.red },

  -- blink.cmp
  BlinkCmpMenu = { link = "Pmenu" },
  BlinkCmpMenuBorder = { link = "FloatBorder" },
  BlinkCmpMenuSelection = { link = "PmenuSel" },
  BlinkCmpLabelMatch = { fg = c.orange, bold = true },
  BlinkCmpLabelDeprecated = { fg = c.gray, strikethrough = true },
  BlinkCmpLabelDetail = { fg = c.comment },
  BlinkCmpLabelDescription = { fg = c.comment },
  BlinkCmpSource = { fg = c.gray },
  BlinkCmpDoc = { link = "NormalFloat" },
  BlinkCmpDocBorder = { link = "FloatBorder" },
  BlinkCmpGhostText = { fg = c.gray, italic = true },
  BlinkCmpKind = { fg = c.blue_l },
  BlinkCmpKindFunction = { fg = c.fn },
  BlinkCmpKindMethod = { fg = c.fn },
  BlinkCmpKindVariable = { fg = c.fg },
  BlinkCmpKindField = { fg = c.prop },
  BlinkCmpKindProperty = { fg = c.prop },
  BlinkCmpKindKeyword = { fg = c.kw },
  BlinkCmpKindSnippet = { fg = c.cyan },
  BlinkCmpKindConstant = { fg = c.num },
  BlinkCmpKindText = { fg = c.comment },

  -- which-key
  WhichKey = { fg = c.orange },
  WhichKeyGroup = { fg = c.blue_l },
  WhichKeyDesc = { fg = c.fg },
  WhichKeySeparator = { fg = c.gray },
  WhichKeyNormal = { link = "NormalFloat" },
  WhichKeyBorder = { link = "FloatBorder" },
  WhichKeyValue = { fg = c.comment },

  -- bufferline
  BufferLineFill = { bg = c.bar },
  BufferLineBufferSelected = { fg = c.fg, bold = true },
  BufferLineIndicatorSelected = { fg = c.focus },

  -- noice
  NoiceCmdlinePopupBorder = { fg = c.fg },
  NoiceCmdlinePopupTitle = { fg = c.fg },
  NoiceCmdlineIcon = { fg = c.fg },
  NoiceCmdlinePopupBorderSearch = { fg = c.orange_l },
  NoiceCmdlineIconSearch = { fg = c.orange_l },

  -- flash
  FlashLabel = { fg = c.black, bg = c.focus, bold = true },
  FlashMatch = { fg = c.fg, bg = c.hover },
  FlashCurrent = { fg = c.black, bg = c.orange },
  FlashBackdrop = { fg = c.gray },

  -- mini.icons
  MiniIconsAzure = { fg = c.cyan_l },
  MiniIconsBlue = { fg = c.blue_l },
  MiniIconsCyan = { fg = c.cyan },
  MiniIconsGreen = { fg = c.green },
  MiniIconsGrey = { fg = c.prop },
  MiniIconsOrange = { fg = c.orange },
  MiniIconsPurple = { fg = c.magenta_l },
  MiniIconsRed = { fg = c.red },
  MiniIconsYellow = { fg = c.orange_l },

  -- trouble
  TroubleNormal = { fg = c.fg, bg = c.bar },
  TroubleNormalNC = { fg = c.fg, bg = c.bar },

  -- todo-comments
  TodoBgTODO = { fg = c.black, bg = c.orange, bold = true },
  TodoFgTODO = { fg = c.orange },
  TodoBgFIX = { fg = c.black, bg = c.red, bold = true },
  TodoFgFIX = { fg = c.red },
  TodoBgWARN = { fg = c.black, bg = c.orange_l, bold = true },
  TodoFgWARN = { fg = c.orange_l },
  TodoBgNOTE = { fg = c.black, bg = c.blue_l, bold = true },
  TodoFgNOTE = { fg = c.blue_l },
  TodoBgHACK = { fg = c.black, bg = c.magenta_l, bold = true },
  TodoFgHACK = { fg = c.magenta_l },
  TodoBgPERF = { fg = c.black, bg = c.cyan, bold = true },
  TodoFgPERF = { fg = c.cyan },

  -- render-markdown
  RenderMarkdownCode = { bg = c.bar },
  RenderMarkdownH1Bg = { bg = c.org_bg },
  RenderMarkdownH2Bg = { bg = c.mag_bg },
  RenderMarkdownH3Bg = { bg = c.hint_bg },
  RenderMarkdownH4Bg = { bg = c.info_bg },
  RenderMarkdownH5Bg = { bg = c.warn_bg },
  RenderMarkdownH6Bg = { bg = c.err_bg },

  -- lazy.nvim / mason
  LazyH1 = { fg = c.black, bg = c.fg, bold = true },
  LazyButton = { bg = c.alt },
  LazyButtonActive = { fg = c.black, bg = c.focus },
  LazySpecial = { fg = c.cyan },
  MasonHeader = { fg = c.black, bg = c.fg, bold = true },
  MasonHighlight = { fg = c.fg },
  MasonHighlightBlockBold = { fg = c.black, bg = c.fg, bold = true },
})

for group, opts in pairs(hl) do
  vim.api.nvim_set_hl(0, group, opts)
end

-- Terminal palette (identical to kitty) -----------------------------------
local term = {
  c.gray, c.red, c.green, c.orange, c.blue, c.magenta, c.cyan, c.silver,
  c.gray_l, c.pink, c.green_l, c.orange_l, c.blue_l, c.magenta_l, c.cyan_l, c.white,
}
for i, col in ipairs(term) do
  vim.g["terminal_color_" .. (i - 1)] = col
end
