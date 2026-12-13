-- The file tree (LazyVim's Snacks explorer) on arrow keys: Right opens a
-- file or expands a folder, Left collapses it, as l and h do by default.
-- Up and Down already move through the list. See config/keymaps.lua for why
-- arrows rather than h/j/k/l.

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            win = {
              list = {
                keys = {
                  ["<Right>"] = "confirm",
                  ["<Left>"] = "explorer_close",
                },
              },
            },
          },
        },
      },
    },
  },
}
