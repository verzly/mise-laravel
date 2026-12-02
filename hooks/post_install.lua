local installer = require("lib/installer")
local platform = require("lib/platform")

--- Normalizes the extracted Laravel CLI into <install>/bin and verifies it.
--- Documentation: https://mise.jdx.dev/tool-plugin-development.html#postinstall-hook
--- @param ctx {rootPath: string, runtimeVersion: string} Context
function PLUGIN:PostInstall(ctx)
    local target, reason = platform.current()

    if target == nil then
        error(
            "Unsupported platform for Laravel CLI "
                .. tostring(ctx.runtimeVersion)
                .. ".\n"
                .. "Operating system: "
                .. tostring(RUNTIME.osType)
                .. "\n"
                .. "Architecture: "
                .. tostring(RUNTIME.archType)
                .. "\n"
                .. "Reason: "
                .. tostring(reason)
        )
    end

    local root = ctx.rootPath

    if root == nil and type(ctx.sdkInfo) == "table" then
        local info = ctx.sdkInfo[PLUGIN.name]

        if info ~= nil then
            root = info.path
        else
            for _, value in pairs(ctx.sdkInfo) do
                if type(value) == "table" and value.path ~= nil then
                    root = value.path
                    break
                end
            end
        end
    end

    if root == nil then
        error("Could not determine the Laravel CLI installation directory.")
    end

    installer.install(root, target, tostring(ctx.runtimeVersion))
end
