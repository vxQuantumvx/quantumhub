local BASE = "https://raw.githubusercontent.com/vxQuantumvx/quantumhub/main/"

local ok, err = pcall(function()
    local src = game:HttpGet(BASE .. "src/init.lua")
    local fn = loadstring(src) or loadstring(src, "QuantumHub")
    if not fn then error("loadstring failed — executor missing loadstring?") end
    fn()
end)

if not ok then
    warn("[QuantumHub] failed to load: " .. tostring(err))
end
