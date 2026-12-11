local options = {}

options.formatters_by_ft = {

	-- lua
	lua = { "stylua" },
	-- python
	python = { "ruff_organize_imports", "ruff_format" },
	-- yaml
	yaml = { lsp_format = "fallback", name = "ryl" },
	-- shell
	sh = { "shfmt" },
	-- json
	json = { "jq" },
	-- terraform/opentofu
	tf = { "tofu_fmt" },
	terraform = { "tofu_fmt" },
	opentofu = { "tofu_fmt" },
	["terraform-vars"] = { "tofu_fmt" },
	-- go
	go = { "goimports", "golines", "gofumpt" },
	-- markdown
	markdown = { "rumdl" },
	-- hcl
	hcl = { "hcl" },
	-- toml
	toml = { "tombi" },
	-- rego
	rego = { "opa_fmt" },
	-- make
	make = { "bake" },
}

options.default_format_opts = {
	lsp_format = "fallback",
}

return options
