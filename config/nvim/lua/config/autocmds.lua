-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Open the file tree at start when nvim is started on a directory or on
-- nothing (`nvim`, `nvim .`): that is starting work on a project. Not when
-- it is started on a file, because that is mostly another program using
-- nvim as $EDITOR -- `kubectl edit` on a temp file in /tmp, `git commit` on
-- a message file -- where a tree of the file's directory is only noise.
-- Not headless either, where there is no screen to draw it on.
--
-- This file runs on VeryLazy, after startup has finished, so the tree is
-- opened directly rather than from a VimEnter autocmd, which has already
-- fired by now.
--
-- `nvim .` already gets a tree from Snacks itself, which replaces netrw for
-- directory buffers. Snacks.explorer() *toggles*, so calling it there too
-- closes that tree again; hence the check for one already open.
local function started_on_project()
  if #vim.api.nvim_list_uis() == 0 then
    return false
  end
  local argc = vim.fn.argc()
  if argc == 0 then
    return true
  end
  return argc == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1
end

if started_on_project() then
  vim.schedule(function()
    if #Snacks.picker.get({ source = "explorer" }) == 0 then
      Snacks.explorer()
    end
  end)
end
