---@type LazyPluginSpec
return {
   "https://github.com/lewis6991/gitsigns.nvim",
   cmd = { "Gitsigns" },
   event = { "BufNewFile", "BufReadPost", "BufWritePre" },
   keys = {
      {
         "]h",
         "<Cmd>Gitsigns nav_hunk next<CR>",
         desc = "Next hunk",
      },
      {
         "]H",
         "<Cmd>Gitsigns nav_hunk last<CR>",
         desc = "Last hunk",
      },
      {
         "[h",
         "<Cmd>Gitsigns nav_hunk prev<CR>",
         desc = "Prev hunk",
      },
      {
         "[H",
         "<Cmd>Gitsigns nav_hunk first<CR>",
         desc = "First hunk",
      },
      {
         "<Leader>gph", -- [g]it [p]review [h]unk.
         "<Cmd>Gitsigns preview_hunk_inline<CR>",
         desc = "Preview hunk",
      },
      {
         "<Leader>gsh", -- [g]it [s]tage [h]unk.
         "<Cmd>Gitsigns stage_hunk<CR>",
         desc = "Stage hunk",
      },
      {
         "<Leader>guh", -- [g]it [u]nstage [h]unk.
         "<Cmd>Gitsigns undo_stage_hunk<CR>",
         desc = "Unstage hunk",
      },
      {
         "<Leader>grh", -- [g]it [r]eset [h]unk.
         "<Cmd>Gitsigns reset_hunk<CR>",
         desc = "Reset hunk",
      },
      {
         "<Leader>gsb", -- [g]it [s]tage [b]uffer.
         "<Cmd>Gitsigns stage_buffer<CR>",
         desc = "Stage buffer",
      },
      {
         "<Leader>gub", -- [g]it [u]nstage [b]uffer.
         "<Cmd>Gitsigns reset_buffer_index<CR>",
         desc = "Unstage buffer",
      },
      {
         "<Leader>grb", -- [g]it [r]eset [b]uffer.
         "<Cmd>Gitsigns reset_buffer<CR>",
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
