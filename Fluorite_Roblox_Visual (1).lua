--[[
	FLUORITE (Roblox) - menu VISUAL v2
	Solo interfaz y animaciones: ninguna opcion hace nada en el juego todavia.

	Abrir el menu: 5 toques seguidos con UN dedo en la pantalla.
	(En PC, para probar en Studio, 5 clics seguidos; se desactiva con AllowMouseTestTaps = false)

	Uso: LocalScript (StarterPlayerScripts) o ejecutarlo como script local.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

--------------------------------------------------------------------------
-- CONFIG / TEMA
--------------------------------------------------------------------------
local CONFIG = {
	TapsToOpen = 5,
	TapWindow = 0.6, -- segundos maximos entre un toque y el siguiente
	TapRadius = 90, -- pixeles maximos entre toques consecutivos
	MaxTapDuration = 0.35, -- un toque largo (mantener) no cuenta
	MaxTapTravel = 40, -- un arrastre no cuenta como toque
	AllowMouseTestTaps = true,
	WindowWidth = 620,
	WindowHeight = 360,
	SidebarWidth = 140,
	TopBarHeight = 46,
}

local ACCENTS = {
	Violet = Color3.fromRGB(150, 98, 255),
	Green = Color3.fromRGB(52, 220, 160),
	Pink = Color3.fromRGB(255, 110, 190),
	Cyan = Color3.fromRGB(40, 210, 245),
	Gold = Color3.fromRGB(255, 190, 60),
	Red = Color3.fromRGB(255, 85, 100),
}

local THEME = {
	winTop = Color3.fromRGB(36, 30, 66),
	winBottom = Color3.fromRGB(19, 20, 40),
	curtain = Color3.fromRGB(26, 24, 48),
	sidebar = Color3.fromRGB(23, 22, 43),
	row = Color3.fromRGB(41, 38, 70),
	rowStroke = Color3.fromRGB(78, 70, 122),
	off = Color3.fromRGB(78, 74, 112),
	text = Color3.fromRGB(242, 241, 252),
	sub = Color3.fromRGB(160, 158, 192),
	danger = Color3.fromRGB(255, 85, 100),
	good = Color3.fromRGB(80, 230, 140),
	accent = ACCENTS.Violet,
}

local ESP_COLORS = {
	Violet = Color3.fromRGB(165, 120, 255),
	Green = Color3.fromRGB(80, 230, 140),
	Red = Color3.fromRGB(255, 85, 100),
	White = Color3.fromRGB(245, 245, 245),
}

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
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild("FluoriteVisualUI")
if oldGui then
	oldGui:Destroy()
end

local conns = {}
local function track(c)
	conns[#conns + 1] = c
	return c
end

local gui = create("ScreenGui", {
	Name = "FluoriteVisualUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = guiParent,
})
gui.Destroying:Connect(function()
	for _, c in ipairs(conns) do
		c:Disconnect()
	end
end)

-- Estado visual de todas las opciones
local S = {}
local userScale = 1
local menuOpen = false
local openToken = 0
local refreshPreview = function() end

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
		Size = UDim2.fromOffset(300, 34),
		BackgroundColor3 = THEME.sidebar,
		TextColor3 = THEME.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		Text = text,
		ZIndex = 50,
		Parent = gui,
	}, {
		corner(10),
		create("UIStroke", { Color = THEME.accent, Thickness = 1.2, Transparency = 0.3 }),
	})
	currentToast = t
	tween(t, 0.35, { Position = UDim2.new(0.5, 0, 0, 16) }, Enum.EasingStyle.Back)
	task.delay(2.2, function()
		if t.Parent then
			tween(t, 0.3, { Position = UDim2.new(0.5, 0, 0, -44) }).Completed:Connect(function()
				t:Destroy()
			end)
		end
	end)
end

--------------------------------------------------------------------------
-- OVERLAYS DECORATIVOS (fuera del menu)
--------------------------------------------------------------------------
-- Circulo FOV
local fovCircle = create("Frame", {
	Name = "FovCircle",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(240, 240),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = gui,
}, { cornerFull() })
local fovStroke = create("UIStroke", { Thickness = 1.5, Color = THEME.accent, Parent = fovCircle })
onAccent(function(c)
	fovStroke.Color = c
end)

-- Crosshair
local crossRoot = create("Frame", {
	Name = "Crosshair",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(0, 0),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = gui,
})
local crossLines = {}
for i = 1, 4 do
	crossLines[i] = create("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = crossRoot })
end
local CROSS_COLORS = {
	White = Color3.fromRGB(255, 255, 255),
	Green = Color3.fromRGB(80, 230, 140),
	Red = Color3.fromRGB(255, 85, 100),
	Violet = Color3.fromRGB(165, 120, 255),
}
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
	local col = CROSS_COLORS[S.crossColor or "White"]
	for _, l in ipairs(crossLines) do
		l.BackgroundColor3 = col
	end
end

-- Radar
local radar = create("Frame", {
	Name = "Radar",
	Position = UDim2.fromOffset(16, 70),
	Size = UDim2.fromOffset(120, 120),
	BackgroundColor3 = Color3.fromRGB(16, 15, 32),
	BackgroundTransparency = 0.2,
	Visible = false,
	Parent = gui,
}, { cornerFull() })
local radarStroke = create("UIStroke", { Thickness = 2, Color = THEME.accent, Parent = radar })
create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = THEME.off, BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = radar })
create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = THEME.off, BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = radar })
create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.55, 0.55), BackgroundTransparency = 1, Parent = radar }, { cornerFull(), create("UIStroke", { Thickness = 1, Color = THEME.off, Transparency = 0.4 }) })
local radarSweep = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Parent = radar,
})
local sweepLine = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0, 2, 0.5, 0),
	BackgroundColor3 = THEME.accent,
	BackgroundTransparency = 0.25,
	BorderSizePixel = 0,
	Parent = radarSweep,
})
create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = radar }, { cornerFull() })
local radarDots = {}
for i = 1, 3 do
	radarDots[i] = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(5, 5),
		BackgroundColor3 = THEME.danger,
		BorderSizePixel = 0,
		Parent = radar,
	}, { cornerFull() })
