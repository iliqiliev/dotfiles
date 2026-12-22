---@type LazyPluginSpec
return {
   "https://github.com/nvim-mini/mini.clue",
   event = "VeryLazy",
   opts = function(_, opts)
      local miniclue = require("mini.clue")

      local clues = {
         -- Built-in keys.
         miniclue.gen_clues.g(),
         miniclue.gen_clues.marks(),
         miniclue.gen_clues.registers(),
         miniclue.gen_clues.square_brackets(),
         miniclue.gen_clues.windows({ submode_resize = true }),
         miniclue.gen_clues.z(),
         -- Built-in `Z` commands, which have no keymaps to take descriptions from.
         { mode = { "n" }, keys = "ZQ", desc = "Close window without writing" },
         { mode = { "n" }, keys = "ZR", desc = "Restart" },
         { mode = { "n" }, keys = "ZZ", desc = "Write if changed and close window" },
      }

      opts.clues = vim.list_extend(opts.clues or {}, clues)
      opts.triggers = vim.list_extend(opts.triggers or {}, {
         -- `gen_clues.g()`.
         { mode = { "n", "x", "o" }, keys = "g" },
         -- `gen_clues.marks()`.
         { mode = { "n", "x" }, keys = [[']] },
         { mode = { "n", "x" }, keys = [[`]] },
         -- `gen_clues.registers()`.
         { mode = { "n", "x" }, keys = [["]] },
         { mode = { "i", "c" }, keys = "<C-r>" },
         -- `gen_clues.square_brackets()`.
         { mode = { "n", "x", "o" }, keys = "[" },
         { mode = { "n", "x", "o" }, keys = "]" },
         -- `gen_clues.windows()`.
         { mode = { "n" }, keys = "<C-w>" },
         -- `gen_clues.z()`.
         { mode = { "n", "x" }, keys = "z" },
         -- Built-in `Z` commands.
         { mode = { "n" }, keys = "Z" },
         -- Groups.
         { mode = { "n", "x" }, keys = "<Leader>" },
         { mode = { "n", "x" }, keys = "<LocalLeader>" },
         -- Text objects.
         { mode = { "x", "o" }, keys = "a" },
         { mode = { "x", "o" }, keys = "i" },
      })
      opts.window = {
         delay = 500,
         config = {
            width = "auto",
         },
      }
   end,
   -- Let other plugins add their triggers.
   opts_extend = { "triggers" },
}
