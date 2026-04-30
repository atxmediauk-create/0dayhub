--[[
    Service Analyzer - Scans for exposed services and potential vulnerabilities
]]

local ServiceAnalyzer = {
    ExposedServices = {};
    DangerousEndpoints = {};
    ServiceMap = {};
};

function ServiceAnalyzer:ScanServices()
    local results = {
        Success = true;
        ExposedServices = {};
        DangerousEndpoints = {};
    };

    local knownServices = {
        "DataStoreService";
        "MessagingService";
        "TeleportService";
        "GameScheduleService";
        "PlayerEmulatorService";
        "AnalyticsService";
        "LuaWebService";
    };

    for _, serviceName in ipairs(knownServices) do
        local success, service = pcall(function()
            return game:GetService(serviceName);
        end);

        if success and service then
            local exposure = {
                ServiceName = serviceName;
                Exposed = true;
                RiskLevel = "Unknown";
                Methods = {};
            };

            if serviceName == "DataStoreService" then
                exposure.RiskLevel = "High";
                table.insert(exposure.Methods, "GetDataStore - Potential data manipulation");
                table.insert(exposure.Methods, "ListDataStores - Information disclosure");
            elseif serviceName == "TeleportService" then
                exposure.RiskLevel = "Medium";
                table.insert(exposure.Methods, "Teleport - Forced teleportation");
            elseif serviceName == "MessagingService" then
                exposure.RiskLevel = "Medium";
                table.insert(exposure.Methods, "PublishAsync - Cross-server communication");
            elseif serviceName == "PlayerEmulatorService" then
                exposure.RiskLevel = "High";
                table.insert(exposure.Methods, "PlayerEmulation - Identity spoofing");
            end

            table.insert(results.ExposedServices, exposure);

            if exposure.RiskLevel == "High" then
                table.insert(results.DangerousEndpoints, exposure);
            end
        end
    end

    return results;
end

function ServiceAnalyzer:CheckDataStoreExposure()
    local results = {};

    local success, service = pcall(function()
        return game:GetService("DataStoreService");
    end);

    if not success then
        return {Exposed = false, Reason = "Service not accessible"};
    end

    results.Exposed = true;
    results.RiskLevel = "High";
    results.Opportunities = {};

    table.insert(results.Opportunities, {
        Type = "InventoryManipulation";
        Description = "DataStore Get/Set methods may be exposed";
    });

    table.insert(results.Opportunities, {
        Type = "CurrencyManipulation";
        Description = "Money values in DataStore may be modifiable";
    });

    table.insert(results.Opportunities, {
        Type = "ProgressManipulation";
        Description = "Game progress may be alterable";
    });

    return results;
end

function ServiceAnalyzer:CheckTeleportService()
    local results = {};

    local success, service = pcall(function()
        return game:GetService("TeleportService");
    end);

    if not success then
        return {Exposed = false};
    end

    results.Exposed = true;
    results.Capabilities = {
        "TeleportToPlace - Force teleport to specific game";
        "TeleportToPlayer - Teleport to another player's server";
        "GetPlayerPlaceId - May reveal hidden game IDs";
    };

    return results;
end

function ServiceAnalyzer:CheckPlayerEmulator()
    local results = {};

    local success, service = pcall(function()
        return game:GetService("PlayerEmulatorService");
    end);

    if not success then
        return {Exposed = false};
    end

    results.Exposed = true;
    results.RiskLevel = "High";
    results.Warnings = {
        "Player identity can be spoofed";
        "May bypass certain anti-exploit checks";
    };

    return results;
end

function ServiceAnalyzer:AnalyzeEnvironment()
    local analysis = {
        GlobalEnvironment = {};
        PotentialExposedGlobals = {};
        DangerousPatterns = {};
    };

    local env = getgenv();
    if env then
        for k, v in pairs(env) do
            if type(v) == "function" then
                local nameLower = tostring(k):lower();
                if nameLower:match("hook") or nameLower:match("send") or nameLower:match("http") then
                    table.insert(analysis.PotentialExposedGlobals, {
                        Name = k;
                        Type = type(v);
                        Suspicious = true;
                    });
                end
            end
        end
    end

    return analysis;
end

return ServiceAnalyzer;