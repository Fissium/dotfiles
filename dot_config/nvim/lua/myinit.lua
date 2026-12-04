local autocmd = vim.api.nvim_create_autocmd
vim.o.relativenumber = true
vim.opt.conceallevel = 2

dofile(vim.g.base46_cache .. "render-markdown")
dofile(vim.g.base46_cache .. "todo")

if vim.fn.executable("zsh") == 1 then
	vim.o.shell = "zsh"
elseif vim.fn.executable("bash") == 1 then
	vim.o.shell = "bash"
end

autocmd("BufReadPost", {
	pattern = "*",
	callback = function()
		local line = vim.fn.line("'\"")
		if
			line > 1
			and line <= vim.fn.line("$")
			and vim.bo.filetype ~= "gitcommit"
			and vim.fn.index({ "xxd", "gitrebase" }, vim.bo.filetype) == -1
		then
			vim.cmd('normal! g`"')
		end
	end,
})

autocmd("BufEnter", {
	callback = function()
		if vim.fn.winnr("$") == 1 and vim.bo.filetype == "NvimTree" then
			vim.cmd("q")
		end
	end,
})

-- Filetypes
local function in_chart(path)
	return #vim.fs.find({ "Chart.yaml", "Chart.yml" }, {
		path = vim.fs.dirname(path),
		upward = true,
		type = "file",
	}) > 0
end

local function helm_template(path)
	if in_chart(path) then
		return "helm"
	end
end

local function helm_values(path)
	if in_chart(path) then
		return "yaml.helm-values"
	end
end

local function ansible_yaml(path)
	local config = vim.fs.find({ "ansible.cfg", ".ansible-lint", ".ansible-lint.yml", ".ansible-lint.yaml" }, {
		path = vim.fs.dirname(path),
		upward = true,
		type = "file",
	})
	if config[1] or path:match("/roles/[^/]+/") then
		return "yaml.ansible"
	end
end

vim.filetype.add({
	extension = {
		gotmpl = "gotmpl",
		http = "http",
		j2 = "jinja",
		tofu = "opentofu",
	},

	filename = {
		["Dockerfile"] = "dockerfile",
		[".envrc"] = "sh",
	},
	pattern = {
		["haproxy.*%.cfg"] = "haproxy",
		["docker%-compose.*%.ya?ml"] = "yaml.docker-compose",
		["compose%.ya?ml"] = "yaml.docker-compose",
		["compose%..+%.ya?ml"] = "yaml.docker-compose",
		[".*gitlab%-ci.*%.ya?ml"] = "yaml.gitlab",

		-- Replace the broad filetype rules registered by helm-ls.nvim.
		[".*/templates/.*%.tpl"] = { helm_template, { priority = 10 } },
		[".*/templates/.*%.ya?ml"] = { helm_template, { priority = 10 } },
		[".*/templates/.*%.txt"] = { helm_template, { priority = 10 } },
		["values.*%.yaml"] = { helm_values, { priority = 5 } },
		["values.*%.yml"] = { helm_values, { priority = 5 } },
		["helmfile.*%.ya?ml"] = "yaml",
		["helmfile.*%.ya?ml.gotmpl"] = "gotmpl",

		[".*/host_vars/.*%.ya?ml"] = "yaml.ansible",
		[".*/group_vars/.*%.ya?ml"] = "yaml.ansible",
		[".*/playbook.*%.ya?ml"] = "yaml.ansible",
		[".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
		[".*/molecule/.*%.ya?ml"] = "yaml.ansible",
		[".*/defaults/.*%.ya?ml"] = ansible_yaml,
		[".*/tasks/.*%.ya?ml"] = ansible_yaml,
		[".*/handlers/.*%.ya?ml"] = ansible_yaml,
		[".*/vars/.*%.ya?ml"] = ansible_yaml,
	},
})
vim.treesitter.language.register("terraform", "opentofu")

-- go
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "go", "gomod" },
	callback = function()
		vim.bo.tabstop = 4
		vim.bo.shiftwidth = 4
		vim.bo.softtabstop = 4
		vim.bo.expandtab = false
	end,
})

-- md TOC
vim.api.nvim_create_user_command("InsertTOC", function()
	local line = vim.api.nvim_win_get_cursor(0)[1]
	vim.api.nvim_buf_set_lines(0, line - 1, line - 1, false, {
		"",
		"<!-- toc -->",
		"",
		"<!-- tocstop -->",
		"",
	})
end, {})
