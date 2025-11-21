--[[
    StorageData.lua
    Contains all storage buildings (barns, silos, warehouses) for Grow A Farm
]]

local Constants = require(script.Parent.Parent.Constants)

local StorageData = {}

-- Storage Categories
StorageData.StorageCategory = {
    BARN = "Barn",
    SILO = "Silo",
    WAREHOUSE = "Warehouse",
    SPECIAL = "Special",
}

-- Helper function to create storage entries
local function createStorage(config)
    return {
        Id = config.Id,
        Name = config.Name,
        Description = config.Description or "",
        Category = config.Category,
        Rarity = config.Rarity or Constants.Rarity.COMMON,

        -- Economics
        Price = config.Price,
        Currency = config.Currency or Constants.Currency.COINS,
        SellPrice = config.SellPrice or math.floor((config.Price or 0) * 0.4),

        -- Requirements
        LevelRequired = config.LevelRequired or 1,

        -- Capacity
        BaseCapacity = config.BaseCapacity, -- How many items it can store
        MaxUpgradeLevel = config.MaxUpgradeLevel or 5,
        CapacityPerUpgrade = config.CapacityPerUpgrade or 50,
        UpgradeCostBase = config.UpgradeCostBase or math.floor(config.Price * 0.2),
        UpgradeCostMultiplier = config.UpgradeCostMultiplier or 1.5,

        -- Storage Properties
        StorageTypes = config.StorageTypes or {"crops"}, -- What can be stored
        PreservationBonus = config.PreservationBonus or 0, -- % longer before items spoil
        ValueBonus = config.ValueBonus or 0, -- % bonus to sell value when sold from here
        AutoSell = config.AutoSell or false, -- Can automatically sell stored items

        -- Visual
        Icon = config.Icon or "rbxassetid://0",
        ModelId = config.ModelId or "",
        Size = config.Size or { X = 4, Y = 4, Z = 4 }, -- Building size in studs

        -- Special
        IsEventItem = config.IsEventItem or false,
        EventId = config.EventId,
    }
end

--[[ ============================================
    BARNS - General Storage
============================================ ]]

StorageData.SmallBarn = createStorage({
    Id = "small_barn",
    Name = "Small Barn",
    Description = "A cozy little barn for storing your first harvests!",
    Category = StorageData.StorageCategory.BARN,
    Rarity = Constants.Rarity.COMMON,
    Price = 500,
    LevelRequired = 1,
    BaseCapacity = 100,
    CapacityPerUpgrade = 25,
    StorageTypes = {"crops", "seeds"},
    Size = { X = 6, Y = 5, Z = 6 },
})

StorageData.MediumBarn = createStorage({
    Id = "medium_barn",
    Name = "Medium Barn",
    Description = "A proper barn with room for plenty of produce!",
    Category = StorageData.StorageCategory.BARN,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 2500,
    LevelRequired = 8,
    BaseCapacity = 300,
    CapacityPerUpgrade = 75,
    StorageTypes = {"crops", "seeds", "equipment"},
    PreservationBonus = 10,
    Size = { X = 10, Y = 7, Z = 10 },
})

StorageData.LargeBarn = createStorage({
    Id = "large_barn",
    Name = "Large Barn",
    Description = "A spacious barn that can hold massive harvests!",
    Category = StorageData.StorageCategory.BARN,
    Rarity = Constants.Rarity.RARE,
    Price = 10000,
    LevelRequired = 18,
    BaseCapacity = 750,
    CapacityPerUpgrade = 150,
    StorageTypes = {"crops", "seeds", "equipment"},
    PreservationBonus = 20,
    Size = { X = 16, Y = 10, Z = 16 },
})

StorageData.GrandBarn = createStorage({
    Id = "grand_barn",
    Name = "Grand Barn",
    Description = "A magnificent barn fit for a farming empire!",
    Category = StorageData.StorageCategory.BARN,
    Rarity = Constants.Rarity.EPIC,
    Price = 50000,
    LevelRequired = 30,
    BaseCapacity = 2000,
    CapacityPerUpgrade = 400,
    StorageTypes = {"crops", "seeds", "equipment"},
    PreservationBonus = 35,
    ValueBonus = 5,
    Size = { X = 24, Y = 14, Z = 24 },
})

