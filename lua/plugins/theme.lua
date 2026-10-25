return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  config = function()
    require("catppuccin").setup({
      -- Pin the dark flavour so the system appearance never picks "latte"
      flavour = "mocha",
    })

    -- Always use dark mode, regardless of the system appearance
    vim.o.background = "dark"
    vim.cmd("colorscheme catppuccin-mocha")

    -- Re-apply the dark colorscheme if anything flips 'background'
    vim.api.nvim_create_autocmd("OptionSet", {
      pattern = "background",
      callback = function()
        if vim.o.background ~= "dark" then
          vim.o.background = "dark"
        end
        vim.cmd("colorscheme catppuccin-mocha")
      end,
    })
  end,
}
