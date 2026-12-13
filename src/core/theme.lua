--[[ QuantumHub :: theme — WindUI-inspired obsidian palette ]]
return function(_M)
    local T = {
        colors = {
            -- base surfaces (obsidian ladder)
            bg          = Color3.fromRGB(10, 10, 11),
            sidebar     = Color3.fromRGB(13, 13, 15),
            surface     = Color3.fromRGB(20, 20, 23),
            surface_hi  = Color3.fromRGB(26, 26, 30),
            surface_hi2 = Color3.fromRGB(33, 33, 38),

            -- borders (thin, low-contrast)
            border      = Color3.fromRGB(28, 28, 32),
            border_hi   = Color3.fromRGB(44, 44, 50),

            -- text ladder
            text        = Color3.fromRGB(237, 237, 240),
            text_dim    = Color3.fromRGB(139, 139, 148),
            text_faint  = Color3.fromRGB(88, 88, 96),

            -- accent (desaturated indigo)
            accent      = Color3.fromRGB(99, 102, 241),
            accent_soft = Color3.fromRGB(56, 58, 130),
            accent_hi   = Color3.fromRGB(129, 132, 255),

            -- semantic
            danger      = Color3.fromRGB(239, 68, 68),
            success     = Color3.fromRGB(34, 197, 94),
            warn        = Color3.fromRGB(234, 179, 8),
        },

        font       = Enum.Font.Gotham,
        fontMed    = Enum.Font.GothamMedium,
        fontBold   = Enum.Font.GothamBold,

        textSize    = 13,
        textSizeSm  = 11,
        textSizeLg  = 15,
        textSizeXl  = 18,
        textSizeXs  = 10,

        radius = {
            window  = 12,
            card    = 10,
            control = 8,
            pill    = UDim.new(1, 0),
        },

        -- layout
        sidebarW    = 200,
        contentPad  = 20,
        headerH     = 70,
        rowH        = 40,
        rowGap      = 6,

        -- window defaults
        winWidth    = 720,
        winHeight   = 460,
        minWidth    = 500,
        minHeight   = 320,

        -- motion
        tween       = TweenInfo.new(0.14, Enum.EasingStyle.Quad,  Enum.EasingDirection.Out),
        tweenSlow   = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
    }

    function T.override(tbl)
        for k, v in pairs(tbl or {}) do
            if T.colors[k] ~= nil then T.colors[k] = v end
        end
    end

    function T.set(name)
        local presets = {
            amoled = { bg = Color3.fromRGB(0,0,0), sidebar = Color3.fromRGB(0,0,0) },
        }
        local p = presets[name]
        if not p then return false end
        T.override(p)
        return true
    end

    return T
end
