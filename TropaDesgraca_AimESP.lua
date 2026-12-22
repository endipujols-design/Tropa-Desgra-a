--[[
	TROPA DESGRACA  |  Aimbot de camara + Silent Aim + ESP + Hitbox  |  Roblox (Delta movil/PC)
	v2: menu por pestanas, temas de color, splash con logo, friends check, ESP optimizada.
	Volver a ejecutar el script recarga todo limpio.
]]

local genv = (getgenv and getgenv()) or _G
if genv.__TPD_UNLOAD then pcall(genv.__TPD_UNLOAD) end
if genv.__UAE_UNLOAD then pcall(genv.__UAE_UNLOAD) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local alive = true
local BRAND = "TROPA DESGRA\u{C7}A"
local DOT = " \u{B7} "

----------------------------------------------------------------------
-- CONFIG
----------------------------------------------------------------------
local Config = {
	Aim = {
		Enabled = true, Mode = "Toggle", Part = "Head", Priority = "Crosshair",
		FOV = 160, ShowFOV = true, FOVFilled = false, FOVOrigin = "Center",
		Speed = 0.6, Stabilize = 0.3, Sticky = true, Prediction = 0,
		TeamCheck = true, FriendCheck = true, WallCheck = true, IgnoreFF = true, MaxDist = 1000,
	},
	Silent = {
		Enabled = false, Part = "Head", FOV = 120, ShowFOV = true, FOVOrigin = "Center",
		HitChance = 100, Prediction = 0, Mouse = true, Raycast = true, FindPart = true,
		TeamCheck = true, FriendCheck = true, WallCheck = true, IgnoreFF = true, MaxDist = 1000,
	},
	Trigger = { Enabled = false, Delay = 60, TeamCheck = true, FriendCheck = true, MaxDist = 500 },
	Hitbox = { Enabled = false, Part = "HumanoidRootPart", Size = 8, Transparency = 0.7, TeamCheck = true, FriendCheck = true },
	ESP = {
		Enabled = true, TeamCheck = true, Friends = "Ocultar", MaxDist = 2000,
		ColorMode = "Visible/Oculto", OnlyVisible = false, TextSize = 13, Thickness = 1,
		BoxType = "2D", BoxFill = false, FillAlpha = 0.25,
		Name = true, NameType = "Display", Distance = true, Health = true, HealthText = false, Tool = false,
		Tracer = false, TracerFrom = "Abajo", Skeleton = false, HeadDot = false, LookLine = false, Arrows = false,
		Chams = false, ChamsFill = 0.5, ChamsThrough = true,
		EnemyColor = "Rojo", VisibleColor = "Verde", FriendColor = "Cian",
	},
	Radar = { Enabled = false, Size = 130, Range = 150 },
	Misc = { CamFOV = false, CamFOVValue = 90, Crosshair = false, TargetHUD = true, Watermark = true },
	UI = { Theme = "Verde", Scale = 1 },
}

local PAL = {
	Rojo = Color3.fromRGB(255, 70, 70), Naranja = Color3.fromRGB(255, 150, 50),
	Amarillo = Color3.fromRGB(255, 225, 70), Verde = Color3.fromRGB(80, 235, 120),
	Cian = Color3.fromRGB(60, 225, 235), Azul = Color3.fromRGB(70, 150, 255),
	Morado = Color3.fromRGB(170, 100, 255), Rosa = Color3.fromRGB(255, 90, 170),
	Blanco = Color3.fromRGB(245, 245, 245),
}
local PALNAMES = { "Rojo", "Naranja", "Amarillo", "Verde", "Cian", "Azul", "Morado", "Rosa", "Blanco" }
local function palc(name) return PAL[name] or PAL.Rojo end

----------------------------------------------------------------------
-- GUI RAIZ, TEMA, NOTIFICACIONES, LOGO
----------------------------------------------------------------------
local function rname()
	local t = {}
	for i = 1, 12 do t[i] = string.char(math.random(97, 122)) end
	return table.concat(t)
end

local Gui = Instance.new("ScreenGui")
Gui.Name = rname()
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
do
	local ok = pcall(function()
		Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if not ok or not Gui.Parent then Gui.Parent = LP:WaitForChild("PlayerGui") end
end
local HLFolder = Instance.new("Folder")
HLFolder.Name = "h"
HLFolder.Parent = Gui

local C_BG, C_BG2, C_BG3 = Color3.fromRGB(13, 13, 18), Color3.fromRGB(22, 22, 30), Color3.fromRGB(34, 34, 46)
local C_TXT, C_DIM = Color3.fromRGB(236, 236, 244), Color3.fromRGB(145, 145, 165)

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 6)
	c.Parent = o
	return c
end

local THEMES = {
	Verde = Color3.fromRGB(80, 235, 120), Rojo = Color3.fromRGB(255, 70, 70),
	Azul = Color3.fromRGB(70, 150, 255), Morado = Color3.fromRGB(170, 100, 255),
	Naranja = Color3.fromRGB(255, 150, 50), Rosa = Color3.fromRGB(255, 90, 170),
	Cian = Color3.fromRGB(60, 225, 235), Arcoiris = Color3.fromRGB(80, 235, 120),
}
local THEME_ORDER = { "Verde", "Rojo", "Azul", "Morado", "Naranja", "Rosa", "Cian", "Arcoiris" }
local accentColor = THEMES.Verde
local accents = {}

local function acc(inst, prop)
	accents[#accents + 1] = { inst, prop }
	inst[prop] = accentColor
	return inst
end
local function accFn(fn)
	accents[#accents + 1] = fn
	fn(accentColor)
end
local function applyAccent(col)
	accentColor = col
	for _, a in ipairs(accents) do
		if type(a) == "function" then
			pcall(a, col)
		else
			pcall(function() a[1][a[2]] = col end)
		end
	end
end
local function themeColor(name)
	if name == "Arcoiris" then return Color3.fromHSV((os.clock() * 0.15) % 1, 0.75, 1) end
	return THEMES[name] or THEMES.Verde
end

local ToastHolder = Instance.new("Frame")
ToastHolder.BackgroundTransparency = 1
ToastHolder.Size = UDim2.new(0, 300, 1, 0)
ToastHolder.AnchorPoint = Vector2.new(0.5, 0)
ToastHolder.Position = UDim2.new(0.5, 0, 0, 10)
ToastHolder.Parent = Gui
do
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 4)
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Parent = ToastHolder
end

local function notify(text, col)
	if not alive then return end
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, 0, 0, 26)
	t.BackgroundColor3 = C_BG2
	t.BackgroundTransparency = 0.1
	t.BorderSizePixel = 0
	t.TextColor3 = C_TXT
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 12
	t.Text = text
	t.Parent = ToastHolder
	corner(t, 6)
	local s = Instance.new("UIStroke")
	s.Color = col or accentColor
	s.Thickness = 1
	s.Parent = t
	task.delay(3, function() pcall(function() t:Destroy() end) end)
end

local DINO = {
	"......########..", "......##.#######", "......##########", "......##########",
	"......#####.....", "......#####.....", ".....######.....", "#...#######.....",
	"#..########.#...", "###########.....", ".#########......", "..#######.......",
	"...##..##.......", "...#...#........", "...##..##.......",
}

