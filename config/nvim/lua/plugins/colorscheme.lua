-- Wires up ../colors/braun.lua as LazyVim's active colorscheme.
-- ../lua/plugins/example.lua is LazyVim's inert stock example (guarded by
-- `if true then return {} end`) and is left alone; this is the real config.
return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "braun",
    },
  },
}
