-- BlackFigure.client.lua
-- Place in StarterPlayer > StarterPlayerScripts as a LocalScript.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local localPlayer = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("BlackFigureEvent")
-- For group-owned experiences, add the same trusted UserIds as in the server script.
local ADMIN_USER_IDS = {
    -- [123456789] = true,
}
local isAdmin = (game.CreatorType == Enum.CreatorType.User and localPlayer.UserId == game.CreatorId)
    or ADMIN_USER_IDS[localPlayer.UserId] == true

local gui = Instance.new("ScreenGui")
gui.Name = "BlackFigureGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = localPlayer:WaitForChild("PlayerGui")

local selected = {}
local rows = {}

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius)}, obj)
end

-- Target-side cinematic overlay
local function showFigure(seconds)
    local old = gui:FindFirstChild("FigureOverlay")
    if old then old:Destroy() end

    local overlay = make("Frame", {
        Name = "FigureOverlay", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.12, BorderSizePixel = 0,
    }, gui)

    local figure = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48),
        Size = UDim2.fromOffset(72, 210), BackgroundTransparency = 1,
    }, overlay)

    make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0),
        Size = UDim2.fromOffset(58, 58), BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
    }, figure)
    make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(36, 62),
        Size = UDim2.fromOffset(66, 92), BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
    }, figure)
    for _, spec in ipairs({
        {UDim2.fromOffset(4, 66), UDim2.fromOffset(18, 105), -8},
        {UDim2.fromOffset(50, 66), UDim2.fromOffset(18, 105), 8},
        {UDim2.fromOffset(18, 148), UDim2.fromOffset(17, 72), 4},
        {UDim2.fromOffset(38, 148), UDim2.fromOffset(17, 72), -4},
    }) do
        local limb = make("Frame", {
            Position = spec[1], Size = spec[2], Rotation = spec[3],
            BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0,
        }, figure)
    end

    local message = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.82),
        Size = UDim2.new(0.9, 0, 0, 64), BackgroundTransparency = 1,
        Text = "I SEE YOU...", TextColor3 = Color3.fromRGB(245, 245, 245),
        TextScaled = true, Font = Enum.Font.GothamBlack,
    }, overlay)
    local sub = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.88),
        Size = UDim2.new(0.8, 0, 0, 24), BackgroundTransparency = 1,
        Text = "BLACK FIGURE", TextColor3 = Color3.fromRGB(130, 130, 130),
        TextScaled = true, Font = Enum.Font.Gotham,
    }, overlay)

    task.delay(math.clamp(tonumber(seconds) or 5, 1, 15), function()
        if overlay.Parent then
            local fade = TweenService:Create(overlay, TweenInfo.new(0.5), {BackgroundTransparency = 1})
            fade:Play()
            task.wait(0.55)
            if overlay.Parent then overlay:Destroy() end
        end
    end)
end

remote.OnClientEvent:Connect(function(action, seconds)
    if action == "SHOW" then
        showFigure(seconds)
    elseif action == "HIDE" then
        local overlay = gui:FindFirstChild("FigureOverlay")
        if overlay then overlay:Destroy() end
    end
end)

if not isAdmin then return end

local panel = make("Frame", {
    Name = "AdminPanel", Position = UDim2.fromOffset(18, 90),
    Size = UDim2.fromOffset(280, 360), BackgroundColor3 = Color3.fromRGB(18, 18, 22),
    BorderSizePixel = 0,
}, gui)
round(panel, 12)
make("TextLabel", {
    Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 32),
    BackgroundTransparency = 1, Text = "BLACK FIGURE", TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold, TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local list = make("ScrollingFrame", {
    Position = UDim2.fromOffset(12, 48), Size = UDim2.new(1, -24, 1, -132),
    BackgroundColor3 = Color3.fromRGB(30, 30, 36), BorderSizePixel = 0,
    ScrollBarThickness = 5, CanvasSize = UDim2.fromOffset(0, 0),
}, panel)
round(list, 8)
local layout = make("UIListLayout", {Padding = UDim.new(0, 5)}, list)
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    list.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
end)

local function refresh()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    rows = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer then
            local button = make("TextButton", {
                Size = UDim2.new(1, -8, 0, 36), BackgroundColor3 = selected[player.UserId]
                    and Color3.fromRGB(70, 55, 85) or Color3.fromRGB(43, 43, 50),
                TextColor3 = Color3.new(1, 1, 1), Text = (selected[player.UserId] and "✓  " or "＋  ") .. player.Name,
                Font = Enum.Font.Gotham, TextSize = 14,
            }, list)
            round(button, 7)
            rows[player.UserId] = button
            button.Activated:Connect(function()
                selected[player.UserId] = not selected[player.UserId] or nil
                refresh()
            end)
        end
    end
end
Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(function(player) selected[player.UserId] = nil; refresh() end)

local duration = make("TextBox", {
    Position = UDim2.new(0, 12, 1, -76), Size = UDim2.fromOffset(74, 30),
    BackgroundColor3 = Color3.fromRGB(43, 43, 50), TextColor3 = Color3.new(1, 1, 1),
    PlaceholderText = "Seconds", Text = "5", Font = Enum.Font.Gotham, TextSize = 13,
}, panel)
round(duration, 7)

local function actionButton(text, x, color, action)
    local b = make("TextButton", {
        Position = UDim2.new(0, x, 1, -38), Size = UDim2.fromOffset(116, 30),
        BackgroundColor3 = color, TextColor3 = Color3.new(1, 1, 1),
        Text = text, Font = Enum.Font.GothamBold, TextSize = 12,
    }, panel)
    round(b, 7)
    b.Activated:Connect(function()
        local ids = {}
        for userId, yes in pairs(selected) do if yes then table.insert(ids, userId) end end
        if #ids > 0 then remote:FireServer(action, ids, tonumber(duration.Text) or 5) end
    end)
end
actionButton("SHOW FIGURE", 94, Color3.fromRGB(100, 45, 130), "SHOW")
actionButton("HIDE", 198, Color3.fromRGB(65, 65, 72), "HIDE")
refresh()
