# AI tooling (Claude Code + Copilot)

`./install.sh` (or `bash ai/install.sh` alone) links everything. Re-runnable; existing files are backed up.

| Source | Claude | Copilot (Linux devpod) |
|---|---|---|
| `ai/skills/*` (shared) | `~/.claude/skills` | `~/.copilot/skills` |
| `claude/CLAUDE.md` / `copilot/copilot-instructions.md` | `~/.claude/CLAUDE.md` | `~/.copilot/` + `~/.copilot/instructions/` |
| `claude/agents`, `copilot/agents` | `~/.claude/agents` | `~/.copilot/agents` |
| `ai/hooks/dll-guard.sh` | merged into `~/.claude/settings.json` | `~/.copilot/hooks/dll-guard.json` |
| `claude/output-styles/abcd.md` | `~/.claude/output-styles` (set as default `outputStyle`) | - |
| `copilot/csharp.instructions.md` | - | `~/.copilot/instructions` (`applyTo: **/*.cs`) |
| MCP | `claude mcp add` | `~/.copilot/mcp-config.json` (seeded from example, untracked) |

Add a skill: drop `ai/skills/<name>/SKILL.md`, re-run. Add an agent: one file in `claude/agents` and one in `copilot/agents`.

## Unverified / check on the devpod
- Hooks: `~/.copilot/hooks/*.json` is the documented Copilot CLI user path. VS Code hooks are still preview and may only read `.github/hooks/` - copy `copilot/hooks/dll-guard.json` there if the guard does not fire in VS Code.
- Agent `model:` names (`Claude Sonnet 4.5 (copilot)`) must match your Copilot model picker; a wrong name silently falls back to the default.
- VS Code on a remote: type `/skills` and check the agents dropdown to confirm what loaded.

## Multi-root workspace only seeing the first folder
Usually the remote window opened one folder and "added" the rest, or instructions are only read from the first root. Fix: open a `.code-workspace` file on the devpod listing all folders, put `AGENTS.md` in each root, and keep global behaviour in `~/.copilot` (this repo) so it never depends on a root. Reference outside code via `external-refs`.
