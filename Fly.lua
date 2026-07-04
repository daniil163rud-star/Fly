-- Ryzen Stealth Fly + Noclip (Mobile/PC) – рабочая версия
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local runService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")

local flying = false
local noclipEnabled = false
local flySpeed = 25
local acceleration = 0.3
local friction = 0.85
local velocity = Vector3.new()
local targetVelocity = Vector3.new()
local isMoving = false

-- Глобальные переменные для управления с кнопок
local moveDir = {forward=false, back=false, left=false, right=false, up=false, down=false}

-- Создание GUI (адаптировано под мобильные экраны)
local function createGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "StealthMenu"
    screenGui.Parent = player.PlayerGui

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 320, 0, 420) -- чуть больше для кнопок
    mainFrame.Position = UDim2.new(0.5, -160, 0.5, -210)
    mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    mainFrame.BackgroundTransparency = 0.2
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui

    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 35)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Stealth Menu"
    title.TextColor3 = Color3.fromRGB(255,255,255)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame

    -- Кнопка Fly
    local flyBtn = Instance.new("TextButton")
    flyBtn.Size = UDim2.new(0, 120, 0, 40)
    flyBtn.Position = UDim2.new(0.05, 0, 0.12, 0)
    flyBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
    flyBtn.Text = "Fly"
    flyBtn.TextColor3 = Color3.fromRGB(255,255,255)
    flyBtn.TextScaled = true
    flyBtn.Font = Enum.Font.GothamBold
    flyBtn.Parent = mainFrame

    -- Кнопка Noclip
    local noclipBtn = Instance.new("TextButton")
    noclipBtn.Size = UDim2.new(0, 120, 0, 40)
    noclipBtn.Position = UDim2.new(0.55, 0, 0.12, 0)
    noclipBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
    noclipBtn.Text = "Noclip"
    noclipBtn.TextColor3 = Color3.fromRGB(255,255,255)
    noclipBtn.TextScaled = true
    noclipBtn.Font = Enum.Font.GothamBold
    noclipBtn.Parent = mainFrame

    -- Панель управления (сенсорные кнопки)
    local ctrlFrame = Instance.new("Frame")
    ctrlFrame.Size = UDim2.new(1, -20, 0, 180)
    ctrlFrame.Position = UDim2.new(0, 10, 0.3, 0)
    ctrlFrame.BackgroundTransparency = 1
    ctrlFrame.Parent = mainFrame

    local function makeBtn(text, posX, posY, w, h)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, w or 70, 0, h or 50)
        btn.Position = UDim2.new(posX, 0, posY, 0)
        btn.BackgroundColor3 = Color3.fromRGB(70,70,70)
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(255,255,255)
        btn.TextScaled = true
        btn.Font = Enum.Font.GothamBold
        btn.Parent = ctrlFrame
        return btn
    end

    local fwdBtn = makeBtn("▲", 0.35, 0, 70, 50)
    local backBtn = makeBtn("▼", 0.35, 0.45, 70, 50)
    local leftBtn = makeBtn("◄", 0.1, 0.45, 70, 50)
    local rightBtn = makeBtn("►", 0.6, 0.45, 70, 50)
    local upBtn = makeBtn("▲▲", 0.35, 0.75, 70, 50)
    local downBtn = makeBtn("▼▼", 0.6, 0.75, 70, 50)

    -- Закрыть
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200,50,50)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
    closeBtn.TextScaled = true
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = mainFrame
    closeBtn.MouseButton1Click:Connect(function() screenGui:Destroy() end)

    -- Связывание кнопок с moveDir
    local function bind(btn, dirKey)
        local function press() moveDir[dirKey] = true end
        local function release() moveDir[dirKey] = false end
        btn.MouseButton1Down:Connect(press)
        btn.MouseButton1Up:Connect(release)
        btn.TouchBegan:Connect(press)
        btn.TouchEnded:Connect(release)
    end
    bind(fwdBtn, "forward")
    bind(backBtn, "back")
    bind(leftBtn, "left")
    bind(rightBtn, "right")
    bind(upBtn, "up")
    bind(downBtn, "down")

    return {flyBtn=flyBtn, noclipBtn=noclipBtn}
end

local btns = createGUI()

-- Функция полёта
local function toggleFly()
    flying = not flying
    btns.flyBtn.BackgroundColor3 = flying and Color3.fromRGB(0,200,0) or Color3.fromRGB(60,60,60)
    btns.flyBtn.Text = flying and "Fly ON" or "Fly"
    if not flying then
        velocity = Vector3.new()
        targetVelocity = Vector3.new()
    end
end
btns.flyBtn.MouseButton1Click:Connect(toggleFly)

-- Функция Noclip
local function toggleNoclip()
    noclipEnabled = not noclipEnabled
    btns.noclipBtn.BackgroundColor3 = noclipEnabled and Color3.fromRGB(0,200,0) or Color3.fromRGB(60,60,60)
    btns.noclipBtn.Text = noclipEnabled and "Noclip ON" or "Noclip"
    if noclipEnabled then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    else
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end
btns.noclipBtn.MouseButton1Click:Connect(toggleNoclip)

-- Основной цикл движения (RenderStepped)
runService.RenderStepped:Connect(function()
    if not flying then return end

    local cam = workspace.CurrentCamera
    local forward = (cam.CFrame.LookVector * Vector3.new(1,0,1)).Unit
    local right = (cam.CFrame.RightVector * Vector3.new(1,0,1)).Unit
    local up = Vector3.new(0,1,0)

    local moveVec = Vector3.new()
    if moveDir.forward then moveVec = moveVec + forward end
    if moveDir.back    then moveVec = moveVec - forward end
    if moveDir.left    then moveVec = moveVec - right end
    if moveDir.right   then moveVec = moveVec + right end
    if moveDir.up      then moveVec = moveVec + up end
    if moveDir.down    then moveVec = moveVec - up end

    if moveVec.Magnitude > 0 then
        moveVec = moveVec.Unit
        targetVelocity = moveVec * flySpeed
        isMoving = true
    else
        targetVelocity = Vector3.new()
        isMoving = false
    end

    velocity = velocity * friction + targetVelocity * acceleration
    if velocity.Magnitude < 0.1 and not isMoving then velocity = Vector3.new() end

    local noise = Vector3.new(
        math.random(-20,20) * 0.01,
        math.random(-20,20) * 0.01,
        math.random(-20,20) * 0.01
    )
    local newPos = rootPart.Position + velocity * 0.1 + noise

    local delta = (newPos - rootPart.Position).Magnitude
    if delta > 5 then
        newPos = rootPart.Position + (newPos - rootPart.Position).Unit * 5
    end

    rootPart.CFrame = CFrame.new(newPos) * rootPart.CFrame.Rotation
end)

-- Перерождение
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    rootPart = character:WaitForChild("HumanoidRootPart")
    humanoid = character:WaitForChild("Humanoid")
    if noclipEnabled then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

print("Stealth Menu загружен. Используйте кнопки на экране для управления.")
