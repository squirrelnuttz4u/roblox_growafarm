--[[
    Grow A Farm - Server Initialization
    Main server script that initializes all services and handles remote events
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Wait for shared modules
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

-- Create Remotes folder
local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

-- Create all remote events and functions
local function createRemote(name, isFunction)
    local remote
    if isFunction then
        remote = Instance.new("RemoteFunction")
    else
        remote = Instance.new("RemoteEvent")
    end
    remote.Name = name
    remote.Parent = Remotes
    return remote
end

-- Player Data Remotes
createRemote(Constants.Remotes.PLAYER_DATA_LOADED)
createRemote(Constants.Remotes.UPDATE_CURRENCY)

-- Farming Remotes
createRemote(Constants.Remotes.PLANT_SEED)
createRemote(Constants.Remotes.WATER_PLANT)
createRemote(Constants.Remotes.HARVEST_PLANT)
createRemote(Constants.Remotes.TILL_PLOT)
createRemote("PlotUpdated")
createRemote("UnlockPlot")

-- Shop Remotes
createRemote(Constants.Remotes.PURCHASE_ITEM)
createRemote(Constants.Remotes.SELL_ITEM)
createRemote("GetShopInventory", true)
createRemote("BuySeeds")
createRemote("BuyEquipment")
createRemote("BuyStorage")
createRemote("SellCrops")

-- Equipment Remotes
createRemote(Constants.Remotes.EQUIP_ITEM)
createRemote(Constants.Remotes.UNEQUIP_ITEM)
createRemote(Constants.Remotes.USE_EQUIPMENT)
createRemote("EquipmentUpdated")
createRemote("SpawnVehicle")
createRemote("DespawnVehicle")
createRemote("AttachToVehicle")
createRemote("RefuelVehicle")

-- Inventory Remotes
createRemote(Constants.Remotes.UPDATE_INVENTORY)
createRemote("GetInventory", true)
createRemote("StoreCrops")

-- Event Remotes
createRemote(Constants.Remotes.CLAIM_EVENT_REWARD)
createRemote(Constants.Remotes.UPDATE_EVENT_PROGRESS)
createRemote("EventStarted")
createRemote("EventEnded")
createRemote("GetActiveEvents", true)

-- Notification Remotes
createRemote(Constants.Remotes.SHOW_NOTIFICATION)

-- Admin Remotes
createRemote("AdminAction", true)
createRemote("GetAdminPanelData", true)
createRemote("MultiplierUpdated")

print("[GrowAFarm] Created remote events")

-- Load Services
local Server = script.Parent
local ServicesFolder = Server:WaitForChild("Services")

local DataService = require(ServicesFolder:WaitForChild("DataService"))
local FarmingService = require(ServicesFolder:WaitForChild("FarmingService"))
local ShopService = require(ServicesFolder:WaitForChild("ShopService"))
local EquipmentService = require(ServicesFolder:WaitForChild("EquipmentService"))
local AdminService = require(ServicesFolder:WaitForChild("AdminService"))
local EventService = require(ServicesFolder:WaitForChild("EventService"))

-- Initialize Services
DataService.Initialize()
FarmingService.Initialize(DataService)
ShopService.Initialize(DataService)
EquipmentService.Initialize(DataService)
EventService.Initialize(DataService)
AdminService.Initialize(DataService)

print("[GrowAFarm] Services initialized")

-- Connect Remote Events

--[[ ============================================
    FARMING REMOTES
============================================ ]]

Remotes[Constants.Remotes.TILL_PLOT].OnServerEvent:Connect(function(player, plotId)
    local success, result = FarmingService.TillPlot(player, plotId)
    if not success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes[Constants.Remotes.PLANT_SEED].OnServerEvent:Connect(function(player, plotId, plantId)
    local success, result = FarmingService.PlantSeed(player, plotId, plantId)
    if success then
        EventService.TrackAction(player, "plant", { amount = 1 })
    else
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes[Constants.Remotes.WATER_PLANT].OnServerEvent:Connect(function(player, plotId)
    local success, result = FarmingService.WaterPlant(player, plotId)
    if not success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes[Constants.Remotes.HARVEST_PLANT].OnServerEvent:Connect(function(player, plotId)
    local success, result = FarmingService.HarvestPlant(player, plotId)
    if success and type(result) == "table" then
        EventService.TrackAction(player, "harvest", { amount = result.Amount })
        EventService.TrackAction(player, "earn_coins", { amount = result.Value })
    elseif not success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes.UnlockPlot.OnServerEvent:Connect(function(player)
    local success, result = FarmingService.UnlockPlot(player)
    if success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Plot Unlocked!", "You now have " .. result.TotalPlots .. " plots!", "success")
    else
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

--[[ ============================================
    SHOP REMOTES
============================================ ]]

Remotes.GetShopInventory.OnServerInvoke = function(player, category)
    return ShopService.GetShopInventory(player, category)
end

Remotes.BuySeeds.OnServerEvent:Connect(function(player, plantId, quantity)
    local success, result = ShopService.BuySeeds(player, plantId, quantity or 1)
    if success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Purchased!", "Bought " .. result.Quantity .. "x " .. result.ItemName, "success")
    else
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes.BuyEquipment.OnServerEvent:Connect(function(player, equipmentId)
    local success, result = ShopService.BuyEquipment(player, equipmentId)
    if success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Purchased!", "Bought " .. result.ItemName, "success")
    else
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes.BuyStorage.OnServerEvent:Connect(function(player, storageId)
    local success, result = ShopService.BuyStorage(player, storageId)
    if success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Built!", result.ItemName .. " constructed!", "success")
    else
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes.SellCrops.OnServerEvent:Connect(function(player, cropId, quantity)
    local success, result = ShopService.SellCrops(player, cropId, quantity)
    if success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Sold!", "+" .. result.TotalValue .. " Coins", "success")
    else
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes.StoreCrops.OnServerEvent:Connect(function(player, buildingId, cropId, quantity)
    local success, result = ShopService.StoreCrops(player, buildingId, cropId, quantity)
    if not success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

--[[ ============================================
    EQUIPMENT REMOTES
============================================ ]]

Remotes[Constants.Remotes.EQUIP_ITEM].OnServerEvent:Connect(function(player, equipmentId)
    local success, result = EquipmentService.EquipTool(player, equipmentId)
    if not success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes[Constants.Remotes.UNEQUIP_ITEM].OnServerEvent:Connect(function(player)
    EquipmentService.UnequipTool(player)
end)

Remotes.SpawnVehicle.OnServerEvent:Connect(function(player, vehicleId)
    local success, result = EquipmentService.SpawnVehicle(player, vehicleId)
    if success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Vehicle Spawned!", result.VehicleName, "success")
    else
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes.DespawnVehicle.OnServerEvent:Connect(function(player)
    EquipmentService.DespawnVehicle(player)
end)

Remotes.AttachToVehicle.OnServerEvent:Connect(function(player, attachmentId)
    local success, result = EquipmentService.AttachToVehicle(player, attachmentId)
    if success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Attached!", result.AttachmentName, "success")
    else
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

Remotes.RefuelVehicle.OnServerEvent:Connect(function(player, amount)
    local success, result = EquipmentService.RefuelVehicle(player, amount)
    if not success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

--[[ ============================================
    INVENTORY REMOTES
============================================ ]]

Remotes.GetInventory.OnServerInvoke = function(player)
    local data = DataService.GetPlayerData(player)
    if data then
        return {
            Inventory = data.Inventory,
            EquippedItems = data.EquippedItems,
            Stats = EquipmentService.GetEquippedStats(player),
        }
    end
    return nil
end

--[[ ============================================
    EVENT REMOTES
============================================ ]]

Remotes.GetActiveEvents.OnServerInvoke = function(player)
    return EventService.GetActiveEvents(player)
end

Remotes[Constants.Remotes.CLAIM_EVENT_REWARD].OnServerEvent:Connect(function(player, eventId, rewardId)
    local success, result = EventService.ClaimReward(player, eventId, rewardId)
    if success then
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Reward Claimed!", result, "success")
    else
        Remotes[Constants.Remotes.SHOW_NOTIFICATION]:FireClient(player, "Error", result, "error")
    end
end)

--[[ ============================================
    ADMIN REMOTES
============================================ ]]

Remotes.GetAdminPanelData.OnServerInvoke = function(player)
    return AdminService.GetAdminPanelData(player)
end

Remotes.AdminAction.OnServerInvoke = function(player, action, ...)
    if not AdminService.IsAdmin(player) then
        return false, "Not authorized"
    end

    local args = {...}

    if action == "SetItemPrice" then
        return AdminService.SetItemPrice(player, args[1], args[2], args[3], args[4])
    elseif action == "RemovePriceOverride" then
        return AdminService.RemovePriceOverride(player, args[1])
    elseif action == "ModifyGameSetting" then
        return AdminService.ModifyGameSetting(player, args[1], args[2])
    elseif action == "CreateEvent" then
        return AdminService.CreateEvent(player, args[1])
    elseif action == "EndEvent" then
        return AdminService.EndEvent(player, args[1])
    elseif action == "AddCustomPlant" then
        return AdminService.AddCustomPlant(player, args[1])
    elseif action == "AddCustomEquipment" then
        return AdminService.AddCustomEquipment(player, args[1])
    elseif action == "BanItem" then
        return AdminService.BanItem(player, args[1])
    elseif action == "UnbanItem" then
        return AdminService.UnbanItem(player, args[1])
    elseif action == "GiveItem" then
        local targetPlayer = Players:GetPlayerByUserId(args[1]) or Players:FindFirstChild(args[1])
        if targetPlayer then
            return AdminService.GiveItem(player, targetPlayer, args[2], args[3], args[4])
        end
        return false, "Player not found"
    elseif action == "GiveCurrency" then
        local targetPlayer = Players:GetPlayerByUserId(args[1]) or Players:FindFirstChild(args[1])
        if targetPlayer then
            return AdminService.GiveCurrency(player, targetPlayer, args[2], args[3])
        end
        return false, "Player not found"
    elseif action == "KickPlayer" then
        local targetPlayer = Players:GetPlayerByUserId(args[1]) or Players:FindFirstChild(args[1])
        if targetPlayer then
            return AdminService.KickPlayer(player, targetPlayer, args[2])
        end
        return false, "Player not found"
    elseif action == "ResetPlayerData" then
        return AdminService.ResetPlayerData(player, args[1])
    end

    return false, "Unknown action"
end

print("[GrowAFarm] Server started successfully!")
print("=============================================")
print("   GROW A FARM - Server Running")
print("   Services: DataService, FarmingService,")
print("             ShopService, EquipmentService,")
print("             EventService, AdminService")
print("=============================================")
