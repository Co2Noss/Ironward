-- Ironward UI.
-- The floating status dashboard stays on screen with challenge, level, traffic-
-- light status and active warnings. The main frame is the six-tab control hub,
-- built with native BackdropTemplate widgets. No Ace3 or other external library
-- is used.

local _, IW = ...

local UI = {}
IW.UI = UI

-- Widgets registered here are restyled in place when the theme changes. Fonts
-- match their current RGB against the old palette; solid-colour textures store
-- a palette key; frames remember their backdrop role.
UI.themeFonts = {}
UI.themeTextures = {}
UI.themeFrames = {}

local MAIN_WIDTH, MAIN_HEIGHT = 980, 720
-- Theme colors are looked up by name so the hub, HUD, banner and toast all
-- follow the palette selected in Rules & Settings.
local function T(key)
	local color = IW.Theme:Color(key)
	return color[1], color[2], color[3], color[4]
end

local function ThemedTexture(texture, key)
	texture.iwThemeKey = key
	UI.themeTextures[#UI.themeTextures + 1] = texture
	return texture
end

-- Fonts tagged with a palette key restyle on theme swap (MatchThemeColor cannot
-- rematch hardcoded hex or GameFont template greys).
local function ThemedFont(font, key)
	font.iwThemeKey = key
	font:SetTextColor(T(key))
	return font
end

local function Media(file)
	return IW.media .. file
end

local function StyleBackdrop(frame)
	local spec = frame and frame.iwBackdrop
	if not spec then
		return
	end
	-- ApplyChrome handles its own clear and re-show; only painted themes need
	-- the explicit clear before the backdrop is installed.
	if not spec.flat and IW.Theme:ApplyChrome(frame, spec.variant) then
		return
	end
	IW.Theme:ClearChrome(frame)
	-- Drop Blizzard atlas tiles left by PortraitFrame / inset layouts. Those
	-- survive a normal SetBackdrop and show up as vertical ribs on GW2UI and
	-- other painted themes.
	IW.Theme:StripNineSlice(frame)
	local theme = IW.Theme:Current()
	local backdrop = spec.flat and IW.Theme.flat or theme.backdrop
	-- Force a fresh apply even when the table reference matches the previous
	-- theme (HasBackdropInfo early-outs on identity). Clear first so the
	-- shared nine-slice pieces pick up the new edge/bg files.
	if frame.ClearBackdrop then
		frame:ClearBackdrop()
	elseif frame.SetBackdrop then
		frame:SetBackdrop(nil)
	end
	frame:SetBackdrop(backdrop)
	frame:SetBackdropColor(T(spec.bgKey))
	frame:SetBackdropBorderColor(T(spec.borderKey))
	-- Ensure BackdropTemplate pieces are visible after leaving Blizzard art.
	-- They share names with NineSlice; an older ClearChrome path could leave
	-- them hidden while SetBackdrop only swapped textures.
	local pieces = {
		"TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner",
		"TopEdge", "BottomEdge", "LeftEdge", "RightEdge", "Center",
	}
	for index = 1, #pieces do
		local piece = frame[pieces[index]]
		if piece and piece.GetTexture and piece:GetTexture() and piece.Show then
			piece:Show()
		end
	end
end

local function AddBackdrop(frame, flat, variant, bgKey, borderKey)
	frame.iwBackdrop = {
		flat = flat,
		variant = variant,
		bgKey = bgKey or (flat and "rowBg" or "panelBg"),
		borderKey = borderKey or (flat and "rowBorder" or "panelBorder"),
	}
	UI.themeFrames[#UI.themeFrames + 1] = frame
	StyleBackdrop(frame)
end

local function MakeFont(parent, template, text)
	local font = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
	font:SetText(text or "")
	font:SetJustifyH("LEFT")
	UI.themeFonts[#UI.themeFonts + 1] = font
	return font
end

local function TextHeight(font, fallback)
	if font and font.GetStringHeight then
		local ok, height = pcall(font.GetStringHeight, font)
		if ok and type(height) == "number" and height > 0 then
			return height
		end
	end
	return math.max(1, fallback or 1)
end

local function MakePanel(parent, x, y, width, height)
	local panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
	panel:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
	panel:SetSize(width, height)
	AddBackdrop(panel, nil, "panel")
	return panel
end

local function MakePanelTitle(parent, text, x, y)
	local title = MakeFont(parent, "GameFontNormal", text)
	-- A little padding so the title clears the inset border of the panel art.
	title:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 16, y or -14)
	title:SetTextColor(T("panelTitle"))
	return title
end

local function MakeButton(parent, text, width, height, onClick)
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	button:SetSize(width or 110, height or 24)
	button:SetText(text or "")
	if onClick then
		button:SetScript("OnClick", onClick)
	end
	return button
end

local function StyleSmallButton(button, selected, hovering)
	if selected then
		button:SetBackdropBorderColor(T("selectedBorder"))
		button:SetBackdropColor(T("selectedBg"))
		if button.label then
			button.label:SetTextColor(T("title"))
		end
	elseif hovering then
		button:SetBackdropBorderColor(T("buttonHoverBorder"))
		button:SetBackdropColor(T("buttonHoverBg"))
		if button.label then
			button.label:SetTextColor(T("text"))
		end
	else
		button:SetBackdropBorderColor(T("buttonBorder"))
		button:SetBackdropColor(T("buttonBg"))
		if button.label then
			button.label:SetTextColor(T("textSoft"))
		end
	end
end

local function SetSmallButtonSelected(button, selected)
	if not button then
		return
	end
	button.iwSelected = selected and true or false
	StyleSmallButton(button, button.iwSelected, false)
end

local function MakeSmallButton(parent, text, width, height, onClick)
	local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
	button:SetSize(width or 100, height or 24)
	AddBackdrop(button, true, nil, "buttonBg", "buttonBorder")
	local label = MakeFont(button, "GameFontHighlightSmall", text or "")
	label:SetPoint("CENTER")
	button.label = label
	button.iwSelected = false
	if onClick then
		button:SetScript("OnClick", onClick)
	end
	button:SetScript("OnEnter", function(self)
		StyleSmallButton(self, self.iwSelected, true)
	end)
	button:SetScript("OnLeave", function(self)
		StyleSmallButton(self, self.iwSelected, false)
	end)
	StyleSmallButton(button, false, false)
	return button
end

-- Gold-accent CTA matching the site mockups (Lock challenge, WoW Challenges).
local function StyleAccentButton(button, hovering)
	if not button then
		return
	end
	button:SetBackdropBorderColor(T("gold"))
	if hovering then
		button:SetBackdropColor(0.18, 0.14, 0.06, 0.99)
	else
		button:SetBackdropColor(0.14, 0.11, 0.055, 0.98)
	end
	if button.label then
		button.label:SetTextColor(T("gold"))
	end
end

local function MakeAccentButton(parent, text, width, height, onClick)
	local button = MakeSmallButton(parent, text, width, height, onClick)
	button.iwAccent = true
	button:SetScript("OnEnter", function(self)
		StyleAccentButton(self, true)
	end)
	button:SetScript("OnLeave", function(self)
		StyleAccentButton(self, false)
	end)
	StyleAccentButton(button, false)
	return button
end

local function MakeTabButton(parent, text, width, height, onClick)
	local button = MakeSmallButton(parent, text, width, height, onClick)
	button:SetSize(width or 150, height or 30)
	return button
end

local function CreateCheck(parent, text, x, y, setter, labelWidth)
	-- Retail uses UICheckButtonTemplate. UICheckBoxTemplate is not a real
	-- template and throws "Couldn't find inherited node".
	local check
	local ok, frame = pcall(CreateFrame, "CheckButton", nil, parent, "UICheckButtonTemplate")
	if ok then
		check = frame
	else
		check = CreateFrame("CheckButton", nil, parent, "BackdropTemplate")
		AddBackdrop(check, true, nil, "buttonBg", "buttonBorder")
		local tick = check:CreateTexture(nil, "OVERLAY")
		tick:SetSize(12, 12)
		tick:SetPoint("CENTER")
		tick:SetColorTexture(0.30, 0.95, 0.52, 1)
		tick:Hide()
		check.iwTick = tick
		local normal = check:CreateTexture(nil, "BACKGROUND")
		normal:SetAllPoints()
		normal:SetColorTexture(0.08, 0.08, 0.08, 0.9)
		check:SetNormalTexture(normal)
	end
	check:SetSize(24, 24)
	check:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 0, y or 0)
	check:SetScript("OnClick", function(self)
		local checked = self:GetChecked() and true or false
		if self.iwTick then
			if checked then
				self.iwTick:Show()
			else
				self.iwTick:Hide()
			end
		end
		if setter then
			setter(checked)
		end
	end)
	-- Size the clickable label to the text (capped) so dense rows cannot steal
	-- clicks from the checkbox to their right.
	local labelButton = CreateFrame("Button", nil, check)
	labelButton:SetPoint("LEFT", check, "RIGHT", 4, 0)
	local label = MakeFont(labelButton, "GameFontHighlight", text or "")
	label:SetPoint("LEFT", 0, 0)
	label:SetJustifyH("LEFT")
	local width = tonumber(labelWidth)
	if not width or width <= 0 then
		width = math.min(160, math.max(48, (label:GetStringWidth() or 80) + 8))
	end
	label:SetWidth(width)
	labelButton:SetSize(width, 20)
	labelButton:SetScript("OnClick", function()
		check:Click()
	end)
	check.labelButton = labelButton
	check.label = label
	return check
end

local function SetCheckEnabled(check, enabled)
	if not check then
		return
	end
	if enabled then
		if check.Enable then
			check:Enable()
		end
		if check.label then
			check.label:SetTextColor(T("text"))
		end
	else
		if check.Disable then
			check:Disable()
		end
		if check.label then
			check.label:SetTextColor(T("disabledText"))
		end
	end
end

local SCROLL_BAR = 20

local function CreateScroll(parent, x, y, width, height)
	-- UIPanelScrollFrameTemplate parks its bar on TOPRIGHT outside the frame.
	-- Shrink the scroll surface so that bar lands inside the caller's width.
	local inner = math.max(40, (width or 100) - SCROLL_BAR - 2)
	local scroll = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
	scroll:SetSize(inner, height)
	local content = CreateFrame("Frame", nil, scroll)
	content:SetSize(math.max(20, inner - 6), 1)
	scroll:SetScrollChild(content)
	local bar = scroll.ScrollBar
	if bar then
		bar:ClearAllPoints()
		bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 2, -16)
		bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 2, 16)
	end
	scroll:EnableMouse(true)
	scroll:EnableMouseWheel(true)
	scroll:SetScript("OnMouseWheel", function(self, delta)
		local scrollBar = self.ScrollBar
		if not scrollBar then
			return
		end
		local minValue, maxValue = scrollBar:GetMinMaxValues()
		local step = 40
		scrollBar:SetValue(math.min(maxValue, math.max(minValue, scrollBar:GetValue() - delta * step)))
	end)
	return scroll, content
end

local function ItemDisplay(info)
	if not info or not info.id then
		return tostring(info and info.name or "Unknown item")
	end
	local r, g, b = IW:QualityColor(info.quality)
	local hex = string.format("%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
	local link = info.link
	if type(link) == "string" and link:find("|H", 1, true) then
		link = link:match("|H(item:[^|]+)|h") or nil
	end
	if type(link) ~= "string" or not link:find("item:", 1, true) then
		link = "item:" .. tostring(info.id) .. "::::::::"
	end
	return string.format("|cff%s|H%s|h[%s]|h|r", hex, link, tostring(info.name or ("Item " .. info.id)))
end

function UI:StatusColor(status)
	if status == "red" then
		return IW.Theme:Color("red")
	elseif status == "warning" then
		return IW.Theme:Color("yellow")
	end
	return IW.Theme:Color("ok")
end

function UI:Create()
	if self.frame then
		return self.frame
	end
	self.appliedTheme = IW.Theme:Selected()
	local frame = CreateFrame("Frame", "IronwardFrame", UIParent, "BackdropTemplate")
	frame:SetSize(MAIN_WIDTH, MAIN_HEIGHT)
	frame:SetFrameStrata("DIALOG")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local point, _, relativePoint, x, y = self:GetPoint(1)
		if point and relativePoint then
			IW.db.mainPoint = { point, relativePoint, x or 0, y or 0 }
		end
	end)
	frame:SetScript("OnShow", function()
		UI:Refresh()
	end)
	AddBackdrop(frame, nil, "window")
	self.frame = frame

	-- Keep the accent stripe around even in the Blizzard theme so switching
	-- back to a painted preset can reveal it without rebuilding the frame.
	local art = IW.Theme:UsesArt()
	local accent = ThemedTexture(frame:CreateTexture(nil, "ARTWORK"), "accent")
	accent:SetPoint("TOPLEFT", 7, -7)
	accent:SetPoint("BOTTOMLEFT", 7, 7)
	accent:SetWidth(4)
	accent:SetColorTexture(T("accent"))
	if art then
		accent:Hide()
	end
	self.accent = accent

	local logo = frame:CreateTexture(nil, "ARTWORK", nil, 2)
	-- Built-in rulesets use circular badges in Media\Logos; Custom falls back to
	-- the brand mark. Mask keeps the Custom square logo inside the metal ring.
	logo:SetTexture(IW:ProfileLogo())
	if logo.SetMask then
		pcall(logo.SetMask, logo, "Interface\\CharacterFrame\\TempPortraitAlphaMask")
	end
	-- PortraitFrameTemplate's metal ring overhangs the top-left. Match
	-- PortraitFrameMixin:SetPortraitTextureSizeAndOffset defaults so the badge
	-- sits in the hole instead of drifting into the title bar body.
	if art then
		logo:SetSize(60, 60)
		logo:SetPoint("TOPLEFT", -5, 7)
	else
		logo:SetSize(48, 48)
		logo:SetPoint("TOPLEFT", 20, -13)
	end
	self.logo = logo

	-- PortraitFrameTemplate puts the title in the 21px metal title bar, to the
	-- right of the 62px portrait, and its close button at the top-right corner
	-- offset (1, 0). Keep the header clear of both. The painted presets keep
	-- the lower header that suits their tooltip-style backdrop.
	local titleX, titleY, subtitleX, subtitleY = 70, -4, 71, -26
	local statusX, statusY, modeX, modeY = -34, -5, -34, -26
	local closeX, closeY = 1, 0
	if not art then
		titleX, titleY, subtitleX, subtitleY = 82, -18, 84, -44
		statusX, statusY, modeX, modeY = -48, -18, -48, -42
		closeX, closeY = -4, -4
	end

	local title = MakeFont(frame, "GameFontNormalLarge", "IRONWARD")
	title:SetPoint("TOPLEFT", titleX, titleY)
	title:SetTextColor(T("title"))
	local subtitle = MakeFont(frame, "GameFontDisableSmall", "CHALLENGE GUARD")
	subtitle:SetPoint("TOPLEFT", subtitleX, subtitleY)
	subtitle:SetTextColor(T("gold"))

	self.headerStatus = MakeFont(frame, "GameFontNormal", "OK")
	self.headerStatus:SetPoint("TOPRIGHT", frame, "TOPRIGHT", statusX, statusY)
	self.headerStatus:SetJustifyH("RIGHT")

	self.headerMode = MakeFont(frame, "GameFontDisableSmall", "")
	self.headerMode:SetPoint("TOPRIGHT", frame, "TOPRIGHT", modeX, modeY)
	self.headerMode:SetJustifyH("RIGHT")

	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", closeX, closeY)
	self.title = title
	self.subtitle = subtitle
	self.close = close

	-- Build each part in isolation: one failing widget must not abort the hub
	-- and leave the rest of it (the status dashboard included) unbuilt.
	local steps = {
		"BuildTabs",
		"BuildOverview",
		"BuildGear",
		"BuildJourney",
		"BuildAchievements",
		"BuildCharacters",
		"BuildChanges",
		"BuildSettings",
		"CreateHUD",
		"CreateBanner",
		"CreateToast",
		"CreateProfilePicker",
		"CreateMinimapButton",
		"ApplyPositions",
		"Refresh",
	}
	for index = 1, #steps do
		local name = steps[index]
		local method = self[name]
		if type(method) == "function" then
			local ok, err = pcall(method, self)
			if not ok then
				IW:ReportError(err, "UI." .. name)
			end
		end
	end
	frame:Hide()
	if UISpecialFrames then
		table.insert(UISpecialFrames, "IronwardFrame")
	end
	return frame
end

function UI:BuildTabs()
	local definitions = {
		{ "overview", "Overview" },
		{ "gear", "Gear" },
		{ "journey", "Journey" },
		{ "achievements", "Achievements" },
		{ "characters", "Characters" },
		{ "changes", "Changes" },
		{ "settings", "Settings" },
	}
	self.tabs = {}
	self.tabButtons = {}
	local tabWidth, tabStep = 128, 134
	for index, definition in ipairs(definitions) do
		local key, label = definition[1], definition[2]
		local button = MakeTabButton(self.frame, label, tabWidth, 28, function()
			UI:SelectTab(key)
		end)
		button:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 18 + ((index - 1) * tabStep), -86)
		self.tabButtons[key] = button
		local content = CreateFrame("Frame", nil, self.frame)
		content:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 20, -126)
		content:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -20, 24)
		content:Hide()
		self.tabs[key] = content
	end
	self.currentTab = "overview"
end

