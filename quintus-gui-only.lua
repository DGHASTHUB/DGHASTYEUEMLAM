--!nolint
--[[
    QUINTUS USER-INTERFACE - GUI ONLY
    Original UI library: Alchemy Team (discord.gg/alchemyhub), Copyright (c) 2023-2026 Alchemy Hub.
    Credit and original license notice belong to the original authors; this file is a stripped copy.

    Removed from the original: anti-tamper / crash code, remote code loading (watermark, request
    module, language packs, plugins), license-gate check, Profile + Game tabs, server hop,
    config / language / background / UI-setting managers, plugin loader, console banner.
    Kept: window, tabs, sections and every UI element, notifications, themes.

    Usage:
        local Quintus = loadstring(readfile("quintus-gui-only.lua"))()
        local Window  = Quintus:CreateWindow({ TabPosition = "Center" })
        local Tab     = Window:AddTab({ Icon = "circle-person-bold", Title = "Main", Mode = "Full" })
        local Section = Tab:AddSection({ Title = "Hello", Position = "Left" })
]]

local made_by = "x2Neptune & alpaca"
local i__version = "v3.07.1 (gui-only)"

-- Environment shims
if not cloneref then cloneref = function(f) return f end end
local _env = getfenv(1)
_env.LPH_NO_VIRTUALIZE = function(f) return f end
_env.LPH_ENCNUM = function(...) return ... end
_env.LPH_ENCSTR = function(...) return ... end

-- Only used to download logo / image assets (never executed as code).
local getGit = function(project, path)
    local url = "https://raw.githubusercontent.com/x2neptunereal/" .. project .. "/main/" .. path
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" then return res end
    return nil
end


gethui = gethui or get_hidden_gui
getcustomasset = getcustomasset or getsynasset
getgenv = getgenv or getfenv

local LOAD_ENV = LPH_NO_VIRTUALIZE(function()
	if game:GetService("RunService"):IsStudio() then
		local BaseWorkspace = Instance.new("Folder", game:GetService("ReplicatedFirst"))

		BaseWorkspace.Name = "PRI\0."
			.. tostring(string.char(math.random(50, 120)))
			.. tostring(string.char(math.random(50, 120)))
			.. tostring(string.char(math.random(50, 120)))
			.. tostring(string.char(math.random(50, 120)))
			.. tostring(string.char(math.random(50, 120)))
			.. tostring(string.char(math.random(50, 120)))

		local __get_path_c = function(path)
			return (string.find(path, "/", 1, true) and string.split(path, "/"))
				or (string.find(path, "\\", 1, true) and string.split(path, "\\"))
				or { path }
		end

		local __get_path = function(path)
			local main = __get_path_c(path)

			local block = BaseWorkspace

			for i, v in next, main do
				block = block[v]
			end

			return block
		end

		getgenv().readfile = function(path)
			local path: StringValue = __get_path(path)

			return path.Value
		end

		getgenv().isfile = function(path)
			local success, message = pcall(function()
				return __get_path(path)
			end)

			if success and not message:IsA("Folder") then
				return true
			end

			return false
		end

		getgenv().isfolder = function(path)
			local success, message = pcall(function()
				return __get_path(path)
			end)

			if success and message:IsA("Folder") then
				return true
			end

			return false
		end

		getgenv().writefile = function(path, content)
			local main = __get_path_c(path)

			local block = BaseWorkspace

			for i, v in next, main do
				local item = block:FindFirstChild(v)
				if not item then
					local c = Instance.new("StringValue", block)

					c.Name = tostring(v)
					c.Value = content
				else
					if item:IsA("StringValue") and tostring(item) == v then
						item.Name = tostring(v)
						item.Value = content
					end

					block = item
				end
			end
		end

		getgenv().listfiles = function(path)
			local fold = __get_path(path)
			local pa = {}

			for i, v in next, fold:GetChildren() do
				if v:IsA("StringValue") then
					table.insert(pa, path .. "/" .. tostring(v))
				end
			end

			return pa
		end

		getgenv().makefolder = function(path)
			local main = __get_path_c(path)

			local block = BaseWorkspace

			for i, v in next, main do
				local item = block:FindFirstChild(v)
				if not item then
					local c = Instance.new("Folder", block)

					c.Name = tostring(v)
				else
					block = item
				end
			end
		end

		getgenv().delfile = function(path)
			local main = __get_path_c(path)

			local block = BaseWorkspace

			for i, v in next, main do
				local item = block:FindFirstChild(v)
				if item and item:IsA("StringValue") then
					item:Destroy()
				else
					block = item
				end
			end
		end
	end
end)

LOAD_ENV()

writefile = writefile or getgenv().writefile
makefolder = makefolder or getgenv().makefolder
readfile = readfile or getgenv().readfile
delfolder = delfolder or getgenv().delfolder
delfile = delfile or getgenv().delfile
listfiles = listfiles or getgenv().listfiles
isfolder = isfolder or getgenv().isfolder
isfile = isfile or getgenv().isfile

local quintus = {}

quintus.isPremium = getgenv().script_key and getgenv().premium

quintus.BuiltInRegular = Font.new(
	"rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",
	Enum.FontWeight.Regular,
	Enum.FontStyle.Normal
)
quintus.BuiltInBold = Font.new(
	"rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

local cloneref = cloneref or function(f)
	return f
end
local TweenService: TweenService = cloneref(game:GetService("TweenService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local Players: Players = cloneref(game:GetService("Players"))
local HttpService: HttpService = cloneref(game:GetService("HttpService"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local LocalPlayer: Player = Players.LocalPlayer
local CoreGui: PlayerGui = (gethui and gethui())
	or (get_hidden_gui and get_hidden_gui())
	or cloneref(game:FindFirstChild("CoreGui"))
	or cloneref(LocalPlayer.PlayerGui)
local Mouse: Mouse = LocalPlayer:GetMouse()
local CurrentCamera: Camera = cloneref(workspace.CurrentCamera)
local ProtectGui = protect_gui or protectgui or (syn and syn.protect_gui) or function(s)
	return s
end

local OnCallbackEvent = Instance.new("BindableEvent")
local GlobalWindow = Instance.new("ScreenGui")

quintus.ManualDelay = 0.125
quintus.ManualTween = TweenInfo.new(0.125)
quintus.SlowyTween = TweenInfo.new(0.25)
quintus.UpdateMotion = LPH_NO_VIRTUALIZE(function(self, reduced)
	if reduced then
		quintus.ManualDelay = 0
		quintus.ManualTween = TweenInfo.new(0)
		quintus.SlowyTween = TweenInfo.new(0)
	else
		quintus.ManualDelay = 0.125
		quintus.ManualTween = TweenInfo.new(0.125)
		quintus.SlowyTween = TweenInfo.new(0.25)
	end
end)

quintus.WindowSizes = {
	Normal = UDim2.new(0, 556, 0, 391),
	Default = UDim2.new(0, 833, 0, 588),
}
quintus.Connections = {}
quintus.Stroke = false
quintus.StrokeFrame = false

quintus.Version = "1.0.2"
quintus.License =
	"do you know if you wake up at 3 am and go to the kitchen and scream I LOVE ALCHEMY HUB 1,000 time mysterious figure called your mom will absolutely beat the shit out of you"

quintus.SpecialAssets = {}

pcall(LPH_NO_VIRTUALIZE(function()
	if not isfolder("alchemy") then
		makefolder("alchemy")
	end

	if not isfolder("alchemy/special") then
		makefolder("alchemy/special")
	end

	if not isfile("alchemy/special/saturation_value_gradient.webp") then
		writefile(
			"alchemy/special/saturation_value_gradient.webp",
			game:HttpGet("https://raw.githubusercontent.com/x2neptunereal/Alchemy/main/ui/quintus/sat_vg.webp")
		)
	end

	quintus.SpecialAssets["#001"] = getcustomasset("alchemy/special/saturation_value_gradient.webp")
end))

------------------------

quintus.RandomString = LPH_NO_VIRTUALIZE(function()
	return string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
		.. string.rep(string.char(math.random(1, 7)), math.random(1, 4))
end)
	
local hi = "9d2a9ef7217a66706a0580caa4cc61c7" .. "" .. "2b2dc68e0170f886ca9192d5a5078e71"

GlobalWindow.Name = quintus.RandomString()
GlobalWindow.IgnoreGuiInset = true
GlobalWindow.ZIndexBehavior = Enum.ZIndexBehavior.Global
GlobalWindow.ResetOnSpawn = false
GlobalWindow.Parent = CoreGui

quintus.ScreenGui = GlobalWindow
quintus.Flags = {}
quintus.AccentColor = Color3.fromRGB(0, 255, 132) --Color3.fromRGB(255, 107, 0) --Color3.fromRGB(0, 255, 132)
quintus.CurrentTheme = "Dark"
quintus.ThemeColor = {
	Dark = {
		Main = Color3.fromRGB(23, 23, 23),
		Second = Color3.fromRGB(28, 28, 28),
		Third = Color3.fromRGB(36, 36, 36),
		Items = Color3.fromRGB(21, 21, 21),
		Text = Color3.fromRGB(255, 255, 255),
	},
}

quintus.Language = "English"

quintus.Keybind = "Insert"
quintus.RegisiteryColor = {}
quintus.SizeX = 556
quintus.SizeY = 396
quintus.RealSize = UDim2.new(0, quintus.SizeX, 0, quintus.SizeY)

getgenv().acm_accentcolor = quintus.AccentColor

function quintus:AddToRegisiteryColor(Element, Property)
	table.insert(quintus.RegisiteryColor, {
		v1 = Element,
		v2 = Property,
	})
end

quintus.UpdateAccentColor = LPH_NO_VIRTUALIZE(function(self, NewColor, notForce)
	if not notForce then
		quintus.AccentColor = NewColor
	end

	getgenv().acm_accentcolor = NewColor

	for i, v in next, quintus.RegisiteryColor do
		v.v1[v.v2] = (notForce and NewColor) or quintus.AccentColor
	end
end)

quintus.RegisiteryFont = {}
quintus.AllFont = {
	Gotham = {
		Rg = Enum.Font.GothamMedium,
		Bd = Enum.Font.GothamBold
	},
	FredokaOne = {
		Rg = Enum.Font.FredokaOne,
		Bd = Enum.Font.FredokaOne
	},
	SpecialElite = {
		Rg = Enum.Font.SpecialElite,
		Bd = Enum.Font.SpecialElite
	},
	Code = {
		Rg = Enum.Font.Code,
		Bd = Enum.Font.Code
	},
	Merriweather = {
		Rg = Enum.Font.Merriweather,
		Bd = Enum.Font.Merriweather
	},
}
function quintus:AddToRegisiteryFont(Element, Stage)
	local stage = Stage or "Bd"
	table.insert(quintus.RegisiteryFont, {Element, stage})
end

quintus.CurrentFont = {
	Rg = Enum.Font.GothamMedium,
	Bd = Enum.Font.GothamBold
}

quintus.UpdateFont = LPH_NO_VIRTUALIZE(function(self, font)
	if not quintus.AllFont[font] then return end

	quintus.CurrentFont = {Rg = quintus.AllFont[font].Rg, Bd = quintus.AllFont[font].Bd}
	for i, v in next, quintus.RegisiteryFont do
		pcall(function()
			local stage = v[2] or "Bd"
			if quintus.AllFont[font][stage] then
				v[1].Font = quintus.AllFont[font][stage]
			end
		end)
	end
end)


quintus.BackgroundVisible = false
quintus.BackgroundID = ""
quintus.BackgroundImage = nil
quintus.BackgroundOpacity = 0

quintus.GlobalFlags = {}
quintus.ButtonFlags = {}
local gbFlag = 0
quintus.AddGlobalFlags = function(Element)
	gbFlag = gbFlag + 1
	quintus.GlobalFlags[tostring(gbFlag)] = Element

	return Element
end


quintus.LoadIcon = LPH_NO_VIRTUALIZE(function()
	quintus.RobloxIcon = {
		["3d-cube-arrow-left"] = "3d-cube-arrow-left",
		["amazon"] = "amazon",
		["arm-left"] = "arm-left",
		["arm-right"] = "arm-right",
		["arrow-curl-to-left"] = "arrow-curl-to-left",
		["arrow-curl-to-right"] = "arrow-curl-to-right",
		["arrow-down-to-line"] = "arrow-down-to-line",
		["arrow-large-down"] = "arrow-large-down",
		["arrow-large-left"] = "arrow-large-left",
		["arrow-large-right"] = "arrow-large-right",
		["arrow-large-up"] = "arrow-large-up",
		["arrow-right-from-portrait-rectangle"] = "arrow-right-from-portrait-rectangle",
		["arrow-right-to-portrait-rectangle"] = "arrow-right-to-portrait-rectangle",
		["arrow-rotate-down-dashed"] = "arrow-rotate-down-dashed",
		["arrow-rotate-right"] = "arrow-rotate-right",
		["arrow-rotate-right-dashed"] = "arrow-rotate-right-dashed",
		["arrow-small-down"] = "arrow-small-down",
		["arrow-small-left"] = "arrow-small-left",
		["arrow-small-right"] = "arrow-small-right",
		["arrow-small-up"] = "arrow-small-up",
		["arrow-spin-clockwise"] = "arrow-spin-clockwise",
		["arrow-spin-clockwise-10"] = "arrow-spin-clockwise-10",
		["arrow-spin-clockwise-15"] = "arrow-spin-clockwise-15",
		["arrow-spin-clockwise-30"] = "arrow-spin-clockwise-30",
		["arrow-spin-counter-clockwise-10"] = "arrow-spin-counter-clockwise-10",
		["arrow-spin-counter-clockwise-15"] = "arrow-spin-counter-clockwise-15",
		["arrow-spin-counter-clockwise-30"] = "arrow-spin-counter-clockwise-30",
		["arrow-thick-to-left"] = "arrow-thick-to-left",
		["arrow-thick-to-right"] = "arrow-thick-to-right",
		["arrow-up-from-landscape-rectangle"] = "arrow-up-from-landscape-rectangle",
		["arrow-up-right-from-square"] = "arrow-up-right-from-square",
		["arrow-wide-short-down"] = "arrow-wide-short-down",
		["arrow-wide-short-left"] = "arrow-wide-short-left",
		["arrow-wide-short-right"] = "arrow-wide-short-right",
		["arrow-wide-short-up"] = "arrow-wide-short-up",
		["arrows-small-directional"] = "arrows-small-directional",
		["audio-wave-dotted-line"] = "audio-wave-dotted-line",
		["backpack"] = "backpack",
		["beard"] = "beard",
		["bell"] = "bell",
		["bell-clock"] = "bell-clock",
		["bell-plus"] = "bell-plus",
		["bell-slash"] = "bell-slash",
		["belt"] = "belt",
		["binoculars"] = "binoculars",
		["book-closed"] = "book-closed",
		["bookmark"] = "bookmark",
		["bow-tie"] = "bow-tie",
		["building-store"] = "building-store",
		["bullet-flying"] = "bullet-flying",
		["butterfly-wings"] = "butterfly-wings",
		["calendar"] = "calendar",
		["calendar-plus"] = "calendar-plus",
		["calendar-star"] = "calendar-star",
		["camera-small"] = "camera-small",
		["caret-small-down"] = "caret-small-down",
		["caret-small-left"] = "caret-small-left",
		["caret-small-right"] = "caret-small-right",
		["caret-small-up"] = "caret-small-up",
		["chain-link"] = "chain-link",
		["chart-four-vertical-bars"] = "chart-four-vertical-bars",
		["chart-line"] = "chart-line",
		["chart-pie"] = "chart-pie",
		["chart-scatter-plot"] = "chart-scatter-plot",
		["chart-three-vertical-bars"] = "chart-three-vertical-bars",
		["check"] = "check",
		["check-large"] = "check-large",
		["check-small"] = "check-small",
		["chevron-large-down"] = "chevron-large-down",
		["chevron-large-down-to-line"] = "chevron-large-down-to-line",
		["chevron-large-left"] = "chevron-large-left",
		["chevron-large-left-to-line"] = "chevron-large-left-to-line",
		["chevron-large-right"] = "chevron-large-right",
		["chevron-large-right-to-line"] = "chevron-large-right-to-line",
		["chevron-large-up"] = "chevron-large-up",
		["chevron-large-up-to-line"] = "chevron-large-up-to-line",
		["chevron-small-down"] = "chevron-small-down",
		["chevron-small-down-to-line"] = "chevron-small-down-to-line",
		["chevron-small-left"] = "chevron-small-left",
		["chevron-small-left-to-line"] = "chevron-small-left-to-line",
		["chevron-small-right"] = "chevron-small-right",
		["chevron-small-right-to-line"] = "chevron-small-right-to-line",
		["chevron-small-up"] = "chevron-small-up",
		["chevron-small-up-to-line"] = "chevron-small-up-to-line",
		["circle-check"] = "circle-check",
		["circle-i"] = "circle-i",
		["circle-minus"] = "circle-minus",
		["circle-person"] = "circle-person",
		["circle-person-three-horizontal-bars-wrapping-right"] = "circle-person-three-horizontal-bars-wrapping-right",
		["circle-play"] = "circle-play",
		["circle-plus"] = "circle-plus",
		["circle-question"] = "circle-question",
		["circle-slash"] = "circle-slash",
		["circle-star"] = "circle-star",
		["circle-three-dots-horizontal"] = "circle-three-dots-horizontal",
		["circle-three-dots-vertical"] = "circle-three-dots-vertical",
		["circle-x"] = "circle-x",
		["clock"] = "clock",
		["clock-dashed"] = "clock-dashed",
		["clock-spin-reverse"] = "clock-spin-reverse",
		["clock-spin-reverse-dashed"] = "clock-spin-reverse-dashed",
		["clothes-hanger"] = "clothes-hanger",
		["cloud"] = "cloud",
		["cloud-arrow-down"] = "cloud-arrow-down",
		["code"] = "code",
		["compact-makeup-brush"] = "compact-makeup-brush",
		["compass"] = "compass",
		["controller-with-cog"] = "controller-with-cog",
		["crop"] = "crop",
		["crosshairs"] = "crosshairs",
		["crosshairs-slash"] = "crosshairs-slash",
		["cube-vertexes"] = "cube-vertexes",
		["curved-rectangle-megaphone"] = "curved-rectangle-megaphone",
		["diagonal-line-pattern"] = "diagonal-line-pattern",
		["diagonal-line-pattern-sticker"] = "diagonal-line-pattern-sticker",
		["diamond-simplified"] = "diamond-simplified",
		["discord"] = "discord",
		["disguise-nose-glasses"] = "disguise-nose-glasses",
		["document-circle-slash"] = "document-circle-slash",
		["document-list-heart"] = "document-list-heart",
		["door-open-arrow-to-bottom-right"] = "door-open-arrow-to-bottom-right",
		["dress"] = "dress",
		["dual-arrows-horizontal"] = "dual-arrows-horizontal",
		["dual-arrows-to-corners"] = "dual-arrows-to-corners",
		["dual-arrows-vertical"] = "dual-arrows-vertical",
		["envelope"] = "envelope",
		["eraser"] = "eraser",
		["eye"] = "eye",
		["eye-slash"] = "eye-slash",
		["eye-with-eyeliner"] = "eye-with-eyeliner",
		["eyebrows"] = "eyebrows",
		["eyelashes"] = "eyelashes",
		["face-winking"] = "face-winking",
		["facebook"] = "facebook",
		["file-box"] = "file-box",
		["fingerprint"] = "fingerprint",
		["flag"] = "flag",
		["flame"] = "flame",
		["folder"] = "folder",
		["fountain-pen-nib"] = "fountain-pen-nib",
		["four-bars-horizontal-center-aligned"] = "four-bars-horizontal-center-aligned",
		["four-bars-horizontal-chevron-left"] = "four-bars-horizontal-chevron-left",
		["four-bars-horizontal-chevron-right"] = "four-bars-horizontal-chevron-right",
		["four-bars-horizontal-justified-aligned"] = "four-bars-horizontal-justified-aligned",
		["four-bars-horizontal-left-aligned"] = "four-bars-horizontal-left-aligned",
		["four-bars-horizontal-right-aligned"] = "four-bars-horizontal-right-aligned",
		["frame-bubble-slash"] = "frame-bubble-slash",
		["frame-bubble-soundwave"] = "frame-bubble-soundwave",
		["frame-camera"] = "frame-camera",
		["frame-camera-center"] = "frame-camera-center",
		["frame-collapsed"] = "frame-collapsed",
		["frame-corners"] = "frame-corners",
		["frame-expanded"] = "frame-expanded",
		["frame-face"] = "frame-face",
		["frame-person-torso"] = "frame-person-torso",
		["frame-record"] = "frame-record",
		["frame-single-bar-horizontal"] = "frame-single-bar-horizontal",
		["frame-soundwave"] = "frame-soundwave",
		["frame-video-camera"] = "frame-video-camera",
		["gear"] = "gear",
		["generic-dpad"] = "generic-dpad",
		["gift-box"] = "gift-box",
		["gift-card"] = "gift-card",
		["glasses"] = "glasses",
		["globe-detailed"] = "globe-detailed",
		["globe-simplified"] = "globe-simplified",
		["globe-simplipfied-speech-bubble"] = "globe-simplipfied-speech-bubble",
		["grid"] = "grid",
		["guilded"] = "guilded",
		["hack-week"] = "hack-week",
		["hammer-code"] = "hammer-code",
		["hand-curved-arrow-left"] = "hand-curved-arrow-left",
		["hand-dual-arrows"] = "hand-dual-arrows",
		["hand-ellipse"] = "hand-ellipse",
		["hand-half-ellipse"] = "hand-half-ellipse",
		["hand-two-arrows-horizontal"] = "hand-two-arrows-horizontal",
		["hashtag"] = "hashtag",
		["hat-fedora"] = "hat-fedora",
		["hat-toque"] = "hat-toque",
		["head-blank"] = "head-blank",
		["head-blush"] = "head-blush",
		["head-female"] = "head-female",
		["head-freckles"] = "head-freckles",
		["head-lips"] = "head-lips",
		["head-male"] = "head-male",
		["headphones"] = "headphones",
		["headphones-arrow-up"] = "headphones-arrow-up",
		["headphones-arrow-up-lock"] = "headphones-arrow-up-lock",
		["headphones-slash"] = "headphones-slash",
		["headphones-x"] = "headphones-x",
		["headphones-x-lock"] = "headphones-x-lock",
		["heart"] = "heart",
		["house"] = "house",
		["image"] = "image",
		["image-stacked"] = "image-stacked",
		["instagram"] = "instagram",
		["jacket"] = "jacket",
		["key"] = "key",
		["key-alt"] = "key-alt",
		["key-apostrophe"] = "key-apostrophe",
		["key-arrow-down"] = "key-arrow-down",
		["key-arrow-right"] = "key-arrow-right",
		["key-arrow-up"] = "key-arrow-up",
		["key-asterisk"] = "key-asterisk",
		["key-backspace"] = "key-backspace",
		["key-caps-lock"] = "key-caps-lock",
		["key-caret"] = "key-caret",
		["key-comma"] = "key-comma",
		["key-command"] = "key-command",
		["key-control"] = "key-control",
		["key-grave-accent"] = "key-grave-accent",
		["key-period"] = "key-period",
		["key-return"] = "key-return",
		["key-shift"] = "key-shift",
		["key-space"] = "key-space",
		["key-tab"] = "key-tab",
		["language-characters"] = "language-characters",
		["leg-left"] = "leg-left",
		["leg-right"] = "leg-right",
		["lightning-bolt"] = "lightning-bolt",
		["linkedin"] = "linkedin",
		["lips"] = "lips",
		["lipstick"] = "lipstick",
		["list-bulleted"] = "list-bulleted",
		["location-pin"] = "location-pin",
		["location-pin-map"] = "location-pin-map",
		["lock-closed"] = "lock-closed",
		["lollipop"] = "lollipop",
		["magnifying-glass"] = "magnifying-glass",
		["magnifying-glass-minus"] = "magnifying-glass-minus",
		["magnifying-glass-plus"] = "magnifying-glass-plus",
		["mascara"] = "mascara",
		["megaphone"] = "megaphone",
		["memory-card"] = "memory-card",
		["messenger"] = "messenger",
		["microphone"] = "microphone",
		["microphone-slash"] = "microphone-slash",
		["microphone-text-box"] = "microphone-text-box",
		["microphone-triangle-exclamation"] = "microphone-triangle-exclamation",
		["minus"] = "minus",
		["minus-small"] = "minus-small",
		["mirror-standing"] = "mirror-standing",
		["moments"] = "moments",
		["moon"] = "moon",
		["mouse-button-left"] = "mouse-button-left",
		["mouse-button-right"] = "mouse-button-right",
		["mouse-scrollwheel"] = "mouse-scrollwheel",
		["music-note"] = "music-note",
		["nebula"] = "nebula",
		["necklace"] = "necklace",
		["nine-dots-grid"] = "nine-dots-grid",
		["ninja"] = "ninja",
		["nose"] = "nose",
		["page"] = "page",
		["paint-brush"] = "paint-brush",
		["paint-bucket"] = "paint-bucket",
		["pants"] = "pants",
		["pants-2d-text"] = "pants-2d-text",
		["paper-airplane"] = "paper-airplane",
		["parrot"] = "parrot",
		["pause-large"] = "pause-large",
		["pause-small"] = "pause-small",
		["pencil"] = "pencil",
		["pencil-square"] = "pencil-square",
		["person"] = "person",
		["person-arrow-from-bottom-right"] = "person-arrow-from-bottom-right",
		["person-check"] = "person-check",
		["person-circle-slash"] = "person-circle-slash",
		["person-climbing"] = "person-climbing",
		["person-clock"] = "person-clock",
		["person-falling"] = "person-falling",
		["person-graduate"] = "person-graduate",
		["person-jumping"] = "person-jumping",
		["person-magnifying-glass"] = "person-magnifying-glass",
		["person-photo-camera"] = "person-photo-camera",
		["person-play"] = "person-play",
		["person-play-clock"] = "person-play-clock",
		["person-plus"] = "person-plus",
		["person-racing"] = "person-racing",
		["person-running"] = "person-running",
		["person-standing"] = "person-standing",
		["person-standing-arrow-reverse"] = "person-standing-arrow-reverse",
		["person-standing-dual-arrows-vertical"] = "person-standing-dual-arrows-vertical",
		["person-standing-gear"] = "person-standing-gear",
		["person-swimming"] = "person-swimming",
		["person-teleport"] = "person-teleport",
		["person-trash-can"] = "person-trash-can",
		["person-walking"] = "person-walking",
		["person-with-smaller-person"] = "person-with-smaller-person",
		["phone"] = "phone",
		["phone-down"] = "phone-down",
		["phone-plus"] = "phone-plus",
		["phone-volume"] = "phone-volume",
		["phone-x"] = "phone-x",
		["photo-camera"] = "photo-camera",
		["photo-camera-face"] = "photo-camera-face",
		["photo-camera-slash"] = "photo-camera-slash",
		["picture-in-picture"] = "picture-in-picture",
		["pig"] = "pig",
		["pin"] = "pin",
		["pin-slash"] = "pin-slash",
		["play-large"] = "play-large",
		["play-small"] = "play-small",
		["plus-large"] = "plus-large",
		["plus-small"] = "plus-small",
		["premium"] = "premium",
		["ps-circle"] = "ps-circle",
		["ps-dpad-down"] = "ps-dpad-down",
		["ps-dpad-left"] = "ps-dpad-left",
		["ps-dpad-right"] = "ps-dpad-right",
		["ps-dpad-up"] = "ps-dpad-up",
		["ps-l1"] = "ps-l1",
		["ps-l2"] = "ps-l2",
		["ps-l3"] = "ps-l3",
		["ps-r1"] = "ps-r1",
		["ps-r2"] = "ps-r2",
		["ps-r3"] = "ps-r3",
		["ps-square"] = "ps-square",
		["ps-stick-left"] = "ps-stick-left",
		["ps-stick-right"] = "ps-stick-right",
		["ps-triagle"] = "ps-triagle",
		["ps-x"] = "ps-x",
		["ps4-options"] = "ps4-options",
		["ps4-share"] = "ps4-share",
		["ps4-touchpad"] = "ps4-touchpad",
		["ps5-options"] = "ps5-options",
		["ps5-share"] = "ps5-share",
		["ps5-touchpad"] = "ps5-touchpad",
		["pumpkin"] = "pumpkin",
		["purse"] = "purse",
		["rectangle-list"] = "rectangle-list",
		["rectangle-numbers-counting"] = "rectangle-numbers-counting",
		["rectangle-person-with-three-horizontal-lines"] = "rectangle-person-with-three-horizontal-lines",
		["robux"] = "robux",
		["rosette-seven-point"] = "rosette-seven-point",
		["rosette-ten-point"] = "rosette-ten-point",
		["seven-point-rosette"] = "seven-point-rosette",
		["shield-check"] = "shield-check",
		["shield-lock"] = "shield-lock",
		["shirt"] = "shirt",
		["shirt-2d-text"] = "shirt-2d-text",
		["shirt-pants"] = "shirt-pants",
		["shoe-left"] = "shoe-left",
		["shoe-right"] = "shoe-right",
		["shopping-basket"] = "shopping-basket",
		["shopping-basket-check"] = "shopping-basket-check",
		["shopping-cart"] = "shopping-cart",
		["shorts"] = "shorts",
		["sidebar"] = "sidebar",
		["signal-exclamation"] = "signal-exclamation",
		["six-dots-two-column-grid"] = "six-dots-two-column-grid",
		["skip-end-large"] = "skip-end-large",
		["skip-end-small"] = "skip-end-small",
		["skip-next-large"] = "skip-next-large",
		["skip-next-small"] = "skip-next-small",
		["skip-previous-large"] = "skip-previous-large",
		["skip-previous-small"] = "skip-previous-small",
		["skip-start-large"] = "skip-start-large",
		["skip-start-small"] = "skip-start-small",
		["smartphone-portrait"] = "smartphone-portrait",
		["speaker"] = "speaker",
		["speaker-slash"] = "speaker-slash",
		["speaker-triangle-exclamation"] = "speaker-triangle-exclamation",
		["speaker-x"] = "speaker-x",
		["speech-bubble-align-center"] = "speech-bubble-align-center",
		["speech-bubble-align-left"] = "speech-bubble-align-left",
		["speech-bubble-exclamation"] = "speech-bubble-exclamation",
		["speech-bubble-round"] = "speech-bubble-round",
		["square-bone"] = "square-bone",
		["square-books"] = "square-books",
		["square-check"] = "square-check",
		["square-code"] = "square-code",
		["square-dashed-person-standing"] = "square-dashed-person-standing",
		["square-dual-arrows-horizontal"] = "square-dual-arrows-horizontal",
		["square-dual-arrows-to-corner"] = "square-dual-arrows-to-corner",
		["square-face-sound"] = "square-face-sound",
		["square-face-waving-hand"] = "square-face-waving-hand",
		["square-face-winking"] = "square-face-winking",
		["square-minus"] = "square-minus",
		["square-person"] = "square-person",
		["squares-grid-plus"] = "squares-grid-plus",
		["squares-grid-qr"] = "squares-grid-qr",
		["stacked-squares-arrow-down-left"] = "stacked-squares-arrow-down-left",
		["stacked-squares-arrow-up-right"] = "stacked-squares-arrow-up-right",
		["stacked-squares-plus"] = "stacked-squares-plus",
		["star"] = "star",
		["stop-large"] = "stop-large",
		["stop-small"] = "stop-small",
		["studio"] = "studio",
		["sun"] = "sun",
		["sweater"] = "sweater",
		["sword"] = "sword",
		["tag-sparkle"] = "tag-sparkle",
		["teletype"] = "teletype",
		["tencent-qq"] = "tencent-qq",
		["text-b-bold"] = "text-b-bold",
		["text-box-microphone"] = "text-box-microphone",
		["text-h-subscript-1"] = "text-h-subscript-1",
		["text-h-subscript-2"] = "text-h-subscript-2",
		["text-h-subscript-3"] = "text-h-subscript-3",
		["text-i-italic"] = "text-i-italic",
		["text-s-strikethrough"] = "text-s-strikethrough",
		["text-u-underline"] = "text-u-underline",
		["text-uppercase-a-lowercase-a"] = "text-uppercase-a-lowercase-a",
		["text-x-subscript-2"] = "text-x-subscript-2",
		["text-x-superscript-2"] = "text-x-superscript-2",
		["three-bars-horizontal"] = "three-bars-horizontal",
		["three-bars-horizontal-chevron-left"] = "three-bars-horizontal-chevron-left",
		["three-bars-horizontal-narrowing"] = "three-bars-horizontal-narrowing",
		["three-bars-horizontal-triangles-vertical"] = "three-bars-horizontal-triangles-vertical",
		["three-bars-vertical-triangles-horizontal"] = "three-bars-vertical-triangles-horizontal",
		["three-chevrons-enlarging-down"] = "three-chevrons-enlarging-down",
		["three-chevrons-enlarging-up"] = "three-chevrons-enlarging-up",
		["three-dots-horizontal"] = "three-dots-horizontal",
		["three-dots-vertical"] = "three-dots-vertical",
		["three-horizontal-bars-wrapping-right"] = "three-horizontal-bars-wrapping-right",
		["three-people"] = "three-people",
		["three-ring-note"] = "three-ring-note",
		["three-sliders-horizontal"] = "three-sliders-horizontal",
		["three-stacked-squares-tilted"] = "three-stacked-squares-tilted",
		["thumb-down"] = "thumb-down",
		["thumb-up"] = "thumb-up",
		["tik-tok"] = "tik-tok",
		["tilt"] = "tilt",
		["torso"] = "torso",
		["trash-can"] = "trash-can",
		["triangle-exclamation"] = "triangle-exclamation",
		["trophy"] = "trophy",
		["tshirt"] = "tshirt",
		["tshirt-2d-text"] = "tshirt-2d-text",
		["tshirt-dual-arrows"] = "tshirt-dual-arrows",
		["twitch"] = "twitch",
		["twitter"] = "twitter",
		["two-arrows-down-and-up"] = "two-arrows-down-and-up",
		["two-arrows-from-center"] = "two-arrows-from-center",
		["two-arrows-left-right"] = "two-arrows-left-right",
		["two-arrows-loop-clockwise"] = "two-arrows-loop-clockwise",
		["two-arrows-loop-clockwise-1"] = "two-arrows-loop-clockwise-1",
		["two-arrows-loop-clockwise-infinity"] = "two-arrows-loop-clockwise-infinity",
		["two-arrows-spin-clockwise"] = "two-arrows-spin-clockwise",
		["two-arrows-spin-clockwise-plus"] = "two-arrows-spin-clockwise-plus",
		["two-arrows-switch-right"] = "two-arrows-switch-right",
		["two-arrows-to-center"] = "two-arrows-to-center",
		["two-folders"] = "two-folders",
		["two-location-pins-connecting-arrow"] = "two-location-pins-connecting-arrow",
		["two-makeup-brushes"] = "two-makeup-brushes",
		["two-people"] = "two-people",
		["two-people-speech-bubble"] = "two-people-speech-bubble",
		["two-stacked-squares"] = "two-stacked-squares",
		["two-switches-horizontal"] = "two-switches-horizontal",
		["verified-backplate"] = "verified-backplate",
		["verified-check"] = "verified-check",
		["verified-mono"] = "verified-mono",
		["video-camera"] = "video-camera",
		["video-camera-arrow-to-bottom-left"] = "video-camera-arrow-to-bottom-left",
		["video-camera-arrow-to-top-right"] = "video-camera-arrow-to-top-right",
		["video-camera-slash"] = "video-camera-slash",
		["video-camera-triangle-exclamation"] = "video-camera-triangle-exclamation",
		["video-camera-x"] = "video-camera-x",
		["wallet"] = "wallet",
		["we-chat"] = "we-chat",
		["whatsapp"] = "whatsapp",
		["x"] = "x",
		["x-small"] = "x-small",
		["xbox-a"] = "xbox-a",
		["xbox-a-pressed"] = "xbox-a-pressed",
		["xbox-a-unpressed"] = "xbox-a-unpressed",
		["xbox-b"] = "xbox-b",
		["xbox-dpad"] = "xbox-dpad",
		["xbox-dpad-down"] = "xbox-dpad-down",
		["xbox-dpad-left"] = "xbox-dpad-left",
		["xbox-dpad-right"] = "xbox-dpad-right",
		["xbox-dpad-up"] = "xbox-dpad-up",
		["xbox-lb"] = "xbox-lb",
		["xbox-lt"] = "xbox-lt",
		["xbox-menu"] = "xbox-menu",
		["xbox-rb"] = "xbox-rb",
		["xbox-rt"] = "xbox-rt",
		["xbox-stick-left"] = "xbox-stick-left",
		["xbox-stick-left-directional"] = "xbox-stick-left-directional",
		["xbox-stick-left-horizontal"] = "xbox-stick-left-horizontal",
		["xbox-stick-left-vertical"] = "xbox-stick-left-vertical",
		["xbox-stick-right"] = "xbox-stick-right",
		["xbox-stick-right-directional"] = "xbox-stick-right-directional",
		["xbox-stick-right-horizontal"] = "xbox-stick-right-horizontal",
		["xbox-stick-right-vertical"] = "xbox-stick-right-vertical",
		["xbox-view"] = "xbox-view",
		["xbox-x"] = "xbox-x",
		["xbox-y"] = "xbox-y",
		["xr-headset"] = "xr-headset",
		["youtube"] = "youtube",
	}
end)

quintus.IsMouseOverFrame = LPH_NO_VIRTUALIZE(function(self, Frame)
	if not Frame then
		return
	end

	local AbsPos: Vector2, AbsSize: Vector2 = Frame.AbsolutePosition, Frame.AbsoluteSize

	if
		Mouse.X >= AbsPos.X
		and Mouse.X <= AbsPos.X + AbsSize.X
		and Mouse.Y >= AbsPos.Y
		and Mouse.Y <= AbsPos.Y + AbsSize.Y
	then
		return true
	end
end)

quintus.CreateSignal = LPH_NO_VIRTUALIZE(function(self, DefaultValue)
	local __cache = Instance.new("BindableEvent")
	local bind = {
		Value = DefaultValue,
		__event = __cache,
	}

	function bind:GetValue()
		return bind.Value
	end

	function bind:SetValue(f)
		bind.Value = f

		return __cache:Fire(f)
	end

	function bind:Connect(f)
		return __cache.Event:Connect(f)
	end

	return bind
end)

quintus.SetIconMode = LPH_NO_VIRTUALIZE(function(self, Label: TextLabel, Icon: string)
	local useBold = string.lower(string.sub(Icon, -5)) == "-bold"

	if useBold then
		Label.Text = Icon:sub(1, -6)
		Label.FontFace = quintus.BuiltInBold
	else
		Label.Text = Icon
		Label.FontFace = quintus.BuiltInRegular
	end
end)

quintus.IsStudio = RunService:IsStudio()
quintus.IsMobile = UserInputService.TouchEnabled

local Palette = {
	Color3.fromRGB(255, 120, 120),
	Color3.fromRGB(255, 188, 120),
	Color3.fromRGB(255, 246, 120),
	Color3.fromRGB(152, 255, 120),
	Color3.fromRGB(120, 255, 201),
	Color3.fromRGB(120, 233, 255),
	Color3.fromRGB(120, 172, 255),
	Color3.fromRGB(165, 120, 255),
	Color3.fromRGB(255, 120, 237),
}
local count = #Palette
local speed = 3

quintus.Rainbow = Palette[1]  -- the variable that loops

RunService.Heartbeat:Connect(function()
	local pos = (os.clock() * speed) % count
	local i = math.floor(pos) + 1
	local nextI = (i % count) + 1
	local alpha = pos - math.floor(pos)
	quintus.Rainbow = Palette[i]:Lerp(Palette[nextI], alpha)
end)

quintus.Clean = LPH_NO_VIRTUALIZE(function(self, Connection)
	local Table = {
		Connection = Connection,
		Destroy = function()
			if typeof(Connection) == "thread" then
				pcall(task.cancel, Connection)
			elseif typeof(Connection) == "Instance" and Connection.Parent then
				Connection:Destroy()
			elseif typeof(Connection) == "RBXScriptConnection" and Connection.Connected then
				Connection:Disconnect()
			elseif typeof(Connection) == "function" then
				pcall(Connection)
			end
		end
	}
	table.insert(self.Connections, Table)
	return Table
end)

quintus.Stopped = false
quintus.Stop = LPH_NO_VIRTUALIZE(function(self)
	for _, v in self.Connections do
		v:Destroy()
	end
	table.clear(self.Connections)

	quintus.Stopped = true
	task.wait(0.05)
	
	for _, v in quintus.Flags do
		if v.SetToggle then
			v:SetValue(false)
		end
	end
	GlobalWindow:Destroy()
end)

quintus.CreateInput = LPH_NO_VIRTUALIZE(function(self, Frame, Callback, notFull)
	local Button = Instance.new("ImageButton", Frame)

	Button.AnchorPoint = Vector2.new(0.5, 0.5)
	Button.Position = UDim2.new(0.5, 0, 0.5, 0)
	Button.ZIndex = Frame.ZIndex + 10
	Button.Size = notFull and UDim2.fromScale(0.5, 1) or UDim2.fromScale(1, 1)
	Button.BackgroundTransparency = 1
	Button.ImageTransparency = 1
	Button.Image = "rbxasset://textuers/translateIcon.png"

	if Callback then
		return Button, quintus:Clean(Button.MouseButton1Click:Connect(Callback)).Connection
	end

	return Button
end)

quintus.PlayAnimate = LPH_NO_VIRTUALIZE(function(Self, Info, Property)
	local Tween = TweenService:Create(Self, Info or TweenInfo.new(0.25), Property)

	Tween:Play()

	return Tween
end)

quintus.TabVerm = {}
quintus.ShowTabLabel = false
quintus.UpdateShowTabLabel = LPH_NO_VIRTUALIZE(function(self)
	local show = quintus.ShowTabLabel
	if #quintus.TabVerm == 0 then return end
	for i, v in pairs(quintus.TabVerm) do
		v.Label.Visible = show

		if show then
			quintus.PlayAnimate(v.Icon, quintus.ManualTween, {
				Position = UDim2.new(0.5, 0, 0.349999994, 0),
				Size = UDim2.new(0, 20, 0, 20)
			})

			quintus.PlayAnimate(v, quintus.ManualTween, {
				Size = UDim2.new(0, 50, 0, 37)
			})
		else
			quintus.PlayAnimate(v.Icon, quintus.ManualTween, {
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, 23, 0, 23)
			})

			quintus.PlayAnimate(v, quintus.ManualTween, {
				Size = UDim2.new(0, 45, 0, 32)
			})
		end
	end
end)

quintus.Drag = LPH_NO_VIRTUALIZE(function(InputFrame: Frame, MoveFrame: Frame, Speed: number)
	local dragToggle: boolean = false
	local dragStart: Vector3 = nil
	local startPos: UDim2 = nil
	local Tween = TweenInfo.new(Speed)

	local updateInput = function(input)
		local delta = input.Position - dragStart
		local position =
			UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)

		quintus.PlayAnimate(MoveFrame, Tween, {
			Position = position,
		})
	end

	quintus:Clean(InputFrame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragToggle = true
			dragStart = input.Position
			startPos = MoveFrame.Position

			local input_end
			input_end = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragToggle = false

					input_end:Disconnect()
				end
			end)
		end
	end))

	quintus:Clean(UserInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if dragToggle then
				updateInput(input)
			end
		end
	end))
end)

