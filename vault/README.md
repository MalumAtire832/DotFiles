# Neovim decisions
Decisions in `config/nvim` that knowingly depart from what Neovim, or Vim before it, does by default. Each was made on purpose: either to keep a habit from a tool already in daily use (sway, zellij, Visual Studio, VS Code, Rider), or because the result makes more sense to the person using it. Before "fixing" one of these back to the Neovim default, read its note.

## Keys
- [Arrow keys instead of h/j/k/l](arrow-keys.md)
- [The Space menu is the command hub](space-menu.md)
- [Splits: h beside, v below](split-keys.md)
- [q closes](q-closes.md)
- [r renames, R refactors](rename-refactor.md)
- [Ctrl+T searches](ctrl-t-search.md)
- [Ctrl+S saves](ctrl-s-save.md)
- [Ctrl+` toggles the panel](ctrl-backtick-panel.md)
- [Tab accepts a completion](tab-completion.md)

## Screen
- [Nothing along the bottom of the screen](no-bottom-bars.md)
- [Each split has its own tabs](per-split-tabs.md)
- [Problem messages only on the cursor's line](problem-messages.md)
- [A bar cursor in normal mode](bar-cursor.md)
