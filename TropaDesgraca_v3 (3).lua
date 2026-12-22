--[[
	TROPA DESGRACA v3  |  Camera Aimbot + Silent Aim + ESP + Hitbox + Exploit and Move tabs  |  Roblox (Delta mobile/PC)
	Blue Tropa Desgraca theme, animated top menu (draggable, minimized pill also draggable), search, icons, switchable effects,
	EN/ES/PT, FPS booster, exclusive aim modes, frame-based ESP, server player list for teleport.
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
		Noclip = false, Speed = false, SpeedValue = 40, SpeedMethod = "Auto", Jump = false, JumpValue = 90, JumpMethod = "Auto", InfJump = false,
		Bhop = false, Fly = false, FlySpeed = 60, LowGravity = false, GravityValue = 60, Zoom = false, ZoomValue = 400,
		TimeOfDay = false, TimeValue = 14, Spectate = false,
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
	UI = { Theme = "Tropa", Surface = "Navy", Lang = "English", Scale = 1, QuickButton = true, Anim = true, PosX = 0, PosY = 84,
		PillX = 0, PillY = 46, Effects = true, Icons = true, Blur = false,
		FX = { Splash = true, Border = true, Glow = true, Particles = true, Shine = true, Ripple = true, Float = true } },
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
iVBORw0KGgoAAAANSUhEUgAAAoAAAADyCAMAAADqZoTyAAADAFBMVEVkdKHW3/BidqnX4PHR2OqXreGcrtfS1+d0mtuVmaeZp9JfY3l1iKGYq91rjdiepa5Q
Y55fesJYbaGboqm4xdhyi7Joj9OmqbCuy+5uk9Z6iaJfeMF7h5u7yeK90vJifMJgZHtgY3osO304SX5lfMTEurXAvsRhaH+BfJKLh37DvLfMwr2Fe4uDeorB
uLPBv80AAAD2+fuYlJaRi5Cop6zIxsyyuMqRl6u2tbmhmJmVps7O2Ozo6fCZo7HS1NiImcu6w9BwiMfCubp1h7Ozxu53lc/X5fXCvcSinKOGi6qpuemkq8h0
eJFqerKYte+Oqeakop3Ey+h7g5SMlq+Vp9Bwicna8/6bstWGmMzu+f6sttBWZZB2lNC70/d6k7fFwb5ZebmcoJyJiZeOl653iLPN2PFuiMizxu/i3ehOWY6M
l6+Llq5nao5wiMiYpLStttFxicesttHW5vt3k9CUptClqrWtts+tts+Nlq9ofMSnuunx+/55o+aVp8+sts9bhMeMlq94ldNwiMiLlq6LqOjv+f6DjMWVptC4
w9NviMmUpdDHx9KgjZKjq8ZviMd3ldCImMx4iLKJmMpbesHM2PB2lM2FjKmHmMyWps91iLV3muKImMrM2PKGlsu8wL3u+P5xh7Z3iLN8odiHiJaImMnx+v5i
baVme7aRlJmtt9Dy+f53lNC0xeyUptDa8/7x+v52lNCGiZejreNZaaiZo7KYtPCHiJWus7o4SISMiZeXs+/O2O52h7LL1/ZZebp7hJGqu+Xi29uJp+e1xu9v
d5GFi6qYo7Ooq7SouerL2PHW5vtagLd0eo6CfI6nuOnk6fm4w9K3x+1ne7WHiJeWoreYo7OInuOzxfDM2PF0hrGIiZmEjauFjKiKp+nFxc/i4d1kZ3ymqra3
wta3w9XX5fdxeJCHjamSlpqXtPWnqbSnrLWts7jU5PZ7g5KMp+eZte2lqrOoq7WstLunuuepuOa0xvK1x/DIxs7Y6PpkebeHi6eXpLajrMjGxtLHyNba49mk
41W0AAABAHRSTlOhYlufGp1gzhtbIf3az+6m5g8a12AQYynvqaDVYacElwez//9wAxlhGP9TZofLuqQA/v7+/v7+/v7+/f7+/v79/vz+/f38/v7+/v39/v38
/P79/QoKCvv+CgkK/gr+/v77/gnOCgYyCv7+L0/+TQkv0bEITdEKTm+w/Agp/bPR/I8wkHAIz/0xCa1sBv4Jb87QtFH9MW8Ibk/Q+4/ULP6uL0/80K9N/gsK
kY+Qbo4FcLAu/vzPCpAI/rNNdJGqCTWw/jHQEMtP0zCQ0P0w/tIJlS/TcnSM+7FLcFJtstSQ/v6wLNAv0JCuLi+Vlq4LTo5Oa01RbkyLr0suLCuzLnD+E7aw
0QAAgDtJREFUeF7tvQecG/WZ/++CTe8lpN6v//v/r5WmaGckzWhVdiVtsbawG3vdjW1cMAb3gLGNg8EXsDEdA6GFEiCh50KAUA4CyV0SWoCEXEiFlCM9l3Z3
/9fneb7fme+MZrTrAl7CPpdLwN7VaqW3nl4mJMYlJFuffPthRd5+e9fy5QMDo3uZDjnkrKAsX7hwlN/6PpUJ79PfO17e+uV3e7oV6elx8vkLF47mddr69lHX
lIKSz59x8dbRfO/7VcYBFDIs5OEju7sbAcxffdVbz7714INNMdn69nfPDgGYz+fz1pRXf3TQJ6LlR2ee+X4lT8g4gCTDZ915z44d99x5zw4BX9WT7h6rlC/k
re5qd/cv32qG4JPf7ek5++yzb3ICYlVtu5xpiZbyVyf/aM8RPGzqb393ly9r1kwX8h6EeRxAwu+eEqmum0qlm7q7i8WZM227TGLbxWK3UyiUCMDuI3+/KPZN
3jqlh+lldotCqsVmAJbLX/3jnmJz3Tn3+Q9fLBYNY+NKIXesWbFhTx/uwMo4gMObz7qnVCpdc/Y111xz0003MYACPwBoF4uDlmNZ3cVqd3e1WHzl+WgGH/u7
/DU93RK7et1WJF4Dlsvlls9+5o+jVYND1123fIrjWCEAVal+/XfvJQbfwwCeeOJjjz22zx/fzXdy1HA2dFePZUGJBd5eT2YW+c+fitSCj02ak8/3gNCiWywW
6wECYwFsyZRhm8vlX4wOwV07nXzecRzxDN2i67pukL9qtfrbfX5V3j15zwB4yNatW7c+ecghm1lO+uBRRxxxzDFXX/LajQsXLlx48ZYtZw33L3rwkEMO6e8/
ZHh4lC/g8PBZO5g/i3RXd/fgoOVJrVarGYZb9FSZYDGSwMcmzJkDR5GQcF2dRH5nJs4HFAJL/PmDvvGNEZ720HWOQwBahlEUP4gJpP/gH8j6Px7vJ4w5eW8A
ODB81klTvtvT03P2TSLLkT/33K99bc6cQqGAQBNS2nH3Xb/84FE3WVZpx52jypqQ70f0QQYNw1Dos7IQTTMMlzACfPJ/i39ofIePmwMABw1DBVDXcxA7MwKB
mXK5pSUz+Y8jxCObdwJA4k/8GBfoKeJC+xbrE8ccZ7EyVgFEUmThSSeddMjw8MDCiy/cUbrp7B4VwFJeBbBUyiN8KBatmwBgKX/Gxf0jvwfDlzN+g1WDeBPQ
qaJpmuHaOZ3snAvP0Cbr90qDmzWBAAQLvgIcNYAkmUz5R02f9NCdJcdxCk6tWvUBDIrr6iDwlfeOChyLAA5vvpMN47nnngu2oORKN90EAHt6birdRAqLVWHe
+6/STRZeevxVqZTPl3qmbBtqzuAwvD883KBRy5pSfPw0lrSey+mukU6nDTfHmrBYNFY+G3yPHztmzpwCaVHDuP56YYElgLmRNCADWC5nPv/xJs95l1MqzTJN
xyjWWc0GtR+xj58JFXjqyJ+/sSEHHsCBYydBjjvkpOULj+WkHBtGIhCQwcySoRT1CUKgu7vbsizHcYQRHewuzpw5c2ZxkPmzeqxVVzV7ibc+ST+lx7KcbDZr
msmkRBDUSfokgDoABIOGW68j8VF95fnAox8HAFkbpa+/fvZs9gElgYtHcgJZA2YyLZ+NJ3DoFseZVZhlWkZdABhSfxJAt25fe9nYwGtkeRcA3HqILwgPtm7d
+uDWB9968qQPfvCeO0+6/MKj5kC+du65+fyHJxyXSCQ2i8BAunuFQqEwa1bJsazBQT/BVpXxguM4FrIkM2Egi4OgknSkY/02Ph+x9e3v9lDsMWiZZtZMQkBg
R0eH0HxS0sQR6NPgFBp6vVisVuvF4l2qDpw0Z44jeEhfP3t2mMDRAMgST+BZpVJpVsG08BmIUn+SP8Q+5feMF/iOA7joyakfvOaas0mO+uCdl19++UlTp6Da
2nPNNdeUSmeX8vlzPQAvnXPMYwk/o0tarlSaxWKSebQGB2W4QNbSgvUEcYNwvhBGDBrF4iCo7K7GZsS2vg1zzuEHuPMANM04AKEXASCkTqb4KUUJTppD/h/5
ZnoAQApERmWDWSbGxcLwWGfNMsEffSZI2wq9LERoXbtcnrzn9ZUDI+8MgA9u2LBIyF1H9pwtAQRxpdLZPT2otvb04F97ekDg1772ta/B07t0zpxJiUTiyR5h
T4vFbstyZpnmrCOOOIJ1FFHneWym/OcsUKK/GzSKtl0FgNVq9/boWGT4YYTUPaQ76RHiAUynZ+t6Tpf8aZpWMww7Y9eDvv52wR+5YfsCYObgGADJZZ1lWpI/
6RWQYyDEz/58tXk8M3ZkfwL44INvvfXWWw9PnXJkIJXbjQIpCVfqASBJD/1DT48IKKzuHgHg1inVanVw0BgkK0saCvip4iOowgiYspbhFquUERu0rLsjirfD
m+/swQ+H8WacxSPTQzVowDYJoJAaaUDSgb4Vvrwm4gKZAlQll/veaG1wJtPymWg6hu/J5+EBurZ4aCOdxn8M/m9oQ08D2uXywc3CmTEk+w3ARW89/MspR8o2
pkAtQcDWI3J4Vg8XDEhmzuSAYhBOXDE/ZwLVNs4TVAltF4IvHkSpD2vI3RUNeI13N+jAgct3lK7p6QZ/pFG1rJkUPyKKQACokwYUwjY4U7ZVI3x5yQplABXZ
IxPc8ulodDbvKDGAOX7k9oYQxDAEgVR8/vwYoqyJ7B8AH3zrD0958ImCvF/DgqCSj8CgVEIwYaFg732BaxiDg5Yx05759UlcW3sEcUdB6rYm/LHwF/I/JJOp
lGmSjjJqg4OWsz2oAwcWbsnD8vewajVNDQBK4TgkEIaQDdbbfALJ07O5T+E5+dJeXio5TGBA98lIeLQKkCRaBZ6FfMCsrCEAbFcBbG/nf21vFwWYTEvLJz/x
niBwfwC49clfkkpTuzipJ4RVnBBkz6jSAL0DSymFM2+mZdvlyfyazbs5VfEtazx/qVRKQZBQTCaTKYCoGaiDGQhFHg68EQvPQFYR9lf8BE3rUH5EFICsAgME
unVKStszRRxCOW2zruuRAOpRAFLWJVKiVeDlANAZ5B8g6AN4nvgA5gBgS9Oc4piRfQdw+CwKalnPkcCtE7Ut1IVkQRTpM4N9/kgPzi63fJZfl2+noMVG1Hwp
iK+78E+tHq1aey5TNhyrx7pbTUgPXBjiDxqv1f+2Ri8wnSYCAwC6LswcdKAoyhGAs4x6XY/SgHsIYLTuugcAws5TBJxOC/r0dlJ7AkOhcQnAT74nvMB9BJCK
Fg6iCcXiVlHaQnotW5OlKc6Z+h6/Qo6UrN7S8kkG8CH8dQR/PidQdAH+QpJKJaED68ag5Thn+R/3geX5fN7B58Oz760kihEO5QFBYMALRElE13MAcOZM+4QL
8OgUohZMlxMkDYJMdKPCi+1QiEjiDSMLWChYwsi3p9Mecr4OlD+XAZQf57Et+wbgEPcyibBiJvo4kZ+oGjXxBmcRMxqGQTk0T6lFsqMBQPrQzgOAKQLQU3Ak
EQAGvwBfQ1+EPycrXHVKhav9sSAowFJ3leMP4TgGAUw2AKgJFehlpglA1oB20V17+sAhhwgAjWIMgHYkgXFt0r9oZGbzGeQCDjYD0ONPAPieUIH7BKCsmZE3
x51AVRTKCb8KtJjp1bT8ZAdJAzhJTc+IHBgDyEouoNkCAAodGNZ94mvgCGqGXS46hUL+YvmGDm9BEFStio9HlJZNJrOaNi0UhkAFBgBkE1y2Z7qGteOoD560
GXW9gmkUo1Ug9cRQX0zZU4Wx+q9cbmxKGL4c4yUizqGYKN1Gmo8DYhYv5BEAvie8wH0BkD72aNBwHD9kZfF0HKJMFooPQkgJ40fQaLpd/irl76/4SaVSqfBD
NIKqSlMrnExqdkvRKZRKd4r+wMcm4U2U1Y9YJzM7bW6AQLLBOc8LhAZ0yQSXyzMHLat07rlHbUH1sGAatl0XWRJ8hypUtWDbjfbAKJMsJFMu/+KgkA7cTAbY
4VQPAIT4ABKCvgLM5Zju90IgvC8Awi0h/CqVQqEAaCoUvAp0BDsSQOm3KQCx+yVMoNZu29dSE4cKYGMIHPANmxOYdctFa1aptPM6fj+PO6YrT+qaI6G5c8Wj
dwRYnDt3rgRwGoHYACBAYgBtgwC8FE0TpVmOYds2FB1YkEqPuTC4kuzRSxRGS7lczoW9wDupJ8NPNbZBBbZJ6Dz2SPCDxWM3aW0YK7IvACL3RVmVSsWDTlhO
X3e1tjKB06a1NmjA1g4VQCMKwACBra3JDgSt0suLsNIBR9FEkzCaE66kQHjBhDlzuvLQgMj9mWZSEGgGAUzOBSnyWTOBpM9EIMyaLJfjoaWiVcpfeumlBKAF
AAlBBUD+tzQH/1ktzbGYoXOgECHl/8zZzwXbqRai4xYWHgrw+utJ/6EGRwkiPR7AlrGfC9wXALeT7wf+FAA9EXFDa2vrNBZwE7Sppow+8VcEIJmevk14zEYL
3Nra2kHCjxTtSwYi2mzNKBYNy2EVuDBf6FIBhKYD0x0dvjlG7E4ZbWZQqkAXABpMYADAst1NAKJfTAEwLAAwidSSlk5ns2YlZRrxAObkJ1HKwMXgr2C6tg7+
oPyYwBEBHPsqcB8A7AeAhuWb3KAI80YAakSgak5lEOprOC3tui7lNPrWcQwT4TEygB2NhtmTYE4lS40rhnNlIpEYuuV8mqcQTQvEX5IIA4D417lzswjXRS4b
/5xMziXkDPLoCECq/nsa8JTyIE2fqwCSFQ4KAwiPGABSrUancaSwZDLlXM627YAGROy+vlDIGrruXg8ABYFtDKDv/nk22NOunxnrycB9AHD6Wk7u+eY3ikAA
CE0iVKAwm6x1iF2BzlyMXxgrAOCS+ZwgSYUUplSAKoFKBs9Xub4WRFgAuWMoMbQbzS+1mnABs9m52blzWcORyeV/xL8lU7290FaiT1AAmMuxCgwC2FI2StSx
TRpQzi81AmhkTfP4F5duMtNa9oGbTQBoR/KHn2PbdqChFMnLOQWnhhCEG7CECiQA1QBEOoEegGM+FbOvALqGJnPCYfGAGA2Ac7kg9xcAuFRm6EIq0DPBqs1s
SMN4UQ1JGurEth8dGroS4VINOaJB5CTncrAhqMtmtWkaW9ismezt7O2lYiA9BCEH154A5AY8qQFPaSkPzirkS3mKQjwAG5Sgns5m5y/tSyx5IJ194Jkl87PZ
mts4rJnJZL4Hj9G27VeVIIGqN1147rIBME0xCJLRDGAg3laCEBTkxkq0ESP7AOAFJ1BfbhDASCCEE0heIDuCIl72v3qulgaApwcAVDQgNCWjBQUoUsgR2cRg
ZJ2kiY5cLrdx1y5MlGHMEmnxbDY7NwkCPbWnZaelr78eBJpmigFkN5QBpLA35zYA2AIAZ2FESgUQwUnIBBvp7Et9iURi9aEv/aXv9GfQ2OrmQuPCkj9kapQo
hKo3+S6raFNftipof4lSgMojj3UVuA8ALrqrWCzqhjZNgKLoK4VDJQpRAExxwsYHMAvfKPtALIAQr2SB7wQb4ie2qpkZTwPCDrcSgJMn5wpngD9M+pIaAYBE
oA8gpo+QK8FjCwBZpZsaWu4IQK8HVGhAGLqyAQBpeAUakBd6ZDIhAvGdpN1ZTn+JW2qCgXAmk/lPCpltWx3qoPaJfMGyCUDRBC06oVkDBssvPAjq2fcx3pOw
DwCe+iUYNz2ttUpNFZk29sNgH0D6hkDyLZsGgS/R20MmWOpKVaUK5y5g65MdmqYEJUpqsTUpAZx4cKFQOJ9mNgAgftJcSsFANbPjh1qHmxah0YcmffnL9/75
0BdvTlUYQEMASMNxngmmN7lsZE0C8OybrMEi84dyR1AJon9eXR00fSWlYsIAfo+TNijxeb2uZIDzhUKtzl34CoFe/1WgAyIE4BjPRu8DgGdOxGudMzQYYQpr
wyaRgZQEajIOxh+HWdXgXh//gUYAQ4lrrwshlbr5ZlZQCGNFK2DAAgPAaQDrP/6e+wvZ/mK6SCMTrACYdnMZPZ2lXPr55x8mFNW8P3/n9UqWZr+hAW1/OI58
QAbQpTnQc0tn9wx2Yy4K214QzAYIDANIH7JsMBDOZBCBED52vWhdOcy9kUjBdHUhBCFra7S3SwRl/xU9PUXICfTZHtupmH0FMINxiVYGMOz/SZvMmUAKhYVe
a/AUs8jBpH/+hRCAXqXDQ7mV1G1vKnXzi/fe++2HbhaFFlPq05AGbAWAExM3XE0NrsBPRLoE4FypAdPAy9VMs+I45/sAJhJXXHEe1KamGfiKnC6CUCqpSQAN
y2EAu5sCuDGwPK1vPgLhgAbMZJ5gBYjp40Gn9KHjQOAADHAB/MHeyjZUOQnS3o4aH55eA4GeDR7bXuA+APi5iaec0tICx4TKbCH+lHocpwIprxsPoOG6P/wB
ax7fBKuPQuptGnucvTc/NG8e+mbmHYqHNTQf/0B5jwH890RiUlehq2DWal6TAQFIwRH+yC1nyjkD43UkyBpKuWhtrZY1s2m0H4gBdVHTLbOWsX0AT555yimn
nAINSCpQiYV1IwTg6Q9ks6FcNCtAgIRO2lKBxxMoAilUanWKdr0+aBpFaqf/4LfXQl04uZySZYwZMhkbsg8AfvzzZIJoYozb4n3FFiyIeAQSgCL3p369aWbT
hvtRSkMzgOKhRDZaGGIu65lm6qEvAz/I6l99RTPSmv+zQwDCufv3ROK216ABPfw0TRMA8h/pmUwO76ODOSXH2aW+Nxf9FYEJaiF+GILoMwhg/pqzu7uLBCA+
lmEb3GCCf7ARQYiaCRQGmEiqG6XCnDlzHkskhrdwEcQDsL093S4cUWqBAYCpVBhAPac8dsyQydiQfQYwY4NAZS5D8dKEkOpiVeM3UXnteGLaMp02vqloQAVA
+YhQgUiJaOahEj8Q+NNDwZ/pOYuBUghykP/296gDX0KVWF8CORjoHPx9DQCef77oXRByGJ6qRg0wMg6WAGZaWjK2O4hJF6x3K5Ylf9TtoqhAV9O01co7furk
ouvagVqI9AARDblW4WsMIEaR8oWKWfOartrbRSGYG7J03dVSqWy4EVsFcEyXQ/YFwM/iA4zcqU4IID3nJfqCkSrCAXrvZWzLPfcUtojI8+jffOACoQFRCVEe
yPvHZHIaffaPZlfRk5+ichIDYGur9mt655dixE4BUOYm8bzSek7PpkwTdRLHcY6UQYiQpfPNbJba8AWA5PSLnVcZ2zUsBrA40wcQBHoAApKseR7ygCSnXvac
bdcbkjAcgei6axjWrK/NIRNMo0gFUxMN+G1twI8aEdANw4ZXS/WawTAEZlzRrmNZBe4LgJ+m3zFDcQgIVJInDVU5BnBacpqmwYfrFQRKAOcvpQwgC2rB8QBq
2q9CxqPvPMoLCqUpsoUUBLdqWuvxrHlOtyyVP1F7I8UM/9NAS49poVDn7A4//tIsulhghEUihjQgmktJAwoATy6efEpLCxlg3vTia0AdAc4Da6jAe+plX3r0
WiSwQrVgFIF9AJ3CnAkIQgSANQaQKnAefwygkdZSnVxJVyeicqp5H8NNMfsA4Cc+KV7pJ6hbWBLYUJIjn4/DkGkoTWip3s7O3lTq6fnz5x9/8/Hz569bd16f
px0EgJ7hRb7ZM8LTaEHLM2Hv5VC/O0ZNxMBit2mH8lf3r7L8EMSXVpR6dYpiKhWTasWrghYY8D6DSMdwoZ5EABoE8CZowJNnlhUA4QX6zYGultUM+9GJn/nM
Zw/m6nTD0lQkoUUU4hrW7o/Q+lcMO+XnFCxDshcAEKXg9rSWTHViBCYEoBphj+FMzD4A+BnxGWMbTAAKIwztE2mDpyU1PUcAdn7x2/f29fXdPu/2vgB8BOAm
EwB6j+DZ7aTWrsOWhTXUJiJUhkCiYIdCSLqt7f/9n/zVF/01pAApf4gUtpY2NLSUVQoVx7JqR17VuM5j9c+wkYN6sigRQxPgNtvQsmsQgGfDBfQ1YBBABCG6
0HmZaP4EgDo4+uEaMcmHoYf8HNPQowFs1/HZSeHzrBnBkdAAgGPYC9wHAP8AjwfGhgFEMgBvaYemUV5GJZCcQGQCW9O5XDrV2dk54R+VQCIk6IgO88tJRU3X
tWzl6SvUb+iHBQ7kgLxAeFrb7Nn/FwC8CNWvLIKQ4NA5TQSbWtrs7exEUzd6taZeFH4+iUTimSxt64XJawDwZDbBZyMIbmlpESaYAJR5FcrteUYXSeqIPizW
f2RJvym84cRCWk9nuBiD4xYY1QQzgKlU5+GdKS0UhgQBHLvlkL0HcEMVBwio8UMUUUVnHTqWQiqQc3iohaRztgAwMa+vUfmRXPE6SmChOAblu6QGfFOV15cI
Rvq3XXXV3TuDGSA2whpRCACp9PoXchQbB96gss2sZnYu6+wiAldFrzO6Cm3UhgEv0KBFLMQULxj3ADx5ZjmkAUVeD+pypP1YrADFKtYT+PcbQBm4ZFk1N14D
wgM8/PDOFJoFA8noYMv/mI1D9h7At5B3oM3YKG1xvzlydNAo6bAnKADkgBP65seT/uneFzf5gaEifYc+HQEgGdl0LpNO9VbMlZyw2XaO6Mlu0IBQtmyC/89E
4n8+k133l9PR5aomAoVgM6WW7FwGDVgoPL0rep0WAMxqZIRpBQbUDaIQNsFZWrlEaRhfswkNKKDAXGZ0B750ZLgPwUWnRFooQCoD08Sh7gUgXgxCCpE0YGdn
ZyeVrANKMBRkj9U4ZO8B3CZWa9Q4/EAMSZ58paIZ6XCTqihjcNFfJxs86d5vn7dUjT2kLJnvNeSHzHgyncm4aOZ09ed+s6Rv6U5vwi1Q25MaEB1+6d8kEqe/
bGYfODpLJjgocF0BoNnZ2Qkn8JIbYtb6MoDcmS+7T3IcSdjuoAeg7RNIUbCvAZG0GTWARwsFiCR0nlt4/BBYBsEEYHt7uoMBTJkIhNWKcPDnjdU4ZO8BTJwj
dpOKGW+qIZiYjzNrWgSAVEgjAg8++ojeH0/6xwhXi2STOlkXLKmkMy056k3J6Zo5H9lvseIgCkAtrc8mDdj3klz8HAEgXFfD7OzEVN/TN8Q9JwKQMjHqW0wA
5txsdpbQgLavASMAbEqg1ICuYWgizKdRpDwq2ARgIA7xvEFWgJ1IazUFcKy2Ze0DgN5UpidYzpwvdJlWQ5u+rOQSgRO/8GLvhH+Ne68TsJXU79eQzU6mn2jJ
UBCZM3illRwtaQBwWmtrOpehVphE4hmxejzCAlMp2c0ygCJjEyEAsMapQCDIGWACsOwOZtEReDaWaiqxhQBQ8kq7EZqpQOEDIs7eSIMJ3AeDWThuemYAqRna
a8pvA39vvLGsszPV24tyYbwGHKs9CfsA4CHXXHPNt3p67ruP19fzzlsAWMDa3IhctJjQ/MpPv/Cb+R+J5e/ED82aFYqCZUUYSRx6idE5qub+QsINYGk9l05T
h81f5gsVGE2gaxsVAPiTKIeAhOavFABZYINbylCAABBR8L4DiGQyPjMIQagTv2BqqP+iBCK4CwDYkepctowA7ERLm4JgoBgHGZte4D4C2NPjn5XEWiwHhaMC
jHJjGCJHhL/y09W/+srSWAAXXFIoNATBQuSMMff20x82dHaRsiVjP7tNM811fXACBYAN209pzE3P6GZvofD0n2Of07ZVBCBWkLIK5DcaKlBqwGvO7i4qxQ2u
BXNzi/jakTQgwmAA+FHmL7F5BxoBKyjDCehUEfkYJGEgvZ2doVy0N50uZWxOh+wLgB+85ls92AGIdcliO5vlAMA4G4peAk3Tfr3611/59V4B6NeFg75hgwrk
8Uk0yRx6O+VhjqblSKEd+KKrJJep10yz8p0Fcc+pH/xZYkBdtcE5u2wbxuAs2jwMAEV9gxZvlFFbGz2A5f/MUQ5QNqVRFa6rCz1k4VEQZS6OvG3eZGJqGB3w
lWAoChmjKnBfADzpSGxlU45CFquG5VQKNE8WUZFLtmpt7WlN+8qvfqbtJYCR0qgECUDKDa3jJuvE6bT1N7j8VLyvWKKF5MqaWP7upnUeeEypAjnplsvlACAl
oglAsXuIRVGA7dy70NQHLOfQ8G9sXCMaV6kKh3Uc3AEtgl9fxB8oXgX/nSsb9BsAHJO5wH0AMHHYk0fisql3Wdeuu7g5hKp+dEUY7aHQgT/7/ggARoMWJz6A
3pQwtBXSQ/OXQAFCllBTlTqE5AOIHvi6/h/hjUAsfaeTAaZWGtrRAbXmbaKiwyQE4E0EIG+/igIQC9qaEFgu51ykANfKxmlyAQsOGgFFFSRKESor8kWnvucG
NgA4JgPhfQEwkVj0e+7rwBwOSu+oeSIVHT0qnEQhDqWso49Oxwec8AH3CECPP/S/iH+h+V5TjWtPp26sBgDxjHXdLtv1+sFRAPYt3XR0NmvVRCsXViSohpV2
z1iraEsiAIRTKETuiIFAAzYHkPHLZl/2GvfPohjYqekUgvgluKCom8r5b673rH7D5PtYLMjtG4CJxGWPsglenMlw2rVd85sHGiLhtkwGkenRPz9aWMYIWXB1
oYBurQj51Kc+1finPn/+lgTaPA7PyOf89OD6A0oI8XKVdqNdz5Ttuv1o44WObev4Mok0dJ4KFDoQAyGOs+Ooo47CUCa2EctD6zwYLGAQADZTgC4uTGRf9rrS
uBO14NQ8/iIVYGBXPvGn3Klr+IFjMBu9rwAmTv0SKUEYHWhAvV1LJqnJJMoJROt7Op0+9AMfCPWUKgIAo6PgT0GiHrZRzKxZQWZvilfZ+CkxFNaADCAtNLft
zOTLAitZ+vuvWkWbhpVOVvYC+Zt0Pecallkq7Tj33HOP8gEUG7IUTQkAn4izwBStuFnziGTyGY8/7F7MF0xcZhUZ6JEMsDexSdBTrbCR+LG3KmafAUR777XE
HwNodNCkLg2vNWhAvaUFjTPhjtKAnIimgFgN2No8DmEtmEqlWAHKxWyJROIEfyTOE7j2s/V2I93O3QL2tZMn/lGowUXP/vZuCn6DndS8pYN6YlxYbixnKt1z
1FFHnasu5pB7EdS8cNy5rgySL1iZdcQRFLGLHAylVOkyMNVAovELuIByZNgwUFHGB6QR+bEXh+w7gInEma8e7AHYnu6gW0NRBCYJQE3Tfhqbg0kkEjfuDYAy
QYPwl9A3K5XzUaG5RajAgybXkb4OlYKpxYmybAwggojJEy/bsGHD83/4epWL3QEFSHGIABANfrZrmeamywFgvnEzjMcfYpaYWyEZW3cNLWtmzeM/cqL/uvwP
9gAxkwwAY/nznED6J/oyqQuNKBU45rLR+wPAROIbEydPnjz50cn/9m9f0TqQOY0gEHZSb8noHaYZW3GAvIZlqzEaEG0GnH1uUK7sCyL4pb+ryPogtzef+pxd
r7vpkA0mL5Cr+9xhitpapoxrE7g5EQkgb5tBMQbBi113Ny3pO+SD55577rkMoLoTRq2MBQCkJWxSdF5Z+bL6qhz74fXrC3QZk0xwPH9tHIUI8kYGUBzCGDuy
fwAEg9/4xqkH/f3/+unPcCNGN2hbgUoJ8aFnMulkMulbmghBwi4GwMDiqxCCXAFByzT9jVef5hHLy+CowvoHnEBBoMwHGnXkkTM2nTspFinBAgUY7KLBEDv5
GnQZ036uP5E45KRzzz33aw6CkMBu1DgACT/y1KiNHgA+4Lt/kD91dXV1AUAywfH88bEGGFz/a5pqwJaxti9wvwEoZfoP6/V6vd2IBLAtk9NSqZvjm6ET3Dga
BaA37SFCjiCA/IdYgKvhLwpYRUlTvqwBCcC6gTCkNXyJSwilmaHD6nxvx0CChY84BWrIBCCmk+j4yUpq3RMAAnJReAska2jHPqcQhfAKc+/idO2lvyhDWQkM
0gNAS93IFi0EYDgzw6FxZBQy5gLh/Q7golfwPtSNdJBAXt6czulmKvXFEQGMiqH9vVdSGhSshjea/hRH1rEMVSznhQnG5S4KhL09DSwef9wZYxi1Gm2xFPSR
BMoNeg7hlpEmfrh8AgALMMF+5U3NFuo5HZPToj5IpCNjU8cDgLGVoTnQxHHYZt1F+q+J9iMHgrtklK+iDR5QnMg9NiZ+xloucP8D+BRV52CEVYz4gkxab09i
HqSJCyInPAIKjpELjJx73Qgs1DCttdOMTqpS6Ooq5M9Hu+o5Igj5ko2IgVTgtNagFuQ3jxhD8Q5HsOX9uog+QgQhNkZRsRpR03iAJBpApRcrx9tL6DQnBuAN
163T6TKjZmxcOz2wNgbr/CfMmTOHlymNBKDsE/S+Th7uolphROZxjOUC9zuAHysWZ2ItitugAltbO9K6kers/K//pRmA6EcNpxEjMn0hAulfTc3I2XiLCzBg
tA9fXmulTV5sg6e1TpsWbouRwv2FkruoPlYBYMbGWrDsy/ybfPDccy+FBmS3LuD6cddMTgN94iyjaWbJfyQTvqaBProncf8cDGO6IwPoTyq1he5kR2cCx1pP
wn4H8FSuBpDHr6oxKLAOzdB6l71x+J4C6ClAofaCPAoFyATmMtixQQASgdsF66QBSQXOZVse3RqYpRbXEQCklE0mh9iVe5cRBV9acBhAcU5QFQDoP6wC4ErZ
eRCUYyfMuX9OFx2Gi9GA4o99/NraAKCOy7Jq8jGq+DK2VOA7BSBqm5qaNUaIqmlps3PZG2/8b000oNxQHoTXs8DS3oY0IP+raWoYVKyZBaECHe9c9V3FYr1e
NGpYi4V2whgAWQU2BRDZF6QMsXZ8vggdBIC40xWtAW027g9A5s9fd96aFT94/vkfRCk/yMI8LLBDAMbZYO7S55NJUmbTPyhnuyIBHFvlkP0O4Jm8IpSWZgUB
7KAOldSyN5Y1A5AmQkI2WPLHu1hVBSg9RcGfiU15dr1GKrCrcOEurxL3e9ySLdJ66LlYUxgHIF1VbA5gO0bSsU0w1fsRMVjwd5deemmXE3MojlqnMbC16S+n
Q5pmQSHog+niu1zxTiBFGeJmV3BgWFxyJRP8vSgVOKbKIe8QgEh1YWmWEkokO3iPWucby5r8UCxujAIQQTAG3mk8nXccqV6g1ICmpulUHwOBjwz4M26LXkFu
r153NdoOnfQuiDVIcwDpja8jyDLNyhFfFqr8fxCAoclcXwSAkTOAEXLspfl8IW9VCcCYIERuRw1oQNmtz8qRGhYjGyDG0sLAdwZA5HPLuQYA26lJdNkbTX7o
ibO8JUcevOT50b7ndAo7AHQkNfgPQ335aPnDwUDDKhQKlwQ6nJ/FHD066GkzIOrVjcIN02rsoWZh+EwSNSFQ36Np/kTSc+yll84ZAUCcjY0dugvIsX936aXr
807VLsYDKCblUMsW4qdivK1ZcVHImJpPescAbMHSrA5FBSY7NORmsi9v+vGkeB/wI7NAYFi7Ifpo1dpySOKktJye9ucwg04hANRtuwg38JEAgBumFGlmw05j
nClKAYorTASdvF4TABAEgj/XMGr0MfEGW45dv379SAAWCoUbm/i+vhz7YQBoVe16LIB8ehP/peQA/ZwmN8QwgJEqcAxtzn/nAGz5nlygL8TEFirtKz995rz4
PCAlYULrUYW0avpivSNF20ApyagaYfHP1PWM61wGAAy83RvetqyeYrnFNugWXKT6kydIfABVIQ0IAEn94dKJt0n12A+v7yIA29tpaUJIYIJHrQEHtqy/dE5X
weHLhNE2mPZCAz8kML3rFWLqq0MTucB4AMdQNvodAVBsyIMKVHQgAKxpf73oosOi1v+w0Jk4Rb15mCFxomd01DloUltZyuvFJdhUzka4XHScymtBfbPNcpwe
O2MbWIYQKG5AOjrkHTp6CMpKh6Y4ScUYLm7OUK+X6S8SvO2FLgIQdVm30RXM2bRIenns1JMqGEdfnz8fh7kQU0c5gQYOVNGSidnp9DTVz2bR0ObYhpRM7ono
LtixE4e8wwBiAZqqAWu1KRdddFE8gJSE8UMMZetaa6vWvhgAYp+0i5MegS/DGICYUjdrdRtFhrWLAm/s0C15dEwZ4CpYXfMBlGeYBIChKhzNsOPMjYk7O47T
CGDD2SxhCG3bGBQ3Y0cSPgtCjYDQpRJApdpGXRAcYqAzNq21ho83aum0SAgG7jWoEj5IfMBkvwP4Od7ZJta2oSnGA9DQCcBmv6uyIN8zsRT54nPdjkpyxTQr
WQNBaND9UwDM1mCF7UeD/c0Yc3R6LMfMum66YUTdW+nGd8A6+KQ1cncBK4xfAUP3FTOwSvU2ZH1YA4bOFolKiF00VkavPQoJ3eUqOfcV6zx552lAr9bG/NGC
YJq8o5WZ/CESH14qOkv2o+PgzMFjpStmvwN4kLIfCpmYDm9Hgmlg+jF2+JEkAkBPDXakc0alE62mJhRRNpwThDA15AbauWtfDXTYD+Nal2MWLNemjV5C83V0
aB0d0xQA6U84/OCktIcg7fLlsT/qVrhK0kMAyh0akT5gsbh2VEqGFGDJMephAD2hFi7DldOwdT6fJAX+BT6sfhgSRWAmM2ZSMfsdQLrd4KnAduyAlEGIntF1
PsgaK7scp/HgjZAObPddhi1W2I9VN3gveSgzjSWtpqa5to2zz19aMaD8KNzLLJVMC3BibT3v06QL2L4ERoeDBML/I/5okaVlnePpNGrfEwAqKnA2G0IspywW
fz8aAIeupIVETq1aRxt1RBBC1tfQqFNGEdd16/jUUTNG4GxDtAocM17g/gbwzMnSAsMI53TDV4Gmngkc4YuSkQDsfIO2CJmWYQsAQwQST3Q5CCrCvXq5QuDQ
TgdNWkbR5lI1L7YO8oeCtSJoBuSBYOqadrHMlzqVDctatc37DZbjFrswwUwg2JPNAbi9VSw+PxoAryMtjbOyPC0lKyHSBbyevT+jlsXSNuz0txhFl3qQymVX
w/bFwNmGqJaYlpaxogL3N4CXXavsn81kSAUKDdgBAAOHcBsER33jNaBmQANiZKRi1igQFjlqX3DNtbUDS1oJQKNwxkL/hwztoi5Vq1os1nF5VS5WF+GM0IIR
CWpKrFH3KK55kQI0jFXbfKcOe6wKIQCJQM8HrNejx95Dsgv0WajZeAAGVuPT7g3oRdoaaDkOhctoncWzKxaLhkknCKgt3csFRo6DjpFAeD8D+DFc0PR3RGUW
44SIAFDTW2zb3tisHDB0Je01ihYAaPZ2osiL5R9ZrMEMHwhrbcVycuT5YITdwUL+QlUF7nacnh7xbsENxA9Tf5xah5N90KT6cnYZERRMcgUHlSxL7lAjoXNG
DlY5yw4BWaAgBmnzwmgAHNjCANo2AGQLKzny5z0gd1x00UWH7c53dXWh54dujFmGUTSyBeKPEvLNARwjKnA/A7joKdgB3wtcrLfLODip5VrsnBmqkAVl6J7m
GrCW7V1GbQaVSiULfywOwGQSzro9WMjntygEXie2utKuIcQYAdTRLuqLuKxEN2lgRN2aXMWJ7151ldJESqtM0TygA0FqjQrMEbl2fXQmeMEl+XxhlmNQZKEO
XbbLhDRqgdla7Q766bdNwIvRVSoUCqWSQ+doLZNubSeT8EjFOfXQsl4pY2M+aT8D+DzqXb7Kz2Rs3RBhCAFoVJoWpIZLpaYm2MgumwECsc4566IhJaQsSQPy
1Eg2nSMAnbf9loR+XiptSZSw+tx7hFAXAiVhaAaOLq+6Bp8yxHcPWlbglgOmyEvWoOu617PFpBZrusU0d+7cbFaD0WwefbGIq55Zg4YHeEJAaYhByzY9S3nL
6U9EIF4NhM7nGIYxOCgMDgFIt+Ta9cWRRvhvEsC7uODqxcGkAoWi0XItuWxDk0BAludLpWYm2OicMWMGv+QVy0BJLHiimFxAbz9MDgWRHmuncniG9gx5/CGO
Tt385tFHv/kmMji4mSjEe/txJJPPZNIdQ8bXGPT6DEkAIHVPKRkYDnKmcWUZFI0GwIV0mBAxjqf+uHEayhVOg8hNeqd6bps04QUGsLTjrKGpg4ODgxYTyHe2
6TYPBoR94Tt2LS1/mwC+UiwGFH5mMWdiKDeVa8lohUKzppAt+fysWTE+IHr9fABNhxrbRdpLCioZHoBZ17aL1R7H8dMliX7s2rUcB8oMB+ZufujQD9wOOfRN
urot+aNsL9IaBB+trseKSjmuxBbQEwBo9VSLwTKwX8YlNTZKAMmUu65YVlms18kdpFQODor19hYq5kv+CN1tt/1p0iNXX33JlrM2JxKHTSECMRYtyomcZaIm
HiHiOeYyY2Rh5X42wU8Vi6ETkAhDxD2YXKalbDZrCsFx5kI8gGkG8FZ85JFRNo06+u85kOAUNF5uSWM27drlYo/Sl49lu1etAoC8Ud188V5vQO/2L0JtSA1o
EH2wvXXsLYA9tmo0rFmzrMZbIrsdhwAU7dAYTCVsqEGaXDPL8pM28YKFHE7V27moLl+k52Jke3t7ex8JtbQuWLBgATm6h00dHLSsPEI0PiTvVwF4aksm6zUt
nRsjtZD9C+DHTp6p7kmGtocNJgI7cBTVts0mTiDq8LEA0se4a8aMGTNeuBoAYhu/aIsKigdg1iiWab+BajD7+6/avvuWHUTgOp+/ROIjvbzalcbiMJBWLRar
xA5RiUQHhoUN624l/yLkSqdUgmqFhsRRhYBgyNMbUG4uBKBlDdL3i/F4iCx7FJEHL8TnEQ5bVaJwSKaS8LqHBvi5rmlqx48mKn8XZP8CeOq14St8CEPa8VHk
bnkbcXBsWxyl0wrRJpgOMKW7br311lsn3HjjjbteJ1+JMyORAAIlNsIBLxAyNHQdZNeVh95Lh9cTVyxYsOARuFLIMhNtfDeTLlDA81OgWhtR0x3egQWB/rkA
z130/0guqWkq9DjC0bQcq6enp7ubtzTMnEkQogT5euBSWUAOo/vqefF001Qe9hHEhUg5xXr8T8Um6gMt7zyAi6kijBZQ9DLptm3G9qMSgDEmGPeXBIDH/GkB
N25ZNQO12UYRZeGsYRergODK6PszQ33zCMArbrzkkkvoUhLEzFKBwWdHFBtIvA26QcE6XVrGANcA/1zigIVJdBxnZ+AKe5wMX573AMQ39lgWjKo1yDqRNyk0
q6bzbRvHohcr0EYhJ5/p5Uom4xeEvsuyfwE886sYSFIT7xk2wh0wweQJZwudzQGMioL5/lc6nTahAW+dAACXIh9XxASSNJyyg4UfgXLVxSoBuDvmAJKQBa95
9BGBYquHp8hgD5m/lSvCM+Qsw3fSG+/svGX3JQWwmC85fLnCsvD/Iz0DKcOX37Pjzru3b79q+/Z7djKAUIW+GEYoAAoJN9M4ouGWdi7x8kPMavMyhpqmmcc3
Xc/zbsr+BxD8+Y3gAsAkOvLBkDljxow4AAegAWc1AmiaKdPETB2+HzmYS+AF9W23rFqxzACK1hWS+fPXvfnmm2+uW7dp6YrfTnkc1dUYDejJghsfeeSRS0ge
ufHGXVfuvkXUZCnp4ou3wLlBhhduuXj5dUNDQ0MLKJmXhwG9T4pljaoXCyQPDw/39/cn+oeGh/r7t/b3H3aO45RmlXhUxrTCAXhYcN4QuSxawZCtGcU69Sjw
4lZqiqDfRkkMHGB5BwDM8JUCVoQEYBud5aXiP4KIpgCGNKBvXjmXYBXy+fyFVODtv7sG74gCYU/5zd+0dElfHxIrIlTccN2Vu3c3nKCOEgSTsmd5aGjXLSLt
x/ghmL0jeow8LFe8TqevSW8KqQXzhnskQ7eUaE6GZaQHog9xvlCYZUKT86fHj2aqBll0y1o12g/EOy77F8CPf5LTnAFZjOEkHkMj/mIBZB+QlgOKnEHAu6O6
AJm3i7m6Nv1xRIhVZ/6mTS+/vGndfEx8L2mcuh0aam6AY+S6nYiGRfThusUfjg6/RGIIgQvHARLAr48mCRgjfbuVVyHyvGhAeLk+luMgOy0dWc+Gy2S63Bhx
wGU/A3hwI3+ZTK6ttRUuoKYRfyMAGNjPqxJIAOahAWV1d9ErxWLxlatGnPTeK6HzSpR7hgL84V3BBv94obNeklxB4O827NVTgNCyJinhW/FRMnAhbgXNmTOn
Cy8VC23x9+Umy1p1yF4/o/0r+xfAb/Cu3lDhJ9fW0YrVfQLAY46L+xUoiRA40hAG0AGAZ3jtBYteqT71/GjJ2FP5ywMegHec8INR/xRKdQcBfHzv+eP7JkJG
N9k+8Fqh0DUHBOLVxH+FKbzppps++LcJIExwoxHOsQmWAE6IBRCVkHz+6oe+6Mk6hBJLcFq9r2/16ukrLgeAF/soLbrr96MmY0/l9L+8dPQ5f/3rX/86NW6H
S7T092/bfs5f/7oS8jhkH/SfmFNlGR1/icSCBTdMmnAMAUjdMhziK3pwDPG3nzUgAxgyw2KOnNbvwQLHA0hO4BZEGPOE9IXM68Dyq/Nqj2niHcOPpdkEX1O5
6KLpkA0bNuyD9gta4JH9P0Uee2zSpEkXb5mAeVEJ4D133nk5yUmHjBX9t78BPDOA32JxrIVbBjhV0hzAgeVb1B76CBlYePEN6pzH37z0Ldm0br45f/6miPBq
JBkYuO1Pf/rTn264YeENN9ywcCFSPMPDwyN917sr+9cHfNXLN9nUw+4vHvUC2hkz9u+PfD9IX9gQ/A3JfqXhVDTkU8Id/eRIhaLDJCTxQfC4vA9lvwI4dEuV
epIodcttAnw9mIr62JC3dOl5S2NjkHF5H8p+BXDzTsehzJlo3EQ3SYFneIDg/NGGcePy/pH9CiCWXyiFc2oDkQA65t640ePyty77HUDHpHY6MfvjOM4R6245
Z9Wqc3bvRRQ3Ln/7sl8BHL6HGt1FazBrwJ1L+4b6t23r36t67Lj8zcv+BXDoyp3UJiqE+i5GMwsxLu9b2a8AJhJDS9YpAGKCZ4R9bOPyPpf9DGAi0XfVX9WR
nFqtFj6ENi7j4st+BzCRSKxYqSBYq00df73HJVbeCQAT09dupBEaykhPWT3+8o/LuwtgYvqKtRuxxtPYeMeKpit5x+X9Lu+IBoRMP+GEtSf8IHqGbFzGRco7
BuC4jMtoZBzAcTmgMg7guBxQGQdwXA6ojAM4LgdUxgEclwMq4wCOywGVcQDH5YDKOIDjckBlHMBxOaAyDuC4HFAZB3BcDqiMAzguB1TGARyXAyrjAI7LAZVx
AMflgMo4gONyQGUcwHE5oDIO4LgcUBkHcFwOqIwDOC4HVMYBHJcDKuMAjssBlXEAG2Qridxo0w/ZurV/zBxX+xuTvwUA+7ddNXXqVVcdtghXOTY8uE/v0KIH
H/7llO9+d8qUqVO3b9++/crt2+8+BxdXV20fgcBFbz388FQpDz/88FsbPvaxU6Xs01P625YxBODWrVv36rXuv2MVnXU+8hW6S/TLXz68t9rqsK1P3jWluxtn
frv5rKTYONzTY/VMebLZmq9Fdx3ZHZAjX/noRx8V8tzkic8vghy0V7+glDPP/FyU7NNjJj73uY/78rl9fLC9kAMC4MDAwoBs3nzWSR/8bk9Pz3enTD1rsyeH
PAnZ3OS0yscWTe/btdMYJACrRToN2N1t7dy9a9uzz/724befHC2KA0++fdIHj/pWT0+xWO2uBgGsWj3dPT3V6reOnPLwW9H6ddFdTxWLQQCrM2fOFEcrbLte
x13PYrH+1Ct/ePXVyy677NSP79F7Nbx5+dRXnrLLp0TJwRP3EpszfzTxF+XyKcp98VNO+erkV99dff3uAzg0tPDiC+konHpG75pr+MC4ox51pD8p7bhTnGcN
yaK77jrhD3esMx0LRykNwwfQMR0LKPZ8d/uoNgMPLN/y3Z6ea675Vk9PN5NSLOIRsWvYqBaLdRv/7nyrp7t7ysMRCG74g/wuRSIBLBYJymsf/ewfzxz9Gz18
eSnvFIsxAJ5yyuf3iGbIx878+Mc/Mxn37UMAlsv2c5eN/pntu7wLAA4NDZEn3//ss7/dvvuWnTt3BOjja6JNACyVxIVqVfr71zxVLM4sGpbpOP5Rc7abHoCW
s3PXRSMda9v65JR8Hvx/C5pPEsgrDrFtuFiv2/VitYcA7O7+5bPh828PTvFPQgdkJkFYl/qvWKzXGUC7paX81Ue/NNp3evOOUj7fXSxHa8BTWj69RxxsePiX
j5/81U9+sqWF+AtqQFxVt0/+w+8Pa+Zv7E955wEcunKn8KSq1SrWljsWXZ0OKMBSycGb3w0NKJWgxTrRKpXy+S2B33nRs7+deo5VFQCy4LivRbdxIBYUV7UH
P27EY5VPHtlTyl9DP512+w8Okv+XzdKNd3myumZZ3dVqd7W7u/r4bwMnEvufhPfQ0zM4OCgPVFdxyl0VornIh8wgePNt+9ovnTmq9/IsvARWMaCsArIHBn3R
7x+vdldnlun7A/SRlMt22Z5ZdAenHPbubDaLBnBgYGCAL9sNsRy2deuDDz6I9MSDDz64YQP949Dw8MAo7gbukke6ASARSBSqB5T5K3qq1WqPI498EwvkVoHX
M9Q3atFdT1W7LTh9RWjASuAWWIVuM1lGsV4s4qdZ1erKXc0M8XWvdPd8q/Stnmq12C2DDtxVzAoCWXB6Aj+v2l2sVouB69Xb7saBYCGD6n5iwyWRf+TamYzP
DXRN+Rd/HAWCfAR9UEATJX8cFceJROLB5/8Ab0ICGCHlMgA0Bgc3rhntgyYSiW8cNHHy5IkHHXTQqaee+vcso/zuCAAHlt8DF40JETff4R2J8LAbigCRolMq
5c84Y8vCBQua/qwrgReMm1AP7GBJYaPpizzqBQGERrFICtMnfeuTU4rFYjeYNQxDM8MAVioV08zCdtLl8mq16ji1x3/3bOST3HrYLU6xONMjj056ShHsEX9Q
sIZBnibkmxd4D9e//ZxzIukL82e4ZYW/lpYyKcSRETyW7ng7VTuSPdJavxgFxonE1rd+eSQ/fZsVYAx/dtE18EG6Y4X/W8ZJPxKk0y+bzDfKFy+2caYScvDB
//Yv//If/z4ih40ADuNo72gBxEfzkhubngC90nFgvKrC/w4KokPytcjm4Z5rULIG/LySciQ9sW1KT3dxZtUiu2uaZjJwDjFJ4j2IZth1w3GMavXrUQRuffu7
jtNTtIsS/Aj2JH/EoGUVyzae8gneW95/zjnbmcCA8pP4KQpQtwMAEjrlcnnyCEHswg+vz+fPd6pNoPnqj0ahb7a+fSR5uDY8gFj+7FzOe84b71o0QjzSf9Xd
27etWHuw5M8HUMi/jERgA4BnniU8tAgN2E1eOLwrqEByzvL5QqGwc8c9Z8VaYwDIl0Nc+ax8EXcNa6RiFP48hNJ6LpczStIEDw3tWtXT01MtDhJjjJsCnPcn
JClTM3SjBo+wWn28kcAHp0CRW1UYcs+TDNneAIDZrObatmsYrv3Hj4n3fNs52/u306cnHSSQ7a9ngI0IADkMmHxQMwQHtuTXr887tXqYXk/K5fLINnjrg7+k
EMuO1H4MUCZTzuVyuvek3eK1X2pO4HZ88DYahi0UYAOA+n+MQGAYwDMn9jBXYTXYw8p7pk2Gw54JD6sE+goFhA35M+IuTQsfMOhSeWKaHZ66UiBMJpOtRBYA
PHiye458t28he25ZplmR9KkQhv4smezo6DBNw0YE+lzYTm34JQUP3YNe8CKewVzV+qoaMJvViDLEsicI+7Rt+7bEX+gb06rQB07BzzAMPdfI0CmIQ5vys/CM
fH593io2qE9VPjtiGPLklG4kmaKVH9P3ve/liL/rrxefGrdu2xObWfcheL9OzTDqNuzv4sWL7VxYy/x7c+UcAvBzk8s2gkfp//lH38gF9wFEZmyQogmOKPL5
/IVnRYYkABAHvBSF5TPjqy+oMWkAzWSytaOVCEzrem7ixIMn82+xbRVF0cRfqgE21n/0bUJSqVQqCQDrdbvBUVp0VxWubHfVD57pCcydOzcZQ6DQh2moQfcE
fk79p5+eOJ3VZohAVyh4KVEAIhI9pXxwExVIHtH5VTvoQIbkkyMA2P/2d2G9mvH3BOjL5XT9+uuvZ13uQl2WmxG4y6FzbIZRX8z8LcYDBOVf9gjAiVBvMzmB
4GVSiwZMlGRRHOJip8ctziRdyE7jGVsWNv40ApC1XAMysdLa0UEEtqZ1/eB/P2jiRMEf/b6xj0WKk8EVNpik0lEz7HJ5cuCzvGgRxTKUeQn4nXPpW+cqEQjr
QO8PyNi6rqsEIqc/EAWg4dlk0oRuNIAtLeVTTvl0LEADlLN3imU1gm6Uprno4c3wNbqr0fxR9ED4gZzZ19PHiJ4v+MtkJsbDvZveW8eo2wygeIygNFeBIQ04
+ZRTyqfIVJWUso1g06xUggFnVjNczmwVB0llQgs2EogoeE/5EwC2EoD/9veJv6ci6tAtfHgYeRcJWABh0wR/CoIMYAo60LaDSbfnXzm5uzizCP5k5ANz7T3e
tDCBKoDZrNEAoBbSgCys/XRdhweci4co1oZCAZYcK94DZPnkN+IVzcDyHUhDROVe2PY+8cQTgj6BHz1xGOByJpNp+XwcgcP34E03raJts/lt1H+6PkIcEgTw
45+Oio4ytq6ZpngzSdjth0PkIkgougZSePioXthghn0A4zSgqrOEtLbCBnsAkgzdQjlEVZWGzLBpBvlLCgLNDs3wTCbLg1OKxZO7i1UkXqQC7IDa5SfQOi0M
YIcPpPAEV/qZ2tVfwd8GLLDKHwBs15sC2PKZaIAoB+hY1aYeYEtLS4ZtRKRsPiNf6umOyr0I+qD+oPxmz54tfwd8ahjAlpbYT8fQzlIpXzAtfLwX2438teOX
1g9uqgJHCWBak9pEAMgCCLV0GorQLvZQ8LIlRGD/3XwuvZkFFgT6tpM5IhOcy03mHpIhkCz0Hz4CnqhOXxhAftYdGjT4UuXdefCXqPoim+2bX/DXIR41jF9I
0m46m52/xHtABrCRQFhqTwfqeu57sZFsS4wRljnAph4gJD4M4ULezIg6Cik/X23NbmvzP0P41NRtm8GP0YG7HMcD0AaAIePblqY/aPLZSIQAPCj6BcrkYgAk
CDXNgLdgo4zRaIUBoHiX4z0+oKaGDx6ACEL+jQP5oZ1syytI/fkABnw+cgEDClUCmEylvu0D+OBUpJSqfvgLUS1wcwDTaSOdNc2XvF4bD8AwhC57VOk06YJm
AEarwOE78aG2ik1Sd9IGfyJG/w3cA/cooo4n8POgmd2mAGgYeMZ1AWDLZ6KsMFRCKe84NZeSuw3hR1tbGz1401xgQAOe+ly0k5LJ6Vpr0AQrYmowxXgKVQtm
OJiQ6UeSdg9DEAFSMplSABQKkA25ogEDvDVoQNKBHVo21dv7Ee8d6r/Ksrqp3quGH4oH2GCANU0i2ZHU0kYakYi1KgygkAhTnKY3I/dEvAaMVmEDcK0LVkz0
GpCYMGTgwnyp1NM9U+05gMkGfgGfTcWPfFewU5emP8pDIJVQQtUTb35Dkre9jT51un5ws1RgAMDLJPAhyWT0dADAgO9lwj0CgeU6h8MBArchVTQqABtICgBI
vy00IKHvewJBhdcAIBRrq6aZydQRX5YA9l/FxVv5rASFSEgK9iMUIP/RNKCZRkyGqsieADh7tq7nIhKBnmSiulUvppLoYGwVTpGYTMxZ+Xzpmu5wHTmTyUj6
ZutApb0tEkCveBOlYC+nQq1VjeZPl/w1T0YHAHwuHsA2TdWAKWnr4H+1doBACpvqhlMIEbhNfaubCBIvngvmW1KY4P8FcrYxf8jOEKl4DqkUUdvgBMofg89J
qlVLa9lkMvXQPAkgfSZUv9TXgxyBKAGHJ6pSlIqzD4+4evXqxGrhAfJXKxpQOvV4e9sRhcTVwFpaMpMbA1kKQUqjUoAxNpwMcE/YABN+bDJnt+ntgBDP0HMB
Zeiu6zmZuW70MYd3UK8AYuAI+6vjQYUc3KQTPADgozEARthg4aXxe00Emqbm2kWnAALzflkEADaNQYQ2Jf4UK8iYtWrp9PEfwPu8nZkh/lpbmS0JoKo7PR+Q
o/VkqrVNTydTyeM9/sgrddAz430ePAIZwHDMwboPZNH/J3tFAw4B+Ovv/2r1rwMA+gQaui59wHaEhE3yMJlMptGL27wjTwY4vniryKcjMjEDy6FCe4IGmNWf
iHvb2ma36bPb29ugA8O5I91XgQ3l5uHLuVkFZaHGGqsq9XqTgp4K4JlfjftNM0/obR1qHCx0lExasO4y07pRYwJ9K4w89IgWuJX1XyARhyRMKwBM/wbv81UA
sCISfdIGQwP6+o6Q86IQBpAeIRiC9LNTUInmLzt3bnZuOA0d8O6yqd4CETifAPy+9pVff19ovgYn0DCU97Rd1xc3UYERsSYaAQuD8b0rAYnSMwOXIIvTrZpw
Hz+h9ohBaGgC0K9n6zqK9+KHl8vhfgckAUslxzLqIwMoEhlRogL48U/GGggKQxQCha/ElS9P6WiaYRiOc36+Zsz/J/HTlgrt0mh9OfDsME2PPvyL+nXw3jRN
e/N2AEgRcCrF+i/CB5R/JJ8NAyjwUwxw//awT6pGIlSMS86d68UcAXMMmjQz1VsgAs8DgCIAZhUYG4XIXExTABsyMcN34j2Ob4MJSCYqFXhxvqsr36M+QiYj
0iWzZxN2vkBJt/v8iQgix2FIY8PNcsRHJas2GgDr8anA0QK4GKlAj0BJiTTEQg0hIyOkIB/4J8JchQGUmQ+4/kL7KZaUfwI5Yx3J1IvHJRZswjcAKj8a4q+Z
Nk2GJZ1S6QknkQBsI/13873ep2/bKgp+/ecTKMRRSw7/XRY/O5lMBvSfm85Sz2uhYm5iF5BTgKpERcEgN22015sW1MKh5sIzoGNGEwLHpAJRxyuUAiUQNLzA
PrZRZC6FqzYKfpyGgROYK2fQb9PQcriFSoSIgevNLTBEpNIiZLQAIhVIxk5JRPv4CYctaUoAs50//kf+aU9Tg2hjFQTcCQ0oEfSYkAqWFGAyleo8ZsIL4kFS
qU950RDnY/AV9Lw6O0EgPTAjSfSk09lkKvWi7wGigwgkNzqAVN0RAPIj0W9r+gbYcN00FDEIfJ34GxHAAJpGY0ugIuWJod6n16gKN2oAG+LgAdTxCpYaAmfK
nK8THxIZerDfKrUHaUJJFTXI5HITQ4EE1agLTq3o4yeQjZJ4L3CUAMIGQwUygo0KUKY/WAe6PoBXcIdygwIkpadpZHWlkZZhg8c4fYWZ+udlp83o8gD0xQcQ
EXEnSQpfh5CIn+M0AGgmv+jxl+ijvGQcgKIpMZnqZQDxiKYBitL4zVyXquKmaRYeEX3gx+6sabVareaDFlCAVIPxpKPWHl9Ty9iPBgFccHWhkLeM0eRgWMIl
B3Ry5fPdSggDAwxApGsqRYTvTCBbYsmR66bTabfBi6MSTcEx6nXX+1Ihs7kEp0jdvvaymDz5aAFsyehCBXoAepGIoA+GzzRRdTWMbGfnJPqJBCCKF0EJeFbM
oNStgXQPup0rnT6AjdnwDk1LdXb29nZ2di5bBgQrFdMwwAz03+x0Ops1laKZ8EkDmUyPD2DGXbGp3l78bDxyJev5ReBPpGA2yTmEYz/sgL8YAAP80SthNOsr
Dfbe3Yhey9GGIBGJnAGyklZRyUFnyqJeESCwXTfSyGIgn2vowhEUEFEpMZ0WvWee8GM7FhUbQ7iJAghEoIhWkJjOVhXAT8QnqVgFTlMzbpyFC3mByWTW0HXD
6OzsnEA22AfQ9/DQaRD0miR/Nx/67UNfvDmVSv0zC3WyVLqWzVhW8BlVIhAOU0j5LYPceuuyZV0Vx7B13QCB6f/UtbnZ7DNsLSF98/mBgp8HQpBymQYDePOH
PnLvvL4lkyZ0VnjCjiYH6m4NXwiQvDrwYx++tCvYPahqQE0zU+yC8LelOrUmox1BAE98pFAojN4DhASdyIXEXyAElvz5AOK3hkrUUujZ0MAdEygANLJZzTB+
84WQAiPlKgdiQwD6+q89jQd30Vdz7SgA/HwzAFu+l0tr7O8LCWpA+admGn3okQDy14jQVku341MHr4vURDKV+uK3yVLO++I/szkFgXjjupZFWGD+ea34zGpm
pdLZuWzGaSQzuio0rYSPdDqXziaTL5/uv3rRAFJ3D/mvpODWnXfvv/K3/OO3qQ8Ss5k1q2YQf3hKT18hH/LYD186pxBLINVgKq9v2nTeeUsP/c7Tqc5UEwBt
O/AmnfihWbNmWcWmb0pIgtniv8vnS9VgC76nAGV+iFp7yLOomJpR02oEnoxGQKZlZrU14RFN5BfhnwrjIBRdgxPY3kZFcAAYpwIVDfjxzzb9XTO52dILVKQV
/6c2AJgauug7Ozt/TIkY3wcM86fndC2ZxASbpr183pvHp754r/DU/unHAsD/5/9+aN38+U+/sKyTFSDoFTGI4K9Vo4YLI2t2dQLAY4455rQZnZymM6GLtGyS
sjieUDQd1oDkO6R1V/DX52vM/t0OQl7uA3PMCj905RJvEhAAdpmKBVYrIfTRWnfoFfyAV/z59UpF0+NscBjApeYsNDLuCYCBRM5tH16fd4IpbPIAXZgoQSB/
TIVra9g6JvFJnwmyXNeoWeZLDSPCA1vySEKL5mT2GynVHhTvz6ACowenFABfbfK7ZjKLEYX4garKYAhATc9kcr3CBC/1gmCZtBZ1hrS+WNdSvcjpPvDT1YnE
7RK/ROK4CTCnnZ2T/neBzXGXyC5ACaD48R6AtaxZqXR1sRacMaOzC9PBVo3M6TMB64G8ZMghhczNamlwbJqFwo3qN0zq6sKDFcAhiekgCPYBPObSOV0FSyXQ
t8F4fzldzfLn+bVaLIB2UAMuuGTWLGcwpok5rjtLtcHHrl+/vuAGc4Xgz3NpKfTImg8c/dGPrpxvmrWiXae/9PkjOXKq8hsIgXWHAvSHXiIB5DZIiG3H9PYr
AD6KjRHRAgcwBj9ZE5E22GQAjewk8gHPkyEutZfii0WKN63rhtnb2dnVVdgU+oAtvHrGjBkzlslEToK6VwQ3nyIN6PEHnDn/S6+VZRY6O/HNcwibWWRPgy+f
ByDlbjwU58IXQo+VWbj6BjxxWvW2YcOGKwWAhXxJIgjZIhd0kAYsODEAmqZIFwqZahh6zKuMBLGa6jiRDHBk0Jyx9Vz0G6WqwEkA0AqowExOHVPBy/aVlw89
/QsXXPCFJetqWEJi6zRHAAXo1o1aFgMYay4K+X+JhBhUccjf90Lndr/62yB2OTM5srHaB/D54sx4AHX4Mspb36gBvaocAMzp+r+tpqdNFs/0W5Wh//D/6XS6
TTNTnV1z8vkjf/fss8/+9rfPbpg+ffqiRc///tqefNf9XU71994GjKsodeJ1wfh5IPE8YD/RFGu7QPCYY+Z0FebMmTOH9KDShzqwcGAAnwh8lxrKIF8DtcUR
7nkLEht++/jXhXRjCqWUL6ArRRDY1dWVd6pf//rXpzy7AQBe2lVwojPR4T7YxBo3ajiTBO6Z0rcEDzDOAGdyaTfGkPuZmGP/Dh8dp66QmgGAfsKvpmnfX81v
UyLRtxJRVtnG3xuuYdRcG5NA2draiBUdPKhyvhUEkDp+YgQfpMiWBB/Au4rFZgBSplek6EyzQ/PGJ7y2BOpLQXZPR3H6P/jXWhcAsDXZOo37Stp0VB5rGKjD
Sg6Sx+9Yu3bKUxhg73a+1VOcWfyD/N0peUzcBDSgL+TIIGMFo0u9VqVzL70UU6MyXwdZeMaFj8z35kkCnyLtel3whwLHs/7qhioNCfIwHs330byqcx8/4xEB
TCYPVVzQRX8oeh12IcmUdddVNhGceAQAjOxCyJTdbDqmddhXgQCw0AigMqlSq/1a4pdIJFasxLgzA4ioWERkL0Xov8Tl6DzGuLfLvl87nMC2EQCMavdRO6L/
MGoAuTbg5dKUxhhqKtDakWvij6IHoOxiEQAidGjTczZG3P01HRDaHGHPLM7E4Oda8fFcS3N5DGAgFeSLt1CDpnaL1R4xNE/2VMjyfB7RTIQLmNRyZZf1Hyz2
75TdIUaVdxZZ1iBGAXkO1SIAv/67DYnE313a1VXwqiWiKCwEH9sPiYA6kUgcNPGpYlxdI2O77g99AEkBmm40gLZhanENMp4XeOz69V2FghXQgDm4Un7JY6oK
1/Q1ePV5fs+uGxT4m/PPUzIIngxsoTYEbLAT0QdLEw2YQwdslAr0NOCpj0bPzJNkdMNM3TxhwkNfRJIuRQGmqItwZoU8PIgAsL2dmvhokIje1wgAdT1n17Gz
wNsTQ+Jvlqp6cz8qgBwGR0EEwaye4RarNDaK3URXKQBenM/DL+TvDTzI3LSeS6PNivhLrKBnQouGsDRESK1WgyImAPG8p9Ditz+90FWIBTCV6u29V+jxDYvu
suvFuPE2W3fdj/oAnjcLC5aiTZJtmL1mnLXyMjEUPTlBADM5TgDyK61MVZGshRHhVSn4xTeesKIx+hCWhNoUq/hSwZ4aBUcZYgIwouPRB/DMX5RjB18QvR//
InJj8+598YsEILJvHgQegFxgSyMBSU18PoAyUm5tpaZijaYFctKHpVoCi9RkNSwXekDke9dIDeiXguMI5Pl2bCdyi8WaZf1VcWEUAIMUT5uWTrto2xcF3ukb
DYO2bfDKEOFGqFIzDLFt5jbki2M0oJnq7E09sPYCrOd99nev0HqcmDjPNmqG724hXYke86gvzuhapbMSG0zLrsL/0dXV1WXWAj8Pznm7N68czu5NX2kY1Zl2
kRdzrlyhfHSDgiRgoWDBVUQDA8FHzTTkALallVKIFAIwavDK04DRE5nCP7ZzB/+7SNLNm/fifDObpb1UKoFQhNxYhXxGA4B+GpABTHPDNmU8/TqWKMohPCWM
zPP4p67YaKCFxW/HidOB9Bf0XxplE2qGsXKFhyBq82pTv/f8EYLAXHpt+ysZvCB8MuKB4IHF477WAKCXCsRjmoZRfOqpp54qop4SO92W0bVs1k8YLTFN04jp
ziwbZueylBFTVM6IJRKJv1u/fk6XE8wjAkAvCXhHQ3SxYmO1ir1PkLunx+8HRBlOAggG4c77aZg2LYJA7gWPmCwZDYBIECjNEPOWPgDNoDpToh+L+0pHAlA2
zbW1tbd7LXSyIVVax1QSVVfpQE1fiWqrBFD2AypKkJv0mT3RlOXlZvxFd2EAvUeQXYNciqEuUy07d+40+BTRnYxpw5Bv4A3I98Q0ZPGTEBuioQBjXLdM2agp
c559iNWtGAVoa5XOZb0x+cRy+auioPzh9eu7GgBcLACEHQ5X1xI0QIbFO5bV9CgAN8KYpAHTeKi2dgXAdlT3eBxOER6HiVCBowIwlwt0257+DPOnvDUyMggD
6AUhSRE8yDx0sINT8idAZhUGk9grPPgp8InRd0UdgeqAFOXyZJeqcBAFWalk2q4bhrFRGpNYDZjWXTS+/NiLFwjAaQBQfrYCJt/sUABccAQ34CjipaJRh3K9
Fb0Y9I62wGXbsLJHew7/DVcDQLWLwBeywJ29WnSNxNuUhTR0V8EKupHsBHIV5OeNFpYbYB3HWnVVs+3u3AhjUpOG95t6Frhda4UOigTQ8w982RsAE4lnHjAr
lUY7yI198AENg9/063ZyGd772oY+BBZaBaNU9FLJbDqLDhfRVUhRgeyIVRtjBWyiSf9TaoiSSqVEe+JK4dwvzJcQEgUbuiDpnJ58Q/ZPiCY/AaBYlqA+OfwO
CoD4kIWWGfm1EJpMF4vamhhgGyUvL15acAnqOG60u5ij/H0lJkeYKQtPiwE06qFaHEUhxA0NOoTkctqv4tzd9LgATUrlHSzsVACEJ8gNMGhr0MJVOTEQ2KgC
PQA/0awfP6ckCCB9S16v9KJjKRgKcLyrAriLdhn4ANL7KKHzVQYtxaA42ntAzVABPKher+tpkQxX+2E8Z5D+8FMhApOIiQ3DPYGX+WG0U/Z9BZ57OqenDn/j
jf/6X8QbQsuG5sqw3gv0+elRpJ/2562bAqj2eQZX9KpS1o1abZWnANEIaBqxIYiJprNQeKEKeVoD+Xy+Kx9e6ZGxdQMfnhgAN9+DdcgXN+ePFCBlAX0AORLh
KjI+4B1hFSgAbJzu9AD8THzRO5Nzjw+HRFd85AjRAa+mg2nJWoevAa+40nEkf16bc8AKqxpQna800y5eaO7pSiQuoFWP4XKM0Hue3+gB6OdZaJHVyScLADkp
FGjoYg1o66nDDz88BGCW00odMockhDppFQDxqOF1blFd+WiHjkkf20Y2a2331BEAjGuEzhhapbOrq2LGFpUzv2gC4OKmGjAxvHnhwhEWfy94gQGsKS2FMh3D
AHZ20kKBCB8wYvBKAvjxJr1YZdcwGjZW/+s/HREORcknlADSNyx4hPpRyQJLX00F0FOCbIIVFYgJO82cIEebLvgolclF6kftQvSfREgBih85F8v8Tv4Bv7n4
PPjBtP/RSetGI4DZrBhWQRZTeAh4klEAWkEfMBJAFOEiAYQDaJqmv2pmwSXY9xOtEWzNrHQJABsfLdPSkuGeBtKAToMGzOTaWSunfx1hgkchtz1S6OrKFwqO
Yn6FApQaMBJAEbQ3jA1IAE99rsniYNcwZE1CkW+HnUAOSqABdZGkwEc5AkDqxWfPz3MB+R32mMBCNeP7Qv8lEokfbKTsKDaqtsIIsnnENyiV4UAMIsPhrGvn
5NNHdoNip9BT1yIBxA9jDdjR0TENAo0o5vB9EwwNGAIwciwJ+wGjAMzY3GfoA3jBN7FBPxrAnJZKCQ3YmIjBMrWybb8qACxEASjGQbTvj4K2CFl4RqGAzLul
9lQLDUguYDp5+OGdrAGVbTESwIZMjATwMuzejbHCMQDO+6IfbjJ6/N/U6GJQVvXivAKg0sCqdcCRl6kXktCKg6ybC84RTF+7EV2mFLEEUFWdObXDwPtnvDwr
+aXsiwPQ0FJvLFs24TjpA3I6XDPBOilA+sHTpuGZhzUgzRmPQgMaOgbMGgQBCAosftvWwLZfxAGYKbuYE+jqQnN/FIGkAZ+DCqSBOCNceKG+JmQ9NU2pA49e
+GREYVZwIaxvgg3N7D388M6U1hAGx6hACeCr+JXjcgTRGnDeQwQgsm8BRxApYE5+4Nn6GtAHUBAH6jwIQ5WNrG6HZnSmr1iLiAIvHWtK8VNDgZDUbX6ognSy
yHAQgKGfxJ8ZLbWsEUD5tX7oPm0a627VB4wDsEEP+mogEIDUUfMRRWjIwi23FMsxZalMLm2memGCK2YtOhedKZe/ih0JyBaXrHA1WQCI2tPU0WPnC0cgpuU7
vSLMEoloCtE7IwD0Pi2hZLQEEJXguJlV29C0CI+BNGCwpEXSkc4hqKsdxmOpnglWVaAQaoXnwbgIAOmDrMgFKJf7E2/NRYmVzWz2AY4wPQCD1NIYXSWV4uG5
gb6+JXJtpfgZgRkWXoXjm+DRasBIABGWAsBVXITGj78w7xhxZVEaTuSaZVxnIWpe6AShelnDTB13dmqoPv0sVgVi7XWM0CxSIUuKwHc0xChdu64byKdilJAm
TcgmywFjod5CS2YkgNc2aUWwXUP7VeMT+vPTHFwosQi9YQCwvVY7kgFU+IueYooWaMCGQaoL7uBy7AjssSgEZrNf+Sk9/37Z1RXa78WTnKJ3deDQP8s22ggA
eZx0JADDY48keq5hMUKZC2Mbt2/zXt/lSHHEN8ZllEMrkRaLADw1FkC0nAJA9ALGQLbt7qNf/ks0ggNn5NevLxSyaVemE9VEEwBEjggEdggAvSVtUgWGMjEC
QKyFiasSZeq6u5HfwIBQEBIgkNnowLhH+5FTL4oAkOPcYLwRKZEAJpaavb29vd6KthF0oCicIBsoPkD9WAkY7oThiRCjXb4ly894GqNz6oNz4KHmL9P+jugI
DUgFqgYJA5jJZHQDXRdrV/iZt9smAMCRRpF4t3Okz45rHxgwJg3Y0H9NeRiacpavSYNgdUT2gUMbK3WJhEhvmwSgkoaWTdEMIIxwyhReoA+gVIHBdasKgNR3
1dLwa6FPyJVHMVT5iUiveDpQdItQEpIWAwsNGObUXybTIJ42zUYM4ycSx6HdXrTFRhj/oHh8oneHo3ipAcPxezKpwW/diBcdE6/KU4auDC6I4SqiAiBG3UNB
CL/DnO8QaQ8EIeqLS2UxdNv8Vc2x3jYJTVQ1tYtvDyUDJXkZA3h1Y/MX8jDi6TXY4KGhoQQtD8PNk+MbRjHZrq/vAoBqEkbZqGAYJs9o+16gN6qUWyx+k8AW
sCCAUZ8rG0HkD37QcDbsiqejAURHqthJiC+RWcAAMKG9ukGjSf8WCeBxk+4HgTNOOw1DSzQ2HN8Z6As6BxhA6QOGvq8VAOYMg8pTNPEKRduLr6IP814ASAE7
dd75ijAEYM6lsdSXAsZuwdUAMP4u3IhC947sLyUwN7Rl8+QGfSJbAnEINJTcvW73LbunHrbWsKzs8XjWP/9AwzTmFgaQ3T9vnaBYakT/Y6Z6UcPvjYiD5RxL
wAsUAPJiLKHYg086Zxgb16xYK1K5viwRJd6AD0ilOC1t8Gb0WABlzUNE0H4Xi4epaUTsFl5yddf998847fDDAeAyHlwPeaFRYnor8gnAhu8grwCLn/VfXHZB
P7nZXezJdHZ2Hn54CnFSg4YbQQNyxoiUg9+ZENSAKFr1pkItx9iGUKiNciFbnAm27WvPTFy26oyF/RNjAOQztBv9TrVEYmjXTowdqAW2jWuDPVlchSuYNcJP
ityqxa354uoa5UJCxRDp2Aa8QAEgLUWQB8OC3gWSyivWrAxnolEBlZaK33Vym0RfiHBwXw9rQLHPRY0SKqmKWuOF4qlUCBrlEgzrr3UmBoIAIASLOBQEIzxC
zhfSa8EnywBgI7GttPFhWlrP2D/85jkY+ih0eQQu66RjiGECQwAG5oJpX6yiAaUVDgOIjMoRfsM+BG0IBXOUC9liAaQ4+KBHV15wwXMNxRc0F1MYQj3RivWn
g0JBAA1j4x0rFF9wOc0iFSz6UCkA0jIFrxgsLuQp9HEc7K+HVb1AASAV4hQAFf+WqhprNt4RdFapYy0IoOhFSKPJT2RtNslOGFVVodVK3XleqYjcERm8zk4a
6q1YRi00UNmHCbtKxen67wzgjBkwxHIrFi8TCkoDgFf5hRDlK6meQgv53bprWQ74I6GVHwxgQ8OV3w8IH7ABQM8HFA4SjfoENWDOzZrJo/21SeAPza17uA0h
LPwuTv7GN9ZctWKN64baYURHltyj5+vA62gHdwBADtD9aOQ64i8/KwigHEuSvp5tN6xrEwB6ob2qAhnAMyfTrxFJoI3tbhM3/iQA4KKp1GYVjAS4GYtaHoXz
8J2QCyiko62tIyX2byBoIscO4QVy/CyFSnhCvO87pgkDUS92kRvIaxCWLTsN/zYDa7GQOBa5cb/1gQMM1oDwr2UlLrASnQTXbGzXsizUWru6um4VDNJWBmr0
V+wwXCShGyIA5FKDb4VZQqW4TBn51UAuZDmNwO/ZNoSQiPfw4IMS/dvurmHAKBQsU+bRDxw2roGZPeww8Ncj+FPXuqbT6Z/9lIY3h3bTGQ5U4QIaEI3F6Gz3
FhGFbS9lA3EkwHsmykZ/BvBHvJw30gYDwH9fW3lEBfDUV4vYIhC0Zlw5xVBmu1SXPwmGIFI0XdeS//zGG7TNCruvpOBdv/XWW/HW463wF2AkkIKpoBPerRtG
1XIIwH/4h3847R9YG57Wyfvbgk6hMMGuAPD5r9Maqw4kCRsBBKl1zEMYTqGrC+108qMg+JMEUjdMcwApCpZ2WPAXBrAFxiXoZmzBIOnoFwJGiXCgkIvetsrC
iGAovcapb0VWrlmx4ndH3uc4PfdhzC3Q5Eeoadr3D/1pXx8dhsNGoloYQGz3bRfbjHLRC3vpTIUHoNKSwAC+Ko8YSwT9Xy2Dpzvl6cJrCoBnTizbIFA0wUN9
eDU1akUUG1mDgbIvmp7T06k3Dj982bIZM+RSIWB0vxBJoL8ko2/JfLpRgzKAUcWF6XzX/ffff9o/kBxz2mkzoGwV55KeFInnA274HWY+edVrZCDeQafRa0ax
2tPzrW9961u0mF8ut6LbZKIYTfFFcw2Y1tLtGOfnnVtRGrAFn+3ADQ2qHDlN7pmPRsiDzyy+9rLjrqSL85EaMCgbDeO+++7z+ItcHjh/Pt9F5X1E6nbVNlJ9
sh0wF7UxH0PDugKg4gUygMpIZigTkym7aa1SURemnPrHX+BiMDwYsd5CzGOyo274C1mX+G6ipyzxD5r+RE433zj8cFrBAYj+O5QZAQgFSMavYFnWOd5uhCVy
wt3EuOLMYtVy4KvlT/uH//bf/tt/+wesJOrs7E15Sw8IRdFRCocbMVT/OdVq0S5jJ5J3VdPr7BI+oYlO82K9KEdFa+KcA2tBNRXtpdEaTTBX+w09l6YZ6lgA
UdVQFzcO01WaPVpHFNHcAO2RWWwfPOF+HPFo1ICZnL8expPqffdJ/deQRMenDSMY9HmsYRKErooI8fJ80tOLIFDQ6es13wtkANVCXCAIxpYXXknLymjrhudP
+ChdyLRdTRQVxNvJ/FHwI28zndcAICdcoAHbOyje6OqqnH+aBDBvOfnzIfhVi/V63R9F8YpjNJFWFXO/VtXyNWBBdmjLxBDDhefFlXfcBynamZwA0GfUq0zz
+TvMJkNoWlRk11UAUbzWRgIQQYedpg2/sQCicUC9dX5joVTaNw9QSmZxxplxDFLaRZxcDWDaYINDElXEob2cfKnFgLaLApAFGrDhaJcgUGai1cZUAvDUQCE4
kK7P6di+VygUfjJ9Q/+2KT3dxZkzy7joartpMabGAAr+6GqimAy8ItoFTLZqeq5d64BFxe+E0W+OwHjfBQv4q9fFqpMFctc+Z3qgjKwaLVEwnC6y3bc6qgkW
6owB9C4VomZWtVvKPFPvbetqVIKi3E+kBURYYJM2mMtCQoMGFO8gAdiJAdE4EwwCleXfyME4VvQ6jj0QMsEZuzLjtPu76Mxc6D5OxqYNReqwgCri2St3C0mh
M4CYFkVEEdyt70cduVwu8mgrq0DlTo/nBRKAZwYKwernBZdakynaLXvH76assnq6Z9oAsKVs67QFV6bfuEtOM3K2rue+xP7ivNfVWokSHhCA4l2mdQMRANZt
u14/+Pe0zeFEmhLzsix8sRDbnIpGzXIq4mx7Y5cCNzCDGur27N9uGYbdUiYvUNpcpbvaX7KJb+ETEnEAmtms3HsZBlBqEDLBvd5kFB2sDpdvy8pF8gVIQu8H
BUg/I2M7t95//63YsGq7enBFlk072tQugjCAofX5Ym8THaeoYYdv6LoDx7mk/+TZ9ZCEM4EtXiAcBWCAwEw61YmWqpoBs4erx3T3s4y3UdkX6KlAw2iXB2Ln
0R6PoPtHQnVquYWTCBQbV7D9Qgg04OQ/8IKsE4/AXSMfQBpc5w0IyAySxQ7cEVaFCp/cDdO/0jDq2EOlrJqLBBBd0PJ4hLygg1tyQgOyGuYzDTxNG9jOxgii
YSZtKiYY/SBhADPl8sFyodUCrFiIGQbeExEa0CrcSgBmym6wKRAAegT6tRoBYaDI4d3v0rA3kY5T1GgNUVAFBjQgSagfOgJAOR8XAWBQMkYyVTEdxzCqhjHo
nZzIlHMuLwLn1lARBdM7JEuM98YB2CGmByDgj27QiE3K8ry6Ua9Pfn4R8/ehwix8+BSsBNU8cSK+M27tUBodcC/RGeMVyEqUcQHe2+sQBlAMtqiBPffl4+fz
yUIJoMgLRJtg8odr2BDNS87dmIvpmbLcnkzDmPtsgGF+yQQbTteM+0kDGsEBT15U7scaataPBs2D92vofpJm9vYSgDUs4wjFwBEAehQGmgK9ajBENKaOBCCc
QDgxxSLGqxVfsYzWSJwO4TICNKAwV16fmd+xGhJoJSpH1uQRgyBHMLEAUGxTuoE/e+r4h/+AKoORlWD0uWhmgQ5pT/+DXbaLLm+QVh1FlohCitezje02vFUE
C0SgAc9rCiClYWqVArUu02Rw9Km4so3OAciCS+ABxk6ue8Lvrm0jWly8OOL2EgG4uF4rnHZal2NRbk/VgQAwMFHkRR3inxoB1LJJ4q9ghg2wSMJIESY4BsCA
MypaEgjAP7JZjYrpSZlGdUuLzkbvXYOSSKVwpsPr7aWe/WgRoYRXzGPhP8VwSSrpitGGRGLJ1eCPx9EFIl69I2DiQ8KP2Iq9V2ahkL8QBJ75nGvR5iIAqORq
IgEMa0cQKACEwpabL+N9QL1WoQ1VIwB47WXU+t3/11qtFtMIiMERaSPZD/AOeTRmbSgPk7GrldNO66JV9lnTVFf12rylMsydlEgFiPNkcFH1HBY7xllgzwmM
cQUDG5VYBRKAE0+J4Q/XGfiz1lhytFkF0lYWPpyOozIp5TJ5EwApgdggHkGpVNLriEYLQkFmVlQAw4/QACD+YFp6do4BzC/Hr8pb8rPIrsivVyYuw6LaZyzX
5L02UPWVSkX20I8E4PkOOk9IA0b0MGdsuzwZycC+TQA1bn9vTvTAY6szXTeDASEQo5f1ZjJ23Vk249au/PnkHaumXQ4medFSAMcwf20wwElhgS3cd1U7EfgM
rSqKEmysyakcfdoHcHITAONab9FPmdbEWTa8cZoBU1dRzrLtMYAeQwqAQ7uxtznU6yJ0YTDCCStAOiSXhkesAJg4r1IoVHjhmvgG/BLRGjCoA6UCFAC+Li81
ILsTuSLa1Q2UlREj1WCEo4eS0L938Jor/rybLp/GtaXnUPrEHR1+4qkk3ddGj0TjnjbWgBm71rXMB9A7/IsI2TvVFSFNFCCm0WmzrfdFtGEq3HblSSOASiaw
pYV2RkMDNtvMFisBAGE82dcyK98WrhEOfsSaYGW/S4QVBV9CA/bvRlRSCNJF+lAYbfE/oSkPzrK0apqeK2P5PcwHp9IPo0S3aZL/SQhOaz4lINxA/7qOcHbX
yd8TF5EjATRc10RJB4l1tNn5k2GhOM92tUoFpyDCrSuelF1c0KGZLLE4DtqPaGyYjeNSCMIQjLDnz8dorGkoI6H01sVKCMB2OqLEMTDWceDvG4MQ0Y0QYDGC
v6C/QJ3R+w6gmA1HwYuWwvv9RX9+Oh7AoPwf/4fkSITVHoDbLADYGwAwwCyhGG070WWq26Q7ZnkAUtuRZRl23cAhdQAoo5HIGEYpc3NGkVoDsX1fxiC4fy0B
RBeCb9pc16CN5ufj3BIIjF6NUNZdHCCpOMFtkoqU2QUUS46E6K5rpKECQ4ad/aVMxtZrZgVLDCh4yClTtzDoLH4EjKiJhLtbvDpbO72rdJ7xfDQjhQHl9E0j
zrSeMZ2mQzVKmka1wdQTAwCb7CVqpgGfYBPMAHpvi3oVIzIP3Ux8Hy/ZTlNx8K/CAAYegLJAMQCCv1zOzaLHznGcXUTM0G7wRwUCTGTMnRuDHdlf+jt/dpk8
QPmb8r30BTc8gocTAAbfB7wz1Fq4vlChXT4xAGZsF7oKJ8ZiQkFsLTVc7FdVhK4CZDH9Eyq1CQARQGbnI4Kj6DXne6AZ2+CnqjRe+Q2MVLVgBrnJvkI3yHEa
M9yGAG3I/PmdanLdhWhJCxIYAJAKwhO8ZsA9lEzmCV3GwDJ+NQNnAROH7jGAvm9ntudykw9KPNvd3T1osabyAxDV94seL2GfTjNyrpGdhQWSHoCJ67DIAF0i
tBFeEwBG5aOlZpS5aPkic/q7Qj7gDZcU0DXRHMAuGEGrZuBaRlSqASv/Cl1mLW5/NG0PtGhltacFDRcEGmYjgKIUwgOcrx5GN9M5Es8JR5AyGEoOOjC6Elj6
3N5eq5kV4q8LTcINWUKRv/b5k6UjPsCGXWmqDgwASMnoCYnEqdfGTWQ2E3zA+IIwRcHIwFRM9ShHIiGyMDcH8tEKPE10YRJjpf/y91t/iXpv0fIzfIJRz2J7
+bsgiKIKrGOfN/hDrYU1IF1MtxzoQCTTCcBp06Z1dEzDnoaIeERkAkV7Ke+noeo4HUuii5YxAOKLRXM1EYgrCNFpPtswC42bhBQPEOuC/W3plmVlLcMtl3XT
TJnZcO5QOoGZxYvtV4eWn5GnQlEWHgETmLH1dupJFTcLVSMa3DrebtTMSgX8rRcAhlxE0dmKk3MsXCelUIneK1OTuwJD1WCRjJ6QSFzWZCa9aRDSLgAUIFUq
FVmdIvlHmp+8+dvz5jULh2PETOv6/zd9+Rk93dVi0R3MZoUWlAD6RWhv0lhVk7wCDqcuensL/N7dMiSctiHufIAOLOvpbJZOo3dgVY1gTUAtY5MkrSfyTjrT
VbBKoXD1HgDIHnysDaYrBAUn9px6mW6IWdlZEJP+K5vNrvzRj07YNB8jzRGWWzR22v8yfeBirnOalptO89JBhMFyTSBpQlkaZrUo7rVyoQpNHgJAZNTDdRK5
cl/TkGrS60qzK13yQCmSV7VxrTiY0Pv0xwHgl/YOwO/pbXJJC0mlUnn6z14EjNVsvbhsQ7fKg0W50Qh6SDZefmE+X+opzpxZdAEK+3tSPN7khQjfa6NJXqOd
NuV09pqDgwDQ2z+KbVbw2yzDhjOkgT9R+MU3kg9DVQ9ah8UbAmntJr244I/cqqvpdz2LLmYIE9zgihsrL+GuannXJRcdhmTKdq1Si71lXTZIpSCSkmLSSvO+
JUs2aWkjaNhIGEBbN9bw7wsCaZYcz4A0YGCNq9+N4IdQXCd1zj//fAYQJZ1QCpBSMgwqXbkp008tZ8r4j61LAnltFndrBU3AJwAg2ktHcACjljo9obdBywAK
zIGiJHaod8Q0wb0dnZ2ddHBw3ouR0EUlo6Vx7dCyZuFSLNg5eebMma6Bu6vqbl5F/CyeWGHK6q+9HWP6BXPQNQYHBwf95QPX7XSsnh6n5BTLdXEfmJcLd5je
DDrzN01Zpkkrl9jEkFN+oQeg9AEbQ8Hjf/OnFwAgrxSlRDO9Sd7Lze3LlLSrZOtUXZM99coX2TWoPbBHOM/52te+9rVZ2WdOP/G171zxhTsMw6UjCIv9iYrv
PcHFWNcw7uC4C4KdVpbh4i+QXPGfLu0RVpoRCCrRrgQAjzrqqPz69Y4VGMfkQNkDsIZLc7xeSGpfAEg7ErhjOgrAz398QrOtHE19QCqEaLhEgFF4APgdhT8e
MEylUpyVubdJSrBRoMLARP7SS/P5EuIQA4cEPYczEJN4h3I4cFX3X5qVzoJjuCj+Ghv9IeuhXat6enosx+qp8n1WshRCCXru9DQcFaNjiPzWiDQnJewwuhkE
sHEXFh7oZ6ux6WDCJLruTAC6wXJpDnVONJ7hFDYZMTVnQSVfG4EU5+FUAAuzXjpxUtcLNyR+g60zNPZD0u438uEZUCfudaQDS+QMDxqGSyGv8nFR+BNHRPiA
a6321ym7jzw/f9RRR61fv553okb7gDXTqeGuNw4D10WayKiZqd7Ozn/mJR2iKTqkAT/5iQmJzx0cXwdp7gJSrzYARDd84WlV/yXEbspU6l62yvcqdeGQLY0C
kDRNIZ+/NF+CgrGsQb4T0ph0YQAVezxN3M9EpIA7BcWZM/ECq3PNQ29/twcIUhuOALDCAPrhHAS1Nz+KM3AYG+kS6h67U2pAnmUMmC5aHpXNYiPNbZMm3Taw
/Awy1GoQGxTZeZ0NLldFMs0l+ysBfOGFF1445gjIIzfeMKGra1Lfr0gNYGld4IUga2Fq36drXENX7sQEA8VLuK5AuSSfQLo4IyIREWnrtDRz6kUXDU098igA
2NWFp9/In7DAmJSo0pU03CUgMc0KLemAOy8PKYlV0b58ZoJYirCnQtuuk0kNp1hSqd7OCR9R1R8ApBaWCvuAsMLKLqPolIri3vGyKppCBYD07jEoSkeCDMCV
AFgUa0UwVsEiz+pM5Fvc0FmqJ6cQgaKNEOOlFXP+8WL1n8xqkUuOTy/d0gEGFN/Bf3ScndcpAPKgojd9BKGPkLdybQud160WuSsG4iWVi/Wia1g0cQpAQ30l
tm2LK8aFQuG1G26DPHYiJJG4bUJXV9cjRzL73idHZgzo5Zz/Fxl5XXkPTjDg6qKFz6ZJvm8Wuxv4abtAnSMSYZFr85fQ81+OjVjru/JsgUWuWphfTmZntVrW
nH/kxo3GxsmTeZUt+BMApuANybH1sLv66X0AEMovmUyiSpE64p/8bbos3ENFUbAg0LfCARsa1ZZAt+iyDCAuX9ILh2pBKnXzQy8efbySFfTni5Jz6QQTvRVE
Cy2SpfNY9g9/EFpzshUEykbYys03f/E7S5d84NDv89oh8Tpfj+YO27ZJ9cH9QjoZKsSwHOdKDqoRhMhp2oAgW+gvPaUDzxZuJRXxgQhJ0cC5aJgvdCtClAo8
NmiZm2587ZJLbvSuZLMQgNjVx4dCPQ69JcQiBCQZGr6cCMTVWVisXu47ot0hEnxqeDBccVN45WH8+Tlu0v33z+nKOw6nWoIJRAgmCY88b8lhK1asWHHQQSvW
QNb+bL5ZwQ8iJzAtZjYbgpCWT+4lgLTZieeCMQp0vDC0ikgAU6mHBIG+EY7JKfshLl6XtAb+Ljzrbsuhl41qSk+/ePu8ebfffvuhbwLC499882bp+fHVcxJx
YKtCqY8qALxWnT1j2TqVrxkS5YUP8cdkNREIhjEEDJVG7wYHvugq4O46wzjnOpHUCUTBGnSBEHwGlK27iOedwSpYCRY0inW7WAWAcOLDpY4yaUCj9nJfYsGC
BSH+BICzjofSUoth/BI0XIsfPmsHXsZ8nrnoJE6F1obixS1hmmYm2egfrjtuwv33w4XFCjCRqfGqb/yTsi9dFNonOP30vp9QEIpMiOnbexqOzmTE56yl5bN7
AyAVupGOpUUuvanUzR9QbuIKwUimqIQwgX3rgmeiQ64fQykjAnoN8vn8GQOJ/qvIeBB/V3uDwrffvvTQD9x+e2Le0aIVTBxv4gNv4ryg41iD1WLRvvbV0K5V
SP9Vq8CfGD9/6F76uD8jOv3pyYhkPtc9HETOcnTWP7O2eYdMw3B7gGbVmEFSwn5dcuEZcCbYCVQxKxYxA2pYuChHAErTLH2ydE3TvFNPIZlA8/vHi4qaVE8+
I6Hd8iCQPm4SQNM00/yD0CuW0yms5KYHdWvMYxPmzMnLj563VIEVLroqsw88E7XO8rZL6AfRORneg+utDqK1TS5GBT4zIXHQnrh/RC9eJioH8AqzIx66t5E/
WkgvS3Ef+vK//uu/fiTS2CppPVHEqcAfkwBejC7S4cvxwhF/YSWQSNx+tFyI5B21zD7w8tIlS5auo3TfYLFYbFi1ygRu2+04ebEKRACoTt8ls9Dxvb1oajYd
q1atVu+7jyIJ5czf8Fk7dlAekO1TEEBfAyYGFt65Y8eqjRs3/vCH33z1Mimv3vXKU08d/NTXV55zzsaNT2EOy+PPaxY3TfPlmLuBkyjDbSrWV/wjcY7XMHSQ
cPPldOaNAYRDS+URCvEJQNhg+tPgmXRKx2JOVT4sC5nfZKr35iWR61QXPFLoAn9gpPG9p6um7nMfn9DsPkNY0MzN9zqoGgACj3jo3sB6HU/6fA3Y29t7xId4
4R7t3ePNe0Hxe/J9AC3RRJpIDJ91Rj54/NyX25duWveVrwi/D7JOvB5DV1K+ufrU78OaQ8rQrt0vvND1woQJk/50G/0Z7T9imf/mm0fPT6ERuIIb7JhFBoGW
ZawMnTkdHurvX/2rl156ZvXq1aev7r9o9UWQ05esUwEchSw66NRTnz/hm5CPrgR/lV5R1Io525u4DZ0GV3/oN7859Oc///nPf/azn/0M/3v00Rs9UsIngROJ
geVbrhY7R3rpqC3DJGMf6n1ZJ0MXIRdTEok+eyQYmuXuZwQu5keif7kFWxzHOV+sllD8K/num6Z59OmJCZddO9pldJlMOYdTMfT+8ChG74e+HI0fLK5cTCSg
84T0srd/Tzwdf7qocvMXv3Pe2rV3rDSMErXRkwwsfy1C/bH0fWD1T3/1q1+hLGWa8/1y4NBuvGrn8GRdtAzd9qdJf7qN6VMBnH/ekttvP33JQzTyhCKaGFa/
z1q1Pf6MaVCW7iGAUi644IILpk992Swgiw6R00+NcuPVhUtuIKvwhS98YfXq1au/QLJizZoTvklkBTUZy/Bm3CR0nEIn1hyoWxLasTJF08ylIeIXIgbk6hG8
C5ralgGT7R4ducw3kRi63Mnnz5dDZiSBygNPNUx4LrYQxwntctmWnYUoR5jw++iDWak8/ZMvB7fbqdL35++8TtuzovhTBV9z881PP/366z/5zpK+vr4r5s27
om/69OnT16y8ZaHyiI3WNyR9fX1LlizpU168/qvuPmd7fxP+Gh5iCT0ChP6KduYRf0Va1vH1323rb3pITZWlYun53knfa1gRhvTTfP+CTVgW3HBDQ2jCcsEF
P1i7dq26gFKRYUrIFLpMJKVVQcpJ074S3l6OUgolIhjCHiwQkG05uTI2okfKrvOhAakRLZChYkE+oT+RmBC9Ht+LVKBkfe8K+NGWcMhP/hxK/YXlij8/dHM0
gD/+8Y9/zBD+eMJDL75477x5865oeLDpTU4mv0typehbEAA+/uye/Nyl873xrL2R216gFi6jdnecBd5rGb6HYpGCGeKPD6CrRSMhQ7s5icgQMofitP3xPxSz
i43CRWgkIlxX5JiETkMrI+KvRYnEhJOxaiMkWO8hhLQeshBkIwsFD8B1YT0dJfPuvffeL4fkn4Lyj/PijPgYEBRROctXLH798d9u2KOn1Md53L2VIcy7g4m9
OijTVJAXz1OHFqmiGrWyiFUJ7cp9ZV+GKIVTypfyHoMm9jGaZvbQD8T+rOsAIKIXutXtJTmZPwngR6njjlL0AX9AiiVzGp4Ujli3dN9e2/eMoHXQsmqr1q64
YA8M+f6Ri+hId+SVvn2VoXsABr/DCHsrpiZvX5IKbLhMSXHgnTv4TKZniinfpUT6DSJUIIlY+ETSzdLT82QiMeG3g4Pcaou+kCjxyRPy+g1jWGftX+nfvtNa
dc7Uw6ig+i7LRYcdiXcllEjZL3JDvuT0VItFqD/K52KFF2dwqBcw4jIlEBy4mJoqUAqXAbGVldPRUTLEPrQqshpTKn2rVCoNJxITsLMM/XKSPcrj+qLiNx+y
bp8cm/ea9A/19/cfCPwSicRFF625446YMGKfZODCQgF5PRkN4GquLPM2ARDJzAvPuHAnKTT5zWubxmTIhFHuu1FA4g4ASGdWGEAfNgmg1y+C9MZSPzocl/ew
DF9eosI0+OPWCPyTJLC51R9YuH0j8BNRcESeMShDV8bwRwBergDYYGhZLAfkLQ2lN8blvSyiekj6T/bmhACMT3VOX2sY8Oc4C/ND9chTpAxv3sK79cNSKu04
axhTcTTWqmYLKdhFtItizfzd75Nw430kW/J5h/a/UpDN/V/BdsZoH5Bk+h3CcBN/DdeLomRg4cVbtly8fOHyLVsuvPDCLRcvHyABfQTgNh69FUL0FUShorBp
iZzkGZe/FcEmdKtarCL/wjC5+vXXB5oZmwG4UqZHXPeHURcEm8rAgFfakjIh0d+/7UoH+1dlhQ0EcpZ4QrjJb1ze+4JzW+iNrStt0Ndff/31Aqy4NIwQH0Bj
z/mLEl5STp0j0H5sf4UK/PE4f3+DQgA61aJdd7m5BeHH9deLJHA7GqObeHbT10gVuHJFw/3KvREGcGho1y3oN6d6RwEFDyjASXvzgOMyxoWbs9GdjfEAgeD1
XIaAQ1ivH9yMrIumr0DP84r9lR+SF9MTQ9/BJRgPwN7OH08aV4B/i3IbxkSpNkEDmkLzcSWMlpHaOHf9rokHYCKxZOnS70Be+85rr33kI5OadLqMy3tYbnuh
q6uEuNNiDSgCEQwlEYGu+9HY9oJ3QBQAx+X9ITSegpCTexEMGgNhAPkPQodR31kZB/B9JxdTQwsNvwgARUIa0+hYqDNidnl/yjiA7zuhSojjoNHbLVI2xiXX
DyfksGZu6mhbvveLjAP4vpNhGiVFRwt36dXrddumSTMsIwpdMH7HZRzA958MY86VW5XrRZREaPwZ+q9Wq00N9+O/wzIO4PtQNqO32XEMFOS4rwobH7JWrXbk
1He792wcwPehDF+ez+dv2bXmrsc3EoA1bm62Vr3r+IlDNePyPpOB5VuWDycSizasWPPbNWvWTH35gWw2O3/TtlFP/O0/+f8BzRglmCv16LoAAAAASUVORK5C
YII=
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
	writefile("tpd_logo_v5.png", b64decode(LOGO_B64))
	logoAsset = ga("tpd_logo_v5.png")
end)

local LOGO_AR = 640 / 242

-- Text logo scaled to the given width (the height follows the image ratio). Without the image the brand name is drawn instead.
local function logoView(parent, width)
	local h = width / LOGO_AR
	if logoAsset then
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Image = logoAsset
		im.ScaleType = Enum.ScaleType.Fit
		im.Size = UDim2.fromOffset(width, h)
		im.Parent = parent
		return im
	end
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromOffset(width, h)
	t.Font = Enum.Font.GothamBlack
	t.TextScaled = true
	t.TextColor3 = Color3.fromRGB(235, 242, 255)
	t.Text = "TROPA\nDESGRA\u{C7}A"
	t.Parent = parent
	return t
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
Move|Mover|Mover
Search...|Buscar...|Buscar...
No results|Sin resultados|Sem resultados
Players|Jugadores|Jogadores
Server players|Jugadores del servidor|Jogadores do servidor
No other players|No hay mas jugadores|Nao ha outros jogadores
Refresh list|Actualizar lista|Atualizar lista
Clear selection|Quitar seleccion|Limpar selecao
Selected|Seleccionado|Selecionado
Teleport to selected|Teleport al seleccionado|Teleport ao selecionado
Follow selected player|Seguir al jugador elegido|Seguir o jogador escolhido
Spectate selected player|Ver al jugador elegido|Observar o jogador escolhido
Speed method|Metodo de velocidad|Metodo de velocidade
Jump method|Metodo de salto|Metodo de pulo
Auto|Auto|Auto
Property|Propiedad|Propriedade
Velocity|Impulso|Impulso
Bunny hop|Salto automatico|Pulo automatico
Utilities|Utilidades|Utilidades
Low gravity|Gravedad baja|Gravidade baixa
Gravity value|Valor de gravedad|Valor da gravidade
Unlock camera zoom|Desbloquear zoom|Desbloquear zoom
Max zoom|Zoom maximo|Zoom maximo
Custom time of day|Hora del dia propia|Hora do dia propria
Time of day|Hora del dia|Hora do dia
Rejoin server|Reentrar al servidor|Reentrar no servidor
Rejoining...|Reentrando...|Reentrando...
Effects|Efectos|Efeitos
Intro animation|Animacion de inicio|Animacao de inicio
Animated border|Borde animado|Borda animada
Glow|Brillo|Brilho
Particles|Particulas|Particulas
Light sweep|Destello de luz|Brilho deslizante
Floating logo|Logo flotante|Logo flutuante
Button ripple|Onda al tocar|Onda ao tocar
Background blur|Desenfoque de fondo|Desfoque de fundo
Icons|Iconos|Icones
Tap to skip|Toca para saltar|Toque para pular
Move aim button|Mover boton de punteria|Mover botao de mira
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
	if EX.selPl then
		-- a player picked in the Move tab is followed; nothing happens while that player has no character
		local ch, _, rr = getChar(EX.selPl)
		if not ch then return end
		r = rr
	else
		local pl
		if EX.followPl then
			local ch, _, rr = getChar(EX.followPl)
			if ch then r = rr end
		end
		if not r then
			pl, r = EX.nearest()
			EX.followPl = pl
		end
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
EX.humConn, EX.hookedHum, EX.fly, EX.flyFail = {}, nil, nil, false
EX.selPl, EX.lastClock, EX.lastZoom, EX.specOn, EX.specOrig = nil, 0, 0, false, nil
EX.mine = setmetatable({}, { __mode = "k" })

function EX.near(a, b) return math.abs(a - b) <= 0.001 * math.max(1, math.abs(b)) end

-- Writes a value that the game may overwrite again. If the game changed the property since our last write,
-- the game's value becomes the one that is restored later (instead of our own previous value).
function EX.force(inst, prop, want)
	local cur = inst[prop]
	if EX.near(cur, want) then return end
	local m = EX.mine[inst]
	if not m then
		m = {}
		EX.mine[inst] = m
	end
	local rec = EX.orig[inst]
	if rec and rec[prop] ~= nil and not (m[prop] and EX.near(cur, m[prop])) then rec[prop] = cur end
	EX.set(inst, prop, want)
	m[prop] = want
end

function EX.release(inst, prop)
	EX.unset(inst, prop)
	local m = EX.mine[inst]
	if m then m[prop] = nil end
end

-- vertical velocity (studs/s) a normal jump gives this humanoid
function EX.jumpVel(hum)
	local X = Config.Exploit
	if X.Jump then return X.JumpValue end
	if hum.UseJumpPower then return hum.JumpPower end
	return math.sqrt(2 * Workspace.Gravity * math.max(hum.JumpHeight, 0))
end

-- WalkSpeed / JumpPower (or JumpHeight) are enforced before physics every frame and again the moment the game writes them.
function EX.applyMoveProps(hum)
	local X = Config.Exploit
	if X.Speed and X.SpeedMethod ~= "CFrame" then
		EX.force(hum, "WalkSpeed", X.SpeedValue)
	else
		EX.release(hum, "WalkSpeed")
	end
	if X.Jump and X.JumpMethod ~= "Velocity" then
		if hum.UseJumpPower then
			EX.force(hum, "JumpPower", X.JumpValue)
			EX.release(hum, "JumpHeight")
		else
			EX.force(hum, "JumpHeight", X.JumpValue * X.JumpValue / (2 * Workspace.Gravity))
			EX.release(hum, "JumpPower")
		end
	else
		EX.release(hum, "JumpPower")
		EX.release(hum, "JumpHeight")
	end
end

-- If the game ignores JumpPower, the vertical speed is raised directly one frame after the jump starts.
function EX.jumpBoost(hum)
	local X = Config.Exploit
	if not (X.Jump and X.JumpMethod ~= "Property") then return end
	task.spawn(function()
		task.wait()
		if not alive then return end
		local _, h, hrp = EX.me()
		if h ~= hum or not hrp then return end
		local v = hrp.AssemblyLinearVelocity
		if v.Y < X.JumpValue * 0.85 then hrp.AssemblyLinearVelocity = Vector3.new(v.X, X.JumpValue, v.Z) end
	end)
end

function EX.unhookHum()
	for _, c in ipairs(EX.humConn) do pcall(function() c:Disconnect() end) end
	EX.humConn = {}
	EX.hookedHum = nil
end

function EX.hookHum(hum)
	if EX.hookedHum == hum then return end
	EX.unhookHum()
	EX.hookedHum = hum
	local function reapply()
		if alive then pcall(EX.applyMoveProps, hum) end
	end
	for _, p in ipairs({ "WalkSpeed", "JumpPower", "JumpHeight" }) do
		EX.humConn[#EX.humConn + 1] = hum:GetPropertyChangedSignal(p):Connect(reapply)
	end
	EX.humConn[#EX.humConn + 1] = hum.StateChanged:Connect(function(_, new)
		if alive and new == Enum.HumanoidStateType.Jumping then EX.jumpBoost(hum) end
	end)
end

-- Runs on Stepped, i.e. right before the physics step.
function EX.preStep()
	local _, hum = EX.me()
	if not hum then
		if EX.hookedHum then EX.unhookHum() end
		return
	end
	if EX.hookedHum ~= hum then EX.hookHum(hum) end
	EX.applyMoveProps(hum)
end

-- Speed fallback: when the real speed stays below the target, the missing distance is added by moving the root part.
function EX.speedStep(dt, hum, hrp)
	local X = Config.Exploit
	if not (X.Speed and X.SpeedMethod ~= "WalkSpeed") or X.Fly or EX.flingOn then return end
	local md = hum.MoveDirection
	if md.Magnitude < 0.1 then return end
	local st = hum:GetState()
	local HS = Enum.HumanoidStateType
	if not (st == HS.Running or st == HS.RunningNoPhysics or st == HS.Freefall or st == HS.Jumping or st == HS.Landed) then return end
	local v = hrp.AssemblyLinearVelocity
	local gap = X.SpeedValue - Vector3.new(v.X, 0, v.Z).Magnitude
	if gap <= 0.5 then return end
	local dir = Vector3.new(md.X, 0, md.Z).Unit
	local dist = gap * math.min(dt, 0.1)
	if not X.Noclip then
		EX.cp.FilterDescendantsInstances = { LP.Character }
		local res = Workspace:Raycast(hrp.Position, dir * (dist + 1.6), EX.cp)
		if res then dist = math.max(0, res.Distance - 1.6) end
	end
	if dist > 0 then hrp.CFrame = hrp.CFrame + dir * dist end
end

-- Fly: a LinearVelocity constraint drives the root part (falls back to moving the CFrame if it can't be created).
function EX.flyStop()
	local f = EX.fly
	EX.fly = nil
	if not f then return end
	pcall(function() f.lv:Destroy() end)
	pcall(function() f.att:Destroy() end)
	pcall(function()
		if f.hrp and f.hrp.Parent then f.hrp.AssemblyLinearVelocity = Vector3.zero end
	end)
end

function EX.flyStep(dt, hum, hrp)
	local X = Config.Exploit
	if not X.Fly then
		if EX.fly then EX.flyStop() end
		return
	end
	local f = EX.fly
	if f and (f.hrp ~= hrp or not f.lv.Parent) then
		EX.flyStop()
		f = nil
	end
	if not f and not EX.flyFail then
		local ok = pcall(function()
			local att = Instance.new("Attachment")
			att.Name = rname()
			att.Parent = hrp
			local lv = Instance.new("LinearVelocity")
			lv.Name = rname()
			lv.Attachment0 = att
			lv.RelativeTo = Enum.ActuatorRelativeTo.World
			lv.MaxForce = math.huge
			lv.VectorVelocity = Vector3.zero
			lv.Parent = hrp
			f = { hrp = hrp, att = att, lv = lv }
		end)
		if ok and f then
			EX.fly = f
		else
			EX.flyFail = true
			f = nil
		end
	end
	local c = cam()
	local md = hum.MoveDirection
	local vel = Vector3.zero
	if c and md.Magnitude > 0.05 then
		local look = c.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		local fl = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
		local right = Vector3.new(-fl.Z, 0, fl.X)
		vel = (look * md:Dot(fl) + right * md:Dot(right)) * X.FlySpeed
	end
	local up = 0
	if UIS:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then up = up + 1 end
	if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q) then up = up - 1 end
	vel = vel + Vector3.new(0, up * X.FlySpeed * 0.7, 0)
	if f then
		f.lv.VectorVelocity = vel
	else
		hrp.AssemblyLinearVelocity = Vector3.zero
		if vel.Magnitude > 0.05 then hrp.CFrame = hrp.CFrame + vel * dt end
	end
end

function EX.moveStep(dt)
	local X = Config.Exploit
	local _, hum, hrp = EX.me()
	if not hum then
		if EX.fly then EX.flyStop() end
		return
	end
	EX.speedStep(dt, hum, hrp)
	EX.flyStep(dt, hum, hrp)
	if X.Bhop and not X.Fly and hum.MoveDirection.Magnitude > 0.1 and hum.FloorMaterial ~= Enum.Material.Air then
		hum.Jump = true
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

-- Spectate the player selected in the Move tab (the camera follows that humanoid; our own character keeps working).
function EX.specRestore()
	if not EX.specOn then return end
	EX.specOn = false
	local c = cam()
	local _, mine = EX.me()
	local back = EX.specOrig or mine
	EX.specOrig = nil
	if c and back then pcall(function() c.CameraSubject = back end) end
end

function EX.specStep()
	local c = cam()
	if not c then return end
	if Config.Exploit.Spectate and EX.selPl then
		local _, h = getChar(EX.selPl)
		if h then
			if c.CameraSubject ~= h then
				if not EX.specOn then EX.specOrig = c.CameraSubject end
				c.CameraSubject = h
			end
			EX.specOn = true
			return
		end
	end
	EX.specRestore()
end

function EX.worldStep(now)
	local X = Config.Exploit
	local L = game:GetService("Lighting")
	local fb = X.Fullbright
	if fb then
		if now - EX.lastFB > 0.5 then
			EX.lastFB = now
			EX.set(L, "Brightness", 2)
			EX.set(L, "FogEnd", 100000)
			EX.set(L, "Ambient", Color3.fromRGB(190, 190, 190))
			EX.set(L, "OutdoorAmbient", Color3.fromRGB(190, 190, 190))
		end
	elseif EX.fbOn then
		for _, pr in ipairs({ "Brightness", "FogEnd", "Ambient", "OutdoorAmbient" }) do EX.unset(L, pr) end
	end
	EX.fbOn = fb
	-- clock: a custom time wins over the midday that Fullbright uses
	if now - EX.lastClock > 0.1 then
		EX.lastClock = now
		local clock = X.TimeOfDay and X.TimeValue or (fb and 14 or nil)
		if clock then EX.set(L, "ClockTime", clock) else EX.unset(L, "ClockTime") end
	end
	-- gravity
	if X.LowGravity then
		if math.abs(Workspace.Gravity - X.GravityValue) > 0.5 then EX.set(Workspace, "Gravity", X.GravityValue) end
	else
		EX.unset(Workspace, "Gravity")
	end
	-- camera zoom limits
	if now - EX.lastZoom > 0.25 then
		EX.lastZoom = now
		if X.Zoom then
			EX.set(LP, "CameraMaxZoomDistance", X.ZoomValue)
			EX.set(LP, "CameraMinZoomDistance", 0.5)
		else
			EX.unset(LP, "CameraMaxZoomDistance")
			EX.unset(LP, "CameraMinZoomDistance")
		end
	end
end

function EX.step(dt)
	local now = os.clock()
	safe("move", EX.moveStep, dt)
	safe("rapid", EX.rapidStep, now)
	safe("reach", EX.reachStep)
	safe("gunmods", EX.gunStep, now)
	safe("fling", EX.flingStep)
	safe("follow", EX.tpStep)
	safe("spectate", EX.specStep)
	safe("replay", EX.replayStep, now)
	safe("world", EX.worldStep, now)
end

function EX.cleanup()
	if EX.flingOn then pcall(EX.flingStop) end
	pcall(EX.flyStop)
	pcall(EX.unhookHum)
	pcall(EX.specRestore)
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
		if not alive then return end
		safe("noclip", EX.stepped)
		safe("moveprops", EX.preStep)
	end))
	track(UIS.JumpRequest:Connect(function()
		if not (alive and Config.Exploit.InfJump) then return end
		local _, h, hrp = EX.me()
		if not h then return end
		pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
		if hrp then
			local v = hrp.AssemblyLinearVelocity
			local want = EX.jumpVel(h)
			if v.Y < want * 0.8 then hrp.AssemblyLinearVelocity = Vector3.new(v.X, want, v.Z) end
		end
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
local FPSB = { orig = setmetatable({}, { __mode = "k" }), skip = setmetatable({}, { __mode = "k" }), conns = {}, token = 0, count = 0, capSet = false, qOrig = nil }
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
	if FPSB.skip[d] then return end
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

-- The saved look (theme, language, effects, positions) is restored before the menu is built. Features always start off.
do
	local ok, data = pcall(function()
		if readfile and isfile and isfile(CFG_FILE) then return HttpService:JSONDecode(readfile(CFG_FILE)) end
	end)
	if ok and type(data) == "table" and type(data.UI) == "table" then
		merge(Config.UI, data.UI)
		applyAccent(themeColor(Config.UI.Theme))
		applySurface(Config.UI.Surface)
		LANG = LANGS[Config.UI.Lang] or "en"
	end
end

----------------------------------------------------------------------
-- WINDOW (opens from the top, animated) AND CONTROLS
----------------------------------------------------------------------
local U = {
	order = 0, pages = {}, tabs = {}, open = false, moveMode = false, infos = {}, tabName = nil,
	colN = { 0, 0 }, cols = nil, card = nil, cardCol = 1, cards = {}, dragging = false, frameN = 0,
	openPos = UDim2.new(0.5, Config.UI.PosX, 0, Config.UI.PosY),
	pageCards = {}, cardRec = nil, query = "", iconRefs = {}, secRefs = {}, btnRefs = {}, fxLoops = {}, fps = 60,
}
local WIN_W, WIN_H, SB_W = 620, 320, 72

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

-- Decorative effects: every looping tween is registered here so the whole set can be switched off (Config > Effects).
function U.fxOn(name)
	local C = Config.UI
	if not C.Effects then return false end
	local v = C.FX[name]
	return v == nil or v
end

function U.fxLoop(name, inst, info, props, base, vis)
	local rec = { name = name, inst = inst, info = info, props = props, base = base, vis = vis }
	U.fxLoops[#U.fxLoops + 1] = rec
	return rec
end

function U.applyFX()
	for _, r in ipairs(U.fxLoops) do
		local want = U.fxOn(r.name)
		if r.vis then pcall(function() r.inst.Visible = want end) end
		if want and not r.tween then
			local ok, t = pcall(function()
				local tn = TweenService:Create(r.inst, r.info, r.props)
				tn:Play()
				return tn
			end)
			if ok then r.tween = t end
		elseif not want and r.tween then
			pcall(function() r.tween:Cancel() end)
			r.tween = nil
			if r.base then
				for k, v in pairs(r.base) do pcall(function() r.inst[k] = v end) end
			end
		end
	end
end

-- Emoji icons (Config > Icons turns them off). First matching keyword wins.
local ICON_RULES = {
	{ "camera fov", 0x1F3A5 }, { "color", 0x1F3A8 }, { "theme", 0x1F3A8 }, { "appearance", 0x1F3A8 }, { "background", 0x1F30C },
	{ "language", 0x1F310 }, { "ui scale", 0x1F50D }, { "animation", 0x1F3AC }, { "effect", 0x2728 }, { "icon", 0x1F4A0 },
	{ "silent", 0x1F507 }, { "aimbot", 0x1F3AF }, { "aim", 0x1F3AF }, { "magic", 0x1F52E }, { "trigger", 0x1F446 },
	{ "fov", 0x1F52D }, { "reset", 0x1F504 }, { "save position", 0x1F4CC }, { "go to saved", 0x1F3C1 }, { "save", 0x1F4BE },
	{ "unload", 0x26D4 }, { "load", 0x1F4C2 }, { "clear", 0x274C }, { "whitelist", 0x1F4CB }, { "button", 0x1F518 },
	{ "refresh", 0x1F504 }, { "players", 0x1F465 }, { "player", 0x1F464 }, { "team", 0x1F465 }, { "friend", 0x1F91D },
	{ "wall", 0x1F6A7 }, { "forcefield", 0x1F530 }, { "max distance", 0x1F4CF }, { "distance", 0x1F4CF }, { "range", 0x1F4CF },
	{ "reach", 0x1F4CF }, { "radius", 0x2B55 }, { "hit chance", 0x1F3B2 }, { "predict", 0x1F52E }, { "speed (1", 0x1F30A },
	{ "stabil", 0x1F30A }, { "material", 0x1F532 }, { "smooth", 0x1F30A }, { "turn", 0x1F504 }, { "offset", 0x1F4D0 },
	{ "sticky", 0x1F4CC }, { "priority", 0x2B50 }, { "particle", 0x2728 }, { "half-rate", 0x23F3 }, { "watermark", 0x1F516 },
	{ "scan", 0x1F50E }, { "hitbox", 0x1F4E6 }, { "part", 0x1F4A0 }, { "mode", 0x1F501 }, { "origin", 0x1F4CD },
	{ "show", 0x1F440 }, { "fill", 0x1F535 }, { "box", 0x1F532 }, { "tracer", 0x1F517 }, { "skeleton", 0x1F480 },
	{ "head dot", 0x26AA }, { "look line", 0x1F440 }, { "arrow", 0x1F53A }, { "chams", 0x1F31F }, { "health", 0x1F49A },
	{ "tool", 0x1F52B }, { "radar", 0x1F4E1 }, { "name", 0x1F4DB }, { "text size", 0x1F524 }, { "thickness", 0x1F524 },
	{ "visible", 0x1F526 }, { "crosshair", 0x2795 }, { "target info", 0x1F4CA }, { "delay", 0x23F3 }, { "mouse", 0x1F518 },
	{ "raycast", 0x1F4E1 }, { "findpart", 0x1F4E1 }, { "camera rays", 0x1F4E1 }, { "recoil", 0x1F4C9 }, { "spread", 0x2B55 },
	{ "fire", 0x1F525 }, { "shots", 0x1F525 }, { "ammo", 0x1F52B }, { "reload", 0x1F504 }, { "damage", 0x1F4A5 },
	{ "automatic", 0x1F501 }, { "gun", 0x1F52B }, { "weapon", 0x1F52B }, { "noclip", 0x1F47B }, { "jump", 0x1F53C },
	{ "fly", 0x1F681 }, { "gravity", 0x1F319 }, { "bunny", 0x1F430 }, { "zoom", 0x1F50D }, { "teleport", 0x1F300 },
	{ "follow", 0x1F463 }, { "tap to", 0x1F300 }, { "fling", 0x1F4AB }, { "capture", 0x1F4E5 }, { "remote", 0x1F4E5 },
	{ "replay", 0x1F501 }, { "fullbright", 0x1F4A1 }, { "time of", 0x1F550 }, { "clock", 0x1F550 }, { "afk", 0x23F0 },
	{ "rejoin", 0x1F504 }, { "quality", 0x1F4FA }, { "shadow", 0x1F311 }, { "post", 0x1F3AC }, { "light", 0x1F4A1 },
	{ "decal", 0x1F4F7 }, { "terrain", 0x1F30A }, { "fps", 0x1F680 }, { "booster", 0x1F680 }, { "preset", 0x1F4F6 },
	{ "speed", 0x1F4A8 }, { "size", 0x1F4D0 }, { "transparency", 0x1F441 }, { "esp", 0x1F440 }, { "move", 0x1F3C3 },
	{ "filter", 0x1F50E }, { "method", 0x1F527 }, { "status", 0x1F4CA }, { "general", 0x1F4CC }, { "info", 0x1F4DD },
	{ "extras", 0x2728 }, { "kill", 0x1F480 }, { "world", 0x1F30D }, { "screen", 0x1F4FA }, { "option", 0x1F527 },
	{ "config", 0x1F4BE }, { "system", 0x1F4BB }, { "smoothing", 0x1F30A },
}
local iconCache = {}
function U.iconFor(text)
	local c = iconCache[text]
	if c then return c end
	local s = text:lower()
	local cp = 0x1F539
	for _, r in ipairs(ICON_RULES) do
		if s:find(r[1], 1, true) then
			cp = r[2]
			break
		end
	end
	c = utf8.char(cp)
	iconCache[text] = c
	return c
end
U.TAB_ICONS = {
	Aim = 0x1F3AF, Silent = 0x1F507, ESP = 0x1F440, Hitbox = 0x1F4E6, Exploit = 0x26A1, Move = 0x1F3C3,
	Extras = 0x2728, FPS = 0x1F680, Config = 0x1F527,
}
function U.tabIcon(name)
	return utf8.char(U.TAB_ICONS[name] or 0x1F539)
end

-- Vector bullet (used by the intro and as small decoration): tip, casing and base ring built from frames.
function U.bullet(parent, h)
	local w = h * 0.42
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(w, h)
	f.Parent = parent
	local function part(y, ph, px, pw, rad, seq)
		local p = Instance.new("Frame")
		p.BackgroundColor3 = Color3.new(1, 1, 1)
		p.BorderSizePixel = 0
		p.Position = UDim2.fromOffset(px, y)
		p.Size = UDim2.fromOffset(pw, ph)
		p.Parent = f
		corner(p, rad)
		local g = Instance.new("UIGradient")
		g.Color = seq
		g.Parent = p
		return p
	end
	local copper = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 66, 28)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(246, 170, 98)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(116, 62, 26)),
	})
	local gold = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 105, 34)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 228, 140)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(146, 100, 30)),
	})
	part(0, h * 0.5, w * 0.07, w * 0.86, w * 0.43, copper)
	part(h * 0.34, h * 0.66, 0, w, math.max(1, w * 0.1), gold)
	part(h * 0.88, h * 0.08, 0, w, 1, copper)
	return f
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
	local shade = Instance.new("Frame")
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BorderSizePixel = 0
	shade.Parent = U.win
	local sg0 = Instance.new("UIGradient")
	sg0.Rotation = 90
	sg0.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.7) })
	sg0.Parent = shade

	local glow = Instance.new("Frame")
	glow.Size = UDim2.new(1, 0, 0, 150)
	glow.BorderSizePixel = 0
	glow.Parent = U.win
	acc(glow, "BackgroundColor3")
	local gg = Instance.new("UIGradient")
	gg.Rotation = 90
	gg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.78), NumberSequenceKeypoint.new(1, 1) })
	gg.Parent = glow
	U.fxLoop("Glow", glow, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ BackgroundTransparency = 0.5 }, { BackgroundTransparency = 0 })

	-- slow rising particles behind the content
	local pf = Instance.new("Frame")
	pf.BackgroundTransparency = 1
	pf.Size = UDim2.fromScale(1, 1)
	pf.Parent = U.win
	local rnd = Random.new()
	for _ = 1, 14 do
		local d = Instance.new("Frame")
		local sz = rnd:NextInteger(2, 4)
		local x = rnd:NextNumber(0.02, 0.98)
		d.Size = UDim2.fromOffset(sz, sz)
		d.Position = UDim2.new(x, 0, 1.03, 0)
		d.BackgroundTransparency = 0.55
		d.BorderSizePixel = 0
		d.Parent = pf
		corner(d, 3)
		acc(d, "BackgroundColor3")
		U.fxLoop("Particles", d,
			TweenInfo.new(rnd:NextNumber(5, 9), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, rnd:NextNumber(0, 5)),
			{ Position = UDim2.new(x, 0, -0.05, 0), BackgroundTransparency = 1 },
			{ Position = UDim2.new(x, 0, 1.03, 0), BackgroundTransparency = 0.55 }, true)
	end

	-- light sweep along the top edge
	local scan = Instance.new("Frame")
	scan.Size = UDim2.new(1, 0, 0, 2)
	scan.BorderSizePixel = 0
	scan.ZIndex = 3
	scan.Parent = U.win
	acc(scan, "BackgroundColor3")
	local scg = Instance.new("UIGradient")
	scg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1) })
	scg.Offset = Vector2.new(-1, 0)
	scg.Parent = scan
	U.fxLoop("Shine", scg, TweenInfo.new(2.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, false, 1.4),
		{ Offset = Vector2.new(1, 0) }, { Offset = Vector2.new(-1, 0) })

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
	U.fxLoop("Border", sg, TweenInfo.new(4.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 }, { Rotation = 0 })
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

