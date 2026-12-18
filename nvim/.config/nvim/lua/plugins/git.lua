return {
	{
		"lewis6991/gitsigns.nvim",
		config = function()
			require("gitsigns").setup({
				current_line_blame = true, -- Toggle with `:Gitsigns toggle_current_line_blame`
				current_line_blame_opts = {
					virt_text = true,
					virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
					delay = 1000,
					ignore_whitespace = false,
					virt_text_priority = 100,
					use_focus = true,
				},
			})
      -- Word diff regions default to TermCursor (reverse video), which is harsh. Use dim backgrounds
      -- instead. Added regions also get a light foreground, since syntax greens (strings) blend into the green background. Reapplied after any colorscheme change.
      local function word_diff_highlights()
        vim.api.nvim_set_hl(0, "GitSignsAddInline", { bg = "#1e4a2c", fg = "#d4f5dc" })
        vim.api.nvim_set_hl(0, "GitSignsChangeInline", { bg = "#1c3f5e" })
        vim.api.nvim_set_hl(0, "GitSignsDeleteInline", { bg = "#5a2430" })
      end
      word_diff_highlights()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = word_diff_highlights })

      vim.keymap.set("n", "<leader>gp", ":Gitsigns preview_hunk<CR>", { desc = "Git preview hunk" })
      vim.keymap.set("n", "<leader>gr", ":Gitsigns reset_hunk<CR>", { desc = "Git reset hunk" })

      -- Branch review (see config/branch_review.lua)
      local review = require("config.branch_review")
      local gs = require("gitsigns")
      vim.keymap.set("n", "<leader>gf", review.files, { desc = "Git branch changed files" })
      vim.keymap.set("n", "<leader>gb", review.toggle_gitsigns_base, { desc = "Git toggle diff base (branch/HEAD)" })
      vim.keymap.set("n", "<leader>gD", review.diffview, { desc = "Git diffview vs default branch" })
      vim.keymap.set("n", "]h", function() gs.nav_hunk("next") end, { desc = "Next hunk" })
      vim.keymap.set("n", "[h", function() gs.nav_hunk("prev") end, { desc = "Prev hunk" })
      vim.keymap.set("n", "<leader>gv", review.toggle_review_mode, { desc = "Git review mode (branch base + deleted lines + word diff)" })
		end,
	},
  {
    "sindrets/diffview.nvim",
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Open diffview" },
    },
    opts = {
      enhanced_diff_hl = true, -- distinguish "deleted" from "changed-to" regions
      view = {
        default = { layout = "diff2_horizontal", winbar_info = true },
        merge_tool = {
          layout = "diff3_mixed", -- OURS | THEIRS on top, merge result below
          disable_diagnostics = true,
          winbar_info = true,
        },
        file_history = { layout = "diff2_horizontal", winbar_info = true },
      },
      hooks = {
        diff_buf_read = function(bufnr)
          vim.opt_local.wrap = false
          vim.opt_local.list = false
          vim.opt_local.cursorline = true
          vim.opt_local.number = true
          vim.opt_local.relativenumber = false
        end,
      },
    },
  },
	{
		"ruifm/gitlinker.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		keys = {
			{
				mode = "n",
				desc = "[G]it [Y]ank a permalink to file",
				silent = true,
				"<leader>gy",
				function()
					require("gitlinker").get_buf_range_url("n")
				end,
			},
			{
				mode = "v",
				desc = "[G]it [Y]ank a permalink to selected lines",
				silent = true,
				"<leader>gy",
				function()
					require("gitlinker").get_buf_range_url("v")
				end,
			},
			{
				mode = "n",
				desc = "[G]it open file in browser",
				silent = true,
				"<leader>gY",
				function()
					local gitlinker = require("gitlinker")
					local actions = require("gitlinker.actions")
					gitlinker.get_buf_range_url("n", { action_callback = actions.open_in_browser })
				end,
			},
			{
				mode = "v",
				desc = "[G]it open lines in browser",
				silent = true,
				"<leader>gY",
				function()
					local gitlinker = require("gitlinker")
					local actions = require("gitlinker.actions")
					gitlinker.get_buf_range_url("v", { action_callback = actions.open_in_browser })
				end,
			},
		},
		opts = {},
	},
}
