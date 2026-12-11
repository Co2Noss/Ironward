-- Ironward rules.
-- Rules reads the active profile, scans equipped gear and player auras, and
-- turns every breach into a saved warning with a timestamp and a reason.

local _, IW = ...

local Rules = {}
IW.Rules = Rules

local SLOTS = {
	{ id = 1, name = "Head", core = true },
	{ id = 2, name = "Neck", core = true },
	{ id = 3, name = "Shoulders", core = true },
	{ id = 5, name = "Chest", core = true },
	{ id = 6, name = "Waist", core = true },
	{ id = 7, name = "Legs", core = true },
	{ id = 8, name = "Feet", core = true },
	{ id = 9, name = "Wrists", core = true },
	{ id = 10, name = "Hands", core = true },
	{ id = 11, name = "Ring 1", core = true },
	{ id = 12, name = "Ring 2", core = true },
	{ id = 13, name = "Trinket 1", core = true },
	{ id = 14, name = "Trinket 2", core = true },
	{ id = 15, name = "Back", core = true },
	{ id = 16, name = "Main Hand", core = true },
	{ id = 17, name = "Off Hand", core = true },
	{ id = 4, name = "Shirt", core = false },
	{ id = 19, name = "Tabard", core = false },
}
Rules.SLOTS = SLOTS

local SLOT_BY_ID = {}
for _, slot in ipairs(SLOTS) do
	SLOT_BY_ID[slot.id] = slot
end

local SLOT_BY_EQUIP = {
	INVTYPE_HEAD = 1,
	INVTYPE_NECK = 2,
	INVTYPE_SHOULDER = 3,
	INVTYPE_BODY = 4,
	INVTYPE_CHEST = 5,
	INVTYPE_ROBE = 5,
	INVTYPE_WAIST = 6,
	INVTYPE_LEGS = 7,
	INVTYPE_FEET = 8,
	INVTYPE_WRIST = 9,
	INVTYPE_HAND = 10,
	INVTYPE_FINGER = 11,
	INVTYPE_TRINKET = 13,
	INVTYPE_CLOAK = 15,
	INVTYPE_WEAPON = 16,
	INVTYPE_WEAPONMAINHAND = 16,
	INVTYPE_WEAPONOFFHAND = 17,
	INVTYPE_2HWEAPON = 16,
	INVTYPE_SHIELD = 17,
	INVTYPE_HOLDABLE = 17,
	INVTYPE_RANGED = 16,
	INVTYPE_RANGEDRIGHT = 16,
	INVTYPE_TABARD = 19,
}

local ARMOR_MAX = {
	WARRIOR = 4, PALADIN = 4, DEATHKNIGHT = 4,
	HUNTER = 3, SHAMAN = 3, EVOKER = 3,
	ROGUE = 2, DRUID = 2, MONK = 2, DEMONHUNTER = 2,
	MAGE = 1, PRIEST = 1, WARLOCK = 1,
}

local SHIELD_CLASSES = {
	WARRIOR = true, PALADIN = true, SHAMAN = true,
}

-- Weapon subclass IDs (item class 2). Kept as an explicit table because
-- C_PlayerInfo.CanUseItem returns false on cache misses and IsUsableItem
-- answers "can I activate this on-use effect", not "can I equip this".
local WEAPON_OK = {
	WARRIOR = {
		[0] = true, [1] = true, [2] = true, [3] = true, [4] = true, [5] = true,
		[6] = true, [7] = true, [8] = true, [10] = true, [13] = true, [15] = true,
		[16] = true, [18] = true,
	},
	PALADIN = {
		[0] = true, [1] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true,
	},
	DEATHKNIGHT = {
		[0] = true, [1] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true,
	},
	HUNTER = {
		[0] = true, [1] = true, [2] = true, [3] = true, [6] = true, [7] = true, [8] = true,
		[10] = true, [13] = true, [15] = true, [16] = true, [18] = true,
	},
	SHAMAN = {
		[0] = true, [1] = true, [4] = true, [5] = true, [10] = true, [13] = true, [15] = true,
	},
	EVOKER = {
		[0] = true, [4] = true, [7] = true, [10] = true, [13] = true, [15] = true,
	},
	ROGUE = {
		[0] = true, [4] = true, [7] = true, [13] = true, [15] = true, [16] = true,
	},
	DRUID = {
		[4] = true, [5] = true, [6] = true, [10] = true, [13] = true, [15] = true,
	},
	MONK = {
		[0] = true, [4] = true, [6] = true, [7] = true, [10] = true, [13] = true, [15] = true,
	},
	DEMONHUNTER = {
		[0] = true, [7] = true, [9] = true, [13] = true, [15] = true,
	},
	MAGE = {
		[7] = true, [10] = true, [15] = true, [19] = true,
	},
	PRIEST = {
		[4] = true, [10] = true, [15] = true, [19] = true,
	},
	WARLOCK = {
		[7] = true, [10] = true, [15] = true, [19] = true,
	},
}

-- Substrings must not match unrelated names (e.g. "xp" hit "Expedition" on
-- Grand Expedition Yak; "monk" flagged class auras). Prefer whole tokens.
local XP_BUFF_PATTERNS = {
	"experience",
	"heirloom",
	"darkmoon",
	"garrison",
	"enlightenment",
	"bonus experience",
	"xp bonus",
	"xp gain",
	"+% experience",
	"recruit a friend",
}

local function IsClassSpell(spellID)
	if not spellID then
		return false
	end
	if IsPlayerSpell then
		local ok, known = pcall(IsPlayerSpell, spellID)
		if ok and known then
			return true
		end
	end
	if C_SpellBook and C_SpellBook.IsSpellKnown then
		local ok, known = pcall(C_SpellBook.IsSpellKnown, spellID)
		if ok and known then
			return true
		end
	end
	if C_SpellBook and C_SpellBook.IsSpellInSpellBook then
		local ok, known = pcall(C_SpellBook.IsSpellInSpellBook, spellID)
		if ok and known then
			return true
		end
	end
	return false
end

local function MoneyOrNil(value)
	if type(value) == "number" then
		return value
	end
	if type(value) == "table" then
		if type(value.copper) == "number" then
			return value.copper
		end
		if type(value.price) == "number" then
			return value.price
		end
	end
	return nil
end

