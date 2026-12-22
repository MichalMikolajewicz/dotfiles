-- LSP hover/signature rendering PLUS the classic floating/centered cmdline (LazyVim doesn't
-- actually ship this — checked, no `extras/ui/noice` in this LazyVim install — it's the
-- popular `cmdline_popup` + `command_palette` preset combo most LazyVim showcases run with
-- noice added manually, same as here). messages stays off: that's the bigger, more opinionated
-- "replace all of :messages" territory that wasn't asked for; `<leader>xx` (Trouble) already covers
-- reading full diagnostics. notify MUST stay on: LazyVim restores the built-in vim.notify after
-- Snacks setup so that noice can take it over, so with it off every notification goes to :messages
-- (nearly invisible at cmdheight=0) and the Snacks notifier is never used.
-- What this fixes: `vim.lsp.buf.hover()` renders through Treesitter markdown (bold, code
-- fences, etc. instead of a flat text dump) and scrolls via <C-f>/<C-b> from your buffer
-- without stealing focus into the float — pressing K a 2nd time to "enter" the popup was the
-- confusing default behavior this replaces. `:` commands now float centered via cmdline_popup
-- instead of the plain bottom line.
return {
  {
    "folke/noice.nvim",
    -- VeryLazy, not LspAttach: cmdline styling has nothing to do with LSP and must be ready
    -- the moment you press `:`, even before any buffer has an LSP attached.
    event = "VeryLazy",
    -- cmdheight must be 0 once noice owns the cmdline, or you get BOTH the floating popup and
    -- a leftover native cmdline row showing the raw, unstyled `:` underneath — confirmed by
    -- capturing an actual tmux pane before this line was added. `init` (not `opts`/`config`)
    -- so it's set immediately, not gated behind the VeryLazy load.
    init = function() vim.o.cmdheight = 0 end,
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      lsp = {
        hover = { enabled = true },
        signature = { enabled = true },
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
      },
      presets = { lsp_doc_border = true, command_palette = true },
      cmdline = { enabled = true },
      messages = { enabled = false },
      popupmenu = { enabled = true },
      notify = { enabled = true },
      -- Default hover/signature popup caps at max_height=20, max_width=120 (noice's own
      -- default, see noice/config/views.lua) — a long interface/generic type hits that in a
      -- couple properties and just cuts off with no visual cue, reading as "hidden" rather
      -- than "scroll for more". Raise the cap so most real types render in full at a glance;
      -- <C-f>/<C-b> still scrolls anything past this without leaving your cursor.
      views = {
        hover = {
          size = { max_height = 45, max_width = 150 },
        },
      },
    },
  },
}
