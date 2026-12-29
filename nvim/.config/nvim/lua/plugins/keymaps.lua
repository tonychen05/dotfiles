local function map(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { desc = desc })
end

map("<leader>ff", function() Snacks.picker.files({ hidden = true }) end, "Find files")
map("<leader>fg", function() Snacks.picker.grep({ hidden = true }) end, "Live grep")
map(";;", function() Snacks.picker.resume() end, "Resume picker")
map([[\\]], function() Snacks.picker.buffers({ jump = { reuse_win = true } }) end, "Open buffers")
map(";e", function() Snacks.picker.diagnostics() end, "Diagnostics")
map(";n", function() Snacks.picker.notifications() end, "Notification history")
map(";h", function() Snacks.picker.git_diff() end, "Git hunks")
map("sf", function() require("oil").open_float(nil, { preview = {} }) end, "Explore files")

map("gd", function() Snacks.picker.lsp_definitions() end, "LSP definition")
map("gD", function() Snacks.picker.lsp_declarations() end, "LSP declaration")
map("gy", function() Snacks.picker.lsp_type_definitions() end, "LSP type definition")
map("gr", function() Snacks.picker.lsp_references() end, "LSP references")
map("gI", function()
  local buf = vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ bufnr = buf, name = "vtsls" })[1]
  if not client then
    Snacks.picker.lsp_implementations()
    return
  end
  local pos = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:exec_cmd({
    command = "typescript.goToSourceDefinition",
    arguments = { pos.textDocument.uri, pos.position },
  }, { bufnr = buf }, function(err, locations)
    if err or not locations or #locations == 0 then
      vim.notify(err and err.message or "No source definition found", vim.log.levels.WARN)
      return
    end
    vim.lsp.util.show_document(locations[1], client.offset_encoding, { focus = true })
  end)
end, "LSP implementation or TypeScript source")
map(";c", function() Snacks.picker.lsp_incoming_calls() end, "LSP incoming calls")
map("K", vim.lsp.buf.hover, "LSP hover")
map("gK", vim.lsp.buf.signature_help, "Signature help")
vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("<C-j>", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
map("<leader>ca", vim.lsp.buf.code_action, "Code actions")
map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
map("<leader>cR", function() Snacks.rename.rename_file() end, "Rename file and update imports")
vim.keymap.set({ "n", "x" }, "<leader>f", function()
  require("conform").format({ timeout_ms = 1000, lsp_format = "fallback" })
end, { desc = "Format now" })
map("<leader>cl", "<Cmd>LspInfo<CR>", "LSP info")

map("<leader>gb", function() require("gitsigns").blame_line() end, "Blame line")
map("<leader>gB", function() require("gitsigns").blame() end, "Blame buffer")
map("<leader>go", require("plugins.git").open_blame_revision, "Open blamed revision")
map("<leader>dv", function()
  if require("codediff").get_session() then
    vim.cmd.tabclose()
  else
    vim.cmd.CodeDiff()
  end
end, "Toggle diff view")
map("<leader>dh", "<Cmd>CodeDiff history %<CR>", "File history")
map("<leader>dH", "<Cmd>CodeDiff history<CR>", "Repository history")
map("<leader>gg", require("plugins.git").lazygit, "Open LazyGit")

vim.keymap.set("n", "]]", function()
  Snacks.words.jump(vim.v.count1)
end, { desc = "Next word occurrence" })

vim.keymap.set("n", "[[", function()
  Snacks.words.jump(-vim.v.count1)
end, { desc = "Previous word occurrence" })
