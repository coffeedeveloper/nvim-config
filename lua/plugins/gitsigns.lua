local function line_highlights()
  local colors = vim.o.background == "light" and { add = "#e8f2e6", change = "#e7edf7" }
    or { add = "#26352d", change = "#293246" }
  vim.api.nvim_set_hl(0, "GitSignsAddLn", { bg = colors.add })
  vim.api.nvim_set_hl(0, "GitSignsChangeLn", { bg = colors.change })
end

return {
  "lewis6991/gitsigns.nvim",
  opts = {
    linehl = true,
    current_line_blame = true,
    current_line_blame_opts = {
      virt_text = true,
      virt_text_pos = "eol",
      delay = 300,
      ignore_whitespace = false,
    },
    current_line_blame_formatter = "  <author>, <author_time:%Y-%m-%d> · <summary>",
  },
  config = function(_, opts)
    require("gitsigns").setup(opts)
    line_highlights()
    local group = vim.api.nvim_create_augroup("gitsigns_line_highlights", { clear = true })
    vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = line_highlights })
    vim.api.nvim_create_autocmd("OptionSet", {
      group = group,
      pattern = "background",
      callback = line_highlights,
    })
  end,
  keys = {
    {
      "<leader>ub",
      function()
        require("gitsigns").toggle_current_line_blame()
      end,
      desc = "Toggle Line Blame",
    },
  },
}
