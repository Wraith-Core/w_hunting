--[[
    w_hunting — Client (100% w_lib interfaces & world helpers)
    Uses w.prompt.at, w.blip, lib.registerContext, lib.inputDialog, lib.alertDialog, lib.progressBar, lib.notify.
]]

local blips = {}
local prompts = {}
local npcs = {}
local busy = false
local activeButcherId = nil

local QUALITY_MAP = { [0] = 'poor', [1] = 'good', [2] = 'perfect' }

local function notify(msg, kind)
    lib.notify({ description = msg, type = kind or 'inform' })
end

local function butcherLabel(b)
    return locale(b.label or b.id)
end

local function loadModel(model)
    local hash = type(model) == 'number' and model or joaat(model)
    if not IsModelValid(hash) then return nil end
    if HasModelLoaded(hash) then return hash end
    RequestModel(hash)
    local deadline = GetGameTimer() + 5000
    while not HasModelLoaded(hash) and GetGameTimer() < deadline do
        Wait(25)
    end
    return HasModelLoaded(hash) and hash or nil
end

local function getHorseCarcass()
    if not Config.SellFromHorse then return 0 end
    local ped = PlayerPedId()
    local horse = Citizen.InvokeNative(0x4C8B59171957BCF7, ped) -- _GET_LAST_MOUNT
    if not horse or horse == 0 or not DoesEntityExist(horse) then return 0 end
    if #(GetEntityCoords(ped) - GetEntityCoords(horse)) > (Config.HorseRange or 7.0) then return 0 end
    if not Citizen.InvokeNative(0xA911EE21EDF69DAF, horse) then return 0 end -- IS_PED_CARRYING_SOMETHING

    local found = 0
    local set = Citizen.InvokeNative(0xA1AF16083320065A, true, Citizen.ResultAsInteger()) -- CREATE_ITEMSET
    Citizen.InvokeNative(0xB5ACE8B23A438EC0, horse, set) -- FIND_ALL_ATTACHED_CARRIABLE_ENTITIES
    local size = Citizen.InvokeNative(0x55F2E375AC6018A9, set, Citizen.ResultAsInteger()) -- GET_ITEMSET_SIZE
    for i = 0, size - 1 do
        local item = Citizen.InvokeNative(0x275A2E2C0FAB7612, i, set, Citizen.ResultAsInteger()) -- GET_INDEXED_ITEM_IN_ITEMSET
        local ent = Citizen.InvokeNative(0xEE04C0AFD4EFAF0E, item, Citizen.ResultAsInteger()) -- _GET_ENTITY_FROM_ITEM
        if ent ~= 0 and DoesEntityExist(ent) and IsEntityAPed(ent) and Config.Animals[GetEntityModel(ent)] then
            found = ent
            break
        end
    end
    Citizen.InvokeNative(0x712BC69F10549B92, set) -- DESTROY_ITEMSET
    return found
end

local function findCarcass()
    local ped = PlayerPedId()
    local carried = Citizen.InvokeNative(0xD806CD2A4F2C2996, ped) -- _GET_FIRST_ENTITY_PED_IS_CARRYING
    if carried and carried ~= 0 and DoesEntityExist(carried) and Config.Animals[GetEntityModel(carried)] then
        return carried
    end
    return getHorseCarcass()
end

