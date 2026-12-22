---@type LazyPluginSpec
return {
   "https://github.com/nvim-mini/mini.surround",
   opts = {},
   specs = {
      -- Show the clues of its `s` keymaps.
      {
         "https://github.com/nvim-mini/mini.clue",
         optional = true,
         opts = { triggers = { { mode = { "n", "x", "o" }, keys = "s" } } },
         opts_extend = { "triggers" },
      },
   },
}
