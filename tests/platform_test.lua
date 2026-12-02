package.path = "./?.lua;./?/init.lua;" .. package.path

local platform = require("lib/platform")

local function equal(actual, expected, label)
    assert(actual == expected, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

local gnu = platform.resolve("linux", "amd64", "glibc", "2.35")
equal(gnu.asset, "laravel-cli-x86_64-unknown-linux-gnu.tar.xz", "glibc 2.35 asset")

local musl = platform.resolve("linux", "x86_64", "glibc", "2.34")
equal(musl.asset, "laravel-cli-x86_64-unknown-linux-musl.tar.xz", "old glibc falls back to musl")

local musl_actual = platform.resolve("linux", "x86_64", "musl", "1.2.4")
equal(musl_actual.asset, "laravel-cli-x86_64-unknown-linux-musl.tar.xz", "musl asset")

local arm_gnu = platform.resolve("linux", "arm64", "glibc", "2.39")
equal(arm_gnu.asset, "laravel-cli-aarch64-unknown-linux-gnu.tar.xz", "arm64 gnu asset")

local arm_old, arm_reason = platform.resolve("linux", "aarch64", "glibc", "2.34")
equal(arm_old, nil, "old glibc arm64 is unsupported")
assert(arm_reason:find("glibc 2.35", 1, true) ~= nil, "arm64 reason names glibc 2.35")

local darwin_arm = platform.resolve("darwin", "arm64", nil, nil)
equal(darwin_arm.asset, "laravel-cli-aarch64-apple-darwin.tar.xz", "macOS arm64 asset")

local darwin_intel = platform.resolve("macos", "x86_64", nil, nil)
equal(darwin_intel.asset, "laravel-cli-x86_64-apple-darwin.tar.xz", "macOS x86_64 asset")

local windows_intel = platform.resolve("windows", "amd64", nil, nil)
equal(windows_intel.asset, "laravel-cli-x86_64-pc-windows-msvc.zip", "Windows x86_64 asset")
equal(windows_intel.binary, "laravel.exe", "Windows executable name")

local windows_arm = platform.resolve("win32", "aarch64", nil, nil)
equal(windows_arm.asset, "laravel-cli-aarch64-pc-windows-msvc.zip", "Windows arm64 asset")

local freebsd, reason = platform.resolve("freebsd", "amd64", nil, nil)
equal(freebsd, nil, "unsupported operating system")
assert(reason:find("unsupported operating system", 1, true) ~= nil, "unsupported reason")

assert(platform.at_least("2.35", 2, 35), "glibc boundary")
assert(not platform.at_least("2.34", 2, 35), "glibc below boundary")
assert(not platform.at_least(nil, 2, 35), "missing glibc version")

print("platform_test: ok")