local function openButcherMenu(butcher)
    if busy or not butcher then return end
    activeButcherId = butcher.id

    local state = w.callback.await(WHunting.CB.GET_STATE, false, butcher.id)
    if not state then
        notify(locale('err_failed'), 'error')
        return
    end

    local options = {}

    if state.bonusLabels and #state.bonusLabels > 0 then
        local pct = math.floor(((Config.DailyBonus.multiplier or 1.25) - 1.0) * 100 + 0.5)
        options[#options + 1] = {
            title = locale('opt_bonus_title', pct),
            description = locale('opt_bonus_desc', table.concat(state.bonusLabels, ', ')),
            icon = 'star',
            readOnly = true,
        }
    end

    options[#options + 1] = {
        title = locale('opt_sell_carcass'),
        description = locale('opt_sell_carcass_desc'),
        icon = 'paw',
        event = WHunting.EV.SELL_CARCASS,
        args = { butcherId = butcher.id },
    }

    options[#options + 1] = {
        title = locale('opt_sell_bag'),
        description = locale('opt_sell_bag_desc', state.totalCount or 0),
        icon = 'sack-dollar',
        event = WHunting.EV.OPEN_SELL_BAG,
        args = { butcherId = butcher.id, items = state.items or {} },
    }

    if (state.totalCount or 0) > 0 and (state.totalValue or 0) > 0 then
        options[#options + 1] = {
            title = locale('opt_sell_all', state.totalValue),
            description = locale('opt_sell_all_desc'),
            icon = 'coins',
            event = WHunting.EV.SELL_ALL,
            args = { butcherId = butcher.id, totalValue = state.totalValue },
        }
    end

    if Config.Shop and Config.Shop.enabled and Config.Shop.items and #Config.Shop.items > 0 then
        options[#options + 1] = {
            title = locale('opt_shop'),
            description = locale('opt_shop_desc'),
            icon = 'basket-shopping',
            event = WHunting.EV.OPEN_SHOP,
            args = { butcherId = butcher.id },
        }
    end

    lib.registerContext({
        id = WHunting.MENU.MAIN,
        title = locale('menu_title', butcherLabel(butcher)),
        options = options,
    })
    lib.showContext(WHunting.MENU.MAIN)
end

AddEventHandler(WHunting.EV.SELL_CARCASS, function(args)
    if busy or type(args) ~= 'table' then return end
    local carcass = findCarcass()
    if not carcass or carcass == 0 or not DoesEntityExist(carcass) then
        notify(locale('err_no_carcass'), 'warning')
        return
    end

    local model = GetEntityModel(carcass)
    local animal = Config.Animals[model]
    if not animal then
        notify(locale('err_unknown_animal'), 'error')
        return
    end

    if not NetworkGetEntityIsNetworked(carcass) then
        NetworkRegisterEntityAsNetworked(carcass)
        Wait(150)
    end
    local netId = NetworkGetEntityIsNetworked(carcass) and NetworkGetNetworkIdFromEntity(carcass) or 0
    local rawQuality = Citizen.InvokeNative(0x7BCC6087D130312A, carcass, Citizen.ResultAsInteger()) -- GET_PED_QUALITY
    local quality = QUALITY_MAP[rawQuality] or 'poor'

    busy = true
    local done = lib.progressBar({
        duration = Config.SellCarcassMs or 2500,
        label = locale('progress_carcass', animal.name),
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true, car = true },
    })

    if not done or not DoesEntityExist(carcass) then
        busy = false
        return
    end

    local ok, res = w.callback.await(WHunting.CB.SELL_CARCASS, false, args.butcherId, model, quality, netId)
    busy = false

    if not ok then
        notify(locale(res == 'too_far' and 'err_too_far' or 'err_failed'), 'error')
        return
    end

    if DoesEntityExist(carcass) then
        DetachEntity(carcass, true, true)
        NetworkRequestControlOfEntity(carcass)
        SetEntityAsMissionEntity(carcass, true, true)
        DeleteEntity(carcass)
    end

    notify(locale('sold_carcass', animal.name, locale('quality_' .. quality), res.payout or 0), 'success')
end)

AddEventHandler(WHunting.EV.OPEN_SELL_BAG, function(args)
    if type(args) ~= 'table' then return end
    local items = args.items or {}
    if #items == 0 then
        notify(locale('bag_empty'), 'inform')
        return
    end

    local options = {}
    for i = 1, #items do
        local row = items[i]
        local bonusTag = row.isBonus and locale('bag_bonus_tag') or ''
        options[#options + 1] = {
            title = ('%s  —  $%.2f'):format(row.label, row.unitPrice),
            description = locale('bag_item_desc', row.count, row.unitPrice, bonusTag),
            icon = row.isBonus and 'star' or 'drumstick-bite',
            event = WHunting.EV.SELL_SINGLE,
            args = { butcherId = args.butcherId, item = row.item, label = row.label, max = row.count },
        }
    end

    lib.registerContext({
        id = WHunting.MENU.SELL_BAG,
        title = locale('bag_menu_title'),
        menu = WHunting.MENU.MAIN,
        options = options,
    })
    lib.showContext(WHunting.MENU.SELL_BAG)
end)

