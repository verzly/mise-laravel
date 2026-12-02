local cache = require("lib/laravel_cache")
local releases = require("lib/laravel_releases")
local versions = require("lib/laravel_versions")

local function from_cache(http)
    local response, err = http.get({
        url = cache.URL,
        headers = {
            ["User-Agent"] = "verzly-mise-laravel",
        },
    })

    if response == nil or response.status_code ~= 200 then
        return nil, "HTTP " .. tostring(response and response.status_code or err)
    end

    local records = cache.parse(response.body)

    if #records == 0 then
        return nil, "cache is empty"
    end

    return records
end

--- Returns available Laravel CLI versions from the generated cache branch.
--- Falls back to the GitHub API when the cache is not available yet.
--- Documentation: https://mise.jdx.dev/tool-plugin-development.html#available-hook
--- @param ctx table Context provided by mise
--- @return table Available versions, newest first
function PLUGIN:Available(ctx)
    local http = require("http")
    local records, cache_error = from_cache(http)
    local available = releases.fetch_releases(http, true)

    if available == nil or #available == 0 then
        if records ~= nil then
            return versions.sort_desc(records)
        end

        error(
            "No Laravel CLI releases were found at https://github.com/laravel/cli-releases. Cache: "
                .. tostring(cache_error)
        )
    end

    return versions.sort_desc(versions.merge(available, records))
end
