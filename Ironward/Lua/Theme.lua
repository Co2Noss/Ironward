-- Ironward visual themes.
-- Every widget color comes from the active theme, so the hub can use Ironward's
-- forged-iron + emerald art pack, follow the standard Blizzard Dragonflight
-- interface, or match a third-party UI (ElvUI, RealUI, EllesmereUI, GW2UI).

local _, IW = ...

local Theme = {}
IW.Theme = Theme

local UI_MEDIA = "Interface\\AddOns\\Ironward\\Media\\UI\\"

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

-- Custom forged-iron + emerald backdrops for the default Ironward theme.
Theme.ironwardBackdrops = {
	window = {
		bgFile = UI_MEDIA .. "window_bg.tga",
		edgeFile = UI_MEDIA .. "window_border.tga",
		tile = true,
		tileSize = 256,
		edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	},
	panel = {
		bgFile = UI_MEDIA .. "panel_bg.tga",
		edgeFile = UI_MEDIA .. "panel_border.tga",
		tile = true,
		tileSize = 128,
		edgeSize = 12,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	},
	hud = {
		bgFile = UI_MEDIA .. "panel_bg.tga",
		edgeFile = UI_MEDIA .. "hud_border.tga",
		tile = true,
		tileSize = 128,
		edgeSize = 12,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	},
	toast = {
		bgFile = UI_MEDIA .. "panel_bg.tga",
		edgeFile = UI_MEDIA .. "toast_border.tga",
		tile = true,
		tileSize = 128,
		edgeSize = 14,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	},
	banner = {
		bgFile = UI_MEDIA .. "panel_bg.tga",
		edgeFile = UI_MEDIA .. "panel_border.tga",
		tile = true,
		tileSize = 128,
		edgeSize = 12,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	},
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

-- Plain inset border: thin left and right tiles (not the scroll-frame groove
-- variant). Using the real right-side atlases avoids the stretched seam that
-- mirrored left-edge pieces left on the right of every panel.
Theme.panelLayout = {
	TopLeftCorner = { layer = "BORDER", subLevel = -5, atlas = "UI-Frame-InnerTopLeft" },
	TopRightCorner = { layer = "BORDER", subLevel = -5, atlas = "UI-Frame-InnerTopRight" },
	BottomLeftCorner = { layer = "BORDER", subLevel = -5, atlas = "UI-Frame-InnerBotLeftCorner", x = 0, y = -1 },
	BottomRightCorner = { layer = "BORDER", subLevel = -5, atlas = "UI-Frame-InnerBotRight", x = 0, y = -1 },
	TopEdge = { layer = "BORDER", subLevel = -5, atlas = "_UI-Frame-InnerTopTile" },
	BottomEdge = { layer = "BORDER", subLevel = -5, atlas = "_UI-Frame-InnerBotTile" },
	LeftEdge = { layer = "BORDER", subLevel = -5, atlas = "!UI-Frame-InnerLeftTile" },
	RightEdge = { layer = "BORDER", subLevel = -5, atlas = "!UI-Frame-InnerRightTile" },
}

Theme.order = { "ironward", "blizzard", "elvui", "realui", "gw2ui", "ellesmereui" }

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
			info = C(0.43, 0.78, 1.00, 1),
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
			toastTitle = C(0.98, 0.84, 0.38, 1),
			barEarned = C(0.78, 0.60, 0.22, 1),
			barUnearned = C(0.32, 0.31, 0.28, 1),
			disabledText = C(0.42, 0.41, 0.38, 1),
		},
	},
	-- Charcoal + emerald: matches the site mockups (tools/render_site_shots.py).
	ironward = {
		name = "Ironward (Emerald)",
		backdrop = Theme.flat,
		colors = {
			panelBg = C(0.075, 0.102, 0.122, 0.98),
			panelBorder = C(0.133, 0.188, 0.227, 1),
			panelTitle = C(0.576, 0.639, 0.678, 1),
			accent = C(0.180, 0.812, 0.416, 1),
			title = C(0.902, 0.925, 0.937, 1),
			text = C(0.902, 0.925, 0.937, 1),
			textSoft = C(0.70, 0.76, 0.80, 1),
			muted = C(0.576, 0.639, 0.678, 1),
			dim = C(0.42, 0.48, 0.52, 1),
			gold = C(0.902, 0.749, 0.435, 1),
			red = C(1.00, 0.353, 0.322, 1),
			yellow = C(1.00, 0.824, 0.290, 1),
			ok = C(0.306, 0.949, 0.518, 1),
			info = C(0.55, 0.90, 1.00, 1),
			buttonBg = C(0.047, 0.071, 0.086, 0.98),
			buttonBorder = C(0.133, 0.188, 0.227, 1),
			buttonHoverBg = C(0.086, 0.118, 0.141, 0.99),
			buttonHoverBorder = C(0.180, 0.812, 0.416, 1),
			selectedBg = C(0.086, 0.118, 0.141, 0.99),
			selectedBorder = C(0.180, 0.812, 0.416, 1),
			rowBg = C(0.059, 0.082, 0.098, 0.96),
			rowBorder = C(0.133, 0.188, 0.227, 1),
			rowSelectedBg = C(0.07, 0.14, 0.10, 0.98),
			rowSelectedBorder = C(0.180, 0.812, 0.416, 1),
			rowWarningBg = C(0.14, 0.10, 0.04, 0.97),
			rowWarningBorder = C(1.00, 0.824, 0.290, 1),
			hudBg = C(0.075, 0.102, 0.122, 0.96),
			hudBorder = C(0.180, 0.812, 0.416, 1),
			bannerBg = C(0.039, 0.051, 0.063, 0.95),
			bannerText = C(0.70, 0.76, 0.80, 1),
			toastBg = C(0.075, 0.102, 0.122, 0.98),
			toastBorder = C(0.902, 0.749, 0.435, 1),
			toastGlow = C(0.90, 0.70, 0.20, 0.08),
			toastTitle = C(0.902, 0.749, 0.435, 1),
			barEarned = C(0.180, 0.812, 0.416, 1),
			barUnearned = C(0.902, 0.749, 0.435, 1),
			disabledText = C(0.42, 0.48, 0.52, 1),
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
			info = C(0.45, 0.82, 1.00, 1),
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
			info = C(0.55, 0.75, 0.98, 1),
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
			toastTitle = C(0.70, 0.85, 1.00, 1),
			barEarned = C(0.40, 0.62, 0.92, 1),
			barUnearned = C(0.28, 0.30, 0.36, 1),
			disabledText = C(0.42, 0.44, 0.50, 1),
		},
	},
	gw2ui = {
		name = "GW2UI",
		-- Flat 1px frames: DialogBox-Border left vertical rib artifacts on
		-- BackdropTemplate after Blizzard nine-slice chrome, and does not match
		-- GW2UI's own flat gold-on-brown look.
		backdrop = Theme.flat,
		colors = {
			panelBg = C(0.10, 0.09, 0.07, 0.97),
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
			info = C(0.70, 0.88, 1.00, 1),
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
			toastTitle = C(0.98, 0.86, 0.52, 1),
			barEarned = C(0.82, 0.64, 0.28, 1),
			barUnearned = C(0.34, 0.30, 0.24, 1),
			disabledText = C(0.46, 0.42, 0.36, 1),
		},
	},
	ellesmereui = {
		name = "EllesmereUI",
		-- EllesmereUI is the warm near-black, 1px-border style: teal accent on
		-- a dark brown-black panel, with bronze as its secondary highlight.
		backdrop = Theme.flat,
		colors = {
			panelBg = C(0.063, 0.051, 0.039, 0.97),
			panelBorder = C(0.22, 0.22, 0.21, 1),
			panelTitle = C(0.88, 0.88, 0.86, 1),
			accent = C(0.047, 0.824, 0.616, 1),
			title = C(0.95, 0.95, 0.93, 1),
			text = C(0.80, 0.80, 0.78, 1),
			textSoft = C(0.68, 0.68, 0.66, 1),
			muted = C(0.55, 0.55, 0.53, 1),
			dim = C(0.43, 0.43, 0.41, 1),
			gold = C(0.86, 0.66, 0.50, 1),
			red = C(0.94, 0.32, 0.28, 1),
			yellow = C(0.94, 0.73, 0.36, 1),
			ok = C(0.047, 0.824, 0.616, 1),
			info = C(0.55, 0.85, 0.95, 1),
			buttonBg = C(0.075, 0.063, 0.051, 0.98),
			buttonBorder = C(0.20, 0.20, 0.19, 1),
			buttonHoverBg = C(0.11, 0.10, 0.08, 1),
			buttonHoverBorder = C(0.047, 0.824, 0.616, 1),
			selectedBg = C(0.03, 0.16, 0.13, 0.98),
			selectedBorder = C(0.047, 0.824, 0.616, 1),
			rowBg = C(0.055, 0.047, 0.039, 0.9),
			rowBorder = C(0.16, 0.16, 0.15, 1),
			rowSelectedBg = C(0.03, 0.14, 0.11, 0.97),
			rowSelectedBorder = C(0.047, 0.824, 0.616, 1),
			rowWarningBg = C(0.14, 0.10, 0.05, 0.97),
			rowWarningBorder = C(0.94, 0.66, 0.36, 1),
			hudBg = C(0.055, 0.047, 0.039, 0.94),
			hudBorder = C(0.24, 0.24, 0.22, 1),
			bannerBg = C(0.035, 0.03, 0.025, 0.95),
			bannerText = C(0.88, 0.88, 0.86, 1),
			toastBg = C(0.063, 0.051, 0.039, 0.97),
			toastBorder = C(0.047, 0.824, 0.616, 1),
			toastGlow = C(0.047, 0.824, 0.616, 0.10),
			toastTitle = C(0.047, 0.824, 0.616, 1),
			barEarned = C(0.047, 0.824, 0.616, 1),
			barUnearned = C(0.26, 0.26, 0.24, 1),
			disabledText = C(0.40, 0.40, 0.38, 1),
		},
	},
}

