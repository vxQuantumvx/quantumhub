--[[ QuantumHub :: init ]]
local U = require(script.Parent.util)
local Lib = require(script.Parent.ui.library)

local env = U.genv()
local lib = Lib.new({ title = "QuantumHub", width = 520, height = 380 })
env.lib = lib

-- Smoke test tab so you can verify boot before we wire components.
local tab = lib:Tab("Home")
U.notify("QuantumHub", "v" .. env.version .. " booted.")

return env
