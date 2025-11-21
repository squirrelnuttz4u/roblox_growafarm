--[[
    MainGUI.lua
    Creates and manages the main game UI
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

local MainGUI = {}

-- UI Colors
local Colors = {
    Primary = Color3.fromRGB(46, 204, 113),
    Secondary = Color3.fromRGB(52, 152, 219),
    Danger = Color3.fromRGB(231, 76, 60),
    Warning = Color3.fromRGB(241, 196, 15),
    Dark = Color3.fromRGB(44, 62, 80),
    Light = Color3.fromRGB(236, 240, 241),
    Coins = Color3.fromRGB(255, 215, 0),
    Gems = Color3.fromRGB(138, 43, 226),
}

-- Create the main screen GUI
function MainGUI.Create()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "GrowAFarmGUI"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = PlayerGui

    -- Create HUD
    MainGUI.CreateHUD(screenGui)

    -- Create Shop Panel
    MainGUI.CreateShopPanel(screenGui)

    -- Create Inventory Panel
    MainGUI.CreateInventoryPanel(screenGui)

    -- Create Events Panel
    MainGUI.CreateEventsPanel(screenGui)

    -- Create Admin Panel
    MainGUI.CreateAdminPanel(screenGui)

    -- Create Seed Selection Panel
    MainGUI.CreateSeedSelectionPanel(screenGui)

    return screenGui
end

-- Create HUD (top bar with currency, level, etc.)
function MainGUI.CreateHUD(parent)
    local hud = Instance.new("Frame")
    hud.Name = "HUD"
    hud.Size = UDim2.new(1, 0, 0, 60)
    hud.Position = UDim2.new(0, 0, 0, 0)
    hud.BackgroundColor3 = Colors.Dark
    hud.BackgroundTransparency = 0.2
    hud.BorderSizePixel = 0
    hud.Parent = parent

    -- Coins display
    local coinsFrame = Instance.new("Frame")
    coinsFrame.Name = "CoinsFrame"
    coinsFrame.Size = UDim2.new(0, 150, 0, 40)
    coinsFrame.Position = UDim2.new(0, 20, 0.5, -20)
    coinsFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    coinsFrame.BackgroundTransparency = 0.5
    coinsFrame.Parent = hud

    local coinsCorner = Instance.new("UICorner")
    coinsCorner.CornerRadius = UDim.new(0, 8)
    coinsCorner.Parent = coinsFrame

    local coinsIcon = Instance.new("TextLabel")
    coinsIcon.Name = "Icon"
    coinsIcon.Size = UDim2.new(0, 30, 0, 30)
    coinsIcon.Position = UDim2.new(0, 5, 0.5, -15)
    coinsIcon.BackgroundTransparency = 1
    coinsIcon.Text = "$"
    coinsIcon.TextColor3 = Colors.Coins
    coinsIcon.Font = Enum.Font.GothamBold
    coinsIcon.TextSize = 24
    coinsIcon.Parent = coinsFrame

    local coinsLabel = Instance.new("TextLabel")
    coinsLabel.Name = "CoinsLabel"
    coinsLabel.Size = UDim2.new(1, -40, 1, 0)
    coinsLabel.Position = UDim2.new(0, 40, 0, 0)
    coinsLabel.BackgroundTransparency = 1
    coinsLabel.Text = "0 Coins"
    coinsLabel.TextColor3 = Colors.Light
    coinsLabel.Font = Enum.Font.GothamBold
    coinsLabel.TextSize = 16
    coinsLabel.TextXAlignment = Enum.TextXAlignment.Left
    coinsLabel.Parent = coinsFrame

    -- Gems display
    local gemsFrame = coinsFrame:Clone()
    gemsFrame.Name = "GemsFrame"
    gemsFrame.Position = UDim2.new(0, 180, 0.5, -20)
    gemsFrame:FindFirstChild("Icon").Text = "◆"
    gemsFrame:FindFirstChild("Icon").TextColor3 = Colors.Gems
    gemsFrame:FindFirstChild("CoinsLabel").Name = "GemsLabel"
    gemsFrame.GemsLabel.Text = "0 Gems"
    gemsFrame.Parent = hud

    -- Level display
    local levelFrame = Instance.new("Frame")
    levelFrame.Name = "LevelFrame"
    levelFrame.Size = UDim2.new(0, 120, 0, 40)
    levelFrame.Position = UDim2.new(0.5, -60, 0.5, -20)
    levelFrame.BackgroundColor3 = Colors.Primary
    levelFrame.BackgroundTransparency = 0.3
    levelFrame.Parent = hud

    local levelCorner = Instance.new("UICorner")
    levelCorner.CornerRadius = UDim.new(0, 8)
    levelCorner.Parent = levelFrame

    local levelLabel = Instance.new("TextLabel")
    levelLabel.Name = "LevelLabel"
    levelLabel.Size = UDim2.new(1, 0, 1, 0)
    levelLabel.BackgroundTransparency = 1
    levelLabel.Text = "Level 1"
    levelLabel.TextColor3 = Colors.Light
    levelLabel.Font = Enum.Font.GothamBold
    levelLabel.TextSize = 20
    levelLabel.Parent = levelFrame

    -- Menu buttons (right side)
    local menuFrame = Instance.new("Frame")
    menuFrame.Name = "MenuButtons"
    menuFrame.Size = UDim2.new(0, 250, 0, 40)
    menuFrame.Position = UDim2.new(1, -270, 0.5, -20)
    menuFrame.BackgroundTransparency = 1
    menuFrame.Parent = hud

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.Padding = UDim.new(0, 10)
    layout.Parent = menuFrame

    local buttons = {
        { Name = "ShopBtn", Text = "Shop [B]", Color = Colors.Secondary },
        { Name = "InventoryBtn", Text = "Inv [I]", Color = Colors.Primary },
        { Name = "EventsBtn", Text = "Events [E]", Color = Colors.Warning },
    }

    for _, btnData in ipairs(buttons) do
        local btn = Instance.new("TextButton")
        btn.Name = btnData.Name
        btn.Size = UDim2.new(0, 70, 0, 35)
        btn.BackgroundColor3 = btnData.Color
        btn.Text = btnData.Text
        btn.TextColor3 = Colors.Light
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        btn.Parent = menuFrame

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = btn
    end

    -- Active multipliers display (below HUD)
    local multipliersFrame = Instance.new("Frame")
    multipliersFrame.Name = "Multipliers"
    multipliersFrame.Size = UDim2.new(0, 200, 0, 25)
    multipliersFrame.Position = UDim2.new(0, 20, 0, 65)
    multipliersFrame.BackgroundTransparency = 1
    multipliersFrame.Parent = parent

    local multipliersLayout = Instance.new("UIListLayout")
    multipliersLayout.FillDirection = Enum.FillDirection.Horizontal
    multipliersLayout.Padding = UDim.new(0, 10)
    multipliersLayout.Parent = multipliersFrame

    local multiplierTypes = {"Coins", "Exp", "Growth"}
    for _, mType in ipairs(multiplierTypes) do
        local label = Instance.new("TextLabel")
        label.Name = mType .. "Label"
        label.Size = UDim2.new(0, 60, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = mType .. ": x1"
        label.TextColor3 = Colors.Light
        label.Font = Enum.Font.Gotham
        label.TextSize = 12
        label.Parent = multipliersFrame
    end

    return hud
end

-- Create Shop Panel
function MainGUI.CreateShopPanel(parent)
    local shop = Instance.new("Frame")
    shop.Name = "Shop"
    shop.Size = UDim2.new(0.7, 0, 0.7, 0)
    shop.Position = UDim2.new(0.15, 0, 0.15, 0)
    shop.BackgroundColor3 = Colors.Dark
    shop.BackgroundTransparency = 0.1
    shop.Visible = false
    shop.Parent = parent

    local shopCorner = Instance.new("UICorner")
    shopCorner.CornerRadius = UDim.new(0, 12)
    shopCorner.Parent = shop

    -- Title
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundColor3 = Colors.Secondary
    title.Text = "FARM SHOP"
    title.TextColor3 = Colors.Light
    title.Font = Enum.Font.GothamBold
    title.TextSize = 24
    title.Parent = shop

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = title

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseBtn"
    closeBtn.Size = UDim2.new(0, 40, 0, 40)
    closeBtn.Position = UDim2.new(1, -45, 0, 5)
    closeBtn.BackgroundColor3 = Colors.Danger
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Colors.Light
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.Parent = shop

    local closeBtnCorner = Instance.new("UICorner")
    closeBtnCorner.CornerRadius = UDim.new(0, 8)
    closeBtnCorner.Parent = closeBtn

    -- Category tabs
    local tabs = Instance.new("Frame")
    tabs.Name = "Tabs"
    tabs.Size = UDim2.new(1, -20, 0, 40)
    tabs.Position = UDim2.new(0, 10, 0, 55)
    tabs.BackgroundTransparency = 1
    tabs.Parent = shop

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 5)
    tabLayout.Parent = tabs

    local categories = {"Seeds", "Equipment", "Storage", "Vehicles", "Special"}
    for _, cat in ipairs(categories) do
        local tab = Instance.new("TextButton")
        tab.Name = cat .. "Tab"
        tab.Size = UDim2.new(0, 100, 1, 0)
        tab.BackgroundColor3 = Colors.Primary
        tab.Text = cat
        tab.TextColor3 = Colors.Light
        tab.Font = Enum.Font.GothamBold
        tab.TextSize = 14
        tab.Parent = tabs

        local tabCorner = Instance.new("UICorner")
        tabCorner.CornerRadius = UDim.new(0, 6)
        tabCorner.Parent = tab
    end

    -- Items container
    local items = Instance.new("ScrollingFrame")
    items.Name = "Items"
    items.Size = UDim2.new(1, -20, 1, -110)
    items.Position = UDim2.new(0, 10, 0, 100)
    items.BackgroundTransparency = 0.8
    items.ScrollBarThickness = 8
    items.Parent = shop

    local itemsGrid = Instance.new("UIGridLayout")
    itemsGrid.CellSize = UDim2.new(0, 150, 0, 180)
    itemsGrid.CellPadding = UDim2.new(0, 10, 0, 10)
    itemsGrid.Parent = items

    return shop
end

-- Create Inventory Panel
function MainGUI.CreateInventoryPanel(parent)
    local inventory = Instance.new("Frame")
    inventory.Name = "Inventory"
    inventory.Size = UDim2.new(0.6, 0, 0.7, 0)
    inventory.Position = UDim2.new(0.2, 0, 0.15, 0)
    inventory.BackgroundColor3 = Colors.Dark
    inventory.BackgroundTransparency = 0.1
    inventory.Visible = false
    inventory.Parent = parent

    local invCorner = Instance.new("UICorner")
    invCorner.CornerRadius = UDim.new(0, 12)
    invCorner.Parent = inventory

    -- Title
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundColor3 = Colors.Primary
    title.Text = "INVENTORY"
    title.TextColor3 = Colors.Light
    title.Font = Enum.Font.GothamBold
    title.TextSize = 24
    title.Parent = inventory

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseBtn"
    closeBtn.Size = UDim2.new(0, 40, 0, 40)
    closeBtn.Position = UDim2.new(1, -45, 0, 5)
    closeBtn.BackgroundColor3 = Colors.Danger
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Colors.Light
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.Parent = inventory

    -- Items grid
    local itemsContainer = Instance.new("ScrollingFrame")
    itemsContainer.Name = "ItemsContainer"
    itemsContainer.Size = UDim2.new(1, -20, 1, -60)
    itemsContainer.Position = UDim2.new(0, 10, 0, 55)
    itemsContainer.BackgroundTransparency = 0.8
    itemsContainer.Parent = inventory

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 80, 0, 80)
    grid.CellPadding = UDim2.new(0, 5, 0, 5)
    grid.Parent = itemsContainer

    return inventory
end

-- Create Events Panel
function MainGUI.CreateEventsPanel(parent)
    local events = Instance.new("Frame")
    events.Name = "EventsPanel"
    events.Size = UDim2.new(0.5, 0, 0.6, 0)
    events.Position = UDim2.new(0.25, 0, 0.2, 0)
    events.BackgroundColor3 = Colors.Dark
    events.BackgroundTransparency = 0.1
    events.Visible = false
    events.Parent = parent

    local eventsCorner = Instance.new("UICorner")
    eventsCorner.CornerRadius = UDim.new(0, 12)
    eventsCorner.Parent = events

    -- Title
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundColor3 = Colors.Warning
    title.Text = "ACTIVE EVENTS"
    title.TextColor3 = Colors.Dark
    title.Font = Enum.Font.GothamBold
    title.TextSize = 24
    title.Parent = events

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseBtn"
    closeBtn.Size = UDim2.new(0, 40, 0, 40)
    closeBtn.Position = UDim2.new(1, -45, 0, 5)
    closeBtn.BackgroundColor3 = Colors.Danger
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Colors.Light
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.Parent = events

    -- Events list
    local eventsList = Instance.new("ScrollingFrame")
    eventsList.Name = "EventsList"
    eventsList.Size = UDim2.new(1, -20, 1, -60)
    eventsList.Position = UDim2.new(0, 10, 0, 55)
    eventsList.BackgroundTransparency = 0.8
    eventsList.Parent = events

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.Parent = eventsList

    return events
end

-- Create Admin Panel
function MainGUI.CreateAdminPanel(parent)
    local admin = Instance.new("Frame")
    admin.Name = "AdminPanel"
    admin.Size = UDim2.new(0.8, 0, 0.8, 0)
    admin.Position = UDim2.new(0.1, 0, 0.1, 0)
    admin.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    admin.BackgroundTransparency = 0.05
    admin.Visible = false
    admin.Parent = parent

    local adminCorner = Instance.new("UICorner")
    adminCorner.CornerRadius = UDim.new(0, 12)
    adminCorner.Parent = admin

    -- Title
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundColor3 = Color3.fromRGB(139, 0, 0)
    title.Text = "ADMIN CONTROL PANEL"
    title.TextColor3 = Colors.Light
    title.Font = Enum.Font.GothamBold
    title.TextSize = 24
    title.Parent = admin

    -- Permission level display
    local permLabel = Instance.new("TextLabel")
    permLabel.Name = "PermissionLabel"
    permLabel.Size = UDim2.new(0, 200, 0, 30)
    permLabel.Position = UDim2.new(0, 10, 0, 55)
    permLabel.BackgroundTransparency = 1
    permLabel.Text = "Permission: Unknown"
    permLabel.TextColor3 = Colors.Warning
    permLabel.Font = Enum.Font.GothamBold
    permLabel.TextSize = 14
    permLabel.TextXAlignment = Enum.TextXAlignment.Left
    permLabel.Parent = admin

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseBtn"
    closeBtn.Size = UDim2.new(0, 40, 0, 40)
    closeBtn.Position = UDim2.new(1, -45, 0, 5)
    closeBtn.BackgroundColor3 = Colors.Danger
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Colors.Light
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.Parent = admin

    -- Tabs for different admin functions
    local tabsFrame = Instance.new("Frame")
    tabsFrame.Name = "AdminTabs"
    tabsFrame.Size = UDim2.new(0, 150, 1, -100)
    tabsFrame.Position = UDim2.new(0, 10, 0, 90)
    tabsFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    tabsFrame.Parent = admin

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.Padding = UDim.new(0, 5)
    tabLayout.Parent = tabsFrame

    local adminTabs = {
        "Game Settings",
        "Price Override",
        "Events",
        "Custom Items",
        "Player Mgmt",
        "Logs"
    }

    for _, tabName in ipairs(adminTabs) do
        local tab = Instance.new("TextButton")
        tab.Name = tabName:gsub(" ", "") .. "Tab"
        tab.Size = UDim2.new(1, 0, 0, 35)
        tab.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        tab.Text = tabName
        tab.TextColor3 = Colors.Light
        tab.Font = Enum.Font.Gotham
        tab.TextSize = 12
        tab.Parent = tabsFrame
    end

    -- Content area
    local contentArea = Instance.new("Frame")
    contentArea.Name = "ContentArea"
    contentArea.Size = UDim2.new(1, -180, 1, -100)
    contentArea.Position = UDim2.new(0, 170, 0, 90)
    contentArea.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    contentArea.Parent = admin

    return admin
end

-- Create Seed Selection Panel
function MainGUI.CreateSeedSelectionPanel(parent)
    local seedPanel = Instance.new("Frame")
    seedPanel.Name = "SeedSelection"
    seedPanel.Size = UDim2.new(0, 300, 0, 400)
    seedPanel.Position = UDim2.new(0, 10, 0.5, -200)
    seedPanel.BackgroundColor3 = Colors.Dark
    seedPanel.BackgroundTransparency = 0.1
    seedPanel.Visible = false
    seedPanel.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = seedPanel

    -- Title
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 35)
    title.BackgroundColor3 = Colors.Primary
    title.Text = "Select Seed"
    title.TextColor3 = Colors.Light
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.Parent = seedPanel

    -- Seeds list
    local seedsList = Instance.new("ScrollingFrame")
    seedsList.Name = "SeedsList"
    seedsList.Size = UDim2.new(1, -10, 1, -45)
    seedsList.Position = UDim2.new(0, 5, 0, 40)
    seedsList.BackgroundTransparency = 1
    seedsList.Parent = seedPanel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.Parent = seedsList

    return seedPanel
end

return MainGUI