quintus.ProcessParams = LPH_NO_VIRTUALIZE(function(self, Params, Fixed)
	Params = Params or {}

	local k = Params or {}

	for i, v in next, Fixed do
		k[i] = Params[i] or v
	end

	table.clear(Fixed)

	return k
end)

local EmptyFunction = function() end

function quintus:CreateOption(Label: TextLabel)
	local Option = {
		Signal = quintus:CreateSignal(false),
	}

	local OptionFrame = Instance.new("Frame")
	local UIStroke = Instance.new("UIStroke")
	local UICorner = Instance.new("UICorner")
	local ElementFame = Instance.new("Frame")
	local UIListLayout = Instance.new("UIListLayout")
	local SpaceFrame = Instance.new("Frame")
	local UICorner_2 = Instance.new("UICorner")

	OptionFrame.Name = "OptionFrame"
	OptionFrame.Parent = nil
	OptionFrame.AnchorPoint = Vector2.new(0.5, 0)
	OptionFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Second
	OptionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	OptionFrame.BorderSizePixel = 0
	OptionFrame.Position = UDim2.new(255, 0, 255, 0)
	OptionFrame.Size = UDim2.new(0, 198, 0, 0)
	OptionFrame.ZIndex = Label.ZIndex + 45

	UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke.Parent = OptionFrame
	UIStroke.Transparency = (quintus.Stroke and 0) or 1

	UICorner.Parent = OptionFrame

	ElementFame.Name = "ElementFame"
	ElementFame.Parent = OptionFrame
	ElementFame.AnchorPoint = Vector2.new(0.5, 0.5)
	ElementFame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ElementFame.BackgroundTransparency = 1.000
	ElementFame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ElementFame.BorderSizePixel = 0
	ElementFame.ClipsDescendants = true
	ElementFame.Position = UDim2.new(0.5, 0, 0.5, 0)
	ElementFame.Size = UDim2.new(1, 0, 1, -5)
	ElementFame.ZIndex = Label.ZIndex + 46

	UIListLayout.Parent = ElementFame
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 5)

	SpaceFrame.Name = "SpaceFrame"
	SpaceFrame.Parent = ElementFame
	SpaceFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	SpaceFrame.BackgroundTransparency = 1.000
	SpaceFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	SpaceFrame.BorderSizePixel = 0

	UICorner_2.CornerRadius = UDim.new(1, 0)
	UICorner_2.Parent = ElementFame

	function Option:GetRenderState()
		return Option.Signal:GetValue()
	end

	Option.SetRender = LPH_NO_VIRTUALIZE(function(self, Value)
		Option.Signal:SetValue(Value)

		if Value then
			OptionFrame.Visible = true
			OptionFrame.Parent = quintus.ScreenGui
			OptionFrame.Position = UDim2.fromOffset(Label.AbsolutePosition.X + 122, Label.AbsolutePosition.Y + 85)
			OptionFrame.Size = UDim2.new(0, 198, 0, UIListLayout.AbsoluteContentSize.Y + 10)

			quintus.PlayAnimate(OptionFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(OptionFrame, quintus.SlowyTween, {
				Size = UDim2.new(0, 198, 0, UIListLayout.AbsoluteContentSize.Y + 10),
				Position = UDim2.fromOffset(Label.AbsolutePosition.X + 122, Label.AbsolutePosition.Y + 75),
			})

			quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})
		else
			quintus.PlayAnimate(OptionFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(OptionFrame, quintus.SlowyTween, {
				Position = UDim2.fromOffset(Label.AbsolutePosition.X + 122, Label.AbsolutePosition.Y + 85),
				Size = UDim2.new(0, 198, 0, UIListLayout.AbsoluteContentSize.Y),
			})

			quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
				Transparency = 1,
			})

			task.delay(0.125, function()
				if not Option.Signal:GetValue() then
					OptionFrame.Visible = false
					OptionFrame.Parent = nil
				end
			end)
		end
	end)

	Option:SetRender(false)

	local HoldingSignal

	local Bth = quintus:CreateInput(
		Label,
		LPH_NO_VIRTUALIZE(function()
			if HoldingSignal then
				HoldingSignal:Disconnect()
				HoldingSignal = nil
			end

			Option:SetRender(true)

			HoldingSignal = self:Clean(UserInputService.InputBegan:Connect(function(Input)
				if
					Input.UserInputType == Enum.UserInputType.Touch
					or Input.UserInputType == Enum.UserInputType.MouseButton1
				then
					if
						not quintus:IsMouseOverFrame(OptionFrame) and not quintus:IsMouseOverFrame(Label)
					then
						Option:SetRender(false)

						if HoldingSignal then
							HoldingSignal:Disconnect()
							HoldingSignal = nil
						end
					end
				end
			end)).Connection
		end)
	)

	self:Clean(Bth.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
		quintus.PlayAnimate(Label, quintus.ManualTween, {
			TextTransparency = 0.25,
		})
	end)))

	self:Clean(Bth.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
		quintus.PlayAnimate(Label, quintus.ManualTween, {
			TextTransparency = 0.500,
		})
	end)))

	Option.Option = quintus:RegisiterItems(ElementFame, Option.Signal)

	return Option
end

quintus.Rounding = LPH_NO_VIRTUALIZE(function(num: number, numDecimalPlaces: number)
	local mult: number = 10 ^ (numDecimalPlaces or 0)
	return math.floor(num * mult + 0.5) / mult
end)

local MaxDropdownHeight = 200
local twin2 = TweenInfo.new(0.75, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)

