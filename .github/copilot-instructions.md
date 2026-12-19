# Copilot instructions

Personal [LazyVim](https://lazyvim.github.io) config. Neovim here is mainly for reading, reviewing and small edits, so the config is deliberately small. Add plugins only when they serve reading/reviewing.

## Validation

There is no test suite. Validate changes with:

```sh
# Formatting (stylua.toml: 2 spaces, 120 columns)
~/.local/share/nvim/mason/bin/stylua --check .

# Config loads without errors
nvim --headless "+Lazy! load all" +qa

# Load a single module
nvim --headless "+lua print(pcall(require, 'fzf-lua'))" +qa

# Update one plugin (rewrites lazy-lock.json)
nvim --headless "+Lazy! update <plugin>" +qa
```

## Architecture

- `init.lua` → `lua/config/lazy.lua` bootstraps lazy.nvim, imports `lazyvim.plugins`, then everything in `lua/plugins/`.
- `lazyvim.json` decides which LazyVim extras are on (fzf picker, outline, treesitter-context, octo, prettier, eslint, oxc, and the language extras). Enable or disable extras there, not by adding the extra's plugins by hand.
- `lua/config/{options,keymaps,autocmds}.lua` extend LazyVim's defaults. Options load before lazy.nvim. Keymaps and autocmds load on `VeryLazy`.
- `lazy-lock.json` pins every plugin commit. `defaults.version = false` follows the latest commits. When a plugin breaks after a Neovim upgrade, the cause is usually an outdated lock entry, and the fix is updating that plugin.
- Lazygit edit flow: snacks' lazygit `os.edit` calls `bin/lazygit-edit`. The script runs `nvim --server $NVIM --remote-expr` and calls the global `_G.LazygitEdit` defined in `lua/plugins/lazygit.lua`, which opens the file in a real editor window instead of a sidebar. Keep the script and the Lua function's signature in sync.

## Conventions

- Each file in `lua/plugins/` returns a lazy.nvim spec (or a list of specs) that **overrides LazyVim defaults** through `opts`. When you extend lists or tables that come from LazyVim or an extra, use the `opts = function(_, opts) ... end` form and mutate `opts`. Don't replace them with a plain table.
- Mark specs that patch a plugin from an extra as `optional = true` (see `markdown.lua`, `oxc.lua`), so they're no-ops if that extra is turned off.
- Project-dependent tooling is gated on config files found with `vim.fs.find(..., { upward = true })`:
  - ESLint LSP is rooted at the nearest `eslint.config.*`/`.eslintrc*` rather than the monorepo root (one server per package avoids typescript-eslint's "multiple candidate TSConfigRootDirs" error), and doesn't attach in Deno projects or when no config exists.
  - oxfmt runs only when an oxfmt config exists, and then prettier is turned off for that file. Otherwise prettier behaves as normal. ESLint formats on save (`vim.g.lazyvim_eslint_auto_format`).
  - markdownlint is removed from both nvim-lint and conform.
- Theme: Catppuccin Mocha with a transparent background (it matches herdr and Ghostty). Apply it via LazyVim's `opts.colorscheme`, because catppuccin's own config doesn't otherwise run. tokyonight is disabled.
- Comments explain *why* a non-obvious override exists (the upstream behavior it works around). Follow that style.
- Always use Conventional Commits, with a scope where it helps: `fix(diffview): ...`, `feat(git): ...`, `chore: ...`.
- Commit often, in small focused chunks: one logical change per commit, not one big commit at the end.
- Keep the README's key table in sync when adding or changing user-facing keymaps.
