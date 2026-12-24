--[[
	FLUORITE (Roblox) - menu VISUAL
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
	WindowWidth = 560,
	WindowHeight = 340,
}

local ACCENTS = {
	Violet = Color3.fromRGB(139, 92, 246),
	Green = Color3.fromRGB(52, 211, 153),
	Pink = Color3.fromRGB(244, 114, 182),
	Cyan = Color3.fromRGB(34, 211, 238),
}

local THEME = {
	bg = Color3.fromRGB(14, 14, 20),
	panel = Color3.fromRGB(20, 20, 29),
	row = Color3.fromRGB(27, 27, 38),
	off = Color3.fromRGB(58, 58, 76),
	text = Color3.fromRGB(235, 235, 245),
	sub = Color3.fromRGB(140, 140, 165),
	danger = Color3.fromRGB(239, 68, 68),
	good = Color3.fromRGB(74, 222, 128),
	accent = ACCENTS.Violet,
}

local ESP_COLORS = {
	Violet = Color3.fromRGB(139, 92, 246),
	Green = Color3.fromRGB(74, 222, 128),
	Red = Color3.fromRGB(239, 68, 68),
	White = Color3.fromRGB(240, 240, 240),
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
local streamCtl = nil
local refreshPreview = function() end

-- Circulo FOV (decorativo)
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

-- Ventana: Anchor (se arrastra) > Holder (escala al tamano de pantalla) > Window (animacion de apertura)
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
local window = create("CanvasGroup", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = THEME.bg,
	BorderSizePixel = 0,
	GroupTransparency = 1,
	Parent = holder,
}, { corner(14) })
local pop = create("UIScale", { Scale = 0.85, Parent = window })
create("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(22, 19, 36), THEME.bg),
	Rotation = 90,
	Parent = window,
})
local winStroke = create("UIStroke", {
	Thickness = 1.2,
	Transparency = 0.35,
	Color = THEME.accent,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Parent = window,
})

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

local function windowTransparency()
	if S.stream then
		return 1 - (S.ghost or 55) / 100
	end
	return (100 - (S.opacity or 100)) / 100
end

local function refreshStroke()
	winStroke.Color = S.stream and THEME.danger or THEME.accent
end
onAccent(refreshStroke)

--------------------------------------------------------------------------
-- TOAST
--------------------------------------------------------------------------
local currentToast = nil
local function toast(text)
	if currentToast then
		currentToast:Destroy()
	end
	local t = create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -44),
		Size = UDim2.fromOffset(280, 32),
		BackgroundColor3 = THEME.panel,
		TextColor3 = THEME.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		Text = text,
		ZIndex = 50,
		Parent = gui,
	}, {
		corner(10),
		create("UIStroke", { Color = THEME.accent, Thickness = 1, Transparency = 0.4 }),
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
-- CABECERA
--------------------------------------------------------------------------
local header = create("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundColor3 = THEME.panel,
	BorderSizePixel = 0,
	Parent = window,
})
local headLine = create("Frame", {
	Position = UDim2.new(0, 0, 1, -1),
	Size = UDim2.new(1, 0, 0, 1),
	BorderSizePixel = 0,
	BackgroundColor3 = THEME.accent,
	BackgroundTransparency = 0.55,
	Parent = header,
})
local gem = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(24, 20),
	Size = UDim2.fromOffset(15, 15),
	Rotation = 45,
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	Parent = header,
}, { corner(3) })
local gemGrad = create("UIGradient", { Rotation = 45, Parent = gem })
local title = create("TextLabel", {
	Position = UDim2.fromOffset(44, 0),
	Size = UDim2.new(0, 100, 1, 0),
	BackgroundTransparency = 1,
	Text = "FLUORITE",
	Font = Enum.Font.GothamBlack,
	TextSize = 16,
	TextColor3 = Color3.new(1, 1, 1),
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = header,
})
local titleGrad = create("UIGradient", { Parent = title })
create("TextLabel", {
	Position = UDim2.fromOffset(142, 0),
	Size = UDim2.new(0, 120, 1, 0),
	BackgroundTransparency = 1,
	Text = "VISUAL BUILD",
	Font = Enum.Font.GothamMedium,
	TextSize = 10,
	TextColor3 = THEME.sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = header,
})

