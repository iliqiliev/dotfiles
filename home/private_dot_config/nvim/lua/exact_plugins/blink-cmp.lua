---@module "blink.cmp"

---@type LazyPluginSpec
return {
   "https://github.com/saghen/blink.cmp",
   ---@type blink.cmp.Config
   opts = {
      completion = {
         documentation = {
            -- Show documentation for completion suggestions.
            auto_show = true,
         },
      },
      keymap = {
         preset = "default",
         ["<C-s>"] = { "show", "show_documentation", "hide_documentation" }, -- [s]how.
      },
      signature = {
         enabled = true,
         window = { show_documentation = true },
      },
      sources = {
         default = { "lsp", "buffer", "snippets", "path" },
      },
   },
   -- Let other plugins add their sources.
   opts_extend = { "sources.default" },
   version = "1.*",
}
