--[[
	FLUORITE  |  Roblox edition  |  v4

	Abrir el menu: 5 toques seguidos con UN dedo.  PC: 5 clics seguidos o RightShift.
	Uso: LocalScript (StarterPlayerScripts) o ejecutarlo como script local / en un ejecutor.

	QUE HACE (todo del lado del cliente):
	  Aimbot   : aimbot (mueve la camara) o SILENT AIM (redirige el disparo; activar uno desactiva el otro),
	             FOV, suavizado, prioridad, hitbox, visible check, equipo, derribado, forcefield, prediccion,
	             y expansor de hitbox.
	  Visuals  : ESP con presets y muchos estilos (caja 2D / esquinas / redondeada / 3D, relleno, barra de vida,
	             nombre y username por separado, esqueleto, lineas, flechas fuera de pantalla, chams, modos de color),
	             radar, crosshair, FOV de camara, fullbright, sin niebla, sin sombras.
	  Misc     : velocidad, salto, salto infinito, noclip, fly, god mode (cliente), anti AFK, teleport, respawn,
	             no recoil, no spread, municion infinita, rapid fire, recarga instantanea.
	  Settings : color, opacidad, escala, watermark con FPS, configs guardables, unload.

	LIMITES (no se pueden quitar desde un script de cliente):
	  - Silent aim necesita un ejecutor con hookmetamethod, y solo sirve en juegos que calculan el disparo en el
	    cliente con Mouse.Hit/Target/UnitRay, Raycast/FindPartOnRay o ViewportPointToRay/ScreenPointToRay.
	  - Las modificaciones de arma en modo AUTO buscan campos por nombre (Recoil, Spread, Ammo...) en las tablas de
	    configuracion del arma (getgc / getloadedmodules) y en los valores y atributos del Tool. Si el juego usa
	    otros nombres o valida en el servidor, no hacen nada: ahi se rellena ADAPTERS (precede siempre al modo AUTO).
	  - El expansor de hitbox solo sirve si el juego decide los impactos en el cliente.
	  - Si el servidor valida velocidad, posicion o vida, los cambios de Misc pueden ser revertidos.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local okVU, VirtualUser = pcall(function()
	return game:GetService("VirtualUser")
end)
if not okVU then
	VirtualUser = nil
end

local LocalPlayer = Players.LocalPlayer

-- Funciones que solo existen en algunos ejecutores (en Roblox normal son nil y lo que las usa queda marcado)
local EX = {
	hookmetamethod = hookmetamethod,
	getnamecallmethod = getnamecallmethod,
	setnamecallmethod = setnamecallmethod,
	checkcaller = checkcaller,
	newcclosure = newcclosure,
	getgc = getgc,
	getloadedmodules = getloadedmodules,
	setreadonly = setreadonly,
	getgenv = getgenv,
}

--------------------------------------------------------------------------
-- CONFIG / ADAPTERS / TEMA
--------------------------------------------------------------------------
local CONFIG = {
	TapsToOpen = 5,
	TapWindow = 0.6, -- segundos maximos entre un toque y el siguiente
	TapRadius = 90, -- pixeles maximos entre toques consecutivos
	MaxTapDuration = 0.35, -- un toque largo (mantener) no cuenta
	MaxTapTravel = 40, -- un arrastre no cuenta como toque
	AllowMouseTestTaps = true,
	ToggleKey = Enum.KeyCode.RightShift, -- PC; pon nil para desactivarlo
	WindowWidth = 660,
	WindowHeight = 390,
	SidebarWidth = 96,
	HeaderHeight = 66,
	StudToMeter = 0.28, -- 1 stud = 0.28 m (solo para mostrar y para los sliders)
	ConfigFolder = "Fluorite",
	SilentMinRay = 60, -- un Raycast mas corto que esto (studs) no se redirige: suelo, paredes, etc.
	SilentMaxOrigin = 30, -- el origen del rayo debe estar a menos de esto de la camara o de tu personaje
	WeaponScanYield = 4000, -- tablas por tramo al escanear getgc (para no congelar el juego)
}

--[[
	ADAPTERS: codigo especifico de UN juego. Cada funcion recibe (enabled: boolean).
	Se rellenan asi (la forma, no datos de ningun juego real):
	    ADAPTERS.InfiniteAmmo = function(enabled) ... end
	Para encontrar lo que hay que tocar: mira el Tool equipado en el explorador
	(Dex / Studio), sus Attributes, sus ModuleScripts y los RemoteEvents que usa.

	Claves aceptadas:
	    NoRecoil, NoSpread, InfiniteAmmo, RapidFire, InstantReload
	    IsKnocked = function(character, humanoid) -> boolean   (opcional)
]]
local ADAPTERS = {}

--[[
	WEAPON_RULES: nombres de campo que el modo AUTO busca (en minusculas y sin _ ni espacios).
	Son nombres comunes, NO datos de ningun juego concreto. Si tu juego usa otros, anadelos aqui;
	para algo preciso usa ADAPTERS (un adapter definido siempre gana al modo AUTO).
]]
local WEAPON_RULES = {
	dynamics = { "recover", "reset", "decay", "return", "restore", "settle", "damp", "smooth", "time", "duration", "speed", "rate", "delay", "cooldown" },
	spread = { "spread", "inaccura", "deviation" },
	fireRate = { "firerate", "rateoffire", "rpm", "shotspersecond" },
	fireDelay = { "delay", "cooldown", "interval", "timebetween", "firetime", "shoottime" },
	fireWho = { "fire", "shoot", "shot", "attack", "bullet", "gun", "trigger", "burst" },
	fireNot = { "reload", "equip", "recoil", "spread", "anim" },
	reloadNeed = { "time", "delay", "duration", "length", "cooldown" },
	reloadNot = { "speed", "rate", "multiplier", "mult" },
	ammoCurrent = { "clip", "currentclip", "clipammo", "mag", "currentmag", "magammo", "magazine", "currentmagazine", "bulletsleft", "ammoinclip", "ammoinmag", "ammoleft", "remainingammo", "loadedammo", "roundsleft" },
	ammoReserve = { "reserve", "reserveammo", "storedammo", "totalammo", "spareammo", "ammoreserve", "stored", "backupammo", "extraammo" },
	ammoMax = { "maxammo", "maxclip", "clipsize", "magsize", "magazinesize", "maxmagazine", "maxmag", "ammocapacity", "magcapacity", "maxrounds", "ammomax", "clipmax", "magmax" },
	ammoResWords = { "reserve", "stored", "spare", "total", "backup", "extra" },
	ammoNot = { "type", "percent", "pershot", "perfire", "perbullet", "cost", "used", "pickup", "drop", "give", "spawn", "display", "text", "gui", "label", "name", "icon", "image", "sound", "damage", "kind", "ammoid" },
	extra = { "damage", "headshot", "bulletspeed", "range", "firemode", "automatic", "semiauto", "pellets", "penetration", "muzzle", "adsspeed", "equiptime", "zoom", "weaponname" },
}

local ACCENTS = {
	Orange = Color3.fromRGB(232, 104, 36),
	Violet = Color3.fromRGB(150, 98, 255),
	Green = Color3.fromRGB(52, 220, 160),
	Cyan = Color3.fromRGB(40, 210, 245),
	Pink = Color3.fromRGB(255, 110, 190),
	Red = Color3.fromRGB(255, 85, 100),
}
local ACCENT_NAMES = { "Orange", "Violet", "Green", "Cyan", "Pink", "Red" }

-- Colores medidos de la captura del Fluorite original (fondo azul casi negro, acento naranja)
local THEME = {
	bg = Color3.fromRGB(11, 14, 21),
	sidebar = Color3.fromRGB(8, 10, 16),
	field = Color3.fromRGB(25, 32, 40),
	box = Color3.fromRGB(29, 32, 39),
	border = Color3.fromRGB(38, 45, 57),
	text = Color3.fromRGB(232, 234, 240),
	sub = Color3.fromRGB(150, 158, 172),
	dim = Color3.fromRGB(104, 112, 126),
	danger = Color3.fromRGB(255, 85, 100),
	good = Color3.fromRGB(80, 230, 140),
	accent = ACCENTS.Orange,
}

local NAMED_COLORS = {
	White = Color3.fromRGB(245, 245, 245),
	Red = Color3.fromRGB(255, 85, 100),
	Green = Color3.fromRGB(80, 230, 140),
	Cyan = Color3.fromRGB(40, 210, 245),
	Yellow = Color3.fromRGB(255, 220, 80),
	Orange = Color3.fromRGB(255, 150, 60),
	Pink = Color3.fromRGB(255, 110, 190),
	Purple = Color3.fromRGB(170, 110, 255),
	Blue = Color3.fromRGB(80, 140, 255),
	Dark = Color3.fromRGB(40, 44, 54),
}
local function namedColor(name)
	if name == "Accent" or not NAMED_COLORS[name] then
		return THEME.accent
	end
	return NAMED_COLORS[name]
end

--------------------------------------------------------------------------
-- UTILIDADES
--------------------------------------------------------------------------
local function tween(obj, t, props, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function create(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	-- Roblox crea todo GuiObject con un borde de 1px: aqui se quita salvo que se pida lo contrario
	if props.BorderSizePixel == nil and inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
	end
	if children then
		for _, c in ipairs(children) do
			c.Parent = inst
		end
	end
	if props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function corner(r)
	return create("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function cornerFull()
	return create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

-- Border: en TextLabel/TextButton el modo por defecto dibujaria el contorno del TEXTO, no del recuadro
local function stroke(color, thickness, transparency)
	return create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function nextOrder(page)
	local n = (page:GetAttribute("n") or 0) + 1
	page:SetAttribute("n", n)
	return n
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- Registro de colores de acento (para cambiar el color del menu en vivo)
local accentCallbacks = {}
local function onAccent(fn)
	accentCallbacks[#accentCallbacks + 1] = fn
	fn(THEME.accent)
end
local function setAccent(c)
	THEME.accent = c
	for _, fn in ipairs(accentCallbacks) do
		fn(c)
	end
end

local function viewportSize()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local warned = {}
local function guarded(name, fn)
	return function(...)
		local ok, err = pcall(fn, ...)
		if not ok and not warned[name] then
			warned[name] = true
			warn("[Fluorite] " .. name .. ": " .. tostring(err))
		end
	end
end

--------------------------------------------------------------------------
-- ESTADO
--------------------------------------------------------------------------
local S = {} -- valor actual de cada opcion, por id
local Controls = {} -- [id] = { set, get, reset }
local menuOpen = false
local openToken = 0
local userScale = 1
local unloaded = false
local restoreAll = nil -- se asigna mas abajo
local UI = { loading = false, applyingPreset = false } -- bandera mientras se carga una config / se aplica un preset

--------------------------------------------------------------------------
-- GUI RAIZ
--------------------------------------------------------------------------
local function getGuiParent()
	local ok, ui = pcall(function()
		return gethui and gethui()
	end)
	if ok and ui then
		return ui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
for _, container in ipairs({ guiParent, LocalPlayer:FindFirstChild("PlayerGui") }) do
	for _, name in ipairs({ "FluoriteUI", "FluoriteVisualUI" }) do
		local old = container:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
end
do
	local oldHl = workspace:FindFirstChild("FluoriteHighlights")
	if oldHl then
		oldHl:Destroy()
	end
end

local conns = {}
local function track(c)
	conns[#conns + 1] = c
	return c
end

local function bindStep(name, priority, fn)
	pcall(function()
		RunService:UnbindFromRenderStep(name)
	end)
	RunService:BindToRenderStep(name, priority, fn)
	conns[#conns + 1] = {
		Disconnect = function()
			pcall(function()
				RunService:UnbindFromRenderStep(name)
			end)
		end,
	}
end

local gui = create("ScreenGui", {
	Name = "FluoriteUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = guiParent,
})
gui.Destroying:Connect(function()
	unloaded = true
	if restoreAll then
		pcall(restoreAll)
	end
	for _, c in ipairs(conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
end)

--------------------------------------------------------------------------
-- TOAST
--------------------------------------------------------------------------
local currentToast = nil
local function toast(text, force)
	if S.notif == false and not force then
		return
	end
	if currentToast then
		currentToast:Destroy()
	end
	local t = create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -44),
		Size = UDim2.fromOffset(320, 34),
		BackgroundColor3 = THEME.field,
		TextColor3 = THEME.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		Text = text,
		ZIndex = 50,
		Parent = gui,
	}, { corner(10), stroke(THEME.accent, 1.2, 0.35) })
	currentToast = t
	tween(t, 0.35, { Position = UDim2.new(0.5, 0, 0, 16) }, Enum.EasingStyle.Back)
	task.delay(2.4, function()
		if t.Parent then
			tween(t, 0.3, { Position = UDim2.new(0.5, 0, 0, -44) }).Completed:Connect(function()
				t:Destroy()
			end)
		end
	end)
end

--------------------------------------------------------------------------
-- ICONOS (dibujados con Frames, no usan assets de Roblox)
--------------------------------------------------------------------------
local Icons = {}

local function iconBase(parent, size)
	local root = create("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent })
	local paints = {}
	local function reg(inst, prop)
		paints[#paints + 1] = { inst, prop }
	end
	local function paint(color, animate)
		for _, p in ipairs(paints) do
			if animate then
				tween(p[1], 0.2, { [p[2]] = color })
			else
				p[1][p[2]] = color
			end
		end
	end
	return root, reg, paint
end

local function centered(parent, cx, cy, w, h, props)
	props = props or {}
	props.AnchorPoint = Vector2.new(0.5, 0.5)
	props.Position = UDim2.fromScale(cx, cy)
	props.Size = UDim2.fromScale(w, h)
	props.Parent = parent
	return create("Frame", props)
end

function Icons.crosshair(parent, size)
	local root, reg, paint = iconBase(parent, size)
	local th = math.max(1.5, size / 11)
	local ring = centered(root, 0.5, 0.5, 0.62, 0.62, { BackgroundTransparency = 1 })
	cornerFull().Parent = ring
	local st = create("UIStroke", { Thickness = th, Parent = ring })
	reg(st, "Color")
	local len, t = 0.22, th / size
	local function tick(cx, cy, w, h)
		reg(centered(root, cx, cy, w, h, { BorderSizePixel = 0 }), "BackgroundColor3")
	end
	tick(0.5, len / 2, t, len)
	tick(0.5, 1 - len / 2, t, len)
	tick(len / 2, 0.5, len, t)
	tick(1 - len / 2, 0.5, len, t)
	local dot = centered(root, 0.5, 0.5, 0.14, 0.14, { BorderSizePixel = 0 })
	cornerFull().Parent = dot
	reg(dot, "BackgroundColor3")
	return { root = root, paint = paint }
end

function Icons.eye(parent, size)
	local root, reg, paint = iconBase(parent, size)
	local th = math.max(1.5, size / 11)
	local lens = centered(root, 0.5, 0.5, 1, 0.58, { BackgroundTransparency = 1 })
	cornerFull().Parent = lens
	reg(create("UIStroke", { Thickness = th, Parent = lens }), "Color")
	local pupil = centered(root, 0.5, 0.5, 0.3, 0.3, { BorderSizePixel = 0 })
	cornerFull().Parent = pupil
	reg(pupil, "BackgroundColor3")
	return { root = root, paint = paint }
end

function Icons.box(parent, size)
	local root, reg, paint = iconBase(parent, size)
	local th = math.max(1.5, size / 11)
	local t = th / size
	local handle = centered(root, 0.5, 0.26, 0.36, 0.26, { BackgroundTransparency = 1 })
	corner(2).Parent = handle
	reg(create("UIStroke", { Thickness = th, Parent = handle }), "Color")
	local body = centered(root, 0.5, 0.66, 0.92, 0.6, { BackgroundTransparency = 1 })
	corner(3).Parent = body
	reg(create("UIStroke", { Thickness = th, Parent = body }), "Color")
	reg(centered(root, 0.5, 0.6, 0.92, t, { BorderSizePixel = 0 }), "BackgroundColor3")
	local clasp = centered(root, 0.5, 0.6, 0.16, 0.16, { BorderSizePixel = 0 })
	corner(1).Parent = clasp
	reg(clasp, "BackgroundColor3")
	return { root = root, paint = paint }
end

function Icons.gear(parent, size)
	local root, reg, paint = iconBase(parent, size)
	local th = math.max(1.5, size / 11)
	local ring = centered(root, 0.5, 0.5, 0.52, 0.52, { BackgroundTransparency = 1 })
	cornerFull().Parent = ring
	reg(create("UIStroke", { Thickness = th * 1.15, Parent = ring }), "Color")
	local hub = centered(root, 0.5, 0.5, 0.16, 0.16, { BorderSizePixel = 0 })
	cornerFull().Parent = hub
	reg(hub, "BackgroundColor3")
	for i = 0, 7 do
		local a = math.rad(i * 45)
		local tooth = centered(root, 0.5 + 0.36 * math.sin(a), 0.5 - 0.36 * math.cos(a), 0.16, 0.2, { BorderSizePixel = 0 })
		tooth.Rotation = i * 45
		corner(1).Parent = tooth
		reg(tooth, "BackgroundColor3")
	end
	return { root = root, paint = paint }
end

-- Gema del logo de marca
local function makeGem(parent, size)
	local root = create("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent })
	local glow = centered(root, 0.5, 0.5, 0.82, 0.82, { BackgroundTransparency = 0.72, BorderSizePixel = 0, Rotation = 45 })
	corner(7).Parent = glow
	local body = centered(root, 0.5, 0.5, 0.56, 0.56, { BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Rotation = 45 })
	corner(4).Parent = body
	stroke(Color3.new(1, 1, 1), 1, 0.4).Parent = body
	local grad = create("UIGradient", { Rotation = -45, Parent = body })
	local shine = centered(root, 0.42, 0.42, 0.2, 0.2, { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.45, BorderSizePixel = 0, Rotation = 45 })
	corner(2).Parent = shine
	onAccent(function(c)
		glow.BackgroundColor3 = c
		local light = c:Lerp(Color3.new(1, 1, 1), 0.6)
		local dark = c:Lerp(Color3.new(0, 0, 0), 0.2)
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, light),
			ColorSequenceKeypoint.new(0.499, light),
			ColorSequenceKeypoint.new(0.501, dark),
			ColorSequenceKeypoint.new(1, dark),
		})
	end)
	TweenService:Create(glow, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.9 }):Play()
	return root
end

--------------------------------------------------------------------------
-- OVERLAYS EN PANTALLA (ESP, FOV, crosshair, radar, watermark, boton de aim)
--------------------------------------------------------------------------
local espLayer = create("Frame", { Name = "ESPLayer", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1, Parent = gui })
-- Los Highlight no se muestran de forma fiable dentro de PlayerGui: van en una carpeta local de workspace
local hlFolder = create("Folder", { Name = "FluoriteHighlights", Parent = workspace })
gui.Destroying:Connect(function()
	hlFolder:Destroy()
end)

local fovCircle = create("Frame", {
	Name = "FovCircle",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(300, 300),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 2,
	Parent = gui,
}, { cornerFull() })
local fovStroke = create("UIStroke", { Thickness = 1.5, Color = THEME.accent, Parent = fovCircle })
local fovLocked = false
onAccent(function(c)
	if not fovLocked then
		fovStroke.Color = c
	end
end)

local marker = create("Frame", {
	Name = "TargetMarker",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(18, 18),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 2,
	Parent = gui,
}, { cornerFull() })
local markerStroke = create("UIStroke", { Thickness = 2, Color = THEME.accent, Parent = marker })
onAccent(function(c)
	markerStroke.Color = c
end)

-- Crosshair
local crossRoot = create("Frame", {
	Name = "Crosshair",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(0, 0),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 2,
	Parent = gui,
})
local crossLines = {}
for i = 1, 4 do
	crossLines[i] = create("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = crossRoot })
end
local function updateCrosshair()
	local s = S.crossSize or 24
	local len = math.max(2, math.floor(s * 0.35))
	local gap = math.max(1, math.floor(s * 0.2))
	crossLines[1].Position = UDim2.fromOffset(-1, -(gap + len))
	crossLines[1].Size = UDim2.fromOffset(2, len)
	crossLines[2].Position = UDim2.fromOffset(-1, gap)
	crossLines[2].Size = UDim2.fromOffset(2, len)
	crossLines[3].Position = UDim2.fromOffset(-(gap + len), -1)
	crossLines[3].Size = UDim2.fromOffset(len, 2)
	crossLines[4].Position = UDim2.fromOffset(gap, -1)
	crossLines[4].Size = UDim2.fromOffset(len, 2)
	local col = namedColor(S.crossColor or "White")
	for _, l in ipairs(crossLines) do
		l.BackgroundColor3 = col
	end
end
onAccent(function()
	updateCrosshair()
end)

-- Radar
local radar = create("Frame", {
	Name = "Radar",
	Position = UDim2.fromOffset(16, 70),
	Size = UDim2.fromOffset(130, 130),
	BackgroundColor3 = THEME.bg,
	BackgroundTransparency = 0.15,
	Visible = false,
	ZIndex = 2,
	Parent = gui,
}, { cornerFull() })
local radarStroke = create("UIStroke", { Thickness = 2, Color = THEME.accent, Parent = radar })
create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -8, 0, 1), BackgroundColor3 = THEME.border, BorderSizePixel = 0, Parent = radar })
create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 1, 1, -8), BackgroundColor3 = THEME.border, BorderSizePixel = 0, Parent = radar })
create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = radar }, { cornerFull(), stroke(THEME.border, 1, 0.2) })
create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Rotation = 45, Parent = radar })
local radarDots = {}
onAccent(function(c)
	radarStroke.Color = c
end)

