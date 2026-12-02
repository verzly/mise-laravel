local releases = require("lib/laravel_releases")
local versions = require("lib/laravel_versions")

--- Returns available Laravel CLI versions from the official release repository.
--- Documentation: https://mise.jdx.dev/tool-plugin-development.html#available-hook
--- @param ctx table Context provided by mise
--- @return table Available versions, newest first
function PLUGIN:Available(ctx)
    local http = require("http")
    local available = releases.fetch_releases(http)

    if #available == 0 then
        error("No Laravel CLI releases were found at https://github.com/laravel/cli-releases.")
    end

    local result = {}

    for _, release in ipairs(versions.sort_desc(available)) do
        table.insert(result, {
            version = release.version,
            created_at = release.created_at,
        })
    end

    return result
end
