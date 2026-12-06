-- Ironward UI.
-- The mini-HUD is the always-visible status bar. The main frame is the
-- six-tab control hub, built with native BackdropTemplate widgets. No Ace3 or
-- other external library is used.

local _, IW = ...

local UI = {}
IW.UI = UI

local MAIN_WIDTH, MAIN_HEIGHT = 980, 720
local COLORS = {
	emerald = { 0.30, 0.95, 0.52 },
	emeraldDark = { 0.04, 0.16, 0.08 },
	gold = { 0.88, 0.72, 0.30 },
	red = { 0.96, 0.30, 0.25 },
	yellow = { 0.95, 0.78, 0.22 },
	text = { 0.82, 0.88, 0.82 },
	muted = { 0.54, 0.62, 0.54 },
}

local function Media(file)
	return IW.media .. file
end

local function AddBackdrop(frame)
	frame:SetBackdrop({
		bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true,
		tileSize = 16,
		edgeSize = 12,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	})
	frame:SetBackdropColor(0.025, 0.045, 0.03, 0.96)
	frame:SetBackdropBorderColor(0.24, 0.46, 0.28, 1)
end

local function MakeFont(parent, template, text)
	local font = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
	font:SetText(text or "")
	font:SetJustifyH("LEFT")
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
	AddBackdrop(panel)
	return panel
end

local function MakePanelTitle(parent, text, x, y)
	local title = MakeFont(parent, "GameFontNormal", text)
	title:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 14, y or -12)
	title:SetTextColor(0.62, 1, 0.72)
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

local function MakeSmallButton(parent, text, width, height, onClick)
	local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
	button:SetSize(width or 100, height or 24)
	AddBackdrop(button)
	button:SetBackdropColor(0.04, 0.10, 0.06, 0.96)
	button:SetBackdropBorderColor(0.20, 0.42, 0.24, 1)
	local label = MakeFont(button, "GameFontHighlightSmall", text or "")
	label:SetPoint("CENTER")
	button.label = label
	if onClick then
		button:SetScript("OnClick", onClick)
	end
	button:SetScript("OnEnter", function(self)
		self:SetBackdropBorderColor(0.42, 0.90, 0.52, 1)
		self:SetBackdropColor(0.06, 0.16, 0.09, 0.98)
	end)
	button:SetScript("OnLeave", function(self)
		self:SetBackdropBorderColor(0.20, 0.42, 0.24, 1)
		self:SetBackdropColor(0.04, 0.10, 0.06, 0.96)
	end)
	return button
end

local function MakeTabButton(parent, text, width, height, onClick)
	local button = MakeSmallButton(parent, text, width, height, onClick)
	button:SetSize(width or 150, height or 30)
	return button
end

local function CreateCheck(parent, text, x, y, setter)
	local check = CreateFrame("CheckButton", nil, parent, "UICheckBoxTemplate")
	check:SetSize(20, 20)
	check:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 0, y or 0)
	check:SetScript("OnClick", function(self)
		setter(self:GetChecked() and true or false)
	end)
	local labelButton = CreateFrame("Button", nil, parent)
	labelButton:SetPoint("LEFT", check, "RIGHT", 8, 0)
	labelButton:SetSize(245, 20)
	local label = MakeFont(labelButton, "GameFontHighlight", text or "")
	label:SetPoint("LEFT", 0, 0)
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
			check.label:SetTextColor(0.82, 0.88, 0.82)
		end
	else
		if check.Disable then
			check:Disable()
		end
		if check.label then
			check.label:SetTextColor(0.42, 0.48, 0.42)
		end
	end
end

local function CreateScroll(parent, x, y, width, height)
	local scroll = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
	scroll:SetSize(width, height)
	local content = CreateFrame("Frame", nil, scroll)
	content:SetSize(width - 22, 1)
	scroll:SetScrollChild(content)
	return scroll, content
end

