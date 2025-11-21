--[[
    AdminService.lua
    Handles all admin functionality: price management, event creation, player management
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local AdminConfig = require(game.ReplicatedStorage.Shared.Data.AdminConfig)
local PlantData = require(game.ReplicatedStorage.Shared.Data.PlantData)
local EquipmentData = require(game.ReplicatedStorage.Shared.Data.EquipmentData)
local EventsData = require(game.ReplicatedStorage.Shared.Data.EventsData)

local AdminService = {}
AdminService.__index = AdminService

-- Dependencies
local DataService

-- DataStores for persistent admin data
local AdminDataStore
local EventDataStore
local AdminLogStore

-- Action log cache
local ActionLog = {}
local MAX_LOG_ENTRIES = 1000

-- Initialize the service
function AdminService.Initialize(dataService)
    DataService = dataService

    -- Initialize DataStores
    pcall(function()
        AdminDataStore = DataStoreService:GetDataStore("GrowAFarm_AdminData_v1")
        EventDataStore = DataStoreService:GetDataStore("GrowAFarm_Events_v1")
        AdminLogStore = DataStoreService:GetDataStore("GrowAFarm_AdminLog_v1")
    end)

    -- Load persistent admin data
    AdminService.LoadAdminData()

    print("[AdminService] Initialized")
end

-- Load admin data from DataStore
function AdminService.LoadAdminData()
    if not AdminDataStore then return end

    local success, data = pcall(function()
        return AdminDataStore:GetAsync("AdminConfig")
    end)

    if success and data then
        -- Merge loaded data with config
        if data.PriceOverrides then
            AdminConfig.PriceOverrides = data.PriceOverrides
        end
        if data.GameSettings then
            for key, value in pairs(data.GameSettings) do
                AdminConfig.GameSettings[key] = value
            end
        end
        if data.BannedItems then
            AdminConfig.BannedItems = data.BannedItems
        end
        if data.CustomPlants then
            AdminConfig.CustomPlants = data.CustomPlants
        end
        if data.CustomEquipment then
            AdminConfig.CustomEquipment = data.CustomEquipment
        end
        print("[AdminService] Loaded admin configuration")
    end

    -- Load active events
    local eventSuccess, eventData = pcall(function()
        return EventDataStore:GetAsync("ActiveEvents")
    end)

    if eventSuccess and eventData then
        AdminConfig.ActiveEvents = eventData
        print("[AdminService] Loaded active events")
    end
end

-- Save admin data to DataStore
function AdminService.SaveAdminData()
    if not AdminDataStore then return false end

    local dataToSave = {
        PriceOverrides = AdminConfig.PriceOverrides,
        GameSettings = AdminConfig.GameSettings,
        BannedItems = AdminConfig.BannedItems,
        CustomPlants = AdminConfig.CustomPlants,
        CustomEquipment = AdminConfig.CustomEquipment,
    }

    local success, result = pcall(function()
        AdminDataStore:SetAsync("AdminConfig", dataToSave)
    end)

    if success then
        print("[AdminService] Saved admin configuration")
    else
        warn("[AdminService] Failed to save admin configuration:", result)
    end

    return success
end

-- Save active events
function AdminService.SaveActiveEvents()
    if not EventDataStore then return false end

    local success = pcall(function()
        EventDataStore:SetAsync("ActiveEvents", AdminConfig.ActiveEvents)
    end)

    return success
end

-- Log an admin action
function AdminService.LogAction(adminId, actionType, details)
    local logEntry = {
        Timestamp = os.time(),
        AdminId = adminId,
        ActionType = actionType,
        Details = details,
    }

    table.insert(ActionLog, 1, logEntry)

    -- Trim log if too long
    while #ActionLog > MAX_LOG_ENTRIES do
        table.remove(ActionLog)
    end

    -- Save to DataStore periodically
    if #ActionLog % 10 == 0 then
        pcall(function()
            if AdminLogStore then
                AdminLogStore:SetAsync("ActionLog", ActionLog)
            end
        end)
    end
end

-- Check admin permission
local function checkPermission(player, actionType)
    local userId = player.UserId
    if not AdminConfig.CanPerformAction(userId, actionType) then
        return false, "Insufficient permissions"
    end
    return true
end

--[[ ============================================
    PRICE MANAGEMENT
============================================ ]]

-- Set item price override
function AdminService.SetItemPrice(player, itemId, buyPrice, sellPrice, currency)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.MODIFY_PRICE)
    if not allowed then return false, err end

    AdminConfig.PriceOverrides[itemId] = {
        BuyPrice = buyPrice,
        SellPrice = sellPrice,
        Currency = currency or Constants.Currency.COINS,
    }

    AdminService.LogAction(player.UserId, AdminConfig.ActionType.MODIFY_PRICE, {
        ItemId = itemId,
        BuyPrice = buyPrice,
        SellPrice = sellPrice,
        Currency = currency,
    })

    AdminService.SaveAdminData()

    return true, "Price updated for " .. itemId
end

-- Remove price override
function AdminService.RemovePriceOverride(player, itemId)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.MODIFY_PRICE)
    if not allowed then return false, err end

    AdminConfig.PriceOverrides[itemId] = nil

    AdminService.LogAction(player.UserId, AdminConfig.ActionType.MODIFY_PRICE, {
        ItemId = itemId,
        Action = "Removed override",
    })

    AdminService.SaveAdminData()

    return true, "Price override removed for " .. itemId
