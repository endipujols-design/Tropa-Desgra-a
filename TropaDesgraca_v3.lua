--[[
	TROPA DESGRACA v3  |  Camera Aimbot + Silent Aim + ESP + Hitbox  |  Roblox (Delta mobile/PC)
	Blue Tropa Desgraca theme, animated top menu, EN/ES/PT, exclusive aim modes, frame-based ESP.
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
	ESP = {
		Enabled = true, TeamCheck = true, Friends = "Hide", MaxDist = 2000,
		ColorMode = "Visible/Hidden", OnlyVisible = false, TextSize = 13, Thickness = 1,
		BoxType = "2D", BoxFill = false, FillAlpha = 0.25,
		Name = true, NameType = "Display", Distance = true, Health = true, HealthPos = "Left", HealthText = false, Tool = false,
		Tracer = false, TracerFrom = "Bottom", Skeleton = false, HeadDot = false, LookLine = false, Arrows = false,
		Chams = false, ChamsStyle = "Fill", ChamsFill = 0.5, ChamsThrough = true,
		EnemyColor = "Red", VisibleColor = "Green", FriendColor = "Cyan",
	},
	Radar = { Enabled = false, Size = 130, Range = 150 },
	Misc = { CamFOV = false, CamFOVValue = 90, Crosshair = false, CrossColor = "Theme", TargetHUD = true, Watermark = true },
	UI = { Theme = "Tropa", Surface = "Navy", Lang = "English", Scale = 1, QuickButton = true, Anim = true },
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
/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC
0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCj/wAARCAEA
AQADASIAAhEBAxEB/8QAHAAAAAcBAQAAAAAAAAAAAAAAAQIDBAUGBwAI/8QAPxAAAgEDAwMCBQIEAwYFBQAAAQIDAAQRBRIhBjFBE1EHImFxgR
QjMkKRoRWxwRYkM3LR8AhDUlPhYmOCkvH/xAAbAQACAwEBAQAAAAAAAAAAAAACAwEEBQAGB//EAC4RAAIDAAICAQQABQMFAAAAAAECAAMRBCES
MUEFEyJRBjJhcZEUI9EVQlKBof/aAAwDAQACEQMRAD8AyH0GWQrIGVlOCCPNAYjuC8kn6VaetJLddVefTsFXXcxHYN9KrVtdOk2/0kYjtmvZPy
kUf1nn1pJaO40htI99wQZPA9qZXM5uXDHhR2FOmt21G5U7VVj4zxUnrfS95p1il6IwbYj5tvJX7/SqVFytbth7lq2thXiSut2xQLwOaDknFPLa
yZvml+Va0bb0qGsZRrqew9CNtgMLNzx5q5fCXRZdW16L5CYlYE1V2ha6nW2twSCQOK2TS7+z+HPSJnGx9ZuUxBF5H/1H6CvOci1rmOfM2aa1Qd
/EhvjlrFm+qf4Pb/NJahVYjsp7kVlh7U/CS6hfSXF0/qTSuXZye5J5o+o2a2+QCDjjjsa3uDxfsIAfcy+Xd91iRI0KCaXHahghaQ/KKPLE0Z+Y
VoASn6iZrl4IoM0YDiiyds6eTcmDTcEeaVIBNAUANCZ3Z7nIBihIzQgcdq7BogJBJheK4UfHFBXZIwzsgV24V2KDAqMk9zjzQEcUPYV3iukdy4
9B66NJvEMgzC/yuP8AWtltBDcRCZMMGGR9a80LKY+xrUfhj1SzqNOvHGc4iJ8/Sqt6f9wj623oy8yxlXOw4PtVV6rgXZv49bHA96u8kYc545rM
fieZ7W6DI5VHjGMfQ/8AzVa2zxXR7jkrBbDIbT3lcTi4VRtU9qt3Q+m3HUdi9rbzpG1vkor9mPtWf6ROTYTyGTccYPNSljqE+j2lreWN00c7Nk
oPaqBZidB7l0KueJHUt88NxZXTWs6GO5ibDL7U86h0KfVtJhuApaROPtURDr0+tXkN1d49UDaxHmr7ba3bw6S6PtxtrWDvZSrFe553kKOPaVT1
MC1q4SQlY8BR7VXprlIRnI+lE1fUBloIFI2nDMe5oujwRagvoykBge9Yh3NnpAdOQLbWJEnDLnCnPFbvoHW+iydENbajALu6dSixKOcEY5PgVk
9t0lGhLNIwU9+fFOpZoNPQW9ooLHyKrWqG9R1bFfcJ+ktrMvI2NxJKg+B7U0d5b19seQvuKFoy/wC7dPgHsPJpKW5Zl2RAxR+QDyadXTZyGyLe
1KhsdwXUelyhrcLLcDyewprfXl1qF01xeytLKeMt4HsKQVQORRg2e4rb4309KvyPZmddzGfoRWGVoxkE1007S9yTSdAKvEZKu9dyQ0uVInBYA8
5we1G1GRZW+UD8UyQEChJOKJRIJ0ZCFT4oQMChBzQmjg4IkwOaDBzR8V23mgI7kj1B4xXVwrqMCBsDFARRsGursk7C7aDaaPXEYFRO9wgxik3P
tSlJn+KhMnIlS9nNJbXCTRsVZTkEUmVwaNgnAoCNhLN56F6gh1vTwHcC6j4dT5+tP+qunbbXbAw3HDAEq691NYj01qU2lX8dxbvhgfmXwRWzaf
1rpFzbLvuUjkK/MreDVK+k/EspZ3symDpRtM6ggsJ7gmOWT5mHAKfaoi8069GsXskcUxs1kZYjg4254q79catY3Wp2lzYXCO65V/HB80PR/Vdt
pWpXNhq9m1xpzN+4GG5Qp7NWY3nWfUvKVsHuMNAhkjiXcMH2pXqa/e3tCqsQT9atHUFrpFrLHcaFP6lrIN20tnaKzPq3UFnuiiHO3vWzxb0er8
Jj8qhhb+UgeubdZOrr70ECh5N2BxjIyaX0q0tbS3LuMzH+b2+1OeoSL7qW81CFT+/KzKuOACeBTrT9KeUepKTgc4xWCqM4CrNssqEsY2NxPJGc
zlIR/M3emIufTcmIFj4ZqHUHLXDKDlFOAKSWr1HA+Xla3lf+MMS7tvkYsx80IFCMYoTgYrWrRUGLKDszHSYGTmjgCiDk0cDFNiwJx70GKEnmhQ
Z5qCe4XudtbjDUZeeDXEDORRvFHAzudj6VxrhXEVxkiFxQjtXUIPOKESTOoGAzxQk0YISBgUwQDC8YoMZriMGu3DFCepI7gEcUQmhyDQdqEmSI
GDmlltiRmiqpyDin8dyI1APjtQmGBI6WIr4olOrmUOSRTQ964CC39IYMR2OKFMs2fJoApPalEBjILcVxnAR7/h0jQ7+SMUi896YJIbaQByoRwT
jKDx9ako9X2WZhP8J5wKr15J6kpI881W5FYsXJYqfwbZa9IW+g0G8vGhk/RR/IZiPlBPiqsbO6aI3MkMwhY8SFCFP5q8fDzq9dCBg1aBLvTLsG
OeFsEMPB+4q2dT9bK2jrZ20FqdFb9slx8x9s1kpyHocr4zRalLVDEyNuen9KWINZEtIPd92ah9addO06TjDsMCqdbard2v8Aw7llHtRLm/luiW
uJGkPgk9q1qlSodTKsL2HuMmJ3c980tBFJPMscKl3Y7QAMkmkWO5sirv8ADLTRc6i07gZjwqE+CfNK5XKHGpa5viO49BusFYhLroDWrTR/8QKQ
yomPUiR8umTgZFVzULO5sZzBeQSQTDuki4Irf9XvLa00PVoQWAe2CZB5DAg5H14qu9dTN1HNZXwiglaSzi9SJhyW55H4xXlaf4petsvUH+027P
oyMuVnJjIBFG796st1oQct6Qe3k/8Aal7H7GoS8srizk2zxOv1xx/WvUcP6pxuaP8Aabv9fMxuRwbeP/MOv3GpFGjHFFJGcClFGBV5e+5W9QcU
NBgmhxTNgkTsUQk5o+cA0kMk1BM4CHFGC+aITyKUU81AMLJwU57U4WYLGRxRWZdnH8X3pnlixz2oi2QQMMPIxZuDxQYoOxoQCfFASTCGQNvtQh
TSnGKLg1InGOYGQY3DPFIXBy+R2ovIpa2g9dwvfNTIManNEPerf/s1ILT1doxjNVq9gMEm0+K6D7icD7W5FHunErAAAEnxTUtgZpNXcSBj2BzQ
E5DzRkm7XR5LiHcM/wBKi7+zNu5D9xVr0XXFs7Z1Vsb12n6iq3rt2LmZiKWzbCzBIyNlWVfUBKZ5FXT4eyadc6rJp+tlZNNn/b3P3Qn+Fx9jiq
OBnvTm2uDbOWCBiUKjPjPmqd9P3ASI+m3xONEJT296IGxRXbcxrhxTiYoxxGcqDVx6J1VbIsnqIhJz8xx4qnRkBAaOh5+U0nm8Qcyg1E5H8XkH
jWB82WfrTqa4mu47OJ5BF3kYgru9/wAe1AOrxKyiZdqqAq7f5QBioX9UXTZOFmXsN/JA+h7im8llazf8N2ib2bkH814+/wCg3Uj+Xy/qP+Jv1f
Ua3Og5/QzSun9c/VMFZormPH8Mnepm+tNJvbGZZRJa/KW2tyuQPFZJb2U9piSCVWPf9tqlJeqLqC0a0nYyNIu3BGSorHThuLR9s4RL7XKU/L1I
2eFY5v2yGRvmX7e1dnik0YsNzDBPOPauBzX1LiszVKX9zxnICrYQnqH3UIPFEo44FWNicMI7dxRM4NFkY5OKJub3oCZIEVzXBseaS3H3o65J5r
tnZDFj3NKQjcR7UAQEc0b+EcGpA2R6i8ip3XikqDPFDUzjAJ5oN1DxQYANTOnZp1p8winVvAprkUdGWu2dkvx6nUaV+nZhtHOPGcd6oOqXYmnc
r2zTeZ2JI8UiOTSy/wCpKrkK3J712GpTYO9CSBig7MLMiLFgKTJJ70q5zTeTg1DDJAMMud2ccUZq5eFoGNQPUlo3U/MTRi2fvSIbax9s0dTk5q
uTGj1F4SGBWlM7OKQU7TkU4UiTmn1v8GLZf1BVh3pZWAHvTYKQckcUpvGPlzTSQIABiqs5f5cini2EjxGXDEZALY/1plby7DlgDUhHqBMZC8L7
ZpOAtuRoYhc2NnTYxFAtc8gkctwM1ykEHBBP3qxsVm+oagdsLQqsjEBEYk8YA5pb/Db4sA1ncjPbMTf9KEsJIB2MFOSa5QWPFSEml3iZ3Wk4wM
52Eimu3AoRh9GEQR7hQnPNK+Ke6ZpV9qTEWVs8uPI4A/J4qwx/D/WJYN8bWbPt3eksw3/bFQ11dZxmyEtTsOhKkK4kfSnus6NqOjTiHUrZoGYZ
UnkMPcEcGpjSeh9Y1K2Wa0Fu6N/6pNpHGalr0VfIsMgrWxbxyVrIrgavUPwp6tlTfHYQMh7N+pQf61AdS9Ja704u/V9PlhizgSjDRk/8w4oF5N
TnFYf5hGixeyJCEiiM4zighimu5Uhto2eVj8qqMk1YYuhOoZLdJ0s1KuAQDKob+mamzkJX/MckJUzehK0zE0eH6mnGr6Ve6Rdi31GBoZSu8A+R
700RSRUK/mNEkr4nCIaUZfiuAAFC1FY4FMAgwG7URuKHdntSZyWqYBnMcCm/8T/Sjyt82KKinNJLaYfjghz2opGaMAScUDqygnxUkyPck9X6du
ba0/WKA0X8wX+X61B5xxntWkaFOb60nsro53oVAPnNZ/PYzQzyRyLgxsVP4qkGO4ZbdRmiEHNBkjtkGgJ296MFLEEZpit3FkbDHcRyzUdOBzRW
baMY5oAc0fmTB8RFhzWmdK9N2kGh2Go32npei9VnHqkgLhiOMfasyjDZ7cVrHSfWOkt0xBpmtX1xZNZqRCvo742yfBAznnzVblm1a9rOSxxghb
HEmLG00wSyBdI05WP8P7XI/NJrFAu5TaWnfGPQU4/OM0e6imtblfUTa5VXAxjIIqsdf6m2n6vcLE4kVFVRs+UZwP8A5rDqsvucqXM03SqtfLxE
loGCdR6sbYCNFWGIoANv8OTj81INcC2tmcztFGTt/iIBNVXoZ2n064uXBDSzHJ3E9gBVlvIIL3TWtLu2SVDIJAxYqQQPoeaDkMRb4sTghVICnk
B3HltcSekpinJRgG+U5VvrjtVe6j6eh1bqOxlt1igE0e+5VOBkEgke2cVLWUUNnaN6MQjhhXJVBwBnH+Zolgz3fVF8wjVEgtkZQGydh4yfuaZx
rXrZnQ9AQba0cBWHck7WxVYzBaoqRRgnA4CgeaHSNWtf8WFoJMSg7SG44896dz2i3VhMIbgQ3G3KFiQhYcgNjxWeaN0xry6693q91EAXJJSUSF
+e4xwBQ1otwZ7G7ksTXiqJql70/DrGharpl0u7ajSRtjJRl5BFKdC6WU6djZVKqGPP4FLPqqaZo0+oycAQujbuxbGAP7invRuoqek7ZWB3OrNj
25rgxNBB9bAIy0ZGd/12nT+pw6XNbLKrKG3h8EAn2q56zFa32hTwXiepbXcRQqw7hh/2ahdMbQ1labU47AXykbXljUyAdxgkZxVc+J/xE0zTbI
21lIbm8bKqsZ7MeKUF8vEVjuMZvHfI9TOuhdB/TXEsMi5laV0LnuI1JH9wP71p+5GPOFGQoH+Qqr9FWbW+m/qJSTLL5Jz5yf7/AOVTN7bSXkUa
xzmHZIJMhc5I7U/m2+dnj+oPHrCpsbfEzpNdb6Km1K0Tff6SfUIHd4T/ABD8Y3fg15+9QEFVr2D0POsl5PazruSeIggjg/T+ma81/FXpQ9H9ZX
ViiH9HMfXtW94ye34PH4rR+k8r3S3/AKlPnVH+cSngkdzTixsZ765EUG3cf/UeBTdqc6bfiyvfmBKkA4960efyX49BsQdyrwqFutCP6l0sPhXr
l7aC5EkCKRlRkkmqxrnTeqaK5S8tJBj+YLkGr9018SjCQjvtC8BWrRrPq/RdSsidUEXpKpZmZQRgDJryK/xJyQ22AZ+sz/7Nx/pVJGLPLL8tg8
Gj4IAxV0+IMFlbRw6jLFFZ3GoAy2WmQAFo4c8STP4J8KPrVJik9SMMV2nsRXouB9Rr5Xro/qY/K4jUe+xFA+Dmhmn3JjApFqL3HNaJMp7LNoWp
rFdxzFxsBwx/1p3PeWWoXV5cBQqyNlOPxmoHXrJtLuDBHkJNhlP0NMY5Cnyg9hSAFJ2PJIGRW8iUzEg8Gj2yxqecdqQ37uT3oR3pgUGL0juKyx
ruJxmgCKfFBuNCp55owBIPcUUcHilbS3N1f21upIMsqJ/VgP8AWnljHGw+fA4zRBONP1CG6jUM0MiyAfUHIqWGrOBwz0x17o6m2sruPAeJlhkO
PGRXnv4gyq+q3jIwMRl/bPuMk/61ZNe+KbX1rFslvhM3MkcmCgPgj/8AlZ7quqHUjmRfm37s1h8TjsjktNO+5WTFM0ToaML07bDH8ZZz/WrBc3
SWv6YTqgt3RleQjlcsADn74rF1vbmOBY0uJVjXsoYgCgW+u1guIRPI0c67JFdiwIzn8Udn08tYXJ9wU5YWsKJtkVwmn3D+pNDuQlWQuMMOxB+9
Uy5uY+lerk1WxufX026UxzYPqGMN/Kw+ngf0qgPdXDyb2kJPvSsVxKVkR5JGR8Eru447cVNXF+0SN3ZFnI8wDk2H/aXTpWBtXAgYcFnHA/NTWk
z2l6m+K6Dop5Ea7j/XsP6156e3YklTgE5xSitdrH6YnkEZ7oGIB+4oD9OG/jJHMOfkJo/xH6rgltn0qxmWc7huKNlI/fn+Zj/QVf8ApXVLVNMt
rSGVpZ0TlQje+e+K87rDwcDFG9e8jb9u4nT/AJZWH+tMfhf7fgZA5ON5S/fF3Xbg9TrDav6YW3QSoRyG5/0xVc6Rs0udU/U6nN+0nO6Q+ftUGQ
zuZJnaRzyWdiSfyacPI4QCJ2UfQ1Yqp8VwRTWa2mehrLVtJntsWV5AUhTAUkjge5Iqsnry3nnmhgiUxxtnMch347d+1Y+t9fCB7cXc4gf+JA2A
aC2nltZd8DlGxg+c/iqw+nDyJPcd/qiQPiejOkepfQuv1AVnw4aOMyLv245Bzj+tMvj7rOja/wBNQSNb3UGpWso/TuyqQwb+JSVJwMc/cViA6k
1CMjmFv+aOuudWudQcG7f9sdo04XPvioTgeFocdYZFnJ8k8TGnp4AzScqBiCOCOxp3PMjxgKMEUzJwDzWw4V1Kt6merMhBX3AaeMkx3FuyE/8A
mRmgf9UlrKtpe+rAww6FsMBmmm8u5JzXDJkU44Fef5P0eu1tRs/v3Nev6kwH5LJK9upbrXZf8SIaURpGpAyAoHj6USWNSWKDaueBjxSG/D7iOc
AZ+lOxcj0dpP1q39O+njiAljplbl8r75/H1GEi4ak2+UfWnGQ8nPaj3ywrEChy2Oc1pMwlIJ8y9azB+ttrMiVI43TaxYDx7GoDXdCtrLT1u7Kf
1VDBXGc4z7VMm6hXRWW62/sPnDe3aq5f3EY0aZVP8Ui7Rmq3r1H+z3IcACjrTeOTcMGjl8e9PUxREWpzY2k95JstYXlcc4QZpqjAit8/8M1go0
7W9RkjBMkqQIx8gAsR/UigvvFNZf8AUKqvzcLMmg6f1wn9rS7t/oqZphqGnahaH/fbSeHwd6EYr0h8VmsorjT90wivGUjYBgMueDn71VVmf0pL
acCWA5V4pPmH4z2P1FZw+rHR5L1Lx4AI6MxXTdJutVuDBYxCWbaW2lgOPzU0nQGuKoZraJDn+aZeP6GrPpWkRaV1ZqcMGGjWJcfTcc8f2q0/on
No1xHG8m042xgZ+/NFf9QZXCoN2RXw1K60zCXoXWXcRo1oWPbEvf6dqhrTp/VLnUZrOCEM0XDybsIv1LGtYkv7mzje7l0+4SKD9xvmXOBznGc0
10SNY9LgZCCJ/wB/cRgnccj+xApZ+oWBSzr/AGhDhoWAUymjoK/EAL3lp6nYoNx5++Mfmo3U+ndQ0hd9zCGhJwJY23IfyK1WQSLNF6QjlgOA21
wHH1w2M4+9QPU86SzW2jD1Y3ufmk3LtJxz2+g/zqOPzbWYaoyTbxqwvR7lH0bQr/V2Y2kQ9NDhpHO1AfbNWRPh9ekA/r7MAjJOH+X6dquWnRJF
BHbRbY4IVOOMBQO5rrPUHlmPp2sjWYYr6ylecfTNE31G1yfsjoQV4iKPzPcy7U+m9V0uaIXkAMUrbUljYMh/Pg/Q1PxfDe/u4o3hvrLa4DDO8H
n8VYOsJpZLeOOOAiz9VTI7sBtIBx9yf7VbdMYR20WOAka8fipt59qoGwaZycVCxGzNo/hB1HdCT9BLYz7O49Uqf7iqXrej6j09fGz1i1ktpwM7
XHce4PkV6S+F3Usura5fWX+G3UMEaHM8qFVJB4xnuDUb/wCJaytZej7S5lC/q4LlVibztI+YfbtQ08+z7gWwe5FvFXx8kMxLpPpq+6o1EWWmCL
1mGd0rEKPzirH1F8KOotA0e51O9axe3twGcQylmAzjOMfWtT+AHTDaZ082o3Kfv3BwuRyB5/6fitIuRZ6zp15bkrLbSCS1lA9/4WH4or/qTpZi
ehIr4gZdb3PE2zLYOCatvTPw56l6ljEumWJW3P8A58zCNPwT3/FP+iujWm+IjaJqK8WlyYpM85A5B/Kj+9b31jr66HbtBGVtrOBBwoxx4Ap/K5
5rAFY0mLq4offLoTBdc+E/Uuj2/qyGxucH/h28+5/6ECs/1COW1keGZGjlRtrIwwVPsRXovTuobTVbSS+9cLFG2CZTtYfcH8/0rLviLq9h1h1h
aR6XDEXhiEU9wneYg8E+5A4zS+PzbnPjYsKzi1qNQyp6T0vrmrwGbTNLubiMLuLIvBGceaT1DQNU0hYzqllPaiQnb6i4zjvXojpSH/D9HhgQBS
6gkj2A4H/fvTTrzQT1F03dW8KhruNTPbkc5ZQTgfcZFK/6h42+OdRv+kBr3e55zbtSbtgc0OfPOfrRXAYcitcmZufEKGIINEeRpHye1GLDtSb9
vlpROwgJoWpaWsvT+nzFWS9w0NxHJ5YdjWbPI7SkStynGB2FXDXOoFGnmNdyXMzswTuVHgn+9U4QnlmP3NU2b4lnN7h0fjijl2yMGmwbD48UtH
87DFSGO9QcBEeW4YKWNep/gRYmz+HVjKVw13JJOefBOB/YV5aVht2n7V696S1HStI6V0eyN7bK0NrGrKG/m25P9yaV9QY/ZA/ZjeKALNmffF7T
tb6g6sS20WylmMSCJWRSBnGcs3YYJNNbLTLvTQmn3soe5hASSQnAZvJ+2a1a7690TTw+blpGH8sa8H8nArEOs+ube41K6mtGKeqWBfOQAePzVD
87VVM6EuAqjFt9xeK6jvNf1eaErtSVIAynIbavJqZkluY7OOaCL1kYsCFZQVxjvkjvms/6f1jTLLSozNeJG8kjuQ/c8+fxUv8A7T6My4/WRn60
NqMX9aBDR18c2SuqtcyaBqLG0Cs0Pyt6ikr8w7gH8fmo/pWLWIOn4I7uS2kkTIiil+Vljz8q7hx/Wix9UaRMWtY7pWaXavzIdpwwbBP3UUS56y
0ozSNHhYwTlRnvnxTftP8Ab6T59RfmA/bScgkklV/Wt3iKnHLKwP2INGuoRLPo6GRN7XJSMycAAjkbvHOOKhbXrHRpEJ3yFlGSuzaP6mobrbq6
11HT7S100s06P6jSdkiAOVVB5OeSaimh/ub44J1tqlc3Ze/0+EmgmDKGBjfaeR/2QKbaVZT6faxQb4pogSWbJ3knuceKgIOvrK4srRZEjiu1Xb
KpXAJ+/t/fxUxYdU6Jcl/94WMIuS8sqooP55P4FC1FtermgyRbW+He53WTquixxrwz3MXH0+bNW22XaAB4H+VZn1H1Xpl5qdpDbSerBFL6kjqu
1MDwueT96mx8QNNkilW3V0coQGkKgA4+9E3HcVqoEgWr5kzY+h39WOeRSSjqrLn61lPW7a11d8Q4endQhWOO2lDBUztZf5SPcHv+KR6K+Jlrol
iN4aUyIp27h8h8jBPvUo3xZ0mTX4NTezC3McRhDgKSQT/zeP8AU0SUvU5IGwWsVxm5NwsbeDTtPgto2WKGJAiliB475PmmWh6ZZaXbyxafO0qy
SGUhpQ53Huaxrrr4prd2OnxWCK7SOXKoyEgDgZGSB+aiemOvXtL2HUpJQqhXT0Qi9zxzjH0NLHHsZS0L7yqwWaPqtkuk/FPTdXGxIb6MxzM3YM
in+5BH9KD4xaCNcsRAJRH6yArJjIDKcg/aqJ1t8RYNU0lY52hRlkV0/ZO4Hyc7j470/wBD6xvdditbJvTuEh539yoPHBHGB7d6L7VniHzsTi66
VHzK3pnQNzPp7QazfNnaVC25wMjsT7/mmnTfQb6PrxjmmjmDHcjLwdvkkeP/AJq9dUa0uhaO99DbS3LFhGEUYIYnAznxUR05q6S3RudSkC3c4C
iNUJ289v8AKmV2XP5OP8SGrrGAy5W1uzJshbbkbVPfbxTzR45NJSyjkl9UwEDeVxkZ81Sdf6uttL1eOxDQvMV3GNpGQ5PYcYwaV0TqSW8maaT0
4oSuz05Jz3B7gtmqo49hXcjfup5Zsz34z9Knpjru+S3jC6fef73bHHG1jyv4bI/pWePkE1u/x56k0/WOmNKV7dV1C3l9OOaO4WQFdvzg4+wI+1
YMWzk962+K7GoeY7Eyr1HmfGCIy4470DoyHntSlvJscE445wa68l3njHPtTi0X4/MW6s/41vISDIVwAPK1Eb/l5NO+odTXUtUaWNQsKjYgx3Hv
UeTxWcza2iWh3DJzk09t1CDJplApdh96fq2OKfUNOxbYBFA2c1KQ9SatBbiCO7YxDgBlDEfk1EA4oysKsOofowEYrHlxq2oXAAkuGx5AAH+VR0
7F2yzFj9TSjybVJOKbQZkY+1JZAvQhhyx7ikUAdskU6EYC4XiuUBRgVw3eaaiAQC05Fx3o3p85oBR8j60zBB0wPTBz2OaTZghwKGWXaMDvSCgu
w5pbuF6EIAmFI3Mc13pjdnijOpVu9F3VXJ06Y0ACOY1BX60b0xnsKTiJ25pUOPNWwARFadgGIUSSFSp4FKbgeBXMcIc1xUZI2IW0mxhxyKcsPU
5PHtTHPORTuOXcBzz7UmvNIht8GcyYq3dD9V2/TcMgkjclmBYY+VhVUY0xnk3NweO1Faq+OSEYhtl869+Ira7pyWFhb+lGWV5JMncSDxg1T9P1
PUbOUSW17cxP4ZZDkUzhTPJpwRgjFJoqCiHa7MfcNJNNJdm6lld7gvvMjHLFvfPvT5+pdVHH6kn6mNf+lRuTk57URsGnFB6iwxHcUvb641Cf1L
xzIwGBngD7CkWO0cUpCu9gAKdT6dIkIcggGu6XqdhPcjAWZsngVz/ehY7SRQEgDJoSZwHUjdwOM+KOrjIFIKfenVsmWDHtWessHY6hUKmaWADE
GiAjGKEHmrqdCJY6YpjjFcMLQA0WZgqE03zyCV/USuG3EKKcQR+mn1ptbAtlnpypzS0PkdMIjIqO1HNIFiDxQl+3FOBgdRYHFEmk2DNA0gRcnz
TNiXbvQPZ4+oSqTDGTcefNObdWbnxTiw08zKXI+VeTR5Y/TOPFAiFzphs3j1G0qHkjkCmjPg9qfFsKTUfJyxqLAFPU5ST7jyA5jzShUUlbkemA
KVzTqz+MW/ucAKFlGw0BIxQ8lDRE9ThGLMFBFEjf5srmglBDUAIXxVIt3HZF2lYjBJpMDcaIXFOLZcgsfxUgljk7oRcDaoFE3DNGc0mSM5q0Oo
k6TDjgnyKI2SeBQqdxxUjb2TzPHGgy7kD7VG9zjmRhbkpICak7nUWktxGT/CMD6VsvT3wq0TVdGieK6le5A/cYHgN7Yrrr4IkhjDOh9s5qCV3C
cnDQOpgLj5s4pndSHG0Cti1n4VXWnZMrB1/+2ckVWLnoy3IKrM6S+zCpNFjjU7nC1R0ZnCLk4Hen0e1FApvAMAEjmlj5rPpGdy1Z0ciwcZ7UdT
TYEilFfFWAYkiLg5zntTdj6z7R2FBNJhcKeTQ2o2L83ehZtOQgvzF/4Vx4FGU45opIIoO+KYDBIOxUEE0pgEUip5osk+1lAPfvXF/ETguzpwXP
kCiQD58VI+rFNCiIihgOSO7Ul6JiPPekAl22MI8RJK1ufRi2j25+tN55PUOabAmhzVtWwZFEadiN22AFB5NNs+M1YunemNR6jvkjtYmCE8vjit
Hu/hBp2n6Us17qMy3flRjbWZyOdUj4zS1VxnYaBMggTCZpTzUjd2kVpez26NuVDgHvmmEoCk4q/VYHQMvoyu9fgxUwuaUEvpxsRSOeaTuTiI4o
y3UECIytuPFIv2oN/wAvPeig7jiqWx+ARWFA7YPanwwowPFIQqEQcc0pmrFfQimycxop+9cSKKTzRkwcjizA3gntVw0l4hbCRVw2MZznP1qlK+
2MkVadMjdLKNc84zTKxpi3OCah8Lepf0mtLaXD4gn+XJPAPitq1DWLa3tzHEQ8vv4FeUIWeKVXVirIcjFa3pOpm80yCUOSxGD96C6oM3kZKN1g
ljnuDNIxds5OTVc6os7BrcPKoSU/wle9G1DVUsUXLBpG8VCW3rdQ67bWpk2+qfmc9kUck/0rQq6Xy+BEOPI5PPMPL4HanUsWxQR5FOV0O/jj9X
9JLtPY7aT/AE1w2FaOQH22msbwYfEuhwY0ck9qK2acTQSRMA6lT9RimUrHfioZ/Adw1TzMFMNJuPYUq0mceKTVNqfelEjDDvXVn5Mh+/xEMCfx
Rt1EYlOMcUXcWbApmwD1FZHCoSe9NQxznyaLO5Z9vgURSc8VXss05HIvzH1o7bxjOBT+SfeeaYQZRR7mlx706sYItzsWGSQBk5q/fDnouPqK9/
eurcrHy0ayBmH4rP4J5YZ1eJtrDscA/wCdXjp/XdPuUK38KafqcA3QXdmvplyPDgcZ+tZv1Dluu11y5xaVb8mm/JFpPSOjH01SMIP/AMmrDPiF
19LqErx2zsQx2qq81D9Sda6x1EIoeWnPyEr/AAnHmoEJDpa8kTX7d37hPtWJXx2tYb/j/maBcJ2Yg36iLJuSPVbkgHt96RZiSaCSQu5LZJPJJo
ma9bQhrrCH4mLc4dywht3OKSun+QDPmj5yabXWMgGisbFi1HcRz3pxbIT8xpsiEuMU/X5IwKRWNOxxhyaAsMUQkmh25qzuRWQM5ohPOKF/lPFJ
k5PfFRsgiO4BvKqx43CrvbFEC47YFUATGLvzV06fEmowoYeSByCafQ42KtWPLhA/KcVOdO6s9jaywMCSxyp9qPa6CzgNK4U+wp5LoEfoNsdt5H
BNXGCkRKkiRl3dNcSgRsWcnvT+O+tdHt5hMZzetF+zHD/G7Hj+nNR2kWbHWLeyllW3eWURmVxwgJ7071e0m0rWr27s5wLjT3IhuHXcNhGFK+M8
HnxSr7Qi+A+YypCT5GWHRLm1NwIbxAUPAz71c7bTdPKho7aH/wDQVl8jNHJkd6unS+r+vbCN2HqpwR71o8mvexKVL57lY+MHSq3mni/0+FRNAM
OEGMrWDNEwlwfFevJXSeNkcBlYYIPkV59+JHTR0PWWaFSbafLIQO30rG5XHJ7E0aLQJSeMU5sUV5ArU0fhiKNFIUcFT2qmOo4tpktqlksSHYyt
xnK9qgpMxIferBE4nhJdwMDPPmoG+IMxC9qix/EQ1QExmoO7Jpa3xu58UrFAz8qCc04Nv6SEkYNIr12jHxBO/ixilAD5pTTkR3AcinV8iI5EbZ
GeD2zV0ddSt7GxoisXDKOM0tMw3qRkEd6cWCptO84GPao++l/cYKeM1Q5XH8j5L8y3RbnRkzbyKsjW2nk4cAEnyfP/AH9KdXPTk0VqZmzu78+a
gNGvBa3au3PNXjVOphdadHEXJCJtXJ7Ci4lKpA5FzN18SjyDaSD3FJk0aVt0jEdiaSfir0Ruw+RTGdi0hIpzKcJnNEtYfWOV5Pek2n4hIPmGtl
wuW70tmiSLsIHtRd9Gq4JBbTFcgVzNxxSedwoDRToJOaRlIUfWlJHEQz5pnI29iaTZaFEYiF4Ackksc1bOhNSFpqaK7H03O05qpDk0/wBPysgO
cEcilcdyXk3p4ib7Fnv4pyD8pOe1QXRupJqunFCf94iABHvUxNOtqBLMAVjIdl9wDkj+1bHlg2UfHuQGs3UP+MWCCFpZGlUYUYJOeAT4pfrq80
610uDS7e4WS69Uy3U0WWUMefTT3A7Zqe+I0VhFpg6k01RCmoYEUZ7nA5ZR4FZJMsJs1l3s13K3zZ7KPpVNH+8QTLJX7YyaXq1psjBxhh/eoW0u
pbK5WVGK4PI96tGtAR3AByUIyp9xVVvwPWbA4r0r9oGmDT5AkNL/AAXoltY54XBUjJqL6qtIdf0qWCVR6wGYz7GoHQNS9CT0JG/bbt9DVgkbjK
mqFx+JfrHzPPup2r2tzJFKCro20g0wXIPNaJ8R9OHrLeRry3D4rPpBhu2Kx7F8TsuKdOQfXaNDgnmmTSEvmhmfLY9qSrPufTkv0VgDTJTT59si
g9s1IXk6S5OBz7CoW2BAJpyGOOafR0uxN382Q4coflozyO3JNJZpZOcVYBlf+kFJHCHB4pORMx5J59qkYbZXiYkgYGfvUddDYdoNV7m7yPqX5j
dRlgKdbyBjPFN4BnJPelxGX7UdQwbIf3AEnvRWbJrmiK96AqfenRORO4YgAHtR7NygOKQmbfJtHgUEbbG57VWd9eWFQ+MdSOWeuNFDY7DNH3gC
rAbYjx/cFSOxoJGCqcd6IzjGTxTdiXPNKtt8RG11loLHd3ohHfinFrF6sgWrXF0vK+ni42MI843Y4z7VTxnPUtFlrEpa96kbUFVzgk/SiXdv+l
nZWHIp3pcjIxkXIC8naPFWaUKdmVrn+50JZfhwL256tsrTTpAs07bMHkEYz2q59ePLo+pTWkrRtcRY3v3Ck+KjPhTq2n6d1DLrDq73VtA5hB7b
zxn+9E1a7uL261KfUTEqXEvqAuMsx+nsKebWZsgCsBdhte1vVeoZLVpvTjt4YVxhfkVccAD61AsbrU7pLaPYxHChVCj70tcXEC2exLks2P4EQg
f3qwfDTT2muZ7p48hMKp+tWeOgETc2z//Z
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
	writefile("tpd_logo_v3.jpg", b64decode(LOGO_B64))
	logoAsset = ga("tpd_logo_v3.jpg")
end)

local function logoView(parent, size)
	if logoAsset then
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Image = logoAsset
		im.ScaleType = Enum.ScaleType.Crop
		im.Size = UDim2.fromOffset(size, size)
		im.Parent = parent
		corner(im, math.floor(size * 0.2))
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
			if alive and SS.pos and Config.Silent.Mouse and self == mouse
				and (key == "Hit" or key == "Target" or key == "UnitRay") and not checkcaller() and rollHit() then
				SS.hits = SS.hits + 1
				if key == "Hit" then return CFrame.new(SS.pos) end
				if key == "UnitRay" then return Ray.new(SS.camPos, (SS.pos - SS.camPos).Unit) end
				return SS.part
			end
			return oldIndex(self, key)
		end))
		local oldNC
		oldNC = hookmetamethod(game, "__namecall", nc(function(self, ...)
			if alive and SS.pos then
				local method = getnamecallmethod()
				if not checkcaller() then
					local S = Config.Silent
					if self == Workspace then
						if method == "Raycast" and S.Raycast then
							local args = table.pack(...)
							local o, d = args[1], args[2]
							if typeof(o) == "Vector3" and typeof(d) == "Vector3" and d.Magnitude >= 5 and nearMe(o)
								and not (d.Magnitude < 15 and d.Y < -0.8 * d.Magnitude) and rollHit() then
								args[2] = (SS.pos - o).Unit * d.Magnitude
								SS.hits = SS.hits + 1
								if setnamecallmethod then setnamecallmethod(method) end
								return oldNC(self, table.unpack(args, 1, args.n))
							end
						elseif (method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList"
							or method == "FindPartOnRayWithWhitelist") and S.FindPart then
							local args = table.pack(...)
							local r = args[1]
							if typeof(r) == "Ray" and nearMe(r.Origin) and rollHit() then
								args[1] = Ray.new(r.Origin, (SS.pos - r.Origin).Unit * r.Direction.Magnitude)
								SS.hits = SS.hits + 1
								if setnamecallmethod then setnamecallmethod(method) end
								return oldNC(self, table.unpack(args, 1, args.n))
							end
						end
					elseif S.CamRays and self == SS.cam and (method == "ViewportPointToRay" or method == "ScreenPointToRay") and rollHit() then
						SS.hits = SS.hits + 1
						return Ray.new(SS.camPos, (SS.pos - SS.camPos).Unit)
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
	local HB = Config.Hitbox
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local part = p.Character:FindFirstChild(HB.Part)
			if part and part:IsA("BasePart") then
				if HB.Enabled and allowed(p, HB.TeamCheck, HB.FriendCheck) then
					if not origHB[part] then origHB[part] = { part.Size, part.Transparency, part.CanCollide } end
					local s = Vector3.new(HB.Size, HB.Size, HB.Size)
					if part.Size ~= s then part.Size = s end
					part.Transparency = HB.Transparency
					part.CanCollide = false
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
	if friend and E.Friends == "Hide" then return end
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
			if hrp and not (E.TeamCheck and not isEnemy(p)) and not (friend and E.Friends == "Hide") then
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
-- WINDOW (opens from the top, animated) AND CONTROLS
----------------------------------------------------------------------
local U = { order = 0, pages = {}, tabs = {}, open = false, moveMode = false, infos = {}, tabName = nil,
	colN = { 0, 0 }, cols = nil, card = nil, cardCol = 1, openPos = UDim2.new(0.5, 0, 0, 84) }
local WIN_W, WIN_H = 560, 304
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
	local lg = logoView(U.side, 46)
	lg.Position = UDim2.fromOffset(12, 10)
	U.tabList = Instance.new("Frame")
	U.tabList.BackgroundTransparency = 1
	U.tabList.Position = UDim2.fromOffset(0, 66)
	U.tabList.Size = UDim2.new(1, 0, 1, -72)
	U.tabList.Parent = U.side
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 4)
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

-- Open / close animation
local function setMenu(open)
	if open == U.open then return end
	U.open = open
	local base = U.openPos
	if open then
		U.win.Visible = true
		if Config.UI.Anim then
			U.win.Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset - 40)
			U.scale.Scale = Config.UI.Scale * 0.9
			tw(U.win, 0.38, { Position = base, GroupTransparency = 0 }, Enum.EasingStyle.Back)
			tw(U.scale, 0.38, { Scale = Config.UI.Scale }, Enum.EasingStyle.Back)
		else
			U.win.Position, U.win.GroupTransparency, U.scale.Scale = base, 0, Config.UI.Scale
		end
	else
		if Config.UI.Anim then
			tw(U.win, 0.22, { Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset - 30), GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tw(U.scale, 0.22, { Scale = Config.UI.Scale * 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.24, function() if not U.open then U.win.Visible = false end end)
		else
			U.win.GroupTransparency = 1
			U.win.Visible = false
		end
	end
end
track(U.closeBtn.MouseButton1Click:Connect(function() setMenu(false) end))

-- Drag by header
do
	local dragging, dStart, sPos = false, nil, nil
	track(U.header.InputBegan:Connect(function(i)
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
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			U.openPos = U.win.Position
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
		t.btn.BackgroundTransparency = on and 0 or 1
		t.btn.TextColor3 = on and DARK or C_DIM
		if on then
			if not pg.Visible then
				pg.Visible = true
				if Config.UI.Anim then
					pg.Position = UDim2.fromOffset(0, 12)
					tw(pg, 0.2, { Position = UDim2.fromOffset(0, 0) })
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
	btn.Size = UDim2.new(1, -12, 0, 30)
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
		sw.BackgroundColor3 = on and accentColor or surfC[3]
		if animate and Config.UI.Anim then tw(knob, 0.14, { Position = target }) else knob.Position = target end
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
	if v and S.Enabled then
		S.Enabled = false
		refreshAll()
		notify(tr("Silent Aim turned off"))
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
			refreshAll()
			notify(tr("Camera aimbot turned off"))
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
Cycle("Friends", { "Hide", "Own color", "Normal" }, E, "Friends")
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
Cycle("Hitbox part", { "HumanoidRootPart", "Head" }, HB, "Part", function() restoreAllHB() end)
Slider("Size", 2, 30, 1, HB, "Size")
Slider("Transparency", 0, 1, 0.05, HB, "Transparency")
Toggle("Team check", HB, "TeamCheck", function() restoreAllHB() end)
Toggle("Friends check", HB, "FriendCheck", function() restoreAllHB() end)

newTab("Extras")
Section("Screen")
Toggle("Camera FOV", M, "CamFOV")
Slider("Camera FOV value", 40, 120, 1, M, "CamFOVValue")
Toggle("Crosshair", M, "Crosshair")
Cycle("Crosshair color", COLOR_OPTS, M, "CrossColor")
Toggle("Target info", M, "TargetHUD")
Toggle("Watermark + FPS", M, "Watermark")

newTab("Config")
Section("Appearance")
Cycle("Theme", THEME_ORDER, Config.UI, "Theme", function(n) applyAccent(themeColor(n)) end)
Cycle("Menu background", SURF_ORDER, Config.UI, "Surface", function(n) applySurface(n) refreshAll() end)
Cycle("Language", LANG_NAMES, Config.UI, "Lang", function(n) setLang(n) end)
Slider("UI scale", 0.6, 1.4, 0.05, Config.UI, "Scale", function(v) if U.open then U.scale.Scale = v end end)
Toggle("Animations", Config.UI, "Anim")
Toggle("Quick aim button", Config.UI, "QuickButton")
Toggle("Move buttons", U, "moveMode")
Section("Config")
Button("Save config", saveConfig)
Button("Load config", function() if U.loadConfig then U.loadConfig() end end)
Section("System")
Button("Unload script (panic)", function() unload() end, true)
Info(function() return BRAND .. DOT .. "discord.gg/tpdsgc" end)

selectTab("Aim")
U.scale.Scale = Config.UI.Scale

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
	local lg = logoView(U.pill, 22)
	lg.Position = UDim2.fromOffset(4, 3)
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
	if Config.Aim.Enabled and Config.Silent.Enabled then Config.Silent.Enabled = false end
	applyAccent(themeColor(Config.UI.Theme))
	applySurface(Config.UI.Surface)
	LANG = LANGS[Config.UI.Lang] or "en"
	applyLang()
	refreshAll()
	if U.open then U.scale.Scale = Config.UI.Scale end
	if Config.Silent.Enabled then installHooks() end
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
	safe("trigger", triggerStep, c)
	safe("esp", espStep, c)
	safe("radar", radarStep, c)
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
track(RunService.Heartbeat:Connect(function()
	if alive then safe("hitbox", hitboxStep) end
end))

----------------------------------------------------------------------
-- UNLOAD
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
-- SPLASH + START
----------------------------------------------------------------------
local function runSplash()
	local sp = Instance.new("Frame")
	sp.Size = UDim2.fromScale(1, 1)
	sp.BackgroundColor3 = Color3.fromRGB(5, 9, 24)
	sp.BorderSizePixel = 0
	sp.Active = true
	sp.ZIndex = 50
	sp.Parent = Gui

	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.new(0.5, 0, 0.5, -52)
	ring.Size = UDim2.fromOffset(150, 150)
	ring.BackgroundTransparency = 1
	ring.Parent = sp
	corner(ring, 9999)
	local rs = Instance.new("UIStroke")
	rs.Thickness = 3
	rs.Parent = ring
	acc(rs, "Color")
	pcall(function()
		TweenService:Create(ring, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1), { Size = UDim2.fromOffset(250, 250) }):Play()
		TweenService:Create(rs, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1), { Transparency = 1 }):Play()
	end)

	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.new(0.5, 0, 0.5, -52)
	holder.Size = UDim2.fromOffset(150, 150)
	holder.BackgroundTransparency = 1
	holder.Parent = sp
	local hs = Instance.new("UIScale")
	hs.Scale = 0.4
	hs.Parent = holder
	local lg = logoView(holder, 150)
	tw(hs, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)

	local title = lbl(sp, "", UDim2.new(0.5, -200, 0.5, 34), UDim2.fromOffset(400, 32), accentColor, Enum.Font.GothamBlack, 26, Enum.TextXAlignment.Center)
	title.Text = ""
	acc(title, "TextColor3")
	local status = lbl(sp, "", UDim2.new(0.5, -200, 0.5, 96), UDim2.fromOffset(400, 16), C_DIM, Enum.Font.Gotham, 11, Enum.TextXAlignment.Center)
	local barBg = Instance.new("Frame")
	barBg.AnchorPoint = Vector2.new(0.5, 0)
	barBg.Position = UDim2.new(0.5, 0, 0.5, 78)
	barBg.Size = UDim2.fromOffset(260, 6)
	barBg.BorderSizePixel = 0
	barBg.Parent = sp
	sf(barBg, "BackgroundColor3", 3)
	corner(barBg, 3)
	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg
	corner(barFill, 3)
	acc(barFill, "BackgroundColor3")

	task.wait(0.45)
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
		tw(barFill, 0.3, { Size = UDim2.fromScale(st[2], 1) })
		task.wait(0.36)
	end
	task.wait(0.2)
	for _, d in ipairs(sp:GetDescendants()) do
		pcall(function()
			if d:IsA("Frame") then tw(d, 0.45, { BackgroundTransparency = 1 })
			elseif d:IsA("TextLabel") then tw(d, 0.45, { TextTransparency = 1 })
			elseif d:IsA("ImageLabel") then tw(d, 0.45, { ImageTransparency = 1, BackgroundTransparency = 1 }) end
		end)
	end
	tw(sp, 0.45, { BackgroundTransparency = 1 })
	task.wait(0.5)
	pcall(function() sp:Destroy() end)
end

task.spawn(function()
	pcall(runSplash)
	if not alive then return end
	U.pill.Visible = true
	setMenu(true)
	tw(U.chev, 0.2, { Rotation = 180 })
	notify(tr("Welcome to") .. " " .. BRAND)
end)