local function ItemDisplay(info)
	if not info or not info.id then
		return tostring(info and info.name or "Unknown item")
	end
	local r, g, b = IW:QualityColor(info.quality)
	local hex = string.format("%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
	return string.format("|cff%s|Hitem:%d::::::::|h[%s]|h|r", hex, info.id, tostring(info.name or ("Item " .. info.id)))
end

function UI:StatusColor(status)
	if status == "red" then
		return COLORS.red
	elseif status == "warning" then
		return COLORS.yellow
	end
	return COLORS.emerald
end

function UI:Create()
	if self.frame then
		return self.frame
	end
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
	AddBackdrop(frame)
	frame:SetBackdropBorderColor(0.30, 0.76, 0.38, 1)
	self.frame = frame

	local accent = frame:CreateTexture(nil, "ARTWORK")
	accent:SetPoint("TOPLEFT", 7, -7)
	accent:SetPoint("BOTTOMLEFT", 7, 7)
	accent:SetWidth(4)
	accent:SetColorTexture(0.30, 0.95, 0.52, 1)

	local logo = frame:CreateTexture(nil, "ARTWORK")
	logo:SetTexture(Media("IronwardLogo.tga"))
	logo:SetSize(50, 50)
	logo:SetPoint("TOPLEFT", 20, -13)
	self.logo = logo

	local title = MakeFont(frame, "GameFontNormalLarge", "IRONWARD")
	title:SetPoint("TOPLEFT", 82, -18)
	title:SetTextColor(0.82, 1, 0.86)
	local subtitle = MakeFont(frame, "GameFontDisableSmall", "CHALLENGE GUARD")
	subtitle:SetPoint("TOPLEFT", 84, -44)
	subtitle:SetTextColor(0.72, 0.62, 0.35)

	self.headerStatus = MakeFont(frame, "GameFontNormal", "OK")
	self.headerStatus:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -48, -18)
	self.headerStatus:SetJustifyH("RIGHT")

	self.headerMode = MakeFont(frame, "GameFontDisableSmall", "")
	self.headerMode:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -48, -42)
	self.headerMode:SetJustifyH("RIGHT")

	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", -4, -4)

	-- Build each part in isolation: one failing widget must not abort the hub
	-- and leave the rest of it (the mini-HUD included) unbuilt.
	local steps = {
		"BuildTabs",
		"BuildOverview",
		"BuildGear",
		"BuildAchievements",
		"BuildCharacters",
		"BuildChanges",
		"BuildSettings",
		"CreateHUD",
		"CreateBanner",
		"CreateToast",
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
				IW:Print("|cffff8080UI step '" .. name .. "' failed: " .. tostring(err) .. "|r")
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
		{ "overview", "Overview & Log" },
		{ "gear", "Gear Upgrades" },
		{ "achievements", "Achievements" },
		{ "characters", "Characters" },
		{ "changes", "Changes" },
		{ "settings", "Rules & Settings" },
	}
	self.tabs = {}
	self.tabButtons = {}
	for index, definition in ipairs(definitions) do
		local key, label = definition[1], definition[2]
		local button = MakeTabButton(self.frame, label, 150, 28, function()
			UI:SelectTab(key)
		end)
		button:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 22 + ((index - 1) * 156), -86)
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
		if name == key then
			button:SetBackdropBorderColor(0.42, 0.95, 0.52, 1)
			button:SetBackdropColor(0.07, 0.20, 0.10, 0.98)
		else
			button:SetBackdropBorderColor(0.20, 0.42, 0.24, 1)
			button:SetBackdropColor(0.04, 0.10, 0.06, 0.96)
		end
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
	local profilePanel = MakePanel(tab, 0, 0, 620, 122)
	MakePanelTitle(profilePanel, "ACTIVE CHALLENGE")
	self.overviewProfile = MakeFont(profilePanel, "GameFontNormalLarge", "Iron Man")
	self.overviewProfile:SetPoint("TOPLEFT", 16, -38)
	self.overviewProfile:SetTextColor(0.72, 1, 0.78)
	self.overviewStatus = MakeFont(profilePanel, "GameFontNormal", "OK")
	self.overviewStatus:SetPoint("TOPRIGHT", -16, -38)
	self.overviewStatus:SetJustifyH("RIGHT")
	self.overviewDesc = MakeFont(profilePanel, "GameFontHighlightSmall", "")
	self.overviewDesc:SetPoint("TOPLEFT", 16, -66)
	self.overviewDesc:SetWidth(580)
	self.overviewDesc:SetWordWrap(true)

	local statsPanel = MakePanel(tab, 0, -134, 620, 124)
	MakePanelTitle(statsPanel, "CHARACTER")
	self.overviewStats = MakeFont(statsPanel, "GameFontHighlightSmall", "")
	self.overviewStats:SetPoint("TOPLEFT", 16, -36)
	self.overviewStats:SetWidth(585)
	self.overviewStats:SetSpacing(4)

	local warningPanel = MakePanel(tab, 632, 0, 288, 258)
	MakePanelTitle(warningPanel, "ACTIVE WARNINGS")
	self.warningText = MakeFont(warningPanel, "GameFontHighlightSmall", "")
	self.warningText:SetPoint("TOPLEFT", 14, -36)
	self.warningText:SetWidth(258)
	self.warningText:SetWordWrap(true)

	local logPanel = MakePanel(tab, 0, -270, 620, 300)
	MakePanelTitle(logPanel, "VIOLATION LOG")
	self.logScroll, self.logContent = CreateScroll(logPanel, 14, -36, 590, 250)
	self.logText = MakeFont(self.logContent, "GameFontHighlightSmall", "")
	self.logText:SetPoint("TOPLEFT", 0, 0)
	self.logText:SetWidth(568)
	self.logText:SetWordWrap(true)
	self.logText:SetSpacing(2)

	local actionPanel = MakePanel(tab, 632, -270, 288, 300)
	MakePanelTitle(actionPanel, "CONTROL")
	self.overviewActions = {}
	local refresh = MakeButton(actionPanel, "Refresh scan", 150, 24, function()
		IW.Rules:CheckAll()
		IW.Achievements:Update()
		UI:Refresh()
	end)
	refresh:SetPoint("TOPLEFT", 14, -42)
	local test = MakeButton(actionPanel, "Test alert", 120, 24, function()
		UI:TestAlert()
		if IW.Rules then
			IW.Rules:Test()
		end
	end)
	test:SetPoint("TOPLEFT", 14, -74)
	local profileButton = MakeButton(actionPanel, "Change profile", 180, 24, function()
		UI:SelectTab("settings")
	end)
	profileButton:SetPoint("TOPLEFT", 14, -106)
	local clear = MakeButton(actionPanel, "Clear log", 120, 24, function()
		IW.charDB.log = {}
		UI:RefreshOverview()
		IW:Print("Violation log cleared.")
	end)
	clear:SetPoint("TOPLEFT", 14, -138)
	local toast = MakeButton(actionPanel, "Test toast", 120, 24, function()
		UI:TestToast()
	end)
	toast:SetPoint("TOPLEFT", 14, -170)
	local hint = MakeFont(actionPanel, "GameFontDisableSmall", "Profiles, custom rules and the mini-HUD switches live in Rules & Settings.")
	hint:SetPoint("TOPLEFT", 14, -216)
	hint:SetWidth(250)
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
	self.headerStatus:SetText(IW:StatusLabel())
	self.headerStatus:SetTextColor(self:StatusColor(status)[1], self:StatusColor(status)[2], self:StatusColor(status)[3])
	self.headerMode:SetText(profile.name .. "  |  Level " .. tostring(stats.level or 1))

	local kills = tonumber(stats.kills) or 0
	local deaths = tonumber(stats.deaths) or 0
	local ratio = kills / math.max(1, deaths)
	local weakest = IW.state.weakestSlot
	local greenText = IW:MaxQuality() == 1 and "Allowed equipped: " .. tostring(IW.state.allowedCount or 0) or "Greens equipped: " .. tostring(IW.state.greenCount or 0)
	local lines = {
		"Level: " .. tostring(stats.level or 1) .. "    Deaths: " .. tostring(deaths) .. "    Kills: " .. tostring(kills) .. "    K/D: " .. string.format("%.2f", ratio),
		greenText .. "    Warnings: " .. tostring(stats.warnings or 0) .. "    Achievements: " .. tostring(IW.Achievements:CountEarned()) .. "/" .. tostring(#IW.Achievements:All()),
		"Weakest slot: " .. (weakest and (tostring(weakest.name) .. " (ilvl " .. tostring(weakest.ilvl or 0) .. ")") or "Not scanned"),
		"Profile rule: " .. IW:QualityName(IW:MaxQuality()) .. " quality cap" .. (IW:Allowed("requireGreenBy20") and "  |  green required by 20" or ""),
	}
	self.overviewStats:SetText(table.concat(lines, "\n"))

	if #warnings == 0 then
		self.warningText:SetText("|cff8fbf8fNo active warnings.|r")
	else
		local warningLines = {}
		for index = 1, math.min(8, #warnings) do
			local warning = warnings[index]
			local color = warning.severity == "red" and "|cffff5a52" or "|cffffd24a"
			warningLines[#warningLines + 1] = color .. "[" .. tostring(warning.severity) .. "]|r " .. tostring(warning.message)
		end
		if #warnings > 8 then
			warningLines[#warningLines + 1] = "|cff8fbf8f+" .. tostring(#warnings - 8) .. " more in the log.|r"
		end
		self.warningText:SetText(table.concat(warningLines, "\n"))
	end

	local log = IW.charDB.log or {}
	local logLines = {}
	for index = 1, math.min(80, #log) do
		local entry = log[index]
		local color = entry.severity == "red" and "|cffff5a52" or (entry.severity == "green" and "|cff7dffb0" or "|cffffd24a")
		logLines[#logLines + 1] = "|cff7f8f7f" .. tostring(entry.t or "?") .. "|r  " .. color .. "[" .. tostring(entry.severity or "?") .. "]|r  " .. tostring(entry.message or "")
		if entry.reason and entry.reason ~= "" then
			logLines[#logLines + 1] = "    |cff7f8f7f" .. tostring(entry.reason) .. "|r"
		end
	end
	if #logLines == 0 then
		self.logText:SetText("|cff8fbf8fNo warnings logged yet.|r")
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
	self.gearSlotHint = MakeFont(slotPanel, "GameFontDisableSmall", "Click a slot to filter")
	self.gearSlotHint:SetPoint("TOPRIGHT", -12, -36)
	self.gearSlotHint:SetJustifyH("RIGHT")
	self.gearSlotScroll, self.gearSlotContent = CreateScroll(slotPanel, 10, -60, 330, 488)
	self.gearSlotError = MakeFont(slotPanel, "GameFontDisableSmall", "Slot list failed to build. Check chat for the UI step error.")
	self.gearSlotError:SetPoint("TOPLEFT", 14, -70)
	self.gearSlotError:SetWidth(320)
	self.gearSlotError:SetWordWrap(true)
	self.gearSlotError:Hide()
	self.gearSlotRows = {}
	for index = 1, 17 do
		local row = CreateFrame("Frame", nil, self.gearSlotContent, "BackdropTemplate")
		row:SetSize(318, 28)
		row:SetPoint("TOPLEFT", 0, -((index - 1) * 30))
		AddBackdrop(row)
		row:SetBackdropColor(0.03, 0.06, 0.04, 0.9)
		row:SetBackdropBorderColor(0.12, 0.22, 0.14, 1)
		row.icon = row:CreateTexture(nil, "ARTWORK")
		row.icon:SetSize(20, 20)
		row.icon:SetPoint("LEFT", 5, 0)
		row.name = MakeFont(row, "GameFontHighlightSmall", "")
		row.name:SetPoint("LEFT", 32, 1)
		row.name:SetWidth(210)
		row.itemLevel = MakeFont(row, "GameFontDisableSmall", "")
		row.itemLevel:SetPoint("RIGHT", -8, 0)
		row.itemLevel:SetJustifyH("RIGHT")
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
	MakePanelTitle(suggestionPanel, "SAFE UPGRADES")
	self.gearSuggestionSummary = MakeFont(suggestionPanel, "GameFontDisableSmall", "")
	self.gearSuggestionSummary:SetPoint("TOPLEFT", 14, -36)
	self.gearSuggestionScroll, self.gearSuggestionContent = CreateScroll(suggestionPanel, 10, -60, 548, 430)
	self.gearSuggestionRows = {}
	for index = 1, 8 do
		local row = CreateFrame("Frame", nil, self.gearSuggestionContent, "BackdropTemplate")
		row:SetSize(530, 52)
		row:SetPoint("TOPLEFT", 0, -((index - 1) * 56))
		AddBackdrop(row)
		row:SetBackdropColor(0.03, 0.06, 0.04, 0.9)
		row:SetBackdropBorderColor(0.12, 0.22, 0.14, 1)
		row.icon = row:CreateTexture(nil, "ARTWORK")
		row.icon:SetSize(28, 28)
		row.icon:SetPoint("LEFT", 8, 0)
		row.link = MakeFont(row, "GameFontHighlightSmall", "")
		row.link:SetPoint("TOPLEFT", 44, -8)
		row.link:SetWidth(350)
		row.detail = MakeFont(row, "GameFontDisableSmall", "")
		row.detail:SetPoint("TOPLEFT", 44, -28)
		row.detail:SetWidth(350)
		row.track = MakeSmallButton(row, "Track AH", 72, 22, function()
			if row.record then
				-- Catalog entries are wishlist candidates, not vendor provenance;
				-- treating an explicit gear-tab track as an Auction House find
				-- makes the Thrifty Survivor milestone earnable from the UI.
				local source = row.record.source
				if source == "Catalog" or source == "Tracked" then
					source = "Auction House"
				end
				IW.Upgrades:Track(row.record.id, source)
			end
		end)
		row.track:SetPoint("RIGHT", -8, 0)
		self.gearSuggestionRows[index] = row
	end
	self.gearSuggestionEmpty = MakeFont(suggestionPanel, "GameFontDisableSmall", "")
	self.gearSuggestionEmpty:SetPoint("TOPLEFT", 14, -70)
	self.gearSuggestionEmpty:SetText("Track a safe suggestion here; equip it to complete Thrifty Survivor.")
	local refresh = MakeButton(suggestionPanel, "Refresh upgrades", 160, 24, function()
		IW.Upgrades:Refresh()
		UI:RefreshGear()
	end)
	refresh:SetPoint("BOTTOMLEFT", 14, 14)
	local test = MakeButton(suggestionPanel, "Test toast", 110, 24, function()
		UI:TestToast()
	end)
	test:SetPoint("BOTTOMLEFT", 184, 14)
	local history = MakeButton(suggestionPanel, "History", 82, 24, function()
		UI:ShowHistory()
	end)
	history:SetPoint("BOTTOMLEFT", 304, 14)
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
				row.itemLevel:SetTextColor(0.72, 0.80, 0.72)
				if info.icon then
					row.icon:SetTexture(info.icon)
				elseif C_Item and C_Item.GetItemIconByID then
					row.icon:SetTexture(C_Item.GetItemIconByID(info.id))
				end
				row.icon:Show()
			else
				row.name:SetText(data.name .. ": Empty")
				row.name:SetTextColor(0.62, 0.68, 0.62)
				row.itemLevel:SetText("ilvl 0")
				row.itemLevel:SetTextColor(0.50, 0.56, 0.50)
				row.icon:Hide()
			end
			local weakest = IW.state.weakestSlot and IW.state.weakestSlot.slot == data.slot
			if self.gearFilterSlot == data.slot then
				row:SetBackdropBorderColor(0.42, 0.95, 0.52, 1)
				row:SetBackdropColor(0.05, 0.14, 0.08, 0.96)
			elseif weakest then
				row:SetBackdropBorderColor(0.95, 0.62, 0.22, 1)
				row:SetBackdropColor(0.12, 0.08, 0.03, 0.96)
			else
				row:SetBackdropBorderColor(0.12, 0.22, 0.14, 1)
				row:SetBackdropColor(0.03, 0.06, 0.04, 0.9)
			end
		else
			row:Hide()
		end
	end
	self.gearSlotContent:SetHeight(math.max(1, #rows * 30))
	local weakest = IW.state.weakestSlot
	self.gearSlotSummary:SetText("Weakest: " .. (weakest and (tostring(weakest.name) .. " (ilvl " .. tostring(weakest.ilvl or 0) .. ")") or "not scanned"))

	local suggestions = IW.Upgrades:GetCatalogSuggestions(self.gearFilterSlot and 100 or 8)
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
	for index = 1, 8 do
		local row = self.gearSuggestionRows[index]
		local record = suggestions[index]
		if record then
			row.record = record
			row:Show()
			row.link:SetText(ItemDisplay(record))
			row.detail:SetText("+" .. tostring(record.delta) .. " ilvl  |  " .. tostring(record.slotName) .. "  |  " .. tostring(record.source) .. (record.price and ("  |  " .. IW:FormatMoney(record.price) .. " AH") or ""))
			if record.price then
				row.detail:SetTextColor(0.82, 0.72, 0.38)
			else
				row.detail:SetTextColor(0.58, 0.66, 0.58)
			end
			if record.id then
				local info = IW.Rules:GetEquipped(record.slot)
				row.link:SetText(ItemDisplay({ id = record.id, name = record.name, quality = record.quality }))
				if info then
					row.detail:SetText("+" .. tostring(record.delta) .. " ilvl  |  " .. tostring(record.slotName) .. "  |  " .. tostring(record.source) .. (record.price and ("  |  " .. IW:FormatMoney(record.price) .. " AH") or ""))
				end
			end
		else
			row.record = nil
			row:Hide()
		end
	end
	self.gearSuggestionContent:SetHeight(math.max(1, #suggestions * 56))
	self.gearSuggestionEmpty:SetShown(#suggestions == 0)
	self.gearSuggestionEmpty:SetText(filterName and ("No cached safe upgrade for " .. filterName .. ".") or "Track a safe suggestion here; equip it to complete Thrifty Survivor.")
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
		AddBackdrop(frame)
		frame:SetBackdropBorderColor(0.30, 0.76, 0.38, 1)
		frame:SetBackdropColor(0.02, 0.05, 0.03, 0.98)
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
			row.link:SetTextColor(0.82, 1, 0.86)
			row.detail:SetText("")
		elseif entry and entry.text then
			row:Show()
			row.link:SetText(entry.text)
			row.link:SetTextColor(0.58, 0.66, 0.58)
			row.detail:SetText("")
		elseif entry and entry.record then
			local record = entry.record
			row:Show()
			row.link:SetText(tostring(record.name or ("Item " .. tostring(record.id))))
			row.link:SetTextColor(IW:QualityColor(record.quality))
			if entry.kind == "wishlist" then
				row.detail:SetText("Wishlist  |  " .. tostring(record.source or "Manual") .. "  |  " .. tostring(record.ilvl or 0) .. " ilvl")
			else
				row.detail:SetText(tostring(record.slot or "Slot") .. "  |  " .. tostring(record.source or "Unknown") .. "  |  " .. IW:FormatAgo(record.time))
			end
		else
			row:Hide()
		end
	end
	self.historyContent:SetHeight(math.max(1, #entries * 44))
end

function UI:BuildAchievements()
	local tab = self.tabs.achievements
	self.achFilter = "all"
	self.achCategory = "All"
	local categoryBar = CreateFrame("Frame", nil, tab)
	categoryBar:SetPoint("TOPLEFT", 0, 0)
	categoryBar:SetSize(940, 30)
	self.achCategoryButtons = {}
	for index, category in ipairs(IW.Achievements.categories) do
		local button = MakeSmallButton(categoryBar, category, 112, 24, function()
			UI.achCategory = category
			UI:RefreshAchievements()
		end)
		button:SetPoint("TOPLEFT", (index - 1) * 118, 0)
		self.achCategoryButtons[category] = button
	end
	local earnedBar = CreateFrame("Frame", nil, tab)
	earnedBar:SetPoint("TOPLEFT", 0, -36)
	earnedBar:SetSize(700, 26)
	self.achEarnedButtons = {}
	local filters = {
		{ "all", "All" },
		{ "earned", "Earned" },
		{ "unearned", "Unearned" },
	}
	for index, definition in ipairs(filters) do
		local button = MakeSmallButton(earnedBar, definition[2], 88, 24, function()
			UI.achFilter = definition[1]
			UI:RefreshAchievements()
		end)
		button:SetPoint("TOPLEFT", (index - 1) * 94, 0)
		self.achEarnedButtons[definition[1]] = button
	end
	self.achCount = MakeFont(tab, "GameFontDisableSmall", "")
	self.achCount:SetPoint("TOPRIGHT", -8, -42)
	self.achCount:SetJustifyH("RIGHT")
	local test = MakeButton(tab, "Test toast", 110, 24, function()
		UI:TestToast()
	end)
	test:SetPoint("TOPLEFT", 300, -36)
	local rescan = MakeSmallButton(earnedBar, "Rescan", 84, 24, function()
		IW.Achievements:Rescan()
		IW:Print("Achievements rescanned against your current character.")
	end)
	rescan:SetPoint("TOPLEFT", 424, 0)
	local reset = MakeSmallButton(earnedBar, "Reset all", 92, 24, function(self)
		if self.armed then
			self.armed = nil
			self.label:SetText("Reset all")
			IW.Achievements:Reset()
		else
			self.armed = true
			self.label:SetText("Confirm?")
			IW:After(4, function()
				if self.armed then
					self.armed = nil
					self.label:SetText("Reset all")
				end
			end)
		end
	end)
	reset:SetPoint("TOPLEFT", 514, 0)
	self.achScroll, self.achContent = CreateScroll(tab, 0, -70, 940, 496)
	self.achRows = {}
end

function UI:CreateAchievementRow()
	local row = CreateFrame("Frame", nil, self.achContent, "BackdropTemplate")
	row:SetSize(900, 62)
	AddBackdrop(row)
	row:SetBackdropColor(0.03, 0.06, 0.04, 0.9)
	row:SetBackdropBorderColor(0.12, 0.22, 0.14, 1)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetTexture("Interface\\Icons\\INV_Misc_Trophy_Argent")
	row.icon:SetSize(32, 32)
	row.icon:SetPoint("LEFT", 10, 0)
	row.title = MakeFont(row, "GameFontNormal", "")
	row.title:SetPoint("TOPLEFT", 52, -9)
	row.title:SetWidth(360)
	row.description = MakeFont(row, "GameFontDisableSmall", "")
	row.description:SetPoint("TOPLEFT", 52, -28)
	row.description:SetWidth(520)
	row.description:SetWordWrap(true)
	row.date = MakeFont(row, "GameFontDisableSmall", "")
	row.date:SetPoint("TOPRIGHT", -10, -9)
	row.date:SetJustifyH("RIGHT")
	row.bar = CreateFrame("StatusBar", nil, row)
	row.bar:SetSize(250, 12)
	row.bar:SetPoint("BOTTOMRIGHT", -10, 10)
	row.bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	row.bar:SetMinMaxValues(0, 1)
	row.bar:SetValue(0)
	row.barText = MakeFont(row.bar, "GameFontDisableSmall", "")
	row.barText:SetPoint("CENTER")
	self.achRows[#self.achRows + 1] = row
	return row
end

function UI:RefreshAchievements()
	if not self.achRows then
		return
	end
	local list = IW.Achievements:Filter(self.achCategory, self.achFilter)
	for index = 1, #list do
		local row = self.achRows[index] or self:CreateAchievementRow()
		local definition = list[index]
		if definition then
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", 0, -((index - 1) * 66))
			row:Show()
			row.title:SetText(definition.name)
			row.title:SetTextColor(0.82, 1, 0.86)
			row.description:SetText(definition.description)
			row.description:SetTextColor(0.58, 0.66, 0.58)
			local current, max, earned, data = IW.Achievements:GetProgress(definition.id)
			row.bar:SetMinMaxValues(0, max)
			row.bar:SetValue(current)
			row.barText:SetText(tostring(current) .. " / " .. tostring(max))
			if earned then
				local earnedBy = data and data.character
				row.date:SetText(data and (tostring(data.date or "") .. (earnedBy and ("  " .. tostring(earnedBy)) or "") .. "  |cff7dffb0Earned|r") or "Earned")
				row.bar:SetStatusBarColor(0.30, 0.85, 0.42, 1)
				row:SetBackdropBorderColor(0.30, 0.72, 0.36, 1)
			else
				row.date:SetText("|cff8f8f8fUnearned|r")
				row.bar:SetStatusBarColor(0.32, 0.48, 0.34, 1)
				row:SetBackdropBorderColor(0.12, 0.22, 0.14, 1)
			end
		end
	end
	for index = #list + 1, #self.achRows do
		self.achRows[index]:Hide()
	end
	for _, category in ipairs(IW.Achievements.categories) do
		local button = self.achCategoryButtons[category]
		if button then
			if category == self.achCategory then
				button:SetBackdropBorderColor(0.42, 0.95, 0.52, 1)
			else
				button:SetBackdropBorderColor(0.20, 0.42, 0.24, 1)
			end
		end
	end
	for key, button in pairs(self.achEarnedButtons) do
		if key == self.achFilter then
			button:SetBackdropBorderColor(0.42, 0.95, 0.52, 1)
		else
			button:SetBackdropBorderColor(0.20, 0.42, 0.24, 1)
		end
	end
	self.achCount:SetText(tostring(IW.Achievements:CountEarned()) .. " / " .. tostring(#IW.Achievements:All()) .. " earned")
	self.achContent:SetHeight(math.max(1, #list * 66))
end

function UI:BuildCharacters()
	local tab = self.tabs.characters
	local panel = MakePanel(tab, 0, 0, 940, 570)
	MakePanelTitle(panel, "IRONWARD CHARACTERS")
	self.charactersSummary = MakeFont(panel, "GameFontHighlightSmall", "")
	self.charactersSummary:SetPoint("TOPLEFT", 14, -34)
	self.charactersNote = MakeFont(panel, "GameFontDisableSmall", "Characters appear after logging in. Level and rested XP are from each character's last session.")
	self.charactersNote:SetPoint("TOPRIGHT", -14, -34)
	self.charactersNote:SetWidth(620)
	self.charactersNote:SetJustifyH("RIGHT")
	local columns = {
		{ "CHARACTER", 12 },
		{ "LEVEL", 280 },
		{ "RESTED", 366 },
		{ "RULESET", 476 },
		{ "LAST SEEN", 696 },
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
	AddBackdrop(row)
	row:SetBackdropColor(0.03, 0.06, 0.04, 0.9)
	row:SetBackdropBorderColor(0.12, 0.22, 0.14, 1)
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
	row.ruleset:SetWidth(200)
	row.seen = MakeFont(row, "GameFontDisableSmall", "")
	row.seen:SetPoint("LEFT", 700, 0)
	row.seen:SetWidth(180)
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
			row.name:SetTextColor(0.82, 0.88, 0.82)
		end
		local level = tonumber(record.level) or 0
		local cap = tonumber(record.cap) or 90
		row.level:SetText(tostring(level) .. " / " .. tostring(cap))
		if level >= cap then
			row.level:SetTextColor(0.88, 0.72, 0.30)
		else
			row.level:SetTextColor(0.72, 0.80, 0.72)
		end
		local rested = tonumber(record.restedPercent)
		if level >= cap then
			row.rested:SetText("Max level")
			row.rested:SetTextColor(0.88, 0.72, 0.30)
		elseif rested then
			row.rested:SetText(tostring(math.floor(rested + 0.5)) .. "%")
			if rested >= 100 then
				row.rested:SetTextColor(0.30, 0.85, 0.42)
			else
				row.rested:SetTextColor(0.72, 0.80, 0.72)
			end
		else
			row.rested:SetText("-")
			row.rested:SetTextColor(0.54, 0.62, 0.54)
		end
		row.ruleset:SetText(IW.Profiles and IW.Profiles:Get(record.profile).name or tostring(record.profile or "?"))
		row.seen:SetText(IW:FormatAgo(record.lastSeen))
		if current then
			row:SetBackdropBorderColor(0.42, 0.95, 0.52, 1)
			row:SetBackdropColor(0.05, 0.14, 0.08, 0.96)
		else
			row:SetBackdropBorderColor(0.12, 0.22, 0.14, 1)
			row:SetBackdropColor(0.03, 0.06, 0.04, 0.9)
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

function UI:BuildChanges()
	local tab = self.tabs.changes
	local latest = IW.Changelog:Latest()
	local heading = MakeFont(tab, "GameFontNormalLarge", "Version " .. tostring(latest and latest.version or IW.version))
	heading:SetPoint("TOPLEFT", 0, 0)
	heading:SetTextColor(0.72, 1, 0.78)
	local released = MakeFont(tab, "GameFontDisableSmall", latest and ("Released " .. tostring(latest.date or "")) or "")
	released:SetPoint("TOPRIGHT", 0, -4)
	released:SetJustifyH("RIGHT")
	local hint = MakeFont(tab, "GameFontDisableSmall", "Newest first. The HUD version button turns gold until you open this page.")
	hint:SetPoint("TOPLEFT", 0, -28)

	self.changesScroll, self.changesContent = CreateScroll(tab, 0, -50, 940, 500)
	local y = 0
	for _, entry in ipairs(IW.Changelog:All()) do
		local title = MakeFont(self.changesContent, "GameFontNormal", "v" .. tostring(entry.version) .. "  " .. tostring(entry.title or ""))
		title:SetPoint("TOPLEFT", 6, -y)
		title:SetWidth(780)
		title:SetTextColor(0.62, 1, 0.72)
		local date = MakeFont(self.changesContent, "GameFontDisableSmall", tostring(entry.date or ""))
		date:SetPoint("TOPRIGHT", self.changesContent, "TOPRIGHT", -10, -y)
		date:SetJustifyH("RIGHT")

		local lines = {}
		for _, note in ipairs(entry.notes or {}) do
			local kind = IW.Changelog.kinds[note.kind] or IW.Changelog.kinds.changed
			lines[#lines + 1] = "|cff" .. kind.color .. "[" .. kind.label .. "]|r  " .. tostring(note.text)
		end
		local notes = MakeFont(self.changesContent, "GameFontHighlightSmall", table.concat(lines, "\n"))
		notes:SetPoint("TOPLEFT", 6, -(y + 22))
		notes:SetWidth(880)
		notes:SetWordWrap(true)
		notes:SetSpacing(3)
		y = y + 22 + TextHeight(notes, math.max(1, #lines * 16)) + 18
	end
	self.changesContent:SetHeight(math.max(1, y))
end

function UI:BuildSettings()
	local tab = self.tabs.settings
	local profilePanel = MakePanel(tab, 0, 0, 300, 238)
	MakePanelTitle(profilePanel, "CHALLENGE PROFILE")
	self.settingsProfileDescription = MakeFont(profilePanel, "GameFontHighlightSmall", "")
	self.settingsProfileDescription:SetPoint("TOPLEFT", 14, -120)
	self.settingsProfileDescription:SetWidth(272)
	self.settingsProfileDescription:SetWordWrap(true)
	self.profileDropdown = nil
	self.profileButton = nil
	if UIDropDownMenu_Initialize and UIDropDownMenu_CreateInfo and UIDropDownMenu_AddButton then
		local drop = CreateFrame("Frame", "IronwardProfileDropdown", profilePanel, "UIDropDownMenuTemplate")
		drop:SetPoint("TOPLEFT", 8, -34)
		UIDropDownMenu_SetWidth(drop, 242)
		UIDropDownMenu_Initialize(drop, function(_, level)
			for _, profile in ipairs(IW.Profiles:All()) do
				local info = UIDropDownMenu_CreateInfo()
				info.text = profile.name
				info.func = function()
					IW:SetProfile(profile.key)
					UIDropDownMenu_SetText(drop, profile.name)
					UI:RefreshSettings()
				end
				UIDropDownMenu_AddButton(info, level)
			end
		end)
		self.profileDropdown = drop
	else
		local button = MakeButton(profilePanel, "Profile: Iron Man", 250, 24, function()
			local current = IW:CurrentProfile()
			local list = IW.Profiles:All()
			for index, profile in ipairs(list) do
				if profile.key == current.key then
					local nextProfile = list[index % #list + 1]
					IW:SetProfile(nextProfile.key)
					UI:RefreshSettings()
					return
				end
			end
			IW:SetProfile("ironman")
			UI:RefreshSettings()
		end)
		button:SetPoint("TOPLEFT", 14, -38)
		self.profileButton = button
	end
	self.qualityButton = MakeButton(profilePanel, "Quality cap: Uncommon", 250, 24, function()
		local value = (tonumber(IW.charDB.customRules.maxQuality) or 2) + 1
		if value > 4 then
			value = 1
		end
		IW.Profiles:SetCustomRule("maxQuality", value)
		UI:RefreshSettings()
	end)
	self.qualityButton:SetPoint("TOPLEFT", 14, -72)
	self.customNote = MakeFont(profilePanel, "GameFontDisableSmall", "Custom rules are used only by the Custom profile.")
	self.customNote:SetPoint("TOPLEFT", 14, -102)
	self.customNote:SetWidth(272)
	self.customNote:SetWordWrap(true)

	local alertPanel = MakePanel(tab, 312, 0, 628, 146)
	MakePanelTitle(alertPanel, "ALERTS & PRICES")
	self.alertSoundCheck = CreateCheck(alertPanel, "Alert sound", 16, -38, function(value)
		IW.db.settings.alertSound = value
	end)
	self.bannerCheck = CreateCheck(alertPanel, "Screen banner", 180, -38, function(value)
		IW.db.settings.banner = value
	end)
	self.guildCheck = CreateCheck(alertPanel, "Guild announcement", 16, -70, function(value)
		IW.db.settings.announceGuild = value
	end)
	self.chatCheck = CreateCheck(alertPanel, "Say announcement", 180, -70, function(value)
		IW.db.settings.announceChat = value
	end)
	self.auctionatorCheck = CreateCheck(alertPanel, "Auctionator prices", 16, -102, function(value)
		IW.db.settings.auctionator = value
		IW.upgrades = IW.Upgrades
		if IW.Upgrades then
			IW.Upgrades:Refresh()
		end
	end)
	self.toastStyleButton = MakeButton(alertPanel, "Toast: gold", 130, 24, function()
		IW.db.settings.toastStyle = (IW.db.settings.toastStyle == "gold") and "emerald" or "gold"
		UI:RefreshSettings()
	end)
	self.toastStyleButton:SetPoint("TOPLEFT", 330, -100)
	local testAlert = MakeButton(alertPanel, "Test alert", 100, 24, function()
		UI:TestAlert()
	end)
	testAlert:SetPoint("TOPRIGHT", -14, -38)
	local testToast = MakeButton(alertPanel, "Test toast", 100, 24, function()
		UI:TestToast()
	end)
	testToast:SetPoint("TOPRIGHT", -14, -70)

	local hudPanel = MakePanel(tab, 312, -158, 628, 156)
	MakePanelTitle(hudPanel, "MINI-HUD")
	self.hudShowCheck = CreateCheck(hudPanel, "Show mini-HUD", 16, -38, function(value)
		IW.db.settings.showHud = value
		UI:ShowHUD(value)
	end)
	self.hudLockCheck = CreateCheck(hudPanel, "Lock mini-HUD", 180, -38, function(value)
		IW.db.settings.hudLocked = value
		UI:RefreshHUD()
	end)
	self.minimapCheck = CreateCheck(hudPanel, "Minimap button", 16, -70, function(value)
		IW.db.settings.showMinimap = value
		UI:RefreshMinimap()
	end)
	local scaleLabel = MakeFont(hudPanel, "GameFontDisableSmall", "HUD scale")
	scaleLabel:SetPoint("TOPLEFT", 16, -102)
	self.hudScale = CreateFrame("Slider", nil, hudPanel, "OptionsSliderTemplate")
	self.hudScale:SetPoint("TOPLEFT", 16, -118)
	self.hudScale:SetSize(250, 18)
	self.hudScale:SetMinMaxValues(0.70, 1.40)
	self.hudScale:SetValueStep(0.05)
	self.hudScale:SetObeyStepOnDrag(true)
	self.hudScale:SetScript("OnValueChanged", function(_, value)
		IW.db.settings.hudScale = math.max(0.70, math.min(1.40, tonumber(value) or 1))
		UI:RefreshHUD()
	end)
	self.hudScaleText = MakeFont(hudPanel, "GameFontDisableSmall", "100%")
	self.hudScaleText:SetPoint("LEFT", self.hudScale, "RIGHT", 10, 0)
	local reset = MakeButton(hudPanel, "Reset positions", 130, 24, function()
		IW:ResetUI()
	end)
	reset:SetPoint("TOPRIGHT", -14, -100)

	local custom = MakePanel(tab, 0, -326, 940, 244)
	MakePanelTitle(custom, "CUSTOM RULES")
	local customHint = MakeFont(custom, "GameFontDisableSmall", "These switches are saved per character and used when the Custom profile is active.")
	customHint:SetPoint("TOPLEFT", 14, -34)
	self.customChecks = {}
	local customDefs = {
		{ "banGems", "Ban sockets/gems", 16, -54 },
		{ "banEnchants", "Ban enchants", 16, -78 },
		{ "requireGreenBy20", "Green required by 20", 16, -102 },
		{ "allowProfessions", "Allow professions", 16, -126 },
		{ "allowFood", "Allow food buffs", 16, -150 },
		{ "allowPotions", "Allow potions/flasks", 16, -174 },
		{ "allowHealthstone", "Allow Healthstones", 16, -198 },
		{ "allowGroups", "Allow groups", 300, -54 },
		{ "allowDungeons", "Allow dungeons", 300, -78 },
		{ "allowRaids", "Allow raids", 300, -102 },
		{ "allowScenarios", "Allow scenarios/delves", 300, -126 },
		{ "allowPvP", "Allow PvP", 300, -150 },
		{ "noKills", "Pacifist: no kills", 300, -174 },
	}
	for _, definition in ipairs(customDefs) do
		local field, label, x, y = definition[1], definition[2], definition[3], definition[4]
		self.customChecks[field] = CreateCheck(custom, label, x, y, function(value)
			IW.Profiles:SetCustomRule(field, value)
		end)
	end
	local note = MakeFont(custom, "GameFontDisableSmall", "Quality cap is set in the profile panel. Changes rescan gear and activities immediately.")
	note:SetPoint("TOPLEFT", 16, -206)
	note:SetWidth(560)
	local clear = MakeButton(custom, "Clear log", 110, 24, function()
		IW.charDB.log = {}
		UI:RefreshOverview()
	end)
	clear:SetPoint("BOTTOMLEFT", 16, 0)
	local test = MakeButton(custom, "Test alert", 110, 24, function()
		UI:TestAlert()
	end)
	test:SetPoint("BOTTOMLEFT", 136, 0)
end

function UI:RefreshSettings()
	if not self.qualityButton then
		return
	end
	local profile = IW:CurrentProfile()
	if self.profileDropdown and UIDropDownMenu_SetText then
		UIDropDownMenu_SetText(self.profileDropdown, profile.name)
	end
	if self.profileButton then
		self.profileButton:SetText("Profile: " .. profile.name)
	end
	self.settingsProfileDescription:SetText(profile.description or "")
	local quality = profile.custom and (tonumber(IW.charDB.customRules.maxQuality) or 2) or IW:MaxQuality()
	self.qualityButton:SetText("Quality cap: " .. IW:QualityName(quality) .. " (" .. tostring(quality) .. ")")
	if profile.custom then
		self.qualityButton:Enable()
	else
		self.qualityButton:Disable()
	end
	self.customNote:SetText(profile.custom and "Custom rules are active for this profile." or "Custom rules are saved here and used only by the Custom profile.")
	if self.alertSoundCheck then
		self.alertSoundCheck:SetChecked(IW.db.settings.alertSound ~= false)
		self.bannerCheck:SetChecked(IW.db.settings.banner ~= false)
		self.guildCheck:SetChecked(IW.db.settings.announceGuild == true)
		self.chatCheck:SetChecked(IW.db.settings.announceChat == true)
		self.auctionatorCheck:SetChecked(IW.db.settings.auctionator ~= false)
		self.hudShowCheck:SetChecked(IW.db.settings.showHud ~= false)
		self.hudLockCheck:SetChecked(IW.db.settings.hudLocked == true)
		self.minimapCheck:SetChecked(IW.db.settings.showMinimap ~= false)
		self.toastStyleButton:SetText("Toast: " .. tostring(IW.db.settings.toastStyle or "gold"))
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
	local hud = CreateFrame("Frame", "IronwardHUD", UIParent, "BackdropTemplate")
	hud:SetSize(330, 156)
	hud:SetFrameStrata("MEDIUM")
	hud:SetClampedToScreen(true)
	hud:SetMovable(true)
	hud:EnableMouse(true)
	hud:RegisterForDrag("LeftButton")
	hud:SetScript("OnMouseDown", function(self)
		self.moved = false
	end)
	hud:SetScript("OnDragStart", function(self)
		if not IW.db.settings.hudLocked then
			self:StartMoving()
		end
	end)
	hud:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local point, _, relativePoint, x, y = self:GetPoint(1)
		if point and relativePoint then
			IW.charDB.hudPoint = { point, relativePoint, x or 0, y or 0 }
		end
		self.moved = true
	end)
	hud:SetScript("OnMouseUp", function(self, button)
		if self.moved then
			return
		end
		if button == "LeftButton" then
			UI:OpenTab("overview")
		elseif button == "RightButton" then
			UI:OpenTab("settings")
		end
	end)
	AddBackdrop(hud)
	hud:SetBackdropBorderColor(0.28, 0.70, 0.34, 1)
	hud:SetBackdropColor(0.02, 0.05, 0.03, 0.92)

	local accent = hud:CreateTexture(nil, "ARTWORK")
	accent:SetPoint("TOPLEFT", 5, -5)
	accent:SetPoint("BOTTOMLEFT", 5, 5)
	accent:SetWidth(3)
	accent:SetColorTexture(0.30, 0.95, 0.52, 1)

	local icon = hud:CreateTexture(nil, "ARTWORK")
	icon:SetTexture(IW:ProfileLogo())
	icon:SetSize(30, 30)
	icon:SetPoint("TOPLEFT", 14, -10)
	self.hudIcon = icon

	local title = MakeFont(hud, "GameFontNormal", "IRONWARD")
	title:SetPoint("TOPLEFT", 52, -12)
	title:SetTextColor(0.76, 1, 0.80)
	self.hudProfile = MakeFont(hud, "GameFontDisableSmall", "Iron Man")
	self.hudProfile:SetPoint("TOPLEFT", 52, -32)
	self.hudStatus = MakeFont(hud, "GameFontNormal", "OK")
	self.hudStatus:SetPoint("TOPRIGHT", -14, -12)
	self.hudStatus:SetJustifyH("RIGHT")
	self.hudGreens = MakeFont(hud, "GameFontHighlightSmall", "Greens: 0")
	self.hudGreens:SetPoint("TOPLEFT", 14, -56)
	self.hudWeakest = MakeFont(hud, "GameFontDisableSmall", "Weakest: not scanned")
	self.hudWeakest:SetPoint("TOPLEFT", 14, -76)
	self.hudWeakest:SetWidth(300)
	self.hudHint = MakeFont(hud, "GameFontDisableSmall", "Click for the hub  |  Right-click for settings")
	self.hudHint:SetPoint("TOPLEFT", 14, -96)
	self.hudOpen = MakeSmallButton(hud, "Open Hub", 92, 23, function()
		UI:OpenTab("overview")
	end)
	self.hudOpen:SetPoint("BOTTOMLEFT", 14, 10)
	self.hudLock = MakeSmallButton(hud, "Lock", 70, 23, function()
		IW.db.settings.hudLocked = not IW.db.settings.hudLocked
		UI:RefreshHUD()
		UI:RefreshSettings()
	end)
	self.hudLock:SetPoint("LEFT", self.hudOpen, "RIGHT", 8, 0)
	self.hudVersion = MakeSmallButton(hud, "v" .. tostring(IW.version), 84, 20, function()
		UI:OpenTab("changes")
	end)
	self.hudVersion:SetPoint("BOTTOMRIGHT", -14, 12)
	self.hud = hud
	return hud
end

function UI:RefreshHUD()
	if not self.hud then
		return
	end
	self:RefreshVersionButton()
	local status = IW:GetStatus()
	local color = self:StatusColor(status)
	self.hudProfile:SetText(IW:ProfileName())
	self.hudStatus:SetText(IW:StatusLabel())
	self.hudStatus:SetTextColor(color[1], color[2], color[3])
	if IW:MaxQuality() == 1 then
		self.hudGreens:SetText("Allowed: " .. tostring(IW.state.allowedCount or 0) .. "  |  Illegal: " .. tostring(IW.state.illegalCount or 0))
	else
		self.hudGreens:SetText("Greens: " .. tostring(IW.state.greenCount or 0) .. "  |  Illegal: " .. tostring(IW.state.illegalCount or 0))
	end
	local weakest = IW.state.weakestSlot
	self.hudWeakest:SetText("Weakest: " .. (weakest and (tostring(weakest.name) .. " (ilvl " .. tostring(weakest.ilvl or 0) .. ")") or "not scanned"))
	self.hudLock.label:SetText(IW.db.settings.hudLocked and "Unlock" or "Lock")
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
		IW:Print("|cffff8080The mini-HUD could not be created. Reload the UI and check for Lua errors.|r")
		return
	end
	hud:SetShown(show == true)
	if self.hudShowCheck then
		self.hudShowCheck:SetChecked(show == true)
	end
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
	local background = banner:CreateTexture(nil, "BACKGROUND")
	background:SetAllPoints()
	background:SetColorTexture(0.02, 0.04, 0.02, 0.94)
	banner.background = background
	banner.accent = banner:CreateTexture(nil, "ARTWORK")
	banner.accent:SetPoint("TOPLEFT")
	banner.accent:SetPoint("TOPRIGHT")
	banner.accent:SetHeight(4)
	banner.accent:SetColorTexture(0.95, 0.28, 0.24, 1)
	banner.title = MakeFont(banner, "GameFontNormalSmall", "IRONWARD PATROL")
	banner.title:SetPoint("TOPLEFT", 16, -10)
	banner.title:SetTextColor(0.72, 0.82, 0.72)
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
	if red then
		self.banner.accent:SetColorTexture(0.95, 0.28, 0.24, 1)
		self.banner.text:SetTextColor(1, 0.45, 0.40)
	else
		self.banner.accent:SetColorTexture(0.95, 0.78, 0.22, 1)
		self.banner.text:SetTextColor(1, 0.88, 0.45)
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
	toast:SetSize(430, 94)
	toast:SetPoint("TOP", UIParent, "TOP", 0, -108)
	toast:SetFrameStrata("FULLSCREEN_DIALOG")
	toast:SetClampedToScreen(true)
	toast:SetFrameLevel(1000)
	toast:Hide()
	AddBackdrop(toast)
	toast:SetBackdropColor(0.06, 0.05, 0.02, 0.97)
	toast:SetBackdropBorderColor(0.92, 0.72, 0.22, 1)
	toast.glow = toast:CreateTexture(nil, "BACKGROUND")
	toast.glow:SetPoint("TOPLEFT", 2, -2)
	toast.glow:SetPoint("BOTTOMRIGHT", -2, 2)
	toast.glow:SetColorTexture(0.90, 0.70, 0.20, 0.08)
	toast.icon = toast:CreateTexture(nil, "ARTWORK")
	toast.icon:SetTexture("Interface\\Icons\\INV_Misc_Trophy_Argent")
	toast.icon:SetSize(56, 56)
	toast.icon:SetPoint("LEFT", 14, 0)
	toast.title = MakeFont(toast, "GameFontNormalSmall", "ACHIEVEMENT EARNED")
	toast.title:SetPoint("TOPLEFT", 82, -12)
	toast.title:SetTextColor(0.98, 0.84, 0.38)
	toast.name = MakeFont(toast, "GameFontNormalLarge", "")
	toast.name:SetPoint("TOPLEFT", 82, -30)
	toast.name:SetWidth(330)
	toast.description = MakeFont(toast, "GameFontDisableSmall", "")
	toast.description:SetPoint("TOPLEFT", 82, -54)
	toast.description:SetWidth(330)
	toast.description:SetWordWrap(true)
	toast.points = MakeFont(toast, "GameFontNormalSmall", "")
	toast.points:SetPoint("BOTTOMRIGHT", -14, 10)
	toast.points:SetTextColor(0.98, 0.84, 0.38)
	toast:SetScript("OnUpdate", function(self, elapsed)
		self.elapsed = (self.elapsed or 0) + elapsed
		if self.elapsed < 0.35 then
			self:SetAlpha(self.elapsed / 0.35)
			self:SetPoint("TOP", UIParent, "TOP", 0, -108 + (1 - (self.elapsed / 0.35)) * 14)
		elseif self.elapsed > 5.8 then
			self:Hide()
			UI.toastActive = nil
			if UI.toastQueue and #UI.toastQueue > 0 then
				local nextDefinition = table.remove(UI.toastQueue, 1)
				UI:PlayToast(nextDefinition)
			end
		else
			self:SetAlpha(1)
			self:SetPoint("TOP", UIParent, "TOP", 0, -108)
		end
	end)
	self.toast = toast
	self.toastQueue = {}
end

function UI:PlayToast(definition)
	if not self.toast or not definition then
		return
	end
	local style = IW.db.settings.toastStyle or "gold"
	if style == "emerald" then
		self.toast:SetBackdropBorderColor(0.30, 0.92, 0.52, 1)
		self.toast.glow:SetColorTexture(0.20, 0.85, 0.40, 0.10)
		self.toast.title:SetTextColor(0.50, 1, 0.64)
	else
		self.toast:SetBackdropBorderColor(0.92, 0.72, 0.22, 1)
		self.toast.glow:SetColorTexture(0.90, 0.70, 0.20, 0.08)
		self.toast.title:SetTextColor(0.98, 0.84, 0.38)
	end
	self.toast.name:SetText(definition.name or "Achievement")
	self.toast.description:SetText(definition.description or "")
	self.toast.points:SetText("+" .. tostring(definition.points or 10) .. " points")
	self.toast.elapsed = 0
	self.toast:SetAlpha(0)
	self.toast:Show()
	self.toastActive = definition
	local kit = (SOUNDKIT and SOUNDKIT.ACHIEVEMENT_UNLOCKED) or 1288
	pcall(PlaySound, kit, "Master")
end

function UI:ShowAchievementToast(definition)
	if not definition then
		return
	end
	if not self.toast then
		self:CreateToast()
	end
	if self.toast:IsShown() then
		self.toastQueue[#self.toastQueue + 1] = definition
		return
	end
	self:PlayToast(definition)
end

function UI:TestToast()
	self:ShowAchievementToast({
		name = "Test Achievement",
		description = "The Ironward achievement engine is ready.",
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
		self.hudVersion.label:SetTextColor(0.95, 0.82, 0.35)
	else
		self.hudVersion.label:SetText("v" .. tostring(IW.version))
		self.hudVersion.label:SetTextColor(0.62, 0.70, 0.62)
	end
end

function UI:RefreshLogo()
	local path = IW:ProfileLogo()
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
		elseif self.currentTab == "achievements" then
			self:RefreshAchievements()
		elseif self.currentTab == "characters" then
			self:RefreshCharacters()
		elseif self.currentTab == "settings" then
			self:RefreshSettings()
		end
	end
end

IW:RegisterModule(function()
	UI:Create()
end)