end
onAccent(function(c)
	radarStroke.Color = c
	sweepLine.BackgroundColor3 = c
end)

-- Watermark con FPS
local watermark = create("TextLabel", {
	Name = "Watermark",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -14, 0, 12),
	Size = UDim2.fromOffset(150, 26),
	BackgroundColor3 = THEME.sidebar,
	Text = "FLUORITE | 60 FPS",
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = THEME.text,
	Visible = false,
	Parent = gui,
}, { corner(8) })
local wmStroke = create("UIStroke", { Thickness = 1.2, Color = THEME.accent, Parent = watermark })
onAccent(function(c)
	wmStroke.Color = c
end)

--------------------------------------------------------------------------
-- VENTANA
-- Anchor (se arrastra) > Holder (escala a la pantalla) > Root (animacion pop) > Shadow + Window
--------------------------------------------------------------------------
local anchor = create("Frame", {
	Name = "Anchor",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(0, 0),
	BackgroundTransparency = 1,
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
local root = create("Frame", {
	Name = "Root",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Parent = holder,
})
local pop = create("UIScale", { Scale = 0.85, Parent = root })
local shadow = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 6),
	Size = UDim2.new(1, 30, 1, 30),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	Parent = root,
}, { corner(24) })

local window = create("Frame", {
	Name = "Window",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(1, 1, 1), -- el color real lo da el UIGradient
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Parent = root,
}, {
	corner(14),
	create("UIGradient", {
		Color = ColorSequence.new(THEME.winTop, THEME.winBottom),
		Rotation = 65,
	}),
})
local winStroke = create("UIStroke", {
	Thickness = 1.5,
	Transparency = 0.25,
	Color = THEME.accent,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Parent = window,
})
onAccent(function(c)
	winStroke.Color = c
end)

local function updateFit()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local s = math.min(1, (vp.X - 24) / CONFIG.WindowWidth, (vp.Y - 24) / CONFIG.WindowHeight)
	fit.Scale = math.max(0.45, s) * userScale
end
updateFit()
if workspace.CurrentCamera then
	track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateFit))
end

-- Sidebar (altura completa) ------------------------------------------------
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
	BackgroundColor3 = THEME.rowStroke,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	Parent = sidebar,
})

-- Logo: gema facetada hecha con Frames --------------------------------------
local logo = create("Frame", {
	Position = UDim2.fromOffset(16, 14),
	Size = UDim2.fromOffset(40, 40),
	BackgroundTransparency = 1,
	Parent = sidebar,
})
local glow = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(32, 32),
	Rotation = 45,
	BackgroundColor3 = THEME.accent,
	BackgroundTransparency = 0.7,
	BorderSizePixel = 0,
	Parent = logo,
}, { corner(8) })
local gemBody = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(23, 23),
	Rotation = 45,
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	Parent = logo,
}, { corner(5), create("UIStroke", { Thickness = 1.2, Color = Color3.new(1, 1, 1), Transparency = 0.4 }) })
local gemGrad = create("UIGradient", { Rotation = -45, Parent = gemBody })
create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, -4, 0.5, -4),
	Size = UDim2.fromOffset(8, 8),
	Rotation = 45,
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	Parent = logo,
}, { corner(2) })
local sparkA = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(34, 6),
	Size = UDim2.fromOffset(9, 2),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	Parent = logo,
}, { cornerFull() })
local sparkB = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(34, 6),
	Size = UDim2.fromOffset(2, 9),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	Parent = logo,
}, { cornerFull() })
onAccent(function(c)
	glow.BackgroundColor3 = c
	local light = c:Lerp(Color3.new(1, 1, 1), 0.6)
	local dark = c:Lerp(Color3.new(0, 0, 0), 0.2)
	gemGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, light),
		ColorSequenceKeypoint.new(0.499, light),
		ColorSequenceKeypoint.new(0.501, dark),
		ColorSequenceKeypoint.new(1, dark),
	})
