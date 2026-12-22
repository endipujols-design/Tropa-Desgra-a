--[[
	H4 FPS Boost  -  optimizador de rendimiento universal (solo cliente)
	Requiere un ejecutor. Funciones opcionales que usa si existen:
	setfpscap, sethiddenproperty, gethui, queue_on_teleport, readfile/isfile.

	USO
	  A) Guarda este archivo en la carpeta "workspace" del ejecutor como H4_FPSBoost.lua
	     y ejecuta:  loadstring(readfile("H4_FPSBoost.lua"))()
	  B) O ponlo en la carpeta "autoexec": se ejecuta solo en CADA experiencia que abras.

	PERSISTENCIA ENTRE EXPERIENCIAS
	  Al teletransportarte a otra experiencia, el script se re-encola con queue_on_teleport
	  (usa PersistFile si existe en workspace, o LoaderUrl). Si entras a otra experiencia
	  saliendo manualmente, solo vuelve a correr si esta en autoexec.
]]

local Cfg = {
	FpsCap = 120,                 -- tope de FPS (setfpscap). 0 = sin tope (depende del ejecutor)
	Stage2 = "auto",              -- "auto" = sube a agresivo si los FPS siguen bajos; true = siempre; false = nunca
	AutoBelowFps = 50,            -- "auto": FPS por debajo de este valor...
	AutoAfterSeconds = 8,         -- ...durante estos segundos activan la etapa agresiva
	SliceSeconds = 0.004,         -- presupuesto por frame al procesar el mapa (evita congelar el juego)
	DisableHighlights = true,     -- apaga objetos Highlight (son caros)
	PauseRenderWhenUnfocused = true, -- apaga el render 3D si la ventana de Roblox no tiene foco
	ShowCounter = true,
	CounterToggleKey = Enum.KeyCode.End,
	PersistFile = "H4_FPSBoost.lua",  -- archivo en workspace del ejecutor que se re-ejecuta tras teletransportar
	LoaderUrl = "",                   -- alternativa: URL raw del script (si PersistFile no existe)
}

local env = (getgenv and getgenv()) or _G

-- Si ya habia una instancia corriendo en esta VM, la reemplazamos.
local previous = env.__H4FpsBoost
if type(previous) == "table" and type(previous.Stop) == "function" then
	pcall(previous.Stop)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

if not game:IsLoaded() then
	game.Loaded:Wait()
end
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait()
	LocalPlayer = Players.LocalPlayer
end

local sethidden = sethiddenproperty or set_hidden_property or set_hidden_prop
local queueTeleport = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
local setCap = setfpscap or (syn and syn.setfpscap)

local running = true
local connections = {}
local gui = nil

local function track(conn)
	connections[#connections + 1] = conn
	return conn
end

env.__H4FpsBoost = {
	Stop = function()
		running = false
		for _, c in ipairs(connections) do
			pcall(function() c:Disconnect() end)
		end
		if gui then
			pcall(function() gui:Destroy() end)
		end
		pcall(function() RunService:Set3dRenderingEnabled(true) end)
	end,
}

---------------------------------------------------------------------------
-- Ajustes globales del cliente
---------------------------------------------------------------------------
local function applyGlobalSettings()
	pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
	pcall(function() settings().Physics.AllowSleep = true end)
	if setCap then
		pcall(setCap, Cfg.FpsCap)
	end
end

local function optimizeLightingAndTerrain()
	pcall(function() Lighting.GlobalShadows = false end)
	pcall(function() Lighting.ShadowSoftness = 0 end)
	pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)
	pcall(function() Lighting.EnvironmentSpecularScale = 0 end)
	if sethidden then
		pcall(sethidden, Lighting, "Technology", Enum.Technology.Compatibility)
	end
	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		pcall(function() terrain.WaterWaveSize = 0 end)
		pcall(function() terrain.WaterWaveSpeed = 0 end)
		pcall(function() terrain.WaterReflectance = 0 end)
		if sethidden then
			pcall(sethidden, terrain, "Decoration", false)
		end
	end
end

---------------------------------------------------------------------------
-- Optimizacion por instancia
---------------------------------------------------------------------------
local DISABLE = {
	ParticleEmitter = true, Trail = true, Beam = true,
	Smoke = true, Fire = true, Sparkles = true,
	PointLight = true, SpotLight = true, SurfaceLight = true,
	BloomEffect = true, BlurEffect = true, DepthOfFieldEffect = true, SunRaysEffect = true,
	Clouds = true,
}
if Cfg.DisableHighlights then
	DISABLE.Highlight = true
end

local stage = (Cfg.Stage2 == true) and 2 or 1

local function inCharacter(inst)
	local model = inst:FindFirstAncestorOfClass("Model")
	return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function handle(inst)
	local className = inst.ClassName

	if DISABLE[className] then
		inst.Enabled = false
		return
	end
	if className == "Atmosphere" then
		inst.Density = 0
		inst.Haze = 0
		inst.Glare = 0
		return
	end
	if className == "Explosion" then
		inst.Visible = false
		return
	end

	if inst:IsA("BasePart") then
		if inst:IsA("Terrain") then
			return
		end
		inst.CastShadow = false
		inst.Reflectance = 0
		local m = inst.Material
		if m ~= Enum.Material.Neon and m ~= Enum.Material.ForceField and m ~= Enum.Material.SmoothPlastic then
			inst.Material = Enum.Material.SmoothPlastic
		end
		if className == "MeshPart" then
			inst.RenderFidelity = Enum.RenderFidelity.Performance
		end
		return
	end

	if stage >= 2 then
		if className == "Decal" or className == "Texture" then
			if not inCharacter(inst) then
				inst:Destroy()
			end
		elseif className == "SurfaceAppearance" then
			inst:Destroy()
		elseif className == "Accessory" then
			local model = inst.Parent
			if model and model ~= LocalPlayer.Character and model:FindFirstChildOfClass("Humanoid") then
				inst:Destroy()
			end
		end
	end
