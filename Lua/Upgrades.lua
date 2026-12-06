-- Ironward upgrades.
-- Tooltips are the primary surface: every item tooltip gets a safe upgrade or
-- disallowed line based on the active profile. The same rules feed the Gear
-- tab's slot rows and catalog suggestions. Auctionator is optional and is used
-- only for cached buyout prices.

local _, IW = ...

local Upgrades = {}
IW.Upgrades = Upgrades

-- Catalog IDs are seeds from WoW Challenges green-item ranges. The client's
-- live item info is authoritative; invalid, unavailable, or class-incompatible
-- IDs are skipped. The list is intentionally data-only.
local CATALOG_IDS = {
			14175,
		14091,
		14127,
		14380,
		3310,
		6531,
		6610,
		14371,
		4035,
		7110,
		6263,
		2582,
		5770,
		7058,
		3309,
		10048,
		7048,
		7050,
		10288,
		14113,
		68747,
		3645,
		3315,
		6586,
		3058,
		7359,
		14560,
		9776,
		6557,
		15305,
		15142,
		15129,
		4251,
		9807,
		4246,
		6602,
		14966,
		14970,
		14968,
		14924,
		14928,
		14975,
		14977,
		14981,
		14931,
		14854,
		14859,
		14840,
		14915,
		14895,
		14900,
		10384,
		10203,
		10209,
		10133,
		7937,
		7936,
		12428,
		7930,
		36335,
		10086,
		15514,
		15511,
		6573,
		3835,
		3837,
		8203,
		10230,
		10329,
		10331,
		10076,
		10084,
		15665,
		14802,
		15577,
		4079,
		6411,
		7928,
		7926,
		6599,
		3656,
		4064,
		4067,
		15894,
		3653,
		3655,
		7108,
		14954,
		15552,
		15633,
		9804,
		7330,
		9753,
		14842,
		2021,
		7536,
		14947,
		4444,
		3719,
		6604,
		14179,
		15559,
		68743,
		6542,
		6575,
		9951,
		9959,
		9890,
		9919,
		7524,
		14229,
		10120,
		7053,
		63352,
		5180,
		21933,
		12043,
		25069,
		25068,
		12022,
		12039,
		8350,
		25055,
		25054,
		25057,
		11975,
		25053,
		12005,
		20828,
		36422,
		36420,
		9149,
		1404,
		21763,
		33791,
		727,
		15210,
		2078,
		2850,
		3186,
		3740,
		3849,
		29583,
		24913,
		24884,
		24840,
		36419,
		36436,
		36427,
		55404,
		82687,
		82701,
		82702,
		82704,
		81670,
		116711,
		159192,
		204914,
		204915,
		204916,
		204917,
		204919,
		198407,
		198451,
		198490,
		198539,
		198542,
		209953,
		209955,
		209956,
		209957,
		209958,
		224617,
		224620,
		224621,
		224664,
		256977,
		256994,
		257017,
		259942,
		256985,
		259911,
		264603,
		259915,
		264611,
		257021,
		259359,
		259360,
		237902,
		237907,
		237908,
		244738,
		244766,
		258939,
		258940,
		258941,
		258942,
		275488,
		258908,
		258909,
		258910,
		275528,
		275529,
		275530,
		275531,
		266208,
		264593,
		279217,
		279220,
		245752,
		224590,
		224596,
		224599,
		224669,
		224672,
		224667,
		256976,
		259924,
		239677,
		258912,
		224600,
		224603,
		224604,
		224605,
		224606,
		224607,
		224675,
		257000,
		257019,
		244553,
		244554,
		244764,
		258923,
		277780,
		274838,
		224612,
		224613,
		224615,
		224689,
		256982,
		257003,
		264561,
		264567,
		244561,
		244565,
		244566,
		244567,
		244568,
		244741,
		244765,
		258932,
		258933,
		258934,
		210085,
		210090,
		225647,
		204757,
		205090,
		248077,
		256987,
		260530,
		270978,
		237912,
		277810,
		264432,
		227693,
		259958,
		259963,
		258951,
		258952,
		275538,
		275539,
		275540,
		277808,
		258956,
		258957,
		268365,
		264617,
		264618,
		264619,
		204738,
		210122,
		209921,
		204749,
		204958,
		205095,
		49270,
		200,
		201,
		3598,
		2616,
		2615,
		2429,
		2431,
		2434,
		2370,
		49275,
		799,
		6523,
		6524,
		49271,
		3890,
		2472,
		2143,
		15004,
		2398,
		847,
		285,
		2417,
		2421,
		2419,
		2418,
		2420,
		286,
		287,
		2152,
		62266,
		2425,
		2424,
		2427,
		8092,
		8093,
		62253,
		38649,
		38650,
		3469,
		2852,
		2853,
}

