-- Ironward visual themes.
-- Every widget color comes from the active theme, so the hub can follow the
-- standard Blizzard interface or match a third-party UI. The Blizzard theme
-- draws the real Dragonflight panel art (metal window border, rock background,
-- top highlight and recessed content panels). The other presets use painted
-- backdrops: tooltip chrome for Ironward, flat 1px frames for ElvUI and RealUI,
-- and the dialog chrome for GW2UI.

local _, IW = ...

local Theme = {}
IW.Theme = Theme

local function C(r, g, b, a)
	return { r, g, b, a or 1 }
end

-- Solid white texture: used for flat panels, rows and buttons.
Theme.flat = {
	bgFile = "Interface\\Buttons\\WHITE8X8",
	edgeFile = "Interface\\Buttons\\WHITE8X8",
	tile = false,
	tileSize = 8,
	edgeSize = 1,
	insets = { left = 1, right = 1, top = 1, bottom = 1 },
}

local tooltipBackdrop = {
	bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = true,
	tileSize = 16,
	edgeSize = 12,
	insets = { left = 3, right = 3, top = 3, bottom = 3 },
}

local dialogBackdrop = {
	bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
	edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
	tile = true,
	tileSize = 32,
	edgeSize = 32,
	insets = { left = 11, right = 11, top = 12, bottom = 11 },
}

-- Real Dragonflight art, taken from the Blizzard panel templates in
-- SharedUIPanelTemplates.xml: PortraitFrameTemplate is the outer window
-- (rock background, top streak highlight, metal border) and InsetFrameTemplate
-- is the recessed content panel used inside it. Both are applied through
-- Blizzard's own nine-slice layout so the corners and tiling match the UI.
local ROCK_BG = "Interface\\FrameGeneral\\UI-Background-Rock"
local MARBLE_BG = "Interface\\FrameGeneral\\UI-Background-Marble"
local TOP_STREAKS = "_UI-Frame-TopTileStreaks"

local artLayouts = {
	window = "PortraitFrameTemplate",
	panel = "InsetFrameTemplate",
}

Theme.order = { "blizzard", "ironward", "elvui", "realui", "gw2ui" }

