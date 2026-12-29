local function map(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { desc = desc })
end

map("x", '"_x', "Delete character without yanking")
map("dw", '"_dw', "Delete word forward without yanking")
map("+", "<C-a>", "Increment number")
map("-", "<C-x>", "Decrement number")
map("<C-a>", "ggVG", "Select all")

map("te", "<Cmd>tabedit<CR>", "Open new tab")
map("<Tab>", "<Cmd>tabnext<CR>", "Next tab")
map("<S-Tab>", "<Cmd>tabprevious<CR>", "Previous tab")
map("ss", "<Cmd>split<CR>", "Split horizontally")
map("sv", "<Cmd>vsplit<CR>", "Split vertically")
map("sh", "<C-w>h", "Move to left window")
map("sj", "<C-w>j", "Move to lower window")
map("sk", "<C-w>k", "Move to upper window")
map("sl", "<C-w>l", "Move to right window")

map("<CR>", "<C-i>", "Jump forward")
map("<C-m>", "<C-i>", "Jump forward")

local function open_line(key)
  return "<Cmd>let b:nvim_open_line_fo = &l:fo | setlocal fo-=o<CR>"
    .. key
    .. "<Cmd>let &l:fo = b:nvim_open_line_fo | unlet b:nvim_open_line_fo<CR>"
end

map("<leader>o", open_line("o"), "Open line below without continuing comments")
map("<leader>O", open_line("O"), "Open line above without continuing comments")

map("<leader>bd", "<Cmd>CloseHiddenBuffers<CR>", "Close hidden file buffers")
