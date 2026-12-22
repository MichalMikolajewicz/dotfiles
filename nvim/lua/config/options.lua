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

-- No plugin here is a remote plugin (everything is Lua), so the node/perl/python/ruby hosts are
-- never used. Disabling them skips the host lookup and the :checkhealth warnings on machines that
-- don't have the `neovim` package for each language. Delete a line if a plugin ever needs one.
for _, provider in ipairs({ "node", "perl", "python3", "ruby" }) do
  vim.g["loaded_" .. provider .. "_provider"] = 0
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

-- Always sync the unnamed register with the system clipboard, so plain y/d/p behave like
-- "+y/"+p — reliable copy-paste across nvim instances (tmux panes/windows, tabs) without
-- remembering the "+ prefix. LazyVim's own default already does this UNLESS SSH_CONNECTION
-- is set (it leaves clipboard off over SSH so OSC52, wired up in autocmds.lua, is the only
-- path). This overrides that unconditionally — same behavior locally and over SSH/devpod.
-- Note: LazyVim defers actually applying `clipboard` until the VeryLazy autocmd (pbcopy/xsel
-- detection is slow enough to matter at startup), so `:set clipboard?` briefly reads empty
-- right after launch and flips to unnamedplus a moment later — expected, not a bug.
vim.opt.clipboard = "unnamedplus"

-- ── Clipboard provider for Linux / devpod (no X11/Wayland, usually over SSH) ─────────
-- macOS keeps the auto-detected pbcopy provider. Elsewhere, pick explicitly instead of
-- relying on auto-detection:
--   * inside tmux → the tmux paste buffer. Every nvim in the tmux server (any window, any
--     session) reads and writes the same buffer, so `yy` in one and `p` in another just works.
--     It's also the buffer tmux copy-mode `y` writes and `prefix ]` pastes — so text yanked in
--     nvim pastes straight into a Claude/agent pane, and vice versa. `load-buffer -w` (tmux ≥
--     3.2) additionally forwards it to the local OS clipboard via OSC52 (set-clipboard on).
--   * no tmux → OSC52 for copy (reaches the local clipboard) plus a shared file in
--     stdpath("state"), so separate nvim processes on the same host can still paste from each
--     other. OSC52 *read* is deliberately never used: most terminals block or prompt on it and
--     nvim stalls waiting for the reply. Paste from the local OS → use the terminal's Cmd+V.
if vim.fn.has("mac") == 0 then
  local function split_lines(text)
    return vim.split(text, "\n", { plain = true })
  end

  local shared_file = vim.fn.stdpath("state") .. "/clipboard.json"
  local function file_copy(lines, regtype)
    pcall(vim.fn.writefile, { vim.json.encode({ lines = lines, regtype = regtype }) }, shared_file)
  end
  local function file_paste()
    local ok, data = pcall(function()
      return vim.json.decode(table.concat(vim.fn.readfile(shared_file), "\n"))
    end)
    if ok and type(data) == "table" and data.lines then
      return { data.lines, data.regtype or "v" }
    end
    return { {}, "v" }
  end

  -- Performance: zero startup cost (no process spawned here; nvim loads the provider on first
  -- use). Copy is fire-and-forget (async spawn, never blocks the keystroke — matters because
  -- with unnamedplus every d/x/c copies too). Only `p` waits, on one short tmux call.
  if vim.env.TMUX then
    -- `-w` (forward to the OS clipboard) needs tmux ≥ 3.2. Instead of probing `tmux -V` at
    -- startup, try it and drop the flag for the rest of the session if tmux rejects it.
    local load_cmd = { "tmux", "load-buffer", "-w", "-" }
    local function copy(lines, regtype)
      local text = table.concat(lines, "\n") .. (regtype == "V" and "\n" or "")
      vim.system(load_cmd, { stdin = text }, function(res)
        if res.code ~= 0 and #load_cmd == 4 then
          load_cmd = { "tmux", "load-buffer", "-" }
          vim.system(load_cmd, { stdin = text })
        end
      end)
    end
    local function paste()
      local res = vim.system({ "tmux", "save-buffer", "-" }, { text = true }):wait(1000)
      if res.code ~= 0 then
        return { {}, "v" } -- nothing yanked yet on this tmux server ("no buffers")
      end
      -- Text ending in a newline was yanked linewise (yy, or tmux copy of whole lines): return
      -- an explicit "V" so `p` puts it on its own line without an extra blank one.
      local lines = split_lines(res.stdout)
      if #lines > 1 and lines[#lines] == "" then
        table.remove(lines)
        return { lines, "V" }
      end
      return { lines, "v" }
    end
    vim.g.clipboard = {
      name = "tmux-shared",
      copy = { ["+"] = copy, ["*"] = copy },
      paste = { ["+"] = paste, ["*"] = paste },
      cache_enabled = 0,
    }
  else
    local ok, osc52 = pcall(require, "vim.ui.clipboard.osc52")
    local function copy_for(reg)
      local osc = ok and osc52.copy(reg) or nil
      return function(lines, regtype)
        file_copy(lines, regtype)
        if osc then
          pcall(osc, lines)
        end
      end
    end
    vim.g.clipboard = {
      name = "osc52-shared-file",
      copy = { ["+"] = copy_for("+"), ["*"] = copy_for("*") },
      paste = { ["+"] = file_paste, ["*"] = file_paste },
      cache_enabled = 0,
    }
  end
end

-- No swap files. In a parallel-editing workflow (nvim + VS Code/Copilot) vim's .swp
-- "crash recovery" only ever surfaces as false-alarm "Swap file already exists / another
-- program is using it" prompts — from stale .swp left by killed nvim sessions, or from
-- VS Code's Neovim/vim extension writing its own .swp on the same file. Git is the real
-- safety net, and LazyVim already sets undofile=true for cross-session undo. swapfile=false
-- kills every swap prompt. (backup is already off; writebackup is a harmless temp file that's
-- auto-deleted after each write.)
vim.opt.swapfile = false
