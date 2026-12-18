-- Opening files in this Neovim from outside it: lazygit's edit command
-- (bin/lazygit-edit) and other herdr panes such as Claude Code (bin/nvim-open).
local M = {}

local function is_float(win)
  return vim.api.nvim_win_get_config(win).relative ~= ""
end

-- A window showing an ordinary file, preferring the current one, then the one
-- used last.
function M.editor_window(skip)
  local function usable(win)
    if win == skip or not vim.api.nvim_win_is_valid(win) or is_float(win) then
      return false
    end
    return vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ""
  end

  local wins = vim.api.nvim_tabpage_list_wins(0)
  local current = vim.api.nvim_get_current_win()
  if usable(current) then
    return current
  end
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

---@param opts? {line?: integer, col?: integer, skip?: integer} col is 1-based; skip is a window never to reuse
function M.open(file, opts)
  opts = opts or {}
  local win = M.editor_window(opts.skip)
  if win then
    vim.api.nvim_set_current_win(win)
  end
  vim.cmd.edit(vim.fn.fnameescape(file))
  local line = tonumber(opts.line) or 0
  if line > 0 then
    pcall(vim.api.nvim_win_set_cursor, 0, { line, math.max((tonumber(opts.col) or 0) - 1, 0) })
    vim.cmd("normal! zz")
  end
end

-- Socket name shared with bin/nvim-open: the herdr workspace ID, or a hash of
-- the git root (else cwd) outside herdr. HERDR_PANE_ID ("w5K:p1") is the
-- fallback because the Claude sandbox passes it through but not the workspace.
function M.socket_path()
  local ws = vim.env.HERDR_WORKSPACE_ID or (vim.env.HERDR_PANE_ID or ""):match("^([^:]+):")
  local key
  if ws and ws ~= "" then
    key = ws:gsub("[^%w_-]", "_")
  else
    local cwd = assert(vim.uv.cwd())
    key = "dir-" .. vim.fn.sha256(vim.fs.root(cwd, ".git") or cwd):sub(1, 12)
  end
  return vim.fn.stdpath("state") .. "/remote/" .. key .. ".sock"
end

function M.start()
  if M.address then
    return
  end
  local path = M.socket_path()
  if vim.uv.fs_stat(path) then
    local ok, chan = pcall(vim.fn.sockconnect, "pipe", path)
    if ok and chan > 0 then
      -- Another Neovim already serves this workspace; keep only our default server.
      vim.fn.chanclose(chan)
      return
    end
    os.remove(path) -- stale, from an instance that died
  end
  vim.fn.mkdir(vim.fs.dirname(path), "p", tonumber("700", 8))
  if pcall(vim.fn.serverstart, path) then
    M.address = path
  end
end

-- Bring this Neovim's herdr pane to the front. The herdr CLI can only focus
-- panes by direction, so talk to its socket API (newline-delimited JSON).
function M.focus_pane()
  local sock, pane = vim.env.HERDR_SOCKET_PATH, vim.env.HERDR_PANE_ID
  if not (sock and pane) then
    return
  end
  local pipe = assert(vim.uv.new_pipe())
  local function close()
    if not pipe:is_closing() then
      pipe:close()
    end
  end
  pipe:connect(sock, function(err)
    if err then
      return close()
    end
    local req = vim.json.encode({ id = "nvim-open", method = "pane.focus", params = { pane_id = pane } })
    pipe:write(req .. "\n")
    pipe:read_start(close)
  end)
end

-- Entry point for bin/nvim-open.
function _G.NvimOpen(file, line, col)
  vim.schedule(function()
    vim.cmd.stopinsert()
    M.open(file, { line = line, col = col })
    M.focus_pane()
  end)
  return ""
end

return M
