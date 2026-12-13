-- Kubernetes schema for yaml-language-server.
--
-- The lang.yaml extra (imported in config/lazy.lua) feeds yamlls the
-- SchemaStore catalogue, which matches schemas by *filename*: a GitHub
-- workflow or a docker-compose.yaml is recognised, a Kubernetes manifest is
-- not, because nothing in `radarr.yml` says what it is. Without this file
-- yamlls attaches to a manifest and reports nothing at all.
--
-- The schema is scoped to files under a KubernetesProjects directory rather
-- than to every *.yaml: applied everywhere, it would also validate
-- docker-compose and CI files against the Kubernetes schema and flag every
-- one of their fields. A manifest kept anywhere else can opt in with a
-- modeline on its first line:
--   # yaml-language-server: $schema=kubernetes
--
-- The extra merges SchemaStore's entries into this table rather than
-- replacing it, so both apply.

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        yamlls = {
          settings = {
            yaml = {
              schemas = {
                kubernetes = {
                  "**/KubernetesProjects/**/*.yaml",
                  "**/KubernetesProjects/**/*.yml",
                },
              },
            },
          },
        },
      },
    },
  },
}
