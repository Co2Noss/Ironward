-- Ironward upgrades.
-- Tooltips are the primary surface: every item tooltip gets a safe upgrade or
-- disallowed line based on the active profile. The same rules feed the Gear
-- tab's slot rows, catalog suggestions, and Chromie Time vendor packs.
-- Auctionator is optional and is used only for cached buyout prices.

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

local function IsSyntheticLink(link, id)
	if type(link) ~= "string" then
		return true
	end
	local rest = link:match("^item:" .. tostring(id) .. "(.*)$")
	if not rest then
		return true
	end
	return rest == "" or rest:match("^:+$") ~= nil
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

local function ReadMinLevel(linkOrID)
	if not linkOrID then
		return nil, false
	end
	-- Prefer C_Item: modern tuple keeps itemLevel and itemMinLevel distinct.
	-- Returns required, trusted. trusted=false means "do not treat as a gate".
	-- Trust itemMinLevel even when it equals itemLevel — that pairing is real
	-- on many base greens. Scaled false positives are handled in ItemFromLink.
	if C_Item and C_Item.GetItemInfo then
		local ok, name, _, _, _, itemMinLevel = pcall(C_Item.GetItemInfo, linkOrID)
		if ok and name ~= nil then
			return IW:Number(itemMinLevel) or 0, true
		end
	end
	if GetItemInfo then
		local ok, name, _, _, value4, value5 = pcall(GetItemInfo, linkOrID)
		if ok and name ~= nil then
			-- Short classic tuple: 4th return is minLevel. Modern: 5th is.
			if type(value5) == "string" then
				return IW:Number(value4) or 0, true
			end
			return IW:Number(value5) or 0, true
		end
	end
	return nil, false
end

local function IsItemIDEquipped(itemID)
	itemID = IW:Number(itemID)
	if not itemID or not GetInventoryItemID then
		return false
	end
	for slot = 1, 19 do
		-- Empty slots return nil/no value; Retail tonumber errors on nil
		-- ("value expected"), so never pass an empty result through.
		local raw = GetInventoryItemID("player", slot)
		local worn = raw ~= nil and IW:Number(raw) or nil
		if worn and worn == itemID then
			return true
		end
	end
	return false
end

function Upgrades:GetRequiredLevel(info)
	if not info then
		return 0
	end
	-- ItemFromLink (and trusted AH keys) mark the requirement as already
	-- settled. Do not re-query after a scaled false-positive was zeroed.
	if info.reqLevelResolved or info.reqLevelKnown then
		return IW:Number(info.reqLevel) or 0
	end
	local required = IW:Number(info.reqLevel) or 0
	if required > 0 then
		return required
	end
	-- Wishlist / synthetic records without a settled requirement may ask the
	-- client once. itemMinLevel is trusted as-is (including when it equals ilvl).
	local link = info.link or info.id
	local fallback, trusted = ReadMinLevel(link)
	if trusted then
		return fallback or 0
	end
	return 0
end

function Upgrades:CanUseItem(info)
	local level = IW:PlayerLevel()
	if not info then
		return false, "Unknown item."
	end
	-- Slot first so quality can flag bag blues even when this class cannot wear
	-- the armor type (previously IsUsable failed with no slot → silent tooltip).
	local slot = IW.Rules and IW.Rules.EquippedSlot and IW.Rules.EquippedSlot(info.equipLoc)
	if not slot then
		return false, "This item is not equippable."
	end
	local quality = IW:Number(info.quality) or 0
	if quality > IW:MaxQuality() then
		return false, IW:QualityName(quality) .. " quality is above your " .. IW:QualityName(IW:MaxQuality()) .. " cap.", slot
	end
	local usable, reason = IsUsable(info)
	if not usable then
		-- No slot: tooltip stays quiet on class/load misses; quality already handled.
		return false, reason
	end
	local required = self:GetRequiredLevel(info)
	-- The client already accepted any currently equipped copy of this item.
	if required > level and IsItemIDEquipped(info.id) then
		required = 0
	end
	-- Only emit a level gate when we have a trusted requirement. An unknown
	-- or untrusted min-level must not become a DISALLOWED line.
	if required > level then
		return false, "Requires level " .. required .. ".", slot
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
	-- Callers already check CanUseItem, but keep the comparison honest if a
	-- required level ever changes or a record is evaluated directly.
	if not info or self:GetRequiredLevel(info) > IW:PlayerLevel() then
		return 0, equipped, nil
	end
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

function Upgrades:Track(itemID, source, link)
	itemID = tonumber(itemID)
	if not itemID or not IW.charDB then
		return false
	end
	local info = ItemFromID(itemID, link)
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
		reqLevel = self:GetRequiredLevel(info),
		source = source or "Manual",
		trackedAt = IW:Now(),
	}
	self:CheckEquipped()
	self.catalogCacheKey = nil
	if IW.UI and IW.UI.RefreshForEvent then
		IW.UI:RefreshForEvent("gear")
	elseif IW.UI then
		IW.UI:Refresh()
	end
	return true
end

