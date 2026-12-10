---@type LazyPluginSpec
return {
   "https://github.com/nvim-mini/mini.clue",
   event = "VeryLazy",
   opts = function()
      local miniclue = require("mini.clue")

      return {
         clues = {
            -- Built-in keys.
            miniclue.gen_clues.g(),
            miniclue.gen_clues.marks(),
            miniclue.gen_clues.registers(),
            miniclue.gen_clues.square_brackets(),
            miniclue.gen_clues.windows({ submode_resize = true }),
            miniclue.gen_clues.z(),
            -- Built-in `Z` commands, which have no keymaps to take descriptions from.
            { mode = { "n" }, keys = "ZQ", desc = "Quit without writing" },
            { mode = { "n" }, keys = "ZR", desc = "Restart" },
            { mode = { "n" }, keys = "ZZ", desc = "Write and quit" },
            -- Groups.
            { mode = { "n" }, keys = "<Leader>b", desc = "+Buffer" },
            { mode = { "n", "x" }, keys = "<Leader>c", desc = "+Code" },
            { mode = { "n" }, keys = "<Leader>f", desc = "+Find" },
            { mode = { "n" }, keys = "<Leader>g", desc = "+Git" },
            { mode = { "n" }, keys = "<Leader>gp", desc = "+Preview" },
            { mode = { "n" }, keys = "<Leader>gr", desc = "+Reset" },
            { mode = { "n" }, keys = "<Leader>gs", desc = "+Stage" },
            { mode = { "n" }, keys = "<Leader>gu", desc = "+Unstage" },
            { mode = { "n" }, keys = "<Leader>s", desc = "+Grep" },
            { mode = { "n" }, keys = "<Leader>x", desc = "+Diagnostics" },
         },
         triggers = {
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
            { mode = { "n" }, keys = "<LocalLeader>" },
            -- Text objects.
            { mode = { "x", "o" }, keys = "a" },
            { mode = { "x", "o" }, keys = "i" },
            -- `mini.surround`.
            { mode = { "n", "x", "o" }, keys = "s" },
         },
         window = {
            delay = 500,
            config = {
               width = "auto",
            },
         },
      }
   end,
}
