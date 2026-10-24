if vim.fn.has("mac") ~= 1 then
  return
end

local default_source = "com.apple.keylayout.ABC"

local function warn(message)
  vim.schedule(function()
    vim.notify(message, vim.log.levels.WARN, { title = "Input method" })
  end)
end

if vim.fn.executable("macism") ~= 1 then
  warn("macism is unavailable; automatic input switching is disabled.")
  return
end

local function valid_source(source)
  return type(source) == "string" and #source >= 1 and #source <= 256 and source:match("^[%w%.:_%-]+$") ~= nil
end

local function switch(source)
  if not valid_source(source) then
    warn("Invalid input source identifier; switch skipped.")
    return
  end
  local ok = pcall(vim.fn.system, { "macism", source })
  if not ok or vim.v.shell_error ~= 0 then
    warn("macism failed to switch to " .. source)
  end
end

local function save_and_switch()
  local ok, output = pcall(vim.fn.system, { "macism" })
  if ok and vim.v.shell_error == 0 and valid_source(vim.trim(output)) then
    vim.g.nvim_input_source_before_insert = vim.trim(output)
  else
    warn("macism failed to read a valid input source.")
  end
  switch(default_source)
end

local group = vim.api.nvim_create_augroup("nvim_input_method", { clear = true })
vim.api.nvim_create_autocmd({ "VimEnter", "InsertLeave" }, {
  group = group,
  callback = save_and_switch,
})
vim.api.nvim_create_autocmd("InsertEnter", {
  group = group,
  callback = function()
    local source = vim.g.nvim_input_source_before_insert
    if source and source ~= default_source then
      switch(source)
    end
  end,
})
vim.api.nvim_create_autocmd("CmdlineLeave", {
  group = group,
  callback = function()
    switch(default_source)
  end,
})
