--[[
	FLUORITE  |  Roblox edition  |  v3 (funcional)

	Abrir el menu: 5 toques seguidos con UN dedo.  PC: 5 clics seguidos o RightShift.
	Uso: LocalScript (StarterPlayerScripts) o ejecutarlo como script local.

	QUE FUNCIONA DE VERDAD (solo del lado del cliente, con la API normal de Roblox):
	  Aimbot   : mover la camara hacia el objetivo, FOV, suavizado, prioridad, hitbox,
	             force lock, prediccion, checks de pared / equipo / derribado.
	  Visuals  : ESP (box, esquinas, skeleton, nombre, vida, distancia, arma, punto de
	             cabeza, lineas, chams), radar, crosshair, FOV de camara, fullbright,
	             sin niebla, sin sombras.
	  Misc     : velocidad, salto, salto infinito, noclip, fly, god mode (cliente),
	             anti AFK, teleport al spawn, respawn.
	  Settings : color, opacidad, escala, watermark con FPS, configs guardables, unload.

	LO QUE DEPENDE DEL JUEGO (no se puede hacer igual en todos los juegos):
	  no recoil, no spread, municion infinita, rapid fire, recarga instantanea, y la
	  definicion de "derribado". Salen marcadas con ADAPTER y no hacen nada hasta que
	  rellenes ADAPTERS mas abajo con codigo para el juego concreto.

	Si el servidor del juego valida velocidad, posicion o vida, los cambios de Misc
	pueden ser revertidos por el servidor: pasa con cualquier script de cliente.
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
	create("TextLabel", {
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

-- Checkbox naranja con palomita (como el original). opts.requires = clave de ADAPTERS
local function makeCheck(page, id, label, default, onChange, opts)
	opts = opts or {}
	local requires = opts.requires
	local function locked()
		return requires ~= nil and type(ADAPTERS[requires]) ~= "function"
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
	if locked() then
		create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(62, 18),
			BackgroundColor3 = THEME.field,
			Text = "ADAPTER",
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
		if requires then
			pcall(ADAPTERS[requires], v)
		end
		if onChange then
			onChange(v)
		end
	end
	Controls[id] = ctl

	btn.Activated:Connect(function()
		if locked() then
			toast("Needs ADAPTERS." .. tostring(requires) .. " for this game")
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

local function makeSlider(page, id, label, min, max, default, suffix, onChange)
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
		valLabel.Text = tostring(value) .. (suffix or "")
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
			if part.Transparency >= 0.95 then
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
	rayParams.FilterDescendantsInstances = exclude
	return workspace:Raycast(origin, part.Position - origin, rayParams) == nil
end

--------------------------------------------------------------------------
-- AIMBOT
--------------------------------------------------------------------------
local function updateFovCircle()
	local r = S.fovRadius or 150
	fovCircle.Size = UDim2.fromOffset(r * 2, r * 2)
end

local function updateAimButton()
	aimButton.Visible = (S.aimbot and S.aimActivation == "Hold button") and true or false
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

local function pickPart(ch)
	local mode = S.hitbox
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
local function evaluateTarget(player, relaxed)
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
	local camPos = camera.CFrame.Position
	local worldDist = (rootPart.Position - camPos).Magnitude
	if worldDist > S.aimDist / CONFIG.StudToMeter then
		return nil
	end
	local part = pickPart(ch)
	if not part then
		return nil
	end
	local aimPos = part.Position
	if S.prediction then
		aimPos = aimPos + part.AssemblyLinearVelocity * (S.predMs / 1000)
	end
	local v = camera:WorldToViewportPoint(aimPos)
	if v.Z <= 0 then
		return nil
	end
	local screen = Vector2.new(v.X, v.Y)
	local screenDist = (screen - viewportSize() / 2).Magnitude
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

local function targetVisible(e)
	if isCharacterTransparent(e.char) then
		return false
	end
	return lineOfSightClear(e.char, e.part)
end

local function setFovLocked(on)
	if fovLocked == on then
		return
	end
	fovLocked = on
	tween(fovStroke, 0.15, { Color = on and Color3.new(1, 1, 1) or THEME.accent })
end

local function aimStep(dt)
	if unloaded or not refreshCamera() then
		return
	end
	if not S.aimbot or not aimActivationHeld() then
		Aim.locked = nil
		marker.Visible = false
		setFovLocked(false)
		return
	end

	local cand = nil
	if Aim.locked and S.forceLock then
		cand = evaluateTarget(Aim.locked, true)
		if cand and S.ignoreInvisible and not targetVisible(cand) then
			cand = nil
		end
	end
	if not cand then
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				local e = evaluateTarget(p, false)
				if e then
					list[#list + 1] = e
				end
			end
		end
		table.sort(list, function(a, b)
			return a.score < b.score
		end)
		for i = 1, math.min(#list, 8) do
			if not S.ignoreInvisible or targetVisible(list[i]) then
				cand = list[i]
				break
			end
		end
	end

	Aim.locked = cand and cand.player or nil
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
-- ESP
--------------------------------------------------------------------------
local STUD_TO_M = CONFIG.StudToMeter
local espRecords = {}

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

local function newEspRecord()
	return {
		root = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = espLayer }),
		bones = {},
		corners = nil,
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
	return create("Frame", props)
end

local function setLine(f, a, b, thickness, color)
	local d = b - a
	f.Size = UDim2.fromOffset(d.Magnitude, thickness)
	f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	f.Rotation = math.deg(math.atan2(d.Y, d.X))
	f.BackgroundColor3 = color
	f.Visible = true
end

local function newLabel(parent, size, bold)
	return create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(200, 14),
		BackgroundTransparency = 1,
		Text = "",
		Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
		TextSize = size,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.5,
		Visible = false,
		Parent = parent,
	})
end

local function getScreenRect(ch, cam)
	local cf, size = ch:GetBoundingBox()
	local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			for sz = -1, 1, 2 do
				local v = cam:WorldToViewportPoint(cf:PointToWorldSpace(Vector3.new(sx * hx, sy * hy, sz * hz)))
				if v.Z <= 0 then
					return nil
				end
				minX = math.min(minX, v.X)
				minY = math.min(minY, v.Y)
				maxX = math.max(maxX, v.X)
				maxY = math.max(maxY, v.Y)
			end
		end
	end
	return minX, minY, maxX, maxY
end

local function drawPlayer(rec, player, ch, hum, rootPart, cam, vp)
	local color = namedColor(S.espColor)
	local container = rec.root

	if S.chams then
		if not rec.hl then
			rec.hl = create("Highlight", {
				FillTransparency = 0.65,
				OutlineTransparency = 0,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
				Parent = hlFolder,
			})
		end
		rec.hl.Adornee = ch
		rec.hl.FillColor = color
		rec.hl.OutlineColor = color
		rec.hl.Enabled = true
	elseif rec.hl then
		rec.hl.Enabled = false
	end

	local minX, minY, maxX, maxY
	if S.box or S.health or S.name or S.distance or S.weapon or S.lines then
		minX, minY, maxX, maxY = getScreenRect(ch, cam)
	end
	local hasRect = minX ~= nil
	local w, h, cx = 0, 0, 0
	if hasRect then
		w, h, cx = maxX - minX, maxY - minY, (minX + maxX) / 2
	end

	-- Box 2D / esquinas
	local show2D = S.box and hasRect and S.boxStyle ~= "Corner"
	local showCorner = S.box and hasRect and S.boxStyle == "Corner"
	if show2D then
		if not rec.box then
			rec.box = solid(container, { BackgroundTransparency = 1 })
			rec.boxStroke = create("UIStroke", { Thickness = 1.5, Parent = rec.box })
		end
		rec.box.Position = UDim2.fromOffset(minX, minY)
		rec.box.Size = UDim2.fromOffset(w, h)
		rec.boxStroke.Color = color
		rec.box.Visible = true
	elseif rec.box then
		rec.box.Visible = false
	end
	if showCorner then
		if not rec.corners then
			rec.corners = {}
			for i = 1, 8 do
				rec.corners[i] = solid(container, {})
			end
		end
		local len, t = math.max(4, math.min(w, h) * 0.28), 2
		local c = rec.corners
		local defs = {
			{ minX, minY, len, t }, { minX, minY, t, len },
			{ maxX - len, minY, len, t }, { maxX - t, minY, t, len },
			{ minX, maxY - t, len, t }, { minX, maxY - len, t, len },
			{ maxX - len, maxY - t, len, t }, { maxX - t, maxY - len, t, len },
		}
		for i = 1, 8 do
			c[i].Position = UDim2.fromOffset(defs[i][1], defs[i][2])
			c[i].Size = UDim2.fromOffset(defs[i][3], defs[i][4])
			c[i].BackgroundColor3 = color
			c[i].Visible = true
		end
	elseif rec.corners then
		for i = 1, 8 do
			rec.corners[i].Visible = false
		end
	end

	-- Barra de vida
	if S.health and hasRect then
		if not rec.hbBg then
			rec.hbBg = solid(container, { BackgroundColor3 = Color3.fromRGB(20, 20, 26) })
			rec.hbFill = solid(container, {})
		end
		local maxH = hum.MaxHealth
		local ratio = (maxH == math.huge or maxH <= 0) and 1 or math.clamp(hum.Health / maxH, 0, 1)
		rec.hbBg.Position = UDim2.fromOffset(minX - 6, minY)
		rec.hbBg.Size = UDim2.fromOffset(3, h)
		rec.hbFill.Position = UDim2.fromOffset(minX - 6, minY + h * (1 - ratio))
		rec.hbFill.Size = UDim2.fromOffset(3, h * ratio)
		rec.hbFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(70, 230, 110), ratio)
		rec.hbBg.Visible = true
		rec.hbFill.Visible = true
	elseif rec.hbBg then
		rec.hbBg.Visible = false
		rec.hbFill.Visible = false
	end

	-- Nombre
	if S.name and hasRect then
		if not rec.nameLbl then
			rec.nameLbl = newLabel(container, 12, true)
			rec.nameLbl.AnchorPoint = Vector2.new(0.5, 1)
		end
		local nm = player.DisplayName
		if rec.nameTxt ~= nm then
			rec.nameTxt = nm
			rec.nameLbl.Text = nm
		end
		rec.nameLbl.Position = UDim2.fromOffset(cx, minY - 2)
		rec.nameLbl.Visible = true
	elseif rec.nameLbl then
		rec.nameLbl.Visible = false
	end

	-- Distancia y arma
	local nextY = hasRect and (maxY + 2) or 0
	if S.distance and hasRect then
		if not rec.distLbl then
			rec.distLbl = newLabel(container, 11, false)
		end
		local d = math.floor((rootPart.Position - cam.CFrame.Position).Magnitude * STUD_TO_M + 0.5)
		local txt = d .. "m"
		if rec.distTxt ~= txt then
			rec.distTxt = txt
			rec.distLbl.Text = txt
		end
		rec.distLbl.Position = UDim2.fromOffset(cx, nextY)
		rec.distLbl.Visible = true
		nextY = nextY + 13
	elseif rec.distLbl then
		rec.distLbl.Visible = false
	end
	if S.weapon and hasRect then
		if not rec.weapLbl then
			rec.weapLbl = newLabel(container, 11, false)
			rec.weapLbl.TextColor3 = THEME.sub
		end
		local tool = ch:FindFirstChildOfClass("Tool")
		local txt = tool and tool.Name or ""
		if rec.weapTxt ~= txt then
			rec.weapTxt = txt
			rec.weapLbl.Text = txt
		end
		rec.weapLbl.Position = UDim2.fromOffset(cx, nextY)
		rec.weapLbl.Visible = txt ~= ""
	elseif rec.weapLbl then
		rec.weapLbl.Visible = false
	end

	-- Linea desde el borde de la pantalla
	if S.lines and hasRect then
		if not rec.snap then
			rec.snap = solid(container, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
		end
		local origin
		if S.linePos == "Top" then
			origin = Vector2.new(vp.X / 2, 0)
		elseif S.linePos == "Center" then
			origin = Vector2.new(vp.X / 2, vp.Y / 2)
		else
			origin = Vector2.new(vp.X / 2, vp.Y)
		end
		setLine(rec.snap, origin, Vector2.new(cx, maxY), 1, color)
	elseif rec.snap then
		rec.snap.Visible = false
	end

	-- Punto en la cabeza
	if S.headDot then
		local head = ch:FindFirstChild("Head")
		local hv = head and cam:WorldToViewportPoint(head.Position)
		if hv and hv.Z > 0 then
			if not rec.headDot then
				rec.headDot = solid(container, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 6) })
				cornerFull().Parent = rec.headDot
			end
			rec.headDot.Position = UDim2.fromOffset(hv.X, hv.Y)
			rec.headDot.BackgroundColor3 = color
			rec.headDot.Visible = true
		elseif rec.headDot then
			rec.headDot.Visible = false
		end
	elseif rec.headDot then
		rec.headDot.Visible = false
	end

	-- Skeleton
	local bones = rec.bones
	if S.skeleton then
		local def = (hum.RigType == Enum.HumanoidRigType.R15) and R15_BONES or R6_BONES
		for i, pair in ipairs(def) do
			local pa, pb = ch:FindFirstChild(pair[1]), ch:FindFirstChild(pair[2])
			local line = bones[i]
			local drew = false
			if pa and pb then
				local va, vb = cam:WorldToViewportPoint(pa.Position), cam:WorldToViewportPoint(pb.Position)
				if va.Z > 0 and vb.Z > 0 then
					if not line then
						line = solid(container, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
						bones[i] = line
					end
					setLine(line, Vector2.new(va.X, va.Y), Vector2.new(vb.X, vb.Y), 1.5, color)
					drew = true
				end
			end
			if not drew and line then
				line.Visible = false
			end
		end
	else
		for _, line in pairs(bones) do
			line.Visible = false
		end
	end
end

local function espStep()
	if not refreshCamera() then
		return
	end
	local camPos = camera.CFrame.Position
	local vp = camera.ViewportSize
	local maxStuds = S.espDist / STUD_TO_M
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
			drawPlayer(rec, player, ch, hum, rootPart, camera, vp)
		elseif rec then
			hideRecord(rec)
		end
	end
end

local function removeEsp(player)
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
	for id, v in pairs(data) do
		local ctl = Controls[id]
		if ctl and id ~= "configSlot" then
			ctl.set(v)
		end
	end
	toast("Config " .. slot .. " loaded")
end

local function resetConfig()
	for id, ctl in pairs(Controls) do
		if id ~= "configSlot" then
			ctl.set(ctl.default)
		end
	end
	toast("Config reset to defaults")
end

--------------------------------------------------------------------------
-- PAGINAS
--------------------------------------------------------------------------
local function buildAimbot(page)
	makeCheck(page, "aimbot", "Aimbot", false, function()
		updateAimButton()
	end)
	makeDropdown(page, "aimMethod", "Aiming method", { "Vectored", "Constant" }, "Vectored")
	makeCheck(page, "showFov", "Show FOV circle", false, function(v)
		fovCircle.Visible = v
	end)
	makeCheck(page, "ignoreInvisible", "Ignore invisible targets", true)
	makeCheck(page, "ignoreKnocked", "Ignore knocked targets", true)
	makeCheck(page, "forceLock", "Force lock", false)
	makeDropdown(page, "hitbox", "Hitbox", { "Head", "Chest", "Body", "Randomized" }, "Randomized")
	makeDropdown(page, "priority", "Target priority", { "Closest to crosshair", "Closest distance", "Lowest health" }, "Closest to crosshair")
	makeSection(page, "Tuning")
	makeSlider(page, "fovRadius", "FOV radius", 30, 400, 150, "px", updateFovCircle)
	makeSlider(page, "smooth", "Smoothness", 0, 100, 30, "%")
	makeSlider(page, "aimDist", "Max distance", 20, 500, 200, "m")
	makeCheck(page, "prediction", "Target prediction", false)
	makeSlider(page, "predMs", "Prediction lead", 0, 300, 100, "ms")
	makeCheck(page, "aimTeam", "Ignore teammates", true)
	makeCheck(page, "showMarker", "Show target marker", true)
	makeDropdown(page, "aimActivation", "Activation", { "Always", "Hold button", "Right mouse" }, "Always", function()
		updateAimButton()
	end)
end

local function buildVisuals(page)
	makeSection(page, "ESP")
	makeCheck(page, "esp", "Enable ESP", false)
	makeCheck(page, "box", "Box", true)
	makeDropdown(page, "boxStyle", "Box style", { "2D", "Corner" }, "2D")
	makeCheck(page, "skeleton", "Skeleton", false)
	makeCheck(page, "name", "Name", true)
	makeCheck(page, "health", "Health bar", true)
	makeCheck(page, "distance", "Distance", true)
	makeCheck(page, "weapon", "Equipped tool", false)
	makeCheck(page, "headDot", "Head dot", false)
	makeCheck(page, "lines", "Snaplines", false)
	makeDropdown(page, "linePos", "Line origin", { "Bottom", "Center", "Top" }, "Bottom")
	makeCheck(page, "chams", "Chams (highlight)", false)
	makeCheck(page, "espTeam", "Ignore teammates", true)
	makeDropdown(page, "espColor", "ESP color", { "Accent", "White", "Red", "Green", "Cyan" }, "Accent")
	makeSlider(page, "espDist", "Max distance", 20, 1000, 300, "m")
	makeCheck(page, "espSelf", "Test mode (draw on yourself)", false)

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
	makeSection(page, "Game-specific (needs adapter)")
	makeCheck(page, "noRecoil", "No recoil", false, nil, { requires = "NoRecoil" })
	makeCheck(page, "noSpread", "No spread", false, nil, { requires = "NoSpread" })
	makeCheck(page, "infAmmo", "Infinite ammo", false, nil, { requires = "InfiniteAmmo" })
	makeCheck(page, "rapidFire", "Rapid fire", false, nil, { requires = "RapidFire" })
	makeCheck(page, "instReload", "Instant reload", false, nil, { requires = "InstantReload" })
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
