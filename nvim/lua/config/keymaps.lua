-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- ── Instant big jumps, centered ─────────────────────────────────────────────────────
-- snacks.nvim's `scroll` module is on by default in LazyVim (lazyvim/plugins/ui.lua) and
-- animates ANY topline change bigger than one line (snacks/scroll.lua: `M.check`), so gg/G in a
-- long file becomes a ~200ms flight through the whole buffer. snacks has no per-motion opt-out —
-- the only escape hatches are the `filter` globals vim.g/vim.b.snacks_scroll. So: flip the
-- buffer-local flag off, run the motion, restore on the next tick.
--
-- The restore MUST be deferred, not inline: snacks reads the flag inside its WinScrolled
-- handler, which fires after `normal!` returns. Verified ordering in a real pty is
-- flag-off -> WinScrolled -> vim.schedule, so by the time we restore, snacks has already
-- decided not to animate. Everything else (n/N, {/}, zt/zb, mouse) keeps smooth scrolling.
--
-- Normal mode only. Wrapping visual/operator-pending in `:normal!` breaks selection and
-- operator semantics (dG, vG) for no real gain — those barely scroll anyway.
local function instant(motion)
  return function()
    local buf = vim.api.nvim_get_current_buf()
    local prev = vim.b[buf].snacks_scroll
    vim.b[buf].snacks_scroll = false
    -- v:count (not count1) so a bare `gg`/`G` keeps its default line, while 50G still works.
    local count = vim.v.count > 0 and vim.v.count or ""
    vim.cmd("normal! " .. count .. motion)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(buf) then vim.b[buf].snacks_scroll = prev end
    end)
  end
end

-- zz on gg is a no-op (topline clamps to 1); on G it genuinely centers, so the last line sits
-- mid-screen with ~ filler below. Drop the "zz" from the G line if that bothers you.
map("n", "gg", instant("ggzz"), { desc = "Top of file (instant)" })
map("n", "G", instant("Gzz"), { desc = "End of file (instant)" })
map("n", "<C-d>", instant(vim.keycode("<C-d>") .. "zz"), { desc = "Half page down (instant)" })
map("n", "<C-u>", instant(vim.keycode("<C-u>") .. "zz"), { desc = "Half page up (instant)" })

-- ── Diagnostic jumps without the duplicate float ────────────────────────────────────
-- Same as LazyVim's ]d/[d/]e/[e/]w/[w (vim.diagnostic.jump), but float=false. LazyVim passes
-- float=true, which made sense with its default one-line virtual_text — but plugins/lsp.lua
-- turns that off in favour of virtual_lines on the current line, so the full message is already
-- rendered right where you land. The float was a second copy of on-screen text, covering the
-- code under the error. `<leader>cd` still opens it on demand.
local function diagnostic_goto(next, severity)
  return function()
    vim.diagnostic.jump({
      count = (next and 1 or -1) * vim.v.count1,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      float = false,
    })
  end
end

map("n", "]d", diagnostic_goto(true), { desc = "Next Diagnostic" })
map("n", "[d", diagnostic_goto(false), { desc = "Prev Diagnostic" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Next Error" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Next Warning" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Prev Warning" })