function quintus:CreateDropdown(MainBlock: Frame, Arrow: TextLabel, SearchBar: boolean)
	local Dropdown = {}
	local DropdownFrame = Instance.new("Frame")
	local UIStroke = Instance.new("UIStroke")
	local UICorner = Instance.new("UICorner")
	local ScrollingFrame = Instance.new("ScrollingFrame")
	local UIListLayout = Instance.new("UIListLayout")

	DropdownFrame.Name = "DropdownFrame"
	DropdownFrame.AnchorPoint = Vector2.new(0.5, 0)
	DropdownFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
	DropdownFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	DropdownFrame.BorderSizePixel = 0
	DropdownFrame.ClipsDescendants = false
	DropdownFrame.Position = UDim2.new(255, 0, 255, 0)
	DropdownFrame.Size = UDim2.new(0, 198, 0, 100)
	DropdownFrame.ZIndex = MainBlock.ZIndex + 65 + 200

	UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke.Parent = DropdownFrame
	UIStroke.Transparency = (quintus.Stroke and 0) or 1

	UICorner.Parent = DropdownFrame
	UICorner.CornerRadius = UDim.new(0, 6)

	ScrollingFrame.Parent = DropdownFrame
	ScrollingFrame.Active = true
	ScrollingFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	ScrollingFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ScrollingFrame.BackgroundTransparency = 1.000
	ScrollingFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ScrollingFrame.BorderSizePixel = 0
	ScrollingFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	ScrollingFrame.Size = UDim2.new(1, -15, 1, -5)
	ScrollingFrame.ZIndex = MainBlock.ZIndex + 66 + 200
	ScrollingFrame.ScrollBarThickness = 0

	UIListLayout.Parent = ScrollingFrame
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 1)

	if SearchBar then
		local SearchFrame = Instance.new("Frame")
		local InnerSearchFrame = Instance.new("Frame")
		local UIStroke = Instance.new("UIStroke")
		local UICorner = Instance.new("UICorner")
		local TextBox = Instance.new("TextBox")

		SearchFrame.Name = "SearchFrame"
		SearchFrame.Parent = DropdownFrame
		SearchFrame.AnchorPoint = Vector2.new(0.5, 1)
		SearchFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
		SearchFrame.BackgroundTransparency = 1.000
		SearchFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SearchFrame.BorderSizePixel = 0
		SearchFrame.Position = UDim2.new(0.5, 0, 0, 5)
		SearchFrame.Rotation = 0.150
		SearchFrame.Size = UDim2.new(0, 190, 0, 45)
		SearchFrame.ZIndex = MainBlock.ZIndex + 45 + 200

		InnerSearchFrame.Name = "InnerSearchFrame"
		InnerSearchFrame.Parent = SearchFrame
		InnerSearchFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		InnerSearchFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
		InnerSearchFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		InnerSearchFrame.BorderSizePixel = 0
		InnerSearchFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		InnerSearchFrame.Rotation = 0.0001
		InnerSearchFrame.Size = UDim2.new(1, -1, 0, 26)
		InnerSearchFrame.ZIndex = 125 + 200
		InnerSearchFrame.ClipsDescendants = true

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = InnerSearchFrame
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		UICorner.Parent = InnerSearchFrame

		TextBox.Parent = SearchFrame
		TextBox.AnchorPoint = Vector2.new(0.5, 0.5)
		TextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TextBox.BackgroundTransparency = 1.000
		TextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextBox.BorderSizePixel = 0
		TextBox.Position = UDim2.new(0.5, 0, 0.5, 0)
		TextBox.Size = UDim2.new(1, -20, 1, -5)
		TextBox.ZIndex = MainBlock.ZIndex + 126 + 200
		TextBox.ClearTextOnFocus = false
		TextBox.Font = quintus.CurrentFont.Rg
		TextBox.PlaceholderColor3 = Color3.fromRGB(141, 141, 141)
		TextBox.PlaceholderText = "Search ..."
		TextBox.Text = ""
		TextBox.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		TextBox.TextSize = 12.000
		TextBox.TextTransparency = 0.250
		TextBox.TextXAlignment = Enum.TextXAlignment.Left

		quintus:AddToRegisiteryFont(TextBox, "Rg")

		self:Clean(TextBox:GetPropertyChangedSignal("Text"):Connect(LPH_NO_VIRTUALIZE(function()
			local data = TextBox.Text

			if data:byte() then
				for i, v in next, ScrollingFrame:GetChildren() do
					if v:IsA("Frame") then
						local att = v:GetAttribute("Data")
						if string.find(att:lower(), data:lower(), 1, true) then
							v.Visible = true
						else
							v.Visible = false
						end
					end
				end
			else
				for i, v in next, ScrollingFrame:GetChildren() do
					if v:IsA("Frame") then
						v.Visible = true
					end
				end
			end
		end)))

		Dropdown.SearchBarRenderer = LPH_NO_VIRTUALIZE(function(val)
			if val then
				quintus.PlayAnimate(InnerSearchFrame, quintus.SlowyTween, {
					BackgroundTransparency = 0,
					Size = UDim2.new(1, -1, 0, 26),
					Position = UDim2.new(0.5, 0, 0.5, 0),
				})

				quintus.PlayAnimate(UIStroke, twin2, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(TextBox, twin2, {
					TextTransparency = 0.250,
				})
			else
				quintus.PlayAnimate(InnerSearchFrame, quintus.SlowyTween, {
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0.5, -5),
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = 1,
				})

				quintus.PlayAnimate(TextBox, quintus.ManualTween, {
					TextTransparency = 1,
				})
			end
		end)

		Dropdown.SearchBarRenderer(false)
	end

	Dropdown.Signal = self:Clean(UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(LPH_NO_VIRTUALIZE(function()
		ScrollingFrame.CanvasSize = UDim2.fromOffset(0, UIListLayout.AbsoluteContentSize.Y)
	end))).Connection

	Dropdown.VisibleSignal = self:Clean(DropdownFrame:GetPropertyChangedSignal("BackgroundTransparency"):Connect(LPH_NO_VIRTUALIZE(function()
		if DropdownFrame.BackgroundTransparency > 0.9 then
			DropdownFrame.Visible = false
			DropdownFrame.Parent = nil
		else
			DropdownFrame.Visible = true
			DropdownFrame.Parent = quintus.ScreenGui
		end
	end))).Connection

	local uper = 5

	Dropdown.SetRender = LPH_NO_VIRTUALIZE(function(value)
		local size_x = math.min(MainBlock.AbsoluteSize.X, 350)

		if Dropdown.SearchBarRenderer then
			Dropdown.SearchBarRenderer(value)
		end

		if value then
			if Dropdown.AutoUpdate then
				task.wait()
				Dropdown:Generate()
			end

			DropdownFrame.Position = UDim2.fromOffset(
				MainBlock.AbsolutePosition.X + (size_x / 2),
				(MainBlock.AbsolutePosition.Y + 80 + uper)
			)
			DropdownFrame.Size =
				UDim2.new(0, size_x, 0, math.clamp(UIListLayout.AbsoluteContentSize.Y + 7, 10, MaxDropdownHeight))

			quintus.PlayAnimate(DropdownFrame, quintus.SlowyTween, {
				BackgroundTransparency = 0,
				Size = UDim2.new(
					0,
					size_x,
					0,
					math.clamp(UIListLayout.AbsoluteContentSize.Y + 7, 10, MaxDropdownHeight)
				),
				Position = UDim2.fromOffset(
					MainBlock.AbsolutePosition.X + (size_x / 2),
					(MainBlock.AbsolutePosition.Y + 80)
				),
			})

			quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})

			quintus.PlayAnimate(Arrow, quintus.SlowyTween, {
				Rotation = 180,
			})

			--[[if not Dropdown.Multi then
				quintus.PlayAnimate(Arrow, quintus.SlowyTween, {
					Rotation = 180,
				})
			else
				quintus.PlayAnimate(Arrow, quintus.SlowyTween, {
					Rotation = 0,
				})
			end]]

			for i, v in next, ScrollingFrame:GetChildren() do
				if v:IsA("Frame") then
					if Dropdown.AutoUpdate then
						v.TextButton.TextTransparency = 1
					end

					quintus.PlayAnimate(v.TextButton, quintus.SlowyTween, {
						TextTransparency = (v.TextButton:GetAttribute("Value") and 0.25) or 0.5,
					})
				end
			end
		else
			for i, v in next, ScrollingFrame:GetChildren() do
				if v:IsA("Frame") then
					quintus.PlayAnimate(v.TextButton, quintus.SlowyTween, {
						TextTransparency = 1,
					})
				end
			end

			quintus.PlayAnimate(Arrow, quintus.SlowyTween, {
				Rotation = 0,
			})

			quintus.PlayAnimate(DropdownFrame, quintus.SlowyTween, {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(
					MainBlock.AbsolutePosition.X + (size_x / 2),
					(MainBlock.AbsolutePosition.Y + 80 + uper)
				),
			})

			quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
				Transparency = 1,
			})
		end
	end)

	Dropdown.AutoUpdate = false
	Dropdown.Values = {}
	Dropdown.Default = nil
	Dropdown.Multi = false
	Dropdown.Callback = EmptyFunction

	Dropdown.SetRender(false)

	Dropdown.SecureSignal = nil

	Dropdown.GarbageSignals = {}

	Dropdown.IsMatch = LPH_NO_VIRTUALIZE(function(v1)
		if typeof(Dropdown.Default) == "table" then
			if Dropdown.Default[v1] or table.find(Dropdown.Default, v1) then
				return true
			end
		end

		if Dropdown.Default == v1 then
			return true
		end
	end)

	function Dropdown:Generate()
		for i, v in next, ScrollingFrame:GetChildren() do
			if v:IsA("Frame") then
				v:Destroy()
			end
		end

		for i, v in next, Dropdown.GarbageSignals do
			if v then
				v:Disconnect()
			end
		end

		table.clear(Dropdown.GarbageSignals)

		local Lastone

		for i, tarData in Dropdown.Values do
			local Target, TargetImage
			if typeof(tarData) == "table" then
				Target = tarData[1]
				TargetImage = tarData[2]
			else
				Target = tarData
			end

			local DropFrame = Instance.new("Frame")

			DropFrame.Parent = ScrollingFrame
			DropFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			DropFrame.BackgroundTransparency = 1.000
			DropFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			DropFrame.BorderSizePixel = 0
			DropFrame.Size = UDim2.new(1, -2, 0, 15)
			DropFrame.ZIndex = MainBlock.ZIndex + 68 + 200
			DropFrame:SetAttribute("Data", Target)

			local DropImage = Instance.new("ImageLabel")
			local UICorner = Instance.new("UICorner")
			
			UICorner.CornerRadius = UDim.new(0, 2)
			UICorner.Parent = DropImage

			DropImage.Parent = DropFrame
			DropImage.AnchorPoint = Vector2.new(0.5, 0.5)
			DropImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			DropImage.BackgroundTransparency = 1.000
			DropImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
			DropImage.BorderSizePixel = 0
			DropImage.Position = UDim2.new(0, 6, 0.5, 0)
			DropImage.Size = UDim2.new(0, 14, 0, 14)
			DropImage.ZIndex = MainBlock.ZIndex + 68 + 200 + 1
			DropImage.Image = TargetImage or ""
			DropImage.ScaleType = Enum.ScaleType.Fit
			DropImage.Visible = TargetImage

			local TextButton = Instance.new("TextButton")

			TextButton.Name = "TextButton"
			TextButton.Parent = DropFrame
			TextButton.AnchorPoint = Vector2.new(0, 0.5)
			TextButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			TextButton.BackgroundTransparency = 1.000
			TextButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
			TextButton.BorderSizePixel = 0
			TextButton.Size = TargetImage and UDim2.new(1, -8, 1, 0) or UDim2.new(1, -2, 1, 0)
			TextButton.ZIndex = MainBlock.ZIndex + 68 + 200 + 1
			TextButton.Font = quintus.CurrentFont.Bd
			TextButton.Text = tostring(Target)
			TextButton.Position = TargetImage and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 0, 0.5, 0)
			TextButton.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
			TextButton.TextSize = 12.000
			TextButton.TextStrokeTransparency = 0.750
			TextButton.TextTransparency = 1
			TextButton.TextXAlignment = Enum.TextXAlignment.Left

			quintus:AddToRegisiteryFont(TextButton, "Bd")

			if Dropdown.Multi then
				local IsDefault = Dropdown.IsMatch(Target)

				if IsDefault then
					TextButton.TextTransparency = 0.25
					TextButton:SetAttribute("Value", true)
				else
					TextButton.TextTransparency = 0.500
					TextButton:SetAttribute("Value", false)
				end

				table.insert(
					Dropdown.GarbageSignals,
					TextButton.MouseButton1Click:Connect(LPH_NO_VIRTUALIZE(function()
						Dropdown.Default[Target] = not Dropdown.Default[Target]

						if Dropdown.Default[Target] then
							TextButton.TextTransparency = 0.25
							TextButton:SetAttribute("Value", true)
						else
							TextButton.TextTransparency = 0.500
							TextButton:SetAttribute("Value", false)
						end

						Dropdown.Callback(Dropdown.Default)
					end))
				)
			else
				local IsDefault = Dropdown.IsMatch(Target)

				if IsDefault then
					TextButton.TextTransparency = 0.25
					TextButton:SetAttribute("Value", true)
					Lastone = TextButton
				else
					TextButton.TextTransparency = 0.500
					TextButton:SetAttribute("Value", false)
				end

				table.insert(
					Dropdown.GarbageSignals,
					TextButton.MouseButton1Click:Connect(LPH_NO_VIRTUALIZE(function()
						if Lastone then
							Lastone.TextTransparency = 0.500
							Lastone:SetAttribute("Value", false)
						end

						TextButton.TextTransparency = 0.25
						TextButton:SetAttribute("Value", true)
						Dropdown.Default = Target
						Lastone = TextButton

						Dropdown.Callback(Dropdown.Default)
					end))
				)
			end
		end
	end

	quintus:CreateInput(MainBlock, function()
		if Dropdown.SecureSignal then
			Dropdown.SecureSignal:Disconnect()
			Dropdown.SecureSignal = nil
		end

		Dropdown.SetRender(true)

		Dropdown.SecureSignal = quintus:Clean(UserInputService.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				if
					not quintus:IsMouseOverFrame(MainBlock)
					and not quintus:IsMouseOverFrame(DropdownFrame)
				then
					Dropdown.SetRender(false)

					if Dropdown.SecureSignal then
						Dropdown.SecureSignal:Disconnect()
						Dropdown.SecureSignal = nil
					end
				end
			end
		end))).Connection
	end)

	function Dropdown:SetValues(s)
		Dropdown.Values = s

		if not Dropdown.AutoUpdate then
			Dropdown:Generate()
		end
	end

	function Dropdown:SetDefault(s)
		if typeof(s) == "table" then
			local data = {}

			for i, v in next, s do
				if typeof(v) == "boolean" and typeof(i) ~= "number" then
					data[i] = v
				else
					data[v] = true
				end
			end

			Dropdown.Default = data
		else
			Dropdown.Default = s
		end
	end

	return Dropdown
end

function quintus:CreateColorPicker(TargetBlock: Frame)
	local ColorPicker = {}
	local ColorPickerFrame = Instance.new("Frame")
	local UIStroke = Instance.new("UIStroke")
	local UICorner = Instance.new("UICorner")
	local SatVibMap = Instance.new("ImageLabel")
	local UIStroke_2 = Instance.new("UIStroke")
	local CircleIcon = Instance.new("TextLabel")
	local ColorHexMap = Instance.new("Frame")
	local UIStroke_3 = Instance.new("UIStroke")
	local UIGradient = Instance.new("UIGradient")
	local ColorSelection = Instance.new("Frame")
	local UIStroke_4 = Instance.new("UIStroke")
	local HexCodeFrame = Instance.new("Frame")
	local UICorner_2 = Instance.new("UICorner")
	local UIStroke_5 = Instance.new("UIStroke")
	local HexCodeValue = Instance.new("TextLabel")
	local BlockRFrame = Instance.new("Frame")
	local UICorner_3 = Instance.new("UICorner")
	local UIStroke_6 = Instance.new("UIStroke")
	local CodeRValue = Instance.new("TextLabel")
	local BlockGFrame = Instance.new("Frame")
	local UICorner_4 = Instance.new("UICorner")
	local UIStroke_7 = Instance.new("UIStroke")
	local CodeGValue = Instance.new("TextLabel")
	local BlockBFrame = Instance.new("Frame")
	local UICorner_5 = Instance.new("UICorner")
	local UIStroke_8 = Instance.new("UIStroke")
	local CodeBValue = Instance.new("TextLabel")

	ColorPickerFrame.Name = "ColorPickerFrame"
	ColorPickerFrame.Parent = quintus.ScreenGui
	ColorPickerFrame.AnchorPoint = Vector2.new(0.5, 0)
	ColorPickerFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
	ColorPickerFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorPickerFrame.BorderSizePixel = 0
	ColorPickerFrame.Position = UDim2.new(255, 2, 255, 2)
	ColorPickerFrame.Size = UDim2.new(0, 180, 0, 195)
	ColorPickerFrame.Active = true
	ColorPickerFrame.ZIndex = TargetBlock.ZIndex + 45 + 200

	UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke.Parent = ColorPickerFrame
	UIStroke.Transparency = (quintus.Stroke and 0) or 1

	UICorner.Parent = ColorPickerFrame

	SatVibMap.Name = "SatVibMap"
	SatVibMap.Parent = ColorPickerFrame
	SatVibMap.BackgroundColor3 = Color3.fromRGB(255, 0, 4)
	SatVibMap.BorderColor3 = Color3.fromRGB(0, 0, 0)
	SatVibMap.BorderSizePixel = 0
	SatVibMap.Position = UDim2.new(0, 10, 0, 10)
	SatVibMap.Size = UDim2.new(0, 140, 0, 140)
	SatVibMap.ZIndex = TargetBlock.ZIndex + 46 + 200
	SatVibMap.Image = quintus.SpecialAssets["#001"]

	UIStroke_2.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke_2.Parent = SatVibMap
	UIStroke_2.Transparency = (quintus.Stroke and 0) or 1

	CircleIcon.Name = "CircleIcon"
	CircleIcon.Parent = SatVibMap
	CircleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	CircleIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	CircleIcon.BackgroundTransparency = 1.000
	CircleIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
	CircleIcon.BorderSizePixel = 0
	CircleIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	CircleIcon.Size = UDim2.new(0, 11, 0, 11)
	CircleIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
	CircleIcon.ZIndex = TargetBlock.ZIndex + 47 + 200
	CircleIcon.FontFace = quintus.BuiltInRegular
	CircleIcon.Text = "circle-plus"
	CircleIcon.TextColor3 = Color3.fromRGB(0, 0, 0)
	CircleIcon.TextScaled = true
	CircleIcon.TextSize = 14.000
	CircleIcon.TextTransparency = 0.500
	CircleIcon.TextWrapped = true

	ColorHexMap.Name = "ColorHexMap"
	ColorHexMap.Parent = ColorPickerFrame
	ColorHexMap.AnchorPoint = Vector2.new(1, 0)
	ColorHexMap.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ColorHexMap.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorHexMap.BorderSizePixel = 0
	ColorHexMap.Position = UDim2.new(1, -10, 0, 10)
	ColorHexMap.Size = UDim2.new(0, 15, 0, 140)
	ColorHexMap.ZIndex = TargetBlock.ZIndex + 46 + 200

	UIStroke_3.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke_3.Parent = ColorHexMap
	UIStroke_3.Transparency = (quintus.Stroke and 0) or 1

	UIGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.10, Color3.fromRGB(255, 153, 0)),
		ColorSequenceKeypoint.new(0.20, Color3.fromRGB(203, 255, 0)),
		ColorSequenceKeypoint.new(0.30, Color3.fromRGB(50, 255, 0)),
		ColorSequenceKeypoint.new(0.40, Color3.fromRGB(0, 255, 102)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
		ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 101, 255)),
		ColorSequenceKeypoint.new(0.70, Color3.fromRGB(50, 0, 255)),
		ColorSequenceKeypoint.new(0.80, Color3.fromRGB(204, 0, 255)),
		ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 0, 153)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
	})
	UIGradient.Rotation = 90
	UIGradient.Parent = ColorHexMap

	ColorSelection.Name = "ColorSelection"
	ColorSelection.Parent = ColorHexMap
	ColorSelection.AnchorPoint = Vector2.new(0.5, 0)
	ColorSelection.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ColorSelection.BackgroundTransparency = 1.000
	ColorSelection.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorSelection.BorderSizePixel = 0
	ColorSelection.Position = UDim2.new(0.5, 0, 0.5, 0)
	ColorSelection.Size = UDim2.new(1, 0, 0, 3)
	ColorSelection.ZIndex = TargetBlock.ZIndex + 47 + 200

	UIStroke_4.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke_4.Parent = ColorSelection
	UIStroke_4.Transparency = (quintus.Stroke and 0) or 1

	HexCodeFrame.Name = "HexCodeFrame"
	HexCodeFrame.Parent = ColorPickerFrame
	HexCodeFrame.AnchorPoint = Vector2.new(0.5, 1)
	HexCodeFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
	HexCodeFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	HexCodeFrame.BorderSizePixel = 0
	HexCodeFrame.Position = UDim2.new(0.5, 0, 1, -7)
	HexCodeFrame.Size = UDim2.new(1, -20, 0, 15)
	HexCodeFrame.ZIndex = TargetBlock.ZIndex + 47 + 200

	UICorner_2.CornerRadius = UDim.new(0, 6)
	UICorner_2.Parent = HexCodeFrame

	UIStroke_5.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke_5.Parent = HexCodeFrame
	UIStroke_5.Transparency = (quintus.Stroke and 0) or 1

	HexCodeValue.Name = "HexCodeValue"
	HexCodeValue.Parent = HexCodeFrame
	HexCodeValue.AnchorPoint = Vector2.new(0, 0.5)
	HexCodeValue.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	HexCodeValue.BackgroundTransparency = 1.000
	HexCodeValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
	HexCodeValue.BorderSizePixel = 0
	HexCodeValue.Position = UDim2.new(0, 5, 0.5, 0)
	HexCodeValue.Size = UDim2.new(1, 0, 0.699999988, 0)
	HexCodeValue.ZIndex = TargetBlock.ZIndex + 47 + 200
	HexCodeValue.Font = quintus.CurrentFont.Bd
	HexCodeValue.Text = "#ffff"
	HexCodeValue.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
	HexCodeValue.TextSize = 11.000
	HexCodeValue.TextTransparency = 0.500
	HexCodeValue.TextXAlignment = Enum.TextXAlignment.Left
	
	quintus:AddToRegisiteryFont(HexCodeValue, "Bd")

	BlockRFrame.Name = "BlockRFrame"
	BlockRFrame.Parent = ColorPickerFrame
	BlockRFrame.AnchorPoint = Vector2.new(0, 1)
	BlockRFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
	BlockRFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	BlockRFrame.BorderSizePixel = 0
	BlockRFrame.Position = UDim2.new(0, 10, 1, -26)
	BlockRFrame.Size = UDim2.new(0.275000006, 0, 0, 15)
	BlockRFrame.ZIndex = TargetBlock.ZIndex + 47 + 200

	UICorner_3.CornerRadius = UDim.new(0, 6)
	UICorner_3.Parent = BlockRFrame

	UIStroke_6.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke_6.Parent = BlockRFrame
	UIStroke_6.Transparency = (quintus.Stroke and 0) or 1

	CodeRValue.Name = "CodeRValue"
	CodeRValue.Parent = BlockRFrame
	CodeRValue.AnchorPoint = Vector2.new(0, 0.5)
	CodeRValue.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	CodeRValue.BackgroundTransparency = 1.000
	CodeRValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
	CodeRValue.BorderSizePixel = 0
	CodeRValue.Position = UDim2.new(0, 5, 0.5, 0)
	CodeRValue.Size = UDim2.new(1, 0, 0.699999988, 0)
	CodeRValue.ZIndex = TargetBlock.ZIndex + 47 + 200
	CodeRValue.Font = quintus.CurrentFont.Bd
	CodeRValue.Text = "R: 255"
	CodeRValue.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
	CodeRValue.TextSize = 11.000
	CodeRValue.TextTransparency = 0.500
	CodeRValue.TextXAlignment = Enum.TextXAlignment.Left
	
	quintus:AddToRegisiteryFont(CodeRValue, "Bd")

	BlockGFrame.Name = "BlockGFrame"
	BlockGFrame.Parent = ColorPickerFrame
	BlockGFrame.AnchorPoint = Vector2.new(0.5, 1)
	BlockGFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
	BlockGFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	BlockGFrame.BorderSizePixel = 0
	BlockGFrame.Position = UDim2.new(0.5, 0, 1, -26)
	BlockGFrame.Size = UDim2.new(0.275000006, 0, 0, 15)
	BlockGFrame.ZIndex = TargetBlock.ZIndex + 47 + 200

	UICorner_4.CornerRadius = UDim.new(0, 6)
	UICorner_4.Parent = BlockGFrame

	UIStroke_7.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke_7.Parent = BlockGFrame
	UIStroke_7.Transparency = (quintus.Stroke and 0) or 1

	CodeGValue.Name = "CodeGValue"
	CodeGValue.Parent = BlockGFrame
	CodeGValue.AnchorPoint = Vector2.new(0, 0.5)
	CodeGValue.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	CodeGValue.BackgroundTransparency = 1.000
	CodeGValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
	CodeGValue.BorderSizePixel = 0
	CodeGValue.Position = UDim2.new(0, 5, 0.5, 0)
	CodeGValue.Size = UDim2.new(1, 0, 0.699999988, 0)
	CodeGValue.ZIndex = TargetBlock.ZIndex + 47 + 200
	CodeGValue.Font = quintus.CurrentFont.Bd
	CodeGValue.Text = "G: 255"
	CodeGValue.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
	CodeGValue.TextSize = 11.000
	CodeGValue.TextTransparency = 0.500
	CodeGValue.TextXAlignment = Enum.TextXAlignment.Left
	
	quintus:AddToRegisiteryFont(CodeGValue, "Bd")

	BlockBFrame.Name = "BlockBFrame"
	BlockBFrame.Parent = ColorPickerFrame
	BlockBFrame.AnchorPoint = Vector2.new(1, 1)
	BlockBFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
	BlockBFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	BlockBFrame.BorderSizePixel = 0
	BlockBFrame.Position = UDim2.new(1, -10, 1, -26)
	BlockBFrame.Size = UDim2.new(0.275000006, 0, 0, 15)
	BlockBFrame.ZIndex = TargetBlock.ZIndex + 47 + 200

	UICorner_5.CornerRadius = UDim.new(0, 6)
	UICorner_5.Parent = BlockBFrame

	UIStroke_8.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
	UIStroke_8.Parent = BlockBFrame
	UIStroke_8.Transparency = (quintus.Stroke and 0) or 1

	CodeBValue.Name = "CodeBValue"
	CodeBValue.Parent = BlockBFrame
	CodeBValue.AnchorPoint = Vector2.new(0, 0.5)
	CodeBValue.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	CodeBValue.BackgroundTransparency = 1.000
	CodeBValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
	CodeBValue.BorderSizePixel = 0
	CodeBValue.Position = UDim2.new(0, 5, 0.5, 0)
	CodeBValue.Size = UDim2.new(1, 0, 0.699999988, 0)
	CodeBValue.ZIndex = TargetBlock.ZIndex + 47 + 200
	CodeBValue.Font = quintus.CurrentFont.Bd
	CodeBValue.Text = "B: 255"
	CodeBValue.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
	CodeBValue.TextSize = 11.000
	CodeBValue.TextTransparency = 0.500
	CodeBValue.TextXAlignment = Enum.TextXAlignment.Left
	
	quintus:AddToRegisiteryFont(CodeBValue, "Bd")

	ColorPicker.H = 1
	ColorPicker.S = 1
	ColorPicker.V = 1

	ColorPicker.Thread = quintus:Clean(ColorPickerFrame:GetPropertyChangedSignal("BackgroundTransparency"):Connect(LPH_NO_VIRTUALIZE(function()
		if ColorPickerFrame.BackgroundTransparency > 0.9 then
			ColorPickerFrame.Visible = false
			ColorPickerFrame.Parent = nil
		else
			ColorPickerFrame.Visible = true
			ColorPickerFrame.Parent = quintus.ScreenGui
		end
	end))).Connection

	ColorPicker.SetRender = LPH_NO_VIRTUALIZE(function(Value)
		if Value then
			ColorPickerFrame.Position = UDim2.fromOffset(
				TargetBlock.AbsolutePosition.X + (ColorPickerFrame.AbsoluteSize.X / 2) + 25,
				TargetBlock.AbsolutePosition.Y + 35
			)

			quintus.PlayAnimate(ColorPickerFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(SatVibMap, quintus.ManualTween, {
				ImageTransparency = 0,
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(CircleIcon, quintus.ManualTween, {
				TextTransparency = 0.500,
			})

			quintus.PlayAnimate(ColorHexMap, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(HexCodeFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(HexCodeValue, quintus.ManualTween, {
				TextTransparency = 0.500,
			})

			quintus.PlayAnimate(CodeRValue, quintus.ManualTween, {
				TextTransparency = 0.500,
			})

			quintus.PlayAnimate(BlockRFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(CodeGValue, quintus.ManualTween, {
				TextTransparency = 0.500,
			})

			quintus.PlayAnimate(BlockGFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(CodeBValue, quintus.ManualTween, {
				TextTransparency = 0.500,
			})

			quintus.PlayAnimate(BlockBFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})

			quintus.PlayAnimate(UIStroke_2, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})

			quintus.PlayAnimate(UIStroke_3, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})

			quintus.PlayAnimate(UIStroke_4, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})

			quintus.PlayAnimate(UIStroke_5, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})

			quintus.PlayAnimate(UIStroke_6, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})

			quintus.PlayAnimate(UIStroke_7, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})

			quintus.PlayAnimate(UIStroke_8, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})
		else
			quintus.PlayAnimate(ColorPickerFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(SatVibMap, quintus.ManualTween, {
				ImageTransparency = 1,
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(CircleIcon, quintus.ManualTween, {
				TextTransparency = 1,
			})

			quintus.PlayAnimate(ColorHexMap, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(HexCodeFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(HexCodeValue, quintus.ManualTween, {
				TextTransparency = 1,
			})

			quintus.PlayAnimate(CodeRValue, quintus.ManualTween, {
				TextTransparency = 1,
			})

			quintus.PlayAnimate(BlockRFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(CodeGValue, quintus.ManualTween, {
				TextTransparency = 1,
			})

			quintus.PlayAnimate(BlockGFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(CodeBValue, quintus.ManualTween, {
				TextTransparency = 1,
			})

			quintus.PlayAnimate(BlockBFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
				Transparency = 1,
			})

			quintus.PlayAnimate(UIStroke_2, quintus.ManualTween, {
				Transparency = 1,
			})

			quintus.PlayAnimate(UIStroke_3, quintus.ManualTween, {
				Transparency = 1,
			})

			quintus.PlayAnimate(UIStroke_4, quintus.ManualTween, {
				Transparency = 1,
			})

			quintus.PlayAnimate(UIStroke_5, quintus.ManualTween, {
				Transparency = 1,
			})

			quintus.PlayAnimate(UIStroke_6, quintus.ManualTween, {
				Transparency = 1,
			})

			quintus.PlayAnimate(UIStroke_7, quintus.ManualTween, {
				Transparency = 1,
			})

			quintus.PlayAnimate(UIStroke_8, quintus.ManualTween, {
				Transparency = 1,
			})
		end
	end)

	function ColorPicker:Update()
		local SubParse = Color3.fromHSV(ColorPicker.H, ColorPicker.S, 1)
		local TargetParse = Color3.fromHSV(ColorPicker.H, 1, 1)
		local MainParse = Color3.fromHSV(ColorPicker.H, ColorPicker.S, ColorPicker.V)

		quintus.PlayAnimate(SatVibMap, quintus.ManualTween, {
			BackgroundColor3 = TargetParse,
		})

		quintus.PlayAnimate(CircleIcon, quintus.ManualTween, {
			Position = UDim2.fromScale(ColorPicker.S, 1 - ColorPicker.V),
		})

		quintus.PlayAnimate(ColorSelection, quintus.ManualTween, {
			Position = UDim2.fromScale(0.5, ColorPicker.H),
		})

		CodeRValue.Text = "R: " .. tostring(math.round(MainParse.R * 255))
		CodeGValue.Text = "G: " .. tostring(math.round(MainParse.G * 255))
		CodeBValue.Text = "B: " .. tostring(math.round(MainParse.B * 255))
		HexCodeValue.Text = "#" .. tostring(MainParse:ToHex())
	end

	ColorPicker.SetRender(false)
	ColorPicker:Update()

	function ColorPicker:SetValue(Value: Color3)
		local H, S, V = Value:ToHSV()

		ColorPicker.H = H
		ColorPicker.S = S
		ColorPicker.V = V

		ColorPicker:Update()
	end

	local SPAWN_THREAD
	local IsHolding = false

	quintus:Clean(ColorPickerFrame.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			IsHolding = true

			if SPAWN_THREAD then
				task.cancel(SPAWN_THREAD)
				SPAWN_THREAD = nil
			end

			SPAWN_THREAD = task.spawn(function()
				while true do
					task.wait(0.00001)
					if not IsHolding then
						break
					end

					if ColorPicker.Callback then
						pcall(ColorPicker.Callback, Color3.fromHSV(ColorPicker.H, ColorPicker.S, ColorPicker.V))
					end
				end
			end)
		end
	end)))

	quintus:Clean(ColorPickerFrame.InputEnded:Connect(LPH_NO_VIRTUALIZE(function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			IsHolding = false

			if SPAWN_THREAD then
				task.cancel(SPAWN_THREAD)
				SPAWN_THREAD = nil
			end
		end
	end)))

	quintus:Clean(ColorHexMap.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			IsHolding = true

			while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or IsHolding do
				task.wait()
				local ColorY = ColorHexMap.AbsolutePosition.Y
				local ColorYM = ColorY + ColorHexMap.AbsoluteSize.Y
				local Value = math.clamp(Mouse.Y, ColorY, ColorYM)
				local Code = ((Value - ColorY) / (ColorYM - ColorY))

				ColorPicker.H = Code

				ColorPicker:Update()
			end
		end
	end)))

	quintus:Clean(SatVibMap.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			IsHolding = true

			while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or IsHolding do
				task.wait()
				local PosX = SatVibMap.AbsolutePosition.X
				local ScaleX = PosX + SatVibMap.AbsoluteSize.X
				local Value, PosY = math.clamp(Mouse.X, PosX, ScaleX), SatVibMap.AbsolutePosition.Y
				local ScaleY = PosY + SatVibMap.AbsoluteSize.Y
				local Vals = math.clamp(Mouse.Y, PosY, ScaleY)

				ColorPicker.S = (Value - PosX) / (ScaleX - PosX)
				ColorPicker.V = (1 - ((Vals - PosY) / (ScaleY - PosY)))

				ColorPicker:Update()
			end
		end
	end)))

	local SingalCloser
	quintus:CreateInput(
		TargetBlock,
		LPH_NO_VIRTUALIZE(function()
			if SingalCloser then
				SingalCloser:Disconnect()
				SingalCloser = nil
			end

			ColorPicker.SetRender(true)

			SingalCloser = quintus:Clean(UserInputService.InputBegan:Connect(function(Input)
				if
					Input.UserInputType == Enum.UserInputType.MouseButton1
					or Input.UserInputType == Enum.UserInputType.Touch
				then
					if
						not quintus:IsMouseOverFrame(TargetBlock)
						and not quintus:IsMouseOverFrame(ColorPickerFrame)
					then
						ColorPicker.SetRender(false)

						if SingalCloser then
							SingalCloser:Disconnect()
							SingalCloser = nil
						end
					end
				end
			end)).Connection
		end)
	)

	return ColorPicker
