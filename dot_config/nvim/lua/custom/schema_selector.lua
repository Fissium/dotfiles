local M = {}

local github_api = "https://api.github.com/repos/"
local k8s_repo = "yannh/kubernetes-json-schema"
local crd_repo = "datreeio/CRDs-catalog"
local raw_github = "https://raw.githubusercontent.com/"
local cache_dir = vim.fn.stdpath("cache") .. "/schemas"
local catalog_dir = cache_dir .. "/catalogs"
local cache_ttl = 86400

local function fetch_catalog(name, url, field, on_catalog)
	local path = catalog_dir .. "/" .. name .. ".json"

	local function decode(body)
		local ok, decoded = pcall(vim.json.decode, body)
		if ok and type(decoded) == "table" and not decoded.truncated and vim.islist(decoded[field]) then
			return decoded[field]
		end
	end

	local stat = vim.uv.fs_stat(path)
	local cached
	if stat then
		local ok, lines = pcall(vim.fn.readfile, path, "b")
		if ok then
			cached = decode(table.concat(lines, "\n"))
		end
		if cached and os.time() - stat.mtime.sec < cache_ttl then
			on_catalog(cached)
			return
		end
	end

	local function on_error(message)
		if cached then
			vim.notify(message .. "\nUsing the cached schema catalog.", vim.log.levels.WARN)
			on_catalog(cached)
		else
			vim.notify(message, vim.log.levels.ERROR)
		end
	end

	local args = { "curl", "--silent", "--show-error", "--fail", "--location", "--max-time", "15" }
	if vim.startswith(url, github_api) then
		vim.list_extend(args, {
			"--header", "Accept: application/vnd.github+json",
			"--header", "X-GitHub-Api-Version: 2022-11-28",
		})
	end
	table.insert(args, url)

	local ok, err = pcall(vim.system, args, { text = true }, vim.schedule_wrap(function(result)
		if result.code ~= 0 then
			on_error("Could not fetch " .. name .. ": " .. vim.trim(result.stderr or ""))
			return
		end

		local catalog = decode(result.stdout)
		if not catalog then
			on_error("Invalid or truncated schema catalog: " .. name)
			return
		end

		local tmp = path .. "." .. vim.uv.os_getpid()
		local wrote, status = pcall(function()
			vim.fn.mkdir(catalog_dir, "p")
			return vim.fn.writefile(vim.split(result.stdout, "\n", { plain = true }), tmp, "b")
		end)
		if not wrote or status ~= 0 or not vim.uv.fs_rename(tmp, path) then
			vim.uv.fs_unlink(tmp)
			vim.notify("Could not cache schema catalog: " .. name, vim.log.levels.WARN)
		end
		on_catalog(catalog)
	end))
	if not ok then
		on_error("Could not start curl: " .. tostring(err))
	end
end

local function select_item(items, title, size, on_select)
	if #items == 0 then
		vim.notify("No entries for " .. title, vim.log.levels.WARN)
		return
	end

	local function label(item)
		return type(item) == "table" and (item.display or item.name) or item
	end

	if not pcall(require, "telescope") then
		vim.ui.select(items, { prompt = title, format_item = label }, function(item)
			if item then
				on_select(item)
			end
		end)
		return
	end

	local pickers = require("telescope.pickers")
	local finders = require("telescope.finders")
	local actions = require("telescope.actions")
	local action_state = require("telescope.actions.state")
	local opts = { layout_config = { width = size, height = size } }

	pickers.new(opts, {
		prompt_title = title,
		finder = finders.new_table({
			results = items,
			entry_maker = function(item)
				return { value = item, display = label(item), ordinal = label(item) }
			end,
		}),
		sorter = require("telescope.config").values.generic_sorter(opts),
		attach_mappings = function(prompt_bufnr)
			actions.select_default:replace(function()
				local selection = action_state.get_selected_entry()
				actions.close(prompt_bufnr)
				if selection then
					on_select(selection.value)
				end
			end)
			return true
		end,
	}):find()
end

local function is_yaml(bufnr)
	if not vim.api.nvim_buf_is_loaded(bufnr) or vim.bo[bufnr].buftype ~= "" then
		return false
	end
	local ft = vim.bo[bufnr].filetype
	return ft == "yaml" or vim.startswith(ft, "yaml.")
end

