--[[
    Config Manager - Save/Load user preferences
]]

local ConfigManager = {
    FolderName = "0DayHub";
    FileName = "Config";
    Config = {};
    Defaults = {};
    Loaded = false;
    AutoSave = true;
    SaveInterval = 30;
};

function ConfigManager:Initialize(defaults)
    self.Defaults = defaults or {};
    self.Config = {};

    for k, v in pairs(self.Defaults) do
        if type(v) == "table" then
            self.Config[k] = self:DeepCopy(v);
        else
            self.Config[k] = v;
        end
    end

    self:Load();
    self:StartAutoSave();
end

function ConfigManager:DeepCopy(tbl)
    if type(tbl) ~= "table" then return tbl; end
    local copy = {};
    for k, v in pairs(tbl) do
        copy[k] = self:DeepCopy(v);
    end
    return copy;
end

function ConfigManager:Get(key, default)
    if self.Config[key] ~= nil then
        return self.Config[key];
    end
    return default or self.Defaults[key];
end

function ConfigManager:Set(key, value)
    self.Config[key] = value;
end

function ConfigManager:GetAll()
    return self.Config;
end

function ConfigManager:Load()
    local success, result = pcall(function()
        if not isfile then return false; end
        local filePath = self.FolderName .. "/" .. self.FileName .. ".json";
        if not isfile(filePath) then return false; end
        local content = readfile(filePath);
        if content and content ~= "" then
            local decoded = game:GetService("HttpService"):JSONDecode(content);
            if decoded then
                for k, v in pairs(decoded) do
                    self.Config[k] = v;
                end
                self.Loaded = true;
                return true;
            end
        end
        return false;
    end);

    return success and result;
end

function ConfigManager:Save()
    local success, result = pcall(function()
        if not makefolder or not writefile then return false; end
        makefolder(self.FolderName);
        local filePath = self.FolderName .. "/" .. self.FileName .. ".json";
        local encoded = game:GetService("HttpService"):JSONEncode(self.Config);
        writefile(filePath, encoded);
        return true;
    end);

    return success and result;
end

function ConfigManager:StartAutoSave()
    if self.AutoSave then
        task.spawn(function()
            while self.AutoSave do
                task.wait(self.SaveInterval);
                self:Save();
            end
        end);
    end
end

function ConfigManager:Reset()
    self.Config = self:DeepCopy(self.Defaults);
    self:Save();
end

function ConfigManager:Delete()
    local success = pcall(function()
        if delfile then
            local filePath = self.FolderName .. "/" .. self.FileName .. ".json";
            if isfile(filePath) then
                delfile(filePath);
            end
        end
    end);
    return success;
end

return ConfigManager;