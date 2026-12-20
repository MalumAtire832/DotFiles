-- Keys added on top of Neovim's defaults. Several knowingly depart from
-- Neovim's own conventions; vault/ at the repository root has a note on each,
-- with the reason.
--
-- Direct keys:
--   Ctrl+T              search popup: Files, Text, Symbols   (vault/ctrl-t-search.md)
--   Ctrl+`              console panel on/off                 (vault/ctrl-backtick-panel.md)
--   Ctrl+S              save; asks for a name if it has none (vault/ctrl-s-save.md)
--   Ctrl+K (insert)     signature help, moved from Ctrl+S
--   Ctrl+arrows         move between tree, splits and panel  (vault/arrow-keys.md)
--   Shift+Left/Right    previous/next tab of this split
--   Tab                 accept a completion                  (vault/tab-completion.md)
--
-- Everything else is in the Space menu, which which-key shows as soon as
-- Space is pressed (vault/space-menu.md). Every key needs a `desc`: it is
-- the name the menu shows.
--
-- The arrow keys are a desktop-wide ladder, the modifier naming the layer:
-- Super+arrows sway windows, Ctrl+arrows nvim's tiles, Shift+Left/Right a
-- split's tabs, Ctrl+Shift+arrows kitty. Alt+arrows are free.

local map = vim.keymap.set
local panel = require("ide.panel")
local bar = require("ide.bar")
local search = function() require("ide.search").open(1) end

-- Direct keys ---------------------------------------------------------------

-- Ctrl+arrows also work from inside the panel's terminal: there every key
-- normally goes to the shell, so terminal mode gets its own copy.
local directions = { Left = "h", Down = "j", Up = "k", Right = "l" }
for arrow, key in pairs(directions) do
  map("n", "<C-" .. arrow .. ">", "<C-w>" .. key, { desc = "Tile " .. arrow:lower() })
  map("t", "<C-" .. arrow .. ">", "<C-\\><C-n><C-w>" .. key, { desc = "Tile " .. arrow:lower() })
end

-- Replaces Vim's "back up the tag stack", which Ctrl+O covers.
map("n", "<C-t>", search, { desc = "Search" })
map({ "n", "i", "t" }, "<C-`>", panel.toggle, { desc = "Panel" })

-- In normal mode these replace Vim's word-wise motions, which b and w cover.
map("n", "<S-Left>", function() bar.cycle(-1) end, { desc = "Previous tab" })
map("n", "<S-Right>", function() bar.cycle(1) end, { desc = "Next tab" })

-- Ctrl+S saves, in normal and insert mode alike, as in Rider and VS Code
-- (vault/ctrl-s-save.md). A file with no name yet, such as one typed into
-- a new empty split, asks for one first, starting from the project folder;
-- folders in the name that do not exist yet are created.
local function save()
  if vim.api.nvim_buf_get_name(0) ~= "" then
    vim.cmd.write()
    return
  end
  vim.ui.input({ prompt = "Save as: ", default = vim.fn.getcwd() .. "/", completion = "file" }, function(name)
    if not name or name == "" or name:match("/$") then
      return
    end
    vim.fn.mkdir(vim.fn.fnamemodify(name, ":h"), "p")
    vim.cmd.write(vim.fn.fnameescape(name))
    -- Naming a file is not switching to one, which is what the tree follows,
    -- so show it the new file explicitly.
    pcall(require("nvim-tree.api").tree.find_file, { buf = vim.api.nvim_get_current_buf(), open = false, focus = false })
  end)
end
map({ "n", "i", "x" }, "<C-s>", save, { desc = "Save" })

-- Ctrl+S in insert mode was Neovim's key for signature help (the
-- parameters of the function being called); that moves to Ctrl+K, where
-- Rider and VS Code have parameter info. Ctrl+K's own insert-mode use,
-- typing special characters, is covered by the Compose key.
map("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature help" })

-- Tab accepts a completion, the first one if none is picked yet; Enter stays
-- a newline. Without the menu open, Tab is Tab. Ctrl+Y keeps working.
map("i", "<Tab>", function()
  if vim.fn.pumvisible() == 0 then
    return "<Tab>"
  end
  return vim.fn.complete_info({ "selected" }).selected == -1 and "<C-n><C-y>" or "<C-y>"
end, { expr = true, desc = "Accept completion" })

-- The Space menu -------------------------------------------------------------

