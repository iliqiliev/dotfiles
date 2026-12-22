---@type LazyPluginSpec
return {
   "https://github.com/nvim-treesitter/nvim-treesitter",
   build = function()
      require("nvim-treesitter").update():wait(300000)
   end,
   cmd = { "TSUpdate", "TSInstall", "TSLog", "TSUninstall" },
   config = function()
      local parsers = require("config.languages").parsers

      -- Ensure the parsers of all languages are installed.
      -- `Iter:flatten()` lacks a return type in Neovim's annotations.
      -- TODO: Remove this workaround after `Iter:flatten()` works on all iterators.
      -- https://github.com/neovim/neovim/issues/41327
      require("nvim-treesitter").install(
         ---@diagnostic disable-next-line: undefined-field
         vim.iter(vim.tbl_values(parsers)):flatten():totable()
      )

      vim.api.nvim_create_autocmd("FileType", {
         callback = function()
            -- Enable treesitter-based parsing.
            vim.treesitter.start()
            -- Enable treesitter-based folds.
            vim.wo[0][0].foldexpr = vim.treesitter.foldexpr
            vim.wo[0][0].foldmethod = "expr"
            -- Enable treesitter-based fold text.
            vim.wo[0][0].foldtext = ""
            -- Enable treesitter-based indents.
            vim.bo.indentexpr = require("nvim-treesitter").indentexpr
         end,
         desc = "Enable treesitter for the configured languages.",
         group = vim.api.nvim_create_augroup("treesitter_config", { clear = true }),
         pattern = vim.tbl_keys(parsers),
      })
   end,
   init = function()
      if vim.fn.has("win32") == 1 and not vim.env.CC then
         vim.env.CC = "gcc"
      end
   end,
   lazy = false,
}
