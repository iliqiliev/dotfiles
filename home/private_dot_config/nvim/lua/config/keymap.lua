vim.keymap.set("n", "<Leader>l", "<Cmd>Lazy<CR>", { desc = "Lazy.nvim" })
vim.keymap.set("n", "<Leader>q", "<Cmd>quit<CR>", { desc = "Quit" })
vim.keymap.set("n", "<Leader>Q", "<Cmd>quitall<CR>", { desc = "Quit all" })
vim.keymap.set("n", "<Leader>w", "<Cmd>update<CR>", { desc = "Write if modified" })

-- `d` discards, `x` cuts.
-- `_` is the blackhole register that swallows the contents.
vim.keymap.set("n", "d", [["_d]], { desc = "Discard" })
vim.keymap.set("n", "D", [["_D]], { desc = "Discard to end of line" })
vim.keymap.set("x", "d", [["_d]], { desc = "Discard selection" })
vim.keymap.set("x", "D", [["_D]], { desc = "Discard lines" })
