-- Oxocarbon -- IBM Carbon dark
-- https://github.com/nyoom-engineering/oxocarbon
-- This is nvim's palette file: the same oxocarbon as every other tool in
-- the repository, whose canonical hex values are listed in README.md.
--
-- Two deliberate deviations from upstream:
--   * Upstream Oxocarbon ships no yellow, so warnings come out purple. The
--     overrides below park IBM Carbon yellow-30 there instead, matching the
--     terminal palette where slot 3 carries yellow.
--   * :terminal colours are remapped to the exact 16 colours in
--     config/kitty/oxocarbon.conf; upstream's mapping paints red as blue.

local yellow = "#f1c21b" -- Carbon yellow-30
local dark_yellow = "#d2a106" -- Carbon yellow-40

local base = "#161616"

-- the 16 terminal colours, kept identical to config/kitty/oxocarbon.conf
local terminal_colors = {
  [0] = "#262626",
  [1] = "#ff7eb6",
  [2] = "#42be65",
  [3] = dark_yellow,
  [4] = "#33b1ff",
  [5] = "#ee5396",
  [6] = "#3ddbd9",
  [7] = "#dde1e6",
  [8] = "#393939",
  [9] = "#ff7eb6",
  [10] = "#42be65",
  [11] = yellow,
  [12] = "#33b1ff",
  [13] = "#ee5396",
  [14] = "#3ddbd9",
  [15] = "#ffffff",
}

-- groups upstream paints purple because it has no yellow of its own
local warn_groups = {
  "DiagnosticWarn",
  "HealthWarning",
  "WarningMsg",
  "NotifyWARNBorder",
  "NotifyWARNIcon",
  "NotifyWARNTitle",
}

local function apply_overrides()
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
