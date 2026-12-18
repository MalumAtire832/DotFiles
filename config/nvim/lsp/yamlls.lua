-- yaml-language-server. Which files get the Kubernetes schema is decided by
-- their content, in lua/lsp.lua, not here: a manifest's name or folder says
-- nothing about what it is.
return {
  settings = {
    yaml = {
      format = { enable = true },
    },
  },
}