local function ParseLink(link)
	if type(link) ~= "string" then
		return nil
	end
	local itemID = tonumber(link:match("item:(%d+)"))
	local enchant, gem1, gem2, gem3, gem4 = link:match("item:%d+:(%-?%d*):(%-?%d*):(%-?%d*):(%-?%d*):(%-?%d*)")
	return itemID, tonumber(enchant) or 0,
		tonumber(gem1) or 0, tonumber(gem2) or 0,
		tonumber(gem3) or 0, tonumber(gem4) or 0
end

-- Hyperlink color → Enum.ItemQuality. Used when GetItemInfo has not cached
-- quality yet (otherwise blues can look Common and slip past Green Man).
local QUALITY_FROM_LINK_COLOR = {
	["9d9d9d"] = 0, -- Poor
	["ffffff"] = 1, -- Common
	["1eff00"] = 2, -- Uncommon
	["0070dd"] = 3, -- Rare
	["a335ee"] = 4, -- Epic
	["ff8000"] = 5, -- Legendary
	["e6cc80"] = 6, -- Artifact
	["00ccff"] = 7, -- Heirloom
}

local function QualityFromLink(link)
	if type(link) ~= "string" then
		return nil
	end
	local iq = link:match("|cnIQ(%d+):|Hitem:")
	if iq then
		return tonumber(iq)
	end
	local hex = link:match("|cff(%x%x%x%x%x%x)|Hitem:")
	if not hex then
		hex = link:match("|c%x%x(%x%x%x%x%x%x)|Hitem:")
	end
	if not hex then
		return nil
	end
	return QUALITY_FROM_LINK_COLOR[string.lower(hex)]
end

Rules.QualityFromLink = QualityFromLink

local function ResolveItemQuality(link, itemID, reported)
	-- Highest signal wins. Colorless bag links and stale Common cache values
	-- must not hide Rare/Epic under Green Man.
	local best
	local function consider(value)
		local quality = IW:Number(value)
		if quality ~= nil and (not best or quality > best) then
			best = quality
		end
	end
	consider(QualityFromLink(link))
	if itemID and C_Item and C_Item.GetItemQualityByID then
		local ok, value = pcall(C_Item.GetItemQualityByID, itemID)
		if ok then
			consider(value)
		end
	end
	consider(reported)
	-- Last resort only: treat unresolved as Common so white gear still scans.
	return best or 1
end

-- Shared by gear scans and tooltip annotation.
function Rules.ResolveQuality(link, itemID, reported)
	return ResolveItemQuality(link, itemID, reported)
end

-- ItemFromLink cache: callers often mutate quality, so returns are shallow copies.
local itemCache = {}
local itemCacheOrder = {}
local ITEM_CACHE_MAX = 256

local function ShallowCopyItem(info)
	local copy = {}
	for key, value in pairs(info) do
		copy[key] = value
	end
	return copy
end

