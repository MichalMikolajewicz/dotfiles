-- In-editor test runner. LazyVim's `test.core` extra (enabled in lazyvim.json)
-- provides neotest core + the <leader>t keymaps: tt file, tr nearest, tT all files,
-- to output, tO output panel, ts summary, tS stop, tl last, td debug nearest.
-- Here we only register the language adapters.
--
--   neotest-vitest → JS/TS (Vite/Vitest projects)
--
-- C#/.NET deliberately does NOT go through neotest: easy-dotnet has its own test runner with
-- solution/project discovery, gutter signs and a stacktrace peek that neotest can't match, so
-- plugins/csharp.lua sets `neotest_integration = false` and keeps it. (Issafalcon/neotest-dotnet
-- is a non-starter anyway — nil-context crash in results().) The .cs buffer keymaps easy-dotnet
-- registers are aliased onto the same <leader>t* keys listed above, so the muscle memory carries
-- over; see the `mappings` block in plugins/csharp.lua.

return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "marilari88/neotest-vitest",
    },
    -- MUST be a plain table, not `opts = function() return {...} end`. lazy.nvim treats a
    -- value RETURNED from an opts function as a full replacement of the accumulated opts
    -- (lazy/core/plugin.lua: `ret = values(root, ret) or ret`), not a merge — which silently
    -- discarded test.core's `status.virtual_text`, `output.open_on_run` and its Trouble-based
    -- `quickfix.open`. A table deep-merges instead, so those defaults survive.
    opts = {
      -- Adapter given as name → config: test.core's config() requires the module and calls
      -- it with the config for us (extras/test/core.lua), so no require() at spec-eval time.
      adapters = { ["neotest-vitest"] = {} },
      -- Watch mode off: it re-runs on every keystroke-triggered save and, in a monorepo,
      -- spawns a vitest process per workspace. Run explicitly, or <leader>tw per file.
      watch = { enabled = false },
    },
  },
}
