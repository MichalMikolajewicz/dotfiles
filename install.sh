#!/bin/bash
set -e

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
PROFILE="${1:-full}"
VALID_PROFILES="full csharp"

# Optional steps never abort the run. They report through warn(), which prints the message as it
# happens and repeats it in the summary at the end, so it isn't lost in brew/curl output.
WARNINGS=()
warn() {
  echo "warn    $1"
  WARNINGS+=("$1")
}

# validate prerequisites (neovim is installed or upgraded further down, by ensure_neovim)
if ! command -v git &>/dev/null; then
  echo "error: git is not installed (needed to fetch tmux plugins)"
  exit 1
fi

# validate profile
if ! echo "$VALID_PROFILES" | grep -qw "$PROFILE"; then
  echo "error: unknown profile '$PROFILE'"
  echo "valid profiles: $VALID_PROFILES"
  exit 1
fi

# Symlink src -> dest. Anything already at dest (real dir/file, or a wrong/broken
# symlink) is moved aside to dest.bak.<timestamp> first, so re-running overrides
# cleanly with no manual cleanup. Already-correct links are left untouched.
link() {
  local src="$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"

  # already pointing at our config? nothing to do
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok      $dest -> $src"
    return 0
  fi

  # back up whatever is in the way
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local backup="${dest}.bak.$(date +%Y%m%d-%H%M%S)"
    mv "$dest" "$backup"
    echo "backup  $dest -> $backup"
  fi

  ln -s "$src" "$dest"
  echo "linked  $dest -> $src"
}

link "$DOTFILES/nvim" "$HOME/.config/nvim"
link "$DOTFILES/tmux" "$HOME/.config/tmux"
link "$DOTFILES/ghostty" "$HOME/.config/ghostty"
link "$DOTFILES/zsh/zshrc" "$HOME/.zshrc"

# git: conventions here, identity NOT here. Git reads $XDG_CONFIG_HOME/git/config first
# and ~/.gitconfig second, and the later file wins on conflicts — so ~/.gitconfig stays
# machine-local for user.name/user.email while the shared settings live in the repo.
link "$DOTFILES/git/config" "$HOME/.config/git/config"

# lazygit config path isn't XDG-consistent across platforms
if [ "$(uname)" = "Darwin" ]; then
  link "$DOTFILES/lazygit/config.yml" "$HOME/Library/Application Support/lazygit/config.yml"
else
  link "$DOTFILES/lazygit/config.yml" "$HOME/.config/lazygit/config.yml"
fi

echo "$PROFILE" > "$HOME/.config/nvim/.profile"
echo "profile: $PROFILE"