end

function quintus:RegisiterItems(Block: Frame, Signal)
	local Items = {}

	function Items:AddToggle(Flag: string, Config)
		Config = quintus:ProcessParams(Config, {
			Title = "Toggle",
			Default = false,
			Callback = EmptyFunction,
			Option = false,
		})

		local Toggle = {}

		local ToggleFrame = Instance.new("Frame")
		local ToggleIner = Instance.new("Frame")
		local UIStroke = Instance.new("UIStroke")
		local UICorner = Instance.new("UICorner")
		local EnableIcon = Instance.new("TextLabel")
		local Frame = Instance.new("Frame")
		local UICorner_2 = Instance.new("UICorner")
		--local UIGradient = Instance.new("UIGradient")
		local MainLabel = Instance.new("TextLabel")
		local LabelIcon = Instance.new("TextLabel")

		ToggleFrame.Name = "ToggleFrame"
		ToggleFrame.Parent = Block
		ToggleFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ToggleFrame.BackgroundTransparency = 1.000
		ToggleFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ToggleFrame.BorderSizePixel = 0
		ToggleFrame.Size = UDim2.new(1, -5, 0, 15)
		ToggleFrame.ZIndex = Block.ZIndex + 10

		ToggleIner.Name = "ToggleIner"
		ToggleIner.Parent = ToggleFrame
		ToggleIner.AnchorPoint = Vector2.new(0, 0.5)
		ToggleIner.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
		ToggleIner.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ToggleIner.BorderSizePixel = 0
		ToggleIner.Position = UDim2.new(0, 3, 0.5, 0)
		ToggleIner.Size = UDim2.new(1, 0, 1, 0)
		ToggleIner.SizeConstraint = Enum.SizeConstraint.RelativeYY
		ToggleIner.ZIndex = Block.ZIndex + 10

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = ToggleIner
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = ToggleIner

		EnableIcon.Name = "EnableIcon"
		EnableIcon.Parent = ToggleIner
		EnableIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		EnableIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		EnableIcon.BackgroundTransparency = 1.000
		EnableIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		EnableIcon.BorderSizePixel = 0
		EnableIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
		EnableIcon.Size = UDim2.new(0.800000012, 0, 0.800000012, 0)
		EnableIcon.ZIndex = Block.ZIndex + 12
		EnableIcon.FontFace = quintus.BuiltInBold
		EnableIcon.Text = "check-large"
		EnableIcon.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
		EnableIcon.TextScaled = true
		EnableIcon.TextSize = 14.000
		EnableIcon.TextTransparency = 0.200
		EnableIcon.TextWrapped = true
		EnableIcon.Visible = false

		Frame.Parent = ToggleIner
		Frame.AnchorPoint = Vector2.new(0.5, 0.5)
		Frame.BackgroundColor3 = quintus.AccentColor
		Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Frame.BorderSizePixel = 0
		Frame.Position = UDim2.new(0.5, 0, 0.5, 0)
		Frame.Size = UDim2.new(1, 0, 1, 0)
		Frame.ZIndex = Block.ZIndex + 11

		quintus:AddToRegisiteryColor(Frame, "BackgroundColor3")

		UICorner_2.CornerRadius = UDim.new(0, 4)
		UICorner_2.Parent = Frame

		--[[UIGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, quintus.ThemeColor[quintus.CurrentTheme].Text),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(153, 153, 153)),
		})
		UIGradient.Rotation = 90
		UIGradient.Parent = Frame]]

		MainLabel.Name = "MainLabel"
		MainLabel.Parent = ToggleFrame
		MainLabel.AnchorPoint = Vector2.new(0, 0.5)
		MainLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainLabel.BackgroundTransparency = 1.000
		MainLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainLabel.BorderSizePixel = 0
		MainLabel.Position = UDim2.new(0, 25, 0.5, 0)
		MainLabel.Size = UDim2.new(0, 200, 1, 0)
		MainLabel.ZIndex = Block.ZIndex + 10
		MainLabel.Font = quintus.CurrentFont.Bd
		MainLabel.Text = Config.Title
		MainLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		MainLabel.TextSize = 12.000
		MainLabel.TextTransparency = 0.250
		MainLabel.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(MainLabel, "Bd")

		LabelIcon.Name = "LabelIcon"
		LabelIcon.Parent = ToggleFrame
		LabelIcon.AnchorPoint = Vector2.new(1, 0.5)
		LabelIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		LabelIcon.BackgroundTransparency = 1.000
		LabelIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LabelIcon.BorderSizePixel = 0
		LabelIcon.Position = UDim2.new(1, -6, 0.5, 0)
		LabelIcon.Size = UDim2.new(0.949999988, 0, 0.949999988, 0)
		LabelIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
		LabelIcon.ZIndex = Block.ZIndex + 12
		LabelIcon.FontFace = quintus.BuiltInBold
		LabelIcon.Text = "gear"
		LabelIcon.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		LabelIcon.TextScaled = true
		LabelIcon.TextSize = 14.000
		LabelIcon.TextTransparency = 0.500
		LabelIcon.TextWrapped = true
		LabelIcon.Visible = Config.Option

		function Toggle:SetToggle(value)
			if value then
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 0.25,
				})

				quintus.PlayAnimate(EnableIcon, quintus.ManualTween, {
					TextTransparency = 0.2,
					Size = UDim2.new(0.8, 0, 0.8, 0),
				})

				quintus.PlayAnimate(Frame, quintus.ManualTween, {
					BackgroundTransparency = 0,
					Size = UDim2.new(1, 0, 1, 0)
				})
			else
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 0.45,
				})

				quintus.PlayAnimate(EnableIcon, quintus.ManualTween, {
					TextTransparency = 1,
					Size = UDim2.new(0.5, 0, 0.5, 0),
				})

				quintus.PlayAnimate(Frame, quintus.ManualTween, {
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 0, 0, 0)
				})
			end
		end

		Toggle.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				Toggle:SetToggle(Config.Default)

				quintus.PlayAnimate(LabelIcon, quintus.ManualTween, {
					TextTransparency = 0.5,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(ToggleIner, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})
			else
				quintus.PlayAnimate(LabelIcon, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = 1,
				})

				quintus.PlayAnimate(ToggleIner, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(EnableIcon, quintus.ManualTween, {
					TextTransparency = 1,
					Size = UDim2.new(0.5, 0, 0.5, 0),
				})

				quintus.PlayAnimate(Frame, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})
			end
		end)

		quintus:CreateInput(
			ToggleIner,
			LPH_NO_VIRTUALIZE(function()
				Config.Default = not Config.Default

				Toggle:SetToggle(Config.Default)

				OnCallbackEvent:Fire()

				Config.Callback(Config.Default, Toggle)
			end)
		)

		Toggle:SetToggle(Config.Default)
		Toggle.SetRender(Signal:GetValue())
		Signal:Connect(Toggle.SetRender)

		function Toggle:SetValue(v)
			Config.Default = v

			Toggle:SetToggle(v)

			OnCallbackEvent:Fire()

			Config.Callback(Config.Default, Toggle)
		end

		if Config.Option then
			Toggle.Option = quintus:CreateOption(LabelIcon).Option
		end

		function Toggle:GetValue()
			return Config.Default
		end

		function Toggle:SetVisible(bool)
			ToggleFrame.Visible = bool
		end

		Toggle.Topic = MainLabel.Text
		function Toggle:ChangeTopic(Text)
			MainLabel.Text = Text
		end

		if Flag then
			quintus.Flags[Flag] = Toggle
		end

		return Toggle
	end

	function Items:AddSlider(Flag: string, Config)
		Config = quintus:ProcessParams(Config, {
			Title = "Slider",
			Default = 50,
			Min = 0,
			Max = 100,
			Rounding = 0,
			Type = "",
			Nums = {},
			Option = false,
			Callback = EmptyFunction,
		})

		local GetModalSize = LPH_NO_VIRTUALIZE(function()
			return (Config.Default - Config.Min) / (Config.Max - Config.Min)
		end)

		local Slider = {}
		local SliderFrame = Instance.new("Frame")
		local MainLabel = Instance.new("TextLabel")
		local LabelIcon = Instance.new("TextLabel")
		local SlideBox = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local UIStroke = Instance.new("UIStroke")
		local MovingFrame = Instance.new("Frame")
		local UICorner_2 = Instance.new("UICorner")
		--local UIGradient = Instance.new("UIGradient")
		local InputBox = Instance.new("Frame")
		local UIStroke_2 = Instance.new("UIStroke")
		local UICorner_3 = Instance.new("UICorner")
		local ValueLabel = Instance.new("TextBox")
		local UIStroke_3 = Instance.new("UIStroke")
		local UICorner_4 = Instance.new("UICorner")

		SliderFrame.Name = "SliderFrame"
		SliderFrame.Parent = Block
		SliderFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		SliderFrame.BackgroundTransparency = 1.000
		SliderFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SliderFrame.BorderSizePixel = 0
		SliderFrame.Size = UDim2.new(1, -5, 0, 33)
		SliderFrame.ZIndex = Block.ZIndex + 10

		MainLabel.Name = "MainLabel"
		MainLabel.Parent = SliderFrame
		MainLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainLabel.BackgroundTransparency = 1.000
		MainLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainLabel.BorderSizePixel = 0
		MainLabel.Position = UDim2.new(0, 3, 0, 5)
		MainLabel.Size = UDim2.new(0, 60, 0, 10)
		MainLabel.ZIndex = Block.ZIndex + 10
		MainLabel.Font = quintus.CurrentFont.Bd
		MainLabel.Text = Config.Title
		MainLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		MainLabel.TextSize = 12.000
		MainLabel.TextTransparency = 0.250
		MainLabel.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(MainLabel, "Bd")

		LabelIcon.Name = "LabelIcon"
		LabelIcon.Parent = SliderFrame
		LabelIcon.AnchorPoint = Vector2.new(1, 0)
		LabelIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		LabelIcon.BackgroundTransparency = 1.000
		LabelIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LabelIcon.BorderSizePixel = 0
		LabelIcon.Position = UDim2.new(1, -6, 0, 3)
		LabelIcon.Size = UDim2.new(0, 14, 0, 14)
		LabelIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
		LabelIcon.ZIndex = Block.ZIndex + 12
		LabelIcon.FontFace = quintus.BuiltInBold
		LabelIcon.Text = "gear"
		LabelIcon.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		LabelIcon.TextScaled = true
		LabelIcon.TextSize = 14.000
		LabelIcon.TextTransparency = 0.500
		LabelIcon.TextWrapped = true
		LabelIcon.Visible = Config.Option or false

		SlideBox.Name = "SlideBox"
		SlideBox.Parent = SliderFrame
		SlideBox.AnchorPoint = Vector2.new(0.5, 1)
		SlideBox.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
		SlideBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SlideBox.BorderSizePixel = 0
		SlideBox.Position = UDim2.new(0.5, 0, 1, -1)
		SlideBox.Size = UDim2.new(1, -17, 0, 6)
		SlideBox.ZIndex = Block.ZIndex + 12

		UICorner.CornerRadius = UDim.new(0, 6)
		UICorner.Parent = SlideBox

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = SlideBox
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		MovingFrame.Name = "MovingFrame"
		MovingFrame.Parent = SlideBox
		MovingFrame.AnchorPoint = Vector2.new(0, 0.5)
		MovingFrame.BackgroundColor3 = quintus.AccentColor
		MovingFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MovingFrame.BorderSizePixel = 0
		MovingFrame.Position = UDim2.new(0, 0, 0.5, 0)
		MovingFrame.Size = UDim2.new(GetModalSize(), 0, 1, 0)

		quintus:AddToRegisiteryColor(MovingFrame, "BackgroundColor3")

		MovingFrame.ZIndex = Block.ZIndex + 13

		UICorner_2.CornerRadius = UDim.new(0, 6)
		UICorner_2.Parent = MovingFrame

		--[[UIGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, quintus.ThemeColor[quintus.CurrentTheme].Text),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(153, 153, 153)),
		})
		UIGradient.Rotation = 90
		UIGradient.Parent = MovingFrame]]

		InputBox.Name = "InputBox"
		InputBox.Parent = MovingFrame
		InputBox.AnchorPoint = Vector2.new(1, 0.5)
		InputBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		InputBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		InputBox.BorderSizePixel = 0
		InputBox.Position = UDim2.new(1, 5, 0.5, 0)
		InputBox.Size = UDim2.new(0, 8, 0, 12)
		InputBox.ZIndex = Block.ZIndex + 13
		InputBox.ClipsDescendants = true

		UIStroke_2.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke_2.Parent = InputBox
		UIStroke_2.Transparency = (quintus.Stroke and 0) or 1

		UICorner_3.CornerRadius = UDim.new(0, 3)
		UICorner_3.Parent = InputBox

		ValueLabel.Name = "ValueLabel"
		ValueLabel.Parent = SliderFrame
		ValueLabel.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
		ValueLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueLabel.BorderSizePixel = 0
		ValueLabel.Position = UDim2.new(0, 65, 0, 5)
		ValueLabel.Size = UDim2.new(0, 25, 0, 10)
		ValueLabel.ZIndex = Block.ZIndex + 10
		ValueLabel.Font = quintus.CurrentFont.Bd
		ValueLabel.Text = (tostring(Config.Default) or "").. (Config.Type and typeof(Config.Type) == "function" and tostring(Config.Type(Config.Default or 0)) or tostring(Config.Type) or "")
		ValueLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		ValueLabel.TextSize = 11.000
		ValueLabel.TextTransparency = 0.500
		ValueLabel.ClearTextOnFocus = false
	
		quintus:AddToRegisiteryFont(ValueLabel, "Bd")

		UIStroke_3.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke_3.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		UIStroke_3.Parent = ValueLabel
		UIStroke_3.Transparency = (quintus.Stroke and 0) or 1

		UICorner_4.CornerRadius = UDim.new(0, 3)
		UICorner_4.Parent = ValueLabel

		Slider.SetRender = LPH_NO_VIRTUALIZE(function(v1)
			if v1 then
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 0.250,
				})

				quintus.PlayAnimate(SlideBox, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(MovingFrame, quintus.ManualTween, {
					BackgroundTransparency = 0,
					Size = UDim2.new(GetModalSize(), 0, 1, 0),
				})

				quintus.PlayAnimate(InputBox, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
					TextTransparency = 0.500,
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(UIStroke_2, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(UIStroke_3, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(LabelIcon, quintus.ManualTween, {
					TextTransparency = 0.500,
				})
			else
				quintus.PlayAnimate(LabelIcon, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(SlideBox, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(MovingFrame, quintus.ManualTween, {
					BackgroundTransparency = 1,
					Size = UDim2.new(GetModalSize(), 0, 1, 0),
				})

				quintus.PlayAnimate(InputBox, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
					TextTransparency = 1,
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = 1,
				})

				quintus.PlayAnimate(UIStroke_2, quintus.ManualTween, {
					Transparency = 1,
				})

				quintus.PlayAnimate(UIStroke_3, quintus.ManualTween, {
					Transparency = 1,
				})
			end
		end)

		task.spawn(function()
			repeat
				task.wait(0.1)
				local MainSize = TextService:GetTextSize(
					MainLabel.Text,
					MainLabel.TextSize,
					MainLabel.Font,
					Vector2.new(math.huge, math.huge)
				)
				local ValueSize = TextService:GetTextSize(
					ValueLabel.Text,
					ValueLabel.TextSize,
					ValueLabel.Font,
					Vector2.new(math.huge, math.huge)
				)

				ValueLabel.Size = UDim2.new(0, ValueSize.X + 10, 0, 10)
				ValueLabel.Position = UDim2.new(0, MainSize.X + 10, 0, 5)
			until quintus == nil or quintus.Stopped
		end)

		--[[local UpdateText = LPH_NO_VIRTUALIZE(function()
			
		end)

		UpdateText()]]

		local LoadText = LPH_NO_VIRTUALIZE(function()
			if Config.Nums[Config.Default] then
				ValueLabel.Text = Config.Nums[Config.Default]
			else
				ValueLabel.Text = tostring(Config.Default) .. (Config.Type and typeof(Config.Type) == "function" and tostring(Config.Type(Config.Default or 0)) or tostring(Config.Type) or "")
			end

			if Signal:GetValue() then
				quintus.PlayAnimate(MovingFrame, quintus.ManualTween, {
					Size = UDim2.new(GetModalSize(), 0, 1, 0),
				})
			end

			--UpdateText()
		end)

		quintus:Clean(ValueLabel.Focused:Connect(LPH_NO_VIRTUALIZE(function()
			ValueLabel.Text = tostring(Config.Default or ValueLabel.Text)
		end)))
		quintus:Clean(ValueLabel.FocusLost:Connect(LPH_NO_VIRTUALIZE(function()
			local OutVal = quintus:ParseNumber(ValueLabel.Text, true)
			if OutVal then
				local Value = quintus.Rounding(OutVal, Config.Rounding)

				if Value then
					Config.Default = Value

					LoadText()

					Config.Callback(Config.Default)
				else
					LoadText()
				end
			else
				LoadText()
			end
		end)))

		local IsHold = false

		local Update = LPH_NO_VIRTUALIZE(function(Input)
			local SizeScale =
				math.clamp(((Input.Position.X - SlideBox.AbsolutePosition.X) / SlideBox.AbsoluteSize.X), 0, 1)
			local Main = ((Config.Max - Config.Min) * SizeScale) + Config.Min
			local Value = quintus.Rounding(Main, Config.Rounding)
			local PositionX = UDim2.fromScale(SizeScale, 1)
			local Size = (Value - Config.Min) / (Config.Max - Config.Min)

			quintus.PlayAnimate(MovingFrame, quintus.ManualTween, {
				Size = UDim2.new(Size, 0, 1, 0),
			})

			Config.Default = Value

			if Config.Nums[Config.Default] then
				ValueLabel.Text = tostring(Config.Nums[Config.Default])
			else
				ValueLabel.Text = tostring(Config.Default) .. (Config.Type and typeof(Config.Type) == "function" and tostring(Config.Type(Config.Default or 0)) or tostring(Config.Type) or "")
			end

			--UpdateText()

			Config.Callback(Value, Slider)
		end)

		do
			quintus:Clean(SlideBox.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(Input)
				if
					Input.UserInputType == Enum.UserInputType.MouseButton1
					or Input.UserInputType == Enum.UserInputType.Touch
				then
					IsHold = true
					Update(Input)
				end
			end)))

			quintus:Clean(SlideBox.InputEnded:Connect(LPH_NO_VIRTUALIZE(function(Input)
				if
					Input.UserInputType == Enum.UserInputType.MouseButton1
					or Input.UserInputType == Enum.UserInputType.Touch
				then
					if UserInputService.TouchEnabled then
						if not quintus:IsMouseOverFrame(SlideBox) then
							IsHold = false
						end
					else
						IsHold = false
					end
				end
			end)))

			quintus:Clean(UserInputService.InputChanged:Connect(function(Input)
				if IsHold then
					if
						Input.UserInputType == Enum.UserInputType.MouseMovement
						or Input.UserInputType == Enum.UserInputType.Touch
					then
						if UserInputService.TouchEnabled then
							if not quintus:IsMouseOverFrame(SlideBox) then
								IsHold = false
							else
								Update(Input)
							end
						else
							Update(Input)
						end
					end
				end
			end))
		end

		Slider.SetRender(Signal:GetValue())
		Signal:Connect(Slider.SetRender)

		function Slider:SetValue(v)
			Config.Default = v

			if Signal:GetValue() then
				MovingFrame.Size = UDim2.new(GetModalSize(), 0, 1, 0)
			end

			if Config.Nums[Config.Default] then
				ValueLabel.Text = tostring(Config.Nums[Config.Default])
			else
				ValueLabel.Text = tostring(Config.Default) .. tostring((Config.Type and typeof(Config.Type) == "function" and (Config.Type(Config.Default or 0) or "") or tostring(Config.Type) or "")) or ""
			end

			--UpdateText()

			Config.Callback(Config.Default, Slider)
		end

		if Config.Option then
			Slider.Option = quintus:CreateOption(LabelIcon).Option
		end

		function Slider:GetValue()
			return Config.Default
		end

		function Slider:SetVisible(bool)
			SliderFrame.Visible = bool
		end

		Slider.Topic = MainLabel.Text
		function Slider:ChangeTopic(Text)
			MainLabel.Text = Text
		end

		if Flag then
			quintus.Flags[Flag] = Slider
		end

		return Slider
	end

	function Items:AddLabel(Text: string, Center: any)
		local isCenter = Center or false
		local LabelFrame = Instance.new("Frame")
		local MainLabel = Instance.new("TextButton") --Instance.new("TextLabel")

		LabelFrame.Name = "LabelFrame"
		LabelFrame.Parent = Block
		LabelFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		LabelFrame.BackgroundTransparency = 1.000
		LabelFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LabelFrame.BorderSizePixel = 0
		LabelFrame.Size = UDim2.new(1, -5, 0, 20)
		LabelFrame.ZIndex = Block.ZIndex + 10

		MainLabel.Name = "MainLabel"
		MainLabel.Parent = LabelFrame
		MainLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainLabel.BackgroundTransparency = 1.000
		MainLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainLabel.BorderSizePixel = 0
		if isCenter then
			MainLabel.AnchorPoint = Vector2.new(0.5, 0)
			MainLabel.TextXAlignment = Enum.TextXAlignment.Center
			MainLabel.Position = UDim2.new(0.5, 0, 0, 2)
		else
			MainLabel.TextXAlignment = Enum.TextXAlignment.Left
			MainLabel.Position = UDim2.new(0, 3, 0, 2)
		end
		MainLabel.Size = UDim2.new(1, 0, 1, 0)
		MainLabel.ZIndex = Block.ZIndex + 10
		MainLabel.Font = quintus.CurrentFont.Bd
		MainLabel.RichText = true
		MainLabel.Text = Text
		MainLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		MainLabel.TextSize = 11.000
		MainLabel.TextTransparency = 0.250
		MainLabel.TextYAlignment = Enum.TextYAlignment.Top
		MainLabel.TextWrapped = true
	
		quintus:AddToRegisiteryFont(MainLabel, "Bd")

		local Label = {}

		Label.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 0.250,
				})
			else
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})
			end
		end)

		Label.SetRender(Signal:GetValue())
		Signal:Connect(Label.SetRender)
	
		task.spawn(function()
			repeat
				task.wait(0.1)
				local Text = TextService:GetTextSize(
					MainLabel.ContentText,
					MainLabel.TextSize,
					MainLabel.Font,
					Vector2.new(LabelFrame.AbsoluteSize.X + 5, math.huge)
				)

				LabelFrame.Size = UDim2.new(1, -5, 0, Text.Y + 5)
			until quintus == nil or quintus.Stopped
		end)

		function Label:SetText(text)
			MainLabel.Text = text
		end

		function Label:SetVisible(bool)
			LabelFrame.Visible = bool
		end

		Label.Interact = MainLabel

		return Label
	end

	function Items:AddImage(thisIsImage: string, Sizes: any)
		local AspectSize = (Sizes and (-Sizes)) or -5
		local ImageFrame = Instance.new("Frame")
		local MainImage = Instance.new("ImageLabel")
		local AspectRatio = Instance.new("UIAspectRatioConstraint")
		local UICorner = Instance.new("UICorner")

		ImageFrame.Name = "ImageFrame"
		ImageFrame.Parent = Block
		ImageFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ImageFrame.BackgroundTransparency = 1.000
		ImageFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ImageFrame.BorderSizePixel = 0
		ImageFrame.Size = UDim2.new(1, AspectSize, 0, 140)
		ImageFrame.ZIndex = Block.ZIndex + 10

		AspectRatio.Name = "AspectRatio"
		AspectRatio.Parent = ImageFrame
		AspectRatio.AspectRatio = 1
		AspectRatio.AspectType = Enum.AspectType.FitWithinMaxSize
		AspectRatio.DominantAxis = Enum.DominantAxis.Width

		MainImage.AnchorPoint = Vector2.new(0.5, 0)
		MainImage.Name = "MainImage"
		MainImage.Parent = ImageFrame
		MainImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainImage.BackgroundTransparency = 1.000
		MainImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainImage.BorderSizePixel = 0
		MainImage.Position = UDim2.new(0.5, 0, 0, 2)
		MainImage.Size = UDim2.new(1, 0, 1, 0)
		MainImage.ZIndex = Block.ZIndex + 10
		MainImage.ImageTransparency = 0
		MainImage.Image = thisIsImage

		UICorner.Parent = MainImage

		local Image = {}

		Image.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				quintus.PlayAnimate(MainImage, quintus.ManualTween, {
					ImageTransparency = 0,
				})
			else
				quintus.PlayAnimate(MainImage, quintus.ManualTween, {
					ImageTransparency = 1,
				})
			end
		end)

		Image.SetRender(Signal:GetValue())
		Signal:Connect(Image.SetRender)

		function Image:SetImage(thisIsImage)
			MainImage.Image = thisIsImage
		end

		function Image:SetVisible(bool)
			ImageFrame.Visible = bool
		end

		return Image
	end

	function Items:AddKeybind(Flag: string, Config)
		Config = quintus:ProcessParams(Config, {
			Title = "Keybind",
			Default = nil,
			Callback = EmptyFunction,
			Blacklist = {},
		})

		local Keybind = {}

		Keybind.Parse = LPH_NO_VIRTUALIZE(function(value)
			if not value then
				return "None"
			end

			return (typeof(value) == "EnumItem" and value.Name) or tostring(value)
		end)

		local KeybindFrame = Instance.new("Frame")
		local MainLabel = Instance.new("TextLabel")
		local BindableBox = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local UIStroke = Instance.new("UIStroke")
		local ValueLabel = Instance.new("TextLabel")

		KeybindFrame.Name = "KeybindFrame"
		KeybindFrame.Parent = Block
		KeybindFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		KeybindFrame.BackgroundTransparency = 1.000
		KeybindFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		KeybindFrame.BorderSizePixel = 0
		KeybindFrame.Size = UDim2.new(1, -5, 0, 20)
		KeybindFrame.ZIndex = Block.ZIndex + 10

		MainLabel.Name = "MainLabel"
		MainLabel.Parent = KeybindFrame
		MainLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainLabel.BackgroundTransparency = 1.000
		MainLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainLabel.BorderSizePixel = 0
		MainLabel.Position = UDim2.new(0, 3, 0, 5)
		MainLabel.Size = UDim2.new(0, 70, 0, 10)
		MainLabel.ZIndex = Block.ZIndex + 10
		MainLabel.Font = quintus.CurrentFont.Bd
		MainLabel.Text = Config.Title
		MainLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		MainLabel.TextSize = 12.000
		MainLabel.TextTransparency = 0.5
		MainLabel.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(MainLabel, "Bd")

		BindableBox.Name = "BindableBox"
		BindableBox.Parent = KeybindFrame
		BindableBox.AnchorPoint = Vector2.new(1, 0)
		BindableBox.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
		BindableBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BindableBox.BorderSizePixel = 0
		BindableBox.Position = UDim2.new(1, -3, 0, 3)
		BindableBox.Size = UDim2.new(0, 75, 0, 15)
		BindableBox.ZIndex = Block.ZIndex + 12

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = BindableBox

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = BindableBox
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		ValueLabel.Name = "ValueLabel"
		ValueLabel.Parent = BindableBox
		ValueLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		ValueLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ValueLabel.BackgroundTransparency = 1.000
		ValueLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueLabel.BorderSizePixel = 0
		ValueLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		ValueLabel.Size = UDim2.new(1, 0, 0.699999988, 0)
		ValueLabel.ZIndex = Block.ZIndex + 13
		ValueLabel.Font = quintus.CurrentFont.Bd
		ValueLabel.Text = "Key: " .. Keybind.Parse(Config.Default)
		ValueLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		ValueLabel.TextSize = 11.000
		ValueLabel.TextTransparency = 0.500
	
		quintus:AddToRegisiteryFont(ValueLabel, "Bd")

		Keybind.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 0.5,
				})

				quintus.PlayAnimate(BindableBox, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
					TextTransparency = 0.500,
				})
			else
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(BindableBox, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = 1,
				})

				quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})
			end
		end)

		local Update = LPH_NO_VIRTUALIZE(function()
			local size = TextService:GetTextSize(
				ValueLabel.Text,
				ValueLabel.TextSize,
				ValueLabel.Font,
				Vector2.new(math.huge, math.huge)
			)

			quintus.PlayAnimate(BindableBox, quintus.ManualTween, {
				Size = UDim2.new(0, size.X + 15, 0, 15),
			})
		end)

		Update()

		local IsBlacklist = LPH_NO_VIRTUALIZE(function(v)
			return Config.Blacklist and (Config.Blacklist[v] or table.find(Config.Blacklist, v))
		end)

		local IsBinding = false
		local binda = quintus:CreateInput(BindableBox, function()
			if IsBinding then
				return
			end

			ValueLabel.Text = "Waiting For Key ..."

			Update()

			local Selected = nil

			while not Selected do
				local Key = UserInputService.InputBegan:Wait()

				if
					Key.KeyCode ~= Enum.KeyCode.Unknown
					and not IsBlacklist(Key.KeyCode)
					and not IsBlacklist(Key.KeyCode.Name)
				then
					Selected = Key.KeyCode
				else
					if
						Key.UserInputType == Enum.UserInputType.MouseButton1
						and not IsBlacklist(Enum.UserInputType.MouseButton1)
						and not IsBlacklist("MouseLeft")
					then
						Selected = "MouseLeft"
					elseif
						Key.UserInputType == Enum.UserInputType.MouseButton2
						and not IsBlacklist(Enum.UserInputType.MouseButton2)
						and not IsBlacklist("MouseRight")
					then
						Selected = "MouseRight"
					end
				end
			end

			local KeyName = typeof(Selected) == "string" and Selected or Selected.Name

			Config.Default = KeyName

			ValueLabel.Text = "Key: " .. Keybind.Parse(Selected)

			Update()

			IsBinding = false

			Config.Callback(KeyName)
		end)

		quintus:Clean(binda.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
				TextTransparency = 0.250,
			})
		end)))

		quintus:Clean(binda.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
			quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
				TextTransparency = 0.5,
			})
		end)))

		Keybind.SetRender(Signal:GetValue())
		Signal:Connect(Keybind.SetRender)

		function Keybind:GetValue()
			return Config.Default
		end

		function Keybind:SetValue(KeyName)
			if not KeyName then return end
			Config.Default = KeyName
			ValueLabel.Text = "Key: " .. KeyName

			Update()

			Config.Callback(Enum.KeyCode[Config.Default])
		end

		function Keybind:SetVisible(bool)
			KeybindFrame.Visible = bool
		end

		Keybind.Topic = MainLabel.Text
		function Keybind:ChangeTopic(Text)
			MainLabel.Text = Text
		end

		if Flag then
			quintus.Flags[Flag] = Keybind
		end

		return Keybind
	end

	function Items:AddColorPicker(Flag: string, Config)
		Config = quintus:ProcessParams(Config, {
			Title = "ColorPicker",
			Default = quintus.ThemeColor[quintus.CurrentTheme].Text,
			Callback = EmptyFunction,
		})

		local ParseColor = LPH_NO_VIRTUALIZE(function(val)
			if not val then
				return quintus.ThemeColor[quintus.CurrentTheme].Text
			end

			if typeof(val) == "Color3" then
				return val
			end

			if typeof(val) == "string" then
				local stat, hex = pcall(Color3.fromHex, val)

				if stat then
					return hex
				end
			end

			return quintus.ThemeColor[quintus.CurrentTheme].Text
		end)

		local ColorPicker = {}
		local ColorPickerFrame = Instance.new("Frame")
		local MainLabel = Instance.new("TextLabel")
		local ColorBox = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local UIStroke = Instance.new("UIStroke")

		ColorPickerFrame.Name = "ColorPickerFrame"
		ColorPickerFrame.Parent = Block
		ColorPickerFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ColorPickerFrame.BackgroundTransparency = 1.000
		ColorPickerFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ColorPickerFrame.BorderSizePixel = 0
		ColorPickerFrame.Size = UDim2.new(1, -5, 0, 20)
		ColorPickerFrame.ZIndex = Block.ZIndex + 10

		MainLabel.Name = "MainLabel"
		MainLabel.Parent = ColorPickerFrame
		MainLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainLabel.BackgroundTransparency = 1.000
		MainLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainLabel.BorderSizePixel = 0
		MainLabel.Position = UDim2.new(0, 3, 0, 5)
		MainLabel.Size = UDim2.new(0, 70, 0, 10)
		MainLabel.ZIndex = Block.ZIndex + 10
		MainLabel.Font = quintus.CurrentFont.Bd
		MainLabel.Text = Config.Title
		MainLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		MainLabel.TextSize = 12.000
		MainLabel.TextTransparency = 0.250
		MainLabel.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(MainLabel, "Bd")

		ColorBox.Name = "ColorBox"
		ColorBox.Parent = ColorPickerFrame
		ColorBox.AnchorPoint = Vector2.new(1, 0)
		ColorBox.BackgroundColor3 = ParseColor(Config.Default)
		ColorBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ColorBox.BorderSizePixel = 0
		ColorBox.Position = UDim2.new(1, -3, 0, 5)
		ColorBox.Size = UDim2.new(0, 25, 0, 12)
		ColorBox.ZIndex = Block.ZIndex + 12

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = ColorBox

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = ColorBox
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		quintus:Clean(ColorPickerFrame.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
				TextTransparency = 0.250,
			})
		end)))

		quintus:Clean(ColorPickerFrame.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
			quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
				TextTransparency = 0.5,
			})
		end)))

		ColorPicker.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 0.5,
				})

				quintus.PlayAnimate(ColorBox, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})
			else
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(ColorBox, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = 1,
				})
			end
		end)

		ColorPicker.SetRender(Signal:GetValue())
		Signal:Connect(ColorPicker.SetRender)

		local Block = quintus:CreateColorPicker(ColorBox)

		Config.Default = ParseColor(Config.Default)

		Block:SetValue(ParseColor(Config.Default))

		Block.Callback = LPH_NO_VIRTUALIZE(function(color: Color3)
			Config.Default = color
			ColorBox.BackgroundColor3 = ParseColor(Config.Default)

			task.spawn(Config.Callback, color)
		end)

		function ColorPicker:GetValue()
			return Config.Default
		end

		function ColorPicker:SetValue(color)
			Config.Default = ParseColor(color)

			ColorBox.BackgroundColor3 = Config.Default

			Block:SetValue(Config.Default)

			task.spawn(Config.Callback, Config.Default)
		end

		function ColorPicker:SetVisible(bool)
			ColorPickerFrame.Visible = bool
		end

		ColorPicker.Topic = MainLabel.Text
		function ColorPicker:ChangeTopic(Text)
			MainLabel.Text = Text
		end

		if Flag then
			quintus.Flags[Flag] = ColorPicker
		end

		return ColorPicker
	end

	function Items:AddDropdown(Flag: string, Config)
		Config = quintus:ProcessParams(Config, {
			Title = "Dropdown",
			Multi = false,
			Values = {},
			Default = nil,
			Option = false,
			SearchBar = true,
			AutoUpdate = false,
			Callback = EmptyFunction,
		})

		local DropdownFrame = Instance.new("Frame")
		local MainLabel = Instance.new("TextLabel")
		local SelectionBox = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local UIStroke = Instance.new("UIStroke")
		local ValueLabel = Instance.new("TextLabel")
		local DropdownTypeIcon = Instance.new("TextLabel")
		local LabelIcon = Instance.new("TextLabel")

		DropdownFrame.Name = "DropdownFrame"
		DropdownFrame.Parent = Block
		DropdownFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		DropdownFrame.BackgroundTransparency = 1.000
		DropdownFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		DropdownFrame.BorderSizePixel = 0
		DropdownFrame.Size = UDim2.new(1, -5, 0, 45)
		DropdownFrame.ZIndex = Block.ZIndex + 10

		MainLabel.Name = "MainLabel"
		MainLabel.Parent = DropdownFrame
		MainLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainLabel.BackgroundTransparency = 1.000
		MainLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainLabel.BorderSizePixel = 0
		MainLabel.Position = UDim2.new(0, 3, 0, 5)
		MainLabel.Size = UDim2.new(0, 70, 0, 10)
		MainLabel.ZIndex = Block.ZIndex + 10
		MainLabel.Font = quintus.CurrentFont.Bd
		MainLabel.Text = Config.Title
		MainLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		MainLabel.TextSize = 12.000
		MainLabel.TextTransparency = 0.250
		MainLabel.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(MainLabel, "Bd")

		SelectionBox.Name = "SelectionBox"
		SelectionBox.Parent = DropdownFrame
		SelectionBox.AnchorPoint = Vector2.new(0.5, 1)
		SelectionBox.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
		SelectionBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SelectionBox.BorderSizePixel = 0
		SelectionBox.Position = UDim2.new(0.5, 0, 1, -6)
		SelectionBox.Size = UDim2.new(1, -5, 0, 20)
		SelectionBox.ZIndex = Block.ZIndex + 12

		UICorner.CornerRadius = UDim.new(0, 5)
		UICorner.Parent = SelectionBox

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = SelectionBox
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		ValueLabel.Name = "ValueLabel"
		ValueLabel.Parent = SelectionBox
		ValueLabel.AnchorPoint = Vector2.new(0, 0.5)
		ValueLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ValueLabel.BackgroundTransparency = 1.000
		ValueLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueLabel.BorderSizePixel = 0
		ValueLabel.Position = UDim2.new(0, 5, 0.5, 0)
		ValueLabel.Size = UDim2.new(1, 0, 0.699999988, 0)
		ValueLabel.ZIndex = Block.ZIndex + 13
		ValueLabel.Font = quintus.CurrentFont.Bd
		ValueLabel.Text = quintus:DataParser(Config.Default)
		ValueLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		ValueLabel.TextSize = 11.000
		ValueLabel.TextTransparency = 0.500
		ValueLabel.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(ValueLabel, "Bd")

		DropdownTypeIcon.Name = "DropdownTypeIcon"
		DropdownTypeIcon.Parent = SelectionBox
		DropdownTypeIcon.AnchorPoint = Vector2.new(1, 0.5)
		DropdownTypeIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		DropdownTypeIcon.BackgroundTransparency = 1.000
		DropdownTypeIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		DropdownTypeIcon.BorderSizePixel = 0
		DropdownTypeIcon.Position = UDim2.new(1, -2, 0.5, 0)
		DropdownTypeIcon.Size = UDim2.new(0, 14, 0, 14)
		DropdownTypeIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
		DropdownTypeIcon.ZIndex = Block.ZIndex + 12
		DropdownTypeIcon.FontFace = quintus.BuiltInBold
		DropdownTypeIcon.Text = "chevron-small-down-bold"
		DropdownTypeIcon.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		DropdownTypeIcon.TextScaled = false
		DropdownTypeIcon.TextSize = 12.000
		DropdownTypeIcon.TextTransparency = 0.500
		DropdownTypeIcon.TextWrapped = false

		--[[if Config.Multi then
			DropdownTypeIcon.Text = "three-bars-horizontal-bold"
		else
			DropdownTypeIcon.Text = "chevron-small-down-bold"
		end]]

		LabelIcon.Name = "LabelIcon"
		LabelIcon.Parent = DropdownFrame
		LabelIcon.AnchorPoint = Vector2.new(1, 0)
		LabelIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		LabelIcon.BackgroundTransparency = 1.000
		LabelIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LabelIcon.BorderSizePixel = 0
		LabelIcon.Position = UDim2.new(1, -6, 0, 3)
		LabelIcon.Size = UDim2.new(0, 14, 0, 14)
		LabelIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
		LabelIcon.ZIndex = Block.ZIndex + 12
		LabelIcon.FontFace = quintus.BuiltInBold
		LabelIcon.Text = "gear"
		LabelIcon.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		LabelIcon.TextScaled = true
		LabelIcon.TextSize = 14.000
		LabelIcon.TextTransparency = 0.500
		LabelIcon.TextWrapped = true
		LabelIcon.Visible = Config.Option

		local Dropdown = {}
		local Regisitar = quintus:CreateDropdown(SelectionBox, DropdownTypeIcon, Config.SearchBar)

		Dropdown.SetRender = LPH_NO_VIRTUALIZE(function(Value)
			if Value then
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 0.250,
				})

				quintus.PlayAnimate(SelectionBox, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
					TextTransparency = 0.500,
				})

				quintus.PlayAnimate(DropdownTypeIcon, quintus.ManualTween, {
					TextTransparency = 0.500,
				})

				quintus.PlayAnimate(LabelIcon, quintus.ManualTween, {
					TextTransparency = 0.500,
				})
			else
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(SelectionBox, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = 1,
				})

				quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(DropdownTypeIcon, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(LabelIcon, quintus.ManualTween, {
					TextTransparency = 1,
				})
			end
		end)

		Dropdown.SetRender(Signal:GetValue())
		Signal:Connect(Dropdown.SetRender)

		Regisitar.AutoUpdate = Config.AutoUpdate
		Regisitar.Multi = Config.Multi
		Regisitar.Callback = LPH_NO_VIRTUALIZE(function(data)
			Config.Default = data

			ValueLabel.Text = quintus:DataParser(Config.Default)

			Config.Callback(Config.Default)
		end)

		Regisitar.Default = Config.Default
		Regisitar:SetValues(Config.Values)
		Regisitar:SetDefault(Config.Default)

		function Dropdown:GetValue()
			return Config.Default
		end

		function Dropdown:SetValue(data)
			Config.Default = data

			ValueLabel.Text = quintus:DataParser(Config.Default)

			Regisitar:SetDefault(Config.Default)
			Regisitar:Generate()

			Config.Callback(Config.Default)
		end

		function Dropdown:SetValues(data)
			Config.Values = data
			Regisitar:SetValues(Config.Values)
		end

		function Dropdown:SetVisible(bool)
			DropdownFrame.Visible = bool
		end

		if Config.Option then
			Dropdown.Option = quintus:CreateOption(LabelIcon).Option
		end

		Dropdown.Topic = MainLabel.Text
		function Dropdown:ChangeTopic(Text)
			MainLabel.Text = Text
		end

		if Flag then
			quintus.Flags[Flag] = Dropdown
		end

		return Dropdown
	end

	function Items:AddButton(Text: string, Callback, notFlag: boolean)
		Callback = Callback or EmptyFunction

		local ButtonFrame = Instance.new("Frame")
		local Box = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local UIStroke = Instance.new("UIStroke")
		local ValueLabel = Instance.new("TextLabel")

		ButtonFrame.Name = "ButtonFrame"
		ButtonFrame.Parent = Block
		ButtonFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ButtonFrame.BackgroundTransparency = 1.000
		ButtonFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ButtonFrame.BorderSizePixel = 0
		ButtonFrame.Size = UDim2.new(1, -5, 0, 30)
		ButtonFrame.ZIndex = Block.ZIndex + 10

		Box.Name = "Box"
		Box.Parent = ButtonFrame
		Box.AnchorPoint = Vector2.new(0.5, 0.5)
		Box.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
		Box.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Box.BorderSizePixel = 0
		Box.Position = UDim2.new(0.5, 0, 0.5, 0)
		Box.Size = UDim2.new(1, -5, 0, 25)
		Box.ZIndex = Block.ZIndex + 12

		UICorner.CornerRadius = UDim.new(0, 7)
		UICorner.Parent = Box

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = Box
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		ValueLabel.Name = "ValueLabel"
		ValueLabel.Parent = Box
		ValueLabel.AnchorPoint = Vector2.new(0, 0.5)
		ValueLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ValueLabel.BackgroundTransparency = 1.000
		ValueLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueLabel.BorderSizePixel = 0
		ValueLabel.Position = UDim2.new(0, 0, 0.5, 0)
		ValueLabel.Size = UDim2.new(1, 0, 0.699999988, 0)
		ValueLabel.ZIndex = Block.ZIndex + 13
		ValueLabel.Font = quintus.CurrentFont.Bd
		ValueLabel.Text = Text
		ValueLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		ValueLabel.TextSize = 11.000
		ValueLabel.TextTransparency = 0.500
	
		quintus:AddToRegisiteryFont(ValueLabel, "Bd")

		local Button = {}

		Button.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				quintus.PlayAnimate(Box, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
					TextTransparency = 0.500,
				})
			else
				quintus.PlayAnimate(Box, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = 1,
				})

				quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})
			end
		end)

		Button.SetRender(Signal:GetValue())
		Signal:Connect(Button.SetRender)

		local root = quintus:CreateInput(
			ButtonFrame,
			LPH_NO_VIRTUALIZE(function()
				task.spawn(Callback, Button)
			end)
		)

		quintus:Clean(root.MouseEnter:Connect(function()
			quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
				TextTransparency = 0.25,
			})
		end))

		quintus:Clean(root.MouseLeave:Connect(function()
			quintus.PlayAnimate(ValueLabel, quintus.ManualTween, {
				TextTransparency = 0.500,
			})
		end))

		function Button:SetText(text)
			ValueLabel.Text = text
		end

		function Button:SetVisible(bool)
			ButtonFrame.Visible = bool
		end

		Button.Topic = ValueLabel.Text
		function Button:ChangeTopic(Text)
			ValueLabel.Text = Text
		end

		if not notFlag then
			gbFlag = gbFlag + 1
			quintus.ButtonFlags[tostring(gbFlag)] = Button
		end

		return Button
	end

	function Items:AddTextbox(Flag: string, Config, NotSaveData: boolean)
		Config = quintus:ProcessParams(Config, {
			Title = "Textbox",
			Default = "",
			Placeholder = "",
			Numeric = false,
			Option = false,
		})

		local TextboxFrame = Instance.new("Frame")
		local MainLabel = Instance.new("TextLabel")
		local FrameBox = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local UIStroke = Instance.new("UIStroke")
		local TextBox = Instance.new("TextBox")
		local LabelIcon = Instance.new("TextLabel")

		TextboxFrame.Name = "TextboxFrame"
		TextboxFrame.Parent = Block
		TextboxFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TextboxFrame.BackgroundTransparency = 1.000
		TextboxFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextboxFrame.BorderSizePixel = 0
		TextboxFrame.Size = UDim2.new(1, -5, 0, 45)
		TextboxFrame.ZIndex = Block.ZIndex + 10

		MainLabel.Name = "MainLabel"
		MainLabel.Parent = TextboxFrame
		MainLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainLabel.BackgroundTransparency = 1.000
		MainLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainLabel.BorderSizePixel = 0
		MainLabel.Position = UDim2.new(0, 3, 0, 5)
		MainLabel.Size = UDim2.new(0, 70, 0, 10)
		MainLabel.ZIndex = Block.ZIndex + 10
		MainLabel.Font = quintus.CurrentFont.Bd
		MainLabel.Text = Config.Title
		MainLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		MainLabel.TextSize = 12.000
		MainLabel.TextTransparency = 0.250
		MainLabel.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(MainLabel, "Bd")

		FrameBox.Name = "FrameBox"
		FrameBox.Parent = TextboxFrame
		FrameBox.AnchorPoint = Vector2.new(0.5, 1)
		FrameBox.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Items
		FrameBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		FrameBox.BorderSizePixel = 0
		FrameBox.Position = UDim2.new(0.5, 0, 1, -1)
		FrameBox.Size = UDim2.new(1, -5, 0, 22)
		FrameBox.ZIndex = Block.ZIndex + 12

		UICorner.CornerRadius = UDim.new(0, 6)
		UICorner.Parent = FrameBox

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = FrameBox
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		TextBox.Parent = FrameBox
		TextBox.AnchorPoint = Vector2.new(0.5, 0.5)
		TextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TextBox.BackgroundTransparency = 1.000
		TextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextBox.BorderSizePixel = 0
		TextBox.Position = UDim2.new(0.5, 0, 0.5, 0)
		TextBox.Size = UDim2.new(1, -10, 1, -2)
		TextBox.ZIndex = Block.ZIndex + 13
		TextBox.ClearTextOnFocus = false
		TextBox.Font = quintus.CurrentFont.Bd
		TextBox.PlaceholderText = Config.Placeholder
		TextBox.Text = tostring(Config.Default)
		TextBox.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		TextBox.TextSize = 12.000
		TextBox.TextTransparency = 0.250
		TextBox.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(TextBox, "Bd")

		LabelIcon.Name = "LabelIcon"
		LabelIcon.Parent = TextboxFrame
		LabelIcon.AnchorPoint = Vector2.new(1, 0)
		LabelIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		LabelIcon.BackgroundTransparency = 1.000
		LabelIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LabelIcon.BorderSizePixel = 0
		LabelIcon.Position = UDim2.new(1, -6, 0, 3)
		LabelIcon.Size = UDim2.new(0, 14, 0, 14)
		LabelIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
		LabelIcon.ZIndex = Block.ZIndex + 12
		LabelIcon.FontFace = quintus.BuiltInBold
		LabelIcon.Text = "gear"
		LabelIcon.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		LabelIcon.TextScaled = true
		LabelIcon.TextSize = 14.000
		LabelIcon.TextTransparency = 0.500
		LabelIcon.TextWrapped = true
		LabelIcon.Visible = Config.Option

		local TextInput = {}

		TextInput.SetRender = LPH_NO_VIRTUALIZE(function(Value)
			if Value then
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 0.250,
				})

				quintus.PlayAnimate(FrameBox, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(TextBox, quintus.ManualTween, {
					TextTransparency = 0.250,
				})

				quintus.PlayAnimate(LabelIcon, quintus.ManualTween, {
					TextTransparency = 0.500,
				})
			else
				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(FrameBox, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = 1,
				})

				quintus.PlayAnimate(TextBox, quintus.ManualTween, {
					TextTransparency = 1,
				})

				quintus.PlayAnimate(LabelIcon, quintus.ManualTween, {
					TextTransparency = 1,
				})
			end
		end)

		TextInput.SetRender(Signal:GetValue())
		Signal:Connect(TextInput.SetRender)

		quintus:Clean(TextBox:GetPropertyChangedSignal("Text"):Connect(LPH_NO_VIRTUALIZE(function()
			local sss = quintus:ParseNumber(TextBox.Text, Config.Numeric)

			if sss then
				if not(NotSaveData) then Config.Default = sss end
				Config.Callback(sss)
			end
		end)))

		if Config.Option then
			TextInput.Option = quintus:CreateOption(LabelIcon).Option
		end

		function TextInput:SetValue(d)
			if not(NotSaveData) then Config.Default = d end
			TextBox.Text = tostring(d)
			Config.Callback(d)
		end

		function TextInput:GetValue()
			return Config.Default
		end

		function TextInput:SetVisible(bool)
			TextboxFrame.Visible = bool
		end

		TextInput.Topic = MainLabel.Text
		function TextInput:ChangeTopic(Text)
			MainLabel.Text = Text
		end

		if Flag then
			quintus.Flags[Flag] = TextInput
		end

		return TextInput
	end

	return Items
