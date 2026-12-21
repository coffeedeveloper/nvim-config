return {
  "neovim/nvim-lspconfig",
  opts = function(_, opts)
    local kind_filter = LazyVim.config.kind_filter
    local kinds = type(kind_filter) == "table" and kind_filter.default
    if type(kinds) == "table" and not vim.tbl_contains(kinds, "Variable") then
      table.insert(kinds, "Variable")
    end

    -- 禁用 LazyVim 默认的 <C-k> signature help（insert mode）
    opts.servers = opts.servers or {}
    opts.servers["*"] = opts.servers["*"] or {}
    opts.servers["*"].keys = opts.servers["*"].keys or {}
    table.insert(opts.servers["*"].keys, { "<c-k>", false, mode = "i" })

    table.insert(opts.servers["*"].keys, {
      "<c-g>k",
      vim.lsp.buf.signature_help,
      mode = "i",
      desc = "Signature Help",
      has = "signatureHelp",
    })

    -- The native TypeScript server shares this settings namespace with JavaScript.
    local tsc = opts.servers.tsc
    if tsc then
      tsc.settings = vim.tbl_deep_extend("force", tsc.settings or {}, {
        ["js/ts"] = {
          inlayHints = {
            variableTypes = { enabled = true },
            parameterNames = { enabled = "all" },
            functionLikeReturnTypes = { enabled = true },
          },
        },
      })
    end

    opts.servers.pyright = opts.servers.pyright or {}
    opts.servers.pyright.before_init = function(_, config)
      local python = require("config.python").interpreter(config.root_dir)
      if python then
        config.settings.python = config.settings.python or {}
        config.settings.python.pythonPath = config.settings.python.pythonPath or python
      end
    end
    return opts
  end,
}