-- Watermark con FPS
local watermark = create("TextLabel", {
	Name = "Watermark",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -14, 0, 12),
	Size = UDim2.fromOffset(160, 26),
	BackgroundColor3 = THEME.sidebar,
	Text = "FLUORITE | 60 FPS",
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = THEME.text,
	Visible = false,
	ZIndex = 2,
	Parent = gui,
}, { corner(8) })
local wmStroke = stroke(THEME.accent, 1.2, 0)
wmStroke.Parent = watermark
onAccent(function(c)
	wmStroke.Color = c
end)

-- Boton para mantener el aim (modo "Hold button", pensado para movil)
local Aim = { locked = nil, holdButton = false, holdInput = nil, randomAt = 0, randomChoice = "Head" }
local aimButton = create("TextButton", {
	Name = "AimButton",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -150, 1, -110),
	Size = UDim2.fromOffset(62, 62),
	BackgroundColor3 = THEME.sidebar,
	BackgroundTransparency = 0.1,
	AutoButtonColor = false,
	Text = "",
	Visible = false,
	ZIndex = 3,
	Parent = gui,
}, { cornerFull() })
local aimBtnStroke = stroke(THEME.accent, 2, 0)
aimBtnStroke.Parent = aimButton
local aimBtnIcon = Icons.crosshair(aimButton, 30)
aimBtnIcon.root.AnchorPoint = Vector2.new(0.5, 0.5)
aimBtnIcon.root.Position = UDim2.fromScale(0.5, 0.5)
onAccent(function(c)
	aimBtnStroke.Color = c
	aimBtnIcon.paint(c, false)
end)
aimButton.InputBegan:Connect(function(input)
	if isPress(input) then
		Aim.holdButton = true
		Aim.holdInput = input
		tween(aimButton, 0.1, { BackgroundTransparency = 0.5 })
	end
end)
track(UserInputService.InputEnded:Connect(function(input)
	if Aim.holdInput and input == Aim.holdInput then
		Aim.holdButton = false
		Aim.holdInput = nil
		tween(aimButton, 0.15, { BackgroundTransparency = 0.1 })
	end
end))

--------------------------------------------------------------------------
-- VENTANA
-- Anchor (se arrastra) > Holder (escala a la pantalla) > Root (pop) > Shadow + Window
--------------------------------------------------------------------------
local anchor = create("Frame", {
	Name = "Anchor",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(0, 0),
	BackgroundTransparency = 1,
	ZIndex = 10,
	Parent = gui,
})
local holder = create("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.fromOffset(CONFIG.WindowWidth, CONFIG.WindowHeight),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = anchor,
})
local fit = create("UIScale", { Parent = holder })
local winRoot = create("Frame", {
	Name = "Root",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Parent = holder,
})
local pop = create("UIScale", { Scale = 0.85, Parent = winRoot })
local shadow = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 6),
	Size = UDim2.new(1, 30, 1, 30),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.55,
	BorderSizePixel = 0,
	Parent = winRoot,
}, { corner(24) })
local window = create("Frame", {
	Name = "Window",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = THEME.bg,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Parent = winRoot,
}, { corner(14), stroke(THEME.border, 1.2, 0) })

local function updateFit()
	local vp = viewportSize()
	local s = math.min(1, (vp.X - 24) / CONFIG.WindowWidth, (vp.Y - 24) / CONFIG.WindowHeight)
	fit.Scale = math.max(0.45, s) * userScale
end
updateFit()
if workspace.CurrentCamera then
	track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateFit))
end

-- Barra lateral
local sidebar = create("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, CONFIG.SidebarWidth, 1, 0),
	BackgroundColor3 = THEME.sidebar,
	BorderSizePixel = 0,
	Parent = window,
}, { corner(14) })
local sidebarFill = create("Frame", {
	Position = UDim2.new(1, -14, 0, 0),
	Size = UDim2.new(0, 14, 1, 0),
	BackgroundColor3 = THEME.sidebar,
	BorderSizePixel = 0,
	Parent = sidebar,
})
create("Frame", {
	Position = UDim2.new(1, -1, 0, 0),
	Size = UDim2.new(0, 1, 1, 0),
	BackgroundColor3 = THEME.border,
	BorderSizePixel = 0,
	Parent = sidebar,
})

local gem = makeGem(sidebar, 30)
gem.AnchorPoint = Vector2.new(0.5, 0)
gem.Position = UDim2.new(0.5, 0, 0, 14)
TweenService:Create(gem, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = UDim2.new(0.5, 0, 0, 11) }):Play()

-- Cabecera de la pagina (icono + titulo + descripcion), como en el Fluorite original
local content = create("Frame", {
	Position = UDim2.fromOffset(CONFIG.SidebarWidth, 0),
	Size = UDim2.new(1, -CONFIG.SidebarWidth, 1, 0),
	BackgroundTransparency = 1,
	Parent = window,
})
local header = create("Frame", {
	Size = UDim2.new(1, 0, 0, CONFIG.HeaderHeight),
	BackgroundTransparency = 1,
	Parent = content,
})
local headerTitle = create("TextLabel", {
	Position = UDim2.fromOffset(66, 14),
	Size = UDim2.new(1, -130, 0, 20),
	BackgroundTransparency = 1,
	Text = "AIMBOT",
	Font = Enum.Font.GothamBlack,
	TextSize = 15,
	TextColor3 = THEME.accent,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = header,
})
local headerDesc = create("TextLabel", {
	Position = UDim2.fromOffset(66, 35),
	Size = UDim2.new(1, -130, 0, 16),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = THEME.sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = header,
})
onAccent(function(c)
	headerTitle.TextColor3 = c
end)
create("Frame", {
	Position = UDim2.new(0, 24, 1, -1),
	Size = UDim2.new(1, -48, 0, 1),
	BackgroundColor3 = THEME.border,
	BorderSizePixel = 0,
	Parent = header,
})

-- Boton cerrar (X dibujada con dos barras)
local closeBtn = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 16),
	Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = THEME.field,
	AutoButtonColor = false,
	Text = "",
	Parent = header,
}, { corner(8), stroke(THEME.border, 1, 0.2) })
for _, rot in ipairs({ 45, -45 }) do
	centered(closeBtn, 0.5, 0.5, 0.08, 0.5, { BackgroundColor3 = THEME.sub, BorderSizePixel = 0, Rotation = rot })
end

local pagesHolder = create("Frame", {
	Position = UDim2.fromOffset(0, CONFIG.HeaderHeight + 4),
	Size = UDim2.new(1, 0, 1, -(CONFIG.HeaderHeight + 4)),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Parent = content,
})

-- Cortina para aparecer / desaparecer (sin CanvasGroup)
local curtain = create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = THEME.bg,
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 100,
	Parent = window,
}, { corner(14) })

local function applyOpacity()
	local t = (100 - (S.opacity or 100)) / 100 * 0.6
	window.BackgroundTransparency = t
	sidebar.BackgroundTransparency = t
	sidebarFill.BackgroundTransparency = t
end

-- Arrastrar la ventana desde la cabecera o el logo
local function attachDrag(frame)
	local dragging, dragStart, startPos = false, nil, nil
	frame.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			dragStart = input.Position
			startPos = anchor.Position
		end
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and isMove(input) then
			local d = input.Position - dragStart
			anchor.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if dragging and isPress(input) then
			dragging = false
		end
	end))
end
attachDrag(header)
attachDrag(gem)

--------------------------------------------------------------------------
-- COMPONENTES
--------------------------------------------------------------------------
local function newPage()
	local page = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = pagesHolder,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", {
			PaddingLeft = UDim.new(0, 24),
			PaddingRight = UDim.new(0, 24),
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 16),
		}),
	})
	onAccent(function(c)
		page.ScrollBarImageColor3 = c
	end)
	return page
end

local function ripple(parent, input)
	if not input or not input.Position then
		return
	end
	local ax, ay = parent.AbsoluteSize.X, parent.AbsoluteSize.Y
	if ax == 0 or ay == 0 then
		return
	end
	-- input.Position no cuenta el inset superior; AbsolutePosition si (IgnoreGuiInset = true)
	local inset = Vector2.new(0, 0)
	pcall(function()
		inset = GuiService:GetGuiInset()
	end)
	local rel = Vector2.new(input.Position.X, input.Position.Y) + inset - parent.AbsolutePosition
	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(math.clamp(rel.X / ax, 0, 1), math.clamp(rel.Y / ay, 0, 1)),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = parent,
	}, { cornerFull() })
	tween(dot, 0.5, { Size = UDim2.fromOffset(260, 260), BackgroundTransparency = 1 }).Completed:Connect(function()
		dot:Destroy()
	end)
end

local function makeSection(page, text)
	local f = create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(page),
		Parent = page,
	})
	create("TextLabel", {
		Position = UDim2.fromOffset(0, 8),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = string.upper(text),
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = THEME.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = f,
	})
	create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = THEME.border,
		BorderSizePixel = 0,
		Parent = f,
	})
end

local function makeInfo(page, text)
	return create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = text,
		TextWrapped = true,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = THEME.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = nextOrder(page),
		Parent = page,
	})
end

-- Checkbox naranja con palomita (como el original).
-- opts.gate = function() -> estado ("ok" | "auto" | "locked"), texto de la etiqueta, aviso al pulsar si esta bloqueado
local function makeCheck(page, id, label, default, onChange, opts)
	opts = opts or {}
	local gate = opts.gate
	local function gateState()
		if not gate then
			return "ok"
		end
		return gate()
	end
	local function locked()
		return gateState() == "locked"
	end

	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(page),
		Parent = page,
	})
	local box = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = THEME.box,
		BorderSizePixel = 0,
		Parent = row,
	}, { corner(5) })
	local boxStroke = create("UIStroke", { Color = THEME.border, Thickness = 1, Parent = box })
	local checkHolder = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = box })
	local checkScale = create("UIScale", { Scale = 0.01, Parent = checkHolder })
	for _, s in ipairs({ { 0.319, 0.625, 0.122, 0.29, -45 }, { 0.5975, 0.514, 0.122, 0.56, 41 } }) do
		local seg = centered(checkHolder, s[1], s[2], s[3], s[4], { BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Rotation = s[5] })
		cornerFull().Parent = seg
	end
	local lbl = create("TextLabel", {
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -28, 1, 0),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = locked() and THEME.dim or THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local gState, gBadge = gateState()
	if gBadge then
		create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(62, 18),
			BackgroundColor3 = THEME.field,
			Text = gBadge,
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			TextColor3 = THEME.dim,
			Parent = row,
		}, { corner(6), stroke(THEME.border, 1, 0.2) })
	end
	local btn = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 5,
		Parent = row,
	})

	local value = default and true or false
	S[id] = value
	local function render(animate)
		local bg = value and THEME.accent or THEME.box
		local sc = value and THEME.accent or THEME.border
		-- como en el original: etiqueta clara si esta activo, apagada si no
		local tc = (locked() and THEME.dim) or (value and THEME.text or THEME.sub)
		if animate then
			tween(box, 0.15, { BackgroundColor3 = bg })
			tween(boxStroke, 0.15, { Color = sc })
			tween(lbl, 0.15, { TextColor3 = tc })
			tween(checkScale, value and 0.22 or 0.12, { Scale = value and 1 or 0.01 }, value and Enum.EasingStyle.Back or Enum.EasingStyle.Quad)
		else
			box.BackgroundColor3 = bg
			boxStroke.Color = sc
			lbl.TextColor3 = tc
			checkScale.Scale = value and 1 or 0.01
		end
	end
	render(false)
	onAccent(function()
		render(false)
	end)

	local ctl = { default = value }
	function ctl.get()
		return value
	end
	function ctl.set(v)
		if type(v) ~= "boolean" or locked() then
			return
		end
		value = v
		S[id] = v
		render(true)
		if onChange then
			onChange(v)
		end
	end
	Controls[id] = ctl

	btn.Activated:Connect(function()
		if locked() then
			local _, _, msg = gateState()
			toast(msg or "Not available here")
			return
		end
		ctl.set(not value)
	end)
	return ctl
end

-- Dropdown en acordeon (se despliega empujando el contenido hacia abajo)
local closeOpenDropdown = nil

local function makeDropdown(page, id, label, options, default, onChange)
	local HEAD, ITEM = 54, 28
	local listH = #options * ITEM + 8
	local container = create("Frame", {
		Size = UDim2.new(1, 0, 0, HEAD),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(page),
		Parent = page,
	})
	create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = container,
	})
	local field = create("TextButton", {
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = THEME.field,
		AutoButtonColor = false,
		Text = "",
		ClipsDescendants = true,
		Parent = container,
	}, { corner(8), stroke(THEME.border, 1, 0.2) })
	local valueLbl = create("TextLabel", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -44, 1, 0),
		BackgroundTransparency = 1,
		Text = default,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = THEME.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = field,
	})
	local chev = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Parent = field,
	})
	centered(chev, 0.3, 0.5, 0.2, 0.62, { BackgroundColor3 = THEME.sub, BorderSizePixel = 0, Rotation = -45 })
	centered(chev, 0.7, 0.5, 0.2, 0.62, { BackgroundColor3 = THEME.sub, BorderSizePixel = 0, Rotation = 45 })

	local list = create("Frame", {
		Position = UDim2.fromOffset(0, HEAD + 2),
		Size = UDim2.new(1, 0, 0, listH),
		BackgroundColor3 = THEME.sidebar,
		Parent = container,
	}, { corner(8), stroke(THEME.border, 1, 0.2) })

	local current = default
	local isOpen = false
	local optButtons = {}
	local optionSet = {}
	local function refreshOptions()
		for name, b in pairs(optButtons) do
			b.TextColor3 = (name == current) and THEME.accent or THEME.sub
		end
	end
	local function setOpen(open)
		isOpen = open
		tween(container, 0.22, { Size = UDim2.new(1, 0, 0, open and (HEAD + 2 + listH + 4) or HEAD) })
		tween(chev, 0.22, { Rotation = open and 180 or 0 })
	end
	local function closeSelf()
		if isOpen then
			setOpen(false)
		end
	end

	local ctl = { default = default }
	function ctl.get()
		return current
	end
	function ctl.set(v)
		if not optionSet[v] then
			return
		end
		current = v
		S[id] = v
		valueLbl.Text = v
		refreshOptions()
		if onChange then
			onChange(v)
		end
	end
	Controls[id] = ctl

	for i, name in ipairs(options) do
		optionSet[name] = true
		local b = create("TextButton", {
			Position = UDim2.fromOffset(4, 4 + (i - 1) * ITEM),
			Size = UDim2.new(1, -8, 0, ITEM),
			BackgroundTransparency = 1,
			Text = name,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = THEME.sub,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = list,
		}, { create("UIPadding", { PaddingLeft = UDim.new(0, 8) }) })
		optButtons[name] = b
		b.Activated:Connect(function()
			ctl.set(name)
			setOpen(false)
			closeOpenDropdown = nil
		end)
	end
	S[id] = current
	refreshOptions()
	onAccent(refreshOptions)

	field.Activated:Connect(function(input)
		ripple(field, input)
		if isOpen then
			setOpen(false)
			closeOpenDropdown = nil
		else
			if closeOpenDropdown then
				closeOpenDropdown()
			end
			setOpen(true)
			closeOpenDropdown = closeSelf
		end
	end)
	return ctl
