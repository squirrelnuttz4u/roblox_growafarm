--[[
    GUI Initialization Script
    Creates and sets up all UI elements for Grow A Farm
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- Wait for modules
local MainGUI = require(script.Parent:WaitForChild("MainGUI"))

-- Create the main GUI
local screenGui = MainGUI.Create()

-- Wait for remotes
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

-- Connect UI buttons to remotes
local function setupButtonConnections()
    local hud = screenGui:FindFirstChild("HUD")
    if hud then
        local menuButtons = hud:FindFirstChild("MenuButtons")
        if menuButtons then
            local shopBtn = menuButtons:FindFirstChild("ShopBtn")
            local invBtn = menuButtons:FindFirstChild("InventoryBtn")
            local eventsBtn = menuButtons:FindFirstChild("EventsBtn")

            if shopBtn then
                shopBtn.MouseButton1Click:Connect(function()
                    local shop = screenGui:FindFirstChild("Shop")
                    if shop then
                        shop.Visible = not shop.Visible
                    end
                end)
            end

            if invBtn then
                invBtn.MouseButton1Click:Connect(function()
                    local inventory = screenGui:FindFirstChild("Inventory")
                    if inventory then
                        inventory.Visible = not inventory.Visible
                    end
                end)
            end

            if eventsBtn then
                eventsBtn.MouseButton1Click:Connect(function()
                    local events = screenGui:FindFirstChild("EventsPanel")
                    if events then
                        events.Visible = not events.Visible
                    end
                end)
            end
        end
    end

    -- Setup close buttons for all panels
    local panels = {"Shop", "Inventory", "EventsPanel", "AdminPanel", "SeedSelection"}
    for _, panelName in ipairs(panels) do
        local panel = screenGui:FindFirstChild(panelName)
        if panel then
            local closeBtn = panel:FindFirstChild("CloseBtn")
            if closeBtn then
                closeBtn.MouseButton1Click:Connect(function()
                    panel.Visible = false
                end)
            end
        end
    end

    -- Setup shop category tabs
    local shop = screenGui:FindFirstChild("Shop")
    if shop then
        local tabs = shop:FindFirstChild("Tabs")
        if tabs then
            for _, tab in ipairs(tabs:GetChildren()) do
                if tab:IsA("TextButton") then
                    tab.MouseButton1Click:Connect(function()
                        local category = tab.Name:gsub("Tab", "")
                        local inventory = Remotes.GetShopInventory:InvokeServer(category)
                        -- Update shop items
                        updateShopItems(inventory, category)
                    end)
                end
            end
        end
    end
end

-- Update shop items display
local function updateShopItems(inventory, category)
    local shop = screenGui:FindFirstChild("Shop")
    if not shop then return end

    local itemsContainer = shop:FindFirstChild("Items")
    if not itemsContainer then return end

    -- Clear existing items
    for _, child in ipairs(itemsContainer:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    -- Add new items
    for _, item in ipairs(inventory or {}) do
        local itemFrame = Instance.new("Frame")
        itemFrame.Name = item.Id
        itemFrame.Size = UDim2.new(0, 150, 0, 180)
        itemFrame.BackgroundColor3 = item.Rarity and item.Rarity.Color or Color3.fromRGB(60, 60, 60)
        itemFrame.Parent = itemsContainer

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = itemFrame

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "Name"
        nameLabel.Size = UDim2.new(1, -10, 0, 30)
        nameLabel.Position = UDim2.new(0, 5, 0, 5)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = item.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 14
        nameLabel.TextWrapped = true
        nameLabel.Parent = itemFrame

        local priceLabel = Instance.new("TextLabel")
        priceLabel.Name = "Price"
        priceLabel.Size = UDim2.new(1, 0, 0, 20)
        priceLabel.Position = UDim2.new(0, 0, 1, -55)
        priceLabel.BackgroundTransparency = 1
        priceLabel.Text = tostring(item.Price) .. " " .. (item.Currency or "Coins")
        priceLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
        priceLabel.Font = Enum.Font.Gotham
        priceLabel.TextSize = 12
        priceLabel.Parent = itemFrame

        local buyBtn = Instance.new("TextButton")
        buyBtn.Name = "BuyBtn"
        buyBtn.Size = UDim2.new(0.8, 0, 0, 30)
        buyBtn.Position = UDim2.new(0.1, 0, 1, -40)
        buyBtn.BackgroundColor3 = item.Owned and Color3.fromRGB(100, 100, 100) or Color3.fromRGB(46, 204, 113)
        buyBtn.Text = item.Owned and "Owned" or "Buy"
        buyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        buyBtn.Font = Enum.Font.GothamBold
        buyBtn.TextSize = 14
        buyBtn.Parent = itemFrame

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = buyBtn

        if not item.Owned then
            buyBtn.MouseButton1Click:Connect(function()
                if category == "Seeds" then
                    Remotes.BuySeeds:FireServer(item.Id, 1)
                elseif category == "Equipment" or category == "Vehicles" then
                    Remotes.BuyEquipment:FireServer(item.Id)
                elseif category == "Storage" then
                    Remotes.BuyStorage:FireServer(item.Id)
                end
            end)
        end
    end
end

-- Initialize
setupButtonConnections()

print("[GUI] Initialized successfully")
