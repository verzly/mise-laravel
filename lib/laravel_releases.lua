-- Official Laravel CLI release discovery and asset checksums.
-- Source: https://github.com/laravel/cli-releases (cargo-dist releases).

local versions = require("lib/laravel_versions")

local M = {}

M.OWNER = "laravel"
M.REPO = "cli-releases"
M.API_URL = "https://api.github.com/repos/laravel/cli-releases/releases"
M.DOWNLOAD_BASE = "https://github.com/laravel/cli-releases/releases/download"

--- @param version string
--- @return string
function M.tag(version)
    return "v" .. version
end

--- @param version string
--- @param asset string
--- @return string
function M.asset_url(version, asset)
    return M.DOWNLOAD_BASE .. "/" .. M.tag(version) .. "/" .. asset
end

--- @param version string
--- @param asset string
--- @return string
function M.checksum_url(version, asset)
    return M.asset_url(version, asset) .. ".sha256"
end

--- @return table
function M.headers()
    local headers = {
        ["Accept"] = "application/vnd.github+json",
        ["User-Agent"] = "verzly-mise-laravel",
    }
    local token = os.getenv("MISE_GITHUB_TOKEN") or os.getenv("GITHUB_TOKEN") or os.getenv("GH_TOKEN")

    if token ~= nil and token ~= "" then
        headers["Authorization"] = "Bearer " .. token
    end

    return headers
end

--- Converts a GitHub releases API page into normalized release records.
--- @param page table
--- @param releases table|nil Accumulator
--- @param seen table|nil
--- @return table
function M.from_api(page, releases, seen)
    releases = releases or {}
    seen = seen or {}

    for _, release in ipairs(page or {}) do
        local version = versions.normalize(release.tag_name)

        if version ~= nil and release.draft ~= true and seen[version] == nil then
            seen[version] = true
            table.insert(releases, {
                version = version,
                prerelease = release.prerelease == true,
                created_at = release.published_at,
            })
        end
    end

    return releases
end

--- Fetches every published release from the GitHub API.
--- @param http table
--- @return table
local function api_url(path)
    return "https://api.github.com/repos/" .. M.OWNER .. "/" .. M.REPO .. path
end

local function fetch_json(http, url, allow_failure, context)
    local json = require("json")
    local response = http.get({ url = url, headers = M.headers() })

    if response == nil or response.status_code ~= 200 then
        if allow_failure then return nil end
        local status = response and response.status_code or "no response"
        local hint = ""
        if status == 403 or status == 429 then
            hint = " GitHub API rate limit reached; set GITHUB_TOKEN or MISE_GITHUB_TOKEN and retry."
        end
        error("Failed to fetch " .. context .. ": HTTP " .. tostring(status) .. "." .. hint)
    end

    local ok, decoded = pcall(json.decode, response.body)

    if not ok or type(decoded) ~= "table" then
        if allow_failure then return nil end
        error("Failed to parse " .. context .. ".")
    end

    return decoded
end

function M.fetch_latest(http, allow_failure)
    local release = fetch_json(http, api_url("/releases/latest"), allow_failure, "the latest Laravel CLI release")
    if release == nil then return nil end

    local records = {}
    M.from_api({ release }, records, {})
    return records[1] and records[1].version or nil
end

function M.from_tags(tags, prefix, include_prerelease)
    local best = nil

    for _, ref in ipairs(tags or {}) do
        local name = type(ref) == "table" and ref.ref or nil
        local version = name and versions.normalize(name:match("^refs/tags/(.+)$") or name)

        if version ~= nil and version:sub(1, #prefix + 1) == prefix .. "." then
            local prerelease = version:find("-", 1, true) ~= nil
            if (include_prerelease or not prerelease) and (best == nil or versions.compare(version, best) > 0) then
                best = version
            end
        end
    end

    return best
end

function M.fetch_prefix(http, prefix, include_prerelease, allow_failure)
    local tags = fetch_json(
        http,
        api_url("/git/matching-refs/tags/" .. M.tag(prefix)),
        allow_failure,
        "Laravel CLI tags for " .. prefix
    )
    if tags == nil then return nil end
    return M.from_tags(tags, prefix, include_prerelease)
end

function M.fetch_releases(http, allow_failure)
    local json = require("json")
    local releases = {}
    local seen = {}
    local url = M.API_URL .. "?per_page=100"
    local pages = 0

    while url ~= nil and pages < 10 do
        pages = pages + 1
        local response = http.get({ url = url, headers = M.headers() })

        if response == nil then
            if allow_failure then return nil end
            error("Failed to fetch Laravel CLI releases.")
        end

        if response.status_code ~= 200 then
            if allow_failure then return nil end
            local hint = ""
            if response.status_code == 403 or response.status_code == 429 then
                hint = " GitHub API rate limit reached; set GITHUB_TOKEN or MISE_GITHUB_TOKEN and retry."
            end

            error("Failed to fetch Laravel CLI releases: HTTP " .. tostring(response.status_code) .. "." .. hint)
        end

        local ok, page = pcall(json.decode, response.body)

        if not ok or type(page) ~= "table" then
            if allow_failure then return nil end
            error("Failed to parse the Laravel CLI release response from GitHub.")
        end

        M.from_api(page, releases, seen)

        local link = response.headers and (response.headers["link"] or response.headers["Link"])
        url = link and link:match('<([^>]+)>%s*;%s*rel="next"') or nil
    end

    return releases
end

--- @param body string|nil
--- @return string|nil
function M.parse_checksum(body)
    if type(body) ~= "string" then
        return nil
    end

    local hash = body:match("(%x+)")

    if hash == nil or #hash ~= 64 then
        return nil
    end

    return hash:lower()
end

--- Fetches the SHA-256 checksum published next to an asset.
--- @param http table
--- @param version string
--- @param asset string
--- @return string
function M.fetch_checksum(http, version, asset)
    local url = M.checksum_url(version, asset)
    local response = http.get({ url = url, headers = { ["User-Agent"] = "verzly-mise-laravel" } })

    if response.status_code ~= 200 then
        error("Laravel CLI publishes no SHA-256 checksum for " .. asset .. " (HTTP " .. tostring(response.status_code) .. ").")
    end

    local checksum = M.parse_checksum(response.body)

    if checksum == nil then
        error("The published SHA-256 checksum for " .. asset .. " is malformed.")
    end

    return checksum
end

return M
