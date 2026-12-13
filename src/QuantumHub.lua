--[[ QuantumHub :: orchestrator
     Fetches each module over HTTP in dependency order, threads a shared
     namespace through them, returns the public API. ]]
return function(BASE)
    local VERSION     = "0.1.0"
    local API_VERSION = 1

    local M = {}  -- shared module namespace, visible to every module factory

    local ORDER = {
        "src/core/util.lua",
        "src/core/theme.lua",
        "src/core/flags.lua",
        "src/extra/notifier.lua",
        "src/ui/components.lua",
        "src/ui/tab.lua",
        "src/ui/window.lua",
    }

    local function fetch(path)
        local src = game:HttpGet(BASE .. path)
        if not src or #src == 0 then
            error("empty module: " .. path)
        end
        local chunk = loadstring(src)
        if not chunk then error("loadstring failed: " .. path) end
        return chunk()   -- returns the module factory
    end

    for _, path in ipairs(ORDER) do
        local name = path:match("([%w_]+)%.lua$")
        local ok, factory = pcall(fetch, path)
        if not ok then
            error(("[QuantumHub] module '%s' failed: %s"):format(name, tostring(factory)))
        end
        local ok2, export = pcall(factory, M)
        if not ok2 then
            error(("[QuantumHub] module '%s' threw: %s"):format(name, tostring(export)))
        end
        M[name] = export
    end

     if type(M.window) ~= "table" or type(M.window.Export) ~= "function" then
         error("[QuantumHub] window module did not export Export()")
     end
     
     local api = M.window.Export(M)
     api.version     = VERSION
     api.apiVersion  = API_VERSION
     api.modules     = M
     return api
end