StorageData.UltimateBarn = createStorage({
    Id = "ultimate_barn",
    Name = "Ultimate Mega Barn",
    Description = "The pinnacle of agricultural storage! Holds everything!",
    Category = StorageData.StorageCategory.BARN,
    Rarity = Constants.Rarity.LEGENDARY,
    Price = 250000,
    LevelRequired = 45,
    BaseCapacity = 5000,
    CapacityPerUpgrade = 1000,
    StorageTypes = {"crops", "seeds", "equipment", "special"},
    PreservationBonus = 50,
    ValueBonus = 15,
    Size = { X = 32, Y = 18, Z = 32 },
})

--[[ ============================================
    SILOS - Bulk Grain Storage
============================================ ]]

StorageData.SmallSilo = createStorage({
    Id = "small_silo",
    Name = "Small Silo",
    Description = "Perfect for storing grains and wheat!",
    Category = StorageData.StorageCategory.SILO,
    Rarity = Constants.Rarity.COMMON,
    Price = 750,
    LevelRequired = 5,
    BaseCapacity = 200,
    CapacityPerUpgrade = 50,
    StorageTypes = {"grains"},
    PreservationBonus = 25,
    Size = { X = 4, Y = 10, Z = 4 },
})

StorageData.MediumSilo = createStorage({
    Id = "medium_silo",
    Name = "Medium Silo",
    Description = "A sturdy silo for serious grain storage!",
    Category = StorageData.StorageCategory.SILO,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 3500,
    LevelRequired = 12,
    BaseCapacity = 500,
    CapacityPerUpgrade = 125,
    StorageTypes = {"grains"},
    PreservationBonus = 40,
    Size = { X = 6, Y = 14, Z = 6 },
})

StorageData.LargeSilo = createStorage({
    Id = "large_silo",
    Name = "Large Silo",
    Description = "Industrial-grade silo for massive grain quantities!",
    Category = StorageData.StorageCategory.SILO,
    Rarity = Constants.Rarity.RARE,
    Price = 15000,
    LevelRequired = 22,
    BaseCapacity = 1500,
    CapacityPerUpgrade = 300,
    StorageTypes = {"grains"},
    PreservationBonus = 60,
    ValueBonus = 5,
    Size = { X = 8, Y = 20, Z = 8 },
})

StorageData.MegaSilo = createStorage({
    Id = "mega_silo",
    Name = "Mega Silo Complex",
    Description = "A towering silo that dominates the skyline!",
    Category = StorageData.StorageCategory.SILO,
    Rarity = Constants.Rarity.EPIC,
    Price = 75000,
    LevelRequired = 35,
    BaseCapacity = 5000,
    CapacityPerUpgrade = 1000,
    StorageTypes = {"grains"},
    PreservationBonus = 80,
    ValueBonus = 10,
    Size = { X = 12, Y = 30, Z = 12 },
})

--[[ ============================================
    WAREHOUSES - Equipment & Bulk Storage
============================================ ]]

StorageData.SmallWarehouse = createStorage({
    Id = "small_warehouse",
    Name = "Small Warehouse",
    Description = "Secure storage for equipment and valuable items!",
    Category = StorageData.StorageCategory.WAREHOUSE,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 5000,
    LevelRequired = 10,
    BaseCapacity = 150,
    CapacityPerUpgrade = 35,
    StorageTypes = {"equipment", "seeds", "special"},
    PreservationBonus = 100, -- Equipment doesn't spoil
    Size = { X = 12, Y = 6, Z = 8 },
})

StorageData.MediumWarehouse = createStorage({
    Id = "medium_warehouse",
    Name = "Medium Warehouse",
    Description = "A proper warehouse with climate control!",
    Category = StorageData.StorageCategory.WAREHOUSE,
    Rarity = Constants.Rarity.RARE,
    Price = 25000,
    LevelRequired = 20,
    BaseCapacity = 400,
    CapacityPerUpgrade = 100,
    StorageTypes = {"equipment", "seeds", "special", "crops"},
    PreservationBonus = 100,
    ValueBonus = 5,
    Size = { X = 20, Y = 8, Z = 14 },
})

