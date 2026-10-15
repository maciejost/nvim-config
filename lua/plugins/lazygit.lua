-- Snacks runs lazygit with the "nvim-remote" edit preset, which quits lazygit
-- and then calls `nvim --remote <file>`. That opens the file in whichever window
-- has focus once the float is gone - often the explorer or the Claude pane - so
-- the file replaces the sidebar. Routing `e` through LazygitEdit() instead opens
-- it in a real editor window and leaves the sidebars alone.
local script = vim.fn.stdpath("config") .. "/bin/lazygit-edit"
local edit_cmd = "sh " .. vim.fn.shellescape(script)

local function is_float(win)
  return vim.api.nvim_win_get_config(win).relative ~= ""
end

-- A window showing an ordinary file, preferring the one used last.
local function find_editor_window(skip)
  local function usable(win)
    if win == skip or not vim.api.nvim_win_is_valid(win) or is_float(win) then
      return false
    end
    return vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ""
  end

  local wins = vim.api.nvim_tabpage_list_wins(0)
  local previous = vim.fn.win_getid(vim.fn.winnr("#"))
  if usable(previous) then
    return previous
  end
  for _, win in ipairs(wins) do
    if usable(win) then
      return win
    end
  end

  -- Nothing but sidebars (or the dashboard) is open: reuse a non-terminal,
  -- non-picker window such as the dashboard, else split next to a sidebar.
  for _, win in ipairs(wins) do
    if win ~= skip and not is_float(win) then
      local buf = vim.api.nvim_win_get_buf(win)
      local ft = vim.bo[buf].filetype
      if vim.bo[buf].buftype ~= "terminal" and not ft:find("^snacks_picker") and ft ~= "snacks_layout_box" then
        return win
      end
    end
  end
  for _, win in ipairs(wins) do
    if win ~= skip and not is_float(win) then
      vim.api.nvim_set_current_win(win)
      vim.cmd("rightbelow vsplit")
      local new = vim.api.nvim_get_current_win()
      vim.wo[new].winfixwidth = false
      vim.wo[new].winfixbuf = false
      return new
    end
  end
end

function _G.LazygitEdit(file, line)
  local lazygit_win = vim.api.nvim_get_current_win()
  local lazygit_buf = vim.api.nvim_win_get_buf(lazygit_win)

  vim.schedule(function()
    local win = find_editor_window(lazygit_win)
    if win then
      vim.api.nvim_set_current_win(win)
    end
    vim.cmd.edit(vim.fn.fnameescape(file))
    if line and line > 0 then
      pcall(vim.api.nvim_win_set_cursor, 0, { line, 0 })
      vim.cmd("normal! zz")
    end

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
