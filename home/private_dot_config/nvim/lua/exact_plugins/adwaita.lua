---@type LazyPluginSpec
return {
   "https://github.com/Mofiqul/adwaita.nvim",
   config = function()
      vim.g.adwaita_transparent = true -- Makes the background transparent.

      -- Color the winbar like the status line.
      -- TODO: Remove this workaround after the issue with `adwaita.nvim` is fixed.
      -- https://github.com/Mofiqul/adwaita.nvim/issues/50
      vim.api.nvim_create_autocmd("ColorScheme", {
         pattern = "adwaita",
         callback = function()
            vim.api.nvim_set_hl(0, "WinBar", { link = "StatusLine" })
            vim.api.nvim_set_hl(0, "WinBarNC", { link = "StatusLineNC" })
         end,
         desc = "Set the winbar colors.",
      })

      vim.cmd("colorscheme adwaita")
   end,
   lazy = false,
   priority = 1000,
}
