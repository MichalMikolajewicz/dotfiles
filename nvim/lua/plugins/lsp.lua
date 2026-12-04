-- LSP overrides on top of LazyVim defaults.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      -- Diagnostics display: full message on virtual lines under the cursor line; the truncated
      -- inline one-liner (virtual_text) OFF. WHY: LazyVim's default virtual_text squeezes each
      -- error onto ONE line after the code — unreadable for verbose C#/Roslyn messages, e.g.
      --   CS1061: 'string' does not contain a definition for 'Foo' and no extension method
      --   'Foo' accepting a first argument of type 'string' could be found (missing a using?)
      -- virtual_lines wraps the whole message; current_line=true expands ONLY the line under the
      -- cursor so a multi-error file doesn't shove your code around — walk the list with ]e/[e
      -- (next/prev ERROR) and each expands as you land. Those are re-mapped in config/keymaps.lua to
      -- drop LazyVim's float, which was a second copy of the text virtual_lines already shows. Native
      -- nvim 0.11+ → no plugin (lsp_lines.nvim not needed). Calm-off: <leader>ud hides all
      -- diagnostics. Browsing many: <leader>xx (Trouble, whole workspace) or <leader>xX (this buffer
      -- only). This deep-merges LazyVim's signs/underline/severity_sort.
      --
      -- `format` caps how many rows that expansion can cost you. Nothing in nvim's virtual_lines
      -- renderer bounds this natively — checked $VIMRUNTIME/lua/vim/diagnostic.lua: every `\n` in
      -- diagnostic.message becomes one more virtual line, unconditionally (virt_lines_overflow =
      -- "scroll" only wraps a single overlong ROW horizontally; it does nothing vertically). A
      -- verbose Roslyn generic-constraint error or a ts-error-translator-expanded TS message can
      -- run 20-40 lines and bury the rest of the buffer. `format` runs before that `\n`-split, so
      -- it's the only lever: keep just the first line, hard-cap it, and point at the bounded float
      -- (<leader>cd, see config/keymaps.lua) for the rest.
      diagnostics = {
        virtual_text = false,
        virtual_lines = {
          current_line = true,
          format = function(diagnostic)
            local first_line = diagnostic.message:match("^[^\n]*")
            local truncated = diagnostic.message:find("\n") ~= nil or #first_line > 180
            if #first_line > 180 then
              first_line = first_line:sub(1, 180)
            end
            local msg = diagnostic.code and string.format("%s: %s", diagnostic.code, first_line) or first_line
            return truncated and (msg .. " …  (<leader>cd for full)") or msg
          end,
        },
      },
      inlay_hints = {
        -- C# only: Roslyn (via easy-dotnet) floods .cs buffers with type + parameter-name
        -- inlay hints, making real formatting hard to read. Keep them on everywhere else.
        -- `exclude` fully replaces LazyVim's default list (no opts_extend), so re-list "vue".
        exclude = { "vue", "cs" },
      },
      servers = {
        -- Standalone .html files: event/attribute completion (e.g. `<button on` →
        -- onclick / onmouseover). These are lowercase HTML attributes, distinct from
        -- React's camelCase on* props (those come from vtsls in .tsx). Listing the server
        -- here is sufficient — LazyVim passes opts.servers to mason-lspconfig, which
        -- auto-installs html-lsp (a Node package) and enables it. No separate ensure_installed.
        html = {},

        -- Mason leftovers, explicitly OFF. LazyVim calls mason-lspconfig with
        -- `automatic_enable = { exclude = mason_exclude }` and only collects a server into
        -- mason_exclude when it is explicitly `enabled = false`. So any server still sitting
        -- in ~/.local/share/nvim/mason from a previously-enabled extra keeps attaching with
        -- ZERO configuration. `enabled = false` is the declarative fix and — unlike
        -- :MasonUninstall — survives a reinstall.
        --
        -- biome: no repo here uses it, and an unconfigured biome LSP (no biome.json) offers
        -- formatting alongside prettier AND eslint-lsp — three formatters racing on one buffer.
        biome = { enabled = false },
        -- pyright: leftover from a removed python extra; attaches in JS/TS repos for nothing.
        pyright = { enabled = false },
      },
    },
  },
}
