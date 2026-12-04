local M = {}

-- Path to overriding theme and highlights files
local highlights = require("highlights")

M.base46 = {
	theme = "chadracula",
	hl_override = highlights.override,
	hl_add = highlights.add,
	integrations = { "render-markdown", "todo" },
}

M.lsp = {
	signature = true,
}

M.ui = {
	cmp = {
		icons_left = true,
		lspkind_text = true,
		style = "atom_colored",
	},

	statusline = {
		enabled = true,
		theme = "minimal",
		separator_style = "round",
	},
}

M.mason = {
	cmd = true,
	pkgs = {
		-- lua stuff
		"lua-language-server",
		"stylua",

		-- python stuff
		"ty",
		"ruff",

		-- bash stuff
		"bash-language-server",
		"shellcheck",
		"shfmt",

		-- yaml stuff
		"yaml-language-server",
		"yamlfmt",
		"yamllint",

		-- docker stuff
		"hadolint",
		"docker-language-server",

		-- markdown
		"rumdl",

		-- typos
		"typos-lsp",

		-- helm
		"helm-ls",

		-- terraform/opentofu
		"tofu-ls",
		"tflint",

		-- ansible
		"ansible-language-server",
		"ansible-lint",
		"j2lint",

		-- go
		"goimports",
		"gofumpt",
		"gopls",
		"golines",

		-- json
		"jsonlint",
		"jq",

		-- treesitter
		"tree-sitter-cli",

		-- hcl
		"hclfmt",

		--toml
		"tombi",

		-- rego
		"regal",
		"opa",

		-- make
		"mbake",
	},
}

M.colorify = {
	enabled = false,
}

return M
