local golangci_configs = { ".golangci.yml", ".golangci.yaml", ".golangci.toml", ".golangci.json" }
local phpcs_configs = { ".phpcs.xml", "phpcs.xml", ".phpcs.xml.dist", "phpcs.xml.dist" }

return {
  {
    "mrcjkb/rustaceanvim",
    opts = {
      server = {
        default_settings = {
          ["rust-analyzer"] = {
            -- Respect the project's default features (some features are mutually exclusive).
            cargo = { allFeatures = false },
            check = { command = "clippy" },
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        php = function(bufnr)
          local root = vim.fs.root(bufnr, { "composer.json" })
          if root and vim.fn.executable(root .. "/vendor/bin/pint") == 1 then
            return { "pint" }
          end
          return { "php_cs_fixer" }
        end,
      },
      formatters = {
        pint = {
          cwd = function(self, ctx)
            return require("conform.util").root_file({ "composer.json" })(self, ctx)
          end,
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        -- gopls and Intelephense still provide diagnostics without a linter config.
        golangcilint = {
          condition = function(ctx)
            local config = vim.fs.root(ctx.filename, golangci_configs)
            if not config then
              return false
            end
            local root = vim.fs.root(ctx.filename, { "go.mod", "go.work" })
            local linter = require("lint").linters.golangcilint
            linter.cwd = root or config
            -- Keep nvim-lint's version-specific flags and replace only its target.
            linter.args[#linter.args] = root and vim.fs.dirname(ctx.filename) or ctx.filename
            return true
          end,
        },
        phpcs = {
          condition = function(ctx)
            return vim.fs.root(ctx.filename, phpcs_configs) ~= nil and vim.fn.executable("php") == 1
          end,
          cmd = function()
            local root = vim.fs.root(0, phpcs_configs)
            local bin = root and (root .. "/vendor/bin/phpcs")
            return bin and vim.fn.executable(bin) == 1 and bin or "phpcs"
          end,
          prepend_args = {
            function()
              local root = vim.fs.root(0, phpcs_configs)
              local config = root and vim.fs.find(phpcs_configs, { path = root, type = "file" })[1]
              return "--standard=" .. assert(config, "PHP_CodeSniffer configuration not found")
            end,
          },
        },
      },
    },
  },
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "php-debug-adapter" } },
  },
  {
    "jay-babu/mason-nvim-dap.nvim",
    -- Language extras already install adapters through Mason; avoid concurrent installs.
    opts = {
      automatic_installation = { exclude = { "php", "delve", "codelldb" } },
      -- nvim-dap-go already registers the Go launch and attach configurations.
      handlers = { delve = function() end },
    },
  },
  {
    "mfussenegger/nvim-dap",
    opts = function()
      local dap = require("dap")
      require("dap-python").resolve_python = function()
        local root = vim.fs.root(0, { "pyproject.toml", "pyrightconfig.json", "setup.py", "requirements.txt", ".git" })
        return require("config.python").interpreter(root or vim.fn.getcwd())
      end
      dap.configurations.php = {
        {
          type = "php",
          request = "launch",
          name = "Listen for Xdebug (9003)",
          hostname = "127.0.0.1",
          port = 9003,
        },
      }
    end,
  },
}
