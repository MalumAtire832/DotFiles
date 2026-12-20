-- Kill la Kill: the desktop's palette for nvim, and nvim's palette file.
--
-- The same colours as kitty (config/kitty/oxocarbon.conf) and sway
-- (config/sway/oxocarbon.txt); the canonical values are in README.md. Every
-- colour nvim shows is set here, our own IDE pieces and the plugins' groups
-- included, so that a colour is changed in one place. Other files name these
-- groups and never a hex code.
--
-- The background is transparent: the editor, the tree and the panel have none
-- of their own, so kitty's (95% opaque) shows through. Popups keep a solid,
-- darker background so they stay readable over the code.
--
-- Which colour each part of the code gets is the "Junketsu" assignment from
-- the previous setup. That one was a repaint on top of oxocarbon.nvim; this
-- file stands alone. Loaded from init.lua with :colorscheme killlakill.

vim.cmd.highlight("clear")
vim.g.colors_name = "killlakill"
vim.o.background = "dark"

local c = {
  base = "#212121", -- kitty's background
  mantle = "#171717", -- popups, a step darker than the code
  surface = "#2b2b2b", -- cursor line, focused bar
  overlay = "#404040", -- selection, dividers
  muted = "#a3a3a3", -- comments, line numbers
  text = "#e6e6e6",
  bright = "#fafafa",
  dim = "#b7b7b7", -- secondary text in bars and titles
  faint = "#8f8f8f", -- text of a split that is not focused
  bar_nc = "#1f1f1f", -- bar of a split that is not focused
  tab_nc = "#262626", -- current tab of a split that is not focused
  blue = "#79baff",
  lightblue = "#b1d9ff",
  cyan = "#60e3df",
  teal = "#40c6bc",
  green = "#9bd978",
  yellow = "#edb944", -- amber: warnings
  gold = "#f6d552", -- numbers, keys in the Space menu
  orange = "#ff9052",
  red = "#ff7066",
  pink = "#ff8bcc",
  purple = "#c09cff",
  none = "NONE",
}

