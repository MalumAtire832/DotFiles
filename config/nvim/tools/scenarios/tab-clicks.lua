-- Mouse clicks on the tabs: three files in one split, a click on the first
-- tab's name to switch to it, then on the second tab's × to close it (not
-- the tab shown). Run on a folder with a.txt, b.txt and c.txt:
--
--   tools/screenshot.sh tools/scenarios/tab-clicks.lua ~/some/folder .
pause(2500)
vim.cmd.edit("a.txt")
vim.cmd.edit("b.txt")
vim.cmd.edit("c.txt")
pause(800)
shot("1-three-tabs")

-- Click, as the mouse would, on the n-th occurrence of `text` in the bar.
local function click(text, nth)
  local win = vim.api.nvim_get_current_win()
  vim.g.statusline_winid = win
  local drawn = vim.api.nvim_eval_statusline(require("ide.bar").render(), { winid = win, use_winbar = true }).str
  local at = 0
  for _ = 1, nth do
    at = drawn:find(text, at + 1, true)
  end
  local pos = vim.api.nvim_win_get_position(win)
  local col = pos[2] + vim.fn.strdisplaywidth(drawn:sub(1, at - 1))
  vim.api.nvim_input_mouse("left", "press", "", 0, pos[1], col)
  vim.api.nvim_input_mouse("left", "release", "", 0, pos[1], col)
end

click("a.txt", 1)
pause(800)
shot("2-switched-to-a")

click("×", 2)
pause(800)
shot("3-closed-b")