end

function quintus:ParseNumber(text, Numeric)
	if not text then
		return ""
	end

	if Numeric then
		local out = string.gsub(tostring(text), "[^0-9.]", "")

		if tonumber(out) then
			return tonumber(out)
		end

		return nil
	end

	return text
end

function quintus:DataParser(data)
	if typeof(data) == "table" then
		local main_concat = {}

		for i, v in next, data do
			if typeof(v) == "boolean" and typeof(i) ~= "number" then
				if v == true then
					table.insert(main_concat, i)
				end
			else
				table.insert(main_concat, v)
			end
		end

		return table.concat(main_concat, " , ")
	end

	return tostring(data or "None")
end

function quintus:RegisiterTab(LeftScroll: ScrollingFrame, RightScroll: ScrollingFrame, Signal, ScopeFrame: Frame)
	local Tab = {}

	function Tab:AddSection(SectionConfig)
		SectionConfig = quintus:ProcessParams(SectionConfig, {
			Title = "Section",
			Position = "left",
		})

		local MainInternalParent: Frame = (string.lower(SectionConfig.Position) == "left" and LeftScroll) or RightScroll
		local SectionFrame = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local ShadowLabel = Instance.new("ImageLabel")
		local HeaderFrame = Instance.new("Frame")
		local UICorner_2 = Instance.new("UICorner")
		local OuitlineFrame = Instance.new("Frame")
		local StrokeFrame = Instance.new("Frame")
		local MainLabel = Instance.new("TextLabel")
		local ElementFame = Instance.new("Frame")
		local UIListLayout = Instance.new("UIListLayout")
		local SpaceFrame = Instance.new("Frame")
		local UIStroke = Instance.new("UIStroke")

		SectionFrame.Name = "SectionFrame"
		SectionFrame.Parent = MainInternalParent
		SectionFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Second
		SectionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SectionFrame.BorderSizePixel = 0
		SectionFrame.Size = UDim2.new(1, -10, 0, 0)
		SectionFrame.ZIndex = MainInternalParent.ZIndex + 8

		UICorner.Parent = SectionFrame

		ShadowLabel.Name = "ShadowLabel"
		ShadowLabel.Parent = SectionFrame
		ShadowLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		ShadowLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ShadowLabel.BackgroundTransparency = 1.000
		ShadowLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ShadowLabel.BorderSizePixel = 0
		ShadowLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		ShadowLabel.Size = UDim2.new(1, 45, 1, 45)
		ShadowLabel.ZIndex = MainInternalParent.ZIndex + 7
		ShadowLabel.Image = "rbxasset://textures/ui/newBkg_square@2x.png"
		ShadowLabel.ImageColor3 = Color3.fromRGB(0, 0, 0)
		ShadowLabel.ImageTransparency = 0.800
		ShadowLabel.ScaleType = Enum.ScaleType.Slice
		ShadowLabel.SliceCenter = Rect.new(11, 11, 69, 69)
		ShadowLabel.Visible = false

		HeaderFrame.Name = "HeaderFrame"
		HeaderFrame.Parent = SectionFrame
		HeaderFrame.Active = true
		HeaderFrame.AnchorPoint = Vector2.new(0.5, 0)
		HeaderFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Third
		HeaderFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		HeaderFrame.BorderSizePixel = 0
		HeaderFrame.ClipsDescendants = true
		HeaderFrame.Position = UDim2.new(0.5, 0, 0, 0)
		HeaderFrame.Size = UDim2.new(1, 0, 0, 20)
		HeaderFrame.ZIndex = MainInternalParent.ZIndex + 9

		UICorner_2.Parent = HeaderFrame

		OuitlineFrame.Name = "OuitlineFrame"
		OuitlineFrame.Parent = HeaderFrame
		OuitlineFrame.Active = true
		OuitlineFrame.AnchorPoint = Vector2.new(0.5, 0)
		OuitlineFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Third
		OuitlineFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		OuitlineFrame.BorderSizePixel = 0
		OuitlineFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		OuitlineFrame.Size = UDim2.new(1, 0, 0, 40)
		OuitlineFrame.ZIndex = MainInternalParent.ZIndex + 9

		StrokeFrame.Name = "StrokeFrame"
		StrokeFrame.Parent = HeaderFrame
		StrokeFrame.AnchorPoint = Vector2.new(0.5, 1)
		StrokeFrame.BackgroundColor3 = quintus.AccentColor
		StrokeFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		StrokeFrame.BorderSizePixel = 0
		StrokeFrame.Position = UDim2.new(0.5, 0, 1, 0)
		StrokeFrame.Size = UDim2.new(1, 0, 0, 1)
		StrokeFrame.ZIndex = MainInternalParent.ZIndex + 11
		StrokeFrame.Visible = quintus.StrokeFrame

		quintus:AddToRegisiteryColor(StrokeFrame, "BackgroundColor3")

		MainLabel.Name = "MainLabel"
		MainLabel.Parent = HeaderFrame
		MainLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainLabel.BackgroundTransparency = 1.000
		MainLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MainLabel.BorderSizePixel = 0
		MainLabel.Position = UDim2.new(0, 5, 0.18, 0)
		MainLabel.Size = UDim2.new(1, -5, 0, 12)
		MainLabel.ZIndex = MainInternalParent.ZIndex + 9
		MainLabel.Font = quintus.CurrentFont.Bd
		MainLabel.Text = SectionConfig.Title
		MainLabel.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		MainLabel.TextSize = 11.000
		MainLabel.TextTransparency = 0.200
		MainLabel.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(MainLabel, "Bd")

		ElementFame.Name = "ElementFame"
		ElementFame.Parent = SectionFrame
		ElementFame.AnchorPoint = Vector2.new(0.5, 0)
		ElementFame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ElementFame.BackgroundTransparency = 1.000
		ElementFame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ElementFame.BorderSizePixel = 0
		ElementFame.ClipsDescendants = true
		ElementFame.Position = UDim2.new(0.5, 0, 0, 25)
		ElementFame.Size = UDim2.new(1, -5, 1, -25)
		ElementFame.ZIndex = MainInternalParent.ZIndex + 9

		UIListLayout.Parent = ElementFame
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.Padding = UDim.new(0, 5)

		SpaceFrame.Name = "SpaceFrame"
		SpaceFrame.Parent = ElementFame
		SpaceFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		SpaceFrame.BackgroundTransparency = 1.000
		SpaceFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SpaceFrame.BorderSizePixel = 0

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = SectionFrame
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		local UpdateScale = LPH_NO_VIRTUALIZE(function()
			quintus.PlayAnimate(SectionFrame, quintus.ManualTween, {
				Size = UDim2.new(1, -10, 0, math.max(UIListLayout.AbsoluteContentSize.Y + 35, 25)),
			})
		end)

		UpdateScale()

		quintus:Clean(UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateScale))

		local MainElements = quintus:RegisiterItems(ElementFame, Signal)

		MainElements.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				quintus.PlayAnimate(SectionFrame, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(ShadowLabel, quintus.ManualTween, {
					ImageTransparency = 0.8,
				})

				quintus.PlayAnimate(HeaderFrame, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(OuitlineFrame, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(StrokeFrame, quintus.ManualTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = (quintus.Stroke and 0) or 1
				})

				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 0.200,
				})

				quintus.PlayAnimate(ScopeFrame, quintus.SlowyTween, {
					Position = UDim2.new(ScopeFrame.Position.X.Scale, ScopeFrame.Position.X.Offset, 0.5, ScopeFrame.Position.Y.Offset),
				})
			else
				quintus.PlayAnimate(ScopeFrame, quintus.SlowyTween, {
					Position = UDim2.new(ScopeFrame.Position.X.Scale, ScopeFrame.Position.X.Offset, 0.525, ScopeFrame.Position.Y.Offset),
				})

				quintus.PlayAnimate(SectionFrame, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(ShadowLabel, quintus.ManualTween, {
					ImageTransparency = 1,
				})

				quintus.PlayAnimate(HeaderFrame, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(OuitlineFrame, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(StrokeFrame, quintus.ManualTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
					Transparency = 1,
				})

				quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
					TextTransparency = 1,
				})
			end
		end)

		MainElements.SetRender(Signal:GetValue())
		Signal:Connect(MainElements.SetRender)

		function MainElements:SetText(data)
			SectionConfig.Title = tostring(data)
			MainLabel.Text = SectionConfig.Title
		end

		MainElements.Remove = function()
			SectionFrame:Destroy()
		end

		MainElements.SetVisible = function(bool)
			SectionFrame.Visible = bool
		end

		return MainElements
	end

	return Tab
