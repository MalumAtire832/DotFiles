# q closes
Decided 2026-12-20.

## Neovim's way
Closing is `:q` (quit a window) or `:bd` (delete a buffer). On its own in normal mode, q starts recording a macro.

## Ours
Space q closes the current tab, and Space w q closes the current split. Vim's own q, recording a macro, is untouched: these are behind Space.

Space q closes the file shown; the split then shows its next tab. Closing the last tab also closes its split, unless it is the only split, which then stays empty so the editor area never disappears. A file with unsaved changes is never closed.

## Why
Super+Shift+q closes a window in sway, and q closed panes in zellij: q means close across the desktop. Closing a tab is the most frequent close, so it gets the short form.

## Where
`config/nvim/lua/keymaps.lua`, and `close()` in `config/nvim/lua/ide/bar.lua`