end

local function makeSlider(page, id, label, min, max, default, suffix, onChange, fmt)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(page),
		Parent = page,
	})
	create("TextLabel", {
		Size = UDim2.new(0.6, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local valLabel = create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0.4, 0, 0, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = THEME.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
	local trk = create("Frame", {
		Position = UDim2.new(0, 0, 0, 30),
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundColor3 = THEME.field,
		BorderSizePixel = 0,
		Parent = row,
	}, { cornerFull() })
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = THEME.accent,
		BorderSizePixel = 0,
		Parent = trk,
	}, { cornerFull() })
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = trk,
	}, { cornerFull() })
	local knobStroke = create("UIStroke", { Thickness = 2, Color = THEME.accent, Parent = knob })
	local hit = create("TextButton", {
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 1, -20),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 6,
		Parent = row,
	})

	local value = default
	S[id] = value
	local function render(animate)
		local alpha = (value - min) / (max - min)
		if animate then
			tween(fill, 0.08, { Size = UDim2.fromScale(alpha, 1) })
			tween(knob, 0.08, { Position = UDim2.fromScale(alpha, 0.5) })
		else
			fill.Size = UDim2.fromScale(alpha, 1)
			knob.Position = UDim2.fromScale(alpha, 0.5)
		end
		valLabel.Text = fmt and fmt(value) or (tostring(value) .. (suffix or ""))
	end
	render(false)
	onAccent(function(c)
		fill.BackgroundColor3 = c
		valLabel.TextColor3 = c
		knobStroke.Color = c
	end)

	local ctl = { default = default }
	function ctl.get()
		return value
	end
	function ctl.set(v)
		if type(v) ~= "number" then
			return
		end
		v = math.clamp(math.floor(v + 0.5), min, max)
		if v == value then
			return
		end
		value = v
		S[id] = v
		render(true)
		if onChange then
			onChange(v)
		end
	end
	Controls[id] = ctl

	local function setFromX(x)
		local w = trk.AbsoluteSize.X
		if w <= 0 then
			return
		end
		local alpha = math.clamp((x - trk.AbsolutePosition.X) / w, 0, 1)
		ctl.set(min + (max - min) * alpha)
	end

	local dragging = false
	hit.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			page.ScrollingEnabled = false
			setFromX(input.Position.X)
		end
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and isMove(input) then
			setFromX(input.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if dragging and isPress(input) then
			dragging = false
			page.ScrollingEnabled = true
		end
	end))
	return ctl
end

local function makeButton(page, label, callback, primary)
	local btn = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = THEME.field,
		AutoButtonColor = false,
		Text = label,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = primary and THEME.accent or THEME.text,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(page),
		Parent = page,
	}, { corner(8), stroke(THEME.border, 1, 0.2) })
	if primary then
		onAccent(function(c)
			btn.TextColor3 = c
		end)
	end
	btn.Activated:Connect(function(input)
		ripple(btn, input)
		if callback then
			callback()
		end
	end)
end

--------------------------------------------------------------------------
-- UTILIDADES DE JUEGO
--------------------------------------------------------------------------
--------------------------------------------------------------------------
-- ESTADO DE LOS MODULOS (silent aim, expansor de hitbox, armas). Las funciones se asignan mas abajo
--------------------------------------------------------------------------
local Silent = {
	active = false, hooked = false, target = nil, busy = false, mouse = nil, err = nil, shared = nil,
	rollAt = 0, rollOk = true, statusLabel = nil,
	indexKeys = { Hit = true, Target = true, UnitRay = true },
}
local Hitbox = { orig = setmetatable({}, { __mode = "k" }), chars = setmetatable({}, { __mode = "k" }) }
local Weapon = { scanning = false, acc = 0, total = 0, statusLabel = nil }

local camera = workspace.CurrentCamera
local function refreshCamera()
	camera = workspace.CurrentCamera
	return camera
end

local function getCharacter(player)
	local ch = player.Character
	if not ch or not ch.Parent then
		return nil
	end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	local rootPart = ch:FindFirstChild("HumanoidRootPart")
	if not hum or not rootPart then
		return nil
	end
	return ch, hum, rootPart
end

local function localHumanoid()
	local ch = LocalPlayer.Character
	if not ch then
		return nil
	end
	return ch:FindFirstChildOfClass("Humanoid"), ch:FindFirstChild("HumanoidRootPart"), ch
end

local function sameTeam(player)
	return LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team
end

-- "Derribado": generico = muerto o en ragdoll. Para un juego concreto usa ADAPTERS.IsKnocked.
local function isKnocked(ch, hum)
	if hum.Health <= 0 then
		return true
	end
	if type(ADAPTERS.IsKnocked) == "function" then
		local ok, res = pcall(ADAPTERS.IsKnocked, ch, hum)
		if ok and res then
			return true
		end
	end
	local st = hum:GetState()
	return st == Enum.HumanoidStateType.Dead
		or st == Enum.HumanoidStateType.Ragdoll
		or st == Enum.HumanoidStateType.FallingDown
		or hum.PlatformStand
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
pcall(function()
	rayParams.RespectCanCollide = true
end)