-- Auto only matches an addon that is actually loaded. EllesmereUI, ElvUI,
-- RealUI and GW2UI are listed as optional dependencies so they load before
-- Ironward.
function Theme:Detect()
	if type(_G["EllesmereUI"]) == "table" then
		return "ellesmereui"
	end
	if type(_G["ElvUI"]) == "table" then
		return "elvui"
	end
	if type(_G["RealUI"]) == "table" then
		return "realui"
	end
	if type(_G["GW2UI"]) == "table" then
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
	return "ironward"
end

function Theme:Current()
	return self.themes[self:Selected()] or self.themes.ironward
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

-- True when the selected theme uses Ironward's custom Media/UI/*.tga art pack.
function Theme:UsesCustomArt()
	return self:Selected() == "ironward"
end

local function Fill(frame, file)
	local texture = frame.iwChromeFill
	if not texture then
		texture = frame:CreateTexture(nil, "BACKGROUND", nil, -6)
		frame.iwChromeFill = texture
	end
	-- Tile the rock/marble fill. SetTexCoord(0,1,0,1) undoes HorizTile and
	-- stretches the texture into horizontal streaks on wide inset panels.
	local tiled = false
	if texture.SetTexture then
		tiled = pcall(texture.SetTexture, texture, file, "REPEAT", "REPEAT")
	end
	if not tiled then
		texture:SetTexture(file)
		if texture.SetHorizTile then
			texture:SetHorizTile(true)
		end
		if texture.SetVertTile then
			texture:SetVertTile(true)
		end
	end
	texture:ClearAllPoints()
	texture:Show()
	return texture