end

-- Get all price overrides
function AdminService.GetPriceOverrides(player)
    local allowed = checkPermission(player, AdminConfig.ActionType.MODIFY_PRICE)
    if not allowed then return {} end

    return AdminConfig.PriceOverrides
end

--[[ ============================================
    GAME SETTINGS
============================================ ]]

-- Modify global game setting
function AdminService.ModifyGameSetting(player, settingKey, value)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.MODIFY_SETTING)
    if not allowed then return false, err end

    if AdminConfig.GameSettings[settingKey] == nil then
        return false, "Invalid setting: " .. settingKey
    end

    local oldValue = AdminConfig.GameSettings[settingKey]
    AdminConfig.GameSettings[settingKey] = value

    AdminService.LogAction(player.UserId, AdminConfig.ActionType.MODIFY_SETTING, {
        Setting = settingKey,
        OldValue = oldValue,
        NewValue = value,
    })

    AdminService.SaveAdminData()

    -- Broadcast to all clients if it's a multiplier
    if string.find(settingKey, "Multiplier") then
        local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
        if remotes then
            local event = remotes:FindFirstChild("MultiplierUpdated")
            if event then
                event:FireAllClients(AdminConfig.GetCurrentMultipliers())
            end
        end
    end

    return true, settingKey .. " updated to " .. tostring(value)
end

-- Get all game settings
function AdminService.GetGameSettings(player)
    local allowed = checkPermission(player, AdminConfig.ActionType.MODIFY_SETTING)
    if not allowed then return {} end

    return AdminConfig.GameSettings
end

--[[ ============================================
    EVENT MANAGEMENT
============================================ ]]

