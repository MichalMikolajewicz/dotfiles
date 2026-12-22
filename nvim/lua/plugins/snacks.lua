-- Snacks derives lazygit's selected-row color from the `Visual` highlight group
-- by default. Under gruvbox-material that bg (#45403d) is too close to Normal's
-- bg (#282828) to read as a selection, so give lazygit its own high-contrast
-- highlight instead of touching `Visual` (which is fine for normal editing).
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("snacks_lazygit_theme", { clear = true }),
  callback = function()
    vim.api.nvim_set_hl(0, "SnacksLazygitSelectedLine", { bg = "#d8a657", fg = "#282828" })
  end,
})
vim.api.nvim_set_hl(0, "SnacksLazygitSelectedLine", { bg = "#d8a657", fg = "#282828" })

return {
  -- Snacks.image picks terminals by name and doesn't know Rex, which is built on libghostty and
  -- answers the kitty graphics queries (including the unicode placeholders inline images need).
  -- The name comes from the terminal's own XTVERSION reply, so this also works over SSH.
  {
    "folke/snacks.nvim",
    opts = function()
      table.insert(require("snacks.image.terminal").envs(), {
        name = "rex",
        terminal = "rex",
        supported = true,
        placeholders = true,
      })
    end,
  },
  {
    "folke/snacks.nvim",
    opts = {
      image = { enabled = true },
      -- Fully disabled: it animates ANY topline change bigger than one line
      -- (snacks/scroll.lua `M.check`), so counted motions like `123j`, gg/G, {/},
      -- <C-d>/<C-u> etc. all became slow ~200ms flights instead of instant jumps.
      scroll = { enabled = false },
      lazygit = {
        theme = {
          selectedLineBgColor = { bg = "SnacksLazygitSelectedLine" },
          selectedRangeBgColor = { bg = "SnacksLazygitSelectedLine" },
        },
      },
    },
  },
}
