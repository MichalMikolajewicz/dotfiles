#!/bin/bash
# AI tooling: Claude Code + GitHub Copilot (CLI and VS Code). Sourced from ../install.sh, or run
# standalone. Copilot is assumed to be on Linux (devpod); Claude works on either OS.
#
# Layout -> destination
#   ai/skills/*          -> ~/.claude/skills/*  and  ~/.copilot/skills/*   (same SKILL.md format)
#   ai/hooks/dll-guard.sh-> ~/.config/ai/hooks/                            (referenced by both tools)
#   claude/CLAUDE.md     -> ~/.claude/CLAUDE.md
#   claude/agents/*      -> ~/.claude/agents/*
#   claude/output-styles -> ~/.claude/output-styles (selected via outputStyle in settings.json)
#   copilot/*.agent.md   -> ~/.copilot/agents/*
#   copilot/copilot-instructions.md -> ~/.copilot/ (CLI) and ~/.copilot/instructions/ (VS Code)
#   copilot/hooks/*.json -> ~/.copilot/hooks/*
# Per-file links so skills/agents you made by hand next to these are left alone.

AI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$AI_DIR")"

if ! declare -F link >/dev/null; then
  link() {
    local src="$1" dest="$2"
    mkdir -p "$(dirname "$dest")"
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then echo "ok      $dest"; return 0; fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then mv "$dest" "${dest}.bak.$(date +%Y%m%d-%H%M%S)"; fi
    ln -s "$src" "$dest" && echo "linked  $dest -> $src"
  }
fi

# merge the PreToolUse dll-guard hook into ~/.claude/settings.json without touching anything else
merge_claude_hook() {
  local settings="$HOME/.claude/settings.json"
  if ! command -v python3 &>/dev/null; then
    echo "warn    python3 missing – add the dll-guard PreToolUse hook to $settings by hand"
    return 0
  fi
  python3 - "$settings" "$HOME/.config/ai/hooks/dll-guard.sh" <<'PY' || echo "warn    could not merge Claude hook"
import json, os, sys
path, cmd = sys.argv[1], sys.argv[2]
data = json.load(open(path)) if os.path.exists(path) else {}
pre = data.setdefault("hooks", {}).setdefault("PreToolUse", [])
if any(h.get("command") == cmd for e in pre for h in e.get("hooks", [])):
    print("ok      claude dll-guard hook already registered")
else:
    pre.append({"matcher": "Bash|Read|Grep", "hooks": [{"type": "command", "command": cmd}]})
    data.setdefault("outputStyle", "abcd")  # only if you have not chosen one
    os.makedirs(os.path.dirname(path), exist_ok=True)
    json.dump(data, open(path, "w"), indent=2)
    print("added   claude dll-guard hook to", path)
PY
}

link "$AI_DIR/hooks/dll-guard.sh" "$HOME/.config/ai/hooks/dll-guard.sh"

# --- Claude ---
link "$ROOT/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
for f in "$ROOT"/claude/agents/*.md; do link "$f" "$HOME/.claude/agents/$(basename "$f")"; done
for d in "$AI_DIR"/skills/*/; do link "${d%/}" "$HOME/.claude/skills/$(basename "$d")"; done
for f in "$ROOT"/claude/output-styles/*.md; do link "$f" "$HOME/.claude/output-styles/$(basename "$f")"; done
merge_claude_hook

# --- Copilot (CLI + VS Code, Linux) ---
for d in "$AI_DIR"/skills/*/; do link "${d%/}" "$HOME/.copilot/skills/$(basename "$d")"; done
for f in "$ROOT"/copilot/agents/*.agent.md; do link "$f" "$HOME/.copilot/agents/$(basename "$f")"; done
link "$ROOT/copilot/copilot-instructions.md" "$HOME/.copilot/copilot-instructions.md"
link "$ROOT/copilot/copilot-instructions.md" "$HOME/.copilot/instructions/global.instructions.md"
link "$ROOT/copilot/csharp.instructions.md" "$HOME/.copilot/instructions/csharp.instructions.md"
for f in "$ROOT"/copilot/hooks/*.json; do link "$f" "$HOME/.copilot/hooks/$(basename "$f")"; done

# MCP config holds tokens, so it is never linked; seed it once from the example.
if [ ! -e "$HOME/.copilot/mcp-config.json" ]; then
  mkdir -p "$HOME/.copilot" && cp "$ROOT/copilot/mcp-config.example.json" "$HOME/.copilot/mcp-config.json"
  echo "seeded  ~/.copilot/mcp-config.json – put your GitLab token in it (not tracked)"
fi
true
