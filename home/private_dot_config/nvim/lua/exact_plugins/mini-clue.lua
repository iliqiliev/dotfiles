--- Defer a `mini.clue` clue generator until clues are shown.
---@param name string Name of the generator in `MiniClue.gen_clues`.
---@param opts? table Options for the generator.
local function gen_clues(name, opts)
   return function()
      return require("mini.clue").gen_clues[name](opts)
   end
end

---@type LazyPluginSpec
return {
   "https://github.com/nvim-mini/mini.clue",
   event = "VeryLazy",
   opts = {
      clues = {
         -- Built-in keys.
         gen_clues("g"),
         gen_clues("marks"),
         gen_clues("registers"),
         gen_clues("square_brackets"),
         gen_clues("windows", { submode_resize = true }),
         gen_clues("z"),
         -- Built-in `Z` commands, which have no keymaps to take descriptions from.
         { mode = { "n" }, keys = "ZQ", desc = "Close window without writing" },
         { mode = { "n" }, keys = "ZR", desc = "Restart" },
         { mode = { "n" }, keys = "ZZ", desc = "Write if changed and close window" },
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
         { mode = { "n", "x" }, keys = "<LocalLeader>" },
         -- Text objects.
         { mode = { "x", "o" }, keys = "a" },
         { mode = { "x", "o" }, keys = "i" },
      },
      window = {
         delay = 500,
         config = {
            width = "auto",
         },
      },
   },
   -- Let other plugins add their clues and triggers.
   opts_extend = { "clues", "triggers" },
}
