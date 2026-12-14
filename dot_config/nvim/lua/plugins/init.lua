local overrides = require("configs.overrides")

local plugins = {

	-- blink.cmp
	{ import = "nvchad.blink.lazyspec" },
	{
		"saghen/blink.cmp",
		opts = {
			sources = {
				per_filetype = {
					markdown = { inherit_defaults = true },
				},
			},
		},
	},

	-- helm
	{
		"qvalentin/helm-ls.nvim",
		ft = "helm",
		opts = {},
	},

	-- Hardtime
	{
		"m4xshen/hardtime.nvim",
		lazy = false,
		dependencies = { "MunifTanjim/nui.nvim" },
		opts = {
			disabled_filetypes = { "NvimTree", "lazy", "mason", "grug-far" },
			resetting_keys = {
				["y"] = {},
				["p"] = {},
			},
		},
	},

	-- WhichKey
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		cmd = "WhichKey",
		opts = function()
			dofile(vim.g.base46_cache .. "whichkey")
			return {}
		end,
	},

	-- LspConfig
	{
		"neovim/nvim-lspconfig",
		config = function()
			require("configs.lspconfig")
		end,
	},

	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = ":TSUpdate",
		cmd = function()
			return { "TSInstall", "TSInstallFromGrammar", "TSUpdate", "TSUninstall", "TSLog" }
		end,
		opts = overrides.treesitter,
	},

	{
		"nvim-tree/nvim-tree.lua",
		opts = overrides.nvimtree,
	},

	-- Install a plugin
	{
		"max397574/better-escape.nvim",
		event = "InsertEnter",
		config = function()
			require("better_escape").setup()
		end,
	},

	-- Formatter
	{
		"stevearc/conform.nvim",
		cmd = "ConformInfo",
		opts = require("configs.conform"),
	},

	-- Linter
	{
		"mfussenegger/nvim-lint",
		event = { "BufReadPost", "BufNewFile", "BufWritePost" },
		config = function()
			local lint = require("lint")
			lint.linters.astl = {
				cmd = "astl",
				args = { "-f", "sarif" },
				append_fname = true,
				ignore_exitcode = true,
				parser = require("lint.parser").for_sarif(),
			}
			local config_home = vim.env.XDG_CONFIG_HOME or vim.fn.expand("~/.config")
			vim.list_extend(lint.linters.droast.args, {
				"--config",
				config_home .. "/droast/droast.toml",
			})
			lint.linters_by_ft = require("configs.nvim-lint").linters_by_ft
			vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "BufWritePost", "InsertLeave" }, {
				group = vim.api.nvim_create_augroup("UserLint", { clear = true }),
				callback = function(args)
					-- The first BufReadPost can precede filetype detection.
					vim.schedule(function()
						local buf = args.buf
						if
							not vim.api.nvim_buf_is_loaded(buf)
							or vim.bo[buf].buftype ~= ""
							or vim.bo[buf].filetype == ""
						then
							return
						end
						vim.api.nvim_buf_call(buf, function()
							if args.event == "InsertLeave" or args.event == "BufNewFile" then
								lint.try_lint(nil, { filter = "stdin" })
							else
								lint.try_lint()
							end
						end)
					end)
				end,
			})
		end,
	},

	-- Smooth scroll
	{
		"karb94/neoscroll.nvim",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			local opts = {
				mappings = {
					"<C-u>",
					"<C-d>",
				},
			}
			require("neoscroll").setup(opts)
		end,
	},

	-- Telescope
	{
		"nvim-telescope/telescope.nvim",
		opts = function(_, opts)
			opts.extensions = vim.tbl_deep_extend("force", opts.extensions or {}, {
				fzf = {
					fuzzy = true,
					override_generic_sorter = true,
					override_file_sorter = true,
					case_mode = "smart_case",
				},
			})
		end,
		config = function(_, opts)
			local telescope = require("telescope")
			telescope.setup(opts)
			local ok, err = pcall(telescope.load_extension, "fzf")
			if not ok then
				vim.notify("Telescope fzf failed to load: " .. tostring(err), vim.log.levels.WARN)
			end
		end,

		dependencies = {
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
	},

	-- Todo
	{
		"folke/todo-comments.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {},
	},

	-- Markdown
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown" },
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		---@module 'render-markdown'
		---@type render.md.UserConfig
		opts = {
			completions = {
				blink = {
					enabled = true,
				},
			},
			overrides = {
				buftype = {
					nofile = {
						enabled = false,
					},
				},
			},
		},
	},

	-- Commentstring
	{
		"numToStr/Comment.nvim",
		event = "VeryLazy",
		config = function()
			require("Comment").setup({
				pre_hook = function(ctx)
					-- helm
					if vim.bo.filetype == "helm" then
						return "{{/* %s */}}"
					end
					if not vim.treesitter.get_parser(0, nil, { error = false }) then
						return require("Comment.ft").get(vim.bo.filetype, ctx.ctype) or vim.bo.commentstring
					end
				end,
			})
		end,
	},

	-- search/replace in multiple files
	{
		"MagicDuck/grug-far.nvim",
		opts = { headerMaxWidth = 80 },
		cmd = "GrugFar",
	},

	-- tyny-glimmer
	{
		"rachartier/tiny-glimmer.nvim",
		keys = { "u", "<c-r>" },
		opts = {
			overwrite = {
				redo = {
					enabled = true,
					default_animation = {
						settings = {
							from_color = "DiffAdd",
						},
					},
				},

				undo = {
					enabled = true,
					default_animation = {
						settings = {
							from_color = "DiffDelete",
						},
					},
				},
			},
		},
	},
}

return plugins
