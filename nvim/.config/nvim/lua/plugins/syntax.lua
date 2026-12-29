local ts = require("nvim-treesitter")
local parsers = {
  "astro", "bash", "c", "cmake", "cpp", "css", "diff", "fish", "gitignore", "go", "graphql",
  "html", "http", "java", "javascript", "jsdoc", "json", "lua", "luadoc", "luap", "markdown",
  "markdown_inline", "php", "printf", "python", "query", "regex", "rust", "scss", "sql", "svelte",
  "toml", "tsx", "typescript", "vim", "vimdoc", "xml", "yaml",
}

local function start(buf)
  if pcall(vim.treesitter.start, buf) then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

local group = vim.api.nvim_create_augroup("EditorSyntax", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(event) start(event.buf) end,
})

vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  once = true,
  callback = function()
    ts.install(parsers):await(function()
      vim.schedule(function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype ~= "" then
            start(buf)
          end
        end
      end)
    end)
  end,
})

require("todo-comments").setup({})
require("nvim-highlight-colors").setup({
  render = "background",
  enable_ansi = true,
  enable_xterm256 = true,
  enable_xtermTrueColor = true,
  enable_tailwind = false,
})
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(event)
    vim.lsp.document_color.enable(false, { bufnr = event.buf })
  end,
})