end)
-- animaciones del logo
TweenService:Create(logo, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = UDim2.fromOffset(16, 11) }):Play()
TweenService:Create(glow, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 0.88 }):Play()
TweenService:Create(sparkA, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 1 }):Play()
TweenService:Create(sparkB, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 1 }):Play()

local title = create("TextLabel", {
	Position = UDim2.fromOffset(62, 14),
	Size = UDim2.fromOffset(74, 22),
	BackgroundTransparency = 1,
	Text = "FLUORITE",
	Font = Enum.Font.GothamBlack,
	TextSize = 15,
	TextColor3 = Color3.new(1, 1, 1),
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = sidebar,
})
local titleGrad = create("UIGradient", { Parent = title })
create("TextLabel", {
	Position = UDim2.fromOffset(62, 34),
	Size = UDim2.fromOffset(74, 14),
	BackgroundTransparency = 1,
	Text = "ROBLOX EDITION",
	Font = Enum.Font.GothamMedium,
	TextSize = 8,
	TextColor3 = THEME.sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = sidebar,
})
onAccent(function(c)
	titleGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), c)
end)
create("TextLabel", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 16, 1, -10),
	Size = UDim2.new(1, -32, 0, 14),
	BackgroundTransparency = 1,
	Text = "v2.0  -  visual build",
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = THEME.sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = sidebar,
})

-- Barra superior ------------------------------------------------------------
local topBar = create("Frame", {
	Position = UDim2.fromOffset(CONFIG.SidebarWidth, 0),
	Size = UDim2.new(1, -CONFIG.SidebarWidth, 0, CONFIG.TopBarHeight),
	BackgroundTransparency = 1,
	Parent = window,
})
local topTitle = create("TextLabel", {
	Position = UDim2.fromOffset(20, 0),
	Size = UDim2.new(0.6, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "Aimbot",
	Font = Enum.Font.GothamBlack,
	TextSize = 19,
	TextColor3 = THEME.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = topBar,
})
local topLine = create("Frame", {
	Position = UDim2.new(0, 20, 1, -1),
	Size = UDim2.new(1, -40, 0, 1),
	BackgroundColor3 = THEME.accent,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	Parent = topBar,
})
onAccent(function(c)
	topLine.BackgroundColor3 = c
end)
local closeBtn = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -18, 0.5, 0),
	Size = UDim2.fromOffset(30, 26),
	BackgroundColor3 = THEME.danger,
	BackgroundTransparency = 0.25,
	AutoButtonColor = false,
	Text = "X",
	Font = Enum.Font.GothamBlack,
	TextSize = 12,
	TextColor3 = Color3.new(1, 1, 1),
	Parent = topBar,
}, { corner(8) })

local content = create("Frame", {
	Position = UDim2.fromOffset(CONFIG.SidebarWidth, CONFIG.TopBarHeight),
	Size = UDim2.new(1, -CONFIG.SidebarWidth, 1, -CONFIG.TopBarHeight),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Parent = window,
})

-- Cortina para el efecto de aparecer/desaparecer (sin CanvasGroup)
local curtain = create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = THEME.curtain,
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

-- Arrastrar la ventana desde la barra superior o el logo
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
attachDrag(topBar)
attachDrag(logo)

--------------------------------------------------------------------------
-- CONTROLES
--------------------------------------------------------------------------
local function newPage()
	local page = create("ScrollingFrame", {
		Position = UDim2.new(0, 10, 0, 8),
		Size = UDim2.new(1, -20, 1, -14),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = content,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10) }),
	})
	onAccent(function(c)
		page.ScrollBarImageColor3 = c
	end)
	return page
end

local function ripple(row, input)
	if not input or not input.Position then
		return
	end
	local ax, ay = row.AbsoluteSize.X, row.AbsoluteSize.Y
	if ax == 0 or ay == 0 then
		return
	end
	local rel = Vector2.new(input.Position.X, input.Position.Y) - row.AbsolutePosition
	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(rel.X / ax, rel.Y / ay),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.85,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = row,
	}, { cornerFull() })
	tween(dot, 0.5, { Size = UDim2.fromOffset(260, 260), BackgroundTransparency = 1 }).Completed:Connect(function()
		dot:Destroy()
	end)
