# Splits: h beside, v below
Decided 2026-12-20.

## Neovim's way
`:vsplit` (Ctrl+W v) puts the new window beside the current one, because the line dividing them is vertical. `:split` (Ctrl+W s) puts it below.

## Ours
Space w h splits beside, Space w v splits below. The menu names them as sway does: "Split horizontal" and "Split vertical" (renamed from "Split beside" and "Split below" on 2026-12-20). Read with Vim's naming in mind they look swapped; they are not.

The new split starts empty (`:vnew`, `:new`), not showing the current file a second time as Vim's split does: a split is opened to put a different file next to this one. Changed 2026-12-20 after the first version kept doubling the file being edited.

## Why
This follows sway, where Super+h is `splith` (the next window opens beside: a horizontal layout) and Super+v is `splitv` (the next window opens below: a vertical layout). zellij was set up the same way. sway names a split by how the windows are laid out, Vim by the line between them, so the same letter means opposite things in the two. One meaning across the whole desktop beats Vim's.

## Where
`config/nvim/lua/keymaps.lua`
