if game:GetService("CoreGui"):FindFirstChild("TsumCleanGui") then
    game:GetService("CoreGui").TsumCleanGui:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "TsumCleanGui"
Gui.Parent = game:GetService("CoreGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 220, 0, 260)
Frame.Position = UDim2.new(0.1, 0, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true 
Frame.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Title.Text = "  TSUM - Absolute ESP"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

local Config = {
    Master = false,
    Rare = false,
    Epic = false,
    Legendary = false,
    Common = false
}

local ESP_Storage = {}

-- Точное определение редкости по названию самой модели/вещи
local function getRarityDetails(name)
    local lowerName = string.lower(name)
    if string.find(lowerName, "legend") or string.find(lowerName, "leg") or string.find(lowerName, "легенд") then
        return "Legendary", Color3.fromRGB(255, 215, 0), "[LEGENDARY]"
    elseif string.find(lowerName, "epic") or string.find(lowerName, "ep") or string.find(lowerName, "эпик") then
        return "Epic", Color3.fromRGB(160, 32, 240), "[EPIC]"
    elseif string.find(lowerName, "rare") or string.find(lowerName, "rar") or string.find(lowerName, "редк") then
        return "Rare", Color3.fromRGB(0, 191, 255), "[RARE]"
    elseif string.find(lowerName, "common") or string.find(lowerName, "com") or string.find(lowerName, "обыч") then
        return "Common", Color3.fromRGB(0, 255, 255), "[COMMON]"
    end
    return nil, nil, nil
end

local function updateVisibility()
    for _, data in pairs(ESP_Storage) do
        if data.Gui then
            local rarity = data.Rarity
            local shouldShow = Config.Master
            
            if rarity == "Legendary" and not Config.Legendary then shouldShow = false end
            if rarity == "Epic" and not Config.Epic then shouldShow = false end
            if rarity == "Rare" and not Config.Rare then shouldShow = false end
            if rarity == "Common" and not Config.Common then shouldShow = false end
            
            data.Gui.Enabled = shouldShow
        end
    end
end

-- Создание текста непосредственно НА физическом объекте одежды/стенда
local function createAbsoluteESP(targetPart, itemRealName, rarity, color, prefix)
    if ESP_Storage[targetPart] then return end

    local bGui = Instance.new("BillboardGui")
    bGui.Name = "TsumAbsoluteESP"
    bGui.Size = UDim2.new(0, 150, 0, 30)
    bGui.AlwaysOnTop = true -- Прожигает стены насквозь
    bGui.StudsOffset = Vector3.new(0, 3, 0) -- Строго над вещью
    bGui.Adornee = targetPart
    bGui.Enabled = false

    local label = Instance.new("TextLabel")
    label.Parent = bGui
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    -- Выводим Редкость + оригинальное Название предмета
    label.Text = prefix .. " " .. itemRealName
    label.TextSize = 13
    label.Font = Enum.Font.SourceSansBold
    label.TextColor3 = color
    label.TextStrokeTransparency = 0 
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.TextScaled = true

    bGui.Parent = targetPart
    
    ESP_Storage[targetPart] = {
        Gui = bGui,
        Rarity = rarity
    }
end

-- Сканируем напрямую структуру магазинов, игнорируя пустой воздух
local function scanMap()
    for _, obj in pairs(workspace:GetDescendants()) do
        if not obj:IsDescendantOf(game.Players) and not game.Players:GetPlayerFromCharacter(obj) then
            
            -- Проверяем ВСЕ физические модели вещей в ЦУМе (вешалки, стойки, манекены, коробки)
            if obj:IsA("Model") and obj.Name ~= "" then
                local rarity, color, prefix = getRarityDetails(obj.Name)
                
                -- Если имя модели содержит редкость, вяжем ESP к её физическому основанию
                if rarity then
                    local targetPart = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart") or obj:FindFirstChild("Handle")
                    if targetPart and targetPart.Transparency < 1 then
                        createAbsoluteESP(targetPart, obj.Name, rarity, color, prefix)
                    end
                end
            end
            
            -- Альтернативная проверка папок с товарами (если игра держит вещи внутри Folder)
            if obj:IsA("BasePart") and obj.Name ~= "" and obj.Transparency < 1 then
                local rarity, color, prefix = getRarityDetails(obj.Name)
                if rarity and obj.Size.X < 12 and obj.Size.Y < 12 then
                    createAbsoluteESP(obj, obj.Name, rarity, color, prefix)
                end
            end

        end
    end
    updateVisibility()
end

local ButtonContainer = Instance.new("Frame")
ButtonContainer.Size = UDim2.new(1, 0, 1, -35)
ButtonContainer.Position = UDim2.new(0, 0, 0, 35)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Parent = Frame

local buttonY = 10
local function createToggle(name, configKey)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 200, 0, 35)
    Btn.Position = UDim2.new(0, 10, 0, buttonY)
    Btn.BackgroundColor3 = Color3.fromRGB(170, 0, 0) 
    Btn.Text = name .. ": OFF"
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.SourceSansBold
    Btn.TextSize = 14
    Btn.Parent = ButtonContainer
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = Btn
    
    Btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        if Config[configKey] then
            Btn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
            Btn.Text = name .. ": ON"
        else
            Btn.BackgroundColor3 = Color3.fromRGB(170, 0, 0) 
            Btn.Text = name .. ": OFF"
        end
        updateVisibility()
    end)
    
    buttonY = buttonY + 40
end

createToggle("Master Switch", "Master")
createToggle("Rare (Blue)", "Rare")
createToggle("Epic (Purple)", "Epic")
createToggle("Legendary (Yellow)", "Legendary")
createToggle("Common Items", "Common")

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -35, 0, 2)
MinBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.SourceSansBold
MinBtn.TextSize = 18
MinBtn.Parent = Frame

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinBtn

local collapsed = false
MinBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    if collapsed then
        ButtonContainer.Visible = false 
        Frame:TweenSize(UDim2.new(0, 220, 0, 35), "Out", "Quad", 0.15, true)
        MinBtn.Text = "+"
    else
        Frame:TweenSize(UDim2.new(0, 220, 0, 260), "Out", "Quad", 0.15, true)
        task.wait(0.15)
        ButtonContainer.Visible = true 
        MinBtn.Text = "-"
    end
end)

task.spawn(function()
    while true do
        scanMap()
        task.wait(5.0) -- Полное отсутствие лагов на телефоне
    end
end)
