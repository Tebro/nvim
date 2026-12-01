vim.pack.add({
	"https://github.com/catppuccin/nvim",
	"https://github.com/arcticicestudio/nord-vim",
	"https://github.com/oskarnurm/koda.nvim",
})

-- Follow the Omarchy theme. Every Omarchy theme (or the aether template Omarchy
-- generates for themes without one) leaves a lazy.nvim spec at
-- ~/.local/state/omarchy/current/theme/neovim.lua: one or more colorscheme plugins
-- plus a LazyVim entry naming the colorscheme. Translate that to vim.pack, and
-- re-apply when `omarchy theme set` changes it. Falls back to catppuccin.
local FALLBACK = "catppuccin"
local state_dir = vim.fn.expand("~/.local/state/omarchy/current")
local theme_file = state_dir .. "/theme/neovim.lua"

local function module_name(spec, repo)
	if spec.main then return spec.main end
	local name = spec.name or repo:match("[^/]+$")
	return (name:gsub("%.nvim$", ""):gsub("%-nvim$", ""):gsub("^nvim%-", ""))
end

local function apply_omarchy_theme()
	local chunk = vim.fn.filereadable(theme_file) == 1 and loadfile(theme_file)
	local ok, specs = pcall(chunk or error)
	if not ok or type(specs) ~= "table" then
		pcall(vim.cmd.colorscheme, FALLBACK)
		return
	end

	local colorscheme, plugins = nil, {}
	for _, spec in ipairs(specs) do
		local repo = type(spec) == "table" and spec[1]
		if repo == "LazyVim/LazyVim" then
			colorscheme = spec.opts and spec.opts.colorscheme
		elseif type(repo) == "string" and repo:find("/") then
			table.insert(plugins, { spec = spec, repo = repo })
		end
	end

	local pack = {}
	for _, p in ipairs(plugins) do
		table.insert(pack, {
			src = "https://github.com/" .. p.repo,
			name = p.spec.name,
			version = p.spec.branch or p.spec.tag,
		})
	end
	pcall(vim.pack.add, pack, { confirm = false })

	for _, p in ipairs(plugins) do
		if type(p.spec.config) == "function" then
			pcall(p.spec.config, p.spec, p.spec.opts or {})
		elseif p.spec.opts then
			local has, mod = pcall(require, module_name(p.spec, p.repo))
			if has and type(mod.setup) == "function" then pcall(mod.setup, p.spec.opts) end
		end
	end

	vim.cmd("highlight clear")
	if not (colorscheme and pcall(vim.cmd.colorscheme, colorscheme)) then
		pcall(vim.cmd.colorscheme, FALLBACK)
	end
end

apply_omarchy_theme()
vim.api.nvim_create_user_command("OmarchyTheme", apply_omarchy_theme, { desc = "Re-apply the Omarchy theme" })

-- Live switch: `omarchy theme set` rewrites theme.name and swaps theme/ in this dir.
local watcher = vim.uv.new_fs_event()
local pending = vim.uv.new_timer()
if watcher and vim.fn.isdirectory(state_dir) == 1 then
	watcher:start(state_dir, {}, function(err, fname)
		if err or not (fname == "theme.name" or fname == "theme") then return end
		pending:stop()
		pending:start(400, 0, vim.schedule_wrap(apply_omarchy_theme))
	end)
end
