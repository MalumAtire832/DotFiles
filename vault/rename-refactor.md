# r renames, R refactors
Decided 2026-12-20.

## Neovim's way
`grn` renames and `gra` opens the list of code actions (fixes and refactorings). Both are Neovim's defaults since 0.11.

## Ours
Space c r renames, Space c R opens the list of refactorings and fixes.

Rename changes the name everywhere it is used, in every file of the project: renaming a C# class also changes every `new`, every implementer and every reference. Tested with csharp-ls on 2026-12-20. It does not rename the file named after the class, as Rider does; that is in the README's TODO.

## Why
Rename and refactor are related, so they share a letter, and the capital marks the bigger, list-shaped one. To the language server they are two different requests: rename is its own operation, every other refactoring (extract method, implement interface, add a missing using) comes as a list of what is possible at the cursor.

## Where
`config/nvim/lua/keymaps.lua`
