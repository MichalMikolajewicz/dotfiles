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
        managed_terminal = {
          auto_hide = true, -- auto hides terminal if exit code is 0
          auto_hide_delay = 1000, -- delay before auto hiding, 0 = instant
          mappings = {
            next_tab = { lhs = "<Tab>", desc = "Next terminal tab" },
            prev_tab = { lhs = "<S-Tab>", desc = "Previous terminal tab" },
            new_terminal = { lhs = "+", desc = "New user terminal" },
            close_terminal = { lhs = "X", desc = "Close current terminal tab" },
            hide_panel = { lhs = "q", desc = "Hide terminal panel" },
          },
        },
        -- Optional configuration for external terminals (matches nvim-dap structure)
        external_terminal = nil,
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
          razor = {
            enabled = true,
            html = {
              enabled = true,
              cmd = nil, -- Auto-detect project node_modules/.bin/vscode-html-language-server, then PATH
              request_timeout = 5000,
            },
          },
          config = {},
        },
        debugger = {
          -- Path to custom coreclr DAP adapter
          -- When set, this fully overrides `engine`; easy-dotnet-server uses this binary as-is.
          -- When nil, easy-dotnet-server falls back to its own bundled debugger selected by `engine`.
          bin_path = nil,
          -- Which bundled debugger to use when `bin_path` is nil.
          --   "netcoredbg" (default) — Samsung netcoredbg
          --   "dncdbg"               — viewizard/dncdbg (a fork of netcoredbg with a richer set of features)
          --   "sharpdbg"             — MattParkerDev/sharpdbg (a new debugger written in C#)
          engine = "netcoredbg",
          console = "integratedTerminal", -- Controls where the target app runs: "integratedTerminal" (Neovim buffer) or "externalTerminal" (OS window)
          apply_value_converters = true,
          auto_register_dap = true,
          mappings = {
            open_variable_viewer = { lhs = "T", desc = "open variable viewer" },
          },
        },
        ---@type TestRunnerOptions
        test_runner = {
          auto_start_testrunner = true,
          hide_legend = false,
          -- easy-dotnet owns C# tests. `true` here tells it to SKIP its own .cs buffer keymaps and
          -- gutter signs on the assumption neotest supplies them (test-runner/buffer.lua) — but
          -- test.lua only registers neotest-vitest, so with `true` C# tests were reachable from
          -- NEITHER surface; only the :Dotnet testrunner float worked. Keep this false and let
          -- easy-dotnet register its own; the mappings below move them off the colliding defaults.
          neotest_integration = false,
          ---@type "split" | "vsplit" | "float" | "buf"
          viewmode = "float",
          ---@type number|nil
          vsplit_width = nil,
          ---@type string|nil "topleft" | "topright"
          vsplit_pos = nil,
          icons = {
            passed = "",
            skipped = "",
            failed = "",
            success = "",
            reload = "",
            test = "",
            sln = "󰘐",
            project = "󰘐",
            dir = "",
            package = "",
            class = "",
            build_failed = "󰒡",
          },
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
        new = {
          project = {
            prefix = "sln", -- "sln" | "none"
          },
        },
        csproj_mappings = true,
        fsproj_mappings = true,
        auto_bootstrap_namespace = {
          --block_scoped, file_scoped
          type = "block_scoped",
          enabled = true,
          use_clipboard_json = {
            behavior = "prompt", --'auto' | 'prompt' | 'never',
            register = "+", -- which register to check
          },
        },
        server = {
          use_visual_studio = false, -- Set true for .NET Framework support on Windows
          ---@type nil | "Off" | "Critical" | "Error" | "Warning" | "Information" | "Verbose" | "All"
          log_level = nil,
        },
        -- choose which picker to use with the plugin
        -- possible values are "telescope" | "fzf" | "snacks" | "basic"
        -- if no picker is specified, the plugin will determine
        -- the available one automatically with this priority:
        --  snacks -> fzf -> telescope ->  basic
        picker = "snacks",
        notifications = {
          --Set this to false if you have configured lualine to avoid double logging
          handler = function(start_event)
            local spinner = require("easy-dotnet.ui-modules.spinner").new()
            spinner:start_spinner(function()
              return start_event.job.name
            end)
            ---@param finished_event JobEvent
            return function(finished_event)
              spinner:stop_spinner(finished_event.result.msg, finished_event.result.level)
            end
          end,
        },
        diagnostics = {
          default_severity = "error",
          -- Roslyn only publishes diagnostics for files that are OPEN, so ]e can never reach an
          -- error in a file you haven't visited. `:Dotnet diagnostic` asks the server for the whole
          -- solution instead; setqflist mirrors the result into the quickfix list, which makes
          -- ]q/[q and <leader>xQ work on solution-wide errors. See <leader>xe/<leader>xw below.
          setqflist = true,
        },
        outdated = {
          mappings = {
            upgrade = { lhs = "<leader>pu", desc = "upgrade package under cursor" },
            upgrade_all = { lhs = "<leader>pa", desc = "upgrade all outdated packages" },
          },
        },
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

      -- ── Diagnostics: drop stale snapshot on save (one file at a time) ───────────
      -- Fixes two C# annoyances: errors that only vanish after a rebuild, and the same error
      -- shown twice.
      --
      -- Root cause, and it is NOT the obvious one. easy-dotnet's `:Dotnet diagnostic` looks like
      -- it writes into its own "easy-dotnet-diagnostics" namespace, but that's only a fallback:
      -- when a Roslyn client is attached (always here — preload_roslyn) it overrides the target
      -- with vim.lsp.diagnostic.get_namespace(client.id). Called with no pull_id, that returns the
      -- client's PUSH namespace, "nvim.lsp.easy_dotnet.<id>". Roslyn is a PULL provider, so its
      -- live diagnostics land in "nvim.lsp.easy_dotnet.<id>.<provider_id>" — a DIFFERENT namespace
      -- that never clears the snapshot. Hence: every open file renders each error twice, and fixed
      -- errors linger until the next full workspace run. (An earlier version of this hook cleared
      -- "easy-dotnet-diagnostics", which nothing ever writes to, so it was a silent no-op.)
      --
      -- Clearing the push namespace for the saved buffer keeps the useful half of the workspace
      -- run — solution-wide errors for files you have NOT opened stay put — while letting live
      -- Roslyn own the file in front of you.
      --
      -- Deliberately cheap and per-buffer: it does NOT re-analyze the project (Roslyn does that on
      -- its own schedule), and it only touches the ONE file you just edited/saved, and only when
      -- that namespace actually has something for it. update_in_insert stays OFF so typing is
      -- lag-free; the live LSP re-pulls on InsertLeave, so by the time you :w it's fresh.
      local function clear_snapshot(buf)
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf, name = "easy_dotnet" })) do
          local ok, ns = pcall(vim.lsp.diagnostic.get_namespace, client.id)
          if ok and ns and vim.diagnostic.get(buf, { namespace = ns })[1] then
            vim.diagnostic.reset(ns, buf)
          end
        end
      end
      local diag_augroup = vim.api.nvim_create_augroup("easy_dotnet_diagnostics", { clear = true })
      vim.api.nvim_create_autocmd({ "InsertLeave", "BufWritePost" }, {
        group = diag_augroup,
        pattern = "*.cs",
        callback = function(args) clear_snapshot(args.buf) end,
      })

      vim.api.nvim_create_user_command("Secrets", function()
        dotnet.secrets()
      end, {})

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
        end,
      })
    end,
  },
}
