--[[
    EventsData.lua
    Contains all events, seasonal content, and limited edition items for Grow A Farm
]]

local Constants = require(script.Parent.Parent.Constants)

local EventsData = {}

-- Event Types
EventsData.EventType = {
    SEASONAL = "Seasonal",
    HOLIDAY = "Holiday",
    SPECIAL = "Special",
    COMMUNITY = "Community",
    WEEKLY = "Weekly",
}

-- Event Status
EventsData.EventStatus = {
    UPCOMING = "Upcoming",
    ACTIVE = "Active",
    ENDED = "Ended",
}

-- Helper function to create event entries
local function createEvent(config)
    return {
        Id = config.Id,
        Name = config.Name,
        Description = config.Description or "",
        EventType = config.EventType,

        -- Timing (these would be configured by admins dynamically)
        StartDate = config.StartDate, -- Unix timestamp or nil for always active
        EndDate = config.EndDate,
        Duration = config.Duration, -- Duration in seconds (for recurring events)
        IsRecurring = config.IsRecurring or false,
        RecurringSchedule = config.RecurringSchedule, -- "weekly", "monthly", "yearly"

        -- Rewards
        Rewards = config.Rewards or {},
        MilestoneRewards = config.MilestoneRewards or {},

        -- Objectives/Challenges
        Objectives = config.Objectives or {},

        -- Special Items Available During Event
        ExclusiveItems = config.ExclusiveItems or {},
        ExclusivePlants = config.ExclusivePlants or {},
        ExclusiveEquipment = config.ExclusiveEquipment or {},

        -- Bonuses During Event
        CoinMultiplier = config.CoinMultiplier or 1.0,
        ExpMultiplier = config.ExpMultiplier or 1.0,
        GrowthMultiplier = config.GrowthMultiplier or 1.0,
        DropRateBonus = config.DropRateBonus or 0,

        -- Visual
        Icon = config.Icon or "rbxassetid://0",
        BannerImage = config.BannerImage or "rbxassetid://0",
        ThemeColor = config.ThemeColor or Color3.fromRGB(255, 255, 255),

        -- Requirements
        LevelRequired = config.LevelRequired or 1,
    }
end

-- Helper function to create limited edition items
local function createLimitedItem(config)
    return {
        Id = config.Id,
        Name = config.Name,
        Description = config.Description or "",
        ItemType = config.ItemType, -- "plant", "equipment", "cosmetic", "pet"

        -- Availability
        EventId = config.EventId,
        MaxQuantity = config.MaxQuantity, -- nil means unlimited
        PlayerLimit = config.PlayerLimit or 1, -- How many each player can own

        -- Economics
        Price = config.Price,
        Currency = config.Currency or Constants.Currency.COINS,

        -- Stats (depends on ItemType)
        Stats = config.Stats or {},

        -- Visual
        Rarity = config.Rarity or Constants.Rarity.RARE,
        Icon = config.Icon or "rbxassetid://0",

        -- Special
        IsTradeable = config.IsTradeable or false,
    }
end

--[[ ============================================
    SEASONAL EVENTS
============================================ ]]

EventsData.SpringPlantingFestival = createEvent({
    Id = "spring_planting_festival",
    Name = "Spring Planting Festival",
    Description = "Celebrate the start of planting season with special bonuses and exclusive spring crops!",
    EventType = EventsData.EventType.SEASONAL,
    IsRecurring = true,
    RecurringSchedule = "yearly",

    Objectives = {
        { Id = "plant_100", Description = "Plant 100 seeds", Target = 100, Reward = { Coins = 500 } },
        { Id = "plant_500", Description = "Plant 500 seeds", Target = 500, Reward = { Coins = 2500 } },
        { Id = "harvest_spring", Description = "Harvest 50 spring crops", Target = 50, Reward = { Gems = 10 } },
    },

    MilestoneRewards = {
        { Points = 100, Reward = { ItemId = "spring_watering_can" } },
        { Points = 500, Reward = { ItemId = "cherry_blossom_seed" } },
        { Points = 1000, Reward = { ItemId = "spring_tractor_skin" } },
    },

    ExclusivePlants = { "cherry_blossom", "spring_tulip", "lucky_clover" },
    ExclusiveEquipment = { "spring_watering_can", "flower_crown" },

    CoinMultiplier = 1.25,
    ExpMultiplier = 1.5,
    GrowthMultiplier = 1.2,

    ThemeColor = Color3.fromRGB(255, 182, 193),
})