# Fetch tmux plugins (TPM + every @plugin in tmux.conf).
#
# plugins/ is gitignored, so a fresh checkout has none — and without
# vim-tmux-navigator the seamless <C-h/j/k/l> between nvim and tmux never works,
# and the gruvbox status bar never renders. Cloning them here makes the
# install truly one-shot. Idempotent: existing dirs are skipped, so re-runs are
# cheap. Prefers git; falls back to a plain tarball download (curl + tar) if
# git's smart-http protocol is blocked but HTTPS downloads aren't. tmux itself
# does not have to be installed yet.
bootstrap_tmux_plugins() {
  local plugdir="$HOME/.config/tmux/plugins"
  local conf="$HOME/.config/tmux/tmux.conf"
  mkdir -p "$plugdir"

  # Some networks (corporate proxies, locked-down devpods) block git's
  # smart-http protocol but allow plain HTTPS downloads. Fall back to grabbing
  # a tarball of the default branch via codeload — same content, no git needed.
  # Downside: no `.git`, so `prefix + U` can't update this plugin until a real
  # `git clone` succeeds (delete the dir and re-run install.sh once it does).
  fetch_tarball() { # repo (owner/name)  destdir
    local tmp
    tmp="$(mktemp -d)" || return 1
    if curl -fsSL "https://codeload.github.com/$1/tar.gz/HEAD" -o "$tmp/repo.tar.gz" \
       && mkdir -p "$2" \
       && tar -xzf "$tmp/repo.tar.gz" -C "$2" --strip-components=1; then
      rm -rf "$tmp"
      return 0
    fi
    rm -rf "$tmp" "$2"
    return 1
  }

  clone() { # repo (https URL)  destdir  name
    if [ -d "$2/.git" ] || [ -d "$2" ]; then
      echo "exists  tmux/$3"
    elif git clone --quiet --depth 1 "$1" "$2" 2>/dev/null; then
      echo "fetched tmux/$3"
    elif fetch_tarball "${1#https://github.com/}" "$2"; then
      echo "fetched tmux/$3 (tarball fallback, git blocked)"
    else
      warn "failed to fetch $1 (tmux plugins incomplete)"
    fi
  }

  # TPM first so `prefix + I/U` (install/update) keeps working afterwards.
  clone https://github.com/tmux-plugins/tpm "$plugdir/tpm" tpm

  # then every declared plugin (TPM is handled above, skip the self-reference)
  while IFS= read -r repo; do
    [ "$repo" = "tmux-plugins/tpm" ] && continue
    name="${repo##*/}"
    clone "https://github.com/$repo" "$plugdir/$name" "$name"
  done < <(grep -oE "@plugin ['\"][^'\"]+['\"]" "$conf" \
    | sed -E "s/@plugin ['\"]([^'\"]+)['\"].*/\1/" \
    | sort -u)
}
bootstrap_tmux_plugins

# Check / install optional system tools used by Snacks.image.
#   imagemagick – converts non-PNG images (magick / convert)
#   mermaid     – renders Mermaid diagrams (mmdc)
#
# On macOS with Homebrew we install automatically if missing.
# On other platforms we just warn; install manually:
#   imagemagick: apt install imagemagick | pacman -S imagemagick | dnf install imagemagick
#   mmdc:        npm install -g @mermaid-js/mermaid-cli
check_image_tools() {
  local need_magick=0 need_mmdc=0
  command -v magick  &>/dev/null || command -v convert &>/dev/null || need_magick=1
  command -v mmdc    &>/dev/null                                    || need_mmdc=1

  if [ "$need_magick" -eq 0 ] && [ "$need_mmdc" -eq 0 ]; then
    echo "ok      imagemagick + mmdc already present"
    return 0
  fi

  # Every branch ends in `|| true`: these tools are optional garnish for Snacks.image, and
  # `set -e` at the top of this script means a failed `brew install` — or merely a `[ ]` test
  # returning 1 as the function's last statement — would abort the whole install. That is how
  # the old `brew install mermaid` (wrong formula name; it is mermaid-cli) killed the run
  # before check_shell_tools ever executed.
  if [ "$(uname)" = "Darwin" ] && command -v brew &>/dev/null; then
    if [ "$need_magick" -eq 1 ]; then
      brew install imagemagick && echo "installed imagemagick" || warn "imagemagick install failed"
    fi
    if [ "$need_mmdc" -eq 1 ]; then
      brew install mermaid-cli && echo "installed mermaid-cli (mmdc)" || warn "mermaid-cli install failed"
    fi
  else
    [ "$need_magick" -eq 1 ] && warn "imagemagick not found – install it for Snacks.image (non-PNG support)"
    [ "$need_mmdc"   -eq 1 ] && warn "mmdc not found – install @mermaid-js/mermaid-cli for Mermaid diagram rendering"
  fi
  return 0
}
check_image_tools

# ---------------------------------------------------------------------------------------
# Best-effort installer for the optional tools below.
#
# macOS has Homebrew and that is the end of it. Linux — the devpods — has neither brew nor,
# usually, sudo, so the fallback chain is: prebuilt release binary into ~/.local/bin (which
# zsh/zshrc already puts on PATH), then a source build if the toolchain happens to be there,
# then a logged warning. NOTHING in this section may be fatal: no sudo, no package manager,
# no `exit`. Every one of these tools is guarded by `command -v` at its use site, so the
# worst case is a devpod without them, not a broken shell.

