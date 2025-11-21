--[[
    PlantData.lua
    Contains all plant/crop definitions for Grow A Farm
]]

local Constants = require(script.Parent.Parent.Constants)

local PlantData = {}

-- Helper function to create plant entries
local function createPlant(config)
    return {
        Id = config.Id,
        Name = config.Name,
        Description = config.Description or "",
        Category = config.Category,
        Rarity = config.Rarity or Constants.Rarity.COMMON,

        -- Growth Settings
        GrowthTime = config.GrowthTime, -- in seconds
        GrowthStages = config.GrowthStages or 4,
        WaterRequired = config.WaterRequired ~= false, -- default true
        WaterInterval = config.WaterInterval or 60, -- seconds between watering

        -- Economics
        SeedCost = config.SeedCost,
        SeedCurrency = config.SeedCurrency or Constants.Currency.COINS,
        HarvestValue = config.HarvestValue,
        HarvestAmount = config.HarvestAmount or { Min = 1, Max = 3 },

        -- Requirements
        LevelRequired = config.LevelRequired or 1,
        SeasonRequired = config.SeasonRequired, -- nil means all seasons

        -- Visual
        Icon = config.Icon or "rbxassetid://0",
        ModelId = config.ModelId or "",
        Color = config.Color or Color3.fromRGB(34, 139, 34),

        -- Special Properties
        IsEventItem = config.IsEventItem or false,
        EventId = config.EventId,
        ExpirationDate = config.ExpirationDate,

        -- Bonuses
        ExpReward = config.ExpReward or math.floor(config.HarvestValue / 10),
    }
end

--[[ ============================================
    BASIC CROPS (Beginner Friendly)
============================================ ]]

PlantData.Wheat = createPlant({
    Id = "wheat",
    Name = "Wheat",
    Description = "A staple crop that's easy to grow. Perfect for beginners!",
    Category = Constants.PlantCategory.BASIC,
    Rarity = Constants.Rarity.COMMON,
    GrowthTime = 30,
    SeedCost = 5,
    HarvestValue = 15,
    HarvestAmount = { Min = 2, Max = 4 },
    LevelRequired = 1,
    Color = Color3.fromRGB(218, 165, 32),
})

PlantData.Corn = createPlant({
    Id = "corn",
    Name = "Corn",
    Description = "Tall stalks that produce golden ears of corn.",
    Category = Constants.PlantCategory.BASIC,
    Rarity = Constants.Rarity.COMMON,
    GrowthTime = 45,
    SeedCost = 8,
    HarvestValue = 22,
    HarvestAmount = { Min = 1, Max = 3 },
    LevelRequired = 1,
    Color = Color3.fromRGB(255, 215, 0),
})

PlantData.Carrot = createPlant({
    Id = "carrot",
    Name = "Carrot",
    Description = "Orange root vegetables that grow underground.",
    Category = Constants.PlantCategory.BASIC,
    Rarity = Constants.Rarity.COMMON,
    GrowthTime = 40,
    SeedCost = 6,
    HarvestValue = 18,
    HarvestAmount = { Min = 2, Max = 5 },
    LevelRequired = 2,
    Color = Color3.fromRGB(255, 140, 0),
})

PlantData.Potato = createPlant({
    Id = "potato",
    Name = "Potato",
    Description = "Hearty tubers that thrive in most conditions.",
    Category = Constants.PlantCategory.BASIC,
    Rarity = Constants.Rarity.COMMON,
    GrowthTime = 50,
    SeedCost = 7,
    HarvestValue = 20,
    HarvestAmount = { Min = 3, Max = 6 },
    LevelRequired = 2,
    Color = Color3.fromRGB(139, 119, 101),
})

PlantData.Cabbage = createPlant({
    Id = "cabbage",
    Name = "Cabbage",
    Description = "Leafy green vegetable great for salads.",
    Category = Constants.PlantCategory.BASIC,
    Rarity = Constants.Rarity.COMMON,
    GrowthTime = 60,
    SeedCost = 10,
    HarvestValue = 25,
    HarvestAmount = { Min = 1, Max = 2 },
    LevelRequired = 3,
    Color = Color3.fromRGB(144, 238, 144),
})

--[[ ============================================
    INTERMEDIATE CROPS
============================================ ]]

