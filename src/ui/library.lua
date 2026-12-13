--[[ QuantumHub :: library — window, tabs, drag (mouse + touch) ]]
local U = require(script.Parent.Parent.util)
local T = require(script.Parent.theme)

local Lib = {}
Lib.__index = Lib

local function corner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = r or T.corner
    c.Parent = inst
    return c
end

local function stroke(inst, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or T.colors.stroke
    s.Thickness = thickness or 1
    s.Parent = inst
    return s
end

-- Build the ScreenGui. CoreGui preferred (survives respawn), PlayerGui fallback.
local function hostGui()
    local gui = Instance.new("ScreenGui")
    gui.Name = "QuantumHub"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    local parented = pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not parented then
        gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    end
    return gui
end

function Lib.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Lib)
    self.tabs = {}
    self.tabOrder = {}

    local gui = hostGui()

    local win = Instance.new("Frame")
    win.Name = "Window"
    win.Size = UDim2.fromOffset(opts.width or 520, opts.height or 380)
    win.Position = UDim2.new(0.5, -(opts.width or 520) / 2, 0.5, -(opts.height or 380) / 2)
    win.BackgroundColor3 = T.colors.bg
    win.BorderSizePixel = 0
    win.ClipsDescendants = true
    win.Active = true
    win.Parent = gui
    corner(win, UDim.new(0, 10))
    stroke(win, T.colors.stroke, 1)

    self.gui = gui
    self.window = win

    -- Title bar
    local bar = Instance.new("Frame")
    bar.Name = "TitleBar"
    bar.Size = UDim2.new(1, 0, 0, 40)
    bar.BackgroundColor3 = T.colors.panel
    bar.BorderSizePixel = 0
    bar.Parent = win
    corner(bar, UDim.new(0, 10))

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -90, 1, 0)
    title.Position = UDim2.fromOffset(14, 0)
    title.BackgroundTransparency = 1
    title.Font = T.fontBold
    title.TextSize = 15
    title.TextColor3 = T.colors.text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = opts.title or "QuantumHub"
    title.Parent = bar

    -- Close button
    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(28, 28)
    close.Position = UDim2.new(1, -36, 0.5, -14)
    close.BackgroundColor3 = T.colors.panelAlt
    close.Text = "×"
    close.Font = T.fontBold
    close.TextSize = 18
    close.TextColor3 = T.colors.text
    close.AutoButtonColor = true
    close.Parent = bar
    corner(close, UDim.new(0, 6))
    close.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)

    -- Tab strip
    local strip = Instance.new("Frame")
    strip.Name = "TabStrip"
    strip.Size = UDim2.new(1, 0, 0, 36)
    strip.Position = UDim2.fromOffset(0, 40)
    strip.BackgroundColor3 = T.colors.panel
    strip.BorderSizePixel = 0
    strip.Parent = win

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

    -- Content container
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, 0, 1, -76)
    content.Position = UDim2.fromOffset(0, 76)
    content.BackgroundTransparency = 1
    content.Parent = win

    self.strip = stripScroll
    self.stripLayout = stripLayout
    self.content = content

    -- ---------- drag (mouse + touch) ----------
    local UIS = game:GetService("UserInputService")
    local dragging, dragStart, winStart = false, nil, nil

    local function beginDrag(input)
        dragging = true
        dragStart = input.Position
        winStart = win.Position
    end

    local function moveDrag(input)
        if not dragging then return end
        local delta = input.Position - dragStart
        win.Position = UDim2.new(
            winStart.X.Scale, winStart.X.Offset + delta.X,
            winStart.Y.Scale, winStart.Y.Offset + delta.Y
        )
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            beginDrag(input)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            moveDrag(input)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return self
end

-- Create a tab. Returns an object that components attach to (next round).
function Lib:Tab(name)
    local existing = self.tabs[name]
    if existing then return existing end

    local idx = #self.tabOrder + 1

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(90, 26)
    btn.BackgroundColor3 = T.colors.panelAlt
    btn.BorderSizePixel = 0
    btn.Font = T.font
    btn.TextSize = T.textSizeSm
    btn.TextColor3 = T.colors.textDim
    btn.Text = name
    btn.LayoutOrder = idx
    btn.Parent = self.strip
    corner(btn, UDim.new(0, 6))

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = self.content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    local p = Instance.new("UIPadding", page)
    p.PaddingTop = UDim.new(0, 10); p.PaddingBottom = UDim.new(0, 10)
    p.PaddingLeft = UDim.new(0, 12); p.PaddingRight = UDim.new(0, 12)

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
    end)

    local function activate()
        for _, other in pairs(self.tabs) do
            other.page.Visible = false
            other.btn.BackgroundColor3 = T.colors.panelAlt
            other.btn.TextColor3 = T.colors.textDim
        end
        page.Visible = true
        btn.BackgroundColor3 = T.colors.accentSoft
        btn.TextColor3 = T.colors.text
    end

    btn.MouseButton1Click:Connect(activate)

    -- resize strip canvas for horizontal scroll
    self.stripLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        self.strip.CanvasSize = UDim2.new(0, self.stripLayout.AbsoluteContentSize.X + 16, 0, 0)
    end)

    local tab = {
        name = name,
        page = page,
        btn = btn,
        layout = layout,
        _lib = self,
    }
    self.tabs[name] = tab
    table.insert(self.tabOrder, name)

    if #self.tabOrder == 1 then activate() end
    return tab
end

return Lib
