---@type LazyPluginSpec
return {
   "https://github.com/neovim/nvim-lspconfig",
   config = function()
      -- Enable LSP servers.
      vim.lsp.enable(require("config.languages").servers)

      -- LSP string tokens cover whole strings and hide treesitter injections
      -- in them, such as regex in raw Python strings.
      vim.api.nvim_set_hl(0, "@lsp.type.string", {})

      -- Configure LSP-provided diagnostics.
      vim.diagnostic.config({
         virtual_text = true,
      })
   end,
   event = { "BufReadPre", "BufNewFile" },
   keys = {
      {
         mode = { "n", "x" },
         "<leader>cr", -- [c]ode [r]ename.
         vim.lsp.buf.rename,
         desc = "Rename symbol",
      },
      {
         mode = { "n", "x" },
         "<leader>ca", -- [c]ode [a]ction.
         vim.lsp.buf.code_action,
         desc = "Code action",
      },
   },
   specs = require("config.clue").add({
      { mode = { "n", "x" }, keys = "<Leader>c", desc = "+Code" },
   }),
}
