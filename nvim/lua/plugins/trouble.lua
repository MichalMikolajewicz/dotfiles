-- Trouble ships as a *passive* panel: `focus = false` + `auto_jump = false` (see
-- trouble/config/init.lua). LazyVim maps <leader>xx to `Trouble diagnostics toggle` and
-- overrides neither, so the list opens, `auto_preview` scrolls the main window to show you the
-- error — and the cursor never leaves the buffer you were in, with the preview snapping back
-- afterwards. That's the "I can see where the error is but it won't take me there" problem.
--
-- focus: put the cursor IN the list on open, so j/k walks errors (previewing as you go) and
-- <cr> lands on one (`o` lands and closes, `q` closes).
-- auto_jump: when the whole workspace has exactly one diagnostic left, skip the list entirely
-- and jump straight to it — the common case when closing out the last error.
--
-- Symbols (<leader>cs) and LSP references (<leader>cS) stay passive: those are sidebars you
-- glance at while typing, and stealing the cursor into them on every toggle is the opposite of
-- useful. Deep-merges with LazyVim's `modes.lsp.win.position = "right"`.
return {
  {
    "folke/trouble.nvim",
    opts = {
      focus = true,
      auto_jump = true,
      modes = {
        symbols = { focus = false },
        lsp = { focus = false },
      },
    },
  },
}
