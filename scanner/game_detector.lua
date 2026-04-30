--[[
    Game Detector - Auto-detects game and provides game metadata
]]

local GameDetector = {
    CurrentGame = {
        Id = 0;
        Name = "Unknown";
        UniverseId = 0;
        Detected = false;
    };
    GameProfiles = {};
};

function GameDetector:Detect()
    local success, result = pcall(function()
        local placeId = game.PlaceId;
        local jobId = game.JobId;
        local universeId = game.GameId;

        local gameName = "Unknown";
        local success2, info = pcall(function()
            return game:GetService("Players").LocalPlayer:GetNetworkId();
        end);

        self.CurrentGame = {
            Id = placeId;
            Name = gameName;
            UniverseId = universeId;
            JobId = jobId;
            Detected = true;
        };

        return self.CurrentGame;
    end);

    if not success then
        return self.CurrentGame;
    end

    return result;
end

function GameDetector:GetPlaceId()
    return game.PlaceId;
end

function GameDetector:GetGameName()
    return self.CurrentGame.Name or "Unknown";
end

function GameDetector:IsGame(placeIds)
    if type(placeIds) == "number" then
        return self.CurrentGame.Id == placeIds;
    elseif type(placeIds) == "table" then
        for _, id in ipairs(placeIds) do
            if self.CurrentGame.Id == id then
                return true;
            end
        end
    end
    return false;
end

function GameDetector:RegisterGameProfile(placeId, profile)
    self.GameProfiles[placeId] = profile;
end

function GameDetector:GetGameProfile(placeId)
    return self.GameProfiles[placeId or self.CurrentGame.Id];
end

function GameDetector:GetCurrentProfile()
    return self:GetGameProfile(self.CurrentGame.Id);
end

function GameDetector:HasProfile()
    return self:GetCurrentProfile() ~= nil;
end

GameDetector:RegisterGameProfile(2788229376, {
    Name = "Arsenal";
    Category = "FPS";
    Remotes = {
        "HitRemote";
        "FireRemote";
        "ReloadRemote";
        "EquipRemote";
    };
    CurrencyRemotes = {
        "CoinsRemote";
        "PurchaseRemote";
    };
    Vulnerabilities = {
        "MoneyDuping";
        "GodMode";
        "SpeedHack";
        "InfiniteAmmo";
    };
});

GameDetector:RegisterGameProfile(155329622, {
    Name = "Project: Bunker";
    Category = "Survival";
    Remotes = {
        "DamageRemote";
        "HealRemote";
    };
    CurrencyRemotes = {
        "CoinsRemote";
        "LootRemote";
    };
    Vulnerabilities = {
        "MoneyHack";
        "GodMode";
        "ItemDupe";
    };
});

GameDetector:RegisterGameProfile(4282465734, {
    Name = "Pet Simulator X";
    Category = "Simulation";
    Remotes = {
        "PurchaseRemote";
        "HatchRemote";
        "TradeRemote";
    };
    CurrencyRemotes = {
        "CoinsRemote";
        "GemsRemote";
        "FantasyCoinsRemote";
    };
    Vulnerabilities = {
        "MoneyDuping";
        "PetDupe";
        "InstantHatch";
        "GodMode";
    };
});

GameDetector:RegisterGameProfile(537213528, {
    Name = "Mining Simulator 2";
    Category = "Simulation";
    Remotes = {
        "MineRemote";
        "SellRemote";
        "UpgradeRemote";
    };
    CurrencyRemotes = {
        "CoinsRemote";
        "GemsRemote";
    };
    Vulnerabilities = {
        "MoneyHack";
        "GodMode";
        "AutoMine";
    };
});

GameDetector:RegisterGameProfile(953116323, {
    Name = "Blade Ball";
    Category = "Sports";
    Remotes = {
        "HitRemote";
        " ParryRemote";
    };
    CurrencyRemotes = {
        "CoinsRemote";
    };
    Vulnerabilities = {
        "MoneyHack";
        "GodMode";
    };
});

GameDetector:RegisterGameProfile(1262220687, {
    Name = "Da Hood";
    Category = "RPG";
    Remotes = {
        "MoneyRemote";
        "CombatRemote";
    };
    CurrencyRemotes = {
        "CashRemote";
    };
    Vulnerabilities = {
        "MoneyDuping";
        "GodMode";
        "SpeedHack";
        "HitboxExtender";
    };
});

GameDetector:RegisterGameProfile(3555791493, {
    Name = "King Legacy";
    Category = "RPG";
    Remotes = {
        "CombatRemote";
        "MoneyRemote";
        "RaceRemote";
    };
    CurrencyRemotes = {
        "BelisRemote";
        "MoneyRemote";
    };
    Vulnerabilities = {
        "MoneyHack";
        "GodMode";
        "AutoFarm";
        "RaidSkip";
    };
});

GameDetector:RegisterGameProfile(6872265039, {
    Name = "A One-Piece Game";
    Category = "RPG";
    Remotes = {
        "CombatRemote";
        "DevilFruitRemote";
    };
    CurrencyRemotes = {
        "BerriesRemote";
    };
    Vulnerabilities = {
        "MoneyHack";
        "GodMode";
        "FruitDupe";
        "StatDupe";
    };
});

GameDetector:RegisterGameProfile(2753873545, {
    Name = "Blox Fruits";
    Category = "RPG";
    Remotes = {
        "CombatRemote";
        "FruitRemote";
        "MoneyRemote";
    };
    CurrencyRemotes = {
        "MoneyRemote";
        "FragmentsRemote";
    };
    Vulnerabilities = {
        "MoneyHack";
        "GodMode";
        "FruitDupe";
        "RaceDupe";
    };
});

return GameDetector;