function Upgrades:GetLiveItems(wanted)
	if wanted then
		local any = false
		for _ in pairs(wanted) do
			any = true
			break
		end
		if not any then
			return {}
		end
	end
	local items = {}
	local function add(info, remembered, liveSource)
		if not info or not info.id then
			return
		end
		if wanted and not wanted[info.id] then
			return
		end
		-- Player-applied enchants and gems belong to one copy, not to the
		-- item family. Keep the clean item's rules while borrowing the live
		-- link, item level, and required level.
		local base = ItemFromID(info.id)
		if base then
			base.link = info.link or base.link
			base.ilvl = info.ilvl or base.ilvl
			base.tupleIlvl = info.tupleIlvl or base.tupleIlvl
			if info.reqLevelKnown or info.reqLevelResolved then
				base.reqLevel = info.reqLevel
				base.reqLevelKnown = info.reqLevelKnown
				base.reqLevelResolved = true
			end
			base.hasSocket = info.hasSocket or base.hasSocket
			base.stats = info.stats
			base.unverified = info.unverified
			base.hasGem = false
			base.hasEnchant = false
			base.liveSource = liveSource or info.liveSource
			info = base
		elseif liveSource then
			info.liveSource = liveSource
		end
		local current = items[info.id]
		if remembered then
			if not current or not current.remembered or self:GetRequiredLevel(info) > self:GetRequiredLevel(current) then
				info.remembered = true
				info.liveSource = info.liveSource or "tooltip"
				items[info.id] = info
			end
			return
		end
		if current and current.remembered then
			return
		end
		-- Prefer bags over AH over other live hits when levels tie.
		local rank = { bags = 3, auction = 2, tooltip = 1 }
		if not current
			or self:GetRequiredLevel(info) < self:GetRequiredLevel(current)
			or (self:GetRequiredLevel(info) == self:GetRequiredLevel(current)
				and (rank[info.liveSource] or 0) > (rank[current.liveSource] or 0))
		then
			items[info.id] = info
		end
	end

	-- Bag links carry the item's actual scaling, bonus IDs, and level
	-- requirement. A synthetic item:<id> link can have a different minimum
	-- level than the item the player is looking at.
	local container = C_Container
	local getSlots = container and container.GetContainerNumSlots or GetContainerNumSlots
	local getLink = container and container.GetContainerItemLink or GetContainerItemLink
	if getSlots and getLink and IW.Rules and IW.Rules.ItemFromLink then
		for bag = 0, (NUM_BAG_SLOTS or 4) do
			local slotsOk, slots = pcall(getSlots, bag)
			if slotsOk and slots then
				for slot = 1, slots do
					local linkOk, link = pcall(getLink, bag, slot)
					if linkOk and link then
						local id = tonumber(link:match("item:(%d+)"))
						if id and (not wanted or wanted[id]) then
							add(IW.Rules.ItemFromLink(link), nil, "bags")
						end
					end
				end
			end
		end
	end

	-- Auction House summary results expose the exact item key, and the
	-- client can resolve that key's required level even when the base item
	-- link has a lower one.
	if C_AuctionHouse and C_AuctionHouse.GetBrowseResults then
		local ok, results = pcall(C_AuctionHouse.GetBrowseResults)
		if ok and type(results) == "table" then
			for _, result in ipairs(results) do
				local key = result and result.itemKey
				local id = key and IW:Number(key.itemID)
				if id and (not wanted or wanted[id]) then
					local link
					if C_AuctionHouse.GetItemKeySampleLink then
						local linkOk, sample = pcall(C_AuctionHouse.GetItemKeySampleLink, key)
						if linkOk and type(sample) == "string" then
							link = sample
						end
					end
					-- Some clients expose individual search results but no
					-- sample link; their itemLink is still the real item.
					if not link and C_AuctionHouse.GetNumItemSearchResults and C_AuctionHouse.GetItemSearchResultInfo then
						local countOk, count = pcall(C_AuctionHouse.GetNumItemSearchResults, key)
						if countOk and count and count > 0 then
							local resultOk, searchResult = pcall(C_AuctionHouse.GetItemSearchResultInfo, key, 1)
							if resultOk and searchResult and type(searchResult.itemLink) == "string" then
								link = searchResult.itemLink
							end
						end
					end
					local resolved = link and IW.Rules.ItemFromLink(link) or nil
					local info = resolved or ItemFromID(id)
					if info then
						if link then
							-- Keep the real link even when the client has not cached the
							-- sample item yet, so tracking can ask for the scaled level.
							info.link = link
							if IsSyntheticLink(link, id) then
								info.unverified = true
							end
						end
						if not resolved then
							-- The key still carries the real item level, name, and quality
							-- whenever the link cannot be read yet. The base item's stats
							-- belong to a different item level, so do not rank with them.
							if C_AuctionHouse.GetItemKeyInfo then
								local keyOk, keyInfo = pcall(C_AuctionHouse.GetItemKeyInfo, key)
								if keyOk and keyInfo then
									info.name = IW:Text(keyInfo.itemName) or info.name
									info.quality = IW:Number(keyInfo.quality) or info.quality
									info.icon = IW:Number(keyInfo.iconFileID) or info.icon
								end
							end
							local itemLevel = IW:Number(key.itemLevel)
							if itemLevel and itemLevel > 0 then
								info.ilvl = itemLevel
							end
							info.stats = nil
							info.unverified = true
						end
						if C_AuctionHouse.GetItemKeyRequiredLevel then
							local reqOk, required = pcall(C_AuctionHouse.GetItemKeyRequiredLevel, key)
							local value = reqOk and IW:Number(required) or nil
							if value ~= nil then
								local keyIlvl = IW:Number(key.itemLevel) or IW:Number(info.ilvl) or 0
								-- AH keys sometimes report item level as the
								-- "required" level for scaled listings.
								if value > 0 and keyIlvl > 0 and value == keyIlvl then
									info.reqLevel = 0
								else
									info.reqLevel = value
								end
								info.reqLevelKnown = true
								info.reqLevelResolved = true
							end
						end
						add(info, nil, "auction")
					end
				end
			end
		end
	end
	for id, info in pairs(self.rememberedItems or {}) do
		if not wanted or wanted[id] then
			add(info, true, "tooltip")
		end
	end
	return items
