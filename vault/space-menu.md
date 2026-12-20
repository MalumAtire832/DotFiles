# The Space menu is the command hub
Decided 2026-12-20.

## Neovim's way
Commands live on short letter keys to be memorised: `gd` to go to a definition, `grn` to rename, `gra` for fixes, `gg` to the top of the file. Nothing lists them.

## Ours
Space opens a menu, immediately, listing every key that can follow with a name, drawn by which-key.nvim. Related commands are grouped one level deeper (Window, Code, Debug, Test), so the menu stays short enough to read.

```
Space
 ├ s  Search…
 ├ e  Tree
 ├ p  Panel
 ├ g  Git (lazygit)
 ├ q  Close tab
 ├ w  Window ▸  h Split horizontal · v Split vertical · q Close split · = Equal sizes
 ├ c  Code ▸    d Definition · i Implementation · u Usages · r Rename ·
 │              R Refactor / fix… · k Documentation · s Signature help ·
 │              f Format · h Inlay hints
 ├ d  Debug ▸
 └ t  Test ▸
```

Neovim's own keys keep working underneath; they are simply not needed.

The menu is a bordered box in the middle of the screen, one column of keys and names, not which-key's default strip along the bottom of the screen. Compared on the design canvas against the bottom-right corner and next to the cursor, the middle read best (2026-12-20). It centres on the whole screen, not exactly on the editor area, so with the tree open it sits slightly left of the editor's own middle.

## Why
The person using this does not know Vim's letter keys and does not intend to learn them. A menu that shows what can be done, like an IDE's menus and command palette, replaces memorising. It appears immediately because it is used as a menu, not as a reminder.

## Where
`config/nvim/lua/keymaps.lua`, and which-key in `config/nvim/lua/plugins.lua`
