--[[
    EquipmentData.lua
    Contains all equipment, tools, vehicles, and attachments for Grow A Farm
]]

local Constants = require(script.Parent.Parent.Constants)

local EquipmentData = {}

-- Helper function to create equipment entries
local function createEquipment(config)
    return {
        Id = config.Id,
        Name = config.Name,
        Description = config.Description or "",
        Category = config.Category,
        Rarity = config.Rarity or Constants.Rarity.COMMON,

        -- Economics
        Price = config.Price,
        Currency = config.Currency or Constants.Currency.COINS,
        SellPrice = config.SellPrice or math.floor((config.Price or 0) * 0.5),

        -- Requirements
        LevelRequired = config.LevelRequired or 1,

        -- Stats/Bonuses
        SpeedBonus = config.SpeedBonus or 0, -- percentage
        YieldBonus = config.YieldBonus or 0, -- percentage
        RangeBonus = config.RangeBonus or 0, -- tiles affected
        CapacityBonus = config.CapacityBonus or 0, -- storage increase
        AutoHarvest = config.AutoHarvest or false,
        AutoWater = config.AutoWater or false,
        AutoPlant = config.AutoPlant or false,

        -- Equipment-specific
        Durability = config.Durability, -- nil means infinite
        CooldownTime = config.CooldownTime or 0,
        FuelCapacity = config.FuelCapacity,
        FuelConsumption = config.FuelConsumption,

        -- Attachment slots (for vehicles)
        AttachmentSlots = config.AttachmentSlots or 0,
        AttachmentType = config.AttachmentType, -- what type of attachment this is
        CompatibleVehicles = config.CompatibleVehicles, -- what vehicles this attaches to

        -- Visual
        Icon = config.Icon or "rbxassetid://0",
        ModelId = config.ModelId or "",

        -- Special
        IsEventItem = config.IsEventItem or false,
        EventId = config.EventId,
    }
end

--[[ ============================================
    HAND TOOLS
============================================ ]]

EquipmentData.WoodenHoe = createEquipment({
    Id = "wooden_hoe",
    Name = "Wooden Hoe",
    Description = "A basic hoe for tilling soil. Every farmer starts here!",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.COMMON,
    Price = 0, -- Starter item
    LevelRequired = 1,
    SpeedBonus = 0,
})

EquipmentData.StoneHoe = createEquipment({
    Id = "stone_hoe",
    Name = "Stone Hoe",
    Description = "A sturdy stone hoe. Tills soil faster!",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.COMMON,
    Price = 100,
    LevelRequired = 3,
    SpeedBonus = 15,
})

EquipmentData.IronHoe = createEquipment({
    Id = "iron_hoe",
    Name = "Iron Hoe",
    Description = "A durable iron hoe for efficient tilling.",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 500,
    LevelRequired = 8,
    SpeedBonus = 30,
})

EquipmentData.GoldenHoe = createEquipment({
    Id = "golden_hoe",
    Name = "Golden Hoe",
    Description = "A luxurious golden hoe that tills with style!",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.RARE,
    Price = 2500,
    LevelRequired = 15,
    SpeedBonus = 50,
    YieldBonus = 5,
})

EquipmentData.DiamondHoe = createEquipment({
    Id = "diamond_hoe",
    Name = "Diamond Hoe",
    Description = "The ultimate hoe! Unmatched speed and efficiency.",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.EPIC,
    Price = 10000,
    LevelRequired = 25,
    SpeedBonus = 75,
    YieldBonus = 10,
})

-- Shovels
EquipmentData.WoodenShovel = createEquipment({
    Id = "wooden_shovel",
    Name = "Wooden Shovel",
    Description = "Basic shovel for digging plots.",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.COMMON,
    Price = 50,
    LevelRequired = 1,
    SpeedBonus = 0,
})

EquipmentData.SteelShovel = createEquipment({
    Id = "steel_shovel",
    Name = "Steel Shovel",
    Description = "Strong steel shovel for faster digging.",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 400,
    LevelRequired = 6,
    SpeedBonus = 25,
})

EquipmentData.TitaniumShovel = createEquipment({
    Id = "titanium_shovel",
    Name = "Titanium Shovel",
    Description = "Lightweight yet incredibly strong!",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.RARE,
    Price = 2000,
    LevelRequired = 18,
    SpeedBonus = 50,
})

-- Rakes
EquipmentData.BambooRake = createEquipment({
    Id = "bamboo_rake",
    Name = "Bamboo Rake",
    Description = "Simple rake for clearing debris.",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.COMMON,
    Price = 75,
    LevelRequired = 2,
    SpeedBonus = 10,
})