AddEventHandler(WHunting.EV.SELL_SINGLE, function(args)
    if busy or type(args) ~= 'table' then return end
    local qty = args.max or 1
    if qty > 1 then
        local input = lib.inputDialog(locale('qty_dialog_title', args.label), {
            { type = 'number', label = locale('qty_dialog_label', qty), default = qty, min = 1, max = qty },
        })
        if not input or not tonumber(input[1]) then return end
        qty = math.floor(tonumber(input[1]))
    end
    if qty < 1 then return end

    busy = true
    local ok, res = w.callback.await(WHunting.CB.SELL_ITEM, false, args.butcherId, args.item, qty)
    busy = false

    if not ok then
        notify(locale(res == 'too_far' and 'err_too_far' or 'err_failed'), 'error')
        return
    end

    notify(locale('sold_items', res.count, args.label, res.payout), 'success')
end)

AddEventHandler(WHunting.EV.SELL_ALL, function(args)
    if busy or type(args) ~= 'table' then return end
    local confirm = lib.alertDialog({
        header = locale('confirm_sell_all_header'),
        content = locale('confirm_sell_all_body', args.totalValue or 0),
        cancel = true,
        labels = { confirm = locale('btn_confirm'), cancel = locale('btn_cancel') },
    })
    if confirm ~= 'confirm' then return end

    busy = true
    local ok, res = w.callback.await(WHunting.CB.SELL_ALL, false, args.butcherId)
    busy = false

    if not ok then
        notify(locale(res == 'too_far' and 'err_too_far' or 'err_failed'), 'error')
        return
    end

    notify(locale('sold_all', res.totalCount, res.totalPayout), 'success')
end)

AddEventHandler(WHunting.EV.OPEN_SHOP, function(args)
    if type(args) ~= 'table' then return end
    local options = {}
    for i = 1, #Config.Shop.items do
        local s = Config.Shop.items[i]
        local qty = s.count or 1
        local name = locale(s.label or s.item)
        options[#options + 1] = {
            title = ('%s  —  $%.2f'):format(name, s.price),
            description = locale('shop_item_desc', s.price, qty),
            icon = 'cart-shopping',
            event = WHunting.EV.BUY_ITEM,
            args = { butcherId = args.butcherId, index = i, name = name },
        }
    end

    lib.registerContext({
        id = WHunting.MENU.SHOP,
        title = locale('shop_menu_title'),
        menu = WHunting.MENU.MAIN,
        options = options,
    })
    lib.showContext(WHunting.MENU.SHOP)
end)

AddEventHandler(WHunting.EV.BUY_ITEM, function(args)
    if busy or type(args) ~= 'table' then return end
    busy = true
    local ok, res, extra = w.callback.await(WHunting.CB.BUY_SUPPLY, false, args.butcherId, args.index)
    busy = false

    if not ok then
        if res == 'not_enough_money' then
            notify(locale('err_not_enough_money', tonumber(extra) or 0), 'error')
        elseif res == 'cant_carry' then
            notify(locale('err_cant_carry'), 'error')
        elseif res == 'too_far' then
            notify(locale('err_too_far'), 'error')
        else
            notify(locale('err_failed'), 'error')
        end
        return
    end

    notify(locale('bought_item', res.count, args.name, res.price), 'success')
end)