# Resolve a repo's newest release tag WITHOUT api.github.com, which some proxies block even
# when github.com downloads are allowed: /releases/latest is a redirect to /releases/tag/<tag>,
# so the URL curl ends up at carries the version. Needed for projects that bake the version
# into the asset filename (jless, zoxide); the others just use /latest/download directly.
latest_tag() { # owner/repo
  local url
  url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest" 2>/dev/null)" || return 1
  case "$url" in
  */tag/*) echo "${url##*/tag/}" ;;
  *) return 1 ;;
  esac
}

# tar for .tar.gz; unzip for .zip, falling back to python3's zipfile module because a
# locked-down box often has python but no unzip. python3 does NOT restore the executable
# bit, which is why the caller uses `install -m 755` rather than a plain copy.
extract_archive() { # archive  destdir
  mkdir -p "$2" || return 1
  case "$1" in
  *.tar.gz | *.tgz) tar -xzf "$1" -C "$2" ;;
  *.zip)
    if command -v unzip &>/dev/null; then
      unzip -q -o "$1" -d "$2"
    elif command -v python3 &>/dev/null; then
      python3 -m zipfile -e "$1" "$2"
    else
      return 1
    fi
    ;;
  *) return 1 ;;
  esac
}

# Fetch a release archive and install the named binaries out of it into ~/.local/bin.
# Binaries are located by name anywhere inside the archive, which covers every layout in use
# here: a bare `jless`/`fnm` at the root, `sesh` next to a man page, `zoxide` beside its
# completions, yazi's <triple>/ directory holding both `yazi` and `ya`.
install_release_archive() { # url  binary [binary...]
  local url="$1"
  shift
  local tmp file found b installed=0
  tmp="$(mktemp -d)" || return 1
  file="$tmp/${url##*/}"
  if curl -fsSL "$url" -o "$file" && extract_archive "$file" "$tmp/x"; then
    mkdir -p "$HOME/.local/bin"
    for b in "$@"; do
      found="$(find "$tmp/x" -type f -name "$b" 2>/dev/null | head -1)" || true
      if [ -n "$found" ]; then
        if install -m 755 "$found" "$HOME/.local/bin/$b"; then
          installed=1
        fi
      fi
    done
  fi
  rm -rf "$tmp"
  [ "$installed" -eq 1 ]
}

