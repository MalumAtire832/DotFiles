-- The IDE layout: the tree full height on the left, editor splits, and the
-- console panel under them.
--
-- It is set up only when nvim starts on a folder or on nothing (`nvim`,
-- `nvim .`, `ide`). `nvim <file>` is mostly another program using nvim as
-- $EDITOR (`git commit`, `kubectl edit`), and gets a plain editor.

local M = {}

function M.setup()
  require("ide.bar").setup()
  require("ide.panel").setup()

  vim.api.nvim_create_autocmd("VimEnter", {
    nested = true,
    callback = function()
      local arg = vim.fn.argv(0)
      if vim.fn.argc() > 1 or (arg ~= "" and vim.fn.isdirectory(arg) == 0) then
        return
      end
      if arg ~= "" then
        -- `nvim <dir>`: work in that folder, with an empty editor instead of
        -- a listing of it.
        vim.cmd.cd(arg)
        local dirbuf = vim.api.nvim_get_current_buf()
        vim.cmd.enew()
        pcall(vim.api.nvim_buf_delete, dirbuf, { force = true })
      end
      local panel = require("ide.panel")
      panel.open_tree()
      panel.open()
    end,
  })
end

return M
