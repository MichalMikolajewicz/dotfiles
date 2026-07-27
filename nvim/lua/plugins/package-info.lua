-- Dependency versions inline in package.json: shows the installed version next to each dep
-- and flags the ones with a newer release, plus install/update/delete/pin from the buffer.
-- This is the npm counterpart to the NuGet outdated keys easy-dotnet gives .csproj
-- (<leader>pu / <leader>pa in csharp.lua) — same question ("what's stale here?"), same place.
--
-- Package manager is auto-detected from the lockfile (pnpm-lock.yaml / package-lock.json /
-- yarn.lock / bun.lock), so nothing to configure. CAVEAT for pnpm workspaces: resolving the
-- `catalog:` protocol needs `yq` on PATH; without it those specific entries just show no
-- version rather than erroring — literal versions elsewhere in the file still resolve.
return {
  {
    "vuki656/package-info.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    -- Only ever useful in a package.json buffer. lazy.nvim parses "<Event> <pattern>"
    -- (lazy/core/handler/event.lua:46), so this is a real pattern-scoped autocmd, not a
    -- load on every json file.
    event = "BufRead package.json",
    opts = {
      -- Only mark lines that need action — an "up to date" annotation on every one of 60
      -- deps is noise that trains you to stop reading the column.
      hide_up_to_date = true,
      -- Skip canary/next/alpha tags in the version picker (e.g. next-11.1.3-canary3).
      hide_unstable_versions = true,
    },
    config = function(_, opts)
      local pi = require("package-info")
      pi.setup(opts)

      -- Buffer-local keys, not global ones: <leader>p* already belongs to easy-dotnet's
      -- NuGet outdated actions (csharp.lua), and these commands are meaningless outside
      -- package.json anyway. Nested under <leader>c (code) where <leader>cp was free.
      local function map_buf(buf)
        local function m(lhs, fn, desc)
          vim.keymap.set("n", lhs, fn, { buffer = buf, silent = true, desc = desc })
        end
        m("<leader>cpt", pi.toggle, "Toggle Dependency Versions")
        m("<leader>cpu", pi.update, "Update Dependency On Line")
        m("<leader>cpc", pi.change_version, "Change Dependency Version")
        m("<leader>cpi", pi.install, "Install New Dependency")
        m("<leader>cpd", pi.delete, "Delete Dependency On Line")
      end

      vim.api.nvim_create_autocmd("BufRead", {
        pattern = "package.json",
        group = vim.api.nvim_create_augroup("package-info-keys", { clear = true }),
        callback = function(ev)
          map_buf(ev.buf)
        end,
      })

      -- The autocmd above is created *by* the BufRead that loaded this plugin, so it can
      -- never fire for the buffer we're already in. Map that one directly.
      if vim.fn.expand("%:t") == "package.json" then
        map_buf(0)
      end
    end,
  },
}
