--[[ QuantumHub :: window — deps: util, theme, tab, notifier, flags ]]
return function(M)
    local W = {}
    local Window = {}
    Window.__index = Window

    function Window:CreateTab(name, icon) end
    function Window:Save(filename)        end
    function Window:Load(filename)        end
    function Window:Destroy()             end

    function W.Export(M)
        local api = {}
        api.Theme  = M.theme
        api.Flags  = M.flags
        api.notify = function(t, x, d) M.notifier.push(t, x, d) end
        function api:CreateWindow(opts) end
        return api
    end

    return W
end
