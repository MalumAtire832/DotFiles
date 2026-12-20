# Ctrl+S saves
Decided 2026-12-20.

## Neovim's way
Saving is `:w`, typed on the command line. Ctrl+S does nothing in normal mode; in insert mode it shows signature help, the parameters of the function being called (a default since Neovim 0.11). A file with no name cannot be saved until one is given: `:w path/name`.

## Ours
Ctrl+S saves, in normal and insert mode; in insert mode it stays in insert mode. A file with no name yet, such as one typed into a new empty split, first asks for a name in a "Save as" box, starting from the project folder; folders in the name that do not exist yet are created, and the tree then shows the new file.

Signature help moves to Ctrl+K in insert mode, and is also Space c s in the menu.

## Why
Ctrl+S is the save key in Rider, VS Code and nearly everything else. Ctrl+K is where Rider and VS Code put parameter info; Neovim's own insert-mode Ctrl+K, typing special characters, is covered by the Compose key on this keyboard. Both keys were tested through kitty itself (not injected inside nvim) and arrive in nvim.

## Where
`config/nvim/lua/keymaps.lua`
