--[[ QuantumHub :: components — deps: util, theme, flags, notifier
     Every factory has the shape: function(tab, opts) -> handle
     Handles expose :Set / :Get / :Destroy where stateful. ]]
return function(M)
    local C = {}
    -- Each of these will be filled with the real body in the next batch.
    -- Signature is frozen now so tab.lua can delegate without surprises.
    function C.Button(tab, opts)    end
    function C.Toggle(tab, opts)    end
    function C.Slider(tab, opts)    end
    function C.Input(tab, opts)     end
    function C.Dropdown(tab, opts)  end
    function C.Keybind(tab, opts)   end
    function C.Section(tab, opts)   end
    function C.Label(tab, opts)     end
    function C.Paragraph(tab, opts) end
    return C
end
