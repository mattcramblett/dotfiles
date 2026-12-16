-- Helpers for reviewing the current branch against its default branch, PR style.
local M = {}

local function git(args)
	local out = vim.fn.systemlist(vim.list_extend({ "git" }, args))
	if vim.v.shell_error ~= 0 then
		return nil
	end
	return out
end

local function default_base()
	local head = git({ "symbolic-ref", "--short", "refs/remotes/origin/HEAD" })
	if head and head[1] then
		return head[1]
	end
	for _, ref in ipairs({ "origin/main", "origin/master", "main", "master" }) do
		if git({ "rev-parse", "--verify", "--quiet", ref }) then
			return ref
		end
	end
end

-- Returns { base = "origin/main", merge_base = "<sha>", root = "/repo" } or nil.
local function context()
	local root = git({ "rev-parse", "--show-toplevel" })
	if not root then
		vim.notify("Not in a git repository", vim.log.levels.WARN)
		return nil
	end
	local base = default_base()
	local mb = base and git({ "merge-base", base, "HEAD" })
	if not mb then
		vim.notify("Could not find a merge base with the default branch", vim.log.levels.WARN)
		return nil
	end
	return { base = base, merge_base = mb[1], root = root[1] }
end

-- Telescope picker of files changed on this branch (committed and uncommitted).
function M.files()
	local ctx = context()
	if not ctx then
		return
	end
	local lines = git({ "diff", "--name-status", "--no-renames", "--diff-filter=d", ctx.merge_base })
	if not lines or #lines == 0 then
		vim.notify("No changes against " .. ctx.base, vim.log.levels.INFO)
		return
	end

	local results = {}
	for _, line in ipairs(lines) do
		local status, file = line:match("^(%S+)%s+(.+)$")
		if status then
			table.insert(results, { status = status, file = file, path = ctx.root .. "/" .. file })
		end
	end

	local pickers = require("telescope.pickers")
	local finders = require("telescope.finders")
	local conf = require("telescope.config").values
	local previewers = require("telescope.previewers")
	local putils = require("telescope.previewers.utils")

	pickers
		.new({}, {
			prompt_title = "Changed vs " .. ctx.base,
			finder = finders.new_table({
				results = results,
				entry_maker = function(item)
					return {
						value = item,
						display = item.status .. " " .. item.file,
						ordinal = item.file,
						filename = item.path,
					}
				end,
			}),
			sorter = conf.generic_sorter({}),
			previewer = vim.fn.executable("delta") == 1 and previewers.new_termopen_previewer({
				title = "Diff",
				get_command = function(entry)
					return {
						"sh",
						"-c",
						'git -C "$1" diff "$2" -- "$3" | delta --paging=never',
						"sh",
						ctx.root,
						ctx.merge_base,
						entry.value.file,
					}
				end,
			}) or previewers.new_buffer_previewer({
				title = "Diff",
				define_preview = function(self, entry)
					putils.job_maker(
						{ "git", "-C", ctx.root, "diff", ctx.merge_base, "--", entry.value.file },
						self.state.bufnr,
						{
							callback = function(bufnr, content)
								if content then
									putils.regex_highlighter(bufnr, "diff")
								end
							end,
						}
					)
				end,
			}),
		})
		:find()
end

-- Point gitsigns at the merge base (signs, hunk nav, previews all compare to it), or back to HEAD.
local base_active = false
local function set_base(enable)
	local gs = require("gitsigns")
	if not enable then
		gs.change_base(nil, true)
		base_active = false
		return true
	end
	local ctx = context()
	if not ctx then
		return false
	end
	gs.change_base(ctx.merge_base, true)
	base_active = true
	vim.notify("Gitsigns base: merge-base with " .. ctx.base)
	return true
end

function M.toggle_gitsigns_base()
	set_base(not base_active)
	if not base_active then
		vim.notify("Gitsigns base: HEAD")
	end
end

-- Review mode: merge-base diff plus deleted lines and word diff, all on or all off.
local review_active = false
function M.toggle_review_mode()
	local gs = require("gitsigns")
	local enable = not review_active
	if enable and not set_base(true) then
		return
	end
	if not enable then
		set_base(false)
	end
	gs.toggle_deleted(enable)
	gs.toggle_word_diff(enable)
	review_active = enable
	vim.notify("Review mode: " .. (enable and "on" or "off"))
end

-- Full diffview of the branch, PR style (three-dot), with local files on the right.
function M.diffview()
	local ctx = context()
	if ctx then
		vim.cmd("DiffviewOpen " .. ctx.base .. "...HEAD --imply-local")
	end
end

return M
