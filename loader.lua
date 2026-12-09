--[[
    RENZHUB LOADER (V4.1 - ULTIMATE + SMART PARRY)
    Owner: senjresz-ops
    Target: Violence District
]]

local RENZHUB = { Name = "RENZHUB", Version = "4.1.0", Enabled = true }
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    Farm = false, AutoCash = false, ESP = false, Fly = false, Noclip = false,
    AutoParry = false, GodMode = false, AimLock = false,
    Speed = 16, Jump = 50, ESPColor = Color3.fromRGB(255, 0, 0), FarmRadius = 50, ParryRadius = 15
}

local function log(...) print("[RENZHUB]", ...) end
local function dist(a, b) return (a - b).Magnitude end
local function getHRP(plr)
    if plr and plr.Character then return plr.Character:FindFirstChild("HumanoidRootPart") end
    return nil
end

local Connections, Drawings = {}, {}
local function track(conn) table.insert(Connections, conn) return conn end
local function trackDraw(d) table.insert(Drawings, d) return d end

-- ==========================================
-- 1. UI SYSTEM
-- ==========================================
local function createUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "RENZHUB_UI"
    gui.ResetOnSpawn = false
    local success = pcall(function() gui.Parent = CoreGui end)
    if not success then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local main = Instance.new("Frame", gui)
    main.Size = UDim2.new(0, 220, 0, 450)
    main.Position = UDim2.new(0, 20, 0, 50)
    main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    main.BorderSizePixel = 0
    main.Active = true
    main.Draggable = true

    local title = Instance.new("TextLabel", main)
    title.Size = UDim2.new(1, 0, 0, 35)
    title.BackgroundColor3 = Color3.fromRGB(160, 0, 200)
    title.Text = "RENZHUB v" .. RENZHUB.Version
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.BorderSizePixel = 0

    local scroll = Instance.new("ScrollingFrame", main)
    scroll.Size = UDim2.new(1, 0, 1, -35)
    scroll.Position = UDim2.new(0, 0, 0, 35)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 2
    scroll.CanvasSize = UDim2.new(0, 0, 0, 650)

    local y = 10
    local function makeButton(text, callback)
        local btn = Instance.new("TextButton", scroll)
        btn.Size = UDim2.new(0.9, 0, 0, 35)
        btn.Position = UDim2.new(0.05, 0, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        btn.Text = text .. " [OFF]"
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.BorderSizePixel = 0
        
        local isToggled = false
        btn.MouseButton1Click:Connect(function()
            isToggled = not isToggled
            btn.Text = text .. (isToggled and " [ON]" or " [OFF]")
            btn.BackgroundColor3 = isToggled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(35, 35, 35)
            callback(isToggled)
        end)
        y = y + 40
        return btn
    end

    -- FITUR TOGGLE
    makeButton("Auto Farm", function(s) CONFIG.Farm = s end)
    makeButton("Auto Cash", function(s) CONFIG.AutoCash = s end)
    makeButton("ESP Player", function(s) 
        CONFIG.ESP = s 
        if not s and RENZHUB.ESP then
            for _, e in pairs(RENZHUB.ESP) do e.box.Visible = false; e.name.Visible = false end
        end
    end)
    makeButton("Fly (WASD)", function(s) CONFIG.Fly = s end)
    makeButton("Noclip", function(s) CONFIG.Noclip = s end)
    
    -- FITUR BARU V4.1
    makeButton("Smart Auto Parry", function(s) CONFIG.AutoParry = s end)
    makeButton("God Mode", function(s) CONFIG.GodMode = s end)
    makeButton("Aim Lock (Hold E)", function(s) CONFIG.AimLock = s end)

    local function makeInput(text, default, callback)
        local box = Instance.new("TextBox", scroll)
        box.Size = UDim2.new(0.9, 0, 0, 30)
        box.Position = UDim2.new(0.05, 0, 0, y)
        box.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
        box.Text = tostring(default)
        box.PlaceholderText = text
        box.TextColor3 = Color3.new(1,1,1)
        box.Font = Enum.Font.Gotham
        box.TextSize = 12
        box.FocusLost:Connect(function() callback(tonumber(box.Text) or default) end)
        y = y + 35
    end
    makeInput("Speed (Default 16)", 16, function(v) CONFIG.Speed = v end)
    makeInput("Jump (Default 50)", 50, function(v) CONFIG.Jump = v end)
end

-- ==========================================
-- 2. LOGIC CORE
-- ==========================================
local function buildESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local box = trackDraw(Drawing.new("Square"))
        box.Visible, box.Color, box.Thickness, box.Filled = false, CONFIG.ESPColor, 1, false
        local name = trackDraw(Drawing.new("Text"))
        name.Visible, name.Color, name.Size, name.Center, name.Outline = false, Color3.new(1,1,1), 14, true, true
        RENZHUB.ESP = RENZHUB.ESP or {}
        RENZHUB.ESP[plr] = { plr = plr, box = box, name = name }
    end
end

local function updateESP()
    if not CONFIG.ESP or not RENZHUB.ESP then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    for plr, entry in pairs(RENZHUB.ESP) do
        local hrp = getHRP(plr)
        if not hrp or plr == LocalPlayer then
            entry.box.Visible, entry.name.Visible = false, false
            continue
        end
        local pos, onScreen = cam:WorldToViewportPoint(hrp.Position)
        if not onScreen then
            entry.box.Visible, entry.name.Visible = false, false
            continue
        end
        local head = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0,2,0))
        local feet = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
        local height = math.abs(head.Y - feet.Y)
        local width = height / 2
        entry.box.Size = Vector2.new(width, height)
        entry.box.Position = Vector2.new(pos.X - width/2, pos.Y - height/2)
        entry.box.Visible = true
        entry.name.Position = Vector2.new(pos.X, pos.Y - height/2 - 10)
        local myHRP = getHRP(LocalPlayer)
        entry.name.Text = string.format("%s [%d]", plr.Name, myHRP and math.floor(dist(myHRP.Position, hrp.Position)) or 0)
        entry.name.Visible = true
    end