end

local function makeRow(page, h)
	return create("Frame", {
		Size = UDim2.new(1, 0, 0, h),
		BackgroundColor3 = THEME.row,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(page),
		Parent = page,
	}, {
		corner(9),
		create("UIStroke", { Color = THEME.rowStroke, Thickness = 1, Transparency = 0.55 }),
	})
end

local function makeSection(page, text)
	local f = create("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(page),
		Parent = page,
	})
	local bar = create("Frame", {
		Position = UDim2.new(0, 2, 0.5, -6),
		Size = UDim2.fromOffset(3, 12),
		BackgroundColor3 = THEME.accent,
		BorderSizePixel = 0,
		Parent = f,
	}, { cornerFull() })
	onAccent(function(c)
		bar.BackgroundColor3 = c
	end)
	create("TextLabel", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -12, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = THEME.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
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
	}, { create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }) })
end

local function makeToggle(page, id, label, default, onChange)
	local row = makeRow(page, 36)
	create("TextLabel", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -76, 1, 0),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local sw = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(42, 22),
		BackgroundColor3 = THEME.off,
		BorderSizePixel = 0,
		Parent = row,
	}, { cornerFull() })
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = sw,
	}, { cornerFull() })
	local btn = create("TextButton", {
		BackgroundTransparency = 1,
		Text = "",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 6,
		Parent = row,
	})

	local value = default and true or false
	S[id] = value
	local function render(animate)
		local col = value and THEME.accent or THEME.off
		local pos = value and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		if animate then
			tween(sw, 0.2, { BackgroundColor3 = col })
			tween(knob, 0.2, { Position = pos }, Enum.EasingStyle.Back)
		else
			sw.BackgroundColor3 = col
			knob.Position = pos
		end
	end
	onAccent(function()
		render(false)
	end)

	local ctl = {}
	function ctl.set(v)
		value = v and true or false
		S[id] = value
		render(true)
		if onChange then
			onChange(value)
		end
	end
	btn.Activated:Connect(function(input)
		ripple(row, input)
		ctl.set(not value)
	end)
	return ctl
end

local function makeSlider(page, id, label, min, max, default, suffix, onChange)
	local row = makeRow(page, 50)
	create("TextLabel", {
		Position = UDim2.fromOffset(14, 4),
		Size = UDim2.new(0.6, 0, 0, 22),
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
		Position = UDim2.new(1, -14, 0, 4),
		Size = UDim2.new(0.4, 0, 0, 22),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = THEME.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
	local trk = create("Frame", {
		Position = UDim2.new(0, 14, 0, 36),
		Size = UDim2.new(1, -28, 0, 6),
		BackgroundColor3 = THEME.off,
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
		Size = UDim2.fromOffset(15, 15),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = trk,
	}, { cornerFull() })
	local hit = create("TextButton", {
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 1, -26),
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
	end)

	local function setFromX(x)
		local w = trk.AbsoluteSize.X
		if w <= 0 then
			return
		end
		local alpha = math.clamp((x - trk.AbsolutePosition.X) / w, 0, 1)
		local v = math.floor(min + (max - min) * alpha + 0.5)
		if v ~= value then
			value = v
			S[id] = v
			render(true)
			if onChange then
				onChange(v)
			end
		end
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
end

local function makeSegmented(page, id, label, options, default, onChange)
	local row = makeRow(page, 62)
	create("TextLabel", {
		Position = UDim2.fromOffset(14, 4),
		Size = UDim2.new(1, -28, 0, 22),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local holderRow = create("Frame", {
		Position = UDim2.fromOffset(14, 30),
		Size = UDim2.new(1, -28, 0, 24),
		BackgroundTransparency = 1,
		Parent = row,
	}, { create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}) })

	local n = #options
	local current = default
	S[id] = current
	local buttons = {}
	local function render(animate)
		for name, b in pairs(buttons) do
			local sel = name == current
			local bg = sel and THEME.accent or THEME.off
			local fg = sel and Color3.new(1, 1, 1) or THEME.sub
			if animate then
				tween(b, 0.18, { BackgroundColor3 = bg, TextColor3 = fg })
			else
				b.BackgroundColor3 = bg
				b.TextColor3 = fg
			end
		end
	end
	for i, name in ipairs(options) do
		local b = create("TextButton", {
			Size = UDim2.new(1 / n, -(4 * (n - 1)) / n, 1, 0),
			BackgroundColor3 = THEME.off,
			AutoButtonColor = false,
			Text = name,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = THEME.sub,
			LayoutOrder = i,
			Parent = holderRow,
		}, { corner(7) })
		buttons[name] = b
		b.Activated:Connect(function(input)
			ripple(row, input)
			current = name
			S[id] = name
			render(true)
			if onChange then
				onChange(name)
			end
		end)
	end
	onAccent(function()
		render(false)
	end)
end

local function makeButton(page, label, callback)
	local row = makeRow(page, 36)
	local stroke = create("UIStroke", { Thickness = 1.2, Color = THEME.accent, Transparency = 0.2, Parent = row })
	local lbl = create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = THEME.accent,
		Parent = row,
	})
	onAccent(function(c)
		stroke.Color = c
		lbl.TextColor3 = c
	end)
	local btn = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 6,
		Parent = row,
	})
	btn.Activated:Connect(function(input)
		ripple(row, input)
		if callback then
			callback()
		end
	end)
