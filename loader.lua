--[[ QuantumHub — single paste bootstrap ]]
local BASE = "https://raw.githubusercontent.com/vxQuantumvx/quantumhub/main/"

local ok, err = pcall(function()
    local mainSrc = game:HttpGet(BASE .. "src/QuantumHub.lua")
    local factory = (loadstring(mainSrc) or error("loadstring unavailable"))()
    local QH = factory(BASE)      -- pass base so modules can be fetched
    return QH
end)

if not ok then
    warn("[QuantumHub] boot failed: " .. tostring(err))
end