# Per-tool knowledge: which Linux asset to grab, and how to build it if there isn't one.
# Returns 1 when neither route worked, so the caller can log it and carry on.
install_cli_tool() { # tool
  local arch tag ver url=""
  if [ "$(uname -s)" = "Linux" ]; then
    case "$(uname -m)" in
    x86_64 | amd64) arch=x86_64 ;;
    aarch64 | arm64) arch=aarch64 ;;
    *) arch="" ;; # 32-bit, riscv, ...: source build only
    esac

    case "$1" in
    jless)
      # The only Linux asset jless publishes is x86_64-gnu, and its name carries the tag.
      if [ "$arch" = "x86_64" ]; then
        tag="$(latest_tag PaulJuliusMartinez/jless)" || tag="v0.9.0"
        url="https://github.com/PaulJuliusMartinez/jless/releases/download/$tag/jless-$tag-x86_64-unknown-linux-gnu.zip"
      fi
      ;;
    yazi)
      # musl builds are statically linked, so the distro's glibc age is irrelevant.
      [ -n "$arch" ] && url="https://github.com/sxyazi/yazi/releases/latest/download/yazi-$arch-unknown-linux-musl.zip"
      ;;
    zoxide)
      if [ -n "$arch" ]; then
        tag="$(latest_tag ajeetdsouza/zoxide)" || tag="v0.10.0"
        ver="${tag#v}" # asset name uses the bare version, the path uses the v-prefixed tag
        url="https://github.com/ajeetdsouza/zoxide/releases/download/$tag/zoxide-$ver-$arch-unknown-linux-musl.tar.gz"
      fi
      ;;
    fnm)
      case "$arch" in
      x86_64) url="https://github.com/Schniz/fnm/releases/latest/download/fnm-linux.zip" ;;
      aarch64) url="https://github.com/Schniz/fnm/releases/latest/download/fnm-arm64.zip" ;;
      esac
      ;;
    sesh)
      case "$arch" in
      x86_64) url="https://github.com/joshmedeski/sesh/releases/latest/download/sesh_Linux_x86_64.tar.gz" ;;
      aarch64) url="https://github.com/joshmedeski/sesh/releases/latest/download/sesh_Linux_arm64.tar.gz" ;;
      esac
      ;;
    esac

    if [ -n "$url" ]; then
      # yazi ships a second binary, `ya`, its package manager — take both.
      if [ "$1" = "yazi" ]; then
        if install_release_archive "$url" yazi ya; then return 0; fi
      else
        if install_release_archive "$url" "$1"; then return 0; fi
      fi
    fi
  fi

  # No asset for this arch, or the download was blocked. Build it if a toolchain is around.
  if command -v cargo &>/dev/null; then
    case "$1" in
    jless | zoxide | fnm) if cargo install "$1"; then return 0; fi ;;
    yazi) if cargo install --locked yazi-fm yazi-cli; then return 0; fi ;;
    esac
  fi
  if [ "$1" = "sesh" ] && command -v go &>/dev/null; then
    if go install github.com/joshmedeski/sesh/v2@latest; then return 0; fi
  fi
  return 1
}

# Install each named tool the best way available, one warning line per tool that can't be.
install_or_warn() { # tool...
  local tool
  for tool in "$@"; do
    if install_cli_tool "$tool"; then
      echo "installed $tool"
    else
      warn "could not install $tool – no prebuilt binary for $(uname -s)/$(uname -m), no toolchain, or download blocked"
    fi
  done
}

# Install neovim, or upgrade it to the newest release. Old versions are removed only after the new
# one is in place; a failure never aborts the run and leaves what you have.
#   macOS – Homebrew, which cleans up the old version itself.
#   Linux – release tarball unpacked into ~/.local/opt and linked from ~/.local/bin, no sudo.
#           Official builds need a recent glibc; neovim/neovim-releases covers older distros
#           such as RHEL 8.
version_num() { # "0.13.0" or "v0.13.0" -> 13000
  local major minor patch
  IFS=. read -r major minor patch <<<"${1#v}"
  echo $((${major:-0} * 1000000 + ${minor:-0} * 1000 + ${patch%%[!0-9]*}))
}

nvim_version() { # [binary] -> "0.13.0", empty when it is missing or cannot run here
  "${1:-nvim}" --version 2>/dev/null | sed -n '1s/^NVIM v\([0-9][0-9.]*\).*/\1/p'
}

install_nvim_tarball() { # tag
  local arch repo tmp dir
  case "$(uname -m)" in
  x86_64 | amd64) arch=x86_64 ;;
  aarch64 | arm64) arch=arm64 ;;
  *) return 1 ;;
  esac
  dir="$HOME/.local/opt/nvim-$1"
  for repo in neovim/neovim neovim/neovim-releases; do
    tmp="$(mktemp -d)" || return 1
    if curl -fsSL "https://github.com/$repo/releases/download/$1/nvim-linux-$arch.tar.gz" -o "$tmp/nvim.tar.gz" \
      && mkdir -p "$tmp/x" \
      && tar -xzf "$tmp/nvim.tar.gz" -C "$tmp/x" --strip-components=1 \
      && [ -n "$(nvim_version "$tmp/x/bin/nvim")" ]; then # runs on this glibc?
      mkdir -p "$HOME/.local/opt" && rm -rf "$dir" && mv "$tmp/x" "$dir" || return 1
      rm -rf "$tmp"
      link "$dir/bin/nvim" "$HOME/.local/bin/nvim"
      local old # releases unpacked by earlier runs
      for old in "$HOME"/.local/opt/nvim-v*; do
        [ "$old" = "$dir" ] || rm -rf "$old"
      done
      return 0
    fi
    rm -rf "$tmp"
  done
  return 1
}

