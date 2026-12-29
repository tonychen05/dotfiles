vim.api.nvim_create_user_command("CloseHiddenBuffers", function()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local opt = vim.bo[buf]
    if opt.buflisted and opt.buftype == "" and not opt.modified
      and vim.api.nvim_buf_get_name(buf) ~= "" and #vim.fn.win_findbuf(buf) == 0
    then
      vim.api.nvim_buf_delete(buf, {})
    end
  end
end, { desc = "Close unmodified file buffers hidden in all tabs" })

vim.api.nvim_create_user_command("ToggleFormatter", function()
  vim.b.disable_autoformat = not vim.b.disable_autoformat
  vim.notify(vim.b.disable_autoformat and "Format on save disabled" or "Format on save enabled")
end, { desc = "Toggle format on save for this buffer" })
