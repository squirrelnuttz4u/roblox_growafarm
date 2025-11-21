--[[
    Grow A Farm - Client Initialization
    Main client script that initializes all controllers and handles UI
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- Wait for shared modules and remotes
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Constants = require(Shared:WaitForChild("Constants"))

-- Client State
local ClientState = {
    PlayerData = nil,
    IsDataLoaded = false,
    SelectedPlot = nil,
    SelectedSeed = nil,
    EquippedStats = {},
    ActiveEvents = {},
    Multipliers = {
        Coins = 1,
        Exp = 1,
        Growth = 1,
        DropRate = 1,
        Yield = 1,
    },
}

-- Load Controllers
local Client = script.Parent
local ControllersFolder = Client:WaitForChild("Controllers")

local UIController = require(ControllersFolder:WaitForChild("UIController"))
local FarmController = require(ControllersFolder:WaitForChild("FarmController"))
local InputController = require(ControllersFolder:WaitForChild("InputController"))

print("[GrowAFarm Client] Loading...")

-- Initialize Controllers
UIController.Initialize(ClientState, Remotes)
FarmController.Initialize(ClientState, Remotes)
InputController.Initialize(ClientState, Remotes)

-- Handle Player Data Loaded
Remotes[Constants.Remotes.PLAYER_DATA_LOADED].OnClientEvent:Connect(function(data)
    ClientState.PlayerData = data
    ClientState.IsDataLoaded = true

    print("[GrowAFarm Client] Player data loaded")
    print("  Level:", data.Level)
    print("  Coins:", data.Coins)
    print("  Gems:", data.Gems)

    -- Initialize UI with player data
    UIController.OnDataLoaded(data)
    FarmController.OnDataLoaded(data)

    -- Load active events
    local activeEvents = Remotes.GetActiveEvents:InvokeServer()
    ClientState.ActiveEvents = activeEvents
    UIController.UpdateEvents(activeEvents)
end)

-- Handle Currency Updates
Remotes[Constants.Remotes.UPDATE_CURRENCY].OnClientEvent:Connect(function(currencyType, coins, gems)
    if ClientState.PlayerData then
        ClientState.PlayerData.Coins = coins
        ClientState.PlayerData.Gems = gems
    end
    UIController.UpdateCurrency(coins, gems)
end)

-- Handle Plot Updates
Remotes.PlotUpdated.OnClientEvent:Connect(function(plotId, plotData)
    FarmController.UpdatePlot(plotId, plotData)
    UIController.UpdatePlotUI(plotId, plotData)
end)

-- Handle Equipment Updates
Remotes.EquipmentUpdated.OnClientEvent:Connect(function(slotType, equipmentId)
    if ClientState.PlayerData then
        if slotType == "Tool" then
            ClientState.PlayerData.EquippedItems.Tool = equipmentId
        elseif slotType == "Vehicle" then
            ClientState.PlayerData.EquippedItems.Vehicle = equipmentId
        end
    end
    UIController.UpdateEquipment(slotType, equipmentId)
end)

-- Handle Notifications
Remotes[Constants.Remotes.SHOW_NOTIFICATION].OnClientEvent:Connect(function(title, message, notificationType)
    UIController.ShowNotification(title, message, notificationType)
end)

-- Handle Event Started
Remotes.EventStarted.OnClientEvent:Connect(function(eventData)
    table.insert(ClientState.ActiveEvents, { Event = eventData, Progress = {} })
    UIController.ShowNotification("Event Started!", eventData.Name, "event")
    UIController.UpdateEvents(ClientState.ActiveEvents)
end)

-- Handle Event Ended
Remotes.EventEnded.OnClientEvent:Connect(function(eventId)
    for i, event in ipairs(ClientState.ActiveEvents) do
        if event.Event.EventId == eventId then
            table.remove(ClientState.ActiveEvents, i)
            break
        end
    end
    UIController.ShowNotification("Event Ended", "An event has concluded", "info")
    UIController.UpdateEvents(ClientState.ActiveEvents)
end)

-- Handle Multiplier Updates
Remotes.MultiplierUpdated.OnClientEvent:Connect(function(multipliers)
    ClientState.Multipliers = multipliers
    UIController.UpdateMultipliers(multipliers)
end)

-- Inventory Update
Remotes[Constants.Remotes.UPDATE_INVENTORY].OnClientEvent:Connect(function(inventory)
    if ClientState.PlayerData then
        ClientState.PlayerData.Inventory = inventory
    end
    UIController.UpdateInventory(inventory)
end)

print("[GrowAFarm Client] Started successfully!")
print("=============================================")
print("   GROW A FARM - Client Running")
print("   Controllers: UIController, FarmController,")
print("                InputController")
print("=============================================")
