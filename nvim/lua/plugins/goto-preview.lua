-- Peek definition/type/implementation in a floating window without leaving your cursor
-- position. Answers "I have `x: Product`, show me Product's shape" — `gpt` opens the interface
-- body right there; `gP` dismisses it. This is what `gy` (jump to type def) can't do: gy moves
-- you away from where you were, this doesn't.
return {
  {
    "rmagatti/goto-preview",
    dependencies = { "rmagatti/logger.nvim" },
    opts = {
      focus_on_open = true,
      dismiss_on_move = false,
      -- Default height (15) clips a type/interface with more than a dozen or so members —
      -- since it's a real buffer (not a truncated popup), it's fully scrollable with j/k/<C-d>,
      -- but bumping this means most types are visible in full without needing to.
      width = 140,
      height = 35,
      -- Snacks for the references-list UI. (LazyVim's *picker* here is actually fzf-lua,
      -- because lazyvim.json pins install_version = 7 and that predates the switch to
      -- snacks.picker — but goto-preview's snacks provider is independent of that choice and
      -- snacks is installed regardless, so this stays the right call. Not telescope: it isn't
      -- installed and would be a dependency added for one list.)
      references = { provider = "snacks" },
    },
    keys = {
      { "gpd", function() require("goto-preview").goto_preview_definition() end, desc = "Preview Definition" },
      { "gpt", function() require("goto-preview").goto_preview_type_definition() end, desc = "Preview Type Definition" },
      { "gpi", function() require("goto-preview").goto_preview_implementation() end, desc = "Preview Implementation" },
      { "gpr", function() require("goto-preview").goto_preview_references() end, desc = "Preview References" },
      { "gP", function() require("goto-preview").close_all_win() end, desc = "Close Preview Windows" },
    },
  },
}
