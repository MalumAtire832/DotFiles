# Ctrl+` toggles the panel
Decided 2026-12-18.

## Neovim's way
Neovim has no console panel. `:terminal` opens a shell in the current window.

## Ours
A console panel under the editor splits, 20% of the height (15% at first, which proved too small), open by default. Ctrl+` hides and shows it from anywhere, including from inside its own terminal. Space p does the same from the menu.

## Why
Ctrl+` is VS Code's key for its terminal panel. In many terminals Ctrl+` sends the same code as Ctrl+Space, so it relies on kitty's extended keyboard mode to arrive as itself.

## Where
`config/nvim/lua/ide/panel.lua`, and the key in `config/nvim/lua/keymaps.lua`
