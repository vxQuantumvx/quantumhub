--[[ VoidHub :: util ]]
local U = {}

-- Cross-executor http. game:HttpGet is the most universal; fall back through the usual suspects.
function U.http(url)
    if game and game.HttpGet then
        local ok, res = pcall(game.HttpGet, game, url)
        if ok and res then return res end
    end
    if syn and syn.request then
        local ok, res = pcall(syn.request, { Url = url, Method = "GET" })
        if ok and res and res.Body then return res.Body end
    end
    if http and http.request then
        local ok, res = pcall(http.request, { Url = url, Method = "GET" })
        if ok and res and res.Body then return res.Body end
    end
    if request then
        local ok, res = pcall(request, { Url = url, Method = "GET" })
        if ok and res and res.Body then return res.Body end
    end
    return nil
end

-- Executor-safe global namespace. getgenv is the norm; _G fallback.
function U.genv()
    local g = (getgenv and getgenv()) or _G
    if not g.VoidHub then
        g.VoidHub = { config = {}, state = {}, version = "0.1.0" }
    end
    return g.VoidHub
end

-- File persistence, optional — no-op if executor lacks it.
function U.save(key, data)
    if not writefile or not (isfolder and isfolder("VoidHub")) then
        if makefolder then pcall(makefolder, "VoidHub") end
    end
    if not writefile then return false end
    local ok = pcall(writefile, "VoidHub/" .. key .. ".json", tostring(data))
    return ok
end

function U.load(key)
    if not (readfile and isfile) then return nil end
    if not isfile("VoidHub/" .. key .. ".json") then return nil end
    local ok, data = pcall(readfile, "VoidHub/" .. key .. ".json")
    return ok and data or nil
end

-- Cooldowns so buttons can't be spammed into the executor's grave.
local last = {}
function U.throttle(name, seconds)
    local now = os.clock()
    if last[name] and now - last[name] < (seconds or 0.4) then return false end
    last[name] = now
    return true
end

function U.notify(title, text)
    -- Placeholder: executors each have their own notifier. We fall back to warn.
    warn(("[VoidHub] %s :: %s"):format(tostring(title), tostring(text)))
end

return U
