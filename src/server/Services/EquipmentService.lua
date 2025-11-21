--[[
    EquipmentService.lua
    Handles equipment usage, vehicles, tractor attachments, and upgrades
]]

local Players = game:GetService("Players")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local EquipmentData = require(game.ReplicatedStorage.Shared.Data.EquipmentData)

local EquipmentService = {}
EquipmentService.__index = EquipmentService

-- Dependencies
local DataService

-- Active vehicles in the world
local ActiveVehicles = {} -- [playerId] = vehicleInstance

-- Initialize the service
function EquipmentService.Initialize(dataService)
    DataService = dataService
    print("[EquipmentService] Initialized")
end

-- Equip a tool
function EquipmentService.EquipTool(player, equipmentId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    -- Check if player owns the equipment
    local ownedEquipment = data.Inventory.Equipment[equipmentId]
    if not ownedEquipment or not ownedEquipment.Owned then
        return false, "You don't own this equipment"
    end

    -- Get equipment info
    local equipmentInfo = EquipmentData.GetEquipment(equipmentId)
    if not equipmentInfo then
        return false, "Invalid equipment"
    end

    -- Check category
    if equipmentInfo.Category == Constants.EquipmentCategory.VEHICLE then
        return false, "Use SpawnVehicle for vehicles"
    end

    -- Unequip current tool
    if data.EquippedItems.Tool then
        data.Inventory.Equipment[data.EquippedItems.Tool].Equipped = false
    end

    -- Equip new tool
    data.EquippedItems.Tool = equipmentId
    ownedEquipment.Equipped = true

    -- Notify client
    local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        local event = remotes:FindFirstChild("EquipmentUpdated")
        if event then
            event:FireClient(player, "Tool", equipmentId)
        end
    end

    return true, "Equipped " .. equipmentInfo.Name
end

-- Unequip a tool
function EquipmentService.UnequipTool(player)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    if not data.EquippedItems.Tool then
        return false, "No tool equipped"
    end

    local toolId = data.EquippedItems.Tool
    data.Inventory.Equipment[toolId].Equipped = false
    data.EquippedItems.Tool = nil

    return true, "Tool unequipped"
end

-- Spawn a vehicle
function EquipmentService.SpawnVehicle(player, vehicleId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    -- Check if player owns the vehicle
    local ownedVehicle = data.Inventory.Equipment[vehicleId]
    if not ownedVehicle or not ownedVehicle.Owned then
        return false, "You don't own this vehicle"
    end

    -- Get vehicle info
    local vehicleInfo = EquipmentData.GetEquipment(vehicleId)
    if not vehicleInfo then
        return false, "Invalid vehicle"
    end

    if vehicleInfo.Category ~= Constants.EquipmentCategory.VEHICLE then
        return false, "This is not a vehicle"
    end

    -- Despawn existing vehicle
    if ActiveVehicles[player.UserId] then
        ActiveVehicles[player.UserId]:Destroy()
        ActiveVehicles[player.UserId] = nil
    end

    -- Update equipped vehicle
    data.EquippedItems.Vehicle = vehicleId

    -- TODO: Spawn actual vehicle model in workspace
    -- For now, just track it
    local vehicleModel = Instance.new("Model")
    vehicleModel.Name = "Vehicle_" .. vehicleId
    -- Add vehicle seat, body, etc.

    ActiveVehicles[player.UserId] = vehicleModel

    return true, {
        VehicleName = vehicleInfo.Name,
        AttachmentSlots = vehicleInfo.AttachmentSlots,
        FuelCapacity = vehicleInfo.FuelCapacity,
    }
end

-- Despawn vehicle
function EquipmentService.DespawnVehicle(player)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    if ActiveVehicles[player.UserId] then
        ActiveVehicles[player.UserId]:Destroy()
        ActiveVehicles[player.UserId] = nil
    end

    data.EquippedItems.Vehicle = nil
    data.EquippedItems.Attachments = {}

    return true, "Vehicle despawned"
end

-- Attach equipment to vehicle
function EquipmentService.AttachToVehicle(player, attachmentId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    -- Check if vehicle is spawned
    if not data.EquippedItems.Vehicle then
        return false, "No vehicle spawned"
    end

    -- Check if player owns the attachment
    local ownedAttachment = data.Inventory.Equipment[attachmentId]
    if not ownedAttachment or not ownedAttachment.Owned then
        return false, "You don't own this attachment"
    end

    -- Get attachment info
    local attachmentInfo = EquipmentData.GetEquipment(attachmentId)
    if not attachmentInfo then
        return false, "Invalid attachment"
    end

    -- Check if attachment is compatible
    local vehicleId = data.EquippedItems.Vehicle
    if attachmentInfo.CompatibleVehicles then
        local isCompatible = false
        for _, compatible in ipairs(attachmentInfo.CompatibleVehicles) do
            if compatible == vehicleId then
                isCompatible = true
                break
            end
        end
        if not isCompatible then
            return false, "Attachment not compatible with this vehicle"
        end
    end

    -- Check attachment slots
    local vehicleInfo = EquipmentData.GetEquipment(vehicleId)
    local maxSlots = vehicleInfo.AttachmentSlots or 0
    local currentAttachments = #data.EquippedItems.Attachments

    if currentAttachments >= maxSlots then
        return false, "No attachment slots available"
    end

    -- Check if same type already attached
    for _, existingId in ipairs(data.EquippedItems.Attachments) do
        local existingInfo = EquipmentData.GetEquipment(existingId)
        if existingInfo and existingInfo.AttachmentType == attachmentInfo.AttachmentType then
            return false, "Already have a " .. attachmentInfo.AttachmentType .. " attached"
        end
    end

    -- Attach
    table.insert(data.EquippedItems.Attachments, attachmentId)

    return true, {
        AttachmentName = attachmentInfo.Name,
        TotalAttachments = #data.EquippedItems.Attachments,
        MaxSlots = maxSlots,
    }
end

-- Detach equipment from vehicle
function EquipmentService.DetachFromVehicle(player, attachmentId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    -- Find and remove attachment
    for i, id in ipairs(data.EquippedItems.Attachments) do
        if id == attachmentId then
            table.remove(data.EquippedItems.Attachments, i)
            return true, "Attachment removed"
        end
    end

    return false, "Attachment not found on vehicle"
end

-- Get equipped equipment stats
function EquipmentService.GetEquippedStats(player)
    local data = DataService.GetPlayerData(player)
    if not data then return {} end

    local stats = {
        SpeedBonus = 0,
        YieldBonus = 0,
        RangeBonus = 0,
        CapacityBonus = 0,
        AutoHarvest = false,
        AutoWater = false,
        AutoPlant = false,
    }

    -- Add tool stats
    if data.EquippedItems.Tool then
        local toolInfo = EquipmentData.GetEquipment(data.EquippedItems.Tool)
        if toolInfo then
            stats.SpeedBonus = stats.SpeedBonus + (toolInfo.SpeedBonus or 0)
            stats.YieldBonus = stats.YieldBonus + (toolInfo.YieldBonus or 0)
            stats.RangeBonus = stats.RangeBonus + (toolInfo.RangeBonus or 0)
            stats.CapacityBonus = stats.CapacityBonus + (toolInfo.CapacityBonus or 0)
        end
    end

    -- Add vehicle stats
    if data.EquippedItems.Vehicle then
        local vehicleInfo = EquipmentData.GetEquipment(data.EquippedItems.Vehicle)
        if vehicleInfo then
            stats.SpeedBonus = stats.SpeedBonus + (vehicleInfo.SpeedBonus or 0)
            stats.YieldBonus = stats.YieldBonus + (vehicleInfo.YieldBonus or 0)
            stats.AutoHarvest = stats.AutoHarvest or vehicleInfo.AutoHarvest
        end

        -- Add attachment stats
        for _, attachmentId in ipairs(data.EquippedItems.Attachments) do
            local attachmentInfo = EquipmentData.GetEquipment(attachmentId)
            if attachmentInfo then
                stats.SpeedBonus = stats.SpeedBonus + (attachmentInfo.SpeedBonus or 0)
                stats.YieldBonus = stats.YieldBonus + (attachmentInfo.YieldBonus or 0)
                stats.RangeBonus = stats.RangeBonus + (attachmentInfo.RangeBonus or 0)
                stats.CapacityBonus = stats.CapacityBonus + (attachmentInfo.CapacityBonus or 0)
                stats.AutoHarvest = stats.AutoHarvest or attachmentInfo.AutoHarvest
                stats.AutoWater = stats.AutoWater or attachmentInfo.AutoWater
                stats.AutoPlant = stats.AutoPlant or attachmentInfo.AutoPlant
            end
        end
    end

    -- Add permanent upgrades
    for equipmentId, equipmentData in pairs(data.Inventory.Equipment) do
        if equipmentData.Owned then
            local equipmentInfo = EquipmentData.GetEquipment(equipmentId)
            if equipmentInfo and equipmentInfo.Category == Constants.EquipmentCategory.UPGRADE then
                stats.SpeedBonus = stats.SpeedBonus + (equipmentInfo.SpeedBonus or 0)
                stats.YieldBonus = stats.YieldBonus + (equipmentInfo.YieldBonus or 0)
            end
        end
    end

    return stats
end

-- Use equipment action (water, till, etc.)
function EquipmentService.UseEquipment(player, targetPlotId)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    local toolId = data.EquippedItems.Tool
    if not toolId then
        return false, "No tool equipped"
    end

    local toolInfo = EquipmentData.GetEquipment(toolId)
    if not toolInfo then
        return false, "Invalid tool"
    end

    -- Determine action based on tool type
    local results = {}

    -- Get range
    local range = 1 + (toolInfo.RangeBonus or 0)

    -- TODO: Get all plots in range and perform action
    -- For now, just perform on target plot

    return true, {
        Action = toolInfo.Category,
        Range = range,
        AffectedPlots = 1,
    }
end

-- Refuel vehicle
function EquipmentService.RefuelVehicle(player, fuelAmount)
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    if not data.EquippedItems.Vehicle then
        return false, "No vehicle spawned"
    end

    local vehicleId = data.EquippedItems.Vehicle
    local vehicleInfo = EquipmentData.GetEquipment(vehicleId)

    if not vehicleInfo.FuelCapacity then
        return false, "This vehicle doesn't use fuel"
    end

    -- Calculate fuel cost (10 coins per unit)
    local fuelCost = fuelAmount * 10

    if not DataService.HasCurrency(player, Constants.Currency.COINS, fuelCost) then
        return false, "Not enough coins"
    end

    DataService.RemoveCurrency(player, Constants.Currency.COINS, fuelCost)

    -- Update fuel (tracked in equipped items)
    data.EquippedItems.VehicleFuel = math.min(
        (data.EquippedItems.VehicleFuel or 0) + fuelAmount,
        vehicleInfo.FuelCapacity
    )

    return true, {
        CurrentFuel = data.EquippedItems.VehicleFuel,
        MaxFuel = vehicleInfo.FuelCapacity,
        Cost = fuelCost,
    }
end

-- Get player's equipment inventory
function EquipmentService.GetEquipmentInventory(player)
    local data = DataService.GetPlayerData(player)
    if not data then return {} end

    local inventory = {}

    for equipmentId, equipmentData in pairs(data.Inventory.Equipment) do
        if equipmentData.Owned then
            local equipmentInfo = EquipmentData.GetEquipment(equipmentId)
            if equipmentInfo then
                table.insert(inventory, {
                    Id = equipmentId,
                    Name = equipmentInfo.Name,
                    Category = equipmentInfo.Category,
                    Rarity = equipmentInfo.Rarity,
                    Equipped = equipmentData.Equipped,
                    Durability = equipmentData.Durability,
                    Stats = {
                        SpeedBonus = equipmentInfo.SpeedBonus,
                        YieldBonus = equipmentInfo.YieldBonus,
                        RangeBonus = equipmentInfo.RangeBonus,
                    },
                })
            end
        end
    end

    return inventory
end

return EquipmentService
