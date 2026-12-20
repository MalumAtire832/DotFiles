-- Keys added on top of Neovim's defaults. Nothing else is bound.
--
-- Arrow keys instead of h/j/k/l, which are not a row on Dvorak. The modifier
-- names the layer being moved in, the same ladder as the rest of the desktop:
--
--   Super+arrows        sway windows       (config/sway/config)
--   Ctrl+arrows         nvim's tiles: tree, editor splits, panel (here)
--   Shift+Left/Right    the current split's tabs                  (here)
--   Ctrl+Shift+arrows   kitty, never reaches nvim
--
-- The Space-prefixed keys below are provisional, until the keys are worked
-- out as a whole.

local panel = require("ide.panel")
local bar = require("ide.bar")

-- Ctrl+arrows move between tiles, also out of the panel's terminal: inside
-- nvim's terminal every key normally goes to the shell, so terminal mode
-- gets its own copy of the mapping.
local directions = { Left = "h", Down = "j", Up = "k", Right = "l" }
for arrow, key in pairs(directions) do
  vim.keymap.set("n", "<C-" .. arrow .. ">", "<C-w>" .. key, { desc = "Tile " .. arrow:lower() })
  vim.keymap.set("t", "<C-" .. arrow .. ">", "<C-\\><C-n><C-w>" .. key, { desc = "Tile " .. arrow:lower() })
end

-- Ctrl+`: hide or show the console panel, from anywhere.
vim.keymap.set({ "n", "i", "t" }, "<C-`>", panel.toggle, { desc = "Toggle the panel" })

-- In normal mode these replace Vim's word-wise motions, which b and w cover.
vim.keymap.set("n", "<S-Left>", function() bar.cycle(-1) end, { desc = "Previous tab" })
vim.keymap.set("n", "<S-Right>", function() bar.cycle(1) end, { desc = "Next tab" })
vim.keymap.set("n", "<leader>x", bar.close, { desc = "Close tab" })

-- Ctrl+T: the search popup, Files tab first (Visual Studio's key for it).
-- This replaces Vim's own Ctrl+T, "back up the tag stack", which Ctrl+O
-- covers.
vim.keymap.set("n", "<C-t>", function() require("ide.search").open(1) end, { desc = "Search" })

vim.keymap.set("n", "<leader>g", function() require("ide.lazygit").open() end, { desc = "lazygit" })

vim.keymap.set("n", "<leader>e", function()
  require("nvim-tree.api").tree.toggle({ focus = true })
end, { desc = "File tree" })
-- In the tree itself, W collapses every folder (nvim-tree's own key).

vim.keymap.set("n", "<leader>cf", function()
  vim.lsp.buf.format({ timeout_ms = 2000 })
end, { desc = "Format file" })

vim.keymap.set("n", "<leader>ch", function()
  local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
  vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
end, { desc = "Toggle inlay hints" })

-- Tab accepts a completion, the first one if none is picked yet; Enter stays
-- a newline. Without the menu open, Tab is Tab. Neovim's own key for
-- accepting is Ctrl+Y, which keeps working.
vim.keymap.set("i", "<Tab>", function()
  if vim.fn.pumvisible() == 0 then
    return "<Tab>"
  end
  return vim.fn.complete_info({ "selected" }).selected == -1 and "<C-n><C-y>" or "<C-y>"
end, { expr = true, desc = "Accept completion" })

-- gd (go to definition) is set in lua/lsp.lua, only where a server is attached.
