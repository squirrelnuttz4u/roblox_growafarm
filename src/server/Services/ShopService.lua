--[[
    ShopService.lua
    Handles all shop transactions: buying seeds, equipment, and selling crops
]]

local Players = game:GetService("Players")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local PlantData = require(game.ReplicatedStorage.Shared.Data.PlantData)
local EquipmentData = require(game.ReplicatedStorage.Shared.Data.EquipmentData)
local StorageData = require(game.ReplicatedStorage.Shared.Data.StorageData)
local AdminConfig = require(game.ReplicatedStorage.Shared.Data.AdminConfig)

local ShopService = {}
ShopService.__index = ShopService

-- Dependencies
local DataService

-- Shop Categories
ShopService.ShopCategory = {
    SEEDS = "Seeds",
    EQUIPMENT = "Equipment",
    STORAGE = "Storage",
    UPGRADES = "Upgrades",
    SPECIAL = "Special",
}

-- Initialize the service
function ShopService.Initialize(dataService)
    DataService = dataService
    print("[ShopService] Initialized")
end

-- Get effective price for an item (handles admin overrides)
local function getEffectivePrice(itemId, itemData, priceType)
    -- Check for admin price override first
    local overridePrice, overrideCurrency = AdminConfig.GetEffectivePrice(itemId, priceType)
    if overridePrice then
        return overridePrice, overrideCurrency
    end

    -- Use default price
    if priceType == "buy" then
        return itemData.SeedCost or itemData.Price, itemData.SeedCurrency or itemData.Currency or Constants.Currency.COINS
    else
        return itemData.SellPrice or math.floor((itemData.HarvestValue or itemData.Price or 0) * 0.5), Constants.Currency.COINS
    end
end

-- Buy seeds
function ShopService.BuySeeds(player, plantId, quantity)
    quantity = quantity or 1

    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    -- Get plant info
    local plantInfo = PlantData.GetPlant(plantId)
    if not plantInfo then
        return false, "Invalid plant type"
    end

    -- Check level requirement
    if data.Level < plantInfo.LevelRequired then
        return false, "Level " .. plantInfo.LevelRequired .. " required"
    end

    -- Check if item is banned
    if AdminConfig.BannedItems[plantId] then
        return false, "This item is currently unavailable"
    end

    -- Calculate price
    local price, currency = getEffectivePrice(plantId, plantInfo, "buy")
    local totalCost = price * quantity

    -- Check if player can afford
    if not DataService.HasCurrency(player, currency, totalCost) then
        return false, "Not enough " .. currency .. ". Need " .. totalCost
    end

    -- Process purchase
    DataService.RemoveCurrency(player, currency, totalCost)
    DataService.AddToInventory(player, "Seeds", plantId, quantity)

    return true, {
        ItemName = plantInfo.Name,
        Quantity = quantity,
        TotalCost = totalCost,
        Currency = currency,
    }
end