-- Sidebar (logo + tabs)
U.side = Instance.new("Frame")
U.side.Size = UDim2.new(0, SB_W, 1, 0)
U.side.BorderSizePixel = 0
U.side.Parent = U.win
sf(U.side, "BackgroundColor3", 2)
corner(U.side, 14)
do
	local halo = Instance.new("Frame")
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.Position = UDim2.fromOffset(SB_W / 2, 23)
	halo.Size = UDim2.fromOffset(SB_W - 8, 32)
	halo.BackgroundTransparency = 0.86
	halo.BorderSizePixel = 0
	halo.Parent = U.side
	corner(halo, 16)
	acc(halo, "BackgroundColor3")
	U.fxLoop("Glow", halo, TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ BackgroundTransparency = 0.95 }, { BackgroundTransparency = 0.86 })
	local lg = logoView(U.side, SB_W - 10)
	lg.AnchorPoint = Vector2.new(0.5, 0.5)
	lg.Position = UDim2.fromOffset(SB_W / 2, 23)
	U.fxLoop("Float", lg, TweenInfo.new(1.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Position = UDim2.fromOffset(SB_W / 2, 20) }, { Position = UDim2.fromOffset(SB_W / 2, 23) })
	local ln = Instance.new("Frame")
	ln.Position = UDim2.fromOffset(10, 43)
	ln.Size = UDim2.new(1, -20, 0, 1)
	ln.BackgroundTransparency = 0.7
	ln.BorderSizePixel = 0
	ln.Parent = U.side
	acc(ln, "BackgroundColor3")

	U.tabList = Instance.new("ScrollingFrame")
	U.tabList.BackgroundTransparency = 1
	U.tabList.BorderSizePixel = 0
	U.tabList.Position = UDim2.fromOffset(0, 48)
	U.tabList.Size = UDim2.new(1, 0, 1, -52)
	U.tabList.ScrollBarThickness = 0
	U.tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	U.tabList.CanvasSize = UDim2.new()
	U.tabList.Parent = U.side
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 3)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Parent = U.tabList
end

