--[[ QuantumHub :: components — WindUI-inspired cards, hover, motion ]]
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

    local function card(tab, height)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, height or T.rowH)
        row.BackgroundColor3 = T.colors.surface
        row.BorderSizePixel = 0
        row.Active = true
        row.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        row.LayoutOrder = tab._nextOrder
        U.corner(row, UDim.new(0, T.radius.control))
        U.stroke(row, T.colors.border, 1)
        return row
    end

    local function label(parent, text, x, width, color, size, font)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Size = UDim2.new(0, width or 200, 1, 0)
        l.Position = UDim2.fromOffset(x or 14, 0)
        l.Font = font or T.fontMed
        l.TextSize = size or T.textSize
        l.TextColor3 = color or T.colors.text
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Text = text or ""
        l.Parent = parent
        return l
    end

    local function hover(row, normal, hovered, pressed)
        row.MouseEnter:Connect(function()
            U.tween(row, { BackgroundColor3 = hovered }, T.tween)
        end)
        row.MouseLeave:Connect(function()
            U.tween(row, { BackgroundColor3 = normal }, T.tween)
        end)
        if pressed then
            row.MouseButton1Down:Connect(function()
                U.tween(row, { BackgroundColor3 = pressed }, T.tween)
            end)
            row.MouseButton1Up:Connect(function()
                U.tween(row, { BackgroundColor3 = hovered }, T.tween)
            end)
        end
    end

    -- Button ------------------------------------------------
    function C.Button(tab, opts)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 36)
        btn.BackgroundColor3 = T.colors.surface
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.Font = T.fontMed
        btn.TextSize = T.textSize
        btn.TextColor3 = T.colors.text
        btn.Text = opts.Name or "Button"
        btn.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        btn.LayoutOrder = tab._nextOrder
        U.corner(btn, UDim.new(0, T.radius.control))
        U.stroke(btn, T.colors.border, 1)

        hover(btn, T.colors.surface, T.colors.surface_hi, T.colors.surface_hi2)

        btn.MouseButton1Click:Connect(function()
            if opts.Callback then pcallNotify(opts.Callback, "Button") end
        end)

        return { Destroy = function() btn:Destroy() end, Instance = btn }
    end

    -- Toggle ------------------------------------------------
    function C.Toggle(tab, opts)
        local state = opts.CurrentValue or false
        local row = Instance.new("TextButton")
        row.Size = UDim2.new(1, 0, 0, T.rowH)
        row.BackgroundColor3 = T.colors.surface
        row.BorderSizePixel = 0
        row.AutoButtonColor = false
        row.Text = ""
        row.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        row.LayoutOrder = tab._nextOrder
        U.corner(row, UDim.new(0, T.radius.control))
        U.stroke(row, T.colors.border, 1)

        label(row, opts.Name or "Toggle")

        local pill = Instance.new("Frame")
        pill.Size = UDim2.fromOffset(36, 20)
        pill.Position = UDim2.new(1, -50, 0.5, -10)
        pill.BackgroundColor3 = T.colors.border_hi
        pill.BorderSizePixel = 0
        pill.Active = false
        pill.Selectable = false
        pill.Parent = row
        U.corner(pill, UDim.new(1, 0))

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(16, 16)
        knob.Position = UDim2.fromOffset(2, 2)
        knob.BackgroundColor3 = T.colors.text
        knob.BorderSizePixel = 0
        knob.Active = false
        knob.Selectable = false
        knob.Parent = pill
        U.corner(knob, UDim.new(1, 0))

        local function paint()
            U.tween(pill, { BackgroundColor3 = state and T.colors.accent or T.colors.border_hi }, T.tween)
            U.tween(knob, { Position = state and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2) }, T.tween)
        end
        paint()

        local function set(v, fire)
            state = v and true or false
            paint()
            if fire and opts.Callback then pcallNotify(opts.Callback, "Toggle", state) end
        end

        hover(row, T.colors.surface, T.colors.surface_hi)
        row.MouseButton1Click:Connect(function() set(not state, true) end)

        if opts.Flag then
            F.register(opts.Flag, state, function(v)
                state = v and true or false
                paint()
                if opts.Callback then pcallNotify(opts.Callback, "Toggle", state) end
            end)
        end

        return {
            Set = function(_, v) set(v, true) end,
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

        local row = Instance.new("TextButton")
        row.Size = UDim2.new(1, 0, 0, 48)
        row.BackgroundColor3 = T.colors.surface
        row.BorderSizePixel = 0
        row.AutoButtonColor = false
        row.Text = ""
        row.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        row.LayoutOrder = tab._nextOrder
        U.corner(row, UDim.new(0, T.radius.control))
        U.stroke(row, T.colors.border, 1)

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -80, 0, 16)
        nameLabel.Position = UDim2.fromOffset(14, 8)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Font = T.fontMed
        nameLabel.TextSize = T.textSize
        nameLabel.TextColor3 = T.colors.text
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Text = opts.Name or "Slider"
        nameLabel.Parent = row

        local valueLabel = Instance.new("TextLabel")
        valueLabel.Size = UDim2.new(0, 60, 0, 16)
        valueLabel.Position = UDim2.new(1, -74, 0, 8)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Font = T.font
        valueLabel.TextSize = T.textSizeSm
        valueLabel.TextColor3 = T.colors.text_dim
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        valueLabel.Parent = row

        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, -28, 0, 4)
        track.Position = UDim2.new(0, 14, 1, -18)
        track.BackgroundColor3 = T.colors.border_hi
        track.BorderSizePixel = 0
        track.Active = true
        track.Parent = row
        U.corner(track, UDim.new(1, 0))

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(0, 0, 1, 0)
        fill.BackgroundColor3 = T.colors.accent
        fill.BorderSizePixel = 0
        fill.Active = false
        fill.Parent = track
        U.corner(fill, UDim.new(1, 0))

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(12, 12)
        knob.AnchorPoint = Vector2.new(0.5, 0.5)
        knob.Position = UDim2.new(0, 0, 0.5, 0)
        knob.BackgroundColor3 = T.colors.text
        knob.BorderSizePixel = 0
        knob.Active = false
        knob.Parent = fill
        U.corner(knob, UDim.new(1, 0))

        local function clamp(v)
            v = math.clamp(v, minV, maxV)
            if inc > 0 then
                v = math.floor((v - minV) / inc + 0.5) * inc + minV
                v = math.clamp(v, minV, maxV)
            end
            return v
        end

        local function paint()
            local a = (value - minV) / math.max(1e-6, (maxV - minV))
            fill.Size = UDim2.new(a, 0, 1, 0)
            valueLabel.Text = tostring(value)
        end
        paint()

        local function set(v, fire)
            value = clamp(v)
            paint()
            if fire and opts.Callback then pcallNotify(opts.Callback, "Slider", value) end
        end

        local UIS = game:GetService("UserInputService")
        local dragging = false
        local function updateFromX(absX)
            local left = track.AbsolutePosition.X
            local width = track.AbsoluteSize.X
            if width <= 0 then return end
            local a = math.clamp((absX - left) / width, 0, 1)
            set(minV + a * (maxV - minV), true)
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

        hover(row, T.colors.surface, T.colors.surface_hi)

        if opts.Flag then
            F.register(opts.Flag, value, function(v)
                value = clamp(v); paint()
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
        local row = card(tab, 44)

        local lbl = label(row, opts.Name or "Input", 14, 130)
        lbl.Size = UDim2.new(0, 130, 1, 0)

        local box = Instance.new("TextBox")
        box.Size = UDim2.new(1, -160, 0, 28)
        box.Position = UDim2.new(1, -150, 0.5, -14)
        box.BackgroundColor3 = T.colors.surface_hi
        box.BorderSizePixel = 0
        box.ClearTextOnFocus = false
        box.Font = T.font
        box.TextSize = T.textSizeSm
        box.TextColor3 = T.colors.text
        box.PlaceholderText = opts.Placeholder or ""
        box.PlaceholderColor3 = T.colors.text_faint
        box.Text = opts.CurrentValue or ""
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.Parent = row
        U.corner(box, UDim.new(0, 6))
        U.stroke(box, T.colors.border, 1)

        box.Focused:Connect(function()
            U.tween(box, { BackgroundColor3 = T.colors.surface_hi2 }, T.tween)
        end)
        box.FocusLost:Connect(function()
            U.tween(box, { BackgroundColor3 = T.colors.surface_hi }, T.tween)
            if opts.Callback then pcallNotify(opts.Callback, "Input", box.Text) end
        end)

        if opts.Flag then
            F.register(opts.Flag, box.Text, function(v)
                box.Text = tostring(v)
                if opts.Callback then pcallNotify(opts.Callback, "Input", box.Text) end
            end)
        end

        return {
            Set = function(_, v) box.Text = tostring(v) end,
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
        wrapper.Size = UDim2.new(1, 0, 0, 40)
        wrapper.BackgroundTransparency = 1
        wrapper.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        wrapper.LayoutOrder = tab._nextOrder

        local header = Instance.new("TextButton")
        header.Size = UDim2.new(1, 0, 0, 40)
        header.BackgroundColor3 = T.colors.surface
        header.BorderSizePixel = 0
        header.AutoButtonColor = false
        header.Font = T.fontMed
        header.TextSize = T.textSize
        header.TextColor3 = T.colors.text
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.Text = "  " .. (opts.Name or "Dropdown") .. "   " .. tostring(current)
        header.Parent = wrapper
        U.corner(header, UDim.new(0, T.radius.control))
        U.stroke(header, T.colors.border, 1)

        hover(header, T.colors.surface, T.colors.surface_hi)

        local list = Instance.new("Frame")
        list.Size = UDim2.new(1, 0, 0, 0)
        list.Position = UDim2.fromOffset(0, 42)
        list.BackgroundColor3 = T.colors.surface
        list.BorderSizePixel = 0
        list.ClipsDescendants = true
        list.Visible = false
        list.Parent = wrapper
        U.corner(list, UDim.new(0, T.radius.control))
        U.stroke(list, T.colors.border, 1)

        local listLayout = Instance.new("UIListLayout")
        listLayout.Padding = UDim.new(0, 2)
        listLayout.Parent = list
        local lp = Instance.new("UIPadding", list)
        lp.PaddingTop = UDim.new(0, 6); lp.PaddingBottom = UDim.new(0, 6)
        lp.PaddingLeft = UDim.new(0, 6); lp.PaddingRight = UDim.new(0, 6)

        local open = false
        local function refresh()
            for _, c in ipairs(list:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            for _, opt in ipairs(options) do
                local ob = Instance.new("TextButton")
                ob.Size = UDim2.new(1, 0, 0, 28)
                ob.BackgroundColor3 = T.colors.surface
                ob.BorderSizePixel = 0
                ob.AutoButtonColor = false
                ob.Font = T.font
                ob.TextSize = T.textSizeSm
                ob.TextColor3 = T.colors.text
                ob.TextXAlignment = Enum.TextXAlignment.Left
                ob.Text = "  " .. tostring(opt)
                ob.Parent = list
                U.corner(ob, UDim.new(0, 5))
                hover(ob, T.colors.surface, T.colors.surface_hi)
                ob.MouseButton1Click:Connect(function()
                    current = opt
                    header.Text = "  " .. (opts.Name or "Dropdown") .. "   " .. tostring(current)
                    open = false
                    list.Visible = false
                    wrapper.Size = UDim2.new(1, 0, 0, 40)
                    if opts.Callback then pcallNotify(opts.Callback, "Dropdown", current) end
                end)
            end
            local total = (#options) * 30 + 12
            list.Size = UDim2.new(1, 0, 0, open and total or 0)
            wrapper.Size = UDim2.new(1, 0, 0, 40 + (open and total + 2 or 0))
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
                header.Text = "  " .. (opts.Name or "Dropdown") .. "   " .. tostring(current)
                if opts.Callback then pcallNotify(opts.Callback, "Dropdown", current) end
            end)
        end

        return {
            Set = function(_, v) current = v; refresh() end,
            Get = function() return current end,
            Refresh = function(_, o) options = o; refresh() end,
            Destroy = function() wrapper:Destroy() end,
            Instance = wrapper,
        }
    end

    -- Keybind -----------------------------------------------
    function C.Keybind(tab, opts)
        local current = opts.CurrentKeybind or "None"
        local row = card(tab, T.rowH)

        label(row, opts.Name or "Keybind")

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(84, 26)
        btn.Position = UDim2.new(1, -96, 0.5, -13)
        btn.BackgroundColor3 = T.colors.surface_hi
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.Font = T.fontMed
        btn.TextSize = T.textSizeSm
        btn.TextColor3 = T.colors.text
        btn.Text = current
        btn.Parent = row
        U.corner(btn, UDim.new(0, 6))
        U.stroke(btn, T.colors.border, 1)
        hover(btn, T.colors.surface_hi, T.colors.surface_hi2)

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
                current = v; btn.Text = current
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
        local wrapper = Instance.new("Frame")
        wrapper.Size = UDim2.new(1, 0, 0, 32)
        wrapper.BackgroundTransparency = 1
        wrapper.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        wrapper.LayoutOrder = tab._nextOrder

        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 16)
        l.Position = UDim2.fromOffset(2, 6)
        l.BackgroundTransparency = 1
        l.Font = T.fontBold
        l.TextSize = T.textSizeXs
        l.TextColor3 = T.colors.text_faint
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Text = string.upper(opts.Name or "Section")
        l.Parent = wrapper

        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, 0, 0, 1)
        line.Position = UDim2.new(0, 0, 1, -6)
        line.BackgroundColor3 = T.colors.border
        line.BorderSizePixel = 0
        line.Parent = wrapper

        return { Destroy = function() wrapper:Destroy() end, Instance = wrapper }
    end

    function C.Label(tab, opts)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 20)
        l.BackgroundTransparency = 1
        l.Font = T.font
        l.TextSize = T.textSizeSm
        l.TextColor3 = T.colors.text_dim
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Text = opts.Text or ""
        l.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        l.LayoutOrder = tab._nextOrder

        return { Destroy = function() l:Destroy() end, Instance = l }
    end

    function C.Paragraph(tab, opts)
        local wrapper = Instance.new("Frame")
        wrapper.Size = UDim2.new(1, 0, 0, 70)
        wrapper.BackgroundColor3 = T.colors.surface
        wrapper.BorderSizePixel = 0
        wrapper.Parent = tab.page
        tab._nextOrder = tab._nextOrder + 1
        wrapper.LayoutOrder = tab._nextOrder
        U.corner(wrapper, UDim.new(0, T.radius.control))
        U.stroke(wrapper, T.colors.border, 1)

        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Size = UDim2.new(1, -28, 0, 18)
        t.Position = UDim2.fromOffset(14, 10)
        t.Font = T.fontMed
        t.TextSize = T.textSize
        t.TextColor3 = T.colors.text
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Text = opts.Title or ""
        t.Parent = wrapper

        local c = Instance.new("TextLabel")
        c.BackgroundTransparency = 1
        c.Size = UDim2.new(1, -28, 0, 34)
        c.Position = UDim2.fromOffset(14, 32)
        c.Font = T.font
        c.TextSize = T.textSizeSm
        c.TextColor3 = T.colors.text_dim
        c.TextXAlignment = Enum.TextXAlignment.Left
        c.TextYAlignment = Enum.TextYAlignment.Top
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
