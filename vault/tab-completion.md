# Tab accepts a completion
Decided 2026-12-18.

## Neovim's way
Ctrl+Y accepts the selected item in the completion menu; Ctrl+N and Ctrl+P move through it.

## Ours
Tab accepts: the selected item, or the first one if none is selected yet. Enter is always a new line. With no menu open, Tab is Tab. Ctrl+Y still works.

## Why
It is how the previous setup (blink.cmp's "super-tab" preset) and most IDEs behave, and Ctrl+Y is not a key anyone guesses.

## Where
`config/nvim/lua/keymaps.lua`
