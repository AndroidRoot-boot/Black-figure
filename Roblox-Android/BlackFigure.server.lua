-- BlackFigure.server.lua
-- Place in ServerScriptService as a Script.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:FindFirstChild("BlackFigureEvent")
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "BlackFigureEvent"
    remote.Parent = ReplicatedStorage
end

-- For a user-owned experience, the experience creator is the admin.
-- For a group-owned experience, add trusted Roblox UserIds below.
local ADMIN_USER_IDS = {
    -- [123456789] = true,
}

local function isAdmin(player)
    if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then
        return true
    end
    return ADMIN_USER_IDS[player.UserId] == true
end

local function findOnlinePlayer(userId)
    for _, player in ipairs(Players:GetPlayers()) do
        if player.UserId == userId then return player end
    end
    return nil
end

remote.OnServerEvent:Connect(function(sender, action, targetIds, seconds)
    if not isAdmin(sender) then return end
    if action ~= "SHOW" and action ~= "HIDE" then return end
    if typeof(targetIds) ~= "table" then return end
    if #targetIds > 30 then return end

    local duration = math.clamp(tonumber(seconds) or 5, 1, 15)
    local sent = {}
    for _, rawId in ipairs(targetIds) do
        local userId = tonumber(rawId)
        if userId and not sent[userId] then
            sent[userId] = true
            local target = findOnlinePlayer(userId)
            if target and target ~= sender then
                remote:FireClient(target, action, duration)
            end
        end
    end
end)