onAccent(function(c)
	headLine.BackgroundColor3 = c
	gemGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), c)
	titleGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), c)
end)

-- Boton de stream rapido
local streamBtn = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -50, 0.5, 0),
	Size = UDim2.fromOffset(104, 24),
	BackgroundColor3 = THEME.row,
	AutoButtonColor = false,
	Text = "",
	Parent = header,
}, { cornerFull() })
local streamDot = create("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 10, 0.5, 0),
	Size = UDim2.fromOffset(8, 8),
	BackgroundColor3 = THEME.sub,
	BorderSizePixel = 0,
	Parent = streamBtn,
}, { cornerFull() })
local streamLabel = create("TextLabel", {
	Position = UDim2.fromOffset(24, 0),
	Size = UDim2.new(1, -28, 1, 0),
	BackgroundTransparency = 1,
	Text = "STREAM OFF",
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = THEME.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = streamBtn,
})
local streamPulse = TweenService:Create(
	streamDot,
	TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ BackgroundTransparency = 0.75 }
)

local closeBtn = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0),
	Size = UDim2.fromOffset(28, 24),
	BackgroundColor3 = THEME.row,
	AutoButtonColor = false,
	Text = "X",
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = THEME.text,
	Parent = header,
}, { corner(7) })

-- Arrastrar la ventana desde la cabecera
do
	local dragging, dragStart, startPos = false, nil, nil
	track(header.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			dragStart = input.Position
			startPos = anchor.Position
		end
	end))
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

--------------------------------------------------------------------------
-- CUERPO: SIDEBAR + CONTENIDO
--------------------------------------------------------------------------
local body = create("Frame", {
	Name = "Body",
	Position = UDim2.fromOffset(0, 40),
	Size = UDim2.new(1, 0, 1, -40),
	BackgroundTransparency = 1,
	Parent = window,
})
local sidebar = create("Frame", {
	Size = UDim2.new(0, 118, 1, 0),
	BackgroundColor3 = THEME.panel,
	BorderSizePixel = 0,
	Parent = body,
})
local content = create("Frame", {
	Position = UDim2.fromOffset(118, 0),
	Size = UDim2.new(1, -118, 1, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Parent = body,
})
create("TextLabel", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 10, 1, -8),
	Size = UDim2.new(1, -20, 0, 26),
	BackgroundTransparency = 1,
	Text = "5 taps to open",
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = THEME.sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = sidebar,
})

local indicator = create("Frame", {
	Position = UDim2.new(0, 0, 0, 15),
	Size = UDim2.fromOffset(3, 20),
	BorderSizePixel = 0,
	BackgroundColor3 = THEME.accent,
	Parent = sidebar,
}, { cornerFull() })
onAccent(function(c)
	indicator.BackgroundColor3 = c
end)

--------------------------------------------------------------------------
-- CONTROLES
--------------------------------------------------------------------------
local function newPage()
	local page = create("ScrollingFrame", {
		Position = UDim2.new(0, 8, 0, 6),
		Size = UDim2.new(1, -16, 1, -12),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = content,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }),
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
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = row,
	}, { cornerFull() })
	tween(dot, 0.45, { Size = UDim2.fromOffset(240, 240), BackgroundTransparency = 1 }).Completed:Connect(function()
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
	}, { corner(8) })
end

local function makeSection(page, text)
	create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = THEME.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = nextOrder(page),
		Parent = page,
	}, { create("UIPadding", { PaddingLeft = UDim.new(0, 4) }) })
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
	}, { create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }) })
end

