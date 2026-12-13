--[[ QuantumHub :: theme ]]
local T = {}

T.colors = {
    bg         = Color3.fromRGB(16, 16, 20),
    panel      = Color3.fromRGB(22, 22, 28),
    panelAlt   = Color3.fromRGB(28, 28, 36),
    stroke     = Color3.fromRGB(42, 42, 54),
    text       = Color3.fromRGB(232, 232, 240),
    textDim    = Color3.fromRGB(140, 140, 158),
    accent     = Color3.fromRGB(120, 100, 255),
    accentSoft = Color3.fromRGB(90, 76, 200),
    danger     = Color3.fromRGB(220, 80, 90),
    success    = Color3.fromRGB(90, 200, 130),
}

T.font       = Enum.Font.GothamMedium
T.fontBold   = Enum.Font.GothamBold
T.textSize   = 14
T.textSizeSm = 12
T.corner     = UDim.new(0, 8)
T.padding    = UDim.new(0, 10)
T.tween      = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Optional per-install theme override hook.
function T.setTheme(overrides)
    for k, v in pairs(overrides or {}) do
        if T.colors[k] then T.colors[k] = v end
    end
end

return T