local function ItemCacheStore(link, info)
	if type(link) ~= "string" or type(info) ~= "table" or itemCache[link] then
		return
	end
	itemCache[link] = info
	itemCacheOrder[#itemCacheOrder + 1] = link
	while #itemCacheOrder > ITEM_CACHE_MAX do
		local old = table.remove(itemCacheOrder, 1)
		itemCache[old] = nil
	end
end

function Rules.ClearItemCache()
	itemCache = {}
	itemCacheOrder = {}
end

function Rules.InvalidateItemCache(itemID)
	itemID = tonumber(itemID)
	if not itemID then
		Rules.ClearItemCache()
		return
	end
	local keep = {}
	for _, link in ipairs(itemCacheOrder) do
		local id = tonumber(link:match("item:(%d+)"))
		if id == itemID then
			itemCache[link] = nil
		elseif itemCache[link] then
			keep[#keep + 1] = link
		end
	end
	itemCacheOrder = keep
end

local function ReadItemStats(link)
	if not link or not GetItemStats then
		return nil, false
	end
	local stats = {}
	local ok = pcall(GetItemStats, link, stats)
	if not ok or type(stats) ~= "table" then
		return nil, false
	end
	local hasSocket = false
	for key in pairs(stats) do
		if type(key) == "string" and key:find("SOCKET", 1, true) then
			hasSocket = true
		end
	end
	return stats, hasSocket
end

local function ApplyItemInfoTuple(value1, value3, value4, value5, value8, value9, value10, value12, value13)
	-- Modern tuple: name, link, quality, itemLevel, itemMinLevel, ..., equipLoc, icon, ..., classID, subclassID.
	-- Vanilla short tuple: name, link, quality, itemMinLevel, type, subType, stack, equipLoc, texture.
	-- Detect the short form when the 5th value is a type string and class IDs are absent.
	local name, quality, itemLevel, reqLevel, equipLoc, icon, classID, subclassID
	local short = type(value5) == "string" and type(value12) ~= "number"
	name, quality = value1, value3
	if short then
		reqLevel = value4
		equipLoc, icon = value8, value9
	else
		itemLevel, reqLevel = value4, value5
		equipLoc, icon = value9, value10
		classID, subclassID = value12, value13
	end
	return name, quality, itemLevel, reqLevel, equipLoc, icon, classID, subclassID
end

local function ItemFromLink(link)
	if type(link) ~= "string" then
		return nil
	end
	local cached = itemCache[link]
	if cached then
		return ShallowCopyItem(cached)
	end
	local id = tonumber(link:match("item:(%d+)"))
	local name, quality, itemLevel, reqLevel, classID, subclassID, equipLoc, icon
	-- Prefer C_Item.GetItemInfo: it always returns the modern tuple with a
	-- distinct itemLevel and itemMinLevel. The global GetItemInfo can still be
	-- the short classic set on some clients.
	if C_Item and C_Item.GetItemInfo then
		local ok2, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13 = pcall(C_Item.GetItemInfo, link)
		if ok2 and type(n1) == "table" then
			name = n1.name or n1.itemName
			quality = n1.quality or n1.itemQuality
			itemLevel = n1.itemLevel
			if n1.requiredLevel ~= nil then
				reqLevel = n1.requiredLevel
			else
				reqLevel = n1.itemMinLevel
			end
			equipLoc = n1.equipLoc or n1.itemEquipLoc
			icon = n1.icon or n1.itemTexture
			classID = n1.classID
			subclassID = n1.subclassID
		elseif ok2 and n1 ~= nil then
			name, quality, itemLevel, reqLevel, equipLoc, icon, classID, subclassID =
				ApplyItemInfoTuple(n1, n3, n4, n5, n8, n9, n10, n12, n13)
		end
	end
	if (not name or quality == nil) and GetItemInfo then
		local ok, value1, value2, value3, value4, value5, value6, value7, value8, value9, value10, value11, value12, value13 = pcall(GetItemInfo, link)
		if ok and value1 ~= nil then
			local gName, gQuality, gIlvl, gReq, gEquip, gIcon, gClass, gSub =
				ApplyItemInfoTuple(value1, value3, value4, value5, value8, value9, value10, value12, value13)
			name = name or gName
			quality = quality or gQuality
			itemLevel = itemLevel or gIlvl
			reqLevel = reqLevel or gReq
			equipLoc = equipLoc or gEquip
			icon = icon or gIcon
			classID = classID or gClass
			subclassID = subclassID or gSub
		end
	end
	-- Keep the tuple item level for required-level sanity checks. Detailed
	-- item level is display power and can differ from the value that arrived
	-- with itemMinLevel in the same GetItemInfo call.
	local tupleIlvl = IW:Number(itemLevel) or 0
	local displayIlvl = tupleIlvl
	if C_Item and C_Item.GetDetailedItemLevelInfo then
		local okLevel, actual = pcall(C_Item.GetDetailedItemLevelInfo, link)
		if okLevel then
			local detailed = IW:Number(actual)
			if detailed and detailed > 0 then
				displayIlvl = detailed
			end
		end
	elseif GetDetailedItemLevelInfo then
		local okLevel, actual = pcall(GetDetailedItemLevelInfo, link)
		if okLevel then
			local detailed = IW:Number(actual)
			if detailed and detailed > 0 then
				displayIlvl = detailed
			end
		end
	end
	if C_Item and C_Item.GetItemInfoInstant then
		local ok3, instantID, itemType, itemSubType, instantEquipLoc, instantIcon, instantClassID, instantSubclassID = pcall(C_Item.GetItemInfoInstant, link)
		if ok3 then
			id = id or tonumber(instantID)
			equipLoc = equipLoc or instantEquipLoc
			icon = icon or instantIcon
			classID = classID or instantClassID or (itemType == "Armor" and 4 or (itemType == "Weapon" and 2 or nil))
			subclassID = subclassID or instantSubclassID
		end
	end
	if not id then
		return nil
	end
	local _, enchant, gem1, gem2, gem3, gem4 = ParseLink(link)
	local hasGem = (gem1 > 0) or (gem2 > 0) or (gem3 > 0) or (gem4 > 0)
	local stats, hasSocketInStats = ReadItemStats(link)
	local hasSocket = hasGem or hasSocketInStats
	local resolvedLevel = IW:Number(reqLevel) or 0
	-- Many real greens legitimately use required level == item level (e.g. an
	-- ilvl-80 ring that Requires Level 80). Only distrust that pairing on
	-- scaled links, where the client sometimes echoes display power as the
	-- min-level and would falsely DISALLOW gear the player can already wear.
	local scaled = displayIlvl > 0 and tupleIlvl > 0 and displayIlvl ~= tupleIlvl
	if scaled and resolvedLevel > 0 and resolvedLevel == displayIlvl then
		resolvedLevel = 0
	end
	local info = {
		id = id,
		link = link,
		name = IW:Text(name) or ("Item " .. tostring(id)),
		quality = ResolveItemQuality(link, id, quality),
		ilvl = displayIlvl,
		tupleIlvl = tupleIlvl,
		reqLevel = resolvedLevel,
		-- Keep the settled value so GetRequiredLevel does not re-query and
		-- resurrect a stale min-level after we zeroed a scaled false positive.
		reqLevelResolved = true,
		classID = IW:Number(classID),
		subclassID = IW:Number(subclassID),
		equipLoc = IW:Text(equipLoc),
		icon = icon,
		enchant = enchant or 0,
		hasEnchant = (enchant or 0) > 0,
		stats = stats,
		hasGem = hasGem,
		hasSocket = hasSocket,
	}
	ItemCacheStore(link, info)
	return ShallowCopyItem(info)
end

Rules.ItemFromLink = ItemFromLink

local function EquippedSlot(equipLoc)
	local first = SLOT_BY_EQUIP[equipLoc]
	if not first then
		return nil
	end
	if first == 11 or first == 13 then
		local other = first + 1
		if not GetInventoryItemLink or not GetInventoryItemLink("player", first) then
			return first
		end
		if not GetInventoryItemLink("player", other) then
			return other
		end
	end
	return first
end

local function SlotName(slotID)
	local slot = SLOT_BY_ID[slotID]
	return slot and slot.name or ("slot " .. tostring(slotID))
end

Rules.SlotName = SlotName

local function ClassCanUse(info)
	if not info then
		return true, nil
	end
	local class = IW:PlayerClass()
	if info.classID == 4 then
		local maxArmor = ARMOR_MAX[class] or 1
		if info.subclassID == 6 then
			if not SHIELD_CLASSES[class] then
				return false, "This class cannot use a shield."
			end
		elseif info.subclassID and info.subclassID >= 1 and info.subclassID <= 4 and info.subclassID > maxArmor then
			return false, "This armor type is too heavy for your class."
		end
	end
	if info.classID == 2 then
		-- Skip until the client has real item details. CanUseItem returns
		-- false on cache misses, which falsely banned valid two-handers
		-- (e.g. Gleaming Claymore on a Paladin) as "Item 15248".
		local loaded = info.name and not tostring(info.name):match("^Item %d+$")
		if not loaded or info.subclassID == nil then
			return true, nil
		end
		local allowed = WEAPON_OK[class]
		if allowed and not allowed[info.subclassID] then
			return false, "Your class cannot use this weapon."
		end
	end
	return true, nil
end

Rules.ClassCanUse = ClassCanUse
Rules.EquippedSlot = EquippedSlot

function Rules:GetEquipped(slot)
	if not GetInventoryItemLink then
		return nil
	end
	local link = GetInventoryItemLink("player", slot)
	return link and ItemFromLink(link) or nil
end

local function IsAllowedEnchant(slot, info)
	if IW:PlayerClass() == "DEATHKNIGHT" and (slot == 16 or slot == 17) and info.hasEnchant then
		return true
	end
	return false
end

Rules.IsAllowedEnchant = IsAllowedEnchant

local function AddGearWarning(slot, info, kind, message, keep, state)
	local key = "gear:" .. tostring(slot) .. ":" .. kind
	keep[key] = true
	state.illegalSlots[slot] = true
	IW:Warn(key, "red", message, "Equipped " .. tostring(info.name) .. " in " .. (SLOT_BY_ID[slot] and SLOT_BY_ID[slot].name or ("slot " .. tostring(slot))) .. ".")
end

-- wowchallenges flags green+ shirts/tabards for most runs. Worgen Hunter,
-- Rogue, and Warrior keep the auto-equipped Gilnean starter shirt.
local function CosmeticQualityAllowed(slotId, quality)
	if quality <= IW:MaxQuality() then
		return true
	end
	if slotId ~= 4 or quality ~= 2 then
		return false
	end
	local race
	if UnitRace then
		local ok, _, english = pcall(UnitRace, "player")
		if ok then
			race = english
		end
	end
	local class = IW:PlayerClass()
	if race == "Worgen" and (class == "HUNTER" or class == "ROGUE" or class == "WARRIOR") then
		return true
	end
	return false
end

local function IsTwoHandedEquip(equipLoc)
	return equipLoc == "INVTYPE_2HWEAPON"
		or equipLoc == "INVTYPE_RANGED"
		or equipLoc == "INVTYPE_RANGEDRIGHT"
end

-- Equipped quality without waiting on GetItemInfo cache. ItemFromLink can
-- default an unresolved quality to Common (1), which falsely trips green-by-20.
-- Second return is true when GetInventoryItemQuality answered (login-ready).
local function EquippedQuality(slotId, fallback)
	if GetInventoryItemQuality then
		local ok, quality = pcall(GetInventoryItemQuality, "player", slotId)
		if ok and quality ~= nil then
			local value = IW:Number(quality)
			if value ~= nil then
				return value, true
			end
		end
	end
	return IW:Number(fallback), false
end

function Rules:ScanGear()
	if not IW.initialized or not IW.charDB then
		return
	end
	local maxQuality = IW:MaxQuality()
	local level = IW:PlayerLevel()
	local isGreenMan = IW:ProfileKey() == "greenman"
	local keep = {}
	local greenCount, allowedCount = 0, 0
	-- Links successfully parsed this pass. Zero means inventory is not ready yet
	-- (zoning/reload) — do not treat that as "no greens equipped".
	local equippedParsed = 0
	-- Live inventory-quality API reads. On login, links can parse while this API
	-- still returns nil and ItemFromLink defaults to Common → false green-by-20.
	local inventoryQualityReads = 0
	-- Core slots only (shirt/tabard excluded). Off hand is waived for 2H/ranged.
	local greenCoreCount, greenCoreNeeded = 0, 0
	local mainHandEquipLoc
	local offHandGreen = false
	local weakest
	local state = {
		illegalSlots = {},
	}
	for _, slot in ipairs(SLOTS) do
		local link = GetInventoryItemLink and GetInventoryItemLink("player", slot.id)
		local info = link and ItemFromLink(link)
		local ilvl = info and info.ilvl or 0
		IW.state.itemLevels[slot.id] = ilvl
		if info then
			equippedParsed = equippedParsed + 1
			local quality, fromInventory = EquippedQuality(slot.id, nil)
			if fromInventory then
				inventoryQualityReads = inventoryQualityReads + 1
			end
			if quality == nil then
				quality = QualityFromLink(link)
			end
			if quality == nil then
				quality = IW:Number(info.quality)
			end
			if quality ~= nil then
				info.quality = quality
			end
			if info.quality <= 1 then
				allowedCount = allowedCount + 1
			end
			if info.quality == 2 then
				greenCount = greenCount + 1
				if isGreenMan and level < 20 then
					IW.charDB.flags = IW.charDB.flags or {}
					IW.charDB.flags.emeraldBefore20 = true
				end
			end
			if not weakest then
				weakest = { slot = slot.id, name = slot.name, ilvl = ilvl }
			elseif ilvl > 0 and weakest.ilvl > 0 and ilvl < weakest.ilvl then
				-- An equipped item must never replace an empty slot as weakest.
				weakest = { slot = slot.id, name = slot.name, ilvl = ilvl }
			end
			if slot.core then
				if slot.id == 16 then
					mainHandEquipLoc = info.equipLoc
				end
				if slot.id == 17 then
					offHandGreen = info.quality == 2
				else
					greenCoreNeeded = greenCoreNeeded + 1
					if info.quality == 2 then
						greenCoreCount = greenCoreCount + 1
					end
				end
				local usable, reason = ClassCanUse(info)
				if not usable and reason then
					AddGearWarning(slot.id, info, "class", "DISALLOWED: " .. reason, keep, state)
				end
				-- Skip character-level checks on equipped gear: the client
				-- already allowed the equip. Scaled items can report item level
				-- as required level and caused false DISALLOWED lines.
				if info.quality > maxQuality then
					AddGearWarning(slot.id, info, "quality",
						"DISALLOWED: " .. IW:QualityName(info.quality) .. " quality is above your " .. IW:QualityName(maxQuality) .. " cap.",
						keep, state)
				end
				if IW:Allowed("banGems") and (info.hasSocket or info.hasGem) then
					AddGearWarning(slot.id, info, "gems", "DISALLOWED: sockets and gems are not allowed.", keep, state)
				end
				if IW:Allowed("banEnchants") and info.hasEnchant and not IsAllowedEnchant(slot.id, info) then
					AddGearWarning(slot.id, info, "enchant", "DISALLOWED: enchants are not allowed.", keep, state)
				end
			elseif not CosmeticQualityAllowed(slot.id, info.quality) then
				-- Shirt / tabard quality is checked by wowchallenges now.
				AddGearWarning(slot.id, info, "quality",
					"DISALLOWED: " .. IW:QualityName(info.quality) .. " shirts and tabards are above your " .. IW:QualityName(maxQuality) .. " cap.",
					keep, state)
			end
		elseif slot.core then
			if slot.id ~= 17 then
				greenCoreNeeded = greenCoreNeeded + 1
			end
			if not weakest or weakest.ilvl > 0 then
				weakest = { slot = slot.id, name = slot.name, ilvl = 0 }
			end
		end
	end
	if not IsTwoHandedEquip(mainHandEquipLoc) then
		greenCoreNeeded = greenCoreNeeded + 1
		if offHandGreen then
			greenCoreCount = greenCoreCount + 1
		end
	end
	IW.state.greenCount = greenCount
	IW.state.greenCoreCount = greenCoreCount
	IW.state.greenCoreNeeded = greenCoreNeeded
	IW.state.allowedCount = allowedCount
	IW.state.weakestSlot = weakest
	-- Achievements (Minimalist Challenger) must not trust greenCount until this
	-- is true — otherwise login defaults look like zero greens.
	IW.state.inventoryQualityReady = inventoryQualityReads > 0
	local illegal = 0
	for _ in pairs(state.illegalSlots) do
		illegal = illegal + 1
	end
	IW.state.illegalCount = illegal
	IW.state.level = level
	IW.state.scanned = true
	IW:ClearWarnings("gear:", keep)
	-- From level 10 (leaderboard eligibility) warn yellow until a green is
	-- equipped; at 20+ it is a hard red fail for Green Man / requireGreenBy20.
	-- Skip until inventory quality is live: login can parse links while quality
	-- still defaults to Common, which logged false reds (level 33, 15 greens).
	if IW:Allowed("requireGreenBy20") then
		if level >= 10 and greenCount == 0 and equippedParsed > 0 and inventoryQualityReads > 0 then
			local severity = level >= 20 and "red" or "yellow"
			IW:Warn("level:green", severity,
				"No green item equipped. Equip one before level 20.",
				"Green Man requires at least one Uncommon item before level 20.")
		elseif greenCount > 0 or level < 10 then
			IW:ClearWarning("level:green", true)
		elseif equippedParsed > 0 and inventoryQualityReads == 0 and not IW.lockEval then
			-- Qualities not ready yet — rescan shortly; do not banner/log.
			self:QueueScan()
		end
	else
		IW:ClearWarning("level:green", true)
	end
	IW.charDB.flags = IW.charDB.flags or {}
	IW.charDB.flags.greenCount = greenCount
	IW.charDB.flags.illegalCount = illegal
	if IW.Upgrades and not IW.lockEval then
		IW.Upgrades:CheckEquipped()
	end
	-- Do not award gear-gated achievements until inventory quality is live.
	-- Early login passes report greenCount 0 and falsely unlocked Minimalist.
	if IW.Achievements and not IW.lockEval then
		if inventoryQualityReads > 0 then
			IW.Achievements:RepairFalseMinimalist()
			IW.Achievements:Update()
		end
	end
	if not IW.lockEval then
		IW:UpdateUI()
	end
end

function Rules:QueueScan()
	if not IW.initialized then
		return
	end
	self.scanToken = (self.scanToken or 0) + 1
	local token = self.scanToken
	IW:After(0.3, function()
		if Rules.scanToken == token then
			Rules:ScanGear()
		end
	end)
end

function Rules:CheckActivities()
	if not IW.initialized then
		return
	end
	local keep = {}
	local inInstance, instanceType
	if IsInInstance then
		local ok, value, kind = pcall(IsInInstance)
		if ok then
			inInstance, instanceType = value, kind
		end
	end
	local inGroup = false
	if IsInGroup then
		local ok, value = pcall(IsInGroup)
		inGroup = ok and value and true or false
	end
	if inGroup and not IW:Allowed("allowGroups") then
		keep["activity:group"] = true
		IW:Warn("activity:group", "red", "Grouping is not allowed by this profile.", "Joined a party or raid group.")
	elseif not inGroup then
		IW:ClearWarning("activity:group", true)
	end
	if inInstance then
		local kind = tostring(instanceType or "")
		local warningKey, warningText, allowed, reason
		if kind == "party" then
			warningKey, warningText, allowed, reason = "activity:dungeon", "Dungeons are not allowed by this profile.", IW:Allowed("allowDungeons"), "Entered a dungeon."
		elseif kind == "raid" then
			warningKey, warningText, allowed, reason = "activity:raid", "Raids are not allowed by this profile.", IW:Allowed("allowRaids"), "Entered a raid."
		elseif kind == "scenario" or kind == "delves" then
			warningKey, warningText, allowed, reason = "activity:scenario", "Scenarios and delves are not allowed by this profile.", IW:Allowed("allowScenarios"), "Entered a scenario or delve."
		elseif kind == "pvp" or kind == "arena" then
			warningKey, warningText, allowed, reason = "activity:pvp", "PvP instances are not allowed by this profile.", IW:Allowed("allowPvP"), "Entered a battleground or arena."
		end
		if warningKey and not allowed then
			keep[warningKey] = true
			IW:Warn(warningKey, "red", warningText, reason)
		elseif warningKey then
			IW:ClearWarning(warningKey, true)
		end
	end
	-- wowchallenges allows War Mode on every listed challenge; a PvP death
	-- still counts. Battlegrounds and arenas stay gated by allowPvP above.
	IW:ClearWarning("activity:warmode", true)
	IW:ClearWarnings("activity:", keep)
	if not IW.lockEval then
		IW:UpdateUI()
	end
end

function Rules:QueueActivityCheck()
	self.activityToken = (self.activityToken or 0) + 1
	local token = self.activityToken
	IW:After(0.25, function()
		if Rules.activityToken == token then
			Rules:CheckActivities()
		end
	end)
end

local function PartyHasWarlock()
	if IW:PlayerClass() == "WARLOCK" then
		return true
	end
	if not UnitExists or not UnitClass then
		return false
	end
	for index = 1, 4 do
		local unit = "party" .. index
		if UnitExists(unit) then
			local ok, _, class = pcall(UnitClass, unit)
			if ok and class == "WARLOCK" then
				return true
			end
		end
	end
	return false
end

local function HealthstoneAllowed()
	if IW:PlayerClass() == "WARLOCK" or IW:Allowed("allowHealthstone") then
		return true
	end
	-- Iron/Green/Blood Team: healthstones are allowed while a Warlock is grouped.
	return IW:Allowed("teamHealthstone") and PartyHasWarlock()
end

-- Quest consumables wowchallenges allows even when potions are banned.
-- Potion of Shrouding (item 58112 / spell 79528) is required for Westfall
-- "Secrets of the Tower" and does not violate Green Man.
local ALLOWED_QUEST_POTION_SPELLS = {
	[79528] = true,
}
local ALLOWED_QUEST_POTIONS = {
	["potion of shrouding"] = true,
}

local function IsAllowedQuestPotion(name, spellID)
	spellID = tonumber(spellID)
	if spellID and ALLOWED_QUEST_POTION_SPELLS[spellID] then
		return true
	end
	local lower = string.lower(tostring(name or ""))
	if ALLOWED_QUEST_POTIONS[lower] then
		return true
	end
	-- Loose match for rank/quality variants of the same quest potion.
	return lower:find("potion of shrouding", 1, true) ~= nil
end

local function BuffReason(name, spellID)
	local lower = string.lower(tostring(name or ""))
	if lower:find("healthstone", 1, true) then
		if HealthstoneAllowed() then
			return nil
		end
		return "Healthstones are not allowed for this class and profile."
	end
	-- Tin Man allows healing/mana potions but still bans elixirs and flasks.
	if lower:find("flask", 1, true) or lower:find("elixir", 1, true) then
		if IW:Allowed("allowFlasks") or IsClassSpell(spellID) then
			return nil
		end
		return "Flasks and elixirs are not allowed by this profile."
	end
	if lower:find("potion", 1, true) then
		if IW:Allowed("allowPotions") or IsClassSpell(spellID) or IsAllowedQuestPotion(name, spellID) then
			return nil
		end
		return "Potions are not allowed by this profile."
	end
	if lower:find("well fed", 1, true) or lower:find("food", 1, true) or lower:find("refreshment", 1, true) then
		if IW:Allowed("allowFood") then
			return nil
		end
		return "Food and Well Fed buffs are not allowed by this profile."
	end
	for _, pattern in ipairs(XP_BUFF_PATTERNS) do
		if lower:find(pattern, 1, true) then
			return "Experience buffs and heirloom-like boosts are not allowed."
		end
	end
	-- Standalone "xp" / "wisdom" only as their own word (not inside Expedition, etc.).
	if lower:find("%f[%w]xp%f[%W]") or lower:find("%f[%w]wisdom%f[%W]") then
		return "Experience buffs and heirloom-like boosts are not allowed."
	end
	if lower:find("external", 1, true) then
		-- Team presets allow party buffs (Blessing of Kings, etc.).
		if IW:Allowed("team") or IW:Allowed("allowGroups") then
			return nil
		end
		return "External buffs are not allowed while solo."
	end
	return nil
end

function Rules:ScanBuffs()
	if not IW.initialized then
		return
	end
	local keep = {}
	local seen = 0
	local function inspect(name, spellId)
		if not name then
			return
		end
		local safeName = IW:Text(name)
		if not safeName then
			return
		end
		local safeSpellID = IW:Number(spellId)
		local reason = BuffReason(safeName, safeSpellID)
		if reason then
			seen = seen + 1
			local key = "buff:" .. tostring(safeSpellID or safeName)
			keep[key] = true
			IW:Warn(key, "red", safeName .. ": " .. reason, "A forbidden aura is active.")
		end
	end
	if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
		for index = 1, 80 do
			local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", index, "HELPFUL")
			if not ok or not aura then
				break
			end
			inspect(aura.name, aura.spellId)
		end
	elseif UnitAura then
		for index = 1, 80 do
			local ok, name, _, _, _, _, _, _, _, _, spellId = pcall(UnitAura, "player", index, "HELPFUL")
			if not ok or not name then
				break
			end
			inspect(name, spellId)
		end
	end
	IW:ClearWarnings("buff:", keep)
	IW.state.buffBreaches = seen
	if not IW.lockEval then
		IW:UpdateUI()
	end
end

function Rules:QueueBuffScan()
	self.buffToken = (self.buffToken or 0) + 1
	local token = self.buffToken
	IW:After(0.2, function()
		if Rules.buffToken == token then
			Rules:ScanBuffs()
		end
	end)
end

-- Common Healthstone item IDs. Name match covers ranks not listed yet.
local HEALTHSTONE_IDS = {
	[5512] = true, [19008] = true, [19009] = true, [19010] = true, [19011] = true,
	[19012] = true, [19013] = true, [22103] = true, [22104] = true, [22105] = true,
	[36889] = true, [36890] = true, [36891] = true, [36892] = true, [36893] = true,
	[36894] = true,
}

local function LinkIsHealthstone(link)
	if type(link) ~= "string" then
		return false
	end
	local id = tonumber(link:match("item:(%d+)"))
	if not id then
		return false
	end
	if HEALTHSTONE_IDS[id] then
		return true
	end
	if C_Item and C_Item.GetItemNameByID then
		local ok, name = pcall(C_Item.GetItemNameByID, id)
		if ok and type(name) == "string" and name:lower():find("healthstone", 1, true) then
			return true
		end
	end
	return false
end

function Rules:CheckHealthstone()
	if not IW.initialized or not IW.charDB then
		return
	end
	if HealthstoneAllowed() then
		IW:ClearWarning("healthstone", true)
		return
	end
	local found = false
	local function scanBag(getSlots, getLink)
		for bag = 0, 4 do
			if found then
				return
			end
			local ok, count = pcall(getSlots, bag)
			if ok and tonumber(count) then
				for slot = 1, tonumber(count) do
					local linkOk, link = pcall(getLink, bag, slot)
					if linkOk and link and LinkIsHealthstone(link) then
						found = true
						return
					end
				end
			end
		end
	end
	if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemLink then
		scanBag(C_Container.GetContainerNumSlots, C_Container.GetContainerItemLink)
	elseif GetContainerNumSlots and GetContainerItemLink then
		scanBag(GetContainerNumSlots, GetContainerItemLink)
	end
	if found then
		IW:Warn("healthstone", "red", "Healthstone carried while not a Warlock.", "This profile does not allow Healthstones.")
	else
		IW:ClearWarning("healthstone", true)
	end
end

function Rules:CheckProfessions()
	if not IW.initialized then
		return
	end
	local count = 0
	if GetProfessions then
		local professions = { GetProfessions() }
		for _, index in ipairs(professions) do
			if index then
				local name
				if GetProfessionInfo then
					local ok, value1 = pcall(GetProfessionInfo, index)
					if ok then
						name = value1
					end
				end
				if name then
					count = count + 1
				end
			end
		end
	end
	IW.state.professionCount = count
	if count > 0 and not IW:Allowed("allowProfessions") then
		-- wowchallenges red-flags primary professions and yellow-flags
		-- secondaries; without a clean split, any learned skill is a soft flag.
		IW:Warn("profession", "yellow", "Professions are not allowed by this profile.", "A profession is learned.")
	elseif IW:Allowed("requireProfessionBy21") and IW:PlayerLevel() >= 21 and count < 1 then
		IW:Warn("profession", "red", "Working Man needs at least one profession by level 21.", "No profession learned.")
	else
		IW:ClearWarning("profession", true)
	end
end

local function PlayerHealthFraction()
	-- 12.x can expose player health as a secret in combat. Prefer the
	-- percentage API and never do arithmetic on an opaque value.
	if UnitHealthPercent then
		local ok, value = pcall(UnitHealthPercent, "player")
		if ok then
			local fraction = IW:Number(value)
			if fraction then
				if fraction > 1 then
					fraction = fraction / 100
				end
				return fraction
			end
		end
	end
	local okHealth, health = pcall(UnitHealth, "player")
	local okMax, maxHealth = pcall(UnitHealthMax, "player")
	if not okHealth or not okMax then
		return nil
	end
	health = IW:Number(health)
	maxHealth = IW:Number(maxHealth)
	if not health or not maxHealth or health <= 0 or maxHealth <= 0 then
		return nil
	end
	return health / maxHealth
end

function Rules:CheckCloseCall()
	if not IW.initialized then
		return
	end
	local inCombat = UnitAffectingCombat and UnitAffectingCombat("player")
	if not inCombat then
		return
	end
	-- Already latched this fight — skip Achievements:Update spam while low.
	if IW.state.closeCall then
		return
	end
	local low = false
	-- UnitHealth is secret in 12.x combat. LowHealthFrame's visibility is a
	-- supported, non-secret signal, but it fires at Blizzard's low-health
	-- threshold (35%), not the old 10% threshold.
	if LowHealthFrame and LowHealthFrame.IsShown then
		local ok, shown = pcall(LowHealthFrame.IsShown, LowHealthFrame)
		if ok and shown then
			low = true
		end
	end
	local fraction = PlayerHealthFraction()
	if fraction and fraction <= 0.10 then
		low = true
	end
	if low then
		IW.state.closeCall = true
		if IW.Achievements then
			IW.Achievements:Update()
		end
	end
end

function Rules:Spellcast(unit, castGUID, spellID)
	if unit ~= "player" then
		return
	end
	local name
	if C_Spell and C_Spell.GetSpellName then
		local ok, value = pcall(C_Spell.GetSpellName, spellID)
		if ok then
			name = value
		end
	end
	if not name and GetSpellInfo then
		name = GetSpellInfo(spellID)
	end
	name = IW:Text(name) or ""
	local lower = string.lower(name)
	if lower:find("healthstone", 1, true) then
		if not HealthstoneAllowed() then
			IW:Warn("healthstone:used", "red", "Healthstone used without a Warlock on the run.", "Healthstones are forbidden.")
		end
	end
	if lower:find("flask", 1, true) or lower:find("elixir", 1, true) then
		IW.state.usedPotion = true
		IW.state.closeCall = false
		IW.state.closeCallSurvived = false
		local safeSpellID = IW:Number(spellID)
		if not IW:Allowed("allowFlasks") and not IsClassSpell(safeSpellID) then
			IW:Warn("spell:consumable", "red", (name ~= "" and name or "Consumable") .. " used: flasks and elixirs are not allowed.", "A flask or elixir was used.")
		end
	elseif lower:find("potion", 1, true) then
		local safeSpellID = IW:Number(spellID)
		if IsAllowedQuestPotion(name, safeSpellID) then
			-- Quest potions (e.g. Potion of Shrouding) are allowed by wowchallenges.
			return
		end
		IW.state.usedPotion = true
		IW.state.closeCall = false
		IW.state.closeCallSurvived = false
		if not IW:Allowed("allowPotions") and not IsClassSpell(safeSpellID) then
			IW:Warn("spell:consumable", "red", (name ~= "" and name or "Consumable") .. " used: potions are not allowed.", "A potion was used.")
		end
	end
end

function Rules:OnCombatLog()
	if not IW.initialized or not CombatLogGetCurrentEventInfo then
		return
	end
	local ok, _, subevent, _, sourceGUID, _, _, _, destGUID = pcall(CombatLogGetCurrentEventInfo)
	if not ok then
		return
	end
	self.combatLogSeen = true
	if subevent ~= "PARTY_KILL" then
		return
	end
	local playerGUID = UnitGUID and UnitGUID("player")
	if not playerGUID or sourceGUID ~= playerGUID then
		return
	end
	self.lastKillGUID = destGUID
	local pvp = false
	if IsInInstance then
		local _, kind = IsInInstance()
		pvp = kind == "pvp" or kind == "arena"
	end
	IW:RecordKill(pvp)
end

local function UnitTokenGUID(unit)
	if not unit or not UnitGUID then
		return nil
	end
	-- 12.0's UNIT_DIED/PLAYER_TARGET_DIED payload is a unit token; older
	-- clients used a GUID. Accept both without concatenating opaque values.
	if type(unit) == "string" and unit:match("^[%w]+%-[%w%-]+$") then
		return IW:Text(unit)
	end
	local ok, guid = pcall(UnitGUID, unit)
	if not ok then
		return nil
	end
	return IW:Text(guid)
end

function Rules:OnUnitDied(unit)
	-- COMBAT_LOG_EVENT_UNFILTERED is restricted in current Retail. UNIT_DIED
	-- and PLAYER_TARGET_DIED are conservative fallbacks for the active hostile
	-- target; they are disabled as soon as the combat log proves it is
	-- available, avoiding double counts.
	if not IW.initialized or self.combatLogSeen then
		return
	end
	local guid = UnitTokenGUID(unit) or UnitTokenGUID("target")
	local targetGUID = UnitTokenGUID("target")
	if not guid or not targetGUID or guid ~= targetGUID then
		return
	end
	if UnitCanAttack then
		local ok, canAttack = pcall(UnitCanAttack, "player", "target")
		if not ok or not canAttack then
			return
		end
	end
	if self.lastKillGUID == guid then
		return
	end
	self.lastKillGUID = guid
	local pvp = false
	if UnitIsPlayer then
		local ok, isPlayer = pcall(UnitIsPlayer, "target")
		pvp = ok and isPlayer == true
	end
	IW:RecordKill(pvp)
end

function Rules:Test()
	IW:Warn("test:red", "red", "Test violation. A disallowed item, buff, or activity looks like this.", "Test alert.", { test = true })
	IW:Warn("test:yellow", "yellow", "Test warning. A missing green or a soft rule looks like this.", "Test alert.", { test = true })
	IW:After(6, function()
		IW:ClearWarning("test:red", true)
		IW:ClearWarning("test:yellow", true)
		IW:UpdateUI()
	end)
end

function Rules:CheckAll()
	if not IW.initialized then
		return
	end
	self:ScanGear()
	self:CheckActivities()
	self:ScanBuffs()
	self:CheckProfessions()
	self:CheckHealthstone()
	if IW.Achievements and not IW.lockEval then
		IW.Achievements:Update()
	end
end

-- Dry-run the selected preset's live rules without locking, alerting, or
-- awarding. Used by the challenge picker above LOCK_GATE_LEVEL.
function Rules:EvaluateLockEligibility(profileKey)
	local profile = IW.Profiles and IW.Profiles:Get(profileKey)
	local level = IW:PlayerLevel() or 0
	local report = {
		profileKey = profileKey,
		profileName = profile and profile.name or tostring(profileKey or "?"),
		level = level,
		gateLevel = IW.LOCK_GATE_LEVEL or 20,
		blockers = {},
		blocked = false,
		ok = true,
	}
	if not IW.initialized or not IW.charDB or not profile then
		report.ok = false
		report.blockers[1] = "Challenge rules could not be evaluated."
		report.blocked = IW:LockRequiresCleanRules()
		return report
	end
	if not IW:LockRequiresCleanRules() then
		return report
	end

	local savedProfile = IW.charDB.profile
	local savedWarnings = {}
	for key, value in pairs(IW.warnings or {}) do
		savedWarnings[key] = value
	end

	IW.lockEval = true
	IW.warnings = {}
	IW.charDB.profile = profile.key
	local ok, err = pcall(function()
		self:ScanGear()
		self:CheckActivities()
		self:ScanBuffs()
		self:CheckProfessions()
		self:CheckHealthstone()
	end)
	local evalWarnings = IW.warnings or {}
	IW.lockEval = false
	IW.charDB.profile = savedProfile
	IW.warnings = savedWarnings

	if not ok then
		report.ok = false
		report.blockers[1] = "Rules check failed: " .. tostring(err)
		report.blocked = true
		return report
	end

	local ordered = {}
	for key, warning in pairs(evalWarnings) do
		if type(warning) == "table" and warning.message then
			ordered[#ordered + 1] = {
				key = key,
				severity = warning.severity or "yellow",
				message = warning.message,
				reason = warning.reason or "",
			}
		end
	end
	table.sort(ordered, function(a, b)
		if a.severity ~= b.severity then
			return a.severity == "red"
		end
		return tostring(a.message) < tostring(b.message)
	end)
	for _, warning in ipairs(ordered) do
		local line = warning.message
		if warning.reason ~= "" and not tostring(line):find(warning.reason, 1, true) then
			line = line .. " (" .. warning.reason .. ")"
		end
		report.blockers[#report.blockers + 1] = line
	end
	report.ok = #report.blockers == 0
	report.blocked = not report.ok
	return report
end

IW:RegisterModule(function()
	IW:On("PLAYER_ENTERING_WORLD", function()
		Rules.ClearItemCache()
		Rules:CheckAll()
	end)
	IW:On("PLAYER_EQUIPMENT_CHANGED", function()
		Rules:QueueScan()
	end)
	-- Combined bag UI fires both UPDATE and DELAYED; one delayed pass is enough.
	IW:On("BAG_UPDATE_DELAYED", function()
		Rules:QueueScan()
		Rules:CheckHealthstone()
		if IW.Upgrades then
			IW.Upgrades.bagRevision = (IW.Upgrades.bagRevision or 0) + 1
		end
	end)
	IW:On("PLAYER_LEVEL_UP", function()
		-- Full rules pass (not just gear): Core no longer CheckAlls on level-up.
		Rules:CheckAll()
	end)
	IW:On("GET_ITEM_INFO_RECEIVED", function(_, itemID)
		Rules.InvalidateItemCache(itemID)
	end)
	IW:On("UNIT_AURA", function(_, unit)
		if unit == "player" then
			Rules:QueueBuffScan()
			Rules:CheckCloseCall()
		end
	end)
	IW:On("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, castGUID, spellID)
		Rules:Spellcast(unit, castGUID, spellID)
	end)
	IW:On("UNIT_HEALTH", function(_, unit)
		if unit == "player" then
			Rules:CheckCloseCall()
		end
	end)
	IW:On("PLAYER_REGEN_DISABLED", function()
		-- A potion used in a previous fight must not block this fight's close call.
		IW.state.usedPotion = false
		IW.state.closeCall = false
		IW.state.closeCallSurvived = false
	end)
	IW:On("PLAYER_REGEN_ENABLED", function()
		if IW.state.closeCall then
			IW.state.closeCallSurvived = true
			IW.state.closeCall = false
			IW.charDB.flags = IW.charDB.flags or {}
			IW.charDB.flags.closeCallSurvived = true
			if IW.Achievements then
				IW.Achievements:Update()
			end
		end
	end)
	IW:On("PLAYER_DEAD", function()
		IW:RecordDeath("You died.")
	end)
	IW:On("UNIT_DIED", function(_, unit)
		Rules:OnUnitDied(unit)
	end)
	IW:On("PLAYER_TARGET_DIED", function(_, unit)
		Rules:OnUnitDied(unit)
	end)
	IW:On("PARTY_KILL", function(_, unit)
		Rules:OnUnitDied(unit)
	end)
	IW:On("SKILL_LINES_CHANGED", function()
		Rules:CheckProfessions()
	end)
	IW:On("QUEST_TURNED_IN", function()
		IW:RecordQuestTurnIn()
	end)
	IW:On("GROUP_ROSTER_UPDATE", function()
		Rules:QueueActivityCheck()
		Rules:CheckHealthstone()
	end)
	IW:On("ZONE_CHANGED_NEW_AREA", function()
		Rules:QueueActivityCheck()
	end)
	IW:On("UPDATE_BATTLEFIELD_STATUS", function()
		Rules:QueueActivityCheck()
	end)
	IW:On("PVP_TALENTS_INFO_RETURNED", function()
		Rules:QueueActivityCheck()
	end)
	IW:On("TRAIT_CONFIG_UPDATED", function()
		Rules:QueueActivityCheck()
	end)
	IW:On("PLAYER_MONEY", function()
		if IW.UI and IW.UI.RefreshForEvent then
			IW.UI:RefreshForEvent("money")
		end
	end)
	-- Patch 12.0 removed addon access to the combat log: registering
	-- COMBAT_LOG_EVENT_UNFILTERED now fires ADDON_ACTION_FORBIDDEN, and pcall
	-- does not catch it because Blizzard raises it asynchronously. Only older
	-- clients may register it; UNIT_DIED/PLAYER_TARGET_DIED/PARTY_KILL remain
	-- the kill tracking path on current Retail.
	local _, _, _, tocVersion = GetBuildInfo()
	if (tonumber(tocVersion) or 0) < 120000 then
		IW.eventFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
		IW:On("COMBAT_LOG_EVENT_UNFILTERED", function()
			Rules:OnCombatLog()
		end)
	end
end)
