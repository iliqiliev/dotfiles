---@module "bufferline"
---@module "snacks"

---@type LazyPluginSpec
return {
   "https://github.com/akinsho/bufferline.nvim",
   keys = {
      { "<Leader>bf", "<Cmd>BufferLinePick<CR>", desc = "Find" }, -- [b]uffer [f]ind
      { "[b", "<Cmd>BufferLineCyclePrev<CR>", desc = "Prev buffer" },
      { "]b", "<Cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
   },
   specs = require("config.clue").add({
      { mode = { "n" }, keys = "<Leader>b", desc = "+Buffer" },
   }),
   lazy = false,
   ---@type bufferline.UserConfig
   opts = {
      options = {
         close_command = function(n)
            Snacks.bufdelete(n)
         end,
         middle_mouse_command = function(n)
            Snacks.bufdelete(n)
         end,
         right_mouse_command = function() end,
         -- Offset the bufferline by `snacks.nvim`'s explorer.
         offsets = {
            {
               filetype = "snacks_layout_box",
               text = "Explorer",
               highlight = "SnacksPickerTitle",
               separator = true,
            },
         },
         -- Hide the buffer close button (x) since middle mouse can be used.
         show_buffer_close_icons = false,
      },
   },
}
