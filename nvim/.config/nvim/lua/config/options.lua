local opt = vim.opt

opt.mouse = ""
opt.clipboard = "unnamedplus"
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.smartindent = true
opt.iskeyword:append("-")

opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.wrap = false
opt.scrolloff = 10
opt.sidescrolloff = 8
opt.signcolumn = "yes"
opt.cmdheight = 0
opt.laststatus = 3
opt.winborder = "rounded"
opt.pumheight = 10
opt.pumblend = 10
opt.showmatch = true
opt.matchtime = 2
opt.title = true
opt.fillchars:append({ diff = "╱" })

opt.ignorecase = true
opt.smartcase = true
opt.path:append("**")
opt.wildmode = "longest:full,full"
opt.wildignore = { "*/node_modules/*", "*.o", "*.obj", "*.pyc", "*.class", "*.jar" }
opt.swapfile = false
opt.writebackup = false
opt.undodir = vim.fn.stdpath("cache") .. "/undodir"
vim.fn.mkdir(vim.o.undodir, "p", 448)
opt.undofile = true
opt.updatetime = 300
opt.timeoutlen = 500
opt.ttimeoutlen = 0

opt.splitbelow = true
opt.splitright = true
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldmethod = "expr"
opt.foldlevel = 99

if #vim.api.nvim_list_uis() > 0 then
  local ui = require("vim._core.ui2")
  local messages = require("vim._core.ui2.messages")
  local targets = {
    typed_cmd = "cmd",
    completion = "cmd",
    wildlist = "cmd",
    confirm = "cmd",
    background_short = "msg",
    background_long = "pager",
  }
  local msg_opts = { targets = targets, msg = { height = 0.3 }, pager = { height = 0.5 } }
  if vim.fn.has("nvim-0.13") == 1 then
    opt.messagesopt:append({ "pager:<CR>", "timeout:5000" })
  else
    msg_opts.msg.timeout = 5000
  end

  -- ui2 targets match message kinds and triggers, not the length of the text.
  local show = messages.msg_show
  messages.msg_show = function(kind, chunks, replace, history, append, id, trigger)
    if trigger ~= "typed_cmd" and not targets[kind] then
      local parts = {}
      for _, chunk in ipairs(chunks) do
        parts[#parts + 1] = chunk[2]
      end
      local text = table.concat(parts):gsub("\n$", "")
      local long = text:find("\n", 1, true) or vim.api.nvim_strwidth(text) > vim.o.columns
      trigger = long and "background_long" or "background_short"
    end
    return show(kind, chunks, replace, history, append, id, trigger)
  end

  ui.enable({ msg = msg_opts })
end
