local function encode(value)
  return (value:gsub("[\\/:]+", "%%"))
end

local function project(dir)
  local function git(...)
    local result = vim.system({ "git", "-C", dir, ... }, { text = true }):wait()
    if result.code == 0 then
      return result.stdout:gsub("\n$", "")
    end
  end

  local root = git("rev-parse", "--show-toplevel")
  local branch = root and git("symbolic-ref", "--quiet", "--short", "HEAD")
  local prefix = require("persistence.config").options.dir .. encode(root or dir)
  return prefix .. (branch and "%%" .. encode(branch) or "") .. ".vim", prefix
end

return {
  "folke/persistence.nvim",
  event = "VimEnter",
  opts = { branch = true },
  config = function(_, opts)
    local persistence = require("persistence")
    persistence.setup(opts)

    local arg = vim.fn.argv(0)
    local directory = vim.fn.isdirectory(arg) == 1
    local start = directory and vim.fs.normalize(vim.fn.fnamemodify(arg, ":p")) or vim.fn.getcwd()
    local startup, prefix = project(start)

    if directory then
      -- Clear the placeholder just as Snacks normally does on the first BufEnter.
      local buf = vim.fn.bufnr(start)
      if buf ~= -1 and vim.fn.isdirectory(vim.api.nvim_buf_get_name(buf)) == 1 then
        vim.api.nvim_buf_set_name(buf, "")
      end
      Snacks.config.explorer.enabled = true
      Snacks.explorer.setup()
    end

    -- persistence.save() calls current() on exit, even after a checkout or :cd.
    persistence.current = function()
      return startup
    end

    local function newest(key)
      for _, path in ipairs(persistence.list()) do
        if path == key .. ".vim" or vim.startswith(path, key .. "%%") then
          return path
        end
      end
    end

    local function restore(path)
      if path and vim.fn.filereadable(path) == 1 then
        -- A session's :only must run from a normal window.
        local explorer_dir
        for _, explorer in ipairs(Snacks.picker.get({ source = "explorer" })) do
          explorer_dir = explorer:cwd()
          explorer:close()
        end
        persistence.fire("LoadPre")
        vim.cmd("silent! source " .. vim.fn.fnameescape(path))
        persistence.fire("LoadPost")
        if explorer_dir then
          vim.schedule(function()
            if not Snacks.picker.get({ source = "explorer" })[1] then
              Snacks.explorer({ cwd = explorer_dir, focus = false })
            end
          end)
        end
      end
    end

    persistence.load = function(load_opts)
      local path, key = project(vim.fn.getcwd())
      if load_opts and load_opts.last then
        path = newest(key)
        if not path then
          vim.notify("No session for this project", vim.log.levels.INFO)
          return
        end
      end
      restore(path)
    end

    if vim.fn.argc() == 0 or directory then
      vim.schedule(function()
        local path = vim.fn.filereadable(startup) == 1 and startup or newest(prefix)
        restore(path)
        if directory and not Snacks.picker.get({ source = "explorer" })[1] then
          Snacks.explorer({ cwd = start, focus = not path })
        end
      end)
    end
  end,
}