-- Optional wild animal skinning / plucking reward listener (EVENT_LOOT_COMPLETE)
if Config.SkinningRewards then
    local skinnedEntities = {}
    CreateThread(function()
        while true do
            local size = GetNumberOfEvents(0)
            if size > 0 then
                local playerPed = PlayerPedId()
                for i = 0, size - 1 do
                    if GetEventAtIndex(0, i) == `EVENT_LOOT_COMPLETE` then
                        local buf = lib.dataview.ArrayBuffer(24)
                        buf:SetInt32(0, 0)
                        buf:SetInt32(8, 0)
                        buf:SetInt32(16, 0)
                        if Citizen.InvokeNative(0x57EC5FA4D4D6AFCA, 0, i, buf:Buffer(), 3) then
                            local looter = buf:GetInt32(0)
                            local entity = buf:GetInt32(8)
                            local isCompleted = buf:GetInt32(16)
                            if looter == playerPed and isCompleted == 1 and entity ~= 0 and DoesEntityExist(entity) and not skinnedEntities[entity] then
                                local model = GetEntityModel(entity)
                                local animal = Config.Animals[model]
                                if animal and animal.loot and #animal.loot > 0 then
                                    skinnedEntities[entity] = true
                                    local netId = NetworkGetEntityIsNetworked(entity) and NetworkGetNetworkIdFromEntity(entity) or 0
                                    CreateThread(function()
                                        local ok, res = w.callback.await(WHunting.CB.SKIN_REWARD, false, model, netId)
                                        if ok and res and res.summary and res.summary ~= '' then
                                            notify(locale('skinned_reward', animal.name, res.summary), 'success')
                                        end
                                    end)
                                end
                            end
                        end
                    end
                end
            end
            Wait(0)
        end
    end)
end

-- Blips, walk-up prompts, and distance-streamed butcher NPCs
local function cleanup()
    for i = 1, #prompts do
        if prompts[i] and prompts[i].remove then prompts[i].remove() end
    end
    prompts = {}

    for i = 1, #blips do
        if blips[i] then w.blip.remove(blips[i]) end
    end
    blips = {}

    for id, ped in pairs(npcs) do
        if ped and DoesEntityExist(ped) then DeleteEntity(ped) end
        npcs[id] = nil
    end
end

CreateThread(function()
    for i = 1, #Config.Butchers do
        local b = Config.Butchers[i]
        local name = butcherLabel(b)

        if Config.Blip and Config.Blip.enabled then
            blips[i] = w.blip.create(b.coords, name, Config.Blip.sprite, nil, nil, Config.Blip.scale)
        end

        prompts[i] = w.prompt.at({
            coords = b.coords,
            distance = Config.InteractDistance or 2.6,
            title = locale('prompt_title', name),
            prompts = {
                {
                    key = Config.Key or 'J',
                    label = locale('prompt_open'),
                    hold = false,
                    onComplete = function()
                        openButcherMenu(b)
                    end,
                },
            },
            canInteract = function()
                return not busy
            end,
        })
    end

    -- Stream butcher NPCs based on player proximity
    local spawnDist = Config.SpawnNpcDistance or 60.0
    local despawnDist = spawnDist + 15.0
    while true do
        local pCoords = GetEntityCoords(PlayerPedId())
        for i = 1, #Config.Butchers do
            local b = Config.Butchers[i]
            local npcPos = vec3(b.npc.x, b.npc.y, b.npc.z)
            local dist = #(pCoords - npcPos)
            local existing = npcs[b.id]

            if dist <= spawnDist and (not existing or not DoesEntityExist(existing)) then
                local hash = loadModel(b.model or 's_m_m_unibutchers_01')
                if hash then
                    local ped = CreatePed(hash, b.npc.x, b.npc.y, b.npc.z - 1.0, b.npc.w or 0.0, false, false, false, false)
                    if ped and ped ~= 0 then
                        Citizen.InvokeNative(0x283978A15512B2FE, ped, true) -- SetRandomOutfitVariation
                        PlaceEntityOnGroundProperly(ped, true)
                        FreezeEntityPosition(ped, true)
                        SetEntityInvincible(ped, true)
                        SetBlockingOfNonTemporaryEvents(ped, true)
                        npcs[b.id] = ped
                    end
                    SetModelAsNoLongerNeeded(hash)
                end
            elseif dist > despawnDist and existing then
                if DoesEntityExist(existing) then DeleteEntity(existing) end
                npcs[b.id] = nil
            end
        end
        Wait(1500)
    end
end)

AddEventHandler('onResourceStop', function(resName)
    if resName ~= GetCurrentResourceName() then return end
    cleanup()
end)