-- Create a new event
function AdminService.CreateEvent(player, eventConfig)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.CREATE_EVENT)
    if not allowed then return false, err end

    -- Validate event config
    if not eventConfig.Id or not eventConfig.Name then
        return false, "Event must have Id and Name"
    end

    -- Generate event from template
    local newEvent = {}
    for key, value in pairs(AdminConfig.ScheduledEventTemplate) do
        newEvent[key] = eventConfig[key] or value
    end

    newEvent.EventId = eventConfig.Id
    newEvent.Name = eventConfig.Name
    newEvent.Description = eventConfig.Description or ""
    newEvent.StartTime = eventConfig.StartTime or os.time()
    newEvent.EndTime = eventConfig.EndTime or (os.time() + 86400) -- Default 24 hours
    newEvent.IsActive = true

    -- Set multipliers
    newEvent.CoinMultiplier = eventConfig.CoinMultiplier or 1.0
    newEvent.ExpMultiplier = eventConfig.ExpMultiplier or 1.0
    newEvent.GrowthMultiplier = eventConfig.GrowthMultiplier or 1.0
    newEvent.DropRateBonus = eventConfig.DropRateBonus or 0

    -- Add exclusive items
    newEvent.ExclusiveItems = eventConfig.ExclusiveItems or {}
    newEvent.Objectives = eventConfig.Objectives or {}
    newEvent.Rewards = eventConfig.Rewards or {}

    table.insert(AdminConfig.ActiveEvents, newEvent)

    AdminService.LogAction(player.UserId, AdminConfig.ActionType.CREATE_EVENT, {
        EventId = newEvent.EventId,
        Name = newEvent.Name,
        StartTime = newEvent.StartTime,
        EndTime = newEvent.EndTime,
    })

    AdminService.SaveActiveEvents()

    -- Notify all players
    local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        local event = remotes:FindFirstChild("EventStarted")
        if event then
            event:FireAllClients(newEvent)
        end
    end

    return true, "Event created: " .. newEvent.Name
end

-- End an event
function AdminService.EndEvent(player, eventId)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.END_EVENT)
    if not allowed then return false, err end

    for i, event in ipairs(AdminConfig.ActiveEvents) do
        if event.EventId == eventId then
            event.IsActive = false
            event.EndTime = os.time()

            AdminService.LogAction(player.UserId, AdminConfig.ActionType.END_EVENT, {
                EventId = eventId,
            })

            AdminService.SaveActiveEvents()

            -- Notify all players
            local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
            if remotes then
                local remoteEvent = remotes:FindFirstChild("EventEnded")
                if remoteEvent then
                    remoteEvent:FireAllClients(eventId)
                end
            end

            return true, "Event ended: " .. eventId
        end
    end

    return false, "Event not found: " .. eventId
end

-- Get all active events
function AdminService.GetActiveEvents(player)
    return AdminConfig.GetActiveEvents()
end

-- Get all events (including inactive)
function AdminService.GetAllEvents(player)
    local allowed = checkPermission(player, AdminConfig.ActionType.CREATE_EVENT)
    if not allowed then return {} end

    return AdminConfig.ActiveEvents
end

--[[ ============================================
    CUSTOM CONTENT MANAGEMENT
============================================ ]]

-- Add a custom plant
function AdminService.AddCustomPlant(player, plantConfig)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.ADD_PLANT)
    if not allowed then return false, err end

    -- Validate plant config
    if not plantConfig.Id or not plantConfig.Name then
        return false, "Plant must have Id and Name"
    end

    -- Check if ID already exists
    if PlantData.GetPlant(plantConfig.Id) or AdminConfig.CustomPlants[plantConfig.Id] then
        return false, "Plant ID already exists"
    end

    -- Create plant entry
    local newPlant = {
        Id = plantConfig.Id,
        Name = plantConfig.Name,
        Description = plantConfig.Description or "",
        Category = plantConfig.Category or Constants.PlantCategory.BASIC,
        Rarity = plantConfig.Rarity or Constants.Rarity.COMMON,
        GrowthTime = plantConfig.GrowthTime or 60,
        SeedCost = plantConfig.SeedCost or 10,
        HarvestValue = plantConfig.HarvestValue or 25,
        HarvestAmount = plantConfig.HarvestAmount or { Min = 1, Max = 3 },
        LevelRequired = plantConfig.LevelRequired or 1,
        IsCustom = true,
        CreatedBy = player.UserId,
        CreatedAt = os.time(),
    }

    AdminConfig.CustomPlants[plantConfig.Id] = newPlant

    AdminService.LogAction(player.UserId, AdminConfig.ActionType.ADD_PLANT, {
        PlantId = plantConfig.Id,
        Name = plantConfig.Name,
    })

    AdminService.SaveAdminData()

    return true, "Custom plant added: " .. newPlant.Name