end

--------------------------------------------------------------------------
-- PAGINAS
--------------------------------------------------------------------------
local function buildAimbot(page)
	makeSection(page, "AIMBOT")
	makeToggle(page, "aimbot", "Aimbot", false)
	makeSegmented(page, "aimMode", "Aim Mode", { "Normal", "Visible", "Shooting", "Aiming" }, "Normal")
	makeSegmented(page, "bone", "Target Bone", { "Head", "Neck", "Chest", "Body" }, "Head")
	makeToggle(page, "silentAim", "Silent Aim", false)
	makeToggle(page, "sticky", "Sticky Target", false)
	makeToggle(page, "prediction", "Prediction", false)
	makeSlider(page, "smooth", "Smoothness", 0, 100, 35, "%")
	makeSlider(page, "aimDist", "Aim Distance", 50, 1000, 300, "m")
	makeSection(page, "FOV")
	makeToggle(page, "showFov", "Show FOV Circle", false, function(v)
		fovCircle.Visible = v
	end)
	makeSlider(page, "fov", "FOV Size", 20, 300, 120, "", function(v)
		fovCircle.Size = UDim2.fromOffset(v * 2, v * 2)
	end)
	makeSection(page, "CHECKS")
	makeToggle(page, "visCheck", "Visible Check", true)
	makeToggle(page, "teamCheck", "Team Check", true)
	makeToggle(page, "knockCheck", "Ignore Knocked", false)
	makeToggle(page, "bots", "Ignore Bots", false)
end

local function buildWeapon(page)
	makeSection(page, "WEAPON")
	makeToggle(page, "noRecoil", "No Recoil", false)
	makeSlider(page, "recoilAmt", "Recoil Reduction", 0, 100, 100, "%")
	makeToggle(page, "noSpread", "No Spread", false)
	makeToggle(page, "infAmmo", "Infinite Ammo", false)
	makeToggle(page, "rapidFire", "Rapid Fire", false)
	makeSlider(page, "fireRate", "Fire Rate", 1, 10, 3, "x")
	makeToggle(page, "instReload", "Instant Reload", false)
	makeToggle(page, "instEquip", "Instant Weapon Change", false)
	makeToggle(page, "autoReload", "Auto Reload", false)
	makeSection(page, "TRIGGER")
	makeToggle(page, "trigger", "Triggerbot", false)
	makeSlider(page, "trigDelay", "Trigger Delay", 0, 300, 60, "ms")
	makeToggle(page, "trigVis", "Only When Visible", true)
	makeSection(page, "DAMAGE")
	makeToggle(page, "dmgBoost", "Damage Boost", false)
	makeSlider(page, "dmgMult", "Damage Multiplier", 100, 500, 100, "%")
	makeToggle(page, "headshotOnly", "Headshot Only", false)
end

