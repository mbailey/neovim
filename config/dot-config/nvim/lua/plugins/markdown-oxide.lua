-- markdown-oxide: Obsidian-compatible LSP for global-by-name [[wikilink]] resolution.
--
-- Why: the slipbox resolves [[name]] links globally by filename stem, the way
-- Obsidian does — the folder a note lives in does not affect resolution.
-- mkdnflow resolves by path, so bare [[name]] links to notes in other folders
-- don't follow. markdown-oxide implements the Obsidian vault convention in the
-- LSP server, so `gd` (go-to-definition) jumps to the right file regardless of
-- folder depth. It detects the vault root via `.obsidian/` (already present at
-- ~/.slipbox/), so no extra config is needed.
--
-- Coexists with mkdnflow: different keys, no conflict.
--   gd        → markdown-oxide: global-by-name wikilink jump
--   gf / <CR> → mkdnflow: existing link following (markdown links, anchors)
--
-- Lighter than marksman (disabled in markdown.lua for RAM): markdown-oxide
-- scopes to the vault root marker rather than indexing the whole markdown tree.
--
-- Research + provenance: SKB-488.
return {
  -- Install the binary via Mason.
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "markdown-oxide" })
    end,
  },

  -- Enable the LSP via lspconfig's servers table.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        markdown_oxide = {
          capabilities = {
            workspace = {
              didChangeWatchedFiles = {
                -- Required for code actions (create unresolved file) and
                -- block completions. Harmless if unused.
                dynamicRegistration = true,
              },
            },
          },
        },
      },
    },
  },
}
