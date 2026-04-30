--[[
    Movement Module - Speed, Jump, Fly, Noclip features
]]

local Movement = {
    Enabled = false;
    SpeedEnabled = false;
    JumpEnabled = false;
    FlyEnabled = false;
    NoclipEnabled = false;

    Settings = {
        WalkSpeed = 50;
        JumpPower = 50;
        FlySpeed = 100;
        NoclipSpeed = 1;
    };

    FlyConnection = nil;
    NoclipConnection = nil;
    FlyBodyVelocity = nil;
    FlyBodyGyro = nil;
};

local Players = game:GetService("Players");
local RunService = game:GetService("RunService");
local UserInputService = game:GetService("UserInputService");

function Movement:GetLocalPlayer()
    return Players.LocalPlayer;
end

function Movement:GetCharacter()
    local player = self:GetLocalPlayer();
    if player then
        return player.Character or player.CharacterAdded:Wait();
    end
    return nil;
end

function Movement:GetHumanoid()
    local character = self:GetCharacter();
    if character then
        return character:FindFirstChildOfClass("Humanoid");
    end
    return nil;
end

function Movement:GetHumanoidRootPart()
    local character = self:GetCharacter();
    if character then
        return character:FindFirstChild("HumanoidRootPart");
    end
    return nil;
end

function Movement:SetSpeed(value)
    local humanoid = self:GetHumanoid();
    if humanoid then
        humanoid.WalkSpeed = value;
    end
end

function Movement:SetJumpPower(value)
    local humanoid = self:GetHumanoid();
    if humanoid then
        humanoid.JumpPower = value;
    end
end

function Movement:EnableSpeed(enable)
    self.SpeedEnabled = enable;
    if enable then
        self:SetSpeed(self.Settings.WalkSpeed);
    else
        self:SetSpeed(16);
    end
end

function Movement:EnableJump(enable)
    self.JumpEnabled = enable;
    if enable then
        self:SetJumpPower(self.Settings.JumpPower);
    else
        self:SetJumpPower(50);
    end
end

function Movement:StartFly()
    local rootPart = self:GetHumanoidRootPart();
    if not rootPart then return; end

    self:StopFly();

    local bodyVelocity = Instance.new("BodyVelocity");
    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge);
    bodyVelocity.Velocity = Vector3.new(0, 0, 0);
    bodyVelocity.Parent = rootPart;

    local bodyGyro = Instance.new("BodyGyro");
    bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge);
    bodyGyro.P = 9000;
    bodyGyro.D = 500;
    bodyGyro.Parent = rootPart;

    self.FlyBodyVelocity = bodyVelocity;
    self.FlyBodyGyro = bodyGyro;

    self.FlyConnection = RunService.RenderStepped:Connect(function()
        if not self.FlyEnabled then return; end

        local player = self:GetLocalPlayer();
        if not player then return; end

        local camera = workspace.CurrentCamera;
        if not camera then return; end

        local direction = Vector3.new(0, 0, 0);

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            direction = direction + camera.CFrame.LookVector;
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            direction = direction - camera.CFrame.LookVector;
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            direction = direction - camera.CFrame.RightVector;
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            direction = direction + camera.CFrame.RightVector;
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            direction = direction + Vector3.new(0, 1, 0);
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            direction = direction - Vector3.new(0, 1, 0);
        end

        direction = direction.Magnitude > 0 and direction.Unit or Vector3.new(0, 0, 0);

        bodyVelocity.Velocity = direction * self.Settings.FlySpeed;
    end);
end

function Movement:StopFly()
    if self.FlyConnection then
        self.FlyConnection:Disconnect();
        self.FlyConnection = nil;
    end

    if self.FlyBodyVelocity then
        self.FlyBodyVelocity:Destroy();
        self.FlyBodyVelocity = nil;
    end

    if self.FlyBodyGyro then
        self.FlyBodyGyro:Destroy();
        self.FlyBodyGyro = nil;
    end
end

function Movement:EnableFly(enable)
    self.FlyEnabled = enable;
    if enable then
        self:StartFly();
    else
        self:StopFly();
    end
end

function Movement:StartNoclip()
    self.NoclipConnection = RunService.Stepped:Connect(function()
        if not self.NoclipEnabled then return; end

        local character = self:GetCharacter();
        if not character then return; end

        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false;
            end
        end
    end);
end

function Movement:StopNoclip()
    if self.NoclipConnection then
        self.NoclipConnection:Disconnect();
        self.NoclipConnection = nil;
    end
end

function Movement:EnableNoclip(enable)
    self.NoclipEnabled = enable;
    if enable then
        self:StartNoclip();
    else
        self:StopNoclip();
    end
end

function Movement:EnableAll(enable)
    if enable then
        self:EnableSpeed(true);
        self:EnableJump(true);
    else
        self:EnableSpeed(false);
        self:EnableJump(false);
        self:EnableFly(false);
        self:EnableNoclip(false);
    end
    self.Enabled = enable;
end

function Movement:Reset()
    self:EnableAll(false);
    self:SetSpeed(16);
    self:SetJumpPower(50);

    local humanoid = self:GetHumanoid();
    if humanoid then
        humanoid.UseJumpHeight = false;
        humanoid.JumpHeight = 7.2;
    end
end

function Movement:OnCharacterAdded(callback)
    local player = self:GetLocalPlayer();
    if player then
        player.CharacterAdded:Connect(callback);
    end
end

return Movement;