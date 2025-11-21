--[[
    FarmController.lua
    Handles farm plot interactions and visual updates
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local PlantData = require(Shared:WaitForChild("Data"):WaitForChild("PlantData"))

local FarmController = {}
FarmController.__index = FarmController

-- References
local ClientState
local Remotes
local PlotModels = {} -- [plotId] = plotModel

-- Initialize
function FarmController.Initialize(clientState, remotes)
    ClientState = clientState
    Remotes = remotes

    print("[FarmController] Initialized")
end

-- Called when player data is loaded
function FarmController.OnDataLoaded(data)
    -- Initialize plots based on player data
    FarmController.InitializePlots(data.Farm.Plots, data.Farm.UnlockedPlots)
end

-- Initialize farm plots in the world
function FarmController.InitializePlots(plotsData, unlockedPlots)
    -- Get or create farm plots folder
    local farmFolder = Workspace:FindFirstChild("Farm")
    if not farmFolder then
        farmFolder = Instance.new("Folder")
        farmFolder.Name = "Farm"
        farmFolder.Parent = Workspace
    end

    local plotsFolder = farmFolder:FindFirstChild("Plots")
    if not plotsFolder then
        plotsFolder = Instance.new("Folder")
        plotsFolder.Name = "Plots"
        plotsFolder.Parent = farmFolder
    end

    -- Create plot grid
    local plotSize = 8
    local spacing = 2
    local plotsPerRow = 6

    for i = 1, unlockedPlots do
        local plotId = "plot_" .. i
        local row = math.floor((i - 1) / plotsPerRow)
        local col = (i - 1) % plotsPerRow

        local xPos = col * (plotSize + spacing)
        local zPos = row * (plotSize + spacing)

        local plotModel = FarmController.CreatePlotModel(plotId, Vector3.new(xPos, 0, zPos), plotSize)
        plotModel.Parent = plotsFolder
        PlotModels[plotId] = plotModel

        -- Update plot state if data exists
        if plotsData[plotId] then
            FarmController.UpdatePlot(plotId, plotsData[plotId])
        end
    end
end

-- Create a plot model
function FarmController.CreatePlotModel(plotId, position, size)
    local model = Instance.new("Model")
    model.Name = plotId

    -- Base dirt
    local base = Instance.new("Part")
    base.Name = "Base"
    base.Size = Vector3.new(size, 0.5, size)
    base.Position = position + Vector3.new(size/2, -0.25, size/2)
    base.Anchored = true
    base.BrickColor = BrickColor.new("Brown")
    base.Material = Enum.Material.Ground
    base.Parent = model

    -- Click detector
    local clickDetector = Instance.new("ClickDetector")
    clickDetector.MaxActivationDistance = 20
    clickDetector.Parent = base

    clickDetector.MouseClick:Connect(function()
        FarmController.OnPlotClicked(plotId)
    end)

    -- Hover effect
    clickDetector.MouseHoverEnter:Connect(function()
        base.BrickColor = BrickColor.new("Bright orange")
    end)

    clickDetector.MouseHoverLeave:Connect(function()
        FarmController.UpdatePlotVisual(plotId)
    end)

    -- Plant holder (invisible until planted)
    local plantHolder = Instance.new("Part")
    plantHolder.Name = "PlantHolder"
    plantHolder.Size = Vector3.new(1, 1, 1)
    plantHolder.Position = position + Vector3.new(size/2, 0.5, size/2)
    plantHolder.Anchored = true
    plantHolder.Transparency = 1
    plantHolder.CanCollide = false
    plantHolder.Parent = model

    -- State indicator billboard
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "StateIndicator"
    billboard.Size = UDim2.new(0, 50, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.Adornee = plantHolder
    billboard.AlwaysOnTop = true
    billboard.Parent = model

    local stateIcon = Instance.new("ImageLabel")
    stateIcon.Name = "Icon"
    stateIcon.Size = UDim2.new(1, 0, 1, 0)
    stateIcon.BackgroundTransparency = 1
    stateIcon.Visible = false
    stateIcon.Parent = billboard

    -- Progress bar
    local progressFrame = Instance.new("Frame")
    progressFrame.Name = "ProgressBar"
    progressFrame.Size = UDim2.new(0, 60, 0, 8)
    progressFrame.Position = UDim2.new(0.5, -30, 1, -15)
    progressFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    progressFrame.BorderSizePixel = 0
    progressFrame.Visible = false
    progressFrame.Parent = billboard

    local progressFill = Instance.new("Frame")
    progressFill.Name = "Fill"
    progressFill.Size = UDim2.new(0, 0, 1, 0)
    progressFill.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
    progressFill.BorderSizePixel = 0
    progressFill.Parent = progressFrame

    model.PrimaryPart = base

    return model
end

-- Handle plot click
function FarmController.OnPlotClicked(plotId)
    ClientState.SelectedPlot = plotId

    local plotData = ClientState.PlayerData and ClientState.PlayerData.Farm.Plots[plotId]

    if not plotData or plotData.State == Constants.PlotState.EMPTY then
        -- Empty plot - offer to till
        Remotes[Constants.Remotes.TILL_PLOT]:FireServer(plotId)
    elseif plotData.State == Constants.PlotState.TILLED then
        -- Tilled plot - offer to plant
        if ClientState.SelectedSeed then
            Remotes[Constants.Remotes.PLANT_SEED]:FireServer(plotId, ClientState.SelectedSeed)
        else
            -- Open seed selection UI
            FarmController.OpenSeedSelection(plotId)
        end
    elseif plotData.State == Constants.PlotState.PLANTED then
        if plotData.GrowthStage == Constants.GrowthState.HARVESTABLE then
            -- Ready to harvest
            Remotes[Constants.Remotes.HARVEST_PLANT]:FireServer(plotId)
        elseif plotData.GrowthStage == Constants.GrowthState.WITHERED then
            -- Clear withered plant
            Remotes[Constants.Remotes.HARVEST_PLANT]:FireServer(plotId)
        elseif plotData.NeedsWater then
            -- Needs water
            Remotes[Constants.Remotes.WATER_PLANT]:FireServer(plotId)
        end
    end
end

-- Update plot state and visuals
function FarmController.UpdatePlot(plotId, plotData)
    -- Update local state
    if ClientState.PlayerData and ClientState.PlayerData.Farm.Plots then
        ClientState.PlayerData.Farm.Plots[plotId] = plotData
    end

    -- Update visual
    FarmController.UpdatePlotVisual(plotId)
end

-- Update plot visual representation
function FarmController.UpdatePlotVisual(plotId)
    local model = PlotModels[plotId]
    if not model then return end

    local base = model:FindFirstChild("Base")
    local plantHolder = model:FindFirstChild("PlantHolder")
    local billboard = model:FindFirstChild("StateIndicator")

    if not base or not plantHolder or not billboard then return end

    local progressBar = billboard:FindFirstChild("ProgressBar")
    local stateIcon = billboard:FindFirstChild("Icon")

    local plotData = ClientState.PlayerData and ClientState.PlayerData.Farm.Plots[plotId]

    -- Reset visuals
    for _, child in ipairs(plantHolder:GetChildren()) do
        if child:IsA("BasePart") or child:IsA("Model") then
            child:Destroy()
        end
    end

    if not plotData or plotData.State == Constants.PlotState.EMPTY then
        -- Empty plot
        base.BrickColor = BrickColor.new("Brown")
        base.Material = Enum.Material.Ground
        if progressBar then progressBar.Visible = false end
        if stateIcon then stateIcon.Visible = false end

    elseif plotData.State == Constants.PlotState.TILLED then
        -- Tilled plot
        base.BrickColor = BrickColor.new("Dark orange")
        base.Material = Enum.Material.Sand
        if progressBar then progressBar.Visible = false end
        if stateIcon then stateIcon.Visible = false end

    elseif plotData.State == Constants.PlotState.PLANTED then
        -- Planted - show plant based on growth stage
        local plantInfo = PlantData.GetPlant(plotData.PlantId)
        if plantInfo then
            local plantModel = FarmController.CreatePlantVisual(plantInfo, plotData.GrowthStage)
            plantModel.Parent = plantHolder

            -- Update base color based on watered state
            if plotData.NeedsWater then
                base.BrickColor = BrickColor.new("Brown")
            else
                base.BrickColor = BrickColor.new("Dark orange")
            end

            -- Show progress bar
            if progressBar and plotData.GrowthProgress then
                progressBar.Visible = true
                local fill = progressBar:FindFirstChild("Fill")
                if fill then
                    TweenService:Create(fill, TweenInfo.new(0.3), {
                        Size = UDim2.new(plotData.GrowthProgress, 0, 1, 0)
                    }):Play()

                    -- Color based on state
                    if plotData.GrowthStage == Constants.GrowthState.HARVESTABLE then
                        fill.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
                    elseif plotData.GrowthStage == Constants.GrowthState.WITHERED then
                        fill.BackgroundColor3 = Color3.fromRGB(139, 69, 19)
                    elseif plotData.NeedsWater then
                        fill.BackgroundColor3 = Color3.fromRGB(52, 152, 219)
                    else
                        fill.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
                    end
                end
            end

            -- Show state icon for special states
            if stateIcon then
                if plotData.GrowthStage == Constants.GrowthState.HARVESTABLE then
                    stateIcon.Visible = true
                    stateIcon.ImageColor3 = Color3.fromRGB(255, 215, 0)
                elseif plotData.NeedsWater then
                    stateIcon.Visible = true
                    stateIcon.ImageColor3 = Color3.fromRGB(52, 152, 219)
                elseif plotData.GrowthStage == Constants.GrowthState.WITHERED then
                    stateIcon.Visible = true
                    stateIcon.ImageColor3 = Color3.fromRGB(139, 69, 19)
                else
                    stateIcon.Visible = false
                end
            end
        end
    end
end

-- Create plant visual based on growth stage
function FarmController.CreatePlantVisual(plantInfo, growthStage)
    local model = Instance.new("Model")
    model.Name = "Plant_" .. plantInfo.Id

    local scaleFactors = {
        [Constants.GrowthState.SEED] = 0.2,
        [Constants.GrowthState.SPROUT] = 0.4,
        [Constants.GrowthState.GROWING] = 0.7,
        [Constants.GrowthState.MATURE] = 0.9,
        [Constants.GrowthState.HARVESTABLE] = 1.0,
        [Constants.GrowthState.WITHERED] = 0.6,
    }

    local scale = scaleFactors[growthStage] or 1

    -- Create simple plant representation
    local stem = Instance.new("Part")
    stem.Name = "Stem"
    stem.Size = Vector3.new(0.3 * scale, 2 * scale, 0.3 * scale)
    stem.Position = Vector3.new(0, scale, 0)
    stem.Anchored = true
    stem.BrickColor = BrickColor.new("Bright green")
    stem.Material = Enum.Material.Grass

    if growthStage == Constants.GrowthState.WITHERED then
        stem.BrickColor = BrickColor.new("Brown")
    end

    stem.Parent = model

    -- Add top/fruit for mature plants
    if growthStage == Constants.GrowthState.MATURE or growthStage == Constants.GrowthState.HARVESTABLE then
        local top = Instance.new("Part")
        top.Name = "Top"
        top.Shape = Enum.PartType.Ball
        top.Size = Vector3.new(1.5 * scale, 1.5 * scale, 1.5 * scale)
        top.Position = Vector3.new(0, 2 * scale + 0.5, 0)
        top.Anchored = true
        top.BrickColor = BrickColor.new(plantInfo.Color)
        top.Material = Enum.Material.SmoothPlastic
        top.Parent = model

        if growthStage == Constants.GrowthState.HARVESTABLE then
            -- Add sparkle effect
            local sparkle = Instance.new("ParticleEmitter")
            sparkle.Name = "Sparkle"
            sparkle.Rate = 5
            sparkle.Lifetime = NumberRange.new(1, 2)
            sparkle.Speed = NumberRange.new(1, 2)
            sparkle.Size = NumberSequence.new(0.2)
            sparkle.Color = ColorSequence.new(Color3.fromRGB(255, 255, 0))
            sparkle.Parent = top
        end
    end

    return model
end

-- Open seed selection UI
function FarmController.OpenSeedSelection(plotId)
    -- This would open a UI to select which seed to plant
    -- For now, use the UIController
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Remotes = ReplicatedStorage:WaitForChild("Remotes")

    -- Get seeds from inventory
    local inventory = Remotes.GetInventory:InvokeServer()
    if inventory and inventory.Inventory.Seeds then
        -- Show seed selection
        print("[FarmController] Available seeds:")
        for seedId, quantity in pairs(inventory.Inventory.Seeds) do
            print("  " .. seedId .. ": " .. quantity)
        end
    end
end

-- Select a seed for planting
function FarmController.SelectSeed(seedId)
    ClientState.SelectedSeed = seedId
    print("[FarmController] Selected seed:", seedId)
end

-- Deselect seed
function FarmController.DeselectSeed()
    ClientState.SelectedSeed = nil
end

-- Get all plot models
function FarmController.GetPlotModels()
    return PlotModels
end

return FarmController
