PLUGIN = {}

PLUGIN.name = "laravel"
PLUGIN.version = "0.0.1"
PLUGIN.homepage = "https://github.com/verzly/mise-laravel"
PLUGIN.license = "AGPL-3.0"
PLUGIN.description = "Laravel CLI version manager plugin for mise (by verzly)"
PLUGIN.minRuntimeVersion = "0.3.2"
PLUGIN.manifestUrl = "https://github.com/verzly/mise-laravel/releases/download/manifest/manifest.json"
PLUGIN.notes = {
    "Installs the official Laravel CLI from laravel/cli-releases.",
    "No PHP, Composer, Rust, Node.js, or administrator privileges are required.",
    "Linux x86_64 prefers the glibc build and falls back to musl; Linux ARM64 requires glibc 2.35 or newer.",
}
