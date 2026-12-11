return {
	name = "droast",
	description = "Dockerfile and Containerfile linter.",
	homepage = "https://github.com/immanuwell/dockerfile-roast",
	licenses = { "MIT" },
	languages = { "Dockerfile" },
	categories = { "Linter" },
	source = {
		id = "pkg:github/immanuwell/dockerfile-roast@1.8.0",
		asset = {
			{ target = "darwin_arm64", file = "droast-macos-arm64" },
			{ target = "darwin_x64", file = "droast-macos-x86_64" },
			{ target = "linux_arm64", file = "droast-linux-arm64" },
			{ target = "linux_x64", file = "droast-linux-x86_64" },
		},
	},
	bin = { droast = "{{source.asset.file}}" },
}