EventsData.SummerHarvest = createEvent({
    Id = "summer_harvest",
    Name = "Summer Harvest Festival",
    Description = "The sun is shining! Enjoy bonus yields and exclusive summer crops!",
    EventType = EventsData.EventType.SEASONAL,
    IsRecurring = true,
    RecurringSchedule = "yearly",

    Objectives = {
        { Id = "harvest_200", Description = "Harvest 200 crops", Target = 200, Reward = { Coins = 1000 } },
        { Id = "earn_10k", Description = "Earn 10,000 coins", Target = 10000, Reward = { Gems = 15 } },
        { Id = "grow_watermelon", Description = "Grow 10 watermelons", Target = 10, Reward = { ItemId = "golden_sunhat" } },
    },

    MilestoneRewards = {
        { Points = 200, Reward = { ItemId = "summer_sprinkler" } },
        { Points = 750, Reward = { ItemId = "tropical_seed_pack" } },
        { Points = 1500, Reward = { ItemId = "beach_tractor_skin" } },
    },

    ExclusivePlants = { "tropical_mango", "beach_coconut", "sun_melon" },
    ExclusiveEquipment = { "summer_sprinkler", "golden_sunhat" },

    CoinMultiplier = 1.5,
    ExpMultiplier = 1.25,
    DropRateBonus = 20,

    ThemeColor = Color3.fromRGB(255, 215, 0),
})

EventsData.FallFestival = createEvent({
    Id = "fall_festival",
    Name = "Fall Harvest Festival",
    Description = "Autumn leaves are falling! Collect special fall crops and enjoy bonus rewards!",
    EventType = EventsData.EventType.SEASONAL,
    IsRecurring = true,
    RecurringSchedule = "yearly",

    Objectives = {
        { Id = "harvest_pumpkins", Description = "Harvest 25 pumpkins", Target = 25, Reward = { Coins = 2000 } },
        { Id = "collect_leaves", Description = "Collect 100 autumn leaves", Target = 100, Reward = { Gems = 20 } },
        { Id = "complete_maze", Description = "Complete the corn maze", Target = 1, Reward = { ItemId = "scarecrow_hat" } },
    },

    MilestoneRewards = {
        { Points = 150, Reward = { ItemId = "autumn_rake" } },
        { Points = 600, Reward = { ItemId = "giant_pumpkin_seed" } },
        { Points = 1200, Reward = { ItemId = "harvest_combine_skin" } },
    },

    ExclusivePlants = { "giant_pumpkin", "candy_corn", "autumn_apple" },
    ExclusiveEquipment = { "autumn_rake", "scarecrow_hat", "leaf_blower" },

    CoinMultiplier = 1.35,
    ExpMultiplier = 1.35,
    GrowthMultiplier = 0.9, -- Slightly slower growth in fall

    ThemeColor = Color3.fromRGB(255, 140, 0),
})

EventsData.WinterWonderland = createEvent({
    Id = "winter_wonderland",
    Name = "Winter Wonderland",
    Description = "Brrr! It's cold outside! Grow special winter crops in your heated greenhouse!",
    EventType = EventsData.EventType.SEASONAL,
    IsRecurring = true,
    RecurringSchedule = "yearly",

    Objectives = {
        { Id = "build_snowman", Description = "Build 5 snowmen on your farm", Target = 5, Reward = { Coins = 1500 } },
        { Id = "grow_ice_crops", Description = "Grow 50 ice crops", Target = 50, Reward = { Gems = 25 } },
        { Id = "gift_friends", Description = "Send gifts to 10 friends", Target = 10, Reward = { ItemId = "candy_cane_hoe" } },
    },

    MilestoneRewards = {
        { Points = 100, Reward = { ItemId = "warm_mittens" } },
        { Points = 500, Reward = { ItemId = "ice_crystal_seed" } },
        { Points = 1000, Reward = { ItemId = "sleigh_vehicle" } },
    },

    ExclusivePlants = { "ice_crystal_flower", "peppermint_plant", "snow_berry" },
    ExclusiveEquipment = { "heated_greenhouse", "candy_cane_hoe", "sleigh_vehicle" },

    CoinMultiplier = 1.2,
    ExpMultiplier = 2.0, -- Double XP in winter!
    GrowthMultiplier = 0.75, -- Slower growth in winter

    ThemeColor = Color3.fromRGB(135, 206, 250),
})

--[[ ============================================
    HOLIDAY EVENTS
============================================ ]]

EventsData.HalloweenHarvest = createEvent({
    Id = "halloween_harvest",
    Name = "Spooky Halloween Harvest",
    Description = "Ghosts and ghouls are visiting the farm! Grow spooky crops and earn candy!",
    EventType = EventsData.EventType.HOLIDAY,
    IsRecurring = true,
    RecurringSchedule = "yearly",

    Objectives = {
        { Id = "carve_pumpkins", Description = "Carve 20 jack-o-lanterns", Target = 20, Reward = { Coins = 3000 } },
        { Id = "collect_candy", Description = "Collect 500 candy", Target = 500, Reward = { Gems = 30 } },
        { Id = "defeat_ghosts", Description = "Chase away 10 farm ghosts", Target = 10, Reward = { ItemId = "ghost_tractor" } },
    },

    ExclusivePlants = { "haunted_pumpkin", "witch_herb", "vampire_tomato", "zombie_carrot" },
    ExclusiveEquipment = { "ghost_tractor", "witch_broom", "skeleton_scarecrow" },

    CoinMultiplier = 1.31, -- Spooky number!
    DropRateBonus = 31,

    ThemeColor = Color3.fromRGB(128, 0, 128),
})