local function buildLogo(parent, px)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromOffset(16 * px, #DINO * px)
	f.Parent = parent
	local cells = {}
	for r, row in ipairs(DINO) do
		for k = 1, #row do
			if row:sub(k, k) == "#" then
				local c = Instance.new("Frame")
				c.BorderSizePixel = 0
				c.Size = UDim2.fromOffset(px, px)
				c.Position = UDim2.fromOffset((k - 1) * px, (r - 1) * px)
				c.Parent = f
				acc(c, "BackgroundColor3")
				cells[#cells + 1] = { c, r }
			end
		end
	end
	return f, cells
end

local conns = {}
local function track(c) conns[#conns + 1] = c return c end

local errSeen = {}
local function safe(name, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok and not errSeen[name] then
		errSeen[name] = true
		warn("[TPD] " .. name .. ": " .. tostring(err))
		notify("Error en " .. name, Color3.fromRGB(255, 80, 80))
	end
end

----------------------------------------------------------------------
-- NUCLEO: camara, amigos, filtros, visibilidad, seleccion de objetivo
----------------------------------------------------------------------
local function cam() return Workspace.CurrentCamera end

local function getChar(p)
	local c = p.Character
	if not c then return nil end
	local h = c:FindFirstChildOfClass("Humanoid")
	local r = c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return c, h, r end
	return nil
end

local function isEnemy(p)
	if p == LP then return false end
	if LP.Team == nil or p.Team == nil then return true end
	return p.Team ~= LP.Team
end

local friendCache = {}
local WL = {}

local function prefetchFriend(p)
	if friendCache[p.UserId] ~= nil then return end
	friendCache[p.UserId] = "pending"
	task.spawn(function()
		local ok, res = pcall(function() return LP:IsFriendsWith(p.UserId) end)
		friendCache[p.UserId] = (ok and res) and true or false
	end)
end

-- Mientras no se sepa si es amigo, se trata como amigo (no se apunta ni se marca).
local function isFriend(p)
	local v = friendCache[p.UserId]
	if v == nil then
		prefetchFriend(p)
		return true
	end
	if v == "pending" then return true end
	return v
end

local function isWL(p)
	return WL[p.Name:lower()] == true or WL[p.DisplayName:lower()] == true
end

local function allowed(p, teamCheck, friendCheck)
	if p == LP or isWL(p) then return false end
	if teamCheck and not isEnemy(p) then return false end
	if friendCheck and isFriend(p) then return false end
	return true
end

for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then prefetchFriend(p) end end
track(Players.PlayerAdded:Connect(function(p) prefetchFriend(p) end))

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function isVisible(part, char)
	local c = cam()
	if not c then return false end
	local origin = c.CFrame.Position
	local ignore = { c }
	if LP.Character then ignore[2] = LP.Character end
	for _ = 1, 5 do
		rayParams.FilterDescendantsInstances = ignore
		local res = Workspace:Raycast(origin, part.Position - origin, rayParams)
		if not res then return true end
		local hit = res.Instance
		if hit:IsDescendantOf(char) then return true end
		if hit.Transparency >= 0.95 or not hit.CanCollide then
			ignore[#ignore + 1] = hit
		else
			return false
		end
	end
	return false
end

local function getCenter(origin, c)
	if origin == "Mouse" and UIS.MouseEnabled then
		return UIS:GetMouseLocation() - GuiService:GetGuiInset()
	end
	return c.ViewportSize / 2
end

local function pickPart(char, mode, c, center)
	local head = char:FindFirstChild("Head")
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	local root = char:FindFirstChild("HumanoidRootPart")
	if mode == "Head" then return head or root end
	if mode == "Torso" then return torso or root end
	if mode == "HumanoidRootPart" then return root end
	local list = {}
	if head then list[#list + 1] = head end
	if torso then list[#list + 1] = torso end
	if root then list[#list + 1] = root end
	local best, bd
	for _, pt in ipairs(list) do
		local v = c:WorldToViewportPoint(pt.Position)
		if v.Z > 0 then
			local d = (Vector2.new(v.X, v.Y) - center).Magnitude
			if not bd or d < bd then best, bd = pt, d end
		end
	end
	return best or root
end

local function evalTarget(p, cfg, useFOV, center, priority)
	if not allowed(p, cfg.TeamCheck, cfg.FriendCheck) then return nil end
	local char, hum = getChar(p)
	if not char then return nil end
	if cfg.IgnoreFF and char:FindFirstChildOfClass("ForceField") then return nil end
	local c = cam()
	if not c then return nil end
	local part = pickPart(char, cfg.Part, c, center)
	if not part then return nil end
	local dist = (part.Position - c.CFrame.Position).Magnitude
	if dist > cfg.MaxDist then return nil end
	local v = c:WorldToViewportPoint(part.Position)
	if v.Z <= 0 then return nil end
	local d = (Vector2.new(v.X, v.Y) - center).Magnitude
	if useFOV and d > cfg.FOV then return nil end
	if cfg.WallCheck and not isVisible(part, char) then return nil end
	local score = d
	if priority == "Distancia" then score = dist elseif priority == "Vida" then score = hum.Health end
	return part, score, hum
end

local function bestTarget(cfg, center, priority)
	local bp, bs, bh, bpl
	for _, p in ipairs(Players:GetPlayers()) do
		local pt, sc, hum = evalTarget(p, cfg, true, center, priority)
		if pt and (not bs or sc < bs) then bp, bs, bh, bpl = pt, sc, hum, p end
	end
	return bpl, bp, bh
end

----------------------------------------------------------------------
-- AIMBOT DE CAMARA
----------------------------------------------------------------------
local aimHeld, aimToggled = false, false
local locked, lockedHum, curLook, stabPos, stabPart = nil, nil, nil, nil, nil

local function pressAim(down)
	if Config.Aim.Mode == "Hold" then
		aimHeld = down
	elseif Config.Aim.Mode == "Toggle" and down then
		aimToggled = not aimToggled
	end
end

local function isAimActive()
	local A = Config.Aim
	if not A.Enabled then return false end
	return A.Mode == "Always" or (A.Mode == "Toggle" and aimToggled) or (A.Mode == "Hold" and aimHeld)
end

local function clampPitch(v)
	local y = math.clamp(v.Y, -0.995, 0.995)
	local h = Vector3.new(v.X, 0, v.Z)
	if h.Magnitude < 1e-4 then return v end
	h = h.Unit * math.sqrt(1 - y * y)
	return Vector3.new(h.X, y, h.Z)
end

local function aimStep(dt, c, center)
	local A = Config.Aim
	if not isAimActive() then
		locked, lockedHum, curLook, stabPos, stabPart = nil, nil, nil, nil, nil
		return
	end
	if not A.Sticky then locked = nil end
	local part, hum, _
	if locked then
		part, _, hum = evalTarget(locked, A, false, center, A.Priority)
		if not part then locked = nil end
	end
	if not locked then
		locked, part, hum = bestTarget(A, center, A.Priority)
	end
	lockedHum = hum
	if not locked or not part then
		curLook, stabPos, stabPart = nil, nil, nil
		return
	end

	local aimPos = part.Position
	if A.Prediction > 0 then aimPos = aimPos + part.AssemblyLinearVelocity * A.Prediction end
	-- Estabilizador: filtra el vaiven de las animaciones para que no tiemble.
	if A.Stabilize > 0 then
		local rate = 70 - 62 * A.Stabilize
		if stabPart ~= part or not stabPos then
			stabPos = aimPos
		else
			stabPos = stabPos:Lerp(aimPos, 1 - math.exp(-rate * dt))
		end
		stabPart = part
		aimPos = stabPos
	end

	local origin = c.CFrame.Position
	local want = aimPos - origin
	if want.Magnitude < 0.01 then return end
	want = clampPitch(want.Unit)
	curLook = curLook or c.CFrame.LookVector
	local s = math.clamp(A.Speed, 0.01, 1)
	local a = (s >= 1) and 1 or (1 - (1 - s) ^ (dt * 60))
	curLook = curLook:Lerp(want, math.clamp(a, 0, 1))
	if curLook.Magnitude < 1e-3 then curLook = want end
	curLook = clampPitch(curLook.Unit)
	c.CFrame = CFrame.lookAt(origin, origin + curLook)
end

----------------------------------------------------------------------
-- SILENT AIM (hooks perezosos: solo se instalan al activarlo)
----------------------------------------------------------------------
local silentPart, silentPos = nil, nil
local camPosCache, hrpPosCache = Vector3.zero, nil
local hooksInstalled = false

local function rollHit()
	local h = Config.Silent.HitChance
	return h >= 100 or math.random(1, 100) <= h
end

local function nearMe(origin)
	if (origin - camPosCache).Magnitude < 30 then return true end
	return hrpPosCache ~= nil and (origin - hrpPosCache).Magnitude < 30
end

local function installHooks()
	if hooksInstalled then return true end
	if not (hookmetamethod and getnamecallmethod and checkcaller) then
		notify("Tu executor no soporta hookmetamethod: Silent Aim no disponible", Color3.fromRGB(255, 80, 80))
		return false
	end
	local ok, err = pcall(function()
		local mouse = LP:GetMouse()
		local nc = newcclosure or function(f) return f end
		local oldIndex
		oldIndex = hookmetamethod(game, "__index", nc(function(self, key)
			if alive and silentPos and Config.Silent.Mouse and (key == "Hit" or key == "Target")
				and self == mouse and not checkcaller() and rollHit() then
				if key == "Hit" then return CFrame.new(silentPos) end
				return silentPart
			end
			return oldIndex(self, key)
		end))
		local oldNC
		oldNC = hookmetamethod(game, "__namecall", nc(function(self, ...)
			if alive and silentPos then
				local method = getnamecallmethod()
				if self == Workspace and not checkcaller() then
					if method == "Raycast" and Config.Silent.Raycast then
						local args = table.pack(...)
						local o, d = args[1], args[2]
						if typeof(o) == "Vector3" and typeof(d) == "Vector3" and d.Magnitude >= 30
							and nearMe(o) and rollHit() then
							args[2] = (silentPos - o).Unit * d.Magnitude
							if setnamecallmethod then setnamecallmethod(method) end
							return oldNC(self, table.unpack(args, 1, args.n))
						end
					elseif (method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList"
						or method == "FindPartOnRayWithWhitelist") and Config.Silent.FindPart then
						local args = table.pack(...)
						local r = args[1]
						if typeof(r) == "Ray" and r.Direction.Magnitude >= 30 and nearMe(r.Origin) and rollHit() then
							args[1] = Ray.new(r.Origin, (silentPos - r.Origin).Unit * r.Direction.Magnitude)
							if setnamecallmethod then setnamecallmethod(method) end
							return oldNC(self, table.unpack(args, 1, args.n))
						end
					end
				end
				if setnamecallmethod then setnamecallmethod(method) end
			end
			return oldNC(self, ...)
		end))
	end)
	if not ok then
		warn("[TPD] hooks: " .. tostring(err))
		notify("No se pudieron instalar los hooks", Color3.fromRGB(255, 80, 80))
		return false
	end
	hooksInstalled = true
	return true
end

local function silentUpdate(c)
	camPosCache = c.CFrame.Position
	local ch = LP.Character
	local r = ch and ch:FindFirstChild("HumanoidRootPart")
	hrpPosCache = r and r.Position or nil
	silentPart, silentPos = nil, nil
	local S = Config.Silent
	if not S.Enabled then return end
	local _, part = bestTarget(S, getCenter(S.FOVOrigin, c), "Crosshair")
	if part then
		silentPart = part
		local pos = part.Position
		if S.Prediction > 0 then pos = pos + part.AssemblyLinearVelocity * S.Prediction end
		silentPos = pos
	end
end

----------------------------------------------------------------------
-- TRIGGERBOT (solo armas tipo Tool: usa Tool:Activate)
----------------------------------------------------------------------
local lastTrig = 0
local function triggerStep(c)
	local T = Config.Trigger
	if not T.Enabled then return end
	local now = os.clock()
	if now - lastTrig < T.Delay / 1000 then return end
	local ch = LP.Character
	local tool = ch and ch:FindFirstChildOfClass("Tool")
	if not tool then return end
	local vs = c.ViewportSize
	local ray = c:ViewportPointToRay(vs.X / 2, vs.Y / 2)
	rayParams.FilterDescendantsInstances = { ch, c }
	local res = Workspace:Raycast(ray.Origin, ray.Direction * T.MaxDist, rayParams)
	if not res then return end
	local m = res.Instance:FindFirstAncestorOfClass("Model")
	local p = m and Players:GetPlayerFromCharacter(m)
	if p and allowed(p, T.TeamCheck, T.FriendCheck) and getChar(p) then
		lastTrig = now
		pcall(function() tool:Activate() end)
	end
end

----------------------------------------------------------------------
-- HITBOX
----------------------------------------------------------------------
local origHB = {}
local function restorePart(part)
	local o = origHB[part]
	if not o then return end
	pcall(function()
		part.Size = o[1]
		part.Transparency = o[2]
		part.CanCollide = o[3]
	end)
	origHB[part] = nil
end
local function restoreAllHB()
	for part in pairs(origHB) do restorePart(part) end
end

local lastHB = 0
local function hitboxStep()
	local now = os.clock()
	if now - lastHB < 0.15 then return end
	lastHB = now
	local H = Config.Hitbox
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local part = p.Character:FindFirstChild(H.Part)
			if part and part:IsA("BasePart") then
				if H.Enabled and allowed(p, H.TeamCheck, H.FriendCheck) then
					if not origHB[part] then origHB[part] = { part.Size, part.Transparency, part.CanCollide } end
					local s = Vector3.new(H.Size, H.Size, H.Size)
					if part.Size ~= s then part.Size = s end
					part.Transparency = H.Transparency
					part.CanCollide = false
				elseif origHB[part] then
					restorePart(part)
				end
			end
		end
	end
end

----------------------------------------------------------------------
-- ESP (Drawing con cache de propiedades, visibilidad con throttle)
----------------------------------------------------------------------
local hasDrawing = (type(Drawing) == "table" or type(Drawing) == "userdata") and Drawing.new ~= nil
local ESPObjs = {}
local espFrame = 0

local R15 = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local R6 = {
	{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
	{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}
local EDGES3D = {
	{ 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 }, { 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 },
	{ 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}

local function newD(kind, props)
	local d = Drawing.new(kind)
	local o = { d = d, c = {} }
	for k, v in pairs(props) do
		d[k] = v
		o.c[k] = v
	end
	d.Visible = false
	o.c.Visible = false
	return o
end

local function dset(o, k, v)
	if o.c[k] ~= v then
		o.c[k] = v
		o.d[k] = v
	end
end

local function use(o, key, kind, props)
	local x = o.D[key]
	if not x then
		x = newD(kind, props)
		o.D[key] = x
	end
	x.f = o.frame
	dset(x, "Visible", true)
	return x
end

local function setLine(x, a, b, col, th)
	dset(x, "From", a)
	dset(x, "To", b)
	dset(x, "Color", col)
	dset(x, "Thickness", th)
end

local function sweep(o)
	for _, x in pairs(o.D) do
		if x.f ~= o.frame then dset(x, "Visible", false) end
	end
	if o.HL and o.HLf ~= o.frame then o.HL.Enabled = false end
end

local function destroyESP(p)
	local o = ESPObjs[p]
	if not o then return end
	for _, x in pairs(o.D) do
		if not pcall(function() x.d:Remove() end) then pcall(function() x.d:Destroy() end) end
	end
	if o.HL then pcall(function() o.HL:Destroy() end) end
	ESPObjs[p] = nil
end
track(Players.PlayerRemoving:Connect(function(p)
	destroyESP(p)
end))

local function colorFor(p, hum, vis, idx, friend, now)
	local E = Config.ESP
	if friend and E.Friends == "Color propio" then return palc(E.FriendColor) end
	local m = E.ColorMode
	if m == "Visible/Oculto" then
		return vis and palc(E.VisibleColor) or palc(E.EnemyColor)
	elseif m == "Equipo" then
		if p.Team then return p.TeamColor.Color end
		return palc(E.EnemyColor)
	elseif m == "Vida" then
		local r = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 1
		return Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), r)
	elseif m == "Arcoiris" then
		return Color3.fromHSV((now * 0.25 + idx * 0.08) % 1, 1, 1)
	end
	return palc(E.EnemyColor)
end

local BLACK = Color3.new(0, 0, 0)

local function drawPlayer(p, o, c, vs, cf, now, idx)
	local E = Config.ESP
	if E.TeamCheck and not isEnemy(p) then return end
	local friend = isFriend(p) or isWL(p)
	if friend and E.Friends == "Ocultar" then return end
	local char, hum, hrp = getChar(p)
	if not char then return end
	local head = char:FindFirstChild("Head") or hrp
	local dist = (hrp.Position - cf.Position).Magnitude
	if dist > E.MaxDist then return end

	local vis = nil
	if E.OnlyVisible or E.ColorMode == "Visible/Oculto" then
		if now - (o.visT or 0) > 0.1 then
			o.visT = now
			o.vis = isVisible(head, char) or isVisible(hrp, char)
		end
		vis = o.vis
		if E.OnlyVisible and not vis then return end
	end
	local col = colorFor(p, hum, vis, idx, friend, now)

	if E.Chams then
		if not o.HL then
			local hl = Instance.new("Highlight")
			hl.OutlineTransparency = 0
			hl.Parent = HLFolder
			o.HL = hl
		end
		o.HL.Adornee = char
		o.HL.FillColor = col
		o.HL.OutlineColor = col
		o.HL.FillTransparency = E.ChamsFill
		o.HL.DepthMode = E.ChamsThrough and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
		o.HL.Enabled = true
		o.HLf = o.frame
	end
	if not hasDrawing then return end

	local th, ts = E.Thickness, E.TextSize
	local rp = c:WorldToViewportPoint(hrp.Position)
	local onScreen = rp.Z > 0 and rp.X >= 0 and rp.X <= vs.X and rp.Y >= 0 and rp.Y <= vs.Y

	if not onScreen then
		if E.Arrows then
			local rel = cf:PointToObjectSpace(hrp.Position)
			local dir = Vector2.new(rel.X, rel.Z)
			if dir.Magnitude > 1e-3 then
				dir = dir.Unit
				local R = math.min(vs.X, vs.Y) * 0.4
				local ctr = vs / 2 + dir * R
				local perp = Vector2.new(-dir.Y, dir.X)
				local tri = use(o, "arrow", "Triangle", { Filled = true })
				dset(tri, "PointA", ctr + dir * 14)
				dset(tri, "PointB", ctr - dir * 6 + perp * 9)
				dset(tri, "PointC", ctr - dir * 6 - perp * 9)
				dset(tri, "Color", col)
			end
		end
		return
	end

	local top = c:WorldToViewportPoint(head.Position + Vector3.new(0, head.Size.Y / 2 + 0.2, 0))
	local feet = math.max(hum.HipHeight + 1, 3)
	local bot = c:WorldToViewportPoint(hrp.Position - Vector3.new(0, feet, 0))
	if top.Z <= 0 or bot.Z <= 0 then return end
	local h = math.abs(bot.Y - top.Y)
	local w = h * 0.55
	local cx = (top.X + bot.X) / 2
	local x, y = cx - w / 2, math.min(top.Y, bot.Y)

	local bt = E.BoxType
	if bt == "2D" or bt == "Esquinas" then
		if E.BoxFill then
			local f = use(o, "fill", "Square", { Filled = true })
			dset(f, "Position", Vector2.new(x, y))
			dset(f, "Size", Vector2.new(w, h))
			dset(f, "Color", col)
			dset(f, "Transparency", 1 - E.FillAlpha)
		end
	end
	if bt == "2D" then
		local bo = use(o, "boxo", "Square", { Filled = false, Color = BLACK })
		dset(bo, "Position", Vector2.new(x, y))
		dset(bo, "Size", Vector2.new(w, h))
		dset(bo, "Thickness", th + 2)
		local b = use(o, "box", "Square", { Filled = false })
		dset(b, "Position", Vector2.new(x, y))
		dset(b, "Size", Vector2.new(w, h))
		dset(b, "Color", col)
		dset(b, "Thickness", th)
	elseif bt == "Esquinas" then
		local lw, lh = w * 0.28, h * 0.2
		local cs = {
			{ Vector2.new(x, y), 1, 1 }, { Vector2.new(x + w, y), -1, 1 },
			{ Vector2.new(x, y + h), 1, -1 }, { Vector2.new(x + w, y + h), -1, -1 },
		}
		for i, k in ipairs(cs) do
			local l1 = use(o, "cn" .. i .. "a", "Line", {})
			setLine(l1, k[1], k[1] + Vector2.new(lw * k[2], 0), col, th)
			local l2 = use(o, "cn" .. i .. "b", "Line", {})
			setLine(l2, k[1], k[1] + Vector2.new(0, lh * k[3]), col, th)
		end
	elseif bt == "3D" then
		local pts, n = {}, 0
		local okAll = true
		local hcf = hrp.CFrame
		for _, sx in ipairs({ -2, 2 }) do
			for _, sy in ipairs({ 2.7, -3 }) do
				for _, sz in ipairs({ -1, 1 }) do
					local v = c:WorldToViewportPoint(hcf:PointToWorldSpace(Vector3.new(sx, sy, sz)))
					if v.Z <= 0 then okAll = false end
					n = n + 1
					pts[n] = Vector2.new(v.X, v.Y)
				end
			end
		end
		if okAll then
			for i, e in ipairs(EDGES3D) do
				setLine(use(o, "b3" .. i, "Line", {}), pts[e[1]], pts[e[2]], col, th)
			end
		end
	end

	local topY = y - ts - 3
	if E.Name then
		local t = use(o, "name", "Text", { Center = true, Outline = true })
		dset(t, "Text", E.NameType == "Usuario" and p.Name or p.DisplayName)
		dset(t, "Size", ts)
		dset(t, "Position", Vector2.new(cx, topY))
		dset(t, "Color", col)
	end
	local botY = y + h + 2
	if E.Distance then
		local t = use(o, "dist", "Text", { Center = true, Outline = true, Color = Color3.new(1, 1, 1) })
		dset(t, "Text", "[" .. math.floor(dist) .. "m]")
		dset(t, "Size", ts - 1)
		dset(t, "Position", Vector2.new(cx, botY))
		botY = botY + ts
	end
	if E.Tool then
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			local t = use(o, "tool", "Text", { Center = true, Outline = true, Color = Color3.fromRGB(255, 225, 120) })
			dset(t, "Text", tool.Name)
			dset(t, "Size", ts - 1)
			dset(t, "Position", Vector2.new(cx, botY))
		end
	end
	if E.Health then
		local ratio = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 1
		local hb = use(o, "hpb", "Square", { Filled = true, Color = BLACK })
		dset(hb, "Position", Vector2.new(x - 7, y - 1))
		dset(hb, "Size", Vector2.new(5, h + 2))
		local hp = use(o, "hp", "Square", { Filled = true })
		dset(hp, "Position", Vector2.new(x - 6, y + h * (1 - ratio)))
		dset(hp, "Size", Vector2.new(3, h * ratio))
		dset(hp, "Color", Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), ratio))
		if E.HealthText then
			local t = use(o, "hpt", "Text", { Center = true, Outline = true, Color = Color3.new(1, 1, 1) })
			dset(t, "Text", tostring(math.floor(hum.Health)))
			dset(t, "Size", 10)
			dset(t, "Position", Vector2.new(x - 20, y + h * (1 - ratio) - 5))
		end
	end
	if E.Tracer then
		local from
		local tf = E.TracerFrom
		if tf == "Centro" then
			from = vs / 2
		elseif tf == "Arriba" then
			from = Vector2.new(vs.X / 2, 0)
		elseif tf == "Mouse" and UIS.MouseEnabled then
			from = UIS:GetMouseLocation() - GuiService:GetGuiInset()
		else
			from = Vector2.new(vs.X / 2, vs.Y)
		end
		setLine(use(o, "tracer", "Line", {}), from, Vector2.new(cx, y + h), col, th)
	end
	if E.Skeleton then
		local list = (hum.RigType == Enum.HumanoidRigType.R15) and R15 or R6
		for i, pr in ipairs(list) do
			local a, b = char:FindFirstChild(pr[1]), char:FindFirstChild(pr[2])
			if a and b then
				local pa = c:WorldToViewportPoint(a.Position)
				local pb = c:WorldToViewportPoint(b.Position)
				if pa.Z > 0 and pb.Z > 0 then
					setLine(use(o, "sk" .. i, "Line", {}), Vector2.new(pa.X, pa.Y), Vector2.new(pb.X, pb.Y), col, th)
				end
			end
		end
	end
	if E.HeadDot then
		local a = c:WorldToViewportPoint(head.Position)
		local b = c:WorldToViewportPoint(head.Position + Vector3.new(0, head.Size.Y / 2, 0))
		if a.Z > 0 then
			local ci = use(o, "hd", "Circle", { Filled = false, NumSides = 20 })
			dset(ci, "Position", Vector2.new(a.X, a.Y))
			dset(ci, "Radius", math.max(2, math.abs(b.Y - a.Y)))
			dset(ci, "Color", col)
			dset(ci, "Thickness", th)
		end
	end
	if E.LookLine then
		local a = c:WorldToViewportPoint(head.Position)
		local b = c:WorldToViewportPoint(head.Position + head.CFrame.LookVector * 5)
		if a.Z > 0 and b.Z > 0 then
			setLine(use(o, "look", "Line", {}), Vector2.new(a.X, a.Y), Vector2.new(b.X, b.Y), col, th)
		end
	end
end

local function espStep(c)
	local E = Config.ESP
	local vs, cf, now = c.ViewportSize, c.CFrame, os.clock()
	espFrame = espFrame + 1
	local idx = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			idx = idx + 1
			local o = ESPObjs[p]
			if not o then
				o = { D = {}, frame = 0 }
				ESPObjs[p] = o
			end
			o.frame = espFrame
			if E.Enabled then drawPlayer(p, o, c, vs, cf, now, idx) end
			sweep(o)
		end
	end
end

----------------------------------------------------------------------
-- RADAR
----------------------------------------------------------------------
local RadarF = Instance.new("Frame")
RadarF.BackgroundColor3 = Color3.new(0, 0, 0)
RadarF.BackgroundTransparency = 0.35
RadarF.BorderSizePixel = 0
RadarF.Position = UDim2.fromOffset(14, 56)
RadarF.Visible = false
RadarF.Parent = Gui
corner(RadarF, 9999)
do
	local s = Instance.new("UIStroke")
	s.Thickness = 1.5
	s.Parent = RadarF
	acc(s, "Color")
	local me = Instance.new("Frame")
	me.AnchorPoint = Vector2.new(0.5, 0.5)
	me.Position = UDim2.fromScale(0.5, 0.5)
	me.Size = UDim2.fromOffset(6, 6)
	me.BorderSizePixel = 0
	me.Parent = RadarF
	acc(me, "BackgroundColor3")
	corner(me, 3)
end
local radarDots = {}

local function radarStep(c)
	local Rd, E = Config.Radar, Config.ESP
	RadarF.Visible = Rd.Enabled
	if not Rd.Enabled then return end
	RadarF.Size = UDim2.fromOffset(Rd.Size, Rd.Size)
	local R = Rd.Size / 2
	local cf, now = c.CFrame, os.clock()
	local seen = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local _, _, hrp = getChar(p)
			local friend = isFriend(p) or isWL(p)
			local show = hrp and (not (E.TeamCheck and not isEnemy(p))) and not (friend and E.Friends == "Ocultar")
			if show then
				local d = radarDots[p]
				if not d then
					d = Instance.new("Frame")
					d.Size = UDim2.fromOffset(5, 5)
					d.BorderSizePixel = 0
					d.ZIndex = 2
					d.Parent = RadarF
					corner(d, 3)
					radarDots[p] = d
				end
				local rel = cf:PointToObjectSpace(hrp.Position)
				local v = Vector2.new(rel.X, rel.Z) / Rd.Range * R
				if v.Magnitude > R - 4 then v = v.Unit * (R - 4) end
				d.Position = UDim2.fromOffset(R + v.X - 2.5, R + v.Y - 2.5)
				d.BackgroundColor3 = (friend and E.Friends == "Color propio") and palc(E.FriendColor) or palc(E.EnemyColor)
				d.Visible = true
				seen[p] = true
			end
		end
	end
	for p, d in pairs(radarDots) do
		if not seen[p] then
			if p.Parent == nil then
				d:Destroy()
				radarDots[p] = nil
			else
				d.Visible = false
			end
		end
	end
end

----------------------------------------------------------------------
-- HUD: circulos de FOV, mira, marca de agua, info del objetivo, FOV de camara
----------------------------------------------------------------------
local H = { fps = 0, acc = 0, n = 0, last = 0, origFOV = nil, cross = {} }

local function makeCircle()
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.Visible = false
	f.Parent = Gui
	corner(f, 9999)
	local s = Instance.new("UIStroke")
	s.Thickness = 1.5
	s.Parent = f
	return f, s
end
H.aimF, H.aimS = makeCircle()
H.silF, H.silS = makeCircle()

for i = 1, 4 do
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BorderSizePixel = 0
	f.Visible = false
	f.Parent = Gui
	acc(f, "BackgroundColor3")
	H.cross[i] = f
end

H.wm = Instance.new("TextLabel")
H.wm.BackgroundColor3 = C_BG
H.wm.BackgroundTransparency = 0.25
H.wm.BorderSizePixel = 0
H.wm.Position = UDim2.fromOffset(14, 14)
H.wm.Size = UDim2.fromOffset(190, 24)
H.wm.Font = Enum.Font.GothamBold
H.wm.TextSize = 12
H.wm.Text = BRAND
H.wm.Parent = Gui
corner(H.wm, 6)
acc(H.wm, "TextColor3")

H.th = Instance.new("Frame")
H.th.Size = UDim2.fromOffset(210, 44)
H.th.Position = UDim2.new(0.5, -105, 0.64, 0)
H.th.BackgroundColor3 = C_BG
H.th.BackgroundTransparency = 0.2
H.th.BorderSizePixel = 0
H.th.Visible = false
H.th.Parent = Gui
corner(H.th, 8)
H.thName = Instance.new("TextLabel")
H.thName.BackgroundTransparency = 1
H.thName.Position = UDim2.fromOffset(8, 3)
H.thName.Size = UDim2.new(1, -16, 0, 18)
H.thName.Font = Enum.Font.GothamBold
H.thName.TextSize = 12
H.thName.TextColor3 = C_TXT
H.thName.TextXAlignment = Enum.TextXAlignment.Left
H.thName.Parent = H.th
H.thBar = Instance.new("Frame")
H.thBar.Position = UDim2.fromOffset(8, 28)
H.thBar.Size = UDim2.new(1, -16, 0, 8)
H.thBar.BackgroundColor3 = C_BG3
H.thBar.BorderSizePixel = 0
H.thBar.Parent = H.th
corner(H.thBar, 4)
H.thFill = Instance.new("Frame")
H.thFill.Size = UDim2.fromScale(1, 1)
H.thFill.BorderSizePixel = 0
H.thFill.Parent = H.thBar
corner(H.thFill, 4)

local function updCircle(f, s, show, radius, center, filled, active)
	f.Visible = show
	if not show then return end
	f.Size = UDim2.fromOffset(radius * 2, radius * 2)
	f.Position = UDim2.fromOffset(center.X, center.Y)
	f.BackgroundTransparency = filled and 0.9 or 1
	s.Color = active and Color3.fromRGB(80, 255, 120) or accentColor
end

local function hudStep(dt, c, center)
	local A, S, M = Config.Aim, Config.Silent, Config.Misc
	local on = isAimActive()
	updCircle(H.aimF, H.aimS, A.Enabled and A.ShowFOV, A.FOV, center, A.FOVFilled, on and locked ~= nil)
	updCircle(H.silF, H.silS, S.Enabled and S.ShowFOV, S.FOV, getCenter(S.FOVOrigin, c), false, silentPart ~= nil)

	local vs = c.ViewportSize
	for i, f in ipairs(H.cross) do
		f.Visible = M.Crosshair
		if M.Crosshair then
			local horiz = (i <= 2)
			f.Size = horiz and UDim2.fromOffset(9, 2) or UDim2.fromOffset(2, 9)
			local off = (i % 2 == 1) and -9 or 9
			f.Position = horiz and UDim2.fromOffset(vs.X / 2 + off, vs.Y / 2) or UDim2.fromOffset(vs.X / 2, vs.Y / 2 + off)
		end
	end

	H.acc = H.acc + dt
	H.n = H.n + 1
	if H.acc >= 0.5 then
		H.fps = math.floor(H.n / H.acc + 0.5)
		H.acc, H.n = 0, 0
		H.wm.Text = BRAND .. DOT .. H.fps .. " FPS"
	end
	H.wm.Visible = M.Watermark

	if M.TargetHUD and on and locked and lockedHum and lockedHum.Parent then
		H.th.Visible = true
		local d = 0
		local hrp = locked.Character and locked.Character:FindFirstChild("HumanoidRootPart")
		if hrp then d = math.floor((hrp.Position - c.CFrame.Position).Magnitude) end
		H.thName.Text = locked.DisplayName .. DOT .. d .. "m"
		local r = lockedHum.MaxHealth > 0 and math.clamp(lockedHum.Health / lockedHum.MaxHealth, 0, 1) or 1
		H.thFill.Size = UDim2.fromScale(r, 1)
		H.thFill.BackgroundColor3 = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), r)
	else
		H.th.Visible = false
	end

	if M.CamFOV then
		if not H.origFOV then H.origFOV = c.FieldOfView end
		c.FieldOfView = M.CamFOVValue
	elseif H.origFOV then
		c.FieldOfView = H.origFOV
		H.origFOV = nil
	end
end

----------------------------------------------------------------------
-- GUARDAR / CARGAR CONFIG
----------------------------------------------------------------------
local CFG_FILE = "TropaDesgraca_v2.json"
local refreshers = {}

local function ser(t)
	local o = {}
	for k, v in pairs(t) do
		local tv = type(v)
		if tv == "table" then o[k] = ser(v)
		elseif tv == "number" or tv == "string" or tv == "boolean" then o[k] = v end
	end
	return o
end
local function merge(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" and type(dst[k]) == "table" then merge(dst[k], v)
		elseif type(v) == type(dst[k]) then dst[k] = v end
	end
end

local function saveConfig()
	if not writefile then return notify("Tu executor no soporta writefile", Color3.fromRGB(255, 80, 80)) end
	local data = ser(Config)
	data.WL = {}
	for k in pairs(WL) do data.WL[#data.WL + 1] = k end
	local ok = pcall(function() writefile(CFG_FILE, HttpService:JSONEncode(data)) end)
	notify(ok and "Config guardada" or "No se pudo guardar", ok and nil or Color3.fromRGB(255, 80, 80))
end

local function loadConfig()
	if not (readfile and isfile) then return notify("Tu executor no soporta readfile", Color3.fromRGB(255, 80, 80)) end
	if not isfile(CFG_FILE) then return notify("No hay config guardada", Color3.fromRGB(255, 80, 80)) end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CFG_FILE)) end)
	if not ok or type(data) ~= "table" then return notify("Config danada", Color3.fromRGB(255, 80, 80)) end
	if type(data.WL) == "table" then
		WL = {}
		for _, n in ipairs(data.WL) do WL[tostring(n)] = true end
		data.WL = nil
	end
	merge(Config, data)
	applyAccent(themeColor(Config.UI.Theme))
	for _, fn in ipairs(refreshers) do pcall(fn) end
	if Config.Silent.Enabled then installHooks() end
	notify("Config cargada")
end

----------------------------------------------------------------------
-- VENTANA Y CONTROLES
----------------------------------------------------------------------
local U = { cur = nil, order = 0, pages = {}, tabs = {}, moveMode = false }
local WIN_W, WIN_H = 440, 300

U.win = Instance.new("Frame")
U.win.Size = UDim2.fromOffset(WIN_W, WIN_H)
U.win.Position = UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2)
U.win.BackgroundColor3 = C_BG
U.win.BorderSizePixel = 0
U.win.ClipsDescendants = true
U.win.Visible = false
U.win.Parent = Gui
corner(U.win, 10)
U.scale = Instance.new("UIScale")
U.scale.Parent = U.win
do
	local s = Instance.new("UIStroke")
	s.Thickness = 1.5
	s.Parent = U.win
	acc(s, "Color")
end

local function lbl(parent, text, pos, size, col, font, ts, align)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = pos
	t.Size = size
	t.Text = text
	t.TextColor3 = col
	t.Font = font
	t.TextSize = ts
	t.TextXAlignment = align or Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = parent
	return t
end

-- Cabecera con logo
do
	local hd = Instance.new("Frame")
	hd.Size = UDim2.new(1, 0, 0, 38)
	hd.BackgroundColor3 = C_BG2
	hd.BorderSizePixel = 0
	hd.Parent = U.win
	U.header = hd
	local logo = buildLogo(hd, 2)
	logo.Position = UDim2.fromOffset(8, 4)
	acc(lbl(hd, BRAND, UDim2.fromOffset(48, 3), UDim2.new(1, -100, 0, 18), accentColor, Enum.Font.GothamBlack, 15), "TextColor3")
	lbl(hd, "Aimbot" .. DOT .. "Silent" .. DOT .. "ESP" .. DOT .. "Hitbox", UDim2.fromOffset(48, 21), UDim2.new(1, -100, 0, 14), C_DIM, Enum.Font.Gotham, 10)

	U.body = Instance.new("Frame")
	U.body.BackgroundTransparency = 1
	U.body.Position = UDim2.fromOffset(0, 38)
	U.body.Size = UDim2.new(1, 0, 1, -38)
	U.body.Parent = U.win

	local mn = Instance.new("TextButton")
	mn.AnchorPoint = Vector2.new(1, 0.5)
	mn.Position = UDim2.new(1, -8, 0.5, 0)
	mn.Size = UDim2.fromOffset(26, 22)
	mn.BackgroundColor3 = C_BG3
	mn.BorderSizePixel = 0
	mn.Text = "-"
	mn.TextColor3 = C_TXT
	mn.Font = Enum.Font.GothamBold
	mn.TextSize = 16
	mn.Parent = hd
	corner(mn, 5)
	local collapsed = false
	track(mn.MouseButton1Click:Connect(function()
		collapsed = not collapsed
		U.body.Visible = not collapsed
		U.win.Size = collapsed and UDim2.fromOffset(WIN_W, 38) or UDim2.fromOffset(WIN_W, WIN_H)
	end))

	-- arrastrar por la cabecera
	local dragging, dStart, sPos = false, nil, nil
	track(hd.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, dStart, sPos = true, i.Position, U.win.Position
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dStart
			U.win.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

U.side = Instance.new("Frame")
U.side.Size = UDim2.new(0, 96, 1, 0)
U.side.BackgroundColor3 = C_BG2
U.side.BorderSizePixel = 0
U.side.Parent = U.body
do
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 3)
	l.Parent = U.side
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, 6)
	p.PaddingLeft = UDim.new(0, 4)
	p.PaddingRight = UDim.new(0, 4)
	p.Parent = U.side
end
U.content = Instance.new("Frame")
U.content.BackgroundTransparency = 1
U.content.Position = UDim2.fromOffset(100, 4)
U.content.Size = UDim2.new(1, -104, 1, -8)
U.content.Parent = U.body

local function selectTab(name)
	for n, pg in pairs(U.pages) do
		local on = (n == name)
		pg.Visible = on
		U.tabs[n].btn.BackgroundColor3 = on and C_BG3 or C_BG2
		U.tabs[n].btn.TextColor3 = on and C_TXT or C_DIM
		U.tabs[n].bar.Visible = on
	end
end

local function newTab(name)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 30)
	btn.BackgroundColor3 = C_BG2
	btn.BorderSizePixel = 0
	btn.Text = name
	btn.TextColor3 = C_DIM
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Parent = U.side
	corner(btn, 6)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 0.6, 0)
	bar.Position = UDim2.new(0, 2, 0.2, 0)
	bar.BorderSizePixel = 0
	bar.Visible = false
	bar.Parent = btn
	acc(bar, "BackgroundColor3")
	corner(bar, 2)
	U.tabs[name] = { btn = btn, bar = bar }

	local pg = Instance.new("ScrollingFrame")
	pg.Size = UDim2.fromScale(1, 1)
	pg.BackgroundTransparency = 1
	pg.BorderSizePixel = 0
	pg.ScrollBarThickness = 3
	pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pg.CanvasSize = UDim2.new()
	pg.Visible = false
	pg.Parent = U.content
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 5)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = pg
	U.pages[name] = pg
	U.cur = pg
	track(btn.MouseButton1Click:Connect(function() selectTab(name) end))
	return pg
