require("mason").setup({})
require("mason-tool-installer").setup({
  ensure_installed = {
    "lua-language-server", "vtsls", "eslint-lsp", "oxlint", "tailwindcss-language-server",
    "css-lsp", "rust-analyzer", "copilot-language-server",
    "prettier", "prettierd", "oxfmt", "stylua", "shfmt",
  },
  run_on_start = true,
  auto_update = false,
})

local blink = require("blink.cmp")
blink.setup({
  keymap = { preset = "enter" },
  completion = {
    accept = { auto_brackets = { enabled = true } },
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    ghost_text = { enabled = false },
    menu = {
      draw = {
        treesitter = { "lsp" },
        components = {
          kind_icon = {
            text = function(ctx)
              local icon = MiniIcons.get("lsp", ctx.kind)
              return icon .. ctx.icon_gap
            end,
            highlight = function(ctx)
              local _, hl = MiniIcons.get("lsp", ctx.kind)
              return hl
            end,
          },
        },
      },
    },
  },
  cmdline = {
    enabled = true,
    sources = function() return vim.fn.getcmdtype() == ":" and { "cmdline" } or {} end,
    completion = {
      list = { selection = { preselect = false, auto_insert = false } },
      menu = { auto_show = true },
      ghost_text = { enabled = false },
    },
  },
})

vim.lsp.config("*", {
  capabilities = blink.get_lsp_capabilities({
    workspace = { fileOperations = { dynamicRegistration = true, didRename = true, willRename = true } },
  }),
})
vim.lsp.enable({ "eslint", "oxlint", "lua_ls", "cssls", "vtsls", "tailwindcss", "rust_analyzer" })

require("mini.pairs").setup({ modes = { insert = true, command = true } })

local web = { "oxfmt", "prettierd", "prettier", stop_after_first = true }
local oxfmt_root = require("conform.formatters.oxfmt").cwd
require("conform").setup({
  formatters_by_ft = {
    javascript = web, typescript = web, javascriptreact = web, typescriptreact = web,
    json = web, css = web, scss = web, less = web, html = web, markdown = web, mdx = web, yaml = web,
    lua = { "stylua" }, sh = { "shfmt" }, fish = { "fish_indent" },
  },
  formatters = {
    oxfmt = {
      require_cwd = true,
      condition = function(self, ctx)
        local root = oxfmt_root(self, ctx)
        if not root then
          return false
        end
        if vim.uv.fs_stat(root .. "/.oxfmtrc.json") or vim.uv.fs_stat(root .. "/.oxfmtrc.jsonc")
          or vim.uv.fs_stat(root .. "/oxfmt.config.ts") or vim.uv.fs_stat(root .. "/oxfmt.config.mts")
        then
          return true
        end
        for _, file in ipairs({ "vite.config.ts", "vite.config.js" }) do
          local path = root .. "/" .. file
          if vim.fn.filereadable(path) == 1 then
            for _, line in ipairs(vim.fn.readfile(path)) do
              if line:find("['\"]vite%-plus['\"]") then
                return true
              end
            end
          end
        end
        return false
      end,
    },
  },
  format_on_save = function(buf)
    if not vim.b[buf].disable_autoformat then
      return { timeout_ms = 1000, lsp_format = "fallback" }
    end
  end,
})
