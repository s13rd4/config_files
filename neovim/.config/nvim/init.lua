vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- paths to check for project.godot file
local paths_to_check = { '/', '/../' }
local is_godot_project = false
local godot_project_path = ''
local cwd = vim.fn.getcwd()

-- iterate over paths and check
for _, value in ipairs(paths_to_check) do
	if vim.uv.fs_stat(cwd .. value .. 'project.godot') then
		is_godot_project = true
		godot_project_path = cwd .. value
		break
	end
end

-- start the server in the godot project path, unless one is already listening
if is_godot_project then
	local pipe = godot_project_path .. '/server.pipe'
	local is_server_running = false
	if vim.uv.fs_stat(pipe) then
		-- the pipe file outlives a crashed nvim: only trust it if it answers
		local ok, chan = pcall(vim.fn.sockconnect, 'pipe', pipe)
		if ok and chan > 0 then
			is_server_running = true
			vim.fn.chanclose(chan)
		else
			vim.uv.fs_unlink(pipe)
		end
	end
	if not is_server_running then
		pcall(vim.fn.serverstart, pipe)
	end
end

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system {
		'git',
		'clone',
		'--filter=blob:none',
		'https://github.com/folke/lazy.nvim.git',
		'--branch=stable',
		lazypath,
	}
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup 'plugins'

require 'settings'