Theme.themes = {
	blizzard = {
		name = "Blizzard (Dragonflight)",
		backdrop = tooltipBackdrop,
		colors = {
			panelBg = C(0.10, 0.10, 0.11, 0.97),
			panelBorder = C(0.78, 0.76, 0.70, 1),
			panelTitle = C(0.95, 0.82, 0.52, 1),
			accent = C(0.85, 0.68, 0.28, 1),
			title = C(0.96, 0.88, 0.66, 1),
			text = C(0.90, 0.88, 0.82, 1),
			textSoft = C(0.78, 0.76, 0.70, 1),
			muted = C(0.62, 0.60, 0.54, 1),
			dim = C(0.50, 0.48, 0.44, 1),
			gold = C(0.95, 0.78, 0.28, 1),
			red = C(0.95, 0.30, 0.24, 1),
			yellow = C(0.98, 0.78, 0.28, 1),
			ok = C(0.40, 0.90, 0.50, 1),
			buttonBg = C(0.11, 0.11, 0.12, 0.98),
			buttonBorder = C(0.36, 0.32, 0.25, 1),
			buttonHoverBg = C(0.18, 0.16, 0.12, 0.99),
			buttonHoverBorder = C(0.88, 0.72, 0.36, 1),
			selectedBg = C(0.18, 0.14, 0.08, 0.99),
			selectedBorder = C(0.90, 0.74, 0.38, 1),
			rowBg = C(0.08, 0.08, 0.09, 0.92),
			rowBorder = C(0.26, 0.24, 0.20, 1),
			rowSelectedBg = C(0.17, 0.14, 0.08, 0.97),
			rowSelectedBorder = C(0.90, 0.74, 0.38, 1),
			rowWarningBg = C(0.15, 0.11, 0.04, 0.97),
			rowWarningBorder = C(0.94, 0.62, 0.22, 1),
			hudBg = C(0.06, 0.06, 0.07, 0.94),
			hudBorder = C(0.84, 0.83, 0.78, 1),
			bannerBg = C(0.04, 0.04, 0.05, 0.95),
			bannerText = C(0.92, 0.88, 0.78, 1),
			toastBg = C(0.08, 0.08, 0.09, 0.97),
			toastBorder = C(0.92, 0.91, 0.86, 1),
			toastGlow = C(0.90, 0.70, 0.20, 0.08),
			toastGlowEmerald = C(0.20, 0.85, 0.40, 0.10),
			toastTitle = C(0.98, 0.84, 0.38, 1),
			barEarned = C(0.78, 0.60, 0.22, 1),
			barUnearned = C(0.32, 0.31, 0.28, 1),
			disabledText = C(0.42, 0.41, 0.38, 1),
		},
	},
	ironward = {
		name = "Ironward (Emerald)",
		backdrop = tooltipBackdrop,
		colors = {
			panelBg = C(0.025, 0.045, 0.03, 0.96),
			panelBorder = C(0.24, 0.46, 0.28, 1),
			panelTitle = C(0.62, 1, 0.72, 1),
			accent = C(0.30, 0.95, 0.52, 1),
			title = C(0.82, 1, 0.86, 1),
			text = C(0.82, 0.88, 0.82, 1),
			textSoft = C(0.72, 0.80, 0.72, 1),
			muted = C(0.58, 0.66, 0.58, 1),
			dim = C(0.50, 0.56, 0.50, 1),
			gold = C(0.88, 0.72, 0.30, 1),
			red = C(0.96, 0.30, 0.25, 1),
			yellow = C(0.95, 0.78, 0.22, 1),
			ok = C(0.30, 0.95, 0.52, 1),
			buttonBg = C(0.04, 0.10, 0.06, 0.96),
			buttonBorder = C(0.20, 0.42, 0.24, 1),
			buttonHoverBg = C(0.06, 0.16, 0.09, 0.98),
			buttonHoverBorder = C(0.42, 0.90, 0.52, 1),
			selectedBg = C(0.07, 0.20, 0.10, 0.98),
			selectedBorder = C(0.42, 0.95, 0.52, 1),
			rowBg = C(0.03, 0.06, 0.04, 0.9),
			rowBorder = C(0.12, 0.22, 0.14, 1),
			rowSelectedBg = C(0.05, 0.14, 0.08, 0.96),
			rowSelectedBorder = C(0.42, 0.95, 0.52, 1),
			rowWarningBg = C(0.12, 0.08, 0.03, 0.96),
			rowWarningBorder = C(0.95, 0.62, 0.22, 1),
			hudBg = C(0.02, 0.05, 0.03, 0.92),
			hudBorder = C(0.28, 0.70, 0.34, 1),
			bannerBg = C(0.02, 0.04, 0.02, 0.94),
			bannerText = C(0.72, 0.82, 0.72, 1),
			toastBg = C(0.06, 0.05, 0.02, 0.97),
			toastBorder = C(0.92, 0.72, 0.22, 1),
			toastGlow = C(0.90, 0.70, 0.20, 0.08),
			toastGlowEmerald = C(0.20, 0.85, 0.40, 0.10),
			toastTitle = C(0.98, 0.84, 0.38, 1),
			barEarned = C(0.30, 0.85, 0.42, 1),
			barUnearned = C(0.32, 0.48, 0.34, 1),
			disabledText = C(0.42, 0.48, 0.42, 1),
		},
	},
	elvui = {
		name = "ElvUI",
		backdrop = Theme.flat,
		colors = {
			panelBg = C(0.06, 0.06, 0.06, 0.96),
			panelBorder = C(0.32, 0.32, 0.32, 1),
			panelTitle = C(0.92, 0.92, 0.92, 1),
			accent = C(0.09, 0.68, 1.00, 1),
			title = C(0.95, 0.95, 0.95, 1),
			text = C(0.86, 0.86, 0.86, 1),
			textSoft = C(0.72, 0.72, 0.72, 1),
			muted = C(0.58, 0.58, 0.58, 1),
			dim = C(0.46, 0.46, 0.46, 1),
			gold = C(0.95, 0.78, 0.30, 1),
			red = C(0.90, 0.25, 0.20, 1),
			yellow = C(0.95, 0.75, 0.25, 1),
			ok = C(0.20, 0.85, 0.40, 1),
			buttonBg = C(0.09, 0.09, 0.09, 0.98),
			buttonBorder = C(0.25, 0.25, 0.25, 1),
			buttonHoverBg = C(0.14, 0.14, 0.14, 1),
			buttonHoverBorder = C(0.09, 0.68, 1.00, 1),
			selectedBg = C(0.04, 0.20, 0.30, 0.98),
			selectedBorder = C(0.09, 0.68, 1.00, 1),
			rowBg = C(0.075, 0.075, 0.075, 0.9),
			rowBorder = C(0.20, 0.20, 0.20, 1),
			rowSelectedBg = C(0.04, 0.16, 0.24, 0.96),
			rowSelectedBorder = C(0.09, 0.68, 1.00, 1),
			rowWarningBg = C(0.18, 0.12, 0.03, 0.96),
			rowWarningBorder = C(0.95, 0.62, 0.20, 1),
			hudBg = C(0.05, 0.05, 0.05, 0.94),
			hudBorder = C(0.32, 0.32, 0.32, 1),
			bannerBg = C(0.04, 0.04, 0.04, 0.95),
			bannerText = C(0.90, 0.90, 0.90, 1),
			toastBg = C(0.06, 0.06, 0.06, 0.97),
			toastBorder = C(0.09, 0.68, 1.00, 1),
			toastGlow = C(0.09, 0.55, 0.80, 0.10),
			toastGlowEmerald = C(0.20, 0.80, 0.40, 0.10),
			toastTitle = C(0.55, 0.85, 1.00, 1),
			barEarned = C(0.09, 0.60, 0.90, 1),
			barUnearned = C(0.30, 0.30, 0.30, 1),
			disabledText = C(0.40, 0.40, 0.40, 1),
		},
	},
	realui = {
		name = "RealUI",
		backdrop = Theme.flat,
		colors = {
			panelBg = C(0.045, 0.05, 0.065, 0.96),
			panelBorder = C(0.28, 0.32, 0.40, 1),
			panelTitle = C(0.62, 0.78, 0.95, 1),
			accent = C(0.48, 0.70, 0.95, 1),
			title = C(0.90, 0.94, 1.00, 1),
			text = C(0.82, 0.85, 0.90, 1),
			textSoft = C(0.70, 0.74, 0.80, 1),
			muted = C(0.55, 0.59, 0.66, 1),
			dim = C(0.44, 0.47, 0.53, 1),
			gold = C(0.90, 0.75, 0.35, 1),
			red = C(0.92, 0.30, 0.28, 1),
			yellow = C(0.92, 0.75, 0.30, 1),
			ok = C(0.35, 0.88, 0.55, 1),
			buttonBg = C(0.07, 0.08, 0.10, 0.98),
			buttonBorder = C(0.24, 0.28, 0.34, 1),
			buttonHoverBg = C(0.11, 0.13, 0.16, 1),
			buttonHoverBorder = C(0.55, 0.75, 0.98, 1),
			selectedBg = C(0.10, 0.15, 0.22, 0.98),
			selectedBorder = C(0.55, 0.75, 0.98, 1),
			rowBg = C(0.055, 0.06, 0.075, 0.9),
			rowBorder = C(0.18, 0.21, 0.26, 1),
			rowSelectedBg = C(0.10, 0.14, 0.20, 0.96),
			rowSelectedBorder = C(0.55, 0.75, 0.98, 1),
			rowWarningBg = C(0.16, 0.11, 0.04, 0.96),
			rowWarningBorder = C(0.92, 0.62, 0.25, 1),
			hudBg = C(0.04, 0.045, 0.06, 0.94),
			hudBorder = C(0.28, 0.32, 0.40, 1),
			bannerBg = C(0.03, 0.035, 0.05, 0.95),
			bannerText = C(0.82, 0.86, 0.92, 1),
			toastBg = C(0.06, 0.06, 0.08, 0.97),
			toastBorder = C(0.55, 0.75, 0.98, 1),
			toastGlow = C(0.40, 0.60, 0.90, 0.10),
			toastGlowEmerald = C(0.25, 0.80, 0.50, 0.10),
			toastTitle = C(0.70, 0.85, 1.00, 1),
			barEarned = C(0.40, 0.62, 0.92, 1),
			barUnearned = C(0.28, 0.30, 0.36, 1),
			disabledText = C(0.42, 0.44, 0.50, 1),
		},
	},
	gw2ui = {
		name = "GW2UI",
		backdrop = dialogBackdrop,
		colors = {
			panelBg = C(0.46, 0.38, 0.26, 0.98),
			panelBorder = C(0.78, 0.64, 0.38, 1),
			panelTitle = C(0.95, 0.84, 0.58, 1),
			accent = C(0.88, 0.70, 0.32, 1),
			title = C(0.96, 0.88, 0.68, 1),
			text = C(0.90, 0.84, 0.72, 1),
			textSoft = C(0.78, 0.72, 0.60, 1),
			muted = C(0.64, 0.59, 0.49, 1),
			dim = C(0.52, 0.48, 0.40, 1),
			gold = C(0.92, 0.74, 0.34, 1),
			red = C(0.92, 0.30, 0.22, 1),
			yellow = C(0.95, 0.76, 0.30, 1),
			ok = C(0.45, 0.85, 0.45, 1),
			buttonBg = C(0.12, 0.10, 0.07, 0.98),
			buttonBorder = C(0.42, 0.36, 0.26, 1),
			buttonHoverBg = C(0.20, 0.16, 0.10, 1),
			buttonHoverBorder = C(0.92, 0.76, 0.40, 1),
			selectedBg = C(0.24, 0.18, 0.10, 0.99),
			selectedBorder = C(0.92, 0.76, 0.40, 1),
			rowBg = C(0.12, 0.10, 0.07, 0.92),
			rowBorder = C(0.30, 0.26, 0.18, 1),
			rowSelectedBg = C(0.22, 0.17, 0.10, 0.97),
			rowSelectedBorder = C(0.92, 0.76, 0.40, 1),
			rowWarningBg = C(0.18, 0.12, 0.05, 0.97),
			rowWarningBorder = C(0.95, 0.64, 0.24, 1),
			hudBg = C(0.10, 0.09, 0.07, 0.95),
			hudBorder = C(0.78, 0.64, 0.38, 1),
			bannerBg = C(0.08, 0.07, 0.05, 0.95),
			bannerText = C(0.92, 0.86, 0.72, 1),
			toastBg = C(0.12, 0.09, 0.05, 0.97),
			toastBorder = C(0.92, 0.74, 0.36, 1),
			toastGlow = C(0.90, 0.70, 0.30, 0.10),
			toastGlowEmerald = C(0.25, 0.80, 0.45, 0.10),
			toastTitle = C(0.98, 0.86, 0.52, 1),
			barEarned = C(0.82, 0.64, 0.28, 1),
			barUnearned = C(0.34, 0.30, 0.24, 1),
			disabledText = C(0.46, 0.42, 0.36, 1),
		},
	},
}

