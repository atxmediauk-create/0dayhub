--[[
    0Day Hub - Main Loader
    Universal Roblox Script Hub with Runtime Vulnerability Scanning
    Follows sUNC conventions, uses Rayfield UI
    Persists across teleports and respawns like Infinite Yield
]]

-- Prevent multiple instances
if getgenv().ZeroDayHub and getgenv().ZeroDayHub.Loaded then
    return getgenv().ZeroDayHub;
end

-- Global state storage for persistence across teleports
getgenv().ZeroDayHub = {
    Loaded = true;
    Version = "1.0.0";
    Name = "0Day Hub";
    Modules = {};
    Services = {};
    State = {};
    Config = {};
};

local ZeroDayHub = getgenv().ZeroDayHub;

-- Service references
local Services = {
    Players = game:GetService("Players");
    RunService = game:GetService("RunService");
    TweenService = game:GetService("TweenService");
    HttpService = game:GetService("HttpService");
    TeleportService = game:GetService("TeleportService");
    UserInputService = game:GetService("UserInputService");
    ReplicatedStorage = game:GetService("ReplicatedStorage");
    Lighting = game:GetService("Lighting");
    Workspace = game:GetService("Workspace");
    StarterGui = game:GetService("StarterGui");
    Chat = game:GetService("Chat");
};

ZeroDayHub.Services = Services;

-- Create persistent UI folder that survives teleports
local PersistentUI = Instance.new("Folder");
PersistentUI.Name = "0DayHub_PersistentUI";
PersistentUI.Parent = Services.ReplicatedStorage;

-- Module paths for requiring
local ModulePaths = {
    Logger = "utils/logger.lua";
    ConfigManager = "utils/config_manager.lua";
    CompatLayer = "sUNC/compat_layer.lua";
    GameDetector = "scanner/game_detector.lua";
    RemoteAnalyzer = "scanner/remote_analyzer.lua";
    ServiceAnalyzer = "scanner/service_analyzer.lua";
    AntiHackDetector = "scanner/antihack_detector.lua";
    RuntimeScanner = "scanner/runtime_scanner.lua";
    Movement = "features/universal/movement.lua";
    Teleport = "features/universal/teleport.lua";
    Visual = "features/universal/visual.lua";
    Combat = "features/universal/combat.lua";
    Misc = "features/universal/misc.lua";
    GameModules = "features/game_specific/game_modules.lua";
    RayfieldManager = "ui/rayfield_manager.lua";
};

-- Module loader with error handling
function ZeroDayHub:Require(moduleName)
    if self.Modules[moduleName] then
        return self.Modules[moduleName];
    end

    local path = ModulePaths[moduleName];
    if not path then
        return nil;
    end

    local success, result = pcall(function()
        local fullPath = script.Parent .. "/" .. path;
        return require(fullPath);
    end);

    if success then
        self.Modules[moduleName] = result;
        return result;
    else
        warn("[0Day Hub] Failed to load module: " .. moduleName);
        return nil;
    end
end

-- Utility function to get script path
function getScriptPath()
    local info = debug.info(2, "s");
    if info then
        return info;
    end
    return "";
end

-- State management
function ZeroDayHub:SetState(key, value)
    self.State[key] = value;
end

function ZeroDayHub:GetState(key, default)
    return self.State[key] or default;
end

-- Configuration management
function ZeroDayHub:LoadConfig()
    local ConfigManager = self:Require("ConfigManager");
    if ConfigManager then
        ConfigManager:Initialize({
            Theme = "Default";
            ToggleKey = "K";
            AutoScan = true;
            ScanInterval = 30;
        });
        self.Config = ConfigManager;
        return ConfigManager;
    end
    return nil;
end

-- Logging
local Logger;
function ZeroDayHub:InitLogger()
    Logger = self:Require("Logger");
    if Logger then
        Logger.Info("0Day Hub v" .. self.Version .. " loading...");
    end
end

