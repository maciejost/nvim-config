-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

-- Open a new line below/above without entering insert mode
vim.keymap.set("n", "o", "o<Esc>")
vim.keymap.set("n", "<S-o>", "O<Esc>")
