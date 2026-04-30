--[[
    Visual Module - ESP, Chams, Full-bright, UI modifiers
]]

local Visual = {
    Enabled = false;
    ESPEnabled = false;
    ChamsEnabled = false;
    FullbrightEnabled = false;
    TeamESPEnabled = false;

    Settings = {
        ESPRainbow = false;
        ESPColor = Color3.fromRGB(255, 0, 0);
        ESPLineColor = Color3.fromRGB(255, 255, 255);
        ESPLineThickness = 1;
        ESPTextSize = 14;
        ESPShowNames = true;
        ESPShowDistance = true;
        ESPShowHealth = true;

        ChamsColor = Color3.fromRGB(255, 0, 0);
        ChamsRainbow = false;
        ChamsFillTransparency = 0.5;
        ChamsOutlineTransparency = 0;

        TracersEnabled = false;
        TracersOrigin = "Bottom";
    };

    ESPConnections = {};
    ChamHighlights = {};
    TracerDrawings = {};
    FullbrightConnection = nil;
};

local Players = game:GetService("Players");
local RunService = game:GetService("RunService");

function Visual:GetLocalPlayer()
    return Players.LocalPlayer;
end

function Visual:GetCharacter()
    local player = self:GetLocalPlayer();
    if player then
        return player.Character or player.CharacterAdded:Wait();
    end
    return nil;
end

function Visual:GetAllPlayers()
    return Players:GetPlayers();
end

function Visual:IsTeamMate(player)
    local localPlayer = self:GetLocalPlayer();
    if not localPlayer or not player then return false; end
    return localPlayer.Team == player.Team;
end

function Visual:CreateESPForPlayer(player)
    if self.ESPConnections[player.UserId] then
        self:RemoveESPForPlayer(player);
    end

    local connections = {};

    local function createTextLabel()
        local textLabel = Drawing.new("Text");
        textLabel.Center = true;
        textLabel.Outline = true;
        textLabel.Color = self.Settings.ESPColor;
        textLabel.Size = self.Settings.ESPTextSize;
        textLabel.Font = 2;
        return textLabel;
    end

    local function createLine()
        local line = Drawing.new("Line");
        line.Color = self.Settings.ESPLineColor;
        line.Thickness = self.Settings.ESPLineThickness;
        line.Transparency = 1;
        return line;
    end

    local nameLabel = createTextLabel();
    local distanceLabel = createTextLabel();
    local healthLabel = createTextLabel();

    connections[#connections + 1] = {
        Type = "NameLabel";
        Object = nameLabel;
    };
    connections[#connections + 1] = {
        Type = "DistanceLabel";
        Object = distanceLabel;
    };
    connections[#connections + 1] = {
        Type = "HealthLabel";
        Object = healthLabel;
    };

    if self.Settings.TracersEnabled then
        local tracer = createLine();
        connections[#connections + 1] = {
            Type = "Tracer";
            Object = tracer;
        };
    end

    connections[#connections + 1] = RunService.RenderStepped:Connect(function()
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
            for _, conn in ipairs(connections) do
                if conn.Object and conn.Object.Visible ~= false then
                    pcall(function() conn.Object.Visible = false; end);
                end
            end
            return;
        end

        local localPlayer = self:GetLocalPlayer();
        local camera = workspace.CurrentCamera;

        if self.Settings.ESPRainbow then
            local hue = tick() % 5 / 5;
            self.Settings.ESPColor = Color3.fromHSV(hue, 1, 1);
        end

        local rootPart = player.Character.HumanoidRootPart;
        local screenPos, onScreen = camera:WorldToViewportPoint(rootPart.Position);

        if onScreen then
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid");
            local health = humanoid and humanoid.Health or 0;
            local maxHealth = humanoid and humanoid.MaxHealth or 100;
            local distance = (localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") and (localPlayer.Character.HumanoidRootPart.Position - rootPart.Position).Magnitude) or 0;

            if nameLabel and self.Settings.ESPShowNames then
                nameLabel.Text = player.Name;
                nameLabel.Position = Vector2.new(screenPos.X, screenPos.Y - 40);
                nameLabel.Color = self:IsTeamMate(player) and Color3.fromRGB(0, 255, 0) or self.Settings.ESPColor;
                pcall(function() nameLabel.Visible = true; end);
            end

            if distanceLabel and self.Settings.ESPShowDistance then
                distanceLabel.Text = string.format("%.0f studs", distance);
                distanceLabel.Position = Vector2.new(screenPos.X, screenPos.Y - 25);
                distanceLabel.Size = math.max(10, self.Settings.ESPTextSize - 2);
                pcall(function() distanceLabel.Visible = true; end);
            end

            if healthLabel and self.Settings.ESPShowHealth then
                healthLabel.Text = string.format("%.0f/%.0f", health, maxHealth);
                healthLabel.Position = Vector2.new(screenPos.X, screenPos.Y + 20);
                healthLabel.Color = Color3.fromRGB(0, 255, 0);
                pcall(function() healthLabel.Visible = true; end);
            end

            local tracerIndex = 0;
            for _, conn in ipairs(connections) do
                if conn.Type == "Tracer" then
                    tracerIndex = tracerIndex + 1;
                    local offsetY = 0;
                    if self.Settings.TracersOrigin == "Bottom" then
                        offsetY = camera.ViewportSize.Y;
                    elseif self.Settings.TracersOrigin == "Top" then
                        offsetY = 0;
                    elseif self.Settings.TracersOrigin == "Center" then
                        offsetY = camera.ViewportSize.Y / 2;
                    end

                    conn.Object.From = Vector2.new(camera.ViewportSize.X / 2, offsetY);
                    conn.Object.To = Vector2.new(screenPos.X, screenPos.Y);
                    pcall(function() conn.Object.Visible = true; end);
                end
            end
        else
            for _, conn in ipairs(connections) do
                pcall(function() conn.Object.Visible = false; end);
            end
        end
    end);

    self.ESPConnections[player.UserId] = connections;
end

function Visual:RemoveESPForPlayer(player)
    local connections = self.ESPConnections[player.UserId];
    if connections then
        for _, conn in ipairs(connections) do
            if conn.Object then
                pcall(function() conn.Object:Remove(); end);
            end
        end
        self.ESPConnections[player.UserId] = nil;
    end
end

function Visual:EnableESP(enable)
    self.ESPEnabled = enable;

    if enable then
        for _, player in ipairs(self:GetAllPlayers()) do
            if player ~= self:GetLocalPlayer() then
                self:CreateESPForPlayer(player);
            end
        end

        Players.PlayerAdded:Connect(function(player)
            self:CreateESPForPlayer(player);
        end);

        Players.PlayerRemoving:Connect(function(player)
            self:RemoveESPForPlayer(player);
        end);
    else
        for _, player in ipairs(self:GetAllPlayers()) do
            self:RemoveESPForPlayer(player);
        end
    end
end

function Visual:EnableTeamESP(enable)
    self.TeamESPEnabled = enable;
    if self.ESPEnabled then
        for _, player in ipairs(self:GetAllPlayers()) do
            self:RemoveESPForPlayer(player);
            if player ~= self:GetLocalPlayer() then
                self:CreateESPForPlayer(player);
            end
        end
    end
end

function Visual:CreateChamsForPlayer(player)
    if self.ChamHighlights[player.UserId] then
        self.ChamHighlights[player.UserId]:Destroy();
    end

    if not player.Character then return; end

    local highlight = Instance.new("Highlight");
    highlight.Name = "0DayHub_Chams";
    highlight.Adornee = player.Character;
    highlight.FillColor = self.Settings.ChamsRainbow and Color3.fromRGB(255, 0, 0) or self.Settings.ChamsColor;
    highlight.FillTransparency = self.Settings.ChamsFillTransparency;
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255);
    highlight.OutlineTransparency = self.Settings.ChamsOutlineTransparency;
    highlight.Parent = player.Character;

    self.ChamHighlights[player.UserId] = highlight;
