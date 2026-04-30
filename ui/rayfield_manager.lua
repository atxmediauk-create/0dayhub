--[[
    Rayfield Manager - Handles Rayfield UI creation and management
]]

local RayfieldManager = {
    Window = nil;
    Tabs = {};
    Initialized = false;
    Features = {};
};

local Rayfield = nil;

function RayfieldManager:LoadRayfield()
    if not Rayfield then
        Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))();
    end
    return Rayfield;
end

function RayfieldManager:CreateWindow(config)
    local Rayfield = self:LoadRayfield();

    self.Window = Rayfield:CreateWindow({
        Name = config.Name or "0Day Hub";
        Icon = config.Icon or 0;
        LoadingTitle = config.LoadingTitle or "0Day Hub";
        LoadingSubtitle = config.LoadingSubtitle or "Universal Exploit Hub";
        Theme = config.Theme or "Default";
        ToggleUIKeybind = config.ToggleKeybind or "K";
        ConfigurationSaving = {
            Enabled = true;
            FolderName = "0DayHub";
            FileName = "Config";
        };
        Discord = {
            Enabled = false;
        };
        KeySystem = false;
    });

    return self.Window;
end

function RayfieldManager:CreateTab(name, icon)
    if not self.Window then return nil; end

    local tab = self.Window:CreateTab(name, icon or 0);
    self.Tabs[name] = tab;
    return tab;
end

function RayfieldManager:CreateSection(tab, name)
    if not tab then return nil; end
    return tab:CreateSection(name);
end

function RayfieldManager:CreateButton(tab, config)
    if not tab then return nil; end

    return tab:CreateButton({
        Name = config.Name or "Button";
        Callback = config.Callback or function() end;
    });
end

function RayfieldManager:CreateToggle(tab, config)
    if not tab then return nil; end

    return tab:CreateToggle({
        Name = config.Name or "Toggle";
        CurrentValue = config.Default or false;
        Flag = config.Flag or config.Name;
        Callback = config.Callback or function() end;
    });
end

function RayfieldManager:CreateSlider(tab, config)
    if not tab then return nil; end

    return tab:CreateSlider({
        Name = config.Name or "Slider";
        Range = config.Range or {0, 100};
        Increment = config.Increment or 1;
        Suffix = config.Suffix or "";
        CurrentValue = config.Default or 50;
        Flag = config.Flag or config.Name;
        Callback = config.Callback or function() end;
    });
end

function RayfieldManager:CreateInput(tab, config)
    if not tab then return nil; end

    return tab:CreateInput({
        Name = config.Name or "Input";
        CurrentValue = config.Default or "";
        PlaceholderText = config.Placeholder or "";
        RemoveTextAfterFocusLost = config.RemoveTextAfterFocusLost or false;
        Flag = config.Flag or config.Name;
        Callback = config.Callback or function() end;
    });
end

function RayfieldManager:CreateDropdown(tab, config)
    if not tab then return nil; end

    return tab:CreateDropdown({
        Name = config.Name or "Dropdown";
        Options = config.Options or {"Option 1", "Option 2"};
        CurrentOption = config.Default or {config.Options[1]};
        MultipleOptions = config.MultipleOptions or false;
        Flag = config.Flag or config.Name;
        Callback = config.Callback or function() end;
    });
end

function RayfieldManager:CreateColorPicker(tab, config)
    if not tab then return nil; end

    return tab:CreateColorPicker({
        Name = config.Name or "Color Picker";
        Color = config.Default or Color3.fromRGB(255, 255, 255);
        Flag = config.Flag or config.Name;
        Callback = config.Callback or function() end;
    });
end

function RayfieldManager:CreateDivider(tab)
    if not tab then return nil; end
    return tab:CreateDivider();
end

function RayfieldManager:GetTab(name)
    return self.Tabs[name];
end

function RayfieldManager:Notify(title, message, duration)
    if Rayfield and self.Window then
        Rayfield:Notify({
            Title = title or "0Day Hub";
            Content = message or "";
            Duration = duration or 5;
        });
    end
end

function RayfieldManager:Destroy()
    if Rayfield then
        Rayfield:Destroy();
    end
    self.Window = nil;
    self.Tabs = {};
    self.Initialized = false;
end

function RayfieldManager:IsVisible()
    if Rayfield then
        return Rayfield:IsVisible();
    end
    return false;
end

function RayfieldManager:SetVisibility(visible)
    if Rayfield then
        Rayfield:SetVisibility(visible);
    end
end

function RayfieldManager:LoadConfiguration()
    if Rayfield then
        pcall(function()
            Rayfield:LoadConfiguration();
        end);
    end
end

return RayfieldManager;