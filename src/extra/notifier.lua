--[[ QuantumHub :: notifier — deps: util, theme ]]
return function(M)
    local U = M.util
    local T = M.theme

    local N = {}
    local gui          -- lazily created
    local stack        -- UIListLayout host
    local toasts = {}

    local function ensureGui()
        if gui and gui.Parent then return end
        gui = Instance.new("ScreenGui")
        gui.Name = "QuantumHub_Notify"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        local ok = pcall(function()
            gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
        end)
        if not ok then
            gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
        end

        local holder = Instance.new("Frame")
        holder.Size = UDim2.new(0, 280, 1, 0)
        holder.Position = UDim2.new(1, -300, 0, 20)
        holder.BackgroundTransparency = 1
        holder.Parent = gui

        stack = Instance.new("UIListLayout")
        stack.Padding = UDim.new(0, 8)
        stack.SortOrder = Enum.SortOrder.LayoutOrder
        stack.Parent = holder
    end

    local counter = 0
    function N.push(title, text, duration)
        ensureGui()
        counter = counter + 1

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 54)
        card.BackgroundColor3 = T.colors.panel
        card.BorderSizePixel = 0
        card.LayoutOrder = counter
        card.Parent = gui:FindFirstChildWhichIsA("Frame") and
                      gui:FindFirstChildWhichIsA("Frame").Parent and
                      stack.Parent
        U.corner(card, UDim.new(0, 8))
        U.stroke(card, T.colors.stroke, 1)

        local accent = Instance.new("Frame")
        accent.Size = UDim2.new(0, 3, 1, 0)
        accent.BackgroundColor3 = T.colors.accent
        accent.BorderSizePixel = 0
        accent.Parent = card

        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Size = UDim2.new(1, -20, 0, 20)
        t.Position = UDim2.fromOffset(14, 6)
        t.Font = T.fontBold
        t.TextSize = T.textSize
        t.TextColor3 = T.colors.text
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Text = tostring(title)
        t.Parent = card

        local b = Instance.new("TextLabel")
        b.BackgroundTransparency = 1
        b.Size = UDim2.new(1, -20, 0, 20)
        b.Position = UDim2.fromOffset(14, 26)
        b.Font = T.font
        b.TextSize = T.textSizeSm
        b.TextColor3 = T.colors.textDim
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Text = tostring(text)
        b.Parent = card

        task.delay(duration or 3, function()
            if not card or not card.Parent then return end
            U.tween(card, { BackgroundTransparency = 1 })
            task.delay(0.2, function() if card then card:Destroy() end end)
        end)
    end

    function N.setup(opts)
        if opts and opts.gui then gui = opts.gui end
    end

    return N
end