local function makeToggle(page, id, label, default, onChange)
	local row = makeRow(page, 34)
	create("TextLabel", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -70, 1, 0),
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
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(40, 20),
		BackgroundColor3 = THEME.off,
		BorderSizePixel = 0,
		Parent = row,
	}, { cornerFull() })
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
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
		local t = animate and 0.2 or 0
		tween(sw, t, { BackgroundColor3 = value and THEME.accent or THEME.off })
		tween(knob, t, { Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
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
	local row = makeRow(page, 48)
	create("TextLabel", {
		Position = UDim2.fromOffset(12, 4),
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
		Position = UDim2.new(1, -12, 0, 4),
		Size = UDim2.new(0.4, 0, 0, 22),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = THEME.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
	local track_ = create("Frame", {
		Position = UDim2.new(0, 12, 0, 34),
		Size = UDim2.new(1, -24, 0, 6),
		BackgroundColor3 = THEME.off,
		BorderSizePixel = 0,
		Parent = row,
	}, { cornerFull() })
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = THEME.accent,
		BorderSizePixel = 0,
		Parent = track_,
	}, { cornerFull() })
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = track_,
	}, { cornerFull() })
	local hit = create("TextButton", {
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 1, -24),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 6,
		Parent = row,
	})

	local value = default
	S[id] = value
	local function render(animate)
		local alpha = (value - min) / (max - min)
		local t = animate and 0.08 or 0
		tween(fill, t, { Size = UDim2.fromScale(alpha, 1) })
		tween(knob, t, { Position = UDim2.fromScale(alpha, 0.5) })
		valLabel.Text = tostring(value) .. (suffix or "")
	end
	render(false)
	onAccent(function(c)
		fill.BackgroundColor3 = c
		valLabel.TextColor3 = c
	end)

	local function setFromX(x)
		local w = track_.AbsoluteSize.X
		if w <= 0 then
			return
		end
		local alpha = math.clamp((x - track_.AbsolutePosition.X) / w, 0, 1)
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
	local row = makeRow(page, 58)
	create("TextLabel", {
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -24, 0, 20),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local holderRow = create("Frame", {
		Position = UDim2.fromOffset(12, 28),
		Size = UDim2.new(1, -24, 0, 22),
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
	local function render()
		for name, b in pairs(buttons) do
			local sel = name == current
			tween(b, 0.18, {
				BackgroundColor3 = sel and THEME.accent or THEME.off,
				TextColor3 = sel and Color3.new(1, 1, 1) or THEME.sub,
			})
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
		}, { corner(6) })
		buttons[name] = b
		b.Activated:Connect(function(input)
			ripple(row, input)
			current = name
			S[id] = name
			render()
			if onChange then
				onChange(name)
			end
		end)
	end
	onAccent(render)
end

local function makeButton(page, label, callback)
	local row = makeRow(page, 34)
	local stroke = create("UIStroke", { Thickness = 1, Color = THEME.accent, Transparency = 0.5, Parent = row })
	onAccent(function(c)
		stroke.Color = c
	end)
	local btn = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = THEME.text,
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
	makeToggle(page, "showFov", "Show FOV Circle", false, function(v)
		fovCircle.Visible = v
	end)
	makeSlider(page, "fov", "FOV Size", 20, 300, 120, "", function(v)
		fovCircle.Size = UDim2.fromOffset(v * 2, v * 2)
	end)
	makeSlider(page, "smooth", "Smoothness", 0, 100, 35, "%")
	makeSlider(page, "aimDist", "Aim Distance", 50, 1000, 300, "m")
	makeSegmented(page, "bone", "Target Bone", { "Head", "Neck", "Chest" }, "Head")
	makeSection(page, "CHECKS")
	makeToggle(page, "visCheck", "Visible Check", true)
	makeToggle(page, "teamCheck", "Team Check", true)
	makeToggle(page, "knockCheck", "Ignore Knocked", false)
end

local function buildVisual(page)
	makeSection(page, "PREVIEW")
	local pv = create("Frame", {
		Size = UDim2.new(1, 0, 0, 150),
		BackgroundColor3 = Color3.fromRGB(10, 10, 15),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(page),
		Parent = page,
	}, {
		corner(8),
		create("UIStroke", { Color = THEME.off, Thickness = 1, Transparency = 0.5 }),
	})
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
	local body_ = Color3.fromRGB(70, 70, 90)
	create("Frame", { Position = UDim2.new(0.5, -8, 0, 8), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = body_, BorderSizePixel = 0, Parent = actor }, { cornerFull() })
	create("Frame", { Position = UDim2.new(0.5, -13, 0, 26), Size = UDim2.fromOffset(26, 36), BackgroundColor3 = body_, BorderSizePixel = 0, Parent = actor }, { corner(4) })
	create("Frame", { Position = UDim2.new(0.5, -13, 0, 62), Size = UDim2.fromOffset(11, 30), BackgroundColor3 = body_, BorderSizePixel = 0, Parent = actor }, { corner(3) })
	create("Frame", { Position = UDim2.new(0.5, 2, 0, 62), Size = UDim2.fromOffset(11, 30), BackgroundColor3 = body_, BorderSizePixel = 0, Parent = actor }, { corner(3) })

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

	local hb = create("Frame", {
		Position = UDim2.new(0, -9, 0, 0),
		Size = UDim2.new(0, 4, 1, 0),
		BackgroundColor3 = Color3.fromRGB(30, 30, 40),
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
	local snap = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.fromOffset(1, 26),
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
		hb.Visible = S.health and true or false
		nameLbl.Visible = S.name and true or false
		distLbl.Visible = S.distance and true or false
	end

	makeSection(page, "ESP")
	local function rp()
		refreshPreview()
	end
	makeToggle(page, "esp", "Enable ESP", true, rp)
	makeToggle(page, "box", "Box", true, rp)
	makeToggle(page, "skeleton", "Skeleton", false, rp)
	makeToggle(page, "name", "Name", true, rp)
	makeToggle(page, "health", "Health Bar", true, rp)
	makeToggle(page, "distance", "Distance", false, rp)
	makeToggle(page, "lines", "Snaplines", false, rp)
	makeToggle(page, "chams", "Chams", false, rp)
	makeSegmented(page, "espColor", "ESP Color", { "Violet", "Green", "Red", "White" }, "Violet", rp)
	makeSlider(page, "espDist", "Max Distance", 50, 2000, 800, "m")
end

local function buildMisc(page)
	makeSection(page, "MOVEMENT")
	makeToggle(page, "speed", "Speed", false)
	makeSlider(page, "walkSpeed", "Walk Speed", 16, 120, 16, "")
	makeToggle(page, "jump", "Jump Power", false)
	makeSlider(page, "jumpPower", "Jump Height", 50, 200, 50, "")
	makeToggle(page, "infJump", "Infinite Jump", false)
	makeToggle(page, "noclip", "Noclip", false)
	makeToggle(page, "fly", "Fly", false)
	makeSection(page, "WORLD")
	makeToggle(page, "fullbright", "Fullbright", false)
	makeToggle(page, "noFog", "No Fog", false)
	makeSlider(page, "camFov", "Camera FOV", 40, 120, 70, "")
end

local function buildConfig(page)
	makeSection(page, "APPEARANCE")
	makeSegmented(page, "menuColor", "Menu Color", { "Violet", "Green", "Pink", "Cyan" }, "Violet", function(name)
		setAccent(ACCENTS[name])
		refreshPreview()
	end)
	makeSlider(page, "opacity", "Menu Opacity", 40, 100, 100, "%", function()
		if menuOpen then
			tween(window, 0.2, { GroupTransparency = windowTransparency() })
		end
	end)
	makeSlider(page, "menuScale", "Menu Scale", 70, 120, 100, "%", function(v)
		userScale = v / 100
		updateFit()
	end)
	makeSection(page, "CONFIG")
	makeButton(page, "SAVE CONFIG", function()
		toast("Config saved (visual only)")
	end)
	makeButton(page, "LOAD CONFIG", function()
		toast("Config loaded (visual only)")
	end)
	makeButton(page, "RESET CONFIG", function()
		toast("Config reset (visual only)")
	end)
end

local function buildStream(page)
	makeSection(page, "STREAM MODE")
	streamCtl = makeToggle(page, "stream", "Stream Mode", false, function(on)
		streamLabel.Text = on and "STREAM ON" or "STREAM OFF"
		tween(streamBtn, 0.2, { BackgroundColor3 = on and THEME.danger or THEME.row })
		streamDot.BackgroundColor3 = on and Color3.new(1, 1, 1) or THEME.sub
		if on then
			streamPulse:Play()
		else
			streamPulse:Cancel()
			streamDot.BackgroundTransparency = 0
		end
		if menuOpen then
			tween(window, 0.3, { GroupTransparency = windowTransparency() })
		end
		refreshStroke()
		if S.refreshPill then
			S.refreshPill()
		end
		toast(on and "Stream mode ON (visual)" or "Stream mode OFF")
	end)
	makeToggle(page, "hideCapture", "Hide From Capture", true)
	makeToggle(page, "badge", "Floating Badge", true, function()
		if S.refreshPill then
			S.refreshPill()
		end
	end)
	makeSlider(page, "ghost", "Ghost Opacity", 20, 90, 55, "%", function()
		if menuOpen and S.stream then
			tween(window, 0.2, { GroupTransparency = windowTransparency() })
		end
	end)
	makeInfo(page, "Visual only: Stream Mode dims the menu, turns the border red and shows a badge. It does not hide anything from screen recorders yet.")
end

--------------------------------------------------------------------------
-- TABS
--------------------------------------------------------------------------
local TABS = {
	{ "Aimbot", buildAimbot },
	{ "Visual", buildVisual },
	{ "Misc", buildMisc },
	{ "Config", buildConfig },
	{ "Stream", buildStream },
}

local tabButtons, pages, currentTab = {}, {}, 0

local function selectTab(i)
	if i == currentTab then
		return
	end
	currentTab = i
	for idx, page in ipairs(pages) do
		if idx == i then
			page.Visible = true
			page.Position = UDim2.new(0, 8, 0, 24)
			tween(page, 0.3, { Position = UDim2.new(0, 8, 0, 6) })
		else
			page.Visible = false
		end
		local b = tabButtons[idx]
		tween(b, 0.2, {
			TextColor3 = idx == i and THEME.text or THEME.sub,
			BackgroundTransparency = idx == i and 0.88 or 1,
		})
	end
	tween(indicator, 0.3, { Position = UDim2.new(0, 0, 0, 8 + (i - 1) * 40 + 7) }, Enum.EasingStyle.Back)
end

for i, def in ipairs(TABS) do
	local b = create("TextButton", {
		Position = UDim2.new(0, 8, 0, 8 + (i - 1) * 40),
		Size = UDim2.new(1, -16, 0, 34),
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
		corner(8),
		create("UIPadding", { PaddingLeft = UDim.new(0, 14) }),
	})
	onAccent(function(c)
		b.BackgroundColor3 = c
	end)
	tabButtons[i] = b
	local page = newPage()
	pages[i] = page
	def[2](page)
	b.Activated:Connect(function()
		selectTab(i)
	end)
end
refreshPreview()

--------------------------------------------------------------------------
-- PILDORA DE STREAM (visible solo con el menu cerrado)
--------------------------------------------------------------------------
local pill = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(120, 22),
	BackgroundColor3 = THEME.danger,
	BackgroundTransparency = 0.25,
	Visible = false,
	Parent = gui,
}, { cornerFull() })
local pillDot = create("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 10, 0.5, 0),
	Size = UDim2.fromOffset(7, 7),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	Parent = pill,
}, { cornerFull() })
create("TextLabel", {
	Position = UDim2.fromOffset(24, 0),
	Size = UDim2.new(1, -28, 1, 0),
	BackgroundTransparency = 1,
	Text = "STREAM MODE",
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextColor3 = Color3.new(1, 1, 1),
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = pill,
})
TweenService:Create(pillDot, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.7 }):Play()

