return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      -- css/scss/latex: used by Snacks.image (latex for math, css/scss for style blocks).
      -- c_sharp: NOT in LazyVim's default list. It's usually already on disk (easy-dotnet pulls
      -- it in implicitly), which is exactly why it needs listing — otherwise a fresh machine
      -- silently gets no C# highlighting until something happens to install it.
      ensure_installed = { "c_sharp", "css", "latex", "scss" },
    },
  },
}
