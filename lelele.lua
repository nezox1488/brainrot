--// Roblox BrainRot HUD + ESP
--// Работает только если сервер отправляет время и редкость через RemoteEvents
--// Для локального теста можно заменить атрибуты вручную

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- === Создаем GUI ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BrainRotHUD"
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local TimerLabel = Instance.new("TextLabel")
TimerLabel.Parent = ScreenGui
TimerLabel.Size = UDim2.new(0, 400, 0, 80)
TimerLabel.Position = UDim2.new(0.5, -200, 0, 20)
TimerLabel.TextScaled = true
TimerLabel.BackgroundTransparency = 1
TimerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TimerLabel.Font = Enum.Font.SourceSansBold
TimerLabel.Text = "Ожидание данных..."

-- === Уведомления ===
local function notify(text, color)
    local msg = Instance.new("TextLabel")
    msg.Parent = ScreenGui
    msg.Size = UDim2.new(0, 400, 0, 50)
    msg.Position = UDim2.new(0.5, -200, 0.9, 0)
    msg.BackgroundTransparency = 0.3
    msg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    msg.TextScaled = true
    msg.TextColor3 = color or Color3.fromRGB(255,255,255)
    msg.Text = text
    msg.Font = Enum.Font.SourceSansBold

    game:GetService("Debris"):AddItem(msg, 5) -- исчезнет через 5 секунд
end

-- === ESP подсветка ===
local function addESP(mob, rarity)
    if mob:FindFirstChild("Highlight") then return end -- уже есть

    local highlight = Instance.new("Highlight")
    highlight.Parent = mob

    if rarity == "Legendary" then
        highlight.FillColor = Color3.fromRGB(255, 255, 0) -- желтый
    elseif rarity == "Mythic" then
        highlight.FillColor = Color3.fromRGB(255, 0, 0) -- красный
    elseif rarity == "God" then
        highlight.FillColor = Color3.fromRGB(0, 0, 0) -- черный
    elseif rarity == "Secret" then
        highlight.FillColor = Color3.fromRGB(255, 255, 255) -- белый
    else
        highlight.FillColor = Color3.fromRGB(0, 255, 0) -- дефолт зелёный
    end

    highlight.OutlineTransparency = 0
end

-- === Обновление таймеров от сервера ===
-- Допустим, на сервере есть RemoteEvent "BrainRotTimers"
-- который шлет таблицу {Legendary=30, Mythic=60, God=120, Secret=300}
if ReplicatedStorage:FindFirstChild("BrainRotTimers") then
    ReplicatedStorage.BrainRotTimers.OnClientEvent:Connect(function(timers)
        TimerLabel.Text = string.format(
            "Лега появится через: %s\nМифик появится через: %s",
            timers.Legendary or "??",
            timers.Mythic or "??"
        )
    end)
else
    warn("RemoteEvent BrainRotTimers не найден — HUD работать не будет")
end

-- === Уведомления и ESP при спавне BrainRot ===
Workspace.ChildAdded:Connect(function(obj)
    if obj:IsA("Model") and obj.Name == "BrainRot" then
        local rarity = obj:GetAttribute("Rarity") or "Legendary"

        -- Уведомление
        notify("Появился BrainRot: " .. rarity, Color3.fromRGB(255, 200, 50))

        -- ESP
        addESP(obj, rarity)
    end
end)
