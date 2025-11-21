--[[
    AdminConfig.lua
    Configuration for admin controls and permissions in Grow A Farm

    This module defines what admins can control and the structure for
    dynamically adjustable game settings.
]]

local Constants = require(script.Parent.Parent.Constants)

local AdminConfig = {}

-- Admin Permission Levels
AdminConfig.PermissionLevel = {
    NONE = 0,
    MODERATOR = 1,    -- Can mute/kick players, view reports
    ADMIN = 2,        -- Can modify prices, spawn items
    SUPER_ADMIN = 3,  -- Can create events, modify game systems
    OWNER = 4,        -- Full access to everything
}

-- List of Admin User IDs (configure these in your game)
AdminConfig.Admins = {
    -- Format: [UserId] = PermissionLevel
    -- Example: [12345678] = AdminConfig.PermissionLevel.OWNER,
}

-- Dynamically adjustable game settings
AdminConfig.GameSettings = {
    -- Global Multipliers (can be changed by admins)
    GlobalCoinMultiplier = 1.0,
    GlobalExpMultiplier = 1.0,
    GlobalGrowthMultiplier = 1.0,
    GlobalDropRateMultiplier = 1.0,
    GlobalYieldMultiplier = 1.0,

    -- Economy Settings
    MaxCoins = 999999999,
    MaxGems = 9999999,
    StartingCoins = 100,
    StartingGems = 5,

    -- Farming Settings
    MaxPlotsPerPlayer = 100,
    MaxStorageBuildings = 20,
    PlotUnlockBaseCost = 100,
    PlotUnlockCostMultiplier = 1.5,

    -- Time Settings
    AutoSaveInterval = 60, -- seconds
    PlantWitherTime = 300, -- seconds after mature
    WaterDuration = 120, -- seconds

    -- Feature Toggles
    TradingEnabled = true,
    EventsEnabled = true,
    PvPEnabled = false,
    VisitingEnabled = true,
}

-- Price Override Structure (admins can override any item price)
AdminConfig.PriceOverrides = {
    -- Format: [itemId] = { BuyPrice = number, SellPrice = number, Currency = string }
    -- Example: ["wheat"] = { BuyPrice = 10, SellPrice = 20 }
}

-- Active Events Configuration (managed by admins)
AdminConfig.ActiveEvents = {
    -- Format: { EventId = string, StartTime = number, EndTime = number, CustomSettings = {} }
}

-- Custom Plants Added by Admins
AdminConfig.CustomPlants = {
    -- Admins can add new plants dynamically
    -- Format matches PlantData structure
}

-- Custom Equipment Added by Admins
AdminConfig.CustomEquipment = {
    -- Admins can add new equipment dynamically
}

-- Banned Items (items that cannot be used/traded)
AdminConfig.BannedItems = {
    -- Format: [itemId] = true
}

-- Scheduled Events Template
AdminConfig.ScheduledEventTemplate = {
    EventId = "",
    Name = "",
    Description = "",
    StartTime = 0, -- Unix timestamp
    EndTime = 0, -- Unix timestamp
    IsActive = false,

    -- Multipliers during event
    CoinMultiplier = 1.0,
    ExpMultiplier = 1.0,
    GrowthMultiplier = 1.0,
    DropRateBonus = 0,

    -- Special settings
    ExclusiveItems = {},
    Objectives = {},
    Rewards = {},
}

-- Admin Action Types (for logging)
AdminConfig.ActionType = {
    MODIFY_PRICE = "ModifyPrice",
    CREATE_EVENT = "CreateEvent",
    END_EVENT = "EndEvent",
    ADD_PLANT = "AddPlant",
    ADD_EQUIPMENT = "AddEquipment",
    BAN_ITEM = "BanItem",
    GIVE_ITEM = "GiveItem",
    GIVE_CURRENCY = "GiveCurrency",
    MODIFY_SETTING = "ModifySetting",
    KICK_PLAYER = "KickPlayer",
    BAN_PLAYER = "BanPlayer",
    RESET_PLAYER = "ResetPlayer",
}

--[[ ============================================
    ADMIN FUNCTIONS
============================================ ]]

-- Check if a user has admin permissions
function AdminConfig.GetPermissionLevel(userId)
    return AdminConfig.Admins[userId] or AdminConfig.PermissionLevel.NONE
