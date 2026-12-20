-- The bar at the top of every editor split, in place of a status line along
-- the bottom of the screen:
--
--   NORMAL  main.rs ×  config.rs ● ×                  E1 W2  rust  14:9
--   └ mode  └ this split's own tabs                   └ this split's status
--
-- The mode box only appears in the focused split and is a fixed 10 columns,
-- so the tabs never shift when the mode changes. Splits that are not focused
-- are drawn dimmer.
--
-- Tabs belong to a split, as editor groups do in VS Code: a file opened in a
-- split joins that split's tabs, and Shift+Left/Right cycle through them.
-- Neovim itself only keeps one global list of open files, so the per-split
-- lists are kept here, in the window variable `ide_tabs`.

local M = {}

local MODES = {
  n = { "NORMAL", "IdeModeNormal" },
  i = { "INSERT", "IdeModeInsert" },
  v = { "VISUAL", "IdeModeVisual" },
  V = { "V-LINE", "IdeModeVisual" },
  ["\22"] = { "V-BLOCK", "IdeModeVisual" },
  s = { "SELECT", "IdeModeVisual" },
  S = { "S-LINE", "IdeModeVisual" },
  ["\19"] = { "S-BLOCK", "IdeModeVisual" },
  R = { "REPLACE", "IdeModeReplace" },
  c = { "COMMAND", "IdeModeCommand" },
  t = { "TERMINAL", "IdeModeTerminal" },
}
local MODE_WIDTH = 10
local BAR = "%!v:lua.require'ide.bar'.render()"

-- The colours of the groups used here (IdeMode*, IdeTab*, WinBar, …) are in
-- colors/killlakill.lua, with every other colour.

--- An editor split: a normal window showing a file, not the tree, the panel
--- or a popup.
function M.is_editor(win)
  if vim.api.nvim_win_get_config(win).relative ~= "" then
    return false
  end
  local buf = vim.api.nvim_win_get_buf(win)
  -- The tree is checked by name too: when its window first shows, its
  -- filetype is not set yet.
  return vim.bo[buf].buftype == ""
    and vim.bo[buf].filetype ~= "NvimTree"
    and not vim.api.nvim_buf_get_name(buf):find("NvimTree_")
end

-- A file worth a tab. The empty, nameless buffer an editor starts with is
-- not, until something is typed into it.
local function tabbable(buf)
  if not (vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "" and vim.bo[buf].buflisted) then
    return false
  end
  return vim.api.nvim_buf_get_name(buf) ~= "" or vim.bo[buf].modified
end

--- This split's tabs, oldest first. A split that has none yet starts with the
--- file it shows.
function M.tabs(win)
  local tabs = vim.tbl_filter(tabbable, vim.w[win].ide_tabs or {})
  local current = vim.api.nvim_win_get_buf(win)
  if tabbable(current) and not vim.tbl_contains(tabs, current) then
    table.insert(tabs, current)
  end
  vim.w[win].ide_tabs = tabs
  return tabs
end