end

local function newRow(h)
	U.order = U.order + 1
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, -6, 0, h)
	r.BackgroundColor3 = C_BG2
	r.BorderSizePixel = 0
	r.LayoutOrder = U.order
	r.Parent = U.cur
	corner(r, 6)
	return r
end

local function Section(text)
	U.order = U.order + 1
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -6, 0, 22)
	f.BackgroundTransparency = 1
	f.LayoutOrder = U.order
	f.Parent = U.cur
	acc(lbl(f, string.upper(text), UDim2.fromOffset(2, 0), UDim2.new(1, -4, 1, -2), accentColor, Enum.Font.GothamBlack, 11), "TextColor3")
	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.new(0, 0, 1, -1)
	line.BackgroundColor3 = C_BG3
	line.BorderSizePixel = 0
	line.Parent = f
end

local function Toggle(text, tbl, key, cb)
	local r = newRow(30)
	lbl(r, text, UDim2.fromOffset(10, 0), UDim2.new(1, -60, 1, 0), C_TXT, Enum.Font.GothamMedium, 12)
	local sw = Instance.new("Frame")
	sw.AnchorPoint = Vector2.new(1, 0.5)
	sw.Position = UDim2.new(1, -10, 0.5, 0)
	sw.Size = UDim2.fromOffset(38, 18)
	sw.BorderSizePixel = 0
	sw.Parent = r
	corner(sw, 9)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = sw
	corner(knob, 7)
	local function visual(animate)
		local on = tbl[key] and true or false
		local target = on and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
		sw.BackgroundColor3 = on and accentColor or Color3.fromRGB(58, 58, 74)
		if animate then
			TweenService:Create(knob, TweenInfo.new(0.12), { Position = target }):Play()
		else
			knob.Position = target
		end
	end
	visual(false)
	accFn(function(col) if tbl[key] then sw.BackgroundColor3 = col end end)
	refreshers[#refreshers + 1] = function() visual(false) end
	local b = Instance.new("TextButton")
	b.BackgroundTransparency = 1
	b.Size = UDim2.fromScale(1, 1)
	b.Text = ""
	b.Parent = r
	track(b.MouseButton1Click:Connect(function()
		tbl[key] = not tbl[key]
		visual(true)
		if cb then cb(tbl[key]) end
	end))
end

local function Cycle(text, options, tbl, key, cb)
	local r = newRow(30)
	lbl(r, text, UDim2.fromOffset(10, 0), UDim2.new(1, -142, 1, 0), C_TXT, Enum.Font.GothamMedium, 12)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, -8, 0.5, 0)
	b.Size = UDim2.fromOffset(124, 22)
	b.BackgroundColor3 = C_BG3
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.Parent = r
	corner(b, 5)
	acc(b, "TextColor3")
	local function refresh() b.Text = tostring(tbl[key]) end
	refresh()
	refreshers[#refreshers + 1] = refresh
	track(b.MouseButton1Click:Connect(function()
		local idx = 0
		for i, v in ipairs(options) do if v == tbl[key] then idx = i end end
		tbl[key] = options[idx % #options + 1]
		refresh()
		if cb then cb(tbl[key]) end
	end))
end

local function Slider(text, min, max, step, tbl, key, cb)
	local page = U.cur
	local r = newRow(44)
	local nameL = lbl(r, text, UDim2.fromOffset(10, 2), UDim2.new(1, -80, 0, 18), C_TXT, Enum.Font.GothamMedium, 12)
	local valL = lbl(r, "", UDim2.new(1, -70, 0, 2), UDim2.fromOffset(60, 18), C_DIM, Enum.Font.GothamBold, 11, Enum.TextXAlignment.Right)
	local hit = Instance.new("Frame")
	hit.BackgroundTransparency = 1
	hit.Position = UDim2.fromOffset(10, 20)
	hit.Size = UDim2.new(1, -20, 0, 22)
	hit.Parent = r
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0, 0.5)
	bar.Position = UDim2.fromScale(0, 0.5)
	bar.Size = UDim2.new(1, 0, 0, 6)
	bar.BackgroundColor3 = Color3.fromRGB(62, 62, 80)
	bar.BorderSizePixel = 0
	bar.Parent = hit
	corner(bar, 3)
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.Parent = bar
	corner(fill, 3)
	acc(fill, "BackgroundColor3")
	local function refresh()
		local v = tbl[key]
		valL.Text = tostring(math.floor(v * 1000 + 0.5) / 1000)
		fill.Size = UDim2.new(math.clamp((v - min) / (max - min), 0, 1), 0, 1, 0)
	end
	refresh()
	refreshers[#refreshers + 1] = refresh
	local dragging = false
	local function setX(x)
		if bar.AbsoluteSize.X <= 0 then return end
		local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = math.floor((min + rel * (max - min)) / step + 0.5) * step
		v = math.clamp(math.floor(v * 1000 + 0.5) / 1000, min, max)
		tbl[key] = v
		refresh()
		if cb then cb(v) end
	end
	track(hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			page.ScrollingEnabled = false
			setX(i.Position.X)
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			setX(i.Position.X)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			page.ScrollingEnabled = true
		end
	end))
end

local function Button(text, cb, danger)
	local r = newRow(30)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromScale(1, 1)
	b.BackgroundColor3 = danger and Color3.fromRGB(150, 45, 52) or C_BG3
	b.BorderSizePixel = 0
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Parent = r
	corner(b, 6)
	if danger then b.TextColor3 = Color3.new(1, 1, 1) else acc(b, "TextColor3") end
	track(b.MouseButton1Click:Connect(cb))
end

local function TextInput(placeholder, btnText, cb)
	local r = newRow(32)
	local tb = Instance.new("TextBox")
	tb.Position = UDim2.fromOffset(8, 4)
	tb.Size = UDim2.new(1, -92, 1, -8)
	tb.BackgroundColor3 = C_BG3
	tb.BorderSizePixel = 0
	tb.PlaceholderText = placeholder
	tb.PlaceholderColor3 = C_DIM
	tb.Text = ""
	tb.TextColor3 = C_TXT
	tb.Font = Enum.Font.Gotham
	tb.TextSize = 12
	tb.ClearTextOnFocus = false
	tb.Parent = r
	corner(tb, 5)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, -8, 0.5, 0)
	b.Size = UDim2.fromOffset(70, 24)
	b.BackgroundColor3 = C_BG3
	b.BorderSizePixel = 0
	b.Text = btnText
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.Parent = r
	corner(b, 5)
	acc(b, "TextColor3")
	track(b.MouseButton1Click:Connect(function()
		local t = tb.Text
		tb.Text = ""
		if t ~= "" then cb(t) end
	end))
