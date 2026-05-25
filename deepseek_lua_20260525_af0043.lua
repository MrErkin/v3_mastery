-- Slap Battles Brick Quest Farmer v2
-- Один скрипт на оба аккаунта, GUI с переключателем ролей

local plr = game.Players.LocalPlayer
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local ts = game:GetService("TweenService")

-- ===== GUI =====
local gui = Instance.new("ScreenGui", plr.PlayerGui)
local f = Instance.new("Frame", gui)
f.Size = UDim2.new(0, 220, 0, 200)
f.Position = UDim2.new(0.5, -110, 0, 50)
f.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
f.Active = true
f.Draggable = true

local title = Instance.new("TextLabel", f)
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "BRICK QUEST FARMER"
title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 13

local roleLabel = Instance.new("TextLabel", f)
roleLabel.Size = UDim2.new(1, 0, 0, 20)
roleLabel.Position = UDim2.new(0, 0, 0, 35)
roleLabel.Text = "Выбери роль:"
roleLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
roleLabel.BackgroundTransparency = 1
roleLabel.Font = Enum.Font.SourceSans
roleLabel.TextSize = 12

local mainBtn = Instance.new("TextButton", f)
mainBtn.Size = UDim2.new(0.8, 0, 0, 30)
mainBtn.Position = UDim2.new(0.1, 0, 0, 55)
mainBtn.Text = "Я ВЫПОЛНЯЮ КВЕСТ"
mainBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 50)
mainBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
mainBtn.Font = Enum.Font.SourceSansBold
mainBtn.TextSize = 12

local helpBtn = Instance.new("TextButton", f)
helpBtn.Size = UDim2.new(0.8, 0, 0, 30)
helpBtn.Position = UDim2.new(0.1, 0, 0, 90)
helpBtn.Text = "Я ПОМОГАЮ (АЛЬТ)"
helpBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
helpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
helpBtn.Font = Enum.Font.SourceSansBold
helpBtn.TextSize = 12

local statusLabel = Instance.new("TextLabel", f)
statusLabel.Size = UDim2.new(1, 0, 0, 20)
statusLabel.Position = UDim2.new(0, 0, 0, 125)
statusLabel.Text = "Статус: ожидание..."
statusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.SourceSans
statusLabel.TextSize = 11

local countLabel = Instance.new("TextLabel", f)
countLabel.Size = UDim2.new(1, 0, 0, 15)
countLabel.Position = UDim2.new(0, 0, 0, 142)
countLabel.Text = "Прогресс: 0/1000"
countLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
countLabel.BackgroundTransparency = 1
countLabel.Font = Enum.Font.SourceSans
countLabel.TextSize = 10

local stopBtn = Instance.new("TextButton", f)
stopBtn.Size = UDim2.new(0.8, 0, 0, 25)
stopBtn.Position = UDim2.new(0.1, 0, 0, 162)
stopBtn.Text = "СТОП"
stopBtn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.Font = Enum.Font.SourceSansBold
stopBtn.TextSize = 12
stopBtn.Visible = false

-- ===== ПЕРЕМЕННЫЕ =====
local role = nil -- "main" или "help"
local running = false
local spamConnection = nil
local tripCount = 0

-- Координаты
local portalCFrame = CFrame.new(-1210.16235, 329.900879, 3.98652339)
local farPos = CFrame.new(0, 500, 0) -- Высоко над картой
local underMainPos = CFrame.new(0, 500, 5) -- Под мейном для альта

-- ===== ФУНКЦИИ =====
local function getChar()
    return plr.Character or plr.CharacterAdded:Wait()
end

local function getTool()
    local char = getChar()
    return char:FindFirstChildOfClass("Tool") or plr.Backpack:FindFirstChildOfClass("Tool")
end

local function equipBrick()
    for _, v in pairs(plr.Backpack:GetChildren()) do
        if v:IsA("Tool") and v.Name:lower():find("brick") then
            v.Parent = getChar()
            return v
        end
    end
    for _, v in pairs(getChar():GetChildren()) do
        if v:IsA("Tool") and v.Name:lower():find("brick") then
            return v
        end
    end
    return nil
end

local function teleportTo(cf)
    local char = getChar()
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = cf
    end
end

local function useAbility()
    local tool = getTool()
    if not tool then
        tool = equipBrick()
    end
    if tool and tool:FindFirstChildOfClass("LocalScript") then
        local ls = tool:FindFirstChildOfClass("LocalScript")
        local cl = ls:Clone()
        ls:Destroy()
        cl.Parent = tool
        tripCount = tripCount + 1
        countLabel.Text = "Прогресс: " .. tripCount .. "/1000"
    end
end

-- No cooldown спам каждые 5 секунд
local function spamAbility()
    while running and role == "main" do
        local char = getChar()
        if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
            useAbility()
            if tripCount >= 1000 then
                statusLabel.Text = "Статус: КВЕСТ ВЫПОЛНЕН!"
                running = false
                stopBtn.Visible = true
                mainBtn.Visible = false
                helpBtn.Visible = false
                break
            end
        end
        task.wait(5) -- Интервал 5 секунд
    end
end

-- Роль "выполняю квест"
local function startMain()
    role = "main"
    running = true
    tripCount = 0
    countLabel.Text = "Прогресс: 0/1000"
    statusLabel.Text = "Статус: экипирую Brick..."
    
    -- 1. Берём перчатку Brick
    equipBrick()
    
    -- 2. Телепортируемся к порталу
    task.wait(0.5)
    statusLabel.Text = "Статус: иду к порталу..."
    teleportTo(portalCFrame)
    task.wait(1)
    
    -- 3. Телепортируемся далеко от острова
    statusLabel.Text = "Статус: улетаю от острова..."
    teleportTo(farPos)
    task.wait(0.5)
    
    -- 4. Начинаем спамить способностью раз в 5 секунд
    statusLabel.Text = "Статус: спамлю кирпичами..."
    spamConnection = task.spawn(spamAbility)
end

-- Роль "помогаю"
local function startHelp()
    role = "help"
    running = true
    statusLabel.Text = "Статус: встаю под кирпичи..."
    
    task.wait(0.5)
    teleportTo(underMainPos)
    statusLabel.Text = "Статус: принимаю кирпичи..."
    
    -- Пассивно стоим
    while running and role == "help" do
        local char = getChar()
        if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health <= 0 then
            task.wait(3)
            teleportTo(underMainPos)
        end
        task.wait(1)
    end
end

local function stopAll()
    running = false
    role = nil
    if spamConnection then
        task.cancel(spamConnection)
        spamConnection = nil
    end
    statusLabel.Text = "Статус: остановлено"
    mainBtn.Visible = true
    helpBtn.Visible = true
    stopBtn.Visible = false
end

-- ===== КНОПКИ =====
mainBtn.MouseButton1Click:Connect(function()
    mainBtn.Visible = false
    helpBtn.Visible = false
    stopBtn.Visible = true
    startMain()
end)

helpBtn.MouseButton1Click:Connect(function()
    mainBtn.Visible = false
    helpBtn.Visible = false
    stopBtn.Visible = true
    startHelp()
end)

stopBtn.MouseButton1Click:Connect(stopAll)

-- Обработка смерти/возрождения
plr.CharacterAdded:Connect(function(char)
    if running then
        task.wait(1)
        if role == "main" then
            teleportTo(farPos)
            equipBrick()
            spamConnection = task.spawn(spamAbility)
        elseif role == "help" then
            teleportTo(underMainPos)
        end
    end
end)

statusLabel.Text = "Статус: готов. Выбери роль."