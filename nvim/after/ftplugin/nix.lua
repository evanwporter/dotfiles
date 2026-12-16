local git_root = vim.fs.root(0, ".git")
local indent = git_root and vim.fs.basename(git_root) == "nixpkgs" and 2 or 4

vim.bo.shiftwidth = indent
vim.bo.softtabstop = indent
vim.bo.tabstop = indent
vim.bo.expandtab = true
