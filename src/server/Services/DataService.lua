--[[
    DataService.lua
    Handles all player data persistence using DataStoreService
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local AdminConfig = require(game.ReplicatedStorage.Shared.Data.AdminConfig)

local DataService = {}
DataService.__index = DataService

-- DataStore Configuration
local DATA_STORE_NAME = "GrowAFarm_PlayerData_v1"
local SESSION_LOCK_STORE = "GrowAFarm_SessionLock_v1"
local AUTOSAVE_INTERVAL = AdminConfig.GameSettings.AutoSaveInterval

-- Data Template for new players
local DEFAULT_PLAYER_DATA = {
    -- Version for migrations
    DataVersion = 1,

    -- Currency
    Coins = AdminConfig.GameSettings.StartingCoins,
    Gems = AdminConfig.GameSettings.StartingGems,

    -- Level & Experience
    Level = 1,
    Experience = 0,

    -- Inventory
    Inventory = {
        Seeds = {},      -- { [seedId] = quantity }
        Crops = {},      -- { [cropId] = quantity }
        Equipment = {},  -- { [equipmentId] = { Owned = true, Equipped = false, Durability = number } }
    },

    -- Farm State
    Farm = {
        Plots = {},      -- { [plotId] = { State, PlantId, PlantedAt, WateredAt, GrowthStage } }
        UnlockedPlots = 6, -- Starting plots
        Storage = {},    -- { [storageId] = { Level = 1, Items = {} } }
    },

    -- Equipment State
    EquippedItems = {
        Tool = nil,
        Vehicle = nil,
        Attachments = {},
    },

    -- Statistics
    Stats = {
        CropsPlanted = 0,
        CropsHarvested = 0,
        CoinsEarned = 0,
        CoinsSpent = 0,
        EquipmentPurchased = 0,
        EventsCompleted = 0,
        PlayTime = 0,
        PlotsUnlocked = 6,
        JoinDate = 0,
        LastLogin = 0,
    },

    -- Event Progress
    EventProgress = {
        -- [eventId] = { Objectives = {}, Points = 0, RewardsClaimed = {} }
    },

    -- Achievements
    Achievements = {
        -- [achievementId] = { Unlocked = false, Progress = 0, UnlockedAt = 0 }
    },

    -- Settings
    Settings = {
        MusicEnabled = true,
        SfxEnabled = true,
        NotificationsEnabled = true,
        AutoHarvestEnabled = true,
    },
}

-- In-memory cache
local PlayerDataCache = {}
local SessionLocked = {}
local SaveQueue = {}

-- Private DataStore references
local PlayerDataStore
local SessionLockStore

-- Initialize DataStores
function DataService.Initialize()
    if RunService:IsStudio() then
        -- Use mock data in Studio if DataStore access fails
        pcall(function()
            PlayerDataStore = DataStoreService:GetDataStore(DATA_STORE_NAME)
            SessionLockStore = DataStoreService:GetDataStore(SESSION_LOCK_STORE)
        end)
    else
        PlayerDataStore = DataStoreService:GetDataStore(DATA_STORE_NAME)
        SessionLockStore = DataStoreService:GetDataStore(SESSION_LOCK_STORE)
    end

    -- Setup auto-save loop
    task.spawn(function()
        while true do
            task.wait(AUTOSAVE_INTERVAL)
            DataService.AutoSaveAll()
        end
    end)

    -- Setup player connections
    Players.PlayerAdded:Connect(function(player)
        DataService.LoadPlayerData(player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        DataService.SavePlayerData(player)
        DataService.ReleaseSessionLock(player)
        PlayerDataCache[player.UserId] = nil
    end)

    -- Handle server shutdown
    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do
            DataService.SavePlayerData(player)
            DataService.ReleaseSessionLock(player)
        end
    end)

    print("[DataService] Initialized")
end

-- Deep copy a table
local function deepCopy(original)
    local copy = {}
    for key, value in pairs(original) do
        if type(value) == "table" then
            copy[key] = deepCopy(value)
        else
            copy[key] = value
        end
    end
    return copy
end

-- Merge default data with saved data (handles new fields)
local function mergeWithDefaults(savedData, defaults)
    local merged = deepCopy(defaults)

    for key, value in pairs(savedData or {}) do
        if type(value) == "table" and type(merged[key]) == "table" then
            merged[key] = mergeWithDefaults(value, merged[key])
        else
            merged[key] = value
        end
    end

    return merged
end

-- Acquire session lock to prevent data corruption from multiple servers
function DataService.AcquireSessionLock(player)
    if not SessionLockStore then return true end

    local key = "Lock_" .. player.UserId
    local success, result = pcall(function()
        return SessionLockStore:UpdateAsync(key, function(oldValue)
            local currentTime = os.time()
            if oldValue == nil or currentTime - oldValue > 300 then -- 5 minute timeout
                return currentTime
            end
            return nil -- Don't update, session is locked
        end)
    end)

    if success and result then
        SessionLocked[player.UserId] = true
        return true
    end

    return false
end

-- Release session lock
function DataService.ReleaseSessionLock(player)
    if not SessionLockStore then return end

    local key = "Lock_" .. player.UserId
    pcall(function()
        SessionLockStore:RemoveAsync(key)
    end)
    SessionLocked[player.UserId] = nil
end

-- Load player data
function DataService.LoadPlayerData(player)
    local userId = player.UserId
    local data = nil

    -- Try to acquire session lock
    local lockAcquired = DataService.AcquireSessionLock(player)
    if not lockAcquired then
        player:Kick("Your data is being used on another server. Please try again in a few minutes.")
        return nil
    end

    -- Attempt to load data
    local success, result = pcall(function()
        if PlayerDataStore then
            return PlayerDataStore:GetAsync("Player_" .. userId)
        end
        return nil
    end)

    if success then
        if result then
            -- Merge with defaults to handle new fields
            data = mergeWithDefaults(result, DEFAULT_PLAYER_DATA)
            print("[DataService] Loaded data for", player.Name)
        else
            -- New player
            data = deepCopy(DEFAULT_PLAYER_DATA)
            data.Stats.JoinDate = os.time()
            print("[DataService] Created new data for", player.Name)
        end
    else
        warn("[DataService] Failed to load data for", player.Name, ":", result)
        -- Use default data but mark as not saveable
        data = deepCopy(DEFAULT_PLAYER_DATA)
        data._loadFailed = true
    end

    -- Update last login
    data.Stats.LastLogin = os.time()

    -- Cache the data
    PlayerDataCache[userId] = data

    -- Fire event for other systems
    local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        local event = remotes:FindFirstChild(Constants.Remotes.PLAYER_DATA_LOADED)
        if event then
            event:FireClient(player, data)
        end
    end

    return data
end

-- Save player data
function DataService.SavePlayerData(player)
    local userId = player.UserId
    local data = PlayerDataCache[userId]

    if not data then
        warn("[DataService] No data to save for", player.Name)
        return false
    end

    if data._loadFailed then
        warn("[DataService] Skipping save for", player.Name, "due to previous load failure")
        return false
    end

    -- Remove internal flags before saving
    local saveData = deepCopy(data)
    saveData._loadFailed = nil

    local success, result = pcall(function()
        if PlayerDataStore then
            PlayerDataStore:SetAsync("Player_" .. userId, saveData)
        end
    end)

    if success then
        print("[DataService] Saved data for", player.Name)
        return true
    else
        warn("[DataService] Failed to save data for", player.Name, ":", result)
        return false
    end
end

-- Auto-save all players
function DataService.AutoSaveAll()
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(function()
            DataService.SavePlayerData(player)
        end)
    end
end

-- Get player data from cache
function DataService.GetPlayerData(player)
    return PlayerDataCache[player.UserId]
end

-- Update player data
function DataService.UpdatePlayerData(player, path, value)
    local data = PlayerDataCache[player.UserId]
    if not data then return false end

    -- Navigate to the correct location using path
    local pathParts = string.split(path, ".")
    local current = data

    for i = 1, #pathParts - 1 do
        current = current[pathParts[i]]
        if not current then return false end
    end

    current[pathParts[#pathParts]] = value
    return true
end

-- Increment a stat
function DataService.IncrementStat(player, statName, amount)
    local data = DataService.GetPlayerData(player)
    if not data or not data.Stats[statName] then return false end

    data.Stats[statName] = data.Stats[statName] + (amount or 1)
    return true
end

-- Add currency
function DataService.AddCurrency(player, currencyType, amount)
    local data = DataService.GetPlayerData(player)
    if not data then return false end

    local maxAmount = currencyType == Constants.Currency.COINS
        and AdminConfig.GameSettings.MaxCoins
        or AdminConfig.GameSettings.MaxGems

    if currencyType == Constants.Currency.COINS then
        data.Coins = math.min(data.Coins + amount, maxAmount)
        if amount > 0 then
            data.Stats.CoinsEarned = data.Stats.CoinsEarned + amount
        end
    elseif currencyType == Constants.Currency.GEMS then
        data.Gems = math.min(data.Gems + amount, maxAmount)
    end

    -- Notify client
    local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        local event = remotes:FindFirstChild(Constants.Remotes.UPDATE_CURRENCY)
        if event then
            event:FireClient(player, currencyType, data.Coins, data.Gems)
        end
    end

    return true
end

-- Remove currency
function DataService.RemoveCurrency(player, currencyType, amount)
    local data = DataService.GetPlayerData(player)
    if not data then return false end

    if currencyType == Constants.Currency.COINS then
        if data.Coins < amount then return false end
        data.Coins = data.Coins - amount
        data.Stats.CoinsSpent = data.Stats.CoinsSpent + amount
    elseif currencyType == Constants.Currency.GEMS then
        if data.Gems < amount then return false end
        data.Gems = data.Gems - amount
    end

    -- Notify client
    local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        local event = remotes:FindFirstChild(Constants.Remotes.UPDATE_CURRENCY)
        if event then
            event:FireClient(player, currencyType, data.Coins, data.Gems)
        end
    end

    return true
end

-- Check if player has enough currency
function DataService.HasCurrency(player, currencyType, amount)
    local data = DataService.GetPlayerData(player)
    if not data then return false end

    if currencyType == Constants.Currency.COINS then
        return data.Coins >= amount
    elseif currencyType == Constants.Currency.GEMS then
        return data.Gems >= amount
    end

    return false
end

-- Add item to inventory
function DataService.AddToInventory(player, category, itemId, quantity)
    local data = DataService.GetPlayerData(player)
    if not data then return false end

    quantity = quantity or 1

    if not data.Inventory[category] then
        data.Inventory[category] = {}
    end

    data.Inventory[category][itemId] = (data.Inventory[category][itemId] or 0) + quantity
    return true
end

-- Remove item from inventory
function DataService.RemoveFromInventory(player, category, itemId, quantity)
    local data = DataService.GetPlayerData(player)
    if not data then return false end

    quantity = quantity or 1

    if not data.Inventory[category] or not data.Inventory[category][itemId] then
        return false
    end

    if data.Inventory[category][itemId] < quantity then
        return false
    end

    data.Inventory[category][itemId] = data.Inventory[category][itemId] - quantity

    if data.Inventory[category][itemId] <= 0 then
        data.Inventory[category][itemId] = nil
    end

    return true
end

-- Check if player has item
function DataService.HasItem(player, category, itemId, quantity)
    local data = DataService.GetPlayerData(player)
    if not data then return false end

    quantity = quantity or 1

    if not data.Inventory[category] or not data.Inventory[category][itemId] then
        return false
    end

    return data.Inventory[category][itemId] >= quantity
end

-- Get inventory count
function DataService.GetInventoryCount(player, category, itemId)
    local data = DataService.GetPlayerData(player)
    if not data then return 0 end

    if not data.Inventory[category] then return 0 end

    return data.Inventory[category][itemId] or 0
end

-- Add experience and handle level ups
function DataService.AddExperience(player, amount)
    local data = DataService.GetPlayerData(player)
    if not data then return false end

    data.Experience = data.Experience + amount

    -- Check for level up
    local expForNextLevel = DataService.GetExpForLevel(data.Level + 1)
    while data.Experience >= expForNextLevel do
        data.Experience = data.Experience - expForNextLevel
        data.Level = data.Level + 1
        expForNextLevel = DataService.GetExpForLevel(data.Level + 1)

        -- Notify player of level up
        local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
        if remotes then
            local event = remotes:FindFirstChild(Constants.Remotes.SHOW_NOTIFICATION)
            if event then
                event:FireClient(player, "Level Up!", "You are now level " .. data.Level .. "!", "success")
            end
        end
    end

    return true
end

-- Calculate experience required for a level
function DataService.GetExpForLevel(level)
    return math.floor(100 * (level ^ 1.5))
end

return DataService