end

local function getNearestTarget()
    local myHRP = getHRP(LocalPlayer)
    if not myHRP then return nil end
    local best, bestDist = nil, CONFIG.FarmRadius
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local hrp = getHRP(plr)
            if hrp and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
                local d = dist(myHRP.Position, hrp.Position)
                if d < bestDist then best, bestDist = plr, d end
            end
        end
    end
    return best
end

local function autoFarmStep()
    if not CONFIG.Farm then return end
    local target = getNearestTarget()
    if not target then return end
    local myHRP, targetHRP = getHRP(LocalPlayer), getHRP(target)
    if not myHRP or not targetHRP then return end
    pcall(function() myHRP.CFrame = CFrame.new(targetHRP.Position + Vector3.new(0,3,0)) end)
    pcall(function()
        local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end)
    pcall(function()
        if firetouchinterest then firetouchinterest(myHRP, targetHRP, 0) task.wait() firetouchinterest(myHRP, targetHRP, 1) end
    end)
end

local function autoCashStep()
    if not CONFIG.AutoCash then return end
    local myHRP = getHRP(LocalPlayer)
    if not myHRP then return end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name:lower():find("cash") or obj.Name:lower():find("money")) then
            pcall(function() myHRP.CFrame = CFrame.new(obj.Position + Vector3.new(0,3,0)) end)
            task.wait(0.05)
            pcall(function()
                if firetouchinterest then firetouchinterest(myHRP, obj, 0) task.wait() firetouchinterest(myHRP, obj, 1) end
            end)
            return
        end
    end
end

