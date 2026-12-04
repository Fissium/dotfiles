local M = {}

M.linters_by_ft = {
	-- docker
	dockerfile = { "hadolint" },
	-- yaml
	yaml = { "yamllint" },
	-- terraform/opentofu
	tf = { "tflint", "tofu" },
	terraform = { "tflint", "tofu" },
	opentofu = { "tofu" },
	["terraform-vars"] = { "tflint" },
	-- ansible
	["yaml.ansible"] = { "yamllint", "ansible_lint" },
	-- json
	json = { "jsonlint" },
	-- rego
	rego = { "opa_check" },
	-- make
	make = { "mbake" },
	-- jinja
	jinja = { "j2lint" },
}

return M
