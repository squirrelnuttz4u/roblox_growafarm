--[[
    Constants.lua
    Global constants for Grow A Farm
]]

local Constants = {}

-- Currency Types
Constants.Currency = {
    COINS = "Coins",
    GEMS = "Gems",
}

-- Plant Categories
Constants.PlantCategory = {
    BASIC = "Basic",
    INTERMEDIATE = "Intermediate",
    ADVANCED = "Advanced",
    PREMIUM = "Premium",
    LEGENDARY = "Legendary",
    EVENT = "Event",
}

-- Equipment Categories
Constants.EquipmentCategory = {
    HAND_TOOL = "HandTool",
    POWER_TOOL = "PowerTool",
    VEHICLE = "Vehicle",
    UPGRADE = "Upgrade",
    COSMETIC = "Cosmetic",
}

-- Plant Growth States
Constants.GrowthState = {
    SEED = "Seed",
    SPROUT = "Sprout",
    GROWING = "Growing",
    MATURE = "Mature",
    HARVESTABLE = "Harvestable",
    WITHERED = "Withered",
}

-- Plot States
Constants.PlotState = {
    EMPTY = "Empty",
    TILLED = "Tilled",
    PLANTED = "Planted",
    WATERED = "Watered",
}

-- Rarity Levels
Constants.Rarity = {
    COMMON = { Name = "Common", Color = Color3.fromRGB(255, 255, 255), Multiplier = 1.0 },
    UNCOMMON = { Name = "Uncommon", Color = Color3.fromRGB(30, 255, 30), Multiplier = 1.25 },
    RARE = { Name = "Rare", Color = Color3.fromRGB(30, 144, 255), Multiplier = 1.5 },
    EPIC = { Name = "Epic", Color = Color3.fromRGB(163, 53, 238), Multiplier = 2.0 },
    LEGENDARY = { Name = "Legendary", Color = Color3.fromRGB(255, 215, 0), Multiplier = 3.0 },
    MYTHIC = { Name = "Mythic", Color = Color3.fromRGB(255, 0, 128), Multiplier = 5.0 },
}

-- Season Types
Constants.Season = {
    SPRING = "Spring",
    SUMMER = "Summer",
    FALL = "Fall",
    WINTER = "Winter",
}

-- Weather Types
Constants.Weather = {
    SUNNY = { Name = "Sunny", GrowthMultiplier = 1.0, WaterDrain = 1.2 },
    CLOUDY = { Name = "Cloudy", GrowthMultiplier = 0.9, WaterDrain = 0.8 },
    RAINY = { Name = "Rainy", GrowthMultiplier = 1.1, WaterDrain = 0.0 },
    STORMY = { Name = "Stormy", GrowthMultiplier = 0.7, WaterDrain = 0.0 },
    DROUGHT = { Name = "Drought", GrowthMultiplier = 0.5, WaterDrain = 2.0 },
}

-- Game Settings
Constants.Settings = {
    MAX_PLOTS_STARTER = 6,
    MAX_PLOTS_EXPANDED = 50,
    PLOT_UNLOCK_COST_BASE = 100,
    PLOT_UNLOCK_COST_MULTIPLIER = 1.5,

    WATER_DURATION = 120, -- seconds before plant needs water again
    WITHER_TIME = 300, -- seconds after mature before withering

    AUTO_SAVE_INTERVAL = 60, -- seconds

    MAX_INVENTORY_SLOTS = 100,
    STARTING_COINS = 100,
    STARTING_GEMS = 5,
}

-- Remote Event Names
Constants.Remotes = {
    -- Player Data
    PLAYER_DATA_LOADED = "PlayerDataLoaded",
    UPDATE_CURRENCY = "UpdateCurrency",

    -- Farming
    PLANT_SEED = "PlantSeed",
    WATER_PLANT = "WaterPlant",
    HARVEST_PLANT = "HarvestPlant",
    TILL_PLOT = "TillPlot",

    -- Shop
    PURCHASE_ITEM = "PurchaseItem",
    SELL_ITEM = "SellItem",

    -- Equipment
    EQUIP_ITEM = "EquipItem",
    UNEQUIP_ITEM = "UnequipItem",
    USE_EQUIPMENT = "UseEquipment",

    -- Inventory
    UPDATE_INVENTORY = "UpdateInventory",

    -- Events
    CLAIM_EVENT_REWARD = "ClaimEventReward",
    UPDATE_EVENT_PROGRESS = "UpdateEventProgress",

    -- Notifications
    SHOW_NOTIFICATION = "ShowNotification",
}

-- Achievement Categories
Constants.AchievementCategory = {
    FARMING = "Farming",
    COLLECTION = "Collection",
    WEALTH = "Wealth",
    SOCIAL = "Social",
    EVENTS = "Events",
}

-- Stat Types for tracking
Constants.StatType = {
    CROPS_PLANTED = "CropsPlanted",
    CROPS_HARVESTED = "CropsHarvested",
    COINS_EARNED = "CoinsEarned",
    COINS_SPENT = "CoinsSpent",
    EQUIPMENT_PURCHASED = "EquipmentPurchased",
    EVENTS_COMPLETED = "EventsCompleted",
    PLAY_TIME = "PlayTime",
    PLOTS_UNLOCKED = "PlotsUnlocked",
}

return Constants
