--[[
    MOBILE PART DELETER (DELTA EXECUTOR OPTIMIZED)
    ✅ يعمل باللمس (Touch Support)
    ✅ حذف تلقائي أو يدوي
    ✅ حماية للأرضية والشخصية
]]--

local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local autoDeleteActive = false
local selectionModeActive = false
local selectedPart = nil

-- إنشاء صندوق التحديد المرئي (ليظهر لك ماذا اخترت)
local selectionBox = Instance.new("SelectionBox")
selectionBox.Color3 = Color3.fromRGB(255, 0, 0)
selectionBox.LineThickness = 0.1
selectionBox.Parent = game.Workspace

-- ==================== بناء الواجهة (GUI) ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MobilePartDeleter"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 160, 0, 220)
mainFrame.Position = UDim2.new(0.05, 0, 0.3, 0) -- مكان مناسب على يسار الشاشة
mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Text = "حاذف الجدران"
title.Size = UDim2.new(1, 0, 0, 35)
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

-- زر الحذف التلقائي
local autoBtn = Instance.new("TextButton")
autoBtn.Text = "تلقائي: OFF"
autoBtn.Size = UDim2.new(0.9, 0, 0, 40)
autoBtn.Position = UDim2.new(0.05, 0, 0.2, 0)
autoBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
autoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
autoBtn.Font = Enum.Font.GothamBold
autoBtn.Parent = mainFrame

-- زر تفعيل وضع التحديد
local selectModeBtn = Instance.new("TextButton")
selectModeBtn.Text = "وضع التحديد: OFF"
selectModeBtn.Size = UDim2.new(0.9, 0, 0, 40)
selectModeBtn.Position = UDim2.new(0.05, 0, 0.42, 0)
selectModeBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
selectModeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
selectModeBtn.Font = Enum.Font.GothamBold
selectModeBtn.Parent = mainFrame

-- زر الحذف (للتأكيد في وضع التحديد)
local deleteBtn = Instance.new("TextButton")
deleteBtn.Text = "🔥 حذف الآن"
deleteBtn.Size = UDim2.new(0.9, 0, 0, 45)
deleteBtn.Position = UDim2.new(0.05, 0, 0.65, 0)
deleteBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
deleteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
deleteBtn.Font = Enum.Font.GothamBold
deleteBtn.Visible = false
deleteBtn.Parent = mainFrame

-- ==================== البرمجة (Logic) ====================

-- دالة لمعرفة ماذا لمس المستخدم في العالم الافتراضي
local function getTouchTarget(input)
    local unitRay = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {player.Character}
    
    local raycastResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, raycastParams)
    
    if raycastResult then
        return raycastResult.Instance
    end
    return nil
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

-- التحكم بالأزرار
autoBtn.MouseButton1Click:Connect(function()
    autoDeleteActive = not autoDeleteActive
    selectionModeActive = false
    autoBtn.Text = autoDeleteActive and "تلقائي: ON" or "تلقائي: OFF"
    autoBtn.BackgroundColor3 = autoDeleteActive and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
    selectModeBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    deleteBtn.Visible = false
    selectionBox.Adornee = nil
end)

selectModeBtn.MouseButton1Click:Connect(function()
    selectionModeActive = not selectionModeActive
    autoDeleteActive = false
    selectModeBtn.Text = selectionModeActive and "وضع التحديد: ON" or "وضع التحديد: OFF"
    selectModeBtn.BackgroundColor3 = selectionModeActive and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(70, 70, 70)
    autoBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    autoBtn.Text = "تلقائي: OFF"
    deleteBtn.Visible = false
    selectionBox.Adornee = nil
end)

-- الاستجابة للمس الشاشة
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end -- إذا ضغط على زر في اللعبة لا يحذف شيئاً
    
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

-- تنفيذ الحذف اليدوي
deleteBtn.MouseButton1Click:Connect(function()
    if selectedPart then
        deletePart(selectedPart)
    end
end)

print("✅ Mobile Part Deleter Ready!")
