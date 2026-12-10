---@type LazyPluginSpec
return {
   "https://github.com/folke/trouble.nvim",
   cmd = "Trouble",
   keys = {
      {
         "<Leader>xX",
         "<Cmd>Trouble diagnostics toggle<CR>",
         desc = "Diagnostics (workspace)",
      },
      {
         "<Leader>xx",
         "<Cmd>Trouble diagnostics toggle filter.buf=0<CR>",
         desc = "Diagnostics",
      },
      {
         "<Leader>cd", -- [c]ode [d]efinition.
         "<Cmd>Trouble lsp_definitions toggle focus=true<CR>",
         desc = "Definitions",
      },
      {
         "<Leader>ci", -- [c]ode [i]nformation.
         "<Cmd>Trouble lsp toggle win.position=right<CR>",
         desc = "Symbol overview",
      },
      {
         "<Leader>cR", -- [c]ode [R]eferences. `<Leader>cr` is taken by LSP rename.
         "<Cmd>Trouble lsp_references toggle focus=true<CR>",
         desc = "References",
      },
      {
         "<Leader>cs", -- [c]ode [s]ymbols.
         "<Cmd>Trouble symbols toggle<CR>",
         desc = "Document symbols",
      },
      {
         "<Leader>ct", -- [c]ode [t]ype.
         "<Cmd>Trouble lsp_type_definitions toggle focus=true<CR>",
         desc = "Type definitions",
      },
   },
   specs = require("config.clue").add({
      { mode = { "n" }, keys = "<Leader>c", desc = "+LSP" },
      { mode = { "n" }, keys = "<Leader>x", desc = "+Diagnostics" },
   }),
   opts = {
      keys = { ["<C-y>"] = "jump_close" },
   },
}
