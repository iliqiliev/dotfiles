---@type LazyPluginSpec
return {
   "https://github.com/lewis6991/gitsigns.nvim",
   cmd = { "Gitsigns" },
   event = { "BufNewFile", "BufReadPost", "BufWritePre" },
   keys = {
      {
         "]h",
         "<cmd>Gitsigns nav_hunk next<cr>",
         desc = "Next hunk",
      },
      {
         "]H",
         "<cmd>Gitsigns nav_hunk last<cr>",
         desc = "Last hunk",
      },
      {
         "[h",
         "<cmd>Gitsigns nav_hunk prev<cr>",
         desc = "Prev hunk",
      },
      {
         "[H",
         "<cmd>Gitsigns nav_hunk first<cr>",
         desc = "First hunk",
      },
      {
         "<leader>gph", -- [g]it [p]review [h]unk.
         "<cmd>Gitsigns preview_hunk_inline<cr>",
         desc = "Preview hunk",
      },
      {
         "<leader>gsh", -- [g]it [s]tage [h]unk.
         "<cmd>Gitsigns stage_hunk<cr>",
         desc = "Stage hunk",
      },
      {
         "<leader>guh", -- [g]it [u]nstage [h]unk.
         "<cmd>Gitsigns undo_stage_hunk<cr>",
         desc = "Unstage hunk",
      },
      {
         "<leader>grh", -- [g]it [r]eset [h]unk.
         "<cmd>Gitsigns reset_hunk<cr>",
         desc = "Reset hunk",
      },
      {
         "<leader>gsb", -- [g]it [s]tage [b]uffer.
         "<cmd>Gitsigns stage_buffer<cr>",
         desc = "Stage buffer",
      },
      {
         "<leader>gub", -- [g]it [u]nstage [b]uffer.
         "<cmd>Gitsigns reset_buffer_index<cr>",
         desc = "Unstage buffer",
      },
      {
         "<leader>grb", -- [g]it [r]eset [b]uffer.
         "<cmd>Gitsigns reset_buffer<cr>",
         desc = "Reset buffer",
      },
   },
   specs = require("config.clue").add({
      { mode = { "n" }, keys = "<Leader>g", desc = "+Git" },
      { mode = { "n" }, keys = "<Leader>gp", desc = "+Preview" },
      { mode = { "n" }, keys = "<Leader>gr", desc = "+Reset" },
      { mode = { "n" }, keys = "<Leader>gs", desc = "+Stage" },
      { mode = { "n" }, keys = "<Leader>gu", desc = "+Unstage" },
   }),
   opts = {},
}