end

----------------------------------------------------------------------
-- PESTANAS
----------------------------------------------------------------------
local A, S, T, HB, E, Rd, M = Config.Aim, Config.Silent, Config.Trigger, Config.Hitbox, Config.ESP, Config.Radar, Config.Misc
local PARTS = { "Head", "Torso", "HumanoidRootPart", "Auto" }

newTab("Aimbot")
Section("Aimbot de camara")
Toggle("Aimbot", A, "Enabled")
Cycle("Modo", { "Toggle", "Hold", "Always" }, A, "Mode", function() aimHeld, aimToggled, locked, curLook = false, false, nil, nil end)
Cycle("Parte", PARTS, A, "Part")
Cycle("Prioridad", { "Crosshair", "Distancia", "Vida" }, A, "Priority")
Section("FOV")
Slider("Radio FOV", 30, 600, 5, A, "FOV")
Toggle("Mostrar FOV", A, "ShowFOV")
Toggle("FOV relleno", A, "FOVFilled")
Cycle("Origen FOV", { "Center", "Mouse" }, A, "FOVOrigin")
Section("Camara")
Slider("Velocidad (1 = fijo)", 0.05, 1, 0.05, A, "Speed")
Slider("Estabilizador", 0, 1, 0.05, A, "Stabilize")
Toggle("Fijar objetivo", A, "Sticky")
Slider("Prediccion (s)", 0, 0.3, 0.01, A, "Prediction")
Section("Filtros")
Toggle("Team check", A, "TeamCheck")
Toggle("Friends check", A, "FriendCheck")
Toggle("Wall check", A, "WallCheck")
Toggle("Ignorar ForceField", A, "IgnoreFF")
Slider("Distancia max", 50, 3000, 50, A, "MaxDist")
Section("Lista blanca")
TextInput("Nombre o display", "Agregar", function(t)
	WL[t:lower()] = true
	notify("Protegido: " .. t)
end)
Button("Limpiar lista blanca", function() WL = {} notify("Lista blanca vacia") end)

