
--==================================================
-- HNT OPTIMIZER V8
-- PART OPTIMIZATION MODULE
--==================================================

local PartStates = {}
local ProcessedParts = {}

local function IsProtectedPart(part)
    local current = part

    while current and current ~= workspace do
        if current:IsA("Tool") then
            return true
        end

        if current:IsA("Model") then
            if current:FindFirstChildOfClass("Humanoid") then
                return true
            end
        end

        current = current.Parent
    end

    return false
end

local function CollectParts()
    local parts = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart")
            and not ProcessedParts[obj]
            and not IsProtectedPart(obj)
            and obj.Transparency < 1 then

            table.insert(parts, obj)
        end
    end

    return parts
end

local function OptimizeParts(percentage)
    if percentage ~= 25
        and percentage ~= 50
        and percentage ~= 75 then
        return
    end

    local parts = CollectParts()

    -- Required number of blocks.
    local target = math.floor(
        #parts * percentage / 100 + 0.5
    )

    -- Random selection without collision priority.
    local random = Random.new()

    for i = #parts, 2, -1 do
        local j = random:NextInteger(1, i)
        parts[i], parts[j] = parts[j], parts[i]
    end

    local count = 0

    for i = 1, math.min(target, #parts) do
        local part = parts[i]

        if part.Parent then
            local success = pcall(function()
                PartStates[part] =
                    part.LocalTransparencyModifier

                part.LocalTransparencyModifier = 1
            end)

            if success then
                ProcessedParts[part] = true
                count += 1
            end
        end

        if i % 150 == 0 then
            task.wait()
        end
    end

    return count
end

local function RestoreParts()
    for part, originalTransparency in pairs(PartStates) do
        pcall(function()
            if part.Parent then
                part.LocalTransparencyModifier =
                    originalTransparency
            end
        end)
    end

    table.clear(PartStates)
    table.clear(ProcessedParts)
end

-- CONNECT TO EXISTING BUTTONS:
--
-- OptimizeParts(25)
-- OptimizeParts(50)
-- OptimizeParts(75)
--
-- RestoreParts()