EventsData.ThanksgivingFeast = createEvent({
    Id = "thanksgiving_feast",
    Name = "Thanksgiving Harvest Feast",
    Description = "Give thanks for a bountiful harvest! Cook special dishes for bonus rewards!",
    EventType = EventsData.EventType.HOLIDAY,
    IsRecurring = true,
    RecurringSchedule = "yearly",

    Objectives = {
        { Id = "harvest_feast", Description = "Harvest ingredients for the feast", Target = 100, Reward = { Coins = 5000 } },
        { Id = "cook_turkey", Description = "Help cook the turkey dinner", Target = 1, Reward = { Gems = 50 } },
        { Id = "share_meal", Description = "Share meals with 20 players", Target = 20, Reward = { ItemId = "golden_cornucopia" } },
    },

    ExclusivePlants = { "golden_turkey_plant", "cranberry_bush", "sweet_potato_deluxe" },
    ExclusiveEquipment = { "golden_cornucopia", "pilgrim_hat", "feast_table" },

    CoinMultiplier = 2.0,
    YieldBonus = 50,

    ThemeColor = Color3.fromRGB(139, 69, 19),
})

EventsData.ChristmasCheer = createEvent({
    Id = "christmas_cheer",
    Name = "Christmas on the Farm",
    Description = "Ho ho ho! Santa needs help growing special gifts! Spread holiday cheer!",
    EventType = EventsData.EventType.HOLIDAY,
    IsRecurring = true,
    RecurringSchedule = "yearly",

    Objectives = {
        { Id = "grow_gifts", Description = "Grow 50 gift plants", Target = 50, Reward = { Coins = 10000 } },
        { Id = "decorate_farm", Description = "Place 25 decorations", Target = 25, Reward = { Gems = 100 } },
        { Id = "help_santa", Description = "Complete Santa's special delivery", Target = 1, Reward = { ItemId = "santas_sleigh" } },
    },

    ExclusivePlants = { "christmas_tree", "gift_plant", "candy_cane_crop", "mistletoe" },
    ExclusiveEquipment = { "santas_sleigh", "elf_helper_bot", "reindeer_tractor", "north_pole_barn" },

    CoinMultiplier = 2.5,
    ExpMultiplier = 2.5,
    DropRateBonus = 50,

    ThemeColor = Color3.fromRGB(220, 20, 60),
})

EventsData.EasterEggHunt = createEvent({
    Id = "easter_egg_hunt",
    Name = "Easter Egg Hunt",
    Description = "The Easter Bunny has hidden eggs all over the farm! Find them all!",
    EventType = EventsData.EventType.HOLIDAY,
    IsRecurring = true,
    RecurringSchedule = "yearly",

    Objectives = {
        { Id = "find_eggs", Description = "Find 100 hidden eggs", Target = 100, Reward = { Coins = 4000 } },
        { Id = "grow_carrots", Description = "Grow 200 carrots for the bunny", Target = 200, Reward = { Gems = 40 } },
        { Id = "golden_egg", Description = "Find the Golden Egg", Target = 1, Reward = { ItemId = "golden_bunny_statue" } },
    },

    ExclusivePlants = { "rainbow_carrot", "chocolate_plant", "easter_lily" },
    ExclusiveEquipment = { "bunny_ears", "egg_basket", "golden_bunny_statue" },

    CoinMultiplier = 1.5,
    GrowthMultiplier = 1.5,

    ThemeColor = Color3.fromRGB(255, 192, 203),
})

--[[ ============================================
    SPECIAL EVENTS
============================================ ]]

EventsData.DoubleCoinWeekend = createEvent({
    Id = "double_coin_weekend",
    Name = "Double Coin Weekend",
    Description = "All crop sales are worth DOUBLE coins this weekend!",
    EventType = EventsData.EventType.SPECIAL,
    Duration = 172800, -- 48 hours

    CoinMultiplier = 2.0,

    ThemeColor = Color3.fromRGB(255, 215, 0),
})

EventsData.SpeedGrowEvent = createEvent({
    Id = "speed_grow_event",
    Name = "Speed Grow Frenzy",
    Description = "All crops grow 3x faster for a limited time!",
    EventType = EventsData.EventType.SPECIAL,
    Duration = 86400, -- 24 hours

    GrowthMultiplier = 3.0,

    ThemeColor = Color3.fromRGB(0, 255, 127),
})

