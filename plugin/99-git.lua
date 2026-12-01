vim.pack.add({
	"https://github.com/tpope/vim-fugitive",
	"https://github.com/nvim-mini/mini.diff",
	"https://github.com/sindrets/diffview.nvim",
})

vim.keymap.set('n', '<leader>gs', vim.cmd.Git)
require('mini.diff').setup()

require('diffview').setup()
-- <leader>gd: working tree vs index. <leader>gh: history of the current file
-- (<CR> on a commit shows its full diff). <leader>gc: one commit (see below).
vim.keymap.set('n', '<leader>gd', '<cmd>DiffviewOpen<cr>', { desc = 'Diffview: open' })
vim.keymap.set('n', '<leader>gh', '<cmd>DiffviewFileHistory %<cr>', { desc = 'Diffview: file history' })
-- <leader>gc takes the hash under the cursor (fugitive log/blame/status), then the
-- commit of a fugitive commit buffer, and only prompts when neither is there.
local function commit_at_cursor()
	local word = vim.fn.expand('<cword>')
	if word:match('^%x%x%x%x%x%x%x+$') and #word <= 40 then
		return word
	end
	if vim.api.nvim_buf_get_name(0):match('^fugitive://') and vim.fn.exists('*FugitiveParse') == 1 then
		local sha = vim.fn.FugitiveParse()[1]:match('^(%x%x%x%x%x%x%x+)$')
		if sha then return sha end
	end
end

vim.keymap.set('n', '<leader>gc', function()
	local rev = commit_at_cursor()
	if rev then
		vim.cmd('DiffviewOpen ' .. rev .. '^!')
		return
	end
	vim.ui.input({ prompt = 'Commit: ' }, function(input)
		if input and input ~= '' then vim.cmd('DiffviewOpen ' .. input .. '^!') end
	end)
end, { desc = 'Diffview: show commit' })
vim.keymap.set('n', '<leader>gq', '<cmd>DiffviewClose<cr>', { desc = 'Diffview: close' })