newTab("Silent")
Section("Silent Aim")
Toggle("Silent Aim", S, "Enabled", function(v) if v then installHooks() end end)
Cycle("Parte", PARTS, S, "Part")
Slider("Radio FOV", 30, 600, 5, S, "FOV")
Toggle("Mostrar FOV", S, "ShowFOV")
Cycle("Origen FOV", { "Center", "Mouse" }, S, "FOVOrigin")
Slider("Hit chance %", 1, 100, 1, S, "HitChance")
Slider("Prediccion (s)", 0, 0.3, 0.01, S, "Prediction")
Section("Metodos")
Toggle("Mouse.Hit / Target", S, "Mouse")
Toggle("Raycast", S, "Raycast")
Toggle("FindPartOnRay", S, "FindPart")
Section("Filtros")
Toggle("Team check", S, "TeamCheck")
Toggle("Friends check", S, "FriendCheck")
Toggle("Wall check", S, "WallCheck")
Toggle("Ignorar ForceField", S, "IgnoreFF")
Slider("Distancia max", 50, 3000, 50, S, "MaxDist")
Section("Triggerbot (armas Tool)")
Toggle("Triggerbot", T, "Enabled")
Slider("Retardo (ms)", 0, 500, 10, T, "Delay")
Slider("Alcance", 50, 2000, 50, T, "MaxDist")
Toggle("Team check", T, "TeamCheck")
Toggle("Friends check", T, "FriendCheck")