EquipmentData.MetalRake = createEquipment({
    Id = "metal_rake",
    Name = "Metal Rake",
    Description = "Durable metal rake for farm maintenance.",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 350,
    LevelRequired = 7,
    SpeedBonus = 30,
})

-- Watering Cans
EquipmentData.SmallWateringCan = createEquipment({
    Id = "small_watering_can",
    Name = "Small Watering Can",
    Description = "Waters one plant at a time.",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.COMMON,
    Price = 50,
    LevelRequired = 1,
    RangeBonus = 1,
    CapacityBonus = 5, -- 5 uses before refill
})

EquipmentData.MediumWateringCan = createEquipment({
    Id = "medium_watering_can",
    Name = "Medium Watering Can",
    Description = "Waters 3 plants at once!",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 300,
    LevelRequired = 5,
    RangeBonus = 3,
    CapacityBonus = 15,
})

EquipmentData.LargeWateringCan = createEquipment({
    Id = "large_watering_can",
    Name = "Large Watering Can",
    Description = "Waters 5 plants at once with a huge capacity!",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.RARE,
    Price = 1500,
    LevelRequired = 12,
    RangeBonus = 5,
    CapacityBonus = 30,
})

EquipmentData.GoldenWateringCan = createEquipment({
    Id = "golden_watering_can",
    Name = "Golden Watering Can",
    Description = "Never runs empty! Waters 7 plants and boosts growth!",
    Category = Constants.EquipmentCategory.HAND_TOOL,
    Rarity = Constants.Rarity.EPIC,
    Price = 8000,
    LevelRequired = 20,
    RangeBonus = 7,
    CapacityBonus = 999, -- Essentially infinite
    SpeedBonus = 10, -- Growth speed bonus
})

--[[ ============================================
    POWER TOOLS
============================================ ]]

EquipmentData.BasicSprinkler = createEquipment({
    Id = "basic_sprinkler",
    Name = "Basic Sprinkler",
    Description = "Automatically waters nearby plants periodically.",
    Category = Constants.EquipmentCategory.POWER_TOOL,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 1000,
    LevelRequired = 10,
    RangeBonus = 4,
    AutoWater = true,
    CooldownTime = 60, -- Waters every 60 seconds
})

EquipmentData.AdvancedSprinkler = createEquipment({
    Id = "advanced_sprinkler",
    Name = "Advanced Sprinkler",
    Description = "Covers a large area with smart watering technology!",
    Category = Constants.EquipmentCategory.POWER_TOOL,
    Rarity = Constants.Rarity.RARE,
    Price = 5000,
    LevelRequired = 18,
    RangeBonus = 8,
    AutoWater = true,
    CooldownTime = 45,
})

EquipmentData.UltimateSprinkler = createEquipment({
    Id = "ultimate_sprinkler",
    Name = "Ultimate Sprinkler",
    Description = "The best sprinkler money can buy! Covers huge areas!",
    Category = Constants.EquipmentCategory.POWER_TOOL,
    Rarity = Constants.Rarity.EPIC,
    Price = 20000,
    LevelRequired = 30,
    RangeBonus = 16,
    AutoWater = true,
    CooldownTime = 30,
    SpeedBonus = 10,
})

EquipmentData.AutoHarvesterBasic = createEquipment({
    Id = "auto_harvester_basic",
    Name = "Basic Auto-Harvester",
    Description = "Automatically harvests mature crops nearby!",
    Category = Constants.EquipmentCategory.POWER_TOOL,
    Rarity = Constants.Rarity.RARE,
    Price = 15000,
    LevelRequired = 25,
    RangeBonus = 4,
    AutoHarvest = true,
    CooldownTime = 10,
})

EquipmentData.AutoHarvesterAdvanced = createEquipment({
    Id = "auto_harvester_advanced",
    Name = "Advanced Auto-Harvester",
    Description = "Harvests and sorts crops automatically!",
    Category = Constants.EquipmentCategory.POWER_TOOL,
    Rarity = Constants.Rarity.EPIC,
    Price = 50000,
    LevelRequired = 35,
    RangeBonus = 8,
    AutoHarvest = true,
    CooldownTime = 5,
    YieldBonus = 10,
})

EquipmentData.AutoPlanter = createEquipment({
    Id = "auto_planter",
    Name = "Auto-Planter 3000",
    Description = "Automatically plants seeds in empty tilled plots!",
    Category = Constants.EquipmentCategory.POWER_TOOL,
    Rarity = Constants.Rarity.EPIC,
    Price = 35000,
    LevelRequired = 30,
    RangeBonus = 6,
    AutoPlant = true,
    CooldownTime = 15,
})

