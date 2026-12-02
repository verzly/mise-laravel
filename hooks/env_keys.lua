local function install_path(ctx)
    if ctx.path ~= nil then
        return ctx.path
    end

    local sdk_info = ctx.sdkInfo

    if type(sdk_info) == "table" then
        local info = sdk_info[PLUGIN.name]

        if info ~= nil and info.path ~= nil then
            return info.path
        end

        for _, value in pairs(sdk_info) do
            if type(value) == "table" and value.path ~= nil then
                return value.path
            end
        end
    end

    error("Could not determine the Laravel CLI installation directory.")
end

--- Adds the installed Laravel CLI bin directory to PATH.
--- Documentation: https://mise.jdx.dev/tool-plugin-development.html#envkeys-hook
--- @param ctx table Context provided by mise
--- @return table Environment entries
function PLUGIN:EnvKeys(ctx)
    local separator = RUNTIME.osType == "windows" and "\\" or "/"

    return {
        {
            key = "PATH",
            value = install_path(ctx) .. separator .. "bin",
        },
    }
end