end

function Visual:RemoveChamsForPlayer(player)
    if self.ChamHighlights[player.UserId] then
        self.ChamHighlights[player.UserId]:Destroy();
        self.ChamHighlights[player.UserId] = nil;
    end
end

function Visual:EnableChams(enable)
    self.ChamsEnabled = enable;

    if enable then
        for _, player in ipairs(self:GetAllPlayers()) do
            if player ~= self:GetLocalPlayer() and player.Character then
                self:CreateChamsForPlayer(player);
            end
        end

        Players.PlayerAdded:Connect(function(player)
            player.CharacterAdded:Connect(function()
                self:CreateChamsForPlayer(player);
            end);
        end);

        Players.PlayerRemoving:Connect(function(player)
            self:RemoveChamsForPlayer(player);
        end);
    else
        for _, player in ipairs(self:GetAllPlayers()) do
            self:RemoveChamsForPlayer(player);
        end
    end
end

function Visual:EnableFullbright(enable)
    self.FullbrightEnabled = enable;

    if enable then
        local function applyFullbright()
            local lighting = game:GetService("Lighting");
            if lighting then
                local bg = lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect");
                bg.Name = "0DayHub_Fullbright";
                bg.Brightness = 0;
                bg.Contrast = 0;
                bg.Saturation = 0;
                if not bg.Parent then
                    bg.Parent = lighting;
                end

                local exposure = lighting:FindFirstChildOfClass("ExposureEffect") or Instance.new("ExposureEffect");
                exposure.Name = "0DayHub_Exposure";
                exposure.Brightness = 0.5;
                exposure.Contrast = 0;
                exposure.Saturation = 0;
                exposure.Exposure = 1;
                if not exposure.Parent then
                    exposure.Parent = lighting;
                end

                lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255);
                lighting.Ambient = Color3.fromRGB(255, 255, 255);
            end
        end

        applyFullbright();

        self.FullbrightConnection = workspace.DescendantAdded:Connect(function(descendant)
            if descendant.Name == "Environment" or descendant:IsA("Sky") then
                applyFullbright();
            end
        end);
    else
        if self.FullbrightConnection then
            self.FullbrightConnection:Disconnect();
            self.FullbrightConnection = nil;
        end

        local lighting = game:GetService("Lighting");
        local bg = lighting:FindFirstChild("0DayHub_Fullbright");
        local exposure = lighting:FindFirstChild("0DayHub_Exposure");

        if bg then bg:Destroy(); end
        if exposure then exposure:Destroy(); end
    end
end

function Visual:Reset()
    self:EnableESP(false);
    self:EnableChams(false);
    self:EnableFullbright(false);

    for _, player in ipairs(self:GetAllPlayers()) do
        self:RemoveESPForPlayer(player);
        self:RemoveChamsForPlayer(player);
    end
end

return Visual;