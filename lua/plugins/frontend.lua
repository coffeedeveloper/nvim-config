local web_filetypes = {
  "astro",
  "css",
  "graphql",
  "html",
  "javascript",
  "javascriptreact",
  "json",
  "jsonc",
  "less",
  "markdown",
  "markdown.mdx",
  "scss",
  "svelte",
  "typescript",
  "typescriptreact",
  "vue",
  "yaml",
}

local biome_roots = { "biome.json", "biome.jsonc", ".biome.json", ".biome.jsonc" }
local oxc_roots = {
  ".oxfmtrc.json",
  ".oxfmtrc.jsonc",
  "oxfmt.config.ts",
}

local function ts_runtime()
  local file = vim.api.nvim_buf_get_name(0)
  for dir in vim.fs.parents(file) do
    local tsx = dir .. "/node_modules/.bin/tsx"
    if vim.fn.executable(tsx) == 1 then
      return tsx
    end
    if vim.uv.fs_stat(dir .. "/.git") then
      break
    end
  end
  return vim.fn.executable("tsx") == 1 and "tsx" or "node"
end

return {
  {
    "mfussenegger/nvim-dap",
    opts = function()
      local dap = require("dap")
      for _, ft in ipairs({ "typescript", "typescriptreact", "javascript", "javascriptreact" }) do
        local configs = dap.configurations[ft]
        for _, config in ipairs(configs) do
          if config.type == "pwa-node" and ft:match("^typescript") then
            config.runtimeExecutable = config.request == "launch" and ts_runtime or nil
          end
        end
        table.insert(configs, {
          name = "Chrome: debug dev server",
          type = "pwa-chrome",
          request = "launch",
          url = function()
            local url = vim.fn.input("Dev server URL: ", "http://localhost:5173")
            return url ~= "" and url or dap.ABORT
          end,
          webRoot = function()
            return vim.fs.root(0, "package.json") or LazyVim.root()
          end,
          sourceMaps = true,
        })
      end
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}

      for _, ft in ipairs(web_filetypes) do
        opts.formatters_by_ft[ft] = function(bufnr)
          if vim.fs.root(bufnr, biome_roots) then
            return { "biome-check" }
          end
          if vim.fs.root(bufnr, oxc_roots) then
            return { "oxfmt" }
          end
          return { "prettier" }
        end
      end
    end,
  },
}
