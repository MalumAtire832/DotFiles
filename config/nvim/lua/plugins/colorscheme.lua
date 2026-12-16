-- Kill la Kill over oxocarbon.nvim. Keep terminal slots in sync with kitty.
-- Slot 3 carries gold so warnings remain distinct from errors.

local yellow = "#f6d552" -- Senketsu gold
local dark_yellow = "#edb944" -- amber

local base = "#212121"
local text = "#e6e6e6"

-- the 16 terminal colours, kept identical to config/kitty/oxocarbon.conf
local terminal_colors = {
  [0] = "#2b2b2b",
  [1] = "#ff7066",
  [2] = "#9bd978",
  [3] = dark_yellow,
  [4] = "#79baff",
  [5] = "#ff8bcc",
  [6] = "#60e3df",
  [7] = "#e6e6e6",
  [8] = "#a3a3a3",
  [9] = "#ff7066",
  [10] = "#9bd978",
  [11] = yellow,
  [12] = "#b1d9ff",
  [13] = "#ff8bcc",
  [14] = "#60e3df",
  [15] = "#ffffff",
}

-- Set this to the preferred preset for new sessions. :KlkTheme switches live.
local default_theme = "Junketsu"
local active_theme = default_theme
local names = { "Junketsu", "Senketsu", "Honnoji" }

local function presets(c)
  return {
    Junketsu = {
      field = c.base11, string = c.base13, number = yellow,
      keyword = c.base14, method = c.base08, type = c.base15, error = c.base10,
    },
    Senketsu = {
      field = c.base09, string = "#ffdf92", number = c.base08,
      keyword = c.base10, method = c.base14, type = "#ffc099", error = "#ff4242",
    },
    Honnoji = {
      field = c.base11, string = c.base13, number = yellow,
      keyword = c.base09, method = c.base08, type = c.base14, error = c.base10,
    },
  }
end

-- Keep Tree-sitter, semantic tokens and Vim's C# syntax in agreement.
-- Otherwise fields can change colour as soon as the language server attaches.
local function apply_syntax(colors)
  local theme = presets(colors)[active_theme]
  local function paint(color, groups, italic)
    for name in groups:gmatch("%S+") do
      vim.api.nvim_set_hl(0, name, { fg = color, italic = italic })
    end
  end

  paint(theme.field, [[
    @property @property.yaml @property.json @variable.member @variable.member.rust
    @lsp.type.property @lsp.type.property.rust @lsp.type.field
  ]])
  paint(theme.string, [[
    String @string @string.yaml @string.json @string.rust @lsp.type.string
    csInterpolatedString csString csQuote
  ]])
  paint(theme.number, "Number Float @number @number.float @lsp.type.number csInteger")
  paint(colors.base12, "Boolean Constant @constant @constant.builtin @boolean @lsp.type.enumMember")
  paint(theme.keyword, [[
    Keyword Statement @keyword @keyword.function @keyword.type @keyword.conditional @keyword.return
    @lsp.type.keyword csAccessModifier csClass csConditional csModifier csNew csStorage csUnspecifiedStatement
  ]])
  paint(theme.method, [[
    Function @function @function.call @function.macro @function.method @function.method.call
    @lsp.type.function @lsp.type.method @lsp.type.macro
  ]])
  paint(theme.type, [[
    Type @type @type.builtin @lsp.type.type @lsp.type.struct @lsp.type.class @lsp.type.builtinType
    csClassType csNewType csType
  ]])
  paint(text, [[
    Operator @operator @punctuation @punctuation.bracket @punctuation.delimiter @punctuation.special
    @variable @variable.builtin @lsp.type.variable csOpSymbols csInterpolationDelimiter csInterpolation
  ]])
  paint(theme.error, "DiagnosticError")
  paint(colors.base03, "Comment @comment csLineComment", true)
end

-- groups upstream paints purple because it has no yellow of its own
local warn_groups = {
  "DiagnosticWarn",
  "HealthWarning",
  "WarningMsg",
  "NotifyWARNBorder",
  "NotifyWARNIcon",
  "NotifyWARNTitle",
}

-- Upstream builds highlights before ColorScheme fires. Translate its resolved
-- colours while keeping links, styles and the palette used by lualine intact.
local function apply_overrides()
  local palette = require("oxocarbon").oxocarbon
  local colors = {
    base00 = base, base01 = terminal_colors[0], base02 = "#404040",
    base03 = "#a3a3a3", base04 = text, base05 = "#fafafa", blend = "#171717",
    base07 = "#40c6bc", base08 = terminal_colors[6], base09 = "#ff9052",
    base10 = terminal_colors[1], base11 = terminal_colors[4], base12 = terminal_colors[5],
    base13 = terminal_colors[2], base14 = "#c09cff", base15 = "#b1d9ff",
  }
  local replacements = {}
  for key, color in pairs(colors) do
    replacements[tonumber(palette[key]:sub(2), 16)] = color
    palette[key] = color
  end
  for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
    if not hl.link and (replacements[hl.fg] or replacements[hl.bg] or replacements[hl.sp]) then
      for _, field in ipairs({ "fg", "bg", "sp" }) do
        hl[field] = replacements[hl[field]] or hl[field]
      end
      vim.api.nvim_set_hl(0, name, hl)
    end
  end

  apply_syntax(colors)

  for _, group in ipairs(warn_groups) do
    vim.api.nvim_set_hl(0, group, { fg = yellow })
  end
  vim.api.nvim_set_hl(0, "DiagnosticUnderlineWarn", { sp = yellow, undercurl = true })
  vim.api.nvim_set_hl(0, "StatusLineDiagnosticWarn", { fg = yellow, bg = base, bold = true })

  -- Added/Changed/Removed are left at Neovim's off-palette defaults upstream;
  -- gitsigns and friends hang off them, so point them at the diff colours.
  vim.api.nvim_set_hl(0, "Added", { link = "DiffAdded" })
  vim.api.nvim_set_hl(0, "Changed", { link = "DiffChanged" })
  vim.api.nvim_set_hl(0, "Removed", { link = "DiffRemoved" })

  for index, color in pairs(terminal_colors) do
    vim.g["terminal_color_" .. index] = color
  end
end

return {
  {
    "nyoom-engineering/oxocarbon.nvim",
    -- The repository ships a rockspec (and Fennel sources with make.fnl),
    -- which lazy.nvim would otherwise try to build through luarocks. The
    -- compiled Lua under lua/ and colors/ is already committed upstream, so
    -- there is nothing to build.
    build = false,
    lazy = false,
    priority = 1000,
    init = function()
      vim.opt.background = "dark"
      vim.api.nvim_create_user_command("KlkTheme", function(cmd)
        if cmd.args == "" then
          print(active_theme)
          return
        end
        for _, name in ipairs(names) do
          if name:lower() == cmd.args:lower() then
            active_theme = name
            apply_syntax(require("oxocarbon").oxocarbon)
            return
          end
        end
        vim.notify("Choose " .. table.concat(names, ", "), vim.log.levels.ERROR)
      end, {
        nargs = "?",
        desc = "Show or switch the Kill la Kill syntax palette",
        complete = function()
          return names
        end,
      })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("oxocarbon_overrides", { clear = true }),
        pattern = "oxocarbon",
        callback = apply_overrides,
      })
    end,
  },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "oxocarbon",
    },
  },

  -- lualine's "auto" theme resolves by colorscheme name and picks up the
  -- lualine theme shipped with oxocarbon.nvim; nothing to configure here.
}