-- Header (title, search, language, close)
U.header = Instance.new("Frame")
U.header.BackgroundTransparency = 1
U.header.Position = UDim2.fromOffset(SB_W, 0)
U.header.Size = UDim2.new(1, -SB_W, 0, 42)
U.header.Parent = U.win
U.titleIc = Instance.new("TextLabel")
U.titleIc.BackgroundTransparency = 1
U.titleIc.Position = UDim2.fromOffset(12, 4)
U.titleIc.Size = UDim2.fromOffset(22, 22)
U.titleIc.Font = Enum.Font.GothamBold
U.titleIc.TextSize = 16
U.titleIc.Text = ""
U.titleIc.Parent = U.header
U.title = lbl(U.header, "", UDim2.fromOffset(36, 4), UDim2.fromOffset(110, 22), C_TXT, Enum.Font.GothamBlack, 16)
trFn(function() U.title.Text = tr(U.tabName or "") end)
do
	local tg = Instance.new("UIGradient")
	tg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 200, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 200, 255)),
	})
	tg.Offset = Vector2.new(-1, 0)
	tg.Parent = U.title
	U.fxLoop("Shine", tg, TweenInfo.new(2.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, 1.2),
		{ Offset = Vector2.new(1, 0) }, { Offset = Vector2.new(0, 0) })
	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.fromOffset(14, 26)
	sub.Size = UDim2.fromOffset(132, 13)
	sub.Font = Enum.Font.GothamBold
	sub.TextSize = 9
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.Text = BRAND
	sub.Parent = U.header
	acc(sub, "TextColor3")
	local ln = Instance.new("Frame")
	ln.Position = UDim2.new(0, 8, 1, -1)
	ln.Size = UDim2.new(1, -16, 0, 1)
	ln.BackgroundTransparency = 0.8
	ln.BorderSizePixel = 0
	ln.Parent = U.header
	acc(ln, "BackgroundColor3")

	-- search box (filters the options of every tab)
	local sb = Instance.new("TextBox")
	sb.Position = UDim2.fromOffset(156, 9)
	sb.Size = UDim2.fromOffset(210, 24)
	sb.BorderSizePixel = 0
	sb.ClearTextOnFocus = false
	sb.Font = Enum.Font.GothamMedium
	sb.TextSize = 11
	sb.TextColor3 = C_TXT
	sb.PlaceholderColor3 = C_DIM
	sb.TextXAlignment = Enum.TextXAlignment.Left
	sb.Text = ""
	sb.Parent = U.header
	trl(sb, "PlaceholderText", "Search...")
	sf(sb, "BackgroundColor3", 2)
	corner(sb, 12)
	local pd = Instance.new("UIPadding")
	pd.PaddingLeft = UDim.new(0, 26)
	pd.PaddingRight = UDim.new(0, 8)
	pd.Parent = sb
	local sst = Instance.new("UIStroke")
	sst.Thickness = 1
	sst.Transparency = 0.8
	sst.Parent = sb
	acc(sst, "Color")
	local mg = Instance.new("TextLabel")
	mg.BackgroundTransparency = 1
	mg.Position = UDim2.fromOffset(160, 9)
	mg.Size = UDim2.fromOffset(22, 24)
	mg.Font = Enum.Font.GothamBold
	mg.TextSize = 12
	mg.Text = utf8.char(0x1F50D)
	mg.ZIndex = 2
	mg.Parent = U.header
	U.search, U.searchIc = sb, mg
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
		b.Position = UDim2.new(1, -44 - (3 - i) * 32, 0, 11)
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
U.closeBtn.Position = UDim2.new(1, -10, 0, 11)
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
U.content.Position = UDim2.fromOffset(SB_W + 8, 48)
U.content.Size = UDim2.new(1, -(SB_W + 16), 1, -70)
U.content.ClipsDescendants = true
U.content.Parent = U.win