S.refreshPill = function()
	pill.Visible = (S.stream and S.badge and not menuOpen) and true or false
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
		window.GroupTransparency = 1
		tween(pop, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(window, 0.3, { GroupTransparency = windowTransparency() })
		for i, b in ipairs(tabButtons) do
			local y = 8 + (i - 1) * 40
			b.Position = UDim2.new(0, -24, 0, y)
			b.TextTransparency = 1
			task.delay(0.05 * i, function()
				tween(b, 0.35, { Position = UDim2.new(0, 8, 0, y), TextTransparency = 0 })
			end)
		end
	else
		tween(pop, 0.25, { Scale = 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tw = tween(window, 0.25, { GroupTransparency = 1 })
		tw.Completed:Connect(function()
			if openToken == token then
				holder.Visible = false
			end
		end)
	end
	S.refreshPill()
end

closeBtn.Activated:Connect(function()
	setMenu(false)
end)
streamBtn.Activated:Connect(function()
	if streamCtl then
		streamCtl.set(not S.stream)
	end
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
-- ANIMACION CONTINUA DEL TITULO
--------------------------------------------------------------------------
track(RunService.Heartbeat:Connect(function()
	if not holder.Visible then
		return
	end
	local r = (os.clock() * 45) % 360
	titleGrad.Rotation = r
	gemGrad.Rotation = r
end))

selectTab(1)
toast("Fluorite loaded - tap 5 times to open")
