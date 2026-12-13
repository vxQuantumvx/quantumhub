--[[ QuantumHub :: theme — no dependencies ]]
return function(_M)
    local T = {
        colors = {
            bg         = Color3.fromRGB(16, 16, 20),
            panel      = Color3.fromRGB(24, 24, 30),
            panelAlt   = Color3.fromRGB(32, 32, 40),
            stroke     = Color3.fromRGB(44, 44, 56),
            text       = Color3.fromRGB(232, 232, 240),
            textDim    = Color3.fromRGB(140, 140, 158),
            accent     = Color3.fromRGB(120, 100, 255),
            accentSoft = Color3.fromRGB(92, 78, 200),
            danger     = Color3.fromRGB(220, 80, 90),
            success    = Color3.fromRGB(90, 200, 130),
        },
        font       = Enum.Font.GothamMedium,
        fontBold   = Enum.Font.GothamBold,
        textSize   = 14,
        textSizeSm = 12,
        corner     = UDim.new(0, 8),
        rowHeight  = 36,
        pad        = 10,
        -- window defaults
        winWidth   = 520,
        winHeight  = 380,
        minWidth   = 320,
        minHeight  = 240,
    }

    T.presets = {
        dark   = { bg = Color3.fromRGB(16,16,20), panel = Color3.fromRGB(24,24,30) },
        light  = { bg = Color3.fromRGB(240,240,246), panel = Color3.fromRGB(226,226,234),
                   text = Color3.fromRGB(24,24,30), textDim = Color3.fromRGB(90,90,104) },
        amoled = { bg = Color3.fromRGB(0,0,0), panel = Color3.fromRGB(8,8,10) },
    }

    function T.set(preset)
        local p = T.presets[preset]
        if not p then return false end
        for k, v in pairs(p) do T.colors[k] = v end
        return true
    end

    function T.override(tbl)
        for k, v in pairs(tbl or {}) do
            if T.colors[k] ~= nil then T.colors[k] = v end
        end
    end

    return T
end
