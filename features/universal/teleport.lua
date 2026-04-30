--[[
    Teleport Module - Teleport to player, position, locations
]]

local Teleport = {
    Enabled = false;
    TpLoopEnabled = false;
    TpLoopTarget = nil;
    TpLoopConnection = nil;
    Settings = {
        TpDelay = 0;
        TpSmooth = false;
    };
};

local Players = game:GetService("Players");
local RunService = game:GetService("RunService");

function Teleport:GetLocalPlayer()
    return Players.LocalPlayer;
end

function Teleport:GetCharacter()
    local player = self:GetLocalPlayer();
    if player then
        return player.Character or player.CharacterAdded:Wait();
    end
    return nil;
end

function Teleport:GetHumanoidRootPart()
    local character = self:GetCharacter();
    if character then
        return character:FindFirstChild("HumanoidRootPart");
    end
    return nil;
end

function Teleport:GetPlayerByName(name)
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Name:lower() == name:lower() then
            return player;
        end
    end
    return nil;
end

function Teleport:GetAllPlayers()
    local players = {};
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= self:GetLocalPlayer() then
            table.insert(players, player);
        end
    end
    return players;
end

function Teleport:IsPlayerAlive(player)
    if not player or not player.Character then return false; end
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid");
    return humanoid and humanoid.Health > 0;
end

function Teleport:GetTargetPosition(target)
    if typeof(target) == "Vector3" then
        return target;
    elseif typeof(target) == "Instance" then
        if target:IsA("Player") then
            if target.Character then
                local rootPart = target.Character:FindFirstChild("HumanoidRootPart");
                return rootPart and rootPart.Position or nil;
            end
        elseif target:IsA("BasePart") then
            return target.Position;
        elseif target:IsA("Model") then
            local rootPart = target:FindFirstChild("HumanoidRootPart");
            return rootPart and rootPart.Position or target:GetBoundingBox().Position;
        end
    end
    return nil;
end

function Teleport:ToPosition(position, smooth)
    if not position then return false; end

    local rootPart = self:GetHumanoidRootPart();
    if not rootPart then return false; end

    if smooth then
        local startPos = rootPart.Position;
        local startTime = tick();
        local duration = self.Settings.TpDelay;

        local connection;
        connection = RunService.RenderStepped:Connect(function()
            local elapsed = tick() - startTime;
            local t = math.min(elapsed / duration, 1);
            local eased = t * t * (3 - 2 * t);

            rootPart.CFrame = CFrame.new(startPos:Lerp(position, eased));

            if t >= 1 then
                connection:Disconnect();
            end
        end);

        return true;
    else
        rootPart.CFrame = CFrame.new(position);
        return true;
    end
end

function Teleport:ToPlayer(playerName)
    local targetPlayer = self:GetPlayerByName(playerName);
    if not targetPlayer then return false, "Player not found"; end
    if not self:IsPlayerAlive(targetPlayer) then return false, "Player is dead or not in game"; end

    local rootPart = targetPlayer.Character:FindFirstChild("HumanoidRootPart");
    if not rootPart then return false, "Player has no HumanoidRootPart"; end

    return self:ToPosition(rootPart.Position, self.Settings.TpSmooth);
end

function Teleport:ToPlayerCFrame(playerName)
    local targetPlayer = self:GetPlayerByName(playerName);
    if not targetPlayer then return false, "Player not found"; end
    if not self:IsPlayerAlive(targetPlayer) then return false, "Player is dead"; end

    local rootPart = targetPlayer.Character:FindFirstChild("HumanoidRootPart");
    if not rootPart then return false, "Player has no HumanoidRootPart"; end

    local root = self:GetHumanoidRootPart();
    if root then
        root.CFrame = rootPart.CFrame;
        return true;
    end
    return false;
end

function Teleport:ToCoords(x, y, z)
    return self:ToPosition(Vector3.new(x, y, z), false);
end

function Teleport:ToRandomPlayer()
    local players = self:GetAllPlayers();
    if #players == 0 then return false, "No other players found"; end

    local randomPlayer = players[math.random(1, #players)];
    return self:ToPlayer(randomPlayer.Name);
end

function Teleport:ToNearestPlayer()
    local rootPart = self:GetHumanoidRootPart();
    if not rootPart then return false, "No HumanoidRootPart"; end

    local nearestPlayer = nil;
    local nearestDistance = math.huge;

    for _, player in ipairs(self:GetAllPlayers()) do
        if self:IsPlayerAlive(player) and player.Character then
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart");
            if targetRoot then
                local distance = (rootPart.Position - targetRoot.Position).Magnitude;
                if distance < nearestDistance then
                    nearestDistance = distance;
                    nearestPlayer = player;
                end
            end
        end
    end

    if nearestPlayer then
        return self:ToPlayer(nearestPlayer.Name);
    end
    return false, "No valid target found";
end

function Teleport:StartTpLoop(playerName)
    self:StopTpLoop();

    self.TpLoopEnabled = true;
    self.TpLoopTarget = playerName;

    self.TpLoopConnection = RunService.Heartbeat:Connect(function()
        if not self.TpLoopEnabled then return; end
        local success, err = self:ToPlayer(self.TpLoopTarget);
        if not success and err then
        end
    end);
end

function Teleport:StopTpLoop()
    self.TpLoopEnabled = false;
    self.TpLoopTarget = nil;

    if self.TpLoopConnection then
        self.TpLoopConnection:Disconnect();
        self.TpLoopConnection = nil;
    end
end

function Teleport:FollowPlayer(playerName)
    if self.TpLoopEnabled and self.TpLoopTarget == playerName then
        self:StopTpLoop();
    else
        self:StartTpLoop(playerName);
    end
end

function Teleport:TeleportToGamePlace(placeId, teleportOptions)
    local TeleportService = game:GetService("TeleportService");
    local player = self:GetLocalPlayer();

    local options = Instance.new("TeleportOptions");
    if teleportOptions then
        if teleportOptions.ServerInstanceId then
            options.ServerInstanceId = teleportOptions.ServerInstanceId;
        end
        if teleportOptions.RespawnLocation then
            options.RespawnLocation = teleportOptions.RespawnLocation;
        end
    end

    local success, err = pcall(function()
        TeleportService:TeleportAsync(placeId, {player}, options);
    end);

    return success, err;
end

function Teleport:ServerHop()
    local success, result = pcall(function()
        local TeleportService = game:GetService("TeleportService");
        local HttpService = game:GetService("HttpService");

        local response = HttpService:GetAsync("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100");
        local data = HttpService:JSONDecode(response);

        if data and data.data then
            local servers = {};
            for _, server in ipairs(data.data) do
                if server.id ~= game.JobId and server.playing < server.maxPlayers then
                    table.insert(servers, server);
                end
            end

            if #servers > 0 then
                local targetServer = servers[math.random(1, #servers)];
                local player = self:GetLocalPlayer();
                TeleportService:TeleportToPlaceInstance(game.PlaceId, targetServer.id, player);
                return true;
            end
        end
        return false;
    end);

    return success, result;
end

function Teleport:Rejoin()
    local TeleportService = game:GetService("TeleportService");
    local player = self:GetLocalPlayer();

    local success, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player);
    end);

    return success, err;
end

return Teleport;