end

function AdminConfig.IsAdmin(userId)
    return AdminConfig.GetPermissionLevel(userId) >= AdminConfig.PermissionLevel.ADMIN
end

function AdminConfig.IsModerator(userId)
    return AdminConfig.GetPermissionLevel(userId) >= AdminConfig.PermissionLevel.MODERATOR
end

function AdminConfig.IsOwner(userId)
    return AdminConfig.GetPermissionLevel(userId) >= AdminConfig.PermissionLevel.OWNER
end

-- Check if user can perform a specific action
function AdminConfig.CanPerformAction(userId, actionType)
    local level = AdminConfig.GetPermissionLevel(userId)

    local requiredLevels = {
        [AdminConfig.ActionType.MODIFY_PRICE] = AdminConfig.PermissionLevel.ADMIN,
        [AdminConfig.ActionType.CREATE_EVENT] = AdminConfig.PermissionLevel.SUPER_ADMIN,
        [AdminConfig.ActionType.END_EVENT] = AdminConfig.PermissionLevel.SUPER_ADMIN,
        [AdminConfig.ActionType.ADD_PLANT] = AdminConfig.PermissionLevel.SUPER_ADMIN,
        [AdminConfig.ActionType.ADD_EQUIPMENT] = AdminConfig.PermissionLevel.SUPER_ADMIN,
        [AdminConfig.ActionType.BAN_ITEM] = AdminConfig.PermissionLevel.ADMIN,
        [AdminConfig.ActionType.GIVE_ITEM] = AdminConfig.PermissionLevel.ADMIN,
        [AdminConfig.ActionType.GIVE_CURRENCY] = AdminConfig.PermissionLevel.ADMIN,
        [AdminConfig.ActionType.MODIFY_SETTING] = AdminConfig.PermissionLevel.SUPER_ADMIN,
        [AdminConfig.ActionType.KICK_PLAYER] = AdminConfig.PermissionLevel.MODERATOR,
        [AdminConfig.ActionType.BAN_PLAYER] = AdminConfig.PermissionLevel.ADMIN,
        [AdminConfig.ActionType.RESET_PLAYER] = AdminConfig.PermissionLevel.OWNER,
    }

    return level >= (requiredLevels[actionType] or AdminConfig.PermissionLevel.OWNER)
end

-- Get effective price for an item (checks overrides first)
function AdminConfig.GetEffectivePrice(itemId, priceType)
    local override = AdminConfig.PriceOverrides[itemId]
    if override then
        if priceType == "buy" then
            return override.BuyPrice, override.Currency or Constants.Currency.COINS
        elseif priceType == "sell" then
            return override.SellPrice, override.Currency or Constants.Currency.COINS
        end
    end
    return nil -- No override, use default
end

-- Get all active events
function AdminConfig.GetActiveEvents()
    local activeEvents = {}
    local currentTime = os.time()

    for _, eventConfig in ipairs(AdminConfig.ActiveEvents) do
        if eventConfig.IsActive and currentTime >= eventConfig.StartTime and currentTime <= eventConfig.EndTime then
            table.insert(activeEvents, eventConfig)
        end
    end

    return activeEvents
end

-- Calculate current multipliers (base + all active events)
function AdminConfig.GetCurrentMultipliers()
    local multipliers = {
        Coins = AdminConfig.GameSettings.GlobalCoinMultiplier,
        Exp = AdminConfig.GameSettings.GlobalExpMultiplier,
        Growth = AdminConfig.GameSettings.GlobalGrowthMultiplier,
        DropRate = AdminConfig.GameSettings.GlobalDropRateMultiplier,
        Yield = AdminConfig.GameSettings.GlobalYieldMultiplier,
    }

    -- Stack multipliers from active events
    for _, event in ipairs(AdminConfig.GetActiveEvents()) do
        multipliers.Coins = multipliers.Coins * (event.CoinMultiplier or 1)
        multipliers.Exp = multipliers.Exp * (event.ExpMultiplier or 1)
        multipliers.Growth = multipliers.Growth * (event.GrowthMultiplier or 1)
        multipliers.DropRate = multipliers.DropRate + (event.DropRateBonus or 0)
    end

    return multipliers
end

return AdminConfig