end

-- Human-readable where-to-find label for Gear rows and tooltips.
function Upgrades:DescribeSource(record)
	if not record then
		return "Unknown"
	end
	local kind = record.sourceKind
	if kind == "merchant" then
		local name = record.vendorName or "open vendor"
		if record.vendorZone and record.vendorZone ~= "" then
			return "Open vendor: " .. tostring(name) .. " (" .. tostring(record.vendorZone) .. ")"
		end
		return "Open vendor: " .. tostring(name)
	end
	if kind == "vendor" then
		local name = record.vendorName or "Chromie vendor"
		if record.vendorZone and record.vendorZone ~= "" then
			return "Vendor: " .. tostring(name) .. " · " .. tostring(record.vendorZone)
		end
		return "Vendor: " .. tostring(name)
	end
	if kind == "bags" then
		return "In your bags"
	end
	if kind == "auction" then
		return "Auction House (open browse page)"
	end
	if kind == "tooltip" then
		return "Recently inspected"
	end
	if kind == "tracked" then
		return tostring(record.source or "Wishlist")
	end
	-- Seed list with no live hit: honest about what the player can do.
	return "AH / world drop (no vendor pinned)"
end

function Upgrades:RememberItem(info)
	if not info or not info.id then
		return
	end
	-- Only above-level tooltips need to override base catalog data.
	if self:GetRequiredLevel(info) <= IW:PlayerLevel() then
		return
	end
	self.rememberedItems = self.rememberedItems or {}
	if IsSyntheticLink(info.link, info.id) then
		info.unverified = true
	end
	local previous = self.rememberedItems[info.id]
	if previous and self:GetRequiredLevel(previous) >= self:GetRequiredLevel(info) then
		return
	end
	self.rememberedItems[info.id] = info
	if IW.UI and IW.UI.RefreshForEvent and not self.rememberedRefresh then
		self.rememberedRefresh = true
		if C_Timer and C_Timer.After then
			C_Timer.After(0, function()
				self.rememberedRefresh = false
				if IW.UI and IW.UI.RefreshForEvent then
					IW.UI:RefreshForEvent("gear")
				end
			end)
		else
			self.rememberedRefresh = false
		end
	end
end

