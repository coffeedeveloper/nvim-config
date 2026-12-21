return {
  "nvim-neotest/neotest",
  dependencies = { "marilari88/neotest-vitest", "nvim-neotest/neotest-jest" },
  opts = function(_, opts)
    local skip = { [".git"] = true, [".venv"] = true, node_modules = true, __pycache__ = true, [".next"] = true }
    opts.discovery = {
      filter_dir = function(name)
        return not skip[name]
      end,
    }
    opts.adapters["neotest-golang"] = { dap_mode = "dap-go" }
    opts.adapters["neotest-python"].python = function(root)
      return require("config.python").interpreter(root) or require("neotest-python.base").get_python_command(root)
    end
    opts.adapters["neotest-vitest"] = {}
    opts.adapters["neotest-jest"] = {
      -- The adapter's default vim.fn.glob fails inside a fast event on Nvim 0.13.
      jestConfigFile = function(path)
        return vim.fs.find(function(name)
          return name:match("^jest%.config%.[cm]?[jt]s$") or name == "jest.config.json"
        end, { path = vim.fs.dirname(path), upward = true, type = "file" })[1]
      end,
    }
  end,
}
