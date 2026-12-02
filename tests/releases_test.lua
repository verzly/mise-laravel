package.path = "./?.lua;./?/init.lua;" .. package.path

local releases = require("lib/laravel_releases")
local fixture = require("tests/fixtures/releases")

local function equal(actual, expected, label)
    assert(actual == expected, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

local parsed = releases.from_api(fixture)
equal(#parsed, 2, "draft and invalid tags are skipped")
equal(parsed[1].version, "0.3.0", "first release version")
equal(parsed[2].version, "0.3.0-rc.1", "prerelease version")
equal(parsed[2].prerelease, true, "prerelease flag")

equal(
    releases.asset_url("0.3.0", "laravel-cli-x86_64-unknown-linux-gnu.tar.xz"),
    "https://github.com/laravel/cli-releases/releases/download/v0.3.0/laravel-cli-x86_64-unknown-linux-gnu.tar.xz",
    "asset URL"
)

equal(
    releases.checksum_url("0.3.0", "laravel-cli-x86_64-unknown-linux-gnu.tar.xz"),
    "https://github.com/laravel/cli-releases/releases/download/v0.3.0/laravel-cli-x86_64-unknown-linux-gnu.tar.xz.sha256",
    "checksum URL"
)

equal(
    releases.parse_checksum("b9271c4f929a24875c915681fe0d004139e004d4d4ade95c743569066b98ce69 *laravel-cli-x86_64-unknown-linux-gnu.tar.xz\n"),
    "b9271c4f929a24875c915681fe0d004139e004d4d4ade95c743569066b98ce69",
    "checksum body"
)
equal(releases.parse_checksum("not-a-checksum"), nil, "malformed checksum")
equal(releases.parse_checksum(nil), nil, "missing checksum")

local tags = {
    { ref = "refs/tags/v0.3.9" },
    { ref = "refs/tags/v0.4.0" },
    { ref = "refs/tags/v0.4.1" },
    { ref = "refs/tags/v0.4.2-rc.1" },
}
equal(releases.from_tags(tags, "0.4", false), "0.4.1", "from_tags selects highest stable prefix")
equal(releases.from_tags(tags, "0.4", true), "0.4.2-rc.1", "from_tags includes prereleases when allowed")
equal(releases.from_tags(tags, "0.3", false), "0.3.9", "from_tags filters by prefix")

print("releases_test: ok")
