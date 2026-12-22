--[[
	TROPA DESGRACA v3  |  Camera Aimbot + Silent Aim + ESP + Hitbox  |  Roblox (Delta mobile/PC)
	Blue Tropa Desgraca theme, animated top menu (draggable), EN/ES/PT, FPS booster, exclusive aim modes, frame-based ESP.
	Running the script again reloads it cleanly.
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
-- CONFIG (internal values are always English)
----------------------------------------------------------------------
local Config = {
	Aim = {
		Enabled = true, Mode = "Always", Part = "Head", Priority = "Crosshair",
		FOV = 160, ShowFOV = true, FOVFilled = false, FOVOrigin = "Center", FOVColor = "Theme",
		Speed = 0.5, Stabilize = 0.3, MaxTurn = 720, Sticky = true, Prediction = 0, OffsetY = 0,
		TeamCheck = true, FriendCheck = true, WallCheck = true, IgnoreFF = true, MaxDist = 1000,
	},
	Silent = {
		Enabled = false, Part = "Head", FOV = 120, ShowFOV = true, FOVOrigin = "Center", FOVColor = "Cyan",
		HitChance = 100, Prediction = 0, Mouse = true, Raycast = true, FindPart = true, CamRays = true,
		TeamCheck = true, FriendCheck = true, WallCheck = true, IgnoreFF = true, MaxDist = 1000,
	},
	Trigger = { Enabled = false, Delay = 60, TeamCheck = true, FriendCheck = true, MaxDist = 500 },
	Hitbox = { Enabled = false, Part = "HumanoidRootPart", Size = 8, Transparency = 0.7, TeamCheck = true, FriendCheck = true },
	Magic = { Enabled = false, Mode = "Radius", Part = "Head", Radius = 14, FOV = 220, HitChance = 100, Wallbang = true, Range = 1,
		Mouse = true, TeamCheck = true, FriendCheck = true, WallCheck = false, IgnoreFF = true, MaxDist = 2000 },
	Exploit = {
		TeamCheck = true, FriendCheck = true,
		Noclip = false, Speed = false, SpeedValue = 40, Jump = false, JumpValue = 90, InfJump = false, Fly = false, FlySpeed = 60,
		TpPos = "Behind", TpFollow = false, ClickTP = false, Fling = false,
		Capture = false, LoopKill = false, ReplayDelay = 0.5,
		GunMods = false, NoRecoil = true, NoSpread = true, FastFire = true, InfAmmo = true, FastReload = true, LongRange = true,
		DamageUp = false, AutoGun = true, RateMult = 4, RangeMult = 3, DamageMult = 2,
		Rapid = false, RapidMode = "Hold", RapidRate = 20, Reach = false, ReachSize = 14,
		Fullbright = false, AntiAFK = true,
	},
	ESP = {
		Enabled = true, TeamCheck = true, FriendCheck = true, Friends = "Normal", MaxDist = 2000,
		ColorMode = "Visible/Hidden", OnlyVisible = false, TextSize = 13, Thickness = 1,
		BoxType = "2D", BoxFill = false, FillAlpha = 0.25,
		Name = true, NameType = "Display", Distance = true, Health = true, HealthPos = "Left", HealthText = false, Tool = false,
		Tracer = false, TracerFrom = "Bottom", Skeleton = false, HeadDot = false, LookLine = false, Arrows = false,
		Chams = false, ChamsStyle = "Fill", ChamsFill = 0.5, ChamsThrough = true,
		EnemyColor = "Red", VisibleColor = "Green", FriendColor = "Cyan",
	},
	Radar = { Enabled = false, Size = 130, Range = 150 },
	Misc = { CamFOV = false, CamFOVValue = 90, Crosshair = false, CrossColor = "Theme", TargetHUD = true, Watermark = true },
	UI = { Theme = "Tropa", Surface = "Navy", Lang = "English", Scale = 1, QuickButton = true, Anim = true, PosX = 0, PosY = 84 },
	FPS = { Enabled = false, Preset = "Medium", LightESP = false, Quality = true, Shadows = true, Effects = true, Particles = true,
		Lights = false, Materials = false, Textures = false, Terrain = true, Uncap = true },
}

local PAL = {
	Red = Color3.fromRGB(255, 70, 70), Orange = Color3.fromRGB(255, 150, 50),
	Yellow = Color3.fromRGB(255, 225, 70), Green = Color3.fromRGB(80, 235, 120),
	Cyan = Color3.fromRGB(60, 225, 235), Blue = Color3.fromRGB(70, 150, 255),
	Purple = Color3.fromRGB(170, 100, 255), Pink = Color3.fromRGB(255, 90, 170),
	White = Color3.fromRGB(245, 245, 245),
}
local PALNAMES = { "Red", "Orange", "Yellow", "Green", "Cyan", "Blue", "Purple", "Pink", "White" }
local COLOR_OPTS = { "Theme", "Rainbow", "Red", "Orange", "Yellow", "Green", "Cyan", "Blue", "Purple", "Pink", "White" }
local function palc(name) return PAL[name] or PAL.Red end

----------------------------------------------------------------------
-- LANGUAGE (dictionary is filled later by loadDict)
----------------------------------------------------------------------
local LANGS = { English = "en", Espanol = "es", Portugues = "pt" }
local LANG = "en"
local DICT = {}
local trReg = {}
local function tr(s)
	if LANG == "en" then return s end
	local d = DICT[s]
	return (d and d[LANG]) or s
end
local function trl(inst, prop, en)
	trReg[#trReg + 1] = { inst, prop, en }
	inst[prop] = tr(en)
end
local function trFn(fn)
	trReg[#trReg + 1] = fn
	fn()
end
local function applyLang()
	for _, r in ipairs(trReg) do
		if type(r) == "function" then pcall(r) else pcall(function() r[1][r[2]] = tr(r[3]) end) end
	end
end
local function loadDict(str)
	for line in str:gmatch("[^\n]+") do
		local en, es, pt = line:match("^(.-)|(.-)|(.-)$")
		if en then DICT[en] = { es = es, pt = pt } end
	end
end

----------------------------------------------------------------------
-- GUI ROOT, THEME (accent), SURFACES, TOASTS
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
	local ok = pcall(function() Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not ok or not Gui.Parent then Gui.Parent = LP:WaitForChild("PlayerGui") end
end
local HLFolder = Instance.new("Folder")
HLFolder.Name = "h"
HLFolder.Parent = Gui

local C_TXT, C_DIM = Color3.fromRGB(238, 242, 252), Color3.fromRGB(140, 155, 190)

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 6)
	c.Parent = o
	return c
end
local function tw(inst, t, props, style, dir)
	local tween = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end

local THEMES = {
	Tropa = Color3.fromRGB(62, 142, 255), Ice = Color3.fromRGB(150, 215, 255), Gold = Color3.fromRGB(255, 200, 70),
	Red = Color3.fromRGB(255, 70, 80), Green = Color3.fromRGB(80, 235, 130), Purple = Color3.fromRGB(170, 100, 255),
	Pink = Color3.fromRGB(255, 90, 170), Orange = Color3.fromRGB(255, 150, 50), Rainbow = Color3.fromRGB(62, 142, 255),
}
local THEME_ORDER = { "Tropa", "Ice", "Gold", "Red", "Green", "Purple", "Pink", "Orange", "Rainbow" }
local SURF = {
	Navy = { Color3.fromRGB(8, 14, 34), Color3.fromRGB(14, 25, 58), Color3.fromRGB(23, 40, 88) },
	Black = { Color3.fromRGB(9, 9, 12), Color3.fromRGB(18, 18, 24), Color3.fromRGB(30, 30, 40) },
	Violet = { Color3.fromRGB(15, 9, 30), Color3.fromRGB(26, 17, 50), Color3.fromRGB(42, 28, 80) },
	Forest = { Color3.fromRGB(7, 17, 14), Color3.fromRGB(13, 30, 25), Color3.fromRGB(22, 50, 40) },
	Crimson = { Color3.fromRGB(22, 8, 10), Color3.fromRGB(38, 14, 18), Color3.fromRGB(62, 22, 30) },
}
local SURF_ORDER = { "Navy", "Black", "Violet", "Forest", "Crimson" }
local accentColor = THEMES.Tropa
local surfC = SURF.Navy
local accents, surfs = {}, {}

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
		if type(a) == "function" then pcall(a, col) else pcall(function() a[1][a[2]] = col end) end
	end
end
local function themeColor(name)
	if name == "Rainbow" then return Color3.fromHSV((os.clock() * 0.15) % 1, 0.7, 1) end
	return THEMES[name] or THEMES.Tropa
end
local function sf(inst, prop, lvl)
	surfs[#surfs + 1] = { inst, prop, lvl }
	inst[prop] = surfC[lvl]
	return inst
end
local function applySurface(name)
	surfC = SURF[name] or SURF.Navy
	for _, s in ipairs(surfs) do pcall(function() s[1][s[2]] = surfC[s[3]] end) end
end
local function colorOpt(name, now)
	if name == "Theme" then return accentColor end
	if name == "Rainbow" then return Color3.fromHSV(((now or os.clock()) * 0.3) % 1, 0.85, 1) end
	return palc(name)
end

local ToastHolder = Instance.new("Frame")
ToastHolder.BackgroundTransparency = 1
ToastHolder.Size = UDim2.new(0, 320, 1, 0)
ToastHolder.AnchorPoint = Vector2.new(0.5, 0)
ToastHolder.Position = UDim2.new(0.5, 0, 0, 90)
ToastHolder.ZIndex = 20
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
	t.BackgroundColor3 = surfC[2]
	t.BackgroundTransparency = 1
	t.BorderSizePixel = 0
	t.TextColor3 = C_TXT
	t.TextTransparency = 1
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 12
	t.Text = text
	t.Parent = ToastHolder
	corner(t, 8)
	local s = Instance.new("UIStroke")
	s.Color = col or accentColor
	s.Thickness = 1
	s.Transparency = 1
	s.Parent = t
	tw(t, 0.2, { BackgroundTransparency = 0.08, TextTransparency = 0 })
	tw(s, 0.2, { Transparency = 0 })
	task.delay(2.8, function()
		pcall(function()
			tw(t, 0.25, { BackgroundTransparency = 1, TextTransparency = 1 })
			tw(s, 0.25, { Transparency = 1 })
		end)
		task.wait(0.3)
		pcall(function() t:Destroy() end)
	end)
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
	for r, row in ipairs(DINO) do
		for k = 1, #row do
			if row:sub(k, k) == "#" then
				local c = Instance.new("Frame")
				c.BorderSizePixel = 0
				c.Size = UDim2.fromOffset(px, px)
				c.Position = UDim2.fromOffset((k - 1) * px, (r - 1) * px)
				c.Parent = f
				acc(c, "BackgroundColor3")
			end
		end
	end
	return f
end

local conns = {}
local function track(c) conns[#conns + 1] = c return c end

local errSeen = {}
local function safe(name, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok and not errSeen[name] then
		errSeen[name] = true
		warn("[TPD] " .. name .. ": " .. tostring(err))
		notify("Error: " .. name, Color3.fromRGB(255, 80, 80))
	end
end

----------------------------------------------------------------------
-- LOGO (embedded, written to the executor workspace and loaded as a custom asset)
----------------------------------------------------------------------
local LOGO_B64 = [==[
iVBORw0KGgoAAAANSUhEUgAAAPAAAADwCAMAAAAJixmgAAADAFBMVEVacZ1kX2EiU6FfX2ggJStXZJKMl65rYl9iXGQQMZE3VnFWZpQcLWMyLihVZZiRdVcyLSRmUSReeMJgEBCIkqOgoKaRotEvVJ53hp43W6JzhZ2To8hujsmrmV9nh7iKd18sJRxIOTVGODNHNi6XdDWiXFrZ7vs4UpFrkKt////n0qUOe/h4mNdUURlZSDxyjcSkolyZj3KdjHKmo5q3zOb//382SHKLeWX/AAAzMWpVIFJZc8pJcsR+gHz/AP//f3/ZrqLh06YAJt9GNFZVRj1QeMe5wbvWyq/SxqcnPGk9VntrhseqVaqcgjomPW48QzQ/S3wA/wB//3+Afa2q//+iwNLBnnHIuZTCnore1cwAAACMh4urqa7m5+uVlJe1tLeQmKyyuMp+fn51hrDGx8w0KBT///9yeI/z+Pra5O+ao7JpeayVp84AAP/S1thUVanS2ehKNxZWRi57hJOImclvVzCFi6m6w89/f/9KOSlYdbBtiMWMg3mRd0p4ls6IZzIzKyOFfYWniEuUdjdSZpKkrMgoGwuGfHjYyqnWxJcA//9Vqqqsl220xugAf3+wlVOqqqpVVVS4pXDCubpXZ5XMuI5jSy+lm5Pm1bFyha/i3uM4Myl1h66inaZTaqlmaopNaaeYhE9UZ5YAA1NPaalrV0Rpd5VveJOwpZZ3eHtWc7FodpQAADJYdLNoeap5ZDBxhrHEzOdKWYlPZ6VOaapneKqnuujCvcNRZ5ZXc6xsdo9oeadxha2IakkuOXBJWY5oeagqSY1Naars5NQxSHhQaaWLps03VpJsdpJneaja0a7b4txZc6t3ZUtmeqmKlLKliWiqqv94g5eWqMuOqObGq20BGFUVOnY6WpRSZZWZs+TNtHDhzKn//wBJWo1ph8g0SZBZRBlkaoZmdZV8kbWDjagsJys7MRpYc6tlRhdlZZmbs9UAAnU2VpoyWaZ/fwB7fLmqtsvj3NkAGHA2WqNcUjlbg8hwha2mgzvGp1nCrYo6OjpDLRNIVXdNVndPV3f+lNnEAAABAHRSTlMgWB4mHFykn+sbG6AQXOPoqPDyC2Xk2V2nn2qhofDwn9tYpt7/CvvrGwLzAusOnWcKWpYT6QL3YgH4FRZQ/gECDB4F/12l/lGjuXMqA/94IpUBAswDiv+Z/1UA/v7+/v79/QL7/v4B+/7+/fr9Af4D/v79/Pz+/f4C/fj8/vz8/v3+/v4t/f78/f4BA/38Av4DBP7++v7+/v6y/v3O/vr7cv1PDK76Tc7+/qtpB9HR/nH8/lDUsPv+FFOSMY79DhSLMo/+FS+qLrJR//6O+3HL/QPN1f7+DgwTbf3+/gEq1xP+ki77yhb+cv4H/AVJTgII0P8ObPvzVf///Aj+GSv1nvgfgwAAJxxJREFUeNrtnQd8E1e2/+VubAOBhBogfdOTTbKbbC9v62v//3v//r8aNDMaWWPNqFmSJVuyjG1sjDu4YnDHxoCxwcY2vUOAhBZ62RBCSSAkbELqpr5z7xTJxiSwb9nkCd3PwsYStuY759xzzz3ndz0adJsNTRg4DBwGDgOHgcPAYeAwcBg4DBwGDgPfDPCreqN+zpy5+tsF+JfK18ZfG28H4B+h55771a//8IeIKPjih/qQBzaiu6aWfFo9b56/5Y///zl44SF9SAPr0TMVMKr/NC/Tvy3lsWej/gHP6dAF1qPvl1SUAPFj2w60z07ZVuEf/cJDgDw3ZIE/e7ak5FQ1Bq6tqd62rWK53++/B8/muSEJ/Ev0TEnm4urCIxWF20r2lhQ+VjFm+YwZgBxhCUVkjR49N7Wk9tPq6k8rCueV+FsqHqtIwwOQ4yIiIX4ZQw742QMlny6uBJc+VVg+Y3n5YxX+mTMw8vING0a/8Ba4vD60XFozNXfxYqpycUnFqVO5Y8aUnyrJzcXIY8akzZjpH42X5j/rQwn4oZYDiylqcW1J+ZGp/5o2JvdUeW55bm4usTKey/57NKG0MGvQC+UlYOHFJSXlU8v/dcyl3CO5Mz/JxQPMjIe/xX+PHi9eoQJ8T0lJbS0YuKS8fObMS5dypz44E8aDudjO8J+APLPF/6wevRoiwOn35B6oBdwDueUzx4xJTSvJ9RPTzpyZW45H7iczCXJEiNhYEzXaf+DAgcyWltyWMa+/nrqhZOZMv5/48oyZYOW//OUv5blgZ78/KjSINVF7N+QeaGnx+1uWp8LY61++XMJ9ECN/Uv6XI0f+MhW8uyU+KkTW4bgN/tF+bNXU1OTkjPb2tBpYgjFwmmRlMPKpU6eOlLc8g74fEkErYu8GWHtyNwDvrOQMhwP+V5MmDTKVH/ykHJiPHDn1bIgAR7VDRuX3X0pNnZW8AI8M8GwJesYMuBcYGTz7VOGz6IehAPwqAp/2z7iEHVoCfvPNN/Fsxsgz/KNH41XqwU9yy4/cExrACH0WEQ/WrAHg7AULsrOzFyTjkZqaUVOTBvcC5yCjR8/0t8QFKl//1Us8yyLiCvwOoFRoZeRUYuRcKe+ClXhuiAADhyUq7sM0h+PN5EEjNfX1mrTl2MgHgDh0gKV9/tyI+PYPHanJ2YNsjJGxYx84sCGUgKVN7z9ExLXXODIysolzw98keGVA9Grf6y9ofxL9OaRaLX+WzBzX3g5mhnidLfGmZmQAcvve9t9C9TrUekt6bMIocG1IPz7PwEMGdsTH/zZEtktDmmk/wmYeEREX75AGAcb/cV9I+POw3UP9XGLmOPDitBrH63gSOxx3hkz9cth2KSnbfRERh/PpGsAdEzq81+0Pz8Ue/JOoiIi4pyKifoLQbdAQtwQZ9c7bRAHwI/1cPPRhyUMYOAwcBg4Dh4HDwGHgMHAY+LsGXGZLh2ErG5SzP/54evrj6Y9bQg24zGZTk/L0YpU5wPmKMtKv+d50G4z0oqIiy3cN2AJURWXDXFYZoYjcgseVSMygvDMiMjJyBIyFgX9snBP8EyzFQUIi43cA2GIB48FFGWHIL+GvyobgRn4wYZIvCw/u4a3NI5ARQxWhn/7uo4/GjhW93qUr8Hj66RUrWoPvBxk7dq9btztv+/bty74FC1vKyCh6PL3MBoiDJ2TklQk7fho5Yogx4J9ETvIC6uFSPC67Th72XiSyESP6ne8ky7L4ZbtJHmzsioC5i5DmYhuXD8PM7Gfq6/JQ2d8H2ELmEcyka94Bd7zys6enTPld26RJfY1eb5e378TSpW0jkHJpNoLrMpsZMgSPBwDNm5chfTrSeDkzTbOsx2CwT1eH/VCz6sORU1ycmVXHPpT+9wBOfxQFzzk86yInRH4waWvbzyb1eb3ej8BZzWbzSbPrPMdlmUsvZ/l8e6SIZPl3NKEvK4vRabU6MiiWFii49LqdKAE1ezmKxmO2wTo9aJSulxQWxejpLI5hWZoig2XNW/5zxDcEXAbe+X7klZ/9bM2aNVu7PoIBfD7fRx9N8/ka/7Hr5ElzFud0OnWMMgRGYF3muiQyT0dcGZvFMFqtCkzTOh3YudS189HIrV6OJcD0IOD503t2oznYO4qmZHEqL/hCz75bDwxX/dMprz3xxOHDh0+eHBjAfGDOy+xlM8OaR6FOjmMYpzNTO2iAVcx1ELrKIieNdTFubGCZWAbOt4MVUbOoAFdaFdb55P9fTJCCwBSO8dA0ocV/7KVJRv2tBS5CW5b6Dg+UDgzAJCSzSQA+J75+LZX/1T82ObXwhcJboCIb2KyVxrfQBODFqCpwLUVTAEx77OaYCV3grxIwbZ0vA0vDowGn1qNHsjhBQoW/wcIG0903sDYV6fVz9H8lcBna2ZUFRnSBqzp5rQ57p1OBoqivnue11xke11IIz31gX8wZ8OnFNM0wFO2xeriHPwL7gceyq+A+glsb7HYldlljYeUylk3xYReQgLHjG1J6vvhaAZVRb5NvyPf1fxWwDa3MYng8tDk50kWr5tQ2CF8979QqyLrBwIJZjEFtIsNInDqZFwNTAkV5rNbLXi8AQ4Q2GDwGWov9hjJJvNus7Hb0bvo/+0QzHQS8yjA9JfbrTEwgl505nbfoNMA/9NcBmwUtr9pRNpb8BROzhQu8MxhYx3KND4suFXgco+O12L1pgwRs8nincS4J2GCgnYmjqnhBmspWq4fNW2hDd/s4WpnBGNgDwD15cFHX5Y05G5P4P/framuffSEKXSt+/mbgYrSGpbU52iBgFUwn8LZNXDBkTpCddTTvbWQoQQJmaMrNN51N5GEeGFhKAuam+cw/sFqt2MLsRKTZsa6eIj5tNbDsqEm7d4OBWSVCSy49PSXlxWjjdXmjRmtzGlbNnl1YfaTiwD0RG9EQKfA3A89BH9sNwbbT1QYjbVotAWdiUj4uIi6HUt+leK/IULKBDQatG1wcbdqMUw+8plpNhvPTsi7DtJWA1+PUNEIwmTAvvOJtFH0il68sSQxFMg9rSoo973pLk95yz4GCcZV/wuMxUPmXjI7DZ3SCzHwjwE/brbTCmJkZ5NM6Z/2uMxpOCdGUDh+TiOkI3JoTed2KPzMGhnGJefq3kG0Xw3poAmxlfE+UQjIJJoY5HAefllfvkYHpfK8XgBmZl6LxSgeRzZCSknK9QK1HESA6+3/VhcA7b97swsLq6pIConFXl7JvBn4FPW0yGSgZsqCAEFNLeL5p19qYhNUI1SnA9EGExXqtSgxfHIsS6hVgiuHd5roEY5ENfXlQwMC0wWQXfE/8AKfPAOyh+F13xQo9JgnYwzInmgGYUngprZPGxBjY/uX1AnVc++gD/+dIdXXh7Jes82D8qfBURUlBXNTNrMNJ9aUGvHKCi4KBiYkpuqmqseoMeTvvoAwM/n0Cvb9mX70SwajYmCoegHHU0up4nqvbBIs6uMxmgWYV4KxSGZg12IEU02Lg39PCCpTQ5eVUA8M9lsIWTOKUF68XqOPaN4wuL4fzG9WzZ780jwywc4n/nhd+Jd2jbwa2jGjLYtwcHgwBzsTkfNuJ5tW2Yksk2szJ2YbOSpljOzgpi9Ti1adpFKw6JOGE+8Vz/UnoF/ADn0ObGcqAL90OLp3FAi9MYliLSbQiq9LLVpplzqGtPlFQLExp43ktBmYxsH0fenR44NEbsLCsvKQCrFw4Tx6zq1scd0TfoIWNqO2Jw2bz4cM+0a2VTbyYr1qpxPD1nFY2MVyVTut0KsGcZuInScANFMV4mO538WoCO6SN/QIFc5RmIfOYliXPYZxEKTnHyy9bf8/GLjztFd0qL8U38ZKJIWpdfxY/1b6BiNtzy6eClVXkktTkBXufudFc+sprpfaeHo8AKAXAW1Cgo7Vis+2nMrBTCWcFZKghmhn1Jfg7jlcNOCYb6uDmvYLnQD/sLmhi4stV3iwPBGkco2DJUbLK6S8bhIObUKsoUkOGCmxfNByxHj2FVQsPEuTc8oojEL4Adxvwxi8eFz/yhreHkyn7fKsBL7OESWfVgYVtQ4GH7B7E/sh/QbEUJM8NeAoa2Lvwtn77Po74uGEVBW7b6M1iDXgNYgPAKdOtHqZDg96GnVT+tbw0XolTUt7bbryWeC66L8Nx6dIlfAKJmBkjPzavOvXzgtlX9yYn3/HGDQHDmpcUGxs7DtYdMlsBWHvibeXj6oYDrtU18RzXimLMGLi2Fl+twZP/4tN3u8j+EdIQAwCLD8PuUEqzCAnOKLF7O3dpUNFOMbAmBTFTNAGevohsH4eOOzOIuOwS1j6DIBaYj5wq3JCc+dK2glkgt7s3+sYsTAJENGeglJyRP6euC3XDbBsgYFeJ45lF6ATLkg0SJtZRHjYfdlp4oWIY7NNM3jtezoOXGtgAQlkA/rDwb5gLixB6C630BoUsTErREjDx6ZT3NhqLhrnU+zNSP/+ciOmwMHbmJ6D1Lr+0vPpqbTIGTr5BYKSH6tX7h+ysjmwgdEzTOgXYdnA4YFbbNIqDONs64JG2hLUNDThBw7bVkTBGWw3ULrQagHHkxQkF7dTpnO79TGzMJji+XIb2NHLsMFNYnsQp01cMM4ufBJ9O/Tw7+wGsqgP5M/HsGan+6mrHrFnAe8eN17SK0MLxJitFgGFV+hhmL/H2PDWVrs0JmsAeRuzenYDyXAOULmgQd8Z/U/k9LN+q/6JP2v9jYFYc1flI3sbtZMOSjiK9sE8agiptIKRJnPIeMr49nE9nZPz4x78hxBk1l/DxjdRUf0kmGHhBRnb0zQAfhZxoNtkfUE4FuBhdVIEreUZNo7WsB2aw7VG0Z8CubgsDxBTkxZS7A9K0NqXgAcDeRNlpjDjekuJPsHlra+EbGwLApsnDLk33OzJ+/JvfZGSAQvbzz0HYn1aTnOpvScPnOTLu33hTFgZgMDEA084q2aWNqP+84sarILlkAhUeV+JqKNK1+lhGN2gw8tbJ6XbnYWBaBV4aOadYX2SUPGfHWB9UVxT7QmSTk1sKF4MIcAqbMFyC+dlT8fHxWDQpS6AzUmd9vmE5fAU64fvQ3BsG1qOEUtPLL1diYMOF028pr9epjBTPM2xg988ya4+nG491cy641oCVScgSaApn1hvRpr4g4FbJayTgzaJbrt2Bw1NmqEtT+Szk29qAiadfpxLwk/j4mpoaFRmG43XwaIfj/s9uoi79KLoIwNvwLNYa3KeV/dnbdedVozbxIiOoxDTFbYWdR4zPlU+REp7q1LAkQ65qngiz9XggWWbZVkuxend3wL5QDVk0k3iiERYpxszwzoZVLG2XTGw9N5yJ70TR9z3gwMhYBw2xCivdIUJnOPBxwhsGNqI6aA1Mnw821BmYNumTytAWkVOLH1VNIkcxarGHNnMr4b70Q+nPzS9ZskSLYQWB8mBexjztCzDoJtjf41hUO04nmNeoFrahfRyHVyH8puB0roXyJmwWq7zneVw/aKCtkJ1Zraa7hl2L4dKO3nd/BkHGU3lWsnQm66nPbqLzYEHLnsA7memGBly66XqfFNltaILoVKsfVVUiXKYKzJSe7If7tGl9f7cIFbEm3gmcsADhBkS+uQ7OMhah4xw0JLC/5sP6vFKt3BSjFVku+KcDrMdjh7QrKd2GNJrVp0d5RS3VoM2RSmy62NXXyaixavKN++53OLA4NnmWIw0DLxiJX78J4EMmXFG00oAmjn1bBm7mFGBKqBL5rzjIG/DABbn9LlFiWJa3e3e/CKNDxJsuVz7LTJbKbQlLvd1tfSLngtF9xmhRbfTP3W1bt3Z1c+fhfkACY5PaqpFdPrykkdIHxRwMbrYOtTKIYy3R949xpLU7kmv2OsCxpe3STQCPN9nnz796tVLL6KrGjlCAfU7Jn90MJYpcwiKza1d/f/fmdefOrU7auedjMOMcYgXLunV5eRpNKwcE5gsRygnsM6c3QiUfW9O8OxCzYBzFN2pZIr5DneTf6vX6SLQG+owidgo8sjS/+Lp6LTZz9EhgTn2zHfLo5JHo5oDR+Ol2nN1Xail3Vd8ZFZjf1dHRsWstjG7feiPatwdamguH3m+bytK5f//aiEF93k37YvfvH3codplx8OelQ6utjmG4mEBk0qOLXdCug8Fx0zjfmm/ouvyEuPbIkXfcEZ9x70h0k8BHIdHCST4F5uT6jkqNMnSmeYeKt3P9/0L6pNX4+vR4WPTBCPiVIn26uh+Rf67++nfYglZ/PHFizOBIrNmxsnnrns3r10xek3cD1/2kdHIh6b9H32S71IbecbFQceWccM/7m1cOff9f5sydc4PRHhltQxP1r+3t66/7xY2NJ5+886/oD9vQB2QfyzUu7V+5MFjjELgEi3GwaONvMGxzhraILHqbPIr1t1YBsPHEBUgFBB4XAG3620K2FL1inMDUrU7X3yY6LZh52xcl3FbCNONtp8Qz2vRh6WEYOAwc6sBl6XqLxXIdJWa6Xg8Kt7KgPAJe0ZdZrvMd3xVgi6zLg+JtMRk2m3y9gCPHt+Li9CEJZNDXNpsqSgwKiUbjK3P0liH3yKiOa69CL7+T/p8GtgweQy7r+ks1/uQzO7ccff99aY9gCZJbwibqnQ927tyy5YMJI+SsGDadO7G+NmkhjKBGx42q5YK6I0McRJ9utAzrNpobW3CHSCwXvn3lAxjNS5cuvdiMx4R3jku5dGRea73r/LT6+j3Nze8EflI6WjZhUttrWSDZ42BH7N16BRMXoR1TiL42azwed9etX3Fxy6C9FIpsXv+iPAYV3jHu2wt3Sm9OaSVVkiBa23VRNMPzHiN6yqT38Z1f+P6It6VECz4DRQLk0q4ur8/n8/qyXIdBggi6vKxpW9G7CK3c48IFHEFgznPmw1zbOwsV3qS2sYeh6WoWBKyzhG9b+g6uxfbBZn5gYADLaaEG0GO39wyMXxO4SlAQ+cym75GRcmhw1jdi0mvjS01ShfryE3veH4xwJm/j0aNH3192QxYuQhO6xna9poz6rq6+CZHH5A+KycJiPNwQYvOJPJZzu6FUxW0tQsf2YMGsWsRk4NXumI1FmPedxsOyllYqSwvmUhdsMZsbObg7+CYQaZIVtw5NpbEamdiCRowSWdJShCay55xa89KjLW2+AUKL3wKJk3laJ5IrREa0Y3PneJZ9bxyM2LwhO8phgIuKLma5slxw711w90tLB8wuV5a37coI0HwDMCcJ64jQTFFtQfOsDW2qz3I5nUMEl93Hkb4YXfGB1Es7qB4vsOZWtBUaUAIl6yihvyh1h02XNdJV2rBuUe6Sm6ZDjdKoePo7XYdNhHY6tHENv4cWDFsq98gtaHu9i+nByqBVlasME4f8BqFhXRqqV1h4YYcCKSZgKI/H7Bo7CcdMtNLtHtQ2k7uFie/s7Ha5gzSXuIFakJMfSy476yQj6S2DkdmPkWbjBUHpHVFSv5SMQ9ulzuCyPh9rUl5MeS8KyW2JCd4BiRe30ivJ3WLtdqkuD4UhEHf1YNzKSpoVhuhfhvmlB2jLgPwRtHZJTo5sqh6zuPUYzNPdLvcw7UL6HGqW3gjuEmdqmV3w865kmRlZ6hRotkB/CSQBG/dTwwGbVuCC8+Nop9cXLBuXWsJ69IH35PcwL1i3UtLp4UKmSXIBXOLFTWfMWwmW7zTO+XrgV9B65UMM2gIZWKtrYF1iW9IraF9glgYNatHG+mFep5xQcdzJMc4gFZ/UPtUxTqYerRwFIg7dYqX7u0rVPLy3kXj0Ht9lUwA45W5c59Mbd3qzwL7TTVaD1FGU20/2FE8USodad73PZcBSVRrfDXb8QiKluT6wEd2doghaqWDnpcSxWxHaPJyBa3Vf/ZgLUlwukexL6XY9bkRbucG8ROcFHVduM2rzMjKwNNT5aify8KNdWfZgYA/unhnRUs5sAl6DAit3oAwmNgIO/KA1Pi7fo/QkoRG7COm/Afh/K8Dg08ERSBD7jqN+t3LxDBMQJDJNvSqVFncZsDxCRznPoXQN55ZfB1928gdBiwMOSDm5zZtsSxvdFC6sY30AeI6bUgNULC71rRTNpuBzAfa78GGZyEbOju0rt9rgOyUL0/RECNQW29KxDNEiy8Pz3qA623BB6+4Uk6yXsi4e5KACSFkkYKxN0zJuJ78kPr6pqSm+o0l0qxJqvrd3VBXcDlrXCcqFTi6g6+FGnUanu12g8+A4EYonANwgA/OJMa2JvFW+1xhYj/ZwpcG8ELbwFN3qNWOHlmTycJ/ceALDH6Feg6u+O0SfWW2g4/DNDspYNMPUYy8rH6AKDmUUD79je7cKzFc1Pvz888/39lb1/tvGKE61PCXkC3xVlVfkOhYW/2JHoiLcogROrGpeGdPY6OVw3wUI+xrxwox5IbrBqFeA7RMhPq4WseuSC5FeT7GCWOlMn1iK4zPGFQ52RrXWAy5NsUw9Fo6n4zYcSwc0A6CQeO9rgeegPWpgpOPjeaJwltXgq3ZZjhMwiDowO2B5Jsv1STMcQgqOWVDrEy67OLEVPQJWUoBpd3drmxl3kc6DjaHFJCYmNpKIjS2FlaWtjOLBhvVojj5RNTDDpkiu/iLCWpee6RIwW49LbHmMB5t3LU4xLJANQO+KCgY2GIIFP5prg/QU0/Rtkl8xEY9vOuFUI1ctvRZt4hQLV8InMg0NMJF1wq6NSXXMNUoeM5yqUkOWbjHTsQ4tIpkWecGdPxnOB6jAzvr1da4eZbIKnYgYWMbnGXluswmWlTCFccIBXgxdtkdAnhtjNnObE0hCmo7W+ThBWeioSkkSEtw41wwTpBVg60TSDOLVcESvLctTgEFu1iBd+RIIU2+hFSwWh+coMvEckOwJbP1qtb0IydhZFLlIys+kGXKXvmwpI/HioAO5tGJgD6ghjJs5j/wl1eSWvQ6SizVeyQ9A53UQg9iMazjxBD7wI69kKrBOixemykpTz7nAfmSYoHW3yS4DH/zs1bnFKGKUKkZai1q5QQuqdOXauOfQx2ZqsIUzM38usJP1Ozitk9wGuumsHiwcOPtA3wVRC2RMDQ3KqmRQDVwHTpioOri2yW2QTSxErxRdcoChDiaRVHIHdJnmzJU2ocdVfSbNapewBkg+VtmDT0lors2zzCZrsIXfRWcDZxgm9XGBkw8KMB2L21WtF6ghZx5+7hQmIw0nv8rwZ22to4IULgC8sE6QlJgysJR42POZfQitEVk5ghmcvJuVo7ch/mFOuhFWcOm8Ivk3Xy+TdnPGY0tFOTvHeuMl1KpKGvLplO8lqcSaa084lJqsV8lPZ0HwaIH2ztoA8MONXE7ONXnl3VATeBV9yTuHvPFzXX1CDKOuSolwLMsZ8A9s4SHAEh9Tt+itouPdLsXAcEagRwmkdvF5UZRORVCCEAPm0KNN2zv3d+KGcJnl+FivIldkmfh4LcRrMHFKyorrAuMTDqDmvQo2tvNVu6GLZEQT5XM6TMMJ1A/Ag4h5DAw/zoYier/6Kp4f9CbD9Pa61QhwIaYfax/iBwM3DAGm+ZgkmHIX5X3h4DHfnt/rrTKQbRKcBdq/CT5Z01bFCcLERfjyJ8OZAUUkA3ITyECwiaen/EBNPq4FXgFybevV+QR4jQ30vis4Jy/P1Yj/JkpxKUenXUKEFpB18Mz+KOD9soPhenvje+GFwMpt7u3l1J0Ey4ijquAblDOIEjDW2lINAWBDx1H0iFHThdOpa4Hn94CKk8X7ZpjEQv7+ySgJEhlYh2hhYgRKABGCKv2RNu04UE9PMalq42uC1lHQrsy/On8+njoiFB+OTWRlYQ5D3/VZgnxaq4Civ/qqt/dhyDoaQbzTiowJHaDMOelr7H34x6OaArqPXi9LqadD4JgHDI6TNtQwwQFYltqS9ENyaSHB+AjazbGDssoUBdju7uVYJWoJrLB/vCtfFhkzBzs4UaCVRZg1yBkmZSU6xWGB9ejYSQDGvOBbYuKJ/kM/sAsSLwu5eZRiPZqFQgcWqEDmAaK7/4HWM8SF8804i1KVTM5/6mKtQbEMij+McvZJt0iaw9gHWR2vAtshIdX0qwYm+15ps09OJrK9Yin5h1ai42KDJNWCm3OzijRzFewQ2VVS6kEE5cXDAx8vBe0KEXN4tIzZXPq9FLscfZkOULjz0gzOaaDzQa6DqzuMO59JhISO/BswLbymTluqY0ci16OeAdIF75q02kUoHYAFElQZHjRZ8rLEfonWifnK1tiOzzXZA+dsDWLjAD68NN2O2YIFxpSOV2awBAzICrC6MmmGZtJ5cAZB2jkY4GOI2p7VSdY6C9kPD5r4nBwSuHJAbfZznHjQL6J16hZQGxTTaJrr27ibIzdAN+hoGwbm4bPrqFpc0aJot+jKl4Ch0nIhYTPXI5vUCoeRdRAvGcmP51+1M71w3ASSbPs16nEnL1K0CkyIK2lpEuM0vHgYYFiV7KaXTYMjBTmXRlEdeXq0js9ZQojl4wBYBl9Aj/uneglYVsXLVQ/KAHIQtJEDIf+gc4myBFHUoBOc0CADj4KEgbUrqSSvGtgj4JnIsgxDDiVe3XaV5UeJ8EUKnsSDhlsMPhSi6OehzkPPB7vJFTHN0MRyigmABxHPrySXyeFFrzOnYMmSHCmJLJCBcyimymwmtMHHAPCxFp6pS5q7z2UGryZOrPp0A8W4xdZj3vMCJQEzWEvJWuX4JIg9knw0xcSchxInTH2O9xCbb9tmZapAbgLFAoO895dGPgPBQ1mT8C4bViWIFww2MZbfWqXHGGiGaoQPEWBT0Nnl+XC1PK5P6NHqbnBjsDC2byYmlk5ocY2+UuL3wbwN4GGC+WNk3OlzuTy6gCtj/T/mFfOOdbtkYIoHYM7swQpKmLMGt4GIKe0mAwfnF0GXVVVVJUDBDp8HMQiJbT6RF8iJTUop8cAPbBwbOAUj5Pfgyc9CuaFSmsQpkjBzKPDRAVyvfPnlILe2gvrXye87BlrXPBGrRJcU5KhrK5myIpTk4TR1TkFmwGkhDPFs6bh14BYrXWbOjY8daanFUM8BNTCIad2ubk0e51IMkpgowsYdpJVk8WSkg5VwzpbhRS9U/id6G6sYSsplnR3vQsrmO49PbwvySXlW6DgX423kKLlcJHB1F2Iv1F9wS2edCPAPNmITX2PhgRTgJVJVuZxkp7W8k19EItpujie6WJ4flE6Jvm6fj+NjoqImr43jpVMNzg6eGWDPkT35I4dcogg1ASfEH9yW4LF6cH8e3D8ihcIL3Dq0bik4uHAIBuz2XIQX4C+AXBFf2UUv3gRhXxAE2CujvC4fVxXv1OETfbROYNZGIc1Y0SwFbUF7MAJFo6NJ29diDSqjayClnu0429IMEUU3l36PGBi7NV4PaKwT7Yj5AufmNhyMyeAD42DH+jquXvPInq5W6WfkTV6/vrt7bd7bMdw0qX4GxOv7mtetS+RBo3i2CaThA+b9KzbBOzs0rRF5MFrFdbAg5u3MW73s6LLtp0/jl2I6d/G8u5No+GxFO7z9iyZP7lxxV2wsUxf5o2J0Zk0dx/ECiw1I8RH4GMwU/LtC8vGNEvLkRWgzR3ICuGCnM2KYOQwxy24is4cc78SG4p0XOm2KAk5zrhOLKuPOnj0Lf2IWafJWH4MeTPMarOPC4sKHpJO6IzYR9O3yt6VLe5kRtjPQNuw2mw8dWpE0SFQX2a8ZRmO3rJ5lvtAnSG/knVFePb3dIn1zm4+TklJ63DK93mj5ab8IHa/x0Nuqz8PXYUkv2wzydNYD0xl+U8rpYYAfRftwRJQHJFL19XWaZdKxC/R10sAi2GPIV6yfg8/qvqqXChDyjUwHqaj0fsLu2I/xNja9SNJf2rAG07b6bVmNCR1OIxFq2vRzNq3YvyjQXcGqPDyU9uG7q9tcZIOAfVi6X8egSFYFXR2mVfo2+LU2r/l85HeO+LJ8O4cBtqHWLMxJ3LZ/9+51yxaSY9dBv4tZHxjwm5UkmeQ1UjWpL6sfepCqTO3XGm+63x+4COm/0tEJQKOkcyDCOukX+6DViWBRqlO503gr5e1r62vs6+pqThp286C5yOEUGbZBX8rf87cWKqUbH71R2vSvU4Zt73JBHi2VYgW5R/gWNEbMUA+bE6TJ1awGMb3mV3det8SzaXN9/cGODviu4uLvrirLgo53+VzEvrDqHDqGJG+yHD+tiQq+Tbgppw/W4Q4FVg+WfNefrmQsg5jFgI3h9wkIdRuN19UvAHJR0OTSDP/rw//GKuBbMNLxSR/yaxBYZuIXqChIhx6yOq3Ne/L2bV67a1dn9G0nTCu6TYAt+uI5xcabizZh6WEYOAwcBg4Dh4HDwGHgMHAYOAwcBg4Dh4HDwGHgMHAYOAwcBg4Dh4HDwGHgMHAYOAwcBg4Dh4HDwGHgMHAYOAwcBg4Dh4HDwP/FgI367z809/YAftX4wzk/vF0s/OpDCuuvnnvmhYifhDowUbx+/9e//sMf/ziuoqRl72/R3FAGBtyoZ575v4/NhlFYUV7esuEp+C0JoQv8S/RZxNSK6tnz/jR7dvWRkpaWmWljokPXpfWvoqh7Sj4tJOaFJy+2zFyeVvNA6ALDXI0oqKiWeT8tafHPSHs9495QBf4RPD41LvNTeLYmBq6uKG+ZCbypqXcsDE1gbN7RJeRhfFK8wv78Ojwb547QXJbmoi/iMsGdC1+a9xLwTsW8NfjROLNCEhhHq9EHjhTC9H3ppZdmF44j9k0lD0EaGYLAf8bRCtwZ7IsH+LN/edql17F9Z8GTYu4MPQtDtFpcOFs2cGHFVDAvfq7XrHtnZWc8if4ccsD3jflwbwlYd7aUXym8AJycMebJ0HPpaPDcz2v8FbMhPhcWVrT4lembnJzx4VPfloFvGfBcFNH+oQM/drClGq+/LcS+hHeBw+G479vaO9wyYD2Kq11c6wdIR0t1IeYdI4erDEea44E3Qm8/HH3vh5mLPy3Zm+ZI85eUz1z+euqbAd7obytG30rg5DeTHSWf1mburXk9bflyyZ1nZcNz6r5V3lsLnOw4sHhxCcQqeP5gNuDOWuBo/5Z5b2GUvgM/QzMtsyRzbyo8aDE7G1ajBd+6fW8l8Mhs/AzNNP/eNPwMUezOGR+mwfND30AoNIt4b2Rnk+ekfoinbzaevh+mfeiAp3jfGapVyzsWYOQ3yeNDFyRn4+mLeVGIWrgMjVxAiBdA8ILFqKa9xpHx7fPeSgtH3wvA2cnEszMk3mUohIHnyiYG6AXw0HbyfGcU2r2lzySfhicdt8MDzB8YiUK+mYbDFtjX0e5IzbgjGoU68J3g0xg4u709dcH93/Zy9HexcPS92KOzHY7s74Y73/qq5UgC/O1V3f/uwNEEeOQb6LZRAIxUHt1920ge3hgZ/R2JVmFRSxg4DBwGDgOHgcPAYeAwcBg4DBwGDgOHgW9j4P8AhK5ufMj1J1UAAAAASUVORK5CYII=
]==]

local function b64decode(data)
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local lookup = {}
	for i = 1, 64 do lookup[chars:byte(i)] = i - 1 end
	local out, buf, bits = {}, 0, 0
	for i = 1, #data do
		local v = lookup[data:byte(i)]
		if v then
			buf = buf * 64 + v
			bits = bits + 6
			if bits >= 8 then
				bits = bits - 8
				local p = 2 ^ bits
				out[#out + 1] = string.char(math.floor(buf / p))
				buf = buf % p
			end
		end
	end
	return table.concat(out)
end

local logoAsset = nil
pcall(function()
	local ga = getcustomasset or getsynasset
	if not (writefile and ga) then return end
	writefile("tpd_logo_v4.png", b64decode(LOGO_B64))
	logoAsset = ga("tpd_logo_v4.png")
end)

local function logoView(parent, size)
	if logoAsset then
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Image = logoAsset
		im.ScaleType = Enum.ScaleType.Fit
		im.Size = UDim2.fromOffset(size, size)
		im.Parent = parent
		return im
	end
	return buildLogo(parent, math.max(1, math.floor(size / 16)))
end

----------------------------------------------------------------------
-- TRANSLATIONS  (English | Spanish | Portuguese)
----------------------------------------------------------------------
loadDict([[
Aim|Aim|Mira
Silent|Silent|Silent
ESP|ESP|ESP
Hitbox|Hitbox|Hitbox
Extras|Extras|Extras
Config|Config|Config
Camera Aimbot|Aimbot de camara|Aimbot de camera
FOV|FOV|FOV
Smoothing|Suavizado|Suavizacao
Filters|Filtros|Filtros
Whitelist|Lista blanca|Lista branca
Silent Aim|Silent Aim|Silent Aim
Methods|Metodos|Metodos
Status|Estado|Status
Triggerbot (Tool weapons)|Triggerbot (armas Tool)|Triggerbot (armas Tool)
General|General|Geral
Box|Caja|Caixa
Info|Informacion|Informacao
Chams|Chams|Chams
Colors|Colores|Cores
Radar|Radar|Radar
Hitbox (client side)|Hitbox (lado cliente)|Hitbox (lado cliente)
Screen|Pantalla|Tela
Appearance|Apariencia|Aparencia
System|Sistema|Sistema
Aimbot|Aimbot|Aimbot
Mode|Modo|Modo
Target part|Parte objetivo|Parte alvo
Priority|Prioridad|Prioridade
Sticky target|Objetivo fijo|Alvo fixo
FOV radius|Radio de FOV|Raio do FOV
Show FOV|Mostrar FOV|Mostrar FOV
Filled FOV|FOV relleno|FOV preenchido
FOV origin|Origen del FOV|Origem do FOV
FOV color|Color del FOV|Cor do FOV
Speed (1 = instant)|Velocidad (1 = instantaneo)|Velocidade (1 = instantaneo)
Stabilizer|Estabilizador|Estabilizador
Max turn (deg/s)|Giro maximo (grados/s)|Giro maximo (graus/s)
Prediction (s)|Prediccion (s)|Previsao (s)
Vertical offset|Desfase vertical|Deslocamento vertical
Team check|Verificar equipo|Verificar equipe
Friends check|Verificar amigos|Verificar amigos
Wall check|Verificar paredes|Verificar paredes
Ignore ForceField|Ignorar ForceField|Ignorar ForceField
Max distance|Distancia maxima|Distancia maxima
Name or display|Nombre o display|Nome ou display
Add|Agregar|Adicionar
Clear whitelist|Limpiar lista blanca|Limpar lista branca
Hit chance %|Probabilidad de acierto %|Chance de acerto %
Mouse.Hit / Target|Mouse.Hit / Target|Mouse.Hit / Target
Raycast|Raycast|Raycast
FindPartOnRay|FindPartOnRay|FindPartOnRay
Camera rays|Rayos de camara|Raios da camera
Hooks|Hooks|Hooks
Target|Objetivo|Alvo
Redirected calls|Llamadas redirigidas|Chamadas redirecionadas
Error|Error|Erro
Not installed|No instalado|Nao instalado
Triggerbot|Triggerbot|Triggerbot
Delay (ms)|Retardo (ms)|Atraso (ms)
Range|Alcance|Alcance
Friends|Amigos|Amigos
Only visible|Solo visibles|Somente visiveis
Color mode|Modo de color|Modo de cor
Text size|Tamano del texto|Tamanho do texto
Thickness|Grosor|Espessura
Box type|Tipo de caja|Tipo de caixa
Filled box|Caja rellena|Caixa preenchida
Fill opacity|Opacidad del relleno|Opacidade do preenchimento
Name|Nombre|Nome
Name type|Tipo de nombre|Tipo de nome
Distance|Distancia|Distancia
Health bar|Barra de vida|Barra de vida
Health position|Posicion de la vida|Posicao da vida
Health number|Vida en numero|Vida em numero
Held tool|Arma en mano|Arma na mao
Tracers|Tracers|Tracers
Tracer origin|Origen del tracer|Origem do tracer
Skeleton|Skeleton|Skeleton
Head dot|Punto en la cabeza|Ponto na cabeca
Look line|Linea de mirada|Linha de visao
Off-screen arrows|Flechas fuera de pantalla|Setas fora da tela
Chams style|Estilo de chams|Estilo de chams
Through walls|A traves de paredes|Atraves de paredes
Fill transparency|Transparencia del relleno|Transparencia do preenchimento
Enemy color|Color enemigo|Cor do inimigo
Visible color|Color visible|Cor visivel
Friend color|Color de amigo|Cor de amigo
Radar size|Tamano del radar|Tamanho do radar
Radar range|Rango del radar|Alcance do radar
Hitbox part|Parte del hitbox|Parte do hitbox
Size|Tamano|Tamanho
Transparency|Transparencia|Transparencia
Camera FOV|FOV de camara|FOV da camera
Camera FOV value|Valor del FOV de camara|Valor do FOV da camera
Crosshair|Mira|Mira
Crosshair color|Color de la mira|Cor da mira
Target info|Info del objetivo|Info do alvo
Watermark + FPS|Marca de agua + FPS|Marca d'agua + FPS
Theme|Tema|Tema
Menu background|Fondo del menu|Fundo do menu
Language|Idioma|Idioma
UI scale|Escala de la UI|Escala da UI
Animations|Animaciones|Animacoes
Quick aim button|Boton rapido de aim|Botao rapido de aim
Move buttons|Mover botones|Mover botoes
Save config|Guardar config|Salvar config
Load config|Cargar config|Carregar config
Unload script (panic)|Descargar script (panico)|Descarregar script (panico)
Toggle|Alternar|Alternar
Hold|Mantener|Segurar
Always|Siempre|Sempre
Head|Cabeza|Cabeca
Torso|Torso|Torso
Auto|Auto|Auto
Health|Vida|Vida
Center|Centro|Centro
Mouse|Mouse|Mouse
Rainbow|Arcoiris|Arco-iris
Red|Rojo|Vermelho
Orange|Naranja|Laranja
Yellow|Amarillo|Amarelo
Green|Verde|Verde
Cyan|Cian|Ciano
Blue|Azul|Azul
Purple|Morado|Roxo
Pink|Rosa|Rosa
White|Blanco|Branco
Hide|Ocultar|Ocultar
Own color|Color propio|Cor propria
Normal|Normal|Normal
Visible/Hidden|Visible/Oculto|Visivel/Oculto
Team|Equipo|Equipe
Fixed|Fijo|Fixo
None|Ninguna|Nenhuma
Corners|Esquinas|Cantos
Display|Display|Display
Username|Usuario|Usuario
Left|Izquierda|Esquerda
Bottom|Abajo|Baixo
Top|Arriba|Cima
Fill|Relleno|Preenchido
Outline|Contorno|Contorno
Tropa|Tropa|Tropa
Ice|Hielo|Gelo
Gold|Oro|Ouro
Navy|Azul marino|Azul marinho
Black|Negro|Preto
Violet|Violeta|Violeta
Forest|Bosque|Floresta
Crimson|Carmesi|Carmesim
Espanol|Espanol|Espanhol
Portugues|Portugues|Portugues
Silent Aim turned off|Silent Aim desactivado|Silent Aim desativado
Camera aimbot turned off|Aimbot de camara desactivado|Aimbot de camera desativado
Protected|Protegido|Protegido
Whitelist cleared|Lista blanca vacia|Lista branca limpa
Config saved|Config guardada|Config salva
Could not save|No se pudo guardar|Nao foi possivel salvar
Your executor has no writefile|Tu executor no tiene writefile|Seu executor nao tem writefile
Your executor has no readfile|Tu executor no tiene readfile|Seu executor nao tem readfile
No saved config|No hay config guardada|Nenhuma config salva
Config is corrupted|La config esta danada|A config esta corrompida
Config loaded|Config cargada|Config carregada
Welcome to|Bienvenido a|Bem-vindo a
Loading core|Cargando nucleo|Carregando nucleo
Camera aimbot|Aimbot de camara|Aimbot de camera
Silent aim + hooks|Silent aim + hooks|Silent aim + hooks
ESP and radar|ESP y radar|ESP e radar
Ready|Listo|Pronto
FPS|FPS|FPS
FPS Booster|Aumentar FPS|Aumentar FPS
Enable booster|Activar booster|Ativar booster
Preset|Preajuste|Predefinicao
Light|Ligero|Leve
Medium|Medio|Medio
Max|Maximo|Maximo
Custom|Personalizado|Personalizado
Half-rate ESP|ESP a media velocidad|ESP em meia taxa
Objects optimized|Objetos optimizados|Objetos otimizados
Options|Opciones|Opcoes
Lower graphics quality|Bajar calidad grafica|Reduzir qualidade grafica
Disable shadows|Quitar sombras|Remover sombras
Disable post effects|Quitar efectos post|Remover efeitos pos
Disable particles and trails|Quitar particulas y estelas|Remover particulas e rastros
Disable lights|Quitar luces|Remover luzes
Smooth materials|Materiales lisos|Materiais lisos
Hide decals|Ocultar calcomanias|Ocultar decalques
Terrain and water|Terreno y agua|Terreno e agua
Unlock FPS cap|Quitar limite de FPS|Remover limite de FPS
FPS Booster on|Booster de FPS activado|Booster de FPS ativado
FPS Booster off|Booster de FPS desactivado|Booster de FPS desativado
Reset menu position|Restablecer posicion del menu|Redefinir posicao do menu
Exploit|Exploit|Exploit
Magic Bullets|Balas magicas|Balas magicas
Magic bullets|Balas magicas|Balas magicas
Radius|Radio|Raio
Hitbox radius|Radio del hitbox|Raio do hitbox
Range multiplier|Multiplicador de alcance|Multiplicador de alcance
Targets in range|Objetivos en rango|Alvos no alcance
Other aimbots turned off|Otros aimbots desactivados|Outros aimbots desativados
Gun Mods|Mods de arma|Mods de arma
Gun mods|Mods de arma|Mods de arma
No recoil|Sin retroceso|Sem recuo
No spread|Sin dispersion|Sem dispersao
Faster fire rate|Mayor cadencia|Maior cadencia
Infinite ammo|Municion infinita|Municao infinita
Fast reload|Recarga rapida|Recarga rapida
Longer range|Mas alcance|Mais alcance
More damage|Mas dano|Mais dano
Force automatic|Forzar automatica|Forcar automatica
Fire rate x|Cadencia x|Cadencia x
Range x|Alcance x|Alcance x
Damage x|Dano x|Dano x
Re-scan weapon|Reescanear arma|Reescanear arma
Modified fields|Campos modificados|Campos modificados
Rapid Fire|Disparo rapido|Disparo rapido
Rapid fire|Disparo rapido|Disparo rapido
Fire mode|Modo de disparo|Modo de disparo
Shots per second|Disparos por segundo|Disparos por segundo
Weapon reach|Alcance del arma|Alcance da arma
Reach size|Tamano del alcance|Tamanho do alcance
Movement|Movimiento|Movimento
Noclip|Noclip|Noclip
Speed hack|Velocidad|Velocidade
Speed value|Valor de velocidad|Valor de velocidade
Jump power|Poder de salto|Poder de pulo
Jump value|Valor de salto|Valor de pulo
Infinite jump|Salto infinito|Pulo infinito
Fly|Volar|Voar
Fly speed|Velocidad de vuelo|Velocidade de voo
Teleport|Teleport|Teleport
Teleport position|Posicion del teleport|Posicao do teleport
Behind|Detras|Atras
Front|Frente|Frente
On top|Encima|Em cima
Inside|Dentro|Dentro
Teleport to nearest enemy|Teleport al enemigo mas cercano|Teleport ao inimigo mais proximo
Follow nearest enemy|Seguir al enemigo cercano|Seguir o inimigo proximo
Tap to teleport|Tocar para teleport|Tocar para teleport
Player name|Nombre del jugador|Nome do jogador
Go|Ir|Ir
Save position|Guardar posicion|Salvar posicao
Go to saved position|Ir a la posicion guardada|Ir para a posicao salva
Teleported|Teletransportado|Teletransportado
No target|Sin objetivo|Sem alvo
Player not found|Jugador no encontrado|Jogador nao encontrado
Position saved|Posicion guardada|Posicao salva
No saved position|No hay posicion guardada|Nenhuma posicao salva
Kill Tools|Herramientas de kill|Ferramentas de kill
Fling nearest enemy|Lanzar al enemigo cercano|Arremessar inimigo proximo
Capture remotes|Capturar remotes|Capturar remotes
Remote|Remote|Remote
No remote captured|Ningun remote capturado|Nenhum remote capturado
Next remote|Siguiente remote|Proximo remote
Replay on nearest enemy|Repetir en el enemigo cercano|Repetir no inimigo proximo
Replay on all enemies|Repetir en todos los enemigos|Repetir em todos os inimigos
Loop replay|Repeticion en bucle|Repeticao em loop
Replay delay (s)|Retardo de repeticion (s)|Atraso da repeticao (s)
Replayed|Repetido|Repetido
Shoot an enemy once to capture a remote|Dispara a un enemigo una vez para capturar un remote|Atire em um inimigo uma vez para capturar um remote
World|Mundo|Mundo
Fullbright|Brillo total|Brilho total
Anti-AFK|Anti-AFK|Anti-AFK
All|Todas|Todas
Server-checked games ignore client hitbox sizes. Use Magic bullets (Radius) there.|Los juegos validados por el servidor ignoran el tamano del hitbox. Usa Balas magicas (Radio).|Jogos validados pelo servidor ignoram o tamanho do hitbox. Use Balas magicas (Raio).
Menu position reset|Posicion del menu restablecida|Posicao do menu redefinida
]])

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
	if priority == "Distance" then score = dist elseif priority == "Health" then score = hum.Health end
	return part, score, hum
end

local function bestTarget(cfg, center, priority)
	local bp, bs, bh, bpl
	for _, p in ipairs(Players:GetPlayers()) do
		local pt, sc, hum = evalTarget(p, cfg, true, center, priority)
		if pt and (not bs or sc < bs) then bp, bs, bh, bpl = pt, sc, hum, p end
	end
	return bpl, bp, bh, bs
end


----------------------------------------------------------------------
-- CAMERA AIMBOT
----------------------------------------------------------------------
local AS = { held = false, toggled = false, locked = nil, hum = nil, part = nil, goodAt = 0, look = nil, stabPos = nil, stabPart = nil, subject = nil }

local function pressAim(down)
	if Config.Aim.Mode == "Hold" then
		AS.held = down
	elseif Config.Aim.Mode == "Toggle" and down then
		AS.toggled = not AS.toggled
	end
end

local function isAimActive()
	local A = Config.Aim
	if not A.Enabled then return false end
	return A.Mode == "Always" or (A.Mode == "Toggle" and AS.toggled) or (A.Mode == "Hold" and AS.held)
end

local function resetAim()
	AS.locked, AS.hum, AS.part, AS.look, AS.stabPos, AS.stabPart = nil, nil, nil, nil, nil, nil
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
	if c.CameraSubject ~= AS.subject then
		AS.subject = c.CameraSubject
		AS.look, AS.stabPos = nil, nil
	end
	if not isAimActive() then
		resetAim()
		return
	end
	local now = os.clock()
	local part, score, hum

	-- validate the current lock (with a short grace period so visibility flicker does not drop it)
	if AS.locked then
		if not getChar(AS.locked) then
			resetAim()
		else
			part, score, hum = evalTarget(AS.locked, A, false, center, A.Priority)
			if part then
				AS.goodAt, AS.part, AS.hum = now, part, hum
			elseif now - AS.goodAt > 0.25 then
				resetAim()
			else
				part = AS.part
				if part and not part.Parent then part = nil end
			end
		end
	end

	-- acquire / switch (with hysteresis so it does not bounce between targets)
	if not A.Sticky or not AS.locked then
		local pl, pt, ph, sc = bestTarget(A, center, A.Priority)
		if pl and pl ~= AS.locked then
			if not AS.locked or not part or not score or sc < score * 0.75 then
				AS.locked, AS.part, AS.hum, AS.goodAt = pl, pt, ph, now
				part = pt
				AS.stabPos = nil
			end
		end
	end
	if not AS.locked or not part then
		AS.look = nil
		return
	end

	local aimPos = part.Position + Vector3.new(0, A.OffsetY, 0)
	if A.Prediction > 0 then aimPos = aimPos + part.AssemblyLinearVelocity * A.Prediction end
	if A.Stabilize > 0 then
		local rate = 70 - 62 * A.Stabilize
		if AS.stabPart ~= part or not AS.stabPos then
			AS.stabPos = aimPos
		else
			AS.stabPos = AS.stabPos:Lerp(aimPos, 1 - math.exp(-rate * dt))
		end
		AS.stabPart = part
		aimPos = AS.stabPos
	end

	local origin = c.CFrame.Position
	local want = aimPos - origin
	if want.Magnitude < 0.01 then return end
	want = clampPitch(want.Unit)
	local prev = AS.look or c.CFrame.LookVector
	local s = math.clamp(A.Speed, 0.01, 1)
	local a = (s >= 1) and 1 or (1 - (1 - s) ^ (dt * 60))
	local nl = prev:Lerp(want, math.clamp(a, 0, 1))
	if nl.Magnitude < 1e-3 then nl = want end
	nl = nl.Unit
	if A.MaxTurn > 0 then
		local maxRad = math.rad(A.MaxTurn) * dt
		local ang = math.acos(math.clamp(prev:Dot(nl), -1, 1))
		if ang > maxRad and ang > 1e-5 then
			nl = prev:Lerp(nl, maxRad / ang)
			if nl.Magnitude < 1e-3 then nl = want end
			nl = nl.Unit
		end
	end
	nl = clampPitch(nl)
	AS.look = nl
	c.CFrame = CFrame.lookAt(origin, origin + nl)
end

----------------------------------------------------------------------
-- SILENT AIM (lazy hooks, with live diagnostics)
----------------------------------------------------------------------
local SS = { part = nil, pos = nil, camPos = Vector3.zero, hrpPos = nil, cam = nil, hooks = false, err = nil, hits = 0, target = "-" }

local function rollHit()
	local h = Config.Silent.HitChance
	return h >= 100 or math.random(1, 100) <= h
end

local function nearMe(origin)
	if (origin - SS.camPos).Magnitude < 40 then return true end
	return SS.hrpPos ~= nil and (origin - SS.hrpPos).Magnitude < 40
end

----------------------------------------------------------------------
-- EXPLOITS: magic bullets, gun mods, movement, teleport, kill tools
----------------------------------------------------------------------
local EX = {
	parts = {}, chars = {}, fpos = nil, fpart = nil, mpos = nil, mpart = nil, on = false, hits = 0, nTargets = 0,
	camLook = Vector3.new(0, 0, -1),
	orig = setmetatable({}, { __mode = "k" }),
	wp = RaycastParams.new(), cp = RaycastParams.new(),
	gmOrig = setmetatable({}, { __mode = "k" }), gmRestore = {}, modCount = 0, lastMods = 0, lastBackpack = 0,
	capList = {}, capIdx = 1,
	toolConns = {}, curTool = nil, firing = false, lastSim = 0, lastShot = 0,
	lastReplay = 0, flung = {}, saved = nil, reachH = nil, lastFB = 0, fbOn = false,
	flingOn = false, flingPl = nil, flingStart = nil, flingHome = nil, followPl = nil,
}
EX.wp.FilterType = Enum.RaycastFilterType.Include
EX.wp.IgnoreWater = true
EX.cp.FilterType = Enum.RaycastFilterType.Exclude
EX.cp.IgnoreWater = true

function EX.roll(pct) return pct >= 100 or math.random(1, 100) <= pct end

function EX.me()
	local ch = LP.Character
	if not ch then return nil end
	local h = ch:FindFirstChildOfClass("Humanoid")
	local r = ch:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return ch, h, r end
	return nil
end

-- reversible property set (everything is restored on cleanup)
function EX.set(inst, prop, val)
	local ok, cur = pcall(function() return inst[prop] end)
	if not ok or cur == nil then return end
	local rec = EX.orig[inst]
	if not rec then
		rec = {}
		EX.orig[inst] = rec
	end
	if rec[prop] == nil then rec[prop] = cur end
	pcall(function() inst[prop] = val end)
end
function EX.unset(inst, prop)
	local rec = EX.orig[inst]
	if rec and rec[prop] ~= nil then
		local v = rec[prop]
		rec[prop] = nil
		pcall(function() inst[prop] = v end)
	end
end

----------------------------------------------------------------------
-- Magic bullets: every ray that passes within R studs of an enemy hits it (optionally through walls)
----------------------------------------------------------------------
function EX.update(c)
	local M, X = Config.Magic, Config.Exploit
	EX.on = M.Enabled or X.Capture
	EX.parts, EX.chars, EX.fpos, EX.fpart, EX.mpos, EX.mpart = {}, {}, nil, nil, nil, nil
	local cf = c.CFrame
	EX.camLook = cf.LookVector
	if not M.Enabled then
		EX.nTargets = 0
		return
	end
	local center = c.ViewportSize / 2
	local cp = cf.Position
	for _, p in ipairs(Players:GetPlayers()) do
		if allowed(p, M.TeamCheck, M.FriendCheck) then
			local ch = getChar(p)
			if ch and not (M.IgnoreFF and ch:FindFirstChildOfClass("ForceField")) then
				local part = pickPart(ch, M.Part, c, center)
				if part and (part.Position - cp).Magnitude <= M.MaxDist then
					EX.parts[#EX.parts + 1] = part
					EX.chars[#EX.chars + 1] = ch
				end
			end
		end
	end
	EX.nTargets = #EX.parts
	EX.wp.FilterDescendantsInstances = EX.chars
	if M.Mode == "FOV" then
		local _, part = bestTarget(M, center, "Crosshair")
		if part then EX.fpos, EX.fpart = part.Position, part end
	end
	EX.mpos, EX.mpart = EX.pick(cp, EX.camLook * 1000)
end

function EX.pick(o, d)
	local M = Config.Magic
	if M.Mode == "FOV" then return EX.fpos, EX.fpart end
	local len2 = d:Dot(d)
	if len2 < 1 then return nil end
	local bp, bpart, bd
	for _, part in ipairs(EX.parts) do
		local pp = part.Position
		local t = math.clamp((pp - o):Dot(d) / len2, 0, 1)
		local dist = (o + d * t - pp).Magnitude
		if dist <= M.Radius and (not bd or dist < bd) then bp, bpart, bd = pp, part, dist end
	end
	return bp, bpart
end

-- Returns the new ray direction and whether the ray should ignore walls, or nil to leave the call untouched.
function EX.adjust(o, d, silentOK)
	local M = Config.Magic
	local nd, changed = d, false
	if M.Enabled and M.Range > 1 then
		nd = d.Unit * (d.Magnitude * M.Range)
		changed = true
	end
	if M.Enabled and EX.roll(M.HitChance) then
		local tp = EX.pick(o, nd)
		if tp then
			local dir = tp - o
			if dir.Magnitude > 0.1 then
				EX.hits = EX.hits + 1
				return dir.Unit * math.max(nd.Magnitude, dir.Magnitude + 2), M.Wallbang
			end
		end
	end
	if silentOK and SS.pos and (SS.pos - o).Magnitude > 0.1 and rollHit() then
		SS.hits = SS.hits + 1
		return (SS.pos - o).Unit * nd.Magnitude, false
	end
	if changed then return nd, false end
	return nil
end

function EX.mousePos(kind)
	local S, M = Config.Silent, Config.Magic
	if SS.pos and ((kind == "cam" and S.CamRays) or (kind ~= "cam" and S.Mouse)) and rollHit() then
		SS.hits = SS.hits + 1
		return SS.pos, SS.part
	end
	if M.Enabled and M.Mouse and EX.mpos and EX.roll(M.HitChance) then
		EX.hits = EX.hits + 1
		return EX.mpos, EX.mpart
	end
end

----------------------------------------------------------------------
-- Remote capture + replay (works with games whose damage is reported by the client)
----------------------------------------------------------------------
function EX.ownerOf(inst)
	local ok, res = pcall(function()
		local m = inst
		if not inst:IsA("Model") then m = inst:FindFirstAncestorOfClass("Model") end
		return m and Players:GetPlayerFromCharacter(m) or nil
	end)
	return ok and res or nil
end

function EX.capture(remote, method, ...)
	if typeof(remote) ~= "Instance" then return end
	local args = table.pack(...)
	local found, refPos, refName = false, nil, nil
	local budget = 60
	local function scan(v, depth)
		budget = budget - 1
		if budget <= 0 then return end
		local t = typeof(v)
		if t == "Instance" then
			local pl = v:IsA("Player") and v or EX.ownerOf(v)
			if pl and pl ~= LP then
				found = true
				if not refPos then
					if v:IsA("BasePart") then
						refPos, refName = v.Position, v.Name
					elseif v:IsA("Humanoid") and v.Parent then
						local r = v.Parent:FindFirstChild("HumanoidRootPart")
						if r then refPos, refName = r.Position, "HumanoidRootPart" end
					end
				end
			end
		elseif t == "table" and depth < 3 then
			for _, x in pairs(v) do scan(x, depth + 1) end
		end
	end
	for i = 1, args.n do scan(args[i], 0) end
	if not found then return end
	local list = EX.capList
	for i, e in ipairs(list) do
		if e.remote == remote then
			table.remove(list, i)
			break
		end
	end
	table.insert(list, 1, { remote = remote, method = method, args = args, name = remote.Name, refPos = refPos, refName = refName })
	if #list > 8 then table.remove(list) end
end

function EX.replay(entry, pl)
	local char, hum, root = getChar(pl)
	if not char then return false end
	local base = (entry.refName and char:FindFirstChild(entry.refName)) or root
	local function sub(v, depth)
		local t = typeof(v)
		if t == "Instance" then
			if v:IsA("Player") then return v ~= LP and pl or v end
			local owner = EX.ownerOf(v)
			if owner and owner ~= LP then
				if v:IsA("Humanoid") then return hum end
				if v:IsA("BasePart") then return char:FindFirstChild(v.Name) or root end
				if v:IsA("Model") then return char end
			end
			return v
		elseif t == "Vector3" then
			if entry.refPos and (v - entry.refPos).Magnitude < 40 then return v - entry.refPos + base.Position end
			return v
		elseif t == "CFrame" then
			if entry.refPos and (v.Position - entry.refPos).Magnitude < 40 then return v + (base.Position - entry.refPos) end
			return v
		elseif t == "table" and depth < 3 then
			local r = {}
			for k, x in pairs(v) do r[k] = sub(x, depth + 1) end
			return r
		end
		return v
	end
	local args = table.pack(table.unpack(entry.args, 1, entry.args.n))
	for i = 1, args.n do args[i] = sub(args[i], 0) end
	task.spawn(function()
		pcall(function()
			if entry.method == "InvokeServer" then
				entry.remote:InvokeServer(table.unpack(args, 1, args.n))
			else
				entry.remote:FireServer(table.unpack(args, 1, args.n))
			end
		end)
	end)
	return true
end

function EX.replayAll(entry)
	local X = Config.Exploit
	local n = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if allowed(p, X.TeamCheck, X.FriendCheck) and getChar(p) then
			if EX.replay(entry, p) then n = n + 1 end
		end
	end
	return n
end

function EX.replayStep(now)
	local X = Config.Exploit
	if not X.LoopKill then return end
	if now - EX.lastReplay < X.ReplayDelay then return end
	local e = EX.capList[EX.capIdx]
	if not e then return end
	EX.lastReplay = now
	EX.replayAll(e)
end

----------------------------------------------------------------------
-- Teleport
----------------------------------------------------------------------
function EX.nearest()
	local _, _, hrp = EX.me()
	if not hrp then return nil end
	local X = Config.Exploit
	local bpl, br, bd
	for _, p in ipairs(Players:GetPlayers()) do
		if allowed(p, X.TeamCheck, X.FriendCheck) then
			local ch, _, r = getChar(p)
			if ch then
				local d = (r.Position - hrp.Position).Magnitude
				if not bd or d < bd then bpl, br, bd = p, r, d end
			end
		end
	end
	return bpl, br
end

function EX.tpTo(target)
	local _, _, hrp = EX.me()
	if not (hrp and target) then return false end
	local mode = Config.Exploit.TpPos
	local off = CFrame.new(0, 0, 3)
	if mode == "Front" then off = CFrame.new(0, 0, -3)
	elseif mode == "On top" then off = CFrame.new(0, 5, 0)
	elseif mode == "Inside" then off = CFrame.new(0, 0, 0) end
	local pos = (target.CFrame * off).Position
	local look = Vector3.new(target.Position.X, pos.Y, target.Position.Z)
	if (look - pos).Magnitude < 0.5 then
		hrp.CFrame = CFrame.new(pos)
	else
		hrp.CFrame = CFrame.lookAt(pos, look)
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	return true
end

function EX.findPlayer(q)
	q = q:lower()
	if q == "" then return nil end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and (p.Name:lower():sub(1, #q) == q or p.DisplayName:lower():sub(1, #q) == q) then return p end
	end
end

function EX.tpStep()
	local X = Config.Exploit
	if not X.TpFollow then
		EX.followPl = nil
		return
	end
	local _, _, hrp = EX.me()
	if not hrp then return end
	local r
	if EX.followPl then
		local ch, _, rr = getChar(EX.followPl)
		if ch then r = rr end
	end
	if not r then
		EX.followPl, r = EX.nearest()
	end
	if r then EX.tpTo(r) end
end

----------------------------------------------------------------------
-- Fling (spins into the nearest enemy; not guaranteed, depends on the game physics)
----------------------------------------------------------------------
function EX.flingStop()
	EX.flingOn, EX.flingPl = false, nil
	local _, _, hrp = EX.me()
	if hrp then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		if EX.flingHome then hrp.CFrame = EX.flingHome end
	end
	EX.flingHome = nil
end

function EX.flingStep()
	local X = Config.Exploit
	if not X.Fling then
		if EX.flingOn then EX.flingStop() end
		return
	end
	local _, _, hrp = EX.me()
	if not hrp then return end
	if not EX.flingOn then
		EX.flingOn, EX.flingHome, EX.flung, EX.flingPl = true, hrp.CFrame, {}, nil
	end
	local tgt
	if EX.flingPl then
		local ch, _, r = getChar(EX.flingPl)
		if ch and (r.Position - EX.flingStart).Magnitude < 500 and r.Position.Y > -150 then
			tgt = r
		else
			EX.flung[EX.flingPl] = true
			EX.flingPl = nil
		end
	end
	if not tgt then
		local bd
		for _, p in ipairs(Players:GetPlayers()) do
			if not EX.flung[p] and allowed(p, X.TeamCheck, X.FriendCheck) then
				local ch, _, r = getChar(p)
				if ch then
					local d = (r.Position - hrp.Position).Magnitude
					if not bd or d < bd then EX.flingPl, tgt, bd = p, r, d end
				end
			end
		end
		if tgt then EX.flingStart = tgt.Position end
	end
	if tgt then
		hrp.CFrame = tgt.CFrame
		hrp.AssemblyLinearVelocity = Vector3.new(math.random(-1000, 1000), 600, math.random(-1000, 1000))
		hrp.AssemblyAngularVelocity = Vector3.new(0, 100000, 0)
	else
		hrp.AssemblyAngularVelocity = Vector3.zero
	end
end

----------------------------------------------------------------------
-- Gun mods (Tool values, attributes and ModuleScript config tables)
----------------------------------------------------------------------
function EX.classify(n)
	n = n:lower()
	if n:find("recoil", 1, true) then return "recoil" end
	if n:find("spread", 1, true) or n:find("inaccura", 1, true) or n:find("bloom", 1, true) then return "spread" end
	if n:find("reload", 1, true) then return "reload" end
	if n:find("ammo", 1, true) or n:find("clipsize", 1, true) or n:find("magsize", 1, true) or n:find("magazine", 1, true) then return "ammo" end
	if n:find("firerate", 1, true) or n:find("fire_rate", 1, true) or n:find("rpm", 1, true) or n:find("rateoffire", 1, true) then return "rate" end
	if n:find("cooldown", 1, true) or n:find("firedelay", 1, true) or n:find("shootdelay", 1, true) or n:find("fire_delay", 1, true)
		or n:find("shotdelay", 1, true) or n:find("firewait", 1, true) or n == "delay" then return "delay" end
	if n:find("range", 1, true) or n:find("maxdistance", 1, true) or n:find("maxdist", 1, true) or n:find("bulletdistance", 1, true) then return "range" end
	if n:find("damage", 1, true) then return "damage" end
	if n == "automatic" or n == "auto" or n == "fullauto" or n == "isautomatic" or n == "isauto" then return "auto" end
	return nil
end

function EX.gunField(store, key, name, cur, setf)
	local kind = EX.classify(name)
	if not kind then return end
	local X = Config.Exploit
	if store[key] == nil then
		store[key] = cur
		EX.gmRestore[#EX.gmRestore + 1] = function() pcall(setf, cur) end
	end
	local orig = store[key]
	local nv
	if type(orig) == "number" then
		if kind == "recoil" and X.NoRecoil then nv = 0
		elseif kind == "spread" and X.NoSpread then nv = 0
		elseif kind == "reload" and X.FastReload then nv = 0.05
		elseif kind == "ammo" and X.InfAmmo and orig >= 0 then nv = 9999
		elseif kind == "rate" and X.FastFire then nv = orig * X.RateMult
		elseif kind == "delay" and X.FastFire then nv = orig / X.RateMult
		elseif kind == "range" and X.LongRange and orig >= 10 then nv = orig * X.RangeMult
		elseif kind == "damage" and X.DamageUp then nv = orig * X.DamageMult end
	elseif type(orig) == "boolean" and kind == "auto" and X.AutoGun then
		nv = true
	end
	local want = orig
	if nv ~= nil then
		want = nv
		EX.modCount = EX.modCount + 1
	end
	if cur ~= want then pcall(setf, want) end
end

function EX.gunVisit(tool)
	local seen, budget = {}, 700
	local function storeOf(c)
		local s = EX.gmOrig[c]
		if not s then
			s = {}
			EX.gmOrig[c] = s
		end
		return s
	end
	local function walk(t, depth)
		if seen[t] or depth > 3 then return end
		seen[t] = true
		local st = storeOf(t)
		for k, v in pairs(t) do
			budget = budget - 1
			if budget <= 0 then return end
			local tv = type(v)
			if type(k) == "string" and (tv == "number" or tv == "boolean") then
				EX.gunField(st, k, k, v, function(x) t[k] = x end)
			elseif tv == "table" then
				walk(v, depth + 1)
			end
		end
	end
	local function visit(d)
		local cn = d.ClassName
		if cn == "NumberValue" or cn == "IntValue" or cn == "BoolValue" then
			EX.gunField(storeOf(d), "Value", d.Name, d.Value, function(x) d.Value = x end)
		elseif cn == "ModuleScript" then
			local ok, res = pcall(require, d)
			if ok and type(res) == "table" then pcall(walk, res, 0) end
		end
		local ok, attrs = pcall(function() return d:GetAttributes() end)
		if ok and type(attrs) == "table" then
			for an, av in pairs(attrs) do
				if type(av) == "number" or type(av) == "boolean" then
					EX.gunField(storeOf(d), "@" .. an, an, av, function(x) d:SetAttribute(an, x) end)
				end
			end
		end
	end
	visit(tool)
	for _, d in ipairs(tool:GetDescendants()) do
		budget = budget - 1
		if budget <= 0 then break end
		visit(d)
	end
end

function EX.gunStep(now)
	local X = Config.Exploit
	if not X.GunMods then
		if #EX.gmRestore > 0 then
			for _, f in ipairs(EX.gmRestore) do pcall(f) end
			EX.gmRestore = {}
			EX.gmOrig = setmetatable({}, { __mode = "k" })
			EX.modCount = 0
		end
		return
	end
	if now - EX.lastMods < 0.5 then return end
	EX.lastMods = now
	EX.modCount = 0
	local ch = LP.Character
	local tool = ch and ch:FindFirstChildOfClass("Tool")
	if tool then pcall(EX.gunVisit, tool) end
	local keep = EX.modCount
	if now - EX.lastBackpack > 3 then
		EX.lastBackpack = now
		local bp = LP:FindFirstChildOfClass("Backpack")
		if bp then
			for _, t in ipairs(bp:GetChildren()) do
				if t:IsA("Tool") then pcall(EX.gunVisit, t) end
			end
		end
	end
	EX.modCount = keep
end

----------------------------------------------------------------------
-- Rapid fire (Tool:Activate loop) and weapon reach
----------------------------------------------------------------------
function EX.rapidStep(now)
	local X = Config.Exploit
	local ch = LP.Character
	local tool = ch and ch:FindFirstChildOfClass("Tool")
	if tool ~= EX.curTool then
		for _, c in ipairs(EX.toolConns) do pcall(function() c:Disconnect() end) end
		EX.toolConns = {}
		EX.curTool, EX.firing = tool, false
		if tool then
			EX.toolConns[1] = tool.Activated:Connect(function()
				if os.clock() - EX.lastSim > 0.06 then EX.firing = true end
			end)
			EX.toolConns[2] = tool.Deactivated:Connect(function()
				if os.clock() - EX.lastSim > 0.06 then EX.firing = false end
			end)
		end
	end
	if not (X.Rapid and tool) then return end
	if not (X.RapidMode == "Always" or EX.firing) then return end
	if now - EX.lastShot >= 1 / math.max(1, X.RapidRate) then
		EX.lastShot, EX.lastSim = now, now
		pcall(function() tool:Activate() end)
	end
end

function EX.reachStep()
	local X = Config.Exploit
	local ch = LP.Character
	local tool = ch and ch:FindFirstChildOfClass("Tool")
	local h = tool and tool:FindFirstChild("Handle")
	if EX.reachH and (not X.Reach or h ~= EX.reachH) then
		for _, pr in ipairs({ "Size", "Massless", "CanCollide" }) do EX.unset(EX.reachH, pr) end
		EX.reachH = nil
	end
	if X.Reach and h and h:IsA("BasePart") then
		EX.reachH = h
		local s = X.ReachSize
		EX.set(h, "Size", Vector3.new(s, s, s))
		EX.set(h, "Massless", true)
		EX.set(h, "CanCollide", false)
	end
end

----------------------------------------------------------------------
-- Movement, noclip, world
----------------------------------------------------------------------
function EX.moveStep(dt)
	local X = Config.Exploit
	local _, hum, hrp = EX.me()
	if not hum then return end
	if X.Speed then EX.set(hum, "WalkSpeed", X.SpeedValue) else EX.unset(hum, "WalkSpeed") end
	if X.Jump then
		if hum.UseJumpPower then
			EX.set(hum, "JumpPower", X.JumpValue)
		else
			EX.set(hum, "JumpHeight", X.JumpValue * X.JumpValue / (2 * Workspace.Gravity))
		end
	else
		EX.unset(hum, "JumpPower")
		EX.unset(hum, "JumpHeight")
	end
	if X.Fly and hrp then
		local c = cam()
		local md = hum.MoveDirection
		hrp.AssemblyLinearVelocity = Vector3.zero
		if c and md.Magnitude > 0.05 then
			local look = c.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			local fl = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
			local right = Vector3.new(-fl.Z, 0, fl.X)
			local vel = (look * md:Dot(fl) + right * md:Dot(right)) * X.FlySpeed
			hrp.CFrame = hrp.CFrame + vel * dt
		end
	end
end

function EX.stepped()
	if not Config.Exploit.Noclip then return end
	local ch = LP.Character
	if not ch then return end
	for _, d in ipairs(ch:GetDescendants()) do
		if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end
	end
end

function EX.worldStep(now)
	local X = Config.Exploit
	local L = game:GetService("Lighting")
	if X.Fullbright then
		if now - EX.lastFB > 0.5 then
			EX.lastFB = now
			EX.set(L, "Brightness", 2)
			EX.set(L, "ClockTime", 14)
			EX.set(L, "FogEnd", 100000)
			EX.set(L, "Ambient", Color3.fromRGB(190, 190, 190))
			EX.set(L, "OutdoorAmbient", Color3.fromRGB(190, 190, 190))
		end
	elseif EX.fbOn then
		for _, pr in ipairs({ "Brightness", "ClockTime", "FogEnd", "Ambient", "OutdoorAmbient" }) do EX.unset(L, pr) end
	end
	EX.fbOn = X.Fullbright
end

function EX.step(dt)
	local now = os.clock()
	safe("move", EX.moveStep, dt)
	safe("rapid", EX.rapidStep, now)
	safe("reach", EX.reachStep)
	safe("gunmods", EX.gunStep, now)
	safe("fling", EX.flingStep)
	safe("follow", EX.tpStep)
	safe("replay", EX.replayStep, now)
	safe("world", EX.worldStep, now)
end

function EX.cleanup()
	if EX.flingOn then pcall(EX.flingStop) end
	for _, f in ipairs(EX.gmRestore) do pcall(f) end
	EX.gmRestore = {}
	for _, c in ipairs(EX.toolConns) do pcall(function() c:Disconnect() end) end
	EX.toolConns = {}
	for inst, rec in pairs(EX.orig) do
		for prop, v in pairs(rec) do pcall(function() inst[prop] = v end) end
	end
	EX.orig = setmetatable({}, { __mode = "k" })
end

-- one-time connections
do
	local tapStart
	local function isPtr(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end
	track(RunService.Stepped:Connect(function()
		if alive then safe("noclip", EX.stepped) end
	end))
	track(UIS.JumpRequest:Connect(function()
		if not (alive and Config.Exploit.InfJump) then return end
		local _, h = EX.me()
		if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end
	end))
	track(UIS.InputBegan:Connect(function(i, gp)
		if gp or not Config.Exploit.ClickTP or not isPtr(i) then return end
		tapStart = { pos = i.Position, t = os.clock() }
	end))
	track(UIS.InputEnded:Connect(function(i)
		local s = tapStart
		tapStart = nil
		if not (alive and s and Config.Exploit.ClickTP and isPtr(i)) then return end
		if (i.Position - s.pos).Magnitude > 12 or os.clock() - s.t > 0.4 then return end
		local c = cam()
		local ch, _, hrp = EX.me()
		if not (c and hrp) then return end
		EX.cp.FilterDescendantsInstances = { ch, c }
		local ray = c:ScreenPointToRay(i.Position.X, i.Position.Y)
		local res = Workspace:Raycast(ray.Origin, ray.Direction * 3000, EX.cp)
		if res then hrp.CFrame = CFrame.new(res.Position + Vector3.new(0, 4, 0)) end
	end))
	track(LP.Idled:Connect(function()
		if not (alive and Config.Exploit.AntiAFK) then return end
		pcall(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	end))
end

local function installHooks()
	if SS.hooks then return true end
	if not (hookmetamethod and getnamecallmethod and checkcaller) then
		SS.err = "hookmetamethod missing"
		notify("Silent Aim: executor has no hookmetamethod", Color3.fromRGB(255, 80, 80))
		return false
	end
	local ok, err = pcall(function()
		local mouse = LP:GetMouse()
		local nc = newcclosure or function(f) return f end
		local oldIndex
		oldIndex = hookmetamethod(game, "__index", nc(function(self, key)
			if alive and self == mouse and (key == "Hit" or key == "Target" or key == "UnitRay") and not checkcaller() then
				local pos, part = EX.mousePos("mouse")
				if pos then
					if key == "Hit" then return CFrame.new(pos) end
					if key == "UnitRay" then return Ray.new(SS.camPos, (pos - SS.camPos).Unit) end
					return part
				end
			end
			return oldIndex(self, key)
		end))
		local oldNC
		oldNC = hookmetamethod(game, "__namecall", nc(function(self, ...)
			if alive and (SS.pos or EX.on) then
				local method = getnamecallmethod()
				if not checkcaller() then
					local S = Config.Silent
					if self == Workspace then
						if method == "Raycast" then
							local args = table.pack(...)
							local o, d = args[1], args[2]
							if typeof(o) == "Vector3" and typeof(d) == "Vector3" and d.Magnitude >= 5 and nearMe(o)
								and not (d.Magnitude < 15 and d.Y < -0.8 * d.Magnitude) then
								local nd, wall = EX.adjust(o, d, S.Raycast)
								if nd then
									args[2] = nd
									if wall then
										args[3] = EX.wp
										args.n = math.max(args.n, 3)
									end
									if setnamecallmethod then setnamecallmethod(method) end
									return oldNC(self, table.unpack(args, 1, args.n))
								end
							end
						elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
							local args = table.pack(...)
							local r = args[1]
							if typeof(r) == "Ray" and nearMe(r.Origin) then
								local nd, wall = EX.adjust(r.Origin, r.Direction, S.FindPart)
								if nd then
									if wall then
										if setnamecallmethod then setnamecallmethod("FindPartOnRayWithWhitelist") end
										return oldNC(self, Ray.new(r.Origin, nd), EX.chars, true)
									end
									args[1] = Ray.new(r.Origin, nd)
									if setnamecallmethod then setnamecallmethod(method) end
									return oldNC(self, table.unpack(args, 1, args.n))
								end
							end
						end
					elseif self == SS.cam and (method == "ViewportPointToRay" or method == "ScreenPointToRay") then
						local pos = EX.mousePos("cam")
						if pos then return Ray.new(SS.camPos, (pos - SS.camPos).Unit) end
					elseif (method == "FireServer" or method == "InvokeServer") and Config.Exploit.Capture then
						pcall(EX.capture, self, method, ...)
					end
				end
				if setnamecallmethod then setnamecallmethod(method) end
			end
			return oldNC(self, ...)
		end))
	end)
	if not ok then
		SS.err = tostring(err)
		warn("[TPD] hooks: " .. SS.err)
		notify("Silent Aim: hooks failed", Color3.fromRGB(255, 80, 80))
		return false
	end
	SS.hooks, SS.err = true, nil
	return true
end

local function silentUpdate(c)
	SS.cam, SS.camPos = c, c.CFrame.Position
	local ch = LP.Character
	local r = ch and ch:FindFirstChild("HumanoidRootPart")
	SS.hrpPos = r and r.Position or nil
	SS.part, SS.pos, SS.target = nil, nil, "-"
	local S = Config.Silent
	if not S.Enabled then return end
	local pl, part = bestTarget(S, getCenter(S.FOVOrigin, c), "Crosshair")
	if part then
		SS.part = part
		SS.target = pl.DisplayName
		local pos = part.Position
		if S.Prediction > 0 then pos = pos + part.AssemblyLinearVelocity * S.Prediction end
		SS.pos = pos
	end
end

----------------------------------------------------------------------
-- TRIGGERBOT (Tool weapons only: uses Tool:Activate)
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
		part.Size = o.Size
		part.Transparency = o.Transparency
		part.CanCollide = o.CanCollide
		part.CanQuery = o.CanQuery
		part.CanTouch = o.CanTouch
		part.Massless = o.Massless
	end)
	origHB[part] = nil
end
local function restoreAllHB()
	for part in pairs(origHB) do restorePart(part) end
end

local function hbParts(char, mode)
	local list = {}
	local function add(p)
		if p and p:IsA("BasePart") then list[#list + 1] = p end
	end
	if mode == "All" then
		add(char:FindFirstChild("HumanoidRootPart"))
		add(char:FindFirstChild("Head"))
		add(char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	elseif mode == "Torso" then
		add(char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	else
		add(char:FindFirstChild(mode))
	end
	return list
end

local lastHB = 0
local function hitboxStep()
	local now = os.clock()
	if now - lastHB < 0.05 then return end
	lastHB = now
	local HB = Config.Hitbox
	for part in pairs(origHB) do
		if not part.Parent then origHB[part] = nil end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		local ch = p ~= LP and p.Character
		if ch then
			local on = HB.Enabled and allowed(p, HB.TeamCheck, HB.FriendCheck) and getChar(p) ~= nil
			for _, part in ipairs(hbParts(ch, HB.Part)) do
				if on then
					pcall(function()
						if not origHB[part] then
							origHB[part] = { Size = part.Size, Transparency = part.Transparency, CanCollide = part.CanCollide,
								CanQuery = part.CanQuery, CanTouch = part.CanTouch, Massless = part.Massless }
						end
						local sz = Vector3.new(HB.Size, HB.Size, HB.Size)
						if part.Size ~= sz then part.Size = sz end
						part.Transparency = HB.Transparency
						part.CanCollide = false
						part.CanQuery = true
						part.CanTouch = true
						part.Massless = true
					end)
				elseif origHB[part] then
					restorePart(part)
				end
			end
		end
	end
end

----------------------------------------------------------------------
-- ESP: drawn with GUI Frames (always aligned with the camera and the FOV circle)
----------------------------------------------------------------------
local ESPObjs = {}
local espFrame = 0
local BLACK = Color3.new(0, 0, 0)

local EL = Instance.new("Frame")
EL.Name = "e"
EL.BackgroundTransparency = 1
EL.BorderSizePixel = 0
EL.Size = UDim2.fromScale(1, 1)
EL.ZIndex = 1
EL.Parent = Gui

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

local function mkPrim(kind)
	local x = { kind = kind, c = {} }
	local f
	if kind == "Text" then
		f = Instance.new("TextLabel")
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.Size = UDim2.fromOffset(240, 16)
		f.Font = Enum.Font.GothamBold
		f.TextStrokeTransparency = 0.35
		f.TextYAlignment = Enum.TextYAlignment.Top
	else
		f = Instance.new("Frame")
		if kind == "Line" or kind == "Circle" then f.AnchorPoint = Vector2.new(0.5, 0.5) end
		if kind == "Square" or kind == "Circle" then
			local s = Instance.new("UIStroke")
			s.Thickness = 1
			s.Parent = f
			x.stroke = s
		end
		if kind == "Circle" then corner(f, 9999) end
	end
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.Visible = false
	f.Parent = EL
	x.f = f
	return x
end

local function sqRefresh(x)
	x.stroke.Enabled = not x.filled
	x.f.BackgroundTransparency = x.filled and (1 - (x.alpha or 1)) or 1
end
local function setPos(x, v) x.f.Position = UDim2.fromOffset(v.X, v.Y) end
local APPLY = {
	Square = {
		Position = setPos,
		Size = function(x, v) x.f.Size = UDim2.fromOffset(v.X, v.Y) end,
		Color = function(x, v) x.f.BackgroundColor3 = v; x.stroke.Color = v end,
		Thickness = function(x, v) x.stroke.Thickness = v end,
		Filled = function(x, v) x.filled = v; sqRefresh(x) end,
		Transparency = function(x, v) x.alpha = v; sqRefresh(x) end,
	},
	Circle = {
		Position = setPos,
		Radius = function(x, v) x.f.Size = UDim2.fromOffset(v * 2, v * 2) end,
		Color = function(x, v) x.stroke.Color = v end,
		Thickness = function(x, v) x.stroke.Thickness = v end,
	},
	Text = {
		Text = function(x, v) x.f.Text = v end,
		Size = function(x, v) x.f.TextSize = v; x.f.Size = UDim2.fromOffset(240, v + 4) end,
		Position = setPos,
		Color = function(x, v) x.f.TextColor3 = v end,
	},
	Line = {},
}

local function dset(x, k, v)
	if x.c[k] ~= v then
		x.c[k] = v
		if k == "Visible" then
			x.f.Visible = v
		else
			local fn = APPLY[x.kind][k]
			if fn then fn(x, v) end
		end
	end
end

local function use(o, key, kind, props)
	local x = o.D[key]
	if not x then
		x = mkPrim(kind)
		for k, v in pairs(props) do dset(x, k, v) end
		o.D[key] = x
	end
	x.u = o.frame
	dset(x, "Visible", true)
	return x
end

local function setLine(x, a, b, col, th)
	local c = x.c
	if c.a == a and c.b == b and c.col == col and c.th == th then return end
	c.a, c.b, c.col, c.th = a, b, col, th
	local d = b - a
	local f = x.f
	f.Size = UDim2.fromOffset(d.Magnitude, th)
	f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	f.Rotation = math.deg(math.atan2(d.Y, d.X))
	f.BackgroundColor3 = col
	f.BackgroundTransparency = 0
end

local function sweep(o)
	for _, x in pairs(o.D) do
		if x.u ~= o.frame then dset(x, "Visible", false) end
	end
	if o.HL and o.HLf ~= o.frame then o.HL.Enabled = false end
end

local function destroyESP(p)
	local o = ESPObjs[p]
	if not o then return end
	for _, x in pairs(o.D) do pcall(function() x.f:Destroy() end) end
	if o.HL then pcall(function() o.HL:Destroy() end) end
	ESPObjs[p] = nil
end
track(Players.PlayerRemoving:Connect(destroyESP))

local function colorFor(p, hum, vis, idx, friend, now, dist)
	local E = Config.ESP
	if friend and E.Friends == "Own color" then return palc(E.FriendColor) end
	local m = E.ColorMode
	if m == "Visible/Hidden" then
		return vis and palc(E.VisibleColor) or palc(E.EnemyColor)
	elseif m == "Team" then
		if p.Team then return p.TeamColor.Color end
		return palc(E.EnemyColor)
	elseif m == "Health" then
		local r = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 1
		return Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), r)
	elseif m == "Rainbow" then
		return Color3.fromHSV((now * 0.25 + idx * 0.08) % 1, 1, 1)
	elseif m == "Distance" then
		return Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 140, 255), math.clamp(dist / 300, 0, 1))
	end
	return palc(E.EnemyColor)
end

local function drawPlayer(p, o, c, vs, cf, now, idx)
	local E = Config.ESP
	if E.TeamCheck and not isEnemy(p) then return end
	local friend = isFriend(p) or isWL(p)
	if friend and E.FriendCheck then return end
	local char, hum, hrp = getChar(p)
	if not char then return end
	local head = char:FindFirstChild("Head") or hrp
	local dist = (hrp.Position - cf.Position).Magnitude
	if dist > E.MaxDist then return end

	local vis = nil
	if E.OnlyVisible or E.ColorMode == "Visible/Hidden" then
		if now - (o.visT or 0) > 0.1 then
			o.visT = now
			o.vis = isVisible(head, char) or isVisible(hrp, char)
		end
		vis = o.vis
		if E.OnlyVisible and not vis then return end
	end
	local col = colorFor(p, hum, vis, idx, friend, now, dist)

	if E.Chams then
		if not o.HL then
			local hl = Instance.new("Highlight")
			hl.Parent = HLFolder
			o.HL = hl
		end
		o.HL.Adornee = char
		o.HL.FillColor = col
		o.HL.OutlineColor = col
		o.HL.OutlineTransparency = 0
		o.HL.FillTransparency = (E.ChamsStyle == "Outline") and 1 or E.ChamsFill
		o.HL.DepthMode = E.ChamsThrough and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
		o.HL.Enabled = true
		o.HLf = o.frame
	end

	local th, ts = E.Thickness, E.TextSize
	local rp = c:WorldToViewportPoint(hrp.Position)
	local onScreen = rp.Z > 0 and rp.X >= 0 and rp.X <= vs.X and rp.Y >= 0 and rp.Y <= vs.Y

	if not onScreen then
		if E.Arrows then
			local rel = cf:PointToObjectSpace(hrp.Position)
			local dir = Vector2.new(rel.X, rel.Z)
			if dir.Magnitude > 1e-3 then
				dir = dir.Unit
				local ctr = vs / 2 + dir * (math.min(vs.X, vs.Y) * 0.4)
				local perp = Vector2.new(-dir.Y, dir.X)
				local tip = ctr + dir * 14
				local l, r = ctr - dir * 6 + perp * 9, ctr - dir * 6 - perp * 9
				setLine(use(o, "ar1", "Line", {}), tip, l, col, 2)
				setLine(use(o, "ar2", "Line", {}), tip, r, col, 2)
				setLine(use(o, "ar3", "Line", {}), l, r, col, 2)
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
	if (bt == "2D" or bt == "Corners") and E.BoxFill then
		local f = use(o, "fill", "Square", { Filled = true })
		dset(f, "Position", Vector2.new(x, y))
		dset(f, "Size", Vector2.new(w, h))
		dset(f, "Color", col)
		dset(f, "Transparency", E.FillAlpha)
	end
	if bt == "2D" then
		local bo = use(o, "boxo", "Square", { Filled = false })
		dset(bo, "Position", Vector2.new(x, y))
		dset(bo, "Size", Vector2.new(w, h))
		dset(bo, "Color", BLACK)
		dset(bo, "Thickness", th + 2)
		local b = use(o, "box", "Square", { Filled = false })
		dset(b, "Position", Vector2.new(x, y))
		dset(b, "Size", Vector2.new(w, h))
		dset(b, "Color", col)
		dset(b, "Thickness", th)
	elseif bt == "Corners" then
		local lw, lh = w * 0.28, h * 0.2
		local cs = {
			{ Vector2.new(x, y), 1, 1 }, { Vector2.new(x + w, y), -1, 1 },
			{ Vector2.new(x, y + h), 1, -1 }, { Vector2.new(x + w, y + h), -1, -1 },
		}
		for i, k in ipairs(cs) do
			setLine(use(o, "cn" .. i .. "a", "Line", {}), k[1], k[1] + Vector2.new(lw * k[2], 0), col, th + 1)
			setLine(use(o, "cn" .. i .. "b", "Line", {}), k[1], k[1] + Vector2.new(0, lh * k[3]), col, th + 1)
		end
	elseif bt == "3D" then
		local pts, n, okAll = {}, 0, true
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

	if E.Name then
		local t = use(o, "name", "Text", {})
		dset(t, "Text", E.NameType == "Username" and p.Name or p.DisplayName)
		dset(t, "Size", ts)
		dset(t, "Position", Vector2.new(cx, y - ts - 5))
		dset(t, "Color", col)
	end
	local botY = y + h + 3
	if E.Health and E.HealthPos == "Bottom" then botY = botY + 6 end
	if E.Distance then
		local t = use(o, "dist", "Text", {})
		dset(t, "Text", "[" .. math.floor(dist) .. "m]")
		dset(t, "Size", ts - 1)
		dset(t, "Position", Vector2.new(cx, botY))
		dset(t, "Color", Color3.new(1, 1, 1))
		botY = botY + ts + 1
	end
	if E.Tool then
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			local t = use(o, "tool", "Text", {})
			dset(t, "Text", tool.Name)
			dset(t, "Size", ts - 1)
			dset(t, "Position", Vector2.new(cx, botY))
			dset(t, "Color", Color3.fromRGB(255, 225, 120))
		end
	end
	if E.Health then
		local ratio = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 1
		local hcol = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), ratio)
		local hb = use(o, "hpb", "Square", { Filled = true })
		local hp = use(o, "hp", "Square", { Filled = true })
		dset(hb, "Color", BLACK)
		dset(hp, "Color", hcol)
		if E.HealthPos == "Bottom" then
			dset(hb, "Position", Vector2.new(x - 1, y + h + 1))
			dset(hb, "Size", Vector2.new(w + 2, 5))
			dset(hp, "Position", Vector2.new(x, y + h + 2))
			dset(hp, "Size", Vector2.new(w * ratio, 3))
		else
			dset(hb, "Position", Vector2.new(x - 7, y - 1))
			dset(hb, "Size", Vector2.new(5, h + 2))
			dset(hp, "Position", Vector2.new(x - 6, y + h * (1 - ratio)))
			dset(hp, "Size", Vector2.new(3, h * ratio))
		end
		if E.HealthText then
			local t = use(o, "hpt", "Text", {})
			dset(t, "Text", tostring(math.floor(hum.Health)))
			dset(t, "Size", 10)
			dset(t, "Position", Vector2.new(x - 20, y + h * (1 - ratio) - 5))
			dset(t, "Color", Color3.new(1, 1, 1))
		end
	end
	if E.Tracer then
		local from
		local tf = E.TracerFrom
		if tf == "Center" then
			from = vs / 2
		elseif tf == "Top" then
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
			local ci = use(o, "hd", "Circle", {})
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
RadarF.Position = UDim2.fromOffset(14, 100)
RadarF.ZIndex = 2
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
	local R, cf = Rd.Size / 2, c.CFrame
	local seen = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local _, _, hrp = getChar(p)
			local friend = isFriend(p) or isWL(p)
			if hrp and not (E.TeamCheck and not isEnemy(p)) and not (friend and E.FriendCheck) then
				local d = radarDots[p]
				if not d then
					d = Instance.new("Frame")
					d.Size = UDim2.fromOffset(5, 5)
					d.BorderSizePixel = 0
					d.ZIndex = 3
					d.Parent = RadarF
					corner(d, 3)
					radarDots[p] = d
				end
				local rel = cf:PointToObjectSpace(hrp.Position)
				local v = Vector2.new(rel.X, rel.Z) / Rd.Range * R
				if v.Magnitude > R - 4 then v = v.Unit * (R - 4) end
				d.Position = UDim2.fromOffset(R + v.X - 2.5, R + v.Y - 2.5)
				d.BackgroundColor3 = (friend and E.Friends == "Own color") and palc(E.FriendColor) or palc(E.EnemyColor)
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
-- HUD: FOV circles, crosshair, watermark, target info, camera FOV
----------------------------------------------------------------------
local H = { fps = 0, acc = 0, n = 0, origFOV = nil, cross = {} }

local function makeCircle()
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ZIndex = 2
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
	f.ZIndex = 2
	f.Visible = false
	f.Parent = Gui
	H.cross[i] = f
end

H.wm = Instance.new("TextLabel")
H.wm.BackgroundTransparency = 0.3
H.wm.BorderSizePixel = 0
H.wm.Position = UDim2.fromOffset(14, 68)
H.wm.Size = UDim2.fromOffset(176, 22)
H.wm.Font = Enum.Font.GothamBold
H.wm.TextSize = 11
H.wm.Text = BRAND
H.wm.ZIndex = 2
H.wm.Parent = Gui
sf(H.wm, "BackgroundColor3", 1)
corner(H.wm, 7)
acc(H.wm, "TextColor3")

H.th = Instance.new("Frame")
H.th.Size = UDim2.fromOffset(210, 44)
H.th.AnchorPoint = Vector2.new(0.5, 0)
H.th.Position = UDim2.new(0.5, 0, 0.2, 0)
H.th.BackgroundTransparency = 0.15
H.th.BorderSizePixel = 0
H.th.ZIndex = 2
H.th.Visible = false
H.th.Parent = Gui
sf(H.th, "BackgroundColor3", 1)
corner(H.th, 9)
do
	local s = Instance.new("UIStroke")
	s.Thickness = 1
	s.Parent = H.th
	acc(s, "Color")
end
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
H.thBar.BorderSizePixel = 0
H.thBar.Parent = H.th
sf(H.thBar, "BackgroundColor3", 3)
corner(H.thBar, 4)
H.thFill = Instance.new("Frame")
H.thFill.Size = UDim2.fromScale(1, 1)
H.thFill.BorderSizePixel = 0
H.thFill.Parent = H.thBar
corner(H.thFill, 4)

local function updCircle(f, s, show, radius, center, filled, col)
	f.Visible = show
	if not show then return end
	f.Size = UDim2.fromOffset(radius * 2, radius * 2)
	f.Position = UDim2.fromOffset(center.X, center.Y)
	f.BackgroundTransparency = filled and 0.88 or 1
	f.BackgroundColor3 = col
	s.Color = col
end

local function hudStep(dt, c, center)
	local A, S, M = Config.Aim, Config.Silent, Config.Misc
	local now = os.clock()
	local on = isAimActive()
	local lockedNow = on and AS.locked ~= nil
	updCircle(H.aimF, H.aimS, A.Enabled and A.ShowFOV, A.FOV, center, A.FOVFilled,
		lockedNow and Color3.fromRGB(80, 255, 120) or colorOpt(A.FOVColor, now))
	updCircle(H.silF, H.silS, S.Enabled and S.ShowFOV, S.FOV, getCenter(S.FOVOrigin, c), false,
		SS.part and Color3.fromRGB(80, 255, 120) or colorOpt(S.FOVColor, now))

	local vs = c.ViewportSize
	local ccol = colorOpt(M.CrossColor, now)
	for i, f in ipairs(H.cross) do
		f.Visible = M.Crosshair
		if M.Crosshair then
			local horiz = (i <= 2)
			f.BackgroundColor3 = ccol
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

	if M.TargetHUD and lockedNow and AS.hum and AS.hum.Parent then
		H.th.Visible = true
		local d = 0
		local hrp = AS.locked.Character and AS.locked.Character:FindFirstChild("HumanoidRootPart")
		if hrp then d = math.floor((hrp.Position - c.CFrame.Position).Magnitude) end
		H.thName.Text = AS.locked.DisplayName .. DOT .. d .. "m"
		local r = AS.hum.MaxHealth > 0 and math.clamp(AS.hum.Health / AS.hum.MaxHealth, 0, 1) or 1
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
-- SAVE / LOAD CONFIG
----------------------------------------------------------------------
local CFG_FILE = "TropaDesgraca_v3.json"
local refreshers = {}
local function refreshAll()
	for _, fn in ipairs(refreshers) do pcall(fn) end
end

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

local RED = Color3.fromRGB(255, 80, 80)
local function saveConfig()
	if not writefile then return notify(tr("Your executor has no writefile"), RED) end
	local data = ser(Config)
	data.WL = {}
	for k in pairs(WL) do data.WL[#data.WL + 1] = k end
	local ok = pcall(function() writefile(CFG_FILE, HttpService:JSONEncode(data)) end)
	if ok then notify(tr("Config saved")) else notify(tr("Could not save"), RED) end
end

----------------------------------------------------------------------
-- FPS BOOSTER (everything it changes is restored when it is turned off)
----------------------------------------------------------------------
local FPSB = { orig = setmetatable({}, { __mode = "k" }), conns = {}, token = 0, count = 0, capSet = false, qOrig = nil }
local FPS_PARTICLE = { ParticleEmitter = true, Trail = true, Beam = true, Fire = true, Smoke = true, Sparkles = true }
local FPS_POST = { BloomEffect = true, BlurEffect = true, DepthOfFieldEffect = true, SunRaysEffect = true, ColorCorrectionEffect = true }
local FPS_LIGHT = { PointLight = true, SpotLight = true, SurfaceLight = true }
local FPS_PRESETS = {
	Light = { Quality = false, Shadows = true, Effects = true, Particles = false, Lights = false, Materials = false, Textures = false, Terrain = true, Uncap = true },
	Medium = { Quality = true, Shadows = true, Effects = true, Particles = true, Lights = false, Materials = false, Textures = false, Terrain = true, Uncap = true },
	Max = { Quality = true, Shadows = true, Effects = true, Particles = true, Lights = true, Materials = true, Textures = true, Terrain = true, Uncap = true },
}

local function fset(inst, prop, val)
	local ok, cur = pcall(function() return inst[prop] end)
	if not ok or cur == nil then return end
	local rec = FPSB.orig[inst]
	if not rec then
		rec = {}
		FPSB.orig[inst] = rec
		FPSB.count = FPSB.count + 1
	end
	if rec[prop] == nil then rec[prop] = cur end
	pcall(function() inst[prop] = val end)
end

local function fpsInChar(d)
	local m = d:FindFirstAncestorOfClass("Model")
	return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
end

local function fpsHandle(d, F)
	local cn = d.ClassName
	if FPS_PARTICLE[cn] then
		if F.Particles then fset(d, "Enabled", false) end
	elseif FPS_POST[cn] then
		if F.Effects then fset(d, "Enabled", false) end
	elseif FPS_LIGHT[cn] then
		if F.Lights then fset(d, "Enabled", false) end
	elseif cn == "Decal" or cn == "Texture" then
		if F.Textures and not fpsInChar(d) then fset(d, "Transparency", 1) end
	elseif cn ~= "Terrain" and d:IsA("BasePart") then
		if (F.Materials or F.Shadows) and not fpsInChar(d) then
			if F.Shadows then fset(d, "CastShadow", false) end
			if F.Materials then
				fset(d, "Material", Enum.Material.SmoothPlastic)
				fset(d, "Reflectance", 0)
				if cn == "MeshPart" then fset(d, "RenderFidelity", Enum.RenderFidelity.Performance) end
			end
		end
	end
end

function FPSB.restore()
	FPSB.token = FPSB.token + 1
	for _, c in ipairs(FPSB.conns) do pcall(function() c:Disconnect() end) end
	FPSB.conns = {}
	for inst, props in pairs(FPSB.orig) do
		for prop, v in pairs(props) do pcall(function() inst[prop] = v end) end
	end
	FPSB.orig = setmetatable({}, { __mode = "k" })
	FPSB.count = 0
	if FPSB.qOrig ~= nil then
		local q = FPSB.qOrig
		pcall(function() settings().Rendering.QualityLevel = q end)
		FPSB.qOrig = nil
	end
	if FPSB.capSet and setfpscap then
		pcall(setfpscap, 60)
		FPSB.capSet = false
	end
end

function FPSB.apply()
	FPSB.restore()
	local F = Config.FPS
	if not F.Enabled then return end
	local tok = FPSB.token
	local Lighting = game:GetService("Lighting")
	if F.Quality then
		pcall(function()
			local r = settings().Rendering
			FPSB.qOrig = r.QualityLevel
			r.QualityLevel = Enum.QualityLevel.Level01
		end)
	end
	if F.Shadows then fset(Lighting, "GlobalShadows", false) end
	if F.Terrain then
		local t = Workspace:FindFirstChildOfClass("Terrain")
		if t then
			fset(t, "WaterWaveSize", 0)
			fset(t, "WaterWaveSpeed", 0)
			fset(t, "WaterReflectance", 0)
			fset(t, "Decoration", false)
		end
	end
	if F.Uncap and setfpscap then
		if pcall(setfpscap, 999) then FPSB.capSet = true end
	end
	FPSB.conns[#FPSB.conns + 1] = Workspace.DescendantAdded:Connect(function(d)
		if FPSB.token == tok then pcall(fpsHandle, d, F) end
	end)
	FPSB.conns[#FPSB.conns + 1] = Lighting.DescendantAdded:Connect(function(d)
		if FPSB.token == tok then pcall(fpsHandle, d, F) end
	end)
	for _, d in ipairs(Lighting:GetDescendants()) do pcall(fpsHandle, d, F) end
	task.spawn(function()
		local list = Workspace:GetDescendants()
		for i = 1, #list do
			if FPSB.token ~= tok then return end
			pcall(fpsHandle, list[i], F)
			if i % 350 == 0 then task.wait() end
		end
	end)
end

function FPSB.preset(name)
	local pr = FPS_PRESETS[name]
	local F = Config.FPS
	if pr then
		for k, v in pairs(pr) do F[k] = v end
		F.Enabled = true
	end
	F.Preset = name
end

----------------------------------------------------------------------
-- WINDOW (opens from the top, animated) AND CONTROLS
----------------------------------------------------------------------
local U = { order = 0, pages = {}, tabs = {}, open = false, moveMode = false, infos = {}, tabName = nil,
	colN = { 0, 0 }, cols = nil, card = nil, cardCol = 1, cards = {}, dragging = false, frameN = 0,
	openPos = UDim2.new(0.5, Config.UI.PosX, 0, Config.UI.PosY) }
local WIN_W, WIN_H = 560, 320

function U.effScale()
	local c = cam()
	local vp = c and c.ViewportSize or Vector2.new(800, 450)
	local top = math.max(U.openPos.Y.Offset, 0)
	local fit = math.min((vp.X - 12) / WIN_W, (vp.Y - top - 8) / WIN_H)
	return math.max(0.5, math.min(Config.UI.Scale, fit))
end

function U.clamp(pos)
	local c = cam()
	local vp = c and c.ViewportSize or Vector2.new(800, 450)
	local sc = U.scale and U.scale.Scale or 1
	local w, h = WIN_W * sc, WIN_H * sc
	local maxX = math.max(0, vp.X / 2 - w / 2)
	local x = math.clamp(pos.X.Offset, -maxX, maxX)
	local y = math.clamp(pos.Y.Offset, 0, math.max(0, vp.Y - h))
	return UDim2.new(0.5, x, 0, y)
end

function U.stagger(pg)
	if not (pg and Config.UI.Anim) then return end
	local list = U.cards[pg]
	if not list then return end
	for i, cs in ipairs(list) do
		cs.Scale = 0.88
		task.delay((i - 1) * 0.04, function()
			if alive then tw(cs, 0.32, { Scale = 1 }, Enum.EasingStyle.Back) end
		end)
	end
end
local DARK = Color3.fromRGB(8, 14, 34)

U.win = Instance.new("CanvasGroup")
U.win.AnchorPoint = Vector2.new(0.5, 0)
U.win.Size = UDim2.fromOffset(WIN_W, WIN_H)
U.win.Position = U.openPos
U.win.GroupTransparency = 1
U.win.BorderSizePixel = 0
U.win.ZIndex = 10
U.win.Visible = false
U.win.Parent = Gui
sf(U.win, "BackgroundColor3", 1)
corner(U.win, 14)
U.scale = Instance.new("UIScale")
U.scale.Parent = U.win
do
	local glow = Instance.new("Frame")
	glow.Size = UDim2.new(1, 0, 0, 140)
	glow.BorderSizePixel = 0
	glow.Parent = U.win
	acc(glow, "BackgroundColor3")
	local gg = Instance.new("UIGradient")
	gg.Rotation = 90
	gg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 1) })
	gg.Parent = glow

	local s = Instance.new("UIStroke")
	s.Thickness = 1.6
	s.Parent = U.win
	acc(s, "Color")
	U.stroke = s
	local sg = Instance.new("UIGradient")
	sg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(105, 105, 105)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
	})
	sg.Parent = s
	pcall(function()
		TweenService:Create(sg, TweenInfo.new(4.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 }):Play()
	end)
end

local function lbl(parent, text, pos, size, col, font, ts, align)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = pos
	t.Size = size
	t.TextColor3 = col
	t.Font = font
	t.TextSize = ts
	t.TextXAlignment = align or Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = parent
	trl(t, "Text", text)
	return t
end

-- Sidebar
U.side = Instance.new("Frame")
U.side.Size = UDim2.new(0, 70, 1, 0)
U.side.BorderSizePixel = 0
U.side.Parent = U.win
sf(U.side, "BackgroundColor3", 2)
corner(U.side, 14)
do
	local halo = Instance.new("Frame")
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.Position = UDim2.fromOffset(35, 34)
	halo.Size = UDim2.fromOffset(62, 62)
	halo.BackgroundTransparency = 0.84
	halo.BorderSizePixel = 0
	halo.Parent = U.side
	corner(halo, 31)
	acc(halo, "BackgroundColor3")
	pcall(function()
		TweenService:Create(halo, TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.94 }):Play()
	end)
	local lg = logoView(U.side, 60)
	lg.Position = UDim2.fromOffset(5, 4)
	U.tabList = Instance.new("Frame")
	U.tabList.BackgroundTransparency = 1
	U.tabList.Position = UDim2.fromOffset(0, 70)
	U.tabList.Size = UDim2.new(1, 0, 1, -76)
	U.tabList.Parent = U.side
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 3)
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Parent = U.tabList
end

-- Header
U.header = Instance.new("Frame")
U.header.BackgroundTransparency = 1
U.header.Position = UDim2.fromOffset(70, 0)
U.header.Size = UDim2.new(1, -70, 0, 42)
U.header.Parent = U.win
U.title = lbl(U.header, "", UDim2.fromOffset(14, 5), UDim2.new(1, -150, 0, 20), C_TXT, Enum.Font.GothamBlack, 16)
trFn(function() U.title.Text = tr(U.tabName or "") end)
do
	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.fromOffset(14, 25)
	sub.Size = UDim2.new(1, -150, 0, 14)
	sub.Font = Enum.Font.GothamBold
	sub.TextSize = 10
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.Text = BRAND
	sub.Parent = U.header
	acc(sub, "TextColor3")
end

local setLang
local pills = {}
local function updPills()
	for code, b in pairs(pills) do
		local on = (LANG == code)
		b.BackgroundColor3 = on and accentColor or surfC[3]
		b.TextColor3 = on and DARK or C_DIM
	end
end
do
	local defs = { { "en", "English", "EN" }, { "es", "Espanol", "ES" }, { "pt", "Portugues", "PT" } }
	for i, d in ipairs(defs) do
		local b = Instance.new("TextButton")
		b.AnchorPoint = Vector2.new(1, 0)
		b.Position = UDim2.new(1, -44 - (3 - i) * 32, 0, 10)
		b.Size = UDim2.fromOffset(28, 20)
		b.BorderSizePixel = 0
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.Text = d[3]
		b.Parent = U.header
		corner(b, 6)
		pills[d[1]] = b
		track(b.MouseButton1Click:Connect(function() setLang(d[2]) end))
	end
	accFn(function() updPills() end)
	refreshers[#refreshers + 1] = updPills
end

U.closeBtn = Instance.new("TextButton")
U.closeBtn.AnchorPoint = Vector2.new(1, 0)
U.closeBtn.Position = UDim2.new(1, -10, 0, 10)
U.closeBtn.Size = UDim2.fromOffset(26, 20)
U.closeBtn.BorderSizePixel = 0
U.closeBtn.BackgroundColor3 = Color3.fromRGB(150, 45, 52)
U.closeBtn.Text = "X"
U.closeBtn.TextColor3 = Color3.new(1, 1, 1)
U.closeBtn.Font = Enum.Font.GothamBold
U.closeBtn.TextSize = 11
U.closeBtn.Parent = U.header
corner(U.closeBtn, 6)

U.content = Instance.new("Frame")
U.content.BackgroundTransparency = 1
U.content.Position = UDim2.fromOffset(78, 46)
U.content.Size = UDim2.new(1, -86, 1, -54)
U.content.ClipsDescendants = true
U.content.Parent = U.win

-- Grip (drag handle at the bottom of the window)
U.grip = Instance.new("TextButton")
U.grip.AnchorPoint = Vector2.new(0.5, 1)
U.grip.Position = UDim2.new(0.5, 35, 1, 0)
U.grip.Size = UDim2.fromOffset(150, 14)
U.grip.BackgroundTransparency = 1
U.grip.Text = ""
U.grip.AutoButtonColor = false
U.grip.Parent = U.win
do
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.fromScale(0.5, 0.5)
	bar.Size = UDim2.fromOffset(46, 4)
	bar.BackgroundTransparency = 0.35
	bar.BorderSizePixel = 0
	bar.Parent = U.grip
	corner(bar, 2)
	acc(bar, "BackgroundColor3")
end

-- Open / close animation
local function setMenu(open)
	if open == U.open then return end
	U.open = open
	if open then
		local es = U.effScale()
		U.scale.Scale = es
		U.openPos = U.clamp(U.openPos)
		local base = U.openPos
		U.win.Visible = true
		if Config.UI.Anim then
			U.win.Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset - 46)
			U.scale.Scale = es * 0.88
			tw(U.win, 0.42, { Position = base, GroupTransparency = 0 }, Enum.EasingStyle.Back)
			tw(U.scale, 0.42, { Scale = es }, Enum.EasingStyle.Back)
			task.delay(0.16, function()
				if alive and U.open and U.tabName then U.stagger(U.pages[U.tabName]) end
			end)
		else
			U.win.Position, U.win.GroupTransparency = base, 0
		end
	else
		local base = U.openPos
		local es = U.scale.Scale
		if Config.UI.Anim then
			tw(U.win, 0.22, { Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset - 30), GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tw(U.scale, 0.22, { Scale = es * 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.24, function() if not U.open then U.win.Visible = false end end)
		else
			U.win.GroupTransparency = 1
			U.win.Visible = false
		end
	end
end
track(U.closeBtn.MouseButton1Click:Connect(function() setMenu(false) end))

-- Drag the window (header, sidebar or bottom grip). A small threshold keeps taps working.
do
	local pressing, moved, dStart, sPos = false, false, nil, nil
	local function isPtr(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end
	local function begin(i)
		if not isPtr(i) or pressing then return end
		pressing, moved, dStart, sPos = true, false, i.Position, U.win.Position
	end
	track(U.header.InputBegan:Connect(begin))
	track(U.side.InputBegan:Connect(begin))
	track(U.grip.InputBegan:Connect(begin))
	track(UIS.InputChanged:Connect(function(i)
		if not pressing then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = i.Position - dStart
		if not moved then
			if d.Magnitude < 7 then return end
			moved = true
			U.dragging = true
			if Config.UI.Anim then
				tw(U.stroke, 0.12, { Thickness = 3 })
				tw(U.win, 0.12, { GroupTransparency = 0.1 })
			end
		end
		U.win.Position = U.clamp(UDim2.new(0.5, sPos.X.Offset + d.X, 0, sPos.Y.Offset + d.Y))
	end))
	track(UIS.InputEnded:Connect(function(i)
		if not pressing or not isPtr(i) then return end
		pressing = false
		if moved then
			moved = false
			U.dragging = false
			U.openPos = U.win.Position
			Config.UI.PosX, Config.UI.PosY = U.openPos.X.Offset, U.openPos.Y.Offset
			if Config.UI.Anim then
				tw(U.stroke, 0.2, { Thickness = 1.6 })
				tw(U.win, 0.2, { GroupTransparency = 0 })
			else
				U.win.GroupTransparency = 0
			end
		end
	end))
end

-- Tabs
local function selectTab(name)
	U.tabName = name
	for n, pg in pairs(U.pages) do
		local on = (n == name)
		local t = U.tabs[n]
		t.btn.BackgroundColor3 = accentColor
		if Config.UI.Anim and U.open then
			tw(t.btn, 0.18, { BackgroundTransparency = on and 0 or 1, TextColor3 = on and DARK or C_DIM })
		else
			t.btn.BackgroundTransparency = on and 0 or 1
			t.btn.TextColor3 = on and DARK or C_DIM
		end
		if on then
			if not pg.Visible then
				pg.Visible = true
				if Config.UI.Anim then
					pg.Position = UDim2.fromOffset(0, 14)
					tw(pg, 0.24, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
					U.stagger(pg)
				end
			end
		else
			pg.Visible = false
		end
	end
	U.title.Text = tr(name)
end

local function mkCol(xs, xo)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.Size = UDim2.new(0.5, -4, 0, 0)
	f.Position = UDim2.new(xs, xo, 0, 0)
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = f
	return f
end

local function newTab(name)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 27)
	btn.BorderSizePixel = 0
	btn.BackgroundTransparency = 1
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 10
	btn.TextColor3 = C_DIM
	btn.Parent = U.tabList
	trl(btn, "Text", name)
	corner(btn, 8)
	accFn(function(col) if U.tabName == name then btn.BackgroundColor3 = col end end)
	U.tabs[name] = { btn = btn }

	local pg = Instance.new("ScrollingFrame")
	pg.Size = UDim2.fromScale(1, 1)
	pg.BackgroundTransparency = 1
	pg.BorderSizePixel = 0
	pg.ScrollBarThickness = 3
	pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pg.CanvasSize = UDim2.new()
	pg.Visible = false
	pg.Parent = U.content
	local cl, cr = mkCol(0, 0), mkCol(0.5, 4)
	cl.Parent, cr.Parent = pg, pg
	U.pages[name] = pg
	U.cur, U.cols, U.colN = pg, { cl, cr }, { 0, 0 }
	track(btn.MouseButton1Click:Connect(function() selectTab(name) end))
end

-- Controls (cards with rows)
local function Section(text)
	local ci = (U.colN[1] <= U.colN[2]) and 1 or 2
	U.cardCol = ci
	U.colN[ci] = U.colN[ci] + 1.2
	U.order = U.order + 1
	local card = Instance.new("Frame")
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.Size = UDim2.new(1, 0, 0, 0)
	card.BorderSizePixel = 0
	card.LayoutOrder = U.order
	card.Parent = U.cols[ci]
	sf(card, "BackgroundColor3", 2)
	corner(card, 10)
	do
		local cs = Instance.new("UIScale")
		cs.Parent = card
		U.cards[U.cur] = U.cards[U.cur] or {}
		table.insert(U.cards[U.cur], cs)
	end
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 2)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = card
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 6), UDim.new(0, 8)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	pad.Parent = card
	local hd = Instance.new("Frame")
	hd.BackgroundTransparency = 1
	hd.Size = UDim2.new(1, 0, 0, 22)
	hd.LayoutOrder = 0
	hd.Parent = card
	local dot = Instance.new("Frame")
	dot.Position = UDim2.fromOffset(0, 7)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BorderSizePixel = 0
	dot.Parent = hd
	corner(dot, 4)
	acc(dot, "BackgroundColor3")
	local t = lbl(hd, text, UDim2.fromOffset(16, 0), UDim2.new(1, -16, 1, 0), C_TXT, Enum.Font.GothamBold, 12)
	local sep = Instance.new("Frame")
	sep.Position = UDim2.new(0, 0, 1, -1)
	sep.Size = UDim2.new(1, 0, 0, 1)
	sep.BackgroundTransparency = 0.7
	sep.BorderSizePixel = 0
	sep.Parent = hd
	acc(sep, "BackgroundColor3")
	U.card = card
end

local function newRow(h)
	U.order = U.order + 1
	U.colN[U.cardCol] = U.colN[U.cardCol] + h / 26
	local r = Instance.new("Frame")
	r.BackgroundTransparency = 1
	r.Size = UDim2.new(1, 0, 0, h)
	r.LayoutOrder = U.order
	r.Parent = U.card
	return r
end

local function pressFx(b)
	local sc = Instance.new("UIScale")
	sc.Parent = b
	track(b.MouseButton1Down:Connect(function()
		if Config.UI.Anim then tw(sc, 0.06, { Scale = 0.93 }) end
	end))
	local function up()
		if Config.UI.Anim then tw(sc, 0.18, { Scale = 1 }, Enum.EasingStyle.Back) else sc.Scale = 1 end
	end
	track(b.MouseButton1Up:Connect(up))
	track(b.MouseLeave:Connect(up))
end

local function Toggle(text, tbl, key, cb)
	local r = newRow(26)
	lbl(r, text, UDim2.fromOffset(2, 0), UDim2.new(1, -50, 1, 0), C_TXT, Enum.Font.GothamMedium, 12)
	local sw = Instance.new("Frame")
	sw.AnchorPoint = Vector2.new(1, 0.5)
	sw.Position = UDim2.new(1, -2, 0.5, 0)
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
		local col = on and accentColor or surfC[3]
		if animate and Config.UI.Anim then
			tw(sw, 0.16, { BackgroundColor3 = col })
			tw(knob, 0.18, { Position = target }, Enum.EasingStyle.Back)
		else
			sw.BackgroundColor3 = col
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
	local r = newRow(28)
	lbl(r, text, UDim2.fromOffset(2, 0), UDim2.new(1, -96, 1, 0), C_TXT, Enum.Font.GothamMedium, 12)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, 0, 0.5, 0)
	b.Size = UDim2.fromOffset(92, 22)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextTruncate = Enum.TextTruncate.AtEnd
	b.Parent = r
	sf(b, "BackgroundColor3", 3)
	corner(b, 6)
	acc(b, "TextColor3")
	pressFx(b)
	local function refresh() b.Text = tr(tostring(tbl[key])) end
	trFn(refresh)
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
	local r = newRow(38)
	lbl(r, text, UDim2.fromOffset(2, 0), UDim2.new(1, -52, 0, 18), C_TXT, Enum.Font.GothamMedium, 12)
	local valL = Instance.new("TextLabel")
	valL.BackgroundTransparency = 1
	valL.Position = UDim2.new(1, -50, 0, 0)
	valL.Size = UDim2.fromOffset(50, 18)
	valL.Font = Enum.Font.GothamBold
	valL.TextSize = 11
	valL.TextXAlignment = Enum.TextXAlignment.Right
	valL.Parent = r
	acc(valL, "TextColor3")
	local hit = Instance.new("Frame")
	hit.BackgroundTransparency = 1
	hit.Position = UDim2.fromOffset(0, 18)
	hit.Size = UDim2.new(1, 0, 0, 18)
	hit.Parent = r
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0, 0.5)
	bar.Position = UDim2.fromScale(0, 0.5)
	bar.Size = UDim2.new(1, 0, 0, 6)
	bar.BorderSizePixel = 0
	bar.Parent = hit
	sf(bar, "BackgroundColor3", 3)
	corner(bar, 3)
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.Parent = bar
	corner(fill, 3)
	acc(fill, "BackgroundColor3")
	local thumb = Instance.new("Frame")
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Size = UDim2.fromOffset(12, 12)
	thumb.BackgroundColor3 = Color3.new(1, 1, 1)
	thumb.BorderSizePixel = 0
	thumb.ZIndex = 2
	thumb.Parent = bar
	corner(thumb, 6)
	local function refresh()
		local v = tbl[key]
		local rel = math.clamp((v - min) / (max - min), 0, 1)
		valL.Text = tostring(math.floor(v * 1000 + 0.5) / 1000)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		thumb.Position = UDim2.new(rel, 0, 0.5, 0)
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
	local r = newRow(28)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 1, -2)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.Parent = r
	trl(b, "Text", text)
	corner(b, 7)
	if danger then
		b.BackgroundColor3 = Color3.fromRGB(150, 45, 52)
		b.TextColor3 = Color3.new(1, 1, 1)
	else
		sf(b, "BackgroundColor3", 3)
		acc(b, "TextColor3")
	end
	pressFx(b)
	track(b.MouseButton1Click:Connect(cb))
end

local function TextInput(placeholder, btnText, cb)
	local r = newRow(28)
	local tb = Instance.new("TextBox")
	tb.Size = UDim2.new(1, -66, 1, -2)
	tb.BorderSizePixel = 0
	tb.PlaceholderColor3 = C_DIM
	tb.Text = ""
	tb.TextColor3 = C_TXT
	tb.Font = Enum.Font.Gotham
	tb.TextSize = 11
	tb.ClearTextOnFocus = false
	tb.Parent = r
	trl(tb, "PlaceholderText", placeholder)
	sf(tb, "BackgroundColor3", 3)
	corner(tb, 6)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 0)
	b.Position = UDim2.new(1, 0, 0, 0)
	b.Size = UDim2.new(0, 60, 1, -2)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.Parent = r
	trl(b, "Text", btnText)
	sf(b, "BackgroundColor3", 3)
	corner(b, 6)
	acc(b, "TextColor3")
	pressFx(b)
	track(b.MouseButton1Click:Connect(function()
		local t = tb.Text
		tb.Text = ""
		if t ~= "" then cb(t) end
	end))
end

local function Info(getter)
	local r = newRow(18)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(2, 0)
	t.Size = UDim2.new(1, -2, 1, 0)
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 11
	t.TextColor3 = C_DIM
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = r
	U.infos[#U.infos + 1] = function() t.Text = getter() end
end

setLang = function(name)
	Config.UI.Lang = name
	LANG = LANGS[name] or "en"
	applyLang()
	refreshAll()
end

----------------------------------------------------------------------
-- TABS
----------------------------------------------------------------------
local A, S, T, HB, E, Rd, M = Config.Aim, Config.Silent, Config.Trigger, Config.Hitbox, Config.ESP, Config.Radar, Config.Misc
local PARTS = { "Head", "Torso", "HumanoidRootPart", "Auto" }
local LANG_NAMES = { "English", "Espanol", "Portugues" }
local unload

newTab("Aim")
Section("Camera Aimbot")
Toggle("Aimbot", A, "Enabled", function(v)
	if v and (S.Enabled or Config.Magic.Enabled) then
		S.Enabled = false
		Config.Magic.Enabled = false
		refreshAll()
		notify(tr("Other aimbots turned off"))
	end
end)
Cycle("Mode", { "Toggle", "Hold", "Always" }, A, "Mode", function() AS.held, AS.toggled = false, false resetAim() end)
Cycle("Target part", PARTS, A, "Part")
Cycle("Priority", { "Crosshair", "Distance", "Health" }, A, "Priority")
Toggle("Sticky target", A, "Sticky")
Section("FOV")
Slider("FOV radius", 30, 600, 5, A, "FOV")
Toggle("Show FOV", A, "ShowFOV")
Toggle("Filled FOV", A, "FOVFilled")
Cycle("FOV origin", { "Center", "Mouse" }, A, "FOVOrigin")
Cycle("FOV color", COLOR_OPTS, A, "FOVColor")
Section("Smoothing")
Slider("Speed (1 = instant)", 0.05, 1, 0.05, A, "Speed")
Slider("Stabilizer", 0, 1, 0.05, A, "Stabilize")
Slider("Max turn (deg/s)", 0, 1440, 30, A, "MaxTurn")
Slider("Prediction (s)", 0, 0.3, 0.01, A, "Prediction")
Slider("Vertical offset", -2, 2, 0.1, A, "OffsetY")
Section("Filters")
Toggle("Team check", A, "TeamCheck")
Toggle("Friends check", A, "FriendCheck")
Toggle("Wall check", A, "WallCheck")
Toggle("Ignore ForceField", A, "IgnoreFF")
Slider("Max distance", 50, 3000, 50, A, "MaxDist")
Section("Whitelist")
TextInput("Name or display", "Add", function(t)
	WL[t:lower()] = true
	notify(tr("Protected") .. ": " .. t)
end)
Button("Clear whitelist", function() WL = {} notify(tr("Whitelist cleared")) end)

newTab("Silent")
Section("Silent Aim")
Toggle("Silent Aim", S, "Enabled", function(v)
	if v then
		if installHooks() then
			A.Enabled = false
			Config.Magic.Enabled = false
			refreshAll()
			notify(tr("Other aimbots turned off"))
		else
			S.Enabled = false
			refreshAll()
		end
	end
end)
Cycle("Target part", PARTS, S, "Part")
Slider("FOV radius", 30, 600, 5, S, "FOV")
Toggle("Show FOV", S, "ShowFOV")
Cycle("FOV origin", { "Center", "Mouse" }, S, "FOVOrigin")
Cycle("FOV color", COLOR_OPTS, S, "FOVColor")
Slider("Hit chance %", 1, 100, 1, S, "HitChance")
Slider("Prediction (s)", 0, 0.3, 0.01, S, "Prediction")
Section("Methods")
Toggle("Mouse.Hit / Target", S, "Mouse")
Toggle("Raycast", S, "Raycast")
Toggle("FindPartOnRay", S, "FindPart")
Toggle("Camera rays", S, "CamRays")
Section("Filters")
Toggle("Team check", S, "TeamCheck")
Toggle("Friends check", S, "FriendCheck")
Toggle("Wall check", S, "WallCheck")
Toggle("Ignore ForceField", S, "IgnoreFF")
Slider("Max distance", 50, 3000, 50, S, "MaxDist")
Section("Status")
Info(function() return tr("Hooks") .. ": " .. (SS.hooks and "OK" or (SS.err and tr("Error") or tr("Not installed"))) end)
Info(function() return tr("Target") .. ": " .. SS.target end)
Info(function() return tr("Redirected calls") .. ": " .. SS.hits end)
Section("Triggerbot (Tool weapons)")
Toggle("Triggerbot", T, "Enabled")
Slider("Delay (ms)", 0, 500, 10, T, "Delay")
Slider("Range", 50, 2000, 50, T, "MaxDist")
Toggle("Team check", T, "TeamCheck")
Toggle("Friends check", T, "FriendCheck")

newTab("ESP")
Section("General")
Toggle("ESP", E, "Enabled")
Toggle("Team check", E, "TeamCheck")
Toggle("Friends check", E, "FriendCheck")
Cycle("Friends", { "Normal", "Own color" }, E, "Friends")
Slider("Max distance", 100, 5000, 100, E, "MaxDist")
Toggle("Only visible", E, "OnlyVisible")
Cycle("Color mode", { "Visible/Hidden", "Team", "Health", "Rainbow", "Distance", "Fixed" }, E, "ColorMode")
Slider("Text size", 9, 20, 1, E, "TextSize")
Slider("Thickness", 1, 4, 1, E, "Thickness")
Section("Box")
Cycle("Box type", { "None", "2D", "Corners", "3D" }, E, "BoxType")
Toggle("Filled box", E, "BoxFill")
Slider("Fill opacity", 0.05, 0.8, 0.05, E, "FillAlpha")
Section("Info")
Toggle("Name", E, "Name")
Cycle("Name type", { "Display", "Username" }, E, "NameType")
Toggle("Distance", E, "Distance")
Toggle("Health bar", E, "Health")
Cycle("Health position", { "Left", "Bottom" }, E, "HealthPos")
Toggle("Health number", E, "HealthText")
Toggle("Held tool", E, "Tool")
Section("Extras")
Toggle("Tracers", E, "Tracer")
Cycle("Tracer origin", { "Bottom", "Center", "Top", "Mouse" }, E, "TracerFrom")
Toggle("Skeleton", E, "Skeleton")
Toggle("Head dot", E, "HeadDot")
Toggle("Look line", E, "LookLine")
Toggle("Off-screen arrows", E, "Arrows")
Section("Chams")
Toggle("Chams", E, "Chams")
Cycle("Chams style", { "Fill", "Outline" }, E, "ChamsStyle")
Toggle("Through walls", E, "ChamsThrough")
Slider("Fill transparency", 0, 1, 0.05, E, "ChamsFill")
Section("Colors")
Cycle("Enemy color", PALNAMES, E, "EnemyColor")
Cycle("Visible color", PALNAMES, E, "VisibleColor")
Cycle("Friend color", PALNAMES, E, "FriendColor")
Section("Radar")
Toggle("Radar", Rd, "Enabled")
Slider("Radar size", 80, 240, 10, Rd, "Size")
Slider("Radar range", 30, 600, 10, Rd, "Range")

newTab("Hitbox")
Section("Hitbox (client side)")
Toggle("Hitbox", HB, "Enabled", function(v) if not v then restoreAllHB() end end)
Cycle("Hitbox part", { "HumanoidRootPart", "Head", "Torso", "All" }, HB, "Part", function() restoreAllHB() end)
Slider("Size", 2, 30, 1, HB, "Size")
Slider("Transparency", 0, 1, 0.05, HB, "Transparency")
Toggle("Team check", HB, "TeamCheck", function() restoreAllHB() end)
Toggle("Friends check", HB, "FriendCheck", function() restoreAllHB() end)
Info(function() return tr("Server-checked games ignore client hitbox sizes. Use Magic bullets (Radius) there.") end)

do
	local MG, X = Config.Magic, Config.Exploit
	newTab("Exploit")
	Section("Magic Bullets")
	Toggle("Magic bullets", MG, "Enabled", function(v)
		if v then
			if installHooks() then
				A.Enabled, S.Enabled = false, false
				refreshAll()
				notify(tr("Other aimbots turned off"))
			else
				MG.Enabled = false
				refreshAll()
			end
		end
	end)
	Cycle("Mode", { "Radius", "FOV" }, MG, "Mode")
	Cycle("Target part", PARTS, MG, "Part")
	Slider("Hitbox radius", 2, 80, 1, MG, "Radius")
	Slider("FOV radius", 30, 600, 5, MG, "FOV")
	Slider("Hit chance %", 1, 100, 1, MG, "HitChance")
	Slider("Range multiplier", 1, 10, 0.5, MG, "Range")
	Toggle("Through walls", MG, "Wallbang")
	Toggle("Mouse.Hit / Target", MG, "Mouse")
	Toggle("Team check", MG, "TeamCheck")
	Toggle("Friends check", MG, "FriendCheck")
	Slider("Max distance", 100, 5000, 100, MG, "MaxDist")
	Info(function()
		return tr("Hooks") .. ": " .. (SS.hooks and "OK" or tr("Not installed")) .. DOT .. tr("Targets in range") .. ": " .. EX.nTargets
			.. DOT .. tr("Redirected calls") .. ": " .. EX.hits
	end)

	Section("Gun Mods")
	Toggle("Gun mods", X, "GunMods")
	Toggle("No recoil", X, "NoRecoil")
	Toggle("No spread", X, "NoSpread")
	Toggle("Faster fire rate", X, "FastFire")
	Toggle("Infinite ammo", X, "InfAmmo")
	Toggle("Fast reload", X, "FastReload")
	Toggle("Longer range", X, "LongRange")
	Toggle("More damage", X, "DamageUp")
	Toggle("Force automatic", X, "AutoGun")
	Slider("Fire rate x", 1, 10, 0.5, X, "RateMult")
	Slider("Range x", 1, 10, 0.5, X, "RangeMult")
	Slider("Damage x", 1, 10, 0.5, X, "DamageMult")
	Button("Re-scan weapon", function() EX.lastMods, EX.lastBackpack = 0, 0 end)
	Info(function() return tr("Modified fields") .. ": " .. EX.modCount end)

	Section("Rapid Fire")
	Toggle("Rapid fire", X, "Rapid")
	Cycle("Fire mode", { "Hold", "Always" }, X, "RapidMode")
	Slider("Shots per second", 1, 60, 1, X, "RapidRate")
	Toggle("Weapon reach", X, "Reach")
	Slider("Reach size", 4, 40, 1, X, "ReachSize")

	Section("Movement")
	Toggle("Noclip", X, "Noclip")
	Toggle("Speed hack", X, "Speed")
	Slider("Speed value", 16, 200, 2, X, "SpeedValue")
	Toggle("Jump power", X, "Jump")
	Slider("Jump value", 50, 300, 5, X, "JumpValue")
	Toggle("Infinite jump", X, "InfJump")
	Toggle("Fly", X, "Fly")
	Slider("Fly speed", 10, 250, 5, X, "FlySpeed")

	Section("Teleport")
	Cycle("Teleport position", { "Behind", "Front", "On top", "Inside" }, X, "TpPos")
	Button("Teleport to nearest enemy", function()
		local _, r = EX.nearest()
		notify(tr(EX.tpTo(r) and "Teleported" or "No target"))
	end)
	Toggle("Follow nearest enemy", X, "TpFollow")
	Toggle("Tap to teleport", X, "ClickTP")
	TextInput("Player name", "Go", function(t)
		local p = EX.findPlayer(t)
		local ch, _, r = nil, nil, nil
		if p then ch, _, r = getChar(p) end
		if ch and EX.tpTo(r) then notify(tr("Teleported") .. DOT .. p.DisplayName) else notify(tr("Player not found"), RED) end
	end)
	Button("Save position", function()
		local _, _, hrp = EX.me()
		if hrp then
			EX.saved = hrp.CFrame
			notify(tr("Position saved"))
		end
	end)
	Button("Go to saved position", function()
		local _, _, hrp = EX.me()
		if hrp and EX.saved then
			hrp.CFrame = EX.saved
			notify(tr("Teleported"))
		else
			notify(tr("No saved position"), RED)
		end
	end)

	Section("Kill Tools")
	Toggle("Fling nearest enemy", X, "Fling")
	Toggle("Capture remotes", X, "Capture", function(v) if v then installHooks() end end)
	Info(function()
		local e = EX.capList[EX.capIdx]
		if not e then return tr("No remote captured") end
		return tr("Remote") .. ": " .. e.name .. " (" .. e.args.n .. ")  " .. EX.capIdx .. "/" .. #EX.capList
	end)
	Button("Next remote", function()
		if #EX.capList > 0 then EX.capIdx = EX.capIdx % #EX.capList + 1 end
	end)
	Button("Replay on nearest enemy", function()
		local e = EX.capList[EX.capIdx]
		local p = EX.nearest()
		if e and p and EX.replay(e, p) then notify(tr("Replayed")) else notify(tr("Shoot an enemy once to capture a remote"), RED) end
	end)
	Button("Replay on all enemies", function()
		local e = EX.capList[EX.capIdx]
		if e then notify(tr("Replayed") .. DOT .. EX.replayAll(e)) else notify(tr("Shoot an enemy once to capture a remote"), RED) end
	end)
	Toggle("Loop replay", X, "LoopKill")
	Slider("Replay delay (s)", 0.1, 3, 0.1, X, "ReplayDelay")
	Toggle("Team check", X, "TeamCheck")
	Toggle("Friends check", X, "FriendCheck")

	Section("World")
	Toggle("Fullbright", X, "Fullbright")
	Toggle("Anti-AFK", X, "AntiAFK")
end

newTab("Extras")
Section("Screen")
Toggle("Camera FOV", M, "CamFOV")
Slider("Camera FOV value", 40, 120, 1, M, "CamFOVValue")
Toggle("Crosshair", M, "Crosshair")
Cycle("Crosshair color", COLOR_OPTS, M, "CrossColor")
Toggle("Target info", M, "TargetHUD")
Toggle("Watermark + FPS", M, "Watermark")

do
	local F = Config.FPS
	local function changed()
		F.Preset = "Custom"
		refreshAll()
		FPSB.apply()
	end
	newTab("FPS")
	Section("FPS Booster")
	Toggle("Enable booster", F, "Enabled", function(on)
		FPSB.apply()
		notify(tr(on and "FPS Booster on" or "FPS Booster off"))
	end)
	Cycle("Preset", { "Light", "Medium", "Max", "Custom" }, F, "Preset", function(name)
		FPSB.preset(name)
		refreshAll()
		FPSB.apply()
		if Config.FPS.Enabled then notify(tr("FPS Booster on") .. DOT .. tr(name)) end
	end)
	Toggle("Half-rate ESP", F, "LightESP")
	Info(function() return tr("Objects optimized") .. ": " .. FPSB.count end)
	Section("Options")
	Toggle("Lower graphics quality", F, "Quality", changed)
	Toggle("Disable shadows", F, "Shadows", changed)
	Toggle("Disable post effects", F, "Effects", changed)
	Toggle("Disable particles and trails", F, "Particles", changed)
	Toggle("Disable lights", F, "Lights", changed)
	Toggle("Smooth materials", F, "Materials", changed)
	Toggle("Hide decals", F, "Textures", changed)
	Toggle("Terrain and water", F, "Terrain", changed)
	Toggle("Unlock FPS cap", F, "Uncap", changed)
end

newTab("Config")
Section("Appearance")
Cycle("Theme", THEME_ORDER, Config.UI, "Theme", function(n) applyAccent(themeColor(n)) end)
Cycle("Menu background", SURF_ORDER, Config.UI, "Surface", function(n) applySurface(n) refreshAll() end)
Cycle("Language", LANG_NAMES, Config.UI, "Lang", function(n) setLang(n) end)
Slider("UI scale", 0.6, 1.4, 0.05, Config.UI, "Scale", function() if U.open then U.scale.Scale = U.effScale() end end)
Toggle("Animations", Config.UI, "Anim")
Toggle("Quick aim button", Config.UI, "QuickButton")
Toggle("Move buttons", U, "moveMode")
Button("Reset menu position", function()
	Config.UI.PosX, Config.UI.PosY = 0, 84
	U.openPos = U.clamp(UDim2.new(0.5, 0, 0, 84))
	if U.open then
		if Config.UI.Anim then tw(U.win, 0.35, { Position = U.openPos }, Enum.EasingStyle.Back) else U.win.Position = U.openPos end
	end
	notify(tr("Menu position reset"))
end)
Section("Config")
Button("Save config", saveConfig)
Button("Load config", function() if U.loadConfig then U.loadConfig() end end)
Section("System")
Button("Unload script (panic)", function() unload() end, true)
Info(function() return BRAND .. DOT .. "discord.gg/tpdsgc" end)

selectTab("Aim")
U.scale.Scale = U.effScale()

----------------------------------------------------------------------
-- TOP PILL (opens the menu) AND QUICK AIM BUTTON
----------------------------------------------------------------------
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

U.pill = Instance.new("TextButton")
U.pill.AnchorPoint = Vector2.new(0.5, 0)
U.pill.Size = UDim2.fromOffset(168, 28)
U.pill.Position = UDim2.new(0.5, 0, 0, 46)
U.pill.BackgroundTransparency = 0.08
U.pill.BorderSizePixel = 0
U.pill.Text = ""
U.pill.AutoButtonColor = false
U.pill.ZIndex = 11
U.pill.Visible = false
U.pill.Parent = Gui
sf(U.pill, "BackgroundColor3", 1)
corner(U.pill, 14)
do
	local st = Instance.new("UIStroke")
	st.Thickness = 1.5
	st.Parent = U.pill
	acc(st, "Color")
	pcall(function()
		TweenService:Create(st, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.7 }):Play()
	end)
	local lg = logoView(U.pill, 26)
	lg.Position = UDim2.fromOffset(3, 1)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(32, 0)
	t.Size = UDim2.new(1, -52, 1, 0)
	t.Font = Enum.Font.GothamBlack
	t.TextSize = 11
	t.Text = BRAND
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = U.pill
	acc(t, "TextColor3")
	U.chev = Instance.new("TextLabel")
	U.chev.BackgroundTransparency = 1
	U.chev.AnchorPoint = Vector2.new(0.5, 0.5)
	U.chev.Position = UDim2.new(1, -16, 0.5, 0)
	U.chev.Size = UDim2.fromOffset(16, 16)
	U.chev.Font = Enum.Font.GothamBold
	U.chev.TextSize = 12
	U.chev.Text = "v"
	U.chev.Parent = U.pill
	acc(U.chev, "TextColor3")
end
bindBtn(U.pill, function()
	setMenu(not U.open)
	tw(U.chev, 0.2, { Rotation = U.open and 180 or 0 })
end, nil)
U.closeBtn.MouseButton1Click:Connect(function() tw(U.chev, 0.2, { Rotation = 0 }) end)

U.qb = Instance.new("TextButton")
U.qb.AnchorPoint = Vector2.new(1, 0.5)
U.qb.Size = UDim2.fromOffset(46, 46)
U.qb.Position = UDim2.new(1, -24, 0.5, 0)
U.qb.BackgroundTransparency = 0.45
U.qb.BorderSizePixel = 0
U.qb.Text = ""
U.qb.AutoButtonColor = false
U.qb.ZIndex = 11
U.qb.Visible = false
U.qb.Parent = Gui
sf(U.qb, "BackgroundColor3", 1)
corner(U.qb, 23)
do
	U.qbStroke = Instance.new("UIStroke")
	U.qbStroke.Thickness = 2
	U.qbStroke.Parent = U.qb
	U.qbDot = Instance.new("Frame")
	U.qbDot.AnchorPoint = Vector2.new(0.5, 0.5)
	U.qbDot.Position = UDim2.fromScale(0.5, 0.5)
	U.qbDot.Size = UDim2.fromOffset(14, 14)
	U.qbDot.BorderSizePixel = 0
	U.qbDot.Parent = U.qb
	corner(U.qbDot, 7)
end
bindBtn(U.qb, function() pressAim(true) end, function() pressAim(false) end)

track(UIS.InputBegan:Connect(function(i, gp)
	if i.UserInputType == Enum.UserInputType.MouseButton2 then
		pressAim(true)
	elseif not gp and i.KeyCode == Enum.KeyCode.RightShift then
		setMenu(not U.open)
	elseif not gp and i.KeyCode == Enum.KeyCode.End then
		unload()
	end
end))
track(UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton2 then pressAim(false) end
end))

----------------------------------------------------------------------
-- LOAD CONFIG (needs the UI to exist)
----------------------------------------------------------------------
U.loadConfig = function()
	if not (readfile and isfile) then return notify(tr("Your executor has no readfile"), RED) end
	if not isfile(CFG_FILE) then return notify(tr("No saved config"), RED) end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CFG_FILE)) end)
	if not ok or type(data) ~= "table" then return notify(tr("Config is corrupted"), RED) end
	if type(data.WL) == "table" then
		WL = {}
		for _, n in ipairs(data.WL) do WL[tostring(n)] = true end
		data.WL = nil
	end
	merge(Config, data)
	local XL = Config.Exploit
	XL.Fling, XL.Fly, XL.TpFollow, XL.LoopKill = false, false, false, false
	if Config.Aim.Enabled and (Config.Silent.Enabled or Config.Magic.Enabled) then
		Config.Silent.Enabled, Config.Magic.Enabled = false, false
	end
	if Config.Silent.Enabled and Config.Magic.Enabled then Config.Magic.Enabled = false end
	applyAccent(themeColor(Config.UI.Theme))
	applySurface(Config.UI.Surface)
	LANG = LANGS[Config.UI.Lang] or "en"
	applyLang()
	refreshAll()
	if U.open then U.scale.Scale = U.effScale() end
	if Config.Silent.Enabled or Config.Magic.Enabled or XL.Capture then installHooks() end
	FPSB.apply()
	notify(tr("Config loaded"))
