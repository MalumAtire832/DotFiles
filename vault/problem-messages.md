# Problem messages only on the cursor's line
Decided 2026-12-20.

## Neovim's way
Since 0.11 nothing is shown inline by default; the common setup, and the previous one here, writes every problem's message at the end of its line.

## Ours
Every problem is a wavy underline in its colour (red error, amber warning, grey hint and info) with a mark in the margin. Only the line the cursor is on shows its message, in a small bubble at its end, drawn by tiny-inline-diagnostic.nvim.

## Why
Messages on every line clutter the file; none at all means hunting for them. Compared side by side on the design canvas against a popup, lines underneath and messages everywhere, this read best.

## Where
`config/nvim/lua/lsp.lua`, and the plugin in `config/nvim/lua/plugins.lua`