ensure_neovim() {
  local have latest
  # a copy installed by an earlier run counts even if this shell's PATH doesn't have it yet
  [ -x "$HOME/.local/bin/nvim" ] && export PATH="$HOME/.local/bin:$PATH"
  have="$(nvim_version)" || true
  latest="$(latest_tag neovim/neovim)" || latest="v0.13.0"

  if [ -n "$have" ] && [ "$(version_num "$have")" -ge "$(version_num "$latest")" ]; then
    echo "ok      neovim $have"
    return 0
  fi

  if [ "$(uname)" = "Darwin" ] && command -v brew &>/dev/null; then
    if brew list --versions neovim &>/dev/null; then
      brew upgrade neovim || warn "neovim upgrade failed"
    elif [ -z "$have" ]; then
      brew install neovim || warn "neovim install failed"
    else
      warn "neovim $have was not installed by Homebrew – upgrade it to $latest yourself"
    fi
  elif [ "$(uname)" = "Linux" ] && install_nvim_tarball "$latest"; then
    export PATH="$HOME/.local/bin:$PATH"
    echo "installed neovim $latest into ~/.local (open a new shell to pick it up)"
  else
    warn "could not install neovim $latest – download blocked or no build for this machine"
  fi

  hash -r
  have="$(nvim_version)" || true
  if [ -z "$have" ]; then
    warn "neovim is not installed – its config is linked and will apply once you install it"
  elif [ "$(version_num "$have")" -lt "$(version_num 0.11.2)" ]; then
    warn "neovim $have is older than 0.11.2 – LazyVim will not load until you upgrade"
  fi
  return 0
}
ensure_neovim

# Check / install the CLI tools zsh/zshrc and tmux.conf integrate with.
#   fnm    – per-project Node versions (.nvmrc / .node-version / engines.node)
#   zoxide – frecency jumping; zsh/zshrc points it at `cd` itself, and it is the
#            directory source sesh offers in the tmux session picker
#   sesh   – tmux session picker bound to prefix + s
#
# All three are OPTIONAL: zsh/zshrc and tmux.conf guard every use behind
# `command -v`, so a machine without them gets a working shell and tmux, just
# without those bindings. Homebrew on macOS, prebuilt binary or source build on
# Linux — see install_cli_tool above, which never fails the run either way.
check_shell_tools() {
  local missing=()
  for tool in fnm zoxide sesh; do
    command -v "$tool" &>/dev/null || missing+=("$tool")
  done

  if [ "${#missing[@]}" -eq 0 ]; then
    echo "ok      fnm + zoxide + sesh already present"
    return 0
  fi

  # Same `|| true` discipline as check_image_tools: optional tools must never abort set -e.
  if [ "$(uname)" = "Darwin" ] && command -v brew &>/dev/null; then
    brew install "${missing[@]}" && echo "installed ${missing[*]}" \
      || warn "install failed for: ${missing[*]} – integrations stay off"
  else
    install_or_warn "${missing[@]}"
  fi
  return 0
}
check_shell_tools