local function buildVisual(page)
	makeSection(page, "PREVIEW")
	local pv = create("Frame", {
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = Color3.fromRGB(14, 14, 28),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(page),
		Parent = page,
	}, {
		corner(9),
		create("UIStroke", { Color = THEME.rowStroke, Thickness = 1, Transparency = 0.45 }),
		create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(34, 30, 64), Color3.fromRGB(14, 14, 28)), Rotation = 90 }),
	})
	create("Frame", { Position = UDim2.new(0, 0, 1, -34), Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.fromRGB(10, 10, 20), BackgroundTransparency = 0.3, BorderSizePixel = 0, Parent = pv })
	local offLabel = create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "ESP disabled",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = THEME.sub,
		Visible = false,
		Parent = pv,
	})
	local actor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 2),
		Size = UDim2.fromOffset(60, 96),
		BackgroundTransparency = 1,
		Parent = pv,
	})
	local bodyCol = Color3.fromRGB(88, 84, 124)
	create("Frame", { Position = UDim2.new(0.5, -8, 0, 8), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = bodyCol, BorderSizePixel = 0, Parent = actor }, { cornerFull() })
	create("Frame", { Position = UDim2.new(0.5, -13, 0, 26), Size = UDim2.fromOffset(26, 36), BackgroundColor3 = bodyCol, BorderSizePixel = 0, Parent = actor }, { corner(4) })
	create("Frame", { Position = UDim2.new(0.5, -13, 0, 62), Size = UDim2.fromOffset(11, 30), BackgroundColor3 = bodyCol, BorderSizePixel = 0, Parent = actor }, { corner(3) })
	create("Frame", { Position = UDim2.new(0.5, 2, 0, 62), Size = UDim2.fromOffset(11, 30), BackgroundColor3 = bodyCol, BorderSizePixel = 0, Parent = actor }, { corner(3) })

	local box = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = actor,
	})
	local boxStroke = create("UIStroke", { Thickness = 1.5, Parent = box })

	local skel = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = actor })
	local function line(x, y, w, h)
		create("Frame", { Position = UDim2.new(0.5, x, 0, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = skel })
	end
	line(-1, 22, 2, 40)
	line(-17, 32, 34, 2)
	line(-8, 62, 2, 30)
	line(6, 62, 2, 30)

	local headDot = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = actor,
	}, { cornerFull() })

	local hb = create("Frame", {
		Position = UDim2.new(0, -9, 0, 0),
		Size = UDim2.new(0, 4, 1, 0),
		BackgroundColor3 = Color3.fromRGB(30, 30, 46),
		BorderSizePixel = 0,
		Parent = actor,
	})
	local fill = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.fromScale(1, 0.85),
		BackgroundColor3 = THEME.good,
		BorderSizePixel = 0,
		Parent = hb,
	})
	TweenService:Create(fill, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromScale(1, 0.3) }):Play()

	local nameLbl = create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -3),
		Size = UDim2.fromOffset(90, 12),
		BackgroundTransparency = 1,
		Text = "Player_01",
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = Color3.new(1, 1, 1),
		Parent = actor,
	})
	local distLbl = create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 3),
		Size = UDim2.fromOffset(60, 12),
		BackgroundTransparency = 1,
		Text = "84m",
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextColor3 = THEME.sub,
		Parent = actor,
	})
	local weapLbl = create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 15),
		Size = UDim2.fromOffset(80, 12),
		BackgroundTransparency = 1,
		Text = "[ AK-47 ]",
		Font = Enum.Font.GothamMedium,
		TextSize = 9,
		TextColor3 = THEME.sub,
		Parent = actor,
	})
	local snap = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.fromOffset(1, 20),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = pv,
	})

	refreshPreview = function()
		local c = ESP_COLORS[S.espColor] or THEME.accent
		actor.Visible = S.esp and true or false
		offLabel.Visible = not S.esp
		snap.Visible = (S.esp and S.lines) and true or false
		snap.BackgroundColor3 = c
		boxStroke.Enabled = S.box and true or false
		boxStroke.Color = c
		box.BackgroundColor3 = c
		box.BackgroundTransparency = S.chams and 0.72 or 1
		skel.Visible = S.skeleton and true or false
		headDot.Visible = S.headDot and true or false
		headDot.BackgroundColor3 = c
		hb.Visible = S.health and true or false
		nameLbl.Visible = S.name and true or false
		distLbl.Visible = S.distance and true or false
		weapLbl.Visible = S.weapon and true or false
	end

	local function rp()
		refreshPreview()
	end
	makeSection(page, "ESP")
	makeToggle(page, "esp", "Enable ESP", true, rp)
	makeToggle(page, "box", "Box", true, rp)
	makeSegmented(page, "boxStyle", "Box Style", { "2D", "Corner", "3D" }, "2D")
	makeToggle(page, "skeleton", "Skeleton", false, rp)
	makeToggle(page, "headDot", "Head Dot", false, rp)
	makeToggle(page, "name", "Name", true, rp)
	makeToggle(page, "health", "Health Bar", true, rp)
	makeToggle(page, "distance", "Distance", false, rp)
	makeToggle(page, "weapon", "Weapon Name", false, rp)
	makeToggle(page, "lines", "Snaplines", false, rp)
	makeSegmented(page, "linePos", "Line Position", { "Top", "Center", "Bottom" }, "Bottom")
	makeToggle(page, "chams", "Chams", false, rp)
	makeToggle(page, "glow", "Outline Glow", false)
	makeToggle(page, "offscreen", "Offscreen Arrows", false)
	makeToggle(page, "teamEsp", "Show Teammates", false)
	makeToggle(page, "lootEsp", "Loot ESP", false)
	makeSegmented(page, "espColor", "ESP Color", { "Violet", "Green", "Red", "White" }, "Violet", rp)
	makeSlider(page, "espDist", "Max Distance", 50, 2000, 800, "m")

	makeSection(page, "RADAR")
	makeToggle(page, "radar", "Radar", false, function(v)
		radar.Visible = v
	end)
	makeSlider(page, "radarSize", "Radar Size", 80, 200, 120, "", function(v)
		radar.Size = UDim2.fromOffset(v, v)
	end)
	makeSlider(page, "radarRange", "Radar Range", 20, 500, 150, "m")

	makeSection(page, "CROSSHAIR")
	makeToggle(page, "crosshair", "Custom Crosshair", false, function(v)
		crossRoot.Visible = v
	end)
	makeSlider(page, "crossSize", "Crosshair Size", 8, 60, 24, "", updateCrosshair)
	makeSegmented(page, "crossColor", "Crosshair Color", { "White", "Green", "Red", "Violet" }, "White", updateCrosshair)

	makeSection(page, "WORLD")
	makeSlider(page, "camFov", "Camera FOV", 40, 120, 70, "")
	makeToggle(page, "fullbright", "Fullbright", false)
	makeToggle(page, "noFog", "No Fog", false)
	makeToggle(page, "noShadows", "No Shadows", false)
