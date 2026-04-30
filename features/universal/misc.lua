--[[
    Misc Module - Anti-AFK, Serverhop, Rejoin, Notify Spam, etc.
]]

local Misc = {
    Enabled = false;
    AntiAFKEnabled = false;
    NotifySpamEnabled = false;
    ChatSpyEnabled = false;

    Settings = {
        NotifySpamMessage = "0Day Hub";
        NotifySpamDelay = 0.5;
        ChatSpyPrefix = "/w ";
    };

    AntiAFKConnection = nil;
    NotifySpamConnection = nil;
    ChatSpyConnection = nil;
    OriginalChatHook = nil;
};

local Players = game:GetService("Players");
local ReplicatedStorage = game:GetService("ReplicatedStorage");
local TextChatService = game:GetService("TextChatService");
local Notifications = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents") and ReplicatedStorage.DefaultChatSystemChatEvents or nil;

function Misc:GetLocalPlayer()
    return Players.LocalPlayer;
end

function Misc:EnableAntiAFK(enable)
    self.AntiAFKEnabled = enable;

    if enable then
        local VirtualUser = game:GetService("VirtualUser");
        local player = self:GetLocalPlayer();

        if self.AntiAFKConnection then
            self.AntiAFKConnection:Disconnect();
        end

        self.AntiAFKConnection = player.Idled:Connect(function(waitTime)
            if self.AntiAFKEnabled then
                VirtualUser:CaptureController();
                VirtualUser:ClickButton2(Vector2.new());
            end
        end);
    else
        if self.AntiAFKConnection then
            self.AntiAFKConnection:Disconnect();
            self.AntiAFKConnection = nil;
        end
    end
end

function Misc:ServerHop()
    local success, result = pcall(function()
        local HttpService = game:GetService("HttpService");
        local TeleportService = game:GetService("TeleportService");
        local player = self:GetLocalPlayer();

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
                TeleportService:TeleportToPlaceInstance(game.PlaceId, targetServer.id, player);
                return true, "Teleporting to new server...";
            else
                return false, "No available servers found";
            end
        end

        return false, "Failed to fetch server list";
    end);

    return success, result;
end

function Misc:Rejoin()
    local TeleportService = game:GetService("TeleportService");
    local player = self:GetLocalPlayer();

    local success, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player);
    end);

    return success, err;
end

function Misc:TeleportToPrivateServer(accessCode)
    local success, result = pcall(function()
        local TeleportService = game:GetService("TeleportService");
        local player = self:GetLocalPlayer();

        TeleportService:TeleportToPlaceInstance(game.PlaceId, accessCode, player);
    end);

    return success, result;
end

function Misc:StartNotifySpam()
    self:StopNotifySpam();

    if not Notifications or not Notifications.SayMessageRequest then
        return false, "Chat system not available";
    end

    self.NotifySpamConnection = task.spawn(function()
        while self.NotifySpamEnabled do
            pcall(function()
                Notifications.SayMessageRequest:FireServer(self.Settings.NotifySpamMessage, "All");
            end);
            task.wait(self.Settings.NotifySpamDelay);
        end
    end);

    return true;
end

function Misc:StopNotifySpam()
    self.NotifySpamEnabled = false;
    if self.NotifySpamConnection then
        task.cancel(self.NotifySpamConnection);
        self.NotifySpamConnection = nil;
    end
end

function Misc:EnableNotifySpam(enable)
    self.NotifySpamEnabled = enable;

    if enable then
        self:StartNotifySpam();
    else
        self:StopNotifySpam();
    end
end

function Misc:SetNotifySpamMessage(message)
    self.Settings.NotifySpamMessage = message;
end

function Misc:SetNotifySpamDelay(delay)
    self.Settings.NotifySpamDelay = delay;
end

function Misc:EnableChatSpy(enable)
    self.ChatSpyEnabled = enable;

    if enable then
        self:StartChatSpy();
    else
        self:StopChatSpy();
    end
end

function Misc:StartChatSpy()
    self:StopChatSpy();

    if not Notifications or not Notifications.OnMessageDoneFiltering then
        return;
    end

    self.ChatSpyConnection = Notifications.OnMessageDoneFiltering.OnClientEvent:Connect(function(message, speaker)
        local player = self:GetLocalPlayer();

        if speaker ~= player.Name and message and message.Text then
            local prefix = self.Settings.ChatSpyPrefix;
            if message.Text:sub(1, 1) == "/" then
                prefix = "";
            end

            pcall(function()
                game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", {
                    Text = string.format("[%s]: %s", speaker, message.Text);
                    Color = Color3.fromRGB(255, 200, 0);
                    Font = Enum.Font.Code;
                    FontSize = Enum.FontSize.Size14;
                });
            end);
        end
    end);
end

function Misc:StopChatSpy()
    if self.ChatSpyConnection then
        self.ChatSpyConnection:Disconnect();
        self.ChatSpyConnection = nil;
    end
end

function Misc:ShowNotification(title, message, duration)
    pcall(function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage");
        if ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents") then
            local notifications = ReplicatedStorage.DefaultChatSystemChatEvents;

            local PlayerList = notification.Parent:FindFirstChild("PlayerList");
            if not PlayerList then return; end

            local UI = game:GetService("StarterGui"):GetCore("Chat");
        end);
    end);

    if game:GetService("StarterGui"):GetCore("Chat") then
        game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", {
            Text = string.format("[%s] %s", title or "0Day Hub", message or "");
            Color = Color3.fromRGB(0, 255, 255);
            Font = Enum.Font.Code;
            FontSize = Enum.FontSize.Size14;
        });
    end
end

function Misc:FillInventory(itemName, amount)
    local success, result = pcall(function()
        local player = self:GetLocalPlayer();
        local backpack = player:FindFirstChild("Backpack");
        local character = player.Character;

        if not backpack or not character then return false, "Inventory not found"; end

        local template = backpack:FindFirstChild(itemName) or character:FindFirstChild(itemName);
        if not template then
            for _, item in ipairs(backpack:GetChildren()) do
                if item.Name:lower():match(itemName:lower()) then
                    template = item;
                    break;
                end
            end
        end

        if not template then return false, "Item not found: " .. itemName; end

        local cloned = template:Clone();
        cloned.Parent = backpack;

        return true, "Item spawned";
    end);

    return success, result;
end

function Misc:CopyInventory()
    local player = self:GetLocalPlayer();
    local backpack = player:FindFirstChild("Backpack");
    if not backpack then return {}; end

    local items = {};
    for _, item in ipairs(backpack:GetChildren()) do
        table.insert(items, {
            Name = item.Name;
            ClassName = item.ClassName;
        });
    end

    return items;
end

function Misc:Reset()
    self.Enabled = false;
    self:EnableAntiAFK(false);
    self:EnableNotifySpam(false);
    self:EnableChatSpy(false);
end

return Misc;