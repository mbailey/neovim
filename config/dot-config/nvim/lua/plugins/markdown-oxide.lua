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
    -- init runs early and does NOT override LazyVim's lspconfig `config`.
    -- Register markdown-oxide's daily-note commands when it attaches.
    -- Daily notes are configured in ~/.slipbox/.moxide.toml
    -- (daily_notes_folder = "daily-notes", dailynote = "%Y-%m-%d").
    init = function()
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("markdown_oxide_daily", { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if not client or client.name ~= "markdown_oxide" then
            return
          end
          -- :Daily <natural language|relative> — e.g. :Daily today,
          -- :Daily next monday, :Daily +7, :Daily two days ago, :Daily prev.
          vim.api.nvim_create_user_command("Daily", function(args)
            vim.lsp.buf.execute_command({ command = "jump", arguments = { args.args } })
          end, { desc = "Open daily note (markdown-oxide)", nargs = "*" })

          -- Convenience wrappers.
          vim.api.nvim_create_user_command("Today", function()
            vim.lsp.buf.execute_command({ command = "jump", arguments = { "today" } })
          end, { desc = "Open today's daily note" })
          vim.api.nvim_create_user_command("Tomorrow", function()
            vim.lsp.buf.execute_command({ command = "jump", arguments = { "tomorrow" } })
          end, { desc = "Open tomorrow's daily note" })
          vim.api.nvim_create_user_command("Yesterday", function()
            vim.lsp.buf.execute_command({ command = "jump", arguments = { "yesterday" } })
          end, { desc = "Open yesterday's daily note" })
        end,
      })
    end,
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