--[[ ============================================
    VEHICLES - TRACTORS
============================================ ]]

EquipmentData.BasicTractor = createEquipment({
    Id = "basic_tractor",
    Name = "Basic Tractor",
    Description = "Your first tractor! Slow but reliable.",
    Category = Constants.EquipmentCategory.VEHICLE,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 5000,
    LevelRequired = 10,
    SpeedBonus = 50,
    AttachmentSlots = 1,
    FuelCapacity = 100,
    FuelConsumption = 1,
})

EquipmentData.FarmTractor = createEquipment({
    Id = "farm_tractor",
    Name = "Farm Tractor",
    Description = "A proper farming tractor with good power!",
    Category = Constants.EquipmentCategory.VEHICLE,
    Rarity = Constants.Rarity.RARE,
    Price = 25000,
    LevelRequired = 20,
    SpeedBonus = 100,
    AttachmentSlots = 2,
    FuelCapacity = 200,
    FuelConsumption = 1.5,
})

EquipmentData.IndustrialTractor = createEquipment({
    Id = "industrial_tractor",
    Name = "Industrial Tractor",
    Description = "Heavy-duty tractor for serious farmers!",
    Category = Constants.EquipmentCategory.VEHICLE,
    Rarity = Constants.Rarity.EPIC,
    Price = 100000,
    LevelRequired = 35,
    SpeedBonus = 200,
    AttachmentSlots = 3,
    FuelCapacity = 500,
    FuelConsumption = 2,
    YieldBonus = 10,
})

EquipmentData.MegaTractor = createEquipment({
    Id = "mega_tractor",
    Name = "Mega Tractor X9000",
    Description = "The ultimate farming machine! Maximum power and efficiency!",
    Category = Constants.EquipmentCategory.VEHICLE,
    Rarity = Constants.Rarity.LEGENDARY,
    Price = 500000,
    LevelRequired = 50,
    SpeedBonus = 400,
    AttachmentSlots = 4,
    FuelCapacity = 1000,
    FuelConsumption = 2.5,
    YieldBonus = 25,
})

--[[ ============================================
    TRACTOR ATTACHMENTS
============================================ ]]

