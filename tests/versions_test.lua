package.path = "./?.lua;./?/init.lua;" .. package.path

local versions = require("lib/laravel_versions")

local function equal(actual, expected, label)
    assert(actual == expected, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

equal(versions.normalize("v0.3.0"), "0.3.0", "normalize v-prefix")
equal(versions.normalize(" 0.3.0-rc.1 "), "0.3.0-rc.1", "normalize whitespace")
equal(versions.normalize("latest"), nil, "normalize latest")
equal(versions.normalize("0.3"), nil, "normalize partial")
equal(versions.normalize("v0.3.0+meta"), nil, "normalize build metadata")

assert(versions.compare("0.3.0", "0.3.0-rc.1") > 0, "stable must outrank prerelease")
assert(versions.compare("0.3.0-rc.2", "0.3.0-rc.1") > 0, "prerelease identifiers")
assert(versions.compare("0.10.0", "0.9.0") > 0, "numeric core comparison")
assert(versions.compare("v0.3.0", "0.3.0") == 0, "v-prefix comparison")

local available = {
    "0.3.0",
    "0.3.0-rc.1",
    "0.2.0",
    "0.2.0-rc.2",
}

equal(versions.resolve(available, "latest"), "0.3.0", "latest picks stable")
equal(versions.resolve(available, "0"), "0.3.0", "major prefix")
equal(versions.resolve(available, "0.2"), "0.2.0", "minor prefix")
equal(versions.resolve(available, "0.2.0-rc.2"), "0.2.0-rc.2", "exact prerelease")
equal(versions.resolve(available, "0.3.0-rc.1", true), "0.3.0-rc.1", "exact prerelease with flag")
equal(versions.resolve({ "0.4.0-rc.1" }, "latest"), nil, "do not invent stable")
equal(versions.resolve({ "0.4.0-rc.1" }, "latest", true), "0.4.0-rc.1", "prerelease latest when enabled")
equal(versions.resolve({ { version = "0.3.0" } }, "latest"), "0.3.0", "record input")
equal(versions.resolve(available, "9"), nil, "missing version")

local records = versions.sort_desc({
    { version = "0.2.0" },
    { version = "0.3.0" },
    { version = "0.3.0-rc.1" },
})

equal(records[1].version, "0.3.0", "sort newest first")
equal(records[2].version, "0.3.0-rc.1", "sort prerelease after stable")
equal(records[3].version, "0.2.0", "sort older last")

local merged = versions.merge(
    { { version = "0.3.1", created_at = "new" } },
    { { version = "v0.3.0", created_at = "old" }, { version = "0.3.1", created_at = "stale" } }
)
equal(#merged, 2, "merge deduplicates versions")
equal(merged[1].version, "0.3.1", "merge keeps preferred order")
equal(merged[1].created_at, "new", "merge keeps preferred metadata")
equal(versions.sort_desc(merged)[1].version, "0.3.1", "merge sorts newest first")

print("versions_test: ok")