-- Auto only matches an addon that is actually loaded. ElvUI, RealUI and GW2UI
-- are listed as optional dependencies so they load before Ironward.
function Theme:Detect()
	if type(_G.ElvUI) == "table" then
		return "elvui"
	end
	if type(_G.RealUI) == "table" then
		return "realui"
	end
	if type(_G.GW2UI) == "table" then
		return "gw2ui"
	end
	return "blizzard"
end

function Theme:Selected()
	local key = IW.db and IW.db.settings and IW.db.settings.theme
	if key == "auto" then
		return self:Detect()
	end
	if type(key) == "string" and self.themes[key] then
		return key
	end
	return "blizzard"
end

function Theme:Current()
	return self.themes[self:Selected()] or self.themes.blizzard
end

-- True when the selected theme should draw the real Blizzard frame art and the
-- client can do it. Older or stripped clients without NineSliceUtil fall back
-- to the painted backdrops below.
function Theme:UsesArt()
	if self:Selected() ~= "blizzard" then
		return false
	end
	return type(NineSliceUtil) == "table" and type(NineSliceUtil.ApplyLayout) == "function"
end

local function Fill(frame, file)
	local texture = frame.iwChromeFill
	if not texture then
		texture = frame:CreateTexture(nil, "BACKGROUND", nil, -6)
		frame.iwChromeFill = texture
	end
	texture:SetTexture(file)
	texture:SetHorizTile(true)
	texture:SetVertTile(true)
	texture:ClearAllPoints()
	return texture