end

local function runPass(list)
	local t0 = os.clock()
	for i = 1, #list do
		if not running then
			return
		end
		pcall(handle, list[i])
		if os.clock() - t0 > Cfg.SliceSeconds then
			RunService.Heartbeat:Wait()
			t0 = os.clock()
		end
	end
end

local function fullPass()
	runPass(Workspace:GetDescendants())
	runPass(Lighting:GetDescendants())
end

-- Cola para instancias nuevas (streaming, spawns, efectos creados en juego)
local queue = {}
local qHead, qTail = 1, 0
local function onAdded(inst)
	qTail += 1
	queue[qTail] = inst
end
track(Workspace.DescendantAdded:Connect(onAdded))
track(Lighting.DescendantAdded:Connect(onAdded))
track(RunService.Heartbeat:Connect(function()
	if qHead > qTail then
		return
	end
	local t0 = os.clock()
	while qHead <= qTail do
		local inst = queue[qHead]
		queue[qHead] = nil
		qHead += 1
		pcall(handle, inst)
		if os.clock() - t0 > 0.002 then
			break
		end
	end
	if qHead > qTail then
		qHead, qTail = 1, 0
	end
end))

---------------------------------------------------------------------------
-- Contador de FPS
---------------------------------------------------------------------------
local label = nil

local function mountGui()
	local g = Instance.new("ScreenGui")
	g.Name = "H4FpsCounter"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 2147483647
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Enabled = Cfg.ShowCounter

	if syn and syn.protect_gui then
		pcall(syn.protect_gui, g)
	end
	local parented = false
	if gethui then
		parented = pcall(function() g.Parent = gethui() end)
	end
	if not parented then
		parented = pcall(function() g.Parent = CoreGui end)
	end
	if not parented then
		g.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end

	local l = Instance.new("TextLabel")
	l.Name = "Fps"
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0)
	l.Position = UDim2.new(0.5, 0, 0, 2)
	l.Size = UDim2.fromOffset(140, 14)
	l.Font = Enum.Font.Code
	l.TextSize = 12
	l.TextTransparency = 0.35
	l.TextStrokeTransparency = 0.7
	l.TextColor3 = Color3.fromRGB(120, 255, 140)
	l.Text = "-- FPS"
	l.Active = false
	l.Parent = g

	gui, label = g, l
end

local FPS_GOOD = Color3.fromRGB(120, 255, 140)
local FPS_MID = Color3.fromRGB(255, 210, 90)
local FPS_BAD = Color3.fromRGB(255, 100, 100)

local ready = false
local acc, frames, lowTime = 0, 0, 0

track(RunService.RenderStepped:Connect(function(dt)
	acc += dt
	frames += 1
	if acc < 0.5 then
		return
	end
	local fps = frames / acc
	if label then
		label.Text = string.format("%d FPS  %.1f ms", math.floor(fps + 0.5), 1000 / fps)
		label.TextColor3 = (fps >= 55 and FPS_GOOD) or (fps >= 30 and FPS_MID) or FPS_BAD
	end

	if ready and stage == 1 and Cfg.Stage2 == "auto" then
		if fps < Cfg.AutoBelowFps then
			lowTime += acc
		else
			lowTime = 0
		end
		if lowTime >= Cfg.AutoAfterSeconds then
			stage = 2
			task.spawn(fullPass)
		end
	end
	acc, frames = 0, 0
end))

track(UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and gui and input.KeyCode == Cfg.CounterToggleKey then
		gui.Enabled = not gui.Enabled
	end
end))

---------------------------------------------------------------------------
-- Render 3D apagado si la ventana no tiene foco
---------------------------------------------------------------------------
if Cfg.PauseRenderWhenUnfocused then
	track(UserInputService.WindowFocusReleased:Connect(function()
		pcall(function() RunService:Set3dRenderingEnabled(false) end)
	end))
	track(UserInputService.WindowFocused:Connect(function()
		pcall(function() RunService:Set3dRenderingEnabled(true) end)
	end))
end

---------------------------------------------------------------------------
-- Persistencia entre experiencias (teletransporte)
---------------------------------------------------------------------------
local queued = false
local function installPersistence()
	if not queueTeleport then
		warn("[H4 FPS] Este ejecutor no tiene queue_on_teleport: usa la carpeta autoexec para que persista.")
		return
	end
	track(LocalPlayer.OnTeleport:Connect(function(teleportState)
		if teleportState ~= Enum.TeleportState.Started or queued then
			return
		end
		local src = nil
		if isfile and readfile and isfile(Cfg.PersistFile) then
			src = 'loadstring(readfile("' .. Cfg.PersistFile .. '"))()'
		elseif Cfg.LoaderUrl ~= "" then
			src = 'loadstring(game:HttpGet("' .. Cfg.LoaderUrl .. '"))()'
		end
		if src then
			queued = true
			pcall(queueTeleport, src)
		else
			warn("[H4 FPS] No hay PersistFile en workspace ni LoaderUrl: no se puede re-encolar.")
		end
	end))
end

---------------------------------------------------------------------------
-- Arranque
---------------------------------------------------------------------------
applyGlobalSettings()
optimizeLightingAndTerrain()
mountGui()
installPersistence()

task.spawn(function()
	fullPass()
	ready = true
end)