local transparentCache = setmetatable({}, { __mode = "k" })
local function isCharacterTransparent(ch)
	local now = os.clock()
	local e = transparentCache[ch]
	if e and now - e.t < 0.5 then
		return e.v
	end
	local total, hidden = 0, 0
	for _, part in ipairs(ch:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			total = total + 1
			local o = Hitbox.orig[part]
			if ((o and o.Transparency) or part.Transparency) >= 0.95 then
				hidden = hidden + 1
			end
		end
	end
	local v = total > 0 and hidden == total
	transparentCache[ch] = { t = now, v = v }
	return v
end

local function lineOfSightClear(ch, part)
	local origin = camera.CFrame.Position
	local exclude = {}
	if LocalPlayer.Character then
		exclude[#exclude + 1] = LocalPlayer.Character
	end
	exclude[#exclude + 1] = ch
	-- los personajes con la hitbox expandida no cuentan como pared
	for c in pairs(Hitbox.chars) do
		exclude[#exclude + 1] = c
	end
	rayParams.FilterDescendantsInstances = exclude
	-- Silent.busy: el hook del silent aim no debe tocar los rayos de este propio script
	Silent.busy = true
	local ok, hit = pcall(function()
		return workspace:Raycast(origin, part.Position - origin, rayParams)
	end)
	Silent.busy = false
	return (not ok) or hit == nil
end

--------------------------------------------------------------------------
-- AIMBOT / SILENT AIM
--------------------------------------------------------------------------
local function mousePos()
	local ok, m = pcall(function()
		return UserInputService:GetMouseLocation()
	end)
	if ok and m then
		return Vector2.new(m.X, m.Y)
	end
	return viewportSize() / 2
end

-- Centro del FOV: el centro de la pantalla o el cursor (solo tiene sentido con raton libre)
local function aimOrigin()
	if S.fovOrigin == "Mouse" then
		return mousePos()
	end
	return viewportSize() / 2
end

local function updateFovCircle()
	local r = S.fovRadius or 150
	fovCircle.Size = UDim2.fromOffset(r * 2, r * 2)
end

local function placeFovCircle(o)
	if S.fovOrigin == "Mouse" then
		fovCircle.Position = UDim2.fromOffset(o.X, o.Y)
	else
		fovCircle.Position = UDim2.fromScale(0.5, 0.5)
	end
end

local function updateAimButton()
	aimButton.Visible = ((S.aimbot or S.silent) and S.aimActivation == "Hold button") and true or false
end

local function aimActivationHeld()
	local mode = S.aimActivation
	if mode == "Hold button" then
		return Aim.holdButton
	elseif mode == "Right mouse" then
		return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	end
	return true
end

local function pickPart(ch, origin)
	local mode = S.hitbox
	if mode == "Nearest" then
		-- la parte del cuerpo cuya proyeccion queda mas cerca del centro del FOV
		local best, bestD = nil, math.huge
		for _, p in ipairs(ch:GetChildren()) do
			if p:IsA("BasePart") then
				local v = camera:WorldToViewportPoint(p.Position)
				if v.Z > 0 then
					local d = (Vector2.new(v.X, v.Y) - origin).Magnitude
					if d < bestD then
						best, bestD = p, d
					end
				end
			end
		end
		return best or ch:FindFirstChild("HumanoidRootPart")
	end
	if mode == "Randomized" then
		local now = os.clock()
		if now - Aim.randomAt > 0.6 then
			Aim.randomAt = now
			local choices = { "Head", "Chest", "Body" }
			Aim.randomChoice = choices[math.random(1, #choices)]
		end
		mode = Aim.randomChoice
	end
	local part
	if mode == "Head" then
		part = ch:FindFirstChild("Head")
	elseif mode == "Chest" then
		part = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
	end
	return part or ch:FindFirstChild("HumanoidRootPart")
end

-- relaxed = true: ignora el FOV (para mantener un objetivo con Force lock)
local function evaluateTarget(player, relaxed, origin)
	local ch, hum, rootPart = getCharacter(player)
	if not ch or hum.Health <= 0 then
		return nil
	end
	if S.aimTeam and sameTeam(player) then
		return nil
	end
	if S.ignoreKnocked and isKnocked(ch, hum) then
		return nil
	end
	if S.ignoreFF and ch:FindFirstChildOfClass("ForceField") then
		return nil
	end
	local camPos = camera.CFrame.Position
	local worldDist = (rootPart.Position - camPos).Magnitude
	if worldDist > S.aimDist / CONFIG.StudToMeter then
		return nil
	end
	local part = pickPart(ch, origin)
	if not part then
		return nil
	end
	local aimPos = part.Position
	if S.aimOffset ~= 0 then
		aimPos = aimPos + Vector3.new(0, S.aimOffset / 10, 0)
	end
	if S.prediction then
		aimPos = aimPos + part.AssemblyLinearVelocity * (S.predMs / 1000)
	end
	local v = camera:WorldToViewportPoint(aimPos)
	if v.Z <= 0 then
		return nil
	end
	local screen = Vector2.new(v.X, v.Y)
	local screenDist = (screen - origin).Magnitude
	if not relaxed and screenDist > S.fovRadius then
		return nil
	end
	local score
	if S.priority == "Closest to crosshair" then
		score = screenDist
	elseif S.priority == "Closest distance" then
		score = worldDist
	else
		score = hum.Health
	end
	return { player = player, char = ch, part = part, pos = aimPos, screen = screen, score = score }
end

-- "Ignore invisible targets" mira la transparencia del personaje; "Visible check" mira si hay una pared en medio
local function passesVisibility(e)
	if S.ignoreInvisible and isCharacterTransparent(e.char) then
		return false
	end
	if S.visCheck and not lineOfSightClear(e.char, e.part) then
		return false
	end
	return true
end

local function setFovLocked(on)
	if fovLocked == on then
		return
	end
	fovLocked = on
	tween(fovStroke, 0.15, { Color = on and Color3.new(1, 1, 1) or THEME.accent })
end

local function findCandidate(origin)
	local cand = nil
	if Aim.locked and S.forceLock then
		cand = evaluateTarget(Aim.locked, true, origin)
		if cand and not passesVisibility(cand) then
			cand = nil
		end
	end
	if not cand then
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				local e = evaluateTarget(p, false, origin)
				if e then
					list[#list + 1] = e
				end
			end
		end
		table.sort(list, function(a, b)
			return a.score < b.score
		end)
		for i = 1, math.min(#list, 8) do
			if passesVisibility(list[i]) then
				cand = list[i]
				break
			end
		end
	end
	return cand
end

local function aimStep(dt)
	if unloaded or not refreshCamera() then
		return
	end
	local origin = aimOrigin()
	placeFovCircle(origin)
	local aimOn = S.aimbot and true or false
	local silentOn = (S.silent and Silent.active) and true or false
	if not (aimOn or silentOn) or not aimActivationHeld() then
		Aim.locked = nil
		Silent.target = nil
		marker.Visible = false
		setFovLocked(false)
		return
	end

	local cand = findCandidate(origin)
	Aim.locked = cand and cand.player or nil
	Silent.target = silentOn and cand or nil
	setFovLocked(cand ~= nil)
	if not cand then
		marker.Visible = false
		return
	end
	if S.showMarker then
		marker.Position = UDim2.fromOffset(cand.screen.X, cand.screen.Y)
		marker.Visible = true
	else
		marker.Visible = false
	end
	if not aimOn then
		return -- silent aim: la camara no se toca, el disparo se redirige en los hooks
	end

	local camCF = camera.CFrame
	local goal = CFrame.lookAt(camCF.Position, cand.pos)
	local smooth = S.smooth
	if S.aimMethod == "Constant" then
		local ang = math.acos(math.clamp(camCF.LookVector:Dot(goal.LookVector), -1, 1))
		if ang > 1e-4 then
			local maxStep = math.rad(30 + (100 - smooth) * 8) * dt
			camera.CFrame = camCF:Lerp(goal, math.min(1, maxStep / ang))
		end
	else
		local alpha = 1
		if smooth > 0 then
			alpha = 1 - math.exp(-(2 + (100 - smooth) * 0.5) * dt)
		end
		camera.CFrame = camCF:Lerp(goal, alpha)
	end
end

--------------------------------------------------------------------------
-- SILENT AIM: hooks de metametodos (solo en ejecutores con hookmetamethod)
-- Redirige Mouse.Hit / Target / UnitRay, workspace:Raycast / FindPartOnRay* y camera:ViewportPointToRay /
-- ScreenPointToRay hacia el objetivo del aimbot cuando los llama el JUEGO (no este script).
-- Los hooks se instalan una sola vez por sesion del ejecutor y no se pueden quitar de forma fiable:
-- al desactivar o descargar quedan como paso directo (una comprobacion de bandera).
--------------------------------------------------------------------------
do
	local GROUP = {
		Raycast = "Raycast",
		FindPartOnRay = "Raycast",
		FindPartOnRayWithIgnoreList = "Raycast",
		FindPartOnRayWithWhitelist = "Raycast",
		ViewportPointToRay = "Camera",
		ScreenPointToRay = "Camera",
	}
	Silent.methods = GROUP

	local function allowed(group)
		local m = S.silentMethod
		return m == "All" or m == group
	end

	local function callerIsExecutor()
		return type(EX.checkcaller) == "function" and EX.checkcaller() == true
	end

	-- el rayo de un disparo sale de la camara o de tu personaje (no de otros jugadores ni del entorno)
	local function nearShooter(origin)
		local cam = camera
		if cam and (origin - cam.CFrame.Position).Magnitude <= CONFIG.SilentMaxOrigin then
			return true
		end
		local _, root = localHumanoid()
		return root ~= nil and (origin - root.Position).Magnitude <= CONFIG.SilentMaxOrigin
	end

	-- Objetivo si toca redirigir. La tirada de hit chance se repite cada ~0.12 s, no en cada lectura
	function Silent.pick()
		local cand = Silent.target
		if not cand or not Silent.active then
			return nil
		end
		local part = cand.part
		if not part or not part.Parent then
			return nil
		end
		local now = os.clock()
		if now - Silent.rollAt > 0.12 then
			Silent.rollAt = now
			local chance = S.silentChance or 100
			Silent.rollOk = chance >= 100 or math.random() * 100 < chance
		end
		if not Silent.rollOk then
			return nil
		end
		return cand
	end

	-- devuelve handled, valor
	function Silent.onIndex(self, key)
		if Silent.busy or not allowed("Mouse") or callerIsExecutor() then
			return false
		end
		local cand = Silent.pick()
		if not cand then
			return false
		end
		if key == "Hit" then
			return true, CFrame.new(cand.pos)
		elseif key == "Target" then
			return true, cand.part
		end
		local origin = camera.CFrame.Position
		local d = cand.pos - origin
		if d.Magnitude < 1e-3 then
			return false
		end
		return true, Ray.new(origin, d.Unit)
	end

	-- devuelve nil (no tocar) o "args", {argumentos nuevos, n = ...} o "return", {valores, n = ...}
	function Silent.onNamecall(self, method, ...)
		if Silent.busy then
			return nil
		end
		local group = GROUP[method]
		if not group or not allowed(group) or callerIsExecutor() then
			return nil
		end
		local cam = camera
		if not cam then
			return nil
		end
		if group == "Camera" then
			if self ~= cam then
				return nil
			end
			local cand = Silent.pick()
			if not cand then
				return nil
			end
			local origin = cam.CFrame.Position
			local d = cand.pos - origin
			if d.Magnitude < 1e-3 then
				return nil
			end
			return "return", { Ray.new(origin, d.Unit), n = 1 }
		end
		if self ~= workspace then
			return nil
		end
		local a1, a2 = ...
		local n = select("#", ...)
		if method == "Raycast" then
			if typeof(a1) ~= "Vector3" or typeof(a2) ~= "Vector3" then
				return nil
			end
			if a2.Magnitude < CONFIG.SilentMinRay or not nearShooter(a1) then
				return nil
			end
			local cand = Silent.pick()
			if not cand then
				return nil
			end
			local d = cand.pos - a1
			if d.Magnitude < 1e-3 then
				return nil
			end
			local args = { ... }
			args.n = n
			args[2] = d.Unit * a2.Magnitude
			return "args", args
		end
		-- FindPartOnRay*: el primer argumento es un Ray
		if typeof(a1) ~= "Ray" then
			return nil
		end
		local o, dir = a1.Origin, a1.Direction
		if dir.Magnitude < CONFIG.SilentMinRay or not nearShooter(o) then
			return nil
		end
		local cand = Silent.pick()
		if not cand then
			return nil
		end
		local d = cand.pos - o
		if d.Magnitude < 1e-3 then
			return nil
		end
		local args = { ... }
		args.n = n
		args[1] = Ray.new(o, d.Unit * dir.Magnitude)
		return "args", args
	end

	-- Instala los hooks UNA vez por sesion del ejecutor (los guarda en getgenv, asi volver a ejecutar el script
	-- no apila otra capa) y deja un "estado" intercambiable que apunta a esta instancia.
	function Silent.install()
		local hm = EX.hookmetamethod
		if type(hm) ~= "function" then
			return false, "hookmetamethod not available"
		end
		local G = (type(EX.getgenv) == "function" and EX.getgenv()) or _G
		local shared = G.__FluoriteHooks
		if type(shared) ~= "table" then
			shared = {}
			G.__FluoriteHooks = shared
		end
		Silent.shared = shared
		if shared.installed then
			return true
		end
		local wrap = EX.newcclosure or function(f)
			return f
		end
		local getm, setm = EX.getnamecallmethod, EX.setnamecallmethod
		local unpackFn = table.unpack or unpack
		local oldIndex, oldNamecall
		local ok, err = pcall(function()
			oldIndex = hm(game, "__index", wrap(function(self, key)
				local st = shared.state
				if st ~= nil and st.active and self == st.mouse and st.indexKeys[key] then
					local okH, handled, value = pcall(st.onIndex, self, key)
					if okH and handled then
						return value
					end
				end
				return oldIndex(self, key)
			end))
			if type(getm) == "function" then
				oldNamecall = hm(game, "__namecall", wrap(function(self, ...)
					local st = shared.state
					if st ~= nil and st.active then
						local method = getm()
						if st.methods[method] then
							local okH, action, payload = pcall(st.onNamecall, self, method, ...)
							if okH and action then
								if action == "return" then
									return unpackFn(payload, 1, payload.n)
								end
								if setm then
									setm(method)
								end
								return oldNamecall(self, unpackFn(payload, 1, payload.n))
							end
							if setm then
								setm(method)
							end
						end
					end
					return oldNamecall(self, ...)
				end))
			end
		end)
		if not ok then
			return false, tostring(err)
		end
		shared.installed = true
		shared.canNamecall = type(getm) == "function"
		return true
	end

	function Silent.statusText()
		if Silent.err then
			return "Silent aim: hook failed - " .. tostring(Silent.err)
		end
		if type(EX.hookmetamethod) ~= "function" then
			return "Silent aim: this environment has no hookmetamethod, so it is unavailable."
		end
		local methods = "Mouse"
		if type(EX.getnamecallmethod) == "function" then
			methods = "Mouse, Raycast, Camera"
		end
		return (Silent.active and "Silent aim: ON" or "Silent aim: ready") .. " (methods: " .. methods .. ")"
	end

	function Silent.refreshStatus()
		if Silent.statusLabel then
			Silent.statusLabel.Text = Silent.statusText()
		end
	end

	function Silent.enable()
		local ok, err = Silent.install()
		if not ok then
			Silent.err = err
			Silent.refreshStatus()
			toast("Silent aim: " .. tostring(err))
			return false
		end
		Silent.hooked = true
		Silent.err = nil
		local okM, mouse = pcall(function()
			return LocalPlayer:GetMouse()
		end)
		Silent.mouse = okM and mouse or nil
		Silent.active = true
		Silent.shared.state = Silent
		Silent.refreshStatus()
		return true
	end

	-- final = true al descargar: ademas suelta el estado compartido para que los hooks pasen de largo
	function Silent.disable(final)
		Silent.active = false
		Silent.target = nil
		if final and Silent.shared and Silent.shared.state == Silent then
			Silent.shared.state = nil
		end
		Silent.refreshStatus()
	end
end

--------------------------------------------------------------------------
-- ESP
--------------------------------------------------------------------------
local STUD_TO_M = CONFIG.StudToMeter
local espRecords = {}
local espStep, removeEsp

do
	local R15_BONES = {
		{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
		{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
		{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
		{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
		{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
	}
	local R6_BONES = {
		{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
		{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
	}
	-- las 8 esquinas se numeran 1 + bitX + 2 * bitY + 4 * bitZ; estas son las 12 aristas
	local EDGES3D = {
		{ 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 },
		{ 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 },
		{ 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
	}
	local HP_RED, HP_GREEN = Color3.fromRGB(255, 60, 60), Color3.fromRGB(70, 230, 110)
	local BLACK = Color3.new(0, 0, 0)
	local WHITE = Color3.new(1, 1, 1)
	local USER_COLOR = Color3.fromRGB(190, 196, 210)
	local HP_BG = Color3.fromRGB(20, 20, 26)
	local ARROW_COS, ARROW_SIN = math.cos(0.6), math.sin(0.6)
	local STROKE_BORDER = Enum.ApplyStrokeMode.Border

	local function newEspRecord()
		return {
			root = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = espLayer }),
			bones = {},
			px = {},
			py = {},
			c = {},
		}
	end

	local function hideRecord(rec)
		rec.root.Visible = false
		if rec.hl then
			rec.hl.Enabled = false
		end
	end

	local function solid(parent, props)
		props.BorderSizePixel = 0
		props.Parent = parent
		if props.BackgroundColor3 == nil then
			props.BackgroundColor3 = WHITE
		end
		return create("Frame", props)
	end

	local function setLine(f, a, b, thickness, color, alpha)
		local d = b - a
		f.Size = UDim2.fromOffset(d.Magnitude, thickness)
		f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
		f.Rotation = math.deg(math.atan2(d.Y, d.X))
		f.BackgroundColor3 = color
		f.BackgroundTransparency = alpha or 0
		f.Visible = true
	end

	local function newLabel(parent, bold)
		return create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.fromOffset(200, 14),
			BackgroundTransparency = 1,
			Text = "",
			Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
			TextSize = 12,
			TextColor3 = WHITE,
			TextStrokeTransparency = 0.5,
			Visible = false,
			ZIndex = 3,
			Parent = parent,
		})
	end

	local function style(l, c, size, color)
		l.TextSize = size
		l.TextColor3 = color
		l.TextTransparency = c.alpha
		l.TextStrokeTransparency = c.stroke
	end

	local function hideList(list)
		for _, f in pairs(list) do
			f.Visible = false
		end
	end

	-- Dimensiones del personaje: GetBoundingBox normalmente; si su hitbox esta expandida se calcula con los
	-- tamanos ORIGINALES de las partes (si no, la caja del ESP crecería con la hitbox).
	local function characterBounds(ch, rootPart)
		if Hitbox.chars[ch] then
			local rcf = rootPart.CFrame
			local minX, minY, minZ = math.huge, math.huge, math.huge
			local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
			for _, part in ipairs(ch:GetChildren()) do
				if part:IsA("BasePart") then
					local o = Hitbox.orig[part]
					local size = (o and o.Size) or part.Size
					local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
					local pcf = part.CFrame
					for sx = -1, 1, 2 do
						for sy = -1, 1, 2 do
							for sz = -1, 1, 2 do
								local lp = rcf:PointToObjectSpace(pcf:PointToWorldSpace(Vector3.new(sx * hx, sy * hy, sz * hz)))
								minX, maxX = math.min(minX, lp.X), math.max(maxX, lp.X)
								minY, maxY = math.min(minY, lp.Y), math.max(maxY, lp.Y)
								minZ, maxZ = math.min(minZ, lp.Z), math.max(maxZ, lp.Z)
							end
						end
					end
				end
			end
			if minX == math.huge then
				return nil
			end
			return rcf, Vector3.new(maxX - minX, maxY - minY, maxZ - minZ), Vector3.new((minX + maxX) / 2, (minY + maxY) / 2, (minZ + maxZ) / 2)
		end
		local cf, size = ch:GetBoundingBox()
		return cf, size, nil
	end

	-- Proyecta las 8 esquinas; false si alguna queda detras de la camara
	local function computeBox(rec, c)
		local cf, size, off = characterBounds(c.ch, c.rootPart)
		if not cf then
			return false
		end
		local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
		local ox, oy, oz = 0, 0, 0
		if off then
			ox, oy, oz = off.X, off.Y, off.Z
		end
		local px, py = rec.px, rec.py
		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
		local idx = 0
		for sz = -1, 1, 2 do
			for sy = -1, 1, 2 do
				for sx = -1, 1, 2 do
					idx = idx + 1
					local v = c.cam:WorldToViewportPoint(cf:PointToWorldSpace(Vector3.new(ox + sx * hx, oy + sy * hy, oz + sz * hz)))
					if v.Z <= 0 then
						return false
					end
					px[idx], py[idx] = v.X, v.Y
					minX, maxX = math.min(minX, v.X), math.max(maxX, v.X)
					minY, maxY = math.min(minY, v.Y), math.max(maxY, v.Y)
				end
			end
		end
		c.minX, c.minY, c.maxX, c.maxY = minX, minY, maxX, maxY
		c.w, c.h, c.cx = maxX - minX, maxY - minY, (minX + maxX) / 2
		return true
	end

	local function baseColor(c, fr)
		local mode = S.espColor
		if mode == "Rainbow" then
			return fr.rainbow
		elseif mode == "Health" then
			return HP_RED:Lerp(HP_GREEN, c.ratio)
		elseif mode == "Team color" then
			local ok, tc = pcall(function()
				return c.player.TeamColor.Color
			end)
			if ok and tc then
				return tc
			end
			return THEME.accent
		end
		return namedColor(mode)
	end

	local function drawChams(rec, c)
		if S.chams then
			if not rec.hl then
				rec.hl = create("Highlight", {
					FillTransparency = 0.65,
					OutlineTransparency = 0,
					DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
					Parent = hlFolder,
				})
			end
			local hl = rec.hl
			hl.Adornee = c.ch
			hl.FillColor = c.color
			hl.OutlineColor = c.color
			hl.FillTransparency = 1 - S.chamsFill / 100
			hl.OutlineTransparency = 1 - S.chamsOutline / 100
			hl.DepthMode = (S.chamsDepth == "Occluded") and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
			hl.Enabled = true
		elseif rec.hl then
			rec.hl.Enabled = false
		end
	end

	local function drawBox(rec, c)
		local container = rec.root
		local boxStyle = S.boxStyle
		local show = S.box and c.hasRect
		local thick = S.boxThick

		-- marco completo: 2D y redondeada (con relleno y contorno negro opcionales)
		if show and (boxStyle == "2D" or boxStyle == "Rounded") then
			if not rec.box then
				rec.box = solid(container, { BackgroundTransparency = 1, ZIndex = 2 })
				rec.boxStroke = create("UIStroke", { Thickness = 2, ApplyStrokeMode = STROKE_BORDER, Parent = rec.box })
				rec.boxCorner = create("UICorner", { CornerRadius = UDim.new(0, 0), Parent = rec.box })
			end
			local box = rec.box
			box.Position = UDim2.fromOffset(c.minX, c.minY)
			box.Size = UDim2.fromOffset(c.w, c.h)
			rec.boxStroke.Color = c.color
			rec.boxStroke.Thickness = thick
			rec.boxStroke.Transparency = c.alpha
			local radius = (boxStyle == "Rounded") and math.clamp(math.min(c.w, c.h) * 0.18, 2, 16) or 0
			rec.boxCorner.CornerRadius = UDim.new(0, radius)
			if S.boxFill then
				box.BackgroundColor3 = c.color
				box.BackgroundTransparency = 1 - (S.boxFillAlpha / 100) * (S.espAlpha / 100)
			else
				box.BackgroundTransparency = 1
			end
			box.Visible = true
			if S.boxOutline then
				if not rec.boxOut then
					rec.boxOut = solid(container, { BackgroundTransparency = 1, ZIndex = 1 })
					rec.boxOutStroke = create("UIStroke", { Color = BLACK, Thickness = 3, ApplyStrokeMode = STROKE_BORDER, Parent = rec.boxOut })
					rec.boxOutCorner = create("UICorner", { CornerRadius = UDim.new(0, 0), Parent = rec.boxOut })
				end
				rec.boxOut.Position = box.Position
				rec.boxOut.Size = box.Size
				rec.boxOutStroke.Thickness = thick + 2
				rec.boxOutStroke.Transparency = math.min(1, c.alpha + 0.15)
				rec.boxOutCorner.CornerRadius = UDim.new(0, radius)
				rec.boxOut.Visible = true
			elseif rec.boxOut then
				rec.boxOut.Visible = false
			end
		else
			if rec.box then
				rec.box.Visible = false
			end
			if rec.boxOut then
				rec.boxOut.Visible = false
			end
		end

		-- esquinas
		if show and boxStyle == "Corner" then
			if not rec.corners then
				rec.corners = {}
				for i = 1, 8 do
					rec.corners[i] = solid(container, {})
				end
			end
			local len = math.max(4, math.min(c.w, c.h) * 0.28)
			local minX, minY, maxX, maxY = c.minX, c.minY, c.maxX, c.maxY
			local defs = {
				{ minX, minY, len, thick }, { minX, minY, thick, len },
				{ maxX - len, minY, len, thick }, { maxX - thick, minY, thick, len },
				{ minX, maxY - thick, len, thick }, { minX, maxY - len, thick, len },
				{ maxX - len, maxY - thick, len, thick }, { maxX - thick, maxY - len, thick, len },
			}
			for i = 1, 8 do
				local d, f = defs[i], rec.corners[i]
				f.Position = UDim2.fromOffset(d[1], d[2])
				f.Size = UDim2.fromOffset(d[3], d[4])
				f.BackgroundColor3 = c.color
				f.BackgroundTransparency = c.alpha
				f.Visible = true
			end
		elseif rec.corners then
			hideList(rec.corners)
		end

		-- caja 3D: las 12 aristas de la caja del personaje
		if show and boxStyle == "3D" then
			if not rec.edges then
				rec.edges = {}
				for i = 1, 12 do
					rec.edges[i] = solid(container, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
				end
			end
			local px, py = rec.px, rec.py
			for i = 1, 12 do
				local e = EDGES3D[i]
				setLine(rec.edges[i], Vector2.new(px[e[1]], py[e[1]]), Vector2.new(px[e[2]], py[e[2]]), thick, c.color, c.alpha)
			end
		elseif rec.edges then
			hideList(rec.edges)
		end
	end

	local function drawHealth(rec, c)
		local container = rec.root
		if not (S.health and c.hasRect) then
			if rec.hbBg then
				rec.hbBg.Visible = false
				rec.hbFill.Visible = false
			end
			if rec.hpLbl then
				rec.hpLbl.Visible = false
			end
			return
		end
		if not rec.hbBg then
			rec.hbBg = solid(container, { BackgroundColor3 = HP_BG, ZIndex = 2 })
			rec.hbFill = solid(container, { ZIndex = 3 })
		end
		local th, pos, ratio = S.healthThick, S.healthPos, c.ratio
		local fillColor = (S.healthStyle == "Solid") and c.color or HP_RED:Lerp(HP_GREEN, ratio)
		local bx, by, bw, bh, fx, fy, fw, fh
		if pos == "Bottom" then
			bx, by, bw, bh = c.minX, c.maxY + 3, c.w, th
			fx, fy, fw, fh = bx, by, c.w * ratio, th
			c.bottomY = by + th + 2
		elseif pos == "Right" then
			bx, by, bw, bh = c.maxX + 3, c.minY, th, c.h
			fx, fy, fw, fh = bx, c.minY + c.h * (1 - ratio), th, c.h * ratio
		else
			bx, by, bw, bh = c.minX - 3 - th, c.minY, th, c.h
			fx, fy, fw, fh = bx, c.minY + c.h * (1 - ratio), th, c.h * ratio
		end
		rec.hbBg.Position = UDim2.fromOffset(bx, by)
		rec.hbBg.Size = UDim2.fromOffset(bw, bh)
		rec.hbBg.BackgroundTransparency = math.min(1, c.alpha + 0.1)
		rec.hbFill.Position = UDim2.fromOffset(fx, fy)
		rec.hbFill.Size = UDim2.fromOffset(fw, fh)
		rec.hbFill.BackgroundColor3 = fillColor
		rec.hbFill.BackgroundTransparency = c.alpha
		rec.hbBg.Visible = true
		rec.hbFill.Visible = true

		if S.healthText then
			if not rec.hpLbl then
				rec.hpLbl = newLabel(container, true)
			end
			local l = rec.hpLbl
			local txt = tostring(math.floor(c.hum.Health + 0.5))
			if rec.hpTxt ~= txt then
				rec.hpTxt = txt
				l.Text = txt
			end
			style(l, c, math.max(8, c.textSize - 2), WHITE)
			-- la etiqueta mide 200 px: hay que alinear el texto hacia la barra, si no queda centrado ~100 px lejos
			if pos == "Right" then
				l.AnchorPoint = Vector2.new(0, 0.5)
				l.TextXAlignment = Enum.TextXAlignment.Left
				l.Position = UDim2.fromOffset(bx + bw + 3, math.max(c.minY + 4, fy))
			elseif pos == "Bottom" then
				l.AnchorPoint = Vector2.new(0, 0.5)
				l.TextXAlignment = Enum.TextXAlignment.Left
				l.Position = UDim2.fromOffset(c.maxX + 3, by + th / 2)
			else
				l.AnchorPoint = Vector2.new(1, 0.5)
				l.TextXAlignment = Enum.TextXAlignment.Right
				l.Position = UDim2.fromOffset(bx - 3, math.max(c.minY + 4, fy))
			end
			l.Visible = true
		elseif rec.hpLbl then
			rec.hpLbl.Visible = false
		end
	end

	local function drawTexts(rec, c)
		local container, cx, size = rec.root, c.cx, c.textSize
		local topY = c.minY and (c.minY - 2) or 0

		-- encima de la caja: username (@usuario) pegado a la caja y el nombre encima
		if S.username and c.hasRect then
			if not rec.userLbl then
				rec.userLbl = newLabel(container, false)
				rec.userLbl.AnchorPoint = Vector2.new(0.5, 1)
			end
			local l = rec.userLbl
			local txt = "@" .. c.player.Name
			if rec.userTxt ~= txt then
				rec.userTxt = txt
				l.Text = txt
			end
			style(l, c, size - 1, USER_COLOR)
			l.Position = UDim2.fromOffset(cx, topY)
			l.Visible = true
			topY = topY - size - 1
		elseif rec.userLbl then
			rec.userLbl.Visible = false
		end
		if S.name and c.hasRect then
			if not rec.nameLbl then
				rec.nameLbl = newLabel(container, true)
				rec.nameLbl.AnchorPoint = Vector2.new(0.5, 1)
			end
			local l = rec.nameLbl
			local nm = c.player.DisplayName
			if rec.nameTxt ~= nm then
				rec.nameTxt = nm
				l.Text = nm
			end
			style(l, c, size, WHITE)
			l.Position = UDim2.fromOffset(cx, topY)
			l.Visible = true
		elseif rec.nameLbl then
			rec.nameLbl.Visible = false
		end

		-- debajo de la caja: distancia y arma
		local nextY = c.bottomY
		if S.distance and c.hasRect then
			if not rec.distLbl then
				rec.distLbl = newLabel(container, false)
			end
			local l = rec.distLbl
			local d = math.floor((c.rootPart.Position - c.cam.CFrame.Position).Magnitude * STUD_TO_M + 0.5)
			local txt = d .. "m"
			if rec.distTxt ~= txt then
				rec.distTxt = txt
				l.Text = txt
			end
			style(l, c, size - 1, WHITE)
			l.Position = UDim2.fromOffset(cx, nextY)
			l.Visible = true
			nextY = nextY + size + 1
		elseif rec.distLbl then
			rec.distLbl.Visible = false
		end
		if S.weapon and c.hasRect then
			if not rec.weapLbl then
				rec.weapLbl = newLabel(container, false)
			end
			local l = rec.weapLbl
			local tool = c.ch:FindFirstChildOfClass("Tool")
			local txt = tool and tool.Name or ""
			if rec.weapTxt ~= txt then
				rec.weapTxt = txt
				l.Text = txt
			end
			style(l, c, size - 1, THEME.sub)
			l.Position = UDim2.fromOffset(cx, nextY)
			l.Visible = txt ~= ""
		elseif rec.weapLbl then
			rec.weapLbl.Visible = false
		end
	end

	local function drawLines(rec, c)
		if not (S.lines and c.hasRect) then
			if rec.snap then
				rec.snap.Visible = false
			end
			return
		end
		if not rec.snap then
			rec.snap = solid(rec.root, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
		end
		local vp, fr = c.vp, c.fr
		local origin
		local lp = S.linePos
		if lp == "Top" then
			origin = Vector2.new(vp.X / 2, 0)
		elseif lp == "Center" then
			origin = Vector2.new(vp.X / 2, vp.Y / 2)
		elseif lp == "Mouse" then
			if not fr.mouse then
				fr.mouse = mousePos()
			end
			origin = fr.mouse
		else
			origin = Vector2.new(vp.X / 2, vp.Y)
		end
		local tx, ty = c.cx, c.maxY
		local lt = S.lineTarget
		if lt == "Center" then
			ty = (c.minY + c.maxY) / 2
		elseif lt == "Head" then
			local head = c.ch:FindFirstChild("Head")
			local hv = head and c.cam:WorldToViewportPoint(head.Position)
			if hv and hv.Z > 0 then
				tx, ty = hv.X, hv.Y
			else
				ty = c.minY
			end
		end
		setLine(rec.snap, origin, Vector2.new(tx, ty), S.lineThick, c.color, c.alpha)
	end

	local function drawHead(rec, c)
		local container = rec.root
		local head = (S.headDot or S.headCircle) and c.ch:FindFirstChild("Head") or nil
		local hv = head and c.cam:WorldToViewportPoint(head.Position)
		local ok = hv ~= nil and hv.Z > 0
		if S.headDot and ok then
			if not rec.headDot then
				rec.headDot = solid(container, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 6) })
				cornerFull().Parent = rec.headDot
			end
			rec.headDot.Position = UDim2.fromOffset(hv.X, hv.Y)
			rec.headDot.BackgroundColor3 = c.color
			rec.headDot.BackgroundTransparency = c.alpha
			rec.headDot.Visible = true
		elseif rec.headDot then
			rec.headDot.Visible = false
		end
		if S.headCircle and ok then
			if not rec.headRing then
				rec.headRing = solid(container, { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1 })
				cornerFull().Parent = rec.headRing
				rec.headRingStroke = create("UIStroke", { Thickness = 1.5, ApplyStrokeMode = STROKE_BORDER, Parent = rec.headRing })
			end
			local up = head.CFrame.UpVector * 0.5
			local top = c.cam:WorldToViewportPoint(head.Position + up)
			local bottom = c.cam:WorldToViewportPoint(head.Position - up)
			local diameter = math.clamp(math.abs(top.Y - bottom.Y) * 1.25, 6, 80)
			rec.headRing.Position = UDim2.fromOffset(hv.X, hv.Y)
			rec.headRing.Size = UDim2.fromOffset(diameter, diameter)
			rec.headRingStroke.Color = c.color
			rec.headRingStroke.Transparency = c.alpha
			rec.headRing.Visible = true
		elseif rec.headRing then
			rec.headRing.Visible = false
		end
	end

	local function drawSkeleton(rec, c)
		local bones = rec.bones
		if not S.skeleton then
			hideList(bones)
			return
		end
		local ch, cam = c.ch, c.cam
		local def = (c.hum.RigType == Enum.HumanoidRigType.R15) and R15_BONES or R6_BONES
		for i, pair in ipairs(def) do
			local pa, pb = ch:FindFirstChild(pair[1]), ch:FindFirstChild(pair[2])
			local line = bones[i]
			local drew = false
			if pa and pb then
				local va, vb = cam:WorldToViewportPoint(pa.Position), cam:WorldToViewportPoint(pb.Position)
				if va.Z > 0 and vb.Z > 0 then
					if not line then
						line = solid(rec.root, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
						bones[i] = line
					end
					setLine(line, Vector2.new(va.X, va.Y), Vector2.new(vb.X, vb.Y), S.skelThick, c.color, c.alpha)
					drew = true
				end
			end
			if not drew and line then
				line.Visible = false
			end
		end
	end

	-- linea que sale de la cabeza en la direccion en la que mira
	local function drawViewLine(rec, c)
		local head = S.viewLine and c.ch:FindFirstChild("Head") or nil
		if head then
			local p0 = head.Position
			local a = c.cam:WorldToViewportPoint(p0)
			local b = c.cam:WorldToViewportPoint(p0 + head.CFrame.LookVector * S.viewLen)
			if a.Z > 0 and b.Z > 0 then
				if not rec.viewLn then
					rec.viewLn = solid(rec.root, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
				end
				setLine(rec.viewLn, Vector2.new(a.X, a.Y), Vector2.new(b.X, b.Y), 1.5, c.color, c.alpha)
				return
			end
		end
		if rec.viewLn then
			rec.viewLn.Visible = false
		end
	end

	-- flechas en el borde para los jugadores que no se ven en pantalla
	local function drawArrow(rec, c)
		local cam, vp = c.cam, c.vp
		local pos = c.rootPart.Position
		local v = cam:WorldToViewportPoint(pos)
		local inView = v.Z > 0 and v.X >= 0 and v.X <= vp.X and v.Y >= 0 and v.Y <= vp.Y
		if not S.arrows or inView then
			if rec.arrow then
				rec.arrow[1].Visible = false
				rec.arrow[2].Visible = false
				rec.arrowLbl.Visible = false
			end
			return
		end
		local center = vp / 2
		local dir
		if v.Z > 0 then
			dir = Vector2.new(v.X, v.Y) - center
		else
			local rel = cam.CFrame:PointToObjectSpace(pos)
			dir = Vector2.new(rel.X, -rel.Y)
		end
		local mag = dir.Magnitude
		if mag < 1e-3 then
			dir = Vector2.new(0, 1)
		else
			dir = dir / mag
		end
		if not rec.arrow then
			rec.arrow = {
				solid(rec.root, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }),
				solid(rec.root, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }),
			}
			rec.arrowLbl = newLabel(rec.root, false)
		end
		local radius = S.arrowRadius / 100 * math.min(vp.X, vp.Y)
		local tip = center + dir * radius
		local len = S.arrowSize
		local d1 = Vector2.new(dir.X * ARROW_COS - dir.Y * ARROW_SIN, dir.X * ARROW_SIN + dir.Y * ARROW_COS)
		local d2 = Vector2.new(dir.X * ARROW_COS + dir.Y * ARROW_SIN, -dir.X * ARROW_SIN + dir.Y * ARROW_COS)
		setLine(rec.arrow[1], tip, tip - d1 * len, 3, c.color, c.alpha)
		setLine(rec.arrow[2], tip, tip - d2 * len, 3, c.color, c.alpha)
		if S.distance then
			local l = rec.arrowLbl
			local d = math.floor((pos - cam.CFrame.Position).Magnitude * STUD_TO_M + 0.5)
			l.Text = d .. "m"
			style(l, c, c.textSize - 1, WHITE)
			l.AnchorPoint = Vector2.new(0.5, 0.5)
			local lp = tip - dir * (len + 14)
			l.Position = UDim2.fromOffset(lp.X, lp.Y)
			l.Visible = true
		else
			rec.arrowLbl.Visible = false
		end
	end

	local function drawPlayer(rec, player, ch, hum, rootPart, cam, vp, fr)
		local c = rec.c
		c.player, c.ch, c.hum, c.rootPart, c.cam, c.vp, c.fr = player, ch, hum, rootPart, cam, vp, fr
		local mh = hum.MaxHealth
		c.ratio = (mh == math.huge or mh <= 0) and 1 or math.clamp(hum.Health / mh, 0, 1)
		c.alpha = 1 - S.espAlpha / 100
		c.textSize = S.espTextSize
		c.stroke = S.textOutline and 0.4 or 1

		local color = baseColor(c, fr)
		if fr.hidden then
			-- color distinto cuando hay una pared en medio (el rayo se repite como mucho cada 0.12 s por jugador)
			if fr.now - (rec.visAt or 0) > 0.12 then
				rec.visAt = fr.now
				rec.visible = lineOfSightClear(ch, ch:FindFirstChild("Head") or rootPart)
			end
			if rec.visible == false then
				color = fr.hidden
			end
		end
		c.color = color

		drawChams(rec, c)

		local needRect = S.box or S.health or S.name or S.username or S.distance or S.weapon or S.lines
		c.hasRect = needRect and computeBox(rec, c) or false
		c.bottomY = c.hasRect and (c.maxY + 2) or 0
		drawBox(rec, c)
		drawHealth(rec, c)
		drawTexts(rec, c)
		drawLines(rec, c)
		drawHead(rec, c)
		drawSkeleton(rec, c)
		drawViewLine(rec, c)
		drawArrow(rec, c)
	end

	espStep = function()
		if not refreshCamera() then
			return
		end
		local camPos = camera.CFrame.Position
		local vp = camera.ViewportSize
		local maxStuds = S.espDist / STUD_TO_M
		local now = os.clock()
		local hiddenName = S.espHidden
		local fr = {
			now = now,
			rainbow = Color3.fromHSV((now * 0.2) % 1, 0.75, 1),
			hidden = (hiddenName and hiddenName ~= "Same as visible") and namedColor(hiddenName) or nil,
			mouse = nil,
		}
		for _, player in ipairs(Players:GetPlayers()) do
			local rec = espRecords[player]
			local show, ch, hum, rootPart = false, nil, nil, nil
			if S.esp and (player ~= LocalPlayer or S.espSelf) then
				ch, hum, rootPart = getCharacter(player)
				if ch and hum.Health > 0 then
					local teammate = player ~= LocalPlayer and sameTeam(player)
					if not (S.espTeam and teammate) and (rootPart.Position - camPos).Magnitude <= maxStuds then
						show = true
					end
				end
			end
			if show then
				if not rec then
					rec = newEspRecord()
					espRecords[player] = rec
				end
				rec.root.Visible = true
				drawPlayer(rec, player, ch, hum, rootPart, camera, vp, fr)
			elseif rec then
				hideRecord(rec)
			end
		end
	end

	removeEsp = function(player)
		local rec = espRecords[player]
		if rec then
			rec.root:Destroy()
			if rec.hl then
				rec.hl:Destroy()
			end
			espRecords[player] = nil
		end
		local dot = radarDots[player]
		if dot then
			dot:Destroy()
			radarDots[player] = nil
		end
	end
end
track(Players.PlayerRemoving:Connect(removeEsp))

--------------------------------------------------------------------------
-- RADAR
--------------------------------------------------------------------------
local function radarStep()
	if not S.radar or not camera then
		return
	end
	local cf = camera.CFrame
	local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
	if look.Magnitude < 1e-3 then
		look = Vector3.new(0, 0, -1)
	else
		look = look.Unit
	end
	local right = look:Cross(Vector3.new(0, 1, 0))
	local radius = S.radarSize / 2
	local limit = radius - 6
	local scale = limit / (S.radarRange / STUD_TO_M)
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local dot = radarDots[player]
			local ch, hum, rootPart = getCharacter(player)
			if ch and hum.Health > 0 and not (S.espTeam and sameTeam(player)) then
				if not dot then
					dot = create("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Size = UDim2.fromOffset(6, 6),
						BackgroundColor3 = THEME.danger,
						BorderSizePixel = 0,
						Parent = radar,
					}, { cornerFull() })
					radarDots[player] = dot
				end
				local d = rootPart.Position - cf.Position
				local px, py = d:Dot(right) * scale, -d:Dot(look) * scale
				local mag = math.sqrt(px * px + py * py)
				if mag > limit then
					px, py = px * limit / mag, py * limit / mag
				end
				dot.Position = UDim2.new(0.5, px, 0.5, py)
				dot.Visible = true
			elseif dot then
				dot.Visible = false
			end
		end
	end
end

--------------------------------------------------------------------------
-- MUNDO: FOV de camara, fullbright, sin niebla, sin sombras
--------------------------------------------------------------------------
local World = { saved = {}, fov = nil }
local FULLBRIGHT_KEYS = { "Brightness", "Ambient", "OutdoorAmbient" }
local NOFOG_KEYS = { "FogEnd", "FogStart" }
local SHADOW_KEYS = { "GlobalShadows" }

-- Guarda el valor original de un grupo justo antes de tocarlo por primera vez
local function saveGroup(group, keys)
	if World.saved[group] then
		return
	end
	local t = {}
	for _, k in ipairs(keys) do
		t[k] = Lighting[k]
	end
	if group == "fog" then
		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		if atm then
			t.atm = atm
			t.atmDensity = atm.Density
			t.atmHaze = atm.Haze
		end
	end
	World.saved[group] = t
end

local function restoreGroup(group, keys)
	local t = World.saved[group]
	if not t then
		return
	end
	World.saved[group] = nil
	for _, k in ipairs(keys) do
		Lighting[k] = t[k]
	end
	if t.atm and t.atm.Parent then
		t.atm.Density = t.atmDensity
		t.atm.Haze = t.atmHaze
	end
end

local function onFullbright(v)
	if not v then
		restoreGroup("fullbright", FULLBRIGHT_KEYS)
	end
end
local function onNoFog(v)
	if not v then
		restoreGroup("fog", NOFOG_KEYS)
	end
end
local function onNoShadows(v)
	if not v then
		restoreGroup("shadows", SHADOW_KEYS)
	end
end
local function onFovChanger(v)
	if not v and World.fov and camera then
		camera.FieldOfView = World.fov
		World.fov = nil
	end
end

local function worldStep()
	if S.fullbright then
		saveGroup("fullbright", FULLBRIGHT_KEYS)
		Lighting.Brightness = 2
		Lighting.Ambient = Color3.fromRGB(190, 190, 190)
		Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
	end
	if S.noFog then
		saveGroup("fog", NOFOG_KEYS)
		Lighting.FogEnd = 1e6
		Lighting.FogStart = 0
		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		if atm then
			atm.Density = 0
			atm.Haze = 0
		end
	end
	if S.noShadows then
		saveGroup("shadows", SHADOW_KEYS)
		Lighting.GlobalShadows = false
	end
	if S.fovChanger and camera then
		World.fov = World.fov or camera.FieldOfView
		camera.FieldOfView = S.camFov
	end
end

--------------------------------------------------------------------------
-- MODIFICACIONES DE ARMA
-- Un ADAPTER definido (ADAPTERS.NoRecoil, NoSpread, InfiniteAmmo, RapidFire, InstantReload) siempre manda.
-- Sin adapter se usa el modo AUTO: busca campos con nombres de arma (Recoil, Spread, Ammo, Reload, FireRate...) en
-- tablas de configuracion visibles (getgc / modulos ya cargados) y en los valores y atributos de los Tool.
-- Es heuristico: no esta verificado en ningun juego concreto y no puede con logica validada en el servidor.
--------------------------------------------------------------------------
do
	local R = WEAPON_RULES
	local FEATURES = {
		noRecoil = { adapter = "NoRecoil", label = "No recoil" },
		noSpread = { adapter = "NoSpread", label = "No spread" },
		infAmmo = { adapter = "InfiniteAmmo", label = "Infinite ammo" },
		rapidFire = { adapter = "RapidFire", label = "Rapid fire" },
		instReload = { adapter = "InstantReload", label = "Instant reload" },
	}
	local CAT_FEATURE = {
		recoil = "noRecoil", spread = "noSpread", ammoCur = "infAmmo", ammoRes = "infAmmo",
		fireDelay = "rapidFire", fireRate = "rapidFire", reload = "instReload",
	}
	local FEATURE_CATS = {
		noRecoil = { "recoil" }, noSpread = { "spread" }, infAmmo = { "ammoCur", "ammoRes" },
		rapidFire = { "fireDelay", "fireRate" }, instReload = { "reload" },
	}
	local function set(list)
		local s = {}
		for _, v in ipairs(list) do
			s[v] = true
		end
		return s
	end
	local AMMO_CUR, AMMO_RES, AMMO_MAX = set(R.ammoCurrent), set(R.ammoReserve), set(R.ammoMax)
	local FIRE_RATE_WORDS = { "firerate", "rateoffire", "rpm", "shotspersecond" }
	local MIN_DELAY = 0.005
	local RELOAD_TARGET = 0.02
	Weapon.features = FEATURES
	Weapon.waiters = {}
	Weapon.patched = {}
	Weapon.found = nil
	Weapon.lastScan = -100

	local function has(n, list)
		for i = 1, #list do
			if string.find(n, list[i], 1, true) then
				return true
			end
		end
		return false
	end
	local function norm(k)
		return (string.gsub(string.lower(k), "[%s_%-%.]", ""))
	end

	-- categoria de un campo ya normalizado: recoil | spread | reload | fireRate | fireDelay | ammoCur | ammoRes | ammoMax
	local function classify(n)
		if string.find(n, "recoil", 1, true) then
			return (not has(n, R.dynamics)) and "recoil" or nil
		end
		if has(n, R.spread) then
			return (not has(n, R.dynamics)) and "spread" or nil
		end
		if string.find(n, "reload", 1, true) then
			return (has(n, R.reloadNeed) and not has(n, R.reloadNot)) and "reload" or nil
		end
		if AMMO_MAX[n] then
			return "ammoMax"
		end
		if AMMO_RES[n] then
			return "ammoRes"
		end
		if AMMO_CUR[n] then
			return "ammoCur"
		end
		if string.find(n, "ammo", 1, true) and not has(n, R.ammoNot) then
			if string.find(n, "max", 1, true) then
				return "ammoMax"
			end
			if has(n, R.ammoResWords) then
				return "ammoRes"
			end
			return "ammoCur"
		end
		if has(n, FIRE_RATE_WORDS) and not has(n, R.fireNot) then
			return "fireRate"
		end
		if n == "delay" or n == "cooldown" or n == "interval" then
			return "fireDelay"
		end
		if has(n, R.fireDelay) and has(n, R.fireWho) and not has(n, R.fireNot) then
			return "fireDelay"
		end
		return nil
	end
	Weapon.classify = function(name)
		return classify(norm(name))
	end

	local function numberLike(v)
		local tv = typeof(v)
		if tv == "number" then
			return v == v and v ~= math.huge and v ~= -math.huge
		end
		return tv == "Vector3" or tv == "Vector2" or tv == "NumberRange"
	end

	local function newFound()
		local f = { count = 0 }
		for cat in pairs(CAT_FEATURE) do
			f[cat] = {}
		end
		return f
	end

	local function addRec(found, rec)
		local list = found[rec.cat]
		list[#list + 1] = rec
		found.count = found.count + 1
	end

	local function collectLeaves(t, cat, found, depth, budget)
		local k, v = next(t)
		while k ~= nil do
			if budget.n <= 0 then
				return
			end
			if numberLike(v) then
				budget.n = budget.n - 1
				addRec(found, { kind = "t", t = t, k = k, orig = v, cat = cat })
			elseif type(v) == "table" and depth < 2 then
				collectLeaves(v, cat, found, depth + 1, budget)
			end
			k, v = next(t, k)
		end
	end

	-- una tabla cuenta como "config de arma" si tiene al menos 1 campo modificable y 2 campos del vocabulario de armas
	local function scanOne(t, found, own, seen)
		if own[t] or seen[t] then
			return
		end
		seen[t] = true
		local patchable, extra, n = 0, 0, 0
		local hits, maxKey = {}, nil
		local k, v = next(t)
		while k ~= nil do
			n = n + 1
			if n > 300 then
				return -- una tabla enorme no es la config de un arma
			end
			if type(k) == "string" then
				local nk = norm(k)
				local cat = classify(nk)
				if cat then
					patchable = patchable + 1
					hits[#hits + 1] = { k, v, cat }
					if cat == "ammoMax" and type(v) == "number" and maxKey == nil then
						maxKey = k
					end
				elseif has(nk, R.extra) then
					extra = extra + 1
				end
			end
			k, v = next(t, k)
		end
		if patchable < 1 or patchable + extra < 2 then
			return
		end
		for _, h in ipairs(hits) do
			local key, val, cat = h[1], h[2], h[3]
			if cat ~= "ammoMax" then
				if numberLike(val) then
					addRec(found, { kind = "t", t = t, k = key, orig = val, cat = cat, maxKey = (cat == "ammoCur") and maxKey or nil })
				elseif type(val) == "table" and (cat == "recoil" or cat == "spread") then
					collectLeaves(val, cat, found, 1, { n = 500 })
				end
			end
		end
	end

	-- subtablas de un modulo ya cargado (p. ej. Weapons = { AK = { Recoil = 3, ... } })
	local function scanTree(t, found, own, seen, depth)
		scanOne(t, found, own, seen)
		if depth >= 3 then
			return
		end
		local k, v = next(t)
		local n = 0
		while k ~= nil do
			n = n + 1
			if n > 400 then
				return
			end
			if type(v) == "table" then
				scanTree(v, found, own, seen, depth + 1)
			end
			k, v = next(t, k)
		end
	end

	local function scanTool(tool, found)
		local okA, attrs = pcall(function()
			return tool:GetAttributes()
		end)
		if okA and type(attrs) == "table" then
			for name, v in pairs(attrs) do
				local cat = classify(norm(name))
				if cat and cat ~= "ammoMax" and numberLike(v) then
					addRec(found, { kind = "a", inst = tool, name = name, orig = v, cat = cat })
				end
			end
		end
		local okD, desc = pcall(function()
			return tool:GetDescendants()
		end)
		if okD then
			local seenMax
			for i = 1, math.min(#desc, 300) do
				local d = desc[i]
				if d:IsA("NumberValue") or d:IsA("IntValue") then
					local cat = classify(norm(d.Name))
					if cat == "ammoMax" then
						seenMax = seenMax or d
					elseif cat then
						addRec(found, { kind = "v", inst = d, orig = d.Value, cat = cat, maxObj = (cat == "ammoCur") and seenMax or nil })
					end
				end
			end
		end
	end

	local function ownTables()
		local own = { [S] = true, [Controls] = true, [CONFIG] = true, [ADAPTERS] = true, [THEME] = true, [WEAPON_RULES] = true }
		own[Weapon], own[Weapon.features], own[Silent], own[Hitbox], own[EX], own[FEATURES], own[CAT_FEATURE] = true, true, true, true, true, true, true
		own[FEATURE_CATS] = true
		return own
	end

	function Weapon.scan(callback)
		if callback then
			Weapon.waiters[#Weapon.waiters + 1] = callback
		end
		if Weapon.scanning then
			return
		end
		Weapon.scanning = true
		-- se devuelve lo parcheado ANTES de leer: asi "orig" es siempre el valor del juego y no uno ya modificado.
		-- Mientras dura el escaneo no hay lista y Weapon.step no hace nada; al terminar se vuelve a aplicar.
		Weapon.restoreAll()
		Weapon.found = nil
		task.spawn(function()
			local found, seen, own = newFound(), {}, ownTables()
			local steps = 0
			local function tick()
				steps = steps + 1
				if steps % CONFIG.WeaponScanYield == 0 then
					task.wait()
				end
			end
			if type(EX.getgc) == "function" then
				local ok, list = pcall(EX.getgc, true)
				if ok and type(list) == "table" then
					for i = 1, #list do
						if unloaded then
							break
						end
						local t = list[i]
						if type(t) == "table" then
							pcall(scanOne, t, found, own, seen)
						end
						tick()
					end
				end
			end
			if type(EX.getloadedmodules) == "function" and not unloaded then
				local ok, mods = pcall(EX.getloadedmodules)
				if ok and type(mods) == "table" then
					for _, m in ipairs(mods) do
						local okR, res = pcall(require, m)
						if okR and type(res) == "table" then
							pcall(scanTree, res, found, own, seen, 0)
						end
						tick()
					end
				end
			end
			local ch = LocalPlayer.Character
			local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
			for _, holder in ipairs({ ch, backpack }) do
				if holder then
					for _, tool in ipairs(holder:GetChildren()) do
						if tool:IsA("Tool") then
							pcall(scanTool, tool, found)
						end
					end
				end
			end
			Weapon.scanning = false
			Weapon.lastScan = os.clock()
			if unloaded then
				return
			end
			Weapon.found = found
			local waiters = Weapon.waiters
			Weapon.waiters = {}
			for _, cb in ipairs(waiters) do
				pcall(cb, found)
			end
		end)
	end

	local function readRec(rec)
		if rec.kind == "t" then
			return rawget(rec.t, rec.k)
		elseif rec.kind == "v" then
			return rec.inst.Value
		end
		return rec.inst:GetAttribute(rec.name)
	end

	local function writeRec(rec, v)
		local ok = pcall(function()
			if rec.kind == "t" then
				rawset(rec.t, rec.k, v)
			elseif rec.kind == "v" then
				rec.inst.Value = v
			else
				rec.inst:SetAttribute(rec.name, v)
			end
		end)
		if not ok and rec.kind == "t" and type(EX.setreadonly) == "function" then
			pcall(EX.setreadonly, rec.t, false)
			ok = pcall(rawset, rec.t, rec.k, v)
		end
		return ok
	end

	-- valor al que debe ir el campo; nil = no tocar
	local function targetFor(rec)
		local orig, cat = rec.orig, rec.cat
		local tv = typeof(orig)
		if cat == "recoil" or cat == "spread" then
			if tv == "number" then
				return 0
			elseif tv == "Vector3" then
				return Vector3.new(0, 0, 0)
			elseif tv == "Vector2" then
				return Vector2.new(0, 0)
			end
			return NumberRange.new(0, 0)
		end
		if tv ~= "number" then
			return nil
		end
		if cat == "reload" then
			return (orig > RELOAD_TARGET) and RELOAD_TARGET or nil
		end
		local mult = math.max(1, S.rapidMult or 1)
		if cat == "fireDelay" or (cat == "fireRate" and orig < 1) then
			return (orig > MIN_DELAY) and math.max(MIN_DELAY, orig / mult) or nil
		end
		if cat == "fireRate" then
			return orig * mult
		end
		-- municion: se rellena hasta el maximo de su tabla; si no hay, hasta el valor mas alto visto
		local cur = readRec(rec)
		if type(cur) ~= "number" then
			return nil
		end
		rec.peak = math.max(rec.peak or orig, cur)
		local top = rec.peak
		if rec.maxKey then
			local m = rawget(rec.t, rec.maxKey)
			if type(m) == "number" and m > top then
				top = m
			end
		elseif rec.maxObj then
			local m = rec.maxObj.Value
			if type(m) == "number" and m > top then
				top = m
			end
		end
		return (cur < top) and top or nil
	end

	local function applyCats(feature)
		local n = 0
		local found = Weapon.found
		if not found then
			return 0
		end
		for _, cat in ipairs(FEATURE_CATS[feature]) do
			for _, rec in ipairs(found[cat]) do
				local goal = targetFor(rec)
				if goal ~= nil then
					local cur = readRec(rec)
					if cur ~= goal then
						if writeRec(rec, goal) then
							Weapon.patched[rec] = true
							n = n + 1
						end
					else
						Weapon.patched[rec] = true
					end
				elseif Weapon.patched[rec] then
					n = n + 1
				end
			end
		end
		return n
	end

	local function featureCount(feature)
		local found, n = Weapon.found, 0
		if found then
			for _, cat in ipairs(FEATURE_CATS[feature]) do
				n = n + #found[cat]
			end
		end
		return n
	end

	local function restoreRec(rec)
		-- la municion es un estado, no un ajuste: no se vuelve al valor del escaneo
		if rec.cat ~= "ammoCur" and rec.cat ~= "ammoRes" then
			local cur = readRec(rec)
			if cur ~= rec.orig then
				writeRec(rec, rec.orig)
			end
		end
		Weapon.patched[rec] = nil
	end

	function Weapon.restoreFeature(feature)
		local found = Weapon.found
		if not found then
			return
		end
		for _, cat in ipairs(FEATURE_CATS[feature]) do
			for _, rec in ipairs(found[cat]) do
				if Weapon.patched[rec] then
					restoreRec(rec)
				end
			end
		end
	end

	function Weapon.restoreAll()
		for rec in pairs(Weapon.patched) do
			restoreRec(rec)
		end
		Weapon.patched = {}
	end

	function Weapon.autoEnabled()
		for feature, def in pairs(FEATURES) do
			if S[feature] and type(ADAPTERS[def.adapter]) ~= "function" then
				return true
			end
		end
		return false
	end

	function Weapon.reapply()
		local total = 0
		for feature, def in pairs(FEATURES) do
			if S[feature] and type(ADAPTERS[def.adapter]) ~= "function" then
				total = total + applyCats(feature)
			end
		end
		Weapon.total = total
		Weapon.refreshStatus()
		return total
	end

	function Weapon.statusText()
		if Weapon.scanning then
			return "Weapon mods (AUTO): scanning..."
		end
		if not Weapon.found then
			return "Weapon mods (AUTO): not scanned yet. An ADAPTER always wins over AUTO."
		end
		local f = Weapon.found
		return string.format(
			"Weapon mods (AUTO): found %d fields (recoil %d, spread %d, ammo %d, fire %d, reload %d), %d patched now.",
			f.count, #f.recoil, #f.spread, #f.ammoCur + #f.ammoRes, #f.fireDelay + #f.fireRate, #f.reload, Weapon.total or 0
		)
	end

	function Weapon.refreshStatus()
		if Weapon.statusLabel then
			Weapon.statusLabel.Text = Weapon.statusText()
		end
	end

	-- onChange de los 5 checkboxes
	function Weapon.setFeature(feature, on)
		local def = FEATURES[feature]
		local adapter = ADAPTERS[def.adapter]
		if type(adapter) == "function" then
			local ok, err = pcall(adapter, on, S.rapidMult)
			if not ok then
				toast("ADAPTERS." .. def.adapter .. " failed")
				warn("[Fluorite] ADAPTERS." .. def.adapter .. ": " .. tostring(err))
			end
			return
		end
		if not on then
			Weapon.restoreFeature(feature)
			Weapon.reapply()
			return
		end
		local function finish()
			if not S[feature] or unloaded then
				return
			end
			Weapon.reapply()
			local n = featureCount(feature)
			if n > 0 then
				toast(def.label .. ": " .. n .. " field" .. (n == 1 and "" or "s") .. " found (AUTO)")
			else
				toast(def.label .. ": nothing found - fill ADAPTERS." .. def.adapter)
			end
		end
		if Weapon.found == nil then
			Weapon.scan(finish)
		else
			finish()
		end
	end

	-- boton "Rescan weapons" y al equipar un Tool
	function Weapon.rescan(quiet)
		Weapon.scan(function()
			Weapon.reapply()
			if not quiet then
				toast("Weapons rescanned: " .. (Weapon.found and Weapon.found.count or 0) .. " fields")
			end
		end)
	end

	function Weapon.step(dt)
		if unloaded or not Weapon.found then
			return
		end
		Weapon.acc = Weapon.acc + dt
		if S.infAmmo and type(ADAPTERS.InfiniteAmmo) ~= "function" then
			applyCats("infAmmo")
		end
		if Weapon.acc >= 0.3 then
			Weapon.acc = 0
			for feature, def in pairs(FEATURES) do
				if feature ~= "infAmmo" and S[feature] and type(ADAPTERS[def.adapter]) ~= "function" then
					applyCats(feature)
				end
			end
		end
	end

	local function watchCharacter(ch)
		if Weapon.charConn then
			Weapon.charConn:Disconnect()
			Weapon.charConn = nil
		end
		if not ch then
			return
		end
		Weapon.charConn = ch.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and not Weapon.rescanQueued and Weapon.autoEnabled() and os.clock() - Weapon.lastScan > 3 then
				Weapon.rescanQueued = true
				task.delay(0.35, function()
					Weapon.rescanQueued = false
					if not unloaded and Weapon.autoEnabled() then
						Weapon.rescan(true)
					end
				end)
			end
		end)
	end
	watchCharacter(LocalPlayer.Character)
	track(LocalPlayer.CharacterAdded:Connect(watchCharacter))
end

--------------------------------------------------------------------------
-- EXPANSOR DE HITBOX
-- Agranda localmente las partes de los demas jugadores. Solo ayuda si el juego decide los impactos en el cliente.
--------------------------------------------------------------------------
do
	local PARTS = {
		["Head"] = { Head = true },
		["Root"] = { HumanoidRootPart = true },
		["Torso"] = { UpperTorso = true, LowerTorso = true, Torso = true },
		["Head + Root"] = { Head = true, HumanoidRootPart = true },
	}

	local function restorePart(part)
		local o = Hitbox.orig[part]
		if not o then
			return
		end
		Hitbox.orig[part] = nil
		pcall(function()
			part.Size = o.Size
			part.Transparency = o.Transparency
			part.CanCollide = o.CanCollide
			part.Material = o.Material
			part.Color = o.Color
			part.Massless = o.Massless
		end)
	end

	local function restoreChar(ch)
		Hitbox.chars[ch] = nil
		for _, p in ipairs(ch:GetChildren()) do
			if p:IsA("BasePart") and Hitbox.orig[p] then
				restorePart(p)
			end
		end
	end
	Hitbox.restoreChar = restoreChar

	function Hitbox.restoreAll()
		for ch in pairs(Hitbox.chars) do
			restoreChar(ch)
		end
	end

	local function expandPart(part, size, transp)
		local o = Hitbox.orig[part]
		if not o then
			o = {
				Size = part.Size, Transparency = part.Transparency, CanCollide = part.CanCollide,
				Material = part.Material, Color = part.Color, Massless = part.Massless,
			}
			Hitbox.orig[part] = o
		end
		if part.Size ~= size then
			part.Size = size
		end
		if part.Transparency ~= transp then
			part.Transparency = transp
		end
		if part.CanCollide then
			part.CanCollide = false
		end
		if not part.Massless then
			part.Massless = true
		end
		if transp < 1 then
			if part.Material ~= Enum.Material.Neon then
				part.Material = Enum.Material.Neon
			end
			if part.Color ~= THEME.accent then
				part.Color = THEME.accent
			end
		else
			if part.Material ~= o.Material then
				part.Material = o.Material
			end
			if part.Color ~= o.Color then
				part.Color = o.Color
			end
		end
	end

	function Hitbox.step()
		if unloaded then
			return
		end
		if not S.hbExp then
			if next(Hitbox.chars) ~= nil then
				Hitbox.restoreAll()
			end
			return
		end
		local s = S.hbSize
		local size = Vector3.new(s, s, s)
		local transp = math.clamp(S.hbTransp / 100, 0, 1)
		local want = PARTS[S.hbPart] or PARTS["Head"]
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer then
				local ch, hum = getCharacter(player)
				if ch and hum.Health > 0 and not (S.hbTeam and sameTeam(player)) then
					Hitbox.chars[ch] = true
					for _, p in ipairs(ch:GetChildren()) do
						if p:IsA("BasePart") then
							if want[p.Name] then
								expandPart(p, size, transp)
							elseif Hitbox.orig[p] then
								restorePart(p) -- cambio de "Part" mientras estaba activo
							end
						end
					end
				elseif ch and Hitbox.chars[ch] then
					restoreChar(ch)
				end
			end
		end
	end

	track(Players.PlayerRemoving:Connect(function(player)
		local ch = player.Character
		if ch and Hitbox.chars[ch] then
			restoreChar(ch)
		end
	end))
end

--------------------------------------------------------------------------
-- MOVIMIENTO / UTILIDADES DEL PERSONAJE
--------------------------------------------------------------------------
local Move = { speed = setmetatable({}, { __mode = "k" }), jump = setmetatable({}, { __mode = "k" }) }
local Fly = { on = false, prevPlatformStand = false }
local Noclip = { touched = setmetatable({}, { __mode = "k" }) }

local function restoreSpeed(hum)
	local v = Move.speed[hum]
	if v ~= nil then
		Move.speed[hum] = nil
		hum.WalkSpeed = v
	end
end
local function restoreJump(hum)
	local v = Move.jump[hum]
	if v then
		Move.jump[hum] = nil
		hum.UseJumpPower = v.UseJumpPower
		hum.JumpPower = v.JumpPower
		hum.JumpHeight = v.JumpHeight
	end
end
local function onSpeedToggle(v)
	if not v then
		local hum = localHumanoid()
		if hum then
			restoreSpeed(hum)
		end
	end
end
local function onJumpToggle(v)
	if not v then
		local hum = localHumanoid()
		if hum then
			restoreJump(hum)
		end
	end
end

local function stopFly()
	if not Fly.on then
		return
	end
	Fly.on = false
	local hum, rootPart = localHumanoid()
	if hum then
		hum.PlatformStand = Fly.prevPlatformStand
	end
	if rootPart then
		rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	end
end
local function onFlyToggle(v)
	if not v then
		stopFly()
	end
end

-- Devuelve CanCollide = true solo a las partes que este script desactivo
local function restoreNoclip()
	for part in pairs(Noclip.touched) do
		if part.Parent then
			part.CanCollide = true
		end
	end
	Noclip.touched = setmetatable({}, { __mode = "k" })
end
local function onNoclipToggle(v)
	if not v then
		restoreNoclip()
	end
end

local function movementStep(dt)
	if unloaded then
		return
	end
	local hum, rootPart = localHumanoid()
	if not hum then
		return
	end
	if S.speed then
		if Move.speed[hum] == nil then
			Move.speed[hum] = hum.WalkSpeed
		end
		hum.WalkSpeed = S.walkSpeed
	end
	if S.jump then
		if Move.jump[hum] == nil then
			Move.jump[hum] = { UseJumpPower = hum.UseJumpPower, JumpPower = hum.JumpPower, JumpHeight = hum.JumpHeight }
		end
		hum.UseJumpPower = true
		hum.JumpPower = S.jumpPower
	end
	if S.god and hum.Health > 0 and hum.Health < hum.MaxHealth then
		hum.Health = hum.MaxHealth
	end

	if S.fly and rootPart and hum.Health > 0 and camera then
		if not Fly.on then
			Fly.on = true
			Fly.prevPlatformStand = hum.PlatformStand
			hum.PlatformStand = true
		end
		local camCF = camera.CFrame
		local look = camCF.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		local flatRight = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
		if flatLook.Magnitude > 1e-3 then
			flatLook = flatLook.Unit
		end
		if flatRight.Magnitude > 1e-3 then
			flatRight = flatRight.Unit
		end
		local move = hum.MoveDirection
		local dir = look * move:Dot(flatLook) + camCF.RightVector * move:Dot(flatRight)
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			dir = dir + Vector3.new(0, 1, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
			dir = dir - Vector3.new(0, 1, 0)
		end
		if flatLook.Magnitude > 1e-3 then
			rootPart.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + flatLook)
		end
		rootPart.AssemblyLinearVelocity = dir * S.flySpeed + Vector3.new(0, workspace.Gravity * dt, 0)
		rootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
	elseif Fly.on then
		stopFly()
	end
end

local function noclipStep()
	if not S.noclip or unloaded then
		return
	end
	local ch = LocalPlayer.Character
	if not ch then
		return
	end
	for _, part in ipairs(ch:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			Noclip.touched[part] = true
			part.CanCollide = false
		end
	end
end

track(UserInputService.JumpRequest:Connect(function()
	if S.infJump then
		local hum = localHumanoid()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end))

if VirtualUser then
	track(LocalPlayer.Idled:Connect(function()
		if S.antiAfk then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end))
end

local function teleportToSpawn()
	local _, rootPart = localHumanoid()
	if not rootPart then
		toast("No character found")
		return
	end
	local spawnPart = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if not spawnPart then
		toast("No SpawnLocation found in this game")
		return
	end
	rootPart.CFrame = spawnPart.CFrame + Vector3.new(0, 4, 0)
	toast("Teleported to spawn")
end

local function respawn()
	local hum = localHumanoid()
	if hum then
		hum.Health = 0
	end
end

-- Devuelve todo a como estaba (se llama al hacer Unload o si se vuelve a ejecutar el script)
restoreAll = function()
	restoreGroup("fullbright", FULLBRIGHT_KEYS)
	restoreGroup("fog", NOFOG_KEYS)
	restoreGroup("shadows", SHADOW_KEYS)
	if World.fov and camera then
		camera.FieldOfView = World.fov
		World.fov = nil
	end
	local hum = localHumanoid()
	if hum then
		restoreSpeed(hum)
		restoreJump(hum)
	end
	restoreNoclip()
	stopFly()
	Silent.disable(true)
	Hitbox.restoreAll()
	Weapon.restoreAll()
	if Weapon.charConn then
		Weapon.charConn:Disconnect()
		Weapon.charConn = nil
	end
	for _, key in ipairs({ "NoRecoil", "NoSpread", "InfiniteAmmo", "RapidFire", "InstantReload" }) do
		if type(ADAPTERS[key]) == "function" then
			pcall(ADAPTERS[key], false)
		end
	end
end

--------------------------------------------------------------------------
-- CONFIGS (guardar / cargar / resetear)
--------------------------------------------------------------------------
local memStore = {}

local function fsAvailable()
	return typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function"
end

local function configPath(slot)
	return CONFIG.ConfigFolder .. "/config_" .. tostring(slot) .. ".json"
end

local function saveConfig()
	local slot = S.configSlot or "1"
	local data = {}
	for id in pairs(Controls) do
		if id ~= "configSlot" then
			data[id] = S[id]
		end
	end
	local json = HttpService:JSONEncode(data)
	if fsAvailable() then
		local ok = pcall(function()
			if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder(CONFIG.ConfigFolder) then
				makefolder(CONFIG.ConfigFolder)
			end
			writefile(configPath(slot), json)
		end)
		if ok then
			toast("Config " .. slot .. " saved to file")
			return
		end
	end
	memStore[slot] = json
	toast("Config " .. slot .. " saved (this session only)")
end

local function loadConfig()
	local slot = S.configSlot or "1"
	local json = nil
	if fsAvailable() then
		pcall(function()
			if isfile(configPath(slot)) then
				json = readfile(configPath(slot))
			end
		end)
	end
	json = json or memStore[slot]
	if not json then
		toast("Config " .. slot .. " is empty")
		return
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(json)
	end)
	if not ok or type(data) ~= "table" then
		toast("Config " .. slot .. " is corrupted")
		return
	end
	UI.loading = true
	for id, v in pairs(data) do
		local ctl = Controls[id]
		if ctl and id ~= "configSlot" then
			ctl.set(v)
		end
	end
	UI.loading = false
	-- aimbot y silent aim no pueden estar activos a la vez (por si el archivo se edito a mano)
	if S.aimbot and S.silent then
		Controls.silent.set(false)
	end
	toast("Config " .. slot .. " loaded")
end

local function resetConfig()
	UI.loading = true
	for id, ctl in pairs(Controls) do
		if id ~= "configSlot" then
			ctl.set(ctl.default)
		end
	end
	UI.loading = false
	toast("Config reset to defaults")
end

--------------------------------------------------------------------------
-- PRESETS DEL ESP
--------------------------------------------------------------------------
local ESP_PRESET_NAMES = { "Custom", "Classic", "Minimal", "Full", "Neon", "Clean", "Chams only" }
local ESP_STYLE_IDS = {
	"box", "boxStyle", "boxFill", "boxFillAlpha", "boxOutline", "boxThick",
	"name", "username", "distance", "weapon", "espTextSize", "textOutline",
	"health", "healthPos", "healthStyle", "healthText", "healthThick",
	"skeleton", "skelThick", "headDot", "headCircle",
	"lines", "linePos", "lineTarget", "lineThick", "viewLine", "viewLen", "arrows", "arrowSize", "arrowRadius",
	"chams", "chamsFill", "chamsOutline", "chamsDepth", "espColor", "espHidden", "espAlpha",
}
local ESP_PRESETS = {}
do
	local base = {
		box = true, boxStyle = "2D", boxFill = false, boxOutline = true,
		name = true, username = false, distance = true, weapon = false,
		health = true, healthPos = "Left", healthStyle = "Gradient", healthText = false,
		skeleton = false, headDot = false, headCircle = false,
		lines = false, arrows = false, viewLine = false,
		chams = false, espColor = "Accent",
	}
	local function preset(over)
		local t = {}
		for k, v in pairs(base) do
			t[k] = v
		end
		for k, v in pairs(over) do
			t[k] = v
		end
		return t
	end
	ESP_PRESETS.Classic = preset({})
	ESP_PRESETS.Minimal = preset({ boxStyle = "Corner", boxOutline = false, distance = false, health = false, espColor = "White" })
	ESP_PRESETS.Full = preset({
		boxFill = true, boxFillAlpha = 20, username = true, weapon = true, healthText = true,
		skeleton = true, headCircle = true, lines = true, arrows = true,
	})
	ESP_PRESETS.Neon = preset({
		boxStyle = "Rounded", boxFill = true, boxFillAlpha = 25, healthPos = "Right", skeleton = true, headCircle = true,
		arrows = true, chams = true, chamsFill = 20, chamsOutline = 100, espColor = "Cyan",
	})
	ESP_PRESETS.Clean = preset({ boxStyle = "3D", boxOutline = false, healthPos = "Bottom", healthStyle = "Solid", espColor = "White" })
	ESP_PRESETS["Chams only"] = preset({
		box = false, name = false, health = false, distance = false, chams = true, chamsFill = 40, chamsOutline = 100,
	})
end

local function applyEspPreset(name)
	local p = ESP_PRESETS[name]
	if not p or UI.loading then
		return
	end
	UI.applyingPreset = true
	for id, v in pairs(p) do
		local ctl = Controls[id]
		if ctl then
			ctl.set(v)
		end
	end
	UI.applyingPreset = false
end

-- tocar cualquier opcion de estilo pasa el preset a "Custom"
local function watchEspStyle()
	for _, id in ipairs(ESP_STYLE_IDS) do
		local ctl = Controls[id]
		if ctl then
			local rawSet = ctl.set
			ctl.set = function(v)
				local before = ctl.get()
				rawSet(v)
				if ctl.get() ~= before and not UI.applyingPreset and not UI.loading and S.espPreset ~= "Custom" then
					Controls.espPreset.set("Custom")
				end
			end
		end
	end
end

--------------------------------------------------------------------------
-- COMPUERTAS (opciones que dependen del entorno)
--------------------------------------------------------------------------
local function silentGate()
	if type(EX.hookmetamethod) ~= "function" then
		return "locked", "EXECUTOR", "Silent aim needs an executor with hookmetamethod"
	end
	return "ok"
end

local function weaponGate(feature)
	return function()
		if type(ADAPTERS[Weapon.features[feature].adapter]) == "function" then
			return "ok", "ADAPTER"
		end
		return "auto", "AUTO"
	end
end

--------------------------------------------------------------------------
-- PAGINAS
--------------------------------------------------------------------------
local function buildAimbot(page)
	makeSection(page, "Aimbot")
	makeCheck(page, "aimbot", "Aimbot", false, function(v)
		if v and S.silent then
			Controls.silent.set(false) -- aimbot y silent aim se excluyen
		end
		updateAimButton()
	end)
	makeDropdown(page, "aimMethod", "Aiming method", { "Vectored", "Constant" }, "Vectored")
	makeDropdown(page, "aimActivation", "Activation", { "Always", "Hold button", "Right mouse" }, "Always", function()
		updateAimButton()
	end)

	makeSection(page, "Silent aim")
	makeCheck(page, "silent", "Silent aim", false, function(v)
		if v then
			if S.aimbot then
				Controls.aimbot.set(false)
			end
			if not Silent.enable() then
				Controls.silent.set(false)
				return
			end
		else
			Silent.disable(false)
		end
		updateAimButton()
	end, { gate = silentGate })
	makeDropdown(page, "silentMethod", "Silent method", { "All", "Mouse", "Raycast", "Camera" }, "All")
	makeSlider(page, "silentChance", "Hit chance", 1, 100, 100, "%")
	Silent.statusLabel = makeInfo(page, Silent.statusText())

	makeSection(page, "Targeting")
	makeDropdown(page, "hitbox", "Hitbox", { "Head", "Chest", "Body", "Nearest", "Randomized" }, "Randomized")
	makeDropdown(page, "priority", "Target priority", { "Closest to crosshair", "Closest distance", "Lowest health" }, "Closest to crosshair")
	makeDropdown(page, "fovOrigin", "FOV origin", { "Screen center", "Mouse" }, "Screen center")
	makeCheck(page, "showFov", "Show FOV circle", false, function(v)
		fovCircle.Visible = v
	end)
	makeSlider(page, "fovRadius", "FOV radius", 30, 400, 150, "px", updateFovCircle)
	makeSlider(page, "aimDist", "Max distance", 20, 500, 200, "m")
	makeCheck(page, "forceLock", "Force lock", false)

	makeSection(page, "Checks")
	makeCheck(page, "visCheck", "Visible check (walls)", true)
	makeCheck(page, "ignoreInvisible", "Ignore invisible targets", true)
	makeCheck(page, "ignoreKnocked", "Ignore knocked targets", true)
	makeCheck(page, "ignoreFF", "Ignore forcefield", true)
	makeCheck(page, "aimTeam", "Ignore teammates", true)

	makeSection(page, "Tuning")
	makeSlider(page, "smooth", "Smoothness", 0, 100, 30, "%")
	makeSlider(page, "aimOffset", "Aim height offset", -50, 50, 0, "", nil, function(v)
		return string.format("%+.1f st", v / 10)
	end)
	makeCheck(page, "prediction", "Target prediction", false)
	makeSlider(page, "predMs", "Prediction lead", 0, 300, 100, "ms")
	makeCheck(page, "showMarker", "Show target marker", true)

	makeSection(page, "Hitbox expander")
	makeCheck(page, "hbExp", "Expand hitboxes", false, function(v)
		if not v then
			Hitbox.restoreAll()
		end
	end)
	makeDropdown(page, "hbPart", "Part", { "Head", "Root", "Torso", "Head + Root" }, "Head")
	makeSlider(page, "hbSize", "Size", 2, 30, 8, " st")
	makeSlider(page, "hbTransp", "Transparency", 0, 100, 70, "%")
	makeCheck(page, "hbTeam", "Ignore teammates", true)
	makeInfo(page, "Only works in games where hits are decided on your client.")
end

local function buildVisuals(page)
	makeSection(page, "ESP")
	makeCheck(page, "esp", "Enable ESP", false)
	makeDropdown(page, "espPreset", "Preset", ESP_PRESET_NAMES, "Classic", applyEspPreset)
	makeCheck(page, "espTeam", "Ignore teammates", true)
	makeSlider(page, "espDist", "Max distance", 20, 1000, 300, "m")
	makeCheck(page, "espSelf", "Test mode (draw on yourself)", false)

	makeSection(page, "Box")
	makeCheck(page, "box", "Box", true)
	makeDropdown(page, "boxStyle", "Box style", { "2D", "Corner", "Rounded", "3D" }, "2D")
	makeCheck(page, "boxFill", "Fill", false)
	makeSlider(page, "boxFillAlpha", "Fill opacity", 5, 80, 25, "%")
	makeCheck(page, "boxOutline", "Black outline", true)
	makeSlider(page, "boxThick", "Thickness", 1, 5, 2, "px")

	makeSection(page, "Text")
	makeCheck(page, "name", "Name", true)
	makeCheck(page, "username", "Username (@)", false)
	makeCheck(page, "distance", "Distance", true)
	makeCheck(page, "weapon", "Equipped tool", false)
	makeSlider(page, "espTextSize", "Text size", 9, 20, 12, "px")
	makeCheck(page, "textOutline", "Text outline", true)

	makeSection(page, "Health")
	makeCheck(page, "health", "Health bar", true)
	makeDropdown(page, "healthPos", "Bar position", { "Left", "Right", "Bottom" }, "Left")
	makeDropdown(page, "healthStyle", "Bar style", { "Gradient", "Solid" }, "Gradient")
	makeCheck(page, "healthText", "Health number", false)
	makeSlider(page, "healthThick", "Bar thickness", 2, 8, 3, "px")

	makeSection(page, "Skeleton & head")
	makeCheck(page, "skeleton", "Skeleton", false)
	makeSlider(page, "skelThick", "Skeleton thickness", 1, 4, 2, "px")
	makeCheck(page, "headDot", "Head dot", false)
	makeCheck(page, "headCircle", "Head circle", false)

	makeSection(page, "Lines & arrows")
	makeCheck(page, "lines", "Snaplines", false)
	makeDropdown(page, "linePos", "Line origin", { "Bottom", "Center", "Top", "Mouse" }, "Bottom")
	makeDropdown(page, "lineTarget", "Line target", { "Bottom", "Center", "Head" }, "Bottom")
	makeSlider(page, "lineThick", "Line thickness", 1, 4, 1, "px")
	makeCheck(page, "viewLine", "Look direction", false)
	makeSlider(page, "viewLen", "Look line length", 3, 40, 10, " st")
	makeCheck(page, "arrows", "Off-screen arrows", false)
	makeSlider(page, "arrowSize", "Arrow size", 8, 30, 14, "px")
	makeSlider(page, "arrowRadius", "Arrow distance", 20, 48, 40, "%")

	makeSection(page, "Chams")
	makeCheck(page, "chams", "Chams (highlight)", false)
	makeSlider(page, "chamsFill", "Fill opacity", 0, 100, 35, "%")
	makeSlider(page, "chamsOutline", "Outline opacity", 0, 100, 100, "%")
	makeDropdown(page, "chamsDepth", "Chams depth", { "Always on top", "Occluded" }, "Always on top")

	makeSection(page, "Colors")
	makeDropdown(page, "espColor", "ESP color", { "Accent", "White", "Red", "Green", "Cyan", "Yellow", "Orange", "Pink", "Purple", "Blue", "Team color", "Health", "Rainbow" }, "Accent")
	makeDropdown(page, "espHidden", "Behind-wall color", { "Same as visible", "Red", "Orange", "Yellow", "Purple", "Blue", "Dark" }, "Same as visible")
	makeSlider(page, "espAlpha", "ESP opacity", 20, 100, 100, "%")
	watchEspStyle()

	makeSection(page, "Radar")
	makeCheck(page, "radar", "Radar", false, function(v)
		radar.Visible = v
	end)
	makeSlider(page, "radarSize", "Radar size", 90, 220, 130, "px", function(v)
		radar.Size = UDim2.fromOffset(v, v)
	end)
	makeSlider(page, "radarRange", "Radar range", 20, 500, 150, "m")

	makeSection(page, "Crosshair")
	makeCheck(page, "crosshair", "Custom crosshair", false, function(v)
		crossRoot.Visible = v
	end)
	makeSlider(page, "crossSize", "Crosshair size", 8, 60, 24, "", updateCrosshair)
	makeDropdown(page, "crossColor", "Crosshair color", { "White", "Green", "Red", "Accent" }, "White", updateCrosshair)

	makeSection(page, "World")
	makeCheck(page, "fovChanger", "Camera FOV changer", false, onFovChanger)
	makeSlider(page, "camFov", "Camera FOV", 40, 120, 90, "")
	makeCheck(page, "fullbright", "Fullbright", false, onFullbright)
	makeCheck(page, "noFog", "No fog", false, onNoFog)
	makeCheck(page, "noShadows", "No shadows", false, onNoShadows)
end

local function buildMisc(page)
	makeSection(page, "Movement")
	makeCheck(page, "speed", "Speed", false, onSpeedToggle)
	makeSlider(page, "walkSpeed", "Walk speed", 16, 200, 32, "")
	makeCheck(page, "jump", "Jump power", false, onJumpToggle)
	makeSlider(page, "jumpPower", "Jump power value", 50, 300, 80, "")
	makeCheck(page, "infJump", "Infinite jump", false)
	makeCheck(page, "noclip", "Noclip", false, onNoclipToggle)
	makeCheck(page, "fly", "Fly", false, onFlyToggle)
	makeSlider(page, "flySpeed", "Fly speed", 10, 200, 60, "")
	makeSection(page, "Survival")
	makeCheck(page, "god", "God mode (client-side)", false)
	makeCheck(page, "antiAfk", "Anti AFK", false)
	makeSection(page, "Actions")
	makeButton(page, "TELEPORT TO SPAWN", teleportToSpawn)
	makeButton(page, "RESPAWN", respawn)
	makeSection(page, "Weapon mods")
	for _, f in ipairs({ "noRecoil", "noSpread", "infAmmo", "rapidFire", "instReload" }) do
		makeCheck(page, f, Weapon.features[f].label, false, function(v)
			Weapon.setFeature(f, v)
		end, { gate = weaponGate(f) })
	end
	makeSlider(page, "rapidMult", "Rapid fire multiplier", 2, 20, 3, "x", function(v)
		if S.rapidFire then
			if type(ADAPTERS.RapidFire) == "function" then
				pcall(ADAPTERS.RapidFire, true, v)
			else
				Weapon.reapply()
			end
		end
	end)
	makeButton(page, "RESCAN WEAPONS", function()
		Weapon.rescan(false)
	end)
	Weapon.statusLabel = makeInfo(page, Weapon.statusText())
end

local function buildSettings(page)
	makeSection(page, "Appearance")
	makeDropdown(page, "menuColor", "Menu color", ACCENT_NAMES, "Orange", function(name)
		setAccent(ACCENTS[name])
	end)
	makeSlider(page, "opacity", "Menu opacity", 50, 100, 100, "%", applyOpacity)
	makeSlider(page, "menuScale", "Menu scale", 70, 120, 100, "%", function(v)
		userScale = v / 100
		updateFit()
	end)
	makeSection(page, "HUD")
	makeCheck(page, "watermark", "Watermark + FPS", false, function(v)
		watermark.Visible = v
	end)
	makeCheck(page, "notif", "Notifications", true)
	makeSection(page, "Config")
	makeDropdown(page, "configSlot", "Config slot", { "1", "2", "3", "4" }, "1")
	makeButton(page, "SAVE CONFIG", saveConfig, true)
	makeButton(page, "LOAD CONFIG", loadConfig, true)
	makeButton(page, "RESET CONFIG", resetConfig)
	makeSection(page, "Script")
	makeInfo(page, "Open the menu with 5 taps using one finger (PC: 5 clicks or RightShift). Unload restores everything this script changed.")
	makeButton(page, "UNLOAD FLUORITE", function()
		gui:Destroy()
	end)
end

--------------------------------------------------------------------------
-- TABS (barra lateral con icono arriba y nombre debajo)
--------------------------------------------------------------------------
local TAB_DEFS = {
	{ name = "Aimbot", icon = "crosshair", desc = "Automatically aim at enemies", build = buildAimbot },
	{ name = "Visuals", icon = "eye", desc = "See players through walls and tweak the view", build = buildVisuals },
	{ name = "Misc", icon = "box", desc = "Movement and utility tools", build = buildMisc },
	{ name = "Settings", icon = "gear", desc = "Customize the menu and your configs", build = buildSettings },
}
local TAB_Y0, TAB_STEP = 60, 70

local indicator = create("Frame", {
	Position = UDim2.new(1, -3, 0, TAB_Y0 + 12),
	Size = UDim2.fromOffset(3, 40),
	BackgroundColor3 = THEME.accent,
	BorderSizePixel = 0,
	Parent = sidebar,
}, { cornerFull() })
onAccent(function(c)
	indicator.BackgroundColor3 = c
end)

local tabs = {}
local currentTab = 0

local function selectTab(i)
	if i == currentTab then
		return
	end
	currentTab = i
	for idx, t in ipairs(tabs) do
		local active = idx == i
		t.page.Visible = active
		if active then
			t.page.Position = UDim2.fromOffset(0, 16)
			tween(t.page, 0.3, { Position = UDim2.fromOffset(0, 0) })
		end
		t.icon.paint(active and THEME.text or THEME.dim, true)
		tween(t.label, 0.2, { TextColor3 = active and THEME.text or THEME.dim })
		tween(t.btn, 0.2, { BackgroundTransparency = active and 0.92 or 1 })
		t.ring.Visible = active
	end
	tween(indicator, 0.3, { Position = UDim2.new(1, -3, 0, TAB_Y0 + (i - 1) * TAB_STEP + 12) }, Enum.EasingStyle.Back)
	headerTitle.Text = string.upper(TAB_DEFS[i].name)
	headerDesc.Text = TAB_DEFS[i].desc
	headerTitle.TextTransparency = 1
	headerDesc.TextTransparency = 1
	tween(headerTitle, 0.3, { TextTransparency = 0 })
	tween(headerDesc, 0.3, { TextTransparency = 0 })
	if closeOpenDropdown then
		closeOpenDropdown()
		closeOpenDropdown = nil
	end
end

for i, def in ipairs(TAB_DEFS) do
	local btn = create("TextButton", {
		Position = UDim2.new(0, 8, 0, TAB_Y0 + (i - 1) * TAB_STEP),
		Size = UDim2.new(1, -16, 0, 64),
		BackgroundColor3 = THEME.accent,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = sidebar,
	}, { corner(12) })
	onAccent(function(c)
		btn.BackgroundColor3 = c
	end)
	local icon = Icons[def.icon](btn, 24)
	icon.root.AnchorPoint = Vector2.new(0.5, 0)
	icon.root.Position = UDim2.new(0.5, 0, 0, 10)
	icon.paint(THEME.dim, false)
	local label = create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 40),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = def.name,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextColor3 = THEME.dim,
		Parent = btn,
	})

	-- icono del encabezado: anillo + icono, ambos en el color de acento
	local ring = create("Frame", {
		Position = UDim2.fromOffset(24, 17),
		Size = UDim2.fromOffset(32, 32),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = header,
	}, { cornerFull() })
	local ringStroke = create("UIStroke", { Thickness = 1.5, Color = THEME.accent, Parent = ring })
	local hicon = Icons[def.icon](ring, 16)
	hicon.root.AnchorPoint = Vector2.new(0.5, 0.5)
	hicon.root.Position = UDim2.fromScale(0.5, 0.5)
	onAccent(function(c)
		ringStroke.Color = c
		hicon.paint(c, false)
	end)

	local page = newPage()
	def.build(page)
	tabs[i] = { btn = btn, icon = icon, label = label, ring = ring, page = page }
	btn.Activated:Connect(function()
		selectTab(i)
	end)
end

--------------------------------------------------------------------------
-- ABRIR / CERRAR
--------------------------------------------------------------------------
local function setMenu(open)
	if menuOpen == open then
		return
	end
	menuOpen = open
	openToken = openToken + 1
	local token = openToken
	if open then
		holder.Visible = true
		pop.Scale = 0.86
		curtain.Visible = true
		curtain.BackgroundTransparency = 0
		shadow.BackgroundTransparency = 1
		tween(pop, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(shadow, 0.4, { BackgroundTransparency = 0.55 })
		tween(curtain, 0.35, { BackgroundTransparency = 1 }).Completed:Connect(function()
			if openToken == token then
				curtain.Visible = false
			end
		end)
		for i, t in ipairs(tabs) do
			local y = TAB_Y0 + (i - 1) * TAB_STEP
			t.btn.Position = UDim2.new(0, -30, 0, y)
			task.delay(0.06 * i, function()
				tween(t.btn, 0.4, { Position = UDim2.new(0, 8, 0, y) })
			end)
		end
	else
		curtain.Visible = true
		tween(pop, 0.25, { Scale = 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(shadow, 0.25, { BackgroundTransparency = 1 })
		tween(curtain, 0.25, { BackgroundTransparency = 0 }).Completed:Connect(function()
			if openToken == token then
				holder.Visible = false
			end
		end)
	end
end

closeBtn.Activated:Connect(function()
	setMenu(false)
end)

--------------------------------------------------------------------------
-- 5 TOQUES CON UN DEDO PARA ABRIR (+ tecla en PC)
--------------------------------------------------------------------------
do
	local pressed = {} -- [input] = { t, pos, multi }
	local activeCount = 0
	local tapCount, lastTapAt, lastTapPos = 0, 0, Vector2.new(0, 0)

	local function isTapInput(input)
		return input.UserInputType == Enum.UserInputType.Touch
			or (CONFIG.AllowMouseTestTaps and input.UserInputType == Enum.UserInputType.MouseButton1)
	end

	track(UserInputService.InputBegan:Connect(function(input, processed)
		if CONFIG.ToggleKey and input.KeyCode == CONFIG.ToggleKey and not processed then
			setMenu(not menuOpen)
			return
		end
		if not isTapInput(input) then
			return
		end
		activeCount = activeCount + 1
		pressed[input] = {
			t = os.clock(),
			pos = Vector2.new(input.Position.X, input.Position.Y),
			multi = activeCount > 1,
		}
		if activeCount > 1 then
			-- dos dedos a la vez: se reinicia la cuenta y ninguno de los dos toques vale
			tapCount = 0
			for _, r in pairs(pressed) do
				r.multi = true
			end
		end
	end))

	track(UserInputService.InputEnded:Connect(function(input)
		local rec = pressed[input]
		if not rec then
			return
		end
		pressed[input] = nil
		activeCount = math.max(0, activeCount - 1)

		if menuOpen or rec.multi then
			tapCount = 0
			return
		end
		local now = os.clock()
		local endPos = Vector2.new(input.Position.X, input.Position.Y)
		if now - rec.t > CONFIG.MaxTapDuration or (endPos - rec.pos).Magnitude > CONFIG.MaxTapTravel then
			tapCount = 0
			return
		end
		if tapCount > 0 and (now - lastTapAt > CONFIG.TapWindow or (rec.pos - lastTapPos).Magnitude > CONFIG.TapRadius) then
			tapCount = 0
		end
		tapCount = tapCount + 1
		lastTapAt = now
		lastTapPos = rec.pos
		if tapCount >= CONFIG.TapsToOpen then
			tapCount = 0
			setMenu(true)
		end
	end))
end

--------------------------------------------------------------------------
-- BUCLES
--------------------------------------------------------------------------
bindStep("Fluorite_Aim", Enum.RenderPriority.Camera.Value + 1, guarded("aimbot", aimStep))
bindStep("Fluorite_ESP", Enum.RenderPriority.Camera.Value + 2, guarded("esp", espStep))
bindStep("Fluorite_Radar", Enum.RenderPriority.Camera.Value + 3, guarded("radar", radarStep))
bindStep("Fluorite_World", Enum.RenderPriority.Camera.Value + 4, guarded("world", worldStep))
track(RunService.Heartbeat:Connect(guarded("movement", movementStep)))
track(RunService.Stepped:Connect(guarded("noclip", noclipStep)))
track(RunService.Heartbeat:Connect(guarded("hitbox", Hitbox.step)))
track(RunService.Heartbeat:Connect(guarded("weapons", Weapon.step)))

do
	local fpsFrames, fpsTimer = 0, 0
	track(RunService.Heartbeat:Connect(function(dt)
		fpsFrames = fpsFrames + 1
		fpsTimer = fpsTimer + dt
		if fpsTimer >= 0.5 then
			if watermark.Visible then
				watermark.Text = "FLUORITE | " .. math.floor(fpsFrames / fpsTimer + 0.5) .. " FPS"
			end
			fpsFrames, fpsTimer = 0, 0
		end
	end))
end

-- Estado inicial
updateFovCircle()
updateCrosshair()
updateAimButton()
applyOpacity()
selectTab(1)
toast("Fluorite loaded - tap 5 times to open")
