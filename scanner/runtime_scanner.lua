--[[
    Runtime Scanner - Core scanner controller that orchestrates all scans
]]

local RuntimeScanner = {
    IsScanning = false;
    LastScanTime = 0;
    ScanInterval = 30;
    AutoScan = true;
    ScanResults = {
        Game = nil;
        Remotes = nil;
        Services = nil;
        AntiHack = nil;
    };
    Callbacks = {};
};

function RuntimeScanner:Initialize()
    self:Scan();

    if self.AutoScan then
        task.spawn(function()
            while self.AutoScan do
                task.wait(self.ScanInterval);
                self:Scan();
            end
        end);
    end

    game.Players.LocalPlayer.CharacterAdded:Connect(function()
        task.wait(1);
        self:Scan();
    end);
end

function RuntimeScanner:Scan()
    if self.IsScanning then return; end
    self.IsScanning = true;

    local success, result = pcall(function()
        self.ScanResults.Game = self:ScanGame();
        self.ScanResults.Remotes = self:ScanRemotes();
        self.ScanResults.Services = self:ScanServices();
        self.ScanResults.AntiHack = self:ScanAntiHack();
        self.LastScanTime = tick();
    end);

    self.IsScanning = false;

    if success then
        self:FireCallbacks(self.ScanResults);
    end

    return self.ScanResults;
end

function RuntimeScanner:ScanGame()
    local GameDetector = require(script.Parent.game_detector);
    return GameDetector:Detect();
end

function RuntimeScanner:ScanRemotes()
    local RemoteAnalyzer = require(script.Parent.remote_analyzer);
    return RemoteAnalyzer:ScanAll();
end

function RuntimeScanner:ScanServices()
    local ServiceAnalyzer = require(script.Parent.service_analyzer);
    return ServiceAnalyzer:Scan();
end

function RuntimeScanner:ScanAntiHack()
    local AntiHackDetector = require(script.Parent.antihack_detector);
    return AntiHackDetector:Scan();
end

function RuntimeScanner:OnScanComplete(callback)
    table.insert(self.Callbacks, callback);
end

function RuntimeScanner:FireCallbacks(results)
    for _, callback in ipairs(self.Callbacks) do
        pcall(callback, results);
    end
end

function RuntimeScanner:GetResults()
    return self.ScanResults;
end

function RuntimeScanner:GetVulnerableRemotes()
    local RemoteAnalyzer = require(script.Parent.remote_analyzer);
    return RemoteAnalyzer:GetVulnerableRemotes();
end

function RuntimeScanner:GetBypassMethods()
    local AntiHackDetector = require(script.Parent.antihack_detector);
    return AntiHackDetector:GetBypassMethods();
end

function RuntimeScanner:FindRemote(name)
    local RemoteAnalyzer = require(script.Parent.remote_analyzer);
    return RemoteAnalyzer:GetRemoteByName(name);
end

function RuntimeScanner:FindRemotesByPattern(pattern)
    local RemoteAnalyzer = require(script.Parent.remote_analyzer);
    return RemoteAnalyzer:FindRemotesByPattern(pattern);
end

function RuntimeScanner:GetCurrentGame()
    local GameDetector = require(script.Parent.game_detector);
    return GameDetector.CurrentGame;
end

function RuntimeScanner:IsGame(placeIds)
    local GameDetector = require(script.Parent.game_detector);
    return GameDetector:IsGame(placeIds);
end

function RuntimeScanner:GetGameProfile()
    local GameDetector = require(script.Parent.game_detector);
    return GameDetector:GetCurrentProfile();
end

function RuntimeScanner:HasGameProfile()
    local GameDetector = require(script.Parent.game_detector);
    return GameDetector:HasProfile();
end

function RuntimeScanner:ForceRescan()
    self.LastScanTime = 0;
    return self:Scan();
end

return RuntimeScanner;