end

function quintus:CreateNotification()
    function Create_Ripple(Parent)
        Parent.ClipsDescendants = true

        local ripple = Instance.new("Frame")
        local UICorner = Instance.new("UICorner")

        ripple.Active = false
        ripple.Name = "ripple"
        ripple.Parent = Parent
        ripple.ZIndex = Parent.ZIndex or 7
        ripple.AnchorPoint = Vector2.new(0.5, 0.5)
        ripple.Size = UDim2.new(0,0,0,0)
        ripple.SizeConstraint = Enum.SizeConstraint.RelativeYY

        UICorner.CornerRadius = UDim.new(0.25, 0)
        UICorner.Parent = ripple

        local buttonAbsoluteSize = Parent.AbsoluteSize
        local buttonAbsolutePosition = Parent.AbsolutePosition

        local mouseAbsolutePosition = Vector2.new(Mouse.X, Mouse.Y)
        local mouseRelativePosition = (mouseAbsolutePosition - buttonAbsolutePosition)

        ripple.BackgroundTransparency = 0.84
        ripple.Position = UDim2.new(0, mouseRelativePosition.X, 0, mouseRelativePosition.Y)
        ripple.Parent = Parent

        local Size_UP = UDim2.new(50,0,50,0)

        TweenService:Create(ripple,TweenInfo.new(2),{Size = Size_UP,BackgroundTransparency = 1}):Play()

        game:GetService('Debris'):AddItem(ripple,2.2)
    end

    local NotificationMeta = {};
    local Notification = Instance.new("ScreenGui")
    local Block = Instance.new("Frame")
    local UIListLayout = Instance.new("UIListLayout")

    Notification.Name = "Notification"
    Notification.Parent = CoreGui;
    Notification.ResetOnSpawn = false;
    Notification.ZIndexBehavior = Enum.ZIndexBehavior.Global;

    Block.Name = "Block"
    Block.Parent = Notification
    Block.AnchorPoint = Vector2.new(1, 1)
    Block.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Block.BackgroundTransparency = 1.000
    Block.BorderColor3 = Color3.fromRGB(0, 0, 0)
    Block.BorderSizePixel = 0
    Block.Position = UDim2.new(1, 0, 0.75, 0)
    Block.Size = UDim2.new(0.100000001, 150, 0, 150)
    Block.ZIndex = -5

    UIListLayout.Parent = Block
    UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    UIListLayout.Padding = UDim.new(0,5);

    NotificationMeta.Root = Notification;

    function NotificationMeta.new(setup)
        setup = setup or {};
        setup.Title = setup.Title or "Notification";
        setup.Description = setup.Description;
        setup.Dialog = setup.Dialog or false;
        setup.Buttons = setup.Buttons or {};
        setup.Duration = setup.Duration or 3;

        local Notification = Instance.new("Frame")
        local Frame = Instance.new("Frame")
        local Header = Instance.new("Frame")
        local UICorner = Instance.new("UICorner")
        local HeadText = Instance.new("TextLabel")
        local DescriptionText = Instance.new("TextLabel")
        local Dialog = Instance.new("Frame")
        local UIListLayout = Instance.new("UIListLayout")
        local UICorner_2 = Instance.new("UICorner")
        local LeftButton = Instance.new("Frame")
        local UICorner_3 = Instance.new("UICorner")
        local Button = Instance.new("TextButton")
        local UIGradient = Instance.new("UIGradient")
        local LeftButton_2 = Instance.new("Frame")
        local UICorner_4 = Instance.new("UICorner")
        local Button_2 = Instance.new("TextButton")
        local UIGradient_2 = Instance.new("UIGradient")
		local Icon = Instance.new("TextLabel")
        local UIListLayout2 = Instance.new("UIListLayout")
        local UIGradient = Instance.new("UIGradient")


        Notification.Name = "Notification"
        Notification.Parent = Block
        Notification.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
        Notification.BorderColor3 = Color3.fromRGB(0, 0, 0)
        Notification.BorderSizePixel = 0
        Notification.ClipsDescendants = true
        Notification.Position = UDim2.new(0, 0, 0.333333343, 0)
        Notification.Size = UDim2.new(1, 0, 0, 0)
        Notification.ZIndex = 57

        Frame.Parent = Notification
        Frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
        Frame.BorderSizePixel = 0
        Frame.Size = UDim2.new(1, 0, 0, 2)
        Frame.ZIndex = 58

        UIGradient.Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0.00, (quintus.AccentColor or Color3.fromRGB(0, 255, 132))),
            ColorSequenceKeypoint.new(0.50, (quintus.AccentColor or Color3.fromRGB(0, 255, 132))),
            ColorSequenceKeypoint.new(0.90, quintus.ThemeColor[quintus.CurrentTheme].Main),
            ColorSequenceKeypoint.new(1.00, quintus.ThemeColor[quintus.CurrentTheme].Main)
        };UIGradient.Parent = Frame

        UICorner.CornerRadius = UDim.new(0, 4)
        UICorner.Parent = Notification

        Header.Parent = Notification
        Header.AnchorPoint = Vector2.new(0.5, 0)
        Header.BackgroundTransparency = 1
        Header.BorderColor3 = Color3.fromRGB(0, 0, 0)
        Header.BorderSizePixel = 0
        Header.Position = UDim2.new(0.5, 0, 0, 7)
        Header.Size = UDim2.new(0.975000024, 0, 0, 15)
        Header.ZIndex = 59

        UIListLayout2.Parent = Header
        UIListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Left
        UIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
        UIListLayout2.VerticalAlignment = Enum.VerticalAlignment.Top
        UIListLayout2.Padding = UDim.new(0,4);
        UIListLayout2.FillDirection = Enum.FillDirection.Horizontal

        if setup.Icon then
            Icon.Name = "Icon"
            Icon.Parent = Header
            Icon.AnchorPoint = Vector2.new(0.5, 0.5)
            Icon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            Icon.BackgroundTransparency = 1.000
            Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
            Icon.BorderSizePixel = 0
            Icon.Position = UDim2.new(0, 6, 0, 4)
            Icon.Size = UDim2.new(0, 14, 0, 14)
            Icon.ZIndex = 8
            Icon.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
            Icon.TextScaled = true
            Icon.TextSize = 14.000
            Icon.TextWrapped = true
            Icon.ZIndex = 100

            quintus:SetIconMode(Icon, setup.Icon)
        end

        HeadText.Name = "HeadText"
        HeadText.Parent = Header
        HeadText.AnchorPoint = Vector2.new(0.5, 0)
        HeadText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        HeadText.BackgroundTransparency = 1.000
        HeadText.BorderColor3 = Color3.fromRGB(0, 0, 0)
        HeadText.BorderSizePixel = 0
        HeadText.Position = UDim2.new(0.5, 0, 0, 1)
        HeadText.Size = UDim2.new(0.975000024, 0, 0, 13)
        HeadText.ZIndex = 60
        HeadText.Font = quintus.CurrentFont.Bd
        HeadText.Text = setup.Title
        HeadText.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
        HeadText.TextSize = 14.000
        HeadText.TextWrapped = true
        HeadText.TextXAlignment = Enum.TextXAlignment.Left
	
		quintus:AddToRegisiteryFont(HeadText, "Bd")

        if setup.Description then
            DescriptionText.Name = "DescriptionText"
            DescriptionText.Parent = Notification
            DescriptionText.AnchorPoint = Vector2.new(0.5, 0)
            DescriptionText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            DescriptionText.BackgroundTransparency = 1.000
            DescriptionText.BorderColor3 = Color3.fromRGB(0, 0, 0)
            DescriptionText.BorderSizePixel = 0
            DescriptionText.Position = UDim2.new(0.5, 0, 0, 22)
            DescriptionText.Size = UDim2.new(0.975000024, 0, 0, 15)
            DescriptionText.ZIndex = 59
            DescriptionText.Font = quintus.CurrentFont.Bd
            DescriptionText.Text = setup.Description
            DescriptionText.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
            DescriptionText.TextSize = 14.000
            DescriptionText.TextTransparency = 0.400
            DescriptionText.TextWrapped = true
            DescriptionText.TextXAlignment = Enum.TextXAlignment.Left
	
			quintus:AddToRegisiteryFont(DescriptionText, "Bd")
        end;

        if setup.Dialog then
            Dialog.Name = "Dialog"
            Dialog.Parent = Notification
            Dialog.AnchorPoint = Vector2.new(0.5, 1)
            Dialog.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
            Dialog.BorderColor3 = Color3.fromRGB(0, 0, 0)
            Dialog.BorderSizePixel = 0
            Dialog.Position = UDim2.new(0.5, 0, 1,500)
            Dialog.Size = UDim2.new(0.949999988, 0, 0, 0)
            Dialog.ZIndex = 60
        end;

        UIListLayout.Parent = Dialog
        UIListLayout.FillDirection = Enum.FillDirection.Horizontal
        UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
        UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        UIListLayout.Padding = UDim.new(0, 5)
        UIListLayout.Wraps = true;

        UICorner_2.CornerRadius = UDim.new(0, 2)
        UICorner_2.Parent = Dialog

        local Update = function()
            HeadText.Size = UDim2.new(0.975000024, 0, 0, TextService:GetTextSize(
				HeadText.Text,
				HeadText.TextSize,
				HeadText.Font,
				Vector2.new(math.huge, math.huge)
			).Y - 1);
            DescriptionText.Size = UDim2.new(0.975000024, 0, 0, TextService:GetTextSize(
				DescriptionText.Text,
				DescriptionText.TextSize,
				DescriptionText.Font,
				Vector2.new(math.huge, math.huge)
			).Y + 1);

            local Size = 13;

            Size += HeadText.AbsoluteSize.Y + 1;

            if setup.Description then
                Size += TextService:GetTextSize(
				DescriptionText.Text,
				DescriptionText.TextSize,
				DescriptionText.Font,
				Vector2.new(math.huge, math.huge)
			).Y + 1;
            end

            if setup.Dialog then
                Size += UIListLayout.AbsoluteContentSize.Y + 15;
                TweenService:Create(Dialog , TweenInfo.new(0.25) , {
                    Position = UDim2.new(0.5, 0, 1, -5)
                }):Play()
            end;

            local LastSize = Size + 5

            TweenService:Create(Notification , TweenInfo.new(0.75,Enum.EasingStyle.Quint) , {
                Size = UDim2.new(1, 47, 0, LastSize)
            }):Play()
        end;

        local CloseNotifi = function()

            TweenService:Create(Notification , TweenInfo.new(0.75,Enum.EasingStyle.Quint) , {
                Size = UDim2.new(1, 47, 0, 0)
            }):Play()

            TweenService:Create(Dialog , TweenInfo.new(0.15) , {
                Position = UDim2.new(0.5, 0, 1, 100)
            }):Play()

            TweenService:Create(Frame , TweenInfo.new(0.1) , {
                BackgroundTransparency = 1
            }):Play()

            task.delay(0.75,function()
                Notification:Destroy();
            end)
        end;


        if setup.Dialog then
            local newButton = function(text)
                local DialogButton = Instance.new("Frame")
                local UICorner = Instance.new("UICorner")
                local Button = Instance.new("TextButton")

                DialogButton.Name = "DialogButton"
                DialogButton.Parent = Dialog
                DialogButton.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
                DialogButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
                DialogButton.BorderSizePixel = 0
                DialogButton.Size = UDim2.fromOffset(120,20)
                DialogButton.ZIndex = 61

                UICorner.CornerRadius = UDim.new(0, 2)
                UICorner.Parent = DialogButton

                Button.Name = "Button"
                Button.Parent = DialogButton
                Button.AnchorPoint = Vector2.new(0.5, 0.5)
                Button.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
                Button.BackgroundTransparency = 1.000
                Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Button.BorderSizePixel = 0
                Button.Position = UDim2.new(0.5, 0, 0.5, 0)
                Button.Size = UDim2.new(1, 0, 0.600000024, 0)
                Button.ZIndex = 62
                Button.Font = quintus.CurrentFont.Bd
                Button.Text = text
                Button.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
                Button.TextSize = 14.000
	
				quintus:AddToRegisiteryFont(Button, "Bd")

                local textsize = TextService:GetTextSize(
                    Button.Text,
                    Button.TextSize,
                    Button.Font,
                    Vector2.new(math.huge, math.huge)
                )
                DialogButton.Size = UDim2.fromOffset(math.max(textsize.X , 120) + 1,20)

                Button.MouseEnter:Connect(function()
                    TweenService:Create(DialogButton , TweenInfo.new(0.1),{
                        BackgroundColor3 = Color3.fromRGB(62,62,62)
                    }):Play()

                    TweenService:Create(Button , TweenInfo.new(0.1),{
                        TextColor3 = quintus.AccentColor
                    }):Play()
                end)

                Button.MouseLeave:Connect(function()
                    TweenService:Create(DialogButton , TweenInfo.new(0.1),{
                        BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
                    }):Play()

                    TweenService:Create(Button , TweenInfo.new(0.1),{
                        TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
                    }):Play()
                end)

                Button.MouseButton1Click:Connect(function()
                    Create_Ripple(DialogButton)	
                end);

                return Button;
            end;

            for i,v in next,setup.Buttons do
                local button = newButton(v.Title);

                button.MouseButton1Click:Connect(function()

                    CloseNotifi();

                    if v.Callback then
                        v.Callback();
                    end;
                end)
            end;

            Dialog.Size = UDim2.new(0.95, 0, 0, UIListLayout.AbsoluteContentSize.Y + 14);
        end

        Update()

        if setup.Dialog then
            Dialog.Size = UDim2.new(0.95, 0, 0, UIListLayout.AbsoluteContentSize.Y + 14);

            UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                Dialog.Size = UDim2.new(0.95, 0, 0, UIListLayout.AbsoluteContentSize.Y + 14);
                Update()
            end)
        else
            task.spawn(function()
                task.wait(setup.Duration);
                CloseNotifi();
            end)
        end;

        return {
            Close = CloseNotifi,
            Update = Update,
            EditTitle = function(std)	
                HeadText.Text = std;
            end,
            EditDescription = function(std)	
                DescriptionText.Text = std;
            end,
        }
    end;

    return NotificationMeta;