local function ItemLink(id)
	return "item:" .. tostring(id)
end

local function ItemFromID(id, link)
	local rules = IW.Rules
	if not rules or not rules.ItemFromLink then
		return nil
	end
	link = link or ItemLink(id)
	local info = rules.ItemFromLink(link)
	if info then
		info.id = tonumber(id) or info.id
		info.link = link
	end
	return info
end

local function IsUsable(info)
	if not info or not info.ilvl or info.ilvl <= 0 then
		return false, "The client has not loaded this item yet."
	end
	if not info.name or info.name:match("^Item %d+$") then
		return false, "The client has not loaded this item's details yet."
	end
	local usable, reason = IW.Rules.ClassCanUse(info)
	if not usable then
		return false, reason
	end
	return true, nil
end

function Upgrades:CanUseItem(info)
	local level = IW:PlayerLevel()
	if not info then
		return false, "Unknown item."
	end
	local usable, reason = IsUsable(info)
	if not usable then
		return false, reason
	end
	local slot = IW.Rules.EquippedSlot(info.equipLoc)
	if not slot then
		return false, "This item is not equippable."
	end
	if info.reqLevel and info.reqLevel > level then
		return false, "Requires level " .. info.reqLevel .. ".", slot
	end
	if info.quality > IW:MaxQuality() then
		return false, IW:QualityName(info.quality) .. " quality is above your " .. IW:QualityName(IW:MaxQuality()) .. " cap.", slot
	end
	if IW:Allowed("banGems") and (info.hasSocket or info.hasGem) then
		return false, "Sockets and gems are not allowed by this profile.", slot
	end
	if IW:Allowed("banEnchants") and info.hasEnchant
		and not (IW.Rules.IsAllowedEnchant and IW.Rules.IsAllowedEnchant(slot, info)) then
		return false, "Enchants are not allowed by this profile.", slot
	end
	return true, nil, slot
end

function Upgrades:GetEquipped(slot)
	return IW.Rules and IW.Rules.GetEquipped and IW.Rules:GetEquipped(slot)
end

function Upgrades:GetStatScore(info)
	if not info or type(info.stats) ~= "table" then
		return nil
	end
	local total, found = 0, false
	for key, value in pairs(info.stats) do
		local number = IW:Number(value)
		if number and not tostring(key):find("SOCKET", 1, true) then
			total = total + number
			found = true
		end
	end
	return found and total or nil
end

function Upgrades:GetDelta(info, slot)
	local equipped = self:GetEquipped(slot)
	local current = equipped and equipped.ilvl or 0
	local delta = (info.ilvl or 0) - current
	-- Item level alone can recommend an item that is worse for this slot.
	-- When both client stat tables are available, a lower total stat budget is
	-- treated as a sidegrade and gets no misleading "upgrade" label.
	local candidateScore = self:GetStatScore(info)
	local equippedScore = self:GetStatScore(equipped)
	if equipped and candidateScore and equippedScore and candidateScore < equippedScore then
		return 0, equipped, candidateScore - equippedScore
	end
	return delta, equipped, (candidateScore and equippedScore) and (candidateScore - equippedScore) or nil
end

function Upgrades:GetAuctionatorPrice(itemID)
	if not itemID or not IW.db or not IW.db.settings.auctionator then
		return nil
	end
	local cached = IW.priceCache[itemID]
	if cached and (IW:Now() - cached.time) < 300 then
		return cached.price
	end
	local api = Auctionator and Auctionator.API and Auctionator.API.v1
	if not api then
		return nil
	end
	local names = { "GetAuctionPriceByItemID", "GetAuctionPrice", "GetPriceByItemID", "GetBuyoutPrice" }
	for _, name in ipairs(names) do
		local func = api[name]
		if type(func) == "function" then
			local ok, value = pcall(func, IW.name or "Ironward", itemID)
			if not ok then
				-- Some Auctionator builds/forks expose the price getter without a
				-- caller-id parameter. Try the simple shape as a compatibility path.
				ok, value = pcall(func, itemID)
			end
			if ok then
				local price
				if type(value) == "number" then
					price = IW:Number(value)
				elseif type(value) == "table" then
					price = IW:Number(value.copper or value.price or value.buyout)
				elseif type(value) == "string" then
					price = IW:Number(value)
				end
				if type(price) == "number" and price > 0 then
					IW.priceCache[itemID] = { price = price, time = IW:Now() }
					return price
				end
			end
		end
	end
	return nil
