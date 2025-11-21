--[[
    TimeUtils.lua
    Utility functions for time operations
]]

local TimeUtils = {}

-- Format seconds into readable time string
function TimeUtils.FormatTime(seconds)
    if seconds < 60 then
        return math.floor(seconds) .. "s"
    elseif seconds < 3600 then
        local minutes = math.floor(seconds / 60)
        local secs = math.floor(seconds % 60)
        return string.format("%dm %ds", minutes, secs)
    elseif seconds < 86400 then
        local hours = math.floor(seconds / 3600)
        local minutes = math.floor((seconds % 3600) / 60)
        return string.format("%dh %dm", hours, minutes)
    else
        local days = math.floor(seconds / 86400)
        local hours = math.floor((seconds % 86400) / 3600)
        return string.format("%dd %dh", days, hours)
    end
end

-- Format remaining time until timestamp
function TimeUtils.FormatRemaining(endTimestamp)
    local remaining = endTimestamp - os.time()
    if remaining <= 0 then
        return "Ended"
    end
    return TimeUtils.FormatTime(remaining)
end

-- Get current season based on date
function TimeUtils.GetCurrentSeason()
    local date = os.date("*t")
    local month = date.month

    if month >= 3 and month <= 5 then
        return "Spring"
    elseif month >= 6 and month <= 8 then
        return "Summer"
    elseif month >= 9 and month <= 11 then
        return "Fall"
    else
        return "Winter"
    end
end

-- Check if a timestamp is in the past
function TimeUtils.IsPast(timestamp)
    return timestamp < os.time()
end

-- Check if a timestamp is in the future
function TimeUtils.IsFuture(timestamp)
    return timestamp > os.time()
end

-- Get time until next day (midnight)
function TimeUtils.TimeUntilMidnight()
    local now = os.date("*t")
    local secondsToday = now.hour * 3600 + now.min * 60 + now.sec
    return 86400 - secondsToday
end

-- Format date string
function TimeUtils.FormatDate(timestamp)
    timestamp = timestamp or os.time()
    return os.date("%Y-%m-%d %H:%M:%S", timestamp)
end

-- Get day name
function TimeUtils.GetDayName(timestamp)
    timestamp = timestamp or os.time()
    local days = {"Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"}
    local date = os.date("*t", timestamp)
    return days[date.wday]
end

-- Check if timestamp is within a time range
function TimeUtils.IsInRange(timestamp, startTime, endTime)
    return timestamp >= startTime and timestamp <= endTime
end

-- Get progress percentage between two times
function TimeUtils.GetProgress(startTime, endTime, currentTime)
    currentTime = currentTime or os.time()
    local total = endTime - startTime
    local elapsed = currentTime - startTime

    if total <= 0 then return 1 end
    if elapsed <= 0 then return 0 end
    if elapsed >= total then return 1 end

    return elapsed / total
end

return TimeUtils
