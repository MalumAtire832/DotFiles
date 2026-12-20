# Nothing along the bottom of the screen
Decided 2026-12-18.

## Neovim's way
A status line along the bottom (mode, file, position) and below it the command line, where `:` and `/` are typed and messages appear.

## Ours
Neither. The mode and status sit in a bar at the top of each editor split. The command line opens as a box in the middle of the screen and messages appear briefly in a corner, through noice.nvim. A tab line across the top of the screen is also avoided.

## Why
The main monitor is a 43" TV. The bottom-left corner of it is about as far from where the eye rests as any text can be, and the first draft of this setup showed `NORMAL src/config.rs` sitting exactly there. Everything is kept inside the editing area instead.

Neovim 0.12's own `ui2` aims to move the command line and messages into windows; once it is no longer experimental, noice can go.

## Where
`laststatus` and `cmdheight` in `config/nvim/init.lua`, `config/nvim/lua/ide/bar.lua`, noice in `config/nvim/lua/plugins.lua`
