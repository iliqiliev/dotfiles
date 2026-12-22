---@type LazyPluginSpec
return {
   "https://github.com/nvim-mini/mini.surround",
   opts = {},
   specs = {
      -- Show the clues of its `s` keymaps.
      {
         "https://github.com/nvim-mini/mini.clue",
         optional = true,
         opts = function(_, opts)
            opts.triggers = vim.list_extend(opts.triggers or {}, {
               { mode = { "n", "x", "o" }, keys = "s" },
            })
         end,
      },
   },
}
