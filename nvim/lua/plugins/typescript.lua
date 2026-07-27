-- Rewrites cryptic raw TS compiler errors (TS2339, TS7006, ...) into plain English in
-- diagnostics/hover, e.g. "Property 'foo' does not exist on type 'Bar'" gets an added
-- explanation of what that actually means and how to fix it. Auto-attaches to vtsls by default
-- (opts = {} keeps the plugin's defaults, which already include "vtsls" in its server list).
return {
  {
    "dmmulroy/ts-error-translator.nvim",
    ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
    opts = {},
  },
}
