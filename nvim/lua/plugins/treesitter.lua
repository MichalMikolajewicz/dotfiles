return {
  {
    "nvim-treesitter/nvim-treesitter",
    -- Function form that MUTATES opts (returns nothing), so LazyVim's default list and every
    -- extra's additions are kept — see the note in test.lua on why a returned table would replace.
    opts = function(_, opts)
      -- Restricted machines (devpods) have no C compiler, and nvim-treesitter `main` can only
      -- install parsers by compiling them. Without one, LazyVim retries the install on EVERY
      -- startup and shows an "Unmet requirements" error each time. Skip the attempt there: parsers
      -- already on disk (and the ones nvim ships with: c, lua, vim, vimdoc, query, markdown) still
      -- highlight; other filetypes fall back to regex syntax. To get real parsers onto such a box,
      -- copy ~/.local/share/nvim/site/parser/*.so from a Linux machine with the same CPU arch.
      if vim.env.CC == nil and vim.fn.executable("cc") == 0 then
        opts.ensure_installed = {}
        return
      end
      -- css/scss/latex: used by Snacks.image (latex for math, css/scss for style blocks).
      -- c_sharp: NOT in LazyVim's default list. It's usually already on disk (easy-dotnet pulls
      -- it in implicitly), which is exactly why it needs listing — otherwise a fresh machine
      -- silently gets no C# highlighting until something happens to install it.
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "c_sharp", "css", "latex", "scss" })
    end,
  },
}
