-- The Kill la Kill palette's values, the same as kitty's and sway's; the
-- canonical list is in README.md. colors/killlakill.lua paints with these, and
-- the few settings that take a colour directly (the C# icon in
-- lua/plugins.lua) read them from here, so no hex code appears anywhere else.
return {
  base = "#212121", -- kitty's background
  mantle = "#171717", -- popups, a step darker than the code
  surface = "#2b2b2b", -- cursor line, focused bar
  overlay = "#404040", -- selection, dividers
  muted = "#a3a3a3", -- comments, line numbers
  text = "#e6e6e6",
  bright = "#fafafa",
  dim = "#b7b7b7", -- secondary text in bars and titles
  faint = "#8f8f8f", -- text of a split that is not focused
  bar_nc = "#1f1f1f", -- bar of a split that is not focused
  tab_nc = "#262626", -- current tab of a split that is not focused
  blue = "#79baff",
  lightblue = "#b1d9ff",
  cyan = "#60e3df",
  teal = "#40c6bc",
  green = "#9bd978",
  yellow = "#edb944", -- amber: warnings
  gold = "#f6d552", -- numbers, keys in the Space menu
  orange = "#ff9052",
  red = "#ff7066",
  pink = "#ff8bcc",
  purple = "#c09cff",
  none = "NONE",
}