end

local function buildPlayer(page)
	makeSection(page, "MOVEMENT")
	makeToggle(page, "speed", "Speed", false)
	makeSlider(page, "walkSpeed", "Walk Speed", 16, 120, 16, "")
	makeToggle(page, "jump", "Jump Power", false)
	makeSlider(page, "jumpPower", "Jump Height", 50, 200, 50, "")
	makeToggle(page, "infJump", "Infinite Jump", false)
	makeToggle(page, "noclip", "Noclip", false)
	makeToggle(page, "fly", "Fly", false)
	makeSlider(page, "flySpeed", "Fly Speed", 10, 150, 50, "")
	makeSection(page, "SURVIVAL")
	makeToggle(page, "god", "God Mode", false)
	makeToggle(page, "noFall", "No Fall Damage", false)
	makeToggle(page, "autoHeal", "Auto Heal", false)
	makeToggle(page, "antiAfk", "Anti AFK", true)
	makeSection(page, "ACTIONS")
	makeButton(page, "TELEPORT TO SPAWN", function()
		toast("Teleport (visual only)")
	end)
	makeButton(page, "RESPAWN", function()
		toast("Respawn (visual only)")
	end)
end

local function buildSettings(page)
	makeSection(page, "APPEARANCE")
	makeSegmented(page, "menuColor", "Menu Color", { "Violet", "Green", "Pink", "Cyan", "Gold", "Red" }, "Violet", function(name)
		if not S.rainbow then
			setAccent(ACCENTS[name])
			refreshPreview()
		end
	end)
	makeToggle(page, "rainbow", "Rainbow Menu", false, function(v)
		if not v then
			setAccent(ACCENTS[S.menuColor])
			refreshPreview()
		end
	end)
	makeSlider(page, "opacity", "Menu Opacity", 50, 100, 100, "%", applyOpacity)
	makeSlider(page, "menuScale", "Menu Scale", 70, 120, 100, "%", function(v)
		userScale = v / 100
		updateFit()
	end)
	makeSection(page, "HUD")
	makeToggle(page, "watermark", "Watermark + FPS", false, function(v)
		watermark.Visible = v
	end)
	makeToggle(page, "notif", "Notifications", true)
	makeToggle(page, "streamMode", "Stream Mode", false)
	makeSection(page, "CONFIG")
	makeSegmented(page, "slot", "Config Slot", { "1", "2", "3", "4" }, "1")
	makeButton(page, "SAVE CONFIG", function()
		toast("Config " .. S.slot .. " saved (visual only)")
	end)
	makeButton(page, "LOAD CONFIG", function()
		toast("Config " .. S.slot .. " loaded (visual only)")
	end)
	makeButton(page, "RESET CONFIG", function()
		toast("Config reset (visual only)")
	end)
	makeSection(page, "ABOUT")
	makeInfo(page, "Fluorite - Roblox edition. Visual build: the menu, overlays and animations work, but the options do not affect the game yet. Open the menu with 5 taps using one finger.")
end

--------------------------------------------------------------------------
-- TABS
--------------------------------------------------------------------------
local TABS = {
	{ "Aimbot", buildAimbot },
	{ "Weapon", buildWeapon },
	{ "Visual", buildVisual },
	{ "Player", buildPlayer },
	{ "Settings", buildSettings },
}
local TAB_Y0, TAB_STEP = 74, 42

local indicator = create("Frame", {
	Position = UDim2.new(0, 0, 0, TAB_Y0 + 8),
	Size = UDim2.fromOffset(3, 20),
	BorderSizePixel = 0,
	BackgroundColor3 = THEME.accent,
	Parent = sidebar,
}, { cornerFull() })
onAccent(function(c)
	indicator.BackgroundColor3 = c
end)

local tabButtons, tabDots, pages, currentTab = {}, {}, {}, 0