end

----------------------------------------------------------------------
-- MAIN LOOP
----------------------------------------------------------------------
local bindName = "TPD_" .. rname()
local lastRb, lastInfo = 0, 0
RunService:BindToRenderStep(bindName, Enum.RenderPriority.Last.Value, function(dt)
	if not alive then return end
	local c = cam()
	if not c then return end
	local center = getCenter(Config.Aim.FOVOrigin, c)
	safe("aimbot", aimStep, dt, c, center)
	safe("silent", silentUpdate, c)
	safe("magic", EX.update, c)
	safe("trigger", triggerStep, c)
	U.frameN = U.frameN + 1
	if not (Config.FPS.Enabled and Config.FPS.LightESP and U.frameN % 2 == 0) then
		safe("esp", espStep, c)
		safe("radar", radarStep, c)
	end
	safe("hud", hudStep, dt, c, center)

	local now = os.clock()
	local on = isAimActive()
	U.qb.Visible = U.pill.Visible and Config.UI.QuickButton and Config.Aim.Enabled and Config.Aim.Mode ~= "Always"
	U.qbStroke.Color = on and Color3.fromRGB(80, 255, 120) or accentColor
	U.qbDot.BackgroundColor3 = on and Color3.fromRGB(80, 255, 120) or accentColor
	U.qbDot.BackgroundTransparency = on and 0 or 0.65
	if Config.UI.Theme == "Rainbow" and now - lastRb > 0.07 then
		lastRb = now
		applyAccent(themeColor("Rainbow"))
	end
	if U.open and now - lastInfo > 0.25 then
		lastInfo = now
		for _, fn in ipairs(U.infos) do pcall(fn) end
	end
end)
track(RunService.Heartbeat:Connect(function(dt)
	if not alive then return end
	safe("hitbox", hitboxStep)
	EX.step(dt)
end))

