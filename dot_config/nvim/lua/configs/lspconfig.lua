require("nvchad.configs.lspconfig").defaults()

local servers = {
	rumdl = {},
	tombi = {},
	bashls = {},
	regal = {},
	ryl = {
		cmd = { "ryl", "server" },
		filetypes = {
			"yaml",
			"yaml.ansible",
			"yaml.gitlab",
			"yaml.helm-values",
			"yaml.docker-compose",
		},
		root_markers = { ".ryl.toml", "ryl.toml", ".yamllint", ".git" },
	},
	yamlls = {
		filetypes = {
			"yaml",
			"yaml.ansible",
			"yaml.gitlab",
			"yaml.helm-values",
			"yaml.docker-compose",
		},
		settings = {
			redhat = {
				telemetry = {
					enabled = false,
				},
			},
			yaml = {
				hover = true,
				completion = true,
				keyOrdering = false,
				format = {
					enable = false,
				},
				validate = true,
				schemas = {},
				schemaStore = {
					enable = false,
					url = "",
				},
			},
		},
	},
	ruff = {},
	ty = {},
	typos_lsp = {},
	helm_ls = {},
	tofu_ls = {
		filetypes = { "opentofu", "opentofu-vars", "terraform", "terraform-vars" },
		init_options = {
			ignoreSingleFileWarning = true,
		},
	},
	docker_language_server = {},
	ansiblels = {
		settings = {
			ansible = {
				validation = {
					enabled = true,
					lint = {
						enabled = false,
					},
				},
			},
		},
	},
	gopls = {
		-- Keep gopls semantic tokens enabled despite NvChad's default on_init.
		on_init = function() end,
		settings = {
			gopls = {
				gofumpt = true,
				codelenses = {
					gc_details = false,
					generate = true,
					regenerate_cgo = true,
					run_govulncheck = true,
					test = true,
					tidy = true,
					upgrade_dependency = true,
					vendor = true,
				},
				hints = {
					assignVariableTypes = true,
					compositeLiteralFields = true,
					compositeLiteralTypes = true,
					constantValues = true,
					functionTypeParameters = true,
					parameterNames = true,
					rangeVariableTypes = true,
				},
				analyses = {
					nilness = true,
					unusedparams = true,
					unusedwrite = true,
					useany = true,
				},
				usePlaceholders = true,
				completeUnimported = true,
				staticcheck = true,
				directoryFilters = {
					"-.git",
					"-.vscode",
					"-.idea",
					"-.vscode-test",
					"-node_modules",
				},
				semanticTokens = true,
			},
		},
	},
}

for name, opts in pairs(servers) do
	vim.lsp.config(name, opts)
	vim.lsp.enable(name)
end
