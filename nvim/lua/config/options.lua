-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- ~/.dotnet/tools must be in PATH for easy-dotnet's embedded Roslyn server.
-- /etc/paths.d on macOS adds it with a literal ~ that Neovim never expands;
-- Linux .profile-based additions don't reach non-interactive shells either.
-- Fixing it here makes the config self-contained on any OS / shell.
local dotnet_tools = vim.env.HOME .. "/.dotnet/tools"
if vim.fn.isdirectory(dotnet_tools) == 1 and not vim.env.PATH:find(dotnet_tools, 1, true) then
  vim.env.PATH = dotnet_tools .. ":" .. vim.env.PATH
end

-- Move the line-length guide out from the cramped 80-column convention.
vim.opt.colorcolumn = "160"

-- Put the git root ahead of the LSP root when resolving "the project".
-- LazyVim's default is { "lsp", { ".git", "lua" }, "cwd" }, and in a pnpm/npm workspace the
-- LSP root is the *package* (vtsls roots on the nearest package.json/tsconfig.json). That is
-- correct for the language server — one server per package is what you want — but it also
-- scoped <leader>ff / <leader>sg to the current package, so a file in a sibling package was
-- simply unfindable. Git root makes the whole monorepo searchable.
-- The narrow variants are still one shift away: <leader>fF (files, cwd) and <leader>sG
-- (grep, cwd). Revert by deleting this line if per-package scoping is preferred.
vim.g.root_spec = { { ".git" }, "lsp", "cwd" }

-- Format-on-save is ON (LazyVim default), but prettier only runs in projects that
-- committed a prettier config (.prettierrc, prettier key in package.json, ...). That is the
-- distinction that used to be missing: blanket-off meant repos whose team already agreed on
-- a format never got it, while blanket-on reflowed unrelated repos to prettier's defaults.
-- `needs_config` makes conform's prettier entry conditional on that config existing, so a
-- repo without one is left completely untouched on save.
-- Escape hatches unchanged: <leader>uF per-buffer, <leader>uf global, <leader>cf format now.
vim.g.lazyvim_prettier_needs_config = true

-- No swap files. In a parallel-editing workflow (nvim + VS Code/Copilot) vim's .swp
-- "crash recovery" only ever surfaces as false-alarm "Swap file already exists / another
-- program is using it" prompts — from stale .swp left by killed nvim sessions, or from
-- VS Code's Neovim/vim extension writing its own .swp on the same file. Git is the real
-- safety net, and LazyVim already sets undofile=true for cross-session undo. swapfile=false
-- kills every swap prompt. (backup is already off; writebackup is a harmless temp file that's
-- auto-deleted after each write.)
vim.opt.swapfile = false
