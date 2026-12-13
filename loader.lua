--[[ QuantumHub — diagnostic loader ]]
local BASE = "https://raw.githubusercontent.com/vxQuantumvx/quantumhub/main/"

local report = { steps = {}, ok = false }

local function step(name, fn)
    local ok, res = pcall(fn)
    table.insert(report.steps, {
        name = name,
        ok = ok,
        result = ok and res or tostring(res),
    })
    return ok, res
end

step("executor.loadstring", function()
    return type(loadstring) == "function"
end)

step("executor.HttpGet", function()
    return type(game.HttpGet) == "function"
end)

step("fetch.loader_root", function()
    local src = game:HttpGet(BASE .. "src/QuantumHub.lua")
    if not src or #src == 0 then error("empty body returned") end
    return "bytes=" .. #src
end)

for _, path in ipairs({
    "src/core/util.lua",
    "src/core/theme.lua",
    "src/core/flags.lua",
    "src/extra/notifier.lua",
    "src/ui/components.lua",
    "src/ui/tab.lua",
    "src/ui/window.lua",
}) do
    step("fetch." .. path, function()
        local src = game:HttpGet(BASE .. path)
        if not src or #src == 0 then error("empty body") end
        if src:sub(1, 9):lower():find("not found") then
            error("got HTML 404 page instead of source")
        end
        return "bytes=" .. #src
    end)
end

step("factory.run", function()
    local src = game:HttpGet(BASE .. "src/QuantumHub.lua")
    local chunk = loadstring(src)
    if not chunk then error("loadstring(QuantumHub.lua) returned nil") end
    local factory = chunk()
    if type(factory) ~= "function" then
        error("QuantumHub.lua did not return a function, got " .. type(factory))
    end
    local api = factory(BASE)
    if type(api) ~= "table" then
        error("factory(BASE) returned " .. type(api) .. " not table")
    end
    return "apiVersion=" .. tostring(api.apiVersion)
end)

report.ok = true

-- Print everything, plainly
print("===== QuantumHub Diagnostic =====")
for _, s in ipairs(report.steps) do
    print(string.format("[%s] %s -> %s",
        s.ok and "OK" or "FAIL", s.name, tostring(s.result)))
end
print("=================================")

return report
