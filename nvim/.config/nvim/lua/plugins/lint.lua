return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufWritePost", "BufReadPost", "InsertLeave" },
    config = function()
      local lint = require("lint")

      lint.linters_by_ft = {
        python = { "ruff" },
        sql = { "sqlfluff" },
        lua = { "luacheck" },
      }

      -- ruff isn't installed globally; run it the same way conform runs
      -- black/isort, via `uv tool run --`
      lint.linters.ruff.cmd = "uv"
      lint.linters.ruff.args = vim.list_extend({ "tool", "run", "--", "ruff" }, lint.linters.ruff.args)

      -- luacheck reads from stdin (no real path to search from), so tell it
      -- the buffer's actual path for .luacheckrc discovery
      lint.linters.luacheck.args = vim.list_extend({
        "--filename",
        function() return vim.api.nvim_buf_get_name(0) end,
      }, lint.linters.luacheck.args)

      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
}