local groups = {
  -- Editor -----------------------------------------------------------------
  Normal = { fg = c.text, bg = c.none },
  NormalNC = { fg = c.text, bg = c.none },
  NormalFloat = { fg = c.text, bg = c.mantle },
  FloatBorder = { fg = c.orange, bg = c.mantle },
  FloatTitle = { fg = c.dim, bg = c.mantle },
  SignColumn = { bg = c.none },
  EndOfBuffer = { fg = c.base, bg = c.none },
  LineNr = { fg = c.muted },
  CursorLine = { bg = c.surface },
  CursorLineNr = { fg = c.bright, bold = true },
  CursorColumn = { bg = c.surface },
  ColorColumn = { bg = c.surface },
  Cursor = { fg = c.base, bg = c.bright },
  TermCursor = { fg = c.base, bg = c.bright },
  Visual = { bg = c.overlay },
  Search = { fg = c.base, bg = c.gold },
  IncSearch = { fg = c.base, bg = c.orange },
  CurSearch = { fg = c.base, bg = c.orange },
  Substitute = { fg = c.base, bg = c.orange },
  MatchParen = { fg = c.orange, bold = true },
  NonText = { fg = c.overlay },
  Whitespace = { fg = c.overlay },
  SpecialKey = { fg = c.overlay },
  Conceal = { fg = c.muted },
  Folded = { fg = c.muted, bg = c.surface },
  FoldColumn = { fg = c.muted, bg = c.none },
  Directory = { fg = c.blue },
  Title = { fg = c.bright, bold = true },
  -- Between windows. With laststatus=0 the line between stacked windows is a
  -- status line drawn as a rule (init.lua), so it takes the divider's look.
  WinSeparator = { fg = c.overlay, bg = c.none },
  StatusLine = { fg = c.overlay, bg = c.none },
  StatusLineNC = { fg = c.overlay, bg = c.none },
  Pmenu = { fg = c.text, bg = c.surface },
  PmenuSel = { fg = c.bright, bg = c.overlay, bold = true },
  PmenuSbar = { bg = c.surface },
  PmenuThumb = { bg = c.overlay },
  PmenuKind = { fg = c.dim, bg = c.surface },
  PmenuExtra = { fg = c.muted, bg = c.surface },
  QuickFixLine = { bg = c.surface },
  ErrorMsg = { fg = c.red },
  WarningMsg = { fg = c.yellow },
  MoreMsg = { fg = c.green },
  Question = { fg = c.green },
  ModeMsg = { fg = c.text },
  SpellBad = { undercurl = true, sp = c.red },
  SpellCap = { undercurl = true, sp = c.yellow },
  SpellRare = { undercurl = true, sp = c.purple },
  SpellLocal = { undercurl = true, sp = c.blue },
  DiffAdd = { bg = "#2a3326" },
  DiffChange = { bg = "#2e2b22" },
  DiffDelete = { fg = c.red, bg = "#3a2523" },
  DiffText = { bg = "#4a4128" },
  Added = { fg = c.green },
  Changed = { fg = c.yellow },
  Removed = { fg = c.red },

  -- Code: the Junketsu assignment ------------------------------------------
  Comment = { fg = c.muted, italic = true },
  Constant = { fg = c.pink },
  String = { fg = c.green },
  Character = { fg = c.green },
  Number = { fg = c.gold },
  Float = { fg = c.gold },
  Boolean = { fg = c.pink },
  Identifier = { fg = c.text },
  Function = { fg = c.cyan },
  Statement = { fg = c.purple },
  Keyword = { fg = c.purple },
  Conditional = { fg = c.purple },
  Repeat = { fg = c.purple },
  Label = { fg = c.purple },
  Exception = { fg = c.purple },
  Operator = { fg = c.text },
  PreProc = { fg = c.purple },
  Include = { fg = c.purple },
  Define = { fg = c.purple },
  Macro = { fg = c.cyan },
  Type = { fg = c.lightblue },
  StorageClass = { fg = c.purple },
  Structure = { fg = c.lightblue },
  Typedef = { fg = c.lightblue },
  Special = { fg = c.orange },
  SpecialChar = { fg = c.orange },
  Delimiter = { fg = c.text },
  Tag = { fg = c.blue },
  Underlined = { fg = c.blue, underline = true },
  Todo = { fg = c.gold, bold = true },
  Error = { fg = c.red },

  -- Tree-sitter's names. More specific ones (@keyword.return) fall back to
  -- these when not listed.
  ["@variable"] = { fg = c.text },
  ["@variable.builtin"] = { fg = c.text },
  ["@variable.parameter"] = { fg = c.text },
  ["@variable.member"] = { fg = c.blue },
  ["@property"] = { fg = c.blue }, -- also YAML and JSON keys
  ["@constant"] = { fg = c.pink },
  ["@constant.builtin"] = { fg = c.pink },
  ["@boolean"] = { fg = c.pink },
  ["@number"] = { fg = c.gold },
  ["@string"] = { fg = c.green },
  ["@string.escape"] = { fg = c.orange },
  ["@string.special"] = { fg = c.orange },
  ["@character"] = { fg = c.green },
  ["@function"] = { fg = c.cyan },
  ["@function.builtin"] = { fg = c.cyan },
  ["@function.macro"] = { fg = c.cyan },
  ["@constructor"] = { fg = c.lightblue },
  ["@keyword"] = { fg = c.purple },
  ["@type"] = { fg = c.lightblue },
  ["@type.builtin"] = { fg = c.lightblue },
  ["@module"] = { fg = c.text },
  ["@attribute"] = { fg = c.orange },
  ["@label"] = { fg = c.purple },
  ["@operator"] = { fg = c.text },
  ["@punctuation"] = { fg = c.text },
  ["@comment"] = { fg = c.muted, italic = true },
  ["@tag"] = { fg = c.blue },
  ["@tag.attribute"] = { fg = c.lightblue },
  ["@markup.heading"] = { fg = c.orange, bold = true },
  ["@markup.link"] = { fg = c.blue, underline = true },
  ["@markup.raw"] = { fg = c.green },

  -- Language servers' names, set to agree with tree-sitter, so that a field
  -- does not change colour the moment the server attaches.
  ["@lsp.type.property"] = { fg = c.blue },
  ["@lsp.type.field"] = { fg = c.blue },
  ["@lsp.type.variable"] = { fg = c.text },
  ["@lsp.type.parameter"] = { fg = c.text },
  ["@lsp.type.namespace"] = { fg = c.text },
  ["@lsp.type.function"] = { fg = c.cyan },
  ["@lsp.type.method"] = { fg = c.cyan },
  ["@lsp.type.macro"] = { fg = c.cyan },
  ["@lsp.type.class"] = { fg = c.lightblue },
  ["@lsp.type.struct"] = { fg = c.lightblue },
  ["@lsp.type.interface"] = { fg = c.lightblue },
  ["@lsp.type.enum"] = { fg = c.lightblue },
  ["@lsp.type.type"] = { fg = c.lightblue },
  ["@lsp.type.builtinType"] = { fg = c.lightblue },
  ["@lsp.type.typeParameter"] = { fg = c.lightblue },
  ["@lsp.type.enumMember"] = { fg = c.pink },
  ["@lsp.type.keyword"] = { fg = c.purple },
  ["@lsp.type.number"] = { fg = c.gold },
  ["@lsp.type.string"] = { fg = c.green },
  ["@lsp.type.comment"] = {},

  -- Problems: wavy underline in the colour, mark in the margin -------------
  DiagnosticError = { fg = c.red },
  DiagnosticWarn = { fg = c.yellow },
  DiagnosticInfo = { fg = c.muted },
  DiagnosticHint = { fg = c.muted },
  DiagnosticOk = { fg = c.green },
  DiagnosticUnderlineError = { undercurl = true, sp = c.red },
  DiagnosticUnderlineWarn = { undercurl = true, sp = c.yellow },
  DiagnosticUnderlineInfo = { undercurl = true, sp = c.muted },
  DiagnosticUnderlineHint = { undercurl = true, sp = c.muted },
  DiagnosticUnnecessary = { fg = c.muted },
  LspInlayHint = { fg = c.muted, italic = true },

  -- The bar at the top of each split (lua/ide/bar.lua) ---------------------
  IdeModeNormal = { fg = c.mantle, bg = c.orange, bold = true },
  IdeModeInsert = { fg = c.mantle, bg = c.green, bold = true },
  IdeModeVisual = { fg = c.mantle, bg = c.purple, bold = true },
  IdeModeReplace = { fg = c.mantle, bg = c.red, bold = true },
  IdeModeCommand = { fg = c.mantle, bg = c.gold, bold = true },
  IdeModeTerminal = { fg = c.mantle, bg = c.cyan, bold = true },
  WinBar = { fg = c.text, bg = c.surface },
  WinBarNC = { fg = c.faint, bg = c.bar_nc },
  IdeTab = { fg = c.dim, bg = c.surface },
  IdeTabActive = { fg = c.bright, bg = c.base, bold = true },
  IdeTabNC = { fg = c.faint, bg = c.bar_nc },
  IdeTabActiveNC = { fg = c.dim, bg = c.tab_nc },
  IdeError = { fg = c.red, bg = c.surface },
  IdeWarn = { fg = c.yellow, bg = c.surface },

  -- The Space menu (which-key) ---------------------------------------------
  WhichKeyNormal = { fg = c.text, bg = c.mantle },
  WhichKeyBorder = { fg = c.orange, bg = c.mantle },
  WhichKeyTitle = { fg = c.dim, bg = c.mantle },
  WhichKey = { fg = c.gold, bold = true },
  WhichKeyGroup = { fg = c.blue },
  WhichKeyDesc = { fg = c.text },
  WhichKeySeparator = { fg = c.muted },

  -- The search popup (Telescope), one orange frame -------------------------
  TelescopeNormal = { fg = c.text, bg = c.mantle },
  TelescopePromptNormal = { fg = c.text, bg = c.mantle },
  TelescopeResultsNormal = { fg = c.text, bg = c.mantle },
  TelescopePreviewNormal = { fg = c.text, bg = c.mantle },
  TelescopeBorder = { fg = c.orange, bg = c.mantle },
  TelescopePromptBorder = { fg = c.orange, bg = c.mantle },
  TelescopeResultsBorder = { fg = c.orange, bg = c.mantle },
  TelescopePreviewBorder = { fg = c.orange, bg = c.mantle },
  TelescopeTitle = { fg = c.dim, bg = c.mantle },
  TelescopePromptTitle = { fg = c.dim, bg = c.mantle },
  TelescopeResultsTitle = { fg = c.dim, bg = c.mantle },
  TelescopePreviewTitle = { fg = c.dim, bg = c.mantle },
  TelescopePromptPrefix = { fg = c.orange, bg = c.mantle },
  TelescopeSelection = { fg = c.bright, bg = c.surface, bold = true },
  TelescopeMatching = { fg = c.orange, bold = true },

  -- The : command box and Save as (noice), framed like the other popups ----
  NoiceCmdlinePopup = { fg = c.text, bg = c.mantle },
  NoiceCmdlinePopupBorder = { fg = c.orange, bg = c.mantle },
  NoiceCmdlinePopupBorderSearch = { fg = c.orange, bg = c.mantle },
  NoiceCmdlinePopupBorderInput = { fg = c.orange, bg = c.mantle },
  NoiceCmdlinePopupTitle = { fg = c.dim, bg = c.mantle },
  NoiceCmdlinePopupTitleInput = { fg = c.dim, bg = c.mantle },
  NoiceCmdlineIcon = { fg = c.orange },
  NoiceCmdlineIconSearch = { fg = c.orange },
  NoiceCmdlineIconInput = { fg = c.orange },
  NoicePopupBorder = { fg = c.orange, bg = c.mantle },
  NoiceConfirmBorder = { fg = c.orange, bg = c.mantle },
  NoiceMini = { fg = c.text, bg = c.mantle },

  -- The tree (nvim-tree), transparent like the editor ----------------------
  NvimTreeNormal = { fg = c.text, bg = c.none },
  NvimTreeNormalNC = { fg = c.text, bg = c.none },
  NvimTreeEndOfBuffer = { fg = c.base, bg = c.none },
  NvimTreeWinSeparator = { fg = c.overlay, bg = c.none },
  NvimTreeCursorLine = { bg = c.surface },
  NvimTreeRootFolder = { fg = c.bright, bold = true },
  NvimTreeFolderName = { fg = c.blue },
  NvimTreeOpenedFolderName = { fg = c.blue },
  NvimTreeEmptyFolderName = { fg = c.blue },
  NvimTreeFolderArrowClosed = { fg = c.muted },
  NvimTreeFolderArrowOpen = { fg = c.muted },
  NvimTreeIndentMarker = { fg = c.overlay },
  NvimTreeGitDirtyIcon = { fg = c.yellow },
  NvimTreeGitNewIcon = { fg = c.green },
  NvimTreeGitDeletedIcon = { fg = c.red },
  NvimTreeGitStagedIcon = { fg = c.green },
  NvimTreeGitIgnoredIcon = { fg = c.muted },

  -- Changed lines in the margin (gitsigns) ---------------------------------
  GitSignsAdd = { fg = c.green },
  GitSignsChange = { fg = c.yellow },
  GitSignsDelete = { fg = c.red },
}

for name, spec in pairs(groups) do
  vim.api.nvim_set_hl(0, name, spec)
end

-- The 16 colours programs in the panel's terminal use, the same as kitty's.
local terminal = {
  c.surface, c.red, c.green, c.yellow, c.blue, c.pink, c.cyan, c.text,
  c.muted, c.red, c.green, c.gold, c.lightblue, c.pink, c.cyan, "#ffffff",
}
for index, colour in ipairs(terminal) do
  vim.g["terminal_color_" .. (index - 1)] = colour
end