map("n", "<leader>s", search, { desc = "Search…" })
map("n", "<leader>e", function()
  require("nvim-tree.api").tree.toggle({ focus = true })
end, { desc = "Tree" })
-- In the tree itself, W collapses every folder (nvim-tree's own key).
map("n", "<leader>p", panel.toggle, { desc = "Panel" })
map("n", "<leader>g", function() require("ide.lazygit").open() end, { desc = "Git (lazygit)" })
map("n", "<leader>q", bar.close, { desc = "Close tab" })

-- Window: h and v as in sway, where Super+h lays windows out side by side
-- and Super+v one below the other; q closes, as Super+Shift+q does
-- (vault/split-keys.md, vault/q-closes.md).
-- Named as sway names them: a horizontal split lays windows out side by
-- side, a vertical split one above the other. Both open an empty editor
-- (:vnew, :new) rather than Vim's :vsplit/:split, which show the current
-- file a second time; the next file opened lands in the new split.
map("n", "<leader>wh", "<cmd>vnew<cr>", { desc = "Split horizontal" })
map("n", "<leader>wv", "<cmd>new<cr>", { desc = "Split vertical" })
map("n", "<leader>wq", "<cmd>close<cr>", { desc = "Close split" })
map("n", "<leader>w=", "<C-w>=", { desc = "Equal sizes" })

-- Code: the language server's features (vault/rename-refactor.md). Neovim's
-- own keys for them (gd, grn, gra, grr, gri, K) keep working underneath.
map("n", "<leader>cd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "<leader>ci", vim.lsp.buf.implementation, { desc = "Go to implementation" })
map("n", "<leader>cu", vim.lsp.buf.references, { desc = "Find usages" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename everywhere" })
map({ "n", "x" }, "<leader>cR", vim.lsp.buf.code_action, { desc = "Refactor / fix…" })
map("n", "<leader>ck", vim.lsp.buf.hover, { desc = "Documentation" })
map("n", "<leader>cs", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("n", "<leader>cf", function()
  vim.lsp.buf.format({ timeout_ms = 2000 })
end, { desc = "Format file" })
map("n", "<leader>ch", function()
  local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
  vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
end, { desc = "Inlay hints on/off" })

local which_key = require("which-key")
which_key.setup({
  -- The Space menu appears at once: it is used as a menu, not a reminder.
  -- Other prefixes (g, ], Ctrl+W) only show it after a pause, so typing a
  -- known key does not flash it.
  -- which-key spells the Space key "<Space>" here, not " ".
  delay = function(ctx)
    return ctx.keys:find("^<[Ss]pace>") and 0 or 500
  end,
  -- Icons per entry would need another plugin; names are enough.
  -- A group is marked by the ▸ after its name, not which-key's "+" before.
  icons = { mappings = false, group = "" },
  -- A real popup in the middle of the screen, one column of keys, instead
  -- of which-key's default strip along the bottom (vault/space-menu.md):
  -- the bottom-left of the TV is where nothing should be. Fractions are
  -- positions, so 0.5 centres it.
  win = {
    col = 0.5,
    row = 0.5,
    width = 44,
    height = { min = 4, max = 0.75 },
    border = "rounded",
    padding = { 1, 2 },
    title = true,
    title_pos = "center",
    -- Centred means it may cover the cursor; that is fine for a menu.
    no_overlap = false,
  },
  layout = { width = { min = 36 } },
  -- Single keys alphabetically, then the groups. (which-key reads these keys
  -- back from Neovim, which does not keep the order they are defined in.)
  sort = { "order", "group" },
})
local function which_key_colours()
  vim.api.nvim_set_hl(0, "WhichKeyBorder", { fg = "#ff9052" })
  vim.api.nvim_set_hl(0, "WhichKeyTitle", { fg = "#b7b7b7" })
  vim.api.nvim_set_hl(0, "WhichKey", { fg = "#f6d552", bold = true })
  vim.api.nvim_set_hl(0, "WhichKeyGroup", { fg = "#79baff" })
  vim.api.nvim_set_hl(0, "WhichKeyDesc", { fg = "#e6e6e6" })
end
which_key_colours()
vim.api.nvim_create_autocmd("ColorScheme", { callback = which_key_colours })
which_key.add({
  { "<leader>w", group = "Window ▸" },
  { "<leader>c", group = "Code ▸" },
  { "<leader>d", group = "Debug ▸" },
  { "<leader>t", group = "Test ▸" },
})

-- gd (go to definition) is also set in lua/lsp.lua, per buffer, so it keeps
-- Vim's own meaning where no server runs.
