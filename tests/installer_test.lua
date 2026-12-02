package.path = "./?.lua;./?/init.lua;" .. package.path

RUNTIME = { osType = "linux", archType = "amd64" }

local installer = require("lib/installer")

local root = "/tmp/mise-laravel installer test"
local source = root .. "/laravel"
local target = {
    binary = "laravel",
    target = "x86_64-unknown-linux-musl",
}

os.execute("rm -rf '" .. root .. "' && mkdir -p '" .. root .. "'")

local handle = assert(io.open(source, "w"))
handle:write("#!/bin/sh\necho 'Laravel CLI 0.3.0'\n")
handle:close()
os.execute("chmod +x '" .. source .. "'")

installer.install(root, target, "0.3.0")

local installed = assert(io.open(root .. "/bin/laravel", "r"))
local body = installed:read("*a")
installed:close()
assert(body:find("Laravel CLI 0.3.0", 1, true) ~= nil, "binary was not moved into bin")

installer.install(root, target, "0.3.0")

local ok, err = pcall(installer.install, root, target, "9.9.9")
assert(not ok, "a mismatched version must fail")
assert(tostring(err):find("expected 9.9.9", 1, true) ~= nil, "mismatch error should name the expected version")

os.execute("rm -rf '" .. root .. "'")
print("installer_test: ok")