PlantData.Tomato = createPlant({
    Id = "tomato",
    Name = "Tomato",
    Description = "Juicy red fruits that are actually vegetables... or are they?",
    Category = Constants.PlantCategory.INTERMEDIATE,
    Rarity = Constants.Rarity.UNCOMMON,
    GrowthTime = 120,
    SeedCost = 25,
    HarvestValue = 50,
    HarvestAmount = { Min = 3, Max = 6 },
    LevelRequired = 5,
    Color = Color3.fromRGB(255, 99, 71),
})

PlantData.Pepper = createPlant({
    Id = "pepper",
    Name = "Bell Pepper",
    Description = "Colorful peppers that add crunch to any dish.",
    Category = Constants.PlantCategory.INTERMEDIATE,
    Rarity = Constants.Rarity.UNCOMMON,
    GrowthTime = 150,
    SeedCost = 30,
    HarvestValue = 60,
    HarvestAmount = { Min = 2, Max = 4 },
    LevelRequired = 6,
    Color = Color3.fromRGB(255, 0, 0),
})

PlantData.Onion = createPlant({
    Id = "onion",
    Name = "Onion",
    Description = "A pungent bulb that makes you cry... tears of joy!",
    Category = Constants.PlantCategory.INTERMEDIATE,
    Rarity = Constants.Rarity.UNCOMMON,
    GrowthTime = 180,
    SeedCost = 35,
    HarvestValue = 70,
    HarvestAmount = { Min = 2, Max = 5 },
    LevelRequired = 7,
    Color = Color3.fromRGB(238, 232, 170),
})

PlantData.Lettuce = createPlant({
    Id = "lettuce",
    Name = "Lettuce",
    Description = "Crispy leafy greens perfect for sandwiches.",
    Category = Constants.PlantCategory.INTERMEDIATE,
    Rarity = Constants.Rarity.UNCOMMON,
    GrowthTime = 100,
    SeedCost = 20,
    HarvestValue = 45,
    HarvestAmount = { Min = 1, Max = 3 },
    LevelRequired = 5,
    Color = Color3.fromRGB(124, 252, 0),
})

PlantData.Cucumber = createPlant({
    Id = "cucumber",
    Name = "Cucumber",
    Description = "Cool and refreshing, great for pickles!",
    Category = Constants.PlantCategory.INTERMEDIATE,
    Rarity = Constants.Rarity.UNCOMMON,
    GrowthTime = 140,
    SeedCost = 28,
    HarvestValue = 55,
    HarvestAmount = { Min = 2, Max = 4 },
    LevelRequired = 6,
    Color = Color3.fromRGB(34, 139, 34),
})

PlantData.Eggplant = createPlant({
    Id = "eggplant",
    Name = "Eggplant",
    Description = "Purple beauty with a meaty texture.",
    Category = Constants.PlantCategory.INTERMEDIATE,
    Rarity = Constants.Rarity.UNCOMMON,
    GrowthTime = 200,
    SeedCost = 40,
    HarvestValue = 75,
    HarvestAmount = { Min = 1, Max = 3 },
    LevelRequired = 8,
    Color = Color3.fromRGB(75, 0, 130),
})

--[[ ============================================
    ADVANCED CROPS
============================================ ]]

PlantData.Strawberry = createPlant({
    Id = "strawberry",
    Name = "Strawberry",
    Description = "Sweet red berries loved by everyone!",
    Category = Constants.PlantCategory.ADVANCED,
    Rarity = Constants.Rarity.RARE,
    GrowthTime = 300,
    SeedCost = 100,
    HarvestValue = 180,
    HarvestAmount = { Min = 4, Max = 8 },
    LevelRequired = 10,
    Color = Color3.fromRGB(255, 0, 64),
})

PlantData.Watermelon = createPlant({
    Id = "watermelon",
    Name = "Watermelon",
    Description = "Massive melons perfect for summer days!",
    Category = Constants.PlantCategory.ADVANCED,
    Rarity = Constants.Rarity.RARE,
    GrowthTime = 420,
    SeedCost = 150,
    HarvestValue = 280,
    HarvestAmount = { Min = 1, Max = 2 },
    LevelRequired = 12,
    Color = Color3.fromRGB(0, 128, 0),
})