-- Load Rayfield UI Library
function ZeroDayHub:LoadUI()
    local RayfieldManager = self:Require("RayfieldManager");
    if not RayfieldManager then
        warn("[0Day Hub] Failed to load Rayfield Manager");
        return nil;
    end

    local Config = self:GetConfig();

    local Window = RayfieldManager:CreateWindow({
        Name = "0Day Hub";
        Icon = 0;
        LoadingTitle = "0Day Hub";
        LoadingSubtitle = "Universal Exploit Hub v" .. self.Version;
        Theme = Config and Config:Get("Theme", "Default") or "Default";
        ToggleKeybind = Config and Config:Get("ToggleKey", "K") or "K";
    });

    self.UI = {
        Manager = RayfieldManager;
        Window = Window;
    };

    return Window;
end

function ZeroDayHub:GetConfig()
    return self.Config;
end

function ZeroDayHub:Notify(title, message)
    if self.UI and self.UI.Manager then
        self.UI.Manager:Notify(title, message);
    end
end

-- Initialize feature modules
function ZeroDayHub:InitFeatures()
    self.Features = {
        Movement = self:Require("Movement");
        Teleport = self:Require("Teleport");
        Visual = self:Require("Visual");
        Combat = self:Require("Combat");
        Misc = self:Require("Misc");
        GameModules = self:Require("GameModules");
    };

    if self.Features.GameModules then
        self.Features.GameModules:Initialize();
    end
end

-- Initialize scanner
function ZeroDayHub:InitScanner()
    self.Scanner = self:Require("RuntimeScanner");
    if self.Scanner then
        self.Scanner:Initialize();
    end
end