function Upgrades:GetTracked()
	local list = {}
	local wishlist = IW.charDB and IW.charDB.wishlist or {}
	local unresolved = {}
	for id, record in pairs(wishlist) do
		local numeric = tonumber(record.id or id)
		if numeric and (record.reqLevel == nil or record.link == nil or IsSyntheticLink(record.link, numeric)) then
			unresolved[numeric] = true
		end
	end
	-- Only records that still need a requirement or a link trigger a scan.
	local live = self:GetLiveItems(unresolved)
	for id, record in pairs(wishlist) do
		local view = {}
		for key, value in pairs(record) do
			view[key] = value
		end
		local numeric = tonumber(record.id or id)
		if numeric and view.id == nil then
			view.id = numeric
		end
		view.baseData = IsSyntheticLink(view.link, numeric or view.id)
		if numeric and unresolved[numeric] then
			local info = live[numeric] or ItemFromID(numeric, record.link)
			if info then
				view.id = numeric
				view.name = info.name or view.name
				view.quality = info.quality or view.quality
									view.link = info.link or view.link
					view.ilvl = info.ilvl or view.ilvl
					view.reqLevel = self:GetRequiredLevel(info)
					view.baseData = info.unverified or IsSyntheticLink(view.link, numeric)
				end
		end
		list[#list + 1] = view
	end
	table.sort(list, function(a, b)
		return (a.ilvl or 0) > (b.ilvl or 0)
	end)
	return list
end

local function IsPurchaseSource(source)
	if type(source) ~= "string" then
		return false
	end
	return source:find("Auction", 1, true) ~= nil or source:find("Vendor", 1, true) ~= nil
end

local function ItemLinkFromText(text)
	text = IW:Text(text)
	if not text then
		return nil
	end
	return text:match("|H(item:[^|]+)|h") or text:match("(item:%d+[%d:%-]*)")
end

local function IsAuctionWon(notification)
	local won = Enum and Enum.AuctionHouseNotification and Enum.AuctionHouseNotification.AuctionWon
	return notification == (won or 2)
end

function Upgrades:NoteAcquired(itemID, link, source)
	itemID = IW:Number(itemID)
	local sourceText = IW:Text(source)
	if not itemID or not sourceText or not IW.charDB then
		return
	end
	IW.charDB.acquired = IW.charDB.acquired or {}
	IW.charDB.acquired[itemID] = {
		source = sourceText,
		link = IW:Text(link),
		at = IW:Now(),
	}
	-- Purchases can sit in the mailbox or the bag for a while. Keep a month
	-- of provenance and drop everything older so the map cannot grow forever.
	local cutoff = IW:Now() - 2592000
	for id, record in pairs(IW.charDB.acquired) do
		if type(record) ~= "table" or (IW:Number(record.at) or 0) < cutoff then
			IW.charDB.acquired[id] = nil
		end
	end
	self:CheckEquipped()
end

function Upgrades:NoteAcquiredFromLink(link, source)
	local text = IW:Text(link)
	if not text then
		return
	end
	local itemID = tonumber(text:match("item:(%d+)"))
	if itemID then
		self:NoteAcquired(itemID, text, source)
	end
end

function Upgrades:CheckEquipped()
	if not IW.charDB or not IW.Rules then
		return
	end
	IW.charDB.history = IW.charDB.history or {}
	IW.charDB.flags = IW.charDB.flags or {}
	IW.charDB.acquired = IW.charDB.acquired or {}
	local acquired = IW.charDB.acquired
	local changed = false
	for _, slot in ipairs(IW.Rules.SLOTS) do
		local info = IW.Rules:GetEquipped(slot.id)
		if info then
			local record = IW.charDB.wishlist and IW.charDB.wishlist[info.id]
			local purchase = acquired[info.id]
			local source = record and record.source or nil
			if purchase and IsPurchaseSource(purchase.source) then
				source = purchase.source
			end
			if source then
				source = tostring(source)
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
					changed = true
				end
				local safe = select(1, self:CanUseItem(info))
				if info.quality == 2 and safe and IsPurchaseSource(source) then
					if not IW.charDB.flags.thrifty then
						IW.charDB.flags.thrifty = true
						changed = true
					end
					if purchase then
						acquired[info.id] = nil
					end
				end
			end
		end
	end
	if changed then
		if IW.Achievements then
			IW.Achievements:Update()
		end
		if IW.UI then
			IW.UI:Refresh()
		end
	end
end

local function SuggestionSort(a, b)
	-- Open-merchant hits first, then bigger ilvl jumps.
	local aLive = a.sourceKind == "merchant" and 1 or 0
	local bLive = b.sourceKind == "merchant" and 1 or 0
	if aLive ~= bLive then
		return aLive > bLive
	end
	if a.delta ~= b.delta then
		return a.delta > b.delta
	end
	return (a.ilvl or 0) > (b.ilvl or 0)
end

local function LevelOverlapLocal(minA, maxA, minB, maxB)
	minA = tonumber(minA) or 1
	maxA = tonumber(maxA) or 90
	minB = tonumber(minB) or 1
	maxB = tonumber(maxB) or 90
	return minA <= maxB and minB <= maxA
end

function Upgrades:BuildSuggestion(info, source, extras)
	if not info then
		return nil
	end
	local safe, _, slot = self:CanUseItem(info)
	local level = IW:PlayerLevel()
	local required = self:GetRequiredLevel(info)
	if not safe or not slot or required > level then
		return nil
	end
	-- Belt-and-suspenders: if min-level is unknown/zero but the item power is
	-- clearly a higher band (ilvl-80 ring on a level-10 alt), do not suggest it.
	extras = extras or {}
	if required <= 0 then
		local ilvl = IW:Number(info.ilvl) or 0
		if ilvl >= 40 and ilvl > (level + 15) then
			return nil
		end
	end
	local delta, equipped = self:GetDelta(info, slot)
	if delta <= 0 then
		return nil
	end
	return {
		id = info.id,
		name = info.name,
		link = info.link,
		icon = info.icon,
		quality = info.quality,
		ilvl = info.ilvl,
		reqLevel = required,
		slot = slot,
		slotName = IW.Rules.SlotName(slot),
		delta = delta,
		equipped = equipped and equipped.ilvl or 0,
		price = extras.price or self:GetAuctionatorPrice(info.id),
		source = source,
		sourceKind = extras.sourceKind,
		vendorName = extras.vendorName,
		vendorZone = extras.vendorZone,
		vendorId = extras.vendorId,
		merchantIndex = extras.merchantIndex,
		baseData = extras.baseData,
	}
end

function Upgrades:GetVendorSuggestions(limit)
	if not IW.Vendors then
		return {}
	end
	IW.Vendors:RequestItemData()
	local list = {}
	local seen = {}
	local function add(record)
		local id = tonumber(record and record.id)
		if id and not seen[id] then
			seen[id] = true
			list[#list + 1] = record
		end
	end

	-- Live merchant window always wins: exact stock and copper price.
	local merchant = IW.Vendors.liveMerchant or IW.Vendors:ScanOpenMerchant()
	if merchant and merchant.items then
		for index = 1, #merchant.items do
			local entry = merchant.items[index]
			local info = ItemFromID(entry.id, entry.link)
			local record = self:BuildSuggestion(info, "Vendor: " .. tostring(merchant.name or "open"), {
				sourceKind = "merchant",
				vendorName = merchant.name,
				vendorZone = merchant.zone,
				vendorId = merchant.npcID,
				merchantIndex = entry.index,
				price = (entry.price and entry.price > 0) and entry.price or nil,
				baseData = not entry.link or IsSyntheticLink(entry.link, entry.id),
			})
			add(record)
		end
	end

	local level = IW:PlayerLevel()
	local faction = nil
	do
		local ok, value = pcall(UnitFactionGroup, "player")
		if ok then
			faction = value
		end
	end
	local packs = IW.Vendors:GetRelevantPacks(level)
	for p = 1, #packs do
		local pack = packs[p].pack
		for v = 1, #(pack.vendors or {}) do
			local vendor = pack.vendors[v]
			if (not vendor.faction or vendor.faction == "Neutral" or vendor.faction == faction)
				and LevelOverlapLocal(vendor.minLevel or pack.minLevel, vendor.maxLevel or pack.maxLevel, level, level)
			then
				for i = 1, #(vendor.items or {}) do
					local id = tonumber(vendor.items[i])
					local info = id and ItemFromID(id) or nil
					local record = self:BuildSuggestion(info, "Vendor: " .. tostring(vendor.name), {
						sourceKind = "vendor",
						vendorName = vendor.name,
						vendorZone = vendor.zone,
						vendorId = vendor.id,
						baseData = true,
					})
					add(record)
				end
			end
		end
	end

	table.sort(list, SuggestionSort)
	while #list > (limit or 12) do
		table.remove(list)
	end
	return list
end

function Upgrades:CatalogCacheKey(limit)
	local wishlistCount = 0
	for _ in pairs(IW.charDB and IW.charDB.wishlist or {}) do
		wishlistCount = wishlistCount + 1
	end
	local merchantOpen = IW.Vendors and IW.Vendors.liveMerchant and 1 or 0
	return table.concat({
		tostring(IW:ProfileKey() or ""),
		tostring(IW:PlayerLevel() or 0),
		tostring(self.bagRevision or 0),
		tostring(merchantOpen),
		tostring(wishlistCount),
		tostring(limit or 12),
	}, ":")
end

function Upgrades:GetCatalogSuggestions(limit)
	limit = limit or 12
	local cacheKey = self:CatalogCacheKey(limit)
	if self.catalogCacheKey == cacheKey and self.catalogCacheList then
		return self.catalogCacheList
	end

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
	local seen = {}
	local function add(record)
		local id = tonumber(record and record.id) or (record and record.id)
		if id and not seen[id] then
			seen[id] = true
			list[#list + 1] = record
		end
	end

	-- Chromie / capital vendor packs and the open merchant window.
	for _, record in ipairs(self:GetVendorSuggestions(limit)) do
		add(record)
	end

	local wanted = {}
	for _, id in ipairs(CATALOG_IDS) do
		wanted[id] = true
	end
	local wishlistById = {}
	for id, record in pairs(IW.charDB.wishlist or {}) do
		local numeric = tonumber(record.id or id)
		if numeric then
			wanted[numeric] = true
			wishlistById[numeric] = record
		end
	end
	local live = self:GetLiveItems(wanted)
	local level = IW:PlayerLevel()
	for _, id in ipairs(CATALOG_IDS) do
		-- A wishlist record can carry the only real link we have for an item
		-- that is not currently in the bags or the loaded Auction House page.
		local record = wishlistById[id]
		local liveInfo = live[id]
		local recordInfo = record and ItemFromID(record.id, record.link)
		local info = liveInfo or recordInfo or ItemFromID(id)
		if info then
			local baseData = (not liveInfo or liveInfo.unverified) and (not recordInfo or IsSyntheticLink(record.link or recordInfo.link, id))
			local sourceKind = "catalog"
			local sourceLabel = "AH / world drop"
			local vendorName, vendorZone, vendorId
			if liveInfo and liveInfo.liveSource == "bags" then
				sourceKind, sourceLabel = "bags", "In your bags"
			elseif liveInfo and liveInfo.liveSource == "auction" then
				sourceKind, sourceLabel = "auction", "Auction House (browse)"
			elseif liveInfo and liveInfo.liveSource == "tooltip" then
				sourceKind, sourceLabel = "tooltip", "Recently inspected"
			elseif IW.Vendors and IW.Vendors.FindVendorsForItem then
				local hits = IW.Vendors:FindVendorsForItem(id, level)
				if hits and hits[1] then
					sourceKind = "vendor"
					sourceLabel = "Vendor: " .. tostring(hits[1].name)
					vendorName, vendorZone, vendorId = hits[1].name, hits[1].zone, hits[1].id
				end
			end
			local suggestion = self:BuildSuggestion(info, sourceLabel, {
				sourceKind = sourceKind,
				vendorName = vendorName,
				vendorZone = vendorZone,
				vendorId = vendorId,
				baseData = baseData,
			})
			if suggestion then
				local required = suggestion.reqLevel or 0
				if (not liveInfo or liveInfo.unverified) and record then
					local recorded = IW:Number(record.reqLevel) or 0
					if recorded > required then
						suggestion.reqLevel = recorded
					end
				end
				if (suggestion.reqLevel or 0) <= level then
					add(suggestion)
				end
			end
		end
	end
	for _, record in pairs(IW.charDB.wishlist or {}) do
		local numeric = tonumber(record.id)
		local liveInfo = numeric and live[numeric] or nil
		local info = liveInfo or ItemFromID(record.id, record.link) or ItemFromID(record.id)
		if info then
			local sourceKind = "tracked"
			local sourceLabel = record.source or "Wishlist"
			if liveInfo and liveInfo.liveSource == "bags" then
				sourceKind, sourceLabel = "bags", "In your bags"
			elseif liveInfo and liveInfo.liveSource == "auction" then
				sourceKind, sourceLabel = "auction", "Auction House (browse)"
			end
			local suggestion = self:BuildSuggestion(info, sourceLabel, {
				sourceKind = sourceKind,
				baseData = (not liveInfo or liveInfo.unverified) and (not record.link or IsSyntheticLink(record.link, info.id)),
			})
			if suggestion then
				local required = suggestion.reqLevel or 0
				if not liveInfo or liveInfo.unverified then
					local recorded = IW:Number(record.reqLevel) or 0
					if recorded > required then
						suggestion.reqLevel = recorded
					end
				end
				if (suggestion.reqLevel or 0) <= level then
					add(suggestion)
				end
			end
		end
	end
	table.sort(list, SuggestionSort)
	while #list > limit do
		table.remove(list)
	end
	self.catalogCacheKey = cacheKey
	self.catalogCacheList = list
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

local function QualityFromTooltipName(tooltip)
	-- Match the painted name color to ITEM_QUALITY_COLORS when APIs disagree.
	if not tooltip or not ITEM_QUALITY_COLORS then
		return nil
	end
	local fs = tooltip.TextLeft1
	if not fs and tooltip.GetName then
		fs = _G[tooltip:GetName() .. "TextLeft1"]
	end
	if not (fs and fs.GetTextColor) then
		return nil
	end
	-- SetBagItem hooks can run before the name exists; default white would
	-- look like Common and hide Rare/Epic.
	if fs.GetText then
		local text = fs:GetText()
		if type(text) ~= "string" or text == "" then
			return nil
		end
	end
	local r, g, b = fs:GetTextColor()
	if type(r) ~= "number" then
		return nil
	end
	local best, bestDist = nil, 0.12
	for quality, color in pairs(ITEM_QUALITY_COLORS) do
		if type(quality) == "number" and type(color) == "table" and color.r then
			local dist = math.abs((color.r or 0) - r) + math.abs((color.g or 0) - g) + math.abs((color.b or 0) - b)
			if dist < bestDist then
				bestDist = dist
				best = quality
			end
		end
	end
	return best
end

-- The "Item Level N" line the tooltip paints is the number the player compares
-- against. Read it back so the upgrade delta matches what is on screen instead
-- of a second API read that can disagree on scaled or upgraded links.
local function TooltipShownItemLevel(tooltip)
	if not tooltip then
		return nil
	end
	local template = (type(ITEM_LEVEL) == "string" and ITEM_LEVEL) or "Item Level %d"
	local prefix = template:match("^(.-)%%d") or "Item Level "
	for i = 2, 12 do
		local fs = tooltip["TextLeft" .. i]
		if not fs and tooltip.GetName then
			fs = _G[tooltip:GetName() .. "TextLeft" .. i]
		end
		local text = fs and fs.GetText and fs:GetText()
		if type(text) == "string" and text ~= "" then
			text = text:gsub("|cn[^:]+:", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
			if text:sub(1, #prefix) == prefix then
				local value = tonumber(text:sub(#prefix + 1):match("^(%d+)"))
				if value and value > 0 then
					return value
				end
			end
		end
	end
	return nil
end

local function ResolveTooltipItem(tooltip, data, fallbackLink)
	local link = fallbackLink
	local itemID
	if type(data) == "table" then
		itemID = IW:Number(data.id) or IW:Number(data.itemID)
		link = link or data.hyperlink or data.itemLink
		if not itemID and data.guid and C_Item and C_Item.GetItemIDByGUID then
			local ok, value = pcall(C_Item.GetItemIDByGUID, data.guid)
			if ok then
				itemID = IW:Number(value)
			end
		end
	end
	if (not link or not itemID) and TooltipUtil and TooltipUtil.GetDisplayedItem then
		local ok, _, displayed = pcall(TooltipUtil.GetDisplayedItem, tooltip)
		-- GetDisplayedItem returns name, link.
		if ok and type(displayed) == "string" then
			link = link or displayed
		end
	end
	if (not link or not itemID) and tooltip and tooltip.GetItem then
		local ok, _, displayed = pcall(tooltip.GetItem, tooltip)
		-- GetItem returns name, link.
		if ok and type(displayed) == "string" then
			link = link or displayed
		end
	end
	if not itemID and type(link) == "string" then
		itemID = tonumber(link:match("item:(%d+)"))
	end
	return itemID, link
end

local function ResolveTooltipQuality(tooltip, itemID, link, reported)
	-- Rules.ResolveQuality covers link / API / reported. Painted name is an
	-- extra candidate so early Common defaults cannot hide Rare/Epic.
	local best = IW.Rules and IW.Rules.ResolveQuality and IW.Rules.ResolveQuality(link, itemID, reported) or IW:Number(reported)
	local fromName = QualityFromTooltipName(tooltip)
	if type(fromName) == "number" and (not best or fromName > best) then
		best = fromName
	end
	return best
end

local function HasSettledQualitySignal(tooltip, itemID, link)
	if IW.Rules and IW.Rules.QualityFromLink and IW.Rules.QualityFromLink(link) ~= nil then
		return true
	end
	if itemID and C_Item and C_Item.GetItemQualityByID then
		local ok, value = pcall(C_Item.GetItemQualityByID, itemID)
		if ok and IW:Number(value) ~= nil then
			return true
		end
	end
	if QualityFromTooltipName(tooltip) ~= nil then
		return true
	end
	return false
end

function Upgrades:AddTooltipLine(tooltip, itemID, link)
	if not tooltip or not itemID then
		return
	end
	if tooltip.IsForbidden and tooltip:IsForbidden() then
		return
	end
	local info = ItemFromID(itemID, link)
	if not info then
		return
	end
	local shownIlvl = TooltipShownItemLevel(tooltip)
	if shownIlvl then
		info.ilvl = shownIlvl
	elseif IsSyntheticLink(link or info.link, itemID) then
		-- A bare item:ID link resolves to the base template level, not the
		-- scaled item on screen. Without a visible level there is nothing
		-- trustworthy to compare, so stay quiet.
		return
	end
	local quality = ResolveTooltipQuality(tooltip, itemID, link or info.link, info.quality)
	if quality ~= nil then
		info.quality = quality
	end
	self:RememberItem(info)
	local safe, reason, slot = self:CanUseItem(info)
	if not slot then
		return
	end
	local key = tostring(itemID) .. ":" .. IW:ProfileKey() .. ":" .. tostring(safe) .. ":" .. tostring(info.quality)
	if tooltip.iwKey == key then
		return
	end
	-- A prior early pass may have stamped a "safe" Common key. Allow a later
	-- Rare/Epic read to replace it; never downgrade an over-cap annotation.
	if tooltip.iwKey and tooltip.iwAnnotatedQuality and (IW:Number(info.quality) or 0) < (IW:Number(tooltip.iwAnnotatedQuality) or 0) then
		return
	end
	if tooltip.iwAddedLine and tooltip.iwWasSafe == true and not safe then
		-- Already drew a false Upgrade; draw DISALLOWED underneath so the
		-- player still sees the breach (cannot remove prior tooltip lines).
		tooltip.iwKey = key
		tooltip.iwAnnotatedQuality = info.quality
		tooltip.iwWasSafe = false
		tooltip:AddLine("|cffff5a52[Ironward: DISALLOWED]|r " .. tostring(reason or "This item breaks the active profile."), 1, 0.30, 0.25, true)
		return
	end
	if tooltip.iwAddedLine then
		tooltip.iwKey = key
		tooltip.iwAnnotatedQuality = info.quality
		return
	end
	tooltip.iwKey = key
	tooltip.iwAnnotatedQuality = info.quality
	tooltip.iwWasSafe = safe
	if not safe then
		tooltip:AddLine("|cffff5a52[Ironward: DISALLOWED]|r " .. tostring(reason or "This item breaks the active profile."), 1, 0.30, 0.25, true)
		tooltip.iwAddedLine = true
		return
	end
	-- Do not claim an Upgrade until a real quality signal exists (not only the
	-- Common default from an unresolved ItemFromLink).
	if not HasSettledQualitySignal(tooltip, itemID, link or info.link) then
		tooltip.iwKey = nil
		tooltip.iwAnnotatedQuality = nil
		tooltip.iwWasSafe = nil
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
	tooltip.iwAddedLine = true
	local price = self:GetAuctionatorPrice(itemID)
	if price and IW.db.settings.auctionator then
		tooltip:AddLine("|cffd8b45aIronward: " .. IW:FormatMoney(price) .. " Auctionator|r", 0.82, 0.72, 0.38, false)
	end
end

function Upgrades:PrepareTooltip(tooltip)
	if not tooltip or tooltip.iwClearedHook then
		return
	end
	tooltip.iwClearedHook = true
	if tooltip.HookScript then
		pcall(tooltip.HookScript, tooltip, "OnTooltipCleared", function(self)
			self.iwKey = nil
			self.iwAnnotatedQuality = nil
			self.iwWasSafe = nil
			self.iwAddedLine = nil
		end)
	end
end

function Upgrades:AnnotateTooltip(tooltip, data, fallbackLink)
	if not tooltip then
		return
	end
	self:PrepareTooltip(tooltip)
	local itemID, link = ResolveTooltipItem(tooltip, data, fallbackLink)
	if itemID then
		self:AddTooltipLine(tooltip, itemID, link)
	end
end

local function HookTooltipMethod(tooltip, methodName, linkFromArgs)
	if not tooltip or not tooltip[methodName] or not hooksecurefunc then
		return
	end
	-- SetBagItem returns before TextLeft1 is painted. Annotate next frame so
	-- Rare/Epic name color is readable; otherwise blues look Common and get
	-- an Upgrade line under Green Man.
	pcall(hooksecurefunc, tooltip, methodName, function(self, ...)
		if Upgrades.annotatingTooltip then
			return
		end
		local link = linkFromArgs and linkFromArgs(...)
		local function run()
			if not self or (self.IsShown and not self:IsShown()) then
				return
			end
			Upgrades.annotatingTooltip = true
			Upgrades:AnnotateTooltip(self, nil, link)
			Upgrades.annotatingTooltip = nil
		end
		if IW.After then
			IW:After(0, run)
		elseif C_Timer and C_Timer.After then
			C_Timer.After(0, run)
		else
			run()
		end
	end)
end

function Upgrades:InstallTooltipHooks()
	if self.tooltipHooksInstalled then
		return
	end
	self.tooltipHooksInstalled = true

	-- Primary path when the client routes the tooltip through TooltipDataProcessor.
	if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
		pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Item, function(tooltip, data)
			Upgrades:AnnotateTooltip(tooltip, data)
		end)
	end

	-- Combined bag UI on modern Retail often skips TooltipDataProcessor for the
	-- hovered item. Hook the setters GearMatic/others use so bag blues still flag.
	local tooltips = { GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2 }
	for _, tooltip in ipairs(tooltips) do
		if tooltip then
			self:PrepareTooltip(tooltip)
			HookTooltipMethod(tooltip, "SetHyperlink", function(link)
				return type(link) == "string" and link or nil
			end)
			HookTooltipMethod(tooltip, "SetItemByID", function(id)
				id = IW:Number(id)
				return id and ("item:" .. tostring(id)) or nil
			end)
		end
	end
	if GameTooltip then
		HookTooltipMethod(GameTooltip, "SetBagItem", function(bag, slot)
			if not (bag and slot and C_Container and C_Container.GetContainerItemLink) then
				return nil
			end
			local ok, link = pcall(C_Container.GetContainerItemLink, bag, slot)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetInventoryItem", function(unit, slot)
			if not (unit and slot and GetInventoryItemLink) then
				return nil
			end
			local ok, link = pcall(GetInventoryItemLink, unit, slot)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetMerchantItem", function(index)
			if not (index and GetMerchantItemLink) then
				return nil
			end
			local ok, link = pcall(GetMerchantItemLink, index)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetLootItem", function(slot)
			if not (slot and GetLootSlotLink) then
				return nil
			end
			local ok, link = pcall(GetLootSlotLink, slot)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetQuestItem", function(itemType, index)
			if not (itemType and index and GetQuestItemLink) then
				return nil
			end
			local ok, link = pcall(GetQuestItemLink, itemType, index)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetQuestLogItem", function(itemType, index)
			if not (itemType and index and GetQuestLogItemLink) then
				return nil
			end
			local ok, link = pcall(GetQuestLogItemLink, itemType, index)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetInboxItem", function(index, attachIndex)
			if not (index and attachIndex and GetInboxItemLink) then
				return nil
			end
			local ok, link = pcall(GetInboxItemLink, index, attachIndex)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetSendMailItem", function(index)
			if not (index and GetSendMailItemLink) then
				return nil
			end
			local ok, link = pcall(GetSendMailItemLink, index)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetTradePlayerItem", function(index)
			if not (index and GetTradePlayerItemLink) then
				return nil
			end
			local ok, link = pcall(GetTradePlayerItemLink, index)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetTradeTargetItem", function(index)
			if not (index and GetTradeTargetItemLink) then
				return nil
			end
			local ok, link = pcall(GetTradeTargetItemLink, index)
			return ok and link or nil
		end)
		HookTooltipMethod(GameTooltip, "SetBuybackItem", function(index)
			if not (index and GetBuybackItemLink) then
				return nil
			end
			local ok, link = pcall(GetBuybackItemLink, index)
			return ok and link or nil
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

-- Resolves an Auction House win to an item, preferring the link in the
-- notification text and falling back to the auction ID while the client still
-- has that auction cached. The item ID alone is enough for later credit.
local function RecordAuctionWin(text, auctionID)
	local link = ItemLinkFromText(text)
	local itemID = link and tonumber(link:match("item:(%d+)")) or nil
	if not itemID and auctionID and C_AuctionHouse and C_AuctionHouse.GetAuctionInfoByID then
		local ok, info = pcall(C_AuctionHouse.GetAuctionInfoByID, auctionID)
		if ok and type(info) == "table" then
			link = IW:Text(info.itemLink) or link
			local key = info.itemKey
			if type(key) == "table" then
				itemID = IW:Number(key.itemID)
			end
		end
	end
	if itemID then
		Upgrades:NoteAcquired(itemID, link, "Auction House")
	end
end

local itemInfoRefreshPending = false

IW:RegisterModule(function()
	-- Provenance is recorded on the purchase itself. Waiting for the Gear tab's
	-- Track button meant an item bought and equipped directly never counted.
	IW:On("ITEM_PURCHASED", function(_, itemID)
		Upgrades:NoteAcquired(itemID, nil, "Vendor")
	end)
	IW:On("AUCTION_HOUSE_PURCHASE_COMPLETED", function(_, auctionID)
		RecordAuctionWin(nil, auctionID)
	end)
	IW:On("AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION", function(_, notification, text, auctionID)
		if IsAuctionWon(notification) then
			RecordAuctionWin(text, auctionID)
		end
	end)
	-- Chat fallback for clients that do not hand the formatted notification to
	-- addons. The second auction-won line carries the item link.
	IW:On("CHAT_MSG_SYSTEM", function(_, message)
		local text = IW:Text(message)
		if text and text:lower():find("won an auction", 1, true) then
			RecordAuctionWin(text, nil)
		end
	end)
	IW:On("MERCHANT_SHOW", function()
		if IW.Vendors then
			IW.Vendors:ScanOpenMerchant()
		end
		Upgrades.catalogCacheKey = nil
		if IW.UI and IW.UI.RefreshForEvent then
			IW.UI:RefreshForEvent("merchant")
		end
	end)
	IW:On("MERCHANT_UPDATE", function()
		if IW.Vendors then
			IW.Vendors:ScanOpenMerchant()
		end
		Upgrades.catalogCacheKey = nil
		if IW.UI and IW.UI.RefreshForEvent then
			IW.UI:RefreshForEvent("merchant")
		end
	end)
	IW:On("MERCHANT_CLOSED", function()
		if IW.Vendors then
			IW.Vendors:ClearLiveMerchant()
		end
		Upgrades.catalogCacheKey = nil
		if IW.UI and IW.UI.RefreshForEvent then
			IW.UI:RefreshForEvent("merchant")
		end
	end)
	IW:On("AUCTION_HOUSE_SHOW", function()
		if IW.UI and IW.UI.RefreshForEvent then
			IW.UI:RefreshForEvent("auction")
		end
	end)
	for _, event in ipairs({ "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" }) do
		IW:On(event, function()
			Upgrades.catalogCacheKey = nil
			if IW.UI and IW.UI.RefreshForEvent then
				IW.UI:RefreshForEvent("auction")
			end
		end)
	end
	IW:On("BAG_UPDATE_DELAYED", function()
		Upgrades.catalogCacheKey = nil
		if IW.UI and IW.UI.RefreshForEvent then
			IW.UI:RefreshForEvent("bag")
		end
	end)
	IW:On("GET_ITEM_INFO_RECEIVED", function(_, itemID)
		if IW.Rules and IW.Rules.InvalidateItemCache then
			IW.Rules.InvalidateItemCache(itemID)
		end
		Upgrades.catalogCacheKey = nil
		if itemInfoRefreshPending then
			return
		end
		itemInfoRefreshPending = true
		local function refresh()
			itemInfoRefreshPending = false
			if IW.UI and IW.UI.RefreshForEvent then
				IW.UI:RefreshForEvent("iteminfo")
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