U.noRes = Instance.new("TextLabel")
U.noRes.BackgroundTransparency = 1
U.noRes.AnchorPoint = Vector2.new(0.5, 0.5)
U.noRes.Position = UDim2.fromScale(0.5, 0.45)
U.noRes.Size = UDim2.fromOffset(240, 24)
U.noRes.Font = Enum.Font.GothamBold
U.noRes.TextSize = 13
U.noRes.TextColor3 = C_DIM
U.noRes.Visible = false
U.noRes.Parent = U.content
trl(U.noRes, "Text", "No results")

-- Footer (status line) and drag grip
U.foot = lbl(U.win, "", UDim2.fromOffset(SB_W + 10, WIN_H - 17), UDim2.fromOffset(300, 14), C_DIM, Enum.Font.GothamMedium, 9)
U.grip = Instance.new("TextButton")
U.grip.AnchorPoint = Vector2.new(0.5, 1)
U.grip.Position = UDim2.new(1, -100, 1, 0)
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

-- Background blur while the menu is open (optional)
do
	local ok, be = pcall(function()
		local b = Instance.new("BlurEffect")
		b.Name = rname()
		b.Size = 0
		b.Enabled = false
		b.Parent = game:GetService("Lighting")
		return b
	end)
	if ok then
		U.blur = be
		FPSB.skip[be] = true
	end
