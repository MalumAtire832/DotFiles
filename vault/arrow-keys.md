# Arrow keys instead of h/j/k/l
Decided 2026-12-18.

## Neovim's way
Movement is built on h, j, k and l, which sit in a row under the right hand on QWERTY. Moving between windows is Ctrl+W followed by one of them.

## Ours
The arrow keys, with the modifier naming the layer being moved in, the same ladder as the rest of the desktop:

| Keys | Moves between |
|---|---|
| Super+arrows | sway windows |
| Ctrl+arrows | the IDE's tiles: tree, editor splits, panel |
| Shift+←/→ | the current split's tabs |
| Ctrl+Shift+arrows | kitty's own tabs, never reaching nvim |

Ctrl+arrows also work from inside the panel's terminal, where every key would otherwise go to the shell.

## Why
The keyboard is Dvorak: h, j, k and l are scattered across it, so a scheme built on them is a set of letters to memorise, not a shape under the fingers. The arrows are the same shape on every layout, and the modifier ladder was already in use in sway and zellij.

Shift+←/→ replace Vim's word-by-word motions in normal mode; b and w still do that.

## Where
`config/nvim/lua/keymaps.lua`
