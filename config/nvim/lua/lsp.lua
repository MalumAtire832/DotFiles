-- Language support. Neovim starts each server itself when a file of its type
-- opens; the settings for each come from nvim-lspconfig, with anything in
-- lsp/<name>.lua here merged on top.
--
-- Everything else is built in, and so are its keys (Neovim 0.11+):
--   K       documentation         grn  rename          gra  fix / refactor
--   grr     find usages           gri  implementation  gO   outline
--   ]d [d   next/previous problem
-- (Neovim's insert-mode Ctrl+S, signature help, is moved to Ctrl+K in
-- lua/keymaps.lua, since Ctrl+S saves.)
--   Ctrl+]  go to definition

vim.lsp.enable({
  "yamlls", -- yaml-language-server
  "rust_analyzer",
  "gopls",
  "csharp_ls",
})

-- Problems are wavy underlines in their colour plus a mark in the margin.
-- Only the line the cursor is on shows its message, in a bubble drawn by
-- tiny-inline-diagnostic (lua/plugins.lua); Neovim's own end-of-line text
-- is off so the two do not both appear.
vim.diagnostic.config({
  virtual_text = false,
  underline = true,
  signs = true,
  severity_sort = true,
  float = { border = "rounded", source = true },
})

local function diagnostic_colours()
  local colours = {
    Error = "#ff7066",
    Warn = "#edb944",
    Info = "#a3a3a3",
    Hint = "#a3a3a3",
  }
  for severity, colour in pairs(colours) do
    vim.api.nvim_set_hl(0, "Diagnostic" .. severity, { fg = colour })
    vim.api.nvim_set_hl(0, "DiagnosticUnderline" .. severity, { undercurl = true, sp = colour })
  end
end
diagnostic_colours()
vim.api.nvim_create_autocmd("ColorScheme", { callback = diagnostic_colours })

-- The bubble copies the colours above when it starts, so it is set up only
-- after them; set up earlier, hints came out in Neovim's default blue.
require("tiny-inline-diagnostic").setup({
  preset = "modern",
})

vim.opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }

-- Inlay hints (types and parameter names written into the code in grey) for
-- the languages where types are rarely spelled out. Off for C#. The toggle
-- key in lua/keymaps.lua switches them for any file.
local inlay_hints = { rust_analyzer = true, gopls = true }

-- gopls tidies imports (adds missing ones, drops unused ones) on save, as
-- goimports does. It is a code action, run before the formatter.
local function organize_imports(client, buf)
  local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
  params.context = { only = { "source.organizeImports" }, diagnostics = {} }
  local response = client:request_sync("textDocument/codeAction", params, 2000, buf)
  for _, action in ipairs(response and response.result or {}) do
    if action.edit then
      vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
    end
  end
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    -- Ctrl+] already goes to the definition; gd is the familiar spelling.
    -- Set per buffer so gd keeps Vim's own meaning where no server runs.
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = args.buf, desc = "Go to definition" })

    -- The completion menu opens by itself while typing.
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end

    if inlay_hints[client.name] then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    end

    -- Format on save, by the server: rustfmt, gofmt, the C# and YAML
    -- formatters.
    if client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = args.buf,
        callback = function()
          if client.name == "gopls" then
            organize_imports(client, args.buf)
          end
          vim.lsp.buf.format({ bufnr = args.buf, id = client.id, timeout_ms = 2000 })
        end,
      })
    end
  end,
})

-- Kubernetes manifests, recognised by what is in them.
--
-- yaml-language-server only picks a schema by file name or folder, and a
-- manifest's name says nothing, so without this it checks a manifest against
-- nothing and reports nothing, which reads as "the manifest is fine".
-- Manifests live in whichever project they belong to, so instead every YAML
-- file is read when it opens or is saved: one with an `apiVersion:` and a
-- `kind:` line is added to the files yamlls checks against the Kubernetes
-- schema. docker-compose and CI files have neither and are left alone.
--
-- Helm templates are skipped: they are not valid YAML until Helm fills them
-- in, so checking them would only produce noise.
local manifests = {}

local function is_manifest(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  if path:find("/templates/") and vim.fs.root(path, "Chart.yaml") then
    return false
  end
  local api_version, kind = false, false
  for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, 500, false)) do
    api_version = api_version or line:match("^apiVersion:") ~= nil
    kind = kind or line:match("^kind:") ~= nil
  end
  return api_version and kind
end

local function update_manifests(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  local was = manifests[path] or false
  local now = path ~= "" and is_manifest(buf)
  if was == now then
    return
  end
  manifests[path] = now or nil
  for _, client in ipairs(vim.lsp.get_clients({ name = "yamlls" })) do
    client.settings = vim.tbl_deep_extend("force", client.settings or {}, {
      yaml = { schemas = { kubernetes = vim.tbl_keys(manifests) } },
    })
    client:notify("workspace/didChangeConfiguration", { settings = client.settings })
  end
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
  pattern = { "*.yaml", "*.yml" },
  callback = function(args)
    update_manifests(args.buf)
  end,
})
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "yamlls" then
      -- A server that started after the file was read still gets the list.
      manifests[vim.api.nvim_buf_get_name(args.buf)] = nil
      update_manifests(args.buf)
    end
  end,
})