end

-- Replaces the painted backdrop on a frame with Blizzard's own panel chrome.
-- "window" is the outer metal frame, "panel" the recessed content panel, and
-- "tooltip" keeps the painted tooltip backdrop (native tooltip art, used for
-- the floating HUD and toast). Returns true when the art was applied.
function Theme:ApplyChrome(frame, variant)
	if variant == "tooltip" or not self:UsesArt() then
		return false
	end
	local window = variant == "window"
	local layout = NineSliceUtil.GetLayout(window and artLayouts.window or artLayouts.panel)
	if not layout then
		return false
	end
	local ok = pcall(NineSliceUtil.ApplyLayout, frame, layout)
	if not ok then
		return false
	end
	frame:SetBackdrop(nil)
	local fill = Fill(frame, window and ROCK_BG or MARBLE_BG)
	if window then
		-- Blizzard insets the window background below the 21px title bar.
		fill:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -21)
		fill:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
		local streaks = frame.iwChromeStreaks
		if not streaks then
			streaks = frame:CreateTexture(nil, "BORDER")
			frame.iwChromeStreaks = streaks
		end
		streaks:SetAtlas(TOP_STREAKS, true)
		streaks:ClearAllPoints()
		streaks:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -21)
		streaks:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -21)
	else
		fill:SetAllPoints(frame)
	end
	return true
end

function Theme:Color(key)
	local colors = self:Current().colors
	return colors[key] or colors.text
end

function Theme:Label(key)
	if key == "auto" then
		return "Auto (" .. self.themes[self:Detect()].name .. ")"
	end
	local theme = self.themes[key]
	return theme and theme.name or self.themes.blizzard.name
end

function Theme:Options()
	local options = { { key = "auto", label = self:Label("auto") } }
	for _, key in ipairs(self.order) do
		options[#options + 1] = { key = key, label = self.themes[key].name }
	end
	return options
end

function Theme:Set(key)
	if key ~= "auto" and not self.themes[key] then
		key = "blizzard"
	end
	if IW.db and IW.db.settings then
		IW.db.settings.theme = key
	end
end