end

local NINE_SLICE_PIECES = {
	"TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner",
	"TopEdge", "BottomEdge", "LeftEdge", "RightEdge", "Center",
}

-- BackdropTemplate and NineSliceUtil share the same piece names (Center,
-- TopLeftCorner, ...). Never Hide those permanently: a later SetBackdrop would
-- leave the frame invisible. Only Ironward-owned fill/streak textures are
-- hidden here; atlases from ApplyLayout are stripped so painted themes do not
-- keep Blizzard edge tiles (vertical ribs on top/bottom borders).
function Theme:ClearChrome(frame)
	if frame.iwChromeFill then
		frame.iwChromeFill:Hide()
	end
	if frame.iwChromeStreaks then
		frame.iwChromeStreaks:Hide()
	end
	if frame.iwHeaderBar then
		frame.iwHeaderBar:Hide()
	end
end

function Theme:StripNineSlice(frame)
	if not frame then
		return
	end
	for index = 1, #NINE_SLICE_PIECES do
		local piece = frame[NINE_SLICE_PIECES[index]]
		if piece then
			-- Atlas leftovers survive SetBackdrop and draw as smeared tiles on
			-- GW2UI / ElvUI / RealUI / Ironward. Clear both atlas and texture;
			-- SetBackdrop will reassign the edgeFile afterward.
			if piece.SetAtlas then
				pcall(piece.SetAtlas, piece, "")
			end
			if piece.SetTexture then
				piece:SetTexture(nil)
			end
		end
	end
end

