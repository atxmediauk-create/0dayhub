--[[
    Remote Analyzer - Detects vulnerabilities in RemoteEvents and RemoteFunctions
]]

local RemoteAnalyzer = {
    ScannedRemotes = {};
    VulnerableRemotes = {};
    SuspiciousRemotes = {};
    SafeRemotes = {};
};

function RemoteAnalyzer:ScanReplicatedStorage()
    local remotes = {};

    local success = pcall(function()
        local rs = game:GetService("ReplicatedStorage");
        for _, child in ipairs(rs:GetChildren()) do
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                table.insert(remotes, child);
            end
        end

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
    end);

    return remotes, success;
end

function RemoteAnalyzer:AnalyzeRemote(remote)
    local analysis = {
        Name = remote.Name;
        Type = remote:IsA("RemoteEvent") and "RemoteEvent" or "RemoteFunction";
        Path = remote:GetFullName();
        IsVulnerable = false;
        Vulnerabilities = {};
        RiskLevel = "Low";
    };

    local nameLower = remote.Name:lower();

    if nameLower:match("money") or nameLower:match("cash") or nameLower:match("coin") then
        table.insert(analysis.Vulnerabilities, "PotentialMoneyRelated");
        analysis.RiskLevel = "Medium";
    end

    if nameLower:match("admin") or nameLower:match("kick") or nameLower:match("ban") then
        table.insert(analysis.Vulnerabilities, "PotentialAdminFunction");
        analysis.RiskLevel = "High";
    end

    if nameLower:match("damage") or nameLower:match("hit") or nameLower:match("attack") then
        table.insert(analysis.Vulnerabilities, "PotentialDamageRelated");
        analysis.RiskLevel = "Medium";
    end

    if nameLower:match("teleport") or nameLower:match("move") or nameLower:match("warp") then
        table.insert(analysis.Vulnerabilities, "PotentialTeleportRelated");
        analysis.RiskLevel = "Medium";
    end

    if nameLower:match("spawn") or nameLower:match("create") or nameLower:match("add") then
        table.insert(analysis.Vulnerabilities, "PotentialSpawnRelated");
        analysis.RiskLevel = "Medium";
    end

    if nameLower:match("item") or nameLower:match("give") or nameLower:match("grant") then
        table.insert(analysis.Vulnerabilities, "PotentialItemRelated");
        analysis.RiskLevel = "Medium";
    end

    if nameLower:match("config") or nameLower:match("set") or nameLower:match("update") then
        table.insert(analysis.Vulnerabilities, "PotentialConfigRelated");
        analysis.RiskLevel = "Medium";
    end

    if nameLower:match("hug") or nameLower:match("touch") or nameLower:match("interact") then
        table.insert(analysis.Vulnerabilities, "PotentialTouchRelated");
    end

    if nameLower:match("anti") or nameLower:match("guard") or nameLower:match("protect") then
        table.insert(analysis.Vulnerabilities, "PotentialAntiExploit");
    end

    if analysis.RiskLevel == "High" or analysis.RiskLevel == "Medium" then
        analysis.IsVulnerable = true;
    end

    return analysis;
end

function RemoteAnalyzer:TestRemoteSecurity(remote)
    local results = {
        RemoteName = remote.Name;
        Type = remote:IsA("RemoteEvent") and "RemoteEvent" or "RemoteFunction";
        Tests = {};
        OverallRisk = "Low";
    };

    table.insert(results.Tests, {
        Test = "NameAnalysis";
        Result = "Completed";
        Details = "Analyzed naming patterns for vulnerability indicators"
    });

    if remote:IsA("RemoteFunction") then
        local success, result = pcall(function()
            return remote:InvokeServer();
        end);

        table.insert(results.Tests, {
            Test = "EmptyInvoke";
            Result = success and "Pass" or "Fail";
            Details = success and "Server accepted empty call" or "Server rejected empty call";
            Risky = success;
        });

        if success then
            results.OverallRisk = "Medium";
        end
    else
        local success = pcall(function()
            remote:FireServer();
        end);

        table.insert(results.Tests, {
            Test = "EmptyFire";
            Result = success and "Pass" or "Fail";
            Details = success and "Server accepted empty call" or "Server rejected empty call";
            Risky = success;
        });

        if success then
            results.OverallRisk = "Medium";
        end
    end

    return results;
end

function RemoteAnalyzer:TestRemoteWithPayload(remote, payload)
    if remote:IsA("RemoteEvent") then
        local success = pcall(function()
            remote:FireServer(unpack(payload));
        end);
        return success;
    else
        local success = pcall(function()
            return remote:InvokeServer(unpack(payload));
        end);
        return success;
    end
end

function RemoteAnalyzer:ScanAll()
    self.ScannedRemotes = {};
    self.VulnerableRemotes = {};
    self.SuspiciousRemotes = {};
    self.SafeRemotes = {};

    local remotes, success = self:ScanReplicatedStorage();
    if not success then
        return {Success = false, Error = "Failed to scan ReplicatedStorage"};
    end

    for _, remote in ipairs(remotes) do
        local analysis = self:AnalyzeRemote(remote);
        table.insert(self.ScannedRemotes, analysis);

        if analysis.IsVulnerable then
            table.insert(self.VulnerableRemotes, analysis);
        end

        if analysis.RiskLevel == "Medium" then
            table.insert(self.SuspiciousRemotes, analysis);
        end

        if analysis.RiskLevel == "Low" then
            table.insert(self.SafeRemotes, analysis);
        end
    end

    return {
        Success = true;
        TotalScanned = #self.ScannedRemotes;
        Vulnerable = #self.VulnerableRemotes;
        Suspicious = #self.SuspiciousRemotes;
        Safe = #self.SafeRemotes;
    };
end

function RemoteAnalyzer:GetAllRemotes()
    return self.ScannedRemotes;
end

function RemoteAnalyzer:GetVulnerableRemotes()
    return self.VulnerableRemotes;
end

function RemoteAnalyzer:GetRemoteByName(name)
    for _, remote in ipairs(self.ScannedRemotes) do
        if remote.Name:lower() == name:lower() then
            return remote;
        end
    end
    return nil;
end

function RemoteAnalyzer:FindRemotesByPattern(pattern)
    local matches = {};
    local patternLower = pattern:lower();
    for _, remote in ipairs(self.ScannedRemotes) do
        if remote.Name:lower():match(patternLower) then
            table.insert(matches, remote);
        end
    end
    return matches;
end

return RemoteAnalyzer;