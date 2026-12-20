-- The IDE layout: as it opens, with a file, the Space menu, the Code group,
-- and with the panel hidden. Run on a project folder with "." as the nvim
-- argument, and with FILE set to a file in it:
--
--   FILE=src/main.rs tools/screenshot.sh tools/scenarios/ide.lua ~/some/project .
pause(2500)
shot("01-start")

local file = vim.env.FILE
if file and file ~= "" then
  vim.cmd.edit(file)
  pause(4000) -- the language server
  shot("02-file")
end

press(" ")
pause(800)
shot("03-space-menu")
press("c")
pause(800)
shot("04-code-group")
press("<Esc>")
pause(300)

require("ide.panel").toggle()
pause(800)
shot("05-panel-hidden")