-- ==========================================
-- 3. SMART PARRY, GOD MODE, AIM LOCK
-- ==========================================
local function updateAutoParry()
    if not CONFIG.AutoParry then return end
    local myHRP = getHRP(LocalPlayer)
    if not myHRP then return end
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local hrp = getHRP(plr)
            if hrp and dist(myHRP.Position, hrp.Position) <= CONFIG.ParryRadius then
                local isKiller = false
                if plr.Character:FindFirstChild("KillerTag") or (plr.Team and plr.Team.Name == "Killers") then
                    isKiller = true
                end
                local tool = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
                if tool and (tool.Name:lower():find("knife") or tool.Name:lower():find("weapon")) then
                    isKiller = true
                end

                if isKiller then
                    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local playingAnim = hum:GetPlayingAnimationTracks()
                        local isAttacking = false
                        for _, anim in ipairs(playingAnim) do
                            if anim.Name:lower():find("slash") or anim.Name:lower():find("swing") or anim.Name:lower():find("attack") then
                                isAttacking = true
                                break
                            end
                        end
                        
                        if isAttacking then
                            pcall(function()
                                local myTool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                                if myTool then myTool:Activate() end
                            end)
                            break
                        end
                    end
                end
            end
        end
    end
end

local function updateGodMode()
    if not CONFIG.GodMode then return end
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health < hum.MaxHealth then
            hum.Health = hum.MaxHealth 
        end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end

local function updateAimLock()
    if not CONFIG.AimLock then return end
    if not UserInputService:IsKeyDown(Enum.KeyCode.E) then return end 
    
    local target = getNearestTarget()
    if not target then return end
    local targetHRP = getHRP(target)
    local cam = Workspace.CurrentCamera
    if targetHRP and cam then
        cam.CFrame = CFrame.new(cam.CFrame.Position, targetHRP.Position) 
    end
end

-- ==========================================
-- 4. LOOP UTAMA
-- ==========================================
local flyBodyVel, flyBodyGyro
local function updateFly()
    local char = LocalPlayer.Character
    local hrp = getHRP(LocalPlayer)
    if not char or not hrp then return end
    
    if CONFIG.Fly then
        if not flyBodyVel then
            flyBodyVel = Instance.new("BodyVelocity", hrp)
            flyBodyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            flyBodyVel.Velocity = Vector3.zero
            flyBodyGyro = Instance.new("BodyGyro", hrp)
            flyBodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            flyBodyGyro.P = 1000
            flyBodyGyro.CFrame = hrp.CFrame
        end
        local cam = Workspace.CurrentCamera
        local dir = Vector3.zero
        local keys = {W = Enum.KeyCode.W, A = Enum.KeyCode.A, S = Enum.KeyCode.S, D = Enum.KeyCode.D, Space = Enum.KeyCode.Space}
        
        if UserInputService:IsKeyDown(keys.W) then dir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(keys.S) then dir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(keys.A) then dir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(keys.D) then dir += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(keys.Space) then dir += Vector3.new(0,1,0) end
        
        flyBodyVel.Velocity = dir * 50
        flyBodyGyro.CFrame = cam.CFrame
    else
        if flyBodyVel then flyBodyVel:Destroy(); flyBodyVel = nil end
        if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
    end
end

local function updateStats()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = CONFIG.Speed
            hum.JumpPower = CONFIG.Jump
        end
    end
end

LocalPlayer.Idled:Connect(function()
    pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end)
end)

createUI() 
buildESP()
track(RunService.RenderStepped:Connect(function() 
    if RENZHUB.Enabled then 
        pcall(updateESP) 
        pcall(updateFly)
        pcall(updateStats)
        pcall(updateAutoParry)
        pcall(updateGodMode)
        pcall(updateAimLock)
        if CONFIG.Noclip then
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end
    end 
end))
track(task.spawn(function() while RENZHUB.Enabled do pcall(autoFarmStep) task.wait(0.1) end end))
track(task.spawn(function() while RENZHUB.Enabled do pcall(autoCashStep) task.wait(0.1) end end))
Players.PlayerAdded:Connect(function() task.wait(1) buildESP() end)

log("RENZHUB V4.1 Loaded! Full Features + Smart Parry.")
return RENZHUB
