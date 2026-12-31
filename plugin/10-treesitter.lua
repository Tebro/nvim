-- Must be defined before vim.pack.add so it also fires on first install
vim.api.nvim_create_autocmd('PackChanged', {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == 'nvim-treesitter' and (kind == 'install' or kind == 'update') then
			if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
			vim.cmd('TSUpdate')
		end
	end,
})

vim.pack.add({
	"https://github.com/nvim-treesitter/nvim-treesitter",
})

-- Async; no-op for parsers already installed
require('nvim-treesitter').install {
	"c",
	"lua",
	"rust",
	"go",
	"typescript",
	"tsx",
	"javascript",
	"html",
	"bash",
	"json",
	"make",
}

-- Start treesitter for any filetype that has a parser
vim.api.nvim_create_autocmd('FileType', {
	callback = function(ev)
		if not pcall(vim.treesitter.start, ev.buf) then return end
		vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
		vim.wo[0][0].foldmethod = 'expr'
		vim.wo[0][0].foldlevel = 99
	end,
})
