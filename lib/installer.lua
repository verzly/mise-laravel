-- Normalizes the extracted Laravel CLI into <install>/bin and verifies it.

local M = {}

local function is_windows()
    return RUNTIME ~= nil and RUNTIME.osType == "windows"
end

local function separator()
    return is_windows() and "\\" or "/"
end

local function join(...)
    return table.concat({ ... }, separator())
end

local function quote(value)
    if is_windows() then
        return '"' .. value:gsub('"', '\\"') .. '"'
    end

    return "'" .. value:gsub("'", "'\\''") .. "'"
end

local function succeeded(status, _, code)
    if type(status) == "number" then
        return status == 0
    end

    if status == true then
        return code == nil or code == 0
    end

    return false
end

local function ensure_directory(path)
    local command

    if is_windows() then
        command = "mkdir " .. quote(path) .. " >NUL 2>NUL"
    else
        command = "mkdir -p " .. quote(path)
    end

    os.execute(command)
end

local function exists(path)
    local handle = io.open(path, "rb")

    if handle ~= nil then
        handle:close()
        return true
    end

    return false
end

local function read_version(path)
    local handle = io.popen(quote(path) .. " --version 2>&1")

    if handle == nil then
        return nil, "could not execute " .. path
    end

    local output = handle:read("*a") or ""
    handle:close()
    local version = output:match("Laravel CLI%s+([%w%.%-]+)")

    if version == nil then
        return nil, "unexpected --version output: " .. output:gsub("%s+$", "")
    end

    return version
end

local function find_binary(root, target)
    local candidates = {
        join(root, target.binary),
        join(root, "bin", target.binary),
        join(root, target.target, target.binary),
    }

    for _, candidate in ipairs(candidates) do
        if exists(candidate) then
            return candidate
        end
    end

    return nil
end

--- Installs the extracted executable into <root>/bin and verifies its version.
--- @param root string
--- @param target table
--- @param expected_version string
function M.install(root, target, expected_version)
    local destination = join(root, "bin", target.binary)

    if exists(destination) then
        local installed, err = read_version(destination)

        if installed == expected_version then
            return
        end

        error("Existing " .. destination .. " reports " .. tostring(installed or err) .. ", expected " .. expected_version .. ".")
    end

    local source = find_binary(root, target)

    if source == nil then
        error("The Laravel CLI archive did not contain " .. target.binary .. " for " .. target.target .. ".")
    end

    ensure_directory(join(root, "bin"))

    local ok, err = os.rename(source, destination)

    if not ok then
        error("Failed to move " .. source .. " to " .. destination .. ": " .. tostring(err))
    end

    if not is_windows() then
        local status = os.execute("chmod +x " .. quote(destination))

        if not succeeded(status) then
            error("Failed to make " .. destination .. " executable.")
        end
    end

    local installed, version_error = read_version(destination)

    if installed == nil then
        error("Installed Laravel CLI failed to run: " .. tostring(version_error))
    end

    if installed ~= expected_version then
        error("Installed Laravel CLI reports " .. installed .. ", expected " .. expected_version .. ".")
    end
end

return M
