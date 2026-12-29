require("gitsigns").setup({})
require("codediff").setup({
  diff = { compact = true, compact_context_lines = 8, compact_sync_folds = true },
  explorer = { view_mode = "tree", width = 50, auto_open_on_cursor = true, line_stats = { enabled = true } },
})

local M = {}
local origin, terminal

function M.lazygit()
  origin = vim.api.nvim_get_current_win()
  terminal = Snacks.lazygit({ cwd = vim.fs.root(0, ".git") or vim.fn.getcwd() })
end

function M.focus_lazygit_origin()
  if terminal and vim.api.nvim_win_is_valid(origin) then
    terminal:hide()
    vim.api.nvim_set_current_win(origin)
  end
end

function M.finish_lazygit_edit()
  if terminal and vim.api.nvim_win_is_valid(origin) then
    local buf = vim.api.nvim_get_current_buf()
    vim.api.nvim_win_set_buf(origin, buf)
    vim.api.nvim_set_current_win(origin)
    terminal:close()
    terminal, origin = nil, nil
  end
end

function M.open_blame_revision()
  local buf = vim.api.nvim_get_current_buf()
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" or vim.bo[buf].buftype ~= "" then
    return
  end
  local line = vim.api.nvim_win_get_cursor(0)[1]
  local range = ("%d,%d"):format(line, line)
  local contents = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local args = {
    "git", "-c", "core.quotePath=false", "-C", vim.fs.dirname(path), "blame",
    "--line-porcelain", "-L", range, "--contents", "-", "--", vim.fs.basename(path),
  }
  vim.system(args, { text = true, stdin = table.concat(contents, "\n") .. "\n" }, vim.schedule_wrap(function(result)
    if vim.api.nvim_get_current_buf() ~= buf then
      return
    end
    local sha = result.stdout and result.stdout:match("^(%x+) ")
    local filename = result.stdout and result.stdout:match("\nfilename ([^\n]+)")
    if result.code ~= 0 or not sha or sha:match("^0+$") or not filename then
      vim.notify("No committed revision for this line", vim.log.levels.WARN)
      return
    end
    require("gitsigns").show(sha .. ":" .. filename, { open = "tabnew" })
  end))
end

return M
