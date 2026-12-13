--[[ QuantumHub — single paste bootstrap ]]
local BASE = "https://raw.githubusercontent.com/vxQuantumvx/quantumhub/main/"

local ok, result = pcall(function()
    local mainSrc = game:HttpGet(BASE .. "src/QuantumHub.lua")
    if not mainSrc or #mainSrc == 0 then
        error("empty QuantumHub.lua — check repo visibility and branch name")
    end
    local chunk = loadstring(mainSrc)
    if not chunk then error("loadstring failed on QuantumHub.lua") end
    local factory = chunk()
    return factory(BASE)
end)

if not ok then
    warn("[QuantumHub] boot failed: " .. tostring(result))
    return nil
end

return result