-- Build the UI tabs and features
function ZeroDayHub:BuildUI()
    local Window = self.UI.Window;
    if not Window then return; end

    -- Main Tab - Universal Features
    local MainTab = self.UI.Manager:CreateTab("Main", "shield");
    self.UI.Tabs = self.UI.Tabs or {};
    self.UI.Tabs.Main = MainTab;

    -- Movement Section
    self.UI.Manager:CreateSection(MainTab, "Movement");

    local SpeedToggle = self.UI.Manager:CreateToggle(MainTab, {
        Name = "Speed Hack";
        Flag = "SpeedHack";
        Default = false;
        Callback = function(value)
            if self.Features.Movement then
                self.Features.Movement:EnableSpeed(value);
            end
        end;
    });

    self.UI.Manager:CreateSlider(MainTab, {
        Name = "Speed Amount";
        Range = {16, 200};
        Increment = 1;
        Suffix = "Speed";
        CurrentValue = 50;
        Flag = "SpeedAmount",
        Callback = function(value)
            if self.Features.Movement then
                self.Features.Movement.Settings.WalkSpeed = value;
                if self.Features.Movement.SpeedEnabled then
                    self.Features.Movement:SetSpeed(value);
                end
            end
        end;
    });

    local JumpToggle = self.UI.Manager:CreateToggle(MainTab, {
        Name = "Jump Power";
        Flag = "JumpHack";
        Default = false,
        Callback = function(value)
            if self.Features.Movement then
                self.Features.Movement:EnableJump(value);
            end
        end;
    });

    self.UI.Manager:CreateSlider(MainTab, {
        Name = "Jump Amount";
        Range = {50, 200};
        Increment = 1;
        Suffix = "Power";
        CurrentValue = 50;
        Flag = "JumpAmount",
        Callback = function(value)
            if self.Features.Movement then
                self.Features.Movement.Settings.JumpPower = value;
                if self.Features.Movement.JumpEnabled then
                    self.Features.Movement:SetJumpPower(value);
                end
            end
        end;
    });

    local FlyToggle = self.UI.Manager:CreateToggle(MainTab, {
        Name = "Fly";
        Flag = "Fly";
        Default = false;
        Callback = function(value)
            if self.Features.Movement then
                self.Features.Movement:EnableFly(value);
            end
        end;
    });

    self.UI.Manager:CreateSlider(MainTab, {
        Name = "Fly Speed";
        Range = {1, 200};
        Increment = 1;
        Suffix = "Speed";
        CurrentValue = 100;
        Flag = "FlySpeed",
        Callback = function(value)
            if self.Features.Movement then
                self.Features.Movement.Settings.FlySpeed = value;
            end
        end;
    });

    self.UI.Manager:CreateButton(MainTab, {
        Name = "Fly (WASD + Space/Shift)";
        Callback = function()
            if not ZeroDayHub.Features.Movement.FlyEnabled then
                ZeroDayHub.Features.Movement:EnableFly(true);
            else
                ZeroDayHub.Features.Movement:EnableFly(false);
            end
        end;
    });

    self.UI.Manager:CreateDivider(MainTab);

    local NoclipToggle = self.UI.Manager:CreateToggle(MainTab, {
        Name = "Noclip";
        Flag = "Noclip";
        Default = false;
        Callback = function(value)
            if self.Features.Movement then
                self.Features.Movement:EnableNoclip(value);
            end
        end;
    });

    self.UI.Manager:CreateDivider(MainTab);

    -- Teleport Section
    self.UI.Manager:CreateSection(MainTab, "Teleport");

    self.UI.Manager:CreateInput(MainTab, {
        Name = "Player Name";
        PlaceholderText = "Enter player name";
        Flag = "TeleportPlayer";
        Callback = function(value)
            ZeroDayHub:SetState("TeleportTarget", value);
        end;
    });

    self.UI.Manager:CreateButton(MainTab, {
        Name = "Teleport to Player";
        Callback = function()
            local target = ZeroDayHub:GetState("TeleportTarget", "");
            if target and target ~= "" and self.Features.Teleport then
                local success, err = self.Features.Teleport:ToPlayer(target);
                if success then
                    self:Notify("Teleported", "Teleported to " .. target);
                else
                    self:Notify("Error", err or "Failed to teleport");
                end
            end
        end;
    });

    self.UI.Manager:CreateButton(MainTab, {
        Name = "Teleport to Random Player";
        Callback = function()
            if self.Features.Teleport then
                local success, err = self.Features.Teleport:ToRandomPlayer();
                if success then
                    self:Notify("Teleported", "Teleported to random player");
                else
                    self:Notify("Error", err or "Failed");
                end
            end
        end;
    });

    self.UI.Manager:CreateButton(MainTab, {
        Name = "Teleport to Nearest Player";
        Callback = function()
            if self.Features.Teleport then
                local success, err = self.Features.Teleport:ToNearestPlayer();
                if success then
                    self:Notify("Teleported", "Teleported to nearest player");
                else
                    self:Notify("Error", err or "Failed");
                end
            end
        end;
    });

    self.UI.Manager:CreateDivider(MainTab);

    -- Server Section
    self.UI.Manager:CreateSection(MainTab, "Server");

    self.UI.Manager:CreateButton(MainTab, {
        Name = "Server Hop";
        Callback = function()
            if self.Features.Misc then
                local success, msg = self.Features.Misc:ServerHop();
                if success then
                    self:Notify("Server Hop", "Finding new server...");
                else
                    self:Notify("Error", msg or "Failed to server hop");
                end
            end
        end;
    });

    self.UI.Manager:CreateButton(MainTab, {
        Name = "Rejoin Server";
        Callback = function()
            if self.Features.Misc then
                local success, err = self.Features.Misc:Rejoin();
                if not success then
                    self:Notify("Error", err or "Failed to rejoin");
                end
            end
        end;
    });

    -- Visual Tab
    local VisualTab = self.UI.Manager:CreateTab("Visual", "eye");
    self.UI.Tabs.Visual = VisualTab;

    self.UI.Manager:CreateSection(VisualTab, "ESP");

    local ESPToggle = self.UI.Manager:CreateToggle(VisualTab, {
        Name = "ESP";
        Flag = "ESP";
        Default = false;
        Callback = function(value)
            if self.Features.Visual then
                self.Features.Visual:EnableESP(value);
            end
        end;
    });

    self.UI.Manager:CreateToggle(VisualTab, {
        Name = "Show Player Names";
        Flag = "ESPShowNames";
        Default = true;
        Callback = function(value)
            if self.Features.Visual then
                self.Features.Visual.Settings.ESPShowNames = value;
            end
        end;
    });

    self.UI.Manager:CreateToggle(VisualTab, {
        Name = "Show Distance";
        Flag = "ESPShowDistance";
        Default = true;
        Callback = function(value)
            if self.Features.Visual then
                self.Features.Visual.Settings.ESPShowDistance = value;
            end
        end;
    });

    self.UI.Manager:CreateToggle(VisualTab, {
        Name = "Show Health";
        Flag = "ESPShowHealth";
        Default = true;
        Callback = function(value)
            if self.Features.Visual then
                self.Features.Visual.Settings.ESPShowHealth = value;
            end
        end;
    });

    self.UI.Manager:CreateToggle(VisualTab, {
        Name = "Rainbow ESP";
        Flag = "ESPRainbow";
        Default = false;
        Callback = function(value)
            if self.Features.Visual then
                self.Features.Visual.Settings.ESPRainbow = value;
            end
        end;
    });

    self.UI.Manager:CreateDivider(VisualTab);

    self.UI.Manager:CreateSection(VisualTab, "Chams");

    local ChamsToggle = self.UI.Manager:CreateToggle(VisualTab, {
        Name = "Chams";
        Flag = "Chams";
        Default = false;
        Callback = function(value)
            if self.Features.Visual then
                self.Features.Visual:EnableChams(value);
            end
        end;
    });

    self.UI.Manager:CreateToggle(VisualTab, {
        Name = "Rainbow Chams";
        Flag = "ChamsRainbow";
        Default = false;
        Callback = function(value)
            if self.Features.Visual then
                self.Features.Visual.Settings.ChamsRainbow = value;
            end
        end;
    });

    self.UI.Manager:CreateDivider(VisualTab);

    self.UI.Manager:CreateSection(VisualTab, "Other");

    self.UI.Manager:CreateToggle(VisualTab, {
        Name = "Fullbright";
        Flag = "Fullbright";
        Default = false;
        Callback = function(value)
            if self.Features.Visual then
                self.Features.Visual:EnableFullbright(value);
            end
        end;
    });

    -- Combat Tab
    local CombatTab = self.UI.Manager:CreateTab("Combat", "sword");
    self.UI.Tabs.Combat = CombatTab;

    self.UI.Manager:CreateSection(CombatTab, "Defense");

    local GodModeToggle = self.UI.Manager:CreateToggle(CombatTab, {
        Name = "God Mode";
        Flag = "GodMode";
        Default = false;
        Callback = function(value)
            if self.Features.Combat then
                self.Features.Combat:EnableGodMode(value);
            end
        end;
    });

    self.UI.Manager:CreateToggle(CombatTab, {
        Name = "Anti-Stomp";
        Flag = "AntiStomp";
        Default = false;
        Callback = function(value)
            if self.Features.Combat then
                self.Features.Combat:EnableAntiStomp(value);
            end
        end;
    });

    self.UI.Manager:CreateToggle(CombatTab, {
        Name = "Anti-Void";
        Flag = "AntiVoid";
        Default = false;
        Callback = function(value)
            if self.Features.Combat then
                self.Features.Combat:EnableAntiVoid(value);
            end
        end;
    });

    self.UI.Manager:CreateSlider(CombatTab, {
        Name = "Anti-Void Distance";
        Range = {-500, 500};
        Increment = 10;
        Suffix = "Y";
        CurrentValue = -500;
        Flag = "AntiVoidDistance",
        Callback = function(value)
            if self.Features.Combat then
                self.Features.Combat.Settings.AntiVoidDistance = value;
            end
        end;
    });

    self.UI.Manager:CreateDivider(CombatTab);

    self.UI.Manager:CreateSection(CombatTab, "Attack");

    local HitboxToggle = self.UI.Manager:CreateToggle(CombatTab, {
        Name = "Hitbox Expander";
        Flag = "Hitbox";
        Default = false;
        Callback = function(value)
            if self.Features.Combat then
                self.Features.Combat:EnableHitbox(value);
            end
        end;
    });

    self.UI.Manager:CreateSlider(CombatTab, {
        Name = "Hitbox Size";
        Range = {1, 50};
        Increment = 1;
        Suffix = "Size";
        CurrentValue = 20;
        Flag = "HitboxSize",
        Callback = function(value)
            if self.Features.Combat then
                self.Features.Combat:SetHitboxSize(value);
            end
        end;
    });

    local AntiAimToggle = self.UI.Manager:CreateToggle(CombatTab, {
        Name = "Anti-Aim";
        Flag = "AntiAim";
        Default = false;
        Callback = function(value)
            if self.Features.Combat then
                self.Features.Combat:EnableAntiAim(value);
            end
        end;
    });

    self.UI.Manager:CreateDropdown(CombatTab, {
        Name = "Anti-Aim Type";
        Options = {"Spin", "Flip", "Random"};
        CurrentOption = {"Spin"};
        Flag = "AntiAimType",
        Callback = function(Options)
            if self.Features.Combat and Options[1] then
                self.Features.Combat.Settings.AntiAimType = Options[1];
            end
        end;
    });

    self.UI.Manager:CreateDivider(CombatTab);

    self.UI.Manager:CreateToggle(CombatTab, {
        Name = "Infinite Jump";
        Flag = "InfiniteJump";
        Default = false;
        Callback = function(value)
            if self.Features.Combat then
                self.Features.Combat:InfiniteJump(value);
            end
        end;
    });

    -- Misc Tab
    local MiscTab = self.UI.Manager:CreateTab("Misc", "settings");
    self.UI.Tabs.Misc = MiscTab;

    self.UI.Manager:CreateSection(MiscTab, "General");

    self.UI.Manager:CreateToggle(MiscTab, {
        Name = "Anti-AFK";
        Flag = "AntiAFK";
        Default = false;
        Callback = function(value)
            if self.Features.Misc then
                self.Features.Misc:EnableAntiAFK(value);
            end
        end;
    });

    self.UI.Manager:CreateToggle(MiscTab, {
        Name = "Chat Spy";
        Flag = "ChatSpy";
        Default = false;
        Callback = function(value)
            if self.Features.Misc then
                self.Features.Misc:EnableChatSpy(value);
            end
        end;
    });

    self.UI.Manager:CreateDivider(MiscTab);

    self.UI.Manager:CreateSection(MiscTab, "Notify Spam");

    self.UI.Manager:CreateToggle(MiscTab, {
        Name = "Enable Notify Spam";
        Flag = "NotifySpam";
        Default = false;
        Callback = function(value)
            if self.Features.Misc then
                self.Features.Misc:EnableNotifySpam(value);
            end
        end;
    });

    self.UI.Manager:CreateInput(MiscTab, {
        Name = "Spam Message";
        PlaceholderText = "Message to spam";
        Flag = "SpamMessage",
        Callback = function(value)
            if self.Features.Misc then
                self.Features.Misc:SetNotifySpamMessage(value);
            end
        end;
    });

    self.UI.Manager:CreateSlider(MiscTab, {
        Name = "Spam Delay";
        Range = {0.1, 5};
        Increment = 0.1;
        Suffix = "Sec";
        CurrentValue = 0.5;
        Flag = "SpamDelay",
        Callback = function(value)
            if self.Features.Misc then
                self.Features.Misc:SetNotifySpamDelay(value);
            end
        end;
    });

    -- Scanner Tab
    local ScannerTab = self.UI.Manager:CreateTab("Scanner", "search");
    self.UI.Tabs.Scanner = ScannerTab;

    self.UI.Manager:CreateSection(ScannerTab, "Vulnerability Scanner");

    self.UI.Manager:CreateButton(ScannerTab, {
        Name = "Run Full Scan";
        Callback = function()
            if self.Scanner then
                local results = self.Scanner:ForceRescan();
                if results then
                    local vulnCount = 0;
                    if results.Remotes then vulnCount = vulnCount + (results.Remotes.Vulnerable or 0); end
                    if results.Services then vulnCount = vulnCount + #(results.Services.DangerousEndpoints or {}); end
                    self:Notify("Scan Complete", string.format("Found %d potential vulnerabilities", vulnCount));
                end
            end
        end;
    });

    self.UI.Manager:CreateButton(ScannerTab, {
        Name = "Show Vulnerable Remotes";
        Callback = function()
            if self.Scanner then
                local remotes = self.Scanner:GetVulnerableRemotes();
                if remotes and #remotes > 0 then
                    local list = {};
                    for i, r in ipairs(remotes) do
                        table.insert(list, r.Name);
                    end
                    self:Notify("Vulnerable Remotes", table.concat(list, "\n"));
                else
                    self:Notify("Scan First", "Run a scan to find vulnerable remotes");
                end
            end
        end;
    });

    self.UI.Manager:CreateButton(ScannerTab, {
        Name = "Show Bypass Methods";
        Callback = function()
            if self.Scanner then
                local bypasses = self.Scanner:GetBypassMethods();
                if bypasses and #bypasses > 0 then
                    local list = {};
                    for i, b in ipairs(bypasses) do
                        table.insert(list, b.Description);
                    end
                    self:Notify("Bypass Methods", table.concat(list, "\n"));
                else
                    self:Notify("Scan First", "Run a scan to find bypass methods");
                end
            end
        end;
    });

    self.UI.Manager:CreateToggle(ScannerTab, {
        Name = "Auto Scan";
        Flag = "AutoScan";
        Default = true;
        Callback = function(value)
            if self.Scanner then
                self.Scanner.AutoScan = value;
            end
        end;
    });

    self.UI.Manager:CreateDivider(ScannerTab);

    self.UI.Manager:CreateSection(ScannerTab, "Game Info");

    self.UI.Manager:CreateButton(ScannerTab, {
        Name = "Detect Game";
        Callback = function()
            if self.Scanner then
                local game = self.Scanner:GetCurrentGame();
                if game then
                    self:Notify("Game Detected", string.format("ID: %d\nName: %s", game.Id, game.Name));
                end
            end
        end;
    });

    -- Game Exploits Tab - Auto-populated based on detected game
    local GameExploitsTab = self.UI.Manager:CreateTab("Game Exploits", "gamepad-2");
    self.UI.Tabs.GameExploits = GameExploitsTab;

    self.UI.Manager:CreateSection(GameExploitsTab, "Game-Specific Exploits");

    self.UI.Manager:CreateButton(GameExploitsTab, {
        Name = "Load Game Exploits";
        Callback = function()
            if self.Features.GameModules then
                local profile = self.Features.GameModules:DetectAndLoad();
                if profile and #profile > 0 then
                    self:Notify("Loaded", string.format("Loaded %d exploits for %s", #profile, self.Features.GameModules:GetCurrentGameName()));
                else
                    self:Notify("No Exploits", "No game-specific exploits available for this game");
                end
            end
        end;
    });

    -- Settings Tab
    local SettingsTab = self.UI.Manager:CreateTab("Settings", "sliders");
    self.UI.Tabs.Settings = SettingsTab;

    self.UI.Manager:CreateSection(SettingsTab, "Appearance");

    self.UI.Manager:CreateDropdown(SettingsTab, {
        Name = "Theme";
        Options = {"Default", "Dark", "Light", "Grape", "Ocean", "Midnight"};
        CurrentOption = {"Default"};
        Flag = "Theme",
        Callback = function(Options)
            if Options[1] and self.UI.Manager.Window then
                pcall(function()
                    self.UI.Manager.Window:UpdateTheme(Options[1]);
                end);
            end
        end;
    });

    self.UI.Manager:CreateDivider(SettingsTab);

    self.UI.Manager:CreateSection(SettingsTab, "Data");

    self.UI.Manager:CreateButton(SettingsTab, {
        Name = "Save Config";
        Callback = function()
            if self.Config then
                self.Config:Save();
                self:Notify("Saved", "Configuration saved");
            end
        end;
    });

    self.UI.Manager:CreateButton(SettingsTab, {
        Name = "Reset Config";
        Callback = function()
            if self.Config then
                self.Config:Reset();
                self:Notify("Reset", "Configuration reset to defaults");
            end
        end;
    });

    self.UI.Manager:CreateDivider(SettingsTab);

    self.UI.Manager:CreateSection(SettingsTab, "Hub");

    self.UI.Manager:CreateButton(SettingsTab, {
        Name = "Unload 0Day Hub";
        Callback = function()
            self:Destroy();
        end;
    });

    self.UI.Manager:CreateButton(SettingsTab, {
        Name = "Refresh UI";
        Callback = function()
            self:Destroy();
            task.wait(0.5);
            loadstring(game:HttpGet("https://your-cdn.com/0DayHub.lua"))();
        end;
    });
end

-- Character Added Handler for teleport persistence
function ZeroDayHub:OnCharacterAdded(callback)
    local player = Services.Players.LocalPlayer;
    if player then
        player.CharacterAdded:Connect(callback);
    end
end

-- Re-initialize features after teleport/respawn
function ZeroDayHub:ReinitializeAfterRespawn()
    self:OnCharacterAdded(function(character)
        task.wait(1);

        if Logger then
            Logger:Info("Character respawned, reinitializing features...");
        end

        if self.Features.Combat and self.State.GodModeEnabled then
            self.Features.Combat:EnableGodMode(true);
        end

        if self.Features.Movement then
            if self.State.SpeedEnabled then
                self.Features.Movement:EnableSpeed(true);
            end
            if self.State.JumpEnabled then
                self.Features.Movement:EnableJump(true);
            end
            if self.State.FlyEnabled then
                self.Features.Movement:EnableFly(true);
            end
        end

        if self.Scanner then
            self.Scanner:ForceRescan();
        end

        if Logger then
            Logger:Info("Features reinitialized");
        end
    end);
end

-- Destroy the hub
function ZeroDayHub:Destroy()
    if self.UI and self.UI.Manager then
        self.UI.Manager:Destroy();
    end

    if self.Features then
        if self.Features.Movement then self.Features.Movement:Reset(); end
        if self.Features.Visual then self.Features.Visual:Reset(); end
        if self.Features.Combat then self.Features.Combat:Reset(); end
        if self.Features.Misc then self.Features.Misc:Reset(); end
    end

    if PersistentUI and PersistentUI.Parent then
        PersistentUI:Destroy();
    end

    if Logger then
        Logger:Info("0Day Hub unloaded");
    end

    self.Loaded = false;
end

-- Main initialization
function ZeroDayHub:Init()
    self:InitLogger();

    if Logger then
        Logger:Info("Initializing 0Day Hub...");
    end

    self:LoadConfig();
    self:InitFeatures();

    if Logger then
        Logger:Info("Loading UI...");
    end

    self:LoadUI();

    if Logger then
        Logger:Info("Building UI...");
    end

    self:BuildUI();
    self:InitScanner();
    self:ReinitializeAfterRespawn();

    if Logger then
        Logger:Info("0Day Hub loaded successfully!");
    end

    self:Notify("0Day Hub", "Loaded! Press " .. (self.Config and self.Config:Get("ToggleKey", "K") or "K") .. " to toggle UI");

    return self;
end

-- Start the hub
ZeroDayHub:Init();

-- Handle game closing
Services.Players.LocalPlayer.OnDisconnect:Connect(function()
    if ZeroDayHub.Config then
        pcall(function()
            ZeroDayHub.Config:Save();
        end);
    end
end);

-- Auto-save on teleport
Services.TeleportService.Teleporting:Connect(function()
    if ZeroDayHub.Config then
        pcall(function()
            ZeroDayHub.Config:Save();
        end);
    end
end);

return ZeroDayHub;