local function set_schema(bufnr, url)
	if not is_yaml(bufnr) or not vim.bo[bufnr].modifiable then
		vim.notify("The original YAML buffer is no longer editable", vim.log.levels.WARN)
		return
	end

	local modeline = "# yaml-language-server: $schema=" .. url
	local header, count, replaced = {}, 0, false
	for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)) do
		if not line:match("^%s*$") and not line:match("^%s*#") then
			break
		end
		count = count + 1
		local yaml_server = line:match("^%s*#%s*yaml%-language%-server%s*:") and line:match("%$schema%s*[:=]")
		if yaml_server or line:match("^%s*#%s*%$schema%s*[:=]") then
			if not replaced then
				table.insert(header, modeline)
				replaced = true
			end
		else
			table.insert(header, line)
		end
	end
	if not replaced then
		table.insert(header, 1, modeline)
	end
	if not vim.deep_equal(header, vim.api.nvim_buf_get_lines(bufnr, 0, count, false)) then
		vim.api.nvim_buf_set_lines(bufnr, 0, count, false, header)
	end
end

local folder_priority = {
	["-standalone"] = 1,
	["-standalone-strict"] = 2,
	["-local"] = 3,
	[""] = 4,
}

local function select_k8s_schema(on_schema)
	local api = github_api .. k8s_repo .. "/git/trees/"
	fetch_catalog("k8s_folders", api .. "master", "tree", function(tree)
		local folders, versions = {}, {}
		for _, item in ipairs(tree) do
			local version, suffix = item.path:match("^(v%d+%.%d+%.%d+)(.*)$")
			if item.type == "tree" and type(item.sha) == "string" and version and (suffix == "" or vim.startswith(suffix, "-")) then
				local priority = folder_priority[suffix] or 5
				local previous = folders[version]
				if not previous then
					table.insert(versions, version)
				end
				if not previous or priority < previous.priority then
					folders[version] = { path = item.path, sha = item.sha, priority = priority }
				end
			end
		end
		table.sort(versions, function(a, b)
			return vim.version.gt(a, b)
		end)

		select_item(versions, "Select Kubernetes version", 0.6, function(version)
			local folder = folders[version]
			fetch_catalog("k8s_" .. folder.sha, api .. folder.sha, "tree", function(entries)
				local schemas = {}
				for _, item in ipairs(entries) do
					if item.type == "blob" and item.path:match("%.json$") then
						table.insert(schemas, item.path)
					end
				end
				select_item(schemas, "Select schema (" .. folder.path .. ")", 0.7, function(schema)
					on_schema(raw_github .. k8s_repo .. "/master/" .. folder.path .. "/" .. schema)
				end)
			end)
		end)
	end)
end

local function select_crd_schema(on_schema)
	local url = github_api .. crd_repo .. "/git/trees/main?recursive=1"
	fetch_catalog("crds", url, "tree", function(tree)
		local schemas = {}
		for _, item in ipairs(tree) do
			if item.type == "blob" and item.path:match("%.json$") then
				table.insert(schemas, item.path)
			end
		end
		select_item(schemas, "Select CRD schema", 0.8, function(schema)
			on_schema(raw_github .. crd_repo .. "/main/" .. schema)
		end)
	end)
end

local function select_schemastore_schema(on_schema)
	fetch_catalog("schemastore", "https://www.schemastore.org/api/json/catalog.json", "schemas", function(schemas)
		local items = {}
		for _, schema in ipairs(schemas) do
			if type(schema.name) == "string" and type(schema.url) == "string" then
				local description = type(schema.description) == "string" and (" - " .. schema.description) or ""
				table.insert(items, { name = schema.name, url = schema.url, display = schema.name .. description })
			end
		end
		table.sort(items, function(a, b)
			return a.name < b.name
		end)
		select_item(items, "Select SchemaStore schema", 0.9, function(schema)
			on_schema(schema.url)
		end)
	end)
end

function M.clear_cache()
	vim.fn.delete(cache_dir, "rf")
end

function M.init()
	local bufnr = vim.api.nvim_get_current_buf()
	if not is_yaml(bufnr) or not vim.bo[bufnr].modifiable then
		vim.notify("Open an editable YAML buffer to select a schema", vim.log.levels.WARN)
		return
	end

	select_item({
		{ name = "Kubernetes (standard)", select = select_k8s_schema },
		{ name = "CRDs (custom)", select = select_crd_schema },
		{ name = "SchemaStore (general)", select = select_schemastore_schema },
	}, "Select schema type", 0.5, function(item)
		item.select(function(url)
			set_schema(bufnr, url)
		end)
	end)
end

return M
