# dotfiles

Personal configuration files: Neovim (LazyVim), zsh, tmux, Ghostty, lazygit, git.

Built to survive locked-down environments as well as a local Mac — tarball fallbacks when
`git clone` is blocked, OSC52 clipboard instead of `pbcopy`/`xclip`, hex colours instead of
terminfo negotiation, and every optional tool guarded behind `command -v` so a bare devpod
still gets a working shell and editor.

## Requirements

- [Neovim](https://neovim.io/) >= 0.11.2 — `install.sh` installs or upgrades it to the newest
  release (Homebrew on macOS, a release tarball in `~/.local` on Linux)
- [ripgrep](https://github.com/BurntSushi/ripgrep) — live grep backend for fzf-lua
- [fd](https://github.com/sharkdp/fd) — optional; faster file finding for fzf-lua, and
  powers `Ctrl-T`/`Alt-C` in the shell when present
- [tmux](https://github.com/tmux/tmux) >= 3.2 — splits, popups, seamless `<C-h/j/k/l>`
- git

Optional, and `install.sh` installs them for you: Homebrew on macOS, and on **Linux** a
prebuilt release binary into `~/.local/bin` — no sudo, no package manager — falling back to
a `cargo` / `go` build when there's no asset for the architecture. If neither route works it
logs a warning and carries on, so a locked-down devpod just ends up without the tool:

| Tool | What it enables |
|------|-----------------|
| [fnm](https://github.com/Schniz/fnm) | per-project Node versions (`.nvmrc` / `.node-version` / `engines.node`) |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | frecency jumping, wired into `cd` itself; also the directory source for sesh |
| [jless](https://github.com/PaulJuliusMartinez/jless) | pager for JSON — `... \| jless`, collapse/expand, `/` search, vim motions |
| [yazi](https://github.com/sxyazi/yazi) | terminal file manager on `y` (with poppler + sevenzip for previews) |
| [sesh](https://github.com/joshmedeski/sesh) | tmux session picker on `prefix + s` |
| [lazygit](https://github.com/jesseduffield/lazygit) | `<leader>gg` (nvim) or `prefix + g` (tmux popup) |
| [k9s](https://github.com/derailed/k9s) | `<leader>9` (nvim floating terminal) |
| imagemagick + mermaid-cli | `Snacks.image` rendering of non-PNG images and Mermaid diagrams |

C# profile additionally requires the [.NET SDK](https://dotnet.microsoft.com/download).

## Install

```bash
git clone <repo-url> ~/.config/dotfiles
cd ~/.config/dotfiles
bash install.sh [profile]
```

Optional steps never abort the install; anything skipped or failed is listed in a summary at the
end.

`install.sh` is idempotent — re-run it any time. Anything already in the way of a symlink is
moved to `<dest>.bak.<timestamp>` first, and already-correct links are left alone.

If `git clone` is blocked (some proxies/devpods allow plain HTTPS but not git's smart-http
protocol), grab a tarball instead — no `.git`, so `git pull` won't work later, but it's
enough to run `install.sh`:

```bash
curl -fsSL https://codeload.github.com/MichalMikolajewicz/dotfiles/tar.gz/HEAD -o /tmp/dotfiles.tar.gz
mkdir -p ~/.config/dotfiles && tar -xzf /tmp/dotfiles.tar.gz -C ~/.config/dotfiles --strip-components=1
cd ~/.config/dotfiles
bash install.sh [profile]
```

Available profiles:

| Profile | Description |
|---------|-------------|
| `full` (default) | C# / .NET tooling enabled |
| `csharp` | same as `full` (C# / .NET) |

### Secrets

API keys are **not** in this repo. `zsh/zshrc` sources `~/.config/secrets.env` if it exists:

```bash
install -m 600 /dev/null ~/.config/secrets.env
$EDITOR ~/.config/secrets.env      # export FOO_API_KEY=...
```

Keep it mode `600` and never commit it.

## Structure

```
dotfiles/
├── nvim/                    symlinked to ~/.config/nvim
│   ├── lazyvim.json         which LazyVim extras are enabled
│   ├── lsp/easy_dotnet.lua  nvim 0.11-style Roslyn settings (inlay hints, code lens)
│   └── lua/
│       ├── config/
│       │   ├── options.lua  format-on-save policy, root_spec, colorcolumn
│       │   ├── autocmds.lua indent fallback, OSC52 yank, autoread checktime
│       │   └── profile.lua  reads ~/.config/nvim/.profile
│       └── plugins/
│           ├── colorscheme.lua   gruvbox-material (matches Ghostty + tmux)
│           ├── lsp.lua           diagnostics, inlay hints, server enable/disable
│           ├── blink.lua         completion — always loaded
│           ├── typescript.lua    plain-English TS error translation
│           ├── package-info.lua  npm dep versions inline in package.json
│           ├── test.lua          neotest (Vitest)
│           ├── dap.lua           debugger UI + keys
│           ├── goto-preview.lua  peek definitions in a float
│           ├── noice.lua         cmdline/hover UI
│           ├── tmux.lua          seamless <C-h/j/k/l> w/ tmux + k9s terminal
│           └── csharp.lua        C#/.NET (easy-dotnet) — csharp + full profiles
├── zsh/zshrc                symlinked to ~/.zshrc
├── git/config               symlinked to ~/.config/git/config (conventions only)
├── tmux/
│   ├── tmux.conf            symlinked dir → ~/.config/tmux
│   └── plugins/             TPM-managed (gitignored)
├── ghostty/config           symlinked to ~/.config/ghostty
├── lazygit/config.yml       symlinked (platform-dependent path)
├── docs/
│   ├── nvim-skills.md       personal cheat-sheet
│   └── yazi-skills.md       yazi's default keymap, grouped by task
└── install.sh
```

### What is deliberately *not* here

- **git identity.** Git reads `~/.config/git/config` first and `~/.gitconfig` second, later
  wins — so `user.name` / `user.email` stay machine-local in `~/.gitconfig` while portable
  conventions live in `git/config`.
- **Secrets.** See above.
- **`~/.config/git/ignore`** (global excludes) — git picks it up on its own.

## zsh

`zsh/zshrc` covers PATH (dotnet, netcoredbg, Antigravity, uv), history (100k entries, shared
between panes), fzf keybindings (`Ctrl-R` history, `Ctrl-T` files, `Alt-C` cd), zoxide, yazi,
and fnm. Every block is guarded, so it loads clean on a machine with none of it installed.

| Command | What it does |
|---------|--------------|
| `cd <fragment>` | zoxide owns `cd` (`--cmd cd`): a real path behaves normally, anything else jumps to the highest-ranked directory matching it. `cdi` picks from a list; `z` / `zi` are aliases for the two. The cost of the takeover: a mistyped bare name jumps somewhere instead of erroring. |
| `y` | yazi, wrapped so the shell follows you out — quit with `q` and you land in the directory you were browsing, `Q` leaves the shell where it was. |

### Node versions

fnm switches Node on `cd` using `.nvmrc` / `.node-version`, searching **upwards** so a
monorepo's root version file applies inside every package. `engines.node` in `package.json`
is the fallback.

The `default` alias points at `system`, so the baseline `node` outside any project is
whatever the OS provides — fnm is purely additive. That alias is required, not cosmetic:
without it fnm errors and interactively prompts every time you `cd` out of a pinned
directory. `install.sh` sets it up.

> `fnm install --lts` aliases the new version to `default` when it's the first one
> installed, silently changing your baseline. `fnm alias system default` undoes it.

corepack is not configured — it was unbundled from Node, and pnpm >= 9 reads the
`packageManager` field itself.

## tmux

`install.sh` fetches the plugins (TPM + everything declared in `tmux.conf`), so the gruvbox
status bar and seamless `<C-h/j/k/l>` work on first launch. Update later with `prefix + U`.

| Key | Action |
|-----|--------|
| `prefix + s` | sesh picker — running sessions **and** zoxide dirs, creates on demand |
| `prefix + S` | built-in `choose-tree` session list |
| `prefix + g` | lazygit in a popup (closes with lazygit) |
| `prefix + G` | lazygit in a full window (survives switching away) |
| `prefix + r` | reload config |
| `prefix + H/J/K/L` | resize pane (repeatable) |
| `prefix + \| ` or `%` | horizontal split in current dir |
| `prefix + "` | vertical split in current dir |

Sessions survive reboots via tmux-resurrect + tmux-continuum (autosave every 15 min,
restore on server start). `prefix + C-s` / `prefix + C-r` save and restore manually.

`prefix + s` rather than the `M-s` the sesh docs suggest: Ghostty leaves
`macos-option-as-alt` off, so an `M-` binding would work over SSH but silently do nothing
locally.

## Adding a new tool

1. Move its config into `~/.config/dotfiles/<name>/`
2. Add a `link` line to `install.sh`
