---@module "blink.cmp"
---@module "snacks"

---@type LazySpec
return {
   -- LSP suggestions for wezterm configuration.
   {
      "https://github.com/DrKJeff16/wezterm-types",
      cond = true,
   },
   -- `chezmoi` integration.
   {
      "https://github.com/dpezto/chezmoi-template.nvim",
      cond = true,
      init = function()
         vim.api.nvim_create_autocmd("FileType", {
            callback = function(event)
               local target = vim.b[event.buf]

               if not target.chezmoi_target_ft or target.chezmoi_target_lang then
                  return
               end

               -- Run after `vim.treesitter.start()`, which disables Vim syntax.
               vim.schedule(function()
                  vim.bo[event.buf].syntax = target.chezmoi_target_ft
               end)
            end,
            desc = "Highlight templates with Vim syntax if their target language has no treesitter parser.",
            pattern = "gotmpl",
         })
      end,
      lazy = false,
      opts = {},
   },
   -- `chezmoi` source for `blink.cmp`.
   {
      "https://github.com/saghen/blink.cmp",
      optional = true,
      ---@param opts blink.cmp.Config
      opts = function(_, opts)
         opts.sources = vim.tbl_deep_extend("force", opts.sources or {}, {
            providers = {
               chezmoi = {
                  name = "Chezmoi",
                  module = "chezmoi-template.blink",
                  score_offset = 100,
               },
            },
         })

         local default = opts.sources.default
         assert(
            type(default) == "table",
            "blink.cmp: Config `sources.default` is not a table!"
         )
         table.insert(default, "chezmoi")
      end,
   },
   -- Show `chezmoi`-specific files and directories by default.
   {
      "https://github.com/folke/snacks.nvim",
      optional = true,
      ---@type snacks.Config
      opts = {
         picker = {
            sources = {
               explorer = {
                  include = { ".chezmoi*" },
               },
            },
         },
      },
   },
}