newTab("ESP")
Section("General")
Toggle("ESP", E, "Enabled")
Toggle("Team check", E, "TeamCheck")
Cycle("Amigos", { "Ocultar", "Color propio", "Normal" }, E, "Friends")
Slider("Distancia max", 100, 5000, 100, E, "MaxDist")
Toggle("Solo visibles (wall check)", E, "OnlyVisible")
Cycle("Modo de color", { "Visible/Oculto", "Equipo", "Vida", "Arcoiris", "Fijo" }, E, "ColorMode")
Slider("Tamano texto", 9, 20, 1, E, "TextSize")
Slider("Grosor", 1, 4, 1, E, "Thickness")
Section("Caja")
Cycle("Tipo de caja", { "Ninguna", "2D", "Esquinas", "3D" }, E, "BoxType")
Toggle("Relleno", E, "BoxFill")
Slider("Opacidad relleno", 0.05, 0.8, 0.05, E, "FillAlpha")
Section("Informacion")
Toggle("Nombre", E, "Name")
Cycle("Tipo de nombre", { "Display", "Usuario" }, E, "NameType")
Toggle("Distancia", E, "Distance")
Toggle("Barra de vida", E, "Health")
Toggle("Vida en numero", E, "HealthText")
Toggle("Arma en mano", E, "Tool")
Section("Extras")
Toggle("Tracers", E, "Tracer")
Cycle("Origen tracer", { "Abajo", "Centro", "Arriba", "Mouse" }, E, "TracerFrom")
Toggle("Skeleton", E, "Skeleton")
Toggle("Punto en cabeza", E, "HeadDot")
Toggle("Linea de mirada", E, "LookLine")
Toggle("Flechas fuera de pantalla", E, "Arrows")
Section("Chams")
Toggle("Chams", E, "Chams")
Toggle("Ver a traves de paredes", E, "ChamsThrough")
Slider("Relleno chams", 0, 1, 0.05, E, "ChamsFill")
Section("Colores")
Cycle("Color enemigo", PALNAMES, E, "EnemyColor")
Cycle("Color visible", PALNAMES, E, "VisibleColor")
Cycle("Color amigo", PALNAMES, E, "FriendColor")
Section("Radar")
Toggle("Radar", Rd, "Enabled")
Slider("Tamano radar", 80, 240, 10, Rd, "Size")
Slider("Rango radar", 30, 600, 10, Rd, "Range")

