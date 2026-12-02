-- Laravel CLI version normalization and resolution.
-- The upstream release tags use a leading "v"; mise requests use bare versions.

local M = {}

local function trim(value)
    return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

--- Normalizes an upstream tag or user request to a bare SemVer string.
--- @param value string|nil
--- @return string|nil
function M.normalize(value)
    if type(value) ~= "string" then
        return nil
    end

    value = trim(value)

    if value:sub(1, 1) == "v" or value:sub(1, 1) == "V" then
        value = value:sub(2)
    end

    if value == "" then
        return nil
    end

    if not value:match("^%d+%.%d+%.%d+$") and not value:match("^%d+%.%d+%.%d+%-[0-9A-Za-z][0-9A-Za-z%.%-]*$") then
        return nil
    end

    return value
end

--- Parses a normalized version into its numeric and prerelease parts.
--- @param value string
--- @return table|nil
function M.parse(value)
    local version = M.normalize(value)

    if version == nil then
        return nil
    end

    local major, minor, patch, prerelease = version:match("^(%d+)%.(%d+)%.(%d+)%-(.+)$")

    if major == nil then
        major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)$")
    end

    if major == nil then
        return nil
    end

    return {
        major = tonumber(major),
        minor = tonumber(minor),
        patch = tonumber(patch),
        prerelease = prerelease,
    }
end

local function compare_identifier(left, right)
    local left_number = tonumber(left)
    local right_number = tonumber(right)

    if left_number ~= nil and right_number ~= nil then
        return left_number - right_number
    end

    if left_number ~= nil then
        return -1
    end

    if right_number ~= nil then
        return 1
    end

    if left == right then
        return 0
    end

    return left < right and -1 or 1
end

--- Compares two versions using SemVer precedence rules.
--- @param left string
--- @param right string
--- @return number negative when left < right, positive when left > right
function M.compare(left, right)
    local left_version = M.parse(left)
    local right_version = M.parse(right)

    if left_version == nil or right_version == nil then
        return 0
    end

    for _, field in ipairs({ "major", "minor", "patch" }) do
        if left_version[field] ~= right_version[field] then
            return left_version[field] - right_version[field]
        end
    end

    if left_version.prerelease == right_version.prerelease then
        return 0
    end

    -- A version without a prerelease has higher precedence.
    if left_version.prerelease == nil then
        return 1
    end

    if right_version.prerelease == nil then
        return -1
    end

    local left_parts = {}
    local right_parts = {}

    for part in left_version.prerelease:gmatch("[^%.]+") do
        table.insert(left_parts, part)
    end

    for part in right_version.prerelease:gmatch("[^%.]+") do
        table.insert(right_parts, part)
    end

    for index = 1, math.max(#left_parts, #right_parts) do
        if left_parts[index] == nil then
            return -1
        end

        if right_parts[index] == nil then
            return 1
        end

        local result = compare_identifier(left_parts[index], right_parts[index])

        if result ~= 0 then
            return result
        end
    end

    return 0
end

local function version_value(record)
    if type(record) == "table" then
        return record.version
    end

    return record
end

--- Returns whether a context asks for prerelease versions.
--- @param ctx table|nil
--- @return boolean
function M.include_prereleases(ctx)
    if type(ctx) ~= "table" then
        return false
    end

    if ctx.prerelease == true or ctx.prerelease == "true" then
        return true
    end

    local options = ctx.options

    if type(options) == "table" and (options.prerelease == true or options.prerelease == "true") then
        return true
    end

    return false
end

--- Resolves a mise version request against the available versions.
--- Supports latest, exact versions, and numeric prefixes such as 0 or 0.3.
--- @param available table List of version strings or { version = ... } records
--- @param request string
--- @param include_prerelease boolean|nil
--- @return string|nil
function M.resolve(available, request, include_prerelease)
    request = trim(tostring(request or ""))
    local exact = M.normalize(request)
    local wants_latest = request == "latest"
    local prefix = nil

    if exact == nil and not wants_latest then
        if not request:match("^%d+$") and not request:match("^%d+%.%d+$") then
            return nil
        end

        prefix = request
    end

    local selected = nil

    for _, record in ipairs(available or {}) do
        local version = M.normalize(version_value(record))

        if version ~= nil then
            local matches = false

            if exact ~= nil then
                matches = version == exact
            elseif wants_latest then
                matches = true
            elseif prefix ~= nil then
                matches = version:sub(1, #prefix + 1) == prefix .. "." or version == prefix
            end

            local is_prerelease = version:find("%-") ~= nil

            if matches and (include_prerelease or not is_prerelease or (exact ~= nil and is_prerelease)) then
                if selected == nil or M.compare(version, selected) > 0 then
                    selected = version
                end
            end
        end
    end

    return selected
end

--- Returns available records sorted newest first, as the Available hook expects.
--- @param records table
--- @return table
function M.merge(preferred, fallback)
    local merged = {}
    local seen = {}

    local function add(records)
        for _, record in ipairs(records) do
            local version = type(record) == "table" and record.version or record
            version = M.normalize(version)

            if version ~= nil and not seen[version] then
                seen[version] = true
                if type(record) == "table" then
                    local copy = {}
                    for key, value in pairs(record) do copy[key] = value end
                    copy.version = version
                    merged[#merged + 1] = copy
                else
                    merged[#merged + 1] = { version = version }
                end
            end
        end
    end

    add(preferred or {})
    add(fallback or {})
    return merged
end

function M.sort_desc(records)
    table.sort(records, function(left, right)
        return M.compare(left.version or left, right.version or right) > 0
    end)

    return records
end

return M