-- Buy equipment
function ShopService.BuyEquipment(player, equipmentId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    -- Get equipment info
    local equipmentInfo = EquipmentData.GetEquipment(equipmentId)
    if not equipmentInfo then
        return false, "Invalid equipment"
    end

    -- Check level requirement
    if data.Level < equipmentInfo.LevelRequired then
        return false, "Level " .. equipmentInfo.LevelRequired .. " required"
    end

    -- Check if already owned (for non-consumables)
    if data.Inventory.Equipment[equipmentId] and data.Inventory.Equipment[equipmentId].Owned then
        return false, "You already own this equipment"
    end

    -- Check if item is banned
    if AdminConfig.BannedItems[equipmentId] then
        return false, "This item is currently unavailable"
    end

    -- Calculate price
    local price, currency = getEffectivePrice(equipmentId, equipmentInfo, "buy")

    -- Check if player can afford
    if not DataService.HasCurrency(player, currency, price) then
        return false, "Not enough " .. currency .. ". Need " .. price
    end

    -- Process purchase
    DataService.RemoveCurrency(player, currency, price)

    -- Add to inventory
    data.Inventory.Equipment[equipmentId] = {
        Owned = true,
        Equipped = false,
        Durability = equipmentInfo.Durability,
        PurchasedAt = os.time(),
    }

    DataService.IncrementStat(player, "EquipmentPurchased", 1)

    return true, {
        ItemName = equipmentInfo.Name,
        Price = price,
        Currency = currency,
    }
end

-- Buy storage building
function ShopService.BuyStorage(player, storageId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    -- Get storage info
    local storageInfo = StorageData.GetStorage(storageId)
    if not storageInfo then
        return false, "Invalid storage type"
    end

    -- Check level requirement
    if data.Level < storageInfo.LevelRequired then
        return false, "Level " .. storageInfo.LevelRequired .. " required"
    end

    -- Count existing storage buildings
    local storageCount = 0
    for _ in pairs(data.Farm.Storage) do
        storageCount = storageCount + 1
    end

    if storageCount >= AdminConfig.GameSettings.MaxStorageBuildings then
        return false, "Maximum storage buildings reached"
    end

    -- Calculate price
    local price, currency = getEffectivePrice(storageId, storageInfo, "buy")

    -- Check if player can afford
    if not DataService.HasCurrency(player, currency, price) then
        return false, "Not enough " .. currency .. ". Need " .. price
    end

    -- Process purchase
    DataService.RemoveCurrency(player, currency, price)

    -- Add storage building
    local buildingId = storageId .. "_" .. (storageCount + 1)
    data.Farm.Storage[buildingId] = {
        Type = storageId,
        Level = 1,
        Items = {},
        Capacity = storageInfo.BaseCapacity,
        PurchasedAt = os.time(),
    }

    return true, {
        BuildingId = buildingId,
        ItemName = storageInfo.Name,
        Price = price,
        Currency = currency,
        Capacity = storageInfo.BaseCapacity,
    }
end

-- Upgrade storage building
function ShopService.UpgradeStorage(player, buildingId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    local building = data.Farm.Storage[buildingId]
    if not building then
        return false, "Storage building not found"
    end

    local storageInfo = StorageData.GetStorage(building.Type)
    if not storageInfo then
        return false, "Invalid storage type"
    end

    -- Check max level
    if building.Level >= storageInfo.MaxUpgradeLevel then
        return false, "Storage is already at max level"
    end

    -- Calculate upgrade cost
    local upgradeCost = StorageData.CalculateUpgradeCost(building.Type, building.Level)

    -- Check if player can afford
    if not DataService.HasCurrency(player, Constants.Currency.COINS, upgradeCost) then
        return false, "Not enough coins. Need " .. upgradeCost
    end

    -- Process upgrade
    DataService.RemoveCurrency(player, Constants.Currency.COINS, upgradeCost)

    building.Level = building.Level + 1
    building.Capacity = StorageData.CalculateTotalCapacity(building.Type, building.Level)

    return true, {
        BuildingId = buildingId,
        NewLevel = building.Level,
        NewCapacity = building.Capacity,
        Cost = upgradeCost,
    }
end

-- Sell crops (directly for coins)
function ShopService.SellCrops(player, cropId, quantity)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    -- Get crop info
    local plantInfo = PlantData.GetPlant(cropId)
    if not plantInfo then
        return false, "Invalid crop type"
    end

    -- Check if player has the crops
    local owned = DataService.GetInventoryCount(player, "Crops", cropId)
    if owned < quantity then
        return false, "You don't have enough of this crop"
    end

    -- Calculate sell value
    local multipliers = AdminConfig.GetCurrentMultipliers()
    local basePrice = plantInfo.HarvestValue

    -- Check for price override
    local overridePrice = AdminConfig.GetEffectivePrice(cropId, "sell")
    if overridePrice then
        basePrice = overridePrice
    end

    local totalValue = math.floor(basePrice * quantity * multipliers.Coins)

    -- Process sale
    DataService.RemoveFromInventory(player, "Crops", cropId, quantity)
    DataService.AddCurrency(player, Constants.Currency.COINS, totalValue)

    return true, {
        CropName = plantInfo.Name,
        Quantity = quantity,
        TotalValue = totalValue,
    }
end

-- Sell from storage (with potential bonuses)
function ShopService.SellFromStorage(player, buildingId, cropId, quantity)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    local building = data.Farm.Storage[buildingId]
    if not building then
        return false, "Storage building not found"
    end

    -- Check if crop is in storage
    local storedAmount = building.Items[cropId] or 0
    if storedAmount < quantity then
        return false, "Not enough crops in this storage"
    end

    -- Get storage info for bonus
    local storageInfo = StorageData.GetStorage(building.Type)
    local valueBonus = storageInfo and storageInfo.ValueBonus or 0

    -- Get crop info
    local plantInfo = PlantData.GetPlant(cropId)
    if not plantInfo then
        return false, "Invalid crop type"
    end

    -- Calculate sell value with storage bonus
    local multipliers = AdminConfig.GetCurrentMultipliers()
    local basePrice = plantInfo.HarvestValue
    local bonusMultiplier = 1 + (valueBonus / 100)
    local totalValue = math.floor(basePrice * quantity * multipliers.Coins * bonusMultiplier)

    -- Process sale
    building.Items[cropId] = storedAmount - quantity
    if building.Items[cropId] <= 0 then
        building.Items[cropId] = nil
    end

    DataService.AddCurrency(player, Constants.Currency.COINS, totalValue)

    return true, {
        CropName = plantInfo.Name,
        Quantity = quantity,
        TotalValue = totalValue,
        BonusApplied = valueBonus,
    }
end

-- Store crops in a storage building
function ShopService.StoreCrops(player, buildingId, cropId, quantity)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    local building = data.Farm.Storage[buildingId]
    if not building then
        return false, "Storage building not found"
    end

    -- Check capacity
    local currentStored = 0
    for _, amount in pairs(building.Items) do
        currentStored = currentStored + amount
    end

    if currentStored + quantity > building.Capacity then
        return false, "Not enough storage space"
    end

    -- Check if player has the crops
    local owned = DataService.GetInventoryCount(player, "Crops", cropId)
    if owned < quantity then
        return false, "You don't have enough of this crop"
    end

    -- Transfer crops
    DataService.RemoveFromInventory(player, "Crops", cropId, quantity)
    building.Items[cropId] = (building.Items[cropId] or 0) + quantity

    return true, {
        Stored = quantity,
        RemainingCapacity = building.Capacity - currentStored - quantity,
    }
end

-- Get shop inventory for a category
function ShopService.GetShopInventory(player, category)
    local data = DataService.GetPlayerData(player)
    local playerLevel = data and data.Level or 1
    local inventory = {}

    if category == ShopService.ShopCategory.SEEDS then
        local plants = PlantData.GetPlantsForLevel(playerLevel)
        for _, plant in ipairs(plants) do
            if not AdminConfig.BannedItems[plant.Id] then
                local price, currency = getEffectivePrice(plant.Id, plant, "buy")
                table.insert(inventory, {
                    Id = plant.Id,
                    Name = plant.Name,
                    Description = plant.Description,
                    Price = price,
                    Currency = currency,
                    LevelRequired = plant.LevelRequired,
                    Category = plant.Category,
                    Rarity = plant.Rarity,
                    GrowthTime = plant.GrowthTime,
                    HarvestValue = plant.HarvestValue,
                })
            end
        end
    elseif category == ShopService.ShopCategory.EQUIPMENT then
        local equipment = EquipmentData.GetEquipmentForLevel(playerLevel)
        for _, item in ipairs(equipment) do
            if not AdminConfig.BannedItems[item.Id] then
                local price, currency = getEffectivePrice(item.Id, item, "buy")
                local owned = data and data.Inventory.Equipment[item.Id] and data.Inventory.Equipment[item.Id].Owned
                table.insert(inventory, {
                    Id = item.Id,
                    Name = item.Name,
                    Description = item.Description,
                    Price = price,
                    Currency = currency,
                    LevelRequired = item.LevelRequired,
                    Category = item.Category,
                    Rarity = item.Rarity,
                    Owned = owned,
                    Stats = {
                        SpeedBonus = item.SpeedBonus,
                        YieldBonus = item.YieldBonus,
                        RangeBonus = item.RangeBonus,
                    },
                })
            end
        end
    elseif category == ShopService.ShopCategory.STORAGE then
        local storage = StorageData.GetStorageForLevel(playerLevel)
        for _, item in ipairs(storage) do
            if not AdminConfig.BannedItems[item.Id] then
                local price, currency = getEffectivePrice(item.Id, item, "buy")
                table.insert(inventory, {
                    Id = item.Id,
                    Name = item.Name,
                    Description = item.Description,
                    Price = price,
                    Currency = currency,
                    LevelRequired = item.LevelRequired,
                    Category = item.Category,
                    Rarity = item.Rarity,
                    BaseCapacity = item.BaseCapacity,
                    StorageTypes = item.StorageTypes,
                })
            end
        end
    end

    return inventory
end

return ShopService
