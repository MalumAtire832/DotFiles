# Ctrl+T searches
Decided 2026-12-20.

## Neovim's way
Ctrl+T goes back up the tag stack, after jumping to a definition with Ctrl+]. Neovim has no single search popup.

## Ours
Ctrl+T opens one search popup with three tabs: Files (names matched against the whole path), Text (the contents of every file) and Symbols (types and methods, from the language server). Tab and Shift+Tab switch tabs and keep what was typed. Space s opens the same popup from the menu.

## Why
It copies Visual Studio's Ctrl+T (Go To All, now Code Search), which works the same way, and IntelliJ's Search Everywhere. The tag stack is covered by Ctrl+O, which goes back after any jump.

Telescope draws it. It has no tabs inside one popup, so each tab is its own picker, handing the typed text to the next.

## Where
`config/nvim/lua/ide/search.lua`, and the key in `config/nvim/lua/keymaps.lua`
