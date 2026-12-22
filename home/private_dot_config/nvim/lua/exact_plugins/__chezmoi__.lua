-- Plugins of the `chezmoi` source's `.lazy.lua`.
-- `cond = false` keeps them from being installed automatically,
-- but keeps them from being cleaned.

---@type LazySpec
return {
   { "https://github.com/DrKJeff16/wezterm-types", cond = false },
   { "https://github.com/dpezto/chezmoi-template.nvim", cond = false },
}
