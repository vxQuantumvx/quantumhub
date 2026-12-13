--[[ QuantumHub :: components — deps: util, theme, flags, notifier ]]
return function(M)
    local U = M.util
    local T = M.theme
    local F = M.flags
    local N = M.notifier

    local C = {}

    local function pcallNotify(fn, label, ...)
        local ok, err = pcall(fn, ...)
        if not ok and N then N.push("Callback error", tostring(err)) end
    end

    local function makeRow(tab, height)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, height or T.rowHeight)
        row.BackgroundColor3 = T.colors.panel
        row.BackgroundTransparency = 0.35
        row.BorderSizePixel = 0
        row.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        row.LayoutOrder = tab._nextOrder
        U.corner(row, UDim.new(0, 6))
        return row
    end

    local function makeLabel(parent, text, x)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Size = UDim2.new(1, -20, 1, 0)
        l.Position = UDim2.fromOffset(x or 10, 0)
        l.Font = T.font
        l.TextSize = T.textSize
        l.TextColor3 = T.colors.text
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Text = text or ""
        l.Parent = parent
        return l
    end

    -- Button ------------------------------------------------
    function C.Button(tab, opts)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.BackgroundColor3 = T.colors.panelAlt
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = true
        btn.Font = T.font
        btn.TextSize = T.textSize
        btn.TextColor3 = T.colors.text
        btn.Text = opts.Name or "Button"
        btn.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        btn.LayoutOrder = tab._nextOrder
        U.corner(btn, UDim.new(0, 6))

        btn.MouseButton1Click:Connect(function()
            if opts.Callback then pcallNotify(opts.Callback, "Button") end
        end)

        return {
            Destroy = function() btn:Destroy() end,
            Instance = btn,
        }
    end

    -- Toggle ------------------------------------------------
    function C.Toggle(tab, opts)
        local state = opts.CurrentValue or false
        local row = makeRow(tab)
        makeLabel(row, opts.Name or "Toggle")

        local switch = Instance.new("Frame")
        switch.Size = UDim2.fromOffset(40, 22)
        switch.Position = UDim2.new(1, -52, 0.5, -11)
        switch.BackgroundColor3 = T.colors.panelAlt
        switch.BorderSizePixel = 0
        switch.Parent = row
        U.corner(switch, UDim.new(1, 0))

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(18, 18)
        knob.Position = UDim2.fromOffset(2, 2)
        knob.BackgroundColor3 = T.colors.text
        knob.BorderSizePixel = 0
        knob.Parent = switch
        U.corner(knob, UDim.new(1, 0))

        local function paint()
            U.tween(switch, { BackgroundColor3 = state and T.colors.accent or T.colors.panelAlt })
            U.tween(knob, { Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2) })
        end
        paint()

        local function set(v)
            state = v and true or false
            paint()
            if opts.Callback then pcallNotify(opts.Callback, "Toggle", state) end
        end

        local hit = Instance.new("TextButton")
        hit.Size = UDim2.fromScale(1, 1)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.Parent = row
        hit.MouseButton1Click:Connect(function() set(not state) end)

        if opts.Flag then
            F.register(opts.Flag, state, function(v)
                state = v and true or false
                paint()
                if opts.Callback then pcallNotify(opts.Callback, "Toggle", state) end
            end)
        end

        return {
            Set = function(_, v) set(v) end,
            Get = function() return state end,
            Destroy = function() row:Destroy() end,
            Instance = row,
        }
    end

    -- Slider ------------------------------------------------
    function C.Slider(tab, opts)
        local range = opts.Range or { 0, 100 }
        local minV, maxV = range[1], range[2]
        local inc = opts.Increment or 1
        local value = opts.CurrentValue or minV

        local row = makeRow(tab, 46)
        local label = makeLabel(row, opts.Name or "Slider")
        label.Size = UDim2.new(1, -60, 0, 18)
        label.Position = UDim2.fromOffset(10, 6)

        local valueLabel = Instance.new("TextLabel")
        valueLabel.BackgroundTransparency = 1
        valueLabel.Size = UDim2.new(0, 50, 0, 18)
        valueLabel.Position = UDim2.new(1, -60, 0, 6)
        valueLabel.Font = T.font
        valueLabel.TextSize = T.textSizeSm
        valueLabel.TextColor3 = T.colors.textDim
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        valueLabel.Parent = row

        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, -20, 0, 6)
        track.Position = UDim2.new(0, 10, 1, -16)
        track.BackgroundColor3 = T.colors.panelAlt
        track.BorderSizePixel = 0
        track.Parent = row
        U.corner(track, UDim.new(1, 0))

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(0, 0, 1, 0)
        fill.BackgroundColor3 = T.colors.accent
        fill.BorderSizePixel = 0
        fill.Parent = track
        U.corner(fill, UDim.new(1, 0))

        local function clamp(v)
            v = math.clamp(v, minV, maxV)
            if inc > 0 then
                v = math.floor((v - minV) / inc + 0.5) * inc + minV
                v = math.clamp(v, minV, maxV)
            end
            return v
        end

        local function paint()
            local alpha = (value - minV) / math.max(1e-6, (maxV - minV))
            fill.Size = UDim2.new(alpha, 0, 1, 0)
            valueLabel.Text = tostring(value)
        end
        paint()

        local function set(v, fire)
            value = clamp(v)
            paint()
            if fire and opts.Callback then pcallNotify(opts.Callback, "Slider", value) end
        end

        local dragging = false
        local UIS = game:GetService("UserInputService")

        local function updateFromX(absX)
            local left = track.AbsolutePosition.X
            local width = track.AbsoluteSize.X
            if width <= 0 then return end
            local alpha = math.clamp((absX - left) / width, 0, 1)
            set(minV + alpha * (maxV - minV), true)
        end

        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                updateFromX(input.Position.X)
            end
        end)

        UIS.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                updateFromX(input.Position.X)
            end
        end)

        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        if opts.Flag then
            F.register(opts.Flag, value, function(v)
                value = clamp(v)
                paint()
                if opts.Callback then pcallNotify(opts.Callback, "Slider", value) end
            end)
        end

        return {
            Set = function(_, v) set(v, true) end,
            Get = function() return value end,
            Destroy = function() row:Destroy() end,
            Instance = row,
        }
    end

    -- Input -------------------------------------------------
    function C.Input(tab, opts)
        local row = makeRow(tab, 40)
        local label = makeLabel(row, opts.Name or "Input")
        label.Size = UDim2.new(0, 120, 1, 0)

        local box = Instance.new("TextBox")
        box.Size = UDim2.new(1, -140, 0, 26)
        box.Position = UDim2.new(1, -130, 0.5, -13)
        box.BackgroundColor3 = T.colors.panelAlt
        box.BorderSizePixel = 0
        box.ClearTextOnFocus = false
        box.Font = T.font
        box.TextSize = T.textSize
        box.TextColor3 = T.colors.text
        box.PlaceholderText = opts.Placeholder or ""
        box.PlaceholderColor3 = T.colors.textDim
        box.Text = opts.CurrentValue or ""
        box.Parent = row
        U.corner(box, UDim.new(0, 5))

        local function fire(text)
            if opts.Callback then pcallNotify(opts.Callback, "Input", text) end
        end

        box.FocusLost:Connect(function() fire(box.Text) end)

        if opts.Flag then
            F.register(opts.Flag, box.Text, function(v)
                box.Text = tostring(v)
                fire(box.Text)
            end)
        end

        return {
            Set = function(_, v) box.Text = tostring(v); fire(box.Text) end,
            Get = function() return box.Text end,
            Destroy = function() row:Destroy() end,
            Instance = row,
        }
    end

    -- Dropdown ----------------------------------------------
    function C.Dropdown(tab, opts)
        local options = opts.Options or {}
        local current = opts.CurrentOption or options[1] or ""

        local wrapper = Instance.new("Frame")
        wrapper.Size = UDim2.new(1, 0, 0, 34)
        wrapper.BackgroundTransparency = 1
        wrapper.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        wrapper.LayoutOrder = tab._nextOrder

        local header = Instance.new("TextButton")
        header.Size = UDim2.new(1, 0, 0, 34)
        header.BackgroundColor3 = T.colors.panel
        header.BackgroundTransparency = 0.35
        header.BorderSizePixel = 0
        header.Font = T.font
        header.TextSize = T.textSize
        header.TextColor3 = T.colors.text
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.Text = "  " .. (opts.Name or "Dropdown") .. ":  " .. tostring(current)
        header.Parent = wrapper
        U.corner(header, UDim.new(0, 6))

        local list = Instance.new("Frame")
        list.Size = UDim2.new(1, 0, 0, 0)
        list.Position = UDim2.fromOffset(0, 36)
        list.BackgroundColor3 = T.colors.panelAlt
        list.BorderSizePixel = 0
        list.ClipsDescendants = true
        list.Visible = false
        list.Parent = wrapper
        U.corner(list, UDim.new(0, 6))

        local listLayout = Instance.new("UIListLayout")
        listLayout.Padding = UDim.new(0, 2)
        listLayout.Parent = list
        local lp = Instance.new("UIPadding", list)
        lp.PaddingTop = UDim.new(0, 4); lp.PaddingBottom = UDim.new(0, 4)

        local open = false
        local function refresh()
            for _, c in ipairs(list:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            for _, opt in ipairs(options) do
                local ob = Instance.new("TextButton")
                ob.Size = UDim2.new(1, -8, 0, 28)
                ob.Position = UDim2.fromOffset(4, 0)
                ob.BackgroundColor3 = T.colors.panel
                ob.BackgroundTransparency = 0.4
                ob.BorderSizePixel = 0
                ob.Font = T.font
                ob.TextSize = T.textSize
                ob.TextColor3 = T.colors.text
                ob.Text = tostring(opt)
                ob.Parent = list
                U.corner(ob, UDim.new(0, 4))
                ob.MouseButton1Click:Connect(function()
                    current = opt
                    header.Text = "  " .. (opts.Name or "Dropdown") .. ":  " .. tostring(current)
                    open = false
                    list.Visible = false
                    wrapper.Size = UDim2.new(1, 0, 0, 34)
                    if opts.Callback then pcallNotify(opts.Callback, "Dropdown", current) end
                end)
            end
            local total = (#options) * 30 + 8
            list.Size = UDim2.new(1, 0, 0, open and total or 0)
            wrapper.Size = UDim2.new(1, 0, 0, 34 + (open and total or 0))
        end

        header.MouseButton1Click:Connect(function()
            open = not open
            list.Visible = open
            refresh()
        end)
        refresh()

        if opts.Flag then
            F.register(opts.Flag, current, function(v)
                current = v
                header.Text = "  " .. (opts.Name or "Dropdown") .. ":  " .. tostring(current)
                if opts.Callback then pcallNotify(opts.Callback, "Dropdown", current) end
            end)
        end

        return {
            Set = function(_, v) current = v; refresh() end,
            Get = function() return current end,
            Refresh = function(_, newOpts) options = newOpts; refresh() end,
            Destroy = function() wrapper:Destroy() end,
            Instance = wrapper,
        }
    end

    -- Keybind -----------------------------------------------
    function C.Keybind(tab, opts)
        local current = opts.CurrentKeybind or "None"
        local row = makeRow(tab)
        makeLabel(row, opts.Name or "Keybind")

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(90, 24)
        btn.Position = UDim2.new(1, -100, 0.5, -12)
        btn.BackgroundColor3 = T.colors.panelAlt
        btn.BorderSizePixel = 0
        btn.Font = T.font
        btn.TextSize = T.textSizeSm
        btn.TextColor3 = T.colors.text
        btn.Text = current
        btn.Parent = row
        U.corner(btn, UDim.new(0, 5))

        local capturing = false
        btn.MouseButton1Click:Connect(function()
            capturing = true
            btn.Text = "..."
        end)

        local UIS = game:GetService("UserInputService")
        UIS.InputBegan:Connect(function(input, processed)
            if not capturing then
                if processed then return end
                if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
                if input.KeyCode.Name == current and opts.Callback then
                    pcallNotify(opts.Callback, "Keybind", current)
                end
                return
            end
            if input.UserInputType == Enum.UserInputType.Keyboard then
                capturing = false
                current = input.KeyCode.Name
                btn.Text = current
                if opts.Callback then pcallNotify(opts.Callback, "Keybind", current) end
            end
        end)

        if opts.Flag then
            F.register(opts.Flag, current, function(v)
                current = v
                btn.Text = current
            end)
        end

        return {
            Set = function(_, v) current = v; btn.Text = current end,
            Get = function() return current end,
            Destroy = function() row:Destroy() end,
            Instance = row,
        }
    end

    -- Section / Label / Paragraph ---------------------------
    function C.Section(tab, opts)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 28)
        row.BackgroundTransparency = 1
        row.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        row.LayoutOrder = tab._nextOrder

        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Size = UDim2.new(1, 0, 1, 0)
        l.Font = T.fontBold
        l.TextSize = T.textSize
        l.TextColor3 = T.colors.accent
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Text = opts.Name or "Section"
        l.Parent = row

        return { Destroy = function() row:Destroy() end, Instance = row }
    end

    function C.Label(tab, opts)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 22)
        l.BackgroundTransparency = 1
        l.Font = T.font
        l.TextSize = T.textSize
        l.TextColor3 = T.colors.textDim
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Text = opts.Text or ""
        l.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        l.LayoutOrder = tab._nextOrder

        return { Destroy = function() l:Destroy() end, Instance = l }
    end

    function C.Paragraph(tab, opts)
        local wrapper = Instance.new("Frame")
        wrapper.Size = UDim2.new(1, 0, 0, 60)
        wrapper.BackgroundColor3 = T.colors.panel
        wrapper.BackgroundTransparency = 0.4
        wrapper.BorderSizePixel = 0
        wrapper.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        wrapper.LayoutOrder = tab._nextOrder
        U.corner(wrapper, UDim.new(0, 6))

        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Size = UDim2.new(1, -20, 0, 22)
        t.Position = UDim2.fromOffset(10, 6)
        t.Font = T.fontBold
        t.TextSize = T.textSize
        t.TextColor3 = T.colors.text
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Text = opts.Title or ""
        t.Parent = wrapper

        local c = Instance.new("TextLabel")
        c.BackgroundTransparency = 1
        c.Size = UDim2.new(1, -20, 0, 30)
        c.Position = UDim2.fromOffset(10, 28)
        c.Font = T.font
        c.TextSize = T.textSizeSm
        c.TextColor3 = T.colors.textDim
        c.TextXAlignment = Enum.TextXAlignment.Left
        c.TextWrapped = true
        c.Text = opts.Content or ""
        c.Parent = wrapper

        return { Destroy = function() wrapper:Destroy() end, Instance = wrapper }
    end

    -- Tab class ---------------------------------------------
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
