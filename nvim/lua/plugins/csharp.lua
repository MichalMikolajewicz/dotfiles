-- C# / .NET support via easy-dotnet.nvim
-- Prerequisites on a fresh machine: Neovim, dotnet SDK.
-- EasyDotnet global tool is auto-installed by the plugin on first use.
-- No Mason entries needed: Roslyn LSP and netcoredbg are both bundled in EasyDotnet.

local profile = require("config.profile")

return {
  {
    "GustavEikaas/easy-dotnet.nvim",
    -- Only on profiles that include C#. `profile` was required here but never used, so
    -- easy-dotnet loaded on every profile regardless — a no-op today (both `full` and
    -- `csharp` include it) but it made the profile switch a lie. lualine.lua already gates
    -- the same way; this is the plugin-level equivalent.
    cond = profile.has("csharp"),
    -- 'nvim-telescope/telescope.nvim' or 'ibhagwan/fzf-lua' or 'folke/snacks.nvim'
    -- are highly recommended for a better experience
    dependencies = { "nvim-lua/plenary.nvim", "mfussenegger/nvim-dap", "folke/snacks.nvim" },
    config = function()
      local dotnet = require("easy-dotnet")
      -- Options are not required
      dotnet.setup({
        -- managed_terminal / external_terminal / projx_lsp: easy-dotnet defaults are fine as-is.
        projx_lsp = {
          enabled = true,
        },
        lsp = {
          enabled = true, -- Enable builtin roslyn lsp
          set_fold_expr = false,
          preload_roslyn = true, -- Start loading roslyn before any buffer is opened
          roslynator_enabled = true, -- Automatically enable roslynator analyzer
          easy_dotnet_analyzer_enabled = true, -- Enable roslyn analyzer from easy-dotnet-server
          easy_dotnet_extension_enabled = false, -- Needs to be true for enhanced_rename and create_type_from_usage
          enhanced_rename = false, -- auto rename file when renaming class
          create_type_from_usage = false, -- code action for creating class from unresolved symbol in a separate file
          restart_roslyn_on_branch_change = false, -- Restart Roslyn when Git HEAD changes
          auto_refresh_codelens = true,
          suggest_updates = true, -- Periodically suggest roslyn-language-server updates
          analyzer_assemblies = {}, -- Any additional roslyn analyzers you might use like SonarAnalyzer.CSharp
          -- No .razor work happens here, so skip the Razor language server entirely (and the
          -- nested HTML server it would otherwise spawn alongside it).
          razor = {
            enabled = false,
          },
          config = {},
        },
        -- debugger: defaults (netcoredbg, integratedTerminal, auto_register_dap, ...) are all
        -- fine. Only the engine choice below needed pinning, and only because the comment is worth
        -- keeping — the values themselves match easy-dotnet's defaults.
        debugger = {
          -- Which bundled debugger easy-dotnet-server uses when `bin_path` is nil. Per its README:
          --   "netcoredbg" (default) — Samsung netcoredbg
          --   "dncdbg"               — viewizard/dncdbg (a fork of netcoredbg with a richer set of features)
          --   "sharpdbg"             — MattParkerDev/sharpdbg (a new debugger written in C#)
          -- Checked dncdbg's own changelog to see what "richer" means concretely: hitCondition
          -- (hit-count breakpoints — netcoredbg has none) and DebuggerDisplay/DebuggerTypeProxy
          -- attribute support (netcoredbg renders raw objects; useful for readable test-fixture
          -- values in the dap-ui variables pane). Neither fork claims to fix the one open upstream
          -- limitation that actually bites during test debugging: line-granularity-only
          -- breakpoints, so a breakpoint on a LINQ chain/lambda snaps to the start of the line
          -- (Samsung/netcoredbg#83, nvim-dap#1541).
          engine = "netcoredbg",
        },
        ---@type TestRunnerOptions
        test_runner = {
          -- easy-dotnet owns C# tests. `true` here tells it to SKIP its own .cs buffer keymaps and
          -- gutter signs on the assumption neotest supplies them (test-runner/buffer.lua) — but
          -- test.lua only registers neotest-vitest, so with `true` C# tests were reachable from
          -- NEITHER surface; only the :Dotnet testrunner float worked. Keep this false (the default)
          -- and let easy-dotnet register its own; the mappings below move them off the colliding
          -- defaults.
          neotest_integration = false,
          mappings = {
            -- ── .cs BUFFER maps ──────────────────────────────────────────────────────────
            -- These four are the only ones set on your own buffers (test-runner/buffer.lua);
            -- everything below is local to the testrunner float and collides with nothing.
            --
            -- The plugin defaults (<leader>r/t/d/p) are unusable here. A buffer-local <leader>d is
            -- a COMPLETE mapping, so it fires the moment you press it and nvim never waits for the
            -- rest — which makes the whole global <leader>d* dap group unreachable in exactly the
            -- files you debug. <leader>t does the same to LazyVim's <leader>t* test group.
            --
            -- Aliased onto LazyVim test.core's neotest keys instead: same action, same key, so
            -- muscle memory carries between .ts and .cs. Buffer-local wins inside C# test files;
            -- .ts files still get real neotest.
            --
            -- Note: easy-dotnet only attaches these to files where it has DISCOVERED tests. Before
            -- discovery runs, <leader>tr in a .cs file falls through to the global neotest stub and
            -- reports no adapter — open the runner once (<leader>ts) and they appear.
            run_test_from_buffer = { lhs = "<leader>tr", desc = "Run nearest test" },
            run_all_tests_from_buffer = { lhs = "<leader>tt", desc = "Run all tests in file" },
            debug_test_from_buffer = { lhs = "<leader>td", desc = "Debug nearest test" },
            peek_stack_trace_from_buffer = { lhs = "<leader>to", desc = "Peek test output" },
            -- ── testrunner-window maps (buffer-local to the float) ───────────────────────
            get_build_errors = { lhs = "<leader>e", desc = "get build errors" },
            debug_test = { lhs = "<leader>d", desc = "debug test" },
            go_to_file = { lhs = "<leader>g", desc = "go to file" },
            run_all = { lhs = "<leader>R", desc = "run all tests" },
            run = { lhs = "<leader>r", desc = "run test" },
            peek_stacktrace = { lhs = "<leader>p", desc = "peek stacktrace of failed test" },
            expand = { lhs = "o", desc = "expand" },
            expand_node = { lhs = "E", desc = "expand node" },
            collapse_all = { lhs = "W", desc = "collapse all" },
            close = { lhs = "q", desc = "close testrunner" },
            refresh_testrunner = { lhs = "<C-r>", desc = "refresh testrunner" },
            cancel = { lhs = "<C-c>", desc = "cancel in-flight operation" },
            next_failure = { lhs = "]f", desc = "jump to next failing test" },
            prev_failure = { lhs = "[f", desc = "jump to previous failing test" },
          },
        },
        -- new / csproj_mappings / fsproj_mappings / auto_bootstrap_namespace / server: all
        -- easy-dotnet defaults, left untouched.
        -- choose which picker to use with the plugin
        -- possible values are "telescope" | "fzf" | "snacks" | "basic"
        -- if no picker is specified, the plugin will determine
        -- the available one automatically with this priority:
        --  snacks -> fzf -> telescope ->  basic
        picker = "snacks",
        -- notifications: default spinner handler is fine (lualine reads the jobs module directly).
        diagnostics = {
          default_severity = "error",
          -- Roslyn only publishes diagnostics for files that are OPEN, so ]e can never reach an
          -- error in a file you haven't visited. `:Dotnet diagnostic` asks the server for the whole
          -- solution instead; setqflist mirrors the result into the quickfix list, which makes
          -- ]q/[q and <leader>xQ work on solution-wide errors. See <leader>xe/<leader>xw below.
          --
          -- A subset of errors will never show up here no matter what: source-generator-produced
          -- diagnostics and some analyzer categories are build-only by design in Roslyn (no IDE/LSP
          -- integration at all — confirmed via dotnet/roslyn#49664/#50357/#58435). "it builds red
          -- but the editor looks clean" for THOSE specific cases isn't a config problem to keep
          -- chasing — `:Dotnet build quickfix` (an actual `dotnet build`) is the only thing that
          -- will ever surface them.
          setqflist = true,
        },
        -- outdated: default NuGet outdated mappings (<leader>pu / <leader>pa) are fine.
      })

      -- ── C# indentation: drop easy-dotnet's legacy GetCSIndent indentexpr ─────────────
      -- easy-dotnet forces nvim's GetCSIndent (runtime indent/cs.vim) as the indentexpr on
      -- every .cs buffer; it's an old heuristic that ignores .editorconfig and indents
      -- inconsistently (the "random indentation" madness). Clear it on LspAttach (runs after
      -- easy-dotnet's on_attach, so this wins) and use cindent, which honors expandtab /
      -- shiftwidth from .editorconfig for sane live auto-indent.
      -- NOTE: no format-on-save. Roslyn LSP format-on-save was tried but was slow and made
      -- unwanted edits, so it was removed. Format manually when wanted, e.g.
      -- `:lua vim.lsp.format()` (Roslyn) or wire up csharpier/dotnet-format via conform.
      local fmt_augroup = vim.api.nvim_create_augroup("easy_dotnet_format", { clear = true })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = fmt_augroup,
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client or client.name ~= "easy_dotnet" then return end
          vim.bo[args.buf].indentexpr = ""
          vim.bo[args.buf].cindent = true
        end,
      })

      -- (A local InsertLeave/BufWritePost hook used to clear a stale workspace-diagnostics
      -- snapshot here. Upstream fixed the root cause in #1078: `:Dotnet diagnostic` now writes to
      -- its own "easy-dotnet-diagnostics" namespace, skips buffers Roslyn already reports on live,
      -- and resets on LspAttach — so the hook had nothing left to clear.)

      vim.api.nvim_create_user_command("Secrets", function()
        dotnet.secrets()
      end, {})

      -- ── Whole-solution formatting ────────────────────────────────────────────────────
      -- Neither Roslyn's vim.lsp.format() nor conform touch more than the current buffer.
      -- `dotnet format` reads the same .editorconfig and reformats every project in the
      -- solution in one pass — the actual tool for "make the whole repo consistent" rather
      -- than "make this file consistent". Run from the git root (LazyVim's root_spec,
      -- options.lua) since that's where the .sln normally lives; `dotnet format` with no
      -- path argument auto-discovers the single project/solution file under cwd.
      -- Snacks.terminal auto-closes the float on a clean exit and leaves it open with an
      -- error notification otherwise, so failures aren't silently swallowed.
      vim.api.nvim_create_user_command("DotnetFormat", function()
        Snacks.terminal.open("dotnet format", { cwd = LazyVim.root.get() })
      end, { desc = "Format the whole solution (dotnet format)" })

      -- ── Full-severity CLI sweep (includes Info, whole solution, closed files) ───────────
      -- Roslyn's `background_analysis` scope (`csharp|background_analysis` LSP setting) can be
      -- widened to "fullSolution" to make the SERVER analyze closed files too — but nothing ever
      -- pulls those results into vim.diagnostic: nvim's core LSP diagnostic client only
      -- auto-pulls `textDocument/diagnostic` for buffers you have open (checked
      -- $VIMRUNTIME/lua/vim/lsp/diagnostic.lua), and a workspace-wide pull only happens via the
      -- native `vim.lsp.buf.workspace_diagnostics()` — which nothing here, and nothing in
      -- easy-dotnet.nvim itself (grepped its source), ever calls. So that scope setting alone is
      -- pure extra CPU/memory for zero visible change; a prior version of this file toggled it
      -- via <leader>xA and it did nothing, hence its removal.
      -- `dotnet format` sidesteps the whole LSP diagnostic-pull question by not using it:
      -- --severity info runs whitespace + style + analyzer checks (including Roslynator,
      -- already registered) at every severity, solution-wide, closed files included;
      -- --verify-no-changes makes it read-only. Static/CLI, not live in vim.diagnostic — but
      -- reliable, which the LSP path currently isn't.
      --
      -- No `-v` flag: verified against a real `dotnet format` run that plain default verbosity
      -- already prints exactly `file(line,col): severity CODE: message` per finding, nothing
      -- else. `-v diagnostic` (a prior version of this line) is NOT a severity filter — it's the
      -- MSBuild logging level named "diagnostic" (same family as quiet/minimal/normal/detailed),
      -- the most verbose one — it doesn't gate whether findings print, it just buries the same
      -- findings under restore/workspace-loading/analyzer-count boilerplate that grows with
      -- solution size.
      --
      -- auto_close = false: --verify-no-changes is DESIGNED to exit non-zero whenever it finds
      -- anything (verified: exit code 2 on a trivial 3-finding test project) — that's the normal,
      -- successful outcome of a lint scan, not a failure. Snacks.terminal's default auto_close
      -- treats any non-zero exit as an error (fires Snacks.notify.error("Terminal exited with
      -- code N...") and leaves the window open) — so on real code, which almost always has SOME
      -- Info-level finding, this looked like it was failing on every run. Disabling auto_close
      -- skips that whole branch (see snacks/terminal.lua): the window just stays open with the
      -- findings, no false error banner.
      vim.api.nvim_create_user_command("DotnetLint", function()
        Snacks.terminal.open("dotnet format --severity info --verify-no-changes", { cwd = LazyVim.root.get(), auto_close = false })
      end, { desc = "Full-severity solution scan, including Info (dotnet format, read-only)" })

      vim.keymap.set("n", "<C-p>", function()
        vim.cmd("Dotnet run profile default")
      end, { desc = "Run default profile (.NET)" })

      -- ── Solution-wide errors ────────────────────────────────────────────────────────
      -- The gap these fill: Roslyn reports diagnostics only for OPEN files, so ]e/[e and Trouble
      -- can't see an error in a file you've never visited — the classic "it builds red but the
      -- editor looks clean" situation. These ask the server for the entire solution, load each
      -- offending file, and (via setqflist above) fill the quickfix list so ]q/[q and <leader>xQ
      -- walk them. Under LazyVim's <leader>x "diagnostics/quickfix" group; xe/xw are both free.
      vim.keymap.set("n", "<leader>xe", "<cmd>Dotnet diagnostic errors<cr>", { desc = "Solution Errors (.NET)" })
      vim.keymap.set("n", "<leader>xw", "<cmd>Dotnet diagnostic warnings<cr>", {
        desc = "Solution Errors + Warnings (.NET)",
      })
      -- Roslyn only re-analyzes on an in-buffer edit — a file changed by something OTHER than
      -- typing in it (an external tool, `git checkout`, a branch switch with
      -- restart_roslyn_on_branch_change left off above) can sit stale until some unrelated edit
      -- "wakes it up" (upstream-acknowledged: GustavEikaas/easy-dotnet.nvim#846, no auto-refresh
      -- exists for this case). `:Dotnet lsp restart` is the manual nudge — heavier than an edit,
      -- lighter than reopening Neovim.
      vim.keymap.set("n", "<leader>xR", "<cmd>Dotnet lsp restart<cr>", {
        desc = "Restart Roslyn — force stale diagnostics to refresh (.NET)",
      })
      vim.keymap.set("n", "<leader>xi", "<cmd>DotnetLint<cr>", {
        desc = "Full-Severity Scan incl. Info (.NET)",
      })

      -- Parity with neotest's <leader>ts summary. Buffer-local so it only shadows the neotest key
      -- in .NET buffers — and it's the key that makes the runner discover tests, which is what
      -- registers the <leader>tr/tt/td/to buffer maps configured above.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("easy_dotnet_testrunner_key", { clear = true }),
        pattern = { "cs", "fsharp", "razor" },
        callback = function(args)
          vim.keymap.set("n", "<leader>ts", "<cmd>Dotnet testrunner<cr>", {
            buffer = args.buf,
            desc = "Test Runner (.NET)",
          })
          -- Buffer-local so it only shadows LazyVim's global <leader>cF (conform "format
          -- injected langs") inside .NET buffers, where that command is inert anyway (no
          -- injected languages in .cs/.razor).
          vim.keymap.set("n", "<leader>cF", "<cmd>DotnetFormat<cr>", {
            buffer = args.buf,
            desc = "Format Solution (dotnet format)",
          })
          -- Same key the LazyVim TypeScript extra uses for "Organize Imports", so it carries over.
          -- `:Dotnet lsp fixusings` (easy-dotnet #1094) removes every unnecessary using in the file.
          vim.keymap.set("n", "<leader>co", "<cmd>Dotnet lsp fixusings<cr>", {
            buffer = args.buf,
            desc = "Remove Unused Usings (.NET)",
          })
        end,
      })
    end,
  },
}