end
function U.blurTo(open)
	local b = U.blur
	if not b then return end
	local want = (open and Config.UI.Blur and Config.UI.Effects) and 16 or 0
	if want > 0 then b.Enabled = true end
	if Config.UI.Anim then tw(b, 0.3, { Size = want }) else b.Size = want end
	if want == 0 then
		task.delay(0.35, function()
			if U.blur == b and not (U.open and Config.UI.Blur and Config.UI.Effects) then pcall(function() b.Enabled = false end) end
		end)
	end
end

-- Open / close animation
local function setMenu(open)
	if open == U.open then return end
	U.open = open
	U.blurTo(open)
	if U.pillDot then U.pillDot.BackgroundColor3 = open and Color3.fromRGB(80, 255, 120) or C_DIM end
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
		local bt = on and 0 or 1
		local tc = on and DARK or C_DIM
		if Config.UI.Anim and U.open then
			tw(t.btn, 0.18, { BackgroundTransparency = bt })
			tw(t.lab, 0.18, { TextColor3 = tc })
		else
			t.btn.BackgroundTransparency = bt
			t.lab.TextColor3 = tc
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
	U.titleIc.Text = U.tabIcon(name)
	U.applySearch()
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
	btn.Size = UDim2.new(1, -10, 0, 27)
	btn.BorderSizePixel = 0
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ClipsDescendants = true
	U.tabCount = (U.tabCount or 0) + 1
	btn.LayoutOrder = U.tabCount
	btn.Parent = U.tabList
	corner(btn, 8)
	accFn(function(col) if U.tabName == name then btn.BackgroundColor3 = col end end)
	local ic = Instance.new("TextLabel")
	ic.BackgroundTransparency = 1
	ic.Position = UDim2.fromOffset(4, 0)
	ic.Size = UDim2.new(0, 20, 1, 0)
	ic.Font = Enum.Font.GothamBold
	ic.TextSize = 13
	ic.Text = U.tabIcon(name)
	ic.Parent = btn
	local lab = Instance.new("TextLabel")
	lab.BackgroundTransparency = 1
	lab.Position = UDim2.fromOffset(25, 0)
	lab.Size = UDim2.new(1, -27, 1, 0)
	lab.Font = Enum.Font.GothamBold
	lab.TextSize = 10
	lab.TextColor3 = C_DIM
	lab.TextXAlignment = Enum.TextXAlignment.Left
	lab.TextTruncate = Enum.TextTruncate.AtEnd
	lab.Parent = btn
	trl(lab, "Text", name)
	U.tabs[name] = { btn = btn, ic = ic, lab = lab }

	local pg = Instance.new("ScrollingFrame")
	pg.Size = UDim2.fromScale(1, 1)
	pg.BackgroundTransparency = 1
	pg.BorderSizePixel = 0
	pg.ScrollBarThickness = 3
	pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pg.CanvasSize = UDim2.new()
	pg.Visible = false
	pg.Parent = U.content
	acc(pg, "ScrollBarImageColor3")
	local cl, cr = mkCol(0, 0), mkCol(0.5, 4)
	cl.Parent, cr.Parent = pg, pg
	U.pages[name] = pg
	U.cur, U.cols, U.colN = pg, { cl, cr }, { 0, 0 }
	track(btn.MouseButton1Click:Connect(function() selectTab(name) end))
