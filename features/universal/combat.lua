--[[
    Combat Module - God Mode, Anti-Stomp, Hitbox, and other combat features
]]

local Combat = {
    Enabled = false;
    GodModeEnabled = false;
    AntiStompEnabled = false;
    AntiVoidEnabled = false;
    HitboxEnabled = false;
    AntiAimEnabled = false;

    Settings = {
        HitboxSize = 20;
        HitboxExpand = false;
        AntiAimType = "Spin";
        AntiVoidDistance = -500;
    };

    GodModeConnection = nil;
    AntiStompParts = {};
    AntiVoidConnection = nil;
    HitboxConnection = nil;
    AntiAimConnection = nil;
};

local Players = game:GetService("Players");
local RunService = game:GetService("RunService");
local Debris = game:GetService("Debris");

function Combat:GetLocalPlayer()
    return Players.LocalPlayer;
end

function Combat:GetCharacter()
    local player = self:GetLocalPlayer();
    if player then
        return player.Character or player.CharacterAdded:Wait();
    end
    return nil;
end

function Combat:GetHumanoid()
    local character = self:GetCharacter();
    if character then
        return character:FindFirstChildOfClass("Humanoid");
    end
    return nil;
end

function Combat:GetHumanoidRootPart()
    local character = self:GetCharacter();
    if character then
        return character:FindFirstChild("HumanoidRootPart");
    end
    return nil;
end

function Combat:EnableGodMode(enable)
    self.GodModeEnabled = enable;

    if enable then
        local character = self:GetCharacter();
        if not character then return; end

        local humanoid = character:FindFirstChildOfClass("Humanoid");
        if humanoid then
            local connection = humanoid.Changed:Connect(function(property)
                if property == "Health" then
                    if humanoid.Health < humanoid.MaxHealth and humanoid.Health > 0 then
                        humanoid.Health = humanoid.MaxHealth;
                    end
                end
            end);

            self.GodModeConnection = connection;

            local healthChanged = humanoid:GetPropertyChangedSignal("Health"):Connect(function()
                if humanoid.Health < humanoid.MaxHealth and humanoid.Health > 0 then
                    humanoid.Health = humanoid.MaxHealth;
                end
            end);

            return true;
        end
    else
        if self.GodModeConnection then
            self.GodModeConnection:Disconnect();
            self.GodModeConnection = nil;
        end
    end

    return false;
end

function Combat:EnableAntiStomp(enable)
    self.AntiStompEnabled = enable;

    if enable then
        local character = self:GetCharacter();
        if not character then return; end

        local humanoid = character:FindFirstChildOfClass("Humanoid");
        if humanoid then
            local function onDied()
                if not self.AntiStompEnabled then return; end

                local player = self:GetLocalPlayer();
                if not player.Character then return; end

                local newHumanoid = player.Character:FindFirstChildOfClass("Humanoid");
                if newHumanoid then
                    newHumanoid.Died:Connect(onDied);
                end

                local rootPart = player.Character:FindFirstChild("HumanoidRootPart");
                if rootPart then
                    for _, part in ipairs(player.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                            table.insert(self.AntiStompParts, part);
                            part:Destroy();
                        end
                    end
                end
            end

            humanoid.Died:Connect(onDied);
        end
    else
        self.AntiStompParts = {};
    end
end

function Combat:EnableAntiVoid(enable)
    self.AntiVoidEnabled = enable;

    if enable then
        self:StopAntiVoid();
        self.AntiVoidConnection = RunService.Heartbeat:Connect(function()
            if not self.AntiVoidEnabled then return; end

            local rootPart = self:GetHumanoidRootPart();
            if rootPart and rootPart.Position.Y < self.Settings.AntiVoidDistance then
                rootPart.CFrame = CFrame.new(0, 100, 0);
            end
        end);
    else
        self:StopAntiVoid();
    end
end

function Combat:StopAntiVoid()
    if self.AntiVoidConnection then
        self.AntiVoidConnection:Disconnect();
        self.AntiVoidConnection = nil;
    end
end

function Combat:EnableHitbox(enable)
    self.HitboxEnabled = enable;

    if enable then
        self:StartHitboxExpander();
    else
        self:StopHitboxExpander();
    end
end

function Combat:StartHitboxExpander()
    self:StopHitboxExpander();

    self.HitboxConnection = RunService.RenderStepped:Connect(function()
        if not self.HitboxEnabled then return; end

        local character = self:GetCharacter();
        if not character then return; end

        local rootPart = character:FindFirstChild("HumanoidRootPart");
        if rootPart then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= self:GetLocalPlayer() and player.Character then
                    local targetRoot = player.Character:FindFirstChild("HumanoidRootPart");
                    if targetRoot and self.Settings.HitboxExpand then
                        local size = self.Settings.HitboxSize;
                        local weld = targetRoot:FindFirstChildOfClass("Weld");
                        if weld then
                            targetRoot.Size = Vector3.new(size, size, size);
                        else
                            targetRoot.Size = Vector3.new(size, size, size);
                        end
                    end
                end
            end
        end
    end);
end

function Combat:StopHitboxExpander()
    if self.HitboxConnection then
        self.HitboxConnection:Disconnect();
        self.HitboxConnection = nil;
    end
end

function Combat:SetHitboxSize(size)
    self.Settings.HitboxSize = size;
end

function Combat:EnableAntiAim(enable)
    self.AntiAimEnabled = enable;

    if enable then
        self:StartAntiAim();
    else
        self:StopAntiAim();
    end
end

function Combat:StartAntiAim()
    self:StopAntiAim();

    local spinAngle = 0;

    self.AntiAimConnection = RunService.RenderStepped:Connect(function(deltaTime)
        if not self.AntiAimEnabled then return; end

        local rootPart = self:GetHumanoidRootPart();
        if not rootPart then return; end

        if self.Settings.AntiAimType == "Spin" then
            spinAngle = spinAngle + (deltaTime * 500);
            rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(0, math.rad(spinAngle % 360), 0);
        elseif self.Settings.AntiAimType == "Flip" then
            rootPart.CFrame = rootPart.CFrame * CFrame.Angles(math.rad(180), 0, 0);
        elseif self.Settings.AntiAimType == "Random" then
            rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(
                math.rad(math.random(-180, 180)),
                math.rad(math.random(-180, 180)),
                math.rad(math.random(-180, 180))
            );
        end
    end);
end

function Combat:StopAntiAim()
    if self.AntiAimConnection then
        self.AntiAimConnection:Disconnect();
        self.AntiAimConnection = nil;
    end
end

function Combat:InfiniteJump(enable)
    local player = self:GetLocalPlayer();
    local userInputService = game:GetService("UserInputService");

    if enable then
        userInputService.JumpRequest:Connect(function()
            if self.Enabled then
                local character = self:GetCharacter();
                if character then
                    local humanoid = character:FindFirstChildOfClass("Humanoid");
                    if humanoid then
                        humanoid:ChangeState(Enum.HumanoidStateType.Jumping);
                    end
                end
            end
        end);
    end
end

function Combat:Reset()
    self.Enabled = false;
    self:EnableGodMode(false);
    self:EnableAntiStomp(false);
    self:EnableAntiVoid(false);
    self:EnableHitbox(false);
    self:EnableAntiAim(false);
end

function Combat:OnCharacterAdded(callback)
    local player = self:GetLocalPlayer();
    if player then
        player.CharacterAdded:Connect(callback);
    end
end

return Combat;