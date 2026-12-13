-- Disable remote-plugin providers we don't use (cleans up :checkhealth and
-- trims startup). Re-enable + set the matching *_host_prog if a provider is
-- ever needed again.
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0

-- Ensure Go toolchain binaries (installed via 'go install') are on PATH.
-- GOBIN defaults to $GOPATH/bin when unset; nvim launched outside a login
-- shell may not inherit the full PATH from the user's profile.
-- Prefer the environment and Go's default GOPATH; only shell out to `go env`
-- (slow, blocks startup) when none of those give an existing directory.
local function nonempty(value)
	return value ~= nil and value ~= '' and value or nil
end
local gobin = nonempty(vim.env.GOBIN)
if not gobin then
	local gopath = nonempty(vim.env.GOPATH) or (vim.env.HOME .. '/go')
	gobin = vim.split(gopath, ':', { plain = true })[1] .. '/bin'
end
if vim.fn.isdirectory(gobin) == 0 and vim.fn.executable 'go' == 1 then
	gobin = nonempty(vim.fn.trim(vim.fn.system 'go env GOBIN 2>/dev/null')) or (vim.fn.trim(vim.fn.system 'go env GOPATH 2>/dev/null') .. '/bin')
end
if gobin ~= '/bin' and vim.fn.isdirectory(gobin) == 1 then
	vim.env.GOBIN = gobin
	if not vim.tbl_contains(vim.split(vim.env.PATH or '', ':', { plain = true }), gobin) then
		vim.env.PATH = gobin .. ':' .. vim.env.PATH
	end
end

vim.opt.textwidth = 80
vim.opt.clipboard = 'unnamed'
vim.opt.number = true
vim.opt.cmdheight = 2
vim.opt.completeopt = { 'menuone', 'noselect' }
vim.opt.hlsearch = true
vim.opt.pumheight = 10
vim.opt.showmode = false
vim.opt.showtabline = 2
vim.opt.relativenumber = true
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = false
vim.opt.inccommand = 'split'
vim.opt.diffopt:append 'vertical' -- keep the defaults (closeoff, linematch, inline)
vim.opt.showmatch = true
vim.opt.backup = false
vim.opt.swapfile = false
vim.opt.undofile = true
vim.opt.writebackup = false
vim.opt.updatetime = 300
vim.opt.timeoutlen = 300
vim.opt.cursorline = true
vim.opt.signcolumn = 'yes'
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.mouse = 'a'

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.o.termguicolors = true
-- Consistent rounded borders for all floating windows (hover, diagnostics,
-- signature help, …). Plugins that set their own border still override this.
vim.o.winborder = 'rounded'

-- Note: filetype detection and syntax are enabled by default in Neovim, and
-- treesitter provides highlighting per buffer (see lua/plugins/tree-sitter.lua).

vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

-- Remap for dealing with word wrap
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- Diagnostic config + keymaps
vim.diagnostic.config {
	virtual_text = true,
	severity_sort = true,
	-- border comes from the global winborder set above
	float = { source = true },
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = '',
			[vim.diagnostic.severity.WARN] = '',
			[vim.diagnostic.severity.INFO] = '',
			[vim.diagnostic.severity.HINT] = '',
		},
	},
}

vim.keymap.set('n', '[d', function()
	vim.diagnostic.jump { count = -1, float = true }
end, { desc = 'Go to previous diagnostic message' })
vim.keymap.set('n', ']d', function()
	vim.diagnostic.jump { count = 1, float = true }
end, { desc = 'Go to next diagnostic message' })
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Open floating diagnostic message' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostics list' })
