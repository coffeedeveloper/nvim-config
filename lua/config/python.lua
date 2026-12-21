local M = {}

-- venv-selector exports the selected environment to the Neovim process.
function M.interpreter(root)
  local env = vim.env.VIRTUAL_ENV or vim.env.CONDA_PREFIX
  if env and vim.uv.fs_access(env .. "/bin/python", "X") then
    return env .. "/bin/python"
  end
  if root then
    for _, name in ipairs({ ".venv", "venv", "env", ".env" }) do
      local path = root .. "/" .. name .. "/bin/python"
      if vim.uv.fs_access(path, "X") then
        return path
      end
    end
  end
end

return M
