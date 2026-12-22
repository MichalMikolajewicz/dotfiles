# yazi skills (for this setup)

yazi runs on stock config here — nothing in this repo overrides it — so these are the
default keys, read out of the binary's own keymap rather than off the website. `~` or `F1`
opens the same list in-app, filtered as you type.

`zsh/zshrc` wraps it as **`y`**, which is the part that matters: yazi writes the directory
you quit from to a temp file and the wrapper `cd`s there, so browsing doubles as navigating.

The shell sets `EDITOR` and `VISUAL` to `nvim` when Neovim is installed. Open a text
file with `Enter`; quit Neovim with `:q` to return to Yazi. After updating the shell
config, quit Yazi and run `source ~/.zshrc` before starting `y` again.

## In and out

| Key | Action |
|---|---|
| `y` (shell) | open yazi in the current directory |
| `q` | quit **and take the shell with you** |
| `Q` | quit, leaving the shell where it was |
| `<Esc>` | leave visual mode / clear selection / cancel a search |
| `<C-z>` | suspend (`fg` to come back) |

## Moving

| Key | Action |
|---|---|
| `j` / `k` | down / up |
| `h` / `l` | parent directory / enter directory (or open the file) |
| `H` / `L` | back / forward through directory **history** |
| `g g` / `G` | top / bottom |
| `<C-u>` / `<C-d>` | half page up / down |
| `K` / `J` | scroll the **preview** pane, not the file list |
| `g h` · `g c` · `g d` | home · `~/.config` · `~/Downloads` |
| `g <Space>` | type a path to jump to |
| `g t` | the trash bin |
| `z` / `Z` | fzf jump / zoxide jump — `Z` uses the same database your shell `cd` builds |

`K` / `J` is the one people miss: it scrolls a long PDF or a 5000-line log inside the
preview without opening it.

## Finding things — four tools, and picking the wrong one wastes time

| Key | Scope | Backed by |
|---|---|---|
| `f` | **filter** the current directory as you type — the list shrinks live | built in |
| `/` `?` | jump to the next / previous match **in this directory** | built in |
| `s` | search **recursively by filename** | fd |
| `S` | search **recursively by file contents** | ripgrep |
| `z` | fuzzy-match anything under the current tree | fzf |

`<C-s>` cancels a running search, `<Esc>` clears the results and restores the normal listing.

> `f` when you know it's in front of you, `s` when it's somewhere below, `S` when you only
> remember something the file *says*.

## Selecting

| Key | Action |
|---|---|
| `<Space>` | toggle selection and move down |
| `v` / `V` | visual select mode / visual unselect mode |
| `<C-a>` | select everything here |
| `<C-r>` | invert the selection |

**Selection survives changing directory.** Select two files here, `h` out, `l` into a
sibling, select three more — then one `y` yanks all five. This is what makes yazi worth
learning over a plain `cp`.

## File operations

| Key | Action |
|---|---|
| `y` / `x` | yank (copy) / yank (cut) |
| `p` / `P` | paste / paste overwriting existing files |
| `-` / `_` | symlink the yanked files, absolute / relative path |
| `<C-->` | hardlink the yanked files |
| `d` / `D` | trash / delete permanently (no undo) |
| `a` | create a file — end the name with `/` to make a directory instead |
| `A` | bulk create (one path per line) |
| `r` | rename |
| `w` | task manager — copies and moves run in the background, this is where they are |

**Bulk rename** is `r` with several files selected: yazi opens the names in `$EDITOR`, one
per line. Edit the lines, `:wq`, confirm — every file is renamed to whatever its line now
says. Deleting a line leaves that file alone. Combined with the cross-directory selection
above, this is the reason to reach for yazi rather than a `for` loop.

## Copying paths out

| Key | Copies |
|---|---|
| `c c` | the full path |
| `c d` | the containing directory's path |
| `c f` | the filename |
| `c n` | the filename without its extension |
| `c C` / `c D` | the file / directory as a URL |

Fast way to feed a path to something else — a Claude prompt, a `dotnet` command, a `jless`
invocation — without retyping it or fighting tab completion.

## Previews

`<Tab>` spots the hovered file: a popup with the metadata, and for a directory, what's
inside. Previews come from separate binaries that `install.sh` installs alongside yazi —
poppler for PDFs, sevenzip for archives, ffmpeg for video, imagemagick for non-PNG images.
A missing one costs that file type's preview and nothing else.

## Shelling out

| Key | Action |
|---|---|
| `;` | run a shell command |
| `:` | run a shell command and block until it finishes (use this when you want to read the output) |
| `<Enter>` / `o` | open with the default opener |
| `<S-Enter>` / `O` | choose the opener interactively |

Inside the command, `$0` is the hovered file and `$@` the selected ones — so with three
files selected, `:` then `wc -l "$@"` counts them all.

## Sorting and display

| Key | Action |
|---|---|
| `,` then `a` `n` `e` `r` | sort alphabetically · naturally · by extension · randomly (capital letter reverses) |
| `m` then `s` `m` `b` `p` `o` `n` | show size · mtime · btime · permissions · owner · nothing |
| `.` | toggle hidden files |

`m s` then `, s`-style sorting is the quickest "what is eating this disk" pass short of
opening a real tool.

## Tabs

`t t` opens a tab in the current directory, `t r` renames it, `1`–`9` switch by position,
`[` / `]` cycle, `{` / `}` reorder. Useful for a source tree and its build output at once.

## Making it yours

Config would live in `~/.config/yazi/` (`yazi.toml`, `keymap.toml`, `theme.toml`), which is
**not** in this repo — yazi is running entirely on defaults. If you start customising, add a
`yazi/` directory here and a `link` line in `install.sh`, the same way every other tool in
this repo is set up (see "Adding a new tool" in the README).

`ya` is yazi's CLI, installed alongside it: `ya pkg add <repo>` installs plugins and flavors,
`ya pkg upgrade` updates them, `ya cache clean` clears the preview cache.