EquipmentData.PlowAttachment = createEquipment({
    Id = "plow_attachment",
    Name = "Basic Plow",
    Description = "Tills soil in a straight line. Essential for any tractor!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "plow",
    CompatibleVehicles = {"basic_tractor", "farm_tractor", "industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 2000,
    LevelRequired = 10,
    RangeBonus = 3, -- 3 tiles wide
    SpeedBonus = 100,
})

EquipmentData.WidePlowAttachment = createEquipment({
    Id = "wide_plow_attachment",
    Name = "Wide Plow",
    Description = "Tills a wide swath of soil at once!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "plow",
    CompatibleVehicles = {"farm_tractor", "industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.RARE,
    Price = 8000,
    LevelRequired = 20,
    RangeBonus = 6,
    SpeedBonus = 150,
})

EquipmentData.MegaPlowAttachment = createEquipment({
    Id = "mega_plow_attachment",
    Name = "Mega Plow",
    Description = "Industrial-grade plow for maximum coverage!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "plow",
    CompatibleVehicles = {"industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.EPIC,
    Price = 35000,
    LevelRequired = 35,
    RangeBonus = 10,
    SpeedBonus = 200,
})

EquipmentData.SeedDrillBasic = createEquipment({
    Id = "seed_drill_basic",
    Name = "Basic Seed Drill",
    Description = "Plants seeds automatically as you drive!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "seeder",
    CompatibleVehicles = {"basic_tractor", "farm_tractor", "industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 3000,
    LevelRequired = 12,
    RangeBonus = 2,
    AutoPlant = true,
    CapacityBonus = 50, -- seed capacity
})

EquipmentData.SeedDrillAdvanced = createEquipment({
    Id = "seed_drill_advanced",
    Name = "Advanced Seed Drill",
    Description = "High-capacity seeder with precise planting!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "seeder",
    CompatibleVehicles = {"farm_tractor", "industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.RARE,
    Price = 15000,
    LevelRequired = 22,
    RangeBonus = 4,
    AutoPlant = true,
    CapacityBonus = 150,
})

EquipmentData.SeedDrillPro = createEquipment({
    Id = "seed_drill_pro",
    Name = "Pro Seed Drill",
    Description = "Professional-grade seeder with massive capacity!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "seeder",
    CompatibleVehicles = {"industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.EPIC,
    Price = 45000,
    LevelRequired = 38,
    RangeBonus = 8,
    AutoPlant = true,
    CapacityBonus = 500,
})

EquipmentData.FertilizerSpreader = createEquipment({
    Id = "fertilizer_spreader",
    Name = "Fertilizer Spreader",
    Description = "Spreads fertilizer to boost crop growth!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "spreader",
    CompatibleVehicles = {"basic_tractor", "farm_tractor", "industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 4000,
    LevelRequired = 14,
    RangeBonus = 4,
    SpeedBonus = 20, -- Growth speed boost
    CapacityBonus = 100,
})

EquipmentData.FertilizerSpreaderPro = createEquipment({
    Id = "fertilizer_spreader_pro",
    Name = "Pro Fertilizer Spreader",
    Description = "Industrial spreader with premium fertilizer mix!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "spreader",
    CompatibleVehicles = {"industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.EPIC,
    Price = 25000,
    LevelRequired = 32,
    RangeBonus = 10,
    SpeedBonus = 50,
    CapacityBonus = 400,
})

EquipmentData.WaterTankAttachment = createEquipment({
    Id = "water_tank_attachment",
    Name = "Water Tank",
    Description = "Mobile irrigation system for your tractor!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "irrigation",
    CompatibleVehicles = {"basic_tractor", "farm_tractor", "industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 3500,
    LevelRequired = 11,
    RangeBonus = 3,
    AutoWater = true,
    CapacityBonus = 200,
})

EquipmentData.IrrigationSystem = createEquipment({
    Id = "irrigation_system",
    Name = "Irrigation System",
    Description = "Advanced mobile watering with spray coverage!",
    Category = Constants.EquipmentCategory.VEHICLE,
    AttachmentType = "irrigation",
    CompatibleVehicles = {"farm_tractor", "industrial_tractor", "mega_tractor"},
    Rarity = Constants.Rarity.RARE,
    Price = 18000,
    LevelRequired = 25,
    RangeBonus = 8,
    AutoWater = true,
    CapacityBonus = 600,
})

--[[ ============================================
    COMBINE HARVESTERS
============================================ ]]

EquipmentData.BasicCombine = createEquipment({
    Id = "basic_combine",
    Name = "Basic Combine",
    Description = "Entry-level combine harvester for efficient harvesting!",
    Category = Constants.EquipmentCategory.VEHICLE,
    Rarity = Constants.Rarity.RARE,
    Price = 75000,
    LevelRequired = 30,
    SpeedBonus = 150,
    RangeBonus = 4,
    AutoHarvest = true,
    FuelCapacity = 300,
    FuelConsumption = 3,
})

EquipmentData.ProCombine = createEquipment({
    Id = "pro_combine",
    Name = "Pro Combine Harvester",
    Description = "Professional harvester with sorting capabilities!",
    Category = Constants.EquipmentCategory.VEHICLE,
    Rarity = Constants.Rarity.EPIC,
    Price = 250000,
    LevelRequired = 40,
    SpeedBonus = 250,
    RangeBonus = 8,
    AutoHarvest = true,
    YieldBonus = 15,
    FuelCapacity = 500,
    FuelConsumption = 4,
})

EquipmentData.MegaCombine = createEquipment({
    Id = "mega_combine",
    Name = "Mega Combine X5000",
    Description = "The ultimate harvesting machine! Nothing escapes it!",
    Category = Constants.EquipmentCategory.VEHICLE,
    Rarity = Constants.Rarity.LEGENDARY,
    Price = 1000000,
    LevelRequired = 55,
    SpeedBonus = 500,
    RangeBonus = 16,
    AutoHarvest = true,
    YieldBonus = 35,
    FuelCapacity = 1000,
    FuelConsumption = 5,
})

--[[ ============================================
    CROP DUSTERS
============================================ ]]

EquipmentData.BasicCropDuster = createEquipment({
    Id = "basic_crop_duster",
    Name = "Crop Duster",
    Description = "Aerial fertilizer and pesticide spraying!",
    Category = Constants.EquipmentCategory.VEHICLE,
    Rarity = Constants.Rarity.EPIC,
    Price = 200000,
    LevelRequired = 35,
    SpeedBonus = 300,
    RangeBonus = 20,
    FuelCapacity = 200,
    FuelConsumption = 5,
})

EquipmentData.ProCropDuster = createEquipment({
    Id = "pro_crop_duster",
    Name = "Pro Crop Duster",
    Description = "Advanced aerial vehicle with precision spraying!",
    Category = Constants.EquipmentCategory.VEHICLE,
    Rarity = Constants.Rarity.LEGENDARY,
    Price = 750000,
    LevelRequired = 48,
    SpeedBonus = 500,
    RangeBonus = 40,
    YieldBonus = 20,
    FuelCapacity = 400,
    FuelConsumption = 6,
})

--[[ ============================================
    UPGRADES
============================================ ]]

EquipmentData.SpeedBoostI = createEquipment({
    Id = "speed_boost_1",
    Name = "Speed Boost I",
    Description = "Permanently increase all action speeds by 10%!",
    Category = Constants.EquipmentCategory.UPGRADE,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 5000,
    LevelRequired = 10,
    SpeedBonus = 10,
})

EquipmentData.SpeedBoostII = createEquipment({
    Id = "speed_boost_2",
    Name = "Speed Boost II",
    Description = "Permanently increase all action speeds by 25%!",
    Category = Constants.EquipmentCategory.UPGRADE,
    Rarity = Constants.Rarity.RARE,
    Price = 25000,
    LevelRequired = 25,
    SpeedBonus = 25,
})

EquipmentData.SpeedBoostIII = createEquipment({
    Id = "speed_boost_3",
    Name = "Speed Boost III",
    Description = "Permanently increase all action speeds by 50%!",
    Category = Constants.EquipmentCategory.UPGRADE,
    Rarity = Constants.Rarity.EPIC,
    Price = 100000,
    LevelRequired = 40,
    SpeedBonus = 50,
})

EquipmentData.YieldBoostI = createEquipment({
    Id = "yield_boost_1",
    Name = "Yield Boost I",
    Description = "Increase harvest yields by 10%!",
    Category = Constants.EquipmentCategory.UPGRADE,
    Rarity = Constants.Rarity.UNCOMMON,
    Price = 7500,
    LevelRequired = 12,
    YieldBonus = 10,
})

EquipmentData.YieldBoostII = createEquipment({
    Id = "yield_boost_2",
    Name = "Yield Boost II",
    Description = "Increase harvest yields by 25%!",
    Category = Constants.EquipmentCategory.UPGRADE,
    Rarity = Constants.Rarity.RARE,
    Price = 35000,
    LevelRequired = 28,
    YieldBonus = 25,
})

EquipmentData.YieldBoostIII = createEquipment({
    Id = "yield_boost_3",
    Name = "Yield Boost III",
    Description = "Increase harvest yields by 50%!",
    Category = Constants.EquipmentCategory.UPGRADE,
    Rarity = Constants.Rarity.EPIC,
    Price = 150000,
    LevelRequired = 45,
    YieldBonus = 50,
})

EquipmentData.LuckyCharm = createEquipment({
    Id = "lucky_charm",
    Name = "Lucky Charm",
    Description = "Increases chance of bonus drops by 15%!",
    Category = Constants.EquipmentCategory.UPGRADE,
    Rarity = Constants.Rarity.RARE,
    Price = 50000,
    LevelRequired = 20,
})

EquipmentData.GoldenTouch = createEquipment({
    Id = "golden_touch",
    Name = "Golden Touch",
    Description = "All crops sell for 20% more coins!",
    Category = Constants.EquipmentCategory.UPGRADE,
    Rarity = Constants.Rarity.EPIC,
    Price = 200000,
    LevelRequired = 35,
})

--[[ ============================================
    HELPER FUNCTIONS
============================================ ]]

function EquipmentData.GetEquipment(equipmentId)
    for _, equipment in pairs(EquipmentData) do
        if type(equipment) == "table" and equipment.Id == equipmentId then
            return equipment
        end
    end
    return nil
end

function EquipmentData.GetEquipmentByCategory(category)
    local equipment = {}
    for _, item in pairs(EquipmentData) do
        if type(item) == "table" and item.Category == category then
            table.insert(equipment, item)
        end
    end
    return equipment
end

function EquipmentData.GetAttachmentsForVehicle(vehicleId)
    local attachments = {}
    for _, item in pairs(EquipmentData) do
        if type(item) == "table" and item.CompatibleVehicles then
            for _, compatible in ipairs(item.CompatibleVehicles) do
                if compatible == vehicleId then
                    table.insert(attachments, item)
                    break
                end
            end
        end
    end
    return attachments
end

function EquipmentData.GetEquipmentForLevel(level)
    local equipment = {}
    for _, item in pairs(EquipmentData) do
        if type(item) == "table" and item.LevelRequired and item.LevelRequired <= level then
            table.insert(equipment, item)
        end
    end
    return equipment
end

return EquipmentData