PlantData.Pumpkin = createPlant({
    Id = "pumpkin",
    Name = "Pumpkin",
    Description = "Orange gourds great for pies and decorations!",
    Category = Constants.PlantCategory.ADVANCED,
    Rarity = Constants.Rarity.RARE,
    GrowthTime = 480,
    SeedCost = 175,
    HarvestValue = 320,
    HarvestAmount = { Min = 1, Max = 2 },
    LevelRequired = 14,
    SeasonRequired = Constants.Season.FALL,
    Color = Color3.fromRGB(255, 117, 24),
})

PlantData.Blueberry = createPlant({
    Id = "blueberry",
    Name = "Blueberry",
    Description = "Tiny but packed with flavor and antioxidants!",
    Category = Constants.PlantCategory.ADVANCED,
    Rarity = Constants.Rarity.RARE,
    GrowthTime = 360,
    SeedCost = 125,
    HarvestValue = 220,
    HarvestAmount = { Min = 6, Max = 12 },
    LevelRequired = 11,
    Color = Color3.fromRGB(0, 0, 139),
})

PlantData.Sunflower = createPlant({
    Id = "sunflower",
    Name = "Sunflower",
    Description = "Tall flowers that follow the sun and produce valuable seeds!",
    Category = Constants.PlantCategory.ADVANCED,
    Rarity = Constants.Rarity.RARE,
    GrowthTime = 400,
    SeedCost = 140,
    HarvestValue = 260,
    HarvestAmount = { Min = 1, Max = 1 },
    LevelRequired = 13,
    SeasonRequired = Constants.Season.SUMMER,
    Color = Color3.fromRGB(255, 215, 0),
})

--[[ ============================================
    PREMIUM CROPS
============================================ ]]

PlantData.GoldenWheat = createPlant({
    Id = "golden_wheat",
    Name = "Golden Wheat",
    Description = "Rare wheat variety with a golden shimmer. Highly valuable!",
    Category = Constants.PlantCategory.PREMIUM,
    Rarity = Constants.Rarity.EPIC,
    GrowthTime = 900,
    SeedCost = 500,
    HarvestValue = 1200,
    HarvestAmount = { Min = 2, Max = 4 },
    LevelRequired = 20,
    Color = Color3.fromRGB(255, 223, 0),
})

PlantData.CrystalCorn = createPlant({
    Id = "crystal_corn",
    Name = "Crystal Corn",
    Description = "Mystical corn with translucent kernels that sparkle!",
    Category = Constants.PlantCategory.PREMIUM,
    Rarity = Constants.Rarity.EPIC,
    GrowthTime = 1080,
    SeedCost = 650,
    HarvestValue = 1500,
    HarvestAmount = { Min = 1, Max = 3 },
    LevelRequired = 22,
    Color = Color3.fromRGB(173, 216, 230),
})

PlantData.RainbowCarrot = createPlant({
    Id = "rainbow_carrot",
    Name = "Rainbow Carrot",
    Description = "A magical carrot that shimmers with all colors of the rainbow!",
    Category = Constants.PlantCategory.PREMIUM,
    Rarity = Constants.Rarity.EPIC,
    GrowthTime = 1200,
    SeedCost = 750,
    HarvestValue = 1800,
    HarvestAmount = { Min = 2, Max = 4 },
    LevelRequired = 25,
    Color = Color3.fromRGB(255, 0, 255),
})

PlantData.StarPotato = createPlant({
    Id = "star_potato",
    Name = "Star Potato",
    Description = "Potatoes shaped like stars, fallen from the night sky!",
    Category = Constants.PlantCategory.PREMIUM,
    Rarity = Constants.Rarity.EPIC,
    GrowthTime = 1500,
    SeedCost = 900,
    HarvestValue = 2200,
    HarvestAmount = { Min = 2, Max = 5 },
    LevelRequired = 28,
    Color = Color3.fromRGB(255, 255, 224),
})

PlantData.DragonFruit = createPlant({
    Id = "dragon_fruit",
    Name = "Dragon Fruit",
    Description = "Exotic fruit said to be blessed by ancient dragons!",
    Category = Constants.PlantCategory.PREMIUM,
    Rarity = Constants.Rarity.EPIC,
    GrowthTime = 1800,
    SeedCost = 1200,
    HarvestValue = 2800,
    HarvestAmount = { Min = 1, Max = 2 },
    LevelRequired = 30,
    Color = Color3.fromRGB(255, 20, 147),
})

