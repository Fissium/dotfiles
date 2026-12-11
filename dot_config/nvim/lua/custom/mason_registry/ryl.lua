return {
	name = "ryl",
	description = "YAML linter, formatter and language server.",
	homepage = "https://github.com/owenlamont/ryl",
	licenses = { "MIT", "Apache-2.0" },
	languages = { "YAML" },
	categories = { "Linter", "Formatter", "LSP" },
	source = {
		id = "pkg:github/owenlamont/ryl@v0.29.0",
		asset = {
			{ target = "darwin_arm64", file = "ryl-aarch64-apple-darwin.tar.gz" },
			{ target = "linux_arm64", file = "ryl-aarch64-unknown-linux-musl.tar.gz" },
			{ target = "linux_x64", file = "ryl-x86_64-unknown-linux-musl.tar.gz" },
		},
	},
	bin = { ryl = "ryl" },
}