----------------------------------------------------------------------
-- UNLOAD
----------------------------------------------------------------------
unload = function()
	if not alive then return end
	alive = false
	pcall(FPSB.restore)
	pcall(EX.cleanup)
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
-- SPLASH + START
----------------------------------------------------------------------
local function runSplash()
	local rnd = Random.new()
	local sp = Instance.new("Frame")
	sp.Size = UDim2.fromScale(1, 1)
	sp.BackgroundColor3 = Color3.new(1, 1, 1)
	sp.BorderSizePixel = 0
	sp.Active = true
	sp.ZIndex = 50
	sp.Parent = Gui
	local bg = Instance.new("UIGradient")
	bg.Rotation = 90
	bg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 34, 92)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(6, 13, 38)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 6, 18)),
	})
	bg.Parent = sp

	-- rising sparkles
	for i = 1, 18 do
		local d = Instance.new("Frame")
		local sz = rnd:NextInteger(2, 5)
		local x = rnd:NextNumber(0.03, 0.97)
		d.Size = UDim2.fromOffset(sz, sz)
		d.Position = UDim2.new(x, 0, 1.05, 0)
		d.BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(255, 205, 90) or Color3.fromRGB(125, 195, 255)
		d.BackgroundTransparency = 0.15
		d.BorderSizePixel = 0
		d.ZIndex = 51
		d.Parent = sp
		corner(d, 3)
		pcall(function()
			TweenService:Create(d, TweenInfo.new(rnd:NextNumber(2.6, 4.8), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, rnd:NextNumber(0, 2)),
				{ Position = UDim2.new(x, 0, -0.05, 0), BackgroundTransparency = 1 }):Play()
		end)
	end

	-- expanding ring + breathing glow behind the logo
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.new(0.5, 0, 0.5, -64)
	ring.Size = UDim2.fromOffset(160, 160)
	ring.BackgroundTransparency = 1
	ring.ZIndex = 52
	ring.Parent = sp
	corner(ring, 9999)
	local rs = Instance.new("UIStroke")
	rs.Thickness = 3
	rs.Parent = ring
	acc(rs, "Color")
	pcall(function()
		TweenService:Create(ring, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1), { Size = UDim2.fromOffset(280, 280) }):Play()
		TweenService:Create(rs, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1), { Transparency = 1 }):Play()
	end)
	local glow = Instance.new("Frame")
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.new(0.5, 0, 0.5, -64)
	glow.Size = UDim2.fromOffset(190, 190)
	glow.BackgroundTransparency = 0.82
	glow.BorderSizePixel = 0
	glow.ZIndex = 52
	glow.Parent = sp
	corner(glow, 9999)
	acc(glow, "BackgroundColor3")
	pcall(function()
		TweenService:Create(glow, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Size = UDim2.fromOffset(235, 235), BackgroundTransparency = 0.93 }):Play()
	end)

	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.new(0.5, 0, 0.5, -64)
	holder.Size = UDim2.fromOffset(170, 170)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 53
	holder.Parent = sp
	local hs = Instance.new("UIScale")
	hs.Scale = 0.3
	hs.Parent = holder
	logoView(holder, 170)
	tw(hs, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)

	-- shimmering title
	local title = lbl(sp, "", UDim2.new(0.5, -220, 0.5, 38), UDim2.fromOffset(440, 32), Color3.new(1, 1, 1), Enum.Font.GothamBlack, 26, Enum.TextXAlignment.Center)
	title.Text = ""
	title.ZIndex = 53
	local tg = Instance.new("UIGradient")
	tg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(85, 155, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(85, 155, 255)),
	})
	tg.Offset = Vector2.new(-1, 0)
	tg.Parent = title
	pcall(function()
		TweenService:Create(tg, TweenInfo.new(1.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Offset = Vector2.new(1, 0) }):Play()
	end)

	local barBg = Instance.new("Frame")
	barBg.AnchorPoint = Vector2.new(0.5, 0)
	barBg.Position = UDim2.new(0.5, 0, 0.5, 86)
	barBg.Size = UDim2.fromOffset(260, 6)
	barBg.BorderSizePixel = 0
	barBg.ZIndex = 53
	barBg.Parent = sp
	sf(barBg, "BackgroundColor3", 3)
	corner(barBg, 3)
	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 54
	barFill.Parent = barBg
	corner(barFill, 3)
	acc(barFill, "BackgroundColor3")
	local pct = lbl(sp, "", UDim2.new(0.5, 138, 0.5, 80), UDim2.fromOffset(46, 18), C_DIM, Enum.Font.GothamBold, 10)
	pct.Text = "0%"
	pct.ZIndex = 53
	local status = lbl(sp, "", UDim2.new(0.5, -200, 0.5, 100), UDim2.fromOffset(400, 16), C_DIM, Enum.Font.Gotham, 11, Enum.TextXAlignment.Center)
	status.ZIndex = 53

	task.wait(0.4)
	for i = 1, utf8.len(BRAND) do
		title.Text = BRAND:sub(1, (utf8.offset(BRAND, i + 1) or (#BRAND + 1)) - 1)
		task.wait(0.04)
	end
	local steps = {
		{ "Loading core", 0.25 }, { "Camera aimbot", 0.5 }, { "Silent aim + hooks", 0.72 },
		{ "ESP and radar", 0.9 }, { "Ready", 1 },
	}
	for _, st in ipairs(steps) do
		if not alive then return end
		trl(status, "Text", st[1])
		pct.Text = math.floor(st[2] * 100) .. "%"
		tw(barFill, 0.3, { Size = UDim2.fromScale(st[2], 1) }, Enum.EasingStyle.Quad)
		task.wait(0.34)
	end
	task.wait(0.25)
	-- the splash slides up while the menu drops in from the top
	tw(sp, 0.55, { Position = UDim2.new(0, 0, -1, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
	task.delay(0.9, function() pcall(function() sp:Destroy() end) end)
	task.wait(0.4)
end

task.spawn(function()
	pcall(runSplash)
	if not alive then return end
	U.pill.Visible = true
	setMenu(true)
	tw(U.chev, 0.2, { Rotation = 180 })
	notify(tr("Welcome to") .. " " .. BRAND)
end)
