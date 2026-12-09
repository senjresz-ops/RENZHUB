--[[
    RENZUHUB V5
    Owner: senjresz-ops
    Target: Violence District
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ===== Konfigurasi =====
local CONFIG = {
	Enabled = false,
	AggressiveMode = false,
	Range = 14,
	Cooldown = 0.5,
	ShowRadius = false,
	ESPSurvivor = false,
	ESPKiller = false,
	ESPName = false,
	ESPPallet = false,
	ESPWindow = false,
	ESPGenerator = false,
	Aimlock = false,
	AimFov = 90,
	AimSmooth = 0.3,
	WalkSpeed = 16,
	JumpPower = 50,
	GodMode = false
}

local FACE_MIN_DOT = 0.3
local env = (getgenv and getgenv()) or _G

local function make(class, props)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then o[k] = v end
	end
	if props and props.Parent then o.Parent = props.Parent end
	return o
end

local function getGuiParent()
	local candidates = {}
	pcall(function() if gethui then table.insert(candidates, gethui()) end end)
	pcall(function() table.insert(candidates, CoreGui) end)
	table.insert(candidates, playerGui)
	for _, c in ipairs(candidates) do
		local ok = pcall(function()
			local test = Instance.new("ScreenGui")
			test.Parent = c
			test:Destroy()
		end)
		if ok then return c end
	end
	return playerGui
end

local function isKillerPlayer(p)
	return p.Team ~= nil and p.Team.Name == "Killer"
end

-- ===== Engine Parry =====
local W_VALID_PARRY_IDS = {
	["127417297154354"]="Lungehold New",["83333467665074"]="Attack New",["135002183282873"]="Lungehold",
	["121216847022485"]="Attack",["105374834496520"]="Lungehold",["111920872708571"]="Attack",
	["129626174716003"]="Lunge",["113691709436161"]="Attack",["81963230963908"]="Attack",
	["84926129581106"]="Lungehold",["101636125032002"]="Attack",["125430111937587"]="Lunge",
	["100014992013740"]="Abyss S1",["88848807662765"]="Hidden S2",["123809268724645"]="Hidden S2",
	["74968262036854"]="Attack",["113255068724446"]="Lunge",["93902163029544"]="Lunge",
	["75618342544502"]="Attack",["104540716539347"]="Frenzy Lungehold",["79310600168078"]="Frenzy Attack",
	["117042998468241"]="Lunge",["133963973694098"]="Attack",["106871536134254"]="ID Extra",
	["138720291317243"]="ID Extra",["71008020992570"]="Lunge",["72742711718023"]="Lunge",
	["72908958549833"]="Lunge",["73923929500477"]="Lunge",["75857500533792"]="Lunge",
	["76385865186777"]="Lunge",["76503974441748"]="Lunge",["77081789642514"]="Lunge",
	["78432063483146"]="Lunge",["78935059863801"]="Lunge",["79935565590141"]="Lunge",
	["79965656177566"]="Lunge",["80411309607666"]="Lunge",["82666958311998"]="Lunge",
	["83873880822918"]="Lunge",["84525330720658"]="Lunge",["85030641905220"]="Lunge",
	["89185525343404"]="Lunge",["92125118598365"]="Lunge",["92362656727126"]="Lunge",
	["92554564590253"]="Lunge",["96839438835309"]="Lunge",["99472251587670"]="Lunge",
	["102055678391920"]="Lunge",["104689417033027"]="Lunge",["109402730355822"]="Lunge",
	["112166042383605"]="Lunge",["112633191985365"]="Lunge",["112840768179724"]="Lunge",
	["115244153053858"]="Lunge",["117207742458428"]="Lunge",["118907603246885"]="Lunge",
	["119752564209631"]="Lunge",["121571390309073"]="Lunge",["122812055447896"]="Lunge",
	["123047897844134"]="Lunge",["123812278891591"]="Lunge",["124706657239027"]="Lunge",
	["124735239320776"]="Lunge",["125224839697689"]="Lunge",["126081405469607"]="Lunge",
	["126497551689502"]="Lunge",["126527634689050"]="Lunge",["126626340093785"]="Lunge",
	["126751859125353"]="Lunge",["128241974219045"]="Lunge",["129784271201071"]="Lunge",
	["130012819736632"]="Lunge",["130585295123651"]="Lunge",["130593238885843"]="Lunge",
	["132817836308238"]="Lunge",["133002120549396"]="Lunge",["133881825716964"]="Lunge",
	["134838390519433"]="Lunge",["135403091566760"]="Lunge",["135727476735024"]="Lunge",
	["136365031119137"]="Lunge",["137504605181913"]="Lunge",["137688077908355"]="Lunge",
	["137795837089724"]="Lunge",["137846825408335"]="Lunge",["138045669415653"]="Lunge",
	["117187218825161"]="Lunge",["105221485497534"]="Lunge",["86868198964957"]="Lunge",
	["134758728973154"]="Lunge",["132636403911470"]="Lunge",["125350153877085"]="Lunge",
	["2874840706"]="Lunge",["110850539331763"]="Lunge",["72042024"]="Lunge",
	["139369275981139"]="Lunge",["117070354890871"]="Masked Alex Lunge",["73681849513551"]="Hidden S2",
}
local W_SKIP_IDS = {["127622545856523"]="x",["102746205979822"]="x",["76744850905644"]="x",["98163597193511"]="x",["129669521834246"]="x",["135181748009911"]="x",["92098503722633"]="x",["75258958842388"]="x",["108211560927158"]="x",["101443662521580"]="x",["99210996402874"]="x",["93136435416899"]="x",["84093948968516"]="x",["77210283630654"]="x",["110466971021611"]="x",["86266790353635"]="x",["121108316060822"]="x",["110355011987939"]="x",["109257644640676"]="x",["111223305405046"]="x",["104192089592095"]="x",["109928123357793"]="x",["117886494230451"]="x",["71001061734896"]="x",}

local parryClient, parryModule, parryHooked, lastGc = nil, nil, false, 0
local function clientValid(c) return type(c)=="table" and type(c.Parry)=="function" and c.tool and c.tool.Parent end

local function getParryClient()
	if clientValid(parryClient) then return parryClient end
	if clientValid(env.NUXX_ActiveParryClient) then parryClient = env.NUXX_ActiveParryClient; return parryClient end
	if not parryModule then
		pcall(function() parryModule = require(ReplicatedStorage.Modules.Items.ParryingDagger.ParryClient) end)
	end
	if type(parryModule) == "table" and not parryHooked then
		parryHooked = true
		pcall(function()
			local origNew = parryModule.new
			if type(origNew) == "function" then
				parryModule.new = function(...)
					local c = origNew(...) parryClient = c env.NUXX_ActiveParryClient = c return c
				end
			end
		end)
	end
	if typeof(getgc) == "function" and tick() - lastGc > 3 then
		lastGc = tick()
		local ok, gc = pcall(getgc, true)
		if ok and type(gc) == "table" then
			for _, c in ipairs(gc) do
				if clientValid(c) and (getmetatable(c)==parryModule or rawget(c,"parryEvent") or rawget(c,"daggerFolder") or rawget(c,"tool")) then
					parryClient = c env.NUXX_ActiveParryClient = c return c
				end
			end
		end
	end
	return nil
end

local function parryViaClient()
	local client = getParryClient()
	if not client then return false end
	if client.isParryOnCooldown or client.isParryResolving then return true end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local origRot = hum and hum.AutoRotate
	if hum then pcall(function() hum.AutoRotate = false end) end
	local ok, result = pcall(function()
		if char and client.character ~= char and type(client._bindCharacter) == "function" then
			pcall(function() client:_bindCharacter(char) end)
		end
		return client:Parry()
	end)
	if hum then
		task.delay(0.04, function()
			if hum.Parent and char == LocalPlayer.Character then pcall(function() hum.AutoRotate = origRot end) end
		end)
	end
	return ok and result ~= false
end

local function findParryButton()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local sm = pg and pg:FindFirstChild("Survivor-mob")
	local ctrl = sm and sm:FindFirstChild("Controls")
	local gm = ctrl and ctrl:FindFirstChild("Gui-mob")
	if not gm then return nil end
	if gm:IsA("GuiButton") then return gm end
	local fallback
	for _, d in ipairs(gm:GetDescendants()) do
		if d:IsA("GuiButton") then
			if d.Visible then return d end
			fallback = fallback or d
		end
	end
	return fallback or gm
end

local function tapParryButton()
	local btn = findParryButton()
	if not btn or (btn:IsA("GuiObject") and not btn.Visible) then return false end
	if btn:IsA("GuiObject") and btn.AbsoluteSize.X > 0 then
		local p, sz = btn.AbsolutePosition, btn.AbsoluteSize
		local sg = btn:FindFirstAncestorOfClass("ScreenGui")
		local inset = (sg and sg.IgnoreGuiInset) and Vector2.zero or GuiService:GetGuiInset()
		local cx, cy = p.X + sz.X / 2 + inset.X, p.Y + sz.Y / 2 + inset.Y
		local okT = pcall(function()
			VirtualInputManager:SendTouchEvent(8830, 0, cx, cy) task.wait(0.01) VirtualInputManager:SendTouchEvent(8830, 2, cx, cy)
		end)
		if okT then return true end
	end
	if firesignal and btn:IsA("GuiButton") then
		return pcall(function() firesignal(btn.MouseButton1Down) firesignal(btn.MouseButton1Up) end)
	end
	return false
end

local function performParry() if parryViaClient() then return true end return tapParryButton() end

local handledTracks = setmetatable({}, { __mode = "k" })
local function isThreat(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then return nil end
	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
		if track.IsPlaying and not handledTracks[track] then
			local raw = track.Animation and track.Animation.AnimationId
			local id = type(raw) == "string" and string.match(raw, "%d+")
			if id and W_VALID_PARRY_IDS[id] and not W_SKIP_IDS[id] then return track end
		end
	end
	return nil
end

local function isFacing(root, kRoot)
	local toK = Vector3.new(kRoot.Position.X - root.Position.X, 0, kRoot.Position.Z - root.Position.Z)
	if toK.Magnitude < 0.01 then return true end
	local look = root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.01 then return false end
	return flat.Unit:Dot(toK.Unit) >= FACE_MIN_DOT
end

local lastParry = 0
RunService.Heartbeat:Connect(function()
	if not CONFIG.Enabled then return end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	if os.clock() - lastParry < CONFIG.Cooldown then return end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and isKillerPlayer(p) and p.Character then
			local kChar = p.Character
			local hum = kChar:FindFirstChildOfClass("Humanoid")
			local kRoot = kChar:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and kRoot then
				local inRange = (kRoot.Position - root.Position).Magnitude <= CONFIG.Range
				local directionOK = CONFIG.AggressiveMode or isFacing(root, kRoot)
				if inRange and directionOK then
					local track = isThreat(kChar)
					if track then
						handledTracks[track] = true
						lastParry = os.clock()
						task.spawn(performParry)
						return
					end
				end
			end
		end
	end
end)

-- ===== Aimlock =====
local function findKillerAimPart(cam)
	local origin, look = cam.CFrame.Position, cam.CFrame.LookVector
	local bestPart, bestAngle = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and isKillerPlayer(p) and p.Character then
			local kChar = p.Character
			local hum = kChar:FindFirstChildOfClass("Humanoid")
			local part = kChar:FindFirstChild("Head") or kChar:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and part then
				local dir = part.Position - origin
				if dir.Magnitude > 0.1 then
					local angle = math.deg(math.acos(math.clamp(look:Dot(dir.Unit), -1, 1)))
					if angle <= CONFIG.AimFov / 2 and angle < bestAngle then
						bestAngle, bestPart = angle, part
					end
				end
			end
		end
	end
	return bestPart
end

RunService:BindToRenderStep("RENZUHUB_Aimlock", Enum.RenderPriority.Camera.Value + 1, function()
	if not CONFIG.Aimlock then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local part = findKillerAimPart(cam)
	if not part then return end
	local goal = CFrame.lookAt(cam.CFrame.Position, part.Position)
	cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(CONFIG.AimSmooth, 0.05, 1))
end)

-- ===== UI SYSTEM =====
local function createUI()
	local gui = Instance.new("ScreenGui")
	gui.Name = "RENZUHUB_UI" gui.ResetOnSpawn = false gui.Parent = getGuiParent()

	local main = make("Frame", { Size = UDim2.new(0,240,0,450), Position = UDim2.new(0,20,0,50), BackgroundColor3 = Color3.fromRGB(15,15,15), BorderSizePixel = 0, Active = true, Draggable = true, Parent = gui })
	make("UICorner", { CornerRadius = UDim.new(0,8), Parent = main })
	
	local title = make("TextLabel", { Size = UDim2.new(1,0,0,35), BackgroundColor3 = Color3.fromRGB(160,0,200), Text = "RENZUHUB v5", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 14, BorderSizePixel = 0, Parent = main })
	make("UICorner", { CornerRadius = UDim.new(0,8), Parent = title })

	local scroll = make("ScrollingFrame", { Size = UDim2.new(1,0,1,-35), Position = UDim2.new(0,0,0,35), BackgroundTransparency = 1, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,700), Parent = main })
	local y = 10
	local function makeButton(text, cb)
		local btn = make("TextButton", { Size = UDim2.new(0.9,0,0,32), Position = UDim2.new(0.05,0,0,y), BackgroundColor3 = Color3.fromRGB(35,35,35), Text = text.." [OFF]", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 11, BorderSizePixel = 0, Parent = scroll })
		make("UICorner", { CornerRadius = UDim.new(0,6), Parent = btn })
		local tg = false
		btn.MouseButton1Click:Connect(function()
			tg = not tg
			btn.Text = text..(tg and " [ON]" or " [OFF]")
			btn.BackgroundColor3 = tg and Color3.fromRGB(0,150,0) or Color3.fromRGB(35,35,35)
			cb(tg)
		end)
		y = y + 36
	end

	makeButton("Auto Parry (Smart)", function(s) CONFIG.Enabled = s end)
	makeButton("Aggressive Parry", function(s) CONFIG.AggressiveMode = s end)
	makeButton("ESP Killer", function(s) CONFIG.ESPKiller = s end)
	makeButton("ESP Survivor", function(s) CONFIG.ESPSurvivor = s end)
	makeButton("ESP Name", function(s) CONFIG.ESPName = s end)
	makeButton("Aimlock (Killer Only)", function(s) CONFIG.Aimlock = s end)
	makeButton("Show Parry Radius", function(s) CONFIG.ShowRadius = s end)
	makeButton("God Mode", function(s) CONFIG.GodMode = s end)
end
createUI()

-- ===== ESP Logic =====
local ESP_TAG, NAME_TAG = "RENZUHUB_ESP", "RENZUHUB_NameESP"
local ESP_COLOR = { Survivor = Color3.fromRGB(120,220,255), Killer = Color3.fromRGB(255,80,80) }
local objHL = {}

RunService.RenderStepped:Connect(function()
	if CONFIG.GodMode then
		local char = LocalPlayer.Character
		if char and char:FindFirstChild("Humanoid") then
			char.Humanoid.Health = char.Humanoid.MaxHealth
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		local char = p.Character
		if p ~= LocalPlayer and char then
			local role = isKillerPlayer(p) and "Killer" or "Survivor"
			local want = (role == "Killer" and CONFIG.ESPKiller) or (role == "Survivor" and CONFIG.ESPSurvivor)
			local h = char:FindFirstChild(ESP_TAG)
			if want then
				if not h then h = make("Highlight", { Name = ESP_TAG, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, FillTransparency = 0.6, OutlineTransparency = 0, Parent = char }) end
				h.FillColor, h.OutlineColor = ESP_COLOR[role], ESP_COLOR[role]
			elseif h then h:Destroy() end

			local nb = char:FindFirstChild(NAME_TAG)
			if CONFIG.ESPName then
				local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
				if head and not nb then
					nb = make("BillboardGui", { Name = NAME_TAG, Adornee = head, AlwaysOnTop = true, Size = UDim2.fromOffset(160,20), StudsOffset = Vector3.new(0,2.6,0), Parent = char })
					make("TextLabel", { Name = "Label", Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextStrokeTransparency = 0.4, Parent = nb })
				end
				if nb and nb:FindFirstChild("Label") then
					nb.Label.Text, nb.Label.TextColor3 = p.Name, ESP_COLOR[role]
				end
			elseif nb then nb:Destroy() end
		end
	end
	local wanted = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		local kind, target = nil, nil
		if d.Name == "Pallet" or d.Name == "Palletwrong" then kind, target = "Pallet", d
		elseif d.Name == "VaultTrigger" and d.Parent then kind, target = "Window", d.Parent
		elseif d.Name == "Generator" then kind, target = "Generator", d end
		
		if kind and target.Parent then
			local flag = "ESP"..kind
			if CONFIG[flag] then wanted[target] = kind end
		end
	end
	for target, hl in pairs(objHL) do
		if not wanted[target] or not target.Parent then hl:Destroy() objHL[target] = nil end
	end
	local OBJ_STYLE = { Pallet = Color3.fromRGB(255,150,60), Window = Color3.fromRGB(90,255,160), Generator = Color3.fromRGB(255,220,90) }
	for target, kind in pairs(wanted) do
		if not objHL[target] then
			objHL[target] = make("Highlight", { Name = "RENZUHUB_Obj_"..kind, Adornee = target, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, FillTransparency = 0.7, Parent = workspace })
		end
		objHL[target].FillColor, objHL[target].OutlineColor = OBJ_STYLE[kind], OBJ_STYLE[kind]
	end
end)