function UI:SelectTab(key)
	if not self.tabs or not self.tabs[key] then
		key = "overview"
	end
	self.currentTab = key
	for name, content in pairs(self.tabs) do
		if name == key then
			content:Show()
		else
			content:Hide()
		end
	end
	for name, button in pairs(self.tabButtons) do
		SetSmallButtonSelected(button, name == key)
	end
	if key == "changes" then
		IW:MarkChangelogSeen()
	end
	self:Refresh()
end

function UI:OpenTab(key)
	local frame = self:Create()
	if not frame then
		return
	end
	frame:Show()
	self:SelectTab(key or "overview")
	frame:Raise()
end

function UI:ToggleMain()
	local frame = self:Create()
	if not frame then
		return
	end
	if frame:IsShown() then
		frame:Hide()
	else
		frame:Show()
		self:SelectTab(self.currentTab or "overview")
		frame:Raise()
	end
end

function UI:BuildOverview()
	local tab = self.tabs.overview
	-- Mockup layout: Active Challenge | Character on top, Activity Log | Control below.
	local profilePanel = MakePanel(tab, 0, 0, 460, 210)
	MakePanelTitle(profilePanel, "ACTIVE CHALLENGE")
	local overviewLogo = profilePanel:CreateTexture(nil, "ARTWORK")
	overviewLogo:SetSize(40, 40)
	overviewLogo:SetPoint("TOPLEFT", 16, -40)
	overviewLogo:SetTexture(IW:ProfileLogo())
	if overviewLogo.SetMask then
		pcall(overviewLogo.SetMask, overviewLogo, "Interface\\CharacterFrame\\TempPortraitAlphaMask")
	end
	self.overviewLogo = overviewLogo
	self.overviewProfile = MakeFont(profilePanel, "GameFontNormalLarge", "Iron Man")
	self.overviewProfile:SetPoint("TOPLEFT", 68, -42)
	self.overviewProfile:SetTextColor(T("title"))
	self.overviewStatus = MakeFont(profilePanel, "GameFontNormal", "OK")
	self.overviewStatus:SetPoint("TOPLEFT", 68, -68)
	self.overviewDesc = MakeFont(profilePanel, "GameFontHighlightSmall", "")
	self.overviewDesc:SetPoint("TOPLEFT", 16, -108)
	self.overviewDesc:SetWidth(420)
	self.overviewDesc:SetWordWrap(true)
	self.overviewLock = MakeFont(profilePanel, "GameFontDisableSmall", "")
	self.overviewLock:SetPoint("BOTTOMLEFT", 16, 16)
	self.overviewLock:SetWidth(420)
	ThemedFont(self.overviewLock, "gold")

	local statsPanel = MakePanel(tab, 472, 0, 448, 210)
	MakePanelTitle(statsPanel, "CHARACTER")
	self.overviewStats = MakeFont(statsPanel, "GameFontHighlightSmall", "")
	self.overviewStats:SetPoint("TOPLEFT", 16, -40)
	self.overviewStats:SetWidth(410)
	self.overviewStats:SetSpacing(5)
	self.warningText = MakeFont(statsPanel, "GameFontHighlightSmall", "")
	self.warningText:SetPoint("BOTTOMLEFT", 16, 14)
	self.warningText:SetWidth(410)
	self.warningText:SetWordWrap(true)

	local logPanel = MakePanel(tab, 0, -226, 580, 320)
	self.logPanelTitle = MakePanelTitle(logPanel, "ACTIVITY LOG")
	self.logScroll, self.logContent = CreateScroll(logPanel, 14, -36, 552, 268)
	self.logText = MakeFont(self.logContent, "GameFontHighlightSmall", "")
	self.logText:SetPoint("TOPLEFT", 0, 0)
	self.logText:SetWidth(510)
	self.logText:SetWordWrap(true)
	self.logText:SetSpacing(2)

	-- Overview-only actions. Test alert/toast and profile edits live in
	-- Rules & Settings; do not duplicate them here.
	local actionPanel = MakePanel(tab, 592, -226, 328, 320)
	MakePanelTitle(actionPanel, "CONTROL")
	local refresh = MakeSmallButton(actionPanel, "Refresh scan", 170, 28, function()
		IW.Rules:CheckAll()
		IW.Achievements:Update()
		UI:Refresh()
	end)
	refresh:SetPoint("TOPLEFT", 16, -48)
	local clear = MakeSmallButton(actionPanel, "Clear log", 140, 28, function()
		IW.charDB.log = {}
		UI:RefreshOverview()
	end)
	clear:SetPoint("TOPLEFT", 16, -88)
	local challenges = MakeAccentButton(actionPanel, "WoW Challenges", 190, 28, function()
		IW:CopyWowChallengesLink()
	end)
	challenges:SetPoint("TOPLEFT", 16, -128)
	local hint = MakeFont(actionPanel, "GameFontDisableSmall", "From level 10, register on wowchallenges.com for the community leaderboard. Opens a link you can Ctrl+C (addons cannot write the clipboard). Not a sponsor — that site is why Ironward exists.")
	hint:SetPoint("TOPLEFT", 16, -176)
	hint:SetWidth(290)
	hint:SetWordWrap(true)
end

