--[[
    InputController.lua
    Handles all player input for the game
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local InputController = {}
InputController.__index = InputController

-- References
local ClientState
local Remotes

-- Key bindings
local KeyBindings = {
    OpenShop = Enum.KeyCode.B,
    OpenInventory = Enum.KeyCode.I,
    OpenEvents = Enum.KeyCode.E,
    OpenAdmin = Enum.KeyCode.P, -- Only works for admins
    ToggleHUD = Enum.KeyCode.H,
    CancelAction = Enum.KeyCode.Escape,
    QuickWater = Enum.KeyCode.Q,
    QuickHarvest = Enum.KeyCode.R,
}

-- UI State
local UIState = {
    ShopOpen = false,
    InventoryOpen = false,
    EventsOpen = false,
    AdminOpen = false,
    HUDVisible = true,
}

-- Initialize
function InputController.Initialize(clientState, remotes)
    ClientState = clientState
    Remotes = remotes

    -- Setup input handling
    UserInputService.InputBegan:Connect(InputController.OnInputBegan)
    UserInputService.InputEnded:Connect(InputController.OnInputEnded)

    -- Setup context actions
    InputController.SetupContextActions()

    print("[InputController] Initialized")
end

-- Handle input began
function InputController.OnInputBegan(input, gameProcessed)
    if gameProcessed then return end

    if input.UserInputType == Enum.UserInputType.Keyboard then
        InputController.HandleKeyPress(input.KeyCode)
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
        -- Left click handled by click detectors on plots
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
        -- Right click - deselect or context menu
        InputController.HandleRightClick()
    end
end

-- Handle input ended
function InputController.OnInputEnded(input, gameProcessed)
    -- Handle key release if needed
end

-- Handle key press
function InputController.HandleKeyPress(keyCode)
    local PlayerGui = player:WaitForChild("PlayerGui")
    local gui = PlayerGui:FindFirstChild("GUI")

    if keyCode == KeyBindings.OpenShop then
        InputController.ToggleShop()
    elseif keyCode == KeyBindings.OpenInventory then
        InputController.ToggleInventory()
    elseif keyCode == KeyBindings.OpenEvents then
        InputController.ToggleEvents()
    elseif keyCode == KeyBindings.OpenAdmin then
        InputController.ToggleAdmin()
    elseif keyCode == KeyBindings.ToggleHUD then
        InputController.ToggleHUD()
    elseif keyCode == KeyBindings.CancelAction then
        InputController.CancelCurrentAction()
    elseif keyCode == KeyBindings.QuickWater then
        InputController.QuickWater()
    elseif keyCode == KeyBindings.QuickHarvest then
        InputController.QuickHarvest()
    end
end

-- Handle right click
function InputController.HandleRightClick()
    -- Deselect current seed
    if ClientState.SelectedSeed then
        ClientState.SelectedSeed = nil
        print("[InputController] Seed deselected")
    end

    -- Deselect current plot
    if ClientState.SelectedPlot then
        ClientState.SelectedPlot = nil
    end
end

-- Toggle shop UI
function InputController.ToggleShop()
    UIState.ShopOpen = not UIState.ShopOpen
    InputController.CloseOtherUIs("Shop")

    local PlayerGui = player:WaitForChild("PlayerGui")
    local gui = PlayerGui:FindFirstChild("GUI")
    if gui then
        local shop = gui:FindFirstChild("Shop")
        if shop then
            shop.Visible = UIState.ShopOpen
            if UIState.ShopOpen then
                -- Request shop data
                local inventory = Remotes.GetShopInventory:InvokeServer("Seeds")
                -- Populate shop
            end
        end
    end
end

-- Toggle inventory UI
function InputController.ToggleInventory()
    UIState.InventoryOpen = not UIState.InventoryOpen
    InputController.CloseOtherUIs("Inventory")

    local PlayerGui = player:WaitForChild("PlayerGui")
    local gui = PlayerGui:FindFirstChild("GUI")
    if gui then
        local inventory = gui:FindFirstChild("Inventory")
        if inventory then
            inventory.Visible = UIState.InventoryOpen
            if UIState.InventoryOpen then
                -- Request inventory data
                local data = Remotes.GetInventory:InvokeServer()
                -- Populate inventory
            end
        end
    end
end

-- Toggle events UI
function InputController.ToggleEvents()
    UIState.EventsOpen = not UIState.EventsOpen
    InputController.CloseOtherUIs("Events")

    local PlayerGui = player:WaitForChild("PlayerGui")
    local gui = PlayerGui:FindFirstChild("GUI")
    if gui then
        local events = gui:FindFirstChild("EventsPanel")
        if events then
            events.Visible = UIState.EventsOpen
        end
    end
end

-- Toggle admin panel
function InputController.ToggleAdmin()
    -- Check if player is admin first
    local adminData = Remotes.GetAdminPanelData:InvokeServer()
    if not adminData then
        return -- Not an admin
    end

    UIState.AdminOpen = not UIState.AdminOpen
    InputController.CloseOtherUIs("Admin")

    local PlayerGui = player:WaitForChild("PlayerGui")
    local gui = PlayerGui:FindFirstChild("GUI")
    if gui then
        local admin = gui:FindFirstChild("AdminPanel")
        if admin then
            admin.Visible = UIState.AdminOpen
            if UIState.AdminOpen then
                InputController.PopulateAdminPanel(adminData)
            end
        end
    end
end

-- Toggle HUD visibility
function InputController.ToggleHUD()
    UIState.HUDVisible = not UIState.HUDVisible

    local PlayerGui = player:WaitForChild("PlayerGui")
    local gui = PlayerGui:FindFirstChild("GUI")
    if gui then
        local hud = gui:FindFirstChild("HUD")
        if hud then
            hud.Visible = UIState.HUDVisible
        end
    end
end

-- Close other UI panels
function InputController.CloseOtherUIs(except)
    local PlayerGui = player:WaitForChild("PlayerGui")
    local gui = PlayerGui:FindFirstChild("GUI")
    if not gui then return end

    local panels = {"Shop", "Inventory", "EventsPanel", "AdminPanel"}

    for _, panelName in ipairs(panels) do
        if panelName ~= except then
            local panel = gui:FindFirstChild(panelName)
            if panel then
                panel.Visible = false
            end
        end
    end

    UIState.ShopOpen = except == "Shop" and UIState.ShopOpen
    UIState.InventoryOpen = except == "Inventory" and UIState.InventoryOpen
    UIState.EventsOpen = except == "EventsPanel" and UIState.EventsOpen
    UIState.AdminOpen = except == "AdminPanel" and UIState.AdminOpen
end

-- Cancel current action
function InputController.CancelCurrentAction()
    ClientState.SelectedSeed = nil
    ClientState.SelectedPlot = nil

    -- Close all UI panels
    UIState.ShopOpen = false
    UIState.InventoryOpen = false
    UIState.EventsOpen = false
    UIState.AdminOpen = false

    local PlayerGui = player:WaitForChild("PlayerGui")
    local gui = PlayerGui:FindFirstChild("GUI")
    if gui then
        local panels = {"Shop", "Inventory", "EventsPanel", "AdminPanel"}
        for _, panelName in ipairs(panels) do
            local panel = gui:FindFirstChild(panelName)
            if panel then
                panel.Visible = false
            end
        end
    end
end

-- Quick water all plants that need water
function InputController.QuickWater()
    if not ClientState.PlayerData or not ClientState.PlayerData.Farm.Plots then
        return
    end

    for plotId, plotData in pairs(ClientState.PlayerData.Farm.Plots) do
        if plotData.State == "Planted" and plotData.NeedsWater then
            Remotes.WaterPlant:FireServer(plotId)
        end
    end
end

-- Quick harvest all ready plants
function InputController.QuickHarvest()
    if not ClientState.PlayerData or not ClientState.PlayerData.Farm.Plots then
        return
    end

    local Shared = ReplicatedStorage:WaitForChild("Shared")
    local Constants = require(Shared:WaitForChild("Constants"))

    for plotId, plotData in pairs(ClientState.PlayerData.Farm.Plots) do
        if plotData.GrowthStage == Constants.GrowthState.HARVESTABLE then
            Remotes.HarvestPlant:FireServer(plotId)
        end
    end
end

-- Setup context actions for mobile/gamepad
function InputController.SetupContextActions()
    -- Water action
    ContextActionService:BindAction(
        "WaterPlant",
        function(actionName, inputState, inputObject)
            if inputState == Enum.UserInputState.Begin then
                if ClientState.SelectedPlot then
                    Remotes.WaterPlant:FireServer(ClientState.SelectedPlot)
                end
            end
        end,
        true, -- Create touch button
        Enum.KeyCode.W
    )

    -- Harvest action
    ContextActionService:BindAction(
        "HarvestPlant",
        function(actionName, inputState, inputObject)
            if inputState == Enum.UserInputState.Begin then
                if ClientState.SelectedPlot then
                    Remotes.HarvestPlant:FireServer(ClientState.SelectedPlot)
                end
            end
        end,
        true,
        Enum.KeyCode.F
    )
end

-- Populate admin panel with data
function InputController.PopulateAdminPanel(adminData)
    local PlayerGui = player:WaitForChild("PlayerGui")
    local gui = PlayerGui:FindFirstChild("GUI")
    if not gui then return end

    local admin = gui:FindFirstChild("AdminPanel")
    if not admin then return end

    -- Populate permission level
    local permLabel = admin:FindFirstChild("PermissionLabel")
    if permLabel then
        local levels = {"None", "Moderator", "Admin", "Super Admin", "Owner"}
        permLabel.Text = "Permission: " .. (levels[adminData.PermissionLevel + 1] or "Unknown")
    end

    -- Populate game settings
    local settingsFrame = admin:FindFirstChild("Settings")
    if settingsFrame then
        for setting, value in pairs(adminData.GameSettings) do
            local settingLabel = settingsFrame:FindFirstChild(setting)
            if settingLabel then
                settingLabel.Text = setting .. ": " .. tostring(value)
            end
        end
    end

    -- Populate active events
    local eventsFrame = admin:FindFirstChild("ActiveEvents")
    if eventsFrame then
        -- Clear existing
        for _, child in ipairs(eventsFrame:GetChildren()) do
            if child:IsA("TextLabel") then
                child:Destroy()
            end
        end

        for i, event in ipairs(adminData.ActiveEvents) do
            local label = Instance.new("TextLabel")
            label.Text = event.Name or event.EventId
            label.Size = UDim2.new(1, 0, 0, 20)
            label.Position = UDim2.new(0, 0, 0, (i-1) * 25)
            label.BackgroundTransparency = 1
            label.TextColor3 = Color3.fromRGB(255, 255, 255)
            label.Parent = eventsFrame
        end
    end

    -- Populate current multipliers
    local multiplierFrame = admin:FindFirstChild("Multipliers")
    if multiplierFrame then
        for key, value in pairs(adminData.CurrentMultipliers) do
            local label = multiplierFrame:FindFirstChild(key .. "Label")
            if label then
                label.Text = key .. ": x" .. string.format("%.2f", value)
            end
        end
    end
end

-- Get current UI state
function InputController.GetUIState()
    return UIState
end

return InputController