# Check / install the standalone CLI tools. Unlike the block above these wire into nothing —
# no shell integration to break if they're missing, they're simply not there.
#   jless – pager for JSON. Space collapses a node, / searches, yp yanks the path to the
#           focused one. `kcat ... | jless`, `az account show | jless`.
#   yazi  – terminal file manager (zsh/zshrc wraps it as `y`, which cds the shell on quit).
#
# yazi's previews shell out to other binaries — poppler (PDF), sevenzip (archives), plus the
# ffmpeg/imagemagick that check_image_tools covers, and it needs `file` for MIME detection
# (without it every entry flashes a "cannot find 'file'" warning). Those are distro packages
# needing root on Linux, so they are auto-installed on macOS only and merely mentioned
# elsewhere; a missing one costs that one file type's preview and nothing else.
check_cli_tools() {
  local missing=()
  command -v jless &>/dev/null || missing+=(jless)
  command -v yazi &>/dev/null || missing+=(yazi)

  if [ "${#missing[@]}" -eq 0 ]; then
    echo "ok      jless + yazi already present"
    return 0
  fi

  if [ "$(uname)" = "Darwin" ] && command -v brew &>/dev/null; then
    # The preview helpers ride along here; their binary names differ from the formula names.
    local formulae=("${missing[@]}")
    command -v pdftoppm &>/dev/null || formulae+=(poppler)
    command -v 7zz &>/dev/null || formulae+=(sevenzip)
    brew install "${formulae[@]}" && echo "installed ${formulae[*]}" \
      || warn "install failed for: ${formulae[*]}"
    return 0
  fi

  install_or_warn "${missing[@]}"
  if command -v yazi &>/dev/null; then
    echo "note    yazi also wants file (MIME detection), poppler + p7zip (previews) from your package manager"
  fi
  return 0
}
check_cli_tools


# fnm's `default` alias must resolve to something, or --use-on-cd (zsh/zshrc) errors and
# interactively prompts "Requested version default is not currently installed" every time
# you cd OUT of a directory that pins a Node version. Pointing it at `system` keeps the
# baseline `node` as whatever the OS provides, so fnm only ever adds per-project switching.
# Not overwritten if a real version is already the default — that's a deliberate choice.
configure_fnm_default() {
  command -v fnm &>/dev/null || return 0
  if fnm list 2>/dev/null | grep -q 'default'; then
    echo "ok      fnm default alias already set"
  else
    fnm alias system default &>/dev/null \
      && echo "linked  fnm default -> system (baseline node unchanged)" \
      || warn "could not set fnm default alias"
  fi
  return 0
}
configure_fnm_default

# An empty site/pack/core left behind by vim.pack (this config uses lazy.nvim) makes :checkhealth
# warn about "existing packages" and a missing lockfile. rmdir refuses non-empty directories, so
# packages someone really installed there are never touched.
remove_empty_vim_pack() {
  local core="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/pack/core"
  [ -d "$core" ] || return 0
  if rmdir "$core/opt" "$core" 2>/dev/null; then
    echo "removed empty $core"
  fi
  return 0
}
remove_empty_vim_pack

# Keep easy-dotnet's Roslyn server current. Skipped until the plugin has installed its global tool
# (first C# session); re-run install.sh after that.
update_roslyn() {
  local tool
  tool="$(command -v dotnet-easydotnet || echo "$HOME/.dotnet/tools/dotnet-easydotnet")"
  [ -x "$tool" ] || return 0
  "$tool" roslyn update </dev/null \
    || warn "roslyn update failed – retry with: dotnet-easydotnet roslyn update"
  return 0
}
update_roslyn

# Claude Code + Copilot: skills, agents, instructions, hooks (see ai/install.sh). Run as its own
# process so a failure there is reported instead of ending this script.
if [ -f "$DOTFILES/ai/install.sh" ]; then
  bash -e "$DOTFILES/ai/install.sh" || warn "AI tooling setup incomplete – re-run: bash ai/install.sh"
fi

if [ "${#WARNINGS[@]}" -eq 0 ]; then
  echo "done    no warnings"
else
  echo
  echo "done    with ${#WARNINGS[@]} warning(s); everything else is installed:"
  printf '  - %s\n' "${WARNINGS[@]}"
fi
