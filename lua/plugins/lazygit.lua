-- Snacks runs lazygit with the "nvim-remote" edit preset, which quits lazygit
-- and then calls `nvim --remote <file>`. That opens the file in whichever window
-- has focus once the float is gone - often the explorer or a terminal - so
-- the file replaces the sidebar. Routing `e` through LazygitEdit() instead opens
-- it in a real editor window and leaves the sidebars alone.
local script = vim.fn.stdpath("config") .. "/bin/lazygit-edit"
local edit_cmd = "sh " .. vim.fn.shellescape(script)

function _G.LazygitEdit(file, line)
  local lazygit_win = vim.api.nvim_get_current_win()
  local lazygit_buf = vim.api.nvim_win_get_buf(lazygit_win)

  vim.schedule(function()
    require("config.remote").open(file, { line = line, skip = lazygit_win })

    -- Quit lazygit as the preset does, but only after the file is open and
    -- focus has left the float, so closing it cannot move the cursor.
    if vim.api.nvim_buf_is_valid(lazygit_buf) and vim.bo[lazygit_buf].buftype == "terminal" then
      pcall(vim.api.nvim_chan_send, vim.bo[lazygit_buf].channel, "q")
    end
  end)

  return ""
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      lazygit = {
        config = {
          os = {
            edit = edit_cmd .. " {{filename}}",
            editAtLine = edit_cmd .. " {{filename}} {{line}}",
          },
        },
      },
    },
  },
}
