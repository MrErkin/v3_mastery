-- Brick Quest Farmer v3
-- Запуск: loadstring(game:HttpGet('https://raw.githubusercontent.com/MrErkin/v3_mastery/main/deepseek_lua_20260525_af0043.lua'))()

local plr = game.Players.LocalPlayer
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")

-- ===== GUI =====
local gui = Instance.new("ScreenGui", plr.PlayerGui)
local f = Instance.new("Frame", gui)
f.Size = UDim2.new(0, 220, 0, 150)
f.Position = UDim2.new(0.5, -110, 0, 50)
f.BackgroundColor3 = Color3.fromRGB(25,25,25)
f.Active = true
f.Draggable = true

local t1 = Instance.new("TextLabel", f)
t1.Size = UDim2.new(1,0,0,25)
t1.Text = "BRICK MASTERY FARMER"
t1.BackgroundColor3 = Color3.fromRGB(40,40,40)
t1.TextColor3 = Color3.fromRGB(255,255,255)
t1.Font = Enum.Font.SourceSansBold
t1.TextSize = 13

local t2 = Instance.new("TextLabel", f)
t2.Size = UDim2.new(1,0,0,18)
t2.Position = UDim2.new(0,0,0,28)
t2.Text = "Ник помогающего:"
t2.TextColor3 = Color3.fromRGB(200,200,200)
t2.BackgroundTransparency = 1
t2.TextSize = 11

local helperBox = Instance.new("TextBox", f)
helperBox.Size = UDim2.new(0.8,0,0,25)
helperBox.Position = UDim2.new(0.1,0,0,48)
helperBox.PlaceholderText = "Введи ник альта"
helperBox.Text = ""
helperBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
helperBox.TextColor3 = Color3.fromRGB(255,255,255)
helperBox.Font = Enum.Font.SourceSans
helperBox.TextSize = 12

local startBtn = Instance.new("TextButton", f)
startBtn.Size = UDim2.new(0.7,0,0,28)
startBtn.Position = UDim2.new(0.15,0,0,78)
startBtn.Text = "СТАРТ (основной)"
startBtn.BackgroundColor3 = Color3.fromRGB(0,150,50)
startBtn.TextColor3 = Color3.fromRGB(255,255,255)
startBtn.Font = Enum.Font.SourceSansBold
startBtn.TextSize = 12

local helpBtn = Instance.new("TextButton", f)
helpBtn.Size = UDim2.new(0.7,0,0,28)
helpBtn.Position = UDim2.new(0.15,0,0,110)
helpBtn.Text = "СТАРТ (помощник)"
helpBtn.BackgroundColor3 = Color3.fromRGB(0,100,200)
helpBtn.TextColor3 = Color3.fromRGB(255,255,255)
helpBtn.Font = Enum.Font.SourceSansBold
helpBtn.TextSize = 12

-- ===== ПЕРЕМЕННЫЕ =====
local helperName = ""
local running = false
local tripCount = 0
local farY = 800 -- Высота над картой

-- ===== ФУНКЦИИ =====
local function getChar()
    return plr.Character or plr.CharacterAdded:Wait()
end

local function freezeChar()
    local char = getChar()
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Anchored = true
            hrp.Velocity = Vector3.zero
            hrp.RotVelocity = Vector3.zero
        end
        -- Отключаем респавн
        local hum = char:FindFirstChild("Humanoid")
        if hum then
            hum.BreakJointsOnDeath = false
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            hum.AutoRotate = false
        end
    end
end

local function teleportToY(y)
    local char = getChar()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = CFrame.new(0, y, 0)
    end
end

local function equipBrick()
    -- Ищем Brick в инвентаре и экипируем
    for _, v in pairs(plr.Backpack:GetChildren()) do
        if v:IsA("Tool") and string.find(v.Name:lower(), "brick") then
            v.Parent = getChar()
            return v
        end
    end
    -- Проверяем, уже экипирован
    for _, v in pairs(getChar():GetChildren()) do
        if v:IsA("Tool") and string.find(v.Name:lower(), "brick") then
            return v
        end
    end
end

local function useBrickAbility()
    local tool = equipBrick()
    if tool then
        -- Активация способности (клик по экрану / нажатие E)
        tool:Activate()
        tripCount += 1
    end
end

local function getHelper()
    if helperName == "" then return nil end
    return game.Players:FindFirstChild(helperName)
end

local function getHelperChar()
    local h = getHelper()
    return h and h.Character
end

local function getHelperRoot()
    local c = getHelperChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- ===== ОСНОВНОЙ ЦИКЛ =====
local function mainLoop()
    running = true
    
    -- 1. Телепорт к порталу через CFrame
    local portalCF = CFrame.new(-1210.16, 329.9, 3.99)
    teleportToY(329) -- Сначала на уровень портала
    task.wait(0.3)
    getChar().HumanoidRootPart.CFrame = portalCF
    task.wait(0.5)
    
    -- 2. Телепорт на арену (имитация входа)
    getChar().HumanoidRootPart.CFrame = CFrame.new(-80, 15, 80)
    task.wait(0.5)
    
    -- 3. Взлетаем высоко
    teleportToY(farY)
    freezeChar()
    task.wait(0.3)
    
    -- 4. Цикл спама способностью
    while running do
        local helperRoot = getHelperRoot()
        if helperRoot then
            -- Телепортируем помощника под нас
            helperRoot.CFrame = CFrame.new(0, farY - 3, 5)
            if not helperRoot.Anchored then
                helperRoot.Anchored = true
                local hhum = getHelperChar():FindFirstChild("Humanoid")
                if hhum then
                    hhum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                    hhum.AutoRotate = false
                end
            end
        end
        
        useBrickAbility()
        task.wait(5)
        
        if tripCount >= 1000 then
            running = false
            break
        end
    end
end

local function helperLoop()
    running = true
    teleportToY(farY - 3)
    freezeChar()
    
    while running do
        -- Просто висим и ждём
        task.wait(1)
    end
end

-- ===== КНОПКИ =====
startBtn.MouseButton1Click:Connect(function()
    helperName = helperBox.Text
    if helperName == "" then
        warn("Введи ник помогающего!")
        return
    end
    startBtn.Visible = false
    helpBtn.Visible = false
    mainLoop()
end)

helpBtn.MouseButton1Click:Connect(function()
    helperLoop()
    startBtn.Visible = false
    helpBtn.Visible = false
end)
