--[[
    UIController.lua
    Handles all UI updates and interactions
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

local UIController = {}
UIController.__index = UIController

-- References
local ClientState
local Remotes
local MainGui
local NotificationQueue = {}
local IsShowingNotification = false

-- Initialize
function UIController.Initialize(clientState, remotes)
    ClientState = clientState
    Remotes = remotes

    -- Wait for GUI to load
    local GuiFolder = PlayerGui:WaitForChild("GUI")

    print("[UIController] Initialized")
end

-- Called when player data is loaded
function UIController.OnDataLoaded(data)
    UIController.UpdateCurrency(data.Coins, data.Gems)
    UIController.UpdateLevel(data.Level, data.Experience)
    UIController.UpdateInventory(data.Inventory)
end

-- Update currency display
function UIController.UpdateCurrency(coins, gems)
    local hud = PlayerGui:FindFirstChild("GUI")
    if hud then
        local hudFrame = hud:FindFirstChild("HUD")
        if hudFrame then
            local coinsLabel = hudFrame:FindFirstChild("CoinsLabel")
            local gemsLabel = hudFrame:FindFirstChild("GemsLabel")

            if coinsLabel then
                coinsLabel.Text = UIController.FormatNumber(coins) .. " Coins"
            end
            if gemsLabel then
                gemsLabel.Text = UIController.FormatNumber(gems) .. " Gems"
            end
        end
    end
end

-- Update level display
function UIController.UpdateLevel(level, experience)
    local hud = PlayerGui:FindFirstChild("GUI")
    if hud then
        local hudFrame = hud:FindFirstChild("HUD")
        if hudFrame then
            local levelLabel = hudFrame:FindFirstChild("LevelLabel")
            if levelLabel then
                levelLabel.Text = "Level " .. level
            end
        end
    end
end

-- Update inventory display
function UIController.UpdateInventory(inventory)
    -- Update inventory UI
    -- This would populate the inventory grid with items
end

-- Update equipment display
function UIController.UpdateEquipment(slotType, equipmentId)
    local hud = PlayerGui:FindFirstChild("GUI")
    if hud then
        local equipmentFrame = hud:FindFirstChild("Equipment")
        if equipmentFrame then
            local slot = equipmentFrame:FindFirstChild(slotType .. "Slot")
            if slot then
                -- Update slot icon based on equipment
                if equipmentId then
                    slot.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
                else
                    slot.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
                end
            end
        end
    end
end

-- Update plot UI
function UIController.UpdatePlotUI(plotId, plotData)
    -- Update the visual state of a plot in the world
    -- This would be handled by FarmController for 3D updates
end

-- Update events display
function UIController.UpdateEvents(events)
    local hud = PlayerGui:FindFirstChild("GUI")
    if hud then
        local eventsFrame = hud:FindFirstChild("Events")
        if eventsFrame then
            -- Clear existing event displays
            for _, child in ipairs(eventsFrame:GetChildren()) do
                if child:IsA("Frame") then
                    child:Destroy()
                end
            end

            -- Add event displays
            for i, eventData in ipairs(events) do
                local eventFrame = Instance.new("Frame")
                eventFrame.Name = "Event_" .. eventData.Event.EventId
                eventFrame.Size = UDim2.new(1, 0, 0, 40)
                eventFrame.Position = UDim2.new(0, 0, 0, (i - 1) * 45)
                eventFrame.BackgroundColor3 = eventData.Event.ThemeColor or Color3.fromRGB(50, 50, 50)
                eventFrame.Parent = eventsFrame

                local nameLabel = Instance.new("TextLabel")
                nameLabel.Text = eventData.Event.Name
                nameLabel.Size = UDim2.new(1, 0, 1, 0)
                nameLabel.BackgroundTransparency = 1
                nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                nameLabel.Parent = eventFrame
            end
        end
    end
end

-- Update multipliers display
function UIController.UpdateMultipliers(multipliers)
    local hud = PlayerGui:FindFirstChild("GUI")
    if hud then
        local multipliersFrame = hud:FindFirstChild("Multipliers")
        if multipliersFrame then
            for key, value in pairs(multipliers) do
                local label = multipliersFrame:FindFirstChild(key .. "Label")
                if label then
                    if value > 1 then
                        label.Text = key .. ": x" .. string.format("%.1f", value)
                        label.TextColor3 = Color3.fromRGB(0, 255, 0)
                    else
                        label.Text = key .. ": x1"
                        label.TextColor3 = Color3.fromRGB(255, 255, 255)
                    end
                end
            end
        end
    end
end

-- Show notification
function UIController.ShowNotification(title, message, notificationType)
    table.insert(NotificationQueue, {
        Title = title,
        Message = message,
        Type = notificationType,
    })

    if not IsShowingNotification then
        UIController.ProcessNotificationQueue()
    end
end

function UIController.ProcessNotificationQueue()
    if #NotificationQueue == 0 then
        IsShowingNotification = false
        return
    end

    IsShowingNotification = true
    local notification = table.remove(NotificationQueue, 1)

    -- Create notification UI
    local notificationFrame = Instance.new("Frame")
    notificationFrame.Name = "Notification"
    notificationFrame.Size = UDim2.new(0, 300, 0, 80)
    notificationFrame.Position = UDim2.new(1, 10, 0.8, 0)
    notificationFrame.AnchorPoint = Vector2.new(0, 0.5)
    notificationFrame.BackgroundTransparency = 0.1

    -- Set color based on type
    local colors = {
        success = Color3.fromRGB(46, 204, 113),
        error = Color3.fromRGB(231, 76, 60),
        info = Color3.fromRGB(52, 152, 219),
        event = Color3.fromRGB(155, 89, 182),
    }
    notificationFrame.BackgroundColor3 = colors[notification.Type] or colors.info

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = notificationFrame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -20, 0, 25)
    titleLabel.Position = UDim2.new(0, 10, 0, 5)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = notification.Title
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 18
    titleLabel.Parent = notificationFrame

    local messageLabel = Instance.new("TextLabel")
    messageLabel.Name = "Message"
    messageLabel.Size = UDim2.new(1, -20, 0, 40)
    messageLabel.Position = UDim2.new(0, 10, 0, 30)
    messageLabel.BackgroundTransparency = 1
    messageLabel.Text = notification.Message
    messageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    messageLabel.TextXAlignment = Enum.TextXAlignment.Left
    messageLabel.TextWrapped = true
    messageLabel.Font = Enum.Font.Gotham
    messageLabel.TextSize = 14
    messageLabel.Parent = notificationFrame

    notificationFrame.Parent = PlayerGui

    -- Animate in
    local tweenIn = TweenService:Create(notificationFrame, TweenInfo.new(0.3), {
        Position = UDim2.new(1, -310, 0.8, 0)
    })
    tweenIn:Play()

    -- Wait and animate out
    task.delay(3, function()
        local tweenOut = TweenService:Create(notificationFrame, TweenInfo.new(0.3), {
            Position = UDim2.new(1, 10, 0.8, 0)
        })
        tweenOut:Play()
        tweenOut.Completed:Connect(function()
            notificationFrame:Destroy()
            UIController.ProcessNotificationQueue()
        end)
    end)
end

-- Format number with commas
function UIController.FormatNumber(number)
    local formatted = tostring(number)
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
        if k == 0 then break end
    end
    return formatted
end

-- Open shop UI
function UIController.OpenShop(category)
    -- Request shop inventory from server
    local inventory = Remotes.GetShopInventory:InvokeServer(category)
    UIController.PopulateShop(inventory, category)
end

-- Populate shop with items
function UIController.PopulateShop(inventory, category)
    local shopFrame = PlayerGui:FindFirstChild("GUI")
    if not shopFrame then return end

    local shop = shopFrame:FindFirstChild("Shop")
    if not shop then return end

    local itemsContainer = shop:FindFirstChild("Items")
    if not itemsContainer then return end

    -- Clear existing items
    for _, child in ipairs(itemsContainer:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    -- Add items
    for i, item in ipairs(inventory) do
        local itemFrame = Instance.new("Frame")
        itemFrame.Name = item.Id
        itemFrame.Size = UDim2.new(0, 150, 0, 180)
        itemFrame.BackgroundColor3 = item.Rarity and item.Rarity.Color or Color3.fromRGB(60, 60, 60)
        itemFrame.Parent = itemsContainer

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Text = item.Name
        nameLabel.Size = UDim2.new(1, 0, 0, 25)
        nameLabel.BackgroundTransparency = 1
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.Parent = itemFrame

        local priceLabel = Instance.new("TextLabel")
        priceLabel.Text = UIController.FormatNumber(item.Price) .. " " .. (item.Currency or "Coins")
        priceLabel.Size = UDim2.new(1, 0, 0, 20)
        priceLabel.Position = UDim2.new(0, 0, 1, -45)
        priceLabel.BackgroundTransparency = 1
        priceLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
        priceLabel.Parent = itemFrame

        local buyButton = Instance.new("TextButton")
        buyButton.Text = item.Owned and "Owned" or "Buy"
        buyButton.Size = UDim2.new(0.8, 0, 0, 30)
        buyButton.Position = UDim2.new(0.1, 0, 1, -35)
        buyButton.BackgroundColor3 = item.Owned and Color3.fromRGB(100, 100, 100) or Color3.fromRGB(46, 204, 113)
        buyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        buyButton.Parent = itemFrame

        if not item.Owned then
            buyButton.MouseButton1Click:Connect(function()
                if category == "Seeds" then
                    Remotes.BuySeeds:FireServer(item.Id, 1)
                elseif category == "Equipment" then
                    Remotes.BuyEquipment:FireServer(item.Id)
                elseif category == "Storage" then
                    Remotes.BuyStorage:FireServer(item.Id)
                end
            end)
        end
    end
end

-- Open inventory UI
function UIController.OpenInventory()
    local inventoryData = Remotes.GetInventory:InvokeServer()
    if inventoryData then
        UIController.PopulateInventory(inventoryData)
    end
end

-- Populate inventory
function UIController.PopulateInventory(inventoryData)
    -- Implementation for inventory UI population
end

return UIController
