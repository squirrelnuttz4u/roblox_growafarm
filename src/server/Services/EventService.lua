--[[
    EventService.lua
    Handles event progression, rewards, and limited edition items
]]

local Players = game:GetService("Players")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local EventsData = require(game.ReplicatedStorage.Shared.Data.EventsData)
local AdminConfig = require(game.ReplicatedStorage.Shared.Data.AdminConfig)

local EventService = {}
EventService.__index = EventService

-- Dependencies
local DataService

-- Community progress for global objectives
local CommunityProgress = {}

-- Initialize the service
function EventService.Initialize(dataService)
    DataService = dataService

    -- Check for expired events periodically
    task.spawn(function()
        while true do
            task.wait(60) -- Check every minute
            EventService.CheckEventExpiration()
        end
    end)

    print("[EventService] Initialized")
end

-- Check and handle expired events
function EventService.CheckEventExpiration()
    local currentTime = os.time()

    for _, event in ipairs(AdminConfig.ActiveEvents) do
        if event.IsActive and event.EndTime and currentTime > event.EndTime then
            event.IsActive = false

            -- Notify all players
            local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
            if remotes then
                local eventRemote = remotes:FindFirstChild("EventEnded")
                if eventRemote then
                    eventRemote:FireAllClients(event.EventId)
                end
            end
        end
    end
end

-- Get all currently active events for a player
function EventService.GetActiveEvents(player)
    local data = DataService.GetPlayerData(player)
    local activeEvents = AdminConfig.GetActiveEvents()
    local playerLevel = data and data.Level or 1

    local result = {}
    for _, event in ipairs(activeEvents) do
        if not event.LevelRequired or playerLevel >= event.LevelRequired then
            local playerProgress = EventService.GetPlayerEventProgress(player, event.EventId)
            table.insert(result, {
                Event = event,
                Progress = playerProgress,
            })
        end
    end

    -- Also include predefined events that match current date
    -- (This would normally check against actual dates)

    return result
end

-- Get player's progress for an event
function EventService.GetPlayerEventProgress(player, eventId)
    local data = DataService.GetPlayerData(player)
    if not data then return nil end

    if not data.EventProgress[eventId] then
        data.EventProgress[eventId] = {
            Objectives = {},
            Points = 0,
            RewardsClaimed = {},
            StartedAt = os.time(),
        }
    end

    return data.EventProgress[eventId]
end

-- Update objective progress
function EventService.UpdateObjectiveProgress(player, eventId, objectiveId, amount)
    local data = DataService.GetPlayerData(player)
    if not data then return false end

    local progress = EventService.GetPlayerEventProgress(player, eventId)
    if not progress then return false end

    -- Get event info
    local event = EventService.GetEventById(eventId)
    if not event then return false end

    -- Find objective
    local objective = nil
    for _, obj in ipairs(event.Objectives or {}) do
        if obj.Id == objectiveId then
            objective = obj
            break
        end
    end

    if not objective then return false end

    -- Update progress
    progress.Objectives[objectiveId] = (progress.Objectives[objectiveId] or 0) + amount

    -- Check if objective completed
    if progress.Objectives[objectiveId] >= objective.Target then
        progress.Objectives[objectiveId] = objective.Target

        -- Check if this is first completion
        if not progress.RewardsClaimed[objectiveId] then
            -- Award objective reward
            if objective.Reward then
                EventService.GiveReward(player, objective.Reward)
                progress.RewardsClaimed[objectiveId] = true

                -- Notify player
                local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
                if remotes then
                    local notifyEvent = remotes:FindFirstChild(Constants.Remotes.SHOW_NOTIFICATION)
                    if notifyEvent then
                        notifyEvent:FireClient(player, "Objective Complete!", objective.Description, "success")
                    end
                end
            end

            -- Add points
            progress.Points = progress.Points + (objective.Points or 10)

            -- Check milestone rewards
            EventService.CheckMilestoneRewards(player, eventId)
        end
    end

    -- Update global/community progress if applicable
    if objective.IsGlobal then
        EventService.UpdateCommunityProgress(eventId, objectiveId, amount)
    end

    return true
end

-- Check and award milestone rewards
function EventService.CheckMilestoneRewards(player, eventId)
    local event = EventService.GetEventById(eventId)
    if not event or not event.MilestoneRewards then return end

    local progress = EventService.GetPlayerEventProgress(player, eventId)
    if not progress then return end

    for _, milestone in ipairs(event.MilestoneRewards) do
        if progress.Points >= milestone.Points then
            local milestoneKey = "milestone_" .. milestone.Points
            if not progress.RewardsClaimed[milestoneKey] then
                EventService.GiveReward(player, milestone.Reward)
                progress.RewardsClaimed[milestoneKey] = true

                -- Notify player
                local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
                if remotes then
                    local notifyEvent = remotes:FindFirstChild(Constants.Remotes.SHOW_NOTIFICATION)
                    if notifyEvent then
                        notifyEvent:FireClient(player, "Milestone Reached!", milestone.Points .. " points!", "success")
                    end
                end
            end
        end
    end
end