newTab("Hitbox")
Section("Hitbox (cliente)")
Toggle("Hitbox", HB, "Enabled", function(v) if not v then restoreAllHB() end end)
Cycle("Parte", { "HumanoidRootPart", "Head" }, HB, "Part", function() restoreAllHB() end)
Slider("Tamano", 2, 30, 1, HB, "Size")
Slider("Transparencia", 0, 1, 0.05, HB, "Transparency")
Toggle("Team check", HB, "TeamCheck", function() restoreAllHB() end)
Toggle("Friends check", HB, "FriendCheck", function() restoreAllHB() end)

newTab("Extras")
Section("Pantalla")
Toggle("FOV de camara", M, "CamFOV")
Slider("Valor FOV camara", 40, 120, 1, M, "CamFOVValue")
Toggle("Mira (crosshair)", M, "Crosshair")
Toggle("Info del objetivo", M, "TargetHUD")
Toggle("Marca de agua + FPS", M, "Watermark")

local unload

newTab("Ajustes")
Section("Apariencia")
Cycle("Tema", THEME_ORDER, Config.UI, "Theme", function(n) applyAccent(themeColor(n)) end)
Slider("Escala UI", 0.6, 1.4, 0.05, Config.UI, "Scale", function(v) U.scale.Scale = v end)
Toggle("Mover botones AIM/MENU", U, "moveMode")
Section("Config")
Button("Guardar config", saveConfig)
Button("Cargar config", function() loadConfig() U.scale.Scale = Config.UI.Scale end)
Section("Sistema")
Button("Descargar script (panic)", function() unload() end, true)
lbl(newRow(26), BRAND .. DOT .. "discord.gg/tpdsgc", UDim2.fromOffset(10, 0), UDim2.new(1, -20, 1, 0), C_DIM, Enum.Font.GothamMedium, 11)

