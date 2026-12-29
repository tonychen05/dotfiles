local oil = require("oil")
oil.setup({
  default_file_explorer = true,
  columns = { "icon", "permissions", "size", "mtime" },
  view_options = { show_hidden = true },
  lsp_file_methods = { autosave_changes = "unmodified" },
  float = { max_width = 200 },
  preview_win = { update_on_cursor_moved = true },
  keymaps = { h = "actions.parent", q = "actions.close" },
})

local M = {}

function M.tabline()
  local tabs = {}
  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local buf = vim.api.nvim_win_get_buf(vim.api.nvim_tabpage_get_win(tab))
    local dir = oil.get_current_dir(buf)
    local name
    if dir then
      name = vim.fn.fnamemodify(dir, ":~")
      if name ~= "/" then
        name = name:gsub("/$", "")
      end
      local len = vim.fn.strchars(name)
      if len > 20 then
        name = "…" .. vim.fn.strcharpart(name, len - 17, 17)
      end
    else
      name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
      if name == "" then
        name = "[No Name]"
      end
      local icon = MiniIcons.get("file", name)
      name = icon .. " " .. name
    end
    local hl = tab == vim.api.nvim_get_current_tabpage() and "%#TabLineSel#" or "%#TabLine#"
    tabs[#tabs + 1] = hl .. "%" .. i .. "T " .. name:gsub("%%", "%%%%") .. " "
  end
  return table.concat(tabs) .. "%T%#TabLineFill#"
end

vim.o.tabline = "%!v:lua.require'plugins.navigation'.tabline()"
return M