-- Give reward to player
function EventService.GiveReward(player, reward)
    if reward.Coins then
        DataService.AddCurrency(player, Constants.Currency.COINS, reward.Coins)
    end

    if reward.Gems then
        DataService.AddCurrency(player, Constants.Currency.GEMS, reward.Gems)
    end

    if reward.ItemId then
        -- Determine item type and add to inventory
        DataService.AddToInventory(player, "Equipment", reward.ItemId, 1)
    end

    if reward.SeedId then
        DataService.AddToInventory(player, "Seeds", reward.SeedId, reward.SeedAmount or 1)
    end

    if reward.Experience then
        DataService.AddExperience(player, reward.Experience)
    end
end

-- Update community progress
function EventService.UpdateCommunityProgress(eventId, objectiveId, amount)
    local key = eventId .. "_" .. objectiveId

    if not CommunityProgress[key] then
        CommunityProgress[key] = 0
    end

    CommunityProgress[key] = CommunityProgress[key] + amount

    -- Check if community goal reached
    local event = EventService.GetEventById(eventId)
    if event then
        for _, objective in ipairs(event.Objectives or {}) do
            if objective.Id == objectiveId and objective.IsGlobal then
                if CommunityProgress[key] >= objective.Target then
                    -- Award all online players
                    if objective.Reward and objective.Reward.AllPlayers then
                        for _, player in ipairs(Players:GetPlayers()) do
                            EventService.GiveReward(player, objective.Reward)
                        end

                        -- Broadcast
                        local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
                        if remotes then
                            local notifyEvent = remotes:FindFirstChild(Constants.Remotes.SHOW_NOTIFICATION)
                            if notifyEvent then
                                for _, player in ipairs(Players:GetPlayers()) do
                                    notifyEvent:FireClient(player, "Community Goal Reached!", "Everyone gets a reward!", "success")
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

-- Get community progress
function EventService.GetCommunityProgress(eventId, objectiveId)
    local key = eventId .. "_" .. objectiveId
    return CommunityProgress[key] or 0
end

-- Get event by ID (checks both predefined and admin-created)
function EventService.GetEventById(eventId)
    -- Check predefined events
    local predefinedEvent = EventsData.GetEvent(eventId)
    if predefinedEvent then
        return predefinedEvent
    end

    -- Check admin-created events
    for _, event in ipairs(AdminConfig.ActiveEvents) do
        if event.EventId == eventId then
            return event
        end
    end

    return nil
end

-- Claim event reward (called by player)
function EventService.ClaimReward(player, eventId, rewardId)
    local progress = EventService.GetPlayerEventProgress(player, eventId)
    if not progress then
        return false, "Event not found"
    end

    if progress.RewardsClaimed[rewardId] then
        return false, "Reward already claimed"
    end

    -- Find and validate reward
    local event = EventService.GetEventById(eventId)
    if not event then
        return false, "Event not found"
    end

    -- Check objectives
    for _, objective in ipairs(event.Objectives or {}) do
        if objective.Id == rewardId then
            if (progress.Objectives[rewardId] or 0) >= objective.Target then
                EventService.GiveReward(player, objective.Reward)
                progress.RewardsClaimed[rewardId] = true
                return true, "Reward claimed!"
            else
                return false, "Objective not complete"
            end
        end
    end

    -- Check milestones
    for _, milestone in ipairs(event.MilestoneRewards or {}) do
        local milestoneKey = "milestone_" .. milestone.Points
        if milestoneKey == rewardId then
            if progress.Points >= milestone.Points then
                EventService.GiveReward(player, milestone.Reward)
                progress.RewardsClaimed[rewardId] = true
                return true, "Milestone reward claimed!"
            else
                return false, "Not enough points"
            end
        end
    end

    return false, "Reward not found"
end

-- Purchase limited edition item
function EventService.PurchaseLimitedItem(player, itemId)
    local item = EventsData.GetLimitedItem(itemId)
    if not item then
        return false, "Item not found"
    end

    -- Check if event is active
    local event = EventService.GetEventById(item.EventId)
    if not event then
        return false, "Event not active"
    end

    -- Check player limit
    local data = DataService.GetPlayerData(player)
    if not data then
        return false, "Data not loaded"
    end

    local ownedCount = DataService.GetInventoryCount(player, "Equipment", itemId)
    if ownedCount >= (item.PlayerLimit or 1) then
        return false, "You already own the maximum amount"
    end

    -- Check price
    if not DataService.HasCurrency(player, item.Currency, item.Price) then
        return false, "Not enough " .. item.Currency
    end

    -- Process purchase
    DataService.RemoveCurrency(player, item.Currency, item.Price)
    DataService.AddToInventory(player, "Equipment", itemId, 1)

    return true, {
        ItemName = item.Name,
        Price = item.Price,
        Currency = item.Currency,
    }
end

-- Auto-track event progress based on game actions
function EventService.TrackAction(player, actionType, details)
    local activeEvents = AdminConfig.GetActiveEvents()

    for _, event in ipairs(activeEvents) do
        for _, objective in ipairs(event.Objectives or {}) do
            -- Match action to objective
            if actionType == "harvest" and string.find(objective.Id, "harvest") then
                EventService.UpdateObjectiveProgress(player, event.EventId, objective.Id, details.amount or 1)
            elseif actionType == "plant" and string.find(objective.Id, "plant") then
                EventService.UpdateObjectiveProgress(player, event.EventId, objective.Id, details.amount or 1)
            elseif actionType == "earn_coins" and string.find(objective.Id, "earn") then
                EventService.UpdateObjectiveProgress(player, event.EventId, objective.Id, details.amount or 0)
            end
        end
    end
end

return EventService
