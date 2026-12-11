-- Disable Python's built-in jumps (e.g. `]]`, `]m`),
-- `nvim-treesitter-textobjects` replaces them.
vim.g.no_python_maps = 1

-- Disable auto-wrapping of code.
vim.opt_local.formatoptions:remove("t")

-- Match `Ruff`'s `line-length`, `.editorconfig` overrides it.
local fallback_textwidth = 88
---@type integer?
local textwidth

if vim.fn.executable("ruff") == 1 then
   local cmd = { "ruff", "check", "--show-settings", vim.api.nvim_buf_get_name(0) }
   local settings = vim.system(cmd):wait().stdout or ""
   textwidth = tonumber(settings:match("line_width = (%d+)"))
end

vim.bo.textwidth = textwidth or fallback_textwidth
