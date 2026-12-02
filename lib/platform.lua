-- Maps mise runtime platforms to Laravel CLI release assets.
-- Asset names are verified against laravel/cli-releases v0.3.0.

local M = {}

local TARGETS = {
    linux = {
        x86_64 = {
            gnu = {
                target = "x86_64-unknown-linux-gnu",
                asset = "laravel-cli-x86_64-unknown-linux-gnu.tar.xz",
                binary = "laravel",
                glibc = "2.35",
            },
            musl = {
                target = "x86_64-unknown-linux-musl",
                asset = "laravel-cli-x86_64-unknown-linux-musl.tar.xz",
                binary = "laravel",
            },
        },
        aarch64 = {
            gnu = {
                target = "aarch64-unknown-linux-gnu",
                asset = "laravel-cli-aarch64-unknown-linux-gnu.tar.xz",
                binary = "laravel",
                glibc = "2.35",
            },
        },
    },
    darwin = {
        x86_64 = {
            native = {
                target = "x86_64-apple-darwin",
                asset = "laravel-cli-x86_64-apple-darwin.tar.xz",
                binary = "laravel",
            },
        },
        aarch64 = {
            native = {
                target = "aarch64-apple-darwin",
                asset = "laravel-cli-aarch64-apple-darwin.tar.xz",
                binary = "laravel",
            },
        },
    },
    windows = {
        x86_64 = {
            native = {
                target = "x86_64-pc-windows-msvc",
                asset = "laravel-cli-x86_64-pc-windows-msvc.zip",
                binary = "laravel.exe",
            },
        },
        aarch64 = {
            native = {
                target = "aarch64-pc-windows-msvc",
                asset = "laravel-cli-aarch64-pc-windows-msvc.zip",
                binary = "laravel.exe",
            },
        },
    },
}

--- @param value string|nil
--- @return string|nil
function M.normalize_os(value)
    value = tostring(value or ""):lower()

    if value == "windows" or value == "win32" or value == "mingw" then
        return "windows"
    end

    if value == "darwin" or value == "macos" or value == "mac" then
        return "darwin"
    end

    if value == "linux" then
        return "linux"
    end

    return nil
end

--- @param value string|nil
--- @return string|nil
function M.normalize_arch(value)
    value = tostring(value or ""):lower()

    if value == "amd64" or value == "x86_64" or value == "x64" then
        return "x86_64"
    end

    if value == "arm64" or value == "aarch64" then
        return "aarch64"
    end

    return nil
end

--- Detects the Linux libc and its version without installing anything.
--- @return string|nil libc "glibc" or "musl"
--- @return string|nil version
function M.detect_libc()
    local handle = io.popen("ldd --version 2>&1")

    if handle ~= nil then
        local line = handle:read("*l") or ""
        handle:close()
        local lowered = line:lower()

        if lowered:find("musl", 1, true) then
            return "musl", line:match("(%d+%.%d+)")
        end

        if lowered:find("glibc", 1, true) or lowered:find("gnu libc", 1, true) then
            return "glibc", line:match("(%d+%.%d+)%s*$") or line:match("(%d+%.%d+)")
        end
    end

    local alpine = io.open("/etc/alpine-release", "r")

    if alpine ~= nil then
        alpine:close()
        return "musl", nil
    end

    return nil, nil
end

--- @param version string|nil
--- @param major number
--- @param minor number
--- @return boolean
function M.at_least(version, major, minor)
    if version == nil then
        return false
    end

    local actual_major, actual_minor = version:match("^(%d+)%.(%d+)")

    if actual_major == nil then
        return false
    end

    actual_major = tonumber(actual_major)
    actual_minor = tonumber(actual_minor)

    return actual_major > major or (actual_major == major and actual_minor >= minor)
end

--- Resolves a platform from explicit values, keeping host inspection out of the mapping.
--- @param os_name string
--- @param arch string
--- @param libc string|nil
--- @param libc_version string|nil
--- @return table|nil
--- @return string|nil reason
function M.resolve(os_name, arch, libc, libc_version)
    local normalized_os = M.normalize_os(os_name)
    local normalized_arch = M.normalize_arch(arch)

    if normalized_os == nil then
        return nil, "unsupported operating system: " .. tostring(os_name)
    end

    if normalized_arch == nil then
        return nil, "unsupported architecture: " .. tostring(arch)
    end

    local os_targets = TARGETS[normalized_os]

    if os_targets == nil or os_targets[normalized_arch] == nil then
        return nil, "no Laravel CLI release for " .. normalized_os .. "/" .. normalized_arch
    end

    local arch_targets = os_targets[normalized_arch]

    if normalized_os == "linux" then
        local use_gnu = libc == "glibc" and M.at_least(libc_version, 2, 35)

        if use_gnu and arch_targets.gnu ~= nil then
            return arch_targets.gnu
        end

        if arch_targets.musl ~= nil then
            return arch_targets.musl
        end

        return nil, "Linux " .. normalized_arch .. " requires glibc 2.35 or newer; detected "
            .. tostring(libc or "unknown libc") .. " " .. tostring(libc_version or "")
    end

    return arch_targets.native
end

--- Resolves the current mise runtime platform.
--- @return table|nil
--- @return string|nil reason
function M.current()
    local os_name = M.normalize_os(RUNTIME.osType)
    local arch = M.normalize_arch(RUNTIME.archType)
    local libc = nil
    local libc_version = nil

    if os_name == "linux" then
        libc, libc_version = M.detect_libc()
    end

    return M.resolve(RUNTIME.osType, RUNTIME.archType, libc, libc_version)
end

return M
