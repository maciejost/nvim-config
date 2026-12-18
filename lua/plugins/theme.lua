return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      -- herdr's default theme is catppuccin mocha.
      flavour = "mocha",
      -- herdr's sidebar and other panes use the terminal's own background, so
      -- leave it unpainted here too and the editor blends in with them.
      transparent_background = true,
      float = { transparent = true },
      -- The default added/removed tints are so faint they read as grey.
      custom_highlights = function(C)
        local U = require("catppuccin.utils.colors")
        return {
          DiffAdd = { bg = U.darken(C.green, 0.25, C.base) },
          DiffDelete = { bg = U.darken(C.red, 0.25, C.base) },
        }
      end,
    },
    init = function()
      -- A light terminal or system appearance flips 'background', and Neovim's
      -- own colorscheme reload then leaves the default light theme behind.
      -- Reapplying mocha also sets 'background' back to dark.
      vim.api.nvim_create_autocmd("OptionSet", {
        group = vim.api.nvim_create_augroup("force_dark_theme", { clear = true }),
        pattern = "background",
        callback = function()
          if vim.o.background ~= "dark" then
            vim.schedule(function()
              vim.cmd.colorscheme("catppuccin-mocha")
            end)
          end
        end,
      })
    end,
  },

  -- LazyVim loads this colorscheme on startup. Setting it here is what actually
  -- applies catppuccin; LazyVim marks the plugin lazy, so its own config never
  -- runs otherwise and tokyonight stays active.
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "catppuccin-mocha" },
  },

  { "folke/tokyonight.nvim", enabled = false },
}