EventsData.RareDropEvent = createEvent({
    Id = "rare_drop_event",
    Name = "Lucky Drop Day",
    Description = "Increased chance to find rare seeds and items!",
    EventType = EventsData.EventType.SPECIAL,
    Duration = 43200, -- 12 hours

    DropRateBonus = 100, -- Double drop rates

    ThemeColor = Color3.fromRGB(138, 43, 226),
})

EventsData.CommunityChallenge = createEvent({
    Id = "community_challenge",
    Name = "Community Harvest Challenge",
    Description = "Work together with all players to reach the community goal!",
    EventType = EventsData.EventType.COMMUNITY,
    Duration = 604800, -- 1 week

    Objectives = {
        { Id = "community_harvest", Description = "Community: Harvest 1 million crops", Target = 1000000, IsGlobal = true,
            Reward = { AllPlayers = true, Coins = 10000, Gems = 50 } },
    },

    ThemeColor = Color3.fromRGB(65, 105, 225),
})

--[[ ============================================
    LIMITED EDITION ITEMS
============================================ ]]

EventsData.LimitedItems = {}

EventsData.LimitedItems.GhostTractor = createLimitedItem({
    Id = "ghost_tractor",
    Name = "Ghost Tractor",
    Description = "A spooky translucent tractor that phases through obstacles!",
    ItemType = "equipment",
    EventId = "halloween_harvest",
    Price = 50000,
    Rarity = Constants.Rarity.LEGENDARY,
    Stats = {
        SpeedBonus = 200,
        AttachmentSlots = 3,
        Special = "Can phase through fences",
    },
    IsTradeable = false,
})

EventsData.LimitedItems.SantasSleigh = createLimitedItem({
    Id = "santas_sleigh",
    Name = "Santa's Sleigh",
    Description = "A magical flying sleigh that can harvest from the air!",
    ItemType = "equipment",
    EventId = "christmas_cheer",
    Price = 100000,
    Currency = Constants.Currency.GEMS,
    Rarity = Constants.Rarity.MYTHIC,
    Stats = {
        SpeedBonus = 500,
        RangeBonus = 20,
        AutoHarvest = true,
        Special = "Can fly over crops",
    },
    IsTradeable = false,
})

EventsData.LimitedItems.GoldenCornucopia = createLimitedItem({
    Id = "golden_cornucopia",
    Name = "Golden Cornucopia",
    Description = "An endless horn of plenty! Generates free seeds daily!",
    ItemType = "equipment",
    EventId = "thanksgiving_feast",
    Price = 75000,
    Rarity = Constants.Rarity.LEGENDARY,
    Stats = {
        DailySeeds = 10,
        Special = "Generates 10 random seeds daily",
    },
    IsTradeable = false,
})

EventsData.LimitedItems.IceCrystalFlowerSeed = createLimitedItem({
    Id = "ice_crystal_flower_seed",
    Name = "Ice Crystal Flower Seed",
    Description = "A rare seed that grows into a beautiful ice flower worth a fortune!",
    ItemType = "plant",
    EventId = "winter_wonderland",
    MaxQuantity = 10000, -- Only 10,000 available globally
    PlayerLimit = 5,
    Price = 5000,
    Rarity = Constants.Rarity.EPIC,
    Stats = {
        GrowthTime = 1800,
        HarvestValue = 25000,
    },
    IsTradeable = true,
})

--[[ ============================================
    HELPER FUNCTIONS
============================================ ]]

function EventsData.GetEvent(eventId)
    for key, event in pairs(EventsData) do
        if type(event) == "table" and event.Id == eventId then
            return event
        end
    end
    return nil
end

function EventsData.GetEventsByType(eventType)
    local events = {}
    for key, event in pairs(EventsData) do
        if type(event) == "table" and event.EventType == eventType then
            table.insert(events, event)
        end
    end
    return events
end

function EventsData.GetLimitedItem(itemId)
    return EventsData.LimitedItems[itemId]
end

function EventsData.GetLimitedItemsForEvent(eventId)
    local items = {}
    for _, item in pairs(EventsData.LimitedItems) do
        if item.EventId == eventId then
            table.insert(items, item)
        end
    end
    return items
end

-- Check if an event is currently active (would be used with actual timestamps)
function EventsData.IsEventActive(eventId, currentTime)
    local event = EventsData.GetEvent(eventId)
    if not event then return false end

    if not event.StartDate and not event.EndDate then
        return false -- Needs to be activated by admin
    end

    currentTime = currentTime or os.time()
    return currentTime >= (event.StartDate or 0) and currentTime <= (event.EndDate or math.huge)
end

return EventsData
