-- Parses the generated versions.txt cache branch.
-- Format: one "version" or "version<TAB>published_at" record per line.

local versions = require("lib/laravel_versions")

local M = {}

M.URL = "https://raw.githubusercontent.com/verzly/mise-laravel/cache/versions.txt"

--- @param body string|nil
--- @return table
function M.parse(body)
    if type(body) ~= "string" then
        return {}
    end

    local records = {}
    local seen = {}

    for line in body:gmatch("[^\n]+") do
        line = line:match("^%s*(.-)%s*$")

        if line ~= "" and line:sub(1, 1) ~= "#" then
            local raw_version, created_at = line:match("^([^%s]+)%s+(.+)$")

            if raw_version == nil then
                raw_version = line
            end

            local version = versions.normalize(raw_version)

            if version ~= nil and seen[version] == nil then
                seen[version] = true
                table.insert(records, {
                    version = version,
                    created_at = created_at,
                })
            end
        end
    end

    return records
end

return M
