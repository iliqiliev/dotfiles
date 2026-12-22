---@module "barbar"

---@type LazyPluginSpec
return {
   "https://github.com/romgrk/barbar.nvim",
   init = function()
      vim.g.barbar_auto_setup = false
   end,
   keys = {
      { "<Leader>bf", "<Cmd>BufferPick<CR>", desc = "Find" }, -- [b]uffer [f]ind
      { "[b", "<Cmd>BufferPrevious<CR>", desc = "Prev buffer" },
      { "]b", "<Cmd>BufferNext<CR>", desc = "Next buffer" },
      { "H", "<Cmd>BufferPrevious<CR>", desc = "Prev buffer" },
      { "L", "<Cmd>BufferNext<CR>", desc = "Next buffer" },
   },
   specs = {
      require("config.clue").add({
         { mode = { "n" }, keys = "<Leader>b", desc = "+Buffer" },
      }),
      -- Hide the explorer's title, which is shown above it in the tabline.
      {
         "https://github.com/folke/snacks.nvim",
         optional = true,
         opts = { picker = { sources = { explorer = { title = "" } } } },
      },
   },
   lazy = false,
   ---@type barbar.config.options
   ---@diagnostic disable: missing-fields
   opts = {
      icons = {
         -- Hide the buffer close button since middle mouse can be used.
         button = false,
         -- Use the same line as the vertical window separators (`vert` in `fillchars`).
         separator = { left = "│" },
         inactive = { separator = { left = "│" } },
      },
      sidebar_filetypes = {
         -- Offset the tabline by `snacks.nvim`'s explorer.
         snacks_layout_box = { text = "Explorer", align = "center" },
      },
   },
   ---@diagnostic enable: missing-fields
}
