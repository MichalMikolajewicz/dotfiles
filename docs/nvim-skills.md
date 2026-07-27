# nvim skills (for this setup)

LazyVim already ships most of the power-user tooling — these are the keys and
techniques worth learning, all confirmed present in this config.

## Find & replace

| Goal | How |
|---|---|
| **Across the whole project (the easy way)** | `<leader>sr` → opens **grug-far**: type the search text and the replacement, see a live preview of every match, then apply (on-screen hints show the apply key). No `:s` regex or flags. |
| **Single file, confirm each** | `:%s/old/new/gc` — `g` = every match on the line, `c` = confirm each, `i` = case-insensitive, `e` = don't error if no match |
| **Selection only** | select visually, press `:`, nvim fills `:'<,'>`, add `s/old/new/g` |
| **Surgical few-at-a-time** | `/old<CR>` → `cgn`new`<Esc>` → `.` changes the next match, `n` skips. Faster than `:%s` for a handful of spots |

> Example — turn `version 1234` into `version 3215` everywhere: `<leader>sr`,
> search `version 1234`, replace `version 3215`, preview, apply.

## Jump & move (flash.nvim)

- `s` + 2 chars → jump to any visible word (labels appear on screen)
- `S` → pick a **treesitter** node (function, block, etc.) to operate on
- after an operator (`d` / `c` / `y`), press `r` → use flash as the motion
  (e.g. `d r` deletes to a flashed target)

## Text objects (mini.ai)

| Keys | Object |
|---|---|
| `ciw` / `daw` | inner word / around word |
| `ci"` `ci(` `ci{` | inside quotes / parens / braces |
| `cip` / `cap` | inside / around paragraph |
| `cif` / `cii` | inside function / indent block |
| `cit` / `cat` | inside / around tag |
| `daa` / `cia` | delete/change **around** an argument |

## Case (coerce.nvim)

`cr` then a letter: `crs` snake_case · `crc` camelCase · `cru` UPPER · `crl` lower ·
`cr-` kebab-case · `cr.` dot.case · bare `cr` to pick from a menu.

## The two biggest speed keys

- **`.`** — repeat the last change. Combined with `n` (next match) or flash, it turns one
  edit into many. Often beats `:%s` for visual edits.
- **macros** — `qa…q` records to register `a`; `@a` replays; `@@` repeats the last macro;
  `99@a` runs it 99×. Perfect for repetitive, line-by-line transformations.

## Everyday keys (LazyVim defaults)

`gcc` toggle comment · `<leader>sg` grep · `<leader>ff` files · `<leader>,` switch buffer ·
`<leader>gg` lazygit · `<c-/>` terminal · `gd` go-to-def · `gr`/`grr` references ·
`<leader>bd` close buffer · `]b`/`[b` next/prev buffer · `<leader>e` explorer
(where `a` add, `r` rename, `c`/`m`/`p` copy/move/paste, `d` delete).

Search is **git-root scoped** (`root_spec` in options.lua), so `<leader>ff` / `<leader>sg`
see the whole monorepo. `<leader>fF` / `<leader>sG` are the cwd-only variants.

## TypeScript / React

These come from vtsls and are the ones worth memorising — they do things plain LSP can't:

| Key | Action |
|---|---|
| `<leader>cM` | **Add all missing imports** in the file at once |
| `<leader>cD` | Fix all auto-fixable diagnostics in the file |
| `gD` | Goto **source** definition — skips the `.d.ts` and lands on real code |
| `gR` | File references — everything importing this file |
| `<leader>cV` | Select which TypeScript version the server uses |
| `<leader>cr` | Rename symbol (updates imports across the project) |
| `<leader>ca` | Code action (extract to function, move to file, …) |

Renaming or moving a **file** in the explorer (`<leader>e`, then `r`/`m`) updates every
import that pointed at it — `updateImportsOnFileMove` is on.

Peek without leaving your cursor (goto-preview): `gpd` definition · `gpt` **type**
definition (great for "what shape is this prop?") · `gpi` implementation · `gpr` references ·
`gP` close all previews.

Cryptic TS errors are rewritten in plain English by ts-error-translator — no key needed.

`tsconfig.json`, `package.json`, `.eslintrc`, GitHub Actions workflows and k8s manifests all
have **schema completion + validation** (SchemaStore): start typing a key and press
`<C-space>` to see valid options with docs.

`package.json` only (buffer-local): `<leader>cpt` toggle version hints · `<leader>cpu` update
the dependency on this line · `<leader>cpc` pick a specific version · `<leader>cpi` install a
new dep · `<leader>cpd` delete.

### Formatting

Format-on-save runs **only in repos that committed a prettier config** — a repo without one
is never reflowed. `<leader>cf` formats now regardless. `<leader>uf` / `<leader>uF` toggle
autoformat globally / for this buffer. Repo `.editorconfig` wins over the personal 4-space
default.

## Tests (neotest + Vitest)

| Key | Action |
|---|---|
| `<leader>tr` | run **nearest** test |
| `<leader>tt` | run **file** |
| `<leader>tT` | run all test files |
| `<leader>tl` | re-run last |
| `<leader>ts` | toggle summary tree |
| `<leader>to` / `<leader>tO` | show output / output panel |
| `<leader>td` | **debug** nearest test (drops into dap) |
| `<leader>tw` | watch this file |
| `<leader>tS` | stop |

C#/.NET tests go through easy-dotnet's own runner, not neotest.

## Tasks (overseer)

`<leader>oo` run a task — **lists `package.json` scripts** · `<leader>ow` toggle task list ·
`<leader>ot` act on a task (restart, stop, …). Good for `lint` / `typecheck` / `build`;
long-running `dev` servers are still nicer in a tmux pane.

## Debugging (nvim-dap)

`<F5>` continue/start · `<F10>` step over · `<F11>` step into · `<F12>` step out ·
`<leader>db` toggle breakpoint · `<leader>dB` conditional breakpoint · `<leader>du` toggle UI ·
`<leader>dr` REPL · `<leader>dl` run last · `<leader>dx` terminate.

A repo's `.vscode/launch.json` is picked up automatically — the same debug configs work in
nvim and VS Code with no duplication.

## Claude Code (claudecode.nvim)

Neovim speaks the same IDE protocol as the VS Code extension, so Claude sees your selection
and its edits arrive as **reviewable diffs** instead of landing straight on disk.

| Key | Action |
|---|---|
| `<leader>ac` | toggle Claude |
| `<leader>af` | focus the Claude window |
| `<leader>ar` / `<leader>aC` | resume / continue a session |
| `<leader>ab` | add current buffer to context |
| `<leader>as` | send visual selection (or add file, in the explorer) |
| `<leader>aa` / `<leader>ad` | **accept / deny** the proposed diff |

Running `claude` in a separate tmux pane instead? Type `/ide` in it to connect to the
running Neovim — otherwise it has no editor context and edits bypass the diff review.

## Diagnostics

Full message on virtual lines under the cursor line only. `]e` / `[e` next/prev **error**
(each expands as you land on it) · `]d` / `[d` any diagnostic · `<leader>cd` line diagnostics ·
`<leader>xx` / `<leader>xX` Trouble document / workspace · `<leader>ud` hide all diagnostics.
