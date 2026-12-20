-- Loaded into nvim by screenshot.sh. Gives the scenario three helpers, then
-- runs it in a coroutine, so it can wait without stopping nvim from drawing.
--
--   pause(ms)     wait, while nvim keeps running and redrawing
--   press(keys)   type keys as if pressed, mappings included ("<C-t>", " wh")
--   shot(name)    take a screenshot, saved as <name>.png
local dir = vim.env.SHOT_DIR

function _G.pause(ms)
  local co = coroutine.running()
  vim.defer_fn(function()
    coroutine.resume(co)
  end, ms)
  coroutine.yield()
end

function _G.press(keys)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "m", false)
end

function _G.shot(name)
  vim.cmd.redraw()
  vim.fn.writefile({}, dir .. "/" .. name .. ".request")
  while vim.fn.filereadable(dir .. "/" .. name .. ".png") == 0 do
    pause(100)
  end
end

local co = coroutine.create(function()
  -- loadfile rather than dofile: dofile is a C function, and a scenario
  -- that pauses (yields) from inside one fails.
  local chunk, err = loadfile(vim.env.SHOT_SCENARIO)
  local ok = false
  if chunk then
    ok, err = pcall(chunk)
  end
  if not ok then
    vim.fn.writefile({ tostring(err) }, dir .. "/error.txt")
  end
  vim.fn.writefile({}, dir .. "/done")
  vim.cmd("qa!")
end)
vim.defer_fn(function()
  coroutine.resume(co)
end, 100)
