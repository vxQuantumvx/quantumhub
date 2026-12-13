--[[ consumer usage — the shape the library promises ]]
local QH = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOURNAME/quantumhub/main/loader.lua"))()

if QH.apiVersion < 1 then
    warn("QuantumHub API too old:", QH.apiVersion)
end

local win = QH:CreateWindow({ Title = "My Script", Width = 540, Height = 400 })

local main = win:CreateTab("Main")
main:CreateSection({ Name = "Movement" })
main:CreateToggle({ Name = "Speed", Flag = "speed", Callback = function(v) end })
main:CreateSlider({ Name = "WalkSpeed", Range = { 16, 200 }, Flag = "ws", Callback = function(v) end })

win:Save("my_settings")
