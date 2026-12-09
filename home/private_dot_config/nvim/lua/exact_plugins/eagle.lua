--- List the current buffer's LSP servers that provide hover info.
---@return string[] names Server names.
local function hover_servers()
   local clients = vim.lsp.get_clients({ bufnr = 0, method = "textDocument/hover" })
   local names = {}
   for _, client in ipairs(clients) do
      table.insert(names, client.name)
   end
   return names
end

--- Notify when `eagle` has nothing to show, since it then opens nothing.
local function notify_when_empty()
   local util = require("eagle.util")
   local load_lsp_info = util.load_lsp_info

   ---@diagnostic disable-next-line: duplicate-set-field
   util.load_lsp_info = function(keyboard_event, callback)
      load_lsp_info(keyboard_event, function()
         if #util.diagnostic_messages == 0 and #util.lsp_info == 0 then
            local servers = hover_servers()
            if #servers == 0 then
               vim.notify("No LSP with hover support attached.")
            else
               vim.notify("No LSP info from " .. table.concat(servers, ", ") .. ".")
            end
         end
         callback()
      end)
   end
end

---@type LazyPluginSpec
return {
   "https://github.com/soulis-1256/eagle.nvim",
   cmd = { "EagleWin", "EagleWinToggleHeaders" },
   keys = {
      { "K", "<cmd>EagleWin<cr>", desc = "Hover" },
   },
   config = function(_, opts)
      require("eagle").setup(opts)
      notify_when_empty()
   end,
   opts = {
      -- Show the cursor line unconcealed in visual mode. Default is `"nv"`.
      concealcursor = "n",
      keyboard_mode = true,
      mouse_mode = false,
   },
}
