--[[
    MathUtils.lua
    Utility functions for mathematical operations
]]

local MathUtils = {}

-- Lerp between two values
function MathUtils.Lerp(a, b, t)
    return a + (b - a) * t
end

-- Clamp a value between min and max
function MathUtils.Clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

-- Round a number to specified decimal places
function MathUtils.Round(value, decimals)
    decimals = decimals or 0
    local mult = 10 ^ decimals
    return math.floor(value * mult + 0.5) / mult
end

-- Format large numbers with abbreviations
function MathUtils.FormatNumber(number)
    if number >= 1000000000 then
        return MathUtils.Round(number / 1000000000, 2) .. "B"
    elseif number >= 1000000 then
        return MathUtils.Round(number / 1000000, 2) .. "M"
    elseif number >= 1000 then
        return MathUtils.Round(number / 1000, 2) .. "K"
    else
        return tostring(number)
    end
end

-- Format number with commas
function MathUtils.FormatWithCommas(number)
    local formatted = tostring(math.floor(number))
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
        if k == 0 then break end
    end
    return formatted
end

-- Calculate percentage
function MathUtils.Percentage(part, whole)
    if whole == 0 then return 0 end
    return (part / whole) * 100
end

-- Random number in range (inclusive)
function MathUtils.RandomRange(min, max)
    return math.random(min, max)
end

-- Random float in range
function MathUtils.RandomFloat(min, max)
    return min + math.random() * (max - min)
end

-- Check if number is within range
function MathUtils.InRange(value, min, max)
    return value >= min and value <= max
end

-- Map a value from one range to another
function MathUtils.Map(value, inMin, inMax, outMin, outMax)
    return (value - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
end

-- Calculate experience required for level
function MathUtils.ExpForLevel(level, baseExp, exponent)
    baseExp = baseExp or 100
    exponent = exponent or 1.5
    return math.floor(baseExp * (level ^ exponent))
end

-- Calculate compound interest (for upgrades)
function MathUtils.CompoundCost(baseCost, level, multiplier)
    return math.floor(baseCost * (multiplier ^ level))
end

return MathUtils
