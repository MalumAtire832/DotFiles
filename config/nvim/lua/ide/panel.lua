-- The console panel under the editor splits, a fifth of the screen's height
-- (HEIGHT below; 15% at first, which proved too small). For now it holds one
-- tab, a terminal; Output, Tests and Debug join it when those are set up.
-- Ctrl+` hides and shows it; showing it again restores that height even if
-- it was dragged bigger.
--
-- It sits under the editors only, not under the tree, so that the tree runs
-- the full height on the left. Neovim can only put a window along the whole
-- bottom of the screen, so the tree is closed while the panel is placed and
-- opened again after, which puts it back at full height.

local M = {}

local state = { buf = nil, win = nil, placing = false }

--- Open the tree without moving into it: nvim-tree's open always focuses it.
function M.open_tree()
  local win = vim.api.nvim_get_current_win()
  require("nvim-tree.api").tree.open()
  if vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_set_current_win(win)
  end
end

-- The panel's share of the screen's height.
local HEIGHT = 0.20

local function height()
  return math.max(5, math.floor(vim.o.lines * HEIGHT))
end

local function valid_win()
  return state.win and vim.api.nvim_win_is_valid(state.win)
end

local function new_terminal()
  vim.cmd.terminal()
  state.buf = vim.api.nvim_get_current_buf()
  vim.bo[state.buf].buflisted = false
  vim.api.nvim_create_autocmd("TermClose", {
    buffer = state.buf,
    once = true,
    callback = function()
      -- `exit` in the shell: forget it, the next show starts a fresh one.
      vim.schedule(function()
        if valid_win() then
          vim.api.nvim_win_close(state.win, true)
        end
        if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
          vim.api.nvim_buf_delete(state.buf, { force = true })
        end
        state.buf, state.win = nil, nil
      end)
    end,
  })
end

function M.open(opts)
  opts = opts or {}
  if valid_win() then
    return
  end
  local from = vim.api.nvim_get_current_win()
  local tree = require("nvim-tree.api").tree
  local tree_open = tree.is_visible()
  if tree_open then
    tree.close()
  end

  state.placing = true
  vim.cmd("botright " .. height() .. "split")
  state.win = vim.api.nvim_get_current_win()
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    vim.api.nvim_win_set_buf(state.win, state.buf)
  else
    new_terminal()
  end
  local wo = vim.wo[state.win]
  wo.winfixheight = true
  wo.number = false
  wo.signcolumn = "no"
  wo.winbar = "%#IdeTabActive#  Terminal  %#WinBarNC#"

  if tree_open then
    M.open_tree()
  end
  state.placing = false
  if opts.focus then
    vim.api.nvim_set_current_win(state.win)
    vim.cmd.startinsert()
  elseif vim.api.nvim_win_is_valid(from) then
    vim.api.nvim_set_current_win(from)
  end
end

function M.close()
  if valid_win() then
    vim.api.nvim_win_hide(state.win)
  end
  state.win = nil
end

--- Ctrl+`: hide the panel, or show it and move into the terminal.
function M.toggle()
  if valid_win() then
    local inside = vim.api.nvim_get_current_win() == state.win
    M.close()
    if inside then
      vim.cmd.stopinsert()
    end
  else
    M.open({ focus = true })
  end
end

function M.setup()
  -- Typing goes straight to the shell whenever the panel is entered.
  vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, {
    callback = function()
      if not state.placing and state.win and vim.api.nvim_get_current_win() == state.win then
        vim.cmd.startinsert()
      end
    end,
  })
end

return M