end

-- Controls (cards with rows)
local function mkIcon(parent, text)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0, 0.5)
	t.Position = UDim2.new(0, 0, 0.5, 0)
	t.Size = UDim2.fromOffset(18, 18)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 13
	t.Text = U.iconFor(text)
	t.Visible = Config.UI.Icons
	t.Parent = parent
	return t
end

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
		local st = Instance.new("UIStroke")
		st.Thickness = 1
		st.Transparency = 0.85
		st.Parent = card
		acc(st, "Color")
		local cg = Instance.new("UIGradient")
		cg.Rotation = 90
		cg.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 210, 228))
		cg.Parent = card
	end
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 2)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = card
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 6), UDim.new(0, 8)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	pad.Parent = card
	local hd = Instance.new("TextButton")
	hd.BackgroundTransparency = 1
	hd.Text = ""
	hd.AutoButtonColor = false
	hd.Size = UDim2.new(1, 0, 0, 24)
	hd.LayoutOrder = 0
	hd.Parent = card
	local badge = Instance.new("Frame")
	badge.Position = UDim2.fromOffset(0, 2)
	badge.Size = UDim2.fromOffset(20, 20)
	badge.BackgroundTransparency = 0.8
	badge.BorderSizePixel = 0
	badge.Parent = hd
	corner(badge, 6)
	acc(badge, "BackgroundColor3")
	local bic = Instance.new("TextLabel")
	bic.BackgroundTransparency = 1
	bic.Size = UDim2.fromScale(1, 1)
	bic.Font = Enum.Font.GothamBold
	bic.TextSize = 12
	bic.Text = U.iconFor(text)
	bic.Parent = badge
	local dot = Instance.new("Frame")
	dot.Position = UDim2.fromOffset(6, 8)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BorderSizePixel = 0
	dot.Visible = false
	dot.Parent = hd
	corner(dot, 4)
	acc(dot, "BackgroundColor3")
	local t = lbl(hd, text, UDim2.fromOffset(26, 0), UDim2.new(1, -46, 1, 0), C_TXT, Enum.Font.GothamBold, 12)
	local chev = Instance.new("TextLabel")
	chev.BackgroundTransparency = 1
	chev.AnchorPoint = Vector2.new(1, 0.5)
	chev.Position = UDim2.new(1, -2, 0.5, 0)
	chev.Size = UDim2.fromOffset(16, 16)
	chev.Font = Enum.Font.GothamBold
	chev.TextSize = 11
	chev.TextColor3 = C_DIM
	chev.Text = "v"
	chev.Parent = hd
	local sep = Instance.new("Frame")
	sep.Position = UDim2.new(0, 0, 1, -1)
	sep.Size = UDim2.new(1, 0, 0, 1)
	sep.BackgroundTransparency = 0.7
	sep.BorderSizePixel = 0
	sep.Parent = hd
	acc(sep, "BackgroundColor3")
	local rec = { card = card, en = text, rows = {}, collapsed = false }
	U.cardRec = rec
	U.pageCards[U.cur] = U.pageCards[U.cur] or {}
	table.insert(U.pageCards[U.cur], rec)
	U.secRefs[#U.secRefs + 1] = { badge = badge, dot = dot, lab = t }
	track(hd.MouseButton1Click:Connect(function()
		rec.collapsed = not rec.collapsed
		local rot = rec.collapsed and -90 or 0
		if Config.UI.Anim then tw(chev, 0.18, { Rotation = rot }) else chev.Rotation = rot end
		U.applySearch()
	end))
	U.card = card
end

local function newRow(h, text)
	U.order = U.order + 1
	U.colN[U.cardCol] = U.colN[U.cardCol] + h / 26
	local r = Instance.new("Frame")
	r.BackgroundTransparency = 1
	r.Size = UDim2.new(1, 0, 0, h)
	r.LayoutOrder = U.order
	r.Parent = U.card
	local rec = U.cardRec
	rec.rows[#rec.rows + 1] = { row = r, en = text or "" }
	return r
end

-- search + collapsed cards decide which rows are visible
function U.applySearch()
	local q = (U.query or ""):lower()
	local shown = 0
	for pg, list in pairs(U.pageCards) do
		local pgShown = 0
		for _, cr in ipairs(list) do
			local titleHit = q ~= "" and (cr.en:lower():find(q, 1, true) ~= nil or tr(cr.en):lower():find(q, 1, true) ~= nil)
			local any = false
			for _, rr in ipairs(cr.rows) do
				local hit = (q == "") or titleHit
				if not hit and rr.en ~= "" then
					hit = rr.en:lower():find(q, 1, true) ~= nil or tr(rr.en):lower():find(q, 1, true) ~= nil
				end
				if hit then any = true end
				rr.row.Visible = hit and (q ~= "" or not cr.collapsed)
			end
			cr.card.Visible = (q == "") or any or titleHit
			if cr.card.Visible then pgShown = pgShown + 1 end
		end
		if pg == U.pages[U.tabName] then shown = pgShown end
	end
	U.noRes.Visible = (q ~= "") and shown == 0
end

function U.applyIcons()
	local on = Config.UI.Icons
	for _, r in ipairs(U.iconRefs) do
		r.ic.Visible = on
		local x = on and 20 or 2
		r.lab.Position = UDim2.new(0, x, r.lab.Position.Y.Scale, r.lab.Position.Y.Offset)
		r.lab.Size = UDim2.new(1, -(x + r.rw), r.lab.Size.Y.Scale, r.lab.Size.Y.Offset)
	end
	for _, s in ipairs(U.secRefs) do
		s.badge.Visible = on
		s.dot.Visible = not on
		s.lab.Position = UDim2.fromOffset(on and 26 or 16, 0)
		s.lab.Size = UDim2.new(1, on and -46 or -36, 1, 0)
	end
	for _, t in pairs(U.tabs) do
		t.ic.Visible = on
		t.lab.Position = on and UDim2.fromOffset(25, 0) or UDim2.fromOffset(6, 0)
		t.lab.Size = on and UDim2.new(1, -27, 1, 0) or UDim2.new(1, -8, 1, 0)
	end
	U.titleIc.Visible = on
	U.title.Position = on and UDim2.fromOffset(36, 4) or UDim2.fromOffset(14, 4)
	U.searchIc.Visible = on
	for _, fn in ipairs(U.btnRefs) do pcall(fn) end
end
refreshers[#refreshers + 1] = function() U.applyIcons() U.applyFX() U.applySearch() end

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

function U.ripple(btn)
	if not (Config.UI.Anim and U.fxOn("Ripple")) then return end
	local d = Instance.new("Frame")
	d.AnchorPoint = Vector2.new(0.5, 0.5)
	d.Position = UDim2.fromScale(0.5, 0.5)
	d.Size = UDim2.fromOffset(6, 6)
	d.BackgroundColor3 = Color3.new(1, 1, 1)
	d.BackgroundTransparency = 0.65
	d.BorderSizePixel = 0
	d.ZIndex = 5
	d.Parent = btn
	corner(d, 99)
	local w = math.max(btn.AbsoluteSize.X, 60) * 1.15
	tw(d, 0.4, { Size = UDim2.fromOffset(w, w), BackgroundTransparency = 1 })
	task.delay(0.45, function() pcall(function() d:Destroy() end) end)
end

local function Toggle(text, tbl, key, cb)
	local r = newRow(26, text)
	local ic = mkIcon(r, text)
	local lab = lbl(r, text, UDim2.fromOffset(20, 0), UDim2.new(1, -68, 1, 0), C_TXT, Enum.Font.GothamMedium, 12)
	U.iconRefs[#U.iconRefs + 1] = { ic = ic, lab = lab, rw = 48 }
	local sw = Instance.new("Frame")
	sw.AnchorPoint = Vector2.new(1, 0.5)
	sw.Position = UDim2.new(1, -2, 0.5, 0)
	sw.Size = UDim2.fromOffset(38, 18)
	sw.BorderSizePixel = 0
	sw.Parent = r
	corner(sw, 9)
	local gl = Instance.new("UIStroke")
	gl.Thickness = 2
	gl.Transparency = 1
	gl.Parent = sw
	acc(gl, "Color")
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
		local gt = (on and U.fxOn("Glow")) and 0.55 or 1
		if animate and Config.UI.Anim then
			tw(sw, 0.16, { BackgroundColor3 = col })
			tw(knob, 0.18, { Position = target }, Enum.EasingStyle.Back)
			tw(gl, 0.2, { Transparency = gt })
		else
			sw.BackgroundColor3 = col
			knob.Position = target
			gl.Transparency = gt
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
	local r = newRow(28, text)
	local ic = mkIcon(r, text)
	local lab = lbl(r, text, UDim2.fromOffset(20, 0), UDim2.new(1, -120, 1, 0), C_TXT, Enum.Font.GothamMedium, 12)
	U.iconRefs[#U.iconRefs + 1] = { ic = ic, lab = lab, rw = 100 }
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, 0, 0.5, 0)
	b.Size = UDim2.fromOffset(96, 22)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextTruncate = Enum.TextTruncate.AtEnd
	b.ClipsDescendants = true
	b.Parent = r
	sf(b, "BackgroundColor3", 3)
	corner(b, 6)
	acc(b, "TextColor3")
	local st = Instance.new("UIStroke")
	st.Thickness = 1
	st.Transparency = 0.8
	st.Parent = b
	acc(st, "Color")
	pressFx(b)
	local function refresh() b.Text = tr(tostring(tbl[key])) end
	trFn(refresh)
	refreshers[#refreshers + 1] = refresh
	track(b.MouseButton1Click:Connect(function()
		local idx = 0
		for i, v in ipairs(options) do if v == tbl[key] then idx = i end end
		tbl[key] = options[idx % #options + 1]
		refresh()
		U.ripple(b)
		if cb then cb(tbl[key]) end
	end))
end

local function Slider(text, min, max, step, tbl, key, cb)
	local page = U.cur
	local r = newRow(38, text)
	local ic = mkIcon(r, text)
	ic.Position = UDim2.new(0, 0, 0, 9)
	local lab = lbl(r, text, UDim2.fromOffset(20, 0), UDim2.new(1, -72, 0, 18), C_TXT, Enum.Font.GothamMedium, 12)
	U.iconRefs[#U.iconRefs + 1] = { ic = ic, lab = lab, rw = 52 }
	local chip = Instance.new("Frame")
	chip.AnchorPoint = Vector2.new(1, 0)
	chip.Position = UDim2.new(1, 0, 0, 0)
	chip.Size = UDim2.fromOffset(46, 17)
	chip.BackgroundTransparency = 0.8
	chip.BorderSizePixel = 0
	chip.Parent = r
	corner(chip, 6)
	acc(chip, "BackgroundColor3")
	local valL = Instance.new("TextLabel")
	valL.BackgroundTransparency = 1
	valL.Size = UDim2.fromScale(1, 1)
	valL.Font = Enum.Font.GothamBold
	valL.TextSize = 11
	valL.Parent = chip
	acc(valL, "TextColor3")
	local hit = Instance.new("Frame")
	hit.BackgroundTransparency = 1
	hit.Position = UDim2.fromOffset(0, 19)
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
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.Parent = bar
	corner(fill, 3)
	do
		local fg = Instance.new("UIGradient")
		fg.Color = ColorSequence.new(Color3.fromRGB(150, 150, 150), Color3.new(1, 1, 1))
		fg.Parent = fill
	end
	acc(fill, "BackgroundColor3")
	local thumb = Instance.new("Frame")
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Size = UDim2.fromOffset(12, 12)
	thumb.BackgroundColor3 = Color3.new(1, 1, 1)
	thumb.BorderSizePixel = 0
	thumb.ZIndex = 2
	thumb.Parent = bar
	corner(thumb, 6)
	local tst = Instance.new("UIStroke")
	tst.Thickness = 2
	tst.Transparency = 0.5
	tst.Parent = thumb
	acc(tst, "Color")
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
	local r = newRow(28, text)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 1, -2)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.ClipsDescendants = true
	b.Parent = r
	local function upd()
		local pre = Config.UI.Icons and (U.iconFor(text) .. "  ") or ""
		b.Text = pre .. tr(text)
	end
	trFn(upd)
	U.btnRefs[#U.btnRefs + 1] = upd
	corner(b, 7)
	if danger then
		b.BackgroundColor3 = Color3.fromRGB(150, 45, 52)
		b.TextColor3 = Color3.new(1, 1, 1)
	else
		sf(b, "BackgroundColor3", 3)
		acc(b, "TextColor3")
		local st = Instance.new("UIStroke")
		st.Thickness = 1
		st.Transparency = 0.8
		st.Parent = b
		acc(st, "Color")
	end
	pressFx(b)
	track(b.MouseButton1Click:Connect(function()
		U.ripple(b)
		cb()
	end))
end

local function TextInput(placeholder, btnText, cb)
	local r = newRow(28, placeholder)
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
	local r = newRow(18, "")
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

-- List of the players in the server; tapping one selects it and runs onPick(player).
local function PlayerList(onPick)
	local r = newRow(30, "")
	r.AutomaticSize = Enum.AutomaticSize.Y
	r.Size = UDim2.new(1, 0, 0, 0)
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 3)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = r
	local items = {}
	local function rebuild()
		for _, it in ipairs(items) do pcall(function() it.btn:Destroy() end) end
		items = {}
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP then list[#list + 1] = p end
		end
		table.sort(list, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
		if #list == 0 then
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 24)
			b.BackgroundTransparency = 1
			b.Font = Enum.Font.GothamMedium
			b.TextSize = 11
			b.TextColor3 = C_DIM
			b.AutoButtonColor = false
			b.LayoutOrder = 1
			b.Parent = r
			trl(b, "Text", "No other players")
			items[1] = { btn = b }
			return
		end
		for i, p in ipairs(list) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 26)
			b.BorderSizePixel = 0
			b.Text = ""
			b.AutoButtonColor = false
			b.ClipsDescendants = true
			b.LayoutOrder = i
			b.Parent = r
			sf(b, "BackgroundColor3", 3)
			corner(b, 7)
			local nm = Instance.new("TextLabel")
			nm.BackgroundTransparency = 1
			nm.Position = UDim2.fromOffset(8, 0)
			nm.Size = UDim2.new(1, -64, 1, 0)
			nm.Font = Enum.Font.GothamBold
			nm.TextSize = 11
			nm.TextColor3 = C_TXT
			nm.TextXAlignment = Enum.TextXAlignment.Left
			nm.TextTruncate = Enum.TextTruncate.AtEnd
			nm.Text = p.DisplayName .. "  @" .. p.Name
			nm.Parent = b
			local ds = Instance.new("TextLabel")
			ds.BackgroundTransparency = 1
			ds.AnchorPoint = Vector2.new(1, 0)
			ds.Position = UDim2.new(1, -6, 0, 0)
			ds.Size = UDim2.fromOffset(52, 26)
			ds.Font = Enum.Font.GothamMedium
			ds.TextSize = 10
			ds.TextColor3 = C_DIM
			ds.TextXAlignment = Enum.TextXAlignment.Right
			ds.Text = ""
			ds.Parent = b
			local st = Instance.new("UIStroke")
			st.Thickness = 1.5
			st.Transparency = 1
			st.Parent = b
			acc(st, "Color")
			pressFx(b)
			items[#items + 1] = { btn = b, pl = p, ds = ds, st = st }
			track(b.MouseButton1Click:Connect(function()
				U.ripple(b)
				onPick(p)
			end))
		end
	end
	U.plRebuild = rebuild
	U.infos[#U.infos + 1] = function()
		local _, _, hrp = EX.me()
		for _, it in ipairs(items) do
			if it.pl then
				it.st.Transparency = (EX.selPl == it.pl) and 0.1 or 1
				local ch, _, rr = getChar(it.pl)
				it.ds.Text = (hrp and rr) and (math.floor((rr.Position - hrp.Position).Magnitude) .. "m") or "-"
			end
		end
	end
	track(Players.PlayerAdded:Connect(function() task.delay(0.4, rebuild) end))
	track(Players.PlayerRemoving:Connect(function() task.delay(0.15, rebuild) end))
	rebuild()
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

	newTab("Move")
	Section("Movement")
	Toggle("Noclip", X, "Noclip")
	Toggle("Speed hack", X, "Speed")
	Cycle("Speed method", { "Auto", "WalkSpeed", "CFrame" }, X, "SpeedMethod")
	Slider("Speed value", 16, 200, 2, X, "SpeedValue")
	Toggle("Jump power", X, "Jump")
	Cycle("Jump method", { "Auto", "Property", "Velocity" }, X, "JumpMethod")
	Slider("Jump value", 50, 300, 5, X, "JumpValue")
	Toggle("Infinite jump", X, "InfJump")
	Toggle("Bunny hop", X, "Bhop")
	Toggle("Fly", X, "Fly")
	Slider("Fly speed", 10, 250, 5, X, "FlySpeed")

	Section("Teleport")
	Cycle("Teleport position", { "Behind", "Front", "On top", "Inside" }, X, "TpPos")
	Info(function()
		return tr("Selected") .. ": " .. (EX.selPl and (EX.selPl.DisplayName .. " (@" .. EX.selPl.Name .. ")") or "-")
	end)
	Button("Teleport to selected", function()
		local ch, _, r
		if EX.selPl then ch, _, r = getChar(EX.selPl) end
		if ch and EX.tpTo(r) then notify(tr("Teleported") .. DOT .. EX.selPl.DisplayName) else notify(tr("No target"), RED) end
	end)
	Toggle("Follow selected player", X, "TpFollow")
	Button("Teleport to nearest enemy", function()
		local _, r = EX.nearest()
		notify(tr(EX.tpTo(r) and "Teleported" or "No target"))
	end)
	Toggle("Tap to teleport", X, "ClickTP")
	TextInput("Player name", "Go", function(t)
		local p = EX.findPlayer(t)
		local ch, _, r = nil, nil, nil
		if p then ch, _, r = getChar(p) end
		if ch and EX.tpTo(r) then
			EX.selPl = p
			notify(tr("Teleported") .. DOT .. p.DisplayName)
		else
			notify(tr("Player not found"), RED)
		end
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

	Section("Server players")
	PlayerList(function(p)
		EX.selPl = p
		local ch, _, r = getChar(p)
		if ch and EX.tpTo(r) then notify(tr("Teleported") .. DOT .. p.DisplayName) else notify(tr("Player not found"), RED) end
	end)
	Button("Refresh list", function() U.plRebuild() end)
	Button("Clear selection", function() EX.selPl = nil end)

	Section("Utilities")
	Toggle("Spectate selected player", X, "Spectate")
	Toggle("Low gravity", X, "LowGravity")
	Slider("Gravity value", 10, 190, 5, X, "GravityValue")
	Toggle("Unlock camera zoom", X, "Zoom")
	Slider("Max zoom", 50, 2000, 50, X, "ZoomValue")
	Toggle("Fullbright", X, "Fullbright")
	Toggle("Custom time of day", X, "TimeOfDay")
	Slider("Time of day", 0, 24, 0.5, X, "TimeValue")
	Toggle("Anti-AFK", X, "AntiAFK")
	Button("Rejoin server", function()
		notify(tr("Rejoining..."))
		pcall(function()
			local TS = game:GetService("TeleportService")
			if #Players:GetPlayers() <= 1 then TS:Teleport(game.PlaceId, LP) else TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end
		end)
	end)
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
Toggle("Icons", Config.UI, "Icons", function() refreshAll() end)
Toggle("Animations", Config.UI, "Anim")
Toggle("Quick aim button", Config.UI, "QuickButton")
Toggle("Move aim button", U, "moveMode")
Button("Reset menu position", function()
	Config.UI.PosX, Config.UI.PosY, Config.UI.PillX, Config.UI.PillY = 0, 84, 0, 46
	U.openPos = U.clamp(UDim2.new(0.5, 0, 0, 84))
	U.pill.Position = U.clampPill(UDim2.new(0.5, 0, 0, 46))
	if U.open then
		if Config.UI.Anim then tw(U.win, 0.35, { Position = U.openPos }, Enum.EasingStyle.Back) else U.win.Position = U.openPos end
	end
	notify(tr("Menu position reset"))
end)
do
	local FXC = Config.UI.FX
	local function fxc() refreshAll() end
	Section("Effects")
	Toggle("Effects", Config.UI, "Effects", function() refreshAll() U.blurTo(U.open) end)
	Toggle("Intro animation", FXC, "Splash")
	Toggle("Animated border", FXC, "Border", fxc)
	Toggle("Glow", FXC, "Glow", fxc)
	Toggle("Particles", FXC, "Particles", fxc)
	Toggle("Light sweep", FXC, "Shine", fxc)
	Toggle("Floating logo", FXC, "Float", fxc)
	Toggle("Button ripple", FXC, "Ripple")
	Toggle("Background blur", Config.UI, "Blur", function() U.blurTo(U.open) end)
end
Section("Config")
Button("Save config", saveConfig)
Button("Load config", function() if U.loadConfig then U.loadConfig() end end)
Section("System")
Button("Unload script (panic)", function() unload() end, true)
Info(function() return BRAND .. DOT .. "discord.gg/tpdsgc" end)

track(U.search:GetPropertyChangedSignal("Text"):Connect(function()
	U.query = U.search.Text
	U.applySearch()
end))
selectTab("Aim")
U.applyIcons()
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

function U.clampPill(pos)
	local c = cam()
	local vp = c and c.ViewportSize or Vector2.new(800, 450)
	local maxX = math.max(0, vp.X / 2 - 75)
	return UDim2.new(0.5, math.clamp(pos.X.Offset, -maxX, maxX), 0, math.clamp(pos.Y.Offset, 0, math.max(0, vp.Y - 30)))
end

U.pill = Instance.new("TextButton")
U.pill.AnchorPoint = Vector2.new(0.5, 0)
U.pill.Size = UDim2.fromOffset(150, 30)
U.pill.Position = U.clampPill(UDim2.new(0.5, Config.UI.PillX, 0, Config.UI.PillY))
U.pill.BackgroundTransparency = 0.06
U.pill.BorderSizePixel = 0
U.pill.Text = ""
U.pill.AutoButtonColor = false
U.pill.ZIndex = 11
U.pill.Visible = false
U.pill.Parent = Gui
sf(U.pill, "BackgroundColor3", 1)
corner(U.pill, 15)
do
	local st = Instance.new("UIStroke")
	st.Thickness = 1.6
	st.Parent = U.pill
	acc(st, "Color")
	local sg = Instance.new("UIGradient")
	sg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(105, 105, 105)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
	})
	sg.Parent = st
	U.fxLoop("Border", sg, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 }, { Rotation = 0 })
	local lg = logoView(U.pill, 60)
	lg.AnchorPoint = Vector2.new(0, 0.5)
	lg.Position = UDim2.new(0, 9, 0.5, 0)
	U.pillDot = Instance.new("Frame")
	U.pillDot.AnchorPoint = Vector2.new(0, 0.5)
	U.pillDot.Position = UDim2.new(0, 78, 0.5, 0)
	U.pillDot.Size = UDim2.fromOffset(8, 8)
	U.pillDot.BorderSizePixel = 0
	U.pillDot.BackgroundColor3 = C_DIM
	U.pillDot.Parent = U.pill
	corner(U.pillDot, 4)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(92, 0)
	t.Size = UDim2.new(1, -112, 1, 0)
	t.Font = Enum.Font.GothamBlack
	t.TextSize = 11
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = U.pill
	trl(t, "Text", "Menu")
	acc(t, "TextColor3")
	U.chev = Instance.new("TextLabel")
	U.chev.BackgroundTransparency = 1
	U.chev.AnchorPoint = Vector2.new(0.5, 0.5)
	U.chev.Position = UDim2.new(1, -14, 0.5, 0)
	U.chev.Size = UDim2.fromOffset(16, 16)
	U.chev.Font = Enum.Font.GothamBold
	U.chev.TextSize = 12
	U.chev.Text = "v"
	U.chev.Parent = U.pill
	acc(U.chev, "TextColor3")
end

-- The pill can be dragged anywhere (also while the menu is minimized); a short tap opens or closes the menu.
do
	local pressing, moved, dStart, sPos = false, false, nil, nil
	local function isPtr(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end
	track(U.pill.InputBegan:Connect(function(i)
		if not isPtr(i) or pressing then return end
		pressing, moved, dStart, sPos = true, false, i.Position, U.pill.Position
	end))
	track(UIS.InputChanged:Connect(function(i)
		if not pressing then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = i.Position - dStart
		if not moved then
			if d.Magnitude < 7 then return end
			moved = true
		end
		U.pill.Position = U.clampPill(UDim2.new(0.5, sPos.X.Offset + d.X, 0, sPos.Y.Offset + d.Y))
	end))
	track(UIS.InputEnded:Connect(function(i)
		if not pressing or not isPtr(i) then return end
		pressing = false
		if moved then
			moved = false
			Config.UI.PillX, Config.UI.PillY = U.pill.Position.X.Offset, U.pill.Position.Y.Offset
		else
			setMenu(not U.open)
			tw(U.chev, 0.2, { Rotation = U.open and 180 or 0 })
		end
	end))
end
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
	XL.Fling, XL.Fly, XL.TpFollow, XL.LoopKill, XL.Spectate = false, false, false, false, false
	if Config.Aim.Enabled and (Config.Silent.Enabled or Config.Magic.Enabled) then
		Config.Silent.Enabled, Config.Magic.Enabled = false, false
	end
	if Config.Silent.Enabled and Config.Magic.Enabled then Config.Magic.Enabled = false end
	applyAccent(themeColor(Config.UI.Theme))
	applySurface(Config.UI.Surface)
	LANG = LANGS[Config.UI.Lang] or "en"
	applyLang()
	U.openPos = U.clamp(UDim2.new(0.5, Config.UI.PosX, 0, Config.UI.PosY))
	if U.open then U.win.Position = U.openPos end
	U.pill.Position = U.clampPill(UDim2.new(0.5, Config.UI.PillX, 0, Config.UI.PillY))
	refreshAll()
	U.blurTo(U.open)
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
	U.fps = U.fps + (1 / math.max(dt, 0.001) - U.fps) * 0.08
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
		local okp, ping = pcall(function() return LP:GetNetworkPing() end)
		U.foot.Text = "FPS " .. math.floor(U.fps + 0.5) .. DOT .. "Ping " .. ((okp and type(ping) == "number") and math.floor(ping * 1000 + 0.5) or 0) .. "ms"
			.. DOT .. tr("Players") .. " " .. #Players:GetPlayers()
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
	for _, r in ipairs(U.fxLoops) do
		if r.tween then pcall(function() r.tween:Cancel() end) end
	end
	pcall(function() if U.blur then U.blur:Destroy() end end)
	pcall(function() Gui:Destroy() end)
	genv.__TPD_UNLOAD = nil
end
genv.__TPD_UNLOAD = unload

----------------------------------------------------------------------
-- SPLASH + START
----------------------------------------------------------------------
local function runSplash()
	local rnd = Random.new()
	local center = UDim2.new(0.5, 0, 0.5, -44)
	local tws = {}
	local function loop(inst, info, props)
		local ok, t = pcall(function()
			local tn = TweenService:Create(inst, info, props)
			tn:Play()
			return tn
		end)
		if ok then tws[#tws + 1] = t end
	end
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

	local skip = false
	track(sp.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then skip = true end
	end))
	local function pause(t) task.wait(skip and 0.02 or t) end

	-- slowly rotating light rays
	local rays = Instance.new("Frame")
	rays.AnchorPoint = Vector2.new(0.5, 0.5)
	rays.Position = center
	rays.Size = UDim2.fromOffset(820, 820)
	rays.BackgroundTransparency = 1
	rays.ZIndex = 51
	rays.Parent = sp
	for i = 0, 9 do
		local rf = Instance.new("Frame")
		rf.AnchorPoint = Vector2.new(0.5, 0.5)
		rf.Position = UDim2.fromScale(0.5, 0.5)
		rf.Size = UDim2.fromOffset(820, 3)
		rf.Rotation = i * 18
		rf.BorderSizePixel = 0
		rf.ZIndex = 51
		rf.Parent = rays
		acc(rf, "BackgroundColor3")
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.84), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = rf
	end
	loop(rays, TweenInfo.new(28, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })

	-- rising sparkles
	for i = 1, 22 do
		local d = Instance.new("Frame")
		local sz = rnd:NextInteger(2, 5)
		local x = rnd:NextNumber(0.03, 0.97)
		d.Size = UDim2.fromOffset(sz, sz)
		d.Position = UDim2.new(x, 0, 1.05, 0)
		d.BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(255, 205, 90) or Color3.fromRGB(125, 195, 255)
		d.BackgroundTransparency = 0.15
		d.BorderSizePixel = 0
		d.ZIndex = 52
		d.Parent = sp
		corner(d, 3)
		loop(d, TweenInfo.new(rnd:NextNumber(2.6, 4.8), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, rnd:NextNumber(0, 2)),
			{ Position = UDim2.new(x, 0, -0.05, 0), BackgroundTransparency = 1 })
	end

	-- floating vector bullets around the logo
	local spots = { { -255, -70, 58, -38 }, { 260, -96, 48, 32 }, { -214, 104, 42, 24 }, { 236, 96, 62, -20 } }
	for k, s in ipairs(spots) do
		local bf = U.bullet(sp, s[3])
		bf.ZIndex = 52
		bf.Position = UDim2.new(0.5, s[1], 0.5, s[2] - 44)
		bf.Rotation = s[4]
		loop(bf, TweenInfo.new(1.7 + k * 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Position = UDim2.new(0.5, s[1], 0.5, s[2] - 58), Rotation = s[4] + 16 })
	end

	-- expanding rings and a breathing glow behind the logo
	for r = 0, 1 do
		local ring = Instance.new("Frame")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = center
		ring.Size = UDim2.fromOffset(170, 170)
		ring.BackgroundTransparency = 1
		ring.ZIndex = 52
		ring.Parent = sp
		corner(ring, 9999)
		local rs = Instance.new("UIStroke")
		rs.Thickness = 3
		rs.Parent = ring
		acc(rs, "Color")
		loop(ring, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, false, r * 0.8), { Size = UDim2.fromOffset(380, 380) })
		loop(rs, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, false, r * 0.8), { Transparency = 1 })
	end
	local glow = Instance.new("Frame")
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = center
	glow.Size = UDim2.fromOffset(360, 170)
	glow.BackgroundTransparency = 0.82
	glow.BorderSizePixel = 0
	glow.ZIndex = 52
	glow.Parent = sp
	corner(glow, 85)
	acc(glow, "BackgroundColor3")
	loop(glow, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Size = UDim2.fromOffset(430, 205), BackgroundTransparency = 0.93 })

	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = center
	holder.Size = UDim2.fromOffset(300, 300 / LOGO_AR)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 54
	holder.Parent = sp
	local hs = Instance.new("UIScale")
	hs.Scale = 0.3
	hs.Parent = holder
	local lg = logoView(holder, 300)
	lg.ZIndex = 54
	tw(hs, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
	loop(holder, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = UDim2.new(0.5, 0, 0.5, -52) })

	-- progress bar with a moving highlight
	local barBg = Instance.new("Frame")
	barBg.AnchorPoint = Vector2.new(0.5, 0)
	barBg.Position = UDim2.new(0.5, 0, 0.5, 88)
	barBg.Size = UDim2.fromOffset(280, 6)
	barBg.BorderSizePixel = 0
	barBg.ZIndex = 53
	barBg.Parent = sp
	sf(barBg, "BackgroundColor3", 3)
	corner(barBg, 3)
	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 54
	barFill.BackgroundColor3 = Color3.new(1, 1, 1)
	barFill.Parent = barBg
	corner(barFill, 3)
	acc(barFill, "BackgroundColor3")
	local bgd = Instance.new("UIGradient")
	bgd.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 150, 150)),
		ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 150, 150)),
	})
	bgd.Offset = Vector2.new(-1, 0)
	bgd.Parent = barFill
	loop(bgd, TweenInfo.new(0.9, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Offset = Vector2.new(1, 0) })
	local pct = lbl(sp, "", UDim2.new(0.5, 146, 0.5, 82), UDim2.fromOffset(46, 18), C_DIM, Enum.Font.GothamBold, 10)
	pct.Text = "0%"
	pct.ZIndex = 53
	local status = lbl(sp, "", UDim2.new(0.5, -200, 0.5, 104), UDim2.fromOffset(400, 16), C_DIM, Enum.Font.Gotham, 11, Enum.TextXAlignment.Center)
	status.ZIndex = 53
	local hint = lbl(sp, "", UDim2.new(0.5, -200, 1, -26), UDim2.fromOffset(400, 14), C_DIM, Enum.Font.Gotham, 9, Enum.TextXAlignment.Center)
	trl(hint, "Text", "Tap to skip")
	hint.ZIndex = 53

	-- without the logo image the brand name is typed out instead
	if not logoAsset then
		local title = lbl(sp, "", UDim2.new(0.5, -220, 0.5, 40), UDim2.fromOffset(440, 32), Color3.new(1, 1, 1), Enum.Font.GothamBlack, 26, Enum.TextXAlignment.Center)
		title.ZIndex = 53
		for i = 1, utf8.len(BRAND) do
			title.Text = BRAND:sub(1, (utf8.offset(BRAND, i + 1) or (#BRAND + 1)) - 1)
			pause(0.04)
		end
	end

	pause(0.4)
	local steps = {
		{ "Loading core", 0.25 }, { "Camera aimbot", 0.5 }, { "Silent aim + hooks", 0.72 },
		{ "ESP and radar", 0.9 }, { "Ready", 1 },
	}
	for _, st in ipairs(steps) do
		if not alive then break end
		trl(status, "Text", st[1])
		pct.Text = math.floor(st[2] * 100) .. "%"
		tw(barFill, 0.3, { Size = UDim2.fromScale(st[2], 1) }, Enum.EasingStyle.Quad)
		pause(0.34)
	end
	pause(0.25)
	-- the splash slides up while the menu drops in from the top
	tw(sp, 0.55, { Position = UDim2.new(0, 0, -1, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
	task.delay(0.9, function()
		for _, t in ipairs(tws) do pcall(function() t:Cancel() end) end
		pcall(function() sp:Destroy() end)
	end)
	pause(0.4)
end

U.applyFX()
task.spawn(function()
	if U.fxOn("Splash") then pcall(runSplash) end
	if not alive then return end
	U.pill.Visible = true
	setMenu(true)
	tw(U.chev, 0.2, { Rotation = 180 })
	notify(tr("Welcome to") .. " " .. BRAND)
end)