selectTab("Aimbot")
U.scale.Scale = Config.UI.Scale

----------------------------------------------------------------------
-- BOTONES FLOTANTES
----------------------------------------------------------------------
local function floatBtn(text, size, pos, anchor, rad)
	local b = Instance.new("TextButton")
	b.Size = size
	b.AnchorPoint = anchor
	b.Position = pos
	b.BackgroundColor3 = Color3.fromRGB(34, 34, 46)
	b.BackgroundTransparency = 0.12
	b.BorderSizePixel = 0
	b.TextColor3 = C_TXT
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Text = text
	b.Visible = false
	b.Parent = Gui
	corner(b, rad)
	local st = Instance.new("UIStroke")
	st.Thickness = 1.5
	st.Parent = b
	acc(st, "Color")
	return b
end

local function bindBtn(btn, onDown, onUp)
	local dragging, pressed, dStart, bStart = false, false, nil, nil
	track(btn.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if U.moveMode then
			dragging, dStart, bStart = true, i.Position, btn.Position
		else
			pressed = true
			if onDown then onDown() end
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dStart
			btn.Position = UDim2.new(bStart.X.Scale, bStart.X.Offset + d.X, bStart.Y.Scale, bStart.Y.Offset + d.Y)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		dragging = false
		if pressed then
			pressed = false
			if onUp then onUp() end
		end
	end))
end

U.aimBtn = floatBtn("AIM", UDim2.fromOffset(64, 64), UDim2.new(1, -16, 0.5, 0), Vector2.new(1, 0.5), 32)
U.menuBtn = floatBtn("MENU", UDim2.fromOffset(58, 28), UDim2.new(1, -19, 0.5, -52), Vector2.new(1, 0.5), 8)
bindBtn(U.aimBtn, function() pressAim(true) end, function() pressAim(false) end)
bindBtn(U.menuBtn, function() U.win.Visible = not U.win.Visible end, nil)

track(UIS.InputBegan:Connect(function(i, gp)
	if i.UserInputType == Enum.UserInputType.MouseButton2 then
		pressAim(true)
	elseif not gp and i.KeyCode == Enum.KeyCode.RightShift then
		U.win.Visible = not U.win.Visible
	elseif not gp and i.KeyCode == Enum.KeyCode.End then
		unload()
	end
end))
track(UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton2 then pressAim(false) end
end))

----------------------------------------------------------------------
-- LOOP PRINCIPAL
----------------------------------------------------------------------
local bindName = "TPD_" .. rname()
local lastRb = 0
RunService:BindToRenderStep(bindName, Enum.RenderPriority.Last.Value, function(dt)
	if not alive then return end
	local c = cam()
	if not c then return end
	local center = getCenter(Config.Aim.FOVOrigin, c)
	safe("aimbot", aimStep, dt, c, center)
	safe("silent", silentUpdate, c)
	safe("trigger", triggerStep, c)
	safe("esp", espStep, c)
	safe("radar", radarStep, c)
	safe("hud", hudStep, dt, c, center)
	local on = isAimActive()
	U.aimBtn.BackgroundColor3 = on and Color3.fromRGB(40, 140, 80) or Color3.fromRGB(34, 34, 46)
	U.aimBtn.Text = on and (locked and "LOCK" or "AIM\nON") or "AIM\nOFF"
	if Config.UI.Theme == "Arcoiris" then
		local now = os.clock()
		if now - lastRb > 0.07 then
			lastRb = now
			applyAccent(themeColor("Arcoiris"))
		end
	end
end)
track(RunService.Heartbeat:Connect(function()
	if alive then safe("hitbox", hitboxStep) end
end))

----------------------------------------------------------------------
-- DESCARGA LIMPIA
----------------------------------------------------------------------
unload = function()
	if not alive then return end
	alive = false
	pcall(function() RunService:UnbindFromRenderStep(bindName) end)
	for _, cn in ipairs(conns) do pcall(function() cn:Disconnect() end) end
	for p in pairs(ESPObjs) do destroyESP(p) end
	restoreAllHB()
	pcall(function()
		local c = cam()
		if c and H.origFOV then c.FieldOfView = H.origFOV end
	end)
	pcall(function() Gui:Destroy() end)
	genv.__TPD_UNLOAD = nil
end
genv.__TPD_UNLOAD = unload

----------------------------------------------------------------------
-- SPLASH
----------------------------------------------------------------------
local function runSplash()
	local sp = Instance.new("Frame")
	sp.Size = UDim2.fromScale(1, 1)
	sp.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
	sp.BorderSizePixel = 0
	sp.Active = true
	sp.ZIndex = 50
	sp.Parent = Gui

	local logo, cells = buildLogo(sp, 7)
	logo.AnchorPoint = Vector2.new(0.5, 0.5)
	logo.Position = UDim2.new(0.5, 0, 0.5, -62)
	for _, cl in ipairs(cells) do cl[1].BackgroundTransparency = 1 end

	local title = lbl(sp, "", UDim2.new(0.5, -200, 0.5, 20), UDim2.fromOffset(400, 34), accentColor, Enum.Font.GothamBlack, 28, Enum.TextXAlignment.Center)
	acc(title, "TextColor3")
	local sub = lbl(sp, "Aimbot" .. DOT .. "Silent Aim" .. DOT .. "ESP", UDim2.new(0.5, -200, 0.5, 56), UDim2.fromOffset(400, 18), C_DIM, Enum.Font.GothamMedium, 12, Enum.TextXAlignment.Center)
	sub.TextTransparency = 1
	local status = lbl(sp, "", UDim2.new(0.5, -200, 0.5, 96), UDim2.fromOffset(400, 16), C_DIM, Enum.Font.Gotham, 11, Enum.TextXAlignment.Center)

	local barBg = Instance.new("Frame")
	barBg.AnchorPoint = Vector2.new(0.5, 0)
	barBg.Position = UDim2.new(0.5, 0, 0.5, 78)
	barBg.Size = UDim2.fromOffset(260, 6)
	barBg.BackgroundColor3 = C_BG3
	barBg.BorderSizePixel = 0
	barBg.Parent = sp
	corner(barBg, 3)
	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg
	corner(barFill, 3)
	acc(barFill, "BackgroundColor3")

	local rows = #DINO
	for r = 1, rows do
		for _, cl in ipairs(cells) do
			if cl[2] == r then
				TweenService:Create(cl[1], TweenInfo.new(0.18), { BackgroundTransparency = 0 }):Play()
			end
		end
		task.wait(0.05)
	end
	local n = utf8.len(BRAND)
	for i = 1, n do
		title.Text = BRAND:sub(1, (utf8.offset(BRAND, i + 1) or (#BRAND + 1)) - 1)
		task.wait(0.045)
	end
	TweenService:Create(sub, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
	local steps = {
		{ "Cargando nucleo", 0.25 }, { "Aimbot de camara", 0.5 }, { "Silent aim + hooks", 0.7 },
		{ "ESP y radar", 0.9 }, { "Listo", 1 },
	}
	for _, st in ipairs(steps) do
		if not alive then return end
		status.Text = st[1]
		TweenService:Create(barFill, TweenInfo.new(0.3), { Size = UDim2.fromScale(st[2], 1) }):Play()
		task.wait(0.36)
	end
	task.wait(0.25)
	for _, d in ipairs(sp:GetDescendants()) do
		pcall(function()
			if d:IsA("Frame") then
				TweenService:Create(d, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
			elseif d:IsA("TextLabel") then
				TweenService:Create(d, TweenInfo.new(0.45), { TextTransparency = 1 }):Play()
			end
		end)
	end
	TweenService:Create(sp, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
	task.wait(0.5)
	pcall(function() sp:Destroy() end)
end

task.spawn(function()
	pcall(runSplash)
	if not alive then return end
	U.win.Visible = true
	U.aimBtn.Visible = true
	U.menuBtn.Visible = true
	notify("Bienvenido a " .. BRAND)
	if not hasDrawing then notify("Sin Drawing: ESP solo con Chams y Radar", Color3.fromRGB(255, 180, 60)) end
end)
