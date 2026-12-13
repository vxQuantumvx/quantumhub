--[[ QuantumHub :: flags — no dependencies ]]
return function(M)
    local U = M.util

    local F = {}
    F.values  = {}
    F.setters = {}
    F.order   = {}

    function F.register(name, initial, setter)
        if F.setters[name] then
            -- re-registration: replay last value so re-execution keeps state
            local prev = F.values[name]
            F.setters[name] = setter
            if prev ~= nil then setter(prev) end
            return
        end
        F.values[name]  = initial
        F.setters[name] = setter
        table.insert(F.order, name)
    end

    function F.get(name) return F.values[name] end

    function F.set(name, value)
        if not F.setters[name] then return false end
        F.values[name] = value
        local ok, err = pcall(F.setters[name], value)
        if not ok then
            M.notifier and M.notifier.push("Flag error", tostring(err))
        end
        return true
    end

    function F.snapshot() return F.values end

    function F.save(filename)
        if not U.hasFs() then return false, "no filesystem" end
        local HS = game:GetService("HttpService")
        local ok, json = pcall(HS.JSONEncode, HS, F.values)
        if not ok then return false, json end
        return U.write((filename or "config") .. ".json", json)
    end

    function F.load(filename)
        local raw = U.read((filename or "config") .. ".json")
        if not raw then return false, "no file" end
        local HS = game:GetService("HttpService")
        local ok, data = pcall(HS.JSONDecode, HS, raw)
        if not ok then return false, data end
        for k, v in pairs(data) do F.set(k, v) end
        return true
    end

    return F
end
