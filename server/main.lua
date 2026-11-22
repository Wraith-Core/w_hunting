--[[
    w_hunting — Server Authority
    Validates proximity, entity deduplication, item counts, daily demand bonuses, and payouts.
]]

local WCore = exports.w_core:GetCoreObject()

local soldCarcassNetIds = {}
local skinnedNetIds = {}
local lastSkinAt = {}
local lastActionAt = {}

local sellableKeys = {}
for itemName in pairs(Config.SellableItems) do
    sellableKeys[#sellableKeys + 1] = itemName
end
table.sort(sellableKeys)

local function round2(v)
    return math.floor((tonumber(v) or 0) * 100 + 0.5) / 100
end

local function findButcher(id)
    for i = 1, #Config.Butchers do
        if Config.Butchers[i].id == id then return Config.Butchers[i] end
    end
    return nil
end

local function isNearButcher(src, butcherId)
    local b = findButcher(butcherId)
    if not b then return false end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    return #(GetEntityCoords(ped) - b.coords) <= (Config.ServerMaxDistance or 8.0)
end

local function getItemLabel(itemName)
    local defs = exports.w_lib:InvItems() or {}
    local def = defs[itemName]
    if def and def.label then
        if type(def.label) == 'table' then
            return def.label[GetConvar('w_lib:locale', 'ar')] or def.label.en or def.label.ar or itemName
        end
        return tostring(def.label)
    end
    return itemName
end

-- Deterministic daily bonus set based on UTC day
local function getDailyBonusSet()
    local set = {}
    if not (Config.DailyBonus and Config.DailyBonus.enabled) or #sellableKeys == 0 then
        return set
    end
    local day = math.floor(os.time() / 86400)
    local count = math.min(Config.DailyBonus.count or 2, #sellableKeys)
    for i = 1, count do
        local idx = ((day * 37 + i * 17) % #sellableKeys) + 1
        set[sellableKeys[idx]] = true
    end
    return set
end

local function unitPriceFor(itemName, bonusSet)
    local base = tonumber(Config.SellableItems[itemName]) or 0
    if base <= 0 then return 0, false end
    local isBonus = bonusSet[itemName] == true
    if isBonus then
        return round2(base * (Config.DailyBonus.multiplier or 1.25)), true
    end
    return round2(base), false
end

local function payPlayer(player, amount, reason)
    amount = round2(amount)
    if amount <= 0 then return true end
    local account = Config.Account == 'bank' and 'bank' or 'cash'
    local cid = tostring(player.PlayerData.citizenid or '')
    if GetResourceState('w_centralbank') == 'started' then
        return exports.w_lib:EconAdjustPlayer(cid, account, amount, reason) == true
    end
    return player.Functions.AddMoney(account, amount, reason) == true
end

local function chargePlayer(player, amount, reason)
    amount = round2(amount)
    if amount <= 0 then return true end
    local account = Config.Account == 'bank' and 'bank' or 'cash'
    local cid = tostring(player.PlayerData.citizenid or '')
    if GetResourceState('w_centralbank') == 'started' then
        return exports.w_lib:EconAdjustPlayer(cid, account, -amount, reason) == true
    end
    return player.Functions.RemoveMoney(account, amount, reason) == true
end

local function throttled(src, ms)
    local now = GetGameTimer()
    if lastActionAt[src] and (now - lastActionAt[src]) < (ms or 500) then
        return true
    end
    lastActionAt[src] = now
    return false
end

w.callback.register(WHunting.CB.GET_STATE, function(source, butcherId)
    if not isNearButcher(source, butcherId) then return nil end

    local bonusSet = getDailyBonusSet()
    local bonusLabels = {}
    for itemName in pairs(bonusSet) do
        bonusLabels[#bonusLabels + 1] = getItemLabel(itemName)
    end
    table.sort(bonusLabels)

    local items = {}
    local totalCount = 0
    local totalValue = 0.0

    for i = 1, #sellableKeys do
        local itemName = sellableKeys[i]
        local count = tonumber(exports.w_lib:InvGetItemCount(source, itemName)) or 0
        if count > 0 then
            local price, isBonus = unitPriceFor(itemName, bonusSet)
            items[#items + 1] = {
                item      = itemName,
                label     = getItemLabel(itemName),
                count     = count,
                unitPrice = price,
                isBonus   = isBonus,
            }
            totalCount = totalCount + count
            totalValue = totalValue + (count * price)
        end
    end

    return {
        items       = items,
        totalCount  = totalCount,
        totalValue  = round2(totalValue),
        bonusLabels = bonusLabels,
    }
end)

w.callback.register(WHunting.CB.SELL_CARCASS, function(source, butcherId, model, quality, netId)
    if throttled(source, 800) then return false, 'throttled' end
    if not isNearButcher(source, butcherId) then return false, 'too_far' end

    model = tonumber(model)
    local animal = model and Config.Animals[model]
    if not animal then return false, 'invalid' end

    local player = WCore.Functions.GetPlayer(source)
    if not player then return false, 'unavailable' end

    netId = tonumber(netId) or 0
    if netId > 0 then
        if soldCarcassNetIds[netId] then return false, 'duplicate' end
        local ent = NetworkGetEntityFromNetworkId(netId)
        if ent and ent ~= 0 and DoesEntityExist(ent) then
            if GetEntityModel(ent) ~= model then return false, 'mismatch' end
            DeleteEntity(ent)
        end
        soldCarcassNetIds[netId] = os.time()
    end

    local mult = (Config.QualityMultipliers and Config.QualityMultipliers[quality]) or 1.0
    local payout = round2((animal.price or 1.0) * mult)

    if not payPlayer(player, payout, ('butcher:carcass:%s'):format(animal.name)) then
        return false, 'pay_failed'
    end

    return true, { payout = payout }
end)

w.callback.register(WHunting.CB.SELL_ITEM, function(source, butcherId, itemName, qty)
    if throttled(source, 400) then return false, 'throttled' end
    if not isNearButcher(source, butcherId) then return false, 'too_far' end
    if type(itemName) ~= 'string' or not Config.SellableItems[itemName] then return false, 'invalid' end

    qty = math.floor(tonumber(qty) or 0)
    if qty < 1 then return false, 'invalid' end

    local player = WCore.Functions.GetPlayer(source)
    if not player then return false, 'unavailable' end

    local have = tonumber(exports.w_lib:InvGetItemCount(source, itemName)) or 0
    if have < qty then qty = have end
    if qty < 1 then return false, 'empty' end

    local bonusSet = getDailyBonusSet()
    local price = unitPriceFor(itemName, bonusSet)
    local payout = round2(price * qty)

    if not exports.w_lib:InvRemoveItem(source, itemName, qty) then
        return false, 'remove_failed'
    end

    if not payPlayer(player, payout, ('butcher:sell:%s'):format(itemName)) then
        exports.w_lib:InvAddItem(source, itemName, qty)
        return false, 'pay_failed'
    end

    return true, { count = qty, payout = payout }
end)

w.callback.register(WHunting.CB.SELL_ALL, function(source, butcherId)
    if throttled(source, 800) then return false, 'throttled' end
    if not isNearButcher(source, butcherId) then return false, 'too_far' end

    local player = WCore.Functions.GetPlayer(source)
    if not player then return false, 'unavailable' end

    local bonusSet = getDailyBonusSet()
    local removed = {}
    local totalCount = 0
    local totalPayout = 0.0

    for i = 1, #sellableKeys do
        local itemName = sellableKeys[i]
        local count = tonumber(exports.w_lib:InvGetItemCount(source, itemName)) or 0
        if count > 0 then
            if exports.w_lib:InvRemoveItem(source, itemName, count) then
                local price = unitPriceFor(itemName, bonusSet)
                removed[#removed + 1] = { item = itemName, count = count }
                totalCount = totalCount + count
                totalPayout = totalPayout + (count * price)
            end
        end
    end

    if totalCount == 0 then return false, 'empty' end
    totalPayout = round2(totalPayout)

    if not payPlayer(player, totalPayout, 'butcher:sell_all') then
        for i = 1, #removed do
            exports.w_lib:InvAddItem(source, removed[i].item, removed[i].count)
        end
        return false, 'pay_failed'
    end

    return true, { totalCount = totalCount, totalPayout = totalPayout }
end)

w.callback.register(WHunting.CB.BUY_SUPPLY, function(source, butcherId, index)
    if throttled(source, 400) then return false, 'throttled' end
    if not isNearButcher(source, butcherId) then return false, 'too_far' end
    if not (Config.Shop and Config.Shop.enabled) then return false, 'disabled' end

    index = tonumber(index)
    local entry = index and Config.Shop.items[index]
    if not entry then return false, 'invalid' end

    local player = WCore.Functions.GetPlayer(source)
    if not player then return false, 'unavailable' end

    local count = entry.count or 1
    local price = round2(entry.price or 0)

    if not exports.w_lib:InvCanCarry(source, entry.item, count) then
        return false, 'cant_carry'
    end

    if not chargePlayer(player, price, ('butcher:buy:%s'):format(entry.item)) then
        return false, 'not_enough_money', price
    end

    if not exports.w_lib:InvAddItem(source, entry.item, count) then
        payPlayer(player, price, 'butcher:buy_refund')
        return false, 'add_failed'
    end

    return true, { count = count, price = price }
end)

w.callback.register(WHunting.CB.SKIN_REWARD, function(source, model, netId)
    if not Config.SkinningRewards then return false end
    model = tonumber(model)
    local animal = model and Config.Animals[model]
    if not animal or not animal.loot or #animal.loot == 0 then return false end

    local now = GetGameTimer()
    if lastSkinAt[source] and (now - lastSkinAt[source]) < (Config.SkinCooldownMs or 3500) then
        return false
    end

    netId = tonumber(netId) or 0
    if netId > 0 then
        if skinnedNetIds[netId] then return false end
        skinnedNetIds[netId] = os.time()
    end
    lastSkinAt[source] = now

    local given = {}
    for i = 1, #animal.loot do
        local itemName = animal.loot[i][1]
        local amount = animal.loot[i][2] or 1
        if exports.w_lib:InvCanCarry(source, itemName, amount) then
            if exports.w_lib:InvAddItem(source, itemName, amount) then
                given[#given + 1] = ('%dx %s'):format(amount, getItemLabel(itemName))
            end
        end
    end

    return true, { summary = table.concat(given, ', ') }
end)

-- Periodic cleanup of stale entity deduplication keys
CreateThread(function()
    while true do
        Wait(300000)
        local cutoff = os.time() - 600
        for id, ts in pairs(soldCarcassNetIds) do
            if ts < cutoff then soldCarcassNetIds[id] = nil end
        end
        for id, ts in pairs(skinnedNetIds) do
            if ts < cutoff then skinnedNetIds[id] = nil end
        end
    end
end)

AddEventHandler('playerDropped', function()
    lastSkinAt[source] = nil
    lastActionAt[source] = nil
end)
