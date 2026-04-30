--[[
    Game Modules - Auto-loaded game-specific exploits
]]

local GameModules = {
    Loaded = false;
    CurrentGame = nil;
    Modules = {};
};

local GameDetector = require(script.Parent.Parent.scanner.game_detector);

function GameModules:Initialize()
    self.Loaded = true;
    self:RegisterAllModules();
end

function GameModules:RegisterAllModules()
    self:RegisterModule(2788229376, {
        Name = "Arsenal";
        Load = function()
            return {
                {
                    Name = "Infinite Ammo";
                    Description = "Removes ammo consumption";
                    Type = "toggle";
                    Default = false;
                    Callback = function(value, Hubservices)
                        if value then
                            local success = pcall(function()
                                local player = game.Players.LocalPlayer;
                                if player.Character then
                                    local tool = player.Character:FindFirstChildOfClass("Tool");
                                    if tool then
                                        local ammo = tool:FindFirstChild("Ammo");
                                        if ammo then
                                            ammo.Value = math.huge;
                                        end
                                        local reloadEvent = tool:FindFirstChild("ReloadEvent");
                                        if reloadEvent then
                                            local origFire = reloadEvent.FireServer;
                                            reloadEvent.FireServer = function()
                                                return;
                                            end
                                        end
                                    end
                                end
                            end);
                            return success;
                        end
                        return false;
                    end;
                };
                {
                    Name = "One Shot Kill";
                    Description = "All shots deal maximum damage";
                    Type = "toggle";
                    Default = false;
                    Callback = function(value, Hubservices)
                        local player = game.Players.LocalPlayer;
                        if value then
                            pcall(function()
                                local remote = game:GetService("ReplicatedStorage"):FindFirstChild("DamageRemote");
                                if remote and remote:IsA("RemoteEvent") then
                                    local mt = getrawmetatable(remote);
                                    local oldIndex = mt.__index;
                                    if oldIndex then
                                        setreadonly(mt, false);
                                        mt.__index = newcclosure(function(self, k)
                                            if k == "FireServer" then
                                                return function(this, ...)
                                                    local args = {...};
                                                    if args[2] then
                                                        args[2] = 100;
                                                    end
                                                    return oldIndex(self, k)(this, unpack(args));
                                                end;
                                            end
                                            return oldIndex(self, k);
                                        end);
                                        setreadonly(mt, true);
                                    end
                                end
                            end);
                        end
                        return true;
                    end;
                };
                {
                    Name = "Speed Hack";
                    Description = "Increases movement speed";
                    Type = "slider";
                    Range = {16, 100};
                    Default = 50;
                    Callback = function(value, Hubservices)
                        local player = game.Players.LocalPlayer;
                        if player.Character then
                            local humanoid = player.Character:FindFirstChildOfClass("Humanoid");
                            if humanoid then
                                humanoid.WalkSpeed = value;
                            end
                        end
                        return true;
                    end;
                };
            };
        end;
    });

    self:RegisterModule(1262220687, {
        Name = "Da Hood";
        Load = function()
            return {
                {
                    Name = "Money Spawner";
                    Description = "Spawns money bags";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local moneyRemote = game:GetService("ReplicatedStorage"):FindFirstChild("MoneyRemote");
                            if moneyRemote then
                                for i = 1, 10 do
                                    moneyRemote:FireServer("SpawnMoney", math.random(100, 1000));
                                    task.wait(0.1);
                                end
                            end
                        end);
                    end;
                };
                {
                    Name = "Infinite Cash";
                    Description = "Sets cash to max int";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local player = game.Players.LocalPlayer;
                            local leaderstats = player:FindFirstChild("leaderstats");
                            if leaderstats then
                                local cash = leaderstats:FindFirstChild("Cash") or leaderstats:FindFirstChild("Money");
                                if cash then
                                    cash.Value = 2147483647;
                                end
                            end
                        end);
                    end;
                };
                {
                    Name = "God Mode";
                    Description = "Prevents taking damage";
                    Type = "toggle";
                    Default = false;
                    Callback = function(value, Hubservices)
                        local player = game.Players.LocalPlayer;
                        if player.Character then
                            local humanoid = player.Character:FindFirstChildOfClass("Humanoid");
                            if humanoid then
                                if value then
                                    local connection = humanoid.HealthChanged:Connect(function()
                                        if humanoid.Health < humanoid.MaxHealth then
                                            humanoid.Health = humanoid.MaxHealth;
                                        end
                                    end);
                                    return connection;
                                end
                            end
                        end
                        return nil;
                    end;
                };
                {
                    Name = "Hitbox Expander";
                    Description = "Expands player hitboxes";
                    Type = "slider";
                    Range = {1, 50};
                    Default = 1;
                    Callback = function(value, Hubservices)
                        local player = game.Players.LocalPlayer;
                        if player.Character then
                            for _, p in ipairs(game.Players:GetPlayers()) do
                                if p ~= player and p.Character then
                                    local hrp = p.Character:FindFirstChild("HumanoidRootPart");
                                    if hrp then
                                        hrp.Size = Vector3.new(value, value, value);
                                        hrp.Transparency = 0.5;
                                        hrp.CanCollide = false;
                                        hrp.Anchored = false;
                                    end
                                end
                            end
                        end
                        return true;
                    end;
                };
            };
        end;
    });

    self:RegisterModule(155329622, {
        Name = "Project: Bunker";
        Load = function()
            return {
                {
                    Name = "Money Hack";
                    Description = "Adds money to your account";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local coinsRemote = game:GetService("ReplicatedStorage"):FindFirstChild("CoinsRemote");
                            if coinsRemote then
                                coinsRemote:FireServer("AddCoins", 999999);
                            end
                        end);
                    end;
                };
                {
                    Name = "God Mode";
                    Description = "Prevents all damage";
                    Type = "toggle";
                    Default = false;
                    Callback = function(value, Hubservices)
                        local player = game.Players.LocalPlayer;
                        if player.Character then
                            local humanoid = player.Character:FindFirstChildOfClass("Humanoid");
                            if humanoid then
                                if value then
                                    local connection = humanoid.HealthChanged:Connect(function()
                                        humanoid.Health = humanoid.MaxHealth;
                                    end);
                                    return connection;
                                end
                            end
                        end
                        return nil;
                    end;
                };
                {
                    Name = "Instant Kill";
                    Description = "One hit everything";
                    Type = "toggle";
                    Default = false;
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local damageRemote = game:GetService("ReplicatedStorage"):FindFirstChild("DamageRemote");
                            if damageRemote then
                                if value then
                                    local orig = damageRemote.FireServer;
                                    damageRemote.FireServer = function(self, ...)
                                        local args = {...};
                                        args[2] = 999999;
                                        return orig(self, unpack(args));
                                    end;
                                end
                            end
                        end);
                        return true;
                    end;
                };
            };
        end;
    });

    self:RegisterModule(4282465734, {
        Name = "Pet Simulator X";
        Load = function()
            return {
                {
                    Name = "Instant Hatch";
                    Description = "Hatches eggs instantly";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local hatchRemote = game:GetService("ReplicatedStorage"):FindFirstChild("HatchRemote");
                            if hatchRemote then
                                hatchRemote:FireServer("Hatch", "Basic Egg", 1);
                            end
                        end);
                    end;
                };
                {
                    Name = "Dupe Pets";
                    Description = "Duplicates your pets";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local tradeRemote = game:GetService("ReplicatedStorage"):FindFirstChild("TradeRemote");
                            if tradeRemote then
                                tradeRemote:FireServer("DuplicatePets");
                            end
                        end);
                    end;
                };
                {
                    Name = "Max Luck";
                    Description = "Sets luck to maximum";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local player = game.Players.LocalPlayer;
                            local stats = player:FindFirstChild("Stats");
                            if stats then
                                local luck = stats:FindFirstChild("Luck");
                                if luck then
                                    luck.Value = 999999;
                                end
                            end
                        end);
                    end;
                };
                {
                    Name = "Gold Hack";
                    Description = "Adds gold currency";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local coinsRemote = game:GetService("ReplicatedStorage"):FindFirstChild("CoinsRemote");
                            if coinsRemote then
                                coinsRemote:FireServer("AddCoins", 99999999);
                            end
                        end);
                    end;
                };
            };
        end;
    });

    self:RegisterModule(2753873545, {
        Name = "King Legacy";
        Load = function()
            return {
                {
                    Name = "Money Hack";
                    Description = "Adds beli currency";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local beliRemote = game:GetService("ReplicatedStorage"):FindFirstChild("BelisRemote");
                            if beliRemote then
                                beliRemote:FireServer("AddBelis", 999999999);
                            end
                        end);
                    end;
                };
                {
                    Name = "Race Dupe";
                    Description = "Duplicates race stats";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local raceRemote = game:GetService("ReplicatedStorage"):FindFirstChild("RaceRemote");
                            if raceRemote then
                                raceRemote:FireServer("Duplicate");
                            end
                        end);
                    end;
                };
                {
                    Name = "Stat Multiplier";
                    Description = "Multiplies all stats";
                    Type = "slider";
                    Range = {1, 100};
                    Default = 1;
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local player = game.Players.LocalPlayer;
                            if player.Character then
                                local stats = player.Character:FindFirstChild("Stats");
                                if stats then
                                    for _, stat in ipairs(stats:GetChildren()) do
                                        if stat:IsA("NumberValue") then
                                            stat.Value = stat.Value * value;
                                        end
                                    end
                                end
                            end
                        end);
                        return true;
                    end;
                };
                {
                    Name = "Boss Skip";
                    Description = "Skip boss fights";
                    Type = "toggle";
                    Default = false;
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local raidRemote = game:GetService("ReplicatedStorage"):FindFirstChild("RaidRemote");
                            if raidRemote then
                                if value then
                                    raidRemote:FireServer("SkipBoss");
                                end
                            end
                        end);
                        return true;
                    end;
                };
            };
        end;
    });

    self:RegisterModule(6872265039, {
        Name = "A One-Piece Game";
        Load = function()
            return {
                {
                    Name = "Berry Hack";
                    Description = "Adds beli berries";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local berriesRemote = game:GetService("ReplicatedStorage"):FindFirstChild("BerriesRemote");
                            if berriesRemote then
                                berriesRemote:FireServer("AddBerries", 999999999);
                            end
                        end);
                    end;
                };
                {
                    Name = "Fruit Dupe";
                    Description = "Duplicates devil fruits";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local fruitRemote = game:GetService("ReplicatedStorage"):FindFirstChild("DevilFruitRemote");
                            if fruitRemote then
                                fruitRemote:FireServer("Duplicate");
                            end
                        end);
                    end;
                };
                {
                    Name = "Stat Dupe";
                    Description = "Duplicates character stats";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local statRemote = game:GetService("ReplicatedStorage"):FindFirstChild("StatRemote");
                            if statRemote then
                                statRemote:FireServer("Duplicate");
                            end
                        end);
                    end;
                };
            };
        end;
    });

    self:RegisterModule(953116323, {
        Name = "Blade Ball";
        Load = function()
            return {
                {
                    Name = "Auto Parry";
                    Description = "Automatically parries attacks";
                    Type = "toggle";
                    Default = false;
                    Callback = function(value, Hubservices)
                        if value then
                            local player = game.Players.LocalPlayer;
                            local function parryLoop()
                                while value do
                                    pcall(function()
                                        local parryRemote = game:GetService("ReplicatedStorage"):FindFirstChild(" ParryRemote");
                                        if parryRemote then
                                            parryRemote:FireServer();
                                        end
                                    end);
                                    task.wait(0.1);
                                end
                            end
                            task.spawn(parryLoop);
                        end
                        return true;
                    end;
                };
                {
                    Name = "Coin Hack";
                    Description = "Adds coins";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local coinsRemote = game:GetService("ReplicatedStorage"):FindFirstChild("CoinsRemote");
                            if coinsRemote then
                                coinsRemote:FireServer("AddCoins", 999999);
                            end
                        end);
                    end;
                };
            };
        end;
    });

    self:RegisterModule(537213528, {
        Name = "Mining Simulator 2";
        Load = function()
            return {
                {
                    Name = "Money Hack";
                    Description = "Adds coins and gems";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local coinsRemote = game:GetService("ReplicatedStorage"):FindFirstChild("CoinsRemote");
                            local gemsRemote = game:GetService("ReplicatedStorage"):FindFirstChild("GemsRemote");
                            if coinsRemote then
                                coinsRemote:FireServer("AddCoins", 999999999);
                            end
                            if gemsRemote then
                                gemsRemote:FireServer("AddGems", 999999);
                            end
                        end);
                    end;
                };
                {
                    Name = "Auto Mine";
                    Description = "Automatically mines";
                    Type = "toggle";
                    Default = false;
                    Callback = function(value, Hubservices)
                        if value then
                            local player = game.Players.LocalPlayer;
                            local function mineLoop()
                                while value do
                                    pcall(function()
                                        local mineRemote = game:GetService("ReplicatedStorage"):FindFirstChild("MineRemote");
                                        if mineRemote then
                                            mineRemote:FireServer("Mine");
                                        end
                                    end);
                                    task.wait(0.5);
                                end
                            end
                            task.spawn(mineLoop);
                        end
                        return true;
                    end;
                };
                {
                    Name = "Instant Sell";
                    Description = "Sells all items instantly";
                    Type = "button";
                    Callback = function(value, Hubservices)
                        pcall(function()
                            local sellRemote = game:GetService("ReplicatedStorage"):FindFirstChild("SellRemote");
                            if sellRemote then
                                sellRemote:FireServer("SellAll");
                            end
                        end);
                    end;
                };
            };
        end;
    });
end

function GameModules:RegisterModule(placeId, module)
    self.Modules[placeId] = module;
end

function GameModules:DetectAndLoad()
    GameDetector:Detect();
    local profile = GameDetector:GetCurrentProfile();

    if profile then
        self.CurrentGame = profile;
        return self:GetModuleForCurrentGame();
    end

    return nil;
end

function GameModules:GetModuleForCurrentGame()
    local placeId = game.PlaceId;
    local module = self.Modules[placeId];

    if module and module.Load then
        return module.Load();
    end

    return {};
end

function GameModules:GetModule(placeId)
    local module = self.Modules[placeId];
    if module and module.Load then
        return module.Load();
    end
    return {};
end

function GameModules:HasModule()
    return self.Modules[game.PlaceId] ~= nil;
end

function GameModules:GetCurrentGameName()
    if self.CurrentGame then
        return self.CurrentGame.Name;
    end
    return "Unknown";
end

return GameModules;