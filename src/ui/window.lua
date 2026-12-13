--[[ QuantumHub :: window — deps: util, theme, flags, notifier, components ]]
return function(M)
    local U = M.util
    local T = M.theme
    local F = M.flags
    local N = M.notifier
    local C = M.components

    local W = {}
    local Window = {}
    Window.__index = Window

    local function hostGui(name)
        local gui = Instance.new("ScreenGui")
        gui.Name = name or "QuantumHub"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        local ok = pcall(function()
            gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
        end)
        if not ok then
            gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
        end
        return gui
    end

    function Window:CreateTab(name, _icon)
        local self2 = self
        local idx = #self._tabOrder + 1

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(90, 26)
        btn.BackgroundColor3 = T.colors.panelAlt
        btn.BorderSizePixel = 0
        btn.Font = T.font
        btn.TextSize = T.textSizeSm
        btn.TextColor3 = T.colors.textDim
        btn.Text = name
        btn.LayoutOrder = idx
        btn.Parent = self._strip
        U.corner(btn, UDim.new(0, 6))

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 3
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.ScrollingDirection = Enum.ScrollingDirection.Y
        page.Visible = false
        page.Parent = self._content

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 8)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = page
        local p = Instance.new("UIPadding", page)
        p.PaddingTop = UDim.new(0, 10); p.PaddingBottom = UDim.new(0, 10)
        p.PaddingLeft = UDim.new(0, 12); p.PaddingRight = UDim.new(0, 12)

        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
        end)

        local tab = setmetatable({
            name = name,
            page = page,
            btn = btn,
            layout = layout,
            _window = self2,
            _nextOrder = 0,
        }, C.TabClass)

        btn.MouseButton1Click:Connect(function()
            for _, other in pairs(self2.tabs) do
                other.page.Visible = false
                other.btn.BackgroundColor3 = T.colors.panelAlt
                other.btn.TextColor3 = T.colors.textDim
            end
            page.Visible = true
            btn.BackgroundColor3 = T.colors.accentSoft
            btn.TextColor3 = T.colors.text
        end)

        self.tabs[name] = tab
        table.insert(self._tabOrder, name)
        if #self._tabOrder == 1 then
            page.Visible = true
            btn.BackgroundColor3 = T.colors.accentSoft
            btn.TextColor3 = T.colors.text
        end

        self._stripLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            self._strip.CanvasSize = UDim2.new(0, self._stripLayout.AbsoluteContentSize.X + 16, 0, 0)
        end)

        return tab
    end

    function Window:Save(filename)
        local ok, err = F.save(filename)
        if not ok and N then N.push("Save failed", tostring(err)) end
        return ok
    end

    function Window:Load(filename)
        local ok, err = F.load(filename)
        if not ok and N then N.push("Load failed", tostring(err)) end
        return ok
    end

    function Window:Destroy()
        pcall(function() self._gui:Destroy() end)
    end

    -- public API --------------------------------------------
    local API = {}
    API.__index = API

    function API:CreateWindow(opts)
        opts = opts or {}

        local gui = hostGui("QuantumHub")

        local frame = Instance.new("Frame")
        frame.Name = "Window"
        local w = opts.Width  or T.winWidth
        local h = opts.Height or T.winHeight
        frame.Size = UDim2.fromOffset(w, h)
        frame.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
        frame.BackgroundColor3 = T.colors.bg
        frame.BorderSizePixel = 0
        frame.ClipsDescendants = true
        frame.Active = true
        frame.Parent = gui
        U.corner(frame, UDim.new(0, 10))
        U.stroke(frame, T.colors.stroke, 1)

        -- title bar
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, 0, 0, 40)
        bar.BackgroundColor3 = T.colors.panel
        bar.BorderSizePixel = 0
        bar.Parent = frame
        U.corner(bar, UDim.new(0, 10))

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -130, 1, 0)
        title.Position = UDim2.fromOffset(14, 0)
        title.BackgroundTransparency = 1
        title.Font = T.fontBold
        title.TextSize = 15
        title.TextColor3 = T.colors.text
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = opts.Title or "QuantumHub"
        title.Parent = bar

        local function iconBtn(text, rightOffset, onClick)
            local b = Instance.new("TextButton")
            b.Size = UDim2.fromOffset(28, 28)
            b.Position = UDim2.new(1, rightOffset, 0.5, -14)
            b.BackgroundColor3 = T.colors.panelAlt
            b.BorderSizePixel = 0
            b.Font = T.fontBold
            b.TextSize = 16
            b.TextColor3 = T.colors.text
            b.Text = text
            b.Parent = bar
            U.corner(b, UDim.new(0, 6))
            b.MouseButton1Click:Connect(onClick)
            return b
        end

        local collapsed = false
        iconBtn("×", -36, function() gui:Destroy() end)
        iconBtn("–", -70, function()
            collapsed = not collapsed
            frame.Size = collapsed
                and UDim2.fromOffset(frame.Size.X.Offset, 40)
                or UDim2.fromOffset(frame.Size.X.Offset, h)
        end)

        -- tab strip
        local strip = Instance.new("Frame")
        strip.Size = UDim2.new(1, 0, 0, 36)
        strip.Position = UDim2.fromOffset(0, 40)
        strip.BackgroundColor3 = T.colors.panel
        strip.BorderSizePixel = 0
        strip.Parent = frame

        local stripScroll = Instance.new("ScrollingFrame")
        stripScroll.Size = UDim2.fromScale(1, 1)
        stripScroll.BackgroundTransparency = 1
        stripScroll.BorderSizePixel = 0
        stripScroll.ScrollBarThickness = 2
        stripScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        stripScroll.ScrollingDirection = Enum.ScrollingDirection.X
        stripScroll.Parent = strip

        local stripLayout = Instance.new("UIListLayout")
        stripLayout.FillDirection = Enum.FillDirection.Horizontal
        stripLayout.Padding = UDim.new(0, 6)
        stripLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        stripLayout.SortOrder = Enum.SortOrder.LayoutOrder
        stripLayout.Parent = stripScroll
        Instance.new("UIPadding", stripScroll).PaddingLeft = UDim.new(0, 8)

        local content = Instance.new("Frame")
        content.Size = UDim2.new(1, 0, 1, -76)
        content.Position = UDim2.fromOffset(0, 76)
        content.BackgroundTransparency = 1
        content.Parent = frame

        local win = setmetatable({
            _gui         = gui,
            _frame       = frame,
            _strip       = stripScroll,
            _stripLayout = stripLayout,
            _content     = content,
            tabs         = {},
            _tabOrder    = {},
        }, Window)

        -- drag (mouse + touch)
        local UIS = game:GetService("UserInputService")
        local dragging, dragStart, winStart = false, nil, nil

        bar.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            dragging = true
            dragStart = input.Position
            winStart = frame.Position
        end)

        UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local d = input.Position - dragStart
            frame.Position = UDim2.new(
                winStart.X.Scale, winStart.X.Offset + d.X,
                winStart.Y.Scale, winStart.Y.Offset + d.Y
            )
        end)

        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        return win
    end

    function W.Export(M)
        local api = setmetatable({}, API)
        api.Theme  = T
        api.Flags  = F
        api.notify = function(t, x, d)
            if N then N.push(t, x, d) end
        end
        return api
    end

    return W
end
