local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
   local out = vim.fn.system({
      "git",
      "clone",
      "--filter=blob:none",
      "--branch=stable",
      "https://github.com/folke/lazy.nvim",
      lazypath,
   })
   if vim.v.shell_error ~= 0 then
      vim.api.nvim_echo({
         { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
         { out, "WarningMsg" },
         { "\nPress any key to exit..." },
      }, true, {})
      vim.fn.getchar()
      os.exit(1)
   end
end
vim.opt.rtp:prepend(lazypath)

-- Always trust the `chezmoi` source's `.lazy.lua`, it is managed by me.
local chezmoi_spec = vim.fs.normalize("~/.local/share/chezmoi/.lazy.lua")
if vim.uv.fs_stat(chezmoi_spec) then
   vim.secure.trust({ action = "allow", path = chezmoi_spec })
end

require("lazy").setup({
   spec = {
      -- Load plugins from `nvim/lua/plugins/`.
      { import = "plugins" },
   },
   rocks = {
      enabled = false,
   },
   install = {
      -- Load colorscheme when starting an installation during startup.
      colorscheme = { "adwaita" },
   },
   performance = {
      rtp = {
         -- Built-in plugins from `$VIMRUNTIME/plugin/`.
         disabled_plugins = {
            "netrwPlugin", -- File browser, replaced by `snacks.nvim`'s explorer.
            "rplugin", -- Remote plugins, not used.
         },
      },
   },
})
