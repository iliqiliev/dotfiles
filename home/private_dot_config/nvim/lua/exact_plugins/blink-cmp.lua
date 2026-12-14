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
         default = { "lazydev", "lsp", "buffer", "snippets", "path" },
         providers = {
            lazydev = {
               name = "LazyDev",
               module = "lazydev.integrations.blink",
               score_offset = 100,
            },
         },
      },
   },
   version = "1.*",
}
