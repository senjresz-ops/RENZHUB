--[[
    RENZHUB LOADER (Standalone)
    Owner: senjresz-ops
    Target: Violence District
    Executor: Delta / Fluxus / Hydrogen
]]

local RENZHUB = { Name = "RENZHUB", Version = "1.0.0", Enabled = true }
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    Farm = true, 
    AutoCash = true, 
    ESP = true,
    ESPColor = Color3.fromRGB(255, 0, 0), 
    FarmRadius = 50, 
    LoopDelay = 0.1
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

-- ESP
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

-- AUTO FARM & CASH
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
        if firetouchinterest then
            firetouchinterest(myHRP, targetHRP, 0) task.wait() firetouchinterest(myHRP, targetHRP, 1)
        end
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

-- ANTI IDLE
LocalPlayer.Idled:Connect(function()
    pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end)
end)

-- START LOOPS
buildESP()
track(RunService.RenderStepped:Connect(function() if RENZHUB.Enabled then pcall(updateESP) end end))
track(task.spawn(function() while RENZHUB.Enabled do pcall(autoFarmStep) task.wait(CONFIG.LoopDelay) end end))
track(task.spawn(function() while RENZHUB.Enabled do pcall(autoCashStep) task.wait(CONFIG.LoopDelay) end end))
Players.PlayerAdded:Connect(function() task.wait(1) buildESP() end)

function RENZHUB:Stop()
    self.Enabled = false
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    for _, d in ipairs(Drawings) do pcall(function() d:Remove() end) end
    log("Stopped & Cleaned up.")
end

log("RENZHUB v" .. RENZHUB.Version .. " loaded! (Violence District)")
return RENZHUB