end

-- Remove a custom plant
function AdminService.RemoveCustomPlant(player, plantId)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.ADD_PLANT)
    if not allowed then return false, err end

    if not AdminConfig.CustomPlants[plantId] then
        return false, "Custom plant not found"
    end

    AdminConfig.CustomPlants[plantId] = nil

    AdminService.LogAction(player.UserId, AdminConfig.ActionType.ADD_PLANT, {
        PlantId = plantId,
        Action = "Removed",
    })

    AdminService.SaveAdminData()

    return true, "Custom plant removed: " .. plantId
end

-- Add custom equipment
function AdminService.AddCustomEquipment(player, equipmentConfig)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.ADD_EQUIPMENT)
    if not allowed then return false, err end

    if not equipmentConfig.Id or not equipmentConfig.Name then
        return false, "Equipment must have Id and Name"
    end

    if EquipmentData.GetEquipment(equipmentConfig.Id) or AdminConfig.CustomEquipment[equipmentConfig.Id] then
        return false, "Equipment ID already exists"
    end

    local newEquipment = {
        Id = equipmentConfig.Id,
        Name = equipmentConfig.Name,
        Description = equipmentConfig.Description or "",
        Category = equipmentConfig.Category or Constants.EquipmentCategory.HAND_TOOL,
        Rarity = equipmentConfig.Rarity or Constants.Rarity.COMMON,
        Price = equipmentConfig.Price or 100,
        LevelRequired = equipmentConfig.LevelRequired or 1,
        SpeedBonus = equipmentConfig.SpeedBonus or 0,
        YieldBonus = equipmentConfig.YieldBonus or 0,
        IsCustom = true,
        CreatedBy = player.UserId,
        CreatedAt = os.time(),
    }

    AdminConfig.CustomEquipment[equipmentConfig.Id] = newEquipment

    AdminService.LogAction(player.UserId, AdminConfig.ActionType.ADD_EQUIPMENT, {
        EquipmentId = equipmentConfig.Id,
        Name = equipmentConfig.Name,
    })

    AdminService.SaveAdminData()

    return true, "Custom equipment added: " .. newEquipment.Name
end

--[[ ============================================
    ITEM BANNING
============================================ ]]

-- Ban an item
function AdminService.BanItem(player, itemId)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.BAN_ITEM)
    if not allowed then return false, err end

    AdminConfig.BannedItems[itemId] = true

    AdminService.LogAction(player.UserId, AdminConfig.ActionType.BAN_ITEM, {
        ItemId = itemId,
        Action = "Banned",
    })

    AdminService.SaveAdminData()

    return true, "Item banned: " .. itemId
end

-- Unban an item
function AdminService.UnbanItem(player, itemId)
    local allowed, err = checkPermission(player, AdminConfig.ActionType.BAN_ITEM)
    if not allowed then return false, err end

    AdminConfig.BannedItems[itemId] = nil

    AdminService.LogAction(player.UserId, AdminConfig.ActionType.BAN_ITEM, {
        ItemId = itemId,
        Action = "Unbanned",
    })

    AdminService.SaveAdminData()

    return true, "Item unbanned: " .. itemId
end

--[[ ============================================
    PLAYER MANAGEMENT
============================================ ]]

