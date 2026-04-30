--[[
    Anti-Hack Detector - Detects anti-cheat systems and potential bypasses
]]

local AntiHackDetector = {
    DetectedSystems = {};
    BypassOpportunities = {};
    RiskLevel = "Unknown";
};

function AntiHackDetector:Scan()
    local results = {
        Success = true;
        Systems = {};
        Bypasses = {};
        OverallRisk = "Unknown";
    };

    self.DetectedSystems = {};
    self.BypassOpportunities = {};

    self:DetectHumanoidStates();
    self:DetectAntiTeleport();
    self:DetectSpeedLimiters();
    self:DetectArgumentValidators();
    self:DetectServerValidation();

    for _, system in ipairs(self.DetectedSystems) do
        table.insert(results.Systems, system);
    end

    for _, bypass in ipairs(self.BypassOpportunities) do
        table.insert(results.Bypasses, bypass);
    end

    if #self.BypassOpportunities > 0 then
        results.OverallRisk = "Medium";
    else
        results.OverallRisk = "Low";
    end

    return results;
end

function AntiHackDetector:DetectHumanoidStates()
    local player = game.Players.LocalPlayer;
    if not player.Character then return; end

    local humanoid = player.Character:FindFirstChildOfClass("Humanoid");
    if not humanoid then return; end

    local states = {
        "Running", "RunningNoPhysics", "Climbing", "Swimming",
        "Jumping", "Landing", "FallingDown", "Seated",
        "PlatformStanding", "Dead", "GettingUp"
    };

    local state = humanoid:GetState();

    table.insert(self.DetectedSystems, {
        Type = "HumanoidState";
        State = tostring(state);
        Description = "Current humanoid state: " .. tostring(state);
        Bypassable = true;
    });

    if state == Enum.HumanoidStateType.Running then
        table.insert(self.BypassOpportunities, {
            Type = "StateOverride";
            Target = "Humanoid";
            Method = "SetState";
            Description = "Can override humanoid state for movement bypass";
        });
    end
end

function AntiHackDetector:DetectAntiTeleport()
    local player = game.Players.LocalPlayer;
    if not player.Character then return; end

    local rootPart = player.Character:FindFirstChild("HumanoidRootPart");
    if not rootPart then return; end

    local antiTeleportFound = false;
    local children = player.Character:GetDescendants();

    for _, child in ipairs(children) do
        if child:IsA("BodyVelocity") or child:IsA("BodyGyro") or child:IsA("BodyPosition") then
            if child.Name:lower():match("anti") or child.Name:lower():match("lock") then
                antiTeleportFound = true;
                table.insert(self.DetectedSystems, {
                    Type = "AntiTeleport";
                    Object = child.Name;
                    Description = "Anti-teleport constraint detected: " .. child.Name;
                });
            end
        end
    end

    if not antiTeleportFound then
        table.insert(self.BypassOpportunities, {
            Type = "TeleportBypass";
            Target = "HumanoidRootPart";
            Method = "CFrame Manipulation";
            Description = "No anti-teleport detected, direct CFrame manipulation possible";
        });
    else
        table.insert(self.BypassOpportunities, {
            Type = "ConstraintRemoval";
            Target = "BodyVelocity/BodyGyro/BodyPosition";
            Method = "Destroy or Disable";
            Description = "Remove anti-teleport constraints by destroying them";
        });
    end
end

function AntiHackDetector:DetectSpeedLimiters()
    local player = game.Players.LocalPlayer;
    if not player.Character then return; end

    local humanoid = player.Character:FindFirstChildOfClass("Humanoid");
    if not humanoid then return; end

    local walkSpeed = humanoid.WalkSpeed;
    local jumpPower = humanoid.JumpPower;

    table.insert(self.DetectedSystems, {
        Type = "SpeedLimiter";
        WalkSpeed = walkSpeed;
        JumpPower = jumpPower;
        Description = string.format("Current limits - WalkSpeed: %d, JumpPower: %d", walkSpeed, jumpPower);
    });

    if walkSpeed < 50 then
        table.insert(self.BypassOpportunities, {
            Type = "SpeedOverride";
            Target = "Humanoid";
            Method = "WalkSpeed/JumpPower";
            Description = "WalkSpeed and JumpPower can be modified";
        });
    end

    local rootPart = player.Character:FindFirstChild("HumanoidRootPart");
    if rootPart then
        local attributes = rootPart:GetAttributes();
        for attrName, _ in pairs(attributes) do
            if attrName:lower():match("speed") or attrName:lower():match("limit") then
                table.insert(self.BypassOpportunities, {
                    Type = "AttributeSpeedLimit";
                    Target = attrName;
                    Method = "Attribute Removal";
                    Description = "Speed limit attribute found on HumanoidRootPart";
                });
            end
        end
    end
end

function AntiHackDetector:DetectArgumentValidators()
    local remotes = {};
    local rs = game:GetService("ReplicatedStorage");

    local function scanFolder(folder)
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                table.insert(remotes, child);
            elseif child:IsA("Folder") then
                scanFolder(child);
            end
        end
    end

    scanFolder(rs);

    local weakRemotes = {};

    for _, remote in ipairs(remotes) do
        local nameLower = remote.Name:lower();
        if nameLower:match("antihack") or nameLower:match("validate") or nameLower:match("check") then
            table.insert(self.DetectedSystems, {
                Type = "ArgumentValidator";
                Remote = remote.Name;
                Description = "Remote appears to validate arguments";
            });
        end
    end
end

function AntiHackDetector:DetectServerValidation()
    table.insert(self.DetectedSystems, {
        Type = "ServerValidation";
        Status = "Unknown";
        Description = "Server-side validation status unknown - remotes may accept forged calls";
    });

    table.insert(self.BypassOpportunities, {
        Type = "RemoteSpoofing";
        Target = "RemoteEvents/RemoteFunctions";
        Method = "FireServer/InvokeServer with custom arguments";
        Description = "Remotes can be called with custom payloads - server validation unknown";
    });
end

function AntiHackDetector:GetBypassMethods()
    return self.BypassOpportunities;
end

function AntiHackDetector:GetDetectedSystems()
    return self.DetectedSystems;
end

return AntiHackDetector;