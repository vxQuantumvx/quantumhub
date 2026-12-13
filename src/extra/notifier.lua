--[[ QuantumHub :: notifier — obsidian glass cards ]]
return function(M)
    local U = M.util
    local T = M.theme

    local N = {}
    local gui, holder, stack, counter = nil, nil, nil, 0

    local function ensure()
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
        holder = Instance.new("Frame")
        holder.Name = "Holder"
        holder.Size = UDim2.new(0, 300, 1, 0)
        holder.Position = UDim2.new(1, -320, 0, 20)
        holder.BackgroundTransparency = 1
        holder.Parent = gui
        stack = Instance.new("UIListLayout")
        stack.Padding = UDim.new(0, 8)
        stack.SortOrder = Enum.SortOrder.LayoutOrder
        stack.Parent = holder
    end

    function N.push(title, text, duration)
        ensure()
        counter = counter + 1

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 56)
        card.BackgroundColor3 = T.colors.surface
        card.BorderSizePixel = 0
        card.LayoutOrder = counter
        card.Parent = holder
        U.corner(card, UDim.new(0, T.radius.card))
        U.stroke(card, T.colors.border, 1)

        local accent = Instance.new("Frame")
        accent.Size = UDim2.new(0, 2, 1, -16)
        accent.Position = UDim2.fromOffset(0, 8)
        accent.BackgroundColor3 = T.colors.accent
        accent.BorderSizePixel = 0
        accent.Parent = card
        U.corner(accent, UDim.new(1, 0))

        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Size = UDim2.new(1, -28, 0, 18)
        t.Position = UDim2.fromOffset(16, 10)
        t.Font = T.fontMed
        t.TextSize = T.textSize
        t.TextColor3 = T.colors.text
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Text = tostring(title)
        t.Parent = card

        local b = Instance.new("TextLabel")
        b.BackgroundTransparency = 1
        b.Size = UDim2.new(1, -28, 0, 16)
        b.Position = UDim2.fromOffset(16, 30)
        b.Font = T.font
        b.TextSize = T.textSizeSm
        b.TextColor3 = T.colors.text_dim
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Text = tostring(text)
        b.Parent = card

        task.delay(duration or 3, function()
            if not card or not card.Parent then return end
            U.tween(card, { BackgroundTransparency = 1 }, T.tweenSlow)
            task.delay(0.3, function()
                if card and card.Parent then card:Destroy() end
            end)
        end)
    end

    function N.setup() end
    return N
end
