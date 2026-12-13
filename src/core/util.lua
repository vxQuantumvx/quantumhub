--[[ QuantumHub :: util — no dependencies ]]
return function(_M)
    local U = {}

    -- ---- environment ----
    function U.genv()
        local g = (getgenv and getgenv()) or _G
        g.QuantumHub = g.QuantumHub or {}
        return g.QuantumHub
    end

    function U.hasFs()   return writefile ~= nil and readfile ~= nil end
    function U.hasHttp() return game and game.HttpGet ~= nil end

    function U.write(path, data)
        if not writefile then return false end
        if makefolder and isfolder and not isfolder("QuantumHub") then
            pcall(makefolder, "QuantumHub")
        end
        return pcall(writefile, "QuantumHub/" .. path, tostring(data))
    end

    function U.read(path)
        if not (readfile and isfile) then return nil end
        local full = "QuantumHub/" .. path
        if not isfile(full) then return nil end
        local ok, data = pcall(readfile, full)
        return ok and data or nil
    end

    -- ---- http ----
    function U.http(url)
        if game and game.HttpGet then
            local ok, res = pcall(game.HttpGet, game, url)
            if ok and res then return res end
        end
        for _, impl in ipairs({
            function() return syn and syn.request end,
            function() return http and http.request end,
            function() return request end,
        }) do
            local r = impl()
            if r then
                local ok, res = pcall(r, { Url = url, Method = "GET" })
                if ok and res and res.Body then return res.Body end
            end
        end
        return nil
    end

    -- ---- instantiation helpers ----
    function U.corner(inst, r)
        local c = Instance.new("UICorner")
        c.CornerRadius = r or UDim.new(0, 8)
        c.Parent = inst
        return c
    end

    function U.stroke(inst, color, thickness)
        local s = Instance.new("UIStroke")
        if color then s.Color = color end
        s.Thickness = thickness or 1
        s.Parent = inst
        return s
    end

    function U.pad(inst, top, bottom, left, right)
        local p = Instance.new("UIPadding")
        p.PaddingTop    = UDim.new(0, top    or 0)
        p.PaddingBottom = UDim.new(0, bottom or 0)
        p.PaddingLeft   = UDim.new(0, left   or 0)
        p.PaddingRight  = UDim.new(0, right  or 0)
        p.Parent = inst
        return p
    end

    function U.tween(inst, props, info)
        local TS = game:GetService("TweenService")
        local ti = info or TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tw = TS:Create(inst, ti, props)
        tw:Play()
        return tw
    end

    function U.pcallNotify(fn, notify, label, ...)
        local ok, err = pcall(fn, ...)
        if not ok and notify then notify("Callback error", tostring(err)) end
        return ok
    end

    return U
end
