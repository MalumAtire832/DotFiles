-- Neovim, set up by hand as an IDE: no distribution, a handful of plugins,
-- everything else Neovim's own. Each file under lua/ is one concern:
--
--   lua/plugins.lua   what is installed, through the built-in vim.pack
--   lua/lsp.lua       language servers, completion, problems, formatting
--   lua/ide/          the layout: tree, split bars with tabs, console panel
--   lua/keymaps.lua   the keys added on top of Neovim's defaults
--   lsp/<name>.lua    per-server settings, merged over nvim-lspconfig's

-- Language servers live in per-language install folders that are on PATH
-- only after .zshrc. Adding them here means a server is found however nvim
-- was started.
local home = vim.env.HOME
vim.env.PATH = table.concat({
  home .. "/.local/bin", -- yaml-language-server (npm), claude
  home .. "/.cargo/bin", -- rust-analyzer (rustup)
  home .. "/go/bin", -- gopls
  home .. "/.dotnet/tools", -- csharp-ls
  vim.env.PATH,
}, ":")

vim.g.mapleader = " "

-- netrw, Neovim's built-in file browser, is replaced by nvim-tree. It has to
-- be switched off before anything loads, or the two fight over folders and
-- nvim-tree's start-up fails with E216 (no FileExplorer group).
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.number = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes" -- keeps the text from shifting when an error appears
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus" -- yank and paste through the Wayland clipboard
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.undofile = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.scrolloff = 8

-- A thin bar cursor in normal mode as well as insert, matching kitty's beam.
vim.opt.guicursor = "n:ver25,v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20,t:block-blinkon500-blinkoff500-TermCursor"

-- No bars along the bottom of the screen: each split's bar at its top shows
-- the mode and the status (lua/ide/bar.lua), and noice shows the command
-- line and messages as popups (lua/plugins.lua).
vim.opt.laststatus = 0
vim.opt.cmdheight = 0
vim.opt.showmode = false
vim.opt.ruler = false
-- Pending keys are shown by the Space menu, not echoed bottom-left.
vim.opt.showcmd = false
-- Even with laststatus=0 Neovim draws a status line between windows stacked
-- one above the other (an editor above the panel). Make that a plain line
-- instead of a file name sitting at the left of the screen.
vim.opt.statusline = "%#WinSeparator#%{repeat('─', winwidth(0))}"
-- No ~ markers after the end of a file, which also lined the tree's edge.
vim.opt.fillchars:append({ eob = " " })

-- Every colour, in one file: colors/killlakill.lua. Loaded before the
-- plugins, because some of them copy colours when they start.
vim.cmd.colorscheme("killlakill")

require("plugins")
require("ide").setup()
require("lsp")
require("keymaps")
