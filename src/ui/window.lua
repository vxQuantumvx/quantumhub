--[[ QuantumHub :: window — sidebar layout, drag, resize ]]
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

        -- nav item (sidebar)
        local nav = Instance.new("TextButton")
        nav.Size = UDim2.new(1, 0, 0, 32)
        nav.BackgroundColor3 = T.colors.sidebar
        nav.BackgroundTransparency = 1
        nav.BorderSizePixel = 0
        nav.AutoButtonColor = false
        nav.Font = T.fontMed
        nav.TextSize = T.textSize
        nav.TextColor3 = T.colors.text_dim
        nav.TextXAlignment = Enum.TextXAlignment.Left
        nav.Text = "   " .. name
        nav.LayoutOrder = idx
        nav.Parent = self._navScroll
        U.corner(nav, UDim.new(0, T.radius.control))

        nav.MouseEnter:Connect(function()
            if self._activeTab ~= name then
                U.tween(nav, {
                    BackgroundTransparency = 0,
                    BackgroundColor3 = T.colors.surface,
                    TextColor3 = T.colors.text,
                }, T.tween)
            end
        end)
        nav.MouseLeave:Connect(function()
            if self._activeTab ~= name then
                U.tween(nav, {
                    BackgroundTransparency = 1,
                    TextColor3 = T.colors.text_dim,
                }, T.tween)
            end
        end)

        -- page
        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = T.colors.border_hi
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.ScrollingDirection = Enum.ScrollingDirection.Y
        page.Visible = false
        page.Parent = self._pageHolder

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, T.rowGap)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = page
        local p = Instance.new("UIPadding", page)
        p.PaddingTop = UDim.new(0, 4)
        p.PaddingBottom = UDim.new(0, 16)
        p.PaddingLeft = UDim.new(0, T.contentPad)
        p.PaddingRight = UDim.new(0, T.contentPad)

        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
        end)

        local tab = setmetatable({
            name = name,
            page = page,
            nav = nav,
            layout = layout,
            _window = self2,
            _nextOrder = 0,
        }, C.TabClass)

        nav.MouseButton1Click:Connect(function()
            for _, other in pairs(self2.tabs) do
                other.page.Visible = false
                U.tween(other.nav, {
                    BackgroundTransparency = 1,
                    TextColor3 = T.colors.text_dim,
                }, T.tween)
            end
            page.Visible = true
            U.tween(nav, {
                BackgroundTransparency = 0,
                BackgroundColor3 = T.colors.surface,
                TextColor3 = T.colors.text,
            }, T.tween)
            self2._activeTab = name
            if self2._headerTitle then
                self2._headerTitle.Text = name
            end
            if self2._headerSub then
                self2._headerSub.Text = "QuantumHub · " .. name
            end
        end)

        self.tabs[name] = tab
        table.insert(self._tabOrder, name)
        if #self._tabOrder == 1 then
            page.Visible = true
            nav.BackgroundTransparency = 0
            nav.BackgroundColor3 = T.colors.surface
            nav.TextColor3 = T.colors.text
            self._activeTab = name
            if self._headerTitle then self._headerTitle.Text = name end
            if self._headerSub then self._headerSub.Text = "QuantumHub · " .. name end
        end

        return tab
    end

    function Window:SetUser(info)
        info = info or {}
        if self._userName then self._userName.Text = info.Name or "User" end
        if self._userSub then self._userSub.Text = info.Subtitle or "executor" end
        if info.Initial and self._userInitial then
            self._userInitial.Text = string.upper(info.Initial:sub(1, 1))
        end
        return self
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

    -- public API
    local API = {}
    API.__index = API

    function API:CreateWindow(opts)
        opts = opts or {}
        local gui = hostGui("QuantumHub")
        local w = opts.Width  or T.winWidth
        local h = opts.Height or T.winHeight

        -- outer window
        local frame = Instance.new("Frame")
        frame.Name = "Window"
        frame.Size = UDim2.fromOffset(w, h)
        frame.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
        frame.BackgroundColor3 = T.colors.bg
        frame.BorderSizePixel = 0
        frame.ClipsDescendants = true
        frame.Active = true
        frame.Parent = gui
        U.corner(frame, UDim.new(0, T.radius.window))
        U.stroke(frame, T.colors.border, 1)

        -- sidebar
        local sidebar = Instance.new("Frame")
        sidebar.Size = UDim2.new(0, T.sidebarW, 1, 0)
        sidebar.BackgroundColor3 = T.colors.sidebar
        sidebar.BorderSizePixel = 0
        sidebar.Parent = frame

        local sideBorder = Instance.new("Frame")
        sideBorder.Size = UDim2.new(0, 1, 1, 0)
        sideBorder.Position = UDim2.new(1, -1, 0, 0)
        sideBorder.BackgroundColor3 = T.colors.border
        sideBorder.BorderSizePixel = 0
        sideBorder.Parent = sidebar

        -- top strip (drag handle + brand + window controls)
        local topStrip = Instance.new("Frame")
        topStrip.Size = UDim2.new(1, 0, 0, 48)
        topStrip.BackgroundTransparency = 1
        topStrip.Parent = sidebar

        local dragHandle = Instance.new("TextButton")
        dragHandle.Size = UDim2.fromScale(1, 1)
        dragHandle.BackgroundTransparency = 1
        dragHandle.Text = ""
        dragHandle.AutoButtonColor = false
        dragHandle.Parent = topStrip

        local brand = Instance.new("TextLabel")
        brand.Size = UDim2.new(1, -80, 1, 0)
        brand.Position = UDim2.fromOffset(16, 0)
        brand.BackgroundTransparency = 1
        brand.Font = T.fontBold
        brand.TextSize = T.textSizeLg
        brand.TextColor3 = T.colors.text
        brand.TextXAlignment = Enum.TextXAlignment.Left
        brand.Text = opts.Title or "QuantumHub"
        brand.Parent = topStrip

        local function ctrlBtn(text, rightOffset, onClick)
            local b = Instance.new("TextButton")
            b.Size = UDim2.fromOffset(24, 24)
            b.Position = UDim2.new(1, rightOffset, 0.5, -12)
            b.BackgroundTransparency = 1
            b.BackgroundColor3 = T.colors.surface_hi
            b.BorderSizePixel = 0
            b.AutoButtonColor = false
            b.Font = T.fontMed
            b.TextSize = 14
            b.TextColor3 = T.colors.text_dim
            b.Text = text
            b.Parent = topStrip
            U.corner(b, UDim.new(0, 6))
            b.MouseEnter:Connect(function()
                U.tween(b, {
                    BackgroundTransparency = 0,
                    TextColor3 = T.colors.text,
                }, T.tween)
            end)
            b.MouseLeave:Connect(function()
                U.tween(b, {
                    BackgroundTransparency = 1,
                    TextColor3 = T.colors.text_dim,
                }, T.tween)
            end)
            b.MouseButton1Click:Connect(onClick)
            return b
        end

        local minimized = false
        ctrlBtn("×", -10, function() gui:Destroy() end)
        ctrlBtn("–", -40, function()
            minimized = not minimized
            frame.Size = minimized
                and UDim2.fromOffset(frame.Size.X.Offset, 48)
                or UDim2.fromOffset(frame.Size.X.Offset, h)
        end)

        -- optional search
        local searchOffset = 0
        if opts.Search then
            searchOffset = 44
            local sbox = Instance.new("Frame")
            sbox.Size = UDim2.new(1, -24, 0, 32)
            sbox.Position = UDim2.fromOffset(12, 52)
            sbox.BackgroundColor3 = T.colors.surface
            sbox.BorderSizePixel = 0
            sbox.Parent = sidebar
            U.corner(sbox, UDim.new(0, T.radius.control))
            U.stroke(sbox, T.colors.border, 1)

            local sin = Instance.new("TextBox")
            sin.Size = UDim2.new(1, -20, 1, 0)
            sin.Position = UDim2.fromOffset(12, 0)
            sin.BackgroundTransparency = 1
            sin.Font = T.font
            sin.TextSize = T.textSizeSm
            sin.TextColor3 = T.colors.text
            sin.TextXAlignment = Enum.TextXAlignment.Left
            sin.PlaceholderText = "Search..."
            sin.PlaceholderColor3 = T.colors.text_faint
            sin.Text = ""
            sin.Parent = sbox
        end

        -- nav scroll
        local navScroll = Instance.new("ScrollingFrame")
        navScroll.Size = UDim2.new(1, 0, 1, -(48 + searchOffset + 64))
        navScroll.Position = UDim2.fromOffset(0, 48 + searchOffset)
        navScroll.BackgroundTransparency = 1
        navScroll.BorderSizePixel = 0
        navScroll.ScrollBarThickness = 2
        navScroll.ScrollBarImageColor3 = T.colors.border_hi
        navScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        navScroll.ScrollingDirection = Enum.ScrollingDirection.Y
        navScroll.Parent = sidebar

        local navLayout = Instance.new("UIListLayout")
        navLayout.Padding = UDim.new(0, 2)
        navLayout.Parent = navScroll
        local np = Instance.new("UIPadding", navScroll)
        np.PaddingTop = UDim.new(0, 4)
        np.PaddingBottom = UDim.new(0, 8)
        np.PaddingLeft = UDim.new(0, 10)
        np.PaddingRight = UDim.new(0, 10)

        navLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            navScroll.CanvasSize = UDim2.new(0, 0, 0, navLayout.AbsoluteContentSize.Y + 16)
        end)

        -- user badge
        local userBadge = Instance.new("Frame")
        userBadge.Size = UDim2.new(1, -20, 0, 44)
        userBadge.Position = UDim2.new(0, 10, 1, -54)
        userBadge.BackgroundColor3 = T.colors.surface
        userBadge.BorderSizePixel = 0
        userBadge.Parent = sidebar
        U.corner(userBadge, UDim.new(0, T.radius.control))
        U.stroke(userBadge, T.colors.border, 1)

        local userAvatar = Instance.new("Frame")
        userAvatar.Size = UDim2.fromOffset(28, 28)
        userAvatar.Position = UDim2.fromOffset(8, 8)
        userAvatar.BackgroundColor3 = T.colors.accent_soft
        userAvatar.BorderSizePixel = 0
        userAvatar.Parent = userBadge
        U.corner(userAvatar, UDim.new(1, 0))

        local userInitial = Instance.new("TextLabel")
        userInitial.Size = UDim2.fromScale(1, 1)
        userInitial.BackgroundTransparency = 1
        userInitial.Font = T.fontBold
        userInitial.TextSize = 12
        userInitial.TextColor3 = T.colors.accent_hi
        userInitial.Text = string.upper((opts.User or "U"):sub(1, 1))
        userInitial.Parent = userAvatar

        local userName = Instance.new("TextLabel")
        userName.Size = UDim2.new(1, -48, 0, 16)
        userName.Position = UDim2.fromOffset(44, 5)
        userName.BackgroundTransparency = 1
        userName.Font = T.fontMed
        userName.TextSize = T.textSizeSm
        userName.TextColor3 = T.colors.text
        userName.TextXAlignment = Enum.TextXAlignment.Left
        userName.Text = opts.User or "User"
        userName.Parent = userBadge

        local userSub = Instance.new("TextLabel")
        userSub.Size = UDim2.new(1, -48, 0, 14)
        userSub.Position = UDim2.fromOffset(44, 22)
        userSub.BackgroundTransparency = 1
        userSub.Font = T.font
        userSub.TextSize = T.textSizeXs
        userSub.TextColor3 = T.colors.text_faint
        userSub.TextXAlignment = Enum.TextXAlignment.Left
        userSub.Text = opts.UserSubtitle or "executor"
        userSub.Parent = userBadge

        -- content pane
        local content = Instance.new("Frame")
        content.Size = UDim2.new(1, -T.sidebarW, 1, 0)
        content.Position = UDim2.fromOffset(T.sidebarW, 0)
        content.BackgroundTransparency = 1
        content.Parent = frame

        local header = Instance.new("Frame")
        header.Size = UDim2.new(1, 0, 0, T.headerH)
        header.BackgroundTransparency = 1
        header.Parent = content

        local headerTitle = Instance.new("TextLabel")
        headerTitle.Size = UDim2.new(1, -2 * T.contentPad, 0, 24)
        headerTitle.Position = UDim2.fromOffset(T.contentPad, 16)
        headerTitle.BackgroundTransparency = 1
        headerTitle.Font = T.fontBold
        headerTitle.TextSize = T.textSizeXl
        headerTitle.TextColor3 = T.colors.text
        headerTitle.TextXAlignment = Enum.TextXAlignment.Left
        headerTitle.Text = "Home"
        headerTitle.Parent = header

        local headerSub = Instance.new("TextLabel")
        headerSub.Size = UDim2.new(1, -2 * T.contentPad, 0, 16)
        headerSub.Position = UDim2.fromOffset(T.contentPad, 42)
        headerSub.BackgroundTransparency = 1
        headerSub.Font = T.font
        headerSub.TextSize = T.textSizeSm
        headerSub.TextColor3 = T.colors.text_dim
        headerSub.TextXAlignment = Enum.TextXAlignment.Left
        headerSub.Text = "QuantumHub · Home"
        headerSub.Parent = header

        local pageHolder = Instance.new("Frame")
        pageHolder.Size = UDim2.new(1, 0, 1, -T.headerH)
        pageHolder.Position = UDim2.fromOffset(0, T.headerH)
        pageHolder.BackgroundTransparency = 1
        pageHolder.Parent = content

        -- resize handle
        local resizeHandle = Instance.new("TextButton")
        resizeHandle.Size = UDim2.fromOffset(18, 18)
        resizeHandle.Position = UDim2.new(1, -18, 1, -18)
        resizeHandle.BackgroundTransparency = 1
        resizeHandle.Text = ""
        resizeHandle.AutoButtonColor = false
        resizeHandle.Parent = frame

        for i = 1, 2 do
            local g = Instance.new("Frame")
            g.Size = UDim2.fromOffset(3, 3)
            g.Position = UDim2.new(1, -4 - (i - 1) * 5, 1, -4 - (2 - i) * 5)
            g.BackgroundColor3 = T.colors.text_faint
            g.BorderSizePixel = 0
            g.Parent = resizeHandle
            U.corner(g, UDim.new(1, 0))
        end

        local win = setmetatable({
            _gui          = gui,
            _frame        = frame,
            _sidebar      = sidebar,
            _topStrip     = topStrip,
            _navScroll    = navScroll,
            _content      = content,
            _headerTitle  = headerTitle,
            _headerSub    = headerSub,
            _pageHolder   = pageHolder,
            _userName     = userName,
            _userSub      = userSub,
            _userInitial  = userInitial,
            _resizeHandle = resizeHandle,
            _origHeight   = h,
            _origWidth    = w,
            tabs          = {},
            _tabOrder     = {},
            _activeTab    = nil,
        }, Window)

        -- drag window
        local UIS = game:GetService("UserInputService")
        local dragging, dragStart, winStart = false, nil, nil
        dragHandle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                winStart = frame.Position
            end
        end)

        -- resize window
        local resizing, resizeStart, sizeStart = false, nil, nil
        resizeHandle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                resizing = true
                resizeStart = input.Position
                sizeStart = frame.Size
            end
        end)

        UIS.InputChanged:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseMovement
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            if dragging then
                local d = input.Position - dragStart
                frame.Position = UDim2.new(
                    winStart.X.Scale, winStart.X.Offset + d.X,
                    winStart.Y.Scale, winStart.Y.Offset + d.Y
                )
            elseif resizing then
                local d = input.Position - resizeStart
                local nw = math.max(T.minWidth,  sizeStart.X.Offset + d.X)
                local nh = math.max(T.minHeight, sizeStart.Y.Offset + d.Y)
                frame.Size = UDim2.fromOffset(nw, nh)
            end
        end)

        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
                resizing = false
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