--- Shift+Left/Right: the previous or next tab of the current split.
function M.cycle(step)
  local win = vim.api.nvim_get_current_win()
  local tabs = M.tabs(win)
  if #tabs < 2 then
    return
  end
  local i = vim.fn.index(tabs, vim.api.nvim_win_get_buf(win)) + 1
  vim.api.nvim_win_set_buf(win, tabs[(i - 1 + step) % #tabs + 1])
end

--- Close a tab: by default the current split's current one, or `buf` in the
--- split `win` (the × on a tab, which may be in any split and need not be
--- the tab shown). The file itself is closed too once no split has a tab for
--- it; a file with unsaved changes is kept open.
function M.close(win, buf)
  win = win or vim.api.nvim_get_current_win()
  buf = buf or vim.api.nvim_win_get_buf(win)
  if vim.bo[buf].modified then
    vim.notify("Unsaved changes: save first (Ctrl+S), or discard them (:e!)", vim.log.levels.WARN)
    return
  end
  local tabs = vim.tbl_filter(function(b) return b ~= buf end, M.tabs(win))
  vim.w[win].ide_tabs = tabs
  if vim.api.nvim_win_get_buf(win) == buf then
    if #tabs > 0 then
      vim.api.nvim_win_set_buf(win, tabs[#tabs])
    else
      local editors = vim.tbl_filter(M.is_editor, vim.api.nvim_tabpage_list_wins(0))
      if #editors > 1 then
        vim.api.nvim_win_close(win, false)
      else
        vim.api.nvim_win_set_buf(win, vim.api.nvim_create_buf(true, false))
      end
    end
  end
  for _, other in ipairs(vim.api.nvim_list_wins()) do
    if vim.tbl_contains(vim.w[other].ide_tabs or {}, buf) or vim.api.nvim_win_get_buf(other) == buf then
      return
    end
  end
  vim.api.nvim_buf_delete(buf, {})
end

-- Clicking a tab. Neovim calls a bar's click function by a global name, with
-- the number given in the bar item (here the file's buffer) and the mouse
-- button; the split clicked is where the mouse is. Only the left button acts.
local function clicked(buf, button)
  local win = vim.fn.getmousepos().winid
  if button == "l" and vim.api.nvim_win_is_valid(win) and vim.api.nvim_buf_is_valid(buf) then
    return win
  end
end

-- The tab's name: show that file in its split, and move into the split.
function _G.IdeBarSelectTab(buf, _, button)
  local win = clicked(buf, button)
  if win then
    vim.api.nvim_set_current_win(win)
    vim.api.nvim_win_set_buf(win, buf)
  end
end

-- The × at the tab's right edge: close it.
function _G.IdeBarCloseTab(buf, _, button)
  local win = clicked(buf, button)
  if win then
    M.close(win, buf)
  end
end

local function centred(text)
  local left = math.floor((MODE_WIDTH - #text) / 2)
  return string.rep(" ", left) .. text .. string.rep(" ", MODE_WIDTH - #text - left)
end

-- Text going into the bar is read as a statusline expression, where % starts
-- an item: `%{...}` in a file name would run as code. Doubling every % makes
-- it plain text.
local function escape(text)
  return (text:gsub("%%", "%%%%"))
end

local function name(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  return escape(path == "" and "[new]" or vim.fn.fnamemodify(path, ":t"))
end

--- The bar's contents for the window being drawn.
function M.render()
  local win = vim.g.statusline_winid
  local focused = win == vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local parts = {}

  if focused then
    local mode = MODES[vim.api.nvim_get_mode().mode:sub(1, 1)] or MODES.n
    table.insert(parts, "%#" .. mode[2] .. "#" .. centred(mode[1]))
  end

  -- %< truncates the tabs from the left when they do not fit, so the status
  -- on the right is never pushed off.
  table.insert(parts, "%<")
  for _, tab in ipairs(M.tabs(win)) do
    local group = (tab == buf) and "IdeTabActive" or "IdeTab"
    if not focused then
      group = group .. "NC"
    end
    local mark = vim.bo[tab].modified and " ●" or ""
    -- %<n>@<function>@ … %X makes what is between a clickable area, which
    -- calls the function with n, the file's buffer number: the name switches
    -- to the tab, the × closes it.
    local select = "%" .. tab .. "@v:lua.IdeBarSelectTab@  " .. name(tab) .. mark .. "  %X"
    local close = "%" .. tab .. "@v:lua.IdeBarCloseTab@×%X"
    table.insert(parts, "%#" .. group .. "#" .. select .. close .. " ")
  end

  table.insert(parts, (focused and "%#WinBar#" or "%#WinBarNC#") .. "%=")
  local count = vim.diagnostic.count(buf)
  local errors = count[vim.diagnostic.severity.ERROR] or 0
  local warnings = count[vim.diagnostic.severity.WARN] or 0
  if errors > 0 then
    table.insert(parts, (focused and "%#IdeError#" or "") .. "E" .. errors .. " ")
  end
  if warnings > 0 then
    table.insert(parts, (focused and "%#IdeWarn#" or "") .. "W" .. warnings .. " ")
  end
  local pos = vim.api.nvim_win_get_cursor(win)
  table.insert(parts, (focused and "%#WinBar#" or "%#WinBarNC#") .. " " .. escape(vim.bo[buf].filetype) .. "  " .. pos[1] .. ":" .. (pos[2] + 1) .. "  ")
  return table.concat(parts)
end

function M.setup()
  local group = vim.api.nvim_create_augroup("IdeBar", {})

  -- Only editor splits get the bar; the tree and the panel set their own.
  vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType" }, {
    group = group,
    callback = function()
      local win = vim.api.nvim_get_current_win()
      if M.is_editor(win) then
        vim.wo[win].winbar = BAR
        M.tabs(win)
      elseif vim.wo[win].winbar == BAR then
        -- A window that turned into something else (the tree) drops the bar.
        vim.wo[win].winbar = ""
      end
    end,
  })
  -- A new split starts with no tabs. Its winbar is copied from the window it
  -- was split from, but its tabs are not recorded yet: the split keys open an
  -- empty editor (:vnew, :new), and for a moment while doing so the new
  -- window shows the old file, which must not become one of its tabs.
  vim.api.nvim_create_autocmd("WinNew", {
    group = group,
    callback = function()
      vim.w.ide_tabs = {}
    end,
  })
  vim.api.nvim_create_autocmd({ "ModeChanged", "DiagnosticChanged" }, {
    group = group,
    callback = function()
      vim.cmd.redrawstatus({ bang = true })
    end,
  })
end

return M
