--[[ QuantumHub :: components — deps: util, theme, flags, notifier ]]
return function(M)
    local C = {}

    -- === component factories (bodies come in the next batch) ===
    function C.Button(tab, opts)    end
    function C.Toggle(tab, opts)    end
    function C.Slider(tab, opts)    end
    function C.Input(tab, opts)     end
    function C.Dropdown(tab, opts)  end
    function C.Keybind(tab, opts)   end
    function C.Section(tab, opts)   end
    function C.Label(tab, opts)     end
    function C.Paragraph(tab, opts) end

    -- === tab class ===
    local Tab = {}
    Tab.__index = Tab

    function Tab:CreateButton(o)    return C.Button(self, o)    end
    function Tab:CreateToggle(o)    return C.Toggle(self, o)    end
    function Tab:CreateSlider(o)    return C.Slider(self, o)    end
    function Tab:CreateInput(o)     return C.Input(self, o)     end
    function Tab:CreateDropdown(o)  return C.Dropdown(self, o)  end
    function Tab:CreateKeybind(o)   return C.Keybind(self, o)   end
    function Tab:CreateSection(o)   return C.Section(self, o)   end
    function Tab:CreateLabel(o)     return C.Label(self, o)     end
    function Tab:CreateParagraph(o) return C.Paragraph(self, o) end

    C.TabClass = Tab
    return C
end
