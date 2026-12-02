local platform = require("lib/platform")
local releases = require("lib/laravel_releases")
local versions = require("lib/laravel_versions")

local function resolve_version(plugin, ctx)
    local request = tostring(ctx.version or "")
    local exact = versions.normalize(request)

    if exact ~= nil then
        return exact
    end

    local available = plugin:Available(ctx or {})
    local resolved = versions.resolve(available, request, versions.include_prereleases(ctx))

    if resolved == nil then
        error("Laravel CLI version not found: " .. request .. ". Run 'mise ls-remote laravel' to list available versions.")
    end

    return resolved
end

--- Describes the official Laravel CLI download for the current platform.
--- Documentation: https://mise.jdx.dev/tool-plugin-development.html#preinstall-hook
--- @param ctx table Context provided by mise
--- @return table Version, URL and SHA-256 checksum
function PLUGIN:PreInstall(ctx)
    local version = resolve_version(self, ctx)
    local target, reason = platform.current()

    if target == nil then
        error(
            "Unsupported platform for Laravel CLI "
                .. version
                .. ".\n"
                .. "Operating system: "
                .. tostring(RUNTIME.osType)
                .. "\n"
                .. "Architecture: "
                .. tostring(RUNTIME.archType)
                .. "\n"
                .. "Reason: "
                .. tostring(reason)
        )
    end

    local http = require("http")
    local checksum = releases.fetch_checksum(http, version, target.asset)

    return {
        version = version,
        url = releases.asset_url(version, target.asset),
        sha256 = checksum,
    }
end
