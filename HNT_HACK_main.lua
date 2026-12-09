
-- HNT PERFORMANCE OPTIMIZER
-- LocalScript
-- Đặt trong StarterPlayerScripts

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer

local CONFIG = {
    EffectReduction = 50, -- 25, 50, 75
    PixelFont = true,
    AutoOptimize = true
}

local PIXEL_FONT = Enum.Font.Arcade

local function optimizeEffects()
    local reduction = math.clamp(
        CONFIG.EffectReduction, 25, 75
    )

    local objects = {}

    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Beam")
        or obj:IsA("Smoke")
        or obj:IsA("Fire")
        or obj:IsA("Sparkles") then
            table.insert(objects, obj)
        end
    end

    local removeCount = math.floor(
        #objects * reduction / 100
    )

    -- Chỉ vô hiệu hóa hiệu ứng, không xóa đối tượng.
    for i = 1, removeCount do
        local obj = objects[i]

        if obj and obj.Parent then
            if obj:IsA("ParticleEmitter")
            or obj:IsA("Trail")
            or obj:IsA("Beam") then
                obj.Enabled = false
            else
                obj.Enabled = false
            end
        end
    end
end

local function applyPixelFont()
    if not CONFIG.PixelFont then return end

    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox") then
            obj.Font = PIXEL_FONT
        end
    end
end

local function optimizeLighting()
    Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0

    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("BlurEffect")
        or obj:IsA("BloomEffect")
        or obj:IsA("SunRaysEffect")
        or obj:IsA("DepthOfFieldEffect")
        or obj:IsA("ColorCorrectionEffect") then
            obj.Enabled = false
        end
    end
end

local function runOptimizer()
    optimizeEffects()
    optimizeLighting()
    applyPixelFont()
end

if CONFIG.AutoOptimize then
    runOptimizer()
end

-- Tự áp dụng cho giao diện được tạo sau đó.
game.DescendantAdded:Connect(function(obj)
    if CONFIG.PixelFont then
        if obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox") then
            obj.Font = PIXEL_FONT
        end
    end
end)

print("[HNT] Performance Optimizer loaded!")