--[[ ============================================
    LEGENDARY CROPS
============================================ ]]

PlantData.MoneyTree = createPlant({
    Id = "money_tree",
    Name = "Money Tree",
    Description = "A legendary tree that grows actual coins! The farmer's dream!",
    Category = Constants.PlantCategory.LEGENDARY,
    Rarity = Constants.Rarity.LEGENDARY,
    GrowthTime = 3600, -- 1 hour
    SeedCost = 5000,
    HarvestValue = 15000,
    HarvestAmount = { Min = 1, Max = 1 },
    LevelRequired = 40,
    WaterInterval = 300,
    Color = Color3.fromRGB(0, 255, 0),
})

PlantData.DiamondMelon = createPlant({
    Id = "diamond_melon",
    Name = "Diamond Melon",
    Description = "A crystalline melon harder than diamond but sweeter than honey!",
    Category = Constants.PlantCategory.LEGENDARY,
    Rarity = Constants.Rarity.LEGENDARY,
    GrowthTime = 5400, -- 1.5 hours
    SeedCost = 8000,
    HarvestValue = 22000,
    HarvestAmount = { Min = 1, Max = 1 },
    LevelRequired = 45,
    Color = Color3.fromRGB(185, 242, 255),
})

PlantData.CosmicCrop = createPlant({
    Id = "cosmic_crop",
    Name = "Cosmic Crop",
    Description = "Seeds from another galaxy! Contains the power of stars!",
    Category = Constants.PlantCategory.LEGENDARY,
    Rarity = Constants.Rarity.LEGENDARY,
    GrowthTime = 7200, -- 2 hours
    SeedCost = 12000,
    HarvestValue = 35000,
    HarvestAmount = { Min = 1, Max = 1 },
    LevelRequired = 50,
    Color = Color3.fromRGB(138, 43, 226),
})

PlantData.PhoenixPepper = createPlant({
    Id = "phoenix_pepper",
    Name = "Phoenix Pepper",
    Description = "The hottest pepper in existence! Said to contain phoenix flames!",
    Category = Constants.PlantCategory.LEGENDARY,
    Rarity = Constants.Rarity.LEGENDARY,
    GrowthTime = 4800, -- 80 minutes
    SeedCost = 6500,
    HarvestValue = 18000,
    HarvestAmount = { Min = 1, Max = 2 },
    LevelRequired = 42,
    Color = Color3.fromRGB(255, 69, 0),
})

PlantData.VoidBerry = createPlant({
    Id = "void_berry",
    Name = "Void Berry",
    Description = "Berries that grow in complete darkness, absorbing all light!",
    Category = Constants.PlantCategory.LEGENDARY,
    Rarity = Constants.Rarity.MYTHIC,
    GrowthTime = 10800, -- 3 hours
    SeedCost = 25000,
    SeedCurrency = Constants.Currency.GEMS,
    HarvestValue = 100000,
    HarvestAmount = { Min = 1, Max = 1 },
    LevelRequired = 60,
    Color = Color3.fromRGB(25, 25, 25),
})

--[[ ============================================
    HELPER FUNCTIONS
============================================ ]]

-- Get plant by ID
function PlantData.GetPlant(plantId)
    for _, plant in pairs(PlantData) do
        if type(plant) == "table" and plant.Id == plantId then
            return plant
        end
    end
    return nil
end

-- Get all plants in a category
function PlantData.GetPlantsByCategory(category)
    local plants = {}
    for _, plant in pairs(PlantData) do
        if type(plant) == "table" and plant.Category == category then
            table.insert(plants, plant)
        end
    end
    return plants
end

-- Get all plants available at a certain level
function PlantData.GetPlantsForLevel(level)
    local plants = {}
    for _, plant in pairs(PlantData) do
        if type(plant) == "table" and plant.LevelRequired and plant.LevelRequired <= level then
            table.insert(plants, plant)
        end
    end
    return plants
end

-- Get all plant IDs
function PlantData.GetAllPlantIds()
    local ids = {}
    for _, plant in pairs(PlantData) do
        if type(plant) == "table" and plant.Id then
            table.insert(ids, plant.Id)
        end
    end
    return ids
end

return PlantData
