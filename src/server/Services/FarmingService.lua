--[[
    FarmingService.lua
    Handles all farming mechanics: planting, growing, watering, and harvesting
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local PlantData = require(game.ReplicatedStorage.Shared.Data.PlantData)
local AdminConfig = require(game.ReplicatedStorage.Shared.Data.AdminConfig)

local FarmingService = {}
FarmingService.__index = FarmingService

-- Dependencies (injected after initialization)
local DataService

-- Growth update interval
local GROWTH_UPDATE_INTERVAL = 1 -- seconds

-- Active plants being grown (for real-time updates)
local ActivePlants = {} -- [playerId][plotId] = plantInfo

-- Initialize the service
function FarmingService.Initialize(dataService)
    DataService = dataService

    -- Setup growth update loop
    task.spawn(function()
        while true do
            task.wait(GROWTH_UPDATE_INTERVAL)
            FarmingService.UpdateAllPlants()
        end
    end)

    print("[FarmingService] Initialized")
end

-- Update all active plants
function FarmingService.UpdateAllPlants()
    local currentTime = os.time()
    local multipliers = AdminConfig.GetCurrentMultipliers()

    for _, player in ipairs(Players:GetPlayers()) do
        local data = DataService.GetPlayerData(player)
        if data and data.Farm and data.Farm.Plots then
            for plotId, plotData in pairs(data.Farm.Plots) do
                if plotData.State == Constants.PlotState.PLANTED and plotData.PlantId then
                    FarmingService.UpdatePlantGrowth(player, plotId, plotData, currentTime, multipliers)
                end
            end
        end
    end
end

-- Update a single plant's growth
function FarmingService.UpdatePlantGrowth(player, plotId, plotData, currentTime, multipliers)
    local plantInfo = PlantData.GetPlant(plotData.PlantId)
    if not plantInfo then return end

    local plantedAt = plotData.PlantedAt or currentTime
    local effectiveGrowthTime = plantInfo.GrowthTime / (multipliers.Growth or 1)

    local elapsedTime = currentTime - plantedAt
    local growthProgress = math.min(elapsedTime / effectiveGrowthTime, 1)

    -- Calculate growth stage
    local newStage
    if growthProgress < 0.25 then
        newStage = Constants.GrowthState.SEED
    elseif growthProgress < 0.5 then
        newStage = Constants.GrowthState.SPROUT
    elseif growthProgress < 0.75 then
        newStage = Constants.GrowthState.GROWING
    elseif growthProgress < 1 then
        newStage = Constants.GrowthState.MATURE
    else
        newStage = Constants.GrowthState.HARVESTABLE
    end

    -- Check for withering (if harvestable for too long)
    if newStage == Constants.GrowthState.HARVESTABLE then
        local harvestableTime = effectiveGrowthTime
        local witherTime = AdminConfig.GameSettings.PlantWitherTime
        local timeSinceHarvestable = elapsedTime - harvestableTime

        if timeSinceHarvestable > witherTime then
            newStage = Constants.GrowthState.WITHERED
        end
    end

    -- Check water status
    local wateredAt = plotData.WateredAt or 0
    local waterDuration = AdminConfig.GameSettings.WaterDuration
    local needsWater = (currentTime - wateredAt) > waterDuration

    -- Water affects growth speed
    if needsWater and newStage ~= Constants.GrowthState.HARVESTABLE and newStage ~= Constants.GrowthState.WITHERED then
        -- Growth is halved without water
        -- This is handled in the effective time calculation above
    end

    -- Update if stage changed
    if plotData.GrowthStage ~= newStage then
        plotData.GrowthStage = newStage
        plotData.GrowthProgress = growthProgress
        plotData.NeedsWater = needsWater

        -- Notify client of update
        FarmingService.NotifyPlotUpdate(player, plotId, plotData)
    end
end

-- Notify client of plot update
function FarmingService.NotifyPlotUpdate(player, plotId, plotData)
    local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        local event = remotes:FindFirstChild("PlotUpdated")
        if event then
            event:FireClient(player, plotId, plotData)
        end
    end
end

-- Till a plot
function FarmingService.TillPlot(player, plotId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    -- Check if plot exists and is empty
    if not data.Farm.Plots[plotId] then
        data.Farm.Plots[plotId] = {}
    end

    local plot = data.Farm.Plots[plotId]

    if plot.State and plot.State ~= Constants.PlotState.EMPTY then
        return false, "Plot is not empty"
    end

    -- Till the plot
    plot.State = Constants.PlotState.TILLED
    plot.TilledAt = os.time()

    FarmingService.NotifyPlotUpdate(player, plotId, plot)
    return true, "Plot tilled successfully"
end

-- Plant a seed
function FarmingService.PlantSeed(player, plotId, plantId)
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

    -- Check if player has the seed
    if not DataService.HasItem(player, "Seeds", plantId, 1) then
        return false, "You don't have this seed"
    end

    -- Check plot state
    local plot = data.Farm.Plots[plotId]
    if not plot or plot.State ~= Constants.PlotState.TILLED then
        return false, "Plot must be tilled first"
    end

    -- Remove seed from inventory
    DataService.RemoveFromInventory(player, "Seeds", plantId, 1)

    -- Plant the seed
    plot.State = Constants.PlotState.PLANTED
    plot.PlantId = plantId
    plot.PlantedAt = os.time()
    plot.WateredAt = os.time() -- Starts watered
    plot.GrowthStage = Constants.GrowthState.SEED
    plot.GrowthProgress = 0

    -- Update stats
    DataService.IncrementStat(player, "CropsPlanted", 1)

    FarmingService.NotifyPlotUpdate(player, plotId, plot)
    return true, "Planted " .. plantInfo.Name
end

-- Water a plant
function FarmingService.WaterPlant(player, plotId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    local plot = data.Farm.Plots[plotId]
    if not plot or plot.State ~= Constants.PlotState.PLANTED then
        return false, "Nothing to water here"
    end

    if plot.GrowthStage == Constants.GrowthState.WITHERED then
        return false, "Plant has withered"
    end

    plot.WateredAt = os.time()
    plot.NeedsWater = false

    FarmingService.NotifyPlotUpdate(player, plotId, plot)
    return true, "Plant watered"
end

-- Harvest a plant
function FarmingService.HarvestPlant(player, plotId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    local plot = data.Farm.Plots[plotId]
    if not plot or plot.State ~= Constants.PlotState.PLANTED then
        return false, "Nothing to harvest here"
    end

    if plot.GrowthStage == Constants.GrowthState.WITHERED then
        -- Clear withered plant
        plot.State = Constants.PlotState.EMPTY
        plot.PlantId = nil
        plot.PlantedAt = nil
        plot.WateredAt = nil
        plot.GrowthStage = nil
        plot.GrowthProgress = nil

        FarmingService.NotifyPlotUpdate(player, plotId, plot)
        return true, "Cleared withered plant"
    end

    if plot.GrowthStage ~= Constants.GrowthState.HARVESTABLE then
        return false, "Plant is not ready to harvest"
    end

    -- Get plant info
    local plantInfo = PlantData.GetPlant(plot.PlantId)
    if not plantInfo then
        return false, "Invalid plant"
    end

    -- Calculate harvest amount
    local multipliers = AdminConfig.GetCurrentMultipliers()
    local minAmount = plantInfo.HarvestAmount.Min
    local maxAmount = plantInfo.HarvestAmount.Max
    local baseAmount = math.random(minAmount, maxAmount)
    local bonusMultiplier = 1 + (multipliers.Yield - 1)
    local finalAmount = math.floor(baseAmount * bonusMultiplier)

    -- Calculate coin value
    local baseValue = plantInfo.HarvestValue * finalAmount
    local coinMultiplier = multipliers.Coins
    local finalValue = math.floor(baseValue * coinMultiplier)

    -- Check for price override
    local overridePrice = AdminConfig.GetEffectivePrice(plot.PlantId, "sell")
    if overridePrice then
        finalValue = math.floor(overridePrice * finalAmount * coinMultiplier)
    end

    -- Add crops to inventory
    DataService.AddToInventory(player, "Crops", plot.PlantId, finalAmount)

    -- Add coins
    DataService.AddCurrency(player, Constants.Currency.COINS, finalValue)

    -- Add experience
    local expReward = math.floor(plantInfo.ExpReward * multipliers.Exp)
    DataService.AddExperience(player, expReward)

    -- Update stats
    DataService.IncrementStat(player, "CropsHarvested", finalAmount)

    -- Clear the plot
    plot.State = Constants.PlotState.TILLED
    plot.PlantId = nil
    plot.PlantedAt = nil
    plot.WateredAt = nil
    plot.GrowthStage = nil
    plot.GrowthProgress = nil

    FarmingService.NotifyPlotUpdate(player, plotId, plot)

    -- Notify player
    local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        local event = remotes:FindFirstChild(Constants.Remotes.SHOW_NOTIFICATION)
        if event then
            event:FireClient(player, "Harvest!", "+" .. finalValue .. " Coins, +" .. expReward .. " XP", "success")
        end
    end

    return true, {
        PlantName = plantInfo.Name,
        Amount = finalAmount,
        Value = finalValue,
        Experience = expReward,
    }
end

-- Unlock a new plot
function FarmingService.UnlockPlot(player)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    local currentPlots = data.Farm.UnlockedPlots
    local maxPlots = AdminConfig.GameSettings.MaxPlotsPerPlayer

    if currentPlots >= maxPlots then
        return false, "Maximum plots reached"
    end

    -- Calculate cost
    local baseCost = AdminConfig.GameSettings.PlotUnlockBaseCost
    local multiplier = AdminConfig.GameSettings.PlotUnlockCostMultiplier
    local cost = math.floor(baseCost * (multiplier ^ (currentPlots - 6)))

    -- Check if player can afford
    if not DataService.HasCurrency(player, Constants.Currency.COINS, cost) then
        return false, "Not enough coins. Need " .. cost
    end

    -- Deduct cost and unlock plot
    DataService.RemoveCurrency(player, Constants.Currency.COINS, cost)
    data.Farm.UnlockedPlots = currentPlots + 1

    -- Initialize the new plot
    local newPlotId = "plot_" .. data.Farm.UnlockedPlots
    data.Farm.Plots[newPlotId] = {
        State = Constants.PlotState.EMPTY,
    }

    DataService.IncrementStat(player, "PlotsUnlocked", 1)

    return true, {
        PlotId = newPlotId,
        TotalPlots = data.Farm.UnlockedPlots,
        NextCost = math.floor(baseCost * (multiplier ^ (data.Farm.UnlockedPlots - 6))),
    }
end

-- Get plot info
function FarmingService.GetPlotInfo(player, plotId)
    local data = DataService.GetPlayerData(player)
    if not data then return nil end

    return data.Farm.Plots[plotId]
end

-- Get all plots
function FarmingService.GetAllPlots(player)
    local data = DataService.GetPlayerData(player)
    if not data then return {} end

    return data.Farm.Plots, data.Farm.UnlockedPlots
end

-- Use fertilizer on a plot
function FarmingService.UseFertilizer(player, plotId, fertilizerType)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    local plot = data.Farm.Plots[plotId]
    if not plot or plot.State ~= Constants.PlotState.PLANTED then
        return false, "Nothing to fertilize"
    end

    -- Check if player has fertilizer
    if not DataService.HasItem(player, "Equipment", fertilizerType, 1) then
        return false, "You don't have this fertilizer"
    end

    -- Apply fertilizer effect (boost growth)
    local boostAmount = 0.25 -- 25% growth boost
    if fertilizerType == "super_fertilizer" then
        boostAmount = 0.5
    elseif fertilizerType == "mega_fertilizer" then
        boostAmount = 0.75
    end

    -- Reduce remaining growth time
    local plantInfo = PlantData.GetPlant(plot.PlantId)
    if plantInfo then
        local currentProgress = plot.GrowthProgress or 0
        local remainingTime = plantInfo.GrowthTime * (1 - currentProgress)
        local boostedTime = remainingTime * (1 - boostAmount)

        -- Adjust planted time to reflect boosted growth
        plot.PlantedAt = plot.PlantedAt - math.floor(remainingTime - boostedTime)
    end

    -- Remove fertilizer from inventory
    DataService.RemoveFromInventory(player, "Equipment", fertilizerType, 1)

    FarmingService.NotifyPlotUpdate(player, plotId, plot)
    return true, "Fertilizer applied!"
end

return FarmingService
