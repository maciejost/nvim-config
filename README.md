# nvim-config

My [LazyVim](https://lazyvim.github.io) setup. Neovim is mainly for reading,
reviewing and small edits, so the config is kept small.

## Extras

See `lazyvim.json`: fzf picker, outline, treesitter-context, octo, prettier,
eslint (format on save), oxc, and the docker, json, markdown, tailwind and
typescript language extras.

## Reviewing changes

| Key | Action |
| --- | --- |
| `<leader>gv` | Diffview of uncommitted changes (toggle) |
| `<leader>gV` | Diffview history of the current file |
| `<leader>gm` | Diffview of the branch against its base (`origin/HEAD`, else main/master) |
| `<leader>ghb` / `<leader>ghB` | Blame line / buffer |
| `<leader>gp` / `<leader>gi` | Octo: list PRs / issues (`:Octo pr checkout`, `:Octo review start`) |
| `<leader>cs` | Symbol outline |

Inline blame for the current line is on; toggle it with
`:Gitsigns toggle_current_line_blame`. Files changed on disk are reloaded
automatically.

## Opening files from other panes

Neovim listens on a socket per herdr workspace (`lua/config/remote.lua`).
From another pane in the same workspace:

```sh
~/.config/nvim/bin/nvim-open src/app.ts:42      # or: nvim-open <file> [line [col]]
~/.config/nvim/bin/nvim-open --socket           # print the socket path
```

The file opens in an editor window and the Neovim pane gets focus. Lazygit's
edit command (`e`) uses the same window logic via `bin/lazygit-edit`.

## Theme

Catppuccin Mocha with a transparent background, matching herdr's default theme
and Ghostty's `Catppuccin Mocha` theme.