StorageData.LargeWarehouse = createStorage({
    Id = "large_warehouse",
    Name = "Large Warehouse",
    Description = "Industrial warehouse with automated inventory!",
    Category = StorageData.StorageCategory.WAREHOUSE,
    Rarity = Constants.Rarity.EPIC,
    Price = 100000,
    LevelRequired = 35,
    BaseCapacity = 1000,
    CapacityPerUpgrade = 250,
    StorageTypes = {"equipment", "seeds", "special", "crops"},
    PreservationBonus = 100,
    ValueBonus = 10,
    AutoSell = true,
    Size = { X = 30, Y = 12, Z = 20 },
})

StorageData.MegaWarehouse = createStorage({
    Id = "mega_warehouse",
    Name = "Mega Distribution Center",
    Description = "The ultimate storage facility with auto-sell capabilities!",
    Category = StorageData.StorageCategory.WAREHOUSE,
    Rarity = Constants.Rarity.LEGENDARY,
    Price = 500000,
    LevelRequired = 50,
    BaseCapacity = 3000,
    CapacityPerUpgrade = 600,
    StorageTypes = {"equipment", "seeds", "special", "crops", "grains"},
    PreservationBonus = 100,
    ValueBonus = 20,
    AutoSell = true,
    Size = { X = 40, Y = 16, Z = 30 },
})

--[[ ============================================
    SPECIAL STORAGE
============================================ ]]

StorageData.ColdStorage = createStorage({
    Id = "cold_storage",
    Name = "Cold Storage Unit",
    Description = "Refrigerated storage for perishable produce!",
    Category = StorageData.StorageCategory.SPECIAL,
    Rarity = Constants.Rarity.RARE,
    Price = 35000,
    LevelRequired = 25,
    BaseCapacity = 500,
    CapacityPerUpgrade = 100,
    StorageTypes = {"crops", "perishables"},
    PreservationBonus = 200, -- Doubles preservation time
    ValueBonus = 10,
    Size = { X = 10, Y = 8, Z = 10 },
})

StorageData.VaultStorage = createStorage({
    Id = "vault_storage",
    Name = "Secure Vault",
    Description = "Maximum security storage for legendary items!",
    Category = StorageData.StorageCategory.SPECIAL,
    Rarity = Constants.Rarity.EPIC,
    Price = 150000,
    LevelRequired = 40,
    BaseCapacity = 200,
    CapacityPerUpgrade = 50,
    StorageTypes = {"special", "legendary"},
    PreservationBonus = 999, -- Essentially never spoils
    ValueBonus = 25,
    Size = { X = 8, Y = 6, Z = 8 },
})

StorageData.MagicStorehouse = createStorage({
    Id = "magic_storehouse",
    Name = "Enchanted Storehouse",
    Description = "Magical storage that enhances everything inside!",
    Category = StorageData.StorageCategory.SPECIAL,
    Rarity = Constants.Rarity.LEGENDARY,
    Price = 750000,
    Currency = Constants.Currency.COINS,
    LevelRequired = 55,
    BaseCapacity = 1000,
    CapacityPerUpgrade = 200,
    StorageTypes = {"crops", "seeds", "equipment", "special", "legendary"},
    PreservationBonus = 999,
    ValueBonus = 50,
    AutoSell = true,
    Size = { X = 15, Y = 12, Z = 15 },
})

--[[ ============================================
    HELPER FUNCTIONS
============================================ ]]

function StorageData.GetStorage(storageId)
    for _, storage in pairs(StorageData) do
        if type(storage) == "table" and storage.Id == storageId then
            return storage
        end
    end
    return nil
end

function StorageData.GetStorageByCategory(category)
    local storage = {}
    for _, item in pairs(StorageData) do
        if type(item) == "table" and item.Category == category then
            table.insert(storage, item)
        end
    end
    return storage
end

function StorageData.GetStorageForLevel(level)
    local storage = {}
    for _, item in pairs(StorageData) do
        if type(item) == "table" and item.LevelRequired and item.LevelRequired <= level then
            table.insert(storage, item)
        end
    end
    return storage
end

function StorageData.CalculateUpgradeCost(storageId, currentLevel)
    local storage = StorageData.GetStorage(storageId)
    if not storage then return 0 end

    return math.floor(storage.UpgradeCostBase * (storage.UpgradeCostMultiplier ^ currentLevel))
end

function StorageData.CalculateTotalCapacity(storageId, upgradeLevel)
    local storage = StorageData.GetStorage(storageId)
    if not storage then return 0 end

    return storage.BaseCapacity + (storage.CapacityPerUpgrade * upgradeLevel)
end

return StorageData
