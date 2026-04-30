--[[
    Logger - Debug output control
]]

local Logger = {
    Enabled = true;
    Level = 2;
    Levels = {
        Trace = 0;
        Debug = 1;
        Info = 2;
        Warn = 3;
        Error = 4;
        Fatal = 5;
    };
    Prefix = "[0Day Hub]";
    UseColors = true;
};

function Logger:Log(level, message, ...)
    if not self.Enabled then return; end
    if level < self.Level then return; end

    local levelNames = {"TRACE", "DEBUG", "INFO", "WARN", "ERROR", "FATAL"};
    local prefix = string.format("%s [%s]", self.Prefix, levelNames[level + 1] or "INFO");

    local finalMessage = message;
    if #{...} > 0 then
        local args = {...};
        local formatted = {};
        for i, v in ipairs(args) do
            if type(v) == "table" then
                table.insert(formatted, self:TableToString(v));
            else
                table.insert(formatted, tostring(v));
            end
        end
        finalMessage = string.format(message, unpack(formatted));
    end

    if self.UseColors then
        local colors = {"\27[36m", "\27[37m", "\27[32m", "\27[33m", "\27[31m", "\27[35m"};
        print(string.format("%s\27[0m %s", prefix, finalMessage));
    else
        print(string.format("%s %s", prefix, finalMessage));
    end
end

function Logger:Trace(message, ...)
    self:Log(self.Levels.Trace, message, ...);
end

function Logger:Debug(message, ...)
    self:Log(self.Levels.Debug, message, ...);
end

function Logger:Info(message, ...)
    self:Log(self.Levels.Info, message, ...);
end

function Logger:Warn(message, ...)
    self:Log(self.Levels.Warn, message, ...);
end

function Logger:Error(message, ...)
    self:Log(self.Levels.Error, message, ...);
end

function Logger:Fatal(message, ...)
    self:Log(self.Levels.Fatal, message, ...);
end

function Logger:TableToString(tbl, indent)
    indent = indent or 0;
    local result = {};
    for k, v in pairs(tbl) do
        local key = type(k) == "string" and string.format('["%s"]', k) or string.format("[%s]", tostring(k));
        if type(v) == "table" then
            table.insert(result, string.format("%s%s = {\n%s%s}", string.rep("  ", indent), key, self:TableToString(v, indent + 1), string.rep("  ", indent)));
        else
            table.insert(result, string.format("%s%s = %s", string.rep("  ", indent), key, type(v) == "string" and string.format('"%s"', v) or tostring(v)));
        end
    end
    return table.concat(result, "\n");
end

function Logger:SetLevel(level)
    self.Level = level;
end

function Logger:SetEnabled(enabled)
    self.Enabled = enabled;
end

return Logger;