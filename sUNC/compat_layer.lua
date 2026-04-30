--[[
    sUNC Compatibility Layer
    senS' Unified Naming Convention wrappers for multi-executor support
]]

local sUNC = {};

-- Environment getters
sUNC.getgenv = getgenv or function() return getgenv(); end;
sUNC.getrenv = getrenv or function() return getrenv(); end;
sUNC.getreg = getreg or function() return getreg(); end;

-- Closure functions
sUNC.hookfunction = hookfunction or function(f, nh) return hookfunction(f, nh); end;
sUNC.cloneref = cloneref or function(ref) return ref; end;
sUNC.loadstring = loadstring or loadstring;
sUNC.iscclosure = iscclosure or function(f) return type(f) == "function" and not iscclosure(f); end;
sUNC.isexecutorclosure = isexecutorclosure or function(f) return false; end;
sUNC.islclosure = islclosure or function(f) return type(f) == "function"; end;
sUNC.newcclosure = newcclosure or function(f) return newcclosure(f); end;
sUNC.checkcaller = checkcaller or function() return false; end;

-- Debug functions
sUNC.getupvalue = debug.getupvalue or function() end;
sUNC.setupvalue = debug.setupvalue or function() end;
sUNC.getconstants = debug.getconstants or function() return {}; end;
sUNC.getproto = debug.getproto or function() end;
sUNC.getprotos = debug.getprotos or function() return {}; end;

-- Metatable functions
sUNC.getrawmetatable = getrawmetatable or function() return nil; end;
sUNC.setrawmetatable = setrawmetatable or function() end;
sUNC.isreadonly = isreadonly or function() return false; end;
sUNC.setreadonly = setreadonly or function() end;

-- Instance functions
sUNC.getinstances = getinstances or function() return {}; end;
sUNC.getnilinstances = getnilinstances or function() return {}; end;
sUNC.compareinstances = compareinstances or function(a, b) return a == b; end;
sUNC.fireclickdetector = fireclickdetector or function() end;
sUNC.fireproximityprompt = fireproximityprompt or function() end;
sUNC.firetouchinterest = firetouchinterest or function() end;

-- Reflection functions
sUNC.gethiddenproperty = gethiddenproperty or function() return nil; end;
sUNC.sethiddenproperty = sethiddenproperty or function() end;
sUNC.getthreadidentity = getthreadidentity or function() return 2; end;
sUNC.setthreadidentity = setthreadidentity or function() end;
sUNC.isscriptable = isscriptable or function() return false; end;
sUNC.setscriptable = setscriptable or function() end;

-- Script functions
sUNC.getscripts = getscripts or function() return {}; end;
sUNC.getrunningscripts = getrunningscripts or function() return {}; end;
sUNC.getloadedmodules = getloadedmodules or function() return {}; end;
sUNC.getscriptbytecode = getscriptbytecode or function() return ""; end;
sUNC.getscripthash = getscripthash or function() return ""; end;
sUNC.getscriptclosure = getscriptclosure or function() return function() end; end;
sUNC.getsenv = getsenv or function() return {}; end;
sUNC.getcallingscript = getcallingscript or function() return nil; end;

-- Signal functions
sUNC.firesignal = firesignal or function() end;
sUNC.getconnections = getconnections or function() return {}; end;
sUNC.replicatesignal = replicatesignal or function() end;

-- Drawing functions
sUNC.drawing = drawing or {};
sUNC.cleardrawcache = cleardrawcache or function() end;
sUNC.getrenderproperty = getrenderproperty or function() return nil; end;
sUNC.setrenderproperty = setrenderproperty or function() end;

-- Misc functions
sUNC.identifyexecutor = identifyexecutor or function() return "Unknown"; end;
sUNC.request = request or function() return {success = false}; end;

-- Encoding functions
sUNC.base64encode = base64encode or function() end;
sUNC.base64decode = base64decode or function() end;

-- Filesystem functions (if available)
sUNC.readfile = readfile or function() return ""; end;
sUNC.writefile = writefile or function() end;
sUNC.appendfile = appendfile or function() end;
sUNC.delfile = delfile or function() end;
sUNC.isfile = isfile or function() return false; end;
sUNC.isfolder = isfolder or function() return false; end;
sUNC.listfiles = listfiles or function() return {}; end;
sUNC.makefolder = makefolder or function() end;
sUNC.getcustomasset = getcustomasset or function() return ""; end;

-- WebSocket functions
sUNC.WebSocket = WebSocket or nil;

-- Environment filtergc
sUNC.filtergc = filtergc or function() return {}; end;
sUNC.getgc = getgc or function() return {}; end;

-- NameCall method
sUNC.getnamecallmethod = getnamecallmethod or function() return nil; end;

-- Hook metamethod
sUNC.hookmetamethod = hookmetamethod or function() return function() end; end;

-- Function hash
sUNC.getfunctionhash = getfunctionhash or function() return 0; end;
sUNC.clonefunction = clonefunction or function(f) return f; end;
sUNC.restorefunction = restorefunction or function() return function() end; end;

-- Utility: Check if we're in an executor environment
function sUNC.isExecutor()
    return sUNC.identifyexecutor() ~= "Unknown";
end

-- Utility: Get executor name
function sUNC.executorName()
    return sUNC.identifyexecutor();
end

-- Utility: Safe call with pcall
function sUNC.safeCall(f, ...)
    local success, result = pcall(f, ...);
    return success, result;
end

return sUNC;