end

function Upgrades:Track(itemID, source)
	itemID = tonumber(itemID)
	if not itemID or not IW.charDB then
		return false
	end
	local info = ItemFromID(itemID)
	if not info then
		return false
	end
	IW.charDB.wishlist = IW.charDB.wishlist or {}
	IW.charDB.wishlist[itemID] = {
		id = itemID,
		name = info.name,
		link = info.link,
		quality = info.quality,
		ilvl = info.ilvl,
		source = source or "Manual",
		trackedAt = IW:Now(),
	}
	IW:Print("Tracking |cff7dffb0" .. tostring(info.name) .. "|r from " .. tostring(source or "manual") .. ".")
	self:CheckEquipped()
	if IW.UI then
		IW.UI:Refresh()
	end
	return true
end

function Upgrades:GetTracked()
	local list = {}
	for _, record in pairs(IW.charDB and IW.charDB.wishlist or {}) do
		list[#list + 1] = record
	end
	table.sort(list, function(a, b)
		return (a.ilvl or 0) > (b.ilvl or 0)
	end)
	return list
end

function Upgrades:CheckEquipped()
	if not IW.charDB or not IW.Rules then
		return
	end
	IW.charDB.history = IW.charDB.history or {}
	IW.charDB.flags = IW.charDB.flags or {}
	for _, slot in ipairs(IW.Rules.SLOTS) do
		local info = IW.Rules:GetEquipped(slot.id)
		if info and IW.charDB.wishlist and IW.charDB.wishlist[info.id] then
			local record = IW.charDB.wishlist[info.id]
			local source = tostring(record.source or "")
			local already = false
			for _, history in ipairs(IW.charDB.history) do
				if history.id == info.id then
					already = true
					break
				end
			end
			if not already then
				IW.charDB.history[#IW.charDB.history + 1] = {
					id = info.id,
					name = info.name,
					quality = info.quality,
					slot = slot.name,
					source = source,
					ilvl = info.ilvl,
					time = IW:Now(),
				}
			end
			if info.quality == 2 and (source:find("Auction", 1, true) or source:find("Vendor", 1, true)) then
				IW.charDB.flags.thrifty = true
				if IW.Achievements then
					IW.Achievements:Update()
				end
			end
		end
	end
end

function Upgrades:GetCatalogSuggestions(limit)
	-- Fresh clients have not seen most catalog items yet. Ask the client to
	-- populate its local cache; suggestions appear on the item-info event.
	if C_Item and C_Item.RequestLoadItemDataByID then
		local now = IW:Now()
		if not self.catalogRequestedAt or now - self.catalogRequestedAt > 30 then
			for _, id in ipairs(CATALOG_IDS) do
				if not ItemFromID(id) then
					pcall(C_Item.RequestLoadItemDataByID, id)
				end
			end
			self.catalogRequestedAt = now
		end
	end
	local list = {}
	local level = IW:PlayerLevel()
	for _, id in ipairs(CATALOG_IDS) do
		local info = ItemFromID(id)
		local safe, _, slot = self:CanUseItem(info)
		if safe and info.reqLevel <= level and slot then
			local delta, equipped = self:GetDelta(info, slot)
			if delta > 0 then
				list[#list + 1] = {
					id = info.id,
					name = info.name,
					link = info.link,
					quality = info.quality,
					ilvl = info.ilvl,
					slot = slot,
					slotName = IW.Rules.SlotName(slot),
					delta = delta,
					equipped = equipped and equipped.ilvl or 0,
					price = self:GetAuctionatorPrice(info.id),
					source = "Catalog",
				}
			end
		end
	end
	for _, record in pairs(IW.charDB.wishlist or {}) do
		local info = ItemFromID(record.id)
		if info then
			local safe, _, slot = self:CanUseItem(info)
			if safe and slot then
				local delta, equipped = self:GetDelta(info, slot)
				if delta > 0 then
					list[#list + 1] = {
						id = info.id,
						name = info.name,
						link = info.link,
						quality = info.quality,
						ilvl = info.ilvl,
						slot = slot,
						slotName = IW.Rules.SlotName(slot),
						delta = delta,
						equipped = equipped and equipped.ilvl or 0,
						price = self:GetAuctionatorPrice(info.id),
						source = record.source or "Tracked",
					}
				end
			end
		end
	end
	table.sort(list, function(a, b)
		if a.delta ~= b.delta then
			return a.delta > b.delta
		end
		return (a.ilvl or 0) > (b.ilvl or 0)
	end)
	while #list > (limit or 12) do
		table.remove(list)
	end
	return list
end

function Upgrades:GetSlotRows()
	local rows = {}
	for _, slot in ipairs(IW.Rules and IW.Rules.SLOTS or {}) do
		if slot.core then
			local info = self:GetEquipped(slot.id)
			rows[#rows + 1] = {
				slot = slot.id,
				name = slot.name,
				item = info,
				ilvl = info and info.ilvl or 0,
				quality = info and info.quality or 0,
				empty = not info,
			}
		end
	end
	table.sort(rows, function(a, b)
		if a.ilvl ~= b.ilvl then
			return a.ilvl < b.ilvl
		end
		return a.slot < b.slot
	end)
	return rows
end

function Upgrades:GetWeakestSlots(limit)
	local rows = self:GetSlotRows()
	local list = {}
	for index = 1, math.min(limit or 3, #rows) do
		list[#list + 1] = rows[index]
	end
	return list
end

function Upgrades:AddTooltipLine(tooltip, itemID, link)
	if not tooltip or not itemID then
		return
	end
	local info = ItemFromID(itemID, link)
	if not info then
		return
	end
	local safe, reason, slot = self:CanUseItem(info)
	if not slot then
		return
	end
	local key = tostring(itemID) .. ":" .. IW:ProfileKey() .. ":" .. tostring(safe)
	if tooltip.iwKey == key then
		return
	end
	tooltip.iwKey = key
	if not safe then
		tooltip:AddLine("|cffff5a52[Ironward: DISALLOWED]|r " .. tostring(reason or "This item breaks the active profile."), 1, 0.30, 0.25, true)
		return
	end
	local delta, equipped = self:GetDelta(info, slot)
	if delta <= 0 then
		return
	end
	local slotName = IW.Rules.SlotName(slot)
	if not equipped or (equipped.ilvl or 0) <= 0 then
		tooltip:AddLine("|cff7dffb0[Ironward: Empty Slot Upgrade]|r " .. slotName, 0.30, 1, 0.55, true)
	else
		tooltip:AddLine("|cff7dffb0[Ironward: +" .. tostring(delta) .. " ilvl Upgrade]|r " .. slotName, 0.30, 1, 0.55, true)
	end
	local price = self:GetAuctionatorPrice(itemID)
	if price and IW.db.settings.auctionator then
		tooltip:AddLine("|cffd8b45aIronward: " .. IW:FormatMoney(price) .. " Auctionator|r", 0.82, 0.72, 0.38, false)
	end
end

function Upgrades:PrepareTooltip(tooltip)
	if not tooltip or tooltip.iwHooked then
		return
	end
	tooltip.iwHooked = true
	if tooltip.HookScript then
		pcall(tooltip.HookScript, tooltip, "OnTooltipCleared", function(self)
			self.iwKey = nil
		end)
	end
end

function Upgrades:InstallTooltipHooks()
	if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
		pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Item, function(tooltip, data)
			self:PrepareTooltip(tooltip)
			local itemID = data and (data.id or data.itemID)
			local link = data and (data.hyperlink or data.itemLink)
			if itemID then
				self:AddTooltipLine(tooltip, itemID, link)
			end
		end)
	end
	if GameTooltip and GameTooltip.HookScript then
		pcall(GameTooltip.HookScript, GameTooltip, "OnTooltipSetItem", function(tooltip)
			self:PrepareTooltip(tooltip)
			local _, link = tooltip:GetItem()
			local itemID = link and tonumber(link:match("item:(%d+)"))
			if itemID then
				self:AddTooltipLine(tooltip, itemID, link)
			end
		end)
	end
end

function Upgrades:Refresh()
	IW.priceCache = {}
	if IW.UI then
		IW.UI:Refresh()
	end
end

Upgrades:InstallTooltipHooks()

local itemInfoRefreshPending = false

IW:RegisterModule(function()
	IW:On("MERCHANT_SHOW", function()
		if IW.UI then
			IW.UI:Refresh()
		end
	end)
	IW:On("AUCTION_HOUSE_SHOW", function()
		if IW.UI then
			IW.UI:Refresh()
		end
	end)
	IW:On("GET_ITEM_INFO_RECEIVED", function()
		if itemInfoRefreshPending then
			return
		end
		itemInfoRefreshPending = true
		local function refresh()
			itemInfoRefreshPending = false
			if IW.UI then
				IW.UI:Refresh()
			end
		end
		if C_Timer and C_Timer.After then
			C_Timer.After(0.2, refresh)
		else
			refresh()
		end
	end)
	IW:On("PLAYER_EQUIPMENT_CHANGED", function()
		Upgrades:CheckEquipped()
	end)
end)
