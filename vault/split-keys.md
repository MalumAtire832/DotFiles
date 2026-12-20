# Splits: h beside, v below
Decided 2026-12-20.

## Neovim's way
`:vsplit` (Ctrl+W v) puts the new window beside the current one, because the line dividing them is vertical. `:split` (Ctrl+W s) puts it below.

## Ours
Space w h splits beside, Space w v splits below.

## Why
This follows sway, where Super+h is `splith` (the next window opens beside: a horizontal layout) and Super+v is `splitv` (the next window opens below: a vertical layout). zellij was set up the same way. sway names a split by how the windows are laid out, Vim by the line between them, so the same letter means opposite things in the two. One meaning across the whole desktop beats Vim's.

## Where
`config/nvim/lua/keymaps.lua`
