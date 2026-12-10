---@module "snacks"

--- Close LazyGit, then open `target` in the current tab page.
---@param target string The file or directory to open.
---@param line? string The line to jump to.
---@return string command A shell command for LazyGit's `os` settings.
local function open_in_nvim(target, line)
   local nvim = 'nvim --server "$NVIM"'

   local commands = {
      nvim .. ' --remote-send "q"',
      nvim .. " --remote " .. target,
   }

   if line then
      table.insert(commands, nvim .. ' --remote-send ":' .. line .. '<cr>"')
   end

   return table.concat(commands, "; ")
end

---@type LazyPluginSpec
return {
   "https://github.com/folke/snacks.nvim",
   init = function()
      -- Start Neovim without a `[No Name]` buffer when opening a directory.
      vim.api.nvim_create_autocmd("BufFilePost", {
         callback = function(event)
            if event.file == "" then
               vim.bo[event.buf].buflisted = false
            end
         end,
         desc = "Unlist buffers whose name was cleared.",
      })
   end,
   keys = {
      -- Miscellaneous.
      {
         mode = { "n", "i", "v" },
         "<F1>",
         function()
            Snacks.picker.help()
         end,
         desc = "Help",
      },
      {
         "<leader>:",
         function()
            Snacks.picker.command_history()
         end,
         desc = "Command History",
      },
      {
         "<leader>?",
         function()
            Snacks.picker.keymaps({ global = false })
         end,
         desc = "Keymaps (current buffer)",
      },
      -- Buffers.
      {
         "<leader>bd", -- [b]uffer [d]elete.
         function()
            Snacks.bufdelete()
         end,
         desc = "Close",
      },
      {
         "<leader>bD", -- [b]uffer [D]elete.
         "<cmd>bdelete<cr>",
         desc = "Close (Discard layout)",
      },
      -- Explorer.
      {
         "<leader>e", -- [e]xplorer.
         function()
            Snacks.explorer()
         end,
         desc = "Explorer",
      },
      -- Find.
      {
         "<leader>fA", -- [f]ind [A]LL.
         function()
            Snacks.picker()
         end,
         desc = "All",
      },
      {
         "<leader>fb", -- [f]ind [b]uffers.
         function()
            Snacks.picker.buffers()
         end,
         desc = "Buffers",
      },
      {
         "<leader>ff", -- [f]ind [f]iles.
         function()
            Snacks.picker.files()
         end,
         desc = "Files",
      },
      {
         "<leader>fg", -- [f]ind [g]it files.
         function()
            Snacks.picker.git_files()
         end,
         desc = "Git files",
      },
      {
         "<leader>fp", -- [f]ind [p]rojects.
         function()
            Snacks.picker.projects()
         end,
         desc = "Projects",
      },
      {
         "<leader>fr", -- [f]ind [r]ecent.
         function()
            Snacks.picker.recent()
         end,
         desc = "Recent",
      },
      -- Lazygit.
      {
         "<leader>G", -- Lazy[G]it.
         function()
            Snacks.lazygit()
         end,
         desc = "LazyGit",
      },
      -- Notifications.
      {
         "<leader>n", -- [n]otifications.
         function()
            Snacks.notifier.show_history()
         end,
         desc = "Notification history",
      },
      {
         "<leader>N", -- [N]otifications.
         function()
            Snacks.picker.notifications()
         end,
         desc = "Notification search",
      },
      -- Grep.
      {
         "<leader>sb", -- [s]earch [b]uffers.
         function()
            Snacks.picker.grep_buffers()
         end,
         desc = "Search buffers",
      },
      {
         "<leader>sf", -- [s]earch [f]iles.
         function()
            Snacks.picker.grep()
         end,
         desc = "Search files",
      },
      {
         "<leader>sg", -- [s]earch [g]it files.
         function()
            Snacks.picker.git_grep()
         end,
         desc = "Search git files",
      },
      -- Terminal.
      {
         "<leader>t", -- [t]erminal.
         function()
            Snacks.terminal()
         end,
         desc = "Terminal",
      },
   },
   specs = require("config.clue").add({
      { mode = { "n" }, keys = "<Leader>b", desc = "+Buffer" },
      { mode = { "n" }, keys = "<Leader>f", desc = "+Find" },
      { mode = { "n" }, keys = "<Leader>s", desc = "+Grep" },
   }),
   lazy = false,
   priority = 1000,
   ---@type snacks.Config
   opts = {
      explorer = {},
      indent = {
         indent = {
            -- The default is too bold.
            hl = "LineNr",
         },
         scope = {
            -- The default is a distracting bright red.
            hl = "SnacksIndent",
         },
      },
      input = {},
      lazygit = {
         config = {
            os = {
               edit = open_in_nvim("{{filename}}"),
               editAtLine = open_in_nvim("{{filename}}", "{{line}}"),
               openDirInEditor = open_in_nvim("{{dir}}"),
            },
         },
      },
      notifier = {},
      picker = {
         sources = {
            explorer = {
               -- This disables the title.
               -- `bufferline.nvim` sets a title on the winbar.
               title = "",
            },
            select = {
               win = {
                  input = {
                     keys = {
                        ["<C-y>"] = { "confirm", mode = { "n", "i" } },
                     },
                  },
                  list = {
                     keys = {
                        ["<C-y>"] = "confirm",
                     },
                  },
               },
            },
         },
      },
      quickfile = {},
      scroll = {},
      terminal = {},
      -- Styles.
      styles = {
         terminal = {
            wo = {
               -- Disable the terminal title, which shows the path to the shell.
               winbar = "",
               -- This makes the terminal background follow the editor's colorscheme.
               winhighlight = "Normal:Normal,NormalNC:NormalNC",
            },
         },
      },
   },
}
