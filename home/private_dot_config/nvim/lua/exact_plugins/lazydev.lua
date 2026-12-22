---@type LazyPluginSpec
return {
   "https://github.com/folke/lazydev.nvim",
   cmd = "LazyDev",
   ft = "lua",
   opts = {
      library = {
         { path = "lazy.nvim", words = { "Lazy" } },
         { path = "wezterm-types", mods = { "wezterm" } },
      },
   },
   specs = {
      -- Complete `lazydev.nvim`'s suggestions in `blink.cmp`.
      {
         "https://github.com/saghen/blink.cmp",
         optional = true,
         opts = {
            sources = {
               default = { "lazydev" },
               providers = {
                  lazydev = {
                     name = "LazyDev",
                     module = "lazydev.integrations.blink",
                     score_offset = 100,
                  },
               },
            },
         },
         opts_extend = { "sources.default" },
      },
   },
}
