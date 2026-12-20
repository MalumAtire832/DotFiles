# A bar cursor in normal mode
Carried over from the previous setup.

## Neovim's way
A block cursor in normal mode, a thin bar in insert mode.

## Ours
A thin bar in both, matching kitty's beam cursor. Visual mode keeps its block.

## Why
To match kitty's beam cursor, so the cursor looks the same in and out of nvim. The previous setup made this choice without recording more reason than that. One consequence: the bar is drawn at the left edge of the character under the cursor, so `x` deletes the character to its right.

## Where
`guicursor` in `config/nvim/init.lua`
