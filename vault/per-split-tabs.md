# Each split has its own tabs
Decided 2026-12-18.

## Neovim's way
One global list of open files (buffers), shared by every window. Vim's "tabs" are something else again: whole layouts of windows.

## Ours
Each editor split has its own row of tabs at its top, starting at the split's left edge, like editor groups in VS Code and IntelliJ. A file opened in a split joins that split's tabs; Shift+←/→ cycle through them; closing a tab affects only that split. With the mouse, clicking a tab's name switches to it, and each tab has a × at its right edge that closes it, whichever split it is in and whether or not it is the tab shown.

## Why
It is how the IDEs in daily use behave. Neovim keeps no per-window list, so the lists are kept in our own code, in a window variable.

## Where
`config/nvim/lua/ide/bar.lua`