local function selectTab(i)
	if i == currentTab then
		return
	end
	currentTab = i
	for idx, page in ipairs(pages) do
		if idx == i then
			page.Visible = true
			page.Position = UDim2.new(0, 10, 0, 26)
			tween(page, 0.32, { Position = UDim2.new(0, 10, 0, 8) })
		else
			page.Visible = false
		end
		local active = idx == i
		tween(tabButtons[idx], 0.2, {
			TextColor3 = active and THEME.text or THEME.sub,
			BackgroundTransparency = active and 0.82 or 1,
		})
		tween(tabDots[idx], 0.2, { BackgroundColor3 = active and THEME.accent or THEME.off })
	end
	tween(indicator, 0.3, { Position = UDim2.new(0, 0, 0, TAB_Y0 + (i - 1) * TAB_STEP + 8) }, Enum.EasingStyle.Back)
	topTitle.Text = TABS[i][1]
	topTitle.TextTransparency = 1
	topTitle.Position = UDim2.fromOffset(34, 0)
	tween(topTitle, 0.3, { TextTransparency = 0, Position = UDim2.fromOffset(20, 0) })
end

for i, def in ipairs(TABS) do
	local b = create("TextButton", {
		Position = UDim2.new(0, 10, 0, TAB_Y0 + (i - 1) * TAB_STEP),
		Size = UDim2.new(1, -20, 0, 36),
		BackgroundColor3 = THEME.accent,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = def[1],
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = THEME.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = sidebar,
	}, {
		corner(9),
		create("UIPadding", { PaddingLeft = UDim.new(0, 34) }),
	})
	local dot = create("Frame", {
		Position = UDim2.new(0, -20, 0.5, -4),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = THEME.off,
		BorderSizePixel = 0,
		Rotation = 45,
		Parent = b,
	}, { corner(2) })
	onAccent(function(c)
		b.BackgroundColor3 = c
		if currentTab == i then
			dot.BackgroundColor3 = c
		end
	end)
	tabButtons[i] = b
	tabDots[i] = dot
	local page = newPage()
	pages[i] = page
	def[2](page)
	b.Activated:Connect(function()
		selectTab(i)
	end)
end
refreshPreview()
updateCrosshair()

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
		tween(shadow, 0.4, { BackgroundTransparency = 0.6 })
		tween(curtain, 0.35, { BackgroundTransparency = 1 }).Completed:Connect(function()
			if openToken == token then
				curtain.Visible = false
			end
		end)
		for i, b in ipairs(tabButtons) do
			local y = TAB_Y0 + (i - 1) * TAB_STEP
			b.Position = UDim2.new(0, -24, 0, y)
			b.TextTransparency = 1
			task.delay(0.06 * i, function()
				tween(b, 0.4, { Position = UDim2.new(0, 10, 0, y), TextTransparency = 0 })
			end)
		end
	else
		curtain.Visible = true
		tween(pop, 0.25, { Scale = 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(shadow, 0.25, { BackgroundTransparency = 1 })
		local tw = tween(curtain, 0.25, { BackgroundTransparency = 0 })
		tw.Completed:Connect(function()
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
-- 5 TOQUES CON UN DEDO PARA ABRIR
--------------------------------------------------------------------------
do
	local pressed = {} -- [input] = { t, pos, multi }
	local activeCount = 0
	local tapCount, lastTapAt, lastTapPos = 0, 0, Vector2.new(0, 0)

	local function isTapInput(input)
		return input.UserInputType == Enum.UserInputType.Touch
			or (CONFIG.AllowMouseTestTaps and input.UserInputType == Enum.UserInputType.MouseButton1)
	end

	track(UserInputService.InputBegan:Connect(function(input)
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
			tapCount = 0 -- dos dedos a la vez: se reinicia la cuenta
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
-- ANIMACIONES CONTINUAS (titulo, radar, rainbow, FPS)
--------------------------------------------------------------------------
do
	local hue, rbTimer = 0, 0
	local fpsFrames, fpsTimer = 0, 0
	track(RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()
		if holder.Visible then
			titleGrad.Rotation = (now * 45) % 360
		end
		if radar.Visible then
			radarSweep.Rotation = (now * 120) % 360
			for i, d in ipairs(radarDots) do
				local a = now * (0.35 + i * 0.12) + i * 2.1
				local r = 0.12 + 0.1 * i
				d.Position = UDim2.fromScale(0.5 + math.cos(a) * r, 0.5 + math.sin(a) * r)
			end
		end
		if S.rainbow then
			rbTimer = rbTimer + dt
			hue = (hue + dt * 0.12) % 1
			if rbTimer >= 0.1 then
				rbTimer = 0
				setAccent(Color3.fromHSV(hue, 0.6, 1))
				refreshPreview()
			end
		end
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

selectTab(1)
applyOpacity()
toast("Fluorite loaded - tap 5 times to open")
