--[[
    MOBILE PART DELETER - V2 (SMOOTH DRAG)
    ✅ دعم كامل للمس وتحريك الواجهة بالإصبع
    ✅ أزرار كبيرة ومناسبة للهاتف
    ✅ نظام حذف متطور
]]--

local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local autoDeleteActive = false
local selectionModeActive = false
local selectedPart = nil

-- صندوق التحديد
local selectionBox = Instance.new("SelectionBox")
selectionBox.Color3 = Color3.fromRGB(255, 0, 0)
selectionBox.LineThickness = 0.1
selectionBox.Parent = game.Workspace

-- ==================== بناء الواجهة ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MobilePartDeleterV2"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 190, 0, 260) -- حجم أكبر قليلاً ليناسب اللمس
mainFrame.Position = UDim2.new(0.1, 0, 0.3, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 15)
corner.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Text = "🧱 ماسح الجدران"
title.Size = UDim2.new(1, 0, 0, 40)
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = mainFrame

-- ==================== نظام تحريك الواجهة بالإصبع ====================
local dragging, dragInput, dragStart, startPos

local function update(input)
    local delta = input.Position - dragStart
    mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

mainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- ==================== الأزرار ====================

-- زر الحذف التلقائي
local autoBtn = Instance.new("TextButton")
autoBtn.Text = "تلقائي: OFF"
autoBtn.Size = UDim2.new(0.9, 0, 0, 45)
autoBtn.Position = UDim2.new(0.05, 0, 0.2, 0)
autoBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
autoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
autoBtn.Font = Enum.Font.GothamBold
autoBtn.TextSize = 14
autoBtn.Parent = mainFrame
Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 8)

-- زر وضع التحديد
local selectModeBtn = Instance.new("TextButton")
selectModeBtn.Text = "وضع التحديد: OFF"
selectModeBtn.Size = UDim2.new(0.9, 0, 0, 45)
selectModeBtn.Position = UDim2.new(0.05, 0, 0.42, 0)
selectModeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
selectModeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
selectModeBtn.Font = Enum.Font.GothamBold
selectModeBtn.TextSize = 14
selectModeBtn.Parent = mainFrame
Instance.new("UICorner", selectModeBtn).CornerRadius = UDim.new(0, 8)

-- زر الحذف النهائي
local deleteBtn = Instance.new("TextButton")
deleteBtn.Text = "🔥 حذف الجدار المختار"
deleteBtn.Size = UDim2.new(0.9, 0, 0, 50)
deleteBtn.Position = UDim2.new(0.05, 0, 0.65, 0)
deleteBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
deleteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
deleteBtn.Font = Enum.Font.GothamBold
deleteBtn.Visible = false
deleteBtn.Parent = mainFrame
Instance.new("UICorner", deleteBtn).CornerRadius = UDim.new(0, 8)

-- ==================== المنطق البرمجي ====================

local function getTouchTarget(input)
    local unitRay = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {player.Character}
    
    local raycastResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, raycastParams)
    return raycastResult and raycastResult.Instance
end

local function deletePart(part)
    if part and part:IsA("BasePart") then
        if part.Name == "Baseplate" or part.Name == "Terrain" then return end
        part:Destroy()
        selectionBox.Adornee = nil
        selectedPart = nil
        deleteBtn.Visible = false
    end
end

autoBtn.MouseButton1Click:Connect(function()
    autoDeleteActive = not autoDeleteActive
    selectionModeActive = false
    autoBtn.Text = autoDeleteActive and "تلقائي: ON" or "تلقائي: OFF"
    autoBtn.BackgroundColor3 = autoDeleteActive and Color3.fromRGB(40, 180, 40) or Color3.fromRGB(180, 40, 40)
    selectModeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    deleteBtn.Visible = false
    selectionBox.Adornee = nil
end)

selectModeBtn.MouseButton1Click:Connect(function()
    selectionModeActive = not selectionModeActive
    autoDeleteActive = false
    selectModeBtn.Text = selectionModeActive and "وضع التحديد: ON" or "وضع التحديد: OFF"
    selectModeBtn.BackgroundColor3 = selectionModeActive and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(60, 60, 60)
    autoBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    autoBtn.Text = "تلقائي: OFF"
    deleteBtn.Visible = false
    selectionBox.Adornee = nil
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        local target = getTouchTarget(input)
        if target then
            if autoDeleteActive then
                deletePart(target)
            elseif selectionModeActive then
                if target.Name ~= "Baseplate" then
                    selectedPart = target
                    selectionBox.Adornee = target
                    deleteBtn.Visible = true
                end
            end
        end
    end
end)

deleteBtn.MouseButton1Click:Connect(function()
    if selectedPart then deletePart(selectedPart) end
end)

print("✅ Mobile Part Deleter V2 Loaded!")