function UI:RefreshOverview()
	if not self.overviewProfile then
		return
	end
	local profile = IW:CurrentProfile()
	local status = IW:GetStatus()
	local stats = IW.charDB.stats
	local warnings = IW:GetWarnings()
	self.overviewProfile:SetText(profile.name)
	self.overviewDesc:SetText(profile.description or "")
	self.overviewStatus:SetText(IW:StatusLabel())
	self.overviewStatus:SetTextColor(self:StatusColor(status)[1], self:StatusColor(status)[2], self:StatusColor(status)[3])
	if self.overviewLogo then
		self.overviewLogo:SetTexture(IW:ProfileLogo())
	end
	if self.overviewLock then
		if IW:IsProfileLocked() then
			self.overviewLock:SetText("Locked for this character.")
		else
			self.overviewLock:SetText("Provisional — lock a challenge to start earning.")
		end
	end
	self.headerStatus:SetText(IW:StatusLabel())
	self.headerStatus:SetTextColor(self:StatusColor(status)[1], self:StatusColor(status)[2], self:StatusColor(status)[3])
	-- Prefer live UnitLevel; stats.level can lag one tick behind PLAYER_LEVEL_UP.
	local level = IW:PlayerLevel() or stats.level or 1
	if tonumber(stats.level) ~= level then
		stats.level = level
		if IW.state then
			IW.state.level = level
		end
	end
	self.headerMode:SetText(profile.name .. "  |  Level " .. tostring(level))

	local kills = tonumber(stats.kills) or 0
	local deaths = tonumber(stats.deaths) or 0
	local weakest = IW.state.weakestSlot
	local greenText = IW:MaxQuality() == 1 and "Allowed equipped: " .. tostring(IW.state.allowedCount or 0) or "Greens equipped: " .. tostring(IW.state.greenCount or 0)
	local lines = {
		"Level: " .. tostring(level) .. "    Deaths: " .. tostring(deaths) .. "    Kills: " .. tostring(kills),
		greenText .. "    Warnings: " .. tostring(stats.warnings or 0),
		"Achievements: " .. tostring(IW.Achievements:CountEarned()) .. " / " .. tostring(#IW.Achievements:All()),
		"Weakest slot: " .. (weakest and (tostring(weakest.name) .. " (ilvl " .. tostring(weakest.ilvl or 0) .. ")") or "Not scanned"),
		"Profile rule: " .. IW:QualityName(IW:MaxQuality()) .. " quality cap" .. (IW:Allowed("requireGreenBy20") and "  |  green required by 20" or ""),
	}
	self.overviewStats:SetText(table.concat(lines, "\n"))

	if #warnings == 0 then
		self.warningText:SetText("|cff4ef284No active warnings.|r")
	else
		local warningLines = {}
		for index = 1, math.min(3, #warnings) do
			local warning = warnings[index]
			local color = warning.severity == "red" and "|cffff5a52" or "|cffffd24a"
			warningLines[#warningLines + 1] = color .. "• " .. tostring(warning.message) .. "|r"
		end
		if #warnings > 3 then
			warningLines[#warningLines + 1] = "|cff93a3ad+" .. tostring(#warnings - 3) .. " more in the log.|r"
		end
		self.warningText:SetText(table.concat(warningLines, "\n"))
	end

	local log = IW.charDB.log or {}
	local logLines = {}
	for index = 1, math.min(80, #log) do
		local entry = log[index]
		local color = entry.severity == "red" and "|cffff5a52" or (entry.severity == "green" and "|cff4ef284" or "|cffffd24a")
		logLines[#logLines + 1] = "|cff93a3ad" .. tostring(entry.t or "?") .. "|r  " .. color .. "[" .. tostring(entry.severity or "?") .. "]|r  " .. tostring(entry.message or "")
		if entry.reason and entry.reason ~= "" then
			logLines[#logLines + 1] = "    |cff93a3ad" .. tostring(entry.reason) .. "|r"
		end
	end
	if #logLines == 0 then
		self.logText:SetText("|cff93a3adNo activity logged yet. Warnings, challenge changes and achievements show up here.|r")
	else
		self.logText:SetText(table.concat(logLines, "\n"))
	end
	self.logContent:SetHeight(TextHeight(self.logText, math.max(1, #logLines * 14)))
end

function UI:BuildGear()
	local tab = self.tabs.gear
	local slotPanel = MakePanel(tab, 0, 0, 352, 570)
	MakePanelTitle(slotPanel, "SLOT OVERVIEW")
	self.gearSlotSummary = MakeFont(slotPanel, "GameFontDisableSmall", "")
	self.gearSlotSummary:SetPoint("TOPLEFT", 14, -36)
	self.gearSlotSummary:SetWidth(180)
	self.gearSlotHint = MakeFont(slotPanel, "GameFontDisableSmall", "Orange = weakest  |  Click to filter")
	self.gearSlotHint:SetPoint("TOPRIGHT", -12, -36)
	self.gearSlotHint:SetJustifyH("RIGHT")
	-- Width includes the scrollbar gutter from CreateScroll; row width must
	-- match the scroll child so ilvl text never sits under the bar.
	self.gearSlotScroll, self.gearSlotContent = CreateScroll(slotPanel, 10, -60, 330, 488)
	local slotRowWidth = math.max(200, self.gearSlotContent:GetWidth() or 300)
	self.gearSlotError = MakeFont(slotPanel, "GameFontDisableSmall", "Slot list failed to build. Check BugSack or the Lua error frame.")
	self.gearSlotError:SetPoint("TOPLEFT", 14, -70)
	self.gearSlotError:SetWidth(320)
	self.gearSlotError:SetWordWrap(true)
	self.gearSlotError:Hide()
	self.gearSlotRows = {}
	for index = 1, 17 do
		local row = CreateFrame("Frame", nil, self.gearSlotContent, "BackdropTemplate")
		row:SetSize(slotRowWidth, 28)
		row:SetPoint("TOPLEFT", 0, -((index - 1) * 30))
		AddBackdrop(row, true)
		row:SetBackdropColor(T("rowBg"))
		row:SetBackdropBorderColor(T("rowBorder"))
		row.icon = row:CreateTexture(nil, "ARTWORK")
		row.icon:SetSize(20, 20)
		row.icon:SetPoint("LEFT", 5, 0)
		row.name = MakeFont(row, "GameFontHighlightSmall", "")
		row.name:SetPoint("LEFT", 32, 1)
		row.name:SetWidth(math.max(80, slotRowWidth - 32 - 58))
		row.itemLevel = MakeFont(row, "GameFontDisableSmall", "")
		row.itemLevel:SetPoint("RIGHT", -6, 0)
		row.itemLevel:SetJustifyH("RIGHT")
		row.itemLevel:SetWidth(52)
		row:EnableMouse(true)
		row:SetScript("OnEnter", function(frame)
			if not GameTooltip then
				return
			end
			GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
			if frame.slotHasItem and frame.slotID then
				GameTooltip:SetInventoryItem("player", frame.slotID)
			else
				GameTooltip:AddLine(frame.slotName or "Slot")
				GameTooltip:AddLine("Nothing equipped in this slot.", 0.72, 0.78, 0.72, true)
			end
			local weakest = IW.state.weakestSlot
			if weakest and frame.slotID and weakest.slot == frame.slotID and not UI.gearFilterSlot then
				GameTooltip:AddLine(" ")
				GameTooltip:AddLine("Highlighted: weakest slot (lowest ilvl / empty).", 0.94, 0.62, 0.22, true)
			elseif UI.gearFilterSlot and frame.slotID == UI.gearFilterSlot then
				GameTooltip:AddLine(" ")
				GameTooltip:AddLine("Selected: filtering upgrades to this slot.", 0.45, 0.85, 0.55, true)
			end
			GameTooltip:AddLine("Click to filter safe upgrades for this slot.", 0.45, 0.85, 0.55, true)
			GameTooltip:Show()
		end)
		row:SetScript("OnLeave", function()
			if GameTooltip then
				GameTooltip:Hide()
			end
		end)
		-- Plain Frames are not Buttons: OnClick is not a valid script for them
		-- and fails the whole Gear build, leaving the slot list empty.
		row:SetScript("OnMouseUp", function(frame, button)
			if button ~= "LeftButton" or not frame.slotID then
				return
			end
			if UI.gearFilterSlot == frame.slotID then
				UI.gearFilterSlot = nil
			else
				UI.gearFilterSlot = frame.slotID
			end
			UI:RefreshGear()
		end)
		self.gearSlotRows[index] = row
	end

	local suggestionPanel = MakePanel(tab, 364, 0, 576, 570)
	MakePanelTitle(suggestionPanel, "UPGRADE OPTIONS")
	self.gearSuggestionSummary = MakeFont(suggestionPanel, "GameFontDisableSmall", "")
	self.gearSuggestionSummary:SetPoint("TOPLEFT", 14, -36)
	self.gearChromie = MakeFont(suggestionPanel, "GameFontHighlightSmall", "")
	self.gearChromie:SetPoint("TOPLEFT", 14, -50)
	self.gearChromie:SetWidth(540)
	self.gearSuggestionSource = MakeFont(suggestionPanel, "GameFontDisableSmall", "")
	self.gearSuggestionSource:SetPoint("TOPLEFT", 14, -66)
	self.gearSuggestionSource:SetWidth(540)
	self.gearSuggestionSource:SetWordWrap(true)
	self.gearSuggestionSource:SetText("Hover a row to inspect and compare with your equipped gear. Sources name the vendor, bags, open AH page, or AH/world drop.")
	self.gearSuggestionScroll, self.gearSuggestionContent = CreateScroll(suggestionPanel, 10, -92, 548, 392)
	local suggestionRowWidth = math.max(240, self.gearSuggestionContent:GetWidth() or 520)
	self.gearSuggestionRows = {}
	for index = 1, 8 do
		local row = CreateFrame("Frame", nil, self.gearSuggestionContent, "BackdropTemplate")
		row:SetSize(suggestionRowWidth, 52)
		row:SetPoint("TOPLEFT", 0, -((index - 1) * 56))
		AddBackdrop(row, true)
		row:SetBackdropColor(T("rowBg"))
		row:SetBackdropBorderColor(T("rowBorder"))
		row.icon = row:CreateTexture(nil, "ARTWORK")
		row.icon:SetSize(28, 28)
		row.icon:SetPoint("LEFT", 8, 0)
		row.link = MakeFont(row, "GameFontHighlightSmall", "")
		row.link:SetPoint("TOPLEFT", 44, -8)
		row.link:SetWidth(math.max(120, suggestionRowWidth - 44 - 88))
		row.detail = MakeFont(row, "GameFontDisableSmall", "")
		row.detail:SetPoint("TOPLEFT", 44, -28)
		row.detail:SetWidth(math.max(120, suggestionRowWidth - 44 - 88))
		row.track = MakeSmallButton(row, "Track", 72, 22, function()
			if row.record then
				local source = row.record.source
				if row.record.sourceKind == "merchant" or row.record.sourceKind == "vendor" then
					source = source or "Vendor"
				elseif row.record.sourceKind == "bags" then
					source = "Bags"
				elseif row.record.sourceKind == "auction" or row.record.sourceKind == "catalog" then
					-- Seed / AH tracks count as AH finds for Thrifty Survivor.
					source = "Auction House"
				end
				IW.Upgrades:Track(row.record.id, source, row.record.link)
			end
		end)
		row.track:SetPoint("RIGHT", -8, 0)
		row:EnableMouse(true)
		row:SetScript("OnEnter", function(frame)
			UI:ShowSuggestionTooltip(frame)
		end)
		row:SetScript("OnLeave", function()
			UI:HideSuggestionTooltip()
		end)
		self.gearSuggestionRows[index] = row
	end
	self.gearSuggestionEmpty = MakeFont(suggestionPanel, "GameFontDisableSmall", "")
	self.gearSuggestionEmpty:SetPoint("TOPLEFT", 14, -100)
	self.gearSuggestionEmpty:SetText("Track an upgrade suggestion here; equip it to complete Thrifty Survivor.")
	-- Keep actions on one baseline with a clear gap. Test toast lives in Settings.
	local refresh = MakeButton(suggestionPanel, "Scan bags & AH", 150, 24, function()
		UI:ScanUpgrades()
	end)
	refresh:SetPoint("BOTTOMLEFT", 14, 14)
	local history = MakeButton(suggestionPanel, "History", 90, 24, function()
		UI:ShowHistory()
	end)
	history:SetPoint("LEFT", refresh, "RIGHT", 10, 0)
end

function UI:ShowSuggestionTooltip(row)
	local record = row and row.record
	if not record or not GameTooltip then
		return
	end
	GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
	local shown = false
	if type(record.link) == "string" and record.link:find("|H", 1, true) then
		local payload = record.link:match("|H(.-)|h") or record.link
		local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, payload)
		shown = ok and true or false
	end
	if not shown and record.id and GameTooltip.SetItemByID then
		local ok = pcall(GameTooltip.SetItemByID, GameTooltip, record.id)
		shown = ok and true or false
	end
	if not shown then
		GameTooltip:AddLine(tostring(record.name or "Item"))
		if record.ilvl then
			GameTooltip:AddLine("Item Level " .. tostring(record.ilvl), 1, 1, 1)
		end
	end
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine("Source: " .. IW.Upgrades:DescribeSource(record), 0.45, 0.85, 0.55, true)
	if record.delta and record.delta > 0 then
		GameTooltip:AddLine("+" .. tostring(record.delta) .. " ilvl vs equipped (" .. tostring(record.equipped or 0) .. ")", 0.82, 0.72, 0.38, true)
	end
	GameTooltip:Show()
	-- Side-by-side compare against whatever is equipped in that slot.
	if GameTooltip_ShowCompareItem then
		pcall(GameTooltip_ShowCompareItem, GameTooltip)
	elseif record.slot and ShoppingTooltip1 and ShoppingTooltip1.SetInventoryItem then
		local equipped = GetInventoryItemLink and GetInventoryItemLink("player", record.slot)
		if equipped then
			ShoppingTooltip1:SetOwner(GameTooltip, "ANCHOR_NONE")
			ShoppingTooltip1:ClearAllPoints()
			ShoppingTooltip1:SetPoint("TOPLEFT", GameTooltip, "TOPRIGHT", 4, 0)
			pcall(ShoppingTooltip1.SetInventoryItem, ShoppingTooltip1, "player", record.slot)
			ShoppingTooltip1:Show()
		end
	end
end

function UI:HideSuggestionTooltip()
	if GameTooltip then
		GameTooltip:Hide()
	end
	if ShoppingTooltip1 then
		ShoppingTooltip1:Hide()
	end
	if ShoppingTooltip2 then
		ShoppingTooltip2:Hide()
	end
end

function UI:ScanUpgrades()
	if IW.Vendors then
		IW.Vendors:RequestItemData()
		if MerchantFrame and MerchantFrame:IsShown() then
			IW.Vendors:ScanOpenMerchant()
		end
	end
	IW.Upgrades:Refresh()
	self:RefreshGear()
end

function UI:RefreshGear()
	if not self.gearSlotRows then
		return
	end
	if self.gearSlotError then
		self.gearSlotError:SetShown(#self.gearSlotRows == 0)
	end
	local rows = IW.Upgrades:GetSlotRows()
	for index = 1, 17 do
		local row = self.gearSlotRows[index]
		if not row then
			break
		end
		local data = rows[index]
		if data then
			local info = data.item
			row:Show()
			row.slotID = data.slot
			row.slotName = data.name
			row.slotHasItem = info and true or false
			if info then
				row.name:SetText(data.name .. ": " .. tostring(info.name))
				row.name:SetTextColor(IW:QualityColor(info.quality))
				row.itemLevel:SetText("ilvl " .. tostring(info.ilvl or 0))
				row.itemLevel:SetTextColor(T("textSoft"))
				if info.icon then
					row.icon:SetTexture(info.icon)
				elseif C_Item and C_Item.GetItemIconByID then
					row.icon:SetTexture(C_Item.GetItemIconByID(info.id))
				end
				row.icon:Show()
			else
				row.name:SetText(data.name .. ": Empty")
				row.name:SetTextColor(T("muted"))
				row.itemLevel:SetText("ilvl 0")
				row.itemLevel:SetTextColor(T("dim"))
				row.icon:Hide()
			end
			-- Selected filter owns the highlight. Weakest (orange) only shows
			-- when nothing is filtered, so it does not look like a second pick.
			local weakest = (not self.gearFilterSlot)
				and IW.state.weakestSlot
				and IW.state.weakestSlot.slot == data.slot
			if self.gearFilterSlot == data.slot then
				row:SetBackdropBorderColor(T("rowSelectedBorder"))
				row:SetBackdropColor(T("rowSelectedBg"))
			elseif weakest then
				row:SetBackdropBorderColor(T("rowWarningBorder"))
				row:SetBackdropColor(T("rowWarningBg"))
			else
				row:SetBackdropBorderColor(T("rowBorder"))
				row:SetBackdropColor(T("rowBg"))
			end
		else
			row:Hide()
		end
	end
	self.gearSlotContent:SetHeight(math.max(1, #rows * 30))
	local weakest = IW.state.weakestSlot
	self.gearSlotSummary:SetText("Weakest: " .. (weakest and (tostring(weakest.name) .. " (ilvl " .. tostring(weakest.ilvl or 0) .. ")") or "not scanned"))

	local suggestions = IW.Upgrades:GetCatalogSuggestions(self.gearFilterSlot and 100 or 8)
	-- Re-check the requirement at render time as a second line of defense
	-- against stale wishlist records or item data cached before a link update.
	local playerLevel = IW:PlayerLevel()
	local safeSuggestions = {}
	for _, record in ipairs(suggestions) do
		if (IW:Number(record.reqLevel) or 0) <= playerLevel then
			safeSuggestions[#safeSuggestions + 1] = record
		end
	end
	suggestions = safeSuggestions
	local filterName = self.gearFilterSlot and IW.Rules.SlotName(self.gearFilterSlot) or nil
	if filterName then
		local filtered = {}
		for _, record in ipairs(suggestions) do
			if record.slot == self.gearFilterSlot then
				filtered[#filtered + 1] = record
			end
		end
		suggestions = filtered
		while #suggestions > 8 do
			table.remove(suggestions)
		end
	end
	self.lastSuggestions = suggestions

	if self.gearChromie and IW.Vendors then
		local chromieName = IW.Vendors:DescribeActive()
		local merchant = IW.Vendors.liveMerchant
		if merchant and merchant.items and #merchant.items > 0 then
			self.gearChromie:SetText("Chromie: " .. chromieName .. "  |  Open vendor: " .. tostring(merchant.name) .. " (" .. tostring(#merchant.items) .. " items)")
			self.gearChromie:SetTextColor(T("ok"))
		else
			self.gearChromie:SetText("Chromie: " .. chromieName .. "  |  Talk to a gear vendor to scan live stock")
			self.gearChromie:SetTextColor(T("muted"))
		end
	end

	for index = 1, 8 do
		local row = self.gearSuggestionRows[index]
		local record = suggestions[index]
		if record then
			row.record = record
			row:Show()
			row.link:SetText(ItemDisplay({ id = record.id, name = record.name, quality = record.quality, link = record.link }))
			if record.icon then
				row.icon:SetTexture(record.icon)
				row.icon:Show()
			elseif record.id and C_Item and C_Item.GetItemIconByID then
				row.icon:SetTexture(C_Item.GetItemIconByID(record.id))
				row.icon:Show()
			else
				row.icon:Hide()
			end
			local bits = {
				"+" .. tostring(record.delta) .. " ilvl",
				tostring(record.slotName or ""),
				IW.Upgrades:DescribeSource(record),
			}
			if record.baseData then
				bits[#bits + 1] = "base item data"
			end
			if record.price then
				local priceLabel = record.sourceKind == "merchant" and IW:FormatMoney(record.price) or (IW:FormatMoney(record.price) .. " AH")
				bits[#bits + 1] = priceLabel
			end
			row.detail:SetText(table.concat(bits, "  |  "))
			if record.sourceKind == "merchant" or record.sourceKind == "bags" then
				row.detail:SetTextColor(T("ok"))
			elseif record.sourceKind == "vendor" or record.sourceKind == "auction" or record.price then
				row.detail:SetTextColor(T("gold"))
			else
				row.detail:SetTextColor(T("muted"))
			end
			if row.track and row.track.label then
				if record.sourceKind == "merchant" or record.sourceKind == "vendor" or record.sourceKind == "bags" then
					row.track.label:SetText("Track")
				else
					row.track.label:SetText("Track AH")
				end
			end
		else
			row.record = nil
			row:Hide()
		end
	end
	self.gearSuggestionContent:SetHeight(math.max(1, #suggestions * 56))
	self.gearSuggestionEmpty:SetShown(#suggestions == 0)
	self.gearSuggestionEmpty:SetText(filterName and ("No cached upgrade for " .. filterName .. ".") or "Visit a Chromie Time gear vendor, open the AH, or track a suggestion here.")
	self.gearSuggestionSummary:SetText("Cached upgrades: " .. tostring(#suggestions) .. (filterName and ("  |  Filter: " .. filterName) or "") .. "  |  Prices: " .. ((Auctionator and IW.db.settings.auctionator) and "Auctionator" or "local"))
end

function UI:ShowHistory()
	if not IW.charDB then
		return
	end
	local frame = self.historyFrame
	if not frame then
		frame = CreateFrame("Frame", "IronwardHistoryFrame", UIParent, "BackdropTemplate")
		frame:SetSize(430, 430)
		frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		frame:SetFrameStrata("DIALOG")
		frame:SetClampedToScreen(true)
		-- The history popup is a content panel, not the hub window: its close
		-- button and title fit the inset border without a portrait slot or metal
		-- title bar, and it restyles cleanly when the theme changes.
		AddBackdrop(frame, nil, "panel")
		MakeFont(frame, "GameFontNormalLarge", "UPGRADE HISTORY"):SetPoint("TOPLEFT", 16, -14)
		MakeSmallButton(frame, "Close", 62, 22, function()
			frame:Hide()
		end):SetPoint("TOPRIGHT", -12, -12)
		local scroll, content = CreateScroll(frame, 14, -46, 402, 366)
		self.historyScroll, self.historyContent = scroll, content
		self.historyRows = {}
		for index = 1, 24 do
			local row = CreateFrame("Frame", nil, content)
			row:SetSize(380, 42)
			row:SetPoint("TOPLEFT", 0, -((index - 1) * 44))
			row.link = MakeFont(row, "GameFontHighlightSmall", "")
			row.link:SetPoint("TOPLEFT", 0, 0)
			row.link:SetWidth(370)
			row.detail = MakeFont(row, "GameFontDisableSmall", "")
			row.detail:SetPoint("TOPLEFT", 0, -18)
			row.detail:SetWidth(370)
			self.historyRows[index] = row
		end
		self.historyFrame = frame
		frame:SetScript("OnShow", function()
			UI:RefreshHistory()
		end)
		if UISpecialFrames then
			UISpecialFrames[#UISpecialFrames + 1] = "IronwardHistoryFrame"
		end
	end
	frame:Show()
	self:RefreshHistory()
end

function UI:RefreshHistory()
	if not self.historyFrame or not self.historyRows then
		return
	end
	local entries = { "WISHLIST" }
	local tracked = IW.Upgrades:GetTracked()
	for _, record in ipairs(tracked) do
		entries[#entries + 1] = { heading = false, record = record, kind = "wishlist" }
	end
	if #tracked == 0 then
		entries[#entries + 1] = { heading = false, text = "No wishlist items yet." }
	end
	entries[#entries + 1] = "RECENT UPGRADES"
	local history = IW.charDB and IW.charDB.history or {}
	for index = #history, 1, -1 do
		entries[#entries + 1] = { heading = false, record = history[index], kind = "history" }
	end
	if #history == 0 then
		entries[#entries + 1] = { heading = false, text = "No equipped upgrades recorded yet." }
	end
	for index = 1, #self.historyRows do
		local row = self.historyRows[index]
		local entry = entries[index]
		if type(entry) == "string" then
			row:Show()
			row.link:SetText(entry)
			row.link:SetTextColor(T("title"))
			row.detail:SetText("")
		elseif entry and entry.text then
			row:Show()
			row.link:SetText(entry.text)
			row.link:SetTextColor(T("muted"))
			row.detail:SetText("")
		elseif entry and entry.record then
			local record = entry.record
			row:Show()
			row.link:SetText(tostring(record.name or ("Item " .. tostring(record.id))))
			row.link:SetTextColor(IW:QualityColor(record.quality))
			if entry.kind == "wishlist" then
				local required = IW:Number(record.reqLevel) or 0
				local caveat = record.baseData and "  |  base item data" or ""
				if required > IW:PlayerLevel() then
					row.detail:SetText("Wishlist  |  Requires level " .. tostring(required) .. "  |  " .. tostring(record.source or "Manual") .. caveat)
				else
					row.detail:SetText("Wishlist  |  " .. tostring(record.source or "Manual") .. "  |  " .. tostring(record.ilvl or 0) .. " ilvl" .. caveat)
				end
			else
				row.detail:SetText(tostring(record.slot or "Slot") .. "  |  " .. tostring(record.source or "Unknown") .. "  |  " .. IW:FormatAgo(record.time))
			end
		else
			row:Hide()
		end
	end
	self.historyContent:SetHeight(math.max(1, #entries * 44))
end

function UI:BuildJourney()
	local tab = self.tabs.journey
	local summary = MakePanel(tab, 0, 0, 640, 168)
	MakePanelTitle(summary, "YOUR STORY SO FAR")
	self.journeySummary = MakeFont(summary, "GameFontHighlightSmall", "")
	self.journeySummary:SetPoint("TOPLEFT", 16, -38)
	self.journeySummary:SetWidth(600)
	self.journeySummary:SetSpacing(3)
	self.journeyPath = MakeFont(summary, "GameFontDisableSmall", "")
	self.journeyPath:SetPoint("TOPLEFT", 16, -96)
	self.journeyPath:SetWidth(600)
	self.journeyPath:SetWordWrap(true)
	self.journeyHint = MakeFont(summary, "GameFontDisableSmall", "Records lock, zones, and levels for the Spotlight interview.")
	self.journeyHint:SetPoint("BOTTOMLEFT", 16, 12)
	self.journeyHint:SetWidth(600)

	local actions = MakePanel(tab, 656, 0, 284, 168)
	MakePanelTitle(actions, "SPOTLIGHT EXPORT")
	local exportJson = MakeAccentButton(actions, "Copy journey JSON", 240, 28, function()
		IW:RequestPlayedTime()
		IW:After(0.35, function()
			UI:ShowJourneyExport("Journey JSON", "Select all, Ctrl+C, then paste at co2noss.github.io/Ironward/#story", IW:EncodeJourneyExport())
		end)
	end)
	exportJson:SetPoint("TOPLEFT", 16, -48)
	local exportStory = MakeSmallButton(actions, "Copy story draft", 240, 28, function()
		IW:RequestPlayedTime()
		IW:After(0.35, function()
			UI:ShowJourneyExport("Spotlight draft", "Same interview questions as the site. Fill the [brackets] before posting.", IW:BuildJourneyStoryDraft())
		end)
	end)
	exportStory:SetPoint("TOPLEFT", 16, -88)
	local siteHint = MakeFont(actions, "GameFontDisableSmall", "Matches the wowchallenges spotlight interview format.")
	siteHint:SetPoint("TOPLEFT", 16, -128)
	siteHint:SetWidth(250)
	siteHint:SetWordWrap(true)

	local timeline = MakePanel(tab, 0, -184, 940, 362)
	self.journeyPanelTitle = MakePanelTitle(timeline, "TIMELINE")
	self.journeyScroll, self.journeyContent = CreateScroll(timeline, 14, -36, 912, 308)
	self.journeyText = MakeFont(self.journeyContent, "GameFontHighlightSmall", "")
	self.journeyText:SetPoint("TOPLEFT", 0, 0)
	self.journeyText:SetWidth(860)
	self.journeyText:SetWordWrap(true)
	self.journeyText:SetSpacing(2)
end

function UI:ShowJourneyExport(title, note, body)
	local frame = self.journeyExport
	if not frame then
		frame = CreateFrame("Frame", "IronwardJourneyExport", UIParent, "BackdropTemplate")
		frame:SetSize(640, 420)
		frame:SetPoint("CENTER")
		frame:SetFrameStrata("FULLSCREEN_DIALOG")
		frame:SetFrameLevel(320)
		frame:EnableMouse(true)
		frame:SetMovable(true)
		frame:RegisterForDrag("LeftButton")
		frame:SetScript("OnDragStart", frame.StartMoving)
		frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
		AddBackdrop(frame, false, "dialog", "panelBg", "panelBorder")
		frame.title = MakeFont(frame, "GameFontNormal", "Export")
		frame.title:SetPoint("TOPLEFT", 16, -14)
		frame.title:SetTextColor(T("title"))
		frame.note = MakeFont(frame, "GameFontDisableSmall", "")
		frame.note:SetPoint("TOPLEFT", 16, -36)
		frame.note:SetWidth(600)
		frame.note:SetWordWrap(true)
		local scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
		scroll:SetPoint("TOPLEFT", 16, -70)
		scroll:SetPoint("BOTTOMRIGHT", -36, 52)
		local edit = CreateFrame("EditBox", nil, scroll)
		edit:SetMultiLine(true)
		edit:SetFontObject("GameFontHighlightSmall")
		edit:SetWidth(560)
		edit:SetAutoFocus(false)
		edit:SetScript("OnEscapePressed", function(self)
			self:ClearFocus()
			frame:Hide()
		end)
		scroll:SetScrollChild(edit)
		frame.edit = edit
		frame.scroll = scroll
		local close = MakeButton(frame, "Close", 80, 22, function()
			frame:Hide()
		end)
		close:SetPoint("BOTTOMRIGHT", -16, 14)
		local selectAll = MakeButton(frame, "Select all", 100, 22, function()
			frame.edit:SetFocus()
			frame.edit:HighlightText()
		end)
		selectAll:SetPoint("RIGHT", close, "LEFT", -8, 0)
		if UISpecialFrames then
			table.insert(UISpecialFrames, "IronwardJourneyExport")
		end
		self.journeyExport = frame
	end
	if frame.iwBackdrop and StyleBackdrop then
		StyleBackdrop(frame)
	end
	frame.title:SetText(tostring(title or "Export"))
	frame.note:SetText(tostring(note or "Select all and Ctrl+C. Addons cannot write the clipboard."))
	frame.edit:SetText(tostring(body or ""))
	frame.edit:SetCursorPosition(0)
	frame:Show()
	frame:Raise()
	frame.edit:SetFocus()
	frame.edit:HighlightText()
	IW:Print("Journey export ready — Ctrl+C from the box (addons cannot copy for you).")
end

local function JourneyKindColor(kind)
	if kind == "level" then
		return "|cff4ef284"
	end
	if kind == "zone" then
		return "|cff93a3ad"
	end
	if kind == "start" then
		return "|cffffc45a"
	end
	return "|cffffffff"
end

local function JourneyStoryKind(kind)
	kind = tostring(kind or "")
	return kind == "start" or kind == "zone" or kind == "level"
end

function UI:RefreshJourney()
	if not self.journeySummary then
		return
	end
	local locked = IW:IsProfileLocked()
	local stats = IW.charDB and IW.charDB.stats or {}
	local profile = IW:CurrentProfile()
	local level = IW:PlayerLevel() or stats.level or 1
	local zone = IW:CurrentZoneName() or (IW.charDB and IW.charDB.journeyZone) or "—"
	local deaths = tonumber(stats.deaths) or 0
	local entries = (IW.charDB and IW.charDB.journey) or {}
	local played = IW:FormatPlayed(stats.playedTotal)
	if not locked then
		self.journeySummary:SetText("Lock a challenge to start recording this character's journey.")
		if self.journeyPath then
			self.journeyPath:SetText("Export opens after lock — paste JSON on the Ironward site Spotlight page.")
		end
		self.journeyText:SetText("|cff93a3adNo journey yet. Confirm a challenge, then travel and level — that builds the spotlight path.|r")
		self.journeyContent:SetHeight(40)
		return
	end
	local storyCount = 0
	for _, entry in ipairs(entries) do
		if JourneyStoryKind(entry.kind) then
			storyCount = storyCount + 1
		end
	end
	local spec = IW:PlayerSpec()
	local classBit = IW:PlayerClassName() or IW:PlayerClass() or "?"
	if spec and spec.name then
		classBit = classBit .. " — " .. spec.name
	end
	local lines = {
		(profile.name or "Challenge") .. "  ·  " .. classBit .. "  ·  Level " .. tostring(level),
		tostring(zone) .. "  ·  Played " .. played .. "  ·  Deaths " .. tostring(deaths) .. "  ·  Events " .. tostring(storyCount),
	}
	self.journeySummary:SetText(table.concat(lines, "\n"))
	if self.journeyPath then
		local path = IW:JourneyZonePath()
		if #path > 0 then
			local shown = {}
			for i = 1, math.min(#path, 10) do
				shown[i] = path[i]
			end
			local suffix = #path > 10 and (" → … (+" .. tostring(#path - 10) .. " zones)") or ""
			self.journeyPath:SetText("Path: " .. table.concat(shown, " → ") .. suffix)
		else
			self.journeyPath:SetText("Path: travel zones to build the spotlight route.")
		end
	end

	local logLines = {}
	for index = 1, #entries do
		local entry = entries[index]
		if JourneyStoryKind(entry.kind) then
			local kind = tostring(entry.kind or "note")
			local color = JourneyKindColor(kind)
			local zoneBit = entry.zone and entry.zone ~= "" and entry.zone or "—"
			logLines[#logLines + 1] = ("|cff93a3ad%s|r  %s[%s]|r  %s"):format(
				tostring(entry.t or "?"),
				color,
				kind:upper(),
				tostring(entry.note or "")
			)
			logLines[#logLines + 1] = ("    |cff93a3adLevel %s · %s|r"):format(tostring(entry.level or "?"), zoneBit)
			if #logLines >= 200 then
				break
			end
		end
	end
	if #logLines == 0 then
		self.journeyText:SetText("|cff93a3adJourney started empty. Change zones and level up to build the spotlight path.|r")
		self.journeyContent:SetHeight(40)
	else
		self.journeyText:SetText(table.concat(logLines, "\n"))
		self.journeyContent:SetHeight(TextHeight(self.journeyText, math.max(1, #logLines * 14)))
	end
end

function UI:BuildAchievements()
	local tab = self.tabs.achievements
	self.achFilter = "all"
	self.achCategory = "All"
	self.achCategoryButtons = {}
	self.achEarnedButtons = {}
	self.achHeaderRows = {}
	self.achRows = {}

	-- Flat chrome only: nine-slice list panels were eating the scroll child on
	-- theme swaps and leaving the achievements tab blank.
	local shell = CreateFrame("Frame", nil, tab, "BackdropTemplate")
	shell:SetPoint("TOPLEFT", 0, 0)
	shell:SetPoint("BOTTOMRIGHT", 0, 0)
	AddBackdrop(shell, true, nil, "panelBg", "panelBorder")
	self.achShell = shell

	local title = MakeFont(shell, "GameFontNormal", "ACHIEVEMENTS")
	title:SetPoint("TOPLEFT", 14, -12)
	title:SetTextColor(T("panelTitle"))
	self.achCount = MakeFont(shell, "GameFontDisableSmall", "")
	self.achCount:SetPoint("TOPRIGHT", -14, -10)
	self.achCount:SetJustifyH("RIGHT")
	self.achShowing = MakeFont(shell, "GameFontDisableSmall", "")
	self.achShowing:SetPoint("TOPRIGHT", -14, -26)
	self.achShowing:SetJustifyH("RIGHT")

	local categoryBar = CreateFrame("Frame", nil, shell)
	categoryBar:SetPoint("TOPLEFT", 12, -40)
	categoryBar:SetSize(910, 24)
	local categories = IW.Achievements.categories
	local gap = 4
	local categoryWidth = math.floor((900 - (#categories - 1) * gap) / math.max(1, #categories))
	for index, category in ipairs(categories) do
		local button = MakeSmallButton(categoryBar, category, categoryWidth, 22, function()
			UI.achCategory = category
			UI:RefreshAchievements()
		end)
		button:SetPoint("TOPLEFT", (index - 1) * (categoryWidth + gap), 0)
		self.achCategoryButtons[category] = button
	end

	local filterBar = CreateFrame("Frame", nil, shell)
	filterBar:SetPoint("TOPLEFT", 12, -68)
	filterBar:SetSize(910, 22)
	local filters = {
		{ "all", "All" },
		{ "earned", "Earned" },
		{ "unearned", "Unearned" },
	}
	for index, definition in ipairs(filters) do
		local button = MakeSmallButton(filterBar, definition[2], 78, 20, function()
			UI.achFilter = definition[1]
			UI:RefreshAchievements()
		end)
		button:SetPoint("TOPLEFT", (index - 1) * 84, 0)
		self.achEarnedButtons[definition[1]] = button
	end
	local x = 270
	local profile = IW:CurrentProfile()
	if profile and profile.category then
		local mine = MakeSmallButton(filterBar, "My challenge", 100, 20, function()
			UI.achCategory = profile.category
			UI.achFilter = "all"
			UI:RefreshAchievements()
		end)
		mine:SetPoint("TOPLEFT", x, 0)
		self.achMineButton = mine
		x = x + 108
	end
	local rescan = MakeSmallButton(filterBar, "Rescan", 64, 20, function()
		IW.Achievements:Rescan()
		UI:RefreshAchievements()
	end)
	rescan:SetPoint("TOPLEFT", x, 0)
	local reset = MakeSmallButton(filterBar, "Reset", 56, 20, function(button)
		if button.armed then
			button.armed = nil
			button.label:SetText("Reset")
			IW.Achievements:Reset()
			UI:RefreshAchievements()
		else
			button.armed = true
			button.label:SetText("Sure?")
			IW:After(4, function()
				if button.armed then
					button.armed = nil
					button.label:SetText("Reset")
				end
			end)
		end
	end)
	reset:SetPoint("TOPLEFT", x + 70, 0)

	local listHost = CreateFrame("Frame", nil, shell, "BackdropTemplate")
	listHost:SetPoint("TOPLEFT", 10, -96)
	listHost:SetPoint("BOTTOMRIGHT", -10, 10)
	AddBackdrop(listHost, true, nil, "rowBg", "rowBorder")
	self.achListHost = listHost

	self.achScroll, self.achContent = CreateScroll(listHost, 6, -6, 900, 450)
	-- Stretch the scroll surface to the host; keep the bar strip on the right.
	self.achScroll:ClearAllPoints()
	self.achScroll:SetPoint("TOPLEFT", listHost, "TOPLEFT", 6, -6)
	self.achScroll:SetPoint("BOTTOMLEFT", listHost, "BOTTOMLEFT", 6, 6)
	self.achScroll:SetPoint("RIGHT", listHost, "RIGHT", -(SCROLL_BAR + 10), 0)
	if self.achScroll.ScrollBar then
		self.achScroll.ScrollBar:ClearAllPoints()
		self.achScroll.ScrollBar:SetPoint("TOPLEFT", self.achScroll, "TOPRIGHT", 2, -16)
		self.achScroll.ScrollBar:SetPoint("BOTTOMLEFT", self.achScroll, "BOTTOMRIGHT", 2, 16)
	end

	self.achEmpty = MakeFont(listHost, "GameFontDisableSmall", "No achievements match these filters.")
	self.achEmpty:SetPoint("TOPLEFT", 16, -20)
	self.achEmpty:Hide()

	self:RefreshAchievements()
end

function UI:CreateAchievementHeader()
	local header = CreateFrame("Frame", nil, self.achContent)
	header:SetSize(860, 22)
	header.bg = ThemedTexture(header:CreateTexture(nil, "BACKGROUND"), "rowSelectedBg")
	header.bg:SetAllPoints()
	header.bg:SetColorTexture(T("rowSelectedBg"))
	header.label = MakeFont(header, "GameFontNormal", "")
	header.label:SetPoint("LEFT", 8, 0)
	header.label:SetTextColor(T("panelTitle"))
	self.achHeaderRows[#self.achHeaderRows + 1] = header
	return header
end

function UI:CreateAchievementRow()
	local row = CreateFrame("Frame", nil, self.achContent, "BackdropTemplate")
	row:SetSize(860, 58)
	AddBackdrop(row, true)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetTexture("Interface\\Icons\\INV_Misc_Trophy_Argent")
	-- Badges already ship as full circular medallions with padding. Do not
	-- SetMask — the portrait alpha mask clipped the riveted rim.
	row.icon:SetSize(46, 46)
	row.icon:SetPoint("LEFT", 6, 0)
	row.icon:SetTexCoord(0, 1, 0, 1)
	row.title = MakeFont(row, "GameFontNormal", "")
	row.title:SetPoint("TOPLEFT", 60, -8)
	row.title:SetWidth(480)
	row.description = MakeFont(row, "GameFontDisableSmall", "")
	row.description:SetPoint("TOPLEFT", 60, -28)
	row.description:SetWidth(520)
	row.description:SetWordWrap(false)
	row.date = MakeFont(row, "GameFontDisableSmall", "")
	row.date:SetPoint("TOPRIGHT", -8, -7)
	row.date:SetJustifyH("RIGHT")
	row.bar = CreateFrame("StatusBar", nil, row)
	row.bar:SetSize(180, 10)
	row.bar:SetPoint("BOTTOMRIGHT", -8, 7)
	row.bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
	row.bar:SetMinMaxValues(0, 1)
	row.bar:SetValue(0)
	row.barText = MakeFont(row.bar, "GameFontDisableSmall", "")
	row.barText:SetPoint("CENTER")
	self.achRows[#self.achRows + 1] = row
	return row
end

function UI:RefreshAchievementFilters()
	for category, button in pairs(self.achCategoryButtons or {}) do
		SetSmallButtonSelected(button, category == self.achCategory)
	end
	for key, button in pairs(self.achEarnedButtons or {}) do
		SetSmallButtonSelected(button, key == self.achFilter)
	end
	if self.achMineButton then
		local profile = IW:CurrentProfile()
		local mine = profile and profile.category == self.achCategory and self.achFilter == "all"
		SetSmallButtonSelected(self.achMineButton, mine)
	end
end

function UI:RefreshAchievements()
	if not self.achContent then
		return
	end
	self.achRows = self.achRows or {}
	self.achHeaderRows = self.achHeaderRows or {}
	self.achCategory = self.achCategory or "All"
	self.achFilter = self.achFilter or "all"

	local list = {}
	local okFilter, filtered = pcall(function()
		return IW.Achievements:Filter(self.achCategory, self.achFilter)
	end)
	if okFilter and type(filtered) == "table" then
		list = filtered
	else
		IW:ReportError(filtered, "Achievements.Filter")
		list = IW.Achievements:All() or {}
	end

	table.sort(list, function(a, b)
		local aCat = tostring(a.category or "General")
		local bCat = tostring(b.category or "General")
		if aCat ~= bCat then
			return aCat < bCat
		end
		local aEarned = IW.Achievements:IsEarned(a.id)
		local bEarned = IW.Achievements:IsEarned(b.id)
		if aEarned ~= bEarned then
			return aEarned
		end
		return tostring(a.name or "") < tostring(b.name or "")
	end)

	for index = 1, #self.achHeaderRows do
		self.achHeaderRows[index]:Hide()
	end
	for index = 1, #self.achRows do
		self.achRows[index]:Hide()
	end

	local width = self.achContent:GetWidth() or 860
	if width < 100 then
		width = 860
	end
	local y = 0
	local headerIndex, rowIndex = 0, 0
	local lastCategory = nil
	local showHeaders = self.achCategory == "All"

	for index = 1, #list do
		local definition = list[index]
		if showHeaders and definition.category and definition.category ~= lastCategory then
			lastCategory = definition.category
			headerIndex = headerIndex + 1
			local header = self.achHeaderRows[headerIndex] or self:CreateAchievementHeader()
			header:SetWidth(width)
			header:ClearAllPoints()
			header:SetPoint("TOPLEFT", 0, -y)
			header.label:SetText(string.upper(tostring(lastCategory)))
			header.label:SetTextColor(T("panelTitle"))
			if header.bg then
				header.bg:SetColorTexture(T("rowSelectedBg"))
			end
			header:Show()
			y = y + 26
		end

		rowIndex = rowIndex + 1
		local row = self.achRows[rowIndex] or self:CreateAchievementRow()
		row:SetWidth(width)
		row:ClearAllPoints()
		row:SetPoint("TOPLEFT", 0, -y)
		row:Show()
		y = y + 62

		local current, max, earned, data = 0, 1, false, nil
		local okProgress, c, m, e, d = pcall(IW.Achievements.GetProgress, IW.Achievements, definition.id)
		if okProgress then
			current, max, earned, data = c, m, e, d
		end
		current = tonumber(current) or 0
		max = math.max(1, tonumber(max) or 1)

		row.title:SetText(definition.name or definition.id or "?")
		row.description:SetText(definition.description or "")
		row.description:SetTextColor(T("muted"))
		row.bar:SetMinMaxValues(0, max)
		row.bar:SetValue(current)
		row.barText:SetText(tostring(current) .. " / " .. tostring(max))
		row.icon:SetTexture(IW.Achievements:Texture(definition))
		-- Never put T() inside and/or: Lua keeps only the first return value, so
		-- SetTextColor would receive a single number and error on Retail.
		if earned then
			row.title:SetTextColor(T("title"))
			local earnedBy = data and data.character
			row.date:SetText((data and data.date and (tostring(data.date) .. "  ") or "") .. (earnedBy and (tostring(earnedBy) .. "  ") or "") .. "|cff7dffb0Earned|r")
			row.bar:SetStatusBarColor(T("barEarned"))
			row:SetBackdropBorderColor(T("barEarned"))
			row:SetBackdropColor(T("rowSelectedBg"))
			row.icon:SetDesaturated(false)
			row.icon:SetAlpha(1)
		else
			row.title:SetTextColor(T("textSoft"))
			row.date:SetText("|cff8f8f8fUnearned|r")
			row.bar:SetStatusBarColor(T("barUnearned"))
			row:SetBackdropBorderColor(T("rowBorder"))
			row:SetBackdropColor(T("rowBg"))
			row.icon:SetDesaturated(true)
			row.icon:SetAlpha(0.65)
		end
	end

	if self.achEmpty then
		if #list == 0 then
			self.achEmpty:Show()
		else
			self.achEmpty:Hide()
		end
	end

	self:RefreshAchievementFilters()
	local earnedCount = IW.Achievements:CountEarned()
	local totalCount = #IW.Achievements:All()
	if self.achCount then
		self.achCount:SetText(tostring(earnedCount) .. " / " .. tostring(totalCount) .. " earned")
	end
	if self.achShowing then
		self.achShowing:SetText("Showing " .. tostring(#list))
	end
	self.achContent:SetWidth(width)
	self.achContent:SetHeight(math.max(1, y + 8))
	if self.achScroll and self.achScroll.SetVerticalScroll then
		self.achScroll:SetVerticalScroll(0)
	end
end

function UI:BuildCharacters()
	local tab = self.tabs.characters
	local panel = MakePanel(tab, 0, 0, 940, 570)
	MakePanelTitle(panel, "IRONWARD CHARACTERS")
	self.charactersSummary = MakeFont(panel, "GameFontHighlightSmall", "")
	self.charactersSummary:SetPoint("TOPLEFT", 14, -34)
	self.charactersNote = MakeFont(panel, "GameFontDisableSmall", "Characters appear after logging in. Remove deleted toons with the row button. Level and rested XP are from each character's last session.")
	self.charactersNote:SetPoint("TOPRIGHT", -14, -34)
	self.charactersNote:SetWidth(620)
	self.charactersNote:SetJustifyH("RIGHT")
	local columns = {
		{ "CHARACTER", 12 },
		{ "LEVEL", 280 },
		{ "RESTED", 366 },
		{ "RULESET", 476 },
		{ "LAST SEEN", 636 },
	}
	for _, column in ipairs(columns) do
		local label = MakeFont(panel, "GameFontDisableSmall", column[1])
		label:SetPoint("TOPLEFT", column[2], -62)
	end
	self.charScroll, self.charContent = CreateScroll(panel, 10, -80, 920, 468)
	self.charRows = {}
	self.charactersEmpty = MakeFont(panel, "GameFontDisableSmall", "No characters recorded yet. Log in on a character with Ironward loaded.")
	self.charactersEmpty:SetPoint("TOPLEFT", 14, -96)
end

function UI:CreateCharacterRow()
	local row = CreateFrame("Frame", nil, self.charContent, "BackdropTemplate")
	row:SetSize(900, 28)
	AddBackdrop(row, true)
	row:SetBackdropColor(T("rowBg"))
	row:SetBackdropBorderColor(T("rowBorder"))
	row.name = MakeFont(row, "GameFontHighlightSmall", "")
	row.name:SetPoint("LEFT", 8, 0)
	row.name:SetWidth(250)
	row.level = MakeFont(row, "GameFontHighlightSmall", "")
	row.level:SetPoint("LEFT", 274, 0)
	row.level:SetWidth(80)
	row.rested = MakeFont(row, "GameFontHighlightSmall", "")
	row.rested:SetPoint("LEFT", 364, 0)
	row.rested:SetWidth(100)
	row.ruleset = MakeFont(row, "GameFontDisableSmall", "")
	row.ruleset:SetPoint("LEFT", 478, 0)
	row.ruleset:SetWidth(150)
	row.seen = MakeFont(row, "GameFontDisableSmall", "")
	row.seen:SetPoint("LEFT", 640, 0)
	row.seen:SetWidth(140)
	row.remove = MakeButton(row, "Remove", 72, 22, function(button)
		local record = row.record
		if not record then
			return
		end
		if button.armed then
			button.armed = nil
			button:SetText("Remove")
			local key = record.key or ((record.realm or "") .. "-" .. (record.name or ""))
			if IW:RemoveCharacter(key) then
				UI:RefreshCharacters()
			end
			return
		end
		button.armed = true
		button:SetText("Sure?")
		local token = (button.armToken or 0) + 1
		button.armToken = token
		IW:After(4, function()
			if button.armToken == token and button.armed then
				button.armed = nil
				button:SetText("Remove")
			end
		end)
	end)
	row.remove:SetPoint("RIGHT", -6, 0)
	row:EnableMouse(true)
	row:SetScript("OnEnter", function(frame)
		if not GameTooltip or not frame.record then
			return
		end
		local record = frame.record
		GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
		GameTooltip:AddLine(tostring(record.name or "?") .. (record.realm and (" - " .. tostring(record.realm)) or ""))
		GameTooltip:AddLine("Level " .. tostring(record.level or "?") .. "  |  " .. tostring(IW.Profiles:Get(record.profile).name or ""), 0.82, 0.88, 0.82)
		GameTooltip:AddLine("Rested XP: " .. tostring(math.floor((tonumber(record.rested) or 0) + 0.5)), 0.72, 0.78, 0.72)
		GameTooltip:AddLine("Last seen: " .. IW:FormatAgo(record.lastSeen), 0.72, 0.78, 0.72)
		GameTooltip:Show()
	end)
	row:SetScript("OnLeave", function()
		if GameTooltip then
			GameTooltip:Hide()
		end
	end)
	self.charRows[#self.charRows + 1] = row
	return row
end

function UI:RefreshCharacters()
	if not self.charRows or not self.charactersSummary then
		return
	end
	if IW.initialized then
		IW:RecordCharacter(true)
	end
	local records = {}
	for _, record in pairs(IW.db and IW.db.characters or {}) do
		records[#records + 1] = record
	end
	local realm = (GetRealmName and GetRealmName()) or ""
	local name = UnitName and UnitName("player")
	local function isCurrent(record)
		return record.name == name and record.realm == realm
	end
	table.sort(records, function(a, b)
		local aCurrent, bCurrent = isCurrent(a), isCurrent(b)
		if aCurrent ~= bCurrent then
			return aCurrent
		end
		if (a.level or 0) ~= (b.level or 0) then
			return (a.level or 0) > (b.level or 0)
		end
		return tostring(a.name or "") < tostring(b.name or "")
	end)
	for index = 1, #records do
		local row = self.charRows[index] or self:CreateCharacterRow()
		local record = records[index]
		local current = isCurrent(record)
		row.record = record
		row:Show()
		row:ClearAllPoints()
		row:SetPoint("TOPLEFT", 0, -((index - 1) * 32))
		local display = tostring(record.name or "?")
		if current then
			display = display .. "  |cff7dffb0(you)|r"
		end
		row.name:SetText(display)
		local class = RAID_CLASS_COLORS and RAID_CLASS_COLORS[tostring(record.class or "")]
		if class then
			row.name:SetTextColor(class.r, class.g, class.b)
		else
			row.name:SetTextColor(T("text"))
		end
		local level = tonumber(record.level) or 0
		local cap = tonumber(record.cap) or 90
		row.level:SetText(tostring(level) .. " / " .. tostring(cap))
		if level >= cap then
			row.level:SetTextColor(T("gold"))
		else
			row.level:SetTextColor(T("textSoft"))
		end
		local rested = tonumber(record.restedPercent)
		if level >= cap then
			row.rested:SetText("Max level")
			row.rested:SetTextColor(T("gold"))
		elseif rested then
			row.rested:SetText(tostring(math.floor(rested + 0.5)) .. "%")
			if rested >= 100 then
				row.rested:SetTextColor(T("ok"))
			else
				row.rested:SetTextColor(T("textSoft"))
			end
		else
			row.rested:SetText("-")
			row.rested:SetTextColor(T("muted"))
		end
		row.ruleset:SetText(IW.Profiles and IW.Profiles:Get(record.profile).name or tostring(record.profile or "?"))
		row.seen:SetText(IW:FormatAgo(record.lastSeen))
		if row.remove then
			-- Current character keeps refreshing its snapshot, so hide Remove.
			row.remove.armed = nil
			row.remove:SetText("Remove")
			row.remove:SetShown(not current)
			if current then
				row.remove:Disable()
			else
				row.remove:Enable()
			end
		end
		if current then
			row:SetBackdropBorderColor(T("rowSelectedBorder"))
			row:SetBackdropColor(T("rowSelectedBg"))
		else
			row:SetBackdropBorderColor(T("rowBorder"))
			row:SetBackdropColor(T("rowBg"))
		end
	end
	for index = #records + 1, #self.charRows do
		self.charRows[index]:Hide()
	end
	self.charContent:SetHeight(math.max(1, #records * 32))
	self.charactersEmpty:SetShown(#records == 0)
	local profiles = {}
	for _, record in ipairs(records) do
		profiles[record.profile or "?"] = true
	end
	local profileCount = 0
	for _ in pairs(profiles) do
		profileCount = profileCount + 1
	end
	self.charactersSummary:SetText(tostring(#records) .. " character" .. (#records == 1 and "" or "s") .. " tracked  |  " .. tostring(profileCount) .. " ruleset" .. (profileCount == 1 and "" or "s") .. " played")
end

local CHANGE_CARD_GAP = 8
local CHANGE_CARD_HEADER = 54
local CHANGE_CARD_PAD = 14

function UI:LayoutChangeCards()
	if not self.changeCards or not self.changesContent then
		return
	end
	local y = 0
	for _, card in ipairs(self.changeCards) do
		card:ClearAllPoints()
		card:SetPoint("TOPLEFT", self.changesContent, "TOPLEFT", 0, -y)
		card:SetPoint("RIGHT", self.changesContent, "RIGHT", 0, 0)
		local height = card.expanded and card.expandedHeight or card.collapsedHeight
		card:SetHeight(height)
		if card.body then
			card.body:SetShown(card.expanded)
		end
		if card.chevron then
			card.chevron:SetText(card.expanded and "^" or "v")
		end
		if card.expanded then
			card:SetBackdropBorderColor(T("rowSelectedBorder"))
			card:SetBackdropColor(T("rowSelectedBg"))
		else
			card:SetBackdropBorderColor(T("rowBorder"))
			card:SetBackdropColor(T("rowBg"))
		end
		y = y + height + CHANGE_CARD_GAP
	end
	self.changesContent:SetHeight(math.max(1, y))
end

function UI:CreateChangeCard(parent, entry, isLatest)
	local width = math.max(200, parent:GetWidth() or 900)
	local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
	card:SetSize(width, CHANGE_CARD_HEADER)
	AddBackdrop(card, true, nil, "rowBg", "rowBorder")
	card.expanded = isLatest and true or false
	card.collapsedHeight = CHANGE_CARD_HEADER
	card.entry = entry

	local header = CreateFrame("Button", nil, card)
	header:SetPoint("TOPLEFT", 0, 0)
	header:SetPoint("TOPRIGHT", 0, 0)
	header:SetHeight(CHANGE_CARD_HEADER)
	header:EnableMouse(true)
	card.header = header

	local title = ThemedFont(MakeFont(header, "GameFontNormal", "Ironward " .. tostring(entry.version or "?")), "title")
	title:SetPoint("TOPLEFT", CHANGE_CARD_PAD, -10)
	card.title = title

	if isLatest then
		local badge = ThemedFont(MakeFont(header, "GameFontHighlightSmall", "Latest"), "ok")
		badge:SetPoint("LEFT", title, "RIGHT", 10, 0)
		card.badge = badge
	end

	local date = ThemedFont(MakeFont(header, "GameFontDisableSmall", tostring(entry.date or "")), "muted")
	date:SetPoint("TOPRIGHT", -28, -10)
	date:SetJustifyH("RIGHT")
	card.date = date

	local summary = ThemedFont(MakeFont(header, "GameFontDisableSmall", IW.Changelog:Summary(entry)), "textSoft")
	summary:SetPoint("TOPLEFT", CHANGE_CARD_PAD, -30)
	summary:SetPoint("RIGHT", header, "RIGHT", -28, 0)
	summary:SetWordWrap(false)
	card.summary = summary

	local chevron = ThemedFont(MakeFont(header, "GameFontNormal", "v"), "textSoft")
	chevron:SetPoint("RIGHT", -12, 0)
	chevron:SetJustifyH("RIGHT")
	card.chevron = chevron

	local body = CreateFrame("Frame", nil, card)
	body:SetPoint("TOPLEFT", 0, -CHANGE_CARD_HEADER)
	body:SetPoint("TOPRIGHT", 0, -CHANGE_CARD_HEADER)
	body:SetHeight(1)
	card.body = body

	local textWidth = math.max(160, width - (CHANGE_CARD_PAD * 2))
	local bodyY = 4
	for _, section in ipairs(IW.Changelog.sections) do
		local notes = IW.Changelog:NotesForKind(entry, section.key)
		if #notes > 0 then
			local heading = ThemedFont(MakeFont(body, "GameFontNormal", section.heading), section.colorKey or "gold")
			heading:SetPoint("TOPLEFT", CHANGE_CARD_PAD, -bodyY)
			bodyY = bodyY + 18
			for _, note in ipairs(notes) do
				local line = ThemedFont(MakeFont(body, "GameFontHighlightSmall", "- " .. tostring(note.text or "")), "textSoft")
				line:SetPoint("TOPLEFT", CHANGE_CARD_PAD, -bodyY)
				line:SetWidth(textWidth)
				line:SetWordWrap(true)
				line:SetSpacing(2)
				bodyY = bodyY + TextHeight(line, 14) + 5
			end
			bodyY = bodyY + 8
		end
	end
	body:SetHeight(math.max(1, bodyY))
	card.expandedHeight = CHANGE_CARD_HEADER + bodyY + 8

	header:SetScript("OnClick", function()
		card.expanded = not card.expanded
		UI:LayoutChangeCards()
	end)
	header:SetScript("OnEnter", function()
		if not card.expanded then
			card:SetBackdropBorderColor(T("buttonHoverBorder"))
			card:SetBackdropColor(T("buttonHoverBg"))
		end
	end)
	header:SetScript("OnLeave", function()
		if card.expanded then
			card:SetBackdropBorderColor(T("rowSelectedBorder"))
			card:SetBackdropColor(T("rowSelectedBg"))
		else
			card:SetBackdropBorderColor(T("rowBorder"))
			card:SetBackdropColor(T("rowBg"))
		end
	end)

	return card
end

function UI:BuildChanges()
	local tab = self.tabs.changes
	local installed = ThemedFont(MakeFont(tab, "GameFontHighlightSmall",
		("Installed: Ironward %s. Newest release first — click any card to expand or collapse."):format(tostring(IW.version or "?"))), "textSoft")
	installed:SetPoint("TOPLEFT", 0, -2)
	installed:SetWidth(920)
	installed:SetWordWrap(true)
	self.changesInstalled = installed

	self.changesScroll, self.changesContent = CreateScroll(tab, 0, -36, 940, 520)
	self.changeCards = {}
	for index, entry in ipairs(IW.Changelog:Recent(IW.Changelog.MAX_SHOWN)) do
		local card = self:CreateChangeCard(self.changesContent, entry, index == 1)
		self.changeCards[#self.changeCards + 1] = card
	end
	self:LayoutChangeCards()
end

function UI:RefreshChanges()
	if not self.changeCards then
		return
	end
	self:LayoutChangeCards()
end

function UI:BuildSettings()
	-- Rules & Settings: three equal top columns, then Custom + Reset.
	-- Tab body is ~940×570; 308×3 + 8×2 gaps = 940.
	local tab = self.tabs.settings
	local COL = { 14, 158 }
	local CHECK_W = 128
	local TOP_H = 210
	local GAP = 8
	local COL_W = 308

	-- Challenge: locked ruleset (or picker before lock) + short description.
	local challenge = MakePanel(tab, 0, 0, COL_W, TOP_H)
	MakePanelTitle(challenge, "CHALLENGE")
	self.profileDropdown = nil
	self.profileButton = nil
	self.profileLockedLabel = MakeFont(challenge, "GameFontNormal", "Iron Man")
	self.profileLockedLabel:SetPoint("TOPLEFT", 14, -38)
	self.profileLockedLabel:SetWidth(280)
	self.profileLockedLabel:SetTextColor(T("title"))
	self.profileLockedLabel:Hide()
	if UIDropDownMenu_Initialize and UIDropDownMenu_CreateInfo and UIDropDownMenu_AddButton then
		local drop = CreateFrame("Frame", "IronwardProfileDropdown", challenge, "UIDropDownMenuTemplate")
		drop:SetPoint("TOPLEFT", 0, -32)
		UIDropDownMenu_SetWidth(drop, 260)
		UIDropDownMenu_Initialize(drop, function(_, level)
			if IW:IsProfileLocked() then
				return
			end
			for _, profile in ipairs(IW.Profiles:All()) do
				local info = UIDropDownMenu_CreateInfo()
				info.text = profile.name
				info.func = function()
					if IW:IsProfileLocked() then
						return
					end
					IW:SetProfile(profile.key)
					UIDropDownMenu_SetText(drop, profile.name)
					UI:RefreshSettings()
				end
				UIDropDownMenu_AddButton(info, level)
			end
		end)
		self.profileDropdown = drop
	else
		local button = MakeButton(challenge, "Profile: Iron Man", 260, 24, function()
			if IW:IsProfileLocked() then
				return
			end
			local current = IW:CurrentProfile()
			local list = IW.Profiles:All()
			for index, profile in ipairs(list) do
				if profile.key == current.key then
					IW:SetProfile(list[index % #list + 1].key)
					UI:RefreshSettings()
					return
				end
			end
			IW:SetProfile("ironman")
			UI:RefreshSettings()
		end)
		button:SetPoint("TOPLEFT", 14, -36)
		self.profileButton = button
	end
	self.profileLockNote = MakeFont(challenge, "GameFontDisableSmall", "")
	self.profileLockNote:SetPoint("TOPLEFT", 14, -68)
	self.profileLockNote:SetWidth(280)
	self.profileLockNote:SetWordWrap(true)
	self.settingsProfileDescription = MakeFont(challenge, "GameFontHighlightSmall", "")
	self.settingsProfileDescription:SetPoint("TOPLEFT", 14, -98)
	self.settingsProfileDescription:SetWidth(280)
	self.settingsProfileDescription:SetWordWrap(true)

	-- Breach feedback: private to you (sound / banner / chat print).
	local alerts = MakePanel(tab, COL_W + GAP, 0, COL_W, TOP_H)
	MakePanelTitle(alerts, "ALERTS")
	self.alertSoundCheck = CreateCheck(alerts, "Alert sound", COL[1], -36, function(value)
		IW.db.settings.alertSound = value
	end, CHECK_W)
	self.bannerCheck = CreateCheck(alerts, "Screen banner", COL[2], -36, function(value)
		IW.db.settings.banner = value
	end, CHECK_W)
	self.chatAlertsCheck = CreateCheck(alerts, "Chat warnings", COL[1], -62, function(value)
		IW.db.settings.chatAlerts = value
	end, CHECK_W)
	self.auctionatorCheck = CreateCheck(alerts, "Auctionator prices", COL[2], -62, function(value)
		IW.db.settings.auctionator = value
		IW.upgrades = IW.Upgrades
		if IW.Upgrades then
			IW.Upgrades:Refresh()
		end
	end, 140)
	local testAlert = MakeButton(alerts, "Test alert", 100, 22, function()
		UI:TestAlert()
	end)
	testAlert:SetPoint("TOPLEFT", 14, -100)
	local testToast = MakeButton(alerts, "Test toast", 100, 22, function()
		UI:TestToast()
	end)
	testToast:SetPoint("LEFT", testAlert, "RIGHT", 8, 0)
	local alertHint = MakeFont(alerts, "GameFontDisableSmall", "Banner and sound fire on rule breaches. Chat warnings also print achievements.")
	alertHint:SetPoint("TOPLEFT", 14, -136)
	alertHint:SetWidth(280)
	alertHint:SetWordWrap(true)

	-- HUD, minimap, and theme share one column (fills the old Announce hole).
	local interface = MakePanel(tab, (COL_W + GAP) * 2, 0, COL_W, TOP_H)
	MakePanelTitle(interface, "INTERFACE")
	self.hudShowCheck = CreateCheck(interface, "Show dashboard", COL[1], -36, function(value)
		IW.db.settings.showHud = value
		UI:ShowHUD(value)
	end, CHECK_W)
	self.hudLockCheck = CreateCheck(interface, "Lock dashboard", COL[2], -36, function(value)
		IW.db.settings.hudLocked = value
		UI:RefreshHUD()
	end, CHECK_W)
	self.minimapCheck = CreateCheck(interface, "Minimap button", COL[1], -62, function(value)
		IW.db.settings.showMinimap = value
		UI:RefreshMinimap()
	end, CHECK_W)
	local resetPositions = MakeButton(interface, "Reset positions", 120, 22, function()
		IW:ResetUI()
	end)
	resetPositions:SetPoint("TOPLEFT", COL[2], -60)
	local scaleLabel = MakeFont(interface, "GameFontDisableSmall", "Scale")
	scaleLabel:SetPoint("TOPLEFT", 14, -96)
	self.hudScale = CreateFrame("Slider", nil, interface, "OptionsSliderTemplate")
	self.hudScale:SetPoint("LEFT", scaleLabel, "RIGHT", 8, 0)
	self.hudScale:SetSize(150, 16)
	self.hudScale:SetMinMaxValues(0.70, 1.40)
	self.hudScale:SetValueStep(0.05)
	self.hudScale:SetObeyStepOnDrag(true)
	if self.hudScale.Text then
		self.hudScale.Text:SetText("")
	end
	if self.hudScale.Low then
		self.hudScale.Low:SetText("")
	end
	if self.hudScale.High then
		self.hudScale.High:SetText("")
	end
	self.hudScale:SetScript("OnValueChanged", function(_, value)
		IW.db.settings.hudScale = math.max(0.70, math.min(1.40, tonumber(value) or 1))
		UI:RefreshHUD()
		if UI.hudScaleText then
			UI.hudScaleText:SetText(tostring(math.floor((IW.db.settings.hudScale or 1) * 100 + 0.5)) .. "%")
		end
	end)
	self.hudScaleText = MakeFont(interface, "GameFontDisableSmall", "100%")
	self.hudScaleText:SetPoint("LEFT", self.hudScale, "RIGHT", 8, 0)

	self.themeDropdown = nil
	self.themeButton = nil
	if UIDropDownMenu_Initialize and UIDropDownMenu_CreateInfo and UIDropDownMenu_AddButton then
		local drop = CreateFrame("Frame", "IronwardThemeDropdown", interface, "UIDropDownMenuTemplate")
		drop:SetPoint("TOPLEFT", 0, -120)
		UIDropDownMenu_SetWidth(drop, 260)
		UIDropDownMenu_Initialize(drop, function(_, level)
			for _, option in ipairs(IW.Theme:Options()) do
				local info = UIDropDownMenu_CreateInfo()
				info.text = option.label
				info.checked = ((IW.db.settings.theme or "blizzard") == option.key)
				info.func = function()
					IW.Theme:Set(option.key)
					UIDropDownMenu_SetText(drop, IW.Theme:Label(IW.Theme:Selected()))
				end
				UIDropDownMenu_AddButton(info, level)
			end
		end)
		self.themeDropdown = drop
	else
		self.themeButton = MakeButton(interface, "Theme: Blizzard (Dragonflight)", 260, 24, function()
			local options = IW.Theme:Options()
			local current = IW.Theme:Selected()
			for index, option in ipairs(options) do
				if option.key == current then
					IW.Theme:Set(options[index % #options + 1].key)
					self.themeButton:SetText("Theme: " .. IW.Theme:Label(IW.Theme:Selected()))
					return
				end
			end
		end)
		self.themeButton:SetPoint("TOPLEFT", 14, -124)
	end
	local themeHint = MakeFont(interface, "GameFontDisableSmall", "Theme covers hub, toast, and panels.")
	themeHint:SetPoint("TOPLEFT", 14, -164)
	themeHint:SetWidth(280)

	-- Custom profile only. Presets ignore these switches.
	local bottomY = -(TOP_H + GAP)
	local bottomH = 350
	local custom = MakePanel(tab, 0, bottomY, 628, bottomH)
	MakePanelTitle(custom, "CUSTOM RULES")
	self.customNote = MakeFont(custom, "GameFontDisableSmall", "")
	self.customNote:SetPoint("TOPLEFT", 14, -30)
	self.customNote:SetWidth(400)
	self.customNote:SetWordWrap(true)
	self.qualityButton = MakeButton(custom, "Quality cap: Uncommon", 200, 22, function()
		local value = (tonumber(IW.charDB.customRules.maxQuality) or 2) + 1
		if value > 4 then
			value = 1
		end
		IW.Profiles:SetCustomRule("maxQuality", value)
		UI:RefreshSettings()
	end)
	self.qualityButton:SetPoint("TOPRIGHT", -14, -28)
	self.customChecks = {}
	-- Three columns so the taller panel doesn't feel sparse.
	local customDefs = {
		{ "banGems", "Ban sockets/gems", 14, -62 },
		{ "banEnchants", "Ban enchants", 14, -86 },
		{ "requireGreenBy20", "Green required by 20", 14, -110 },
		{ "allowProfessions", "Allow professions", 14, -134 },
		{ "allowFood", "Allow food buffs", 14, -158 },
		{ "allowPotions", "Allow potions", 14, -182 },
		{ "allowFlasks", "Allow flasks/elixirs", 14, -206 },
		{ "allowHealthstone", "Allow Healthstones", 14, -230 },
		{ "allowGroups", "Allow groups", 220, -62 },
		{ "allowDungeons", "Allow dungeons", 220, -86 },
		{ "allowRaids", "Allow raids", 220, -110 },
		{ "allowScenarios", "Allow scenarios/delves", 220, -134 },
		{ "allowPvP", "Allow BGs/arenas", 220, -158 },
		{ "limitQuests", "Limit quest turn-ins", 220, -182 },
		{ "noKills", "Pacifist: no kills", 220, -206 },
	}
	for _, definition in ipairs(customDefs) do
		local field, label, x, y = definition[1], definition[2], definition[3], definition[4]
		self.customChecks[field] = CreateCheck(custom, label, x, y, function(value)
			IW.Profiles:SetCustomRule(field, value)
		end, 190)
	end
	local customSide = MakeFont(custom, "GameFontDisableSmall", "Presets follow wowchallenges.com. Edits rescan gear and activities immediately. Custom switches only apply when the Custom challenge is locked in.")
	customSide:SetPoint("TOPLEFT", 430, -62)
	customSide:SetWidth(180)
	customSide:SetWordWrap(true)

	-- Account wipe stays isolated from layout reset.
	local danger = MakePanel(tab, 640, bottomY, 300, bottomH)
	MakePanelTitle(danger, "RESET")
	local dangerHint = MakeFont(danger, "GameFontDisableSmall", "Wipes tracked characters, earned achievements, and this character's challenge progress. Theme and window layout stay.")
	dangerHint:SetPoint("TOPLEFT", 14, -40)
	dangerHint:SetWidth(272)
	dangerHint:SetWordWrap(true)
	local fullReset = MakeButton(danger, "Full reset", 200, 28, function(button)
		if button.armed then
			button.armed = nil
			button:SetText("Full reset")
			IW:FactoryReset()
		else
			button.armed = true
			button:SetText("Sure? Wipe all")
			IW:After(5, function()
				if button.armed then
					button.armed = nil
					button:SetText("Full reset")
				end
			end)
		end
	end)
	fullReset:SetPoint("TOPLEFT", 14, -120)
	local dangerNote = MakeFont(danger, "GameFontDisableSmall", "Two-step confirm. Click again within 5 seconds.")
	dangerNote:SetPoint("TOPLEFT", 14, -164)
	dangerNote:SetWidth(272)
	dangerNote:SetWordWrap(true)
end

function UI:RefreshSettings()
	if not self.qualityButton then
		return
	end
	local profile = IW:CurrentProfile()
	local locked = IW:IsProfileLocked()
	if self.profileDropdown then
		if locked then
			self.profileDropdown:Hide()
		else
			self.profileDropdown:Show()
			if UIDropDownMenu_SetText then
				UIDropDownMenu_SetText(self.profileDropdown, profile.name)
			end
			if UIDropDownMenu_EnableDropDown then
				UIDropDownMenu_EnableDropDown(self.profileDropdown)
			end
		end
	end
	if self.profileButton then
		self.profileButton:SetShown(not locked)
		self.profileButton:SetText("Profile: " .. profile.name)
	end
	if self.profileLockedLabel then
		self.profileLockedLabel:SetShown(locked)
		self.profileLockedLabel:SetText(profile.name .. "  (locked)")
		self.profileLockedLabel:SetTextColor(T("title"))
	end
	if self.profileLockNote then
		if locked then
			self.profileLockNote:SetText("Locked for this character.")
		else
			self.profileLockNote:SetText("Lock on the challenge picker. Above level 20, Lock needs a clean rules check for the selected preset. Switching is blocked after lock.")
		end
	end
	if self.themeDropdown and UIDropDownMenu_SetText then
		UIDropDownMenu_SetText(self.themeDropdown, IW.Theme:Label(IW.Theme:Selected()))
	end
	if self.themeButton then
		self.themeButton:SetText("Theme: " .. IW.Theme:Label(IW.Theme:Selected()))
	end
	self.settingsProfileDescription:SetText(profile.description or "")
	local quality = profile.custom and (tonumber(IW.charDB.customRules.maxQuality) or 2) or IW:MaxQuality()
	self.qualityButton:SetText("Quality: " .. IW:QualityName(quality))
	if profile.custom then
		self.qualityButton:Enable()
	else
		self.qualityButton:Disable()
	end
	if self.customNote then
		self.customNote:SetText(profile.custom
			and "Custom is active — these switches apply now."
			or "Saved per character. Only used when the Custom challenge is active.")
	end
	if self.alertSoundCheck then
		self.alertSoundCheck:SetChecked(IW.db.settings.alertSound ~= false)
		self.bannerCheck:SetChecked(IW.db.settings.banner ~= false)
		if self.chatAlertsCheck then
			self.chatAlertsCheck:SetChecked(IW.db.settings.chatAlerts == true)
		end
		self.auctionatorCheck:SetChecked(IW.db.settings.auctionator ~= false)
		self.hudShowCheck:SetChecked(IW.db.settings.showHud ~= false)
		self.hudLockCheck:SetChecked(IW.db.settings.hudLocked == true)
		self.minimapCheck:SetChecked(IW.db.settings.showMinimap ~= false)
	end
	if self.hudScale then
		self.hudScale:SetValue(IW.db.settings.hudScale or 1)
		self.hudScaleText:SetText(tostring(math.floor((IW.db.settings.hudScale or 1) * 100 + 0.5)) .. "%")
	end
	local customActive = profile.custom
	for field, check in pairs(self.customChecks or {}) do
		local value = IW.charDB.customRules[field]
		if value == nil then
			value = IW.CHAR_DEFAULTS.customRules[field]
		end
		check:SetChecked(value == true)
		SetCheckEnabled(check, customActive)
	end
end

function UI:CreateHUD()
	if self.hud then
		return self.hud
	end
	-- Compact always-on status dashboard: challenge, level, traffic-light
	-- status, and the active warning lines. Click opens the hub; right-click
	-- opens Rules & Settings. Drag when unlocked.
	local hud = CreateFrame("Frame", "IronwardHUD", UIParent, "BackdropTemplate")
	hud:SetSize(280, 140)
	hud:SetFrameStrata("MEDIUM")
	hud:SetClampedToScreen(true)
	hud:SetMovable(true)
	hud:EnableMouse(true)
	hud:RegisterForDrag("LeftButton")
	hud:SetScript("OnMouseDown", function(frame)
		frame.moved = false
	end)
	hud:SetScript("OnDragStart", function(frame)
		if not IW.db.settings.hudLocked then
			frame:StartMoving()
		end
	end)
	hud:SetScript("OnDragStop", function(frame)
		frame:StopMovingOrSizing()
		local point, _, relativePoint, x, y = frame:GetPoint(1)
		if point and relativePoint then
			IW.charDB.hudPoint = { point, relativePoint, x or 0, y or 0 }
		end
		frame.moved = true
	end)
	hud:SetScript("OnMouseUp", function(frame, button)
		if frame.moved then
			return
		end
		if button == "LeftButton" then
			UI:OpenTab("overview")
		elseif button == "RightButton" then
			UI:OpenTab("settings")
		end
	end)
	AddBackdrop(hud, true, "tooltip", "hudBg", "hudBorder")

	-- Status stripe: green / yellow / red, refreshed with GetStatus().
	local accent = hud:CreateTexture(nil, "ARTWORK")
	accent:SetPoint("TOPLEFT", 2, -2)
	accent:SetPoint("BOTTOMLEFT", 2, 2)
	accent:SetWidth(4)
	accent:SetColorTexture(T("ok"))
	self.hudAccent = accent

	local icon = hud:CreateTexture(nil, "ARTWORK")
	icon:SetTexture(IW:ProfileLogo())
	icon:SetSize(36, 36)
	icon:SetPoint("TOPLEFT", 16, -12)
	if icon.SetMask then
		pcall(icon.SetMask, icon, "Interface\\CharacterFrame\\TempPortraitAlphaMask")
	end
	self.hudIcon = icon

	self.hudProfile = MakeFont(hud, "GameFontNormal", "Iron Man")
	self.hudProfile:SetPoint("TOPLEFT", 62, -12)
	self.hudProfile:SetTextColor(T("title"))
	self.hudProfile:SetWidth(150)

	-- Pill-style status badge under the challenge name (mockup layout).
	self.hudStatus = MakeFont(hud, "GameFontNormalSmall", "OK")
	self.hudStatus:SetPoint("TOPLEFT", 62, -34)

	self.hudLevel = MakeFont(hud, "GameFontDisableSmall", "Level 1")
	self.hudLevel:SetPoint("TOPLEFT", 62, -52)

	self.hudWarnings = MakeFont(hud, "GameFontHighlightSmall", "|cff4ef284• No active warnings|r")
	self.hudWarnings:SetPoint("TOPLEFT", 16, -78)
	self.hudWarnings:SetPoint("BOTTOMRIGHT", -12, 24)
	self.hudWarnings:SetJustifyV("TOP")
	self.hudWarnings:SetWordWrap(true)

	self.hudHint = MakeFont(hud, "GameFontDisableSmall", "Draggable  |  Click: hub  |  Right-click: settings")
	self.hudHint:SetPoint("BOTTOMLEFT", 16, 8)

	self.hud = hud
	return hud
end

function UI:RefreshHUD()
	if not self.hud then
		return
	end
	local status = IW:GetStatus()
	local color = self:StatusColor(status)
	local warnings = IW:GetWarnings()
	local level = IW:PlayerLevel() or (IW.charDB.stats and IW.charDB.stats.level) or 1

	self.hudProfile:SetText(IW:ProfileName())
	self.hudLevel:SetText("Level " .. tostring(level))
	self.hudStatus:SetText(IW:StatusLabel())
	self.hudStatus:SetTextColor(color[1], color[2], color[3])
	if self.hudAccent then
		self.hudAccent:SetColorTexture(color[1], color[2], color[3], 1)
	end
	if self.hud then
		self.hud:SetBackdropBorderColor(color[1], color[2], color[3], 1)
	end

	if #warnings == 0 then
		self.hudWarnings:SetText("|cff4ef284• No active warnings|r")
	else
		local lines = {}
		local limit = math.min(3, #warnings)
		for index = 1, limit do
			local warning = warnings[index]
			local tint = warning.severity == "red" and "|cffff5a52" or "|cffffd24a"
			lines[#lines + 1] = tint .. "• " .. tostring(warning.message or "") .. "|r"
		end
		if #warnings > limit then
			lines[#lines + 1] = "|cff93a3ad+" .. tostring(#warnings - limit) .. " more|r"
		end
		self.hudWarnings:SetText(table.concat(lines, "\n"))
	end

	-- Grow a little when there are several warnings; stay compact otherwise.
	local height = (#warnings == 0 and 118) or (124 + math.min(3, #warnings) * 16)
	self.hud:SetHeight(height)
	self.hud:SetMovable(not IW.db.settings.hudLocked)
	self.hud:SetScale(math.max(0.70, math.min(1.40, tonumber(IW.db.settings.hudScale) or 1)))
	self.hud:SetShown(IW.db.settings.showHud ~= false)
	if IW.db.settings.hudLocked then
		self.hudHint:SetText("Locked  |  Click: hub  |  Right-click: settings")
	else
		self.hudHint:SetText("Draggable  |  Click: hub  |  Right-click: settings")
	end
end

function UI:ShowHUD(show)
	local hud = self.hud
	if not hud then
		local ok, created = pcall(self.CreateHUD, self)
		hud = ok and created or nil
	end
	if not hud then
		IW:ReportError("status dashboard could not be created", "UI.ShowHUD")
		return
	end
	hud:SetShown(show == true)
	if self.hudShowCheck then
		self.hudShowCheck:SetChecked(show == true)
	end
end

local function PickerLogoPath(key)
	local profile = key and IW.Profiles:Get(key) or IW:CurrentProfile()
	if profile and profile.logo then
		return IW.media .. "Logos\\" .. profile.logo
	end
	return IW.media .. "IronwardLogo.tga"
end

function UI:RestyleProfilePicker()
	local picker = self.profilePicker
	if not picker then
		return
	end
	local art = IW.Theme:UsesArt()
	-- Match the hub: PortraitFrameTemplate's metal ring needs a badge in the
	-- hole and a title that clears the 62px portrait + 21px title bar.
	local titleX, titleY, hintX, hintY = 70, -4, 71, -26
	local listY, closeX, closeY = -78, 1, 0
	local contentWidth = 516
	if not art then
		titleX, titleY, hintX, hintY = 82, -18, 84, -44
		listY, closeX, closeY = -90, -4, -4
	end
	if picker.logo then
		picker.logo:ClearAllPoints()
		if art then
			picker.logo:SetSize(60, 60)
			picker.logo:SetPoint("TOPLEFT", -5, 7)
		else
			picker.logo:SetSize(48, 48)
			picker.logo:SetPoint("TOPLEFT", 20, -13)
		end
	end
	if picker.title then
		picker.title:ClearAllPoints()
		picker.title:SetPoint("TOPLEFT", titleX, titleY)
	end
	if picker.hint then
		picker.hint:ClearAllPoints()
		picker.hint:SetPoint("TOPLEFT", hintX, hintY)
		picker.hint:SetWidth(contentWidth - (hintX - 22))
	end
	if picker.close then
		picker.close:ClearAllPoints()
		picker.close:SetPoint("TOPRIGHT", closeX, closeY)
	end
	if picker.list then
		picker.list:ClearAllPoints()
		picker.list:SetPoint("TOPLEFT", 18, listY)
	end
	if picker.description and picker.list then
		picker.description:ClearAllPoints()
		picker.description:SetPoint("TOPLEFT", picker.list, "BOTTOMLEFT", 4, -10)
		picker.description:SetWidth(contentWidth)
	end
	if picker.blockers and picker.description then
		picker.blockers:ClearAllPoints()
		picker.blockers:SetPoint("TOPLEFT", picker.description, "BOTTOMLEFT", 0, -8)
		picker.blockers:SetWidth(contentWidth)
	end
end

function UI:RefreshProfilePickerEligibility()
	local picker = self.profilePicker
	if not picker or not picker.selectedKey then
		return
	end
	local report = IW.Rules and IW.Rules.EvaluateLockEligibility
		and IW.Rules:EvaluateLockEligibility(picker.selectedKey)
	picker.lockReport = report
	local gated = IW:LockRequiresCleanRules()
	local blocked = report and report.blocked
	if picker.blockers then
		if not gated then
			picker.blockers:SetText("|cff8aa0adBelow level " .. tostring(IW.LOCK_GATE_LEVEL or 20)
				.. ": you can lock now. Fix any rule breaches when you can.|r")
			picker.blockers:SetTextColor(T("textSoft"))
		elseif blocked and report.blockers and #report.blockers > 0 then
			local lines = {}
			local maxLines = math.min(6, #report.blockers)
			for index = 1, maxLines do
				lines[#lines + 1] = "• " .. report.blockers[index]
			end
			if #report.blockers > maxLines then
				lines[#lines + 1] = "• …and " .. tostring(#report.blockers - maxLines) .. " more"
			end
			picker.blockers:SetText("|cffff6b6bCannot lock yet:|r\n" .. table.concat(lines, "\n"))
			picker.blockers:SetTextColor(1, 0.45, 0.4)
		else
			picker.blockers:SetText("|cff6dcf8aReady to lock — this character passes "
				.. (report and report.profileName or "the selected") .. " rules.|r")
			picker.blockers:SetTextColor(T("ok"))
		end
	end
	if picker.warn then
		if gated then
			picker.warn:SetText("Above level " .. tostring(IW.LOCK_GATE_LEVEL or 20)
				.. ", your character must pass all active rules for the selected challenge before you can lock it. Decide later keeps a provisional ruleset.")
		else
			picker.warn:SetText("Decide later keeps the provisional ruleset until you lock one. From level 10, register on wowchallenges.com for the community leaderboard (not a sponsor — that site is why Ironward exists).")
		end
	end
	if picker.confirm then
		if picker.selectedKey and not blocked then
			picker.confirm:Enable()
			if picker.confirm.iwAccent then
				StyleAccentButton(picker.confirm, false)
			end
		else
			picker.confirm:Disable()
			if picker.confirm.iwAccent then
				picker.confirm:SetBackdropBorderColor(T("dim"))
				picker.confirm:SetBackdropColor(T("buttonBg"))
				if picker.confirm.label then
					picker.confirm.label:SetTextColor(T("dim"))
				end
			end
		end
	end
end

function UI:SelectProfilePicker(key)
	local picker = self.profilePicker
	if not picker then
		return
	end
	local profile = IW.Profiles:Get(key) or IW:CurrentProfile()
	picker.selectedKey = profile and profile.key or nil
	for _, row in ipairs(picker.rows or {}) do
		SetSmallButtonSelected(row, row.profileKey == picker.selectedKey)
	end
	if picker.description then
		picker.description:SetText(profile and (profile.description or "") or "")
	end
	if picker.logo then
		picker.logo:SetTexture(PickerLogoPath(picker.selectedKey))
	end
	self:RefreshProfilePickerEligibility()
end

function UI:CreateProfilePicker()
	if self.profilePicker then
		return self.profilePicker
	end
	-- Compact dialog: solo + team ruleset rows, a short description, then footer.
	-- Window chrome matches the hub, so RestyleProfilePicker keeps the portrait
	-- ring filled and the title clear of Blizzard's metal header.
	local frame = CreateFrame("Frame", "IronwardProfilePicker", UIParent, "BackdropTemplate")
	local profileCount = #(IW.Profiles:All())
	local listHeight = 20 + (profileCount * 34)
	-- Height is finalized after blockers/footer widgets are created.
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("FULLSCREEN_DIALOG")
	frame:SetFrameLevel(250)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:SetClampedToScreen(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:Hide()
	AddBackdrop(frame, nil, "window")
	self.profilePicker = frame

	local logo = frame:CreateTexture(nil, "ARTWORK", nil, 2)
	logo:SetTexture(PickerLogoPath("ironman"))
	if logo.SetMask then
		pcall(logo.SetMask, logo, "Interface\\CharacterFrame\\TempPortraitAlphaMask")
	end
	frame.logo = logo

	local title = MakeFont(frame, "GameFontNormalLarge", "CHOOSE YOUR CHALLENGE")
	title:SetTextColor(T("title"))
	frame.title = title

	local hint = MakeFont(frame, "GameFontDisableSmall", "Pick a ruleset for this character. Once locked, it cannot be switched. Above level 20, Lock requires a clean rules check.")
	hint:SetWordWrap(true)
	frame.hint = hint

	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetScript("OnClick", function()
		frame:Hide()
	end)
	frame.close = close

	local list = CreateFrame("Frame", nil, frame, "BackdropTemplate")
	list:SetSize(524, listHeight)
	AddBackdrop(list, true, nil, "rowBg", "rowBorder")
	frame.list = list

	frame.rows = {}
	local y = -10
	for _, profile in ipairs(IW.Profiles:All()) do
		local row = MakeSmallButton(list, profile.name, 500, 28, function()
			UI:SelectProfilePicker(profile.key)
		end)
		row:SetPoint("TOPLEFT", 12, y)
		row.profileKey = profile.key
		local icon = row:CreateTexture(nil, "ARTWORK")
		icon:SetSize(20, 20)
		icon:SetPoint("LEFT", 8, 0)
		icon:SetTexture(PickerLogoPath(profile.key))
		if icon.SetMask then
			pcall(icon.SetMask, icon, "Interface\\CharacterFrame\\TempPortraitAlphaMask")
		end
		row.icon = icon
		if row.label then
			row.label:ClearAllPoints()
			row.label:SetPoint("LEFT", 36, 0)
			row.label:SetJustifyH("LEFT")
		end
		frame.rows[#frame.rows + 1] = row
		y = y - 34
	end

	local description = MakeFont(frame, "GameFontHighlightSmall", "")
	description:SetWordWrap(true)
	description:SetTextColor(T("textSoft"))
	description:SetHeight(48)
	frame.description = description

	local blockers = MakeFont(frame, "GameFontHighlightSmall", "")
	blockers:SetWordWrap(true)
	blockers:SetJustifyV("TOP")
	blockers:SetHeight(96)
	frame.blockers = blockers

	local confirm = MakeAccentButton(frame, "Lock challenge", 172, 30, function()
		local key = frame.selectedKey
		if not key then
			return
		end
		if IW:ConfirmProfile(key) then
			frame:Hide()
			UI:RefreshSettings()
			UI:Refresh()
			UI:RefreshLogo()
		else
			UI:RefreshProfilePickerEligibility()
		end
	end)
	confirm:SetPoint("BOTTOMLEFT", 22, 18)
	frame.confirm = confirm

	local rescan = MakeSmallButton(frame, "Rescan", 96, 30, function()
		if IW.Rules and IW.Rules.CheckAll then
			-- Live scan for the provisional profile, then re-evaluate selection.
			IW.Rules:CheckAll()
		end
		UI:RefreshProfilePickerEligibility()
	end)
	rescan:SetPoint("LEFT", confirm, "RIGHT", 8, 0)
	frame.rescan = rescan

	local later = MakeSmallButton(frame, "Decide later", 128, 30, function()
		frame:Hide()
	end)
	later:SetPoint("BOTTOMRIGHT", -22, 18)
	frame.later = later

	local warn = MakeFont(frame, "GameFontDisableSmall", "Above level 20, your character must pass all active rules for the selected challenge before you can lock it.")
	warn:SetPoint("BOTTOMLEFT", confirm, "TOPLEFT", 0, 10)
	warn:SetPoint("BOTTOMRIGHT", later, "TOPRIGHT", 0, 10)
	warn:SetHeight(40)
	warn:SetWordWrap(true)
	warn:SetJustifyV("BOTTOM")
	frame.warn = warn

	-- Extra chrome for description + blocker list under the ruleset rows.
	frame:SetSize(560, 360 + listHeight)

	self:RestyleProfilePicker()

	if UISpecialFrames then
		table.insert(UISpecialFrames, "IronwardProfilePicker")
	end

	return frame
end

function UI:ShowProfilePicker()
	if IW:IsProfileLocked() then
		return
	end
	local picker = self.profilePicker
	if not picker then
		local ok, created = pcall(self.CreateProfilePicker, self)
		picker = ok and created or nil
	end
	if not picker then
		IW:ReportError("challenge picker could not be created", "UI.ShowProfilePicker")
		return
	end
	local current = IW:CurrentProfile()
	self:RestyleProfilePicker()
	self:SelectProfilePicker(current and current.key or "ironman")
	picker:Show()
	picker:Raise()
end

-- Clipboard APIs are forbidden for addons. Offer a focused edit box so the
-- player can Ctrl+C the URL themselves.
function UI:ShowWowChallengesLink(url)
	url = tostring(url or IW.WOWCHALLENGES_URL or "https://wowchallenges.com/")
	local frame = self.wowChallengesLink
	if not frame then
		frame = CreateFrame("Frame", "IronwardWowChallengesLink", UIParent, "BackdropTemplate")
		frame:SetSize(420, 140)
		frame:SetPoint("CENTER")
		frame:SetFrameStrata("FULLSCREEN_DIALOG")
		frame:SetFrameLevel(300)
		frame:EnableMouse(true)
		frame:SetMovable(true)
		frame:RegisterForDrag("LeftButton")
		frame:SetScript("OnDragStart", frame.StartMoving)
		frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
		AddBackdrop(frame, false, "dialog", "panelBg", "panelBorder")
		frame.title = MakeFont(frame, "GameFontNormal", "wowchallenges.com")
		frame.title:SetPoint("TOPLEFT", 16, -14)
		frame.title:SetTextColor(T("title"))
		frame.note = MakeFont(frame, "GameFontDisableSmall", "Select the link and press Ctrl+C, then paste in a browser. Addons cannot write the clipboard.")
		frame.note:SetPoint("TOPLEFT", 16, -36)
		frame.note:SetWidth(388)
		frame.note:SetWordWrap(true)
		local edit = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
		edit:SetAutoFocus(false)
		edit:SetSize(380, 24)
		edit:SetPoint("TOPLEFT", 20, -72)
		edit:SetFontObject("GameFontHighlight")
		edit:SetScript("OnEscapePressed", function(self)
			self:ClearFocus()
			frame:Hide()
		end)
		edit:SetScript("OnEnterPressed", function(self)
			self:HighlightText()
		end)
		frame.edit = edit
		local close = MakeButton(frame, "Close", 80, 22, function()
			frame:Hide()
		end)
		close:SetPoint("BOTTOMRIGHT", -16, 14)
		local selectAll = MakeButton(frame, "Select all", 100, 22, function()
			frame.edit:SetFocus()
			frame.edit:HighlightText()
		end)
		selectAll:SetPoint("RIGHT", close, "LEFT", -8, 0)
		if UISpecialFrames then
			table.insert(UISpecialFrames, "IronwardWowChallengesLink")
		end
		self.wowChallengesLink = frame
	end
	if frame.iwBackdrop and StyleBackdrop then
		StyleBackdrop(frame)
	end
	frame.edit:SetText(url)
	frame:Show()
	frame:Raise()
	frame.edit:SetFocus()
	frame.edit:HighlightText()
	IW:Print(url .. " — Ctrl+C from the link box (addons cannot copy for you).")
end

function UI:CreateBanner()
	if self.banner then
		return
	end
	local banner = CreateFrame("Frame", "IronwardBanner", UIParent)
	banner:SetSize(760, 86)
	banner:SetPoint("TOP", UIParent, "TOP", 0, -150)
	banner:SetFrameStrata("FULLSCREEN_DIALOG")
	banner:SetClampedToScreen(true)
	banner:Hide()
	local background = ThemedTexture(banner:CreateTexture(nil, "BACKGROUND"), "bannerBg")
	background:SetAllPoints()
	background:SetColorTexture(T("bannerBg"))
	banner.background = background
	-- The banner accent follows the alert severity, so ApplyTheme sets it from
	-- banner.severity instead of a fixed palette key.
	banner.accent = banner:CreateTexture(nil, "ARTWORK")
	banner.accent:SetPoint("TOPLEFT")
	banner.accent:SetPoint("TOPRIGHT")
	banner.accent:SetHeight(4)
	banner.accent:SetColorTexture(T("red"))
	banner.title = MakeFont(banner, "GameFontNormalSmall", "IRONWARD PATROL")
	banner.title:SetPoint("TOPLEFT", 16, -10)
	banner.title:SetTextColor(T("muted"))
	banner.text = MakeFont(banner, "GameFontNormalLarge", "")
	banner.text:SetPoint("TOPLEFT", 16, -30)
	banner.text:SetPoint("BOTTOMRIGHT", -16, 12)
	banner.text:SetJustifyH("CENTER")
	banner.text:SetJustifyV("MIDDLE")
	banner.text:SetWordWrap(true)
	banner:SetScript("OnUpdate", function(self, elapsed)
		self.elapsed = (self.elapsed or 0) + elapsed
		if self.elapsed > 5.5 then
			self:Hide()
		elseif self.elapsed > 4.7 then
			self:SetAlpha((5.5 - self.elapsed) / 0.8)
		else
			self:SetAlpha(1)
		end
	end)
	self.banner = banner
end

function UI:ShowBanner(message, severity)
	if not self.banner then
		return
	end
	local red = severity == "red"
	self.banner.severity = red and "red" or "yellow"
	if red then
		self.banner.accent:SetColorTexture(T("red"))
		self.banner.text:SetTextColor(T("red"))
	else
		self.banner.accent:SetColorTexture(T("yellow"))
		self.banner.text:SetTextColor(T("yellow"))
	end
	self.banner.text:SetText(message)
	self.banner.elapsed = 0
	self.banner:SetAlpha(1)
	self.banner:Show()
end

function UI:TestAlert()
	self:ShowBanner("Ironward test alert. A real breach would appear here.", "red")
	IW:PlayAlert("red")
end

function UI:CreateToast()
	if self.toast then
		return
	end
	local toast = CreateFrame("Frame", "IronwardAchievementToast", UIParent, "BackdropTemplate")
	toast:SetSize(480, 112)
	toast:SetPoint("TOP", UIParent, "TOP", 0, -100)
	toast:SetFrameStrata("FULLSCREEN_DIALOG")
	toast:SetClampedToScreen(true)
	toast:SetFrameLevel(1000)
	toast:EnableMouse(true)
	toast:Hide()
	-- Flat gold-border card for painted themes; Blizzard keeps recessed panel art.
	AddBackdrop(toast, true, "panel", "toastBg", "toastBorder")
	toast.glow = toast:CreateTexture(nil, "BACKGROUND")
	toast.glow:SetPoint("TOPLEFT", 2, -2)
	toast.glow:SetPoint("BOTTOMRIGHT", -2, 2)
	ThemedTexture(toast.glow, "toastGlow"):SetColorTexture(T("toastGlow"))
	toast.icon = toast:CreateTexture(nil, "ARTWORK")
	toast.icon:SetTexture("Interface\\Icons\\INV_Misc_Trophy_Argent")
	toast.icon:SetSize(72, 72)
	toast.icon:SetPoint("LEFT", 18, 0)
	if toast.icon.SetMask then
		pcall(toast.icon.SetMask, toast.icon, "Interface\\CharacterFrame\\TempPortraitAlphaMask")
	end
	toast.title = MakeFont(toast, "GameFontNormalSmall", "ACHIEVEMENT EARNED")
	toast.title:SetPoint("TOPLEFT", 108, -18)
	toast.title:SetTextColor(T("toastTitle"))
	toast.name = MakeFont(toast, "GameFontNormalLarge", "")
	toast.name:SetPoint("TOPLEFT", 108, -38)
	toast.name:SetWidth(340)
	toast.name:SetTextColor(T("title"))
	toast.description = MakeFont(toast, "GameFontDisableSmall", "")
	toast.description:SetPoint("TOPLEFT", 108, -62)
	toast.description:SetWidth(340)
	toast.description:SetWordWrap(true)
	toast.description:SetTextColor(T("muted"))
	toast.points = MakeFont(toast, "GameFontNormalSmall", "")
	toast.points:SetPoint("TOPLEFT", 108, -84)
	toast.points:SetTextColor(T("ok"))
	toast:SetScript("OnEnter", function(self)
		self.hold = true
	end)
	toast:SetScript("OnLeave", function(self)
		self.hold = false
	end)
	toast:SetScript("OnUpdate", function(self, elapsed)
		self.elapsed = (self.elapsed or 0) + elapsed
		if self.elapsed < 0.35 then
			self:SetAlpha(self.elapsed / 0.35)
			self:SetPoint("TOP", UIParent, "TOP", 0, -100 + (1 - (self.elapsed / 0.35)) * 14)
			return
		end
		self:SetAlpha(1)
		self:SetPoint("TOP", UIParent, "TOP", 0, -100)
		if self.hold then
			return
		end
		if self.elapsed > 5.8 then
			self:Hide()
			UI.toastActive = nil
			if UI.toastQueue and #UI.toastQueue > 0 then
				local nextItem = table.remove(UI.toastQueue, 1)
				UI:PlayToast(nextItem.definition or nextItem, nextItem.options)
			end
		end
	end)
	self.toast = toast
	self.toastQueue = {}
	self:StyleToast()
end

-- Match toast accents to the active UI theme.
function UI:StyleToast()
	local toast = self.toast
	if not toast then
		return
	end
	local usesArt = IW.Theme:UsesArt()
	if toast.glow then
		if usesArt then
			toast.glow:Hide()
		else
			toast.glow:Show()
			toast.glow:SetColorTexture(T("toastGlow"))
		end
	end
	if toast.title then
		toast.title:SetText("ACHIEVEMENT EARNED")
		toast.title:SetTextColor(T("toastTitle"))
	end
	if toast.name then
		toast.name:SetTextColor(T("title"))
	end
	if toast.points then
		toast.points:SetTextColor(T("ok"))
	end
	if toast.description then
		toast.description:SetTextColor(T("muted"))
	end
	-- Blizzard theme: restore panel chrome; painted themes stay flat gold-border.
	if toast.iwBackdrop then
		toast.iwBackdrop.flat = not usesArt
		toast.iwBackdrop.variant = "panel"
		StyleBackdrop(toast)
	end
end

function UI:PlayToast(definition, options)
	if not self.toast or not definition then
		return
	end
	options = type(options) == "table" and options or {}
	self:StyleToast()
	self.toast.name:SetText(definition.name or "Achievement")
	self.toast.description:SetText(definition.description or "")
	local profileName = IW:ProfileName() or "Challenge"
	self.toast.points:SetText(profileName .. "  ·  +" .. tostring(definition.points or 10) .. " points")
	if self.toast.icon then
		self.toast.icon:SetTexture(IW.Achievements and IW.Achievements:Texture(definition) or "Interface\\Icons\\INV_Misc_Trophy_Argent")
	end
	self.toast.hold = false
	self.toast:SetHeight(112)
	self.toast.elapsed = 0
	self.toast:SetAlpha(0)
	self.toast:Show()
	self.toastActive = definition
	local kit = (SOUNDKIT and SOUNDKIT.ACHIEVEMENT_UNLOCKED) or 1288
	pcall(PlaySound, kit, "Master")
end

function UI:ShowAchievementToast(definition, options)
	if not definition then
		return
	end
	options = type(options) == "table" and options or {}
	if not self.toast then
		self:CreateToast()
	end
	if self.toast:IsShown() then
		self.toastQueue[#self.toastQueue + 1] = { definition = definition, options = options }
		return
	end
	self:PlayToast(definition, options)
end

function UI:TestToast()
	if not self.toast then
		self:CreateToast()
	end
	if self.toast then
		self.toastQueue = {}
		self.toast:Hide()
		self.toastActive = nil
	end
	self:PlayToast({
		name = "Theme toast preview",
		description = "Achievement popup chrome follows the UI theme under Rules & Settings.",
		points = 10,
	})
end

function UI:CreateMinimapButton()
	if self.minimapButton or not Minimap or not Minimap.GetCenter then
		return
	end
	local button = CreateFrame("Button", "IronwardMinimapButton", Minimap)
	button:SetSize(32, 32)
	button:SetFrameStrata("MEDIUM")
	button:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 8)
	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	button:RegisterForDrag("LeftButton")
	button:SetScript("OnClick", function(_, mouseButton)
		if mouseButton == "RightButton" then
			UI:OpenTab("settings")
		else
			UI:ToggleMain()
		end
	end)
	button:SetScript("OnEnter", function(self)
		if GameTooltip then
			GameTooltip:SetOwner(self, "ANCHOR_LEFT")
			GameTooltip:AddLine("Ironward")
			GameTooltip:AddLine(IW:ProfileName(), 0.62, 1, 0.72)
			GameTooltip:AddLine("Left-click: main hub", 0.82, 0.88, 0.82)
			GameTooltip:AddLine("Right-click: settings", 0.82, 0.88, 0.82)
			GameTooltip:Show()
		end
	end)
	button:SetScript("OnLeave", function()
		if GameTooltip then
			GameTooltip:Hide()
		end
	end)
	button.icon = button:CreateTexture(nil, "ARTWORK")
	button.icon:SetTexture(IW:ProfileLogo())
	button.icon:SetSize(20, 20)
	button.icon:SetPoint("CENTER")
	button.border = button:CreateTexture(nil, "OVERLAY")
	button.border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	button.border:SetSize(54, 54)
	button.border:SetPoint("TOPLEFT")
	button:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", function(inner)
			local mx, my = Minimap:GetCenter()
			local cx, cy = GetCursorPosition()
			if not mx or not my or not cx or not cy then
				return
			end
			local scale = UIParent:GetEffectiveScale() or 1
			cx, cy = cx / scale, cy / scale
			local angle = math.deg(math.atan2(cy - my, cx - mx))
			IW.db.settings.minimapAngle = angle
			UI:UpdateMinimapPosition()
		end)
	end)
	button:SetScript("OnDragStop", function(self)
		self:SetScript("OnUpdate", nil)
	end)
	self.minimapButton = button
	self:UpdateMinimapPosition()
	self:RefreshMinimap()
end

function UI:UpdateMinimapPosition()
	if not self.minimapButton or not Minimap or not Minimap.GetCenter then
		return
	end
	local angle = math.rad(tonumber(IW.db.settings.minimapAngle) or 215)
	local radius = (Minimap:GetWidth() or 140) / 2 + 10
	local x = math.cos(angle) * radius
	local y = math.sin(angle) * radius
	self.minimapButton:ClearAllPoints()
	self.minimapButton:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

function UI:RefreshMinimap()
	if self.minimapButton then
		self.minimapButton:SetShown(IW.db.settings.showMinimap ~= false)
	end
end

function UI:ApplyPositions()
	if self.frame then
		local point = IW.db and IW.db.mainPoint
		self.frame:ClearAllPoints()
		if type(point) == "table" and type(point[1]) == "string" and type(point[2]) == "string" then
			self.frame:SetPoint(point[1], UIParent, point[2], tonumber(point[3]) or 0, tonumber(point[4]) or 0)
		else
			self.frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		end
	end
	if self.hud then
		local point = IW.charDB and IW.charDB.hudPoint
		self.hud:ClearAllPoints()
		if type(point) == "table" and type(point[1]) == "string" and type(point[2]) == "string" then
			self.hud:SetPoint(point[1], UIParent, point[2], tonumber(point[3]) or 0, tonumber(point[4]) or 0)
		else
			self.hud:SetPoint("TOP", UIParent, "TOP", 0, -160)
		end
	end
	self:RefreshHUD()
	self:RefreshMinimap()
end

function UI:RefreshVersionButton()
	if not self.hudVersion or not self.hudVersion.label then
		return
	end
	if IW.hasUnseenChanges then
		self.hudVersion.label:SetText("What's new")
		self.hudVersion.label:SetTextColor(T("gold"))
	else
		self.hudVersion.label:SetText("v" .. tostring(IW.version))
		self.hudVersion.label:SetTextColor(T("muted"))
	end
end

-- Match a widget's current RGB against the old palette. This lets every font
-- and solid-colour texture follow the new theme without each creation site
-- having to remember a color key. Dynamic colors (status, quality) are restored
-- by the normal Refresh functions immediately afterwards.
local function MatchThemeColor(colors, r, g, b)
	if type(colors) ~= "table" or type(r) ~= "number" then
		return nil
	end
	for key, color in pairs(colors) do
		if math.abs((color[1] or 0) - r) <= 0.015
			and math.abs((color[2] or 0) - g) <= 0.015
			and math.abs((color[3] or 0) - b) <= 0.015
		then
			return key
		end
	end
	return nil
end

-- The Blizzard window art has a portrait slot and a 21px title bar; the painted
-- presets use a lower header. Move the logo, title, status and close button when
-- the user switches between the two chrome styles.
function UI:RestyleWindow()
	if not self.frame then
		return
	end
	local art = IW.Theme:UsesArt()
	if self.accent then
		if art then
			self.accent:Hide()
		else
			self.accent:Show()
		end
	end
	if self.logo then
		self.logo:ClearAllPoints()
		if art then
			self.logo:SetSize(60, 60)
			self.logo:SetPoint("TOPLEFT", -5, 7)
		else
			self.logo:SetSize(48, 48)
			self.logo:SetPoint("TOPLEFT", 20, -13)
		end
	end
	local titleX, titleY, subtitleX, subtitleY = 70, -4, 71, -26
	local statusX, statusY, modeX, modeY = -34, -5, -34, -26
	local closeX, closeY = 1, 0
	if not art then
		titleX, titleY, subtitleX, subtitleY = 82, -18, 84, -44
		statusX, statusY, modeX, modeY = -48, -18, -48, -42
		closeX, closeY = -4, -4
	end
	if self.title then
		self.title:ClearAllPoints()
		self.title:SetPoint("TOPLEFT", titleX, titleY)
	end
	if self.subtitle then
		self.subtitle:ClearAllPoints()
		self.subtitle:SetPoint("TOPLEFT", subtitleX, subtitleY)
	end
	if self.headerStatus then
		self.headerStatus:ClearAllPoints()
		self.headerStatus:SetPoint("TOPRIGHT", self.frame, "TOPRIGHT", statusX, statusY)
	end
	if self.headerMode then
		self.headerMode:ClearAllPoints()
		self.headerMode:SetPoint("TOPRIGHT", self.frame, "TOPRIGHT", modeX, modeY)
	end
	if self.close then
		self.close:ClearAllPoints()
		self.close:SetPoint("TOPRIGHT", closeX, closeY)
	end
	self:RestyleProfilePicker()
end

function UI:ApplyTheme()
	if not self.frame then
		return
	end
	local oldKey = self.appliedTheme or IW.Theme:Selected()
	local oldTheme = IW.Theme.themes[oldKey] or IW.Theme.themes.blizzard
	local newTheme = IW.Theme:Current()
	if oldTheme ~= newTheme then
		local oldColors = oldTheme.colors
		local newColors = newTheme.colors
		for index = 1, #self.themeFonts do
			local font = self.themeFonts[index]
			if font and font.GetTextColor and not font.iwThemeKey then
				local r, g, b, a = font:GetTextColor()
				local key = MatchThemeColor(oldColors, r, g, b)
				local color = key and newColors[key]
				if color then
					font:SetTextColor(color[1], color[2], color[3], a or 1)
				end
			end
		end
	end
	-- Explicit palette keys win over RGB matching (changelog headings, toast, etc).
	for index = 1, #self.themeFonts do
		local font = self.themeFonts[index]
		if font and font.iwThemeKey then
			font:SetTextColor(T(font.iwThemeKey))
		end
	end
	for index = 1, #self.themeTextures do
		local texture = self.themeTextures[index]
		if texture and texture.iwThemeKey then
			texture:SetColorTexture(T(texture.iwThemeKey))
		end
	end
	-- Rebuild every registered backdrop: painted themes restore their backdrop,
	-- the Blizzard theme restores its nine-slice art and fill.
	for index = 1, #self.themeFrames do
		local frame = self.themeFrames[index]
		if frame then
			StyleBackdrop(frame)
		end
	end
	self:RestyleWindow()
	if self.banner and self.banner.severity then
		local key = self.banner.severity == "red" and "red" or "yellow"
		self.banner.accent:SetColorTexture(T(key))
		self.banner.text:SetTextColor(T(key))
	end
	if self.toast then
		self:StyleToast()
	end
	-- Gold CTAs lose their accent colors when StyleBackdrop rebuilds them.
	for index = 1, #self.themeFrames do
		local frame = self.themeFrames[index]
		if frame and frame.iwAccent then
			if frame.IsEnabled and not frame:IsEnabled() then
				frame:SetBackdropBorderColor(T("dim"))
				frame:SetBackdropColor(T("buttonBg"))
				if frame.label then
					frame.label:SetTextColor(T("dim"))
				end
			else
				StyleAccentButton(frame, false)
			end
		end
	end
	self:RefreshChanges()
	-- SelectTab -> Refresh already refreshes the settings tab, HUD and an open
	-- history window. Only update the settings labels directly when that path
	-- will not run.
	if self.currentTab ~= "settings" or not self.frame:IsShown() then
		self:RefreshSettings()
	end
	if self.tabs then
		self:SelectTab(self.currentTab or "overview")
	else
		self:Refresh()
	end
	self.appliedTheme = IW.Theme:Selected()
end

function UI:RefreshLogo()
	local path = IW:ProfileLogo()
	if self.logo then
		self.logo:SetTexture(path)
	end
	if self.overviewLogo then
		self.overviewLogo:SetTexture(path)
	end
	if self.hudIcon then
		self.hudIcon:SetTexture(path)
	end
	if self.minimapButton and self.minimapButton.icon then
		self.minimapButton.icon:SetTexture(path)
	end
end

function UI:Refresh()
	if not self.frame then
		return
	end
	self:RefreshOverview()
	self:RefreshHUD()
	self:RefreshLogo()
	if self.historyFrame and self.historyFrame:IsShown() then
		self:RefreshHistory()
	end
	if self.frame:IsShown() then
		if self.currentTab == "gear" then
			self:RefreshGear()
		elseif self.currentTab == "journey" then
			self:RefreshJourney()
		elseif self.currentTab == "achievements" then
			self:RefreshAchievements()
		elseif self.currentTab == "characters" then
			self:RefreshCharacters()
		elseif self.currentTab == "settings" then
			self:RefreshSettings()
		elseif self.currentTab == "changes" then
			self:RefreshChanges()
		end
	end
end

-- Narrow refresh for noisy game events (item cache, AH, bags, money).
function UI:RefreshForEvent(kind)
	if not self.frame then
		return
	end
	if kind == "money" then
		if self.frame:IsShown() and self.currentTab == "overview" then
			self:RefreshOverview()
		elseif self.frame:IsShown() and self.currentTab == "journey" then
			self:RefreshJourney()
		end
		self:RefreshHUD()
		return
	end
	if kind == "journey" then
		if self.frame:IsShown() and self.currentTab == "journey" then
			self:RefreshJourney()
		end
		return
	end
	if kind == "gear" or kind == "bag" or kind == "merchant" or kind == "auction" or kind == "iteminfo" then
		if self.frame:IsShown() and self.currentTab == "gear" then
			self:RefreshGear()
		elseif self.frame:IsShown() and self.currentTab == "journey" and kind == "gear" then
			self:RefreshJourney()
		end
	end
end

IW:RegisterModule(function()
	UI:Create()
end)
