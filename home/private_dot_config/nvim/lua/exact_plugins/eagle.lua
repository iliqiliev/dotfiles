---@type LazyPluginSpec
return {
   "https://github.com/soulis-1256/eagle.nvim",
   cmd = { "EagleWin", "EagleWinToggleHeaders" },
   keys = {
      { "K", "<Cmd>EagleWin<CR>", desc = "Hover" },
   },
   opts = {
      -- Show the cursor line unconcealed in visual mode. Default is `"nv"`.
      concealcursor = "n",
      keyboard_mode = true,
      mouse_mode = false,
   },
}
