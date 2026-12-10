--- A `mini.clue` clue, see `:help MiniClue.config`.
---@class config.clue.Clue
---@field mode string|string[] Mode short-names, as in `nvim_set_keymap()`.
---@field keys string Key combination, e.g. `<Leader>b`.
---@field desc? string|(fun(): string) Description shown in the clue window.
---@field postkeys? string Keys emulated after `keys`, for submodes.

local M = {}

--- Add clues to `mini.clue`.
---@param clues config.clue.Clue[]
---@return LazyPluginSpec[]
function M.add(clues)
   ---@type LazyPluginSpec
   local spec = {
      "https://github.com/nvim-mini/mini.clue",
      optional = true,
      opts = function(_, opts)
         opts.clues = vim.list_extend(opts.clues or {}, clues)
      end,
   }

   -- `Lazy` expects a table.
   return { spec }
end

return M