-- Give item to player
function AdminService.GiveItem(adminPlayer, targetPlayer, itemType, itemId, quantity)
    local allowed, err = checkPermission(adminPlayer, AdminConfig.ActionType.GIVE_ITEM)
    if not allowed then return false, err end

    quantity = quantity or 1

    local success = DataService.AddToInventory(targetPlayer, itemType, itemId, quantity)
    if not success then
        return false, "Failed to give item"
    end

    AdminService.LogAction(adminPlayer.UserId, AdminConfig.ActionType.GIVE_ITEM, {
        TargetPlayer = targetPlayer.UserId,
        ItemType = itemType,
        ItemId = itemId,
        Quantity = quantity,
    })

    -- Notify target player
    local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        local event = remotes:FindFirstChild(Constants.Remotes.SHOW_NOTIFICATION)
        if event then
            event:FireClient(targetPlayer, "Gift!", "An admin gave you " .. quantity .. "x " .. itemId, "success")
        end
    end

    return true, "Gave " .. quantity .. "x " .. itemId .. " to " .. targetPlayer.Name
end

-- Give currency to player
function AdminService.GiveCurrency(adminPlayer, targetPlayer, currencyType, amount)
    local allowed, err = checkPermission(adminPlayer, AdminConfig.ActionType.GIVE_CURRENCY)
    if not allowed then return false, err end

    local success = DataService.AddCurrency(targetPlayer, currencyType, amount)
    if not success then
        return false, "Failed to give currency"
    end

    AdminService.LogAction(adminPlayer.UserId, AdminConfig.ActionType.GIVE_CURRENCY, {
        TargetPlayer = targetPlayer.UserId,
        CurrencyType = currencyType,
        Amount = amount,
    })

    return true, "Gave " .. amount .. " " .. currencyType .. " to " .. targetPlayer.Name
end

-- Kick player
function AdminService.KickPlayer(adminPlayer, targetPlayer, reason)
    local allowed, err = checkPermission(adminPlayer, AdminConfig.ActionType.KICK_PLAYER)
    if not allowed then return false, err end

    AdminService.LogAction(adminPlayer.UserId, AdminConfig.ActionType.KICK_PLAYER, {
        TargetPlayer = targetPlayer.UserId,
        Reason = reason,
    })

    targetPlayer:Kick(reason or "Kicked by admin")

    return true, "Kicked " .. targetPlayer.Name
end

-- Reset player data
function AdminService.ResetPlayerData(adminPlayer, targetUserId)
    local allowed, err = checkPermission(adminPlayer, AdminConfig.ActionType.RESET_PLAYER)
    if not allowed then return false, err end

    AdminService.LogAction(adminPlayer.UserId, AdminConfig.ActionType.RESET_PLAYER, {
        TargetPlayer = targetUserId,
    })

    -- Reset data in DataStore
    pcall(function()
        local store = DataStoreService:GetDataStore("GrowAFarm_PlayerData_v1")
        store:RemoveAsync("Player_" .. targetUserId)
    end)

    -- Kick if online
    local targetPlayer = Players:GetPlayerByUserId(targetUserId)
    if targetPlayer then
        targetPlayer:Kick("Your data has been reset by an admin. Please rejoin.")
    end

    return true, "Player data reset for UserId: " .. targetUserId
end

--[[ ============================================
    ADMIN PANEL DATA
============================================ ]]

-- Get admin panel data (for UI)
function AdminService.GetAdminPanelData(player)
    if not AdminConfig.IsAdmin(player.UserId) then
        return nil
    end

    return {
        PermissionLevel = AdminConfig.GetPermissionLevel(player.UserId),
        GameSettings = AdminConfig.GameSettings,
        PriceOverrides = AdminConfig.PriceOverrides,
        ActiveEvents = AdminConfig.ActiveEvents,
        BannedItems = AdminConfig.BannedItems,
        CustomPlants = AdminConfig.CustomPlants,
        CustomEquipment = AdminConfig.CustomEquipment,
        CurrentMultipliers = AdminConfig.GetCurrentMultipliers(),
        RecentLogs = {unpack(ActionLog, 1, 50)}, -- Last 50 entries
        OnlinePlayers = #Players:GetPlayers(),
    }
end

-- Check if player is admin
function AdminService.IsAdmin(player)
    return AdminConfig.IsAdmin(player.UserId)
end

return AdminService
