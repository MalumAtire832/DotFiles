-- Plugins, installed by Neovim's built-in vim.pack into
-- ~/.local/share/nvim/site/pack/core/opt. The versions are pinned in
-- nvim-pack-lock.json next to init.lua, which vim.pack writes itself.
-- :lua vim.pack.update() fetches newer versions and shows what changed.

vim.pack.add({
  -- Default settings for each language server (command, file types, root
  -- markers). It only provides lsp/<name>.lua files; lua/lsp.lua turns them on.
  "https://github.com/neovim/nvim-lspconfig",
  -- Installs the tree-sitter parsers that the highlighting comes from.
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  -- The file tree on the left.
  "https://github.com/nvim-tree/nvim-tree.lua",
  -- File-type icons (Rust, C#, YAML, folders, …) for the tree; Telescope
  -- picks them up by itself for the search popup's file list. The glyphs
  -- come from kitty's Nerd Font.
  "https://github.com/nvim-tree/nvim-web-devicons",
  -- Shows the : and / command line as a box in the middle of the screen and
  -- messages briefly in a corner, instead of on the bottom row. nui.nvim is
  -- the window library it draws with. Neovim 0.12's own `ui2` aims to do the
  -- same; once it is no longer experimental, these two can go.
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/folke/noice.nvim",
  -- The problem message of the cursor's line, in a small bubble at its end.
  "https://github.com/rachartier/tiny-inline-diagnostic.nvim",
  -- The search popup (lua/ide/search.lua). plenary is a library Telescope
  -- is built on; fzf-native is its compiled matcher, which keeps it fast.
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",
  "https://github.com/nvim-telescope/telescope-fzf-native.nvim",
  -- Marks added, changed and deleted lines in the margin.
  "https://github.com/lewis6991/gitsigns.nvim",
  -- The Space menu: a popup of every key that can follow, with its name
  -- (vault/space-menu.md).
  "https://github.com/folke/which-key.nvim",
})

-- fzf-native has to be compiled, and vim.pack has no build step: run make
-- once, whenever the compiled library is missing (first install, or after an
-- update replaced the folder).
local fzf_dir = vim.fn.stdpath("data") .. "/site/pack/core/opt/telescope-fzf-native.nvim"
if vim.fn.filereadable(fzf_dir .. "/build/libfzf.so") == 0 then
  vim.system({ "make" }, { cwd = fzf_dir }):wait()
end

-- Parsers are compiled with the tree-sitter CLI the first time and kept;
-- this is a no-op once they exist.
local languages = {
  "yaml", "rust", "go", "gomod", "gosum", "c_sharp",
  "toml", "json", "lua", "markdown", "markdown_inline", "bash",
}
require("nvim-treesitter").install(languages)

-- Neovim highlights with tree-sitter only when asked to, per buffer.
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- The icons keep their usual colour per language, except a few whose dark
-- shade was hard to read on this background; those take the palette's
-- brighter version of the same hue. The glyphs stay as the icon set has them.
local devicons = require("nvim-web-devicons")
local palette = require("palette")
devicons.setup()
local brighter = {
  cs = palette.green, -- C#, dark olive
  csproj = palette.purple, -- .NET, dark violet
  yaml = palette.red, -- dark red
  yml = palette.red,
}
for extension, colour in pairs(brighter) do
  local icon = devicons.get_icon("x." .. extension, extension)
  devicons.set_icon({ [extension] = { icon = icon, color = colour, name = extension } })
end

require("nvim-tree").setup({
  hijack_netrw = true,
  -- `nvim <folder>` is handled by the IDE layout (lua/ide/init.lua), which
  -- opens the tree beside an editor. Left on, nvim-tree would turn the
  -- folder's window itself into the tree, leaving no editor at all.
  hijack_directories = { enable = false },
  -- The tree expands to and highlights the file being edited.
  update_focused_file = { enable = true },
  view = { width = 32 },
  -- Neovim's swap files (.name.swp, .swo, …) are not project files.
  -- .git is git's own folder, never opened by hand; the search skips it too.
  filters = { custom = { "\\.sw[a-p]$", "^\\.git$" } },
  renderer = {
    -- The project's folder name as the tree's title, not its full path.
    root_folder_label = ":t",
    -- An icon before every file and folder, by type (nvim-web-devicons), next
    -- to the folders' open/closed arrows.
    icons = { show = { file = true, folder = true, folder_arrow = true } },
  },
  actions = { open_file = { window_picker = { enable = false } } },
})

require("noice").setup({
  cmdline = { view = "cmdline_popup" },
  messages = { enabled = true, view = "mini" },
  -- Only the command line and messages: noice can take over LSP popups,
  -- notifications and more, all left to Neovim here.
  lsp = {
    progress = { enabled = false },
    hover = { enabled = false },
    signature = { enabled = false },
    message = { enabled = false },
  },
  notify = { enabled = false },
})

require("ide.search").setup()
require("gitsigns").setup()

-- tiny-inline-diagnostic is set up in lua/lsp.lua, after the problem colours:
-- it copies them when it starts.