end;

local GlobalNotify = quintus:CreateNotification()

-- Minimal local stand-in for the remote watermark: a small "Menu" button used as the mobile toggle.
local GlobalWatermark = { Enabled = false }
do
	local Frame = Instance.new("Frame")
	Frame.Name = "MobileToggle"
	Frame.Size = UDim2.new(0, 64, 0, 26)
	Frame.Position = UDim2.new(0, 8, 0, 8)
	Frame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Second
	Frame.BorderSizePixel = 0
	Frame.Visible = quintus.IsMobile and true or false
	Frame.ZIndex = 88
	Frame.Parent = quintus.ScreenGui
	Instance.new("UICorner", Frame)

	local Label = Instance.new("TextLabel")
	Label.BackgroundTransparency = 1
	Label.Size = UDim2.fromScale(1, 1)
	Label.Font = Enum.Font.GothamBold
	Label.Text = "Menu"
	Label.TextSize = 12
	Label.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
	Label.ZIndex = 89
	Label.Parent = Frame

	GlobalWatermark.Frame = Frame
	quintus:Clean(Frame)
end


function quintus:CreateWindow(Config)
	Config = quintus:ProcessParams(Config, {
		TabPosition = "Center", -- "Left" , "Center" , "Right"
		WaitForLoad = false,
	})
	
	local Window = {
		TabRegistry = {},
		Status = true,
		Size = quintus.RealSize,
		TabPosition = Config.TabPosition,
		Signal = quintus:CreateSignal(true),
		CurrentTab = 1,
	}

	local getlogo = LPH_NO_VIRTUALIZE(function(id)
		if not isfolder("alchemy") then
			makefolder("alchemy")
		end

		if not isfolder("alchemy/smartlogo_26") then
			makefolder("alchemy/smartlogo_26")
		end

		if isfile("alchemy/smartlogo_26/" .. id) then
			return getcustomasset("alchemy/smartlogo_26/" .. id)
		else
			local data = getGit('Alchemy', "ui/quintus/smart_logo.26/" .. id)
			if data then
				writefile("alchemy/smartlogo_26/" .. id, data)
				return getcustomasset("alchemy/smartlogo_26/" .. id)
			end
		end

		return ""
	end)

	-- (license-gate / ban-file check removed)


	function Window:IsFirstTab()
		return #Window.TabRegistry == 0
	end

	local MainFrame = Instance.new("Frame")
	local UICorner = Instance.new("UICorner")
	local HeaderFrame = Instance.new("Frame")
	local UICorner_2 = Instance.new("UICorner")
	local OuitlineFrame = Instance.new("Frame")
	local StrokeFrame = Instance.new("Frame")
	local LogoImage = Instance.new("ImageLabel")
	local LogoImage2 = Instance.new("ImageLabel")
	local BottomFrame = Instance.new("Frame")
	local UICorner_3 = Instance.new("UICorner")
	local OuitlineFrame_2 = Instance.new("Frame")
	local StrokeFrame_2 = Instance.new("Frame")
	local ScrollingFrame = Instance.new("ScrollingFrame")
	local UIListLayout = Instance.new("UIListLayout")
	local TabOverrideFrame = Instance.new("Frame")
	local UIStroke = Instance.new("UIStroke")

	local BackgroundImage = Instance.new("ImageLabel")
	local BackgroundCorner = Instance.new("UICorner")

	StrokeFrame.Visible = quintus.StrokeFrame
	StrokeFrame_2.Visible = quintus.StrokeFrame

	local TurnOffAllTab = LPH_NO_VIRTUALIZE(function(Index, Value)
		Value:SetRender(false)
	end)

	Window.SetRender = LPH_NO_VIRTUALIZE(function(self, Value)
		Window.Signal:SetValue(Value)

		if Value then
			local CurrentTab = Window.TabRegistry[Window.CurrentTab]

			if CurrentTab then
				CurrentTab:SetRender(true)
			end

			quintus.PlayAnimate(MainFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
				Size = quintus.RealSize,
			})

			quintus.PlayAnimate(HeaderFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(OuitlineFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(StrokeFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(LogoImage, quintus.ManualTween, {
				ImageTransparency = 0,
			})

			quintus.PlayAnimate(LogoImage2, quintus.ManualTween, {
				ImageTransparency = 0,
			})

			quintus.PlayAnimate(BottomFrame, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(ScrollingFrame, quintus.SlowyTween, {
				Position = UDim2.fromScale(0.5, 0.5),
			})

			quintus.PlayAnimate(OuitlineFrame_2, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(StrokeFrame_2, quintus.ManualTween, {
				BackgroundTransparency = 0,
			})

			quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
				Transparency = (quintus.Stroke and 0) or 1
			})
		else
			quintus.PlayAnimate(MainFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
				Size = (quintus.RealSize + UDim2.fromOffset(-5, -5)),
			})

			quintus.PlayAnimate(HeaderFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(OuitlineFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(StrokeFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(LogoImage, quintus.ManualTween, {
				ImageTransparency = 1,
			})

			quintus.PlayAnimate(LogoImage2, quintus.ManualTween, {
				ImageTransparency = 1,
			})

			quintus.PlayAnimate(BottomFrame, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(OuitlineFrame_2, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(ScrollingFrame, quintus.ManualTween, {
				Position = UDim2.fromScale(0.5, 1.5),
			})

			quintus.PlayAnimate(StrokeFrame_2, quintus.ManualTween, {
				BackgroundTransparency = 1,
			})

			quintus.PlayAnimate(UIStroke, quintus.ManualTween, {
				Transparency = 1,
			})

			for i, v in next, Window.TabRegistry do
				TurnOffAllTab(i, v)
			end
		end
	end)

	quintus:Clean(MainFrame:GetPropertyChangedSignal("BackgroundTransparency"):Connect(LPH_NO_VIRTUALIZE(function()
		if MainFrame.BackgroundTransparency > 0.9 then
			MainFrame.Visible = false
			MainFrame.Parent = nil
		else
			MainFrame.Visible = true
			MainFrame.Parent = quintus.ScreenGui
		end
	end)))

	MainFrame.Name = quintus.RandomString()
	MainFrame.Parent = quintus.ScreenGui
	MainFrame.Active = true
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Main
	MainFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	MainFrame.BorderSizePixel = 0
	MainFrame.ClipsDescendants = true
	MainFrame.Position = UDim2.new(255, 0, 255, 0)
	MainFrame.Size = quintus.RealSize

	quintus.MainFrame = MainFrame

	quintus.Drag(HeaderFrame, MainFrame, 0.05)

	UICorner.Parent = MainFrame

	BackgroundImage.Parent = MainFrame
	BackgroundImage.Name = "Background"
	BackgroundImage.AnchorPoint = Vector2.new(0.5, 0.5)
	BackgroundImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	BackgroundImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
	BackgroundImage.BorderSizePixel = 0
	BackgroundImage.Position = UDim2.new(0.499310344, 0, 0.5, 0)
	BackgroundImage.Size = UDim2.new(1, 0, 1, 0)
	BackgroundImage.Image = ""
	BackgroundImage.Visible = quintus.BackgroundVisible
	BackgroundImage.ImageTransparency = quintus.BackgroundOpacity

	quintus.BackgroundImage = BackgroundImage

	BackgroundCorner.Parent = BackgroundImage
	BackgroundCorner.CornerRadius = UDim.new(0, 12)

	HeaderFrame.Name = "HeaderFrame"
	HeaderFrame.Parent = MainFrame
	HeaderFrame.Active = true
	HeaderFrame.AnchorPoint = Vector2.new(0.5, 0)
	HeaderFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Third
	HeaderFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	HeaderFrame.BorderSizePixel = 0
	HeaderFrame.ClipsDescendants = true
	HeaderFrame.Position = UDim2.new(0.5, 0, 0, 0)
	HeaderFrame.Size = UDim2.new(1, 0, 0, 41)
	HeaderFrame.ZIndex = 15

	UICorner_2.Parent = HeaderFrame

	OuitlineFrame.Name = "OuitlineFrame"
	OuitlineFrame.Parent = HeaderFrame
	OuitlineFrame.Active = true
	OuitlineFrame.AnchorPoint = Vector2.new(0.5, 0)
	OuitlineFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Third
	OuitlineFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	OuitlineFrame.BorderSizePixel = 0
	OuitlineFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	OuitlineFrame.Size = UDim2.new(1, 0, 0, 40)
	OuitlineFrame.ZIndex = 14

	StrokeFrame.Name = "StrokeFrame"
	StrokeFrame.Parent = HeaderFrame
	StrokeFrame.AnchorPoint = Vector2.new(0.5, 1)
	StrokeFrame.BackgroundColor3 = quintus.AccentColor
	StrokeFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	StrokeFrame.BorderSizePixel = 0
	StrokeFrame.Position = UDim2.new(0.5, 0, 1, 0)
	StrokeFrame.Size = UDim2.new(1, 0, 0, 1)
	StrokeFrame.ZIndex = 16
	StrokeFrame.Visible = quintus.StrokeFrame

	quintus:AddToRegisiteryColor(StrokeFrame, "BackgroundColor3")

	LogoImage.Name = "LogoImage"
	LogoImage.Parent = HeaderFrame
	LogoImage.AnchorPoint = Vector2.new(0, 0.5)
	LogoImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	LogoImage.BackgroundTransparency = 1.000
	LogoImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LogoImage.BorderSizePixel = 0
	LogoImage.Position = UDim2.new(0, 10, 0.5, 0)
	LogoImage.Size = UDim2.new(0, 115, 1, -15)
	LogoImage.ZIndex = 16
	LogoImage.Image = getlogo("static_part.png") --getlogo("static_part.png") --getlogo("flat_logo.png")
	LogoImage.ScaleType = Enum.ScaleType.Fit

	LogoImage2.Name = "LogoImage2"
	LogoImage2.Parent = HeaderFrame
	LogoImage2.AnchorPoint = Vector2.new(0, 0.5)
	LogoImage2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	LogoImage2.BackgroundTransparency = 1.000
	LogoImage2.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LogoImage2.BorderSizePixel = 0
	LogoImage2.Position = UDim2.new(0, 10, 0.5, 0)
	LogoImage2.Size = UDim2.new(0, 115, 1, -15)
	LogoImage2.ZIndex = 16
	LogoImage2.Image = getlogo("colors_part.png") --getlogo("colors_part.png")
	LogoImage2.ScaleType = Enum.ScaleType.Fit
	LogoImage2.ImageColor3 = quintus.AccentColor

	quintus:AddToRegisiteryColor(LogoImage2, "ImageColor3")

	BottomFrame.Name = "BottomFrame"
	BottomFrame.Parent = MainFrame
	BottomFrame.Active = true
	BottomFrame.AnchorPoint = Vector2.new(0.5, 1)
	BottomFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Third
	BottomFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	BottomFrame.BorderSizePixel = 0
	BottomFrame.ClipsDescendants = true
	BottomFrame.Position = UDim2.new(0.5, 0, 1, 0)
	BottomFrame.Size = UDim2.new(1, 0, 0, 50)
	BottomFrame.ZIndex = 3 + 100

	UICorner_3.Parent = BottomFrame

	OuitlineFrame_2.Name = "OuitlineFrame"
	OuitlineFrame_2.Parent = BottomFrame
	OuitlineFrame_2.Active = true
	OuitlineFrame_2.AnchorPoint = Vector2.new(0.5, 1)
	OuitlineFrame_2.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Third
	OuitlineFrame_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
	OuitlineFrame_2.BorderSizePixel = 0
	OuitlineFrame_2.Position = UDim2.new(0.5, 0, 0.5, 0)
	OuitlineFrame_2.Size = UDim2.new(1, 0, 0, 40)
	OuitlineFrame_2.ZIndex = 100

	StrokeFrame_2.Name = "StrokeFrame"
	StrokeFrame_2.Parent = BottomFrame
	StrokeFrame_2.AnchorPoint = Vector2.new(0.5, 0)
	StrokeFrame_2.BackgroundColor3 = quintus.AccentColor
	StrokeFrame_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
	StrokeFrame_2.BorderSizePixel = 0
	StrokeFrame_2.Position = UDim2.new(0.5, 0, 0, 0)
	StrokeFrame_2.Size = UDim2.new(1, 0, 0, 1)
	StrokeFrame_2.ZIndex = 4
	StrokeFrame_2.Visible = quintus.StrokeFrame

	quintus:AddToRegisiteryColor(StrokeFrame_2, "BackgroundColor3")

	ScrollingFrame.Parent = BottomFrame
	ScrollingFrame.Active = true
	ScrollingFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	ScrollingFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ScrollingFrame.BackgroundTransparency = 1.000
	ScrollingFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ScrollingFrame.BorderSizePixel = 0
	ScrollingFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	ScrollingFrame.Size = UDim2.new(1, -10, 1, -10)
	ScrollingFrame.ZIndex = 5 + 100
	ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	ScrollingFrame.ScrollBarThickness = 0

	UIListLayout.Parent = ScrollingFrame
	UIListLayout.FillDirection = Enum.FillDirection.Horizontal

	xpcall(
		LPH_NO_VIRTUALIZE(function()
			UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment[Config.TabPosition]
		end),
		LPH_NO_VIRTUALIZE(function()
			UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		end)
	)

	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	UIListLayout.Padding = UDim.new(0, 5)

	TabOverrideFrame.Name = "TabOverrideFrame"
	TabOverrideFrame.Parent = MainFrame
	TabOverrideFrame.AnchorPoint = Vector2.new(0.5, 0)
	TabOverrideFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	TabOverrideFrame.BackgroundTransparency = 1.000
	TabOverrideFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TabOverrideFrame.BorderSizePixel = 0
	TabOverrideFrame.ClipsDescendants = true
	TabOverrideFrame.Position = UDim2.new(0.5, 0, 0, 41)
	TabOverrideFrame.Size = UDim2.new(1, 0, 1, -86)

	UIStroke.Parent = MainFrame
	UIStroke.Transparency = (quintus.Stroke and 0) or 1

	Window:SetRender(false)

	function Window:AddTab(TabConfig)
		TabConfig = quintus:ProcessParams(TabConfig, {
			Icon = "eye", --
			Title = "Tab",
			Mode = "Full", -- "Full": , "Normal":
		})

		local Idx = tostring(math.ceil(math.random(-1000, 1000) * math.random(-1000, 1000)))
			.. TabConfig.Title
			.. TabConfig.Icon
		local Tab = {
			Signal = quintus:CreateSignal(Window:IsFirstTab()),
			Idx = Idx,
		}

		--- Button: ---
		local TabBth = Instance.new("Frame")
		local UICorner = Instance.new("UICorner")
		local Icon = Instance.new("TextLabel")
		local Label = Instance.new("TextLabel")

		TabBth.Name = quintus.RandomString()
		TabBth.Parent = ScrollingFrame
		TabBth.BackgroundColor3 = quintus.AccentColor
		TabBth.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabBth.BorderSizePixel = 0
		TabBth.Size = UDim2.new(0, 50, 0, 37)
		TabBth.ZIndex = 6 + 100

		quintus:AddToRegisiteryColor(TabBth, "BackgroundColor3")

		UICorner.Parent = TabBth

		Icon.Name = "Icon"
		Icon.Parent = TabBth
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Icon.BackgroundTransparency = 1.000
		Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Icon.BorderSizePixel = 0
		Icon.Position = UDim2.new(0.5, 0, 0.349999994, 0)
		Icon.Size = UDim2.new(0, 20, 0, 20)
		Icon.ZIndex = 8 + 100
		Icon.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		Icon.TextScaled = true
		Icon.TextSize = 14.000
		Icon.TextWrapped = true

		quintus:SetIconMode(Icon, TabConfig.Icon)

		Label.Name = "Label"
		Label.Parent = TabBth
		Label.AnchorPoint = Vector2.new(0.5, 0.5)
		Label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Label.BackgroundTransparency = 1.000
		Label.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Label.BorderSizePixel = 0
		Label.Position = UDim2.new(0.5, 0, 0.774999976, 0)
		Label.Size = UDim2.new(1, 0, 0, 10)
		Label.ZIndex = 6 + 100
		Label.Font = quintus.CurrentFont.Bd
		Label.Text = TabConfig.Title
		Label.TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text
		Label.TextSize = 11.000
		Label.TextTransparency = 0.200
		Label.Visible = quintus.ShowTabLabel
	
		quintus:AddToRegisiteryFont(Label, "Bd")

		table.insert(quintus.TabVerm, TabBth)

		-- UI --
		local TabFrame = Instance.new("Frame")
		local InerTabFrame = Instance.new("Frame")
		local ShadowFrame = Instance.new("Frame")
		local UIGradient = Instance.new("UIGradient")
		local StrokeFrame = Instance.new("Frame")
		local InerTabScrolling = Instance.new("ScrollingFrame")
		local UIListLayout = Instance.new("UIListLayout")

		TabFrame.Name = quintus.RandomString()
		TabFrame.Parent = TabOverrideFrame
		TabFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		TabFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TabFrame.BackgroundTransparency = 1.000
		TabFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabFrame.BorderSizePixel = 0
		TabFrame.Position = UDim2.new(255, 0, 255, 0) --UDim2.new(0.5, 0, 0.5, 0)
		TabFrame.Size = UDim2.new(1, 0, 1, 0)

		InerTabFrame.Name = "InerTabFrame"
		InerTabFrame.Parent = TabFrame
		InerTabFrame.AnchorPoint = Vector2.new(0, 0.5)
		InerTabFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Second
		InerTabFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		InerTabFrame.BorderSizePixel = 0
		InerTabFrame.Position = UDim2.new(0, 0, 0.5, 0)
		InerTabFrame.Size = UDim2.new(0, 135, 1, 0)
		InerTabFrame.ZIndex = 7

		ShadowFrame.Name = "ShadowFrame"
		ShadowFrame.Parent = InerTabFrame
		ShadowFrame.AnchorPoint = Vector2.new(0, 0.5)
		ShadowFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		ShadowFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ShadowFrame.BorderSizePixel = 0
		ShadowFrame.Position = UDim2.new(0, 0, 0.5, 0)
		ShadowFrame.Size = UDim2.new(1, 15, 1, 15)
		ShadowFrame.ZIndex = 6
		ShadowFrame.Visible = false

		UIGradient.Transparency =
			NumberSequence.new({ NumberSequenceKeypoint.new(0.00, 0.00), NumberSequenceKeypoint.new(1.00, 1.00) })
		UIGradient.Parent = ShadowFrame

		StrokeFrame.Name = "StrokeFrame"
		StrokeFrame.Parent = InerTabFrame
		StrokeFrame.AnchorPoint = Vector2.new(1, 0)
		StrokeFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Third
		StrokeFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		StrokeFrame.BorderSizePixel = 0
		StrokeFrame.Position = UDim2.new(1, 0, 0, 0)
		StrokeFrame.Size = UDim2.new(0, 1, 1, 0)
		StrokeFrame.ZIndex = 7
		StrokeFrame.Visible = quintus.StrokeFrame

		InerTabScrolling.Name = "InerTabScrolling"
		InerTabScrolling.Parent = InerTabFrame
		InerTabScrolling.Active = true
		InerTabScrolling.AnchorPoint = Vector2.new(0.5, 0.5)
		InerTabScrolling.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		InerTabScrolling.BackgroundTransparency = 1.000
		InerTabScrolling.BorderColor3 = Color3.fromRGB(0, 0, 0)
		InerTabScrolling.BorderSizePixel = 0
		InerTabScrolling.Position = UDim2.new(0.5, 0, 0.5, 0)
		InerTabScrolling.Size = UDim2.new(1, 0, 1, -6)
		InerTabScrolling.ZIndex = 9
		InerTabScrolling.ScrollBarThickness = 0

		UIListLayout.Parent = InerTabScrolling
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

		if TabConfig.Mode == "Full" then
			InerTabFrame:Destroy()
		else
			quintus:Clean(UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(LPH_NO_VIRTUALIZE(function()
				InerTabScrolling.CanvasSize = UDim2.fromOffset(0, UIListLayout.AbsoluteContentSize.Y)
			end)))

			if Window.Size == quintus.WindowSizes.Default then
				InerTabFrame.Size = UDim2.new(0, 200, 1, 0)
			end
		end

		function Tab:GenerateScope(inner)
			local ScopeFrame = Instance.new("Frame")
			local LeftSideFrame = Instance.new("ScrollingFrame")
			local UIListLayout = Instance.new("UIListLayout")
			local RightSideFrame = Instance.new("ScrollingFrame")
			local UIListLayout_2 = Instance.new("UIListLayout")

			ScopeFrame.Name = "ScopeFrame"
			ScopeFrame.Parent = TabFrame
			ScopeFrame.AnchorPoint = Vector2.new(0, 0.5)
			ScopeFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			ScopeFrame.BackgroundTransparency = 1.000
			ScopeFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			ScopeFrame.BorderSizePixel = 0
			ScopeFrame.ClipsDescendants = true
			ScopeFrame.Position = UDim2.new(0, 140, 0.5, 2)
			ScopeFrame.Size = UDim2.new(1, -140, 1, 0)

			--[[if Window.Size == quintus.WindowSizes.Default then
				ScopeFrame.Position = UDim2.new(0, 200, 0.5, 0)
				ScopeFrame.Size = UDim2.new(1, -200, 1, 0)
			end]]

			LeftSideFrame.Name = "LeftSideFrame"
			LeftSideFrame.Parent = ScopeFrame
			LeftSideFrame.Active = true
			LeftSideFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			LeftSideFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			LeftSideFrame.BackgroundTransparency = 1.000
			LeftSideFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			LeftSideFrame.BorderSizePixel = 0
			LeftSideFrame.ClipsDescendants = false
			LeftSideFrame.Position = UDim2.new(((inner and 0.247) or 0.255), 0, 0.5, 0)
			LeftSideFrame.Size = UDim2.new(0.5, ((inner and -2) or -8), 1, -10)
			LeftSideFrame.ZIndex = 7
			LeftSideFrame.ScrollBarThickness = 0

			UIListLayout.Parent = LeftSideFrame
			UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			UIListLayout.Padding = UDim.new(0, 10)

			RightSideFrame.Name = "RightSideFrame"
			RightSideFrame.Parent = ScopeFrame
			RightSideFrame.Active = true
			RightSideFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			RightSideFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			RightSideFrame.BackgroundTransparency = 1.000
			RightSideFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			RightSideFrame.BorderSizePixel = 0
			RightSideFrame.ClipsDescendants = false
			RightSideFrame.Position = UDim2.new(((inner and 0.74) or 0.745), 0, 0.5, 0)
			RightSideFrame.Size = UDim2.new(0.5, ((inner and -2) or -8), 1, -10)
			RightSideFrame.ZIndex = 7
			RightSideFrame.ScrollBarThickness = 0

			UIListLayout_2.Parent = RightSideFrame
			UIListLayout_2.HorizontalAlignment = Enum.HorizontalAlignment.Center
			UIListLayout_2.SortOrder = Enum.SortOrder.LayoutOrder
			UIListLayout_2.Padding = UDim.new(0, 10)

			quintus:Clean(UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(LPH_NO_VIRTUALIZE(function()
				LeftSideFrame.CanvasSize = UDim2.fromOffset(0, UIListLayout.AbsoluteContentSize.Y + 10)
			end)))

			quintus:Clean(UIListLayout_2:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(LPH_NO_VIRTUALIZE(function()
				RightSideFrame.CanvasSize = UDim2.fromOffset(0, UIListLayout_2.AbsoluteContentSize.Y + 10)
			end)))

			if TabConfig.Mode == "Full" then
				ScopeFrame.Position = UDim2.new(0, 0, 0.5, 4.5)
				ScopeFrame.Size = UDim2.fromScale(1, 1)
			end

			return LeftSideFrame, RightSideFrame, ScopeFrame
		end

		quintus:Clean(TabBth:GetPropertyChangedSignal("BackgroundTransparency"):Connect(LPH_NO_VIRTUALIZE(function()
			if TabBth.BackgroundTransparency > 0.9 then
				TabFrame.Visible = false
				TabFrame.Parent = nil
			else
				TabFrame.Visible = true
				TabFrame.Parent = TabOverrideFrame
			end
		end)))

		local WOW_Count = 0
		--local WOW_Reset = tick() + 5
		local WOW_Boom = false

		task.spawn(function()
			repeat
				task.wait()
				if WOW_Count > 7 then
					WOW_Boom = true
					quintus:UpdateAccentColor(quintus.Rainbow, true)
				else
					if WOW_Boom then
						WOW_Boom = false
						task.wait(0.3)
						quintus:UpdateAccentColor(quintus.AccentColor)
						task.wait(0.1)
						quintus:UpdateAccentColor(quintus.AccentColor)
						task.wait(0.1)
						quintus:UpdateAccentColor(quintus.AccentColor)
					end
				end
			until quintus == nil or quintus.Stopped
		end)

		function Tab:SetRender(value)
			if Tab.Signal:GetValue() ~= value then
				Tab.Signal:SetValue(value)
			end

			if value then
				TabFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

				quintus.PlayAnimate(TabBth, quintus.SlowyTween, {
					BackgroundTransparency = 0,
				})

				quintus.PlayAnimate(Icon, quintus.ManualTween, {
					TextTransparency = 0,
					TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Third,
				})

				quintus.PlayAnimate(Icon, quintus.SlowyTween, {
					Rotation = Icon.Rotation + (360)
				})
				WOW_Count = 0--WOW_Count = WOW_Count + 1
				
				task.delay(0.3, function() Icon.Rotation = 0 end)
				--[=[task.spawn(function()
					local WOW_LastCount = WOW_Count
					task.wait(3)
					if WOW_LastCount < WOW_Count then
					else
						WOW_Count = 0
					end
					--[[if WOW_Reset < tick() then
						WOW_Reset = tick() + 5
						WOW_LastCount = WOW_Count
						task.wait(0.3)
						if WOW_LastCount < WOW_Count then
						else
							WOW_Count = 0
							WOW_LastCount = 0
						end
					end]]
				end)]=]

				quintus.PlayAnimate(Label, quintus.ManualTween, {
					TextTransparency = 0.200,
					TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Third,
				})

				if TabConfig.Mode == "Normal" then
					quintus.PlayAnimate(InerTabFrame, quintus.ManualTween, {
						BackgroundTransparency = 0,
					})

					quintus.PlayAnimate(StrokeFrame, quintus.ManualTween, {
						BackgroundTransparency = 0,
					})

					quintus.PlayAnimate(ShadowFrame, quintus.ManualTween, {
						BackgroundTransparency = 0,
					})
				end

				if Tab.InnerTab then
					for i, v in next, Tab.InnerTab do
						if Tab.CurrentInnerTab == i then
							v:SetRender(true, true)
						else
							v:SetRender(true)
						end
					end
				end
			else
				quintus.PlayAnimate(TabBth, quintus.SlowyTween, {
					BackgroundTransparency = 1,
				})

				quintus.PlayAnimate(Icon, quintus.ManualTween, {
					TextTransparency = 0.4,
					TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text,
				})

				quintus.PlayAnimate(Label, quintus.ManualTween, {
					TextTransparency = 0.5,
					TextColor3 = quintus.ThemeColor[quintus.CurrentTheme].Text,
				})

				if TabConfig.Mode == "Normal" then
					quintus.PlayAnimate(InerTabFrame, quintus.ManualTween, {
						BackgroundTransparency = 1,
					})

					quintus.PlayAnimate(StrokeFrame, quintus.ManualTween, {
						BackgroundTransparency = 1,
					})

					quintus.PlayAnimate(ShadowFrame, quintus.ManualTween, {
						BackgroundTransparency = 1,
					})
				end

				if Tab.InnerTab then
					for i, v in next, Tab.InnerTab do
						v:SetRender(false, true)
					end
				end
			end
		end

		Tab:SetRender(Window:IsFirstTab())

		table.insert(Window.TabRegistry, Tab)

		local Holder: ImageLabel = quintus:CreateInput(
			TabBth,
			LPH_NO_VIRTUALIZE(function()
				for i, v in next, Window.TabRegistry do
					if v.Idx == Idx then
						v:SetRender(true)
						Window.CurrentTab = i
					else
						v:SetRender(false)
					end
				end
			end)
		)

		--[[local MouseLeave = LPH_NO_VIRTUALIZE(function()
			quintus.PlayAnimate(Icon, quintus.ManualTween, {
				Position = UDim2.fromScale(0.5, 0.35),
			})

			quintus.PlayAnimate(Label, quintus.ManualTween, {
				Position = UDim2.fromScale(0.5, 0.775),
			})
		end)

		quintus:Clean(Holder.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			if not Tab.Signal:GetValue() then
				quintus.PlayAnimate(Icon, quintus.ManualTween, {
					Position = UDim2.fromScale(0.5, 0.325),
				})

				quintus.PlayAnimate(Label, quintus.ManualTween, {
					Position = UDim2.fromScale(0.5, 0.725),
				})
			else
				MouseLeave()
			end
		end)))
		quintus:Clean(Holder.MouseLeave:Connect(MouseLeave))]]

		if TabConfig.Mode == "Full" then
			local LeftSideFrame, RightSideFrame, ScopeFrame = Tab:GenerateScope()

			local Required = quintus:RegisiterTab(LeftSideFrame, RightSideFrame, Tab.Signal, ScopeFrame)

			Tab.AddSection = Required.AddSection
		else
			Tab.InnerTab = {}

			Tab.CurrentInnerTab = 1

			Tab.IsFirstInnerTab = LPH_NO_VIRTUALIZE(function(self)
				return #Tab.InnerTab == 0
			end)

			function Tab:AddInnerTab(InnerConfig)
				InnerConfig = quintus:ProcessParams(InnerConfig, {
					Title = "Inner Tab",
					Content = "Inner tab",
					Blocked = false,
				})

				local InnerTabId = tostring(math.random(-1000, 1000))
					.. InnerConfig.Title
					.. InnerConfig.Content
					.. tostring(math.random(-1000, 1000))
					.. tostring(math.random(-1000, 1000))

				local InnerTabIdx = {
					Idx = InnerTabId,
					Signal = quintus:CreateSignal(Tab.Signal:GetValue()),
					CloseSide = false,
				}

				local InTabBth = Instance.new("Frame")
				local StrokeFrame = Instance.new("Frame")
				local MainLabel = Instance.new("TextLabel")
				local DescriptionLabel = Instance.new("TextLabel")
				local UICorner = Instance.new("UICorner")

				InTabBth.Name = "InTabBth"
				InTabBth.Parent = InerTabScrolling
				InTabBth.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Second
				InTabBth.BorderColor3 = Color3.fromRGB(0, 0, 0)
				InTabBth.BorderSizePixel = 0
				InTabBth.Size = UDim2.new(1, 0, 0, 40)
				InTabBth.ZIndex = 10

				StrokeFrame.Name = "StrokeFrame"
				StrokeFrame.Parent = InTabBth
				StrokeFrame.AnchorPoint = Vector2.new(0, 0.5)
				StrokeFrame.BackgroundColor3 = quintus.AccentColor
				StrokeFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
				StrokeFrame.BorderSizePixel = 0
				StrokeFrame.Position = UDim2.new(0, 4, 0.5, 0)
				StrokeFrame.Size = UDim2.new(0, 3, 0.8, 0)
				StrokeFrame.ZIndex = 11
				StrokeFrame.Visible = not InnerConfig.Blocked

				UICorner.Parent = StrokeFrame
				UICorner.CornerRadius = UDim.new(1, 0)

				quintus:AddToRegisiteryColor(StrokeFrame, "BackgroundColor3")

				MainLabel.Name = "MainLabel"
				MainLabel.Parent = InTabBth
				MainLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				MainLabel.BackgroundTransparency = 1.000
				MainLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
				MainLabel.BorderSizePixel = 0
				MainLabel.Position = UDim2.new(0, 7, 0.18, 0)
				MainLabel.Size = UDim2.new(1, -5, 0, 15)
				MainLabel.ZIndex = 12
				MainLabel.Font = quintus.CurrentFont.Bd
				MainLabel.Text = InnerConfig.Title
				MainLabel.TextColor3 = (InnerConfig.Blocked and Color3.fromRGB(255, 74, 74)) or quintus.ThemeColor[quintus.CurrentTheme].Text
				MainLabel.TextSize = 12.000
				MainLabel.TextTransparency = 0.200
				MainLabel.TextXAlignment = Enum.TextXAlignment.Left
	
				quintus:AddToRegisiteryFont(MainLabel, "Bd")

				DescriptionLabel.Name = "DescriptionLabel"
				DescriptionLabel.Parent = InTabBth
				DescriptionLabel.AnchorPoint = Vector2.new(0, 1)
				DescriptionLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				DescriptionLabel.BackgroundTransparency = 1.000
				DescriptionLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
				DescriptionLabel.BorderSizePixel = 0
				DescriptionLabel.Position = UDim2.new(0, 7, 1, -10)
				DescriptionLabel.Size = UDim2.new(1, -5, 0, 7)
				DescriptionLabel.ZIndex = 12
				DescriptionLabel.Font = quintus.CurrentFont.Bd
				DescriptionLabel.Text = InnerConfig.Content
				DescriptionLabel.TextColor3 = (InnerConfig.Blocked and Color3.fromRGB(255, 74, 74)) or quintus.ThemeColor[quintus.CurrentTheme].Text
				DescriptionLabel.TextSize = 10.000
				DescriptionLabel.TextTransparency = 0.500
				DescriptionLabel.TextXAlignment = Enum.TextXAlignment.Left
	
				quintus:AddToRegisiteryFont(DescriptionLabel, "Bd")

				if InnerConfig.Blocked then
					quintus.PlayAnimate(InTabBth, quintus.ManualTween, {
						BackgroundTransparency = 1,
					})

					quintus.PlayAnimate(DescriptionLabel, quintus.SlowyTween, {
						TextTransparency = 0.8,
						Position = UDim2.new(0, 5, 1, -10),
					})

					quintus.PlayAnimate(MainLabel, quintus.SlowyTween, {
						TextTransparency = 0.6,
						Position = UDim2.new(0, 5, 0.18, 0),
					})

					return {}
				end

				local LeftSideFrame, RightSideFrame, ScopeFrame = Tab:GenerateScope(true)

				local Required = quintus:RegisiterTab(LeftSideFrame, RightSideFrame, InnerTabIdx.Signal, ScopeFrame)

				quintus:Clean(StrokeFrame:GetPropertyChangedSignal("BackgroundTransparency"):Connect(LPH_NO_VIRTUALIZE(function()
					if StrokeFrame.BackgroundTransparency > 0.9 then
						ScopeFrame.Visible = false
						ScopeFrame.Parent = nil
					else
						ScopeFrame.Visible = true
						ScopeFrame.Parent = TabFrame
					end
				end)))

				InnerTabIdx.SetValue = LPH_NO_VIRTUALIZE(function(self, Value)
					InnerTabIdx.Signal:SetValue(Value)

					if Value then
						StrokeFrame.BackgroundTransparency = 0
						quintus.PlayAnimate(StrokeFrame, quintus.ManualTween, {
							Size = UDim2.new(0, 3, 0.8, 0)
						})

						quintus.PlayAnimate(InTabBth, quintus.ManualTween, {
							BackgroundTransparency = 0,
						})

						quintus.PlayAnimate(DescriptionLabel, quintus.SlowyTween, {
							TextTransparency = 0.4,
							Position = UDim2.new(0, 12, 1, -10),
						})

						quintus.PlayAnimate(MainLabel, quintus.SlowyTween, {
							TextTransparency = 0,
							Position = UDim2.new(0, 12, 0.18, 0),
						})
					else
						quintus.PlayAnimate(StrokeFrame, quintus.ManualTween, {
							BackgroundTransparency = 1,
							Size = UDim2.new(0, 3, 0, 0)
						})


						quintus.PlayAnimate(InTabBth, quintus.ManualTween, {
							BackgroundTransparency = 1,
						})

						quintus.PlayAnimate(DescriptionLabel, quintus.SlowyTween, {
							TextTransparency = 0.8,
							Position = UDim2.new(0, 5, 1, -10),
						})

						quintus.PlayAnimate(MainLabel, quintus.SlowyTween, {
							TextTransparency = 0.6,
							Position = UDim2.new(0, 5, 0.18, 0),
						})
					end
				end)

				InnerTabIdx.SetRender = LPH_NO_VIRTUALIZE(function(self, Idx, Force)
					if Idx then
						if Force then
							InnerTabIdx.Signal:SetValue(Idx)
						end

						InnerTabIdx:SetValue(InnerTabIdx.Signal:GetValue())
					else
						quintus.PlayAnimate(StrokeFrame, quintus.ManualTween, {
							BackgroundTransparency = 1,
						})

						quintus.PlayAnimate(InTabBth, quintus.ManualTween, {
							BackgroundTransparency = 1,
						})

						quintus.PlayAnimate(DescriptionLabel, quintus.ManualTween, {
							TextTransparency = 1,
						})

						quintus.PlayAnimate(MainLabel, quintus.ManualTween, {
							TextTransparency = 1,
						})

						InnerTabIdx.Signal:SetValue(false)
					end
				end)

				InnerTabIdx:SetValue(Tab:IsFirstInnerTab())
				InnerTabIdx:SetRender(Tab.Signal:GetValue())
				InnerTabIdx.CloseSide = Tab.Signal:GetValue()

				table.insert(Tab.InnerTab, InnerTabIdx)

				local InputHolder = quintus:CreateInput(
					InTabBth,
					LPH_NO_VIRTUALIZE(function()
						for i, v in next, Tab.InnerTab do
							if v.Idx == InnerTabId then
								v:SetValue(true)
								Tab.CurrentInnerTab = i
							else
								v:SetValue(false)
							end
						end
					end)
				)

				InnerTabIdx.AddSection = Required.AddSection

				return InnerTabIdx
			end
		end

		return Tab
	end


	function Window:ToggleRender()
		Window.Status = not Window.Status
		Window:SetRender(Window.Status)
	end

	task.delay(
		0.125,
		LPH_NO_VIRTUALIZE(function()
			if Config.WaitForLoad then return end
			MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
			Window:SetRender(true)
		end)
	)

	function Window:ForceLoad()
		MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		Window:SetRender(true)
	end

	quintus:Clean(UserInputService.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(Input, ProcessEvent)
		if not ProcessEvent then
			if Input.KeyCode == quintus.Keybind or Input.KeyCode.Name == quintus.Keybind then
				Window:ToggleRender()
			end
		end
	end)))

	if quintus.IsMobile then
		
		--[[local MobileBthFrame = Instance.new("Frame")
		local UIStroke = Instance.new("UIStroke")
		local UICorner = Instance.new("UICorner")
		local ImageLabel = Instance.new("ImageLabel")

		MobileBthFrame.Name = "MobileBthFrame"
		MobileBthFrame.Parent = quintus.ScreenGui
		MobileBthFrame.AnchorPoint = Vector2.new(1, 1)
		MobileBthFrame.BackgroundColor3 = quintus.ThemeColor[quintus.CurrentTheme].Second
		MobileBthFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		MobileBthFrame.BorderSizePixel = 0
		MobileBthFrame.Position = UDim2.new(1, -5, 1, -5)
		MobileBthFrame.Size = UDim2.new(0, 40, 0, 25)
		MobileBthFrame.ZIndex = 88

		UIStroke.Color = quintus.ThemeColor[quintus.CurrentTheme].Third
		UIStroke.Parent = MobileBthFrame
		UIStroke.Transparency = (quintus.Stroke and 0) or 1

		UICorner.Parent = MobileBthFrame

		ImageLabel.Parent = MobileBthFrame
		ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ImageLabel.BackgroundTransparency = 1.000
		ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ImageLabel.BorderSizePixel = 0
		ImageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		ImageLabel.Size = UDim2.new(0.699999988, 0, 0.699999988, 0)
		ImageLabel.ZIndex = 89
		ImageLabel.Image = "rbxasset://textures/ui/dialog_tail@2x.png"
		ImageLabel.ScaleType = Enum.ScaleType.Fit]]

		quintus:CreateInput(
			GlobalWatermark.Frame,
			LPH_NO_VIRTUALIZE(function()
				Window:ToggleRender()

				--ImageLabel.Rotation = (Window.Status and 0) or 180
			end),
			true
		)
	end

	return Window
end

function quintus:Notification() return GlobalNotify end

return quintus
