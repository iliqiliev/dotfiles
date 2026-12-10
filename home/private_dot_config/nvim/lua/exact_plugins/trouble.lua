---@type LazyPluginSpec
return {
   "https://github.com/folke/trouble.nvim",
   cmd = "Trouble",
   keys = {
      {
         "<leader>xX",
         "<cmd>Trouble diagnostics toggle<cr>",
         desc = "Diagnostics (workspace)",
      },
      {
         "<leader>xx",
         "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
         desc = "Diagnostics",
      },
      {
         "<leader>cd", -- [c]ode [d]efinition.
         "<cmd>Trouble lsp_definitions toggle<cr>",
         desc = "Definitions",
      },
      {
         "<leader>ci", -- [c]ode [i]nformation.
         "<cmd>Trouble lsp toggle win.position=right<cr>",
         desc = "Symbol overview",
      },
      {
         "<leader>cR", -- [c]ode [R]eferences. `cr` is taken by LSP rename.
         "<cmd>Trouble lsp_references toggle<cr>",
         desc = "References",
      },
      {
         "<leader>cs", -- [c]ode [s]ymbols.
         "<cmd>Trouble symbols toggle<cr>",
         desc = "Document symbols",
      },
      {
         "<leader>ct", -- [c]ode [t]ype.
         "<cmd>Trouble lsp_type_definitions toggle<cr>",
         desc = "Type definitions",
      },
   },
   specs = require("config.clue").add({
      { mode = { "n" }, keys = "<Leader>c", desc = "+LSP" },
      { mode = { "n" }, keys = "<Leader>x", desc = "+Diagnostics" },
   }),
   opts = {},
}