-- Applies either Ironward's custom forged-iron Media/UI/*.tga backdrops or
-- Blizzard's Dragonflight nine-slice chrome. Returns true when chrome was
-- applied; false lets StyleBackdrop install a flat/painted preset backdrop.
function Theme:ApplyChrome(frame, variant)
	if self:UsesCustomArt() then
		local backdrop = self.ironwardBackdrops[variant] or self.ironwardBackdrops.panel
		self:ClearChrome(frame)
		self:StripNineSlice(frame)
		if frame.ClearBackdrop then
			frame:ClearBackdrop()
		elseif frame.SetBackdrop then
			frame:SetBackdrop(nil)
		end
		frame:SetBackdrop(backdrop)
		frame:SetBackdropColor(1, 1, 1, variant == "hud" and 0.96 or 0.98)
		frame:SetBackdropBorderColor(1, 1, 1, 1)
		for index = 1, #NINE_SLICE_PIECES do
			local piece = frame[NINE_SLICE_PIECES[index]]
			if piece and piece.GetTexture and piece:GetTexture() and piece.Show then
				piece:Show()
			end
		end
		if variant == "window" then
			local header = frame.iwHeaderBar
			if not header then
				header = frame:CreateTexture(nil, "ARTWORK", nil, -1)
				frame.iwHeaderBar = header
			end
			header:SetTexture(UI_MEDIA .. "header_bar.tga")
			header:ClearAllPoints()
			header:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -6)
			header:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -6)
			header:SetHeight(68)
			header:Show()
		end
		return true
	end
	if variant == "tooltip" or variant == "hud" or variant == "banner" or not self:UsesArt() then
		return false
	end
	local window = variant == "window"
	-- Outer window keeps Blizzard's PortraitFrameTemplate. Inset panels use our
	-- border-only layout: stock InsetFrameTemplate's Center stretches marble
	-- into horizontal streaks on wide panels.
	local layout
	if window then
		layout = NineSliceUtil.GetLayout(artLayouts.window)
	else
		layout = self.panelLayout or NineSliceUtil.GetLayout(artLayouts.panel)
	end
	if not layout then
		return false
	end
	-- Clear the painted backdrop BEFORE applying atlas layout. SetBackdrop(nil)
	-- runs ClearBackdrop, which SetTexture(nil)s the shared pieces; doing that
	-- after ApplyLayout wiped the Blizzard art on the first theme swap.
	self:ClearChrome(frame)
	if frame.ClearBackdrop then
		frame:ClearBackdrop()
	else
		frame:SetBackdrop(nil)
	end
	local ok = pcall(NineSliceUtil.ApplyLayout, frame, layout)
	if not ok then
		if window then
			return false
		end
		ok = pcall(NineSliceUtil.ApplyLayout, frame, NineSliceUtil.GetLayout(artLayouts.panel) or self.panelLayout)
		if not ok then
			return false
		end
	end
	if NineSliceUtil.ShowLayout then
		pcall(NineSliceUtil.ShowLayout, frame)
	end
	-- Stock layouts can still leave a Center piece that paints over our tiled
	-- fill and reintroduces the smear. Hide it for inset panels only.
	if not window and frame.Center then
		if frame.Center.SetTexture then
			frame.Center:SetTexture(nil)
		end
		frame.Center:Hide()
	end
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
		streaks:Show()
	else
		-- Keep marble inside the 3px inset border so the right edge never
		-- shows a stretched strip under the tile.
		fill:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -3)
		fill:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
	end
	return true
end

