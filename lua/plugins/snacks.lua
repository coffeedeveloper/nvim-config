local function large_layout()
  return { layout = { width = 0.98, height = 0.98 } }
end

return {
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>ff",
        function()
          local explorer = Snacks.picker.get({ source = "explorer" })[1]
          local item = explorer and explorer:is_focused() and explorer:current()
          local folder = item and item.file and (item.dir and item.file or vim.fs.dirname(item.file))
          Snacks.picker.files({ cwd = folder or LazyVim.root() })
        end,
        desc = "Find Files (Explorer Folder or Root)",
      },
    },
    opts = {
      -- For directory arguments, persistence opens the explorer after session restore.
      explorer = { enabled = vim.fn.isdirectory(vim.fn.argv(0)) == 0 },
      lazygit = { win = { width = 0.98, height = 0.98 } },
      picker = {
        actions = {
          toggle_node_modules = function(picker)
            local exclude = vim.deepcopy(picker.opts.exclude or {})
            local excluded = vim.tbl_contains(exclude, "node_modules")

            if excluded then
              exclude = vim.tbl_filter(function(pattern)
                return pattern ~= "node_modules"
              end, exclude)
              picker.opts.ignored = true
              vim.notify("node_modules shown", vim.log.levels.INFO)
            else
              table.insert(exclude, "node_modules")
              vim.notify("node_modules hidden", vim.log.levels.INFO)
            end

            picker.opts.exclude = exclude
            picker.list:set_target()
            picker:find()
          end,
        },
        sources = {
          explorer = {
            git_status_open = true, -- Keep Git status colors on expanded folders.
            hidden = true,  -- 显示 . 开头的隐藏文件
            ignored = true, -- 显示 .gitignore 中的文件
            exclude = { "node_modules", ".git" },
            win = {
              list = {
                keys = {
                  ["N"] = "toggle_node_modules",
                },
              },
            },
          },
          grep = { layout = large_layout() },
          git_status = { layout = large_layout() },
          files = {
            layout = large_layout(),
            hidden = true,
            ignored = true,
            exclude = { "node_modules", ".git" },
          },
        },
      },
      terminal = {
        win = {
          keys = {
            -- Keep LazyVim's terminal window-navigation keys available nowhere
            -- in terminal-mode, so the shell receives native Ctrl-H/J/K/L.
            nav_h = false,
            nav_j = false,
            nav_k = false,
            nav_l = false,
          },
        },
      },
    },
  },
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        always_show_bufferline = true,
      },
    },
  },
}
