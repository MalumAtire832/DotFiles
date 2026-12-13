-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Arrow keys instead of h/j/k/l. On Dvorak, h/j/k/l are not a row under the
-- fingers, so every shortcut built on them is moved onto arrows, with the
-- modifier naming the layer being moved in -- the same ladder the rest of
-- the desktop already uses:
--
--   Super+arrows  sway windows          (config/sway/config)
--   Alt+arrows    zellij panes          (config/zellij/config.kdl)
--   Ctrl+arrows   nvim splits           (here)
--   Shift+←/→     nvim's open files     (here)
--
-- The h/j/k/l versions LazyVim ships are left in place; these are added.

-- Ctrl+arrows move between splits: the file tree, the file, and any files
-- side by side. LazyVim binds them to resizing splits, which these replace;
-- drag a split's border with the mouse to resize instead. Ctrl+Shift+arrows
-- would have been the natural new home for resizing, but kitty takes those
-- for its own tabs before nvim ever sees them.
vim.keymap.set("n", "<C-Left>", "<C-w>h", { desc = "Go to Left Window" })
vim.keymap.set("n", "<C-Down>", "<C-w>j", { desc = "Go to Lower Window" })
vim.keymap.set("n", "<C-Up>", "<C-w>k", { desc = "Go to Upper Window" })
vim.keymap.set("n", "<C-Right>", "<C-w>l", { desc = "Go to Right Window" })

-- Shift+Left/Right cycle through open files, the tabs along the top, as
-- Shift+h/l do. In normal mode these replace vim's own word-wise motions,
-- which `b` and `w` still cover.
vim.keymap.set("n", "<S-Left>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Prev Buffer" })
vim.keymap.set("n", "<S-Right>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next Buffer" })
