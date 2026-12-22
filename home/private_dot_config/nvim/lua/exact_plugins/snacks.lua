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
      table.insert(commands, nvim .. ' --remote-send ":' .. line .. '<CR>"')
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
         "<Leader>:",
         function()
            Snacks.picker.command_history()
         end,
         desc = "Command History",
      },
      {
         "<Leader>?",
         function()
            Snacks.picker.keymaps({ global = false })
         end,
         desc = "Keymaps (current buffer)",
      },
      -- Buffers.
      {
         "<Leader>bd", -- [b]uffer [d]elete.
         function()
            Snacks.bufdelete()
         end,
         desc = "Close",
      },
      {
         "<Leader>bD", -- [b]uffer [D]elete.
         "<Cmd>bdelete<CR>",
         desc = "Close (Discard layout)",
      },
      -- Explorer.
      {
         "<Leader>e", -- [e]xplorer.
         function()
            Snacks.explorer()
         end,
         desc = "Explorer",
      },
      -- Find.
      {
         "<Leader>fA", -- [f]ind [A]LL.
         function()
            Snacks.picker()
         end,
         desc = "All",
      },
      {
         "<Leader>fb", -- [f]ind [b]uffers.
         function()
            Snacks.picker.buffers()
         end,
         desc = "Buffers",
      },
      {
         "<Leader>ff", -- [f]ind [f]iles.
         function()
            Snacks.picker.files()
         end,
         desc = "Files",
      },
      {
         "<Leader>fg", -- [f]ind [g]it files.
         function()
            Snacks.picker.git_files()
         end,
         desc = "Git files",
      },
      {
         "<Leader>fp", -- [f]ind [p]rojects.
         function()
            Snacks.picker.projects()
         end,
         desc = "Projects",
      },
      {
         "<Leader>fr", -- [f]ind [r]ecent.
         function()
            Snacks.picker.recent()
         end,
         desc = "Recent",
      },
      -- Lazygit.
      {
         "<Leader>G", -- Lazy[G]it.
         function()
            Snacks.lazygit()
         end,
         desc = "LazyGit",
      },
      -- Notifications.
      {
         "<Leader>n", -- [n]otifications.
         function()
            Snacks.notifier.show_history()
         end,
         desc = "Notification history",
      },
      {
         "<Leader>N", -- [N]otifications.
         function()
            Snacks.picker.notifications()
         end,
         desc = "Notification search",
      },
      -- Grep.
      {
         "<Leader>sb", -- [s]earch [b]uffers.
         function()
            Snacks.picker.grep_buffers()
         end,
         desc = "Search buffers",
      },
      {
         "<Leader>sf", -- [s]earch [f]iles.
         function()
            Snacks.picker.grep()
         end,
         desc = "Search files",
      },
      {
         "<Leader>sg", -- [s]earch [g]it files.
         function()
            Snacks.picker.git_grep()
         end,
         desc = "Search git files",
      },
      -- Terminal.
      {
         "<Leader>t", -- [t]erminal.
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
      win = {
         wo = {
            -- Use the colorscheme's colors instead of `snacks.nvim`'s.
            winhighlight = "Normal:Normal",
         },
      },
      -- Styles.
      styles = {
         lazygit = {
            -- Show the LazyGit window in fullscreen.
            height = 0,
            width = 0,
            wo = {
               winbar = "%= Neovim ·  LazyGit%=",
            },
         },
         terminal = {
            wo = {
               -- Hide the title bar of split terminals.
               winbar = "",
            },
         },
      },
   },
}
