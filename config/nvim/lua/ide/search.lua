-- One search popup with three tabs, in the manner of Visual Studio's Ctrl+T
-- (Go To All) or IntelliJ's Search Everywhere:
--
--   [ Files ]   Text   Symbols
--
-- Files matches names against the whole path, Text searches the contents of
-- every file in the project, Symbols finds types and methods through the
-- language server. Tab moves to the next tab and Shift+Tab to the previous
-- one, carrying over what has been typed.
--
-- Telescope has no tabs inside one picker; each search is its own picker.
-- Switching tabs closes the current one and opens the next with the same
-- text, which looks the same from the outside.

local M = {}

local TABS = { "Files", "Text", "Symbols" }

-- ripgrep skips hidden files (.github/, .editorconfig) unless told not to;
-- .git itself is never interesting. What .gitignore excludes stays excluded.
local RG_HIDDEN = { "--hidden", "--glob", "!.git/" }

local function title(index)
  local parts = {}
  for i, name in ipairs(TABS) do
    table.insert(parts, i == index and ("[ " .. name .. " ]") or name)
  end
  return table.concat(parts, "   ")
end

function M.open(index, text)
  index = index or 1
  local builtin = require("telescope.builtin")
  local actions = require("telescope.actions")
  local state = require("telescope.actions.state")

  local function switch(step)
    return function(prompt_buf)
      local typed = state.get_current_line()
      actions.close(prompt_buf)
      M.open((index - 1 + step) % #TABS + 1, typed)
    end
  end

  local opts = {
    prompt_title = title(index),
    -- Telescope titles the Files preview "Grep Preview", left over from its
    -- grep picker.
    preview_title = "Preview",
    default_text = text,
    attach_mappings = function(_, map)
      map({ "i", "n" }, "<Tab>", switch(1))
      map({ "i", "n" }, "<S-Tab>", switch(-1))
      return true
    end,
  }

  if index == 1 then
    opts.find_command = vim.list_extend({ "rg", "--files" }, RG_HIDDEN)
    builtin.find_files(opts)
  elseif index == 2 then
    opts.additional_args = RG_HIDDEN
    builtin.live_grep(opts)
  else
    -- The language server answers for the project of the file being edited,
    -- so this needs one open: in an empty editor there is no server to ask.
    if #vim.lsp.get_clients({ bufnr = 0, method = "workspace/symbol" }) == 0 then
      vim.notify("Symbols: open a file of the project first, so its language server can answer", vim.log.levels.WARN)
      return
    end
    builtin.lsp_dynamic_workspace_symbols(opts)
  end
end

-- Telescope draws three windows, the search line, the results and the
-- preview, each with its own box, on the editor's own background, which
-- made the popup hard to tell from the code behind it. These border pieces
-- join the three boxes into one frame with dividers, and the colours below
-- give it the Space menu's look: an orange frame on a darker background.
-- Order per window: top, right, bottom, left, then the corners top-left,
-- top-right, bottom-right, bottom-left.
local BORDERS = {
  prompt = { "─", "│", "─", "│", "╭", "┬", "┤", "├" },
  results = { " ", "│", "─", "│", "│", "│", "┴", "╰" },
  preview = { "─", "│", "─", " ", "─", "╮", "╯", "─" },
}

local function colours()
  local float = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false })
  local bg = float.bg
  for _, name in ipairs({ "TelescopeNormal", "TelescopePromptNormal", "TelescopeResultsNormal", "TelescopePreviewNormal" }) do
    vim.api.nvim_set_hl(0, name, { link = "NormalFloat" })
  end
  for _, name in ipairs({ "TelescopeBorder", "TelescopePromptBorder", "TelescopeResultsBorder", "TelescopePreviewBorder" }) do
    vim.api.nvim_set_hl(0, name, { fg = "#ff9052", bg = bg })
  end
  for _, name in ipairs({ "TelescopeTitle", "TelescopePromptTitle", "TelescopeResultsTitle", "TelescopePreviewTitle" }) do
    vim.api.nvim_set_hl(0, name, { fg = "#b7b7b7", bg = bg })
  end
end

function M.setup()
  local telescope = require("telescope")
  telescope.setup({
    defaults = {
      -- The popup is centred; results above the search line read top-down.
      sorting_strategy = "ascending",
      layout_config = { prompt_position = "top", width = 0.8, height = 0.8 },
      borderchars = BORDERS,
      -- The results box needs no title of its own inside the shared frame.
      results_title = false,
    },
  })
  telescope.load_extension("fzf")
  colours()
  vim.api.nvim_create_autocmd("ColorScheme", { callback = colours })
end

return M