-- Styles a BackdropTemplate button or tab ("small", "accent", "tab") so custom
-- forged-iron textures appear on the Ironward theme and cleanly swap back to
-- flat themed backdrops on Blizzard / ElvUI / RealUI / GW2UI / EllesmereUI.
function Theme:StyleButton(btn, kind, selected, hovering)
	if not btn then
		return
	end
	kind = kind or btn.iwButtonKind or (btn.iwAccent and "accent") or "small"
	btn.iwButtonKind = kind
	if selected == nil then
		selected = btn.iwSelected and true or false
	end
	if hovering == nil then
		hovering = btn.iwHovering and true or false
	end
	local disabled = btn.IsEnabled and not btn:IsEnabled()
	local function col(key)
		local c = self:Color(key)
		return c[1], c[2], c[3], c[4]
	end
	if self:UsesCustomArt() then
		local tex = btn.iwBtnTex
		if not tex then
			tex = btn:CreateTexture(nil, "ARTWORK", nil, -2)
			tex:SetAllPoints(btn)
			btn.iwBtnTex = tex
		end
		if btn.SetBackdropColor then
			btn:SetBackdropColor(0, 0, 0, 0)
		end
		if btn.SetBackdropBorderColor then
			btn:SetBackdropBorderColor(0, 0, 0, 0)
		end
		if disabled then
			tex:SetTexture(UI_MEDIA .. "button_normal.tga")
			tex:SetVertexColor(0.55, 0.55, 0.55, 0.85)
			if btn.label then
				btn.label:SetTextColor(col("disabledText"))
			end
		elseif kind == "tab" then
			if selected then
				tex:SetTexture(UI_MEDIA .. "tab_active.tga")
				tex:SetVertexColor(1, 1, 1, 1)
				if btn.label then
					btn.label:SetTextColor(col("title"))
				end
			elseif hovering then
				tex:SetTexture(UI_MEDIA .. "tab_inactive.tga")
				tex:SetVertexColor(1, 1, 1, 1)
				if btn.label then
					btn.label:SetTextColor(col("text"))
				end
			else
				tex:SetTexture(UI_MEDIA .. "tab_inactive.tga")
				tex:SetVertexColor(0.88, 0.88, 0.88, 1)
				if btn.label then
					btn.label:SetTextColor(col("textSoft"))
				end
			end
		elseif kind == "accent" then
			tex:SetTexture(UI_MEDIA .. "button_accent.tga")
			if hovering then
				tex:SetVertexColor(1, 1, 1, 1)
			else
				tex:SetVertexColor(0.92, 0.92, 0.92, 1)
			end
			if btn.label then
				btn.label:SetTextColor(col("title"))
			end
		else
			if selected then
				tex:SetTexture(UI_MEDIA .. "button_hover.tga")
				tex:SetVertexColor(1, 1, 1, 1)
				if btn.label then
					btn.label:SetTextColor(col("title"))
				end
			elseif hovering then
				tex:SetTexture(UI_MEDIA .. "button_hover.tga")
				tex:SetVertexColor(1, 1, 1, 1)
				if btn.label then
					btn.label:SetTextColor(col("text"))
				end
			else
				tex:SetTexture(UI_MEDIA .. "button_normal.tga")
				tex:SetVertexColor(1, 1, 1, 1)
				if btn.label then
					btn.label:SetTextColor(col("textSoft"))
				end
			end
		end
		tex:Show()
		return
	end
	if btn.iwBtnTex then
		btn.iwBtnTex:Hide()
	end
	if disabled then
		btn:SetBackdropBorderColor(col("dim"))
		btn:SetBackdropColor(col("buttonBg"))
		if btn.label then
			btn.label:SetTextColor(col("dim"))
		end
	elseif kind == "accent" then
		btn:SetBackdropBorderColor(col("gold"))
		if hovering then
			btn:SetBackdropColor(0.18, 0.14, 0.06, 0.99)
		else
			btn:SetBackdropColor(0.14, 0.11, 0.055, 0.98)
		end
		if btn.label then
			btn.label:SetTextColor(col("gold"))
		end
	elseif selected then
		btn:SetBackdropBorderColor(col("selectedBorder"))
		btn:SetBackdropColor(col("selectedBg"))
		if btn.label then
			btn.label:SetTextColor(col("title"))
		end
	elseif hovering then
		btn:SetBackdropBorderColor(col("buttonHoverBorder"))
		btn:SetBackdropColor(col("buttonHoverBg"))
		if btn.label then
			btn.label:SetTextColor(col("text"))
		end
	else
		btn:SetBackdropBorderColor(col("buttonBorder"))
		btn:SetBackdropColor(col("buttonBg"))
		if btn.label then
			btn.label:SetTextColor(col("textSoft"))
		end
	end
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
	return theme and theme.name or self.themes.ironward.name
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
		key = "ironward"
	end
	local changed = not IW.db or not IW.db.settings or IW.db.settings.theme ~= key
	if IW.db and IW.db.settings then
		IW.db.settings.theme = key
	end
	-- Restyle the open hub, HUD, banner and toast in place. There is no need for
	-- a /reload: every widget either re-registers its chrome or is recolored by
	-- UI:ApplyTheme, and the tab refresh functions restore dynamic colors.
	if changed and IW.UI and IW.UI.ApplyTheme and IW.UI.frame then
		IW.UI:ApplyTheme()
	end
end
