print("LevelSaken loading...")

local success, err = pcall(function()

local svc = {
    Players      = game:GetService("Players"),
    Run          = game:GetService("RunService"),
    Input        = game:GetService("UserInputService"),
    RS           = game:GetService("ReplicatedStorage"),
    WS           = game:GetService("Workspace"),
    TweenService = game:GetService("TweenService"),
    TextChat     = game:GetService("TextChatService"),
    Http         = game:GetService("HttpService"),
    SoundService = game:GetService("SoundService"),
    Stats        = game:GetService("Stats"),
    StarterGui   = game:GetService("StarterGui"),
}

local lp  = svc.Players.LocalPlayer
local gui = lp:WaitForChild("PlayerGui", 10)

local fs = {
    hasFolder  = isfolder       or function() return false end,
    makeFolder = makefolder     or function() end,
    write      = writefile      or function() end,
    hasFile    = isfile         or function() return false end,
    read       = readfile       or function() return "" end,
    listFiles  = listfiles      or function() return {} end,
    delFile    = delfile        or function() end,
    asset      = getcustomasset or function(p) return p end,
}

local WindUI
do
    local urls = {
        "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
        "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
    }
    for _, url in ipairs(urls) do
        local ok, res = pcall(function() return loadstring(game:HttpGet(url))() end)
        if ok and type(res) == "table" and type(res.CreateWindow) == "function" then
            WindUI = res
            break
        end
    end
end
if not WindUI then
    error("Failed to load WindUI library")
end

-- Edit these two when you ship an update. Newest entry goes on top.
local VERSION = "v34"
local CHANGELOG = {
    { "v34 - Smart Hold", "The full hit-window test was never used live. Now Block leaves on the last safe frame and checks where the box will be, so baits are filtered and real swings are not skipped. New Safety margin slider. Stalker ids filled in." },
    { "v33 - ID finder removed", "Attack ID learning is gone. Paste Stalker ids into STALKER_SOUNDS and STALKER_ANIMS near the top of the script." },
    { "v31 - Footsteps off", "A killer walking no longer counts as a swing: step sounds are ignored by name, and any sound repeating like footsteps gets muted." },
    { "v30 - Stalker and auto IDs", "Stalker slashes are tracked. Better Detection guesses less far ahead (Prediction slider)." },
    { "v29 - HDT hunts", "HDT now faces the killer the whole way and runs into his body, leading where he is going, instead of walking to a spot in front of him." },
    { "v28 - Box off", "The blue box is deleted the moment the game's own attack box appears." },
    { "v27 - Close range", "A swing that starts within 7 studs is blocked no matter where he faces. Show Blue Box also reveals the game's real attack box." },
    { "v26 - Slasher ears", "Slasher swings are now caught by sound as well as animation." },
    { "v25 - Real hitboxes", "Reads the killer's own attack box by name, never anyone else's. Box size and windup are now measured off his swings as you play." },
    { "v24 - Instant block", "Removed the v23 wait, which made blocks late in real matches. Block goes the first frame the swing can reach you." },
    { "v23 - Anti bait", "Block now waits for the last safe frame of each swing. A killer who swings and backs off or turns away shows it before you press. Fast swings are still instant." },
    { "v22 - No more waiting", "Better Detection has no settings: you are in his box, you block. HDT walks into the hitbox instead of the body. New look and a live block HUD." },
    { "v21 - Honest parry", "PARRY only shows when the game itself confirms the block. A block that hit nothing is no longer counted as worked." },
    { "v20 - Low FPS", "Block delay now stays on time at low FPS. New Boost FPS switch on the Home tab. Lighter drawing and Timing Readout (now off by default)." },
    { "v19 - Friendlier menu", "New Home tab with one-tap auto block setups. Changelog tab. Clearer tab names. Advanced settings folded away." },
    { "v18 - Flicks", "A killer who snaps toward you, or runs in from an angle, now skips the block delay." },
    { "v17 - Honest hitboxes", "The blue box shows exactly the area being checked. Timing Readout added. Removed extra waiting on long windups." },
    { "Earlier in the rework", "Hitbox Dragging rebuilt to walk like a real player, plus a round of performance fixes." },
}

-- paste Stalker ids here, numbers in quotes: { "123456789", "987654321" }
local STALKER_SOUNDS = { "97400544481590", "117759215722948" }
local STALKER_ANIMS  = { "136168895669627", "125797903667009", "112134063045184" }

local CFG_ROOT      = "v1prware"
local CFG_DIR       = CFG_ROOT .. "/configs"
local LAST_CFG_FILE = CFG_ROOT .. "/last_config.txt"
local AUTOLOAD_FILE = CFG_ROOT .. "/autoload.txt"
local AUTOLOAD_ON_F = CFG_ROOT .. "/autoload_enabled.txt"

local function ensureCfgDirs()
    pcall(function()
        if not fs.hasFolder(CFG_ROOT) then fs.makeFolder(CFG_ROOT) end
        if not fs.hasFolder(CFG_DIR)  then fs.makeFolder(CFG_DIR)  end
    end)
end
ensureCfgDirs()

local initialCfgName = "v1prware"
pcall(function()
    if fs.hasFile(AUTOLOAD_FILE) then
        local a = tostring(fs.read(AUTOLOAD_FILE) or ""):gsub("[%c%s]+", "")
        if a ~= "" then initialCfgName = a end
    elseif fs.hasFile(LAST_CFG_FILE) then
        local l = tostring(fs.read(LAST_CFG_FILE) or ""):gsub("[%c%s]+", ""):gsub("%.json$", "")
        if l ~= "" then initialCfgName = l end
    end
end)

pcall(function()
    if type(WindUI.AddTheme) == "function" then
        WindUI:AddTheme({
            Name = "V1prSaken",
            Accent = Color3.fromHex("#E11D48"),
            Dialog = Color3.fromHex("#0D0A14"),
            Outline = Color3.fromHex("#7C3AED"),
            Text = Color3.fromHex("#F8FAFC"),
            Placeholder = Color3.fromHex("#A78BFA"),
            Background = Color3.fromHex("#08060E"),
            Button = Color3.fromHex("#1A1328"),
            Icon = Color3.fromHex("#FB7185"),
        })
    end
    pcall(function()
        local function grad(a, b, rot)
            return WindUI:Gradient({ ["0"] = { Color = Color3.fromHex(a), Transparency = 0 }, ["100"] = { Color = Color3.fromHex(b), Transparency = 0 } }, { Rotation = rot or 25 })
        end
        local t = WindUI.Themes.V1prSaken
        t.Background = grad("#1A0B22", "#07050C", 115)
        t.Button = grad("#E11D48", "#7C3AED")
        t.Toggle = grad("#FB7185", "#8B5CF6")
        t.Slider = grad("#FB7185", "#8B5CF6", 0)
        t.Checkbox = grad("#E11D48", "#8B5CF6", 45)
        t.Primary = Color3.fromHex("#E11D48")
        t.ElementBackground = Color3.fromHex("#C4B5FD")
        t.ElementBackgroundTransparency = 0.93
    end)
    if type(WindUI.SetTheme) == "function" then
        WindUI:SetTheme("V1prSaken")
    end
end)

local winW, winH, minW, minH = 660, 495, 560, 350
pcall(function()
    local cam = svc.WS.CurrentCamera
    local vp = cam and cam.ViewportSize
    if vp and vp.X > 0 and vp.Y > 0 then
        winW = math.clamp(vp.X - 40, 320, 660)
        winH = math.clamp(vp.Y - 60, 260, 495)
        minW = math.min(minW, winW)
        minH = math.min(minH, winH)
    end
end)

local realWin = WindUI:CreateWindow({
    Title = "LevelSaken",
    Icon = "swords",
    Author = "LevelSaken • V1prSaken",
    Folder = "v1prware_windui",
    Size = UDim2.fromOffset(winW, winH),
    MinSize = Vector2.new(minW, minH),
    SideBarWidth = 180,
    Theme = "V1prSaken",
    Transparent = false,
    HideSearchBar = false,
    ScrollBarEnabled = true,
    Resizable = true,
    NewElements = true,
    Radius = 18,
    Topbar = { Height = 46, ButtonsType = "Mac" },
    User = { Enabled = true, Anonymous = false },
    ToggleKey = Enum.KeyCode.L,
    OpenButton = {
        Title = "LevelSaken",
        Icon = "swords",
        CornerRadius = UDim.new(0, 14),
        StrokeThickness = 2,
        Color = ColorSequence.new(
            Color3.fromHex("#E11D48"),
            Color3.fromHex("#7C3AED")
        ),
        Draggable = true,
        OnlyMobile = false,
        Enabled = true,
    },
})

pcall(function()
    realWin:EditOpenButton({
        Title = "LevelSaken",
        Icon = "swords",
        CornerRadius = UDim.new(0, 14),
        StrokeThickness = 2,
        Color = ColorSequence.new(
            Color3.fromHex("#E11D48"),
            Color3.fromHex("#7C3AED")
        ),
        Draggable = true,
        OnlyMobile = false,
        Enabled = true,
    })
end)

pcall(function()
    if realWin.Tag then
        realWin:Tag({
            Title = "V1prSaken",
            Icon = "flame",
            Color = Color3.fromHex("#E11D48"),
            Border = true,
            Radius = 10,
        })
        realWin:Tag({
            Title = VERSION,
            Icon = "sparkles",
            Color = Color3.fromHex("#7C3AED"),
            Border = true,
            Radius = 10,
        })
    end
end)

local ui = WindUI
local origNotify = WindUI.Notify
function ui:Notify(c)
    pcall(function()
        origNotify(WindUI, {
            Title = tostring((c and c.Title) or "LevelSaken"),
            Content = tostring((c and c.Content) or ""),
            Duration = tonumber(c and c.Duration) or 3,
        })
    end)
end
function ui:SetFont() end

local v1prConfig = {
    activeConfig    = initialCfgName,
    autoloadConfig  = initialCfgName,
    autoloadEnabled = true,
    autoSaveEnabled = true,
    _registry       = {},
    _values         = {},
    _dirty          = false,
    _initializing   = true,
    _loading        = false,
    _loadToken      = 0,
    _firedByElem    = {},
}

pcall(function()
    if fs.hasFile(AUTOLOAD_ON_F) then
        local s = tostring(fs.read(AUTOLOAD_ON_F) or ""):lower()
        if s:find("false", 1, true) or s == "0" then
            v1prConfig.autoloadEnabled = false
        end
    end
end)

local function sanitizeCfgName(name)
    name = tostring(name or ""):gsub("[\\/:*?\"<>|]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%.json$", "")
    return (name ~= "") and name or "v1prware"
end

local function cfgPathFor(name)
    return CFG_DIR .. "/" .. sanitizeCfgName(name) .. ".json"
end

local function applyWidgetValue(elem, kind, val)
    if type(elem) ~= "table" then return end
    pcall(function()
        if kind == "Dropdown" then
            if elem.Select then elem:Select(val); return end
        else
            if elem.Set then elem:Set(val); return end
        end
        if elem.SetValue then elem:SetValue(val)
        elseif elem.SetState then elem:SetState(val)
        elseif elem.Select then elem:Select(val) end
    end)
end

function v1prConfig:List()
    ensureCfgDirs()
    local names, seen = {}, {}
    local function addName(n)
        n = sanitizeCfgName(n)
        if not seen[n] then seen[n] = true; names[#names + 1] = n end
    end
    pcall(function()
        for _, p in ipairs(fs.listFiles(CFG_DIR) or {}) do
            local fname = tostring(p):match("([^/\\]+)$")
            if fname and fname:lower():sub(-5) == ".json" then
                addName(fname:sub(1, -6))
            end
        end
    end)
    addName(self.activeConfig)
    table.sort(names)
    return names
end

function v1prConfig:Save(name)
    local target = sanitizeCfgName(name or self.activeConfig)
    self.activeConfig = target
    ensureCfgDirs()
    local payload = {}
    for flag, val in pairs(self._values) do
        payload[flag] = val
    end
    local okJson, encoded = pcall(function() return svc.Http:JSONEncode(payload) end)
    if okJson and encoded then
        pcall(fs.write, cfgPathFor(target), encoded)
        pcall(fs.write, LAST_CFG_FILE, target .. ".json")
        self._dirty = false
    end
    return true
end

-- change a setting from code and keep the widget, the saved value and the script in step
function v1prConfig:Apply(flag, val)
    local entry = self._registry[flag]
    if not entry then return false end
    self._values[flag] = val
    applyWidgetValue(entry.elem, entry.kind, val)
    if entry.callback then pcall(entry.callback, val) end
    self._dirty = true
    return true
end

function v1prConfig:Load(name, silent)
    local target = sanitizeCfgName(name or self.activeConfig)
    self.activeConfig = target
    ensureCfgDirs()
    pcall(fs.write, LAST_CFG_FILE, target .. ".json")

    local path = cfgPathFor(target)
    if not fs.hasFile(path) then
        if not silent then
            ui:Notify({ Title = "Configs", Content = "No saved file found for '" .. target .. "'", Duration = 3 })
        end
        return false
    end
    local okRead, raw = pcall(fs.read, path)
    if not okRead or type(raw) ~= "string" or raw == "" then return false end
    local okDec, decoded = pcall(function() return svc.Http:JSONDecode(raw) end)
    if not okDec or type(decoded) ~= "table" then return false end

    self._loadToken = (self._loadToken or 0) + 1
    local myToken = self._loadToken
    self._loading = true
    self._firedByElem = {}

    local changed = {}
    for flag, entry in pairs(self._registry) do
        local savedVal = decoded[flag]
        if savedVal ~= nil then
            local prevVal = self._values[flag]
            if prevVal == nil then prevVal = entry.default end
            if savedVal ~= prevVal or type(savedVal) == "table" then
                self._values[flag] = savedVal
                changed[flag] = savedVal
                applyWidgetValue(entry.elem, entry.kind, savedVal)
            else
                self._values[flag] = savedVal
            end
        end
    end

    task.wait(0.05)
    for flag, savedVal in pairs(changed) do
        local entry = self._registry[flag]
        if entry and not self._firedByElem[flag] and entry.callback then
            pcall(entry.callback, savedVal)
        end
    end

    if self._loadToken == myToken then
        self._loading = false
        self._dirty = false
    end
    if not silent then
        ui:Notify({ Title = "Configs", Content = "Loaded config: " .. target, Duration = 3 })
    end
    return true
end

function v1prConfig:Delete(name)
    local target = sanitizeCfgName(name or self.activeConfig)
    local path = cfgPathFor(target)
    if fs.hasFile(path) then
        pcall(fs.delFile, path)
        if self.autoloadConfig == target then
            self.autoloadConfig = "v1prware"
            pcall(fs.write, AUTOLOAD_FILE, "v1prware")
        end
        ui:Notify({ Title = "Configs", Content = "Deleted config: " .. target, Duration = 3 })
        return true
    end
    ui:Notify({ Title = "Configs", Content = "Config not found: " .. target, Duration = 3 })
    return false
end

function v1prConfig:SetAutoload(name)
    local target = sanitizeCfgName(name or self.activeConfig)
    self.autoloadConfig = target
    ensureCfgDirs()
    if not fs.hasFile(cfgPathFor(target)) or self._dirty then
        self:Save(target)
    end
    pcall(fs.write, AUTOLOAD_FILE, target)
    pcall(fs.write, AUTOLOAD_ON_F, self.autoloadEnabled and "true" or "false")
    ui:Notify({ Title = "Autoload", Content = "Autoload set to: " .. target, Duration = 3 })
end

function v1prConfig:SetAutoloadEnabled(on)
    self.autoloadEnabled = (on == true)
    ensureCfgDirs()
    pcall(fs.write, AUTOLOAD_ON_F, self.autoloadEnabled and "true" or "false")
end

local navMain     = realWin:Section({ Title = "Main",     Icon = "compass",   Opened = true })
local navCombat   = realWin:Section({ Title = "Combat",   Icon = "swords",    Opened = true })
local navMisc     = realWin:Section({ Title = "Extras",   Icon = "wrench",    Opened = true })
local navSettings = realWin:Section({ Title = "Settings", Icon = "settings",  Opened = true })

local TAB_NAV = {
    Home                = navMain,
    Changelog           = navMain,
    Global              = navMain,
    ESP                 = navMain,
    Generators          = navMain,
    Killer              = navCombat,
    Guest1337           = navCombat,
    Survivors           = navCombat,
    ["Killers +"]       = navCombat,
    Aimbot              = navCombat,
    Antis               = navCombat,
    Items               = navMisc,
    Music               = navMisc,
    Character           = navMisc,
    ["Misc +"]          = navMisc,
    Setting             = navSettings,
    Interface           = navSettings,
    Credits             = navSettings,
}

local function descOf(c)
    local d = c and (c.Desc or c.Description)
    if d == nil or d == "" then return nil end
    return tostring(d)
end

local function wrapConfigElement(flag, kind, defaultVal, rawCb, createFn)
    local trackedCb = function(val)
        local storeVal = val
        if type(storeVal) == "table" and kind ~= "Dropdown" then
            storeVal = storeVal[1]
            if storeVal == nil then
                for k, v in pairs(val) do if v then storeVal = k; break end end
            end
        end
        if flag then
            v1prConfig._values[flag] = storeVal
            if v1prConfig._loading then
                v1prConfig._firedByElem[flag] = true
            elseif not v1prConfig._initializing then
                v1prConfig._dirty = true
            end
        end
        if rawCb then return rawCb(val) end
    end
    local elem = createFn(trackedCb)
    if flag then
        v1prConfig._values[flag] = defaultVal
        v1prConfig._registry[flag] = {
            flag = flag,
            kind = kind,
            elem = elem,
            default = defaultVal,
            callback = rawCb,
        }
    end
    return elem
end

local function makeSectionProxy(realContainer)
    local sec = {}
    function sec:Toggle(c)
        local rawDef = c.Value
        if rawDef == nil then rawDef = c.Default end
        local def = (rawDef == true)
        return wrapConfigElement(c.Flag, "Toggle", def, c.Callback, function(cb)
            return realContainer:Toggle({
                Title = c.Title,
                Desc = descOf(c),
                Type = c.Type or "Checkbox",
                Value = def,
                Callback = cb,
            })
        end)
    end
    function sec:Slider(c)
        local v = c.Value or {}
        local step = c.Step or v.Step or 1
        local def = (v.Default ~= nil) and v.Default or (v.Min or 0)
        return wrapConfigElement(c.Flag, "Slider", def, c.Callback, function(cb)
            return realContainer:Slider({
                Title = c.Title,
                Desc = descOf(c),
                Step = step,
                Value = {
                    Min = v.Min or 0,
                    Max = v.Max or 100,
                    Default = def,
                },
                Callback = cb,
            })
        end)
    end
    function sec:Dropdown(c)
        local def = c.Value
        return wrapConfigElement(c.Flag, "Dropdown", def, c.Callback, function(cb)
            local dd = realContainer:Dropdown({
                Title = c.Title,
                Desc = descOf(c),
                Values = c.Values or {},
                Value = def,
                Multi = (c.Multi == true),
                AllowNone = (c.AllowNone == true),
                Callback = cb,
            })
            if type(dd) == "table" and not dd.UpdateOptions then
                function dd:UpdateOptions(list, sel)
                    if self.Refresh then pcall(self.Refresh, self, list) end
                    if sel ~= nil and self.Select then pcall(self.Select, self, sel) end
                end
            end
            return dd
        end)
    end
    function sec:Input(c)
        local rawDef = c.Value
        if rawDef == nil then rawDef = c.Default end
        local def = tostring(rawDef or "")
        return wrapConfigElement(c.Flag, "Input", def, c.Callback, function(cb)
            return realContainer:Input({
                Title = c.Title,
                Desc = descOf(c),
                Value = def,
                Placeholder = c.Placeholder or "",
                Callback = cb,
            })
        end)
    end
    function sec:Keybind(c)
        local rawDef = c.Value
        if rawDef == nil then rawDef = c.Default end
        local def = tostring(rawDef or "F")
        return wrapConfigElement(c.Flag, "Keybind", def, c.Callback, function(cb)
            return realContainer:Keybind({
                Title = c.Title,
                Desc = descOf(c),
                Value = def,
                Callback = cb,
            })
        end)
    end
    function sec:Button(c)
        return realContainer:Button({
            Title = c.Title,
            Desc = descOf(c),
            Callback = c.Callback,
        })
    end
    function sec:Paragraph(c)
        if realContainer.Paragraph then
            local thumb = c.Thumbnail
            if type(thumb) == "table" then thumb = thumb.Image end
            if thumb == "" then thumb = nil end
            local ok, res = pcall(function()
                return realContainer:Paragraph({
                    Title = c.Title,
                    Desc = c.Desc or c.Content or "",
                    Color = c.Color,
                    Image = c.Image,
                    ImageSize = c.ImageSize,
                    Thumbnail = thumb,
                    ThumbnailSize = c.ThumbnailSize,
                    Locked = c.Locked,
                    Buttons = c.Buttons,
                })
            end)
            if ok then return res end
            local ok2, res2 = pcall(function()
                return realContainer:Paragraph({
                    Title = c.Title,
                    Desc = c.Desc or c.Content or "",
                    Buttons = c.Buttons,
                })
            end)
            if ok2 then return res2 end
            local ok3, res3 = pcall(function()
                return realContainer:Paragraph({
                    Title = c.Title,
                    Desc = c.Desc or c.Content or "",
                })
            end)
            if ok3 then return res3 end
        end
    end
    return sec
end

-- shown names only: the keys above stay as they are
local TAB_SHOWN = {
    Global = "Stamina & Hitbox", Guest1337 = "Guest Auto Block", Killer = "Killer Defense",
    ["Killers +"] = "Killer Abilities", Character = "Extra Scripts", ["Misc +"] = "Movement & Camera",
    Setting = "Name & Device", Interface = "Configs & Theme",
}

local TAB_COLOR = {
    [navMain] = Color3.fromHex("#E11D48"), [navCombat] = Color3.fromHex("#7C3AED"),
    [navMisc] = Color3.fromHex("#2563EB"), [navSettings] = Color3.fromHex("#475569"),
}
local win = {}
local homeTabIndex = nil
function win:Tab(c)
    local title = tostring((c and c.Title) or "Tab")
    local nav = TAB_NAV[title]
    local target = nav or realWin
    local realTab = target:Tab({
        Title = TAB_SHOWN[title] or title,
        Icon = (c and c.Icon) or "circle",
        IconColor = TAB_COLOR[nav],
        IconShape = "Square",
    })
    if title == "Home" then homeTabIndex = realTab.Index end
    local tabProxy = makeSectionProxy(realTab)
    function tabProxy:Section(sc)
        local realSec = realTab:Section({
            Title = tostring((sc and sc.Title) or ""),
            Icon = sc and sc.Icon or nil,
            Opened = (sc == nil or sc.Opened ~= false),
            Box = true,
        })
        return makeSectionProxy(realSec)
    end
    return tabProxy
end
function win:SetToggleKey(kc) pcall(function() realWin:SetToggleKey(kc) end) end
function win:EditOpenButton(cfg) pcall(function() realWin:EditOpenButton(cfg) end) end
function win:Destroy() pcall(function() realWin:Destroy() end) end
function win:Close() pcall(function() realWin:Close() end) end

local function notify(title, content, duration)
    pcall(function()
        ui:Notify({ Title = title, Content = content, Duration = duration or 3 })
    end)
end

local function safeRequire(mod)
    if not mod or not mod:IsA("ModuleScript") then return nil end
    local ok, res = pcall(require, mod)
    return ok and res or nil
end

local function findPath(root, ...)
    local cur = root
    for _, name in ipairs({ ... }) do
        if not cur then return nil end
        cur = cur:FindFirstChild(name)
    end
    return cur
end

local getTeamFolder
do
    local playersRoot, cache = nil, {}
    getTeamFolder = function(name)
        if not playersRoot or not playersRoot.Parent then
            playersRoot = svc.WS:FindFirstChild("Players")
            cache = {}
            if not playersRoot then return nil end
        end
        local f = cache[name]
        if f and f.Parent == playersRoot then return f end
        f = playersRoot:FindFirstChild(name)
        cache[name] = f
        return f
    end
end

local function getIngame()
    local m = svc.WS:FindFirstChild("Map")
    return m and m:FindFirstChild("Ingame")
end

local function getMapContent()
    local ig = getIngame()
    return ig and ig:FindFirstChild("Map")
end

local _networkModule = nil
local function getNetwork()
    if _networkModule then return _networkModule end
    local ok, m = pcall(function() return require(svc.RS.Modules.Network.Network) end)
    if ok and m then _networkModule = m end
    return _networkModule
end

local _hbRemote = nil
local function hbGetRemote()
    if _hbRemote and _hbRemote.Parent then return _hbRemote end
    local ok, re = pcall(function()
        local netFolder = svc.RS:FindFirstChild("Modules") and svc.RS.Modules:FindFirstChild("Network")
        if not netFolder then return nil end
        local innerNet = netFolder:FindFirstChild("Network")
        return (innerNet and innerNet:FindFirstChild("RemoteEvent")) or netFolder:FindFirstChild("RemoteEvent")
    end)
    if ok and re then _hbRemote = re; return re end
    return nil
end

local getPingSeconds
do
local pingCacheAt, pingCacheVal = 0, 0
getPingSeconds = function()
    local clk = os.clock()
    if clk - pingCacheAt < 0.2 then return pingCacheVal end
    pingCacheAt = clk
    local ok, ms = pcall(function()
        return svc.Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(ms) == "number" and ms == ms then
        pingCacheVal = math.clamp(ms / 1000, 0, 0.5)
        return pingCacheVal
    end
    local ok2, np = pcall(function() return lp:GetNetworkPing() end)
    if ok2 and type(np) == "number" and np == np then
        pingCacheVal = math.clamp(np, 0, 0.5)
        return pingCacheVal
    end
    pingCacheVal = 0
    return 0
end
end

local function normOption(opt)
    if type(opt) == "table" then
        return opt.Title or opt.Name or opt[1]
    end
    return opt
end

local AimSafe = {}
function AimSafe.finiteV(v)
    return v.X == v.X and v.Y == v.Y and v.Z == v.Z
        and math.abs(v.X) < 1e6 and math.abs(v.Y) < 1e6 and math.abs(v.Z) < 1e6
end
function AimSafe.finiteCF(cf)
    return AimSafe.finiteV(cf.Position) and AimSafe.finiteV(cf.LookVector) and AimSafe.finiteV(cf.UpVector)
end
local function jointParts(j)
    if j:IsA("JointInstance") or j:IsA("WeldConstraint") then
        return j.Part0, j.Part1
    elseif j:IsA("Constraint") then
        return j.Attachment0 and j.Attachment0.Parent, j.Attachment1 and j.Attachment1.Parent
    end
    return nil, nil
end
function AimSafe.attachedToOther(character, root)
    for _, j in ipairs(root:GetJoints()) do
        local p0, p1 = jointParts(j)
        local other = (p0 and not p0:IsDescendantOf(character) and p0) or (p1 and not p1:IsDescendantOf(character) and p1)
        if other then
            local m = other:FindFirstAncestorOfClass("Model")
            if m and m ~= character and m:FindFirstChildOfClass("Humanoid") then
                return true
            end
        end
    end
    return false
end
function AimSafe.locked(character, humanoid, root)
    if not (character and humanoid and root) or not root:IsDescendantOf(svc.WS) then
        return true
    end
    if humanoid.Health <= 0 or root.Anchored or humanoid.PlatformStand then
        return true
    end
    local st = humanoid:GetState()
    if st == Enum.HumanoidStateType.Dead or st == Enum.HumanoidStateType.Physics
        or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.Seated
        or st == Enum.HumanoidStateType.PlatformStanding then
        return true
    end
    return AimSafe.attachedToOther(character, root)
end

do
do
local tabHome = win:Tab({ Title = "Home", Icon = "house" })
local secStart = tabHome:Section({ Title = "Start here (Guest1337)", Opened = true })
secStart:Paragraph({
    Title = "LevelSaken " .. VERSION,
    Desc = "One button. Better Detection is already tuned, there is nothing to set up.\nPress L or the floating button to hide the menu.",
    Image = "shield-check",
    ImageSize = 34,
})
secStart:Button({ Title = "Turn auto block on", Desc = "Blocks the moment a swing can reach you.",
    Callback = function()
        v1prConfig:Apply("v1pr_vb_autoBlock", true)
        ui:Notify({ Title = "Auto block", Content = "On.", Duration = 3 })
    end })
-- what costs frames on a weak device: shadows, post effects, particles, trails
local boost = { on = false, saved = setmetatable({}, { __mode = "k" }), conns = {}, gen = 0 }
local OFF = { ParticleEmitter = true, Trail = true, Smoke = true, Fire = true, Sparkles = true,
    BloomEffect = true, BlurEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true }
local function quiet(o)
    if boost.on and OFF[o.ClassName] and o.Enabled then
        boost.saved[o] = true
        o.Enabled = false
    end
end
local function setBoost(v)
    if v == boost.on then return end
    boost.on, boost.gen = v, boost.gen + 1
    local lighting = game:GetService("Lighting")
    for _, c in ipairs(boost.conns) do c:Disconnect() end
    boost.conns = {}
    if not v then
        for o in pairs(boost.saved) do pcall(function() o.Enabled = true end) end
        table.clear(boost.saved)
        if boost.shadows ~= nil then lighting.GlobalShadows = boost.shadows end
        return
    end
    boost.shadows = lighting.GlobalShadows
    lighting.GlobalShadows = false
    local gen = boost.gen
    for _, root in ipairs({ svc.WS, lighting }) do
        boost.conns[#boost.conns + 1] = root.DescendantAdded:Connect(function(o) pcall(quiet, o) end)
        task.spawn(function()
            local list = root:GetDescendants()
            for i = 1, #list do
                if boost.gen ~= gen then return end
                pcall(quiet, list[i])
                if i % 800 == 0 then task.wait() end -- spread the sweep so it never stutters
            end
        end)
    end
end
secStart:Toggle({ Title = "Boost FPS", Desc = "Turns off shadows, glow and particles. Looks plainer, runs smoother.", Flag = "v1pr_fpsBoost", Default = false,
    Callback = function(v) setBoost(v == true) end })

secStart:Button({ Title = "Turn auto block off", Callback = function()
    v1prConfig:Apply("v1pr_vb_autoBlock", false)
    ui:Notify({ Title = "Auto block", Content = "Off.", Duration = 3 })
end })

local tabLog = win:Tab({ Title = "Changelog", Icon = "scroll-text" })
local secLog = tabLog:Section({ Title = "Updates (you have " .. VERSION .. ")", Opened = true })
for _, entry in ipairs(CHANGELOG) do
    secLog:Paragraph({ Title = entry[1], Desc = entry[2] })
end
end

local tabSettings = win:Tab({ Title = "Setting", Icon = "settings" })
local secInterface = tabSettings:Section({ Title = "Interface", Opened = true })

local spoofActive = false
local spoofText   = "LevelSaken"
local spoofCache  = {}
local spoofConns  = {}

local function spoofApply(lbl)
    pcall(function()
        if not (lbl:IsA("TextLabel") or lbl:IsA("TextButton")) then return end
        if lbl.Name ~= "Username" then return end
        if not spoofCache[lbl] then spoofCache[lbl] = lbl.Text end
        if spoofActive then lbl.Text = spoofText end
    end)
end

local function spoofRevert()
    pcall(function()
        for lbl, orig in pairs(spoofCache) do if lbl and lbl.Parent then lbl.Text = orig end end
        spoofCache = {}
    end)
end

local function spoofScan()
    pcall(function()
        local pg = lp:FindFirstChild("PlayerGui"); if not pg then return end
        task.defer(function()
            for _, root in ipairs({ pg:FindFirstChild("MainUI"), pg:FindFirstChild("TemporaryUI") }) do
                if root then for _, obj in ipairs(root:GetDescendants()) do spoofApply(obj) end end
            end
        end)
    end)
end

local function spoofWatch(root)
    pcall(function()
        if not root then return end
        table.insert(spoofConns, root.DescendantAdded:Connect(function(obj)
            if spoofActive then task.defer(spoofApply, obj) end
        end))
    end)
end

local function spoofStart()
    pcall(function()
        for _, c in ipairs(spoofConns) do if c.Connected then c:Disconnect() end end
        spoofConns = {}
        local pg = lp:FindFirstChild("PlayerGui"); if not pg then return end
        spoofScan()
        spoofWatch(pg:FindFirstChild("MainUI"))
        spoofWatch(pg:FindFirstChild("TemporaryUI"))
        table.insert(spoofConns, pg.ChildAdded:Connect(function(child)
            if (child.Name == "MainUI" or child.Name == "TemporaryUI") and spoofActive then
                task.delay(0.1, spoofScan); spoofWatch(child)
            end
        end))
    end)
end

local function spoofStop()
    pcall(function()
        for _, c in ipairs(spoofConns) do if c.Connected then c:Disconnect() end end
        spoofConns = {}; spoofRevert()
    end)
end

secInterface:Toggle({
    Title = "Spoof Usernames", Desc = "Masks player usernames inside MainUI and TemporaryUI with LevelSaken", Type = "Checkbox", Flag = "v1pr_spoofActive", Default = spoofActive,
    Callback = function(on) pcall(function() spoofActive = on; if on then spoofStart() else spoofStop() end end) end
})

local chatForceEnabled = false
local chatForceConn    = nil
local chatPropConns    = {}

local function applyChatVisibility(visible)
    pcall(function()
        local cw = svc.TextChat:FindFirstChildOfClass("ChatWindowConfiguration") or svc.TextChat:FindFirstChild("ChatWindowConfiguration")
        local ci = svc.TextChat:FindFirstChildOfClass("ChatInputBarConfiguration") or svc.TextChat:FindFirstChild("ChatInputBarConfiguration")
        if cw and cw.Enabled ~= visible then cw.Enabled = visible end
        if ci and ci.Enabled ~= visible then ci.Enabled = visible end
        pcall(function() svc.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, visible) end)
    end)
end

local function clearChatConns()
    if chatForceConn then chatForceConn:Disconnect(); chatForceConn = nil end
    for _, c in ipairs(chatPropConns) do pcall(function() c:Disconnect() end) end
    chatPropConns = {}
end

secInterface:Toggle({
    Title = "Toggle Chat Visibility", Desc = "Toggle ON to force-show Roblox chat in rounds, OFF to hide chat completely", Type = "Checkbox", Flag = "v1pr_chatForceEnabled", Default = chatForceEnabled,
    Callback = function(on)
        pcall(function()
            chatForceEnabled = (on == true)
            clearChatConns()
            applyChatVisibility(chatForceEnabled)
            if chatForceEnabled then
                chatForceConn = svc.Run.Heartbeat:Connect(function()
                    if chatForceEnabled then applyChatVisibility(true) end
                end)
                for _, key in ipairs({ "ChatWindowConfiguration", "ChatInputBarConfiguration" }) do
                    local obj = svc.TextChat:FindFirstChild(key)
                    if obj then
                        table.insert(chatPropConns, obj:GetPropertyChangedSignal("Enabled"):Connect(function()
                            if chatForceEnabled then applyChatVisibility(true) end
                        end))
                    end
                end
                table.insert(chatPropConns, svc.TextChat.ChildAdded:Connect(function(ch)
                    if chatForceEnabled and (ch:IsA("ChatWindowConfiguration") or ch:IsA("ChatInputBarConfiguration")) then
                        task.defer(function() applyChatVisibility(true) end)
                        table.insert(chatPropConns, ch:GetPropertyChangedSignal("Enabled"):Connect(function()
                            if chatForceEnabled then applyChatVisibility(true) end
                        end))
                    end
                end))
            end
        end)
    end
})

local timerSide = "Middle"

local function applyTimerPos()
    pcall(function()
        local rt = lp.PlayerGui:FindFirstChild("RoundTimer")
        local m  = rt and rt:FindFirstChild("Main")
        if m then m.Position = UDim2.new(timerSide == "Middle" and 0.5 or 0.9, 0, m.Position.Y.Scale, m.Position.Y.Offset) end
    end)
end

applyTimerPos()

secInterface:Dropdown({
    Title = "Timer Position", Desc = "Moves the round timer HUD between top-center and top-right", Flag = "v1pr_timerSide", Values = { "Middle", "Right" }, Value = timerSide,
    Callback = function(v) pcall(function() timerSide = normOption(v); applyTimerPos() end) end
})

lp.CharacterAdded:Connect(function()
    task.delay(1, function() pcall(function() if spoofActive then spoofStart() end; applyTimerPos() end) end)
end)

local secPlatform = tabSettings:Section({ Title = "Platform Spoofer", Opened = true })
local platEnabled = false
local platDevice  = "Console"
local platLoop    = nil
local platConn    = nil

local function platPush()
    pcall(function()
        if not platEnabled then return end
        local net = getNetwork()
        if net then pcall(function() net:FireServerConnection("SetDevice", "REMOTE_EVENT", platDevice) end) end
    end)
end

local function platStart()
    pcall(function()
        if platLoop then return end; platPush()
        if platConn then platConn:Disconnect() end
        platConn = svc.Input.LastInputTypeChanged:Connect(function() if platEnabled then platPush() end end)
        platLoop = task.spawn(function() while platEnabled do platPush(); task.wait(1) end; platLoop = nil end)
    end)
end

local function platStop()
    pcall(function()
        platEnabled = false
        if platLoop then task.cancel(platLoop); platLoop = nil end
        if platConn then platConn:Disconnect(); platConn = nil end
    end)
end

secPlatform:Toggle({ Title = "Enable Spoofer", Desc = "Spoofs the device badge shown to other players in the match", Type = "Checkbox", Flag = "v1pr_platEnabled", Default = platEnabled,
    Callback = function(on) pcall(function() platEnabled = on; if on then platStart() else platStop() end end) end })

secPlatform:Dropdown({ Title = "Device", Desc = "Device platform icon sent to the server", Flag = "v1pr_platDevice", Values = { "PC", "Mobile", "Console" }, Value = platDevice,
    Callback = function(v) pcall(function() platDevice = normOption(v); if platEnabled then platPush() end end) end })

lp.CharacterAdded:Connect(function() task.delay(1, function() pcall(function() if platEnabled then platPush() end end) end) end)

end

do
local tabGlobal  = win:Tab({ Title = "Global", Icon = "globe" })

local secStamina = tabGlobal:Section({ Title = "Stamina", Opened = true })

local stam = {
    on            = false,
    loss          = 10,
    gain          = 20,
    max           = 100,
    current       = 100,
    noLoss        = false,
    noPenalty     = false,
    togglableSpr  = false,
    survBoostOn   = false,
    survBoostPct  = 0,
    killBoostOn   = false,
    killBoostPct  = 0,
    showLegitStam = false,
    legitGui      = nil,
    legitBar      = nil,
    legitLbl      = nil,
    thread        = nil,
}

local function stamModule()
    local ok, m = pcall(function() return require(svc.RS.Systems.Character.Game.Sprinting) end)
    return ok and m or nil
end

local function stamIsKiller()
    local ch = lp.Character; if not ch then return false end
    local kf = getTeamFolder("Killers")
    return kf and ch:IsDescendantOf(kf)
end

local function stamUpdateLegitUI(m)
    if not stam.showLegitStam then
        if stam.legitGui then pcall(function() stam.legitGui:Destroy() end); stam.legitGui, stam.legitBar, stam.legitLbl = nil, nil, nil end
        return
    end
    local pg = lp:FindFirstChild("PlayerGui"); if not pg then return end
    if not stam.legitGui or not stam.legitGui.Parent then
        local sg = Instance.new("ScreenGui")
        sg.Name = "V1PR_LegitStamina"; sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false; sg.DisplayOrder = 9997; sg.Parent = pg
        local fr = Instance.new("Frame", sg)
        fr.Size = UDim2.new(0, 190, 0, 26); fr.Position = UDim2.new(0.5, -95, 1, -86)
        fr.BackgroundColor3 = Color3.fromRGB(16, 16, 20); fr.BackgroundTransparency = 0.2; fr.BorderSizePixel = 0
        Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 6)
        local fill = Instance.new("Frame", fr)
        fill.Size = UDim2.new(1, 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(70, 200, 120); fill.BorderSizePixel = 0
        Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)
        local lbl = Instance.new("TextLabel", fr)
        lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 13; lbl.TextColor3 = Color3.new(1, 1, 1); lbl.Text = "100 / 100"
        stam.legitGui, stam.legitBar, stam.legitLbl = sg, fill, lbl
    end
    if m and type(m.Stamina) == "number" and type(m.MaxStamina) == "number" and m.MaxStamina > 0 then
        local frac = math.clamp(m.Stamina / m.MaxStamina, 0, 1)
        stam.legitBar.Size = UDim2.new(frac, 0, 1, 0)
        stam.legitLbl.Text = string.format("%d / %d", math.floor(m.Stamina + 0.5), math.floor(m.MaxStamina + 0.5))
    end
end

local function stamApply()
    pcall(function()
        local m = stamModule(); if not m then return end
        if not m.DefaultsSet then pcall(function() m.Init() end) end
        local isK = stamIsKiller()
        if stam.on then
            m.StaminaLoss = stam.loss
            m.StaminaGain = stam.gain
            local abilityCapActive = type(m.StaminaCap) == "number" and m.StaminaCap < (m.MaxStamina or math.huge)
            if not abilityCapActive then
                m.MaxStamina = stam.max
                if type(m.StaminaCap) == "number" then m.StaminaCap = stam.max end
            end
            m.StaminaLossDisabled = (stam.noLoss == true)
            if m.Stamina and m.Stamina > stam.max then m.Stamina = stam.current end
        else
            m.StaminaLossDisabled = (stam.noLoss == true)
        end
        if stam.noPenalty and type(m.Stamina) == "number" and m.Stamina <= 1 then
            m.Stamina = math.max(m.Stamina, 1.5)
        end
        local ch = lp.Character
        if ch then
            local stunned = ch:GetAttribute("Stunned") == true
            local raging  = ch:GetAttribute("RagingPace") == true or ch:GetAttribute("Enraged") == true
            if not stunned and not raging then
                if isK and stam.killBoostOn and stam.killBoostPct > 0 then
                    m.SprintSpeed = 28 * (1 + stam.killBoostPct / 100)
                elseif not isK and stam.survBoostOn and stam.survBoostPct > 0 then
                    m.SprintSpeed = 26 * (1 + stam.survBoostPct / 100)
                end
            end
        end
        stamUpdateLegitUI(m)
        pcall(function() if m.__staminaChangedEvent then m.__staminaChangedEvent:Fire() end end)
    end)
end

local function stamAnyActive()
    return stam.on or stam.noLoss or stam.noPenalty or stam.survBoostOn or stam.killBoostOn or stam.showLegitStam
end

local function stamStart()
    if stam.thread then return end
    stam.thread = task.spawn(function()
        while stamAnyActive() do
            pcall(function()
                if lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") then stamApply() end
            end)
            task.wait(0.25)
        end; stam.thread = nil
    end)
end

local function stamStop()
    stam.on = false
    if not stamAnyActive() and stam.thread then task.cancel(stam.thread); stam.thread = nil end
end

secStamina:Toggle({ Title = "Custom Stamina", Type = "Checkbox", Flag = "v1pr_stamOn", Default = stam.on,
    Callback = function(on) pcall(function() stam.on = on; if on then stamStart() else stamStop() end end) end })

secStamina:Slider({ Title = "Loss Rate",     Flag = "v1pr_stamLoss", Step = 1, Value = { Min = 0,  Max = 50,  Default = stam.loss    }, Callback = function(v) pcall(function() stam.loss = tonumber(v) or stam.loss end) end })
secStamina:Slider({ Title = "Gain Rate",     Flag = "v1pr_stamGain", Step = 1, Value = { Min = 0,  Max = 50,  Default = stam.gain    }, Callback = function(v) pcall(function() stam.gain = tonumber(v) or stam.gain end) end })
secStamina:Slider({ Title = "Max Pool",      Flag = "v1pr_stamMax", Step = 1, Value = { Min = 50, Max = 500, Default = stam.max     }, Callback = function(v) pcall(function() stam.max = tonumber(v) or stam.max end) end })
secStamina:Slider({ Title = "Current Value", Flag = "v1pr_stamCurrent", Step = 1, Value = { Min = 0,  Max = 500, Default = stam.current }, Callback = function(v) pcall(function() stam.current = tonumber(v) or stam.current end) end })
secStamina:Toggle({ Title = "Infinite Stamina", Type = "Checkbox", Flag = "v1pr_stamNoLoss", Default = stam.noLoss,
    Callback = function(on)
        pcall(function()
            stam.noLoss = on; stamApply()
            if on then stamStart() end
        end)
    end
})
secStamina:Toggle({ Title = "No Stamina Penalty", Type = "Checkbox", Flag = "v1pr_stamNoPen", Default = false,
    Callback = function(on) stam.noPenalty = on; if on then stamStart() end end })
secStamina:Toggle({ Title = "Togglable Sprint (Tap Shift)", Type = "Checkbox", Flag = "v1pr_stamTogSpr", Default = false,
    Callback = function(on)
        stam.togglableSpr = on
        pcall(function()
            local m = stamModule()
            if m and m.__setSprinting then end
        end)
    end })
secStamina:Toggle({ Title = "Survivor Speed Boost", Type = "Checkbox", Flag = "v1pr_stamSurvSpdOn", Default = false,
    Callback = function(on) stam.survBoostOn = on; if on then stamStart() else local m = stamModule(); if m then m.SprintSpeed = 26 end end end })
secStamina:Slider({ Title = "Survivor Speed Boost (%)", Flag = "v1pr_stamSurvSpdPct", Step = 1, Value = { Min = 0, Max = 100, Default = 0 },
    Callback = function(v) stam.survBoostPct = tonumber(v) or 0 end })
secStamina:Toggle({ Title = "Killer Speed Boost", Type = "Checkbox", Flag = "v1pr_stamKillSpdOn", Default = false,
    Callback = function(on) stam.killBoostOn = on; if on then stamStart() else local m = stamModule(); if m then m.SprintSpeed = 28 end end end })
secStamina:Slider({ Title = "Killer Speed Boost (%)", Flag = "v1pr_stamKillSpdPct", Step = 1, Value = { Min = 0, Max = 100, Default = 0 },
    Callback = function(v) stam.killBoostPct = tonumber(v) or 0 end })
secStamina:Toggle({ Title = "Show Legit Stamina Bar", Type = "Checkbox", Flag = "v1pr_stamLegitUI", Default = false,
    Callback = function(on) stam.showLegitStam = on; if on then stamStart() else stamUpdateLegitUI(nil) end end })

if stamAnyActive() then stamStart() end

svc.Input.InputBegan:Connect(function(inp, gp)
    if gp or not stam.togglableSpr then return end
    if inp.KeyCode == Enum.KeyCode.LeftShift or inp.KeyCode == Enum.KeyCode.RightShift then
        pcall(function()
            local m = stamModule()
            if m and type(m.__setSprinting) == "function" then
                m.__setSprinting(not (m.IsSprinting == true))
            end
        end)
    end
end)

lp.CharacterAdded:Connect(function()
    task.delay(1.5, function()
        pcall(function()
            if stamAnyActive() then stamApply(); if not stam.thread then stamStart() end end
        end)
    end)
end)

local secHitbox = tabGlobal:Section({ Title = "Hitbox", Opened = true })
local hb = { on = false, strength = 50, conn = nil, active = {} }

local hbAbilities = {
    Slash=1,Swing=1,Dagger=1,Punch=1,PlasmaBeam=1,Shoot=1,Behead=1,
    GashingWound=1,WalkspeedOverride=1,Stab=1,Nova=1,MassInfection=1,
    Axe=1,["INFERNALCRY"]=1,["Carving Slash"]=1,Carving=1,
}

local function hbReadName(raw)
    if typeof(raw) == "buffer" then
        local s = buffer.tostring(raw)
        local name = s:match("^[%c%z%p]*(.+)$") or s
        name = name:match("^(.-)%s*$") or name
        return name ~= "" and name or nil
    end
    return tostring(raw):gsub("\"","")
end

local function hbPush(dist)
    pcall(function()
        local ch = lp.Character; if not ch then return end
        local r  = ch:FindFirstChild("HumanoidRootPart"); if not r then return end
        local was = r.AssemblyLinearVelocity
        r.AssemblyLinearVelocity = was + r.CFrame.LookVector * dist
        svc.Run.RenderStepped:Wait()
        if ch and ch.Parent and r and r.Parent then r.AssemblyLinearVelocity = was end
    end)
end

local function hbStart()
    pcall(function()
        if hb.conn then return end
        local remote = hbGetRemote()
        if not remote then warn("[v1prware] hbStart: could not find RemoteEvent for hitbox — feature disabled"); return end
        hb.conn = remote.OnClientEvent:Connect(function(action, data)
            if not hb.on or action ~= "UseActorAbility" then return end
            if typeof(data) ~= "table" or not data[1] then return end
            local name = hbReadName(data[1])
            if not name or not hbAbilities[name] or hb.active[name] then return end
            hb.active[name] = true; local t0 = tick()
            local c; c = svc.Run.Heartbeat:Connect(function()
                if tick() - t0 >= 1 then c:Disconnect(); hb.active[name] = nil; return end
                if hb.on then hbPush(hb.strength) else c:Disconnect(); hb.active[name] = nil end
            end)
        end)
    end)
end

local function hbStop()
    pcall(function()
        if hb.conn then hb.conn:Disconnect(); hb.conn = nil end
        for k in pairs(hb.active) do hb.active[k] = nil end
    end)
end

secHitbox:Toggle({ Title = "Hitbox Expander", Desc = "Applies brief forward velocity micro-nudges during melee/skill swings to stretch hit reach", Type = "Checkbox", Flag = "v1pr_hbOn", Default = hb.on,
    Callback = function(on) pcall(function() hb.on = on; if on then hbStart() else hbStop() end end) end })

secHitbox:Slider({ Title = "Strength", Desc = "Forward velocity impulse applied per swing pulse", Flag = "v1pr_hbStrength", Step = 1, Value = { Min = 5, Max = 100, Default = hb.strength },
    Callback = function(v) pcall(function() hb.strength = tonumber(v) or hb.strength end) end })

lp.CharacterAdded:Connect(function()
    pcall(function()
        for k in pairs(hb.active) do hb.active[k] = nil end
        task.delay(1, function() if hb.on then hbStop(); hbStart() end end)
    end)
end)

lp.CharacterRemoving:Connect(function() pcall(function() for k in pairs(hb.active) do hb.active[k] = nil end end) end)

local ac = {
    on           = false,
    strength     = 50,
    maxDist      = 100,
    active       = {},
    chaseTarget  = nil,
    damageTarget = nil,
}

local function acGetHRP(model)
    if not model or not model.Parent then return nil end
    local h = model:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return nil end
    local r = model:FindFirstChild("HumanoidRootPart")
    return r and r.Parent and r or nil
end

local function acFindChaseTarget()
    local sf = getTeamFolder("Survivors"); if not sf then return nil end
    for _, model in ipairs(sf:GetChildren()) do
        if model ~= lp.Character and model:IsA("Model") then
            local chased = model:GetAttribute("IsChased") or model:GetAttribute("InChase")
                        or model:GetAttribute("ChasedBy") or model:GetAttribute("IsBeingChased")
            if chased and chased ~= false and chased ~= "" then
                local r = acGetHRP(model); if r then return r end
            end
        end
    end
    return nil
end

local function acPickTarget()
    if ac.chaseTarget and ac.chaseTarget.Parent then
        local model = ac.chaseTarget.Parent
        local h = model:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 then
            local chased = model:GetAttribute("IsChased") or model:GetAttribute("InChase")
                        or model:GetAttribute("ChasedBy") or model:GetAttribute("IsBeingChased")
            if chased and chased ~= false and chased ~= "" then return ac.chaseTarget end
        end
        ac.chaseTarget = nil
    end
    local fresh = acFindChaseTarget()
    if fresh then ac.chaseTarget = fresh; return fresh end
    if ac.damageTarget and ac.damageTarget.Parent then
        local model = ac.damageTarget.Parent
        local h = model:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 then return ac.damageTarget end
        ac.damageTarget = nil
    end
    local sf = getTeamFolder("Survivors"); local myChar = lp.Character
    if not sf or not myChar then return nil end
    local origin = myChar:FindFirstChild("QueryHitbox", true) or myChar:FindFirstChild("HumanoidRootPart")
    if not origin then return nil end
    local myPos = origin.Position
    local best, bd = nil, math.huge
    for _, model in ipairs(sf:GetChildren()) do
        if model ~= myChar and model:IsA("Model") then
            local r = acGetHRP(model)
            if r then local d = (r.Position - myPos).Magnitude; if d < bd and d <= ac.maxDist then bd = d; best = r end end
        end
    end
    return best
end

local function acPickKillerTarget()
    local kf = getTeamFolder("Killers"); local myChar = lp.Character
    if not kf or not myChar then return nil end
    local origin = myChar:FindFirstChild("HumanoidRootPart"); if not origin then return nil end
    local myPos = origin.Position
    local best, bd = nil, math.huge
    for _, model in ipairs(kf:GetChildren()) do
        if model ~= myChar and model:IsA("Model") then
            local r = acGetHRP(model)
            if r then local d = (r.Position - myPos).Magnitude; if d < bd and d <= ac.maxDist then bd = d; best = r end end
        end
    end
    return best
end

local function acPush(targetRoot, facingOverrideCFrame)
    pcall(function()
        if not targetRoot or not targetRoot.Parent then return end
        local myChar = lp.Character; if not myChar then return end
        local hrp = myChar:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        local dir = (targetRoot.Position - hrp.Position)
        if dir.Magnitude < 0.1 then return end
        dir = dir.Unit
        local lookDir
        if facingOverrideCFrame then
            lookDir = facingOverrideCFrame.LookVector * Vector3.new(1, 0, 1)
        else
            lookDir = dir * Vector3.new(1, 0, 1)
        end
        if lookDir.Magnitude > 0.01 then
            hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + lookDir.Unit)
        end
        local was = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = was + dir * ac.strength
        svc.Run.RenderStepped:Wait()
        if myChar and myChar.Parent and hrp and hrp.Parent then hrp.AssemblyLinearVelocity = was end
    end)
end

local acAttrConns = {}

local function acWatchModel(model)
    pcall(function()
        if acAttrConns[model] then return end
        acAttrConns[model] = model.AttributeChanged:Connect(function(attr)
            if attr ~= "IsChased" and attr ~= "InChase" and attr ~= "ChasedBy" and attr ~= "IsBeingChased" then return end
            local chased = model:GetAttribute(attr)
            if chased and chased ~= false and chased ~= "" then
                local r = acGetHRP(model); if r then ac.chaseTarget = r end
            else
                if ac.chaseTarget and ac.chaseTarget.Parent == model then ac.chaseTarget = nil end
            end
        end)
    end)
end

local function acStopWatchModel(model)
    pcall(function()
        if acAttrConns[model] then pcall(function() acAttrConns[model]:Disconnect() end); acAttrConns[model] = nil end
    end)
end

local function acSetupWatchers()
    pcall(function()
        local sf = getTeamFolder("Survivors"); if not sf then return end
        for _, model in ipairs(sf:GetChildren()) do if model:IsA("Model") then acWatchModel(model) end end
        sf.ChildAdded:Connect(function(child) if child:IsA("Model") then task.wait(0.1); acWatchModel(child) end end)
        sf.ChildRemoved:Connect(function(child)
            acStopWatchModel(child)
            if ac.chaseTarget  and ac.chaseTarget.Parent  == child then ac.chaseTarget  = nil end
            if ac.damageTarget and ac.damageTarget.Parent == child then ac.damageTarget = nil end
        end)
    end)
end

task.spawn(function()
    pcall(function()
        local remote = hbGetRemote()
        if not remote then warn("[v1prware] AutoCollision: could not find RemoteEvent — feature disabled"); return end
        task.spawn(acSetupWatchers)
        remote.OnClientEvent:Connect(function(action, data)
            if not ac.on then return end
            if action ~= "UseActorAbility" then return end
            if typeof(data) ~= "table" or not data[1] then return end
            local name = hbReadName(data[1])
            if not name or not hbAbilities[name] then return end
            if ac.active[name] then return end
            local myChar = lp.Character
            local killerFolder   = getTeamFolder("Killers")
            local survivorFolder = getTeamFolder("Survivors")
            local amKiller   = killerFolder   and myChar and myChar:IsDescendantOf(killerFolder)
            local amSurvivor = survivorFolder and myChar and myChar:IsDescendantOf(survivorFolder)
            if amKiller and data[2] and typeof(data[2]) == "Instance" then
                local hrpTarget = nil
                if data[2]:IsA("Model") then
                    hrpTarget = data[2]:FindFirstChild("HumanoidRootPart")
                elseif data[2]:IsA("BasePart") then
                    local model = data[2]:FindFirstAncestorOfClass("Model")
                    if model then hrpTarget = model:FindFirstChild("HumanoidRootPart") end
                end
                if hrpTarget and hrpTarget.Parent then
                    local sf = getTeamFolder("Survivors")
                    if sf and hrpTarget.Parent:IsDescendantOf(sf) then
                        local h = hrpTarget.Parent:FindFirstChildOfClass("Humanoid")
                        if h and h.Health > 0 then ac.damageTarget = hrpTarget end
                    end
                end
            end
            ac.active[name] = true
            local t0 = tick()
            local conn; conn = svc.Run.Heartbeat:Connect(function()
                if tick() - t0 >= 1 or not ac.on then conn:Disconnect(); ac.active[name] = nil; return end
                local target
                local facingOverride = nil
                if amKiller then
                    target = acPickTarget()
                elseif amSurvivor then
                    target = acPickKillerTarget()
                    if target and target.Parent and target.Parent.Name == "TwoTime" and name == "Stab" then
                        facingOverride = target.CFrame
                    end
                end
                if target then task.spawn(acPush, target, facingOverride) end
            end)
        end)
    end)
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        pcall(function()
            if ac.on then local fresh = acFindChaseTarget(); if fresh then ac.chaseTarget = fresh end end
        end)
    end
end)

lp.CharacterAdded:Connect(function()
    pcall(function()
        for k in pairs(ac.active) do ac.active[k] = nil end
        ac.chaseTarget = nil; ac.damageTarget = nil
    end)
end)

lp.CharacterRemoving:Connect(function()
    pcall(function()
        for k in pairs(ac.active) do ac.active[k] = nil end
        ac.chaseTarget = nil; ac.damageTarget = nil
    end)
end)

local secAutoCollision = tabGlobal:Section({ Title = "Auto Collision", Opened = true })

secAutoCollision:Toggle({
    Title = "Push Hitbox on Ability", Desc = "Steers and lunges into your nearest target when using an attack ability", Type = "Checkbox", Flag = "v1pr_acOn", Default = ac.on,
    Callback = function(on)
        pcall(function()
            ac.on = on
            if not on then for k in pairs(ac.active) do ac.active[k] = nil end; ac.chaseTarget = nil; ac.damageTarget = nil end
        end)
    end
})

secAutoCollision:Slider({ Title = "Push Strength", Desc = "Impulse force pushing toward the locked target", Flag = "v1pr_acStrength", Step = 1, Value = { Min = 5,  Max = 100, Default = ac.strength }, Callback = function(v) pcall(function() ac.strength = tonumber(v) or ac.strength end) end })
secAutoCollision:Slider({ Title = "Max Distance", Desc = "Maximum target acquisition range in studs", Flag = "v1pr_acMaxDist", Step = 5, Value = { Min = 20, Max = 200, Default = ac.maxDist  }, Callback = function(v) pcall(function() ac.maxDist = tonumber(v) or ac.maxDist end) end })

end

do
local tabESP = win:Tab({ Title = "ESP", Icon = "eye" })

local esp = {
    enabled            = true,
    showKillers        = true,
    showKillerSupports = true,
    showSurvivors      = true,
    showGenerators     = true,
    showFakeGenerators = true,
    showGenPuzzleInfo  = true,
    showItems          = true,
    showStructures     = true,
    showTrapRadius     = false,
    maxDistance        = 350,
    transparency       = 0.5,
    outlineTransparency = 0.1,
    scanRate           = 1.0,
    entries            = {},
    globalConns        = {},
    scanThread         = nil,
    updateConn         = nil,
    cachedItems        = {},
    cachedStructures   = {},
    itemCacheTime      = 0,
    structCacheTime    = 0,
    cacheLife          = 4,
}

local COLORS = {
    Killer        = Color3.fromRGB(255, 50, 50),
    KillerSupport = Color3.fromRGB(200, 35, 70),
    Survivor      = Color3.fromRGB(50, 255, 50),
    Generator     = Color3.fromRGB(255, 200, 50),
    GeneratorDone = Color3.fromRGB(80, 255, 110),
    FakeGenerator = Color3.fromRGB(255, 130, 35),
    Item          = Color3.fromRGB(50, 200, 255),
    Structure     = Color3.fromRGB(255, 150, 50),
    TrapDanger    = Color3.fromRGB(255, 35, 35),
}

local PUZZLE_NAMES = {
    GearServerMinigame    = "Gears",
    ConnectServerMinigame = "Dots",
    FlowServerMinigame    = "Flow",
    LockServerMinigame    = "Lockpick",
}

local genBinderMod = safeRequire(findPath(svc.RS, "Systems", "Player", "Game", "Generators", "GeneratorClientBinder"))
local genNetCache  = setmetatable({}, { __mode = "k" })
local genLastRefresh = 0

local function refreshGeneratorNetworkCache(force)
    local now = os.clock()
    if not force and (now - genLastRefresh) < 0.4 then return end
    genLastRefresh = now
    if type(genBinderMod) ~= "table" then
        genBinderMod = safeRequire(findPath(svc.RS, "Systems", "Player", "Game", "Generators", "GeneratorClientBinder"))
        if type(genBinderMod) ~= "table" then return end
    end
    local running
    for k, v in pairs(genBinderMod) do
        if tostring(k) == "BinderKey(Running)" and type(v) == "table" then
            running = v
            break
        end
    end
    if not running then return end
    for inst, data in pairs(running) do
        if typeof(inst) == "Instance" and type(data) == "table" then
            local props = data.Network and data.Network.Properties
            if props then genNetCache[inst] = props end
        end
    end
end

local function genGetProgress(obj)
    if not obj or not obj.Parent then return 0 end
    local pv = obj:FindFirstChild("Progress")
    if pv and pv:IsA("ValueBase") then
        return math.clamp(tonumber(pv.Value) or 0, 0, 100)
    end
    local props = genNetCache[obj]
    if props and type(props.Get) == "function" then
        local ok, counter, maxCounter, completed = pcall(function()
            return props:Get("Counter"), props:Get("MaxCounter"), props:Get("Completed")
        end)
        if ok then
            if completed then return 100 end
            counter, maxCounter = tonumber(counter) or 0, tonumber(maxCounter) or 0
            if maxCounter > 0 then
                return math.clamp(math.round((counter / maxCounter) * 100), 0, 100)
            end
        end
    end
    if obj:GetAttribute("Completed") == true then return 100 end
    local acCounter = tonumber(obj:GetAttribute("Counter")) or 0
    local acMax     = tonumber(obj:GetAttribute("MaxCounter")) or 0
    if acMax > 0 then
        return math.clamp(math.round((acCounter / acMax) * 100), 0, 100)
    end
    local av = obj:GetAttribute("Progress") or obj:GetAttribute("Charge")
    if type(av) == "number" then return math.clamp(av, 0, 100) end
    return 0
end

local function genBuildDisplay(obj)
    if obj.Name == "FakeGenerator" then
        return "Fake Generator", COLORS.FakeGenerator
    end
    local progress = genGetProgress(obj)
    local baseCol = (progress >= 100 and COLORS.GeneratorDone) or COLORS.Generator
    if progress >= 100 then
        if esp.showGenPuzzleInfo then
            local puz = PUZZLE_NAMES[obj:GetAttribute("Puzzle")]
            if puz then
                return string.format("Generator • %s • ✓ DONE (100%%)", puz), COLORS.GeneratorDone
            end
        end
        return "Generator ✓ DONE (100%)", COLORS.GeneratorDone
    end
    if esp.showGenPuzzleInfo then
        local puz = PUZZLE_NAMES[obj:GetAttribute("Puzzle")] or "Puzzle"
        local mainPart = obj:FindFirstChild("Main") or obj:FindFirstChildOfClass("Part") or obj:FindFirstChildWhichIsA("BasePart")
        local prompt = mainPart and mainPart:FindFirstChildOfClass("ProximityPrompt")
        local avail = prompt and (prompt.Enabled and "Free" or "Occupied") or ""
        if avail ~= "" then
            return string.format("Generator • %d%% • %s • %s", progress, puz, avail), baseCol
        end
        return string.format("Generator • %d%% • %s", progress, puz), baseCol
    end
    local puzzles = math.floor(progress / 25)
    return string.format("Generator %d/4 (%d%%)", puzzles, progress), baseCol
end

local function espAttachPart(obj)
    if obj:IsA("BasePart") then return obj end
    return obj:FindFirstChild("HumanoidRootPart")
        or obj:FindFirstChild("Torso")
        or obj:FindFirstChild("ItemRoot")
        or obj:FindFirstChild("Handle")
        or obj:FindFirstChild("Main")
        or (obj:IsA("Model") and obj.PrimaryPart)
        or obj:FindFirstChildWhichIsA("BasePart", true)
end

local function espEffectiveDist()
    return (esp.maxDistance >= 1000) and math.huge or esp.maxDistance
end

local function espMakeHighlight(obj, color)
    local old = obj:FindFirstChild("V1PR_Highlight")
    if old then old:Destroy() end
    local hl = Instance.new("Highlight")
    hl.Name = "V1PR_Highlight"
    hl.FillColor = color
    hl.FillTransparency = esp.transparency
    hl.OutlineColor = color
    hl.OutlineTransparency = esp.outlineTransparency
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = obj
    hl.Parent = obj
    return hl
end

local function espRemoveEntry(obj)
    local entry = esp.entries[obj]
    if not entry then return end
    esp.entries[obj] = nil
    for _, c in ipairs(entry.conns) do
        pcall(function() c:Disconnect() end)
    end
    if entry.hl then pcall(function() entry.hl:Destroy() end) end
    if entry.bb then pcall(function() entry.bb:Destroy() end) end
    if entry.radiusAdorn then pcall(function() entry.radiusAdorn:Destroy() end) end
end

local function espClearAll()
    pcall(function()
        for obj in pairs(esp.entries) do
            espRemoveEntry(obj)
        end
        esp.entries = {}
        for _, conn in ipairs(esp.globalConns) do
            pcall(function() conn:Disconnect() end)
        end
        esp.globalConns = {}
    end)
end

local function espGetTrapRadius(obj)
    if obj.Name == "SubspaceTripmine" then
        local cfg = safeRequire(findPath(svc.RS, "Assets", "Survivors", "Taph", "Config"))
        local r = cfg and tonumber(cfg.SubspaceRange) or 16
        local part = obj:FindFirstChild("SubspaceBox", true) or espAttachPart(obj)
        return r, part
    elseif obj.Name == "GroundBulbModel" then
        return 30, espAttachPart(obj)
    elseif obj.Name == "VineModel" or string.find(obj.Name, "Vine", 1, true) then
        return 20, espAttachPart(obj)
    end
    return nil, nil
end

local function espUpdateRadiusVisual(obj, entry)
    if not entry then return end
    if not esp.showTrapRadius or entry.kind ~= "Structure" then
        if entry.radiusAdorn then
            pcall(function() entry.radiusAdorn:Destroy() end)
            entry.radiusAdorn = nil
        end
        return
    end
    local radius, part = espGetTrapRadius(obj)
    if not radius or not part or not part.Parent then return end
    if not entry.radiusAdorn or not entry.radiusAdorn.Parent then
        local cyl = Instance.new("CylinderHandleAdornment")
        cyl.Name = "V1PR_TrapRadius"
        cyl.Color3 = COLORS.TrapDanger
        cyl.Transparency = 0.75
        cyl.Height = 0.06
        cyl.AlwaysOnTop = true
        cyl.Parent = obj
        entry.radiusAdorn = cyl
    end
    entry.radiusAdorn.Radius = radius
    entry.radiusAdorn.Adornee = part
    entry.radiusAdorn.CFrame = part.CFrame:ToObjectSpace(CFrame.new(part.Position) * CFrame.Angles(math.rad(90), 0, 0))
end

local function espUpdateEntry(obj, entry, myRoot)
    if not obj or not obj.Parent or not entry then
        espRemoveEntry(obj)
        return
    end

    local attach = espAttachPart(obj)
    if not attach then return end

    if entry.bb and entry.bb.Parent then
        if entry.bb.Adornee ~= attach then entry.bb.Adornee = attach end
        local md = espEffectiveDist()
        if entry.bbMax ~= md then entry.bbMax = md; entry.bb.MaxDistance = md end
    end

    if entry.kind == "Character" then
        local name = entry.baseLabel or obj.Name
        local distText = ""
        local hpText = ""
        if myRoot then
            distText = string.format("%.0fm", (attach.Position - myRoot.Position).Magnitude)
        end
        local hum = obj:FindFirstChildOfClass("Humanoid")
        if hum then
            hpText = string.format("%d HP", math.floor(hum.Health))
        end
        if entry.label and entry.label.Parent then
            local parts = { name }
            if distText ~= "" then parts[#parts + 1] = distText end
            if hpText ~= "" then parts[#parts + 1] = hpText end
            local newTxt = table.concat(parts, " • ")
            if entry.label.Text ~= newTxt then entry.label.Text = newTxt end
        end
    elseif entry.kind == "Generator" then
        local txt, col = genBuildDisplay(obj)
        if entry.label and entry.label.Parent then
            local distStr = myRoot and string.format(" [%.0fm]", (attach.Position - myRoot.Position).Magnitude) or ""
            local newTxt = txt .. distStr
            if entry.label.Text ~= newTxt then entry.label.Text = newTxt end
            if entry.label.TextColor3 ~= col then entry.label.TextColor3 = col end
        end
        if entry.hl and entry.hl.Parent and entry.color ~= col then
            entry.color = col
            entry.hl.FillColor = col
            entry.hl.OutlineColor = col
        end
    elseif entry.kind == "Item" or entry.kind == "Structure" then
        if entry.label and entry.label.Parent then
            local distStr = myRoot and string.format(" [%.0fm]", (attach.Position - myRoot.Position).Magnitude) or ""
            local newTxt = (entry.baseLabel or obj.Name) .. distStr
            if entry.label.Text ~= newTxt then entry.label.Text = newTxt end
        end
        if entry.kind == "Structure" then
            espUpdateRadiusVisual(obj, entry)
        end
    end
end

local function espCreate(obj, color, labelText, kind)
    pcall(function()
        if not obj or not obj.Parent then return end
        if esp.entries[obj] then
            local e = esp.entries[obj]
            if e.hl and e.hl.Parent then
                e.hl.FillColor = color
                e.hl.OutlineColor = color
                e.hl.FillTransparency = esp.transparency
            end
            return
        end

        local attach = espAttachPart(obj)
        if not attach then return end

        if (obj.Name == "GraffitiCL" or string.find(obj.Name, "RespawnLocation", 1, true) or obj.Name == "Shadow") and obj:IsA("BasePart") then
            obj.Transparency = 0
        end

        local hl = espMakeHighlight(obj, color)
        local bb = Instance.new("BillboardGui")
        bb.Name = "V1PR_Tag"
        bb.Adornee = attach
        bb.Size = UDim2.new(0, 200, 0, 50)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.AlwaysOnTop = true
        bb.MaxDistance = espEffectiveDist()
        bb.Parent = obj

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = labelText or obj.Name
        label.TextColor3 = color
        label.TextStrokeColor3 = Color3.new(0, 0, 0)
        label.TextStrokeTransparency = 0
        label.TextSize = 14
        label.Font = Enum.Font.GothamBold
        label.Parent = bb

        local entry = {
            hl        = hl,
            bb        = bb,
            label     = label,
            kind      = kind or "Object",
            baseLabel = labelText or obj.Name,
            color     = color,
            conns     = {},
            radiusAdorn = nil,
        }
        esp.entries[obj] = entry

        table.insert(entry.conns, obj.ChildRemoved:Connect(function(child)
            if not esp.enabled or not obj.Parent or not esp.entries[obj] then return end
            if child == entry.hl or child.Name == "V1PR_Highlight" then
                task.defer(function()
                    if not esp.enabled or not obj.Parent or not esp.entries[obj] then return end
                    if not obj:FindFirstChild("V1PR_Highlight") then
                        entry.hl = espMakeHighlight(obj, entry.color)
                    end
                end)
            end
        end))

        table.insert(entry.conns, obj.AncestryChanged:Connect(function()
            if not obj.Parent then
                espRemoveEntry(obj)
            end
        end))

        if kind == "Character" then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum then
                table.insert(entry.conns, hum.HealthChanged:Connect(function()
                    local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                    espUpdateEntry(obj, entry, myRoot)
                end))
            end
        elseif kind == "Generator" then
            local pv = obj:FindFirstChild("Progress")
            if pv and pv:IsA("ValueBase") then
                table.insert(entry.conns, pv:GetPropertyChangedSignal("Value"):Connect(function()
                    local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                    espUpdateEntry(obj, entry, myRoot)
                end))
            end
            table.insert(entry.conns, obj.AttributeChanged:Connect(function(attr)
                if attr == "Progress" or attr == "Charge" or attr == "Counter" or attr == "MaxCounter" or attr == "Completed" then
                    local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                    espUpdateEntry(obj, entry, myRoot)
                end
            end))
        end

        local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        espUpdateEntry(obj, entry, myRoot)
    end)
end

local function isItemObject(o)
    if o:IsA("Tool") and (o.Name == "BloxyCola" or o.Name == "Medkit" or o.Name == "Fruit") then
        return true
    end
    if (o:IsA("Model") or o:IsA("BasePart")) and o.Name == "Gear" and o:FindFirstAncestor("GearsTest") then
        return true
    end
    return false
end

local function itemDisplayName(o)
    if o.Name == "Fruit" then
        return tostring(o:GetAttribute("Fruit") or "Fruit")
    end
    return o.Name
end

-- ===== Claude 8: one item registry ==========================================================
-- ESP items, Gift ESP, Auto Pickup, Reach and Fling each used to walk the whole map (GetDescendants
-- plus IsA on every part) on a timer or every frame. The registry walks the map once per round, in
-- slices, and DescendantAdded / DescendantRemoving keep it current. Everything else reads a table
-- of a few dozen tracked items.
esp.reg = { items = {}, roots = {}, gens = {}, conns = {}, root = nil, gen = 0, hooks = {}, dropHooks = {},
    res = setmetatable({}, { __mode = "k" }), tools = { BloxyCola = true, Medkit = true, Fruit = true } }
svc.itemReg = esp.reg -- the Items tab lives outside this block's scope
do
    local reg = esp.reg

    -- gifts sit directly in the map folder or inside a "...GIFT..." spawner folder
    local function giftParentOk(d)
        local p = d.Parent
        if not p then return false end
        if p == reg.root or (p.Name == "Map" and p.Parent == reg.root) then return true end
        return (p:IsA("Folder") or p:IsA("Model")) and string.find(p.Name, "[Gg][Ii][Ff][Tt]") ~= nil
    end

    function reg.consider(d)
        local n = d.Name
        local kind
        if reg.tools[n] then
            if d:IsA("Tool") then kind = "Tool" end
        elseif n == "Gear" then
            if (d:IsA("Model") or d:IsA("BasePart")) and d:FindFirstAncestor("GearsTest") then kind = "Gear" end
        elseif n == "ItemRoot" then
            if d:IsA("BasePart") then reg.roots[d] = true end
            return
        elseif n == "Generator" or n == "FakeGenerator" then
            local gp = d.Parent -- generators are direct children of the map folder
            if gp and gp.Name == "Map" and gp.Parent == reg.root then reg.gens[d] = n end
            return
        elseif string.find(n, "[Gg][Ii][Ff][Tt]") and not string.find(n, "[Ss][Pp][Aa][Ww][Nn][Ee][Rr]") then
            if (d:IsA("BasePart") or d:IsA("Model")) and giftParentOk(d) then kind = "Gift" end
        end
        if kind and not reg.items[d] then
            reg.items[d] = kind
            for i = 1, #reg.hooks do task.delay(0.2, reg.hooks[i], d, kind) end -- children replicate after the parent
        end
    end

    -- root part + proximity prompt of a tracked item, found once and cached
    function reg.resolve(d, kind)
        local c = reg.res[d]
        if not c or not c.root.Parent then
            local root
            if kind == "Tool" then
                root = d:FindFirstChild("ItemRoot") or d:FindFirstChildWhichIsA("BasePart", true)
            elseif d:IsA("BasePart") then
                root = d
            elseif kind == "Gear" then
                root = d:FindFirstChild("Root") or d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart", true)
            else
                root = d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart", true)
            end
            if not root then return nil end
            c = { root = root }
            reg.res[d] = c
        end
        if not (c.prompt and c.prompt.Parent) then
            c.prompt = c.root:FindFirstChildOfClass("ProximityPrompt") or d:FindFirstChildWhichIsA("ProximityPrompt", true)
                or (kind == "Gift" and d.Parent and d.Parent:FindFirstChildOfClass("ProximityPrompt")) or nil
        end
        return c.root, c.prompt
    end

    function reg.bind(ig)
        reg.gen = reg.gen + 1
        local gen = reg.gen
        for i = 1, #reg.conns do reg.conns[i]:Disconnect() end
        table.clear(reg.conns)
        table.clear(reg.items)
        table.clear(reg.roots)
        table.clear(reg.gens)
        reg.root = ig
        if not ig then return end
        reg.conns[1] = ig.DescendantAdded:Connect(reg.consider)
        reg.conns[2] = ig.DescendantRemoving:Connect(function(d)
            local kind = reg.items[d]
            if kind then
                reg.items[d] = nil
                for i = 1, #reg.dropHooks do reg.dropHooks[i](d, kind) end
            end
            reg.roots[d] = nil
            reg.gens[d] = nil
        end)
        task.spawn(function()
            local list = ig:GetDescendants()
            for i = 1, #list do
                if reg.gen ~= gen then return end
                reg.consider(list[i])
                if i % 1200 == 0 then task.wait() end -- never a long frame
            end
        end)
    end

    -- a removed map subtree does not reliably fire DescendantRemoving for every descendant: sweep the tracked tables
    function reg.sweep(ig)
        for d, kind in pairs(reg.items) do
            if not d:IsDescendantOf(ig) then
                reg.items[d] = nil
                for i = 1, #reg.dropHooks do reg.dropHooks[i](d, kind) end
            end
        end
        for d in pairs(reg.roots) do if not d:IsDescendantOf(ig) then reg.roots[d] = nil end end
        for d in pairs(reg.gens) do if not d:IsDescendantOf(ig) then reg.gens[d] = nil end end
    end

    task.spawn(function()
        while true do
            local ig = getIngame()
            if ig ~= reg.root then
                pcall(reg.bind, ig)
            elseif ig then
                pcall(reg.sweep, ig)
            end
            task.wait(1.5)
        end
    end)
end

-- Gift ESP: highlight + tag on every visible gift. Driven by the registry; the 0.4 s tick only
-- walks the tracked gifts and only runs while one of the toggles is on.
esp.gift = { on = false, tags = false, color = Color3.fromRGB(120, 205, 255), vis = setmetatable({}, { __mode = "k" }), thread = nil }

function esp.giftClear(o)
    local g = esp.gift
    local root = esp.reg.res[o] and esp.reg.res[o].root
    local v = root and g.vis[root]
    if v then
        g.vis[root] = nil
        pcall(function() v.hl:Destroy() end)
        pcall(function() v.tag:Destroy() end)
    end
end

function esp.giftSync(o)
    local g = esp.gift
    local root, prompt = esp.reg.resolve(o, "Gift")
    if not root or not root.Parent then return end
    local v = g.vis[root]
    if not v then
        local hl = root:FindFirstChild("V1PRGiftESP")
        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = "V1PRGiftESP"
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.FillTransparency = 0.8
            hl.OutlineTransparency = 0
            hl.Parent = root
        end
        hl.Adornee = root
        local tag = root:FindFirstChild("V1PRGiftTag")
        if not tag then
            tag = Instance.new("BillboardGui")
            tag.Name = "V1PRGiftTag"
            tag.AlwaysOnTop = true
            tag.Size = UDim2.fromOffset(90, 20)
            tag.StudsOffset = Vector3.new(0, 2.2, 0)
            tag.Parent = root
            local lbl = Instance.new("TextLabel")
            lbl.BackgroundTransparency = 1
            lbl.Size = UDim2.fromScale(1, 1)
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 13
            lbl.Text = "Gift"
            lbl.TextStrokeTransparency = 0.45
            lbl.Parent = tag
        end
        tag.Adornee = root
        v = { hl = hl, tag = tag, lbl = tag:FindFirstChildWhichIsA("TextLabel"), color = nil }
        g.vis[root] = v
    end
    if v.color ~= g.color then
        v.color = g.color
        v.hl.FillColor, v.hl.OutlineColor = g.color, g.color
        if v.lbl then v.lbl.TextColor3 = g.color end
    end
    local shown = root.Transparency < 0.95 and (not prompt or prompt.Enabled ~= false)
    v.hl.Enabled = shown and g.on
    v.tag.Enabled = shown and g.tags
end

function esp.giftRefresh()
    local g = esp.gift
    if g.on or g.tags then
        if g.thread then return end
        g.thread = task.spawn(function()
            while g.on or g.tags do
                for o, kind in pairs(esp.reg.items) do
                    if kind == "Gift" then pcall(esp.giftSync, o) end
                end
                task.wait(0.4)
            end
            g.thread = nil
        end)
    else
        for root, v in pairs(g.vis) do
            pcall(function() v.hl:Destroy() end)
            pcall(function() v.tag:Destroy() end)
            g.vis[root] = nil
        end
    end
end
table.insert(esp.reg.dropHooks, function(o, kind) if kind == "Gift" then esp.giftClear(o) end end)

local function structureLabel(o)
    local n = o.Name
    if n == "BuildermanSentry" then return "Sentry"
    elseif n == "BuildermanDispenser" then return "Dispenser"
    elseif n == "SubspaceTripmine" or o:FindFirstChild("Wire") then return "Subspace Tripmine"
    elseif string.find(n, "RespawnLocation", 1, true) then return "Two Time Ritual"
    elseif n == "GraffitiCL" then return "Graffiti"
    elseif n == "GroundBulbModel" or string.find(n, "GroundBulb", 1, true) then return "Azure Bulb"
    elseif n == "VineModel" or string.find(n, "Vine", 1, true) then return "Azure Vine"
    elseif n == "GolemStatue" or n == "MisterBeast" then return "Azure Golem"
    end
    return nil
end

local function espScan()
    pcall(function()
        if not esp.enabled or not lp then return end
        refreshGeneratorNetworkCache(false)

        local myChar = lp.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myPos  = myRoot and myRoot.Position or Vector3.zero
        local maxD   = espEffectiveDist()

        for obj in pairs(esp.entries) do
            if not obj or not obj.Parent then
                espRemoveEntry(obj)
            end
        end

        local processed = {}
        local function addESP(obj, kind, color, label)
            if not obj or not obj.Parent or processed[obj] or esp.entries[obj] then return end
            processed[obj] = true
            local attach = espAttachPart(obj)
            if not attach then return end
            if myRoot and maxD < math.huge and (attach.Position - myPos).Magnitude > maxD then return end
            espCreate(obj, color, label, kind)
        end

        if esp.showKillers then
            local kf = getTeamFolder("Killers")
            if kf then
                for _, m in ipairs(kf:GetChildren()) do
                    if m:IsA("Model") and m ~= myChar then
                        local h = m:FindFirstChildOfClass("Humanoid")
                        if h and h.Health > 0 then
                            local charName = m:GetAttribute("CharacterName")
                            local disp = (type(charName) == "string" and charName ~= "" and charName ~= m.Name)
                                and (m.Name .. " [" .. charName .. "]") or m.Name
                            addESP(m, "Character", COLORS.Killer, disp)
                        end
                    end
                end
            end
        end

        if esp.showKillerSupports then
            local ig = getIngame()
            if ig then
                for _, o in ipairs(ig:GetChildren()) do
                    local lower = o.Name:lower()
                    local hum = o:FindFirstChildOfClass("Humanoid")
                    if hum and not svc.Players:GetPlayerFromCharacter(o)
                        and (lower:find("pizzadelivery", 1, true) or lower:find("zombie", 1, true) or o:GetAttribute("Team") == "Killers") then
                        if hum.Health > 0 then
                            addESP(o, "Character", COLORS.KillerSupport, o.Name)
                        end
                    elseif o:IsA("Folder") and string.sub(o.Name, -7) == "Shadows" then
                        for _, sh in ipairs(o:GetChildren()) do
                            if sh.Name == "Shadow" then
                                addESP(sh, "Object", COLORS.KillerSupport, "Shadow")
                            end
                        end
                    elseif string.sub(o.Name, -12) == "JohnDoeTrail" then
                        addESP(o, "Object", COLORS.KillerSupport, "John Doe Trail")
                    end
                end
            end
        end

        if esp.showSurvivors then
            local sf = getTeamFolder("Survivors")
            if sf then
                for _, m in ipairs(sf:GetChildren()) do
                    if m:IsA("Model") and m ~= myChar then
                        local h = m:FindFirstChildOfClass("Humanoid")
                        if h and h.Health > 0 then
                            local charName = m:GetAttribute("CharacterName")
                            local disp = (type(charName) == "string" and charName ~= "" and charName ~= m.Name)
                                and (m.Name .. " [" .. charName .. "]") or m.Name
                            addESP(m, "Character", COLORS.Survivor, disp)
                        end
                    end
                end
            end
        end

        if esp.showGenerators then
            for o, gname in pairs(esp.reg.gens) do
                if o.Parent then
                    if gname == "Generator" then
                        addESP(o, "Generator", COLORS.Generator, "Generator")
                    elseif esp.showFakeGenerators then
                        addESP(o, "Generator", COLORS.FakeGenerator, "Fake Generator")
                    end
                end
            end
        end

        if esp.showItems then
            for o, kind in pairs(esp.reg.items) do
                if kind ~= "Gift" and o.Parent then
                    addESP(o, "Item", COLORS.Item, itemDisplayName(o))
                end
            end
        end

        if esp.showStructures then
            local now = tick()
            if now - esp.structCacheTime > esp.cacheLife then
                esp.structCacheTime = now
                esp.cachedStructures = {}
                local ig = getIngame()
                if ig then
                    for _, o in ipairs(ig:GetChildren()) do
                        if structureLabel(o) then
                            table.insert(esp.cachedStructures, o)
                        end
                    end
                end
            end
            for _, o in ipairs(esp.cachedStructures) do
                local lbl = structureLabel(o)
                if lbl then
                    addESP(o, "Structure", COLORS.Structure, lbl)
                end
            end
        end
    end)
end

local function espUpdateVisualsInPlace()
    local maxD = espEffectiveDist()
    for obj, entry in pairs(esp.entries) do
        if obj and obj.Parent then
            if entry.hl and entry.hl.Parent then
                entry.hl.FillTransparency = esp.transparency
                entry.hl.OutlineTransparency = esp.outlineTransparency
            end
            if entry.bb and entry.bb.Parent then
                entry.bb.MaxDistance = maxD
            end
            if entry.kind == "Structure" then
                espUpdateRadiusVisual(obj, entry)
            end
        end
    end
end

local function espSetupListeners()
    pcall(function()
        if not lp then return end
        local function onTeamChild(child, teamKey, color)
            task.wait(0.15)
            if esp.enabled and child:IsA("Model") and child ~= lp.Character then
                local h = child:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 and esp["show" .. teamKey] then
                    local charName = child:GetAttribute("CharacterName")
                    local disp = (type(charName) == "string" and charName ~= "" and charName ~= child.Name)
                        and (child.Name .. " [" .. charName .. "]") or child.Name
                    espCreate(child, color, disp, "Character")
                end
            end
        end
        local kf = getTeamFolder("Killers")
        if kf then table.insert(esp.globalConns, kf.ChildAdded:Connect(function(c) onTeamChild(c, "Killers", COLORS.Killer) end)) end
        local sf = getTeamFolder("Survivors")
        if sf then table.insert(esp.globalConns, sf.ChildAdded:Connect(function(c) onTeamChild(c, "Survivors", COLORS.Survivor) end)) end
        local watch = {
            Generator = true, FakeGenerator = true, BloxyCola = true, Medkit = true, Fruit = true, Gear = true,
            BuildermanSentry = true, BuildermanDispenser = true, SubspaceTripmine = true, GraffitiCL = true,
            GroundBulbModel = true, VineModel = true, GolemStatue = true, MisterBeast = true,
        }
        table.insert(esp.globalConns, svc.WS.DescendantAdded:Connect(function(o)
            if not esp.enabled then return end
            -- name test first: hitboxes, effects and particles spawn constantly in a fight and none of them are ESP targets
            local nm = o.Name
            if not (watch[nm] or string.find(nm, "RespawnLocation", 1, true) or string.find(nm, "GroundBulb", 1, true) or string.find(nm, "Vine", 1, true)) then return end
            task.delay(0.1, function()
                if not esp.enabled or not o.Parent then return end
                if o.Name == "Generator" and esp.showGenerators then
                    espCreate(o, COLORS.Generator, "Generator", "Generator")
                elseif o.Name == "FakeGenerator" and esp.showGenerators and esp.showFakeGenerators then
                    espCreate(o, COLORS.FakeGenerator, "Fake Generator", "Generator")
                elseif esp.showItems and isItemObject(o) then
                    espCreate(o, COLORS.Item, itemDisplayName(o), "Item")
                elseif esp.showStructures then
                    local lbl = structureLabel(o)
                    if lbl then espCreate(o, COLORS.Structure, lbl, "Structure") end
                end
            end)
        end))
    end)
end

local function espStart()
    pcall(function()
        espClearAll()
        esp.enabled = true
        espSetupListeners()
        if esp.scanThread then task.cancel(esp.scanThread) end
        esp.scanThread = task.spawn(function()
            while esp.enabled do
                pcall(espScan)
                task.wait(esp.scanRate)
            end
        end)
        if esp.updateConn then esp.updateConn:Disconnect() end
        local accum = 0
        esp.updateConn = svc.Run.Heartbeat:Connect(function(dt)
            if not esp.enabled then return end
            accum = accum + dt
            if accum < 0.12 then return end
            accum = 0
            refreshGeneratorNetworkCache(false)
            local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            for obj, entry in pairs(esp.entries) do
                espUpdateEntry(obj, entry, myRoot)
            end
        end)
    end)
end

local function espStop()
    pcall(function()
        esp.enabled = false
        if esp.scanThread then task.cancel(esp.scanThread); esp.scanThread = nil end
        if esp.updateConn then esp.updateConn:Disconnect(); esp.updateConn = nil end
        espClearAll()
    end)
end

if lp then
    lp.CharacterAdded:Connect(function()
        task.delay(1.5, function()
            if esp.enabled then espStart() end
        end)
    end)
end

task.delay(1.5, function()
    if esp.enabled then espStart() end
end)

local projEsp = {
    enabled     = false,
    windupOn    = false,
    dodgeGuideOn = true,
    autoDodgeOn = false,
    maxLifetime = 10,
    color       = Color3.fromRGB(255, 0, 0),
    windupColor = Color3.fromRGB(255, 220, 35),
    tracked     = {},
    conn        = nil,
    windupConn  = nil,
    windupFolder = nil,
    windupChars = {},
    catSpeedCache = {},
    activeWindupZones = {},
    dodgeArrowPart = nil,
    dodgeArrowTip = nil,
    dodgeHudGui = nil,
    dodgeHudLbl = nil,
    dodgeHudStroke = nil,
}

local function peDestroyDodgeVisuals()
    if projEsp.dodgeArrowPart then pcall(function() projEsp.dodgeArrowPart:Destroy() end); projEsp.dodgeArrowPart = nil end
    if projEsp.dodgeArrowTip then pcall(function() projEsp.dodgeArrowTip:Destroy() end); projEsp.dodgeArrowTip = nil end
    if projEsp.dodgeHudGui then pcall(function() projEsp.dodgeHudGui:Destroy() end); projEsp.dodgeHudGui = nil; projEsp.dodgeHudLbl = nil; projEsp.dodgeHudStroke = nil end
end

local function peDestroy(entry)
    if type(entry) == "table" then
        if entry.Part then pcall(function() entry.Part:Destroy() end) end
        if entry.ImpactRing then pcall(function() entry.ImpactRing:Destroy() end) end
        if entry.EtaTag then pcall(function() entry.EtaTag:Destroy() end) end
    end
end

local function peStop()
    if projEsp.conn then
        projEsp.conn:Disconnect()
        projEsp.conn = nil
    end
    for _, entry in pairs(projEsp.tracked) do
        peDestroy(entry)
    end
    table.clear(projEsp.tracked)
    if not projEsp.windupOn then
        peDestroyDodgeVisuals()
    end
end

local function peThicknessOf(p)
    local m = p.Model
    if m then
        if m:IsA("Model") then
            local sz = m:GetExtentsSize()
            return math.max(sz.X, sz.Y)
        elseif m:IsA("BasePart") then
            return math.max(m.Size.X, m.Size.Y)
        end
    end
    return 0.8
end

local function peDrawLine(p, predictor)
    local start = p.InitialCFrame.Position
    local vel   = p.InitialVelocity
    local g     = p.Gravity or 0
    local thick = peThicknessOf(p)
    local endPos
    local ok, res = pcall(function()
        return predictor:FindLeadShot(start, vel, vel.Magnitude, start, Vector3.zero, g)
    end)
    if ok and res and res ~= start then
        endPos = res
    else
        endPos = start + (vel * 3) + Vector3.new(0, g * 0.5 * 9, 0)
    end
    local length = math.max((endPos - start).Magnitude, 0.5)
    local part = Instance.new("Part")
    part.Name = "V1PR_ProjectileESP_" .. tostring(p.UUID or "Line")
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Size = Vector3.new(thick, thick, length)
    part.CFrame = CFrame.lookAt(start, endPos) * CFrame.new(0, 0, -length * 0.5)
    part.Material = Enum.Material.Plastic
    part.Color = projEsp.color
    part.Transparency = 0.5
    part.Parent = svc.WS

    local adorn = Instance.new("BoxHandleAdornment")
    adorn.Size = part.Size
    adorn.AlwaysOnTop = true
    adorn.ZIndex = 10
    adorn.Color3 = projEsp.color
    adorn.Transparency = 0.4
    adorn.Adornee = part
    adorn.CFrame = CFrame.new()
    adorn.Parent = part

    local ring = Instance.new("Part")
    ring.Name = "V1PR_ProjImpactRing"
    ring.Shape = Enum.PartType.Cylinder
    ring.Anchored = true
    ring.CanCollide = false
    ring.CanQuery = false
    ring.CanTouch = false
    ring.CastShadow = false
    ring.Size = Vector3.new(0.2, math.max(2.6, thick + 1.4), math.max(2.6, thick + 1.4))
    ring.CFrame = CFrame.new(endPos) * CFrame.Angles(0, 0, math.rad(90))
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(255, 70, 95)
    ring.Transparency = 0.55
    ring.Parent = svc.WS

    local etaBb = Instance.new("BillboardGui")
    etaBb.Name = "V1PR_ProjETA"
    etaBb.Adornee = ring
    etaBb.Size = UDim2.new(0, 140, 0, 22)
    etaBb.StudsOffset = Vector3.new(0, 2.2, 0)
    etaBb.AlwaysOnTop = true
    etaBb.Parent = ring
    local etaLbl = Instance.new("TextLabel", etaBb)
    etaLbl.Size = UDim2.new(1, 0, 1, 0)
    etaLbl.BackgroundColor3 = Color3.fromRGB(16, 10, 20)
    etaLbl.BackgroundTransparency = 0.3
    etaLbl.TextColor3 = Color3.fromRGB(255, 110, 120)
    etaLbl.Font = Enum.Font.GothamBold
    etaLbl.TextSize = 11
    etaLbl.Text = "⚡ Projectile"
    Instance.new("UICorner", etaLbl).CornerRadius = UDim.new(0, 5)

    return part, adorn, ring, etaBb, etaLbl, endPos, thick
end

local peDodgeRay = RaycastParams.new()
peDodgeRay.FilterType = Enum.RaycastFilterType.Exclude

local function peEnsureDodgeUI()
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return nil end
    if projEsp.dodgeHudGui and projEsp.dodgeHudGui.Parent then return projEsp.dodgeHudLbl end
    local sg = Instance.new("ScreenGui")
    sg.Name = "V1PR_ProjDodgeHUD"
    sg.IgnoreGuiInset = true
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 9996
    sg.Parent = pg
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, 310, 0, 44)
    f.Position = UDim2.new(0.5, -155, 0.14, 0)
    f.BackgroundColor3 = Color3.fromRGB(16, 10, 24)
    f.BackgroundTransparency = 0.2
    f.BorderSizePixel = 0
    f.Visible = false
    f.Parent = sg
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke", f)
    st.Color = Color3.fromRGB(0, 245, 212)
    st.Thickness = 2
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 1, -6)
    lbl.Position = UDim2.new(0, 6, 0, 3)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 16
    lbl.TextColor3 = Color3.fromRGB(0, 255, 218)
    lbl.Text = ""
    lbl.Parent = f
    projEsp.dodgeHudGui = sg
    projEsp.dodgeHudLbl = lbl
    projEsp.dodgeHudStroke = st
    return lbl
end

local function peEvaluateAllThreats()
    local myChar = lp.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if not (projEsp.dodgeGuideOn or projEsp.autoDodgeOn) or not myRoot or not myHum or myHum.Health <= 0 then
        peDestroyDodgeVisuals()
        return
    end

    local bestThreatDir, bestThreatUrgency, bestThreatSideTxt, bestIsWindup = nil, 0, "", false
    local function evalCorridor(p0, p1, width, isWindup, abLabel)
        local seg = p1 - p0
        local flatSeg = Vector3.new(seg.X, 0, seg.Z)
        local flatLen = flatSeg.Magnitude
        if flatLen < 0.5 then return end
        local dir = flatSeg.Unit
        local rel = Vector3.new(myRoot.Position.X - p0.X, 0, myRoot.Position.Z - p0.Z)
        local along = rel:Dot(dir)
        if along < -2 or along > flatLen + 2 then return end
        local closestPt = Vector3.new(p0.X, myRoot.Position.Y, p0.Z) + dir * math.clamp(along, 0, flatLen)
        local offsetVec = Vector3.new(myRoot.Position.X - closestPt.X, 0, myRoot.Position.Z - closestPt.Z)
        local perpDist = offsetVec.Magnitude
        local dangerRad = math.max(5.5, (width * 0.85) + 3.2)
        if perpDist > dangerRad then return end

        local rightVec = Vector3.new(-dir.Z, 0, dir.X)
        local leftVec = -rightVec
        local prefSide = offsetVec:Dot(rightVec) >= 0 and rightVec or leftVec
        local altSide = -prefSide
        peDodgeRay.FilterDescendantsInstances = { myChar }
        local hitPref = svc.WS:Raycast(myRoot.Position + Vector3.new(0, 1.5, 0), prefSide * 6.5, peDodgeRay)
        local hitAlt = svc.WS:Raycast(myRoot.Position + Vector3.new(0, 1.5, 0), altSide * 6.5, peDodgeRay)
        local chosen = prefSide
        if hitPref and hitPref.Instance and hitPref.Instance.CanCollide and (not hitAlt or not hitAlt.Instance or not hitAlt.Instance.CanCollide) then
            chosen = altSide
        end
        local urgency = (dangerRad - perpDist) + (1 / math.max(along, 2)) + (isWindup and 0.35 or 1.2)
        if urgency > bestThreatUrgency then
            bestThreatUrgency = urgency
            bestThreatDir = chosen
            bestIsWindup = isWindup
            local cam = svc.WS.CurrentCamera
            local camRight = cam and Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z) or rightVec
            if camRight.Magnitude > 1e-4 then camRight = camRight.Unit else camRight = rightVec end
            local side = (chosen:Dot(camRight) >= 0) and "DODGE RIGHT >>>" or "<<< DODGE LEFT"
            bestThreatSideTxt = isWindup and ("⚠ " .. tostring(abLabel or "WINDUP") .. " • " .. side) or ("⚡ " .. side)
        end
    end

    if projEsp.enabled then
        for _, entry in pairs(projEsp.tracked) do
            if type(entry) == "table" and entry.CurPos and entry.EndPos and entry.Part and entry.Part.Parent then
                evalCorridor(entry.CurPos, entry.EndPos, entry.Thickness or 1, false, nil)
            end
        end
    end
    if projEsp.windupOn then
        local nowClk = os.clock()
        for k, wz in pairs(projEsp.activeWindupZones) do
            if nowClk > wz.expiresAt then
                projEsp.activeWindupZones[k] = nil
            else
                evalCorridor(wz.p0, wz.p1, wz.width or 2, true, wz.label)
            end
        end
    end

    if bestThreatDir then
        if projEsp.dodgeGuideOn then
            local guideColor = bestIsWindup and Color3.fromRGB(255, 220, 35) or Color3.fromRGB(0, 255, 200)
            if not projEsp.dodgeArrowPart or not projEsp.dodgeArrowPart.Parent then
                local ap = Instance.new("Part")
                ap.Name = "V1PR_ProjDodgeArrow"
                ap.Anchored = true; ap.CanCollide = false; ap.CanQuery = false; ap.CanTouch = false; ap.CastShadow = false
                ap.Material = Enum.Material.Neon
                ap.Transparency = 0.2
                ap.Parent = svc.WS
                projEsp.dodgeArrowPart = ap
            end
            projEsp.dodgeArrowPart.Color = guideColor
            if not projEsp.dodgeArrowTip or not projEsp.dodgeArrowTip.Parent then
                local tip = Instance.new("Part")
                tip.Name = "V1PR_ProjDodgeTip"
                tip.Shape = Enum.PartType.Ball
                tip.Anchored = true; tip.CanCollide = false; tip.CanQuery = false; tip.CanTouch = false; tip.CastShadow = false
                tip.Material = Enum.Material.Neon
                tip.Size = Vector3.new(1.1, 1.1, 1.1)
                tip.Transparency = 0.15
                tip.Parent = svc.WS
                projEsp.dodgeArrowTip = tip
            end
            projEsp.dodgeArrowTip.Color = guideColor
            local startP = myRoot.Position - Vector3.new(0, 1.2, 0)
            local endP = startP + bestThreatDir * 6.5
            projEsp.dodgeArrowPart.Size = Vector3.new(0.45, 0.25, 6.5)
            projEsp.dodgeArrowPart.CFrame = CFrame.lookAt(startP, endP) * CFrame.new(0, 0, -3.25)
            projEsp.dodgeArrowTip.CFrame = CFrame.new(endP)

            local lbl = peEnsureDodgeUI()
            if lbl and lbl.Parent then
                lbl.Parent.Visible = true
                lbl.Text = bestThreatSideTxt
                lbl.TextColor3 = guideColor
                if projEsp.dodgeHudStroke then projEsp.dodgeHudStroke.Color = guideColor end
            end
        else
            peDestroyDodgeVisuals()
        end

        if projEsp.autoDodgeOn then
            myHum:Move(bestThreatDir, false)
            local curV = myRoot.AssemblyLinearVelocity
            local stepVel = bestThreatDir * math.max(myHum.WalkSpeed + 10, 28)
            myRoot.AssemblyLinearVelocity = Vector3.new(stepVel.X, curV.Y, stepVel.Z)
        end
    else
        peDestroyDodgeVisuals()
    end
end

local function peStart()
    peStop()
    local projModule = safeRequire(findPath(svc.RS, "Systems", "Player", "Game", "ProjectileReplication"))
    local predictor  = safeRequire(findPath(svc.RS, "Modules", "Gameplay", "PredictProjectile"))
    if type(projModule) ~= "table" or not predictor then
        notify("Projectile ESP", "Could not find ProjectileReplication / PredictProjectile", 4)
        return
    end

    projEsp.conn = svc.Run.Heartbeat:Connect(function(dt)
        local projectiles = projModule.Projectiles
        if not projectiles then return end

        for id, p in pairs(projectiles) do
            if projEsp.tracked[id] == nil and p.InitialCFrame and p.InitialVelocity then
                local part, adorn, ring, etaBb, etaLbl, endPos, thick = peDrawLine(p, predictor)
                projEsp.tracked[id] = {
                    Part       = part,
                    Highlight  = adorn,
                    ImpactRing = ring,
                    EtaTag     = etaBb,
                    EtaLbl     = etaLbl,
                    Age        = 0,
                    StartPos   = p.InitialCFrame.Position,
                    Velocity   = p.InitialVelocity,
                    Gravity    = p.Gravity or 0,
                    EndPos     = endPos,
                    Thickness  = thick,
                    CurPos     = p.InitialCFrame.Position,
                }
            end
        end

        local myChar = lp.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

        for id, entry in pairs(projEsp.tracked) do
            if type(entry) == "table" then
                entry.Age = entry.Age + dt
                local p = projectiles[id]
                if not p or p.Running == false then
                    peDestroy(entry)
                    projEsp.tracked[id] = nil
                elseif entry.Age >= projEsp.maxLifetime then
                    peDestroy(entry)
                    projEsp.tracked[id] = "Expired"
                else
                    local cur
                    if p.Model and p.Model.Parent then
                        cur = p.Model:GetPivot().Position
                    else
                        cur = entry.StartPos + (entry.Velocity * entry.Age) + Vector3.new(0, entry.Gravity * 0.5 * (entry.Age * entry.Age), 0)
                    end
                    entry.CurPos = cur
                    local part = entry.Part
                    if part and part.Parent then
                        local toEnd = entry.EndPos - cur
                        local dist  = toEnd.Magnitude
                        local travel = entry.EndPos - entry.StartPos
                        local fwd  = travel.Magnitude > 1e-4 and travel.Unit or Vector3.zero
                        local back = dist > 1e-4 and toEnd.Unit or Vector3.zero
                        if fwd:Dot(back) > 0 and dist > 0.5 then
                            local size = Vector3.new(entry.Thickness, entry.Thickness, dist)
                            part.Size = size
                            part.CFrame = CFrame.lookAt(cur, entry.EndPos) * CFrame.new(0, 0, -dist * 0.5)
                            if entry.Highlight then
                                entry.Highlight.Size = size
                            end
                            if entry.EtaLbl and entry.EtaLbl.Parent then
                                local spd = math.max(entry.Velocity.Magnitude, 1)
                                local dMe = myRoot and (myRoot.Position - cur).Magnitude or dist
                                local eta = dMe / spd
                                entry.EtaLbl.Text = string.format("⚡ %.0fm • %.1fs", dMe, eta)
                            end
                        else
                            peDestroy(entry)
                            projEsp.tracked[id] = "Expired"
                        end
                    end
                end
            elseif entry == "Expired" and not projectiles[id] then
                projEsp.tracked[id] = nil
            end
        end

        peEvaluateAllThreats()
    end)
end

local WINDUP_DEFS = {
    c00lkidd = {
        CorruptNature = {
            Windup = 0.55,
            SpeedKey = "CorruptNatureSpeed", Speed = 85,
            LifetimeKey = "CorruptNatureLifetime", Lifetime = 3.5,
            Animation = "107563961724414", TemplateKey = "ProjectileTemplate",
        },
    },
    Noli = {
        VoidStar = {
            Windup = 0.75,
            SpeedKey = "VoidStarSpeed", Speed = 95,
            LifetimeKey = "VoidStarLifetime", Lifetime = 2.5,
            Animation = "109356002473957", TemplateKey = "VoidStarTemplate",
        },
    },
    Slasher = {
        Behead = {
            Windup = 0.45,
            DisplayDistance = 16,
            Animation = "93221121428154",
        },
    },
    Dusekkar = {
        PlasmaBeam = {
            Windup = 0.85,
            DisplayDistance = 95,
            Animation = "77894750279891",
        },
    },
    ["1x1x1x1"] = {
        MassInfection = {
            Windup = 1.7,
            SpeedKey = "MassInfectionShockwaveSpeed", Speed = 104,
            LifetimeKey = "MassInfectionShockwaveLifetime", Lifetime = 6,
            Animation = "99050723653468", TemplateKey = "ShockwaveTemplate",
        },
        Entanglement = {
            Windup = 0.75,
            SpeedKey = "EntanglementSpeed", Speed = 125,
            LifetimeKey = "EntanglementLifetime", Lifetime = 1,
            Animation = "133272604443790", TemplateKey = "SwordsTemplate",
        },
    },
}

local function wuCollectAnimIds(val, out)
    out = out or {}
    if typeof(val) == "Instance" and val:IsA("Animation") then
        val = val.AnimationId
    end
    if type(val) == "string" or type(val) == "number" then
        local id = tostring(val):match("%d+")
        if id then out[id] = true end
    elseif type(val) == "table" then
        wuCollectAnimIds(val.AnimationId or val.Id or val.ID, out)
        for _, v in ipairs(val) do wuCollectAnimIds(v, out) end
    end
    return out
end

local function wuResolveAnimIds(baseCfg, skinCfg, key, fallbackId)
    local ids = wuCollectAnimIds(skinCfg and skinCfg.Animations and skinCfg.Animations[key])
    if not next(ids) then ids = wuCollectAnimIds(baseCfg.Animations and baseCfg.Animations[key]) end
    if not next(ids) and fallbackId then ids[fallbackId] = true end
    return ids
end

local function wuTemplateSize(tpl)
    if typeof(tpl) ~= "Instance" or (not tpl:IsA("BasePart") and not tpl:IsA("Model")) then return nil end
    local pivot = tpl:GetPivot()
    local minV = Vector3.new(math.huge, math.huge, math.huge)
    local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
    local any = false
    local list = tpl:IsA("BasePart") and { tpl } or tpl:GetDescendants()
    for _, p in ipairs(list) do
        if p:IsA("BasePart") then
            local rel = pivot:ToObjectSpace(p.CFrame)
            local hs = p.Size * 0.5
            for sx = -1, 1, 2 do
                for sy = -1, 1, 2 do
                    for sz = -1, 1, 2 do
                        local pt = rel:PointToWorldSpace(Vector3.new(hs.X * sx, hs.Y * sy, hs.Z * sz))
                        minV = Vector3.new(math.min(minV.X, pt.X), math.min(minV.Y, pt.Y), math.min(minV.Z, pt.Z))
                        maxV = Vector3.new(math.max(maxV.X, pt.X), math.max(maxV.Y, pt.Y), math.max(maxV.Z, pt.Z))
                        any = true
                    end
                end
            end
        end
    end
    if any then return maxV - minV, (maxV + minV) * 0.5 end
    return nil
end

local function wuDestroyVis(vis)
    if projEsp and projEsp.activeWindupZones then projEsp.activeWindupZones[vis] = nil end
    if vis.Part then pcall(function() vis.Part:Destroy() end) end
    vis.Part, vis.Box = nil, nil
end

local function wuDraw(vis, p0, p1, warnText)
    local len = (p1 - p0).Magnitude
    if len < 0.01 or not projEsp.windupFolder then wuDestroyVis(vis); return end
    if not vis.Part then
        local part = Instance.new("Part")
        part.Name = "EstimatedWindup"
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Transparency = 1
        part.Parent = projEsp.windupFolder
        local box = Instance.new("BoxHandleAdornment")
        box.Name = "ApproximateDirection"
        box.Adornee = part
        box.AlwaysOnTop = true
        box.ZIndex = 10
        box.Color3 = vis.Color or projEsp.windupColor
        box.Transparency = 0.42
        box.Parent = part
        vis.Part, vis.Box = part, box
        if warnText and warnText ~= "" then
            local bb = Instance.new("BillboardGui")
            bb.Name = "V1PR_WindupWarn"
            bb.Adornee = part
            bb.Size = UDim2.new(0, 175, 0, 22)
            bb.StudsOffset = Vector3.new(0, 2.2, 0)
            bb.AlwaysOnTop = true
            bb.Parent = part
            local lbl = Instance.new("TextLabel", bb)
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundColor3 = Color3.fromRGB(22, 16, 4)
            lbl.BackgroundTransparency = 0.22
            lbl.TextColor3 = projEsp.windupColor
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 11
            lbl.Text = "⚠ " .. tostring(warnText)
            Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 5)
        end
    end
    local up = Vector3.yAxis
    local dir = (p1 - p0) / len
    if math.abs(dir:Dot(up)) > 0.99 then up = Vector3.xAxis end
    vis.Part.Size = Vector3.new(vis.Width or 0.8, vis.Height or 0.8, len)
    vis.Part.CFrame = CFrame.lookAt(p0, p1, up) * CFrame.new(0, 0, -len / 2)
    vis.Box.Size = vis.Part.Size
    if warnText and warnText ~= "" then
        projEsp.activeWindupZones[vis] = {
            p0 = p0, p1 = p1,
            width = math.max(vis.Width or 1.4, 1.4),
            label = warnText,
            expiresAt = os.clock() + 0.2,
        }
    end
end

local function wuClearExtra(ex)
    for _, v in ipairs(ex.Visuals) do wuDestroyVis(v) end
    table.clear(ex.Visuals)
    ex.ChargeStart, ex.DashStart = nil, nil
    ex.Accum = 0
end

local function wuExtraVis(ex, idx, w, h, col)
    local v = ex.Visuals[idx]
    if not v then
        v = { Color = col or projEsp.windupColor }
        ex.Visuals[idx] = v
    end
    v.Width, v.Height = w, h
    return v
end

local function wuClearCat(cat)
    for _, v in ipairs(cat.Visuals) do wuDestroyVis(v) end
    table.clear(cat.Visuals)
    cat.Line, cat.Ring, cat.Trail = nil, nil, nil
    cat.LastPosition, cat.LastTrail = nil, nil
    cat.Started, cat.Velocity, cat.Phase = nil, nil, nil
end

local function wuCatVis(cat, col, sz)
    local v = { Width = sz, Height = sz, Color = col }
    table.insert(cat.Visuals, v)
    return v
end

local function wuDrawCatRing(cat, center)
    if not cat.Ring then
        cat.Ring = {}
        for i = 1, 40 do
            cat.Ring[i] = wuCatVis(cat, Color3.fromRGB(255, 155, 45), 0.22)
        end
    end
    for i = 1, 40 do
        local a0 = (i - 1) * math.pi * 2 / 40
        local a1 = i * math.pi * 2 / 40
        wuDraw(cat.Ring[i],
            center + Vector3.new(math.cos(a0), 0, math.sin(a0)) * cat.Radius,
            center + Vector3.new(math.cos(a1), 0, math.sin(a1)) * cat.Radius)
    end
end

local function wuUpdateCat(cat, model, hrp, hum, tracks, dt)
    if not hrp or not hrp:IsA("BasePart") or not hum or hum.Health <= 0 or not model:IsDescendantOf(svc.WS) then
        wuClearCat(cat); return
    end
    local sTrack, lTrack, eTrack
    for _, tr in ipairs(tracks) do
        local id = tr.Animation and tostring(tr.Animation.AnimationId):match("%d+")
        if id and tr.IsPlaying and tr.WeightTarget > 0 then
            if cat.StartIds[id] then sTrack = tr end
            if cat.LoopIds[id] then lTrack = tr end
            if cat.EndIds[id] then eTrack = tr end
        end
    end
    if eTrack or not (sTrack or lTrack) then wuClearCat(cat); return end
    local phase = lTrack and "Moving" or "Windup"
    if cat.Phase and cat.Phase ~= phase then wuClearCat(cat) end
    cat.Phase = phase

    local pos = hrp.Position
    local floorOff = hum.HipHeight + hrp.Size.Y * 0.5 - 0.12
    local function floorPt(p) return p - Vector3.new(0, floorOff, 0) end
    local fwd = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
    fwd = fwd.Magnitude < 0.001 and Vector3.new(0, 0, -1) or fwd.Unit
    if not cat.Line then cat.Line = wuCatVis(cat, projEsp.windupColor, 0.45) end

    if phase == "Windup" then
        if sTrack.TimePosition <= cat.Windup + 0.2 then
            local spd = projEsp.catSpeedCache[cat.CacheKey] or math.max(0, hum.WalkSpeed)
            local dist = math.min(650, spd * cat.Duration)
            local tgt = pos + fwd * dist
            wuDraw(cat.Line, floorPt(pos), floorPt(tgt))
            wuDrawCatRing(cat, floorPt(tgt))
        else
            for _, v in ipairs(cat.Visuals) do wuDestroyVis(v) end
        end
        return
    end

    local now = os.clock()
    if not cat.Started then
        cat.Started = now - math.min(lTrack.TimePosition, cat.Duration)
        cat.LastPosition = pos
        cat.LastTrail = pos
        cat.LastSample = now
        cat.Trail = {}
        cat.SpeedSamples = {}
        cat.SpeedSampleTime = now
    end
    local elapsed = now - cat.Started
    if elapsed > cat.Duration + 0.3 then
        for _, v in ipairs(cat.Visuals) do wuDestroyVis(v) end
        return
    end
    local vel = hrp.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
    if dt > 0 and dt <= 0.2 and cat.LastPosition then
        local d = (pos - cat.LastPosition) * Vector3.new(1, 0, 1) / dt
        if d.Magnitude > 0.5 then vel = d end
    end
    cat.LastPosition = pos
    if vel.Magnitude > 500 then
        for _, v in ipairs(cat.Visuals) do wuDestroyVis(v) end
        cat.Started = now - cat.Duration - 1
        return
    end
    local alpha = 1 - math.exp(-12 * math.max(dt, 0))
    cat.Velocity = cat.Velocity and cat.Velocity:Lerp(vel, alpha) or vel
    local rem = math.max(0, cat.Duration - elapsed)
    local tgt = pos + cat.Velocity * rem
    wuDraw(cat.Line, floorPt(pos), floorPt(tgt))
    wuDrawCatRing(cat, floorPt(tgt))
    if elapsed >= 0.2 and elapsed < cat.Duration - 0.1 and now - cat.SpeedSampleTime >= 0.05 then
        cat.SpeedSampleTime = now
        local sp = cat.Velocity.Magnitude
        if sp > 1 and sp < 500 then
            table.insert(cat.SpeedSamples, sp)
            if #cat.SpeedSamples >= 5 then
                local sorted = table.clone(cat.SpeedSamples)
                table.sort(sorted)
                projEsp.catSpeedCache[cat.CacheKey] = sorted[math.ceil(#sorted * 0.7)]
            end
        end
    end
    if now - cat.LastSample >= 0.05 and (pos - cat.LastTrail).Magnitude >= 0.6 then
        if #cat.Trail < 80 then
            local tv = wuCatVis(cat, Color3.fromRGB(90, 205, 255), 0.3)
            table.insert(cat.Trail, tv)
            wuDraw(tv, floorPt(cat.LastTrail), floorPt(pos))
        end
        cat.LastTrail = pos
        cat.LastSample = now
    end
end

local function wuUpdateExtra(ex, model, hrp, hum, tracks, dt)
    if not hrp or not hrp:IsA("BasePart") or not hum or hum.Health <= 0 or not model:IsDescendantOf(svc.WS) then
        wuClearExtra(ex); return
    end
    local stopped, activeTrack, startTrack, loopTrack = false, nil, nil, nil
    for _, tr in ipairs(tracks) do
        local id = tr.Animation and tostring(tr.Animation.AnimationId):match("%d+")
        if id and tr.IsPlaying and tr.WeightTarget > 0 then
            if ex.Ids[id] then activeTrack = tr end
            if ex.StartIds and ex.StartIds[id] then startTrack = tr end
            if ex.LoopIds and ex.LoopIds[id] then loopTrack = tr end
            if ex.StopIds and ex.StopIds[id] then stopped = true end
        end
    end
    if stopped or not activeTrack or (ex.Kind == "Sixer" and model:GetAttribute("PursuitState") == "Cancelled") then
        wuClearExtra(ex); return
    end
    if ex.Kind == "Chance" and activeTrack.TimePosition >= 0.9 then wuClearExtra(ex); return end
    if ex.Kind == "JohnDoe" and activeTrack.TimePosition >= 3.6 then wuClearExtra(ex); return end
    if ex.Kind == "Sixer" and not ex.ChargeStart then
        ex.ChargeStart = os.clock() - (startTrack and startTrack.TimePosition or activeTrack.TimePosition)
    end
    ex.Accum = ex.Accum + dt
    if ex.Accum < 1/30 then return end
    ex.Accum = 0

    local root = model.PrimaryPart or hrp
    local look = root.CFrame.LookVector
    local pos  = root.Position
    if ex.Kind == "Chance" then
        wuDraw(wuExtraVis(ex, 1, ex.Width, ex.Width), pos, pos + look * ex.Range, "Chance Shot")
    elseif ex.Kind == "Sixer" then
        local flat = look * Vector3.new(1, 0, 1)
        flat = flat.Magnitude < 0.001 and Vector3.new(0, 0, -1) or flat.Unit
        local holdT = math.clamp(os.clock() - ex.ChargeStart, ex.Hold.Min, ex.Hold.Max)
        local spd = (ex.BaseSpeed + (ex.MaxSpeed - ex.BaseSpeed) * (holdT / math.max(0.001, ex.Hold.Max))) * ex.Speed
        local dist = math.clamp(spd * ex.Length, 0, 650)
        local colHit = model:FindFirstChild("CollisionHitbox")
        local yOff = (colHit and colHit:IsA("BasePart") and colHit.Size.Y / 1.6) or (hum.HipHeight + hrp.Size.Y * 0.5)
        local p0 = pos - Vector3.new(0, yOff, 0)
        local p1 = p0 + flat * dist
        wuDraw(wuExtraVis(ex, 1, 2.4, 1.0), p0, p1, "Demonic Pursuit")
        local right = flat:Cross(Vector3.yAxis)
        wuDraw(wuExtraVis(ex, 2, 0.2, 0.2), p1 - right * 2, p1 + right * 2)
        wuDraw(wuExtraVis(ex, 3, 0.2, 0.2), p1 - flat * 2, p1 + flat * 2)
    elseif ex.Kind == "c00lkidd" then
        local rem = ex.Duration
        local dir = look * Vector3.new(1, 0, 1)
        if loopTrack then
            if not ex.DashStart then
                ex.DashStart = os.clock() - math.min(loopTrack.TimePosition, ex.Duration)
            end
            rem = math.max(0, ex.Duration - (os.clock() - ex.DashStart))
            local av = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
            if av.Magnitude > 1 then dir = av.Unit end
        elseif ex.DashStart or activeTrack.TimePosition > ex.Windup + 0.25 then
            for _, v in ipairs(ex.Visuals) do wuDestroyVis(v) end
            return
        end
        if rem <= 0 then
            for _, v in ipairs(ex.Visuals) do wuDestroyVis(v) end
            return
        end
        dir = dir.Magnitude < 0.001 and Vector3.new(0, 0, -1) or dir.Unit
        local tgt = pos + dir * math.min(650, ex.Speed * rem)
        local hit = svc.WS:Raycast(pos, tgt - pos, ex.Raycast)
        if hit then tgt = hit.Position end
        wuDraw(wuExtraVis(ex, 1, 4, 4), pos, tgt, "Walkspeed Override")
    else
        local dir = look * Vector3.new(1, 0, 1)
        dir = dir.Magnitude < 0.001 and Vector3.new(0, 0, -1) or dir.Unit
        for i = 1, ex.Count do
            local pt = pos + dir * (ex.Spacing * i)
            local hit = svc.WS:Raycast(pt + Vector3.new(0, 12, 0), Vector3.new(0, -80, 0), ex.Raycast)
            if hit then
                pt = Vector3.new(pt.X, hit.Position.Y + ex.Size.Y / 2, pt.Z)
            else
                pt = pt - Vector3.new(0, hum.HipHeight + hrp.Size.Y / 2 - ex.Size.Y / 2, 0)
            end
            wuDraw(wuExtraVis(ex, i, ex.Size.X, ex.Size.Y), pt - dir * ex.Size.Z / 2, pt + dir * ex.Size.Z / 2)
        end
    end
end

local function wuConfigureExtra(charName, baseCfg, skinCfg)
    local kind = (charName == "JohnDoe" or charName == "JoshDoe") and "JohnDoe" or charName
    if kind ~= "Chance" and kind ~= "Sixer" and kind ~= "JohnDoe" and kind ~= "c00lkidd" then return nil end
    local function val(k, def)
        local v = skinCfg and skinCfg[k]
        if v == nil then v = baseCfg[k] end
        return v == nil and def or v
    end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local pf = svc.WS:FindFirstChild("Players")
    rp.FilterDescendantsInstances = pf and { pf } or {}
    rp.RespectCanCollide = true

    local ex = { Kind = kind, Visuals = {}, Accum = 0 }
    if kind == "Chance" then
        ex.Ids = wuResolveAnimIds(baseCfg, skinCfg, "AimGun", "133491532453922")
        ex.StopIds = {}
        for _, k in ipairs({ "GunFire", "GunFail", "GunExplode" }) do
            for id in pairs(wuResolveAnimIds(baseCfg, skinCfg, k)) do ex.StopIds[id] = true end
        end
        ex.Width = val("ShootHitboxSize", 2.5)
        ex.Range = val("ShootHitboxRange", 90)
    elseif kind == "Sixer" then
        ex.StartIds = wuResolveAnimIds(baseCfg, skinCfg, "DemonicPursuitStart", "133363345661032")
        ex.Ids = table.clone(ex.StartIds)
        for id in pairs(wuResolveAnimIds(baseCfg, skinCfg, "DemonicPursuitLoop", "128414736976503")) do ex.Ids[id] = true end
        ex.StopIds = wuResolveAnimIds(baseCfg, skinCfg, "DemonicPursuitLunge", "139309647473555")
        ex.Hold = val("PursuitHold", NumberRange.new(0.6, 1.25))
        ex.BaseSpeed = val("PursuitBaseSpeed", 7)
        ex.MaxSpeed = val("PursuitMaxSpeed", 17)
        ex.Speed = val("Speed", 9)
        ex.Length = val("PursuitLength", 0.8)
    elseif kind == "c00lkidd" then
        ex.Ids = wuResolveAnimIds(baseCfg, skinCfg, "WalkspeedOverrideStart", "98456918873918")
        ex.LoopIds = wuResolveAnimIds(baseCfg, skinCfg, "WalkspeedOverrideLoop", "106776364623742")
        for id in pairs(ex.LoopIds) do ex.Ids[id] = true end
        ex.StopIds = {}
        for _, k in ipairs({ "WalkspeedOverrideHit", "WalkspeedOverrideMiss", "WalkspeedOverrideDuration", "WalkspeedOverrideCollide" }) do
            for id in pairs(wuResolveAnimIds(baseCfg, skinCfg, k)) do ex.StopIds[id] = true end
        end
        ex.Speed = val("WalkspeedOverrideSpeed", 90)
        ex.Duration = val("WalkspeedOverrideDuration", 1.34)
        ex.Windup = val("WalkspeedOverrideWindup", 0.5)
        ex.Raycast = rp
    else
        ex.Ids = wuResolveAnimIds(baseCfg, skinCfg, "CorruptEnergy", "127172483138092")
        ex.Size = val("SpikeHitboxSize", Vector3.new(11, 5, 5))
        ex.Spacing = val("DistanceBetweenSpikes", 4)
        ex.Count = math.clamp(math.floor(val("SpikeAmount", 31)), 0, 64)
        ex.Raycast = rp
    end
    return ex
end

local function wuRemoveChar(model)
    local info = projEsp.windupChars[model]
    if not info then return end
    for _, ab in pairs(info.Abilities) do wuDestroyVis(ab) end
    if info.Cat then wuClearCat(info.Cat) end
    if info.Extra then wuClearExtra(info.Extra) end
    projEsp.windupChars[model] = nil
end

local function wuRegister(model, charName, skinName)
    local def = WINDUP_DEFS[charName] or ((charName == "Nosferatu" or charName == "Chance" or charName == "Sixer" or charName == "JohnDoe" or charName == "JoshDoe") and {})
    if not def then return end
    local team = (charName == "Chance") and "Survivors" or "Killers"
    local baseCfg = safeRequire(findPath(svc.RS, "Assets", team, charName, "Config"))
    if type(baseCfg) ~= "table" then return end
    local skinCfg = (skinName ~= "") and safeRequire(findPath(svc.RS, "Assets", "Skins", team, charName, skinName, "Config")) or nil

    local entry = { Name = charName, Skin = skinName, Abilities = {} }
    if charName == "Nosferatu" then
        local function num(k, d)
            local v = skinCfg and skinCfg.Spire and skinCfg.Spire[k]
            if v == nil then v = baseCfg.Spire and baseCfg.Spire[k] end
            return type(v) == "number" and math.max(0, v) or d
        end
        entry.Cat = {
            CacheKey = charName .. ":" .. skinName,
            StartIds = wuResolveAnimIds(baseCfg, skinCfg, "SpireStart", "72186169160926"),
            LoopIds  = wuResolveAnimIds(baseCfg, skinCfg, "SpireLoop", "103995840833619"),
            EndIds   = wuResolveAnimIds(baseCfg, skinCfg, "SpireEnd", "88612618621871"),
            Windup   = num("Windup", 0.75),
            Duration = num("Duration", 1.25),
            Radius   = num("ExplosionRadius", 17.5),
            Visuals  = {},
        }
    end
    entry.Extra = wuConfigureExtra(charName, baseCfg, skinCfg)

    for abName, abDef in pairs(def) do
        local animKey = abDef.AnimKey or abName
        local ids = wuCollectAnimIds(skinCfg and skinCfg.Animations and skinCfg.Animations[animKey])
        if not next(ids) then ids = wuCollectAnimIds(baseCfg.Animations and baseCfg.Animations[animKey]) end
        if not next(ids) then ids[abDef.Animation] = true end
        local tpl = (skinCfg and skinCfg.Instances and skinCfg.Instances[abDef.TemplateKey])
            or (baseCfg.Instances and baseCfg.Instances[abDef.TemplateKey])
        local sz, center = wuTemplateSize(tpl)
        local spd = (abDef.SpeedKey and ((skinCfg and skinCfg[abDef.SpeedKey]) or baseCfg[abDef.SpeedKey])) or abDef.Speed
        local life = (abDef.LifetimeKey and ((skinCfg and skinCfg[abDef.LifetimeKey]) or baseCfg[abDef.LifetimeKey])) or abDef.Lifetime
        local wind = (abDef.WindupKey and ((skinCfg and skinCfg[abDef.WindupKey]) or baseCfg[abDef.WindupKey])) or abDef.Windup
        local dist = abDef.DisplayDistance or (type(spd) == "number" and type(life) == "number" and (spd * life))
        if type(dist) == "number" then
            entry.Abilities[abName] = {
                Ids = ids,
                Width = sz and math.max(0.05, sz.X) or 0.8,
                Height = sz and math.max(0.05, sz.Y) or 0.8,
                Center = center or Vector3.zero,
                Windup = wind,
                Distance = math.clamp(dist, 0, 650),
            }
        end
    end
    projEsp.windupChars[model] = entry
end

local function wuStop()
    if projEsp.windupConn then projEsp.windupConn:Disconnect(); projEsp.windupConn = nil end
    for m in pairs(projEsp.windupChars) do wuRemoveChar(m) end
    table.clear(projEsp.activeWindupZones)
    if projEsp.windupFolder then pcall(function() projEsp.windupFolder:Destroy() end); projEsp.windupFolder = nil end
    if not projEsp.enabled then peDestroyDodgeVisuals() end
end

local function wuStart()
    wuStop()
    local f = Instance.new("Folder")
    f.Name = "V1PR_ProjectileWindupPreview"
    f.Parent = svc.WS
    projEsp.windupFolder = f
    local scanAccum = 0.15
    projEsp.windupConn = svc.Run.Heartbeat:Connect(function(dt)
        scanAccum = scanAccum + dt
        if scanAccum >= 0.15 then
            scanAccum = 0
            local kf = getTeamFolder("Killers")
            local sf = getTeamFolder("Survivors")
            for m, info in pairs(projEsp.windupChars) do
                local cn = m:GetAttribute("CharacterName") or m.Name
                local sn = m:GetAttribute("SkinName") or ""
                if not m.Parent or (m.Parent ~= kf and m.Parent ~= sf) or cn ~= info.Name or sn ~= info.Skin then
                    wuRemoveChar(m)
                end
            end
            for _, folder in ipairs({ kf, sf }) do
                if folder then
                    for _, m in ipairs(folder:GetChildren()) do
                        if m:IsA("Model") and not projEsp.windupChars[m] then
                            wuRegister(m, m:GetAttribute("CharacterName") or m.Name, m:GetAttribute("SkinName") or "")
                        end
                    end
                end
            end
        end

        for m, info in pairs(projEsp.windupChars) do
            local hum = m:FindFirstChildOfClass("Humanoid")
            local hrp = m:FindFirstChild("HumanoidRootPart")
            local anim = hum and hum:FindFirstChildOfClass("Animator")
            local alive = m:IsDescendantOf(svc.WS) and hum and hum.Health > 0
            local tracks = anim and anim:GetPlayingAnimationTracks() or {}
            if info.Cat then wuUpdateCat(info.Cat, m, hrp, hum, tracks, dt) end
            if info.Extra then wuUpdateExtra(info.Extra, m, hrp, hum, tracks, dt) end
            local activeAb = {}
            if alive and hrp and hrp:IsA("BasePart") and anim then
                for _, tr in ipairs(tracks) do
                    local id = tr.Animation and tostring(tr.Animation.AnimationId):match("%d+")
                    if id and tr.IsPlaying then
                        for abName, ab in pairs(info.Abilities) do
                            if ab.Ids[id] and tr.TimePosition < ab.Windup then
                                activeAb[abName] = true
                            end
                        end
                    end
                end
            end
            for abName, ab in pairs(info.Abilities) do
                if activeAb[abName] then
                    local off = Vector3.new(ab.Center.X, ab.Center.Y, 0)
                    local p0 = hrp.CFrame:PointToWorldSpace(Vector3.new(0, 0, -2) + off)
                    wuDraw(ab, p0, p0 + hrp.CFrame.LookVector * ab.Distance, abName)
                else
                    projEsp.activeWindupZones[ab] = nil
                    wuDestroyVis(ab)
                end
            end
        end

        if not projEsp.enabled then
            peEvaluateAllThreats()
        end
    end)
end

local mainSection = tabESP:Section({ Title = "Main Settings", Opened = true })
mainSection:Toggle({ Title="Enable ESP", Type="Checkbox", Flag="v1pr_espEnabled", Default=esp.enabled,
    Callback=function(on) pcall(function() esp.enabled=on; if on then espStart() else espStop() end end) end })

local catSection = tabESP:Section({ Title = "Categories", Opened = true })
catSection:Toggle({ Title="Killers", Type="Checkbox", Flag="v1pr_espKillers", Default=esp.showKillers,
    Callback=function(on) pcall(function() esp.showKillers=on; if esp.enabled then espStart() end end) end })
catSection:Toggle({ Title="Killer Supports (Minions / Trails)", Type="Checkbox", Flag="v1pr_espKillerSupports", Default=esp.showKillerSupports,
    Callback=function(on) pcall(function() esp.showKillerSupports=on; if esp.enabled then espStart() end end) end })
catSection:Toggle({ Title="Survivors", Type="Checkbox", Flag="v1pr_espSurvivors", Default=esp.showSurvivors,
    Callback=function(on) pcall(function() esp.showSurvivors=on; if esp.enabled then espStart() end end) end })
catSection:Toggle({ Title="Generators", Type="Checkbox", Flag="v1pr_espGenerators", Default=esp.showGenerators,
    Callback=function(on) pcall(function() esp.showGenerators=on; if esp.enabled then espStart() end end) end })
catSection:Toggle({ Title="Fake Generator Detection", Type="Checkbox", Flag="v1pr_espFakeGen", Default=esp.showFakeGenerators,
    Callback=function(on) pcall(function() esp.showFakeGenerators=on; if esp.enabled then espStart() end end) end })
catSection:Toggle({ Title="Generator Puzzle & Status", Type="Checkbox", Flag="v1pr_espGenInfo", Default=esp.showGenPuzzleInfo,
    Callback=function(on) pcall(function() esp.showGenPuzzleInfo=on end) end })
catSection:Toggle({ Title="Items (Cola / Medkit / Gear / Fruit)", Type="Checkbox", Flag="v1pr_espItems", Default=esp.showItems,
    Callback=function(on) pcall(function() esp.showItems=on; if esp.enabled then espStart() end end) end })
do
    local gs = tabESP:Section({ Title = "Christmas Gifts", Opened = true })
    gs:Toggle({ Title = "Gifts ESP", Desc = "Highlights every gift on the map through walls", Flag = "v1pr_giftEsp", Default = false,
        Callback = function(v) esp.gift.on = v; esp.giftRefresh() end })
    gs:Toggle({ Title = "Gifts Tags", Desc = "Floating 'Gift' label on every gift", Flag = "v1pr_giftTags", Default = false,
        Callback = function(v) esp.gift.tags = v; esp.giftRefresh() end })
    local giftColors = {
        ["Ice Blue"] = Color3.fromRGB(120, 205, 255), Red = Color3.fromRGB(255, 70, 70), Green = Color3.fromRGB(90, 235, 120),
        Gold = Color3.fromRGB(255, 205, 60), Pink = Color3.fromRGB(255, 130, 200), White = Color3.fromRGB(255, 255, 255),
    }
    gs:Dropdown({ Title = "Gifts Color", Flag = "v1pr_giftColor", Values = { "Ice Blue", "Red", "Green", "Gold", "Pink", "White" }, Value = "Ice Blue",
        Callback = function(opt) esp.gift.color = giftColors[normOption(opt) or "Ice Blue"] or esp.gift.color end })
end
catSection:Toggle({ Title="Structures & Traps", Type="Checkbox", Flag="v1pr_espStructures", Default=esp.showStructures,
    Callback=function(on) pcall(function() esp.showStructures=on; if esp.enabled then espStart() end end) end })
catSection:Toggle({ Title="Trap Attack Radius Rings", Type="Checkbox", Flag="v1pr_espTrapRadius", Default=esp.showTrapRadius,
    Callback=function(on) pcall(function() esp.showTrapRadius=on; espUpdateVisualsInPlace() end) end })

local projSection = tabESP:Section({ Title = "Projectiles & Yellow Windup Dodge", Opened = true })
projSection:Toggle({ Title="Projectile ESP", Desc="Draws shrinking trajectory lines, ETA tags & impact markers through walls for active projectiles", Type="Checkbox", Flag="v1pr_projEsp", Default=projEsp.enabled,
    Callback=function(on) pcall(function() projEsp.enabled=on; if on then peStart() else peStop() end end) end })
projSection:Toggle({ Title="Yellow Windup Preview", Desc="Highlights incoming killer & Chance projectile/dash windups in yellow and feeds Dodge Guide before firing", Type="Checkbox", Flag="v1pr_projWindup", Default=projEsp.windupOn,
    Callback=function(on) pcall(function() projEsp.windupOn=on; if on then wuStart() else wuStop() end end) end })
projSection:Toggle({ Title="Projectile & Windup Dodge Guide", Desc="Shows a 3D wall-checked safe sidestep arrow + HUD warning for active projectiles AND yellow windups", Type="Checkbox", Flag="v1pr_projDodgeGuide", Default=projEsp.dodgeGuideOn,
    Callback=function(on) pcall(function() projEsp.dodgeGuideOn=on; if not on then peDestroyDodgeVisuals() end end) end })
projSection:Toggle({ Title="Auto-Dodge Projectiles & Windups", Desc="Automatically sidesteps perpendicular out of incoming projectile & yellow windup lanes", Type="Checkbox", Flag="v1pr_projAutoDodge", Default=projEsp.autoDodgeOn,
    Callback=function(on) pcall(function() projEsp.autoDodgeOn=on end) end })
projSection:Slider({ Title="Projectile Max Lifetime (s)", Desc="Auto-clears stale projectile beams after this many seconds", Flag="v1pr_projLifetime", Step=1, Value={Min=2, Max=20, Default=projEsp.maxLifetime},
    Callback=function(v) projEsp.maxLifetime = tonumber(v) or 10 end })

local visSection = tabESP:Section({ Title = "Visual Settings", Opened = true })
visSection:Slider({ Title="Max Distance (1000 = Unlimited)", Flag="v1pr_espMaxDistance", Step=25, Value={Min=50, Max=1000, Default=esp.maxDistance},
    Callback=function(v) pcall(function() esp.maxDistance = tonumber(v) or 350; espUpdateVisualsInPlace(); if esp.enabled then pcall(espScan) end end) end })
visSection:Slider({ Title="Highlight Transparency", Desc="Controls fill opacity for character and object highlights", Flag="v1pr_espTransparency", Step=0.05, Value={Min=0.1, Max=1.0, Default=esp.transparency},
    Callback=function(v) pcall(function() esp.transparency = tonumber(v) or 0.5; espUpdateVisualsInPlace() end) end })
visSection:Slider({ Title="Scan Rate (s)", Desc="How frequently world objects are rescanned for new ESP targets", Flag="v1pr_espScanRate", Step=0.5, Value={Min=0.5, Max=5.0, Default=esp.scanRate},
    Callback=function(v) pcall(function() esp.scanRate = tonumber(v) or 1.0 end) end })
visSection:Button({ Title="Refresh ESP", Callback=function() pcall(function() if esp.enabled then espStart() end end) end })

end

do
local tabGen = win:Tab({ Title = "Generators", Icon = "zap" })

local genAutoCfg = {
    AutoLoopEnabled     = false,
    AutoSolveEnabled    = false,
    Generation          = 0,
    LockBoard           = nil,
    HooksInstalled      = false,
    StartDelay          = 1.5,
    ActionDelay         = 0.05,
    ConnectDelay        = 1.0,
    ConnectDragDuration = 0.65,
    GearDelay           = 0.03,
    HelperEnabled       = false,
    HelperTransparency  = 0.55,
    BgEnabled           = false,
    BgImage             = "rbxassetid://80233106875927",
    BgConn              = nil,
    AutoEnter           = false,
    AutoExit            = false,
    ExitDist            = 30,
    InteractThread      = nil,
    LoopThread          = nil,
}

local BG_PRESETS = {
    ["Nino Nakano"]      = "rbxassetid://80233106875927",
    ["Ishowspeed"]       = "rbxassetid://85159980827707",
    ["Astolfo"]          = "rbxassetid://121262699921865",
    ["Nyansaken"]        = "rbxassetid://126404850818879",
    ["Random Cosplayer"] = "rbxassetid://74684171596187",
}

local minigameRoot, modulesMinigames
local FlowBoardMod, LockBoardMod, FlowInputMod, GearInputMod, LockInputMod, ConnectInputMod

local function ensureMinigameModules()
    if FlowBoardMod and LockBoardMod and FlowInputMod and GearInputMod and LockInputMod and ConnectInputMod then
        return true
    end
    minigameRoot     = minigameRoot     or findPath(svc.RS, "Systems", "Player", "Game", "Minigames")
    modulesMinigames = modulesMinigames or findPath(svc.RS, "Modules", "Minigames")
    if not FlowBoardMod and modulesMinigames then FlowBoardMod = safeRequire(modulesMinigames:FindFirstChild("FlowBoard")) end
    if not LockBoardMod and modulesMinigames then LockBoardMod = safeRequire(modulesMinigames:FindFirstChild("LockBoard")) end
    if not FlowInputMod and minigameRoot then FlowInputMod = safeRequire(findPath(minigameRoot, "FlowClientMinigame", "FlowInput")) end
    if not GearInputMod and minigameRoot then GearInputMod = safeRequire(findPath(minigameRoot, "GearClientMinigame", "GearInput")) end
    if not LockInputMod and minigameRoot then LockInputMod = safeRequire(findPath(minigameRoot, "LockClientMinigame", "LockInput")) end
    if not ConnectInputMod and minigameRoot then ConnectInputMod = safeRequire(findPath(minigameRoot, "ConnectClientMinigame", "ConnectInput")) end
    return (FlowBoardMod and LockBoardMod and FlowInputMod and GearInputMod and LockInputMod and ConnectInputMod) ~= nil
end

pcall(ensureMinigameModules)

local function solverDelay()
    return math.max(0.03, genAutoCfg.ActionDelay or 0.05)
end
local function connectDelay()
    return math.max(0, genAutoCfg.ConnectDelay or 1.0)
end
local function stillSolving(_genId, inst)
    return genAutoCfg.AutoSolveEnabled and inst and not inst.Ended
end
local function waitForSolver(inst)
    while inst and not inst.Ended and not genAutoCfg.AutoSolveEnabled do
        task.wait(0.05)
    end
    return inst and not inst.Ended and genAutoCfg.AutoSolveEnabled
end

local flowSolutionCache = setmetatable({}, { __mode = "k" })

local function solveFlowBoard(board)
    local size, pairsTbl = board.Size, board.Pairs
    local keys, endpointOwner = {}, {}
    for k, pair in pairs(pairsTbl) do
        keys[#keys + 1] = k
        endpointOwner[pair[1]] = k
        endpointOwner[pair[2]] = k
    end
    local dirs = { { -1, 0 }, { 0, 1 }, { 1, 0 }, { 0, -1 } }
    local function manhattan(k)
        local p = pairsTbl[k]
        local r1, c1 = FlowBoardMod.ToRowCol(size, p[1])
        local r2, c2 = FlowBoardMod.ToRowCol(size, p[2])
        return math.abs(r1 - r2) + math.abs(c1 - c2)
    end
    local function orderedKeys(seed)
        local list = table.clone(keys)
        if seed == 1 then
            table.sort(list, function(a, b) return manhattan(a) < manhattan(b) end)
        elseif seed == 2 then
            table.sort(list, function(a, b) return manhattan(a) > manhattan(b) end)
        else
            local rng = seed * 1103515245 + size * 12345
            for i = #list, 2, -1 do
                rng = (rng * 48271) % 2147483647
                local j = rng % i + 1
                list[i], list[j] = list[j], list[i]
            end
        end
        return list
    end
    local function bfsPath(k, occupied, seed)
        local p = pairsTbl[k]
        local startIdx, goalIdx = p[1], p[2]
        local q, head = { startIdx }, 1
        local parent = { [startIdx] = 0 }
        local rot = (seed + (tonumber(k) or 0)) % 4
        while head <= #q do
            local cur = q[head]; head = head + 1
            if cur == goalIdx then break end
            local r, c = FlowBoardMod.ToRowCol(size, cur)
            for d = 1, 4 do
                local dv = dirs[(d + rot - 1) % 4 + 1]
                local nr, nc = r + dv[1], c + dv[2]
                if nr >= 1 and nr <= size and nc >= 1 and nc <= size then
                    local ni = FlowBoardMod.ToIndex(size, nr, nc)
                    local owner = endpointOwner[ni]
                    if parent[ni] == nil and not occupied[ni] and (not owner or (owner == k and ni == goalIdx)) then
                        parent[ni] = cur
                        q[#q + 1] = ni
                    end
                end
            end
        end
        if parent[goalIdx] == nil then return nil end
        local path, cur = {}, goalIdx
        while cur ~= 0 do
            table.insert(path, 1, cur)
            cur = parent[cur]
        end
        return path
    end

    for attempt = 1, 180 do
        local occupied, sol, failed = {}, {}, false
        for _, k in ipairs(orderedKeys(attempt)) do
            local path = bfsPath(k, occupied, attempt)
            if not path then failed = true; break end
            sol[k] = path
            for _, cell in ipairs(path) do occupied[cell] = true end
        end
        if not failed then return sol end
        if attempt % 12 == 0 then task.wait() end
    end
    return nil
end

local function getFlowSolution(board)
    local cached = flowSolutionCache[board]
    if cached then
        while not cached.Ready do task.wait() end
        return cached.Paths
    end
    cached = { Ready = false, Paths = nil }
    flowSolutionCache[board] = cached
    local ok, paths = xpcall(function() return solveFlowBoard(board) end, debug.traceback)
    cached.Paths = ok and paths or nil
    cached.Ready = true
    return cached.Paths
end

local helperStorage = setmetatable({}, { __mode = "k" })

local function destroyHelper(inst)
    local h = helperStorage[inst]
    if not h then return end
    helperStorage[inst] = nil
    if typeof(h) == "Instance" then
        pcall(function() h:Destroy() end)
    elseif type(h) == "table" then
        for _, item in ipairs(h) do pcall(function() item:Destroy() end) end
    end
end

local function runFlowHelper(inst, board, view)
    task.spawn(function()
        local sol
        while inst and not inst.Ended do
            if not genAutoCfg.HelperEnabled then
                destroyHelper(inst)
                task.wait(0.1)
                continue
            end
            if not sol then sol = getFlowSolution(board) end
            if sol and not helperStorage[inst] and view.Grid and view.Grid.Parent then
                local folder = Instance.new("Folder")
                folder.Name = "V1PR_GeneratorHelper"
                folder.Parent = view.Grid
                helperStorage[inst] = folder
                for k, path in pairs(sol) do
                    local col = (view.Colors and view.Colors[k]) or Color3.fromRGB(90, 210, 255)
                    for step, cellIdx in ipairs(path) do
                        local cell = view.Cells and view.Cells[cellIdx]
                        local btn  = cell and cell:FindFirstChild("Button")
                        if cell then
                            local f = Instance.new("Frame")
                            f.Name = "Hint_" .. tostring(k) .. "_" .. tostring(step)
                            f.BackgroundColor3 = col
                            f.BackgroundTransparency = genAutoCfg.HelperTransparency
                            f.BorderSizePixel = 0
                            f.ZIndex = math.max(1, (btn and btn.ZIndex or cell.ZIndex) - 1)
                            f.Active = false
                            local corner = Instance.new("UICorner")
                            corner.CornerRadius = UDim.new(0.12, 0)
                            corner.Parent = f
                            local r, c = FlowBoardMod.ToRowCol(board.Size, cellIdx)
                            f.Size = UDim2.fromScale(1 / board.Size, 1 / board.Size)
                            f.Position = UDim2.fromScale((c - 1) / board.Size, (r - 1) / board.Size)
                            f.Parent = folder
                        end
                    end
                end
            end
            local folder = helperStorage[inst]
            if folder and typeof(folder) == "Instance" then
                for _, child in ipairs(folder:GetChildren()) do
                    if child:IsA("Frame") then child.BackgroundTransparency = genAutoCfg.HelperTransparency end
                end
            end
            task.wait(0.1)
        end
        destroyHelper(inst)
    end)
end

local function runConnectHelper(inst, board, view)
    task.spawn(function()
        while inst and not inst.Ended do
            if not genAutoCfg.HelperEnabled then
                destroyHelper(inst)
                task.wait(0.1)
                continue
            end
            local lines = helperStorage[inst]
            if not lines and view.Grid and view.Grid.Parent then
                task.wait(0.75)
                local stable, lastPos, lastSize = 0, nil, nil
                while stable < 6 and inst and not inst.Ended do
                    svc.Run.RenderStepped:Wait()
                    local p, sz = view.Grid.AbsolutePosition, view.Grid.AbsoluteSize
                    if lastPos and (p - lastPos).Magnitude < 0.1 and (sz - lastSize).Magnitude < 0.1 then
                        stable = stable + 1
                    else
                        stable = 0
                    end
                    lastPos, lastSize = p, sz
                end
                if inst.Ended or not genAutoCfg.HelperEnabled then continue end
                lines = {}
                helperStorage[inst] = lines
                for blobId in pairs(board.Blobs) do
                    local mate = board:GetMate(blobId)
                    if mate and blobId < mate then
                        local b1 = view.Blobs and view.Blobs[blobId]
                        local b2 = view.Blobs and view.Blobs[mate]
                        if b1 and b2 then
                            local col = view.Colors[board:GetColor(blobId)] or Color3.fromRGB(90, 210, 255)
                            local line = view:__newLine(col, genAutoCfg.HelperTransparency)
                            line.Name = "V1PR_Pair_" .. tostring(blobId) .. "_" .. tostring(mate)
                            line.Active = false
                            local p1 = b1.AbsolutePosition + b1.AbsoluteSize / 2
                            local p2 = b2.AbsolutePosition + b2.AbsoluteSize / 2
                            local delta = p2 - p1
                            local mid = (p1 + p2) / 2 - view.Grid.AbsolutePosition
                            line.Position = UDim2.fromOffset(mid.X, mid.Y)
                            line.Size = UDim2.fromOffset(delta.Magnitude, 6)
                            line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                            lines[#lines + 1] = line
                        end
                    end
                end
            end
            if type(lines) == "table" then
                for _, l in ipairs(lines) do
                    if l.Parent then l.BackgroundTransparency = genAutoCfg.HelperTransparency end
                end
            end
            task.wait(0.1)
        end
        destroyHelper(inst)
    end)
end

local function finishSolvedMinigame(genId, inst, board, callbacks)
    if stillSolving(genId, inst) and board:IsSolved() then
        inst:__finish()
        callbacks.OnSolved()
    end
end

local function installMinigameHooks()
    if genAutoCfg.HooksInstalled then return true end
    if not ensureMinigameModules() then
        return false
    end
    genAutoCfg.HooksInstalled = true

    local origLockBoardNew = LockBoardMod.new
    LockBoardMod.new = function(...)
        local b = origLockBoardNew(...)
        genAutoCfg.LockBoard = b
        return b
    end

    local origFlowNew = FlowInputMod.new
    FlowInputMod.new = function(board, view, callbacks)
        local inst = origFlowNew(board, view, callbacks)
        runFlowHelper(inst, board, view)
        local genId = genAutoCfg.Generation
        task.spawn(function()
            if not waitForSolver(inst) then return end
            genId = genAutoCfg.Generation
            task.wait(solverDelay())
            local sol = getFlowSolution(board)
            if not sol then return end
            for _, path in pairs(sol) do
                if not stillSolving(genId, inst) then return end
                local activePath = board:Begin(path[1])
                view:Render()
                task.wait(solverDelay())
                for i = 2, #path do
                    if not stillSolving(genId, inst) then return end
                    board:Step(activePath, path[i], 0)
                    view:Render()
                    task.wait(solverDelay())
                end
                board:Release(activePath, true)
                view:Render()
                task.wait(solverDelay())
            end
            finishSolvedMinigame(genId, inst, board, callbacks)
        end)
        return inst
    end

    local origConnectNew = ConnectInputMod.new
    ConnectInputMod.new = function(board, view, callbacks)
        local inst = origConnectNew(board, view, callbacks)
        runConnectHelper(inst, board, view)
        local genId = genAutoCfg.Generation
        task.spawn(function()
            if not waitForSolver(inst) then return end
            genId = genAutoCfg.Generation
            task.wait(connectDelay())
            for blobId in pairs(board.Blobs) do
                if not stillSolving(genId, inst) then return end
                if not board:GetLink(blobId) then
                    local mate = board:GetMate(blobId)
                    if mate then
                        local b1 = view.Blobs and view.Blobs[blobId]
                        local b2 = view.Blobs and view.Blobs[mate]
                        if b1 and b2 then
                            local p1 = b1.AbsolutePosition + b1.AbsoluteSize / 2
                            local p2 = b2.AbsolutePosition + b2.AbsoluteSize / 2
                            inst:__begin(blobId, p1)
                            local dur = math.max(0.1, genAutoCfg.ConnectDragDuration or 0.65)
                            local t0 = os.clock()
                            while stillSolving(genId, inst) and inst.Dragging do
                                local alpha = math.clamp((os.clock() - t0) / dur, 0, 1)
                                local smooth = alpha * alpha * (3 - 2 * alpha)
                                inst:__drag(p1:Lerp(p2, smooth))
                                if alpha >= 1 then break end
                                svc.Run.RenderStepped:Wait()
                            end
                            if stillSolving(genId, inst) and inst.Dragging then
                                inst:__release(p2)
                            end
                            task.wait(connectDelay())
                        end
                    end
                end
            end
            finishSolvedMinigame(genId, inst, board, callbacks)
        end)
        return inst
    end

    local origGearNew = GearInputMod.new
    GearInputMod.new = function(board, view, callbacks)
        local inst = origGearNew(board, view, callbacks)
        local genId = genAutoCfg.Generation
        task.spawn(function()
            if not waitForSolver(inst) then return end
            genId = genAutoCfg.Generation
            task.wait(math.max(0.55, solverDelay()))
            for _ = 1, 100 do
                if not stillSolving(genId, inst) then return end
                view.OnTurn(90)
                task.wait(math.max(0, genAutoCfg.GearDelay or 0.03))
            end
        end)
        return inst
    end

    local origLockNew = LockInputMod.new
    LockInputMod.new = function(board, callbacks)
        local inst = origLockNew(board, callbacks)
        local lockBoard = genAutoCfg.LockBoard
        local genId = genAutoCfg.Generation
        task.spawn(function()
            if not waitForSolver(inst) then return end
            genId = genAutoCfg.Generation
            while stillSolving(genId, inst) and lockBoard and not lockBoard:IsBroken() do
                local now = svc.WS:GetServerTimeNow()
                if lockBoard:IsOnTarget(lockBoard:AngleAt(now)) then
                    callbacks.OnPress()
                    task.wait(math.max(0.08, solverDelay()))
                else
                    svc.Run.Heartbeat:Wait()
                end
            end
        end)
        return inst
    end
    return true
end

pcall(installMinigameHooks)
task.spawn(function()
    while not genAutoCfg.HooksInstalled do
        task.wait(1)
        pcall(installMinigameHooks)
    end
end)

local function runRepairLoop()
    while genAutoCfg.AutoLoopEnabled do
        if not genAutoCfg.HooksInstalled then
            pcall(installMinigameHooks)
        end
        local puzzleUI = lp.PlayerGui:FindFirstChild("PuzzleUI")
        if not puzzleUI then
            genAutoCfg.AutoSolveEnabled = false
            task.wait(0.1)
            continue
        end
        local delaySec = genAutoCfg.StartDelay or 1.5
        local t0 = os.clock()
        while genAutoCfg.AutoLoopEnabled and lp.PlayerGui:FindFirstChild("PuzzleUI") and (os.clock() - t0) < delaySec do
            svc.Run.Heartbeat:Wait()
        end
        if not genAutoCfg.AutoLoopEnabled then break end
        if not lp.PlayerGui:FindFirstChild("PuzzleUI") then
            genAutoCfg.AutoSolveEnabled = false
            continue
        end
        genAutoCfg.Generation = genAutoCfg.Generation + 1
        genAutoCfg.AutoSolveEnabled = true
        while genAutoCfg.AutoLoopEnabled and lp.PlayerGui:FindFirstChild("PuzzleUI") do
            task.wait(0.1)
        end
        genAutoCfg.AutoSolveEnabled = false
    end
    genAutoCfg.AutoSolveEnabled = false
end

local function setAutoGenerator(on)
    genAutoCfg.AutoLoopEnabled = on
    genAutoCfg.AutoSolveEnabled = false
    if genAutoCfg.LoopThread then task.cancel(genAutoCfg.LoopThread); genAutoCfg.LoopThread = nil end
    if on then
        if not genAutoCfg.HooksInstalled then pcall(installMinigameHooks) end
        genAutoCfg.LoopThread = task.spawn(runRepairLoop)
    end
end

local function applyPuzzleBG(puzzleUI)
    if not genAutoCfg.BgEnabled or not puzzleUI then return end
    local gh = puzzleUI:FindFirstChild("Container") and puzzleUI.Container:FindFirstChild("GridHolder")
    local bg = gh and gh:FindFirstChild("Background")
    if bg and bg:IsA("ImageLabel") then bg.Image = genAutoCfg.BgImage end
    local grid = gh and gh:FindFirstChild("Grid")
    if grid then
        for _, cell in ipairs(grid:GetChildren()) do
            local btn = cell:FindFirstChild("Button")
            if btn and btn:IsA("GuiObject") then btn.BackgroundTransparency = 0.6 end
        end
    end
end

local function nearestKillerRoot(myPos)
    local kf = getTeamFolder("Killers")
    if not kf then return nil end
    local best, bestD = nil, math.huge
    for _, m in ipairs(kf:GetChildren()) do
        if m:IsA("Model") and m ~= lp.Character then
            local hum = m:FindFirstChildOfClass("Humanoid")
            local hrp = m:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp then
                local d = (hrp.Position - myPos).Magnitude
                if d < bestD then best, bestD = hrp, d end
            end
        end
    end
    return best
end

local function startGenInteractLoop()
    if genAutoCfg.InteractThread then return end
    genAutoCfg.InteractThread = task.spawn(function()
        while genAutoCfg.AutoEnter or genAutoCfg.AutoExit do
            task.wait(0.2)
            local char = lp.Character
            local hrp  = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then continue end
            local myPos    = hrp.Position
            local pg       = lp:FindFirstChild("PlayerGui")
            local puzzleUI = pg and pg:FindFirstChild("PuzzleUI")

            local killerRoot = nearestKillerRoot(myPos)
            if genAutoCfg.AutoExit and killerRoot then
                local d = (killerRoot.Position - myPos).Magnitude
                if d < (genAutoCfg.ExitDist or 30) then
                    if puzzleUI then
                        local hum = char:FindFirstChildOfClass("Humanoid")
                        if hum then
                            local away = myPos - killerRoot.Position
                            local dir  = away.Magnitude > 0.1 and away.Unit or Vector3.zero
                            hum:Move(Vector3.new(dir.X, 0, dir.Z))
                            task.wait(0.1 + math.random(2, 5) / 100)
                            hum:Move(Vector3.zero)
                        end
                    end
                    continue
                end
            end

            if genAutoCfg.AutoEnter and not puzzleUI then
                local mc = getMapContent()
                if mc then
                    for _, obj in ipairs(mc:GetChildren()) do
                        if obj.Name == "Generator" then
                            local mainPart = obj:FindFirstChild("Main")
                            local prompt   = mainPart and (mainPart:FindFirstChildOfClass("ProximityPrompt") or mainPart:FindFirstChild("Prompt"))
                            if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
                                if (myPos - mainPart.Position).Magnitude < 11.5 then
                                    prompt:InputHoldBegin()
                                    task.wait(prompt.HoldDuration + 0.1)
                                    prompt:InputHoldEnd()
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end
        genAutoCfg.InteractThread = nil
    end)
end

local secGenAuto = tabGen:Section({ Title = "Generator Automation", Opened = true })
secGenAuto:Toggle({ Title = "Auto Generator", Type = "Checkbox", Flag = "v1pr_genAuto", Default = false,
    Callback = function(on) pcall(setAutoGenerator, on) end })
secGenAuto:Slider({ Title = "Start Delay (s)", Flag = "v1pr_genStartDelay", Step = 0.1, Value = { Min = 0, Max = 10, Default = 1.5 },
    Callback = function(v) genAutoCfg.StartDelay = tonumber(v) or 1.5 end })
secGenAuto:Slider({ Title = "Flow Cell Speed (ms)", Flag = "v1pr_genFlowSpeed", Step = 5, Value = { Min = 0, Max = 250, Default = 50 },
    Callback = function(v) genAutoCfg.ActionDelay = (tonumber(v) or 50) / 1000 end })
secGenAuto:Slider({ Title = "Connect Pair Delay (ms)", Flag = "v1pr_genConnDelay", Step = 50, Value = { Min = 100, Max = 3000, Default = 1000 },
    Callback = function(v) genAutoCfg.ConnectDelay = (tonumber(v) or 1000) / 1000 end })
secGenAuto:Slider({ Title = "Connect Drag Time (ms)", Flag = "v1pr_genConnDrag", Step = 50, Value = { Min = 100, Max = 2000, Default = 650 },
    Callback = function(v) genAutoCfg.ConnectDragDuration = (tonumber(v) or 650) / 1000 end })
secGenAuto:Slider({ Title = "Gear Turn Speed (ms)", Flag = "v1pr_genGearSpeed", Step = 5, Value = { Min = 0, Max = 150, Default = 30 },
    Callback = function(v) genAutoCfg.GearDelay = (tonumber(v) or 30) / 1000 end })

local secGenHelp = tabGen:Section({ Title = "Generator Helper", Opened = true })
secGenHelp:Toggle({ Title = "Generator Helper", Desc = "Shows paths for Flow & Connect minigames", Type = "Checkbox", Flag = "v1pr_genHelper", Default = false,
    Callback = function(on)
        genAutoCfg.HelperEnabled = on
        if not on then
            for inst in pairs(helperStorage) do destroyHelper(inst) end
        end
    end })
secGenHelp:Slider({ Title = "Helper Transparency (%)", Flag = "v1pr_genHelperTrans", Step = 5, Value = { Min = 0, Max = 100, Default = 55 },
    Callback = function(v) genAutoCfg.HelperTransparency = (tonumber(v) or 55) / 100 end })

local secGenBG = tabGen:Section({ Title = "Background Changer", Opened = true })
secGenBG:Toggle({ Title = "BG Changer (Image)", Type = "Checkbox", Flag = "v1pr_genBgOn", Default = false,
    Callback = function(on)
        genAutoCfg.BgEnabled = on
        if genAutoCfg.BgConn then genAutoCfg.BgConn:Disconnect(); genAutoCfg.BgConn = nil end
        if on then
            local pui = lp.PlayerGui:FindFirstChild("PuzzleUI")
            if pui then applyPuzzleBG(pui) end
            genAutoCfg.BgConn = lp.PlayerGui.ChildAdded:Connect(function(ch)
                if ch.Name == "PuzzleUI" then task.wait(0.1); applyPuzzleBG(ch) end
            end)
        end
    end })
secGenBG:Dropdown({ Title = "BG Image", Flag = "v1pr_genBgPreset", Values = { "Nino Nakano", "Ishowspeed", "Astolfo", "Nyansaken", "Random Cosplayer" }, Value = "Nino Nakano",
    Callback = function(sel)
        local key = normOption(sel)
        if BG_PRESETS[key] then genAutoCfg.BgImage = BG_PRESETS[key] end
        local pui = lp.PlayerGui:FindFirstChild("PuzzleUI")
        if pui then applyPuzzleBG(pui) end
    end })
secGenBG:Input({ Title = "Custom BG Image ID", Flag = "v1pr_genBgCustom", Placeholder = "rbxassetid://123456 or ID",
    Callback = function(txt)
        txt = tostring(txt or "")
        local id = txt:match("%d+")
        if id then
            genAutoCfg.BgImage = "rbxassetid://" .. id
        elseif txt ~= "" then
            genAutoCfg.BgImage = txt
        end
        local pui = lp.PlayerGui:FindFirstChild("PuzzleUI")
        if pui then applyPuzzleBG(pui) end
    end })

local secGenInteract = tabGen:Section({ Title = "Interact", Opened = true })
secGenInteract:Toggle({ Title = "Auto Enter Generator", Type = "Checkbox", Flag = "v1pr_genAutoEnter", Default = false,
    Callback = function(on) genAutoCfg.AutoEnter = on; if on then startGenInteractLoop() end end })
secGenInteract:Toggle({ Title = "Auto Exit (when killer is near)", Type = "Checkbox", Flag = "v1pr_genAutoExit", Default = false,
    Callback = function(on) genAutoCfg.AutoExit = on; if on then startGenInteractLoop() end end })
secGenInteract:Slider({ Title = "Exit Distance (studs)", Flag = "v1pr_genExitDist", Step = 1, Value = { Min = 10, Max = 100, Default = 30 },
    Callback = function(v) genAutoCfg.ExitDist = tonumber(v) or 30 end })

end

do
local tabKiller = win:Tab({ Title = "Killer", Icon = "shield" })

local AUTO_404      = false
local KILLER_NAME   = "John Doe"
local RANGE_404     = 14
local DELAY_404     = 0
local PARRY_MODE    = "404 Error"
local TRIGGER_MODE  = "Both (Fastest)"
local PING_COMP_404 = true
local IGNORE_JANE   = true
local SHOW_TRIGGER  = false
local IGNORE_IDS    = { ["106527725058030"] = true, ["139929602101552"] = true }
local USER_IGNORE   = {}

local AIM_ON        = false
local AIM_MODE      = "HRP"
local AIM_SNAP_START = true
local AIM_TURN      = 1
local AIM_PRED_MULT = 1
local AIM_DELAY     = 0
local AIM_PING_COMP = true
local AIM_PRED_MS   = 0
local AIM_MAXDIST   = math.huge
local AIM_SLASH     = true
local AIM_PART      = "Torso"
local AIM_CORRUPT   = true
local AIM_BEHEAD    = true
local AIM_GASH      = true
local aimIdsDirty   = true

local AB_BACK_ON       = false
local AB_BACK_DURATION = 0.9
local AB_BACK_RANGE    = 16
local AB_BACK_CONE     = 100

local AB_ON     = false
local AB_RANGE  = 18
local AB_FACING = 0.65
local AB_NOTIFY = true
local abInstalled = false

local secParry = tabKiller:Section({ Title = "Auto Parry", Opened = true })
secParry:Toggle({ Title = "Auto Parry", Desc = "Parries immediately when a survivor or clone attacks near you", Type = "Checkbox", Flag = "v1pr_kaAutoParry", Default = false,
    Callback = function(v) AUTO_404 = v end })
secParry:Dropdown({ Title = "Killer", Desc = "John Doe uses 404 Error / Corrupt Energy; Slasher uses Raging Pace", Flag = "v1pr_kaKiller", Values = { "John Doe", "Slasher" }, Value = "John Doe",
    Callback = function(opt)
        KILLER_NAME = (normOption(opt) == "Slasher") and "Slasher" or "John Doe"
    end })
secParry:Dropdown({ Title = "Trigger Source", Desc = "Both catches frame-1 animations and instant sound cues", Flag = "v1pr_kaTriggerMode", Values = { "Both (Fastest)", "Animation Only", "Sound Only" }, Value = "Both (Fastest)",
    Callback = function(opt)
        TRIGGER_MODE = normOption(opt) or "Both (Fastest)"
    end })
secParry:Toggle({ Title = "Ping & Lunge Compensation", Desc = "Scales detection reach slightly for ping & fast-approaching attackers", Type = "Checkbox", Flag = "v1pr_kaPingComp", Default = true,
    Callback = function(v) PING_COMP_404 = v end })
secParry:Slider({ Title = "Detection Range (studs)", Flag = "v1pr_kaRange", Step = 1, Value = { Min = 5, Max = 50, Default = RANGE_404 },
    Callback = function(v) RANGE_404 = tonumber(v) or 14 end })
secParry:Slider({ Title = "Parry Delay (sec)", Flag = "v1pr_kaDelay", Step = 0.01, Value = { Min = 0, Max = 0.5, Default = DELAY_404 },
    Callback = function(v) DELAY_404 = tonumber(v) or 0 end })
secParry:Dropdown({ Title = "Parry Mode (John Doe)", Flag = "v1pr_kaParryMode", Values = { "404 Error", "Corrupt Energy" }, Value = "404 Error",
    Callback = function(opt)
        PARRY_MODE = (normOption(opt) == "Corrupt Energy") and "Corrupt Energy" or "404 Error"
    end })
secParry:Toggle({ Title = "Ignore Jane Doe Sounds", Desc = "Prevents her crystal from triggering parry", Type = "Checkbox", Flag = "v1pr_kaIgnoreJane", Default = true,
    Callback = function(v) IGNORE_JANE = v end })
secParry:Input({ Title = "Ignore IDs", Desc = "Comma-separated sound or animation IDs to ignore", Flag = "v1pr_kaIgnoreIds", Placeholder = "123456, 789012",
    Callback = function(txt)
        USER_IGNORE = {}
        for id in tostring(txt or ""):gmatch("%d+") do USER_IGNORE[id] = true end
    end })
secParry:Toggle({ Title = "Show Trigger Info", Desc = "Notifies which ID & source triggered the parry", Type = "Checkbox", Flag = "v1pr_kaShowTrigger", Default = false,
    Callback = function(v) SHOW_TRIGGER = v end })

local secAntiBack = tabKiller:Section({ Title = "Anti Backstab", Opened = false })
secAntiBack:Toggle({ Title = "Anti Backstab", Desc = "Instantly snaps your HRP to face nearby Two Time stabs behind you", Type = "Checkbox", Flag = "v1pr_kaAntiBack", Default = false,
    Callback = function(v) AB_BACK_ON = v end })
secAntiBack:Slider({ Title = "Hold Duration (sec)", Flag = "v1pr_kaAntiBackDur", Step = 0.05, Value = { Min = 0.2, Max = 2, Default = AB_BACK_DURATION },
    Callback = function(v) AB_BACK_DURATION = tonumber(v) or 0.9 end })
secAntiBack:Slider({ Title = "Range (studs)", Flag = "v1pr_kaAntiBackRange", Step = 1, Value = { Min = 5, Max = 50, Default = AB_BACK_RANGE },
    Callback = function(v) AB_BACK_RANGE = tonumber(v) or 16 end })
secAntiBack:Slider({ Title = "Back Cone (degrees)", Flag = "v1pr_kaAntiBackCone", Step = 5, Value = { Min = 10, Max = 180, Default = AB_BACK_CONE },
    Callback = function(v) AB_BACK_CONE = tonumber(v) or 100 end })

local secAim = tabKiller:Section({ Title = "Killer Aim Assist (John Doe + Slasher)", Opened = false })
secAim:Toggle({ Title = "Aim Assist", Desc = "Steers toward nearest survivor while attacking", Type = "Checkbox", Flag = "v1pr_kaAimOn", Default = false,
    Callback = function(v) AIM_ON = v end })
secAim:Dropdown({ Title = "Aim Part", Flag = "v1pr_kaAimPart", Values = { "Torso", "HumanoidRootPart", "Head" }, Value = "Torso",
    Callback = function(opt)
        local p = normOption(opt)
        if p == "Torso" or p == "HumanoidRootPart" or p == "Head" then AIM_PART = p end
    end })
secAim:Dropdown({ Title = "Aim Mode", Flag = "v1pr_kaAimMode", Values = { "Camera", "HRP", "Both" }, Value = "HRP",
    Callback = function(opt)
        local m = normOption(opt)
        if m == "Camera" or m == "HRP" or m == "Both" then AIM_MODE = m end
    end })
secAim:Toggle({ Title = "Snap on Swing Start", Type = "Checkbox", Flag = "v1pr_kaAimSnap", Default = true, Callback = function(v) AIM_SNAP_START = v end })
secAim:Toggle({ Title = "Aim on Slash (Both)", Type = "Checkbox", Flag = "v1pr_kaAimSlash", Default = true, Callback = function(v) AIM_SLASH = v; aimIdsDirty = true end })
secAim:Toggle({ Title = "Aim on Corrupt Energy", Type = "Checkbox", Flag = "v1pr_kaAimCorrupt", Default = true, Callback = function(v) AIM_CORRUPT = v; aimIdsDirty = true end })
secAim:Toggle({ Title = "Aim on Behead (Slasher)", Type = "Checkbox", Flag = "v1pr_kaAimBehead", Default = true, Callback = function(v) AIM_BEHEAD = v; aimIdsDirty = true end })
secAim:Toggle({ Title = "Aim on Gashing Wound (Slasher)", Type = "Checkbox", Flag = "v1pr_kaAimGash", Default = true, Callback = function(v) AIM_GASH = v; aimIdsDirty = true end })
secAim:Slider({ Title = "Turn Speed (x)", Flag = "v1pr_kaAimTurn", Step = 0.05, Value = { Min = 0, Max = 2, Default = 1 }, Callback = function(v) AIM_TURN = math.clamp(tonumber(v) or 1, 0, 2) end })
secAim:Slider({ Title = "Prediction Multiplier (x)", Flag = "v1pr_kaAimPredMult", Step = 0.05, Value = { Min = 0, Max = 2, Default = 1 }, Callback = function(v) AIM_PRED_MULT = math.clamp(tonumber(v) or 1, 0, 2) end })
secAim:Slider({ Title = "Aim Delay (sec)", Flag = "v1pr_kaAimDelay", Step = 0.01, Value = { Min = 0, Max = 2, Default = 0 }, Callback = function(v) AIM_DELAY = tonumber(v) or 0 end })
secAim:Toggle({ Title = "Ping Compensation", Type = "Checkbox", Flag = "v1pr_kaAimPing", Default = true, Callback = function(v) AIM_PING_COMP = v end })
secAim:Slider({ Title = "Extra Prediction (ms)", Flag = "v1pr_kaAimExtraMs", Step = 5, Value = { Min = 0, Max = 300, Default = 0 }, Callback = function(v) AIM_PRED_MS = tonumber(v) or 0 end })
secAim:Slider({ Title = "Max Distance (100 = No Limit)", Flag = "v1pr_kaAimMaxDist", Step = 1, Value = { Min = 10, Max = 100, Default = 100 },
    Callback = function(v) local n = tonumber(v) or 100; AIM_MAXDIST = (n >= 100) and math.huge or n end })

local secAntiBlock = tabKiller:Section({ Title = "Anti Block", Opened = false })
local abInstall

secAntiBlock:Toggle({ Title = "Anti Block", Desc = "Cancels M1 when a Guest1337 is blocking right in front of you", Type = "Checkbox", Flag = "v1pr_kaAntiBlock", Default = false,
    Callback = function(v)
        AB_ON = v
        if v and abInstall then abInstall() end
    end })
secAntiBlock:Slider({ Title = "Anti Block Range (studs)", Flag = "v1pr_kaAntiBlockRange", Step = 1, Value = { Min = 5, Max = 50, Default = AB_RANGE },
    Callback = function(v) AB_RANGE = tonumber(v) or 18 end })
secAntiBlock:Slider({ Title = "Anti Block Facing", Flag = "v1pr_kaAntiBlockFacing", Step = 0.05, Value = { Min = 0, Max = 1, Default = AB_FACING },
    Callback = function(v) AB_FACING = tonumber(v) or 0.65 end })
secAntiBlock:Toggle({ Title = "Anti Block Notification", Type = "Checkbox", Flag = "v1pr_kaAntiBlockNotif", Default = true,
    Callback = function(v) AB_NOTIFY = v end })

local okJD, errJD = pcall(function()
    local LISTS = {
        ["John Doe"] = { sounds = {}, anims = {} },
        ["Slasher"]  = { sounds = {}, anims = {} },
    }
    for _, id in ipairs({ "86710781315432", "99820161736138", "81976396729343", "80521472651047", "139012439429121", "91194698358028", "111910850942168", "83851356262523", "71607233902830", "101489994047160" }) do
        LISTS["John Doe"].sounds[id] = true
    end
    for _, id in ipairs({ "86545133269813", "89448354637442", "87259391926321", "73921036900313", "90499469533503", "119462383658044", "116618003477002", "131696603025265", "111313169447787", "100725497418533", "115194624791339", "108911997126897", "82137285150006", "129843313690921", "140703210927645", "136007065400978", "86096387000557", "86709774283672", "72685103823181", "106086955212611", "111918351126361", "127821549546951", "79331370895011", "81227838714974", "122503338277352", "98031287364865", "107640065977686", "77119710693654", "112902284724598", "119434518007321", "85709651006711", "139424395775475" }) do
        LISTS["John Doe"].anims[id] = true
    end
    for _, id in ipairs({ "86710781315432", "99820161736138" }) do
        LISTS["Slasher"].sounds[id] = true
    end
    for _, id in ipairs({ "116618003477002", "119462383658044", "131696603025265", "121255898612475", "133491532453922", "103601716322988", "86371356500204", "72722244508749", "87259391926321", "96959123077498", "100725497418533", "115194624791339", "89448354637442", "108773914369470", "105614318732282", "77448521277146", "110400453990786", "108911997126897", "82137285150006", "129843313690921", "140703210927645", "136007065400978", "86096387000557", "86709774283672", "72685103823181", "106086955212611", "111918351126361", "127821549546951", "79331370895011", "81227838714974", "122503338277352", "98031287364865", "85709651006711", "139424395775475" }) do
        LISTS["Slasher"].anims[id] = true
    end
    local CLONE_ATTACK_ANIMS = {
        "116418100505839", "122821790068158", "98009550954416", "76148024222855",
        "113241842000483", "134880908354510", "90614241427078", "138124275895628",
        "119132557835773", "100115234787336", "117757616851850", "88563257916567",
        "135604056587418", "138647246382393", "134173288504655", "129645880368674",
        "99737921238107", "83024975162465", "109680638202760", "90209953608781",
        "73846266559919", "131951835792443"
    }
    for _, id in ipairs(CLONE_ATTACK_ANIMS) do
        LISTS["John Doe"].anims[id] = true
        LISTS["Slasher"].anims[id]  = true
    end

    task.spawn(function()
        local ATTACK_KEYS = {
            "Slash", "Swing", "Punch", "Charge", "Stab", "LungeStart", "Dagger",
            "AimGun", "GunFire", "Shoot", "Axe"
        }
        local function extractAndAdd(val)
            if type(val) == "string" or type(val) == "number" then
                local id = tostring(val):match("%d+")
                if id and not IGNORE_IDS[id] then
                    LISTS["John Doe"].anims[id] = true
                    LISTS["Slasher"].anims[id]  = true
                end
            elseif type(val) == "table" then
                for _, x in pairs(val) do extractAndAdd(x) end
            end
        end
        local function harvestConfig(cfg)
            if type(cfg) ~= "table" or type(cfg.Animations) ~= "table" then return end
            for _, k in ipairs(ATTACK_KEYS) do
                if cfg.Animations[k] then extractAndAdd(cfg.Animations[k]) end
            end
        end
        local survAssets = findPath(svc.RS, "Assets", "Survivors")
        if survAssets then
            for _, sFolder in ipairs(survAssets:GetChildren()) do
                harvestConfig(safeRequire(sFolder:FindFirstChild("Config")))
            end
        end
        local skinAssets = findPath(svc.RS, "Assets", "Skins", "Survivors")
        if skinAssets then
            for _, survFolder in ipairs(skinAssets:GetChildren()) do
                for _, sk in ipairs(survFolder:GetChildren()) do
                    harvestConfig(safeRequire(sk:FindFirstChild("Config")))
                end
            end
        end
    end)

    local PARRY_BUFFERS = {
        ["404Error"]      = buffer.fromstring(string.char(3, 8,  0, 0, 0) .. "404Error"),
        ["CorruptEnergy"] = buffer.fromstring(string.char(3, 13, 0, 0, 0) .. "CorruptEnergy"),
        ["RagingPace"]    = buffer.fromstring(string.char(3, 10, 0, 0, 0) .. "RagingPace"),
    }

    local cachedReNet, cachedReDirect, cachedNetMod = nil, nil, nil
    local function activeParryKiller()
        local ch = lp.Character
        if ch then
            local nm = ch.Name
            if nm == "Slasher" or nm == "Jason" then return "Slasher" end
            if nm == "JohnDoe" or nm == "John Doe" then return "John Doe" end
        end
        return KILLER_NAME
    end

    local function fireParry()
        local kName = activeParryKiller()
        local abName, spacedName
        if kName == "Slasher" then
            abName, spacedName = "RagingPace", "Raging Pace"
        elseif PARRY_MODE == "Corrupt Energy" then
            abName, spacedName = "CorruptEnergy", "Corrupt Energy"
        else
            abName, spacedName = "404Error", "404 Error"
        end
        local buf = PARRY_BUFFERS[abName]
        if not cachedReNet or not cachedReNet.Parent then
            cachedReNet = findPath(svc.RS, "Modules", "Network", "Network", "RemoteEvent")
        end
        if not cachedReDirect or not cachedReDirect.Parent then
            cachedReDirect = findPath(svc.RS, "Modules", "Network", "RemoteEvent")
        end
        local fired = false
        if cachedReNet and buf then
            pcall(function() cachedReNet:FireServer("UseActorAbility", { buf }) end)
            fired = true
        end
        if cachedReDirect then
            pcall(function() cachedReDirect:FireServer("UseActorAbility", abName) end)
            if spacedName ~= abName then
                pcall(function() cachedReDirect:FireServer("UseActorAbility", spacedName) end)
            end
            if not cachedReNet and buf then
                pcall(function() cachedReDirect:FireServer("UseActorAbility", { buf }) end)
            end
            fired = true
        end
        if not fired then
            if not cachedNetMod then cachedNetMod = getNetwork() end
            if cachedNetMod and buf and type(cachedNetMod.FireServerConnection) == "function" then
                pcall(function() cachedNetMod:FireServerConnection("UseActorAbility", "REMOTE_EVENT", { buf }) end)
            end
        end
    end

    local lastGlobalParry = 0
    local GLOBAL_PARRY_DEBOUNCE = 0.15

    local function triggerParry(kind, id, source)
        local now = os.clock()
        if (now - lastGlobalParry) < GLOBAL_PARRY_DEBOUNCE then return end
        lastGlobalParry = now

        if DELAY_404 > 0 then
            task.delay(DELAY_404, fireParry)
        else
            fireParry()
        end
        if SHOW_TRIGGER then
            task.spawn(function()
                notify("Parry Triggered", kind .. " " .. tostring(id) .. " (" .. tostring(source) .. ")", 3)
            end)
        end
    end

    local function myRootPart()
        local ch = lp.Character
        return ch and ch:FindFirstChild("HumanoidRootPart")
    end
    local function isIgnored(id)
        return IGNORE_IDS[id] or USER_IGNORE[id]
    end
    local function fromJane(inst)
        local model = inst:FindFirstAncestorOfClass("Model")
        while model do
            if model.Name == "JaneDoe" or model.Name == "Jane Doe" then return true end
            model = model.Parent and model.Parent:FindFirstAncestorOfClass("Model")
        end
        return false
    end
    local function isSurvivorOrClone(inst)
        if not inst then return false end
        local model = inst:IsA("Model") and inst or inst:FindFirstAncestorOfClass("Model")
        if not model or model == lp.Character then return false end
        local kf = getTeamFolder("Killers")
        if kf and (model == kf or model:IsDescendantOf(kf)) then return false end
        local sf = getTeamFolder("Survivors")
        if sf and model:IsDescendantOf(sf) then return true end
        local nm = model.Name:lower()
        if nm == "clone" or nm == "clonemodel" or nm == "007n7" then return true end
        return false
    end

    local function withinParryRange(myRoot, targetPart)
        local delta = myRoot.Position - targetPart.Position
        local dist  = delta.Magnitude
        if dist <= RANGE_404 then return true end
        if not PING_COMP_404 then return false end
        local ping = getPingSeconds()
        if ping <= 0 then return false end
        local closing = 0
        if dist > 0.05 then
            local toMe = delta.Unit
            local theirVel = targetPart.AssemblyLinearVelocity
            local myVel    = myRoot.AssemblyLinearVelocity
            closing = math.max(0, (theirVel - myVel):Dot(toMe))
        end
        local bonus = math.clamp(closing * ping + (ping * 6), 0, 3.0)
        return dist <= (RANGE_404 + bonus)
    end

    local triggered   = setmetatable({}, { __mode = "k" })
    local soundHooked = setmetatable({}, { __mode = "k" })
    local humHooked   = setmetatable({}, { __mode = "k" })
    local animHooked  = setmetatable({}, { __mode = "k" })
    local SOURCE_COOLDOWN = 0.55

    local function hookParrySound(sound)
        if soundHooked[sound] then return end
        soundHooked[sound] = true
        local function check()
            if not AUTO_404 or TRIGGER_MODE == "Animation Only" or not sound.IsPlaying then return end
            if sound.TimePosition > 0.20 then return end
            if not isSurvivorOrClone(sound) then return end
            local id = tostring(sound.SoundId):match("%d+$")
            local list = LISTS[activeParryKiller()]
            if not id or not list or not list.sounds[id] or isIgnored(id) then return end
            if IGNORE_JANE and fromJane(sound) then return end
            local root = myRootPart()
            local parent = sound.Parent
            local part = parent and (parent:IsA("BasePart") and parent or parent:FindFirstChildWhichIsA("BasePart", true))
            if not root or not part or part:IsDescendantOf(lp.Character or root) then return end
            local now = os.clock()
            if triggered[sound] and now < triggered[sound] then return end
            if withinParryRange(root, part) then
                triggered[sound] = now + SOURCE_COOLDOWN
                triggerParry("Sound", id, sound:GetFullName())
            end
        end
        sound.Played:Connect(check)
        sound:GetPropertyChangedSignal("IsPlaying"):Connect(function() if sound.IsPlaying then check() end end)
        if sound.IsPlaying then check() end
    end

    local function checkAnimTrack(track, char, allowStarting)
        if not AUTO_404 or TRIGGER_MODE == "Sound Only" then return end
        if not track or not track.Animation then return end
        if not allowStarting and not track.IsPlaying then return end
        if not allowStarting and track.TimePosition > 0.22 then return end
        if not isSurvivorOrClone(char) then return end
        local id = tostring(track.Animation.AnimationId):match("%d+$")
        local list = LISTS[activeParryKiller()]
        if not id or not list or not list.anims[id] or isIgnored(id) then return end
        if IGNORE_JANE and fromJane(char) then return end
        if char == lp.Character then return end
        local theirRoot = char and char:FindFirstChild("HumanoidRootPart")
        local root = myRootPart()
        if not theirRoot or not root then return end
        local now = os.clock()
        if triggered[track] and now < triggered[track] then return end
        if withinParryRange(root, theirRoot) then
            triggered[track] = now + SOURCE_COOLDOWN
            triggerParry("Anim", id, char and char.Name or "?")
        end
    end

    local function hookAnimator(animator, char)
        if not animator or animHooked[animator] then return end
        animHooked[animator] = true
        animator.AnimationPlayed:Connect(function(track)
            checkAnimTrack(track, char, true)
        end)
    end

    local function hookParryHumanoid(humanoid)
        if humHooked[humanoid] then return end
        humHooked[humanoid] = true
        local char = humanoid.Parent
        if char == lp.Character then return end
        humanoid.AnimationPlayed:Connect(function(track)
            checkAnimTrack(track, char, true)
        end)
        local existingAnim = humanoid:FindFirstChildOfClass("Animator")
        if existingAnim then hookAnimator(existingAnim, char) end
        humanoid.ChildAdded:Connect(function(ch)
            if ch:IsA("Animator") then hookAnimator(ch, char) end
        end)
    end

    svc.Run.Heartbeat:Connect(function()
        if not AUTO_404 or TRIGGER_MODE == "Sound Only" then return end
        local root = myRootPart()
        if not root then return end
        local sf = getTeamFolder("Survivors")
        if sf then
            for _, model in ipairs(sf:GetChildren()) do
                if model ~= lp.Character then
                    local tr = model:FindFirstChild("HumanoidRootPart")
                    if tr and (tr.Position - root.Position).Magnitude <= (RANGE_404 + 4) then
                        local hum = model:FindFirstChildOfClass("Humanoid")
                        local anim = hum and hum:FindFirstChildOfClass("Animator")
                        if anim then
                            hookAnimator(anim, model)
                            for _, track in ipairs(anim:GetPlayingAnimationTracks()) do
                                if track.TimePosition <= 0.25 then
                                    checkAnimTrack(track, model, false)
                                end
                            end
                        end
                    end
                end
            end
        end
    end)

    local TWO_TIME_STAB_SOUNDS = {
        ["71607233902830"] = true, ["101489994047160"] = true,
        ["85709651006711"] = true, ["139424395775475"] = true,
    }
    local abLookUntil, abLookTarget = 0, nil
    local abSoundHooked = setmetatable({}, { __mode = "k" })

    local function abCheck(sound)
        if not AB_BACK_ON or not sound.IsPlaying then return end
        local id = tostring(sound.SoundId):match("%d+$")
        if not id or not TWO_TIME_STAB_SOUNDS[id] then return end
        local root = myRootPart()
        local parent = sound.Parent
        local part = parent and (parent:IsA("BasePart") and parent or parent:FindFirstChildWhichIsA("BasePart", true))
        if not root or not part then return end
        local off = part.Position - root.Position
        local dist = off.Magnitude
        if dist > AB_BACK_RANGE then return end
        if dist > 0.05 then
            local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            local flat = Vector3.new(off.X, 0, off.Z)
            if look.Magnitude > 0.05 and flat.Magnitude > 0.05 then
                local ang = math.deg(math.acos(math.clamp(look.Unit:Dot(flat.Unit), -1, 1)))
                if ang < (180 - AB_BACK_CONE) then return end
            end
        end
        abLookTarget = part
        abLookUntil = os.clock() + AB_BACK_DURATION
    end

    local function abHookSound(sound)
        if not sound:IsA("Sound") or abSoundHooked[sound] then return end
        abSoundHooked[sound] = true
        sound.Played:Connect(function() abCheck(sound) end)
        sound:GetPropertyChangedSignal("IsPlaying"):Connect(function() if sound.IsPlaying then abCheck(sound) end end)
        if sound.IsPlaying then abCheck(sound) end
    end

    svc.Run.Heartbeat:Connect(function()
        if not AB_BACK_ON or os.clock() > abLookUntil or not abLookTarget or not abLookTarget.Parent then return end
        local root = myRootPart()
        local ch   = lp.Character
        local hum  = ch and ch:FindFirstChildOfClass("Humanoid")
        if not root or AimSafe.locked(ch, hum, root) then return end
        local dir = Vector3.new(abLookTarget.Position.X - root.Position.X, 0, abLookTarget.Position.Z - root.Position.Z)
        if dir.Magnitude < 0.05 then return end
        local cf = CFrame.new(root.Position, root.Position + dir.Unit)
        if AimSafe.finiteCF(cf) then root.CFrame = cf end
    end)

    local function hookInstance(inst)
        if inst:IsA("Sound") then
            hookParrySound(inst)
            abHookSound(inst)
        elseif inst:IsA("Humanoid") then
            hookParryHumanoid(inst)
        elseif inst:IsA("Animator") then
            local model = inst:FindFirstAncestorOfClass("Model")
            if model and model ~= lp.Character then hookAnimator(inst, model) end
        end
    end

    pcall(function()
        local sf = getTeamFolder("Survivors")
        if sf then
            for _, d in ipairs(sf:GetDescendants()) do pcall(hookInstance, d) end
        end
    end)
    task.spawn(function()
        local n = 0
        for _, d in ipairs(svc.WS:GetDescendants()) do
            pcall(hookInstance, d)
            n = n + 1
            if n % 1500 == 0 then task.wait() end
        end
    end)
    svc.WS.DescendantAdded:Connect(function(d)
        local cn = d.ClassName
        if cn == "Sound" or cn == "Humanoid" or cn == "Animator" then pcall(hookInstance, d) end
    end)

    local aimIds = {}
    local function buildAimIds()
        aimIdsDirty = false
        aimIds = {}
        local function addAnim(v)
            local m = tostring(v):match("%d+")
            if m then aimIds[m] = true end
        end
        local function collect(kName, wanted)
            if #wanted == 0 then return end
            local function fromCfg(cfg)
                if type(cfg) ~= "table" or type(cfg.Animations) ~= "table" then return end
                for _, key in ipairs(wanted) do
                    local v = cfg.Animations[key]
                    if type(v) == "string" then addAnim(v)
                    elseif type(v) == "table" then
                        for _, x in ipairs(v) do if type(x) == "string" then addAnim(x) end end
                    end
                end
            end
            fromCfg(safeRequire(findPath(svc.RS, "Assets", "Killers", kName, "Config")))
            local skins = findPath(svc.RS, "Assets", "Skins", "Killers", kName)
            if skins then
                for _, sk in ipairs(skins:GetChildren()) do
                    fromCfg(safeRequire(sk:FindFirstChild("Config")))
                end
            end
        end
        local jd, sl = {}, {}
        if AIM_SLASH then jd[#jd + 1] = "Slash"; sl[#sl + 1] = "Slash" end
        if AIM_CORRUPT then jd[#jd + 1] = "CorruptEnergy" end
        if AIM_BEHEAD then sl[#sl + 1] = "Behead" end
        if AIM_GASH then sl[#sl + 1] = "GashingWoundStart" end
        collect("JohnDoe", jd)
        collect("Slasher", sl)
        for _, id in ipairs({ "76745510965105", "126067009125640", "123922475141068" }) do
            aimIds[id] = true
        end
    end

    local function aimIsActive()
        local ch = lp.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local anim = hum and hum:FindFirstChildOfClass("Animator")
        if not anim then return false end
        for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
            local a = tr.Animation
            if a then
                local id = tostring(a.AnimationId):match("%d+")
                if id and aimIds[id] then return true end
            end
        end
        return false
    end

    local history  = setmetatable({}, { __mode = "k" })
    local velocity = setmetatable({}, { __mode = "k" })
    svc.Run.Heartbeat:Connect(function()
        if not AIM_ON then return end
        local folder = getTeamFolder("Survivors")
        if not folder then return end
        local now = os.clock()
        for _, model in ipairs(folder:GetChildren()) do
            local hrp = model:FindFirstChild("HumanoidRootPart")
            if hrp then
                local h = history[hrp]
                if not h then h = {}; history[hrp] = h end
                local pos = hrp.Position
                local last = h[#h]
                if not last or last.p ~= pos then h[#h + 1] = { t = now, p = pos } end
                while #h > 2 and now - h[1].t > 0.14 do table.remove(h, 1) end
                local first, newest = h[1], h[#h]
                local v
                if newest and first and newest.t - first.t >= 0.035 then
                    v = (newest.p - first.p) / (newest.t - first.t)
                    v = Vector3.new(v.X, 0, v.Z)
                    if v.Magnitude > 80 then v = Vector3.zero end
                elseif not last or now - last.t > 0.12 then
                    v = Vector3.zero
                end
                if v then velocity[hrp] = (velocity[hrp] or Vector3.zero):Lerp(v, 0.6) end
                local ev = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
                if (velocity[hrp] or Vector3.zero).Magnitude < 0.5 and ev.Magnitude > 3 and ev.Magnitude < 80 then
                    velocity[hrp] = ev
                end
            end
        end
    end)

    local function validSurvivor(hrp)
        local th = hrp and hrp.Parent and hrp.Parent:FindFirstChildOfClass("Humanoid")
        if not (th and hrp:IsDescendantOf(svc.WS) and th.Health > 0) then return false end
        local st = th:GetState()
        return st ~= Enum.HumanoidStateType.Dead and st ~= Enum.HumanoidStateType.Physics and st ~= Enum.HumanoidStateType.Ragdoll
    end

    local aimWas, aimStart = false, 0
    local aimSnapped, snapNow = false, false
    local lockedTarget = nil
    local function getAim()
        if not AIM_ON then aimWas = false; lockedTarget = nil; return nil end
        if aimIdsDirty then buildAimIds() end
        local ch = lp.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local root = myRootPart()
        if not root or AimSafe.locked(ch, hum, root) then aimWas = false; lockedTarget = nil; return nil end
        if next(aimIds) == nil or not aimIsActive() then aimWas = false; aimSnapped = false; lockedTarget = nil; return nil end
        if not aimWas then aimWas = true; aimStart = os.clock() end
        if os.clock() - aimStart < AIM_DELAY then return nil end
        if not aimSnapped then aimSnapped = true; snapNow = AIM_SNAP_START end
        local folder = getTeamFolder("Survivors")
        if not folder then return nil end
        local best, bestDist
        for _, model in ipairs(folder:GetChildren()) do
            if model.Name ~= lp.Name then
                local hrp = model:FindFirstChild("HumanoidRootPart")
                if hrp and validSurvivor(hrp) then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d <= AIM_MAXDIST and (not bestDist or d < bestDist) then best, bestDist = hrp, d end
                end
            end
        end
        if lockedTarget and validSurvivor(lockedTarget) then
            local ld = (lockedTarget.Position - root.Position).Magnitude
            if ld <= AIM_MAXDIST and (not bestDist or bestDist > ld * 0.7) then best, bestDist = lockedTarget, ld end
        end
        if not best then lockedTarget = nil; return nil end
        lockedTarget = best
        local lead = AIM_PRED_MS / 1000
        if AIM_PING_COMP then lead = lead + getPingSeconds() end
        lead = math.clamp(lead * AIM_PRED_MULT, 0, 0.5)
        local disp = (velocity[best] or Vector3.zero) * lead
        if disp.Magnitude > 12 then disp = disp.Unit * 12 end
        local aimPart = best
        local bodyModel = best.Parent
        if bodyModel then
            if AIM_PART == "Head" then
                aimPart = bodyModel:FindFirstChild("Head") or best
            elseif AIM_PART == "Torso" then
                aimPart = bodyModel:FindFirstChild("Torso") or bodyModel:FindFirstChild("UpperTorso") or best
            end
        end
        local pos = aimPart.Position + disp
        if not AimSafe.finiteV(pos) then return nil end
        return root, pos, hum
    end

    local function alphaFor(dt)
        local k = 45 * AIM_TURN
        if k <= 0 then return 0 end
        return 1 - math.exp(-k * math.clamp(dt, 0, 0.1))
    end

    local autoSaved = nil
    local function restoreAutoRotate()
        if autoSaved ~= nil then
            local ch = lp.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if hum then hum.AutoRotate = autoSaved end
            autoSaved = nil
        end
    end

    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_KillerAimCam") end)
    svc.Run:BindToRenderStep("V1PR_KillerAimCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if not AIM_ON or AIM_MODE == "HRP" then return end
        local root, pos = getAim()
        if not root then return end
        local cam = svc.WS.CurrentCamera
        if not cam then return end
        local camPos = cam.CFrame.Position
        if (pos - camPos).Magnitude < 0.05 then return end
        local target = CFrame.new(camPos, pos)
        if AimSafe.finiteCF(target) then
            cam.CFrame = cam.CFrame:Lerp(target, alphaFor(dt))
        end
    end)

    local function steerBody(dt)
        if not AIM_ON or AIM_MODE == "Camera" then restoreAutoRotate(); return end
        local root, pos, hum = getAim()
        if not root then restoreAutoRotate(); return end
        local dir = Vector3.new(pos.X - root.Position.X, 0, pos.Z - root.Position.Z)
        if dir.Magnitude < 0.05 then return end
        dir = dir.Unit
        local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
        if look.Magnitude > 0.05 and look.Unit:Dot(dir) > 0.9998 then return end
        if autoSaved == nil and hum then autoSaved = hum.AutoRotate end
        if hum then hum.AutoRotate = false end
        local target = CFrame.new(root.Position, root.Position + dir)
        local alpha = alphaFor(dt)
        if snapNow then snapNow = false; alpha = 1 end
        local cf = root.CFrame:Lerp(target, alpha)
        if AimSafe.finiteCF(cf) then root.CFrame = cf end
    end
    svc.Run.Stepped:Connect(function(_, dt) steerBody(dt) end)
    svc.Run.Heartbeat:Connect(steerBody)
end)
if not okJD then
    warn("[v1prware killer] " .. tostring(errJD))
end

abInstall = function()
    if abInstalled then return end
    abInstalled = true
    task.spawn(function()
        local ok, e = pcall(function()
            local Network = getNetwork()
            if not Network then error("Network module unavailable") end
            local pf = svc.WS:WaitForChild("Players", 10)
            local kf = pf:WaitForChild("Killers", 10)
            local sf = pf:WaitForChild("Survivors", 10)

            local hookFn = (typeof(hookfunction) == "function" and hookfunction) or (typeof(replaceclosure) == "function" and replaceclosure)
            local newCC  = typeof(newcclosure) == "function" and newcclosure or function(f) return f end
            local M1_NAMES = { c00lkidd = "Tag", Noli = "Stab", Sixer = "Carving Slash" }
            local blockIds, watched = { ["72722244508749"] = true, ["140282971400625"] = true }, setmetatable({}, { __mode = "k" })

            local function addIds(v)
                local t = type(v)
                if t == "string" or t == "number" then
                    local id = tostring(v):match("%d+")
                    if id then blockIds[id] = true end
                elseif t == "table" then
                    for _, x in pairs(v) do addIds(x) end
                end
            end
            local baseCfg = safeRequire(findPath(svc.RS, "Assets", "Survivors", "Guest1337", "Config"))
            if baseCfg and baseCfg.Animations then addIds(baseCfg.Animations.Block) end
            local skinsFolder = findPath(svc.RS, "Assets", "Skins", "Survivors", "Guest1337")
            if skinsFolder then
                for _, sk in ipairs(skinsFolder:GetChildren()) do
                    local sc = safeRequire(sk:FindFirstChild("Config"))
                    if sc and sc.Animations then addIds(sc.Animations.Block) end
                end
            end

            local function isGuest(m)
                if not (m and m:IsA("Model")) then return false end
                if m.Name == "Guest1337" then return true end
                local a = m:GetAttribute("CharacterName") or m:GetAttribute("ActorDisplayName")
                return type(a) == "string" and a:lower():find("guest", 1, true) ~= nil
            end

            local function isBlocking(m)
                if not (m and m.Parent) then return false end
                if m:GetAttribute("isblocking") == true or m:GetAttribute("Blocking") == true then return true end
                local res = m:FindFirstChild("ResistanceMultipliers")
                local status = res and res:FindFirstChild("ResistanceStatus")
                if status and status:IsA("ValueBase") and tonumber(status.Value) == 100 then return true end
                local hum = m:FindFirstChildOfClass("Humanoid")
                local anim = hum and hum:FindFirstChildOfClass("Animator")
                if anim then
                    for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
                        local id = tr.Animation and tostring(tr.Animation.AnimationId):match("%d+")
                        if id and blockIds[id] and tr.IsPlaying then return true end
                    end
                end
                return false
            end

            local function watchGuest(m)
                if watched[m] or not isGuest(m) then return end
                watched[m] = true
                task.spawn(function()
                    local hum  = m:WaitForChild("Humanoid", 5)
                    local anim = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
                    if not anim then return end
                    anim.AnimationPlayed:Connect(function(tr)
                        local id = tr.Animation and tostring(tr.Animation.AnimationId):match("%d+")
                        if not (id and blockIds[id]) then return end
                        m:SetAttribute("isblocking", true)
                        local done = false
                        local function clear()
                            if done then return end
                            done = true
                            if m.Parent then m:SetAttribute("isblocking", false) end
                        end
                        tr.Stopped:Once(clear)
                        tr.Destroying:Once(clear)
                        task.delay((tr.Length and tr.Length > 0) and tr.Length or 1.2, clear)
                    end)
                end)
            end

            for _, m in ipairs(sf:GetChildren()) do watchGuest(m) end
            sf.ChildAdded:Connect(watchGuest)

            local function shouldBlockM1(abilityName)
                if not AB_ON then return false end
                local ch = lp.Character
                local myRoot = ch and ch.Parent == kf and ch:FindFirstChild("HumanoidRootPart")
                if not myRoot then return false end
                if abilityName ~= (M1_NAMES[ch.Name] or "Slash") then return false end
                for _, sv in ipairs(sf:GetChildren()) do
                    if sv:IsA("Model") and isBlocking(sv) then
                        local sRoot = sv:FindFirstChild("HumanoidRootPart")
                        if sRoot then
                            local delta = sRoot.Position - myRoot.Position
                            local dist  = delta.Magnitude
                            if dist <= AB_RANGE and (dist < 0.05 or myRoot.CFrame.LookVector:Dot(delta.Unit) > AB_FACING) then
                                return true
                            end
                        end
                    end
                end
                return false
            end

            local origFire = Network.FireServerConnection
            local function onFire(self, ...)
                local a1, _, a3 = ...
                if a1 == "UseActorAbility" and shouldBlockM1(a3) then
                    if AB_NOTIFY then
                        notify("Anti Block", "M1 cancelled (blocking Guest)", 1.2)
                    end
                    return
                end
                return origFire(self, ...)
            end

            if hookFn then
                local okh, old = pcall(hookFn, Network.FireServerConnection, newCC(onFire))
                if okh and type(old) == "function" then
                    origFire = old
                else
                    Network.FireServerConnection = onFire
                end
            else
                Network.FireServerConnection = onFire
            end
        end)
        if not ok then
            abInstalled = false
            warn("[v1prware anti block] " .. tostring(e))
        end
    end)
end

end

local vSharedVB, vSharedSetHiddenStats
do
local tabGuest = win:Tab({ Title = "Guest1337", Icon = "shield-check" })
local debrisSvc = game:GetService("Debris")

local vb = {
    autoBlockAudioOn = false,
    levelSakenEnabled = true,
    m1AnimDetectionEnabled = true,
    wallCheckEnabled = true,
    antiSpinEnabled = true,
    antiSpinThreshold = 4.0,
    verifyFacingCheckOn = true,
    blockCooldown = 0.35,
    detectionRange = 20,
    visionRange = 13.5,
    visionAngle = 85,
    predForwardSec = 0.25,
    predLateralSec = 0.18,
    levelSakenSegmentsOn = true,
    showLevelSakenSegments = true,
    levelSakenSegCount = 4,
    levelSakenWindupDur = 0.28,
    levelSakenScale = 1.0,
    levelSakenPad = 1.0,
    levelSakenAutoBlock = true,
    realBoxOverride = true,

    autoPunchOn = false,
    autoPunchDelay = 0.25,
    aimPunchActive = true,
    punchPrediction = 1.6,
    aimPunchDuration = 0.7,

    hitboxDraggingOn = false,
    hitboxVisual = false,
    hitboxDragDuration = 0.9,
    hdtSpeed = 30,
    hdtDelay = 0,
    hitboxTriggerRadius = 15,
    showHDTRange = false,
    noHDTCooldown = false,
    hdtCooldownChecker = false,
    manualDragEnabled = false,
    activeDragStop = nil,

    useBlockBox = false,
    blockBoxSizeX = 5,
    blockBoxSizeY = 5,
    blockBoxSizeZ = 5,
    boxZForwardOnly = false,
    showBlockBox = false,
    expandBoxOnTrigger = false,

    sphereModeEnabled = false,
    sphereSize = 10,
    showSphere = true,
    cutSphereEnabled = false,

    reverseEnabled = false,

    legacyFacingEnabled = false,
    legacyVisionRange = 13.5,
    legacyVisionAngle = 85,
    legacyShowVisionRange = false,

    chargeControlEnabled = false,
    chargeSpeedLimit = 12,
    chargeSpeedCapEnabled = false,
    punchMobilityEnabled = false,
    lungeBoostEnabled = false,
    lungeMultiplier = 1.0,

    cinematicTextEnabled = false,
    cinematicText = "PARRY!",
    pingCheckerEnabled = false,
    parryImageEnabled = false,
    parryImageId = "",
    parryVisualizerUpdater = nil,

    humanoid = nil,
    hrp = nil,
    punchAiming = false,
    punchLastTriggerTime = 0,
    origWS = nil,
    origJP = nil,
    origAutoRotate = nil,
    aimConn = nil,
    soundHooks = {},
    soundBlockedUntil = {},
    lastBlockTime = 0,
    soundBlockDuration = 0.5,
    killerState = {},
    killerAnimState = {},
    pendingSwings = {},
    blockBoxPart = nil,
    spherePart = nil,
    cutSphereFolder = nil,
    cutSphereParts = {},
    levelSakenFolder = nil,
    levelSakenActive = {},
    hdtRangePart = nil,
    pingLabel = nil,
    hdtCooldownGui = nil,
    hdtCooldownLabel = nil,
    cinematicGui = nil,
    parryImageGui = nil,
    parryLastFlashAt = 0,
    lastBlockConfirmAt = 0,
    parryMonitorThread = nil,
    parryWatchThread = nil,
    stats = {
        blocksWorked = 0,
        parriesLanded = 0,
        failedBlocks = 0,
        lastResult = "Waiting for combat...",
        trackerPara = nil,
    },
    visParts = {},
    isCharging = false,
    lungeActive = false,
    lungeThread = nil,
    networkHooked = false,
    origFireConnection = nil,
    pinnedConns = {},
    chargePinnedConns = {},
    chargeCapConn = nil,
    chargeWatcher = nil,
    descendantConn = nil,
    hookedKillersFolder = nil,
    hookedWorkspaceSounds = false,
    highElevationCheck = false,
    elevationMaxDiff = 3.5,
    wallCheckESPEnabled = false,
    ghostBlockEnabled = false,
    ghostPunchEnabled = false,
    autoEscapeHookEnabled = false,
    autoUnsprintEnabled = false,
    autoUnsprintThreshold = 10,
    seeHiddenStatsEnabled = false,
    blockUI = {},
    wallRayCache = { at = 0, list = {} },
    soundConns = {},
    killerModelConns = {},
    wallESPBeam = nil,
    wallESPAtt0 = nil,
    wallESPAtt1 = nil,
    hiddenStatsCache = {},
}

local BASE_SPEED = 12
local BASE_PUNCH_FORCE = 40
local PUNCH_WINDUP = 0.7
local PARRY_WINDUP = 0.4
local PRED_MAX_FORWARD = 6
local PRED_MAX_LATERAL = 4
local SMOOTHING_LERP = 0.22
local SLASHER_IGNORED_SOUNDS = { ["112809109188560"] = true, ["102228729296384"] = true }

local wallRayParams = RaycastParams.new()
wallRayParams.FilterType = Enum.RaycastFilterType.Exclude

local function vIsLocalKiller()
    local ch = lp.Character
    if not ch then return false end
    local t = os.clock()
    if vb.lkCh == ch and (t - vb.lkAt) < 0.25 then return vb.lkVal end
    local kf = getTeamFolder("Killers")
    local v = kf ~= nil and ch:IsDescendantOf(kf)
    vb.lkCh, vb.lkAt, vb.lkVal = ch, t, v
    return v
end

local function vGetHumanoid()
    local c = lp.Character
    if not c then return nil end
    local h = vb.humCache
    if h and h.Parent == c then return h end
    h = c:FindFirstChildOfClass("Humanoid")
    vb.humCache = h
    return h
end

local function vGetRoot()
    local c = lp.Character
    if not c then return nil end
    local r = vb.rootCache
    if r and r.Parent == c then return r end
    r = c:FindFirstChild("HumanoidRootPart")
    vb.rootCache = r
    return r
end

-- cached killer list: rebuilt only when a killer is added or removed (was a fresh GetChildren table every frame)
function vb.killers()
    local kf = getTeamFolder("Killers")
    if not kf then return nil end
    if vb.klFolder ~= kf then
        vb.klFolder, vb.klList = kf, nil
        local function dirty() vb.klList = nil end
        kf.ChildAdded:Connect(dirty)
        kf.ChildRemoved:Connect(dirty)
    end
    if not vb.klList then vb.klList = kf:GetChildren() end
    return vb.klList, kf
end

-- animation id / lowercase name per Animation instance (the poll re-parsed these strings every 50 ms)
vb.animInfoCache = setmetatable({}, { __mode = "k" })
function vb.animInfo(a)
    local c = vb.animInfoCache[a]
    if not c then
        c = { id = tostring(a.AnimationId):match("%d+"), name = tostring(a.Name):lower() }
        vb.animInfoCache[a] = c
    end
    return c.id, c.name
end

local function vRefreshBlockUI()
    local c = vb.blockUI
    if c.blk and c.blk.Parent and c.ac and c.ac.Parent then return c end
    local pg = lp:FindFirstChild("PlayerGui")
    local mui = pg and pg:FindFirstChild("MainUI")
    local ac = mui and mui:FindFirstChild("AbilityContainer")
    local blk = ac and ac:FindFirstChild("Block")
    local punch = ac and ac:FindFirstChild("Punch")
    c.mui = mui
    c.ac = ac
    c.blk = blk
    c.cdLbl = blk and (blk:FindFirstChild("CooldownTime") or blk:FindFirstChild("CooldownTime", true)) or nil
    c.chLbl = blk and (blk:FindFirstChild("Charges") or blk:FindFirstChild("Charges", true)) or nil
    c.punch = punch
    c.punchCharges = punch and punch:FindFirstChild("Charges") or nil
    c.punchAbName = punch and punch:FindFirstChild("AbilityName") or nil
    c.punchCdLbl = punch and punch:FindFirstChild("CooldownTime") or nil
    return c
end

local function vIsParryMode()
    local c = vRefreshBlockUI()
    local charges = c.punchCharges
    if charges and charges.Parent then
        local n = tonumber(charges.Text)
        return n ~= nil and n >= 1
    end
    return false
end

local function vGetRemoteEvents()
    local netFolder = findPath(svc.RS, "Modules", "Network")
    if not netFolder then return nil, nil end
    local innerNet = netFolder:FindFirstChild("Network")
    local reNet = (innerNet and innerNet:FindFirstChild("RemoteEvent")) or netFolder:FindFirstChild("RemoteEvent", true)
    local reDirect = netFolder:FindFirstChild("RemoteEvent")
    return reNet, reDirect
end

local function packAbilityBuf(name)
    if string and type(string.pack) == "function" then
        return buffer.fromstring(string.pack("<Bi4", 3, #name) .. name)
    end
    return buffer.fromstring("\3" .. string.char(#name) .. "\0\0\0" .. name)
end
local AB_BLOCK_BUF = packAbilityBuf("Block")
local AB_PUNCH_BUF = packAbilityBuf("Punch")

local function vFireRemoteBlock()
    local reNet, reDirect = vGetRemoteEvents()
    local fired = false
    if reNet then
        pcall(function() reNet:FireServer("UseActorAbility", { [1] = AB_BLOCK_BUF }) end)
        fired = true
    end
    if reDirect then
        pcall(function() reDirect:FireServer("UseActorAbility", "Block") end)
        if not reNet then
            pcall(function() reDirect:FireServer("UseActorAbility", { [1] = AB_BLOCK_BUF }) end)
        end
        fired = true
    end
    if not fired then
        local net = getNetwork()
        if net and type(net.FireServerConnection) == "function" then
            pcall(function() net:FireServerConnection("UseActorAbility", "REMOTE_EVENT", { AB_BLOCK_BUF }) end)
        end
    end
end

local function vFireRemotePunch()
    local reNet, reDirect = vGetRemoteEvents()
    local fired = false
    if reNet then
        pcall(function() reNet:FireServer("UseActorAbility", { [1] = AB_PUNCH_BUF }) end)
        fired = true
    end
    if reDirect then
        pcall(function() reDirect:FireServer("UseActorAbility", "Punch") end)
        if not reNet then
            pcall(function() reDirect:FireServer("UseActorAbility", { [1] = AB_PUNCH_BUF }) end)
        end
        fired = true
    end
    if not fired then
        local net = getNetwork()
        if net and type(net.FireServerConnection) == "function" then
            pcall(function() net:FireServerConnection("UseActorAbility", "REMOTE_EVENT", { AB_PUNCH_BUF }) end)
        end
    end
end

local vKillerSoundMap = {
    ["1x1x1x1"] = {
        ["74809026448465"] = true, ["85853080745515"] = true, ["95079963655241"] = true, ["98111231282218"] = true,
        ["115026634746636"] = true, ["117173212095661"] = true, ["119089145505438"] = true, ["119942598489800"] = true,
        ["121954639447247"] = true, ["128856426573270"] = true, ["135319730390518"] = true,
    },
    Azure = { ["133709029886490"] = true },
    JohnDoe = {
        ["86174610237192"] = true, ["98675142200448"] = true, ["105204810054381"] = true, ["123923371062204"] = true,
        ["140242176732868"] = true, ["131123355704017"] = true,
    },
    Noli = {
        ["89004992452376"] = true, ["96117920303138"] = true, ["108610718831698"] = true, ["109348678063422"] = true,
        ["112395455254818"] = true, ["114742322778642"] = true, ["115678417928765"] = true, ["128367348686124"] = true,
        ["131406927389838"] = true, ["136323728355613"] = true,
    },
    Nosferatu = { ["104910828105172"] = true, ["119664480754070"] = true },
    Sixer = {
        ["71805956520207"] = true, ["74842815979546"] = true, ["79980897195554"] = true, ["108651070773439"] = true,
        ["117231507259853"] = true, ["119583605486352"] = true, ["125213046326879"] = true, ["127557531826290"] = true,
    },
    c00lkidd = {
        ["75330693422988"] = true, ["80516583309685"] = true, ["82221759983649"] = true, ["84307400688050"] = true,
        ["98733709078792"] = true, ["105516183226360"] = true, ["113413858159336"] = true, ["124234993291213"] = true,
        ["128195973631079"] = true,
    },
}

local vTriggerSounds = {}
for _, map in pairs(vKillerSoundMap) do
    for id in pairs(map) do vTriggerSounds[id] = true end
end

local vTrackedPunchAnims = {
    ["87259391926321"] = true, ["140703210927645"] = true, ["136007065400978"] = true, ["129843313690921"] = true,
    ["78440860685556"] = true, ["86709774283672"] = true, ["108807732150251"] = true, ["138040001965654"] = true,
    ["81905101227053"] = true, ["86096387000557"] = true, ["105458270463374"] = true, ["126830014841198"] = true,
    ["106860049270347"] = true, ["130958529065375"] = true, ["94958041603347"] = true, ["118298475669935"] = true,
    ["109667959938617"] = true, ["108196996477620"] = true, ["125403313786645"] = true, ["74707328554358"] = true,
    ["129921445546291"] = true, ["92567970681901"] = true,
}

local vGhostBlockAnims = {
    ["98105697395689"] = true, ["115706752305794"] = true, ["72182155407310"] = true, ["95802026624883"] = true,
    ["96959123077498"] = true, ["72722244508749"] = true, ["138407964761603"] = true,
}

local vGhostPunchAnims = {
    ["108911997126897"] = true, ["82137285150006"] = true, ["129843313690921"] = true, ["140703210927645"] = true,
    ["136007065400978"] = true, ["86096387000557"] = true, ["87259391926321"] = true, ["86709774283672"] = true,
    ["72685103823181"] = true,
}

local vTrackedBlockAnims = {
    ["98105697395689"] = true, ["115706752305794"] = true, ["72182155407310"] = true, ["95802026624883"] = true,
    ["96959123077498"] = true, ["72722244508749"] = true, ["138407964761603"] = true,
}

vb.beheadAnims = {
    ["126727756047566"] = true, ["126355327951215"] = true, ["83684013007336"] = true,
    ["102111078266527"] = true, ["116250166603410"] = true,
}
vb.beheadSuppressUntil = setmetatable({}, { __mode = "k" })

local vKillerM1Anims = {
    Slasher = {
        ["94958041603347"] = true, ["106860049270347"] = true, ["108196996477620"] = true, ["109667959938617"] = true,
        ["118298475669935"] = true, ["125403313786645"] = true, ["126830014841198"] = true, ["130958529065375"] = true,
    },
    slasher = {
        ["94958041603347"] = true, ["106860049270347"] = true, ["108196996477620"] = true, ["109667959938617"] = true,
        ["118298475669935"] = true, ["125403313786645"] = true, ["126830014841198"] = true, ["130958529065375"] = true,
    },
    Jason = {
        ["94958041603347"] = true, ["106860049270347"] = true, ["108196996477620"] = true, ["109667959938617"] = true,
        ["118298475669935"] = true, ["125403313786645"] = true, ["126830014841198"] = true, ["130958529065375"] = true,
    },
    jason = {
        ["94958041603347"] = true, ["106860049270347"] = true, ["108196996477620"] = true, ["109667959938617"] = true,
        ["118298475669935"] = true, ["125403313786645"] = true, ["126830014841198"] = true, ["130958529065375"] = true,
    },
}

local function vResolveKillerKey(killerModel)
    if not killerModel then return nil end
    local raw = killerModel.Name or ""
    local attr = killerModel:GetAttribute("CharacterName") or killerModel:GetAttribute("ActorDisplayName")
    local combined = (raw .. " " .. (type(attr) == "string" and attr or "")):lower():gsub("%s+", "")
    if combined:find("1x1", 1, true) then return "1x1x1x1" end
    if combined:find("c00lkidd", 1, true) or combined:find("coolkidd", 1, true) then return "c00lkidd" end
    if combined:find("johndoe", 1, true) then return "JohnDoe" end
    if combined:find("noli", 1, true) then return "Noli" end
    if combined:find("nosferatu", 1, true) then return "Nosferatu" end
    if combined:find("stalker", 1, true) then return "Stalker" end
    if combined:find("sixer", 1, true) or combined:find("guest666", 1, true) then return "Sixer" end
    if combined:find("azure", 1, true) then return "Azure" end
    if combined:find("slasher", 1, true) or combined:find("jason", 1, true) then return "Slasher" end
    return nil
end

do
    local function extractNum(v) return v and tostring(v):match("%d+") end
    local function addIds(tbl, val)
        if type(val) == "string" or type(val) == "number" then
            local id = extractNum(val)
            if id then tbl[id] = true end
        elseif type(val) == "table" then
            addIds(tbl, val.AnimationId or val.Id or val.ID)
            for _, v in pairs(val) do
                if type(v) == "string" or type(v) == "number" or type(v) == "table" then
                    addIds(tbl, v)
                end
            end
        end
    end

    local KILLER_M1_KEYS = {
        Slasher = { "Slash", "EnragedSlash", "Slashes", "EnragedSlashes", "M1", "Swing", "Attack", "BasicAttack" },
        Jason = { "Slash", "EnragedSlash", "M1", "Swing", "Attack" },
        JohnDoe = { "Slash", "M1", "Swing", "Attack" },
        c00lkidd = { "Attack", "Slash", "Tag", "Punch", "M1", "Swing" },
        ["1x1x1x1"] = { "Slash", "M1", "Swing", "Attack" },
        Noli = { "Stab", "Slash", "M1", "Swing", "Attack" },
        Sixer = { "Slash", "Carving Slash", "CarvingSlash", "M1", "Swing", "Attack" },
        Nosferatu = { "Slash", "M1", "Swing", "Attack" },
        Azure = { "Slash", "GolemSlash", "M1", "Swing", "Attack" },
        Stalker = { "Slash", "Slashes", "Slash1", "Slash2", "Slash3", "M1", "Swing", "Attack", "BasicAttack" },
    }
    local SOUND_KEY_ALLOW = { "slash", "swing", "attack", "stab", "swipe", "carv", "golem", "lunge" }
    local SOUND_KEY_DENY = {
        "footstep", "walk", "run", "idle", "chase", "theme", "music", "lms", "voice", "laugh",
        "hurt", "stun", "die", "death", "ui", "emote", "scream", "growl", "grunt", "step",
        "equip", "lobby", "intro", "outro", "hit", "impact", "block", "parry", "flesh", "blood",
        "body", "wall", "land", "jump", "fall", "breath", "whisper", "chuckle", "taunt", "behead",
    }
    local function isCleanAttackSoundKey(k)
        local lk = tostring(k):lower()
        for _, bad in ipairs(SOUND_KEY_DENY) do
            if lk:find(bad, 1, true) then return false end
        end
        for _, good in ipairs(SOUND_KEY_ALLOW) do
            if lk:find(good, 1, true) then return true end
        end
        return false
    end
    local function scanSoundsTable(tbl, dstTbl)
        if type(tbl) ~= "table" then return end
        for k, v in pairs(tbl) do
            if isCleanAttackSoundKey(k) then
                addIds(dstTbl, v)
            elseif type(v) == "table" then
                local lk = tostring(k):lower()
                local blocked = false
                for _, bad in ipairs(SOUND_KEY_DENY) do
                    if lk:find(bad, 1, true) then blocked = true; break end
                end
                if not blocked then scanSoundsTable(v, dstTbl) end
            end
        end
    end

    task.spawn(function()
        local assets = svc.RS:FindFirstChild("Assets") or svc.RS:WaitForChild("Assets", 5)
        if not assets then return end
        local guestBase = findPath(assets, "Survivors", "Guest1337")
        local gSkins = findPath(assets, "Skins", "Survivors", "Guest1337")
        local gSources = {}
        if guestBase then gSources[#gSources + 1] = guestBase end
        if gSkins then for _, sk in ipairs(gSkins:GetChildren()) do gSources[#gSources + 1] = sk end end
        for _, src in ipairs(gSources) do
            local cfgMod = safeRequire(src:FindFirstChild("Config"))
            if type(cfgMod) == "table" and type(cfgMod.Animations) == "table" then
                if cfgMod.Animations.Block then
                    addIds(vTrackedBlockAnims, cfgMod.Animations.Block)
                    addIds(vGhostBlockAnims, cfgMod.Animations.Block)
                end
                if cfgMod.Animations.Punch then
                    addIds(vTrackedPunchAnims, cfgMod.Animations.Punch)
                    addIds(vGhostPunchAnims, cfgMod.Animations.Punch)
                end
                if cfgMod.Animations.ParryPunch then
                    addIds(vTrackedPunchAnims, cfgMod.Animations.ParryPunch)
                    addIds(vGhostPunchAnims, cfgMod.Animations.ParryPunch)
                end
            end
        end
        local kFolder = assets:FindFirstChild("Killers")
        local kSkinsFolder = findPath(assets, "Skins", "Killers")
        for kName, keys in pairs(KILLER_M1_KEYS) do
            local out = vKillerM1Anims[kName] or {}
            local sOut = vKillerSoundMap[kName] or {}
            local sources = {}
            local function folderFor(parent)
                if not parent then return nil end
                local exact = parent:FindFirstChild(kName)
                if exact then return exact end
                if kName == "Stalker" then
                    for _, child in ipairs(parent:GetChildren()) do
                        if child.Name:lower():find("stalker", 1, true) then return child end
                    end
                end
                return nil
            end
            local own, skins = folderFor(kFolder), folderFor(kSkinsFolder)
            if own then sources[#sources + 1] = own end
            if skins then
                for _, sk in ipairs(skins:GetChildren()) do sources[#sources + 1] = sk end
            end
            for _, src in ipairs(sources) do
                local cfgMod = safeRequire(src:FindFirstChild("Config"))
                if type(cfgMod) == "table" then
                    if type(cfgMod.Animations) == "table" then
                        if (kName == "Slasher" or kName == "Jason") and cfgMod.Animations.Behead then
                            addIds(vb.beheadAnims, cfgMod.Animations.Behead)
                        end
                        for _, k in ipairs(keys) do
                            if cfgMod.Animations[k] then addIds(out, cfgMod.Animations[k]) end
                        end
                    end
                    if type(cfgMod.Sounds) == "table" then
                        scanSoundsTable(cfgMod.Sounds, sOut)
                    end
                end
            end
            vKillerM1Anims[kName] = out
            vKillerM1Anims[kName:lower()] = out
            if next(sOut) then
                vKillerSoundMap[kName] = sOut
                for id in pairs(sOut) do vTriggerSounds[id] = true end
            elseif kName ~= "Slasher" and kName ~= "Jason" then
                vKillerSoundMap[kName] = sOut
            end
        end
        if vKillerM1Anims.Jason and vKillerM1Anims.Slasher then
            for id in pairs(vKillerM1Anims.Jason) do vKillerM1Anims.Slasher[id] = true end
            for id in pairs(vKillerM1Anims.Slasher) do vKillerM1Anims.Jason[id] = true end
        end
        for id in pairs(vb.beheadAnims) do
            if vKillerM1Anims.Slasher then vKillerM1Anims.Slasher[id] = nil end
            if vKillerM1Anims.slasher then vKillerM1Anims.slasher[id] = nil end
            if vKillerM1Anims.Jason then vKillerM1Anims.Jason[id] = nil end
            if vKillerM1Anims.jason then vKillerM1Anims.jason[id] = nil end
        end
    end)
end

local function vGetValidTarget()
    local kf = getTeamFolder("Killers")
    if not kf then return nil, nil end
    local myRoot = vGetRoot()
    local bestHRP, bestHum, bestDist = nil, nil, math.huge
    for _, target in ipairs(vb.killers() or kf:GetChildren()) do
        if target:IsA("Model") then
            local kr = target:FindFirstChild("HumanoidRootPart")
            local kh = target:FindFirstChildOfClass("Humanoid")
            if kr and (not kh or kh.Health > 0) then
                if not myRoot then return kr, kh end
                local d = (kr.Position - myRoot.Position).Magnitude
                if d < bestDist then bestDist = d; bestHRP, bestHum = kr, kh end
            end
        end
    end
    return bestHRP, bestHum
end

local function vExtractSoundId(sound)
    if not sound then return nil end
    local sid = tostring(sound.SoundId)
    local num = sid:match("%d+")
    if num then return num end
    local hash = sid:match("[&%?]hash=([^&]+)")
    if hash then return "&hash=" .. hash end
    local path = sid:match("rbxasset://sounds/.+")
    if path then return path end
    return nil
end

local function vGetSoundWorldPart(sound)
    if not sound then return nil end
    if sound.Parent and sound.Parent:IsA("BasePart") then return sound.Parent end
    if sound.Parent and sound.Parent:IsA("Attachment") and sound.Parent.Parent and sound.Parent.Parent:IsA("BasePart") then
        return sound.Parent.Parent
    end
    return sound.Parent and sound.Parent:FindFirstChildWhichIsA("BasePart", true) or nil
end

local function vGetKillerFromPart(inst)
    if not inst then return nil end
    local model = inst:FindFirstAncestorOfClass("Model")
    if model and model:FindFirstChildOfClass("Humanoid") then
        local kf = getTeamFolder("Killers")
        if kf and model:IsDescendantOf(kf) then return model end
    end
    return nil
end

local function vIsPointInsidePart(part, point)
    if not part or not point then return false end
    local rel = part.CFrame:PointToObjectSpace(point)
    local half = part.Size * 0.5
    return math.abs(rel.X) <= half.X + 0.001 and math.abs(rel.Y) <= half.Y + 0.001 and math.abs(rel.Z) <= half.Z + 0.001
end

local function vCheckBlockReadyStrict()
    local myChar = lp.Character
    if myChar and (myChar:GetAttribute("Blocking") == true or myChar:GetAttribute("Stunned") == true) then
        return false
    end
    local c = vRefreshBlockUI()
    if c.mui and not c.ac then return false end
    local blk = c.blk
    if c.ac then
        if not blk or not blk.Parent then return false end
        if blk:IsA("GuiObject") and not blk.Visible then return false end
        if blk:GetAttribute("OnCooldown") == true then return false end
        local attrCd = tonumber(blk:GetAttribute("Cooldown"))
        if attrCd and attrCd > 0 then return false end
        local cdLbl = c.cdLbl
        if cdLbl and cdLbl.Parent and (cdLbl:IsA("TextLabel") or cdLbl:IsA("TextButton")) then
            local txt = cdLbl.Text
            if txt ~= "" then
                local clean = txt:gsub("%s+", "")
                if clean ~= "" then
                    local num = tonumber(clean:match("[%d%.]+"))
                    if num == nil or num > 0 then return false end
                end
            end
        end
        local chLbl = c.chLbl
        if chLbl and chLbl.Parent and (chLbl:IsA("TextLabel") or chLbl:IsA("TextButton")) and chLbl.Visible then
            local chNum = tonumber(tostring(chLbl.Text or ""):match("%-?[%d%.]+"))
            if chNum ~= nil and chNum <= 0 then return false end
        end
    end
    return true
end

local function vIsBlockReady()
    if vb.noHDTCooldown then return true end
    return vCheckBlockReadyStrict()
end

local function vNormalizeImageId(raw)
    local s = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" then return "" end
    if s:match("^rbxassetid://") or s:match("^rbxthumb://") or s:match("^https?://") then return s end
    local num = s:match("%d+")
    if num then return "rbxassetid://" .. num end
    return s
end

local function vShowCinematicText()
    if not vb.cinematicTextEnabled then return end
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return end
    if vb.cinematicGui then pcall(function() vb.cinematicGui:Destroy() end) end
    local sg = Instance.new("ScreenGui")
    sg.Name = "V1PR_CinematicText"
    sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder = 10000
    sg.Parent = pg

    local lbl = Instance.new("TextLabel")
    lbl.AnchorPoint = Vector2.new(0.5, 0.5)
    lbl.Size = UDim2.new(0.85, 0, 0, 105)
    lbl.Position = UDim2.fromScale(0.5, 0.39)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(vb.cinematicText or "PARRY!")
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextTransparency = 1
    lbl.TextSize = 68
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextScaled = true
    lbl.RichText = true
    lbl.Parent = sg

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(10, 6, 18)
    stroke.Thickness = 2.8
    stroke.Transparency = 1
    stroke.Parent = lbl

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(168, 85, 247)),
    })
    grad.Rotation = 15
    grad.Offset = Vector2.new(-0.5, 0)
    grad.Parent = lbl

    local sc = Instance.new("UIScale")
    sc.Scale = 0.35
    sc.Parent = lbl

    vb.cinematicGui = sg

    pcall(function()
        svc.TweenService:Create(lbl, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
        svc.TweenService:Create(stroke, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 0.1 }):Play()
        svc.TweenService:Create(sc, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.12 }):Play()
        svc.TweenService:Create(grad, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Offset = Vector2.new(0.5, 0) }):Play()
    end)

    task.delay(0.24, function()
        if vb.cinematicGui ~= sg then return end
        pcall(function()
            svc.TweenService:Create(sc, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
        end)
    end)

    task.delay(0.9, function()
        if vb.cinematicGui ~= sg then return end
        pcall(function()
            local tOut = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            svc.TweenService:Create(lbl, tOut, { TextTransparency = 1 }):Play()
            svc.TweenService:Create(stroke, tOut, { Transparency = 1 }):Play()
            svc.TweenService:Create(sc, tOut, { Scale = 1.18 }):Play()
        end)
    end)

    task.delay(1.52, function()
        if vb.cinematicGui == sg then
            pcall(function() sg:Destroy() end)
            vb.cinematicGui = nil
        end
    end)
end

local function vFlashParryImage()
    if not vb.parryImageEnabled then return end
    local assetId = vNormalizeImageId(vb.parryImageId)
    if assetId == "" then return end
    local now = tick()
    if (now - (vb.parryLastFlashAt or 0)) < 1.1 then return end
    vb.parryLastFlashAt = now

    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return end
    if vb.parryImageGui then pcall(function() vb.parryImageGui:Destroy() end) end

    local sg = Instance.new("ScreenGui")
    sg.Name = "V1PR_ParryImageFlash"
    sg.IgnoreGuiInset = true
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 10001
    sg.Parent = pg

    local img = Instance.new("ImageLabel")
    img.AnchorPoint = Vector2.new(0.5, 0.5)
    img.Position = UDim2.fromScale(0.5, 0.5)
    img.Size = UDim2.fromScale(0.36, 0.36)
    img.BackgroundTransparency = 1
    img.ScaleType = Enum.ScaleType.Fit
    img.Image = assetId
    img.ImageTransparency = 0.8
    img.Parent = sg
    Instance.new("UIAspectRatioConstraint", img).AspectRatio = 1

    local sc = Instance.new("UIScale")
    sc.Scale = 0.65
    sc.Parent = img

    vb.parryImageGui = sg

    pcall(function()
        svc.TweenService:Create(img, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 0 }):Play()
        svc.TweenService:Create(sc, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.06 }):Play()
    end)

    task.delay(0.22, function()
        if vb.parryImageGui ~= sg then return end
        pcall(function()
            svc.TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
        end)
    end)

    task.delay(0.34, function()
        if vb.parryImageGui ~= sg then return end
        pcall(function()
            svc.TweenService:Create(img, TweenInfo.new(1.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1 }):Play()
            svc.TweenService:Create(sc, TweenInfo.new(1.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.14 }):Play()
        end)
    end)

    task.delay(1.56, function()
        if vb.parryImageGui == sg then
            pcall(function() sg:Destroy() end)
            vb.parryImageGui = nil
        end
    end)
end

local function vUpdateStatsUI()
    local para = vb.stats and vb.stats.trackerPara
    if not para then return end
    local msg = string.format(
        "Worked: %d  |  Parries Landed: %d  |  Failed: %d\nLast: %s",
        vb.stats.blocksWorked or 0,
        vb.stats.parriesLanded or 0,
        vb.stats.failedBlocks or 0,
        tostring(vb.stats.lastResult or "Waiting...")
    )
    pcall(function() if para.SetDesc then para:SetDesc(msg) end end)
end

local function vStartParryKillWatch(killerModel, windowSec)
    if vIsLocalKiller() then return end
    if vb.parryWatchThread then pcall(task.cancel, vb.parryWatchThread); vb.parryWatchThread = nil end
    local targets = {}
    local kf = getTeamFolder("Killers")
    if killerModel and killerModel:IsA("Model") then
        local kh = killerModel:FindFirstChildOfClass("Humanoid")
        if kh and kh.Health > 0 then targets[killerModel] = { hum = kh, hp0 = kh.Health } end
    end
    if kf then
        for _, k in ipairs(kf:GetChildren()) do
            if k:IsA("Model") and k ~= lp.Character and not targets[k] then
                local kh = k:FindFirstChildOfClass("Humanoid")
                if kh and kh.Health > 0 then targets[k] = { hum = kh, hp0 = kh.Health } end
            end
        end
    end
    if not next(targets) then return end
    vb.parryWatchThread = task.spawn(function()
        local deadline = tick() + (windowSec or 2.2)
        while tick() < deadline and not vIsLocalKiller() do
            for _, info in pairs(targets) do
                if info.hum and info.hum.Parent then
                    local drop = info.hp0 - info.hum.Health
                    if drop >= 15 then
                        vb.stats.parriesLanded = (vb.stats.parriesLanded or 0) + 1
                        vb.stats.lastResult = string.format("PARRY LANDED (-%d Killer HP)", math.floor(drop + 0.5))
                        vUpdateStatsUI()
                        vFlashParryImage()
                        vb.parryWatchThread = nil
                        return
                    end
                    if info.hum.Health > info.hp0 then
                        info.hp0 = info.hum.Health
                    end
                end
            end
            task.wait(0.03)
        end
        vb.parryWatchThread = nil
    end)
end

local function vHasPunchConfirmStroke()
    local ok, res = pcall(function()
        local pg = lp:FindFirstChild("PlayerGui")
        local pUI = pg and pg:FindFirstChild("MainUI") and pg.MainUI:FindFirstChild("AbilityContainer") and pg.MainUI.AbilityContainer:FindFirstChild("Punch")
        local ab = pUI and pUI:FindFirstChild("AbilityName")
        return (ab and ab:FindFirstChildOfClass("UIStroke") ~= nil) or false
    end)
    return ok and res or false
end

local function vTrackBlockAttempt(killerModel)
    vb.lastBlockConfirmAt = tick()
    if vIsLocalKiller() then return end
    if vb.parryMonitorThread then pcall(task.cancel, vb.parryMonitorThread); vb.parryMonitorThread = nil end
    local myHum = vGetHumanoid()
    local myRoot = vGetRoot()
    local myHpBefore = myHum and myHum.Health or nil
    local kHRP = killerModel and killerModel:FindFirstChild("HumanoidRootPart")
    local wasParry = vIsParryMode()

    vStartParryKillWatch(killerModel, 2.4)

    vb.parryMonitorThread = task.spawn(function()
        local startedAt = tick()
        local deadline = startedAt + 0.95
        local blockConfirmed = false
        local failed = false
        while tick() < deadline and not vIsLocalKiller() do
            local curHum = vGetHumanoid()
            if myHpBefore and curHum and curHum.Health < (myHpBefore - 1.5) then
                failed = true
                vb.stats.failedBlocks = (vb.stats.failedBlocks or 0) + 1
                vb.stats.lastResult = string.format("Block Failed (-%d HP)", math.floor(myHpBefore - curHum.Health + 0.5))
                vUpdateStatsUI()
                if vb.parryWatchThread then pcall(task.cancel, vb.parryWatchThread); vb.parryWatchThread = nil end
                break
            end
            local nowParry = vIsParryMode()
            if not blockConfirmed and ((nowParry and not wasParry) or vHasPunchConfirmStroke()) then
                blockConfirmed = true
                vb.stats.blocksWorked = (vb.stats.blocksWorked or 0) + 1
                vb.stats.lastResult = "Block Worked (Parry Ready)"
                vUpdateStatsUI()
                vShowCinematicText()
            end
            wasParry = nowParry
            task.wait(0.03)
        end
        if not failed and not blockConfirmed and myHpBefore then
            local curHum = vGetHumanoid()
            if curHum and curHum.Health >= (myHpBefore - 1.5) then
                vb.stats.lastResult = "Block hit nothing (baited or out of reach)"
                vUpdateStatsUI()
            elseif curHum then
                vb.stats.failedBlocks = (vb.stats.failedBlocks or 0) + 1
                vb.stats.lastResult = string.format("Block Failed (-%d HP)", math.floor(myHpBefore - curHum.Health + 0.5))
                vUpdateStatsUI()
            end
        end
        vb.parryMonitorThread = nil
    end)
end

local function vTriggerFakeBlock()
    local ch = lp.Character or lp.CharacterAdded:Wait()
    local animId = "rbxassetid://72722244508749"
    if ch.Name == "Guest1337" and ch:GetAttribute("SkinNameDisplay") and ch:GetAttribute("SkinNameDisplay") ~= "" then
        local skinDisp = ch:GetAttribute("SkinNameDisplay")
        local gSkins = findPath(svc.RS, "Assets", "Skins", "Survivors", "Guest1337")
        if gSkins then
            for _, sk in ipairs(gSkins:GetChildren()) do
                local cfgMod = safeRequire(sk:FindFirstChild("Config"))
                if cfgMod and cfgMod.DisplayName == skinDisp and cfgMod.Animations and cfgMod.Animations.Block then
                    animId = cfgMod.Animations.Block
                    break
                end
            end
        end
    end
    local hum = ch:WaitForChild("Humanoid", 5)
    local anim = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 3))
    if not anim then return end
    local animObj = Instance.new("Animation")
    animObj.AnimationId = animId
    local track = anim:LoadAnimation(animObj)
    if track then track:Play() end
end

-- the game names every attack box after the attacker: workspace.Hitboxes.<PlayerName>Hitbox
function vb.hitboxName(killerModel)
    if not killerModel then return nil end
    local name = killerModel:GetAttribute("Username")
    if type(name) ~= "string" or name == "" then
        local plr = svc.Players:GetPlayerFromCharacter(killerModel)
        name = plr and plr.Name
    end
    return name and (name .. "Hitbox")
end

local function vFindKillerActiveHitbox(killerModel, killerHRP)
    local want = vb.hitboxName(killerModel)
    local shared = want and svc.WS:FindFirstChild("Hitboxes")
    if shared then
        -- one new part per server frame, old ones linger 0.36 s: the newest is the live one
        local list = shared:GetChildren()
        for i = #list, 1, -1 do
            if list[i].Name == want and list[i]:IsA("BasePart") then return list[i] end
        end
        return nil
    end
    local hbFolder = killerModel and killerModel:FindFirstChild("Hitboxes")
    if hbFolder then
        for _, c in ipairs(hbFolder:GetChildren()) do
            if c:IsA("BasePart") then return c end
        end
    end
    local ghb = svc.WS:FindFirstChild("Hitboxes")
    if ghb and killerHRP then
        local best, bestD = nil, 14
        for _, c in ipairs(ghb:GetChildren()) do
            if c:IsA("BasePart") then
                local d = (c.Position - killerHRP.Position).Magnitude
                if d <= bestD then bestD = d; best = c end
            end
        end
        if best then return best end
    end
    local ig = getIngame and getIngame() or nil
    local ihb = ig and ig:FindFirstChild("Hitboxes")
    if ihb and killerHRP then
        local best, bestD = nil, 14
        for _, c in ipairs(ihb:GetChildren()) do
            if c:IsA("BasePart") then
                local d = (c.Position - killerHRP.Position).Magnitude
                if d <= bestD then bestD = d; best = c end
            end
        end
        if best then return best end
    end
    return nil
end

local function vCheckSolidWall(myChar, kRoot, myRoot)
    local now = os.clock()
    local cache = vb.wallRayCache
    if (now - cache.at) >= 1.0 or cache.myChar ~= myChar then
        local excludes = { myChar }
        if svc.WS.CurrentCamera then excludes[#excludes + 1] = svc.WS.CurrentCamera end
        local kf = getTeamFolder("Killers")
        if kf then for _, m in ipairs(kf:GetChildren()) do excludes[#excludes + 1] = m end end
        for _, plr in ipairs(svc.Players:GetPlayers()) do
            if plr ~= lp and plr.Character then excludes[#excludes + 1] = plr.Character end
        end
        cache.at = now
        cache.myChar = myChar
        cache.list = excludes
        wallRayParams.FilterDescendantsInstances = excludes
    end
    local off = Vector3.new(0, 1.5, 0)
    local a = kRoot.Position + off
    local dir = (myRoot.Position + off) - a
    if dir.Magnitude < 0.1 then return false end
    local res = svc.WS:Raycast(a, dir, wallRayParams)
    return (res and res.Instance and res.Instance.CanCollide == true and res.Instance.Transparency < 0.8) or false
end

local function vIsWalledBetween(myChar, kRoot, myRoot)
    if not vb.wallCheckEnabled then return false end
    return vCheckSolidWall(myChar, kRoot, myRoot)
end

-- ===== Claude 8: HDT is a walk ===========================================================
-- It starts when your block animation plays, so it can never leave before the block is live.
-- One Stepped hook while it runs and nothing else: no noclip, no hitbox scans, no teleports.
-- The humanoid walks at the killer like a player holding W. If the game pins your walk (block
-- slow, stun) a BodyVelocity at the walk-speed slider carries the same path instead.
vb.hdt = nil
vb.hdtStopDist = 2.0

function vb.hdtStop()
    local h = vb.hdt
    if not h then return end
    vb.hdt = nil
    vb.activeDragStop = nil
    if h.conn then h.conn:Disconnect() end
    if h.bv then h.bv:Destroy() end
    if h.hum and h.hum.Parent then
        h.hum:Move(Vector3.zero, false)
        h.hum.WalkSpeed = h.ws
        h.hum.AutoRotate = h.turn ~= false
        if vb.origWS == h.speed then vb.origWS = h.ws end -- aim punch may have sampled the drag speed
    end
    if vb.hdtBeam then vb.hdtBeam.Parent = nil end
end

function vb.hdtNearest(origin, radius)
    local list = vb.killers()
    if not list then return nil end
    local best, bestD = nil, radius
    for i = 1, #list do
        local kr = list[i]:FindFirstChild("HumanoidRootPart")
        if kr then
            local d = (kr.Position - origin).Magnitude
            if d <= bestD then best, bestD = list[i], d end
        end
    end
    return best
end

function vb.hdtStart(killer, delayed) -- v22
    if vb.hdt or vIsLocalKiller() then return end
    local wait = vb.hdtDelay or 0
    if wait > 0 and not delayed then
        task.delay(wait, vb.hdtStart, killer, true)
        return
    end
    local char, hum, root = lp.Character, vGetHumanoid(), vGetRoot()
    if not (char and hum and root) or hum.Health <= 0 then return end
    local radius = vb.hitboxTriggerRadius
    if not (killer and killer.Parent) then killer = vb.hdtNearest(root.Position, radius) end
    local kRoot = killer and killer:FindFirstChild("HumanoidRootPart")
    if not kRoot then return end
    local kHum = killer:FindFirstChildOfClass("Humanoid")
    if kHum and kHum.Health <= 0 then return end
    local rp, kp = root.Position, kRoot.Position
    local dx, dz = kp.X - rp.X, kp.Z - rp.Z
    local dist0 = math.sqrt(dx * dx + dz * dz)
    local stopDist = vb.hdtStopDist
    if dist0 > radius + 2 or (dist0 <= stopDist and not vb.levelSakenActive[killer]) then return end
    if vCheckSolidWall(char, kRoot, root) then return end -- the start-up wall check

    local speed = vb.hdtSpeed
    local startedAt = os.clock()
    local endAt = startedAt + vb.hitboxDragDuration
    local h = { hum = hum, speed = speed, ws = hum.WalkSpeed, turn = hum.AutoRotate, startPos = rp, dir0 = Vector3.new(dx / dist0, 0, dz / dist0), nextCheck = startedAt + 0.15 }
    vb.hdt = h
    vb.activeDragStop = vb.hdtStop
    h.conn = svc.Run.Stepped:Connect(function()
        local now = os.clock()
        if vb.hdt ~= h or now >= endAt or not (root.Parent and kRoot.Parent and hum.Parent) or hum.Health <= 0 or (kHum and kHum.Health <= 0) then
            vb.hdtStop()
            return
        end
        local p, k = root.Position, kRoot.Position
        local ex, ez = k.X - p.X, k.Z - p.Z
        local dist = math.sqrt(ex * ex + ez * ez)
        local spd = speed
        local ent = vb.levelSakenActive[killer]
        local dir
        if ent and ent.hitAt then
            local tn = tick()
            if tn > ent.hitAt + 0.2 then vb.hdtStop() return end
        elseif dist <= stopDist then
            vb.hdtStop()
            return
        end
        -- run into his body: lead him by the time it takes to get there (his box wraps him, so inside him is inside it)
        local kv = kRoot.AssemblyLinearVelocity
        kv = Vector3.new(kv.X, 0, kv.Z)
        if kv.Magnitude > 60 then kv = Vector3.zero end
        local lead = math.min(dist / math.max(speed, 1) + getPingSeconds() * 0.5, 0.35)
        local tx, tz = ex + kv.X * lead, ez + kv.Z * lead
        local lm = math.sqrt(tx * tx + tz * tz)
        if lm < 0.6 then spd, dir = 0, Vector3.zero
        else dir = Vector3.new(tx / lm, 0, tz / lm) end
        -- eyes on him every physics step (the game's own turning is off until the walk ends)
        if dist > 0.3 then
            hum.AutoRotate = false
            root.CFrame = CFrame.lookAt(p, Vector3.new(k.X, p.Y, k.Z))
        end
        -- Block slows you; re-assert the drag speed every physics step so the slow never wins
        hum.WalkSpeed = spd
        hum:Move(dir, false)
        if not h.bv then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "V1PR_HDT"
            bv.MaxForce = Vector3.new(1e5, 0, 1e5)
            bv.Parent = root
            h.bv = bv
        end
        if now >= h.nextCheck then
            h.nextCheck = now + 0.15
            if char:GetAttribute("Stunned") == true or vCheckSolidWall(char, kRoot, root) then
                vb.hdtStop()
                return
            end
        end
        if h.bv then h.bv.Velocity = dir * spd end
        if vb.hitboxVisual then
            local b = vb.hdtBeam
            if not b then
                b = Instance.new("Part")
                b.Name = "V1PR_HDTBeam"
                b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false
                b.Material = Enum.Material.Neon
                b.Color = Color3.fromRGB(0, 200, 255)
                b.Transparency = 0.35
                vb.hdtBeam = b
            end
            if not b.Parent then b.Parent = svc.WS end
            b.Size = Vector3.new(0.25, 0.25, dist)
            b.CFrame = CFrame.lookAt(p, Vector3.new(k.X, p.Y, k.Z)) * CFrame.new(0, 0, -dist * 0.5)
        end
    end)
end

local function vTriggerAutoPunchAfterBlock(killerModel)
    if vIsLocalKiller() or not vb.autoPunchOn then return end
    task.spawn(function()
        local deadline = tick() + 1.35
        local fired = false
        task.wait(math.max(0.05, vb.autoPunchDelay))
        while vb.autoPunchOn and not vIsLocalKiller() and tick() < deadline do
            local myRoot = vGetRoot()
            if not myRoot then break end
            local kRoot = (killerModel and killerModel:FindFirstChild("HumanoidRootPart")) or vGetValidTarget()
            local cUI = vRefreshBlockUI()
            local abName = cUI.punchAbName
            local cdLbl = cUI.punchCdLbl
            local stroke = abName and abName.Parent and abName:FindFirstChildOfClass("UIStroke")
            local cdReady = (not cdLbl or not cdLbl.Parent) or (cdLbl.Text == "")
            local hasCharge = (stroke ~= nil) or vIsParryMode()
            if hasCharge and cdReady then
                if not kRoot or (kRoot.Position - myRoot.Position).Magnitude <= math.max(15, vb.detectionRange) then
                    if vb.aimPunchActive then
                        local nowP = tick()
                        vb.punchLastTriggerTime = nowP
                        vb.punchAimStartedAt = nowP
                        vb.punchAimEndAt = nowP + math.clamp(vb.aimPunchDuration or 0.7, 0.05, 2.0)
                        vb.punchAiming = true
                    end
                    vFireRemotePunch()
                    vStartParryKillWatch(killerModel, 1.35)
                    fired = true
                    break
                end
            end
            task.wait(0.03)
        end
        if not fired and vb.autoPunchOn and not vIsLocalKiller() and not (lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("MainUI")) then
            vFireRemotePunch()
            vStartParryKillWatch(killerModel, 1.35)
        end
    end)
end

local function vIsPointInPartPadded(part, point, pad)
    if not part or not part.Parent or not point then return false end
    local rel = part.CFrame:PointToObjectSpace(point)
    local half = part.Size * 0.5
    local p = pad or 0
    return math.abs(rel.X) <= (half.X + p) and math.abs(rel.Y) <= (half.Y + 1.5) and math.abs(rel.Z) <= (half.Z + p)
end

local function vIsInLevelSakenHitbox(killerModel, myRoot)
    if not (vb.levelSakenEnabled and vb.levelSakenSegmentsOn) or not myRoot then return false end
    local entry = killerModel and vb.levelSakenActive[killerModel] or nil
    if entry then
        local kHRP = killerModel:FindFirstChild("HumanoidRootPart")
        return kHRP ~= nil and vb.zoneThreat(entry, kHRP, myRoot)
    end
    for killer, ent in pairs(vb.levelSakenActive) do
        local kHRP = killer and killer.Parent and killer:FindFirstChild("HumanoidRootPart")
        if kHRP and vb.zoneThreat(ent, kHRP, myRoot) then return true end
    end
    return false
end

local function vWillFaceSoonOrFacing(kRoot, myRoot, state, distSq, looseFacing)
    if looseFacing then return true end
    if not vb.verifyFacingCheckOn and not vb.legacyFacingEnabled then return true end
    local look = kRoot.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z)
    local toMe = Vector3.new(myRoot.Position.X - kRoot.Position.X, 0, myRoot.Position.Z - kRoot.Position.Z)
    if toMe.Magnitude < 1e-4 or flatLook.Magnitude < 1e-4 then return true end
    local dot = flatLook.Unit:Dot(toMe.Unit)
    local angleDeg = vb.legacyFacingEnabled and vb.legacyVisionAngle or vb.visionAngle
    if vb.legacyFacingEnabled and distSq > (vb.legacyVisionRange * vb.legacyVisionRange) then return false end
    local cosHalf = math.cos(math.rad(angleDeg / 2))
    if distSq < 25 or dot >= cosHalf then return true end
    if vb.levelSakenEnabled and state then
        local angSpeed = math.abs(state.angVel or 0)
        if angSpeed >= 1.8 then
            local angleDiff = math.acos(math.clamp(dot, -1, 1)) - math.acos(math.clamp(cosHalf, -1, 1))
            if (angleDiff / angSpeed) <= 0.30 then return true end
        end
    end
    return false
end

local function vIsKillerBeheading(killerModel)
    if not killerModel or not killerModel.Parent then return false end
    local now = tick()
    if vb.beheadSuppressUntil[killerModel] and now < vb.beheadSuppressUntil[killerModel] then
        return true
    end
    local hum = killerModel:FindFirstChildOfClass("Humanoid")
    local anim = hum and hum:FindFirstChildOfClass("Animator")
    if anim then
        for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
            local a = tr.Animation
            if a then
                local id = tostring(a.AnimationId):match("%d+")
                local trName = tostring(a.Name or tr.Name):lower()
                if (id and vb.beheadAnims[id]) or trName:find("behead", 1, true) then
                    vb.beheadSuppressUntil[killerModel] = now + 0.85
                    return true
                end
            end
        end
    end
    return false
end

vb.windup = { Slasher = 0.20, c00lkidd = 0.10, Noli = 0.30, JohnDoe = 0.40, ["1x1x1x1"] = 0.25, Sixer = 0.30, Nosferatu = 0.30, Azure = 0.30, Stalker = 0.25 }

local function vAttemptBlock(killerModel, fromBD, forceZone)
    if vIsLocalKiller() then return end
    if not vb.autoBlockAudioOn then return end
    if vIsKillerBeheading(killerModel) then return end
    local bdStrict = (vb.levelSakenEnabled and vb.levelSakenSegmentsOn) == true
    if bdStrict and not fromBD then return end
    local t = tick()
    if t < vb.lastBlockTime + vb.blockCooldown then return end
    if not vIsBlockReady() then return end
    local myChar = lp.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot or not killerModel or killerModel == myChar then return end
    local killerHRP = killerModel:FindFirstChild("HumanoidRootPart")
    if not killerHRP then return end
    if vb.highElevationCheck and math.abs(killerHRP.Position.Y - myRoot.Position.Y) > (vb.elevationMaxDiff or 3.5) then
        return
    end

    local function runCheck()
        if vIsLocalKiller() then return end
        if not vb.autoBlockAudioOn then return end
        if not (myChar and myChar.Parent and myChar:FindFirstChild("HumanoidRootPart") and killerModel and killerModel.Parent) then return end
        if not vIsBlockReady() then return end
        if tick() < vb.lastBlockTime + vb.blockCooldown then return end

        local state = vb.killerState[killerModel]
        local predKillerPos = killerHRP.Position
        if vb.levelSakenEnabled and state and state.vel then
            local fLook = Vector3.new(killerHRP.CFrame.LookVector.X, 0, killerHRP.CFrame.LookVector.Z)
            fLook = fLook.Magnitude > 1e-4 and fLook.Unit or Vector3.new(0, 0, -1)
            local fwdVel = state.vel:Dot(fLook)
            local latVec = state.vel - fLook * fwdVel
            local fwdSec = vb.predForwardSec or 0.25
            local latSec = vb.predLateralSec or 0.18
            local fwdShift = fLook * math.clamp(fwdVel * fwdSec, -PRED_MAX_FORWARD, PRED_MAX_FORWARD)
            local latShift = latVec.Magnitude > 0.01 and (latVec.Unit * math.min(latVec.Magnitude * latSec, PRED_MAX_LATERAL)) or Vector3.zero
            predKillerPos = killerHRP.Position + fwdShift + latShift
        end

        local zoneTriggered = false
        local shouldBlock = false
        if bdStrict then
            if (forceZone or vIsInLevelSakenHitbox(killerModel, myRoot)) and not vIsWalledBetween(myChar, killerHRP, myRoot) then
                zoneTriggered = true
                shouldBlock = true
            end
        elseif vb.useBlockBox then
            if vb.reverseEnabled then
                if vb.blockBoxPart and (vIsPointInsidePart(vb.blockBoxPart, killerHRP.Position) or vIsPointInsidePart(vb.blockBoxPart, predKillerPos)) then
                    shouldBlock = true
                end
            elseif vb.blockBoxPart and vIsPointInsidePart(vb.blockBoxPart, myRoot.Position) then
                shouldBlock = true
            end
        elseif vb.sphereModeEnabled then
            local centerPart = vb.reverseEnabled and myRoot or killerHRP
            local targetPt = vb.reverseEnabled and killerHRP.Position or myRoot.Position
            local predPt = vb.reverseEnabled and predKillerPos or myRoot.Position
            local dist = (targetPt - centerPart.Position).Magnitude
            local predDist = vb.reverseEnabled and (predPt - centerPart.Position).Magnitude or (myRoot.Position - predKillerPos).Magnitude
            if dist <= vb.sphereSize or predDist <= vb.sphereSize then
                if vb.cutSphereEnabled then
                    local cLook = Vector3.new(centerPart.CFrame.LookVector.X, 0, centerPart.CFrame.LookVector.Z)
                    cLook = cLook.Magnitude > 1e-4 and cLook.Unit or Vector3.new(0, 0, -1)
                    local refCenter = (vb.reverseEnabled or dist <= vb.sphereSize) and centerPart.Position or predKillerPos
                    local delta = Vector3.new(targetPt.X - refCenter.X, 0, targetPt.Z - refCenter.Z)
                    if delta.Magnitude < 0.05 or delta.Unit:Dot(cLook) >= 0 then
                        shouldBlock = true
                    end
                else
                    shouldBlock = true
                end
            end
        else
            local dist = (killerHRP.Position - myRoot.Position).Magnitude
            local predDist = (predKillerPos - myRoot.Position).Magnitude
            local maxR = vb.hitboxDraggingOn and math.max(vb.detectionRange, vb.hitboxTriggerRadius) or vb.detectionRange
            if dist <= maxR or (vb.levelSakenEnabled and predDist <= maxR) then
                if not vb.levelSakenEnabled or not vIsWalledBetween(myChar, killerHRP, myRoot) then
                    shouldBlock = true
                end
            end
        end

        local distSq = (killerHRP.Position - myRoot.Position).Magnitude ^ 2
        local facingOk = true
        if not bdStrict and not vb.useBlockBox and not vb.sphereModeEnabled then
            facingOk = vWillFaceSoonOrFacing(killerHRP, myRoot, state, distSq, zoneTriggered)
        end

        if shouldBlock and facingOk then
            vb.pendingSwings[killerModel] = nil
            local nowBlk = tick()
            vFireRemoteBlock()
            vb.lastBlockTime = nowBlk
            if vb.hitboxDraggingOn then vb.hdtArmed, vb.hdtArmedAt = killerModel, nowBlk end -- HDT starts on the block animation
            vTrackBlockAttempt(killerModel)
            vTriggerAutoPunchAfterBlock(killerModel)
        end
    end

    runCheck()
end

local function vResolveKillerAnimSet(killerModel)
    if not killerModel then return nil end
    local direct = vKillerM1Anims[killerModel.Name] or vKillerM1Anims[killerModel.Name:lower()]
    if direct and next(direct) then return direct end
    local attr = killerModel:GetAttribute("CharacterName") or killerModel:GetAttribute("ActorDisplayName")
    if type(attr) == "string" then
        local clean = attr:gsub("%s+", "")
        return vKillerM1Anims[attr] or vKillerM1Anims[clean] or vKillerM1Anims[clean:lower()]
    end
    local key = vResolveKillerKey(killerModel)
    return (key and vKillerM1Anims[key]) or direct
end

local function vCleanupLevelSaken(killer)
    if killer then
        local ent = vb.levelSakenActive[killer]
        if ent and ent.parts then
            for _, p in ipairs(ent.parts) do pcall(function() p:Destroy() end) end
        end
        vb.levelSakenActive[killer] = nil
    else
        for k, ent in pairs(vb.levelSakenActive) do
            if ent.parts then
                for _, p in ipairs(ent.parts) do pcall(function() p:Destroy() end) end
            end
            vb.levelSakenActive[k] = nil
        end
        if vb.levelSakenFolder then pcall(function() vb.levelSakenFolder:Destroy() end); vb.levelSakenFolder = nil end
    end
end

local vKillerProfiles = {
    slasher = { windup = 0.20, linger = 0.25, reach = 7.5, width = 6.2, height = 6.2, segDepth = 4.8, fwdOffset = 1.6 },
    slasher_behead = { windup = 0.45, linger = 0.25, reach = 8.5, width = 7.8, height = 6.4, segDepth = 5.2, fwdOffset = 1.8 },
    slasher_enraged = { windup = 0.20, linger = 0.25, reach = 9.0, width = 6.8, height = 6.4, segDepth = 5.4, fwdOffset = 2.2 },
    c00lkidd = { windup = 0.10, linger = 0.30, reach = 5.0, width = 4.8, height = 6.0, segDepth = 4.4, fwdOffset = 1.1 },
    johndoe = { windup = 0.40, linger = 0.25, reach = 9.0, width = 6.4, height = 6.2, segDepth = 4.8, fwdOffset = 1.6 },
    ["1x1x1x1"] = { windup = 0.38, linger = 0.25, reach = 7.5, width = 6.2, height = 6.2, segDepth = 4.8, fwdOffset = 1.6 },
    noli = { windup = 0.35, linger = 0.25, reach = 8.0, width = 5.6, height = 6.2, segDepth = 5.0, fwdOffset = 2.1 },
    guest666 = { windup = 0.30, linger = 0.25, reach = 7.25, width = 7.4, height = 6.4, segDepth = 5.0, fwdOffset = 1.6 },
    nosferatu = { windup = 0.30, linger = 0.30, reach = 8.5, width = 6.0, height = 6.2, segDepth = 5.0, fwdOffset = 1.8 },
    stalker = { windup = 0.25, linger = 0.20, reach = 6.0, width = 4.5, height = 6.0, segDepth = 4.8, fwdOffset = 1.6 },
    default = { windup = 0.28, linger = 0.25, reach = 7.5, width = 5.8, height = 6.0, segDepth = 4.8, fwdOffset = 1.5 },
}

local function vGetKillerWindupProfile(killerModel, isWide, hintName)
    local raw = killerModel and killerModel.Name or ""
    local attr = killerModel and (killerModel:GetAttribute("CharacterName") or killerModel:GetAttribute("ActorDisplayName")) or nil
    local combined = (raw .. " " .. (type(attr) == "string" and attr or "")):lower():gsub("%s+", "")
    local hint = type(hintName) == "string" and hintName:lower() or ""
    local prof = vKillerProfiles.default
    if combined:find("slasher", 1, true) or combined:find("jason", 1, true) then
        if hint:find("behead", 1, true) or isWide == true then
            prof = vKillerProfiles.slasher_behead
        elseif hint:find("enrag", 1, true) or hint:find("raging", 1, true) then
            prof = vKillerProfiles.slasher_enraged
        else
            prof = vKillerProfiles.slasher
        end
    elseif combined:find("c00lkidd", 1, true) or combined:find("coolkidd", 1, true) then
        prof = vKillerProfiles.c00lkidd
    elseif combined:find("johndoe", 1, true) then
        prof = vKillerProfiles.johndoe
    elseif combined:find("1x1", 1, true) then
        prof = vKillerProfiles["1x1x1x1"]
    elseif combined:find("noli", 1, true) then
        prof = vKillerProfiles.noli
    elseif combined:find("guest666", 1, true) or combined:find("sixer", 1, true) then
        prof = vKillerProfiles.guest666
    elseif combined:find("nosferatu", 1, true) then
        prof = vKillerProfiles.nosferatu
    elseif combined:find("stalker", 1, true) then
        prof = vKillerProfiles.stalker
    end
    if isWide == true and prof.width < 7.2 then
        return {
            windup = prof.windup,
            linger = prof.linger,
            reach = math.max(prof.reach, 8.0),
            width = 7.4,
            height = prof.height,
            segDepth = prof.segDepth,
            fwdOffset = prof.fwdOffset,
        }
    end
    return prof
end

-- ONE box, glued rigidly to the killer (Forsaken builds its hitbox as HumanoidRootPart.CFrame * offset,
-- so the box turns and moves with the killer instead of being a chain of world-space segments).
-- Drawn only while "Show Segments" is on; detection never needs the part.
local function vSyncLevelSakenParts(ent, kHRP, now, count, sc, visOn)
    local p = ent.parts[1]
    local me = visOn and vGetRoot()
    if me and (ent.aimFrame ~= vb.frame or not ent.drawCF) then vb.zoneAim(ent, kHRP, me) end -- refresh the drawing from the live test, fired or not
    if not visOn or ent.real or not ent.drawCF or (ent.hitAt and tick() > ent.hitAt + vb.activeTime) then
        if p then p:Destroy(); ent.parts[1] = nil end
        return
    end
    if not p or not p.Parent then
        local folder = vb.levelSakenFolder
        if not folder or not folder.Parent then
            folder = Instance.new("Folder")
            folder.Name = "V1PR_LevelSakenZones"
            folder.Parent = svc.WS
            vb.levelSakenFolder = folder
        end
        p = Instance.new("Part")
        p.Name = "LevelSaken_HitboxSeg"
        p.Anchored = true
        p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
        p.Material = Enum.Material.SmoothPlastic
        p.Transparency = 0.7
        p.Parent = folder
        ent.parts[1] = p
    end
    p.Color = ent.triggeredBlock and ent.firedAt and Color3.fromRGB(255, 200, 0) or Color3.fromRGB(0, 175, 255)
    p.Size = ent.drawSize
    p.CFrame = ent.drawCF
end

-- ===== Claude 8: one glued box per swing ====================================================
-- The zone is a single box in the killer's flat frame (vSyncLevelSakenParts draws that same box).
-- The block leaves on the first cue the moment you are inside it. The threat test is pure math;
-- the wall raycast only runs once the test has said yes. Nothing is held, nothing is scored.
function vb.flatUnit(v)
    local f = Vector3.new(v.X, 0, v.Z)
    return f.Magnitude > 1e-4 and f.Unit or Vector3.new(0, 0, -1)
end

function vb.flatCF(kHRP)
    local p = kHRP.Position
    return CFrame.lookAt(p, p + vb.flatUnit(kHRP.CFrame.LookVector))
end

function vb.flat(v)
    return v and Vector3.new(v.X, 0, v.Z) or Vector3.zero
end

-- Forsaken's own hitbox (from its decoded source): box = HumanoidRootPart.CFrame * offset, then
-- box *= CFrame.new(localVelocity / (6.5 - 10 * clamp(attackerPing, 0, 0.3))).
-- zoneDims is the box in the killer's frame: the old segment chain's union (same size, scale, reach).
-- Seen with hitboxes on: the box wraps the killer (it starts behind his HRP), appears after the
-- windup and repeats from his live pose, so walking smears it and turning fans it.
vb.learned = {}       -- real box sizes per killer, measured off the game's own hitbox parts
vb.activeTime = 0.2   -- how long one swing keeps checking
vb.predictScale = 0.7 -- how much of his movement and turning is extrapolated
vb.closeRange = 5.5   -- studs: inside this, a swing that is not backing away is blocked
vb.smartHold = true   -- decide on the last safe frame, over the whole hit window
vb.holdExtra = 0.04   -- seconds of safety kept before the last safe frame
vb.segStep = 0.05     -- one drawn segment every this often
vb.segLinger = 0.35

function vb.zoneDims(ent)
    local real = vb.learned[vResolveKillerKey(ent.killer) or ""]
    local w, h, z0, z1
    if real then
        w, h, z0, z1 = real.w, real.h, real.z0, real.z1
    else
        local prof = ent.profile or vKillerProfiles.default
        local sc = vb.levelSakenScale or 1.0
        w, h = prof.width * sc, prof.height * sc
        z0 = math.min(prof.fwdOffset - prof.segDepth * sc * 0.5, -1.5)
        z1 = prof.reach
    end
    return Vector3.new(w, h, z1 - z0), CFrame.new(0, 0, -(z0 + z1) * 0.5), z1
end

-- size is exact on any swing; the forward offset is only trusted while he stands (no velocity lead)
function vb.learnBox(ent, kHRP, part)
    local key = vResolveKillerKey(ent.killer)
    if not key then return end
    local size = part.Size
    if size.X < 3 or size.X > 14 or size.Y < 3 or size.Y > 14 or size.Z < 3 or size.Z > 16 then return end
    local old = vb.learned[key]
    local still = vb.flat(kHRP.AssemblyLinearVelocity).Magnitude <= 3
    local z0, z1
    if still then
        local cf = vb.flatCF(kHRP)
        if vb.flatUnit(part.CFrame.LookVector):Dot(cf.LookVector) < 0.95 then return end
        local r = cf:PointToObjectSpace(part.Position)
        z0, z1 = -r.Z - size.Z * 0.5, -r.Z + size.Z * 0.5
        if math.abs(r.X) > 2 or z0 < -6 or z0 > 1 or z1 < 3 or z1 > 12 then return end
    else
        if old and old.exact then return end
        local prof = ent.profile or vKillerProfiles.default
        z0 = math.min(prof.fwdOffset - prof.segDepth * 0.5, -1.5)
        z1 = z0 + size.Z
    end
    vb.learned[key] = { w = size.X, h = size.Y, z0 = z0, z1 = z1, exact = still }
end

-- the first real box of a swing marks his true windup, as your device sees it
function vb.learnWindup(ent, now)
    if ent.timed or not vb.hitboxName(ent.killer) then return end
    ent.timed = true
    local key = vResolveKillerKey(ent.killer)
    local seen = now - ent.startAt + (ent.age or 0)
    if not key or not vb.windup[key] or seen < 0.05 or seen > 0.6 then return end
    vb.windup[key] = vb.windup[key] * 0.5 + seen * 0.5
end

-- how the killer is moving RIGHT NOW (last ~0.05 s of this swing), so a backstep or turn-away shows at once
function vb.motion(ent, pos, look, now)
    local smp = ent.samples
    for i = 1, #smp do
        local a = smp[i]
        local span = now - a.at
        if span <= 0.055 then -- short window: a backstep has to register within a few frames
            if span < 0.02 then break end
            local ang = math.acos(math.clamp(a.look:Dot(look), -1, 1))
            return vb.flat(pos - a.pos) / span, (a.look:Cross(look).Y >= 0 and ang or -ang) / span
        end
    end
    local st = vb.killerState[ent.killer] -- swing just started: use what he was doing before it
    return vb.flat(st and st.vel), 0
end

-- Anti-bait: the killer's own box, at the pose he will have WHEN THE HIT LANDS, has to contain you.
-- Slashing and then backing off or turning away leaves that box empty, so no Block.
function vb.zoneThreat(ent, kHRP, myRoot)
    local size, rel, reach = vb.zoneDims(ent)
    -- no confident long shots: past his box plus one short lunge it is not a Block yet
    if vb.flat(myRoot.Position - kHRP.Position).Magnitude > reach + 5 then return false end
    local now = tick()
    local look0 = vb.flatUnit(kHRP.CFrame.LookVector)
    local kv, rate = vb.motion(ent, kHRP.Position, look0, now)
    if kv.Magnitude > 95 then kv = Vector3.zero end
    -- a one-frame snap turn is finished, not a spin: never extrapolate it
    if not vb.antiSpinEnabled or math.abs(rate) > 30 then rate = 0 end
    local trust = vb.predictScale
    kv, rate = kv * trust, rate * trust
    local mv = vb.flat(myRoot.AssemblyLinearVelocity)
    if mv.Magnitude > 65 then mv = Vector3.zero end
    mv = mv * trust

    local ping = getPingSeconds()
    local pad = vb.levelSakenPad or 1.2
    local lead = math.clamp(ping + 0.05, 0.06, 0.2)
    -- time from now until the hit, as the server will see it
    local toHit = math.max(0, (ent.hitAt or now) - now)
    local t0, t1 = math.max(0, toHit - 0.03), toHit + ping + 0.08 -- the hit window as the server sees it
    -- never forecast past the last moment this swing can still spawn a box
    if ent.hitAt then t1 = math.max(t0, math.min(t1, ent.hitAt + vb.activeTime - now)) end
    local th0, th1 = math.clamp(rate * t0, -1.2, 1.2), math.clamp(rate * t1, -1.2, 1.2)
    local steps = math.max(1, math.ceil(math.abs(th1 - th0) / 0.35))
    local cur = myRoot.Position
    local pts = { cur, cur + mv * math.min(lead, 0.14), cur - mv * ping * 0.5 } -- you now, you next, you as the server sees you
    local pingOffset = 6.5 - 10 * math.clamp(ping, 0.02, 0.3)
    local half = size * 0.5
    for i = 0, steps do
        local f = i / steps
        local th = th0 + (th1 - th0) * f
        local c, sn = math.cos(th), math.sin(th)
        local look = Vector3.new(look0.X * c + look0.Z * sn, 0, -look0.X * sn + look0.Z * c)
        local move = kv * (t0 + (t1 - t0) * f)
        -- he collides with you: a lunge can bring him to you, never through you
        local toMe = vb.flat(myRoot.Position - kHRP.Position)
        if toMe.Magnitude > 0.1 then
            local u = toMe.Unit
            local over = move:Dot(u) - math.max(0, toMe.Magnitude - 2)
            if over > 0 then move = move - u * over end
        end
        local pos = kHRP.Position + move
        local base = CFrame.lookAt(pos, pos + look)
        local shift = base:VectorToObjectSpace(kv) / pingOffset
        for k = 0, 1 do -- as built, and with Forsaken's velocity shift
            local box = base * rel * CFrame.new(shift * k)
            for j = 1, #pts do
                local r = box:PointToObjectSpace(pts[j])
                if math.abs(r.X) <= half.X + pad and math.abs(r.Y) <= half.Y + 1.5 and math.abs(r.Z) <= half.Z + pad then
                    return true
                end
            end
        end
    end
    return false
end

-- Where you both are when the hit comes out. Judged as late as is still safe, so a feint or a
-- turn-away has had time to show itself before the Block is spent.
function vb.zoneAim(ent, kHRP, myRoot)
    ent.aimFrame = vb.frame
    local size, _, reach = vb.zoneDims(ent)
    local now = tick()
    local look = vb.flatUnit(kHRP.CFrame.LookVector)
    local kv, rate = vb.motion(ent, kHRP.Position, look, now)
    if kv.Magnitude > 95 then kv = Vector3.zero end
    if not vb.antiSpinEnabled or math.abs(rate) > 30 then rate = 0 end
    local trust = vb.predictScale
    kv, rate = kv * trust, rate * trust
    local mv = vb.flat(myRoot.AssemblyLinearVelocity)
    if mv.Magnitude > 65 then mv = Vector3.zero end
    mv = mv * trust
    local t = math.max(0, (ent.hitAt or now) - now) + getPingSeconds()
    local th = math.clamp(rate * t, -1.2, 1.2)
    local c, sn = math.cos(th), math.sin(th)
    local aim = Vector3.new(look.X * c + look.Z * sn, 0, -look.X * sn + look.Z * c)
    local to = vb.flat(myRoot.Position - kHRP.Position)
    local move = kv * t
    if to.Magnitude > 0.1 then -- he collides with you, never passes through
        local u = to.Unit
        local over = move:Dot(u) - math.max(0, to.Magnitude - 2)
        if over > 0 then move = move - u * over end
    end
    local rel = to + mv * (t * 1.0) - move
    local f = rel:Dot(aim)
    local side = math.abs(rel.X * aim.Z - rel.Z * aim.X)
    local m = 1.8 + (vb.levelSakenPad or 1.0) - 1.0
    local back = math.max(1.5, size.Z - reach)
    local z0, z1, half = -back - m, reach + m + math.max(0, kv:Dot(aim)) / 6, size.X * 0.5 + m
    if vb.showLevelSakenSegments then
        -- exactly what was just tested, at the pose it was tested at (you are inside it = Block)
        local at = kHRP.Position + move - mv * (t * 1.0)
        ent.drawSize = Vector3.new(half * 2, size.Y, z1 - z0)
        ent.drawCF = CFrame.lookAt(at, at + aim) * CFrame.new(0, 0, -(z0 + z1) * 0.5)
    end
    return f >= z0 and f <= z1 and side <= half
end

-- On-screen truth per swing: when it was seen, when Block left, when the game took it, when you got hurt.
vb.timingOn = false
function vb.say(text)
    if not vb.timingOn then return end
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return end
    local l = vb.timingLabel
    if not l or not l.Parent or not l.Parent.Parent then
        local g = Instance.new("ScreenGui")
        g.Name = "V1PR_Timing"; g.ResetOnSpawn = false; g.DisplayOrder = 9999; g.Parent = pg
        l = Instance.new("TextLabel")
        l.Size = UDim2.new(0, 420, 0, 46); l.Position = UDim2.new(0.5, -210, 0.16, 0)
        l.BackgroundTransparency = 0.35; l.BackgroundColor3 = Color3.new(0, 0, 0)
        l.TextColor3 = Color3.new(1, 1, 1); l.TextSize = 13; l.Font = Enum.Font.Code; l.TextWrapped = true
        l.Parent = g
        vb.timingLabel = l
    end
    l.Text = text
end

function vb.track(ent)
    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    local hp = hum and hum.Health
    local src, late = "?", 0
    pcall(function() src = ent.cue:IsA("Sound") and "SOUND" or "ANIM"; late = ent.cue.TimePosition or 0 end)
    local what = "?"
    pcall(function()
        local asset = ent.cue:IsA("Sound") and ent.cue or ent.cue.Animation
        what = asset.Name .. " " .. tostring(asset.SoundId or asset.AnimationId):match("%d+")
    end)
    local head = string.format("%s %s [%s] seen %dms in", ent.killer.Name, src, what, math.floor(late * 1000 + 0.5))
    local conn, sentTaken, hurtAt, shown
    local t0 = ent.startAt
    local function ms(t) return math.floor((t - t0) * 1000 + 0.5) end
    conn = svc.Run.Heartbeat:Connect(function()
        local now = tick()
        if ent.firedAt and not sentTaken and not vIsBlockReady() then sentTaken = now end
        if hum and hp and not hurtAt and hum.Health < hp - 0.5 then hurtAt = now end
        local key = tostring(ent.firedAt) .. tostring(sentTaken) .. tostring(hurtAt) .. tostring(ent.why)
        if key ~= shown then
            shown = key
            local mid = ent.firedAt and ("sent +" .. ms(ent.firedAt)) or ("NOT sent: " .. (ent.why or "not in box"))
            local tail = (sentTaken and (" | game took it +" .. ms(sentTaken)) or "") .. (hurtAt and (" | HURT +" .. ms(hurtAt)) or "")
            vb.say(head .. "\n" .. mid .. tail)
        end
        if now - t0 > 1.2 then conn:Disconnect() end
    end)
end

function vb.zoneFire(ent, killer, now)
    local before = vb.lastBlockTime
    ent.triggeredBlock = true
    vAttemptBlock(killer, true, true)
    if vb.lastBlockTime == before then
        ent.triggeredBlock = false -- gated (cooldown / not ready): try again next frame
        return false
    end
    ent.firedAt = now
    return true
end

function vb.inBoxNow(ent, kHRP, myRoot, now)
    local size, _, reach = vb.zoneDims(ent)
    local look = vb.flatUnit(kHRP.CFrame.LookVector)
    local to = vb.flat(myRoot.Position - kHRP.Position)
    local f = to:Dot(look)
    local side = math.abs(to.X * look.Z - to.Z * look.X)
    local back = math.max(1.5, size.Z - reach)
    if f < -back - 0.8 or f > reach + 0.8 or side > size.X * 0.5 + 0.8 then return false end
    local kv, rate = vb.motion(ent, kHRP.Position, look, now)
    if to.Magnitude > 0.1 and kv:Dot(to.Unit) < -8 then return false end
    return math.abs(rate) < 6 or math.abs(rate) > 30
end

-- called on swing start and every frame while the swing entity is alive
-- Smart Hold: the Block lasts a full second in game, so sending it early buys nothing. It leaves on the
-- LAST SAFE FRAME instead (next frame would be too late), judged over the whole hit window (vb.zoneThreat),
-- so a swing that gets baited off, backed away from or turned away shows itself first. Past that frame
-- every tick still tests, and anything inside the box fires at once.
function vb.zoneStep(ent, killer, kHRP, myChar, myRoot, now)
    if ent.skip or ent.triggeredBlock or not (vb.autoBlockAudioOn and vb.levelSakenAutoBlock) then return end
    local nowT = tick()
    if nowT < vb.lastBlockTime + vb.blockCooldown then return end
    if not vIsBlockReady() then ent.why = "Block on cooldown" return end
    local late = vb.smartHold and 0.10 or 0.06
    if ent.hitAt and nowT > ent.hitAt + late then return end -- past saving: keep the Block for the next one
    local toMe = vb.flat(myRoot.Position - kHRP.Position)
    local near = toMe.Magnitude <= vb.closeRange
    local go
    if vb.smartHold then
        local dt = math.clamp(vb.frameDt or 0.0167, 0.008, 0.05)
        local hitIn = ent.hitAt and (ent.hitAt - nowT) or 0
        local deadline = dt + getPingSeconds() * 0.5 + vb.holdExtra -- time the Block needs to land
        if hitIn > deadline + dt then
            ent.why = "holding for the last safe frame"
            return
        end
        if near and toMe.Magnitude > 0.1 then -- point blank still needs him not to be leaving
            local look = vb.flatUnit(kHRP.CFrame.LookVector)
            local kv = vb.motion(ent, kHRP.Position, look, nowT)
            if kv:Dot(toMe.Unit) < -6 then near = false end
        end
        go = near or vb.zoneThreat(ent, kHRP, myRoot) or vb.inBoxNow(ent, kHRP, myRoot, nowT) or vb.zoneAim(ent, kHRP, myRoot)
    else
        near = toMe.Magnitude <= 7
        go = near or vb.inBoxNow(ent, kHRP, myRoot, nowT) or vb.zoneAim(ent, kHRP, myRoot)
    end
    if not go then ent.why = nil return end
    if vIsWalledBetween(myChar, kHRP, myRoot) then ent.why = "wall check" return end
    if not vb.zoneFire(ent, killer, now) then
        ent.why = (vb.highElevationCheck and math.abs(kHRP.Position.Y - myRoot.Position.Y) > (vb.elevationMaxDiff or 3.5)) and "elevation check" or "gated"
    end
end

-- the real hitbox is on the field (a dragged one included): block if it reaches you
function vb.zoneReal(ent, killer, realHB, myChar, myRoot, now)
    if not vb.realBoxOverride or ent.skip or ent.triggeredBlock or not (vb.autoBlockAudioOn and vb.levelSakenAutoBlock) then return end
    local kHRP = killer:FindFirstChild("HumanoidRootPart")
    if not kHRP or vIsWalledBetween(myChar, kHRP, myRoot) then return end
    local myVel = vb.flat(myRoot.AssemblyLinearVelocity)
    if myVel.Magnitude > 65 then myVel = Vector3.zero end
    local half = realHB.Size * 0.5
    local padXZ = math.max(0.5, (vb.levelSakenPad or 1.2) - 0.2)
    local function inside(pt)
        local r = realHB.CFrame:PointToObjectSpace(pt)
        return math.abs(r.X) <= half.X + padXZ and math.abs(r.Y) <= half.Y + 2.5 and math.abs(r.Z) <= half.Z + padXZ
    end
    -- you now, and you as the server still sees you (ping/2 behind)
    local hit = inside(myRoot.Position) or inside(myRoot.Position - myVel * getPingSeconds() * 0.5)
    if hit and vIsBlockReady() and tick() >= vb.lastBlockTime + vb.blockCooldown then
        vb.zoneFire(ent, killer, now)
    end
end

local function vTriggerLevelSakenWindup(killerModel, isWide, hintName, cue)
    if vIsLocalKiller() or not (vb.levelSakenEnabled and vb.levelSakenSegmentsOn) or not killerModel or killerModel == lp.Character then
        return
    end
    if (type(hintName) == "string" and hintName:lower():find("behead", 1, true)) or vIsKillerBeheading(killerModel) then
        vCleanupLevelSaken(killerModel)
        return
    end
    local kHRP = killerModel:FindFirstChild("HumanoidRootPart")
    if not kHRP then return end
    local now = tick()
    local existing = vb.levelSakenActive[killerModel]
    local prof = vGetKillerWindupProfile(killerModel, isWide, hintName)
    local dur = 0.2 -- the windup preview lasts 0.2 s for every killer
    local age = 0
    if cue then pcall(function() age = math.clamp(cue.TimePosition or 0, 0, 0.12) end) end
    local kKey = vResolveKillerKey(killerModel)
    local hitIn = math.max(0, (vb.windup[kKey or ""] or prof.windup) - age)
    if existing and (now - existing.startAt) < 0.35 then -- sound + anim of the same swing
        existing.cue = existing.cue or cue
        if (isWide == true or prof.width > (existing.profile and existing.profile.width or 0) + 0.5) and not existing.isWide then
            existing.profile = prof
            existing.isWide = true
        end
        return
    end
    local preHB = vFindKillerActiveHitbox(killerModel, kHRP)
    vCleanupLevelSaken(killerModel)
    local look = Vector3.new(kHRP.CFrame.LookVector.X, 0, kHRP.CFrame.LookVector.Z)
    look = look.Magnitude > 1e-4 and look.Unit or Vector3.new(0, 0, -1)
    local ent = {
        killer = killerModel,
        startAt = now,
        visEnd = now + dur,
        hitAt = now + hitIn,
        endAt = now + hitIn + vb.activeTime, -- never Block after the swing is over
        isWide = (isWide == true) or prof.width >= 7.2,
        profile = prof,
        preExistingHB = preHB,
        age = age,
        triggeredBlock = false,
        cue = cue,
        samples = { { pos = kHRP.Position, look = look, at = now } },
        lastSampleAt = now,
        parts = {},
    }
    if kKey == "Stalker" and vb.stalkerThird then
        local combo = vb.stalkerCombo[killerModel]
        if not combo or now - combo.at > 1.4 then combo = { n = 0 } vb.stalkerCombo[killerModel] = combo end
        combo.n, combo.at = combo.n + 1, now
        ent.skip = combo.n < 3
        if combo.n >= 3 then combo.n = 0 end
    end
    vb.levelSakenActive[killerModel] = ent
    if vb.timingOn then vb.track(ent) end
    local count = math.clamp(math.floor(vb.levelSakenSegCount or 4), 2, 12)
    local sc = vb.levelSakenScale or 1.0
    local visOn = (vb.showLevelSakenSegments == true)
    vSyncLevelSakenParts(ent, kHRP, now, count, sc, visOn)
    local myChar = lp.Character
    local myRoot = vGetRoot()
    if myRoot then
        vb.zoneStep(ent, killerModel, kHRP, myChar, myRoot, now)
    end
end

function vb.hookSharedBoxes()
    local shared = svc.WS:FindFirstChild("Hitboxes")
    if not shared or shared == vb.hookedBoxFolder then return end
    vb.hookedBoxFolder = shared
    shared.ChildAdded:Connect(function(part)
        for killer in pairs(vb.levelSakenActive) do
            if part.Name == vb.hitboxName(killer) and part:IsA("BasePart") then vb.boxArrived(killer, part) end
        end
    end)
end

local function vUpdateLevelSakenSegments(now)
    vb.hookSharedBoxes() -- cheap: one lookup, connects once
    local myChar = lp.Character
    local myRoot = vGetRoot()
    if not (vb.levelSakenEnabled and vb.levelSakenSegmentsOn) or vIsLocalKiller() or not myRoot then
        if vb.levelSakenFolder or next(vb.levelSakenActive) then vCleanupLevelSaken() end
        return
    end

    local count = math.clamp(math.floor(vb.levelSakenSegCount or 4), 2, 12)
    local sc = vb.levelSakenScale or 1.0
    local visOn = (vb.showLevelSakenSegments == true)

    for killer, ent in pairs(vb.levelSakenActive) do
        local kHRP = killer and killer.Parent and killer:FindFirstChild("HumanoidRootPart")
        if not kHRP then
            vCleanupLevelSaken(killer)
        else
            local realHB = vFindKillerActiveHitbox(killer, kHRP)
            local newRealHB = realHB and realHB ~= ent.preExistingHB
            local look = Vector3.new(kHRP.CFrame.LookVector.X, 0, kHRP.CFrame.LookVector.Z)
            look = look.Magnitude > 1e-4 and look.Unit or Vector3.new(0, 0, -1)

            if (now - (ent.lastSampleAt or 0)) >= 0.016 then
                ent.lastSampleAt = now
                ent.samples[#ent.samples + 1] = { pos = kHRP.Position, look = look, at = now }
                local maxSamples = math.max(count, 12)
                while #ent.samples > maxSamples do table.remove(ent.samples, 1) end
            end

            if newRealHB then vb.learnWindup(ent, now); vb.learnBox(ent, kHRP, realHB) end
            if newRealHB then vb.zoneReal(ent, killer, realHB, myChar, myRoot, now) end
            vb.zoneStep(ent, killer, kHRP, myChar, myRoot, now) -- keep watching through the whole hit window
            vSyncLevelSakenParts(ent, kHRP, now, count, sc, visOn) -- draw after testing: reuses its result

            if now >= ent.endAt then
                vCleanupLevelSaken(killer)
            end
        end
    end
end

local function vIsValidKillerSound(killerModel, id)
    if not id then return false end
    local kKey = vResolveKillerKey(killerModel)
    if kKey then
        local scoped = vKillerSoundMap[kKey]
        if scoped then return scoped[id] == true end
    end
    return vTriggerSounds[id] == true
end

local function vAttemptBlockForSound(sound, preId, boundKiller)
    if vIsLocalKiller() then return end
    local wantSegs = vb.levelSakenEnabled and vb.levelSakenSegmentsOn
    if not vb.autoBlockAudioOn and not wantSegs then return end
    if not sound or not sound.Parent or not sound.IsPlaying then return end
    if sound.TimePosition > 0.18 then return end
    if sound.TimeLength >= 0.5 and (sound.TimePosition / sound.TimeLength) > 0.45 then return end
    local killerModel = boundKiller
    if not killerModel or not killerModel.Parent then return end
    if killerModel == lp.Character then return end
    if tostring(sound.Name):lower():find("behead", 1, true) or vIsKillerBeheading(killerModel) then
        vCleanupLevelSaken(killerModel)
        return
    end
    local id = preId or vExtractSoundId(sound)
    if not vIsValidKillerSound(killerModel, id) then return end
    local t = tick()
    if vb.soundBlockedUntil[sound] and t < vb.soundBlockedUntil[sound] then return end
    local myRoot = vGetRoot()
    if not myRoot then return end
    local hrp = killerModel:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    vb.soundBlockedUntil[sound] = t + vb.soundBlockDuration
    if wantSegs then
        vTriggerLevelSakenWindup(killerModel, false, sound.Name, sound)
        return
    end
    if not vb.autoBlockAudioOn then return end
    if t < vb.lastBlockTime + vb.blockCooldown then return end
    vAttemptBlock(killerModel, false)
end

vb.stalkerCombo = setmetatable({}, { __mode = "k" })
vb.mutedIds = {}
vb.beat = setmetatable({}, { __mode = "k" }) -- [killer] = { [id] = recent play times }

-- footsteps repeat on a rhythm; no M1 can play the same sound 4 times in 2 seconds
function vb.isStep(killer, id, name)
    if vb.mutedIds[id] then return true end
    local low = tostring(name or ""):lower()
    if low:find("step", 1, true) or low:find("walk", 1, true) or low:find("run", 1, true) then return true end
    local mine = vb.beat[killer]
    if not mine then mine = {} vb.beat[killer] = mine end
    local times, now = mine[id] or {}, tick()
    mine[id] = times
    if times[#times] and now - times[#times] < 0.2 then return false end -- same play, two signals
    times[#times + 1] = now
    while times[1] and now - times[1] > 2 do table.remove(times, 1) end
    if #times >= 4 then
        vb.mutedIds[id] = true
        return true
    end
    return false
end

local function vHookSound(sound, killerModel)
    if not sound or not sound:IsA("Sound") or vb.soundHooks[sound] then return end
    if not killerModel or not killerModel:IsA("Model") or killerModel == lp.Character then return end
    local kKey = vResolveKillerKey(killerModel)
    local scopedMap = kKey and vKillerSoundMap[kKey] or nil
    local function handle()
        if vIsLocalKiller() or not sound.IsPlaying then return end
        if not vb.autoBlockAudioOn and not (vb.levelSakenEnabled and vb.levelSakenSegmentsOn) then return end
        if sound.TimePosition > 0.18 then return end
        local id = vExtractSoundId(sound)
        if not id then return end
        if vb.isStep(killerModel, id, sound.Name) then return end
        if scopedMap then
            if not scopedMap[id] then return end
        elseif not vTriggerSounds[id] then
            return
        end
        local now = tick()
        if vb.soundBlockedUntil[sound] and now < vb.soundBlockedUntil[sound] then return end
        vAttemptBlockForSound(sound, id, killerModel)
    end
    local c1 = sound.Played:Connect(handle)
    local c2 = sound:GetPropertyChangedSignal("IsPlaying"):Connect(handle)
    local c3 = sound.Destroying:Connect(function()
        pcall(function() c1:Disconnect(); c2:Disconnect(); c3:Disconnect() end)
        vb.soundHooks[sound] = nil
        vb.soundBlockedUntil[sound] = nil
    end)
    vb.soundHooks[sound] = { c1, c2, c3 }
    if sound.IsPlaying then handle() end
end

-- a real attack box just appeared: the guess is deleted on the spot and the real one is shown
function vb.boxArrived(killer, part)
    local ent = vb.levelSakenActive[killer]
    if ent then
        ent.real = true
        if ent.parts[1] then ent.parts[1]:Destroy(); ent.parts[1] = nil end
    end
    if vb.showLevelSakenSegments and part.Name == vb.hitboxName(killer) then part.Transparency = 0.6 end
end

local function vHookKillerModel(killerModel)
    if not killerModel or not killerModel:IsA("Model") or killerModel == lp.Character then return end
    if vb.killerModelConns[killerModel] then return end
    local conns = {}
    vb.killerModelConns[killerModel] = conns
    for _, d in ipairs(killerModel:GetDescendants()) do
        if d:IsA("Sound") then vHookSound(d, killerModel) end
    end
    conns[#conns + 1] = killerModel.DescendantAdded:Connect(function(d)
        if d:IsA("Sound") then vHookSound(d, killerModel) end
        if d:IsA("BasePart") and d.Name ~= "QueryHitbox" then
            local owner = d.Parent and d.Parent ~= killerModel and d.Parent.Name or ""
            if d.Name:find("Hitbox", 1, true) or owner:find("Hitbox", 1, true) then vb.boxArrived(killerModel, d) end
        end
    end)
    conns[#conns + 1] = killerModel.Destroying:Connect(function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        vb.killerModelConns[killerModel] = nil
        vb.killerAnimState[killerModel] = nil
        vb.killerState[killerModel] = nil
        vb.pendingSwings[killerModel] = nil
        vCleanupLevelSaken(killerModel)
    end)
end

local function vSetupSoundHooks()
    local kf = getTeamFolder("Killers")
    if not kf or kf == vb.hookedKillersFolder then return end
    vb.hookedKillersFolder = kf
    for _, k in ipairs(kf:GetChildren()) do
        vHookKillerModel(k)
    end
    kf.ChildAdded:Connect(function(k)
        task.defer(vHookKillerModel, k)
    end)
    kf.ChildRemoved:Connect(function(k)
        local conns = vb.killerModelConns[k]
        if conns then
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            vb.killerModelConns[k] = nil
        end
        vb.killerAnimState[k] = nil
        vb.killerState[k] = nil
        vb.pendingSwings[k] = nil
        vCleanupLevelSaken(k)
    end)
end

local function vPollKillerM1Anims(killer, now)
    if vIsLocalKiller() or killer == lp.Character then return end
    if not vb.levelSakenEnabled or not vb.m1AnimDetectionEnabled then return end
    if not vb.autoBlockAudioOn and not vb.levelSakenSegmentsOn then return end
    local animSet = vResolveKillerAnimSet(killer)
    if not animSet or not next(animSet) then return end
    local st = vb.killerAnimState[killer]
    if not st or (now - st.at) > 2.0 then
        if st and st.conns then
            for _, c in ipairs(st.conns) do pcall(function() c:Disconnect() end) end
        end
        local anims, conns = {}, {}
        local hum = killer:FindFirstChildOfClass("Humanoid")
        local directAnim = hum and hum:FindFirstChildOfClass("Animator")
        if directAnim then
            anims[1] = directAnim
        else
            for _, d in ipairs(killer:GetDescendants()) do if d:IsA("Animator") then anims[#anims + 1] = d end end
        end
        st = { anims = anims, conns = conns, at = now, lastPoll = 0, lastTrack = nil, lastTime = 0 }
        local function onTrack(tr)
            if vIsLocalKiller() or not vb.levelSakenEnabled or not vb.m1AnimDetectionEnabled then return end
            if not vb.autoBlockAudioOn and not vb.levelSakenSegmentsOn then return end
            local a = tr and tr.Animation
            if not a then return end
            local id = tostring(a.AnimationId):match("%d+")
            if not id then return end
            local trName = tostring(a.Name or tr.Name):lower()
            if vb.beheadAnims[id] or trName:find("behead", 1, true) then
                vb.beheadSuppressUntil[killer] = tick() + 0.85
                vCleanupLevelSaken(killer)
                return
            end
            if not animSet[id] then return end
            local tNow = tick()
            if vb.beheadSuppressUntil[killer] and tNow < vb.beheadSuppressUntil[killer] then return end
            if st.lastTrack == tr and (tNow - st.lastTime) <= 0.15 then return end
            st.lastTrack, st.lastTime = tr, tNow
            local isWide = trName:find("enraged", 1, true) ~= nil or trName:find("carv", 1, true) ~= nil
            if vb.levelSakenEnabled and vb.levelSakenSegmentsOn then
                vTriggerLevelSakenWindup(killer, isWide, trName, tr)
            elseif vb.autoBlockAudioOn then
                vAttemptBlock(killer, false)
            end
        end
        for _, animator in ipairs(anims) do
            conns[#conns + 1] = animator.AnimationPlayed:Connect(onTrack)
        end
        vb.killerAnimState[killer] = st
    end
    if (now - (st.lastPoll or 0)) < 0.05 then return end
    st.lastPoll = now
    for _, animator in ipairs(st.anims) do
        if animator and animator.Parent then
            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                local a = tr.Animation
                if a then
                    local id, trName = vb.animInfo(a)
                    if (id and vb.beheadAnims[id]) or trName:find("behead", 1, true) then
                        vb.beheadSuppressUntil[killer] = now + 0.85
                        vCleanupLevelSaken(killer)
                        return
                    end
                    if tr.TimePosition <= 0.18 and (tr.Length <= 0 or tr.Length < 0.5 or (tr.TimePosition / tr.Length) <= 0.45) then
                        if id and animSet[id] and (st.lastTrack ~= tr or (now - st.lastTime) > 0.15) then
                            if vb.beheadSuppressUntil[killer] and now < vb.beheadSuppressUntil[killer] then return end
                            st.lastTrack, st.lastTime = tr, now
                            local isWide = trName:find("enraged", 1, true) ~= nil or trName:find("carv", 1, true) ~= nil
                            if vb.levelSakenEnabled and vb.levelSakenSegmentsOn then
                                vTriggerLevelSakenWindup(killer, isWide, trName, tr)
                            elseif vb.autoBlockAudioOn then
                                vAttemptBlock(killer, false)
                            end
                        end
                    end
                end
            end
        end
    end
end

local function vCleanupVisionCone()
    for k, p in pairs(vb.visParts) do if p then pcall(function() p:Destroy() end) end; vb.visParts[k] = nil end
end

local function vUpdateBlockBox(killerHrp)
    if not vb.useBlockBox or not killerHrp then
        if vb.blockBoxPart then vb.blockBoxPart:Destroy(); vb.blockBoxPart = nil end
        return
    end
    if not vb.blockBoxPart then
        local p = Instance.new("Part")
        p.Name = "V1PR_BlockBox"; p.Anchored = true; p.CanCollide = false
        p.Color = Color3.fromRGB(255, 0, 0); p.Material = Enum.Material.ForceField
        p.Parent = svc.WS; vb.blockBoxPart = p
    end
    vb.blockBoxPart.Transparency = vb.showBlockBox and 0.4 or 1
    local size = Vector3.new(vb.blockBoxSizeX, vb.blockBoxSizeY, vb.blockBoxSizeZ)
    if vb.expandBoxOnTrigger then size = size * 1.25 end
    local center = (vb.reverseEnabled and vb.hrp) and vb.hrp or killerHrp
    local look = Vector3.new(center.CFrame.LookVector.X, 0, center.CFrame.LookVector.Z)
    look = look.Magnitude < 1e-4 and Vector3.new(0, 0, -1) or look.Unit
    local offset = vb.boxZForwardOnly and (look * (size.Z * 0.5)) or Vector3.zero
    vb.blockBoxPart.Size = size
    vb.blockBoxPart.CFrame = CFrame.lookAt(center.Position + offset, center.Position + offset + look)
end

local function vCleanupCutSphere()
    if vb.cutSphereFolder then pcall(function() vb.cutSphereFolder:Destroy() end); vb.cutSphereFolder = nil end
    vb.cutSphereParts = {}
end

local function vUpdateSphere()
    if not vb.sphereModeEnabled or not vb.showSphere or not vb.hrp then
        if vb.spherePart then vb.spherePart:Destroy(); vb.spherePart = nil end
        vCleanupCutSphere()
        return
    end
    local centerPart
    if vb.reverseEnabled then centerPart = vb.hrp
    else
        centerPart = vGetValidTarget()
        if not centerPart then
            if vb.spherePart then vb.spherePart:Destroy(); vb.spherePart = nil end
            vCleanupCutSphere()
            return
        end
    end
    local center = centerPart.Position
    if vb.cutSphereEnabled then
        if vb.spherePart then vb.spherePart:Destroy(); vb.spherePart = nil end
        if not vb.cutSphereFolder or not vb.cutSphereFolder.Parent then
            local f = Instance.new("Folder")
            f.Name = "V1PR_CutSphere"
            f.Parent = svc.WS
            vb.cutSphereFolder = f
            vb.cutSphereParts = {}
        end
        local look = Vector3.new(centerPart.CFrame.LookVector.X, 0, centerPart.CFrame.LookVector.Z)
        look = look.Magnitude < 1e-4 and Vector3.new(0, 0, -1) or look.Unit
        local baseCF = CFrame.lookAt(center, center + look)
        local R = vb.sphereSize
        local steps = 6
        local segLen = (math.pi * R) / steps
        local needed = steps * 2 + 2
        while #vb.cutSphereParts < needed do
            local p = Instance.new("Part")
            p.Name = "V1PR_CutSphereSeg"
            p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
            p.Color = Color3.fromRGB(0, 255, 100); p.Material = Enum.Material.Neon; p.Transparency = 0.45
            p.Parent = vb.cutSphereFolder
            vb.cutSphereParts[#vb.cutSphereParts + 1] = p
        end
        local idx = 1
        for s = 0, steps - 1 do
            local a = math.rad(-90 + (s + 0.5) * (180 / steps))
            local pt = baseCF:PointToWorldSpace(Vector3.new(math.sin(a) * R, 0, -math.cos(a) * R))
            local tan = baseCF:VectorToWorldSpace(Vector3.new(math.cos(a), 0, math.sin(a)))
            local p = vb.cutSphereParts[idx]; idx = idx + 1
            p.Size = Vector3.new(0.28, 0.28, segLen + 0.25)
            p.CFrame = CFrame.lookAt(pt, pt + tan)
        end
        for s = 0, steps - 1 do
            local a = math.rad(-90 + (s + 0.5) * (180 / steps))
            local pt = baseCF:PointToWorldSpace(Vector3.new(0, math.sin(a) * R, -math.cos(a) * R))
            local tan = baseCF:VectorToWorldSpace(Vector3.new(0, math.cos(a), math.sin(a)))
            local p = vb.cutSphereParts[idx]; idx = idx + 1
            p.Size = Vector3.new(0.28, 0.28, segLen + 0.25)
            p.CFrame = CFrame.lookAt(pt, pt + tan)
        end
        local cutH = vb.cutSphereParts[idx]; idx = idx + 1
        cutH.Size = Vector3.new(R * 2, 0.24, 0.24)
        cutH.CFrame = baseCF
        local cutV = vb.cutSphereParts[idx]; idx = idx + 1
        cutV.Size = Vector3.new(0.24, R * 2, 0.24)
        cutV.CFrame = baseCF
        return
    end

    vCleanupCutSphere()
    if not vb.spherePart then
        local p = Instance.new("Part")
        p.Name = "V1PR_BlockSphere"; p.Anchored = true; p.CanCollide = false; p.Shape = Enum.PartType.Ball
        p.Transparency = 0.4; p.Color = Color3.fromRGB(0, 255, 0); p.Material = Enum.Material.ForceField
        p.Parent = svc.WS; vb.spherePart = p
    end
    local d = vb.sphereSize * 2
    vb.spherePart.Size = Vector3.new(d, d, d)
    vb.spherePart.CFrame = CFrame.new(center)
end

local function vUpdateHDTRange()
    if not vb.showHDTRange or not vb.hrp then
        if vb.hdtRangePart then vb.hdtRangePart:Destroy(); vb.hdtRangePart = nil end
        return
    end
    if not vb.hdtRangePart then
        local p = Instance.new("Part")
        p.Name = "V1PR_HDTRange"; p.Anchored = true; p.CanCollide = false; p.Shape = Enum.PartType.Ball
        p.Transparency = 0.5; p.Color = Color3.fromRGB(255, 255, 0); p.Material = Enum.Material.ForceField
        p.Parent = svc.WS; vb.hdtRangePart = p
    end
    local d = vb.hitboxTriggerRadius * 2
    vb.hdtRangePart.Size = Vector3.new(d, d, d)
    vb.hdtRangePart.CFrame = CFrame.new(vb.hrp.Position)
end

local function vUpdateVisionCone()
    if not vb.legacyShowVisionRange then
        if next(vb.visParts) then vCleanupVisionCone() end
        return
    end
    local myRoot = vGetRoot()
    if not myRoot then vCleanupVisionCone(); return end
    local originHRP = vb.reverseEnabled and myRoot or vGetValidTarget()
    if not originHRP then vCleanupVisionCone(); return end
    local fwd = originHRP.CFrame.LookVector
    local halfAng = math.rad(vb.legacyVisionAngle / 2)
    local right = Vector3.new(-fwd.Z, 0, fwd.X)
    right = right.Magnitude < 1e-4 and Vector3.new(1, 0, 0) or right.Unit
    local leftDir = (fwd * math.cos(halfAng) + right * math.sin(halfAng)).Unit
    local rightDir = (fwd * math.cos(halfAng) - right * math.sin(halfAng)).Unit
    local cPos = originHRP.Position + fwd * vb.legacyVisionRange
    local lPos = originHRP.Position + leftDir * vb.legacyVisionRange
    local rPos = originHRP.Position + rightDir * vb.legacyVisionRange
    local function mkBall()
        local p = Instance.new("Part")
        p.Size = Vector3.new(1, 1, 1); p.Shape = Enum.PartType.Ball; p.Anchored = true; p.CanCollide = false
        p.Transparency = 0.5; p.Color = Color3.fromRGB(255, 0, 0); p.Parent = svc.WS
        return p
    end
    local function mkLine()
        local p = Instance.new("Part")
        p.Size = Vector3.new(0.1, 0.1, 1); p.Anchored = true; p.CanCollide = false
        p.Transparency = 0.3; p.Color = Color3.fromRGB(255, 0, 0); p.Parent = svc.WS
        return p
    end
    if not vb.visParts.c then vb.visParts.c = mkBall() end
    if not vb.visParts.l then vb.visParts.l = mkBall() end
    if not vb.visParts.r then vb.visParts.r = mkBall() end
    vb.visParts.c.Position, vb.visParts.l.Position, vb.visParts.r.Position = cPos, lPos, rPos
    if not vb.visParts.lk then vb.visParts.lk = mkLine() end
    if not vb.visParts.rk then vb.visParts.rk = mkLine() end
    if not vb.visParts.lc then vb.visParts.lc = mkLine() end
    if not vb.visParts.cr then vb.visParts.cr = mkLine() end
    local function setLine(p, a, b)
        local d = (b - a).Magnitude
        if d > 0.01 then p.Size = Vector3.new(0.1, 0.1, d); p.CFrame = CFrame.new((a + b) / 2, b) end
    end
    setLine(vb.visParts.lk, originHRP.Position, lPos)
    setLine(vb.visParts.rk, originHRP.Position, rPos)
    setLine(vb.visParts.lc, lPos, cPos)
    setLine(vb.visParts.cr, cPos, rPos)
end

local function vUpdatePingChecker()
    if not vb.pingCheckerEnabled then
        if vb.pingLabel then pcall(function() vb.pingLabel.Parent.Parent:Destroy() end); vb.pingLabel = nil end
        return
    end
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return end
    if not vb.pingLabel then
        local sg = Instance.new("ScreenGui")
        sg.Name = "V1PR_PingChecker"; sg.IgnoreGuiInset = true; sg.DisplayOrder = 9998; sg.Parent = pg
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 150, 0, 40); frame.Position = UDim2.new(0, 10, 1, -50)
        frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0); frame.BackgroundTransparency = 0.5; frame.BorderSizePixel = 0; frame.Parent = sg
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -10, 1, -10); lbl.Position = UDim2.new(0, 5, 0, 5); lbl.BackgroundTransparency = 1
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255); lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 18; lbl.Parent = frame
        vb.pingLabel = lbl
    end
    vb.pingLabel.Text = "Ping: " .. math.floor(getPingSeconds() * 1000) .. "ms"
end

local function vUpdateHDTCooldownChecker()
    if not vb.hdtCooldownChecker then
        if vb.hdtCooldownGui then vb.hdtCooldownGui:Destroy(); vb.hdtCooldownGui = nil; vb.hdtCooldownLabel = nil end
        return
    end
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return end
    if not vb.hdtCooldownGui then
        local sg = Instance.new("ScreenGui")
        sg.Name = "V1PR_HDTCooldownChecker"; sg.IgnoreGuiInset = true; sg.DisplayOrder = 9998; sg.Parent = pg
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 150, 0, 40); frame.Position = UDim2.new(0, 10, 0, 100)
        frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0); frame.BackgroundTransparency = 0.5; frame.BorderSizePixel = 0; frame.Parent = sg
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -10, 1, -10); lbl.Position = UDim2.new(0, 5, 0, 5); lbl.BackgroundTransparency = 1
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255); lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 18; lbl.Parent = frame
        vb.hdtCooldownGui, vb.hdtCooldownLabel = sg, lbl
    end
    local cUI = vRefreshBlockUI()
    local cdLbl = cUI.cdLbl
    vb.hdtCooldownLabel.Text = (cdLbl and cdLbl.Parent and cdLbl:IsA("TextLabel")) and ("Block CD: " .. cdLbl.Text) or "Block CD: ?"
end

local function vHookNetwork()
    if vb.networkHooked then return end
    pcall(function()
        local net = getNetwork()
        if net and type(net.FireConnection) == "function" then
            vb.origFireConnection = net.FireConnection
            net.FireConnection = function(self, name, ...)
                if not vIsLocalKiller() and vb.punchMobilityEnabled and name == "DisableSprinting" then return end
                return vb.origFireConnection(self, name, ...)
            end
            vb.networkHooked = true
        end
    end)
end

local function vUnhookNetwork()
    if not vb.networkHooked then return end
    pcall(function()
        local net = getNetwork()
        if net and vb.origFireConnection then net.FireConnection = vb.origFireConnection end
    end)
    vb.networkHooked = false
    vb.origFireConnection = nil
end

local function vApplyLunge()
    if vIsLocalKiller() or not vb.lungeBoostEnabled or vb.lungeActive then return end
    local rp = vGetRoot()
    if not rp then return end
    local lv = rp.CFrame.LookVector
    local dir = Vector3.new(lv.X, 0, lv.Z)
    if dir.Magnitude == 0 then return end
    dir = dir.Unit
    vb.lungeActive = true
    local speed = BASE_PUNCH_FORCE * vb.lungeMultiplier
    local DURATION, elapsed = 0.3, 0
    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_LungeBoost") end)
    svc.Run:BindToRenderStep("V1PR_LungeBoost", Enum.RenderPriority.Character.Value + 20, function(dt)
        elapsed = elapsed + dt
        local curRoot = vGetRoot()
        if vIsLocalKiller() or not curRoot or elapsed >= DURATION then
            pcall(function() svc.Run:UnbindFromRenderStep("V1PR_LungeBoost") end)
            vb.lungeActive = false
            return
        end
        local t = 1 - (elapsed / DURATION)
        curRoot.AssemblyLinearVelocity = dir * (speed * t) + Vector3.new(0, curRoot.AssemblyLinearVelocity.Y, 0)
    end)
end

local function vStopPunchOverride()
    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_PunchMobility") end)
    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_LungeBoost") end)
    vb.lungeActive = false
    for _, c in ipairs(vb.pinnedConns) do pcall(function() c:Disconnect() end) end
    vb.pinnedConns = {}
    if vb.descendantConn then vb.descendantConn:Disconnect(); vb.descendantConn = nil end
    if vb.lungeThread then task.cancel(vb.lungeThread); vb.lungeThread = nil end
end

local function vIsPunchModifier(v)
    local n = v.Name:lower()
    return n:find("punch", 1, true) ~= nil
end

local function vPinValue(v)
    if vIsLocalKiller() then return end
    if not v or not v:IsA("NumberValue") or not vIsPunchModifier(v) or v.Value > 1.01 then return end
    pcall(function() v.Value = 1; svc.TweenService:Create(v, TweenInfo.new(0), { Value = 1 }):Play() end)
    local conn
    conn = v:GetPropertyChangedSignal("Value"):Connect(function()
        if vIsLocalKiller() or not vb.punchMobilityEnabled then pcall(function() conn:Disconnect() end); return end
        local ch = lp.Character
        if ch and ch:GetAttribute("Stunned") then return end
        if v.Value < 1 then pcall(function() v.Value = 1 end) end
    end)
    table.insert(vb.pinnedConns, conn)
end

local function vStartPunchOverride()
    vStopPunchOverride()
    if vIsLocalKiller() then return end
    local ch = lp.Character
    if not ch then return end
    for _, d in ipairs(ch:GetDescendants()) do if d:IsA("NumberValue") then vPinValue(d) end end
    vb.descendantConn = ch.DescendantAdded:Connect(function(d)
        if vIsLocalKiller() or not vb.punchMobilityEnabled or not d:IsA("NumberValue") then return end
        task.defer(function()
            if vIsLocalKiller() then return end
            if d.Name == "PunchAbility" and vb.lungeBoostEnabled then
                if vb.lungeThread then task.cancel(vb.lungeThread) end
                local dly = vIsParryMode() and PARRY_WINDUP or PUNCH_WINDUP
                vb.lungeThread = task.delay(dly, function() vb.lungeThread = nil; vApplyLunge() end)
            end
            vPinValue(d)
        end)
    end)
    svc.Run:BindToRenderStep("V1PR_PunchMobility", Enum.RenderPriority.Character.Value + 10, function()
        if vIsLocalKiller() or not vb.punchMobilityEnabled then vStopPunchOverride(); return end
        if vb.lungeActive then return end
        local curCh = lp.Character
        if curCh and curCh:GetAttribute("Stunned") then return end
        local hum = vGetHumanoid()
        if hum and hum.WalkSpeed < BASE_SPEED then hum.WalkSpeed = BASE_SPEED end
    end)
end

local function vStopChargeCap()
    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_ChargeCap") end)
    if vb.chargeCapConn then vb.chargeCapConn:Disconnect(); vb.chargeCapConn = nil end
    for _, c in ipairs(vb.chargePinnedConns) do pcall(function() c:Disconnect() end) end
    vb.chargePinnedConns = {}
end

local function vPinChargeValue(v)
    if vIsLocalKiller() then return end
    if not v or not v:IsA("NumberValue") or v.Value <= 1.01 then return end
    pcall(function() v.Value = 1; svc.TweenService:Create(v, TweenInfo.new(0), { Value = 1 }):Play() end)
    local conn
    conn = v:GetPropertyChangedSignal("Value"):Connect(function()
        if vIsLocalKiller() or not vb.isCharging or not vb.chargeSpeedCapEnabled then pcall(function() conn:Disconnect() end); return end
        if v.Value > 1 then pcall(function() v.Value = 1 end) end
    end)
    table.insert(vb.chargePinnedConns, conn)
end

local function vStartChargeCap()
    vStopChargeCap()
    if vIsLocalKiller() then return end
    local ch = lp.Character
    if not ch then return end
    for _, d in ipairs(ch:GetDescendants()) do vPinChargeValue(d) end
    vb.chargeCapConn = ch.DescendantAdded:Connect(function(d)
        if not vIsLocalKiller() and vb.isCharging and vb.chargeSpeedCapEnabled and d:IsA("NumberValue") then
            task.defer(function() vPinChargeValue(d) end)
        end
    end)
    svc.Run:BindToRenderStep("V1PR_ChargeCap", Enum.RenderPriority.Character.Value + 20, function()
        if vIsLocalKiller() or not vb.isCharging or not vb.chargeSpeedCapEnabled then
            pcall(function() svc.Run:UnbindFromRenderStep("V1PR_ChargeCap") end)
            return
        end
        local hum = vGetHumanoid()
        if hum and hum.WalkSpeed > BASE_SPEED then hum.WalkSpeed = BASE_SPEED end
    end)
end

local function vStopLock()
    vb.isCharging = false
    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_ChargeLock") end)
    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_ChargeSpeedLimit") end)
    vStopChargeCap()
end

local function vStartLock()
    if vIsLocalKiller() then return end
    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_ChargeLock") end)
    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_ChargeSpeedLimit") end)
    vb.isCharging = true
    svc.Run:BindToRenderStep("V1PR_ChargeLock", Enum.RenderPriority.Character.Value + 2, function()
        if vIsLocalKiller() then vStopLock(); return end
        local hum = vGetHumanoid()
        local cam = svc.WS.CurrentCamera
        if not hum or not cam then return end
        local dir = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if dir.Magnitude > 0 then hum:Move(dir.Unit) end
    end)
    svc.Run:BindToRenderStep("V1PR_ChargeSpeedLimit", Enum.RenderPriority.Character.Value + 20, function()
        if vIsLocalKiller() or not vb.isCharging then pcall(function() svc.Run:UnbindFromRenderStep("V1PR_ChargeSpeedLimit") end); return end
        local hum = vGetHumanoid()
        if hum and hum.WalkSpeed ~= vb.chargeSpeedLimit then hum.WalkSpeed = vb.chargeSpeedLimit end
    end)
    if vb.chargeSpeedCapEnabled then vStartChargeCap() end
end

local function vCleanupWallCheckESP()
    if vb.wallESPBeam then pcall(function() vb.wallESPBeam:Destroy() end); vb.wallESPBeam = nil end
    if vb.wallESPAtt0 then pcall(function() vb.wallESPAtt0:Destroy() end); vb.wallESPAtt0 = nil end
    if vb.wallESPAtt1 then pcall(function() vb.wallESPAtt1:Destroy() end); vb.wallESPAtt1 = nil end
end

local function vUpdateWallCheckESP()
    if not vb.wallCheckESPEnabled or vIsLocalKiller() then
        if vb.wallESPBeam then vCleanupWallCheckESP() end
        return
    end
    local myChar = lp.Character
    local myRoot = vGetRoot()
    local kRoot = vGetValidTarget()
    if not myChar or not myRoot or not kRoot then
        if vb.wallESPBeam then vCleanupWallCheckESP() end
        return
    end
    if not vb.wallESPAtt0 or vb.wallESPAtt0.Parent ~= myRoot then
        vCleanupWallCheckESP()
        local a0 = Instance.new("Attachment")
        a0.Name = "V1PR_WallESP0"
        a0.Parent = myRoot
        local a1 = Instance.new("Attachment")
        a1.Name = "V1PR_WallESP1"
        a1.Parent = kRoot
        local bm = Instance.new("Beam")
        bm.Name = "V1PR_WallESPBeam"
        bm.Attachment0 = a0
        bm.Attachment1 = a1
        bm.Width0 = 0.16
        bm.Width1 = 0.16
        bm.FaceCamera = true
        bm.LightEmission = 1
        bm.Transparency = NumberSequence.new(0.25)
        bm.Parent = myRoot
        vb.wallESPAtt0 = a0
        vb.wallESPAtt1 = a1
        vb.wallESPBeam = bm
    elseif vb.wallESPAtt1.Parent ~= kRoot then
        vb.wallESPAtt1.Parent = kRoot
    end
    local walled = vCheckSolidWall(myChar, kRoot, myRoot)
    local col = walled and Color3.fromRGB(255, 65, 65) or Color3.fromRGB(60, 255, 110)
    vb.wallESPBeam.Color = ColorSequence.new(col)
end

local function vSetSeeHiddenStats(on)
    vb.seeHiddenStatsEnabled = on
    if on then
        for _, plr in ipairs(svc.Players:GetPlayers()) do
            local pd = plr:FindFirstChild("PlayerData")
            local st = pd and pd:FindFirstChild("Settings")
            local priv = st and st:FindFirstChild("Privacy")
            if priv then
                local saved = vb.hiddenStatsCache[plr.UserId] or {}
                for _, nm in ipairs({ "HideSurvivorWins", "HidePlaytime", "HideKillerWins" }) do
                    local bv = priv:FindFirstChild(nm)
                    if bv and bv:IsA("BoolValue") then
                        if saved[nm] == nil then saved[nm] = bv.Value end
                        bv.Value = false
                    end
                end
                vb.hiddenStatsCache[plr.UserId] = saved
            end
        end
    else
        for uid, saved in pairs(vb.hiddenStatsCache) do
            local plr = svc.Players:GetPlayerByUserId(uid)
            local pd = plr and plr:FindFirstChild("PlayerData")
            local st = pd and pd:FindFirstChild("Settings")
            local priv = st and st:FindFirstChild("Privacy")
            if priv then
                for nm, orig in pairs(saved) do
                    local bv = priv:FindFirstChild(nm)
                    if bv and bv:IsA("BoolValue") then bv.Value = orig end
                end
            end
        end
        table.clear(vb.hiddenStatsCache)
    end
end
vSharedVB = vb
vSharedSetHiddenStats = vSetSeeHiddenStats

local function vSetupCharacter(char)
    vb.blockUI = {}
    vb.wallRayCache.at = 0
    vb.humanoid = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
    vb.hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
    if vb.aimConn then vb.aimConn:Disconnect(); vb.aimConn = nil end
    if vb.chargeWatcher then vb.chargeWatcher:Disconnect(); vb.chargeWatcher = nil end
    vb.punchAiming = false
    vStopLock()
    vStopPunchOverride()
    vCleanupWallCheckESP()
    if vIsLocalKiller() then
        vUnhookNetwork()
        vCleanupVisionCone()
        return
    end
    local anim = vb.humanoid and (vb.humanoid:FindFirstChildOfClass("Animator") or vb.humanoid:WaitForChild("Animator", 3))
    if anim then
        vb.aimConn = anim.AnimationPlayed:Connect(function(tr)
            if vIsLocalKiller() then return end
            local animId = tr.Animation and tr.Animation.AnimationId:match("%d+")
            if not animId then return end
            if vb.ghostBlockEnabled and vGhostBlockAnims[animId] then
                pcall(function() tr:Stop(0) end)
                task.defer(function() if vb.ghostBlockEnabled then pcall(function() tr:Stop(0) end) end end)
            end
            if vb.ghostPunchEnabled and vGhostPunchAnims[animId] then
                pcall(function() tr:Stop(0) end)
                task.defer(function() if vb.ghostPunchEnabled then pcall(function() tr:Stop(0) end) end end)
            end
            if vTrackedPunchAnims[animId] then
                if vb.aimPunchActive then
                    local nowP = tick()
                    if not vb.punchAiming and (nowP - (vb.punchAimStartedAt or 0)) >= 0.45 then
                        vb.punchLastTriggerTime = nowP
                        vb.punchAimStartedAt = nowP
                        vb.punchAimEndAt = nowP + math.clamp(vb.aimPunchDuration or 0.7, 0.05, 2.0)
                        vb.punchAiming = true
                    end
                end
                vStartParryKillWatch(nil, 1.35)
            end
            if vTrackedBlockAnims[animId] then
                local armed = vb.hdtArmed
                if armed and (tick() - vb.hdtArmedAt) < 1.0 then
                    vb.hdtArmed = nil
                    if vb.hitboxDraggingOn then vb.hdtStart(armed) end
                elseif vb.manualDragEnabled then
                    vb.hdtStart(nil)
                end
            end
        end)
    end
    vb.chargeWatcher = char:GetAttributeChangedSignal("GuestCharging"):Connect(function()
        if vIsLocalKiller() or not vb.chargeControlEnabled then vStopLock(); return end
        if char:GetAttribute("GuestCharging") then vStartLock() else vStopLock() end
    end)
    if vb.punchMobilityEnabled then vHookNetwork(); vStartPunchOverride() end
end

for _, id in ipairs(STALKER_SOUNDS) do
    vKillerSoundMap.Stalker = vKillerSoundMap.Stalker or {}
    vKillerSoundMap.Stalker[tostring(id)] = true
    vTriggerSounds[tostring(id)] = true
end
for _, id in ipairs(STALKER_ANIMS) do
    vKillerM1Anims.Stalker = vKillerM1Anims.Stalker or {}
    vKillerM1Anims.Stalker[tostring(id)] = true
    vKillerM1Anims.stalker = vKillerM1Anims.Stalker
end
vSetupSoundHooks()
task.spawn(function()
    local pf = svc.WS:FindFirstChild("Players")
    if pf then
        pf.ChildAdded:Connect(function(ch)
            if ch.Name == "Killers" then task.defer(vSetupSoundHooks) end
        end)
    else
        svc.WS.ChildAdded:Connect(function(ch)
            if ch.Name == "Players" then
                task.defer(vSetupSoundHooks)
                ch.ChildAdded:Connect(function(sub)
                    if sub.Name == "Killers" then task.defer(vSetupSoundHooks) end
                end)
            end
        end)
    end
end)
task.spawn(function()
    local sprintMod
    while task.wait(0.1) do
        if vb.autoEscapeHookEnabled and not vIsLocalKiller() then
            local pg = lp:FindFirstChild("PlayerGui")
            local tempUI = pg and pg:FindFirstChild("TemporaryUI")
            if tempUI and tempUI:FindFirstChild("QTE") then
                local kf = getTeamFolder("Killers")
                local kName
                if kf then
                    for _, km in ipairs(kf:GetChildren()) do
                        local kp = svc.Players:GetPlayerFromCharacter(km)
                        if kp then kName = kp.Name; break end
                    end
                end
                if kName then
                    local reNet = vGetRemoteEvents()
                    if reNet then
                        pcall(function() reNet:FireServer(kName .. "NosHookQTE", { buffer.fromstring("\001\001") }) end)
                    end
                end
            end
        end
        if vb.autoUnsprintEnabled and not vIsLocalKiller() then
            local pg = lp:FindFirstChild("PlayerGui")
            local temp = pg and pg:FindFirstChild("TemporaryUI")
            local pinfo = temp and temp:FindFirstChild("PlayerInfo")
            local bars = pinfo and pinfo:FindFirstChild("Bars")
            local stam = bars and bars:FindFirstChild("Stamina")
            local amt = stam and stam:FindFirstChild("Amount")
            if amt and amt.Text then
                local cur = tonumber(amt.Text:match("(%d+)%s*/%s*%d+"))
                if cur and cur <= (vb.autoUnsprintThreshold or 10) then
                    if not sprintMod then
                        sprintMod = safeRequire(findPath(svc.RS, "Systems", "Character", "Game", "Sprinting"))
                    end
                    if sprintMod and sprintMod.IsSprinting then
                        pcall(function()
                            sprintMod.IsSprinting = false
                            if sprintMod.__sprintedEvent then sprintMod.__sprintedEvent:Fire(false) end
                        end)
                        task.delay(2, function() pcall(function() sprintMod.CanSprint = true end) end)
                    end
                end
            end
        end
    end
end)
lp.CharacterAdded:Connect(function(char) task.delay(0.5, function() vCleanupVisionCone(); vSetupCharacter(char) end) end)
if lp.Character then task.spawn(vSetupCharacter, lp.Character) end

local wasKillerLastFrame = false
svc.Run.RenderStepped:Connect(function(dt)
    vb.frameDt, vb.frame = math.min(dt, 0.05), (vb.frame or 0) + 1
    local isK = vIsLocalKiller()
    if isK then
        if not wasKillerLastFrame then
            wasKillerLastFrame = true
            vb.punchAiming = false
            if type(vb.activeDragStop) == "function" then pcall(vb.activeDragStop) end
            vStopLock()
            vStopPunchOverride()
            vUnhookNetwork()
            vCleanupVisionCone()
            if vb.blockBoxPart then vb.blockBoxPart:Destroy(); vb.blockBoxPart = nil end
            if vb.spherePart then vb.spherePart:Destroy(); vb.spherePart = nil end
            if vb.hdtRangePart then vb.hdtRangePart:Destroy(); vb.hdtRangePart = nil end
            vCleanupCutSphere()
            vCleanupLevelSaken()
            vCleanupWallCheckESP()
        end
        pcall(vUpdatePingChecker)
        pcall(vUpdateHDTCooldownChecker)
        return
    end
    wasKillerLastFrame = false

    local now = tick()
    local kf = getTeamFolder("Killers")
    if kf and (vb.autoBlockAudioOn or vb.useBlockBox or vb.sphereModeEnabled or (vb.levelSakenEnabled and vb.levelSakenSegmentsOn)) then
        for _, killer in ipairs(vb.killers() or kf:GetChildren()) do
            local hrp = killer:FindFirstChild("HumanoidRootPart")
            if hrp then
                local st = vb.killerState[killer] or { prevPos = hrp.Position, prevLook = hrp.CFrame.LookVector, vel = Vector3.zero, angVel = 0 }
                local newVel = (hrp.Position - st.prevPos) / math.max(dt, 1e-6)
                st.vel = st.vel:Lerp(newVel, SMOOTHING_LERP)
                local look = hrp.CFrame.LookVector
                local angle = math.acos(math.clamp(st.prevLook:Dot(look), -1, 1))
                local angSign = st.prevLook:Cross(look).Y >= 0 and 1 or -1
                st.angVel = st.angVel * (1 - SMOOTHING_LERP) + ((angle / math.max(dt, 1e-6)) * angSign) * SMOOTHING_LERP
                st.prevPos, st.prevLook = hrp.Position, look
                if not st.chgPos then
                    st.chgPos, st.chgAt, st.chgLook = hrp.Position, now, look
                elseif (hrp.Position - st.chgPos).Magnitude > 0.01 or st.chgLook:Dot(look) < 0.99999 then
                    local span = math.max(now - st.chgAt, 1 / 120)
                    st.rawVel = (hrp.Position - st.chgPos) / span
                    st.rawAng = (math.acos(math.clamp(st.chgLook:Dot(look), -1, 1)) / span) * (st.chgLook:Cross(look).Y >= 0 and 1 or -1)
                    st.chgPos, st.chgAt, st.chgLook = hrp.Position, now, look
                elseif now - st.chgAt > 0.15 then
                    st.rawVel, st.rawAng = Vector3.zero, 0
                end
                vb.killerState[killer] = st
                vPollKillerM1Anims(killer, now)
                if vb.pendingSwings[killer] then
                    vb.pendingSwings[killer] = nil
                end
            end
        end
    end

    if vb.punchAiming then
        local tHRP = vb.aimPunchActive and vGetValidTarget() or nil
        if not vb.aimPunchActive or not vb.humanoid or not vb.humanoid.Parent or vb.humanoid.Health <= 0 or not vb.hrp or not vb.hrp.Parent or now >= (vb.punchAimEndAt or 0) or not tHRP then
            vb.punchAiming = false
            vb.punchAimEndAt = 0
            if vb.humanoid and vb.humanoid.Parent then
                if vb.origWS then vb.humanoid.WalkSpeed = vb.origWS end
                if vb.origJP then vb.humanoid.JumpPower = vb.origJP end
                if not vb.activeDragStop then
                    vb.humanoid.AutoRotate = true
                elseif vb.origAutoRotate ~= nil then
                    vb.humanoid.AutoRotate = vb.origAutoRotate
                end
            end
            vb.origWS, vb.origJP, vb.origAutoRotate = nil, nil, nil
        else
            if not vb.origWS then
                vb.origWS = vb.humanoid.WalkSpeed
                vb.origJP = vb.humanoid.JumpPower
                vb.origAutoRotate = (not vb.activeDragStop) and true or vb.humanoid.AutoRotate
            end
            vb.humanoid.AutoRotate = false
            vb.hrp.AssemblyAngularVelocity = Vector3.zero
            local vel = tHRP.AssemblyLinearVelocity
            local predPos = vel.Magnitude > 0.5 and (tHRP.Position + vel * (vb.punchPrediction / 60)) or tHRP.Position
            local flat = Vector3.new(predPos.X - vb.hrp.Position.X, 0, predPos.Z - vb.hrp.Position.Z)
            if flat.Magnitude > 0.05 then
                vb.hrp.CFrame = CFrame.new(vb.hrp.Position) * CFrame.Angles(0, math.atan2(-flat.X, -flat.Z), 0)
            end
        end
    end

    -- each updater only runs while its feature is on (or has something left to clean up)
    if vb.useBlockBox or vb.blockBoxPart then vUpdateBlockBox(vb.useBlockBox and vGetValidTarget() or nil) end
    if vb.sphereModeEnabled or vb.spherePart or vb.cutSphereFolder then vUpdateSphere() end
    if vb.showHDTRange or vb.hdtRangePart then vUpdateHDTRange() end
    if next(vb.levelSakenActive) or vb.levelSakenFolder then vUpdateLevelSakenSegments(now) end
    if vb.legacyShowVisionRange or next(vb.visParts) then pcall(vUpdateVisionCone) end
    if vb.wallCheckESPEnabled or vb.wallESPBeam then pcall(vUpdateWallCheckESP) end
    if now - (vb.uiAt or 0) >= 0.2 then -- text readouts do not need to redraw every frame
        vb.uiAt = now
        if vb.pingCheckerEnabled or vb.pingLabel then pcall(vUpdatePingChecker) end
        if vb.hdtCooldownChecker or vb.hdtCooldownGui then pcall(vUpdateHDTCooldownChecker) end
    end
end)

do -- our own card: one small gui, text refreshed 4x a second, nothing per frame
    local hud, gen = nil, 0
    local function build()
        local g = Instance.new("ScreenGui")
        g.Name = "V1PR_HUD"; g.ResetOnSpawn = false; g.DisplayOrder = 9000
        local ok = pcall(function() g.Parent = gethui() end)
        if not ok or not g.Parent then g.Parent = lp:FindFirstChild("PlayerGui") end
        local card = Instance.new("Frame")
        card.Name = "Card"; card.Size = UDim2.fromOffset(176, 58); card.Position = UDim2.new(0, 12, 0.32, 0)
        card.BackgroundColor3 = Color3.fromHex("#0D0A14"); card.BackgroundTransparency = 0.12
        card.Active = true; card.Parent = g
        local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = card
        local stroke = Instance.new("UIStroke"); stroke.Thickness = 1.6; stroke.Color = Color3.new(1, 1, 1); stroke.Parent = card
        local shine = Instance.new("UIGradient")
        shine.Color = ColorSequence.new(Color3.fromHex("#E11D48"), Color3.fromHex("#7C3AED"))
        shine.Rotation = 35; shine.Parent = stroke
        local function label(name, y, h, size, font, color)
            local l = Instance.new("TextLabel")
            l.Name = name; l.BackgroundTransparency = 1
            l.Position = UDim2.fromOffset(12, y); l.Size = UDim2.new(1, -20, 0, h)
            l.Font = font; l.TextSize = size; l.TextColor3 = color
            l.TextXAlignment = Enum.TextXAlignment.Left; l.Text = ""
            l.Parent = card
            return l
        end
        local head = label("Head", 6, 22, 17, Enum.Font.GothamBlack, Color3.new(1, 1, 1))
        local who = label("Who", 28, 13, 11, Enum.Font.GothamMedium, Color3.fromHex("#C4B5FD"))
        local net = label("Net", 41, 12, 10, Enum.Font.Gotham, Color3.fromHex("#8B86A3"))
        -- drag with a finger or the mouse
        local from, at
        card.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then from, at = i.Position, card.Position end
        end)
        card.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then from = nil end
        end)
        card.InputChanged:Connect(function(i)
            if from and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
                local d = i.Position - from
                card.Position = UDim2.new(at.X.Scale, at.X.Offset + d.X, at.Y.Scale, at.Y.Offset + d.Y)
            end
        end)
        return { gui = g, head = head, who = who, net = net }
    end
    local function refresh()
        local text, color
        if not vb.autoBlockAudioOn then text, color = "BLOCK OFF", "#8B86A3"
        elseif vIsLocalKiller() then text, color = "KILLER ROUND", "#8B86A3"
        elseif vCheckBlockReadyStrict() then text, color = "BLOCK READY", "#4ADE80"
        else
            local c = vRefreshBlockUI()
            local left = c.cdLbl and c.cdLbl.Parent and tostring(c.cdLbl.Text):match("[%d%.]+")
            text, color = left and ("COOLDOWN " .. left .. "s") or "BLOCKING", "#FB7185"
        end
        hud.head.Text, hud.head.TextColor3 = text, Color3.fromHex(color)
        local root = vGetRoot()
        local k = root and vb.hdtNearest(root.Position, 500)
        if k then
            local kr = k:FindFirstChild("HumanoidRootPart")
            hud.who.Text = string.format("%s  %d studs", vResolveKillerKey(k) or k.Name, math.floor((kr.Position - root.Position).Magnitude + 0.5))
        else
            hud.who.Text = "no killer"
        end
        local fps = vb.frameDt and vb.frameDt > 0 and math.floor(1 / vb.frameDt + 0.5) or 0
        hud.net.Text = string.format("ping %d ms   fps %d", math.floor(getPingSeconds() * 1000 + 0.5), fps)
    end
    function vb.setHud(on)
        gen = gen + 1
        if hud then hud.gui:Destroy(); hud = nil end
        if not on then return end
        hud = build()
        local mine = gen
        task.spawn(function()
            while gen == mine and hud do
                pcall(refresh)
                task.wait(0.25)
            end
        end)
    end
    vb.setHud(true)
end

local secVBMain = tabGuest:Section({ Title = "Auto Block", Opened = true })
secVBMain:Toggle({ Title = "Auto Block", Desc = "Sound + M1 anim auto-block (auto-disabled if you are Killer)", Flag = "v1pr_vb_autoBlock", Default = vb.autoBlockAudioOn,
    Callback = function(v) vb.autoBlockAudioOn = v end })
vb.stats.trackerPara = secVBMain:Paragraph({
    Title = "Block & Parry Outcome Tracker",
    Desc = "Worked: 0  |  Parries Landed: 0  |  Failed: 0\nLast: Waiting for combat...",
    Image = "activity",
    ImageSize = 20,
})
secVBMain:Toggle({ Title = "Show Blue Box", Desc = "Draws what Better Detection checks. Turns gold when Block is sent.", Flag = "v1pr_vb_lsSegVis", Default = vb.showLevelSakenSegments,
    Callback = function(v) vb.showLevelSakenSegments = v end })
secVBMain:Slider({ Title = "Prediction (%)", Desc = "Lower guesses less. Raise if fast lunges get through.", Flag = "v1pr_vb_predict", Step = 5, Value = { Min = 0, Max = 100, Default = 70 },
    Callback = function(v) vb.predictScale = (tonumber(v) or 70) / 100 end })
secVBMain:Toggle({ Title = "Smart Hold", Desc = "Blocks on the last safe frame and checks the whole hit window. Baits show themselves first. Off = old instant block.", Flag = "v1pr_vb_smartHold", Default = true,
    Callback = function(v) vb.smartHold = v end })
secVBMain:Slider({ Title = "Safety margin (ms)", Desc = "Higher blocks earlier (safer, easier to bait). Lower waits longer. Raise it if hits land.", Flag = "v1pr_vb_holdExtra", Step = 5, Value = { Min = 0, Max = 150, Default = 40 },
    Callback = function(v) vb.holdExtra = (tonumber(v) or 40) / 1000 end })
secVBMain:Toggle({ Title = "Stalker: Block 3rd Slash Only", Desc = "Saves Block for the 20 damage hit. Turn off if it counts wrong.", Flag = "v1pr_vb_stalker3", Default = false,
    Callback = function(v) vb.stalkerThird = v end })
secVBMain:Toggle({ Title = "Timing Readout", Desc = "On-screen text per swing. Screenshot it when reporting a bug.", Flag = "v1pr_vb_timing", Default = false,
    Callback = function(v) vb.timingOn = v; if not v and vb.timingLabel then vb.timingLabel.Parent:Destroy(); vb.timingLabel = nil end end })
secVBMain:Toggle({ Title = "Block HUD", Desc = "Small card on screen: block ready or cooldown, killer distance, ping, FPS.", Flag = "v1pr_hud", Default = true,
    Callback = function(v) vb.setHud(v) end })
secVBMain:Button({ Title = "Fake Block", Desc = "Plays your Guest1337 block animation locally without triggering server cooldown", Callback = function() pcall(vTriggerFakeBlock) end })

local secVBPunch = tabGuest:Section({ Title = "Auto Punch & Punch Controller", Opened = true })
secVBPunch:Toggle({ Title = "Auto Punch", Desc = "Checks Punch UIStroke readiness and fires punch after block", Flag = "v1pr_vb_autoPunch", Default = vb.autoPunchOn,
    Callback = function(v) vb.autoPunchOn = v end })
secVBPunch:Toggle({ Title = "Aim Punch", Desc = "Locks aim onto predicted killer position during punch windup", Flag = "v1pr_vb_aimPunch", Default = vb.aimPunchActive,
    Callback = function(v)
        vb.aimPunchActive = v
        if not v and vb.punchAiming then
            vb.punchAiming = false
            vb.punchAimEndAt = 0
            if vb.humanoid and vb.humanoid.Parent then
                if vb.origWS then vb.humanoid.WalkSpeed = vb.origWS end
                if vb.origJP then vb.humanoid.JumpPower = vb.origJP end
                if not vb.activeDragStop then vb.humanoid.AutoRotate = true end
            end
            vb.origWS, vb.origJP, vb.origAutoRotate = nil, nil, nil
        end
    end })
secVBPunch:Slider({ Title = "Auto Punch Delay (s)", Flag = "v1pr_vb_punchDelay", Step = 0.05, Value = { Min = 0, Max = 1, Default = vb.autoPunchDelay },
    Callback = function(v) vb.autoPunchDelay = tonumber(v) or 0.25 end })
secVBPunch:Slider({ Title = "Punch Prediction", Desc = "Velocity lead multiplier when aiming Punch", Flag = "v1pr_vb_punchPred", Step = 0.2, Value = { Min = 0, Max = 10, Default = vb.punchPrediction },
    Callback = function(v) vb.punchPrediction = tonumber(v) or 1.6 end })
secVBPunch:Slider({ Title = "Aim Punch Duration (s)", Flag = "v1pr_vb_aimDur", Step = 0.05, Value = { Min = 0.2, Max = 2, Default = vb.aimPunchDuration },
    Callback = function(v) vb.aimPunchDuration = tonumber(v) or 0.7 end })
secVBPunch:Toggle({ Title = "Punch Mobility", Desc = "Prevents punch slowdown and maintains base walk speed while swinging", Flag = "v1pr_vb_punchMob", Default = vb.punchMobilityEnabled,
    Callback = function(v)
        vb.punchMobilityEnabled = v
        if v and not vIsLocalKiller() then vHookNetwork(); vStartPunchOverride() else vUnhookNetwork(); vStopPunchOverride() end
    end })
secVBPunch:Toggle({ Title = "Lunge Boost", Desc = "Adds a forward dash burst when Punch windup completes", Flag = "v1pr_vb_lunge", Default = vb.lungeBoostEnabled,
    Callback = function(v)
        vb.lungeBoostEnabled = v
        if not v then
            if vb.lungeThread then task.cancel(vb.lungeThread); vb.lungeThread = nil end
            pcall(function() svc.Run:UnbindFromRenderStep("V1PR_LungeBoost") end)
            vb.lungeActive = false
        end
    end })
secVBPunch:Slider({ Title = "Lunge Multiplier (x)", Flag = "v1pr_vb_lungeMult", Step = 0.1, Value = { Min = 0.5, Max = 5.0, Default = vb.lungeMultiplier },
    Callback = function(v) vb.lungeMultiplier = tonumber(v) or 1.0 end })
secVBPunch:Toggle({ Title = "Charge Control", Desc = "Lets you steer Guest Charge toward your camera direction", Flag = "v1pr_vb_chargeCtrl", Default = vb.chargeControlEnabled,
    Callback = function(v) vb.chargeControlEnabled = v; if not v then vStopLock() end end })
secVBPunch:Slider({ Title = "Charge Speed Limit (studs/s)", Flag = "v1pr_vb_chargeSpd", Step = 1, Value = { Min = 1, Max = 50, Default = vb.chargeSpeedLimit },
    Callback = function(v) vb.chargeSpeedLimit = tonumber(v) or 12 end })
secVBPunch:Toggle({ Title = "Charge Speed Cap", Desc = "Clamps charge speed down to base speed for tighter cornering", Flag = "v1pr_vb_chargeCap", Default = vb.chargeSpeedCapEnabled,
    Callback = function(v)
        vb.chargeSpeedCapEnabled = v
        if vb.isCharging and v and not vIsLocalKiller() then vStartChargeCap() elseif not v then vStopChargeCap() end
    end })

local secVBHDT = tabGuest:Section({ Title = "Hitbox Dragging (moves your block into the killer)", Opened = false })
secVBHDT:Toggle({ Title = "Hitbox Dragging (HDT)", Desc = "After your block lands, walks you up to the killer like a normal player (starts on the block animation, nothing is teleported)", Flag = "v1pr_vb_hdt", Default = vb.hitboxDraggingOn,
    Callback = function(v) vb.hitboxDraggingOn = v; if not v then vb.hdtStop() end end })
secVBHDT:Toggle({ Title = "HDT Visual (Beam)", Desc = "Draws a neon line from you to the killer while the walk runs", Flag = "v1pr_vb_hdtVis", Default = vb.hitboxVisual,
    Callback = function(v) vb.hitboxVisual = v end })
secVBHDT:Slider({ Title = "Drag Duration (s)", Desc = "Longest the walk can last", Flag = "v1pr_vb_hdtDur", Step = 0.05, Value = { Min = 0.05, Max = 2, Default = vb.hitboxDragDuration },
    Callback = function(v) vb.hitboxDragDuration = tonumber(v) or 0.5 end })
secVBHDT:Slider({ Title = "Walk Speed (studs/s)", Desc = "HDT walk speed in studs/s (max 30)", Flag = "v1pr_vb_hdtWalk", Step = 1, Value = { Min = 8, Max = 30, Default = vb.hdtSpeed },
    Callback = function(v) vb.hdtSpeed = tonumber(v) or 16 end })
secVBHDT:Slider({ Title = "HDT Start Delay (s)", Desc = "Wait after the block animation before walking", Flag = "v1pr_vb_hdtDelay", Step = 0.01, Value = { Min = 0, Max = 1, Default = vb.hdtDelay },
    Callback = function(v) vb.hdtDelay = tonumber(v) or 0 end })
secVBHDT:Slider({ Title = "HDT Trigger Radius (studs)", Desc = "Only activates HDT when killer is within this distance", Flag = "v1pr_vb_hdtRad", Step = 1, Value = { Min = 0, Max = 30, Default = vb.hitboxTriggerRadius },
    Callback = function(v) vb.hitboxTriggerRadius = tonumber(v) or 15 end })
secVBHDT:Toggle({ Title = "Show HDT Range", Flag = "v1pr_vb_showHdt", Default = vb.showHDTRange,
    Callback = function(v) vb.showHDTRange = v end })
secVBHDT:Toggle({ Title = "No HDT Cooldown", Desc = "Bypasses UI block cooldown checks when firing Auto Block", Flag = "v1pr_vb_noHdtCD", Default = vb.noHDTCooldown,
    Callback = function(v) vb.noHDTCooldown = v end })
secVBHDT:Toggle({ Title = "HDT Cooldown Checker", Desc = "Displays live Block ability cooldown on screen", Flag = "v1pr_vb_hdtCDChk", Default = vb.hdtCooldownChecker,
    Callback = function(v) vb.hdtCooldownChecker = v end })
secVBHDT:Toggle({ Title = "Manual Drag", Desc = "Also triggers HDT when you manually press Block", Flag = "v1pr_vb_manualDrag", Default = vb.manualDragEnabled,
    Callback = function(v) vb.manualDragEnabled = v end })

local secVBMisc = tabGuest:Section({ Title = "Effects & Ping Display", Opened = false })
secVBMisc:Toggle({ Title = "Cinematic Text", Desc = "Flashes gradient pop-in text on successful block", Flag = "v1pr_vb_cineOn", Default = vb.cinematicTextEnabled,
    Callback = function(v) vb.cinematicTextEnabled = v end })
secVBMisc:Input({ Title = "Cinematic Text Value", Flag = "v1pr_vb_cineTxt", Default = vb.cinematicText,
    Callback = function(v) if v and v ~= "" then vb.cinematicText = tostring(v) end end })
secVBMisc:Toggle({ Title = "Parry Image", Desc = "Flashes your chosen image for ~1.5s when you block and land a parry", Flag = "v1pr_vb_parryImgOn", Default = vb.parryImageEnabled,
    Callback = function(v) vb.parryImageEnabled = v end })

local parryPreviewPara
local function updateParryVisualizer(raw)
    local norm = vNormalizeImageId(raw)
    local shownImg = (norm ~= "") and norm or "image"
    local descTxt = (norm ~= "") and ("Active Asset: " .. norm) or "No asset ID set — enter numeric ID or rbxassetid://..."
    if parryPreviewPara then
        pcall(function() if parryPreviewPara.SetDesc then parryPreviewPara:SetDesc(descTxt) end end)
        pcall(function() if parryPreviewPara.SetImage then parryPreviewPara:SetImage(shownImg) end end)
        pcall(function() if norm ~= "" and parryPreviewPara.SetThumbnail then parryPreviewPara:SetThumbnail(norm) end end)
        pcall(function()
            local seen = {}
            local function scanTbl(obj, depth)
                if depth > 3 or seen[obj] then return end
                seen[obj] = true
                if typeof(obj) == "Instance" then
                    if obj:IsA("ImageLabel") and not obj:FindFirstAncestorWhichIsA("TextButton") and not obj:FindFirstAncestorWhichIsA("ImageButton") then
                        local nm = obj.Name:lower()
                        if obj.AbsoluteSize.X >= 36 or nm:find("image") or nm:find("thumb") then
                            obj.Image = shownImg
                        end
                    end
                    for _, d in ipairs(obj:GetDescendants()) do
                        if d:IsA("ImageLabel") and not d:FindFirstAncestorWhichIsA("TextButton") and not d:FindFirstAncestorWhichIsA("ImageButton") then
                            local nm = d.Name:lower()
                            if (d.AbsoluteSize.X >= 36 or nm:find("image") or nm:find("thumb")) and (norm ~= "" or d.Image:match("^rbxassetid://")) then
                                d.Image = shownImg
                            end
                        end
                    end
                elseif type(obj) == "table" then
                    for _, val in pairs(obj) do
                        if typeof(val) == "Instance" or type(val) == "table" then scanTbl(val, depth + 1) end
                    end
                end
            end
            scanTbl(parryPreviewPara, 0)
        end)
    end
end
vb.parryVisualizerUpdater = updateParryVisualizer

secVBMisc:Input({ Title = "Parry Image Asset ID", Desc = "Roblox decal/image Asset ID (numeric ID or rbxassetid://...)", Placeholder = "e.g. 1234567890", Flag = "v1pr_vb_parryImgId", Default = vb.parryImageId,
    Callback = function(v)
        vb.parryImageId = tostring(v or "")
        updateParryVisualizer(vb.parryImageId)
    end })
local initParryImg = vNormalizeImageId(vb.parryImageId)
parryPreviewPara = secVBMisc:Paragraph({
    Title = "Parry Image Visualizer",
    Desc = (initParryImg ~= "") and ("Active Asset: " .. initParryImg) or "No asset ID set — enter numeric ID or rbxassetid://...",
    Image = (initParryImg ~= "") and initParryImg or "image",
    ImageSize = 48,
    Thumbnail = (initParryImg ~= "") and initParryImg or nil,
    ThumbnailSize = 80,
    Buttons = {
        {
            Title = "Test Parry Flash",
            Icon = "sparkles",
            Callback = function()
                local prevOn = vb.parryImageEnabled
                vb.parryImageEnabled = true
                vb.parryLastFlashAt = 0
                vFlashParryImage()
                vb.parryImageEnabled = prevOn
            end
        }
    }
})
secVBMisc:Toggle({ Title = "Ping Checker", Flag = "v1pr_vb_ping", Default = vb.pingCheckerEnabled,
    Callback = function(v) vb.pingCheckerEnabled = v end })
secVBMisc:Toggle({ Title = "Ghost Block", Desc = "Hides your own Block animation locally so killers cannot read your timing as easily", Flag = "v1pr_vb_ghostBlk", Default = vb.ghostBlockEnabled,
    Callback = function(v) vb.ghostBlockEnabled = v end })
secVBMisc:Toggle({ Title = "Ghost Punch", Desc = "Hides your own Punch animation locally", Flag = "v1pr_vb_ghostPch", Default = vb.ghostPunchEnabled,
    Callback = function(v) vb.ghostPunchEnabled = v end })

end

do
local tabMusic = win:Tab({ Title = "Music", Icon = "music" })
local secLMS   = tabMusic:Section({ Title = "LMS Music", Opened = true })

local music = {
    on = false, selected = "CondemnedLMS", cached = {}, origId = nil,
    thread = nil, lastSoundCheck = 0, cachedSound = nil,
}

local musicDir = "v1prware/LMS_Songs"
pcall(function()
    if not fs.hasFolder("v1prware") then fs.makeFolder("v1prware") end
    if not fs.hasFolder(musicDir) then fs.makeFolder(musicDir) end
end)

local ghBase = "https://raw.githubusercontent.com/r3take/lmsstuff/main/"
local musicTracks = {
    AbberantLMS=ghBase.."AbberantLMS.mp3", OvertimeLMS=ghBase.."OvertimeLMS.mp3",
    PhotoshopLMS=ghBase.."PhotoshopLMS.mp3", JX1DX1LMS=ghBase.."JX1DX1LMS.mp3",
    CondemnedLMS=ghBase.."CondemnedLMS.mp3", GeometryLMS=ghBase.."GeometryLMS.mp3",
    SixerVsNoobLMS=ghBase.."SixerVsNoobLMS.mp3", Milestone4LMS=ghBase.."MS4LMS.mp3",
    BluududLMS=ghBase.."BluududLMS.mp3", JohnDoeLMS=ghBase.."JohnDoeLMS.mp3",
    EternalIShallEndure=ghBase.."EternallShallEndure.mp3",
    ChanceVSMafiosoLMS=ghBase.."ChanceVSMafioso.mp3",
    MafiosoVsChanceLMS=ghBase.."ChanceVSMafioso.mp3",
    JohnVsJaneLMS=ghBase.."JohnVSJaneLMS.mp3",
    SynonymsForEternity=ghBase.."synonymsforeternity.mp3",
    EternityEpicfied=ghBase.."EternityEpicfied.mp3",
    EternalHopeEternalFight=ghBase.."EternalHopeEternalFight.mp3",
    SlasherVSGuest=ghBase.."slashervguestlms.mp3", Debth=ghBase.."Debth.mp3",
    ShatteredHopes=ghBase.."ShatteredHopesLMS.mp3", EmberRageLMS=ghBase.."emberragelms.mp3",
    SprunkinLMS=ghBase.."SPRUNKINLMS.mp3", AzureVSTwoTimeLMS=ghBase.."azurevstwotimelms.mp3",
    AshleLMS=ghBase.."Ashlelms.mp3", MeetYourMaking=ghBase.."MeetYourMaking.mp3",
    ReceadingLifespan=ghBase.."ReceadingLifespan.mp3", PhoenixLMS=ghBase.."phoenixlms.mp3",
    JerseyDebth=ghBase.."JerseyDebth.mp3",
}

local musicList = {}
for k in pairs(musicTracks) do table.insert(musicList, k) end
table.sort(musicList)

local MUSIC_DIR = "v1prware/Music"

local function musicTrackPath(name) return MUSIC_DIR.."/"..name..".mp3" end

local function musicHttpGet(url) local ok,d=pcall(function() return game:HttpGet(url) end); return ok and d or nil end

local function musicFetch(name)
    local res = nil
    pcall(function()
        if music.cached[name] then res = music.cached[name]; return end
        local url = musicTracks[name]; if not url then return end
        if not fs.hasFolder(MUSIC_DIR) then fs.makeFolder(MUSIC_DIR) end
        local path = musicTrackPath(name)
        if not fs.hasFile(path) then
            local data = musicHttpGet(url); if not data then return end
            pcall(function() fs.write(path,data) end)
        end
        local ok, asset = pcall(function() return fs.asset(path) end)
        if ok and asset then music.cached[name]=asset; res = asset end
    end)
    return res
end

local musicFetchInFlight = {}

local function musicFetchAsync(name, cb)
    if music.cached[name] then if cb then cb(music.cached[name]) end; return end
    if musicFetchInFlight[name] then return end
    musicFetchInFlight[name] = true
    task.spawn(function()
        local asset = musicFetch(name)
        musicFetchInFlight[name] = nil
        if asset and cb then cb(asset) end
    end)
end

local function musicGetSound()
    local now = tick()
    if music.cachedSound and music.cachedSound.Parent and (now - music.lastSoundCheck) < 0.5 then return music.cachedSound end
    music.lastSoundCheck = now
    local snd = svc.WS:FindFirstChild("Themes") and svc.WS.Themes:FindFirstChild("LastSurvivor")
        or svc.WS:FindFirstChild("LastSurvivor", true) or svc.SoundService:FindFirstChild("LastSurvivor", true)
    if snd and snd:IsA("Sound") then music.cachedSound=snd; return snd end
    music.cachedSound=nil; return nil
end

local function musicPlay(name)
    pcall(function()
        local snd = musicGetSound(); if not snd then return false end
        if not music.origId then music.origId = snd.SoundId end
        local asset = musicFetch(name); if not asset then return false end
        if snd.SoundId ~= asset then snd.SoundId=asset; snd:Stop(); task.wait(0.05); snd:Play()
        elseif not snd.IsPlaying then snd:Play() end
        return true
    end)
end

local function musicReset()
    pcall(function()
        local snd = musicGetSound()
        if snd and music.origId then snd.SoundId=music.origId; snd:Stop(); task.wait(0.05); snd:Play() end
    end)
end

local function musicMonitor()
    while music.on do
        pcall(function()
            local snd = musicGetSound()
            if snd then
                local asset = music.cached[music.selected]
                if asset then
                    if snd.SoundId ~= asset then
                        if not music.origId then music.origId = snd.SoundId end
                        snd.SoundId=asset; snd:Stop(); task.wait(0.05); snd:Play()
                    elseif not snd.IsPlaying then snd:Play() end
                else
                    musicFetchAsync(music.selected, function(a)
                        local s = musicGetSound(); if s then
                            if not music.origId then music.origId = s.SoundId end
                            s.SoundId=a; s:Stop(); task.wait(0.05); s:Play()
                        end
                    end)
                end
            end
        end)
        task.wait(1)
    end
end

secLMS:Toggle({ Title="Auto-Play on LMS", Type="Checkbox", Flag="v1pr_musicOn", Default=music.on,
    Callback=function(on) pcall(function() music.on=on; if on then musicFetchAsync(music.selected); music.thread=task.spawn(musicMonitor) else if music.thread then task.cancel(music.thread); music.thread=nil end; musicReset() end end) end })

secLMS:Dropdown({ Title="Track", Flag="v1pr_musicSel", Values=musicList, Value=music.selected,
    Callback=function(sel) pcall(function() music.selected=normOption(sel); task.spawn(function() musicFetchAsync(music.selected) end) end) end })

secLMS:Button({ Title="Play", Callback=function() pcall(function() musicPlay(music.selected) end) end })

secLMS:Button({ Title="Stop", Callback=function() pcall(function() musicReset() end) end })

secLMS:Button({ Title="Preload LMS", Callback=function() pcall(function() for name in pairs(musicTracks) do musicFetchAsync(name); task.wait(0.05) end end) end })

end

do
local tabChar = win:Tab({ Title = "Character", Icon = "user" })
local secSentinels = tabChar:Section({ Title = "Sentinels", Opened = true })
secSentinels:Button({ Title="Guest1337 (Virpblock 2.0)", Callback=function() notify("Guest1337", "Virpblock 2.0 is built into the Combat -> Guest1337 tab!", 4) end })
secSentinels:Button({ Title="Chance",    Callback=function() pcall(function() loadstring(game:HttpGet("https://pastebin.com/raw/XnXQY5VD"))() end) end })
secSentinels:Button({ Title="TwoTime",   Callback=function() pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/r3take/Forsakan/refs/heads/main/viperstab"))() end) end })
secSentinels:Button({ Title="Jane Doe",  Callback=function() pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/bezenadduca-code/Ok/refs/heads/main/Jane%20doe"))() end) end })
secSentinels:Paragraph({ Title = "These download other scripts", Desc = "Each button runs a script hosted by someone else." })
local secSupports = tabChar:Section({ Title = "Supports", Opened = true })
secSupports:Button({ Title="Dusekkar", Callback=function() pcall(function() loadstring(game:HttpGet("https://pastebin.com/raw/ugJKrDyw"))() end) end })
secSupports:Button({ Title="Elliot",   Callback=function() pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/bezenadduca-code/Noob/refs/heads/main/elliot_aimbot_windui.lua"))() end) end })
end

do
local tabSurv = win:Tab({ Title = "Survivors", Icon = "users" })

local function fireSurvivorAbility(abName)
    pcall(function()
        local mods = svc.RS:FindFirstChild("Modules")
        local netF = mods and mods:FindFirstChild("Network")
        local inner = netF and netF:FindFirstChild("Network")
        local reNet = inner and inner:FindFirstChild("RemoteEvent")
        local reDir = netF and netF:FindFirstChild("RemoteEvent")
        local buf = buffer.fromstring(string.pack("<Bi4", 3, #abName) .. abName)
        if reNet then pcall(function() reNet:FireServer("UseActorAbility", { buf }) end) end
        if reDir then pcall(function() reDir:FireServer("UseActorAbility", abName) end) end
        local netMod = getNetwork()
        if netMod and type(netMod.FireServerConnection) == "function" then
            pcall(function() netMod:FireServerConnection("UseActorAbility", "REMOTE_EVENT", abName) end)
        end
    end)
end

local function survGetKiller(maxDist)
    local myChar = lp.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local kf = getTeamFolder("Killers")
    if not myRoot or not kf then return nil, nil end
    local best, bestRoot, bestD = nil, nil, maxDist or math.huge
    for _, k in ipairs(kf:GetChildren()) do
        if k:IsA("Model") and k ~= myChar then
            local kr = k:FindFirstChild("HumanoidRootPart")
            local kh = k:FindFirstChildOfClass("Humanoid")
            if kr and (not kh or kh.Health > 0) then
                local d = (kr.Position - myRoot.Position).Magnitude
                if d < bestD then bestD = d; best = k; bestRoot = kr end
            end
        end
    end
    return best, bestRoot, bestD
end

local function survIsReady(abName)
    local mui = gui and gui:FindFirstChild("MainUI")
    local ac = mui and mui:FindFirstChild("AbilityContainer")
    local ab = ac and ac:FindFirstChild(abName)
    local cd = ab and ab:FindFirstChild("CooldownTime")
    return ab ~= nil and (not cd or cd.Text == "" or cd.Text == " ")
end

local secTT = tabSurv:Section({ Title = "Two Time", Opened = true })
local ttCfg = {
    AutoBackstab = false, BackstabType = "Teleport", MaxDist = 8,
    Prediction = false, GlideStab = false, KillerNoclip = false,
}
local ttVel, ttBusy, ttLast = {}, false, 0
local ttConn
local function ttStep(dt)
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end
    local k, kRoot = survGetKiller(ttCfg.MaxDist)
    if kRoot then
        local st = ttVel[kRoot]
        local pos = kRoot.Position
        if st and dt > 0 then
            st.vel = st.vel:Lerp((pos - st.pos) / dt, 0.35)
            st.pos = pos
        else
            ttVel[kRoot] = { pos = pos, vel = kRoot.AssemblyLinearVelocity }
        end
        if ttCfg.KillerNoclip and k ~= char then
            local kcache = svc.kParts
            if not kcache then kcache = setmetatable({}, { __mode = "k" }); svc.kParts = kcache end
            local kp = kcache[k]
            if not kp or (os.clock() - kp.at) > 1.0 then -- re-walk the killer once a second, not every frame
                kp = { at = os.clock() }
                for _, p in ipairs(k:GetDescendants()) do
                    if p:IsA("BasePart") then kp[#kp + 1] = p end
                end
                kcache[k] = kp
            end
            for i = 1, #kp do
                local p = kp[i]
                if p.CanCollide then p.CanCollide = false end
            end
        end
        if ttCfg.GlideStab then
            for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
                if tr.Animation and tostring(tr.Animation.AnimationId):find("89448354637442") then
                    local pred = ttCfg.Prediction and (ttVel[kRoot].vel * 0.1) or Vector3.zero
                    local dst = (kRoot.Position + pred) - kRoot.CFrame.LookVector * 1.7
                    root.CFrame = CFrame.lookAt(Vector3.new(dst.X, kRoot.Position.Y, dst.Z), kRoot.Position + pred)
                    return
                end
            end
        end
        if ttCfg.AutoBackstab and not ttBusy and (tick() - ttLast) >= 4.5 and survIsReady("Dagger") then
            ttBusy = true
            ttLast = tick()
            hum.AutoRotate = false
            task.delay(0.08, function() fireSurvivorAbility("Dagger") end)
            local start = tick()
            local c
            c = svc.Run.Heartbeat:Connect(function()
                if (tick() - start) >= 0.65 or not root.Parent or not kRoot.Parent then
                    c:Disconnect(); ttBusy = false
                    if hum and hum.Parent then hum.AutoRotate = true end
                    return
                end
                local pred = ttCfg.Prediction and (ttVel[kRoot] and ttVel[kRoot].vel * 0.1 or Vector3.zero) or Vector3.zero
                local aimPos = kRoot.Position + pred
                if ttCfg.BackstabType == "Manual Look" then
                    root.CFrame = CFrame.lookAt(root.Position, Vector3.new(aimPos.X, root.Position.Y, aimPos.Z))
                else
                    local behind = aimPos - kRoot.CFrame.LookVector * 1.75
                    local desired = CFrame.lookAt(Vector3.new(behind.X, aimPos.Y, behind.Z), aimPos)
                    if ttCfg.BackstabType == "Lerp" then
                        root.CFrame = root.CFrame:Lerp(desired, 0.37)
                    else
                        root.CFrame = desired
                    end
                end
            end)
        end
    end
end
local function ttSyncConn()
    local need = ttCfg.AutoBackstab or ttCfg.GlideStab or ttCfg.KillerNoclip
    if need and not ttConn then ttConn = svc.Run.Heartbeat:Connect(ttStep)
    elseif not need and ttConn then ttConn:Disconnect(); ttConn = nil; table.clear(ttVel) end
end
secTT:Toggle({ Title = "Auto Backstab", Flag = "v1pr_tt_autoBackstab", Default = false, Callback = function(v) ttCfg.AutoBackstab = v; ttSyncConn() end })
secTT:Dropdown({ Title = "Backstab Type", Flag = "v1pr_tt_type", Values = { "Teleport", "Lerp", "Manual Look" }, Value = "Teleport", Callback = function(v) ttCfg.BackstabType = normOption(v) or "Teleport" end })
secTT:Slider({ Title = "Trigger Distance", Flag = "v1pr_tt_dist", Step = 1, Value = { Min = 3, Max = 30, Default = 8 }, Callback = function(v) ttCfg.MaxDist = tonumber(v) or 8 end })
secTT:Toggle({ Title = "Enable Prediction", Flag = "v1pr_tt_pred", Default = false, Callback = function(v) ttCfg.Prediction = v end })
secTT:Toggle({ Title = "GlideStab", Flag = "v1pr_tt_glide", Default = false, Callback = function(v) ttCfg.GlideStab = v; ttSyncConn() end })
secTT:Toggle({ Title = "Killer Noclip", Flag = "v1pr_tt_noclip", Default = false, Callback = function(v) ttCfg.KillerNoclip = v; ttSyncConn() end })

local secChance = tabSurv:Section({ Title = "Chance", Opened = true })
local chCfg = { ShootAim = false, Method = "HumanoidRoot Lock", LockTime = 1.2, Spin360 = false, AutoCoin = false }
local chAnimConn, chCharConn, chCoinLoop
local function chBindAnim(char)
    if chAnimConn then chAnimConn:Disconnect(); chAnimConn = nil end
    if not chCfg.ShootAim then return end
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local aimIds = {}
    pcall(function()
        local cfgM = safeRequire(findPath(svc.RS, "Assets", "Survivors", "Chance", "Config"))
        if cfgM and cfgM.Animations and cfgM.Animations.AimGun then aimIds[tostring(cfgM.Animations.AimGun):match("%d+") or ""] = true end
    end)
    chAnimConn = hum.AnimationPlayed:Connect(function(tr)
        if not chCfg.ShootAim then return end
        local id = tr.Animation and tostring(tr.Animation.AnimationId):match("%d+")
        local nameMatch = tr.Name:lower():find("aimgun") or tr.Name:lower():find("shoot")
        if (id and aimIds[id]) or nameMatch then
            task.spawn(function()
                local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if not root then return end
                if chCfg.Spin360 then
                    local t0 = tick()
                    local sc
                    sc = svc.Run.RenderStepped:Connect(function()
                        local el = tick() - t0
                        if el > 0.45 or not root.Parent then sc:Disconnect(); return end
                        root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, math.rad(360 * (el / 0.45)), 0)
                    end)
                    task.wait(0.45)
                end
                local tEnd = tick() + chCfg.LockTime
                while chCfg.ShootAim and tick() < tEnd and root.Parent do
                    local _, kr = survGetKiller(250)
                    if kr then
                        local flat = Vector3.new(kr.Position.X, root.Position.Y, kr.Position.Z)
                        if (flat - root.Position).Magnitude > 0.1 then
                            root.CFrame = CFrame.lookAt(root.Position, flat)
                        end
                        if chCfg.Method:find("Camera") and svc.WS.CurrentCamera then
                            svc.WS.CurrentCamera.CFrame = CFrame.lookAt(svc.WS.CurrentCamera.CFrame.Position, kr.Position)
                        end
                    end
                    svc.Run.RenderStepped:Wait()
                end
            end)
        end
    end)
end
secChance:Toggle({ Title = "Shoot Aim Helper", Flag = "v1pr_ch_shootAim", Default = false, Callback = function(v)
    chCfg.ShootAim = v
    if chCharConn then chCharConn:Disconnect(); chCharConn = nil end
    if v then
        if lp.Character then chBindAnim(lp.Character) end
        chCharConn = lp.CharacterAdded:Connect(function(c) task.wait(0.6); chBindAnim(c) end)
    else
        if chAnimConn then chAnimConn:Disconnect(); chAnimConn = nil end
    end
end })
secChance:Dropdown({ Title = "Chance Aim Method", Flag = "v1pr_ch_method", Values = { "HumanoidRoot Lock", "HumanoidRoot Lock + Camera Lock" }, Value = "HumanoidRoot Lock", Callback = function(v) chCfg.Method = normOption(v) or "HumanoidRoot Lock" end })
secChance:Slider({ Title = "Lock Aim (s)", Flag = "v1pr_ch_lock", Step = 0.1, Value = { Min = 0.5, Max = 2.0, Default = 1.2 }, Callback = function(v) chCfg.LockTime = tonumber(v) or 1.2 end })
secChance:Toggle({ Title = "Shoot 360 Spin", Flag = "v1pr_ch_spin", Default = false, Callback = function(v) chCfg.Spin360 = v end })
secChance:Toggle({ Title = "Auto Coin Flip", Flag = "v1pr_ch_coin", Default = false, Callback = function(v)
    chCfg.AutoCoin = v
    if chCoinLoop then task.cancel(chCoinLoop); chCoinLoop = nil end
    if v then
        chCoinLoop = task.spawn(function()
            while chCfg.AutoCoin do
                if lp.Character and lp.Character.Name == "Chance" then
                    local chLbl = gui and gui:FindFirstChild("MainUI") and gui.MainUI:FindFirstChild("AbilityContainer")
                        and gui.MainUI.AbilityContainer:FindFirstChild("Shoot") and gui.MainUI.AbilityContainer.Shoot:FindFirstChild("Charges")
                    if chLbl and chLbl.Text ~= "3" then fireSurvivorAbility("CoinFlip") end
                end
                task.wait(1.85)
            end
        end)
    end
end })

local secShed = tabSurv:Section({ Title = "Shedletsky", Opened = true })
local shCfg = { AutoSlash = false, Aimbot = false, Delay = 0.1, Dist = 12, TPBehind = false, TPDist = 3.5, Spin360 = false, Lunge = false }
local shConn, shLast, shBusy = nil, 0, false
local function shStep()
    if not shCfg.AutoSlash or shBusy then return end
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root or char.Name ~= "Shedletsky" or not survIsReady("Slash") then return end
    if (tick() - shLast) < shCfg.Delay then return end
    local _, kr = survGetKiller(shCfg.Dist)
    if not kr then return end
    shBusy = true; shLast = tick()
    if shCfg.TPBehind then
        local vel = kr.AssemblyLinearVelocity
        if vel.Magnitude > 100 then vel = Vector3.zero end
        local pred = kr.Position + vel * 0.12
        local behind = pred - kr.CFrame.LookVector * shCfg.TPDist
        root.CFrame = CFrame.lookAt(Vector3.new(behind.X, root.Position.Y, behind.Z), pred)
    elseif shCfg.Aimbot then
        root.CFrame = CFrame.lookAt(root.Position, Vector3.new(kr.Position.X, root.Position.Y, kr.Position.Z))
    end
    fireSurvivorAbility("Slash")
    if shCfg.Lunge and root.Parent then
        local dir = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
        if dir.Magnitude > 0 then root.AssemblyLinearVelocity = dir.Unit * 45 + Vector3.new(0, root.AssemblyLinearVelocity.Y, 0) end
    end
    if shCfg.Spin360 then
        task.delay(0.4, function()
            local t0 = tick()
            local sc
            sc = svc.Run.RenderStepped:Connect(function()
                if (tick() - t0) > 0.35 or not root.Parent then sc:Disconnect(); return end
                root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(28), 0)
            end)
        end)
    end
    task.delay(1.0, function() shBusy = false end)
end
secShed:Toggle({ Title = "Auto Slash", Flag = "v1pr_sh_auto", Default = false, Callback = function(v)
    shCfg.AutoSlash = v
    if v and not shConn then shConn = svc.Run.Heartbeat:Connect(shStep)
    elseif not v and shConn then shConn:Disconnect(); shConn = nil end
end })
secShed:Toggle({ Title = "Slash Aimbot", Flag = "v1pr_sh_aim", Default = false, Callback = function(v) shCfg.Aimbot = v end })
secShed:Slider({ Title = "Auto Slash Delay", Flag = "v1pr_sh_delay", Step = 0.05, Value = { Min = 0, Max = 3, Default = 0.1 }, Callback = function(v) shCfg.Delay = tonumber(v) or 0.1 end })
secShed:Slider({ Title = "Auto Slash Distance (studs)", Flag = "v1pr_sh_dist", Step = 1, Value = { Min = 3, Max = 30, Default = 12 }, Callback = function(v) shCfg.Dist = tonumber(v) or 12 end })
secShed:Toggle({ Title = "TP Slash Behind", Flag = "v1pr_sh_tp", Default = false, Callback = function(v) shCfg.TPBehind = v end })
secShed:Slider({ Title = "TP Behind Distance", Flag = "v1pr_sh_tpDist", Step = 0.5, Value = { Min = 1, Max = 10, Default = 3.5 }, Callback = function(v) shCfg.TPDist = tonumber(v) or 3.5 end })
secShed:Toggle({ Title = "Auto Slash 360", Flag = "v1pr_sh_360", Default = false, Callback = function(v) shCfg.Spin360 = v end })
secShed:Toggle({ Title = "Slash Lunge", Flag = "v1pr_sh_lunge", Default = false, Callback = function(v) shCfg.Lunge = v end })

local secDusk = tabSurv:Section({ Title = "Dusekkar & Survivor Utils", Opened = true })
local dkCfg = { PlasmaAim = false, Target = "Killer", Pred = 0.2, LMSAuto = false, LMS007 = "c00lgui", AutoInvis = false }
local dkConn, dkOrigGetPos, dkMouseHooked
local function dkBestTarget()
    local myChar = lp.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    local pool = {}
    if dkCfg.Target ~= "Survivor" and getTeamFolder("Killers") then
        for _, m in ipairs(getTeamFolder("Killers"):GetChildren()) do pool[#pool + 1] = m end
    end
    if dkCfg.Target ~= "Killer" and getTeamFolder("Survivors") then
        for _, m in ipairs(getTeamFolder("Survivors"):GetChildren()) do if m ~= myChar then pool[#pool + 1] = m end end
    end
    local best, bestD = nil, math.huge
    for _, m in ipairs(pool) do
        local mr = m:FindFirstChild("HumanoidRootPart")
        local mh = m:FindFirstChildOfClass("Humanoid")
        if mr and (not mh or mh.Health > 0) then
            local d = (mr.Position - myRoot.Position).Magnitude
            if d < bestD then bestD = d; best = mr end
        end
    end
    return best
end
local function installDusekkarHook()
    if dkMouseHooked or type(hookfunction) ~= "function" then return end
    local m = safeRequire(findPath(svc.RS, "Systems", "Player", "Miscellaneous", "GetPlayerMousePosition"))
    if type(m) == "table" and type(m.GetMousePos) == "function" then
        dkMouseHooked = true
        dkOrigGetPos = hookfunction(m.GetMousePos, function(...)
            if dkCfg.PlasmaAim and lp.Character and lp.Character.Name == "Dusekkar" then
                local tr = dkBestTarget()
                if tr then
                    local vel = tr.AssemblyLinearVelocity or Vector3.zero
                    return tr.Position + vel * dkCfg.Pred
                end
            end
            return dkOrigGetPos(...)
        end)
    end
end
secDusk:Toggle({ Title = "Plasma Beam Aim", Flag = "v1pr_dk_beam", Default = false, Callback = function(v)
    dkCfg.PlasmaAim = v
    if v then installDusekkarHook() end
    if v and not dkConn then
        dkConn = svc.Run.RenderStepped:Connect(function()
            local c = lp.Character
            if not dkCfg.PlasmaAim or not c or c.Name ~= "Dusekkar" then return end
            local hum = c:FindFirstChildOfClass("Humanoid")
            local root = c:FindFirstChild("HumanoidRootPart")
            if not hum or not root then return end
            local active = false
            for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
                local id = tr.Animation and tostring(tr.Animation.AnimationId):match("%d+")
                if id == "77894750279891" or id == "118933622288262" then active = true; break end
            end
            if active then
                local tr = dkBestTarget()
                if tr then
                    local p = tr.Position + tr.AssemblyLinearVelocity * dkCfg.Pred
                    root.CFrame = CFrame.lookAt(root.Position, Vector3.new(p.X, root.Position.Y, p.Z))
                    if svc.WS.CurrentCamera then svc.WS.CurrentCamera.CFrame = CFrame.lookAt(svc.WS.CurrentCamera.CFrame.Position, p + Vector3.new(0, 1.2, 0)) end
                end
            end
        end)
    elseif not v and dkConn then
        dkConn:Disconnect(); dkConn = nil
    end
end })
secDusk:Dropdown({ Title = "Plasma Aim Target", Flag = "v1pr_dk_target", Values = { "Killer", "Survivor", "Nearest" }, Value = "Killer", Callback = function(v) dkCfg.Target = normOption(v) or "Killer" end })
secDusk:Slider({ Title = "Beam Prediction (s)", Flag = "v1pr_dk_pred", Step = 0.05, Value = { Min = 0, Max = 1, Default = 0.2 }, Callback = function(v) dkCfg.Pred = tonumber(v) or 0.2 end })
local lmsLoop
secDusk:Toggle({ Title = "LMS Auto Ability (Noob / 007n7)", Flag = "v1pr_surv_lms", Default = false, Callback = function(v)
    dkCfg.LMSAuto = v
    if lmsLoop then task.cancel(lmsLoop); lmsLoop = nil end
    if v then
        lmsLoop = task.spawn(function()
            local fired = false
            while dkCfg.LMSAuto do
                local sf = getTeamFolder("Survivors")
                local list = sf and sf:GetChildren() or {}
                if #list == 1 and lp.Character == list[1] and not fired then
                    fired = true
                    if lp.Character.Name == "007n7" then fireSurvivorAbility(dkCfg.LMS007)
                    elseif lp.Character.Name == "Noob" then fireSurvivorAbility("Ghostburger") end
                elseif #list > 1 then
                    fired = false
                end
                task.wait(0.4)
            end
        end)
    end
end })
secDusk:Dropdown({ Title = "007n7 LMS Ability", Flag = "v1pr_surv_007", Values = { "c00lgui", "Clone" }, Value = "c00lgui", Callback = function(v) dkCfg.LMS007 = normOption(v) or "c00lgui" end })

end

do
local tabKillerPlus = win:Tab({ Title = "Killers +", Icon = "skull" })

local function kAttackName(name)
    if name == "Noli" then return "Stab"
    elseif name == "c00lkidd" then return "Punch"
    elseif name == "Sixer" then return "Carving Slash"
    else return "Slash" end
end

local function fireKillerAttack(kName)
    local atk = kAttackName(kName)
    local buf = buffer.fromstring(string.pack("<Bi4", 3, #atk) .. atk)
    local mods = svc.RS:FindFirstChild("Modules")
    local netF = mods and mods:FindFirstChild("Network")
    local inner = netF and netF:FindFirstChild("Network")
    local reNet = inner and inner:FindFirstChild("RemoteEvent")
    local reDir = netF and netF:FindFirstChild("RemoteEvent")
    if reNet then pcall(function() reNet:FireServer("UseActorAbility", { buf }) end) end
    if reDir then pcall(function() reDir:FireServer("UseActorAbility", atk) end) end
end

local function isLocalKillerRole()
    local c = lp.Character
    local kf = getTeamFolder("Killers")
    return c ~= nil and kf ~= nil and c:IsDescendantOf(kf)
end

local secM1 = tabKillerPlus:Section({ Title = "Auto M1 & Anti-Backstab", Opened = true })
local m1Cfg = { Enabled = false, FacingCheck = false, AutoLock = false, Method = "HRP + Camera Lock", Dist = 15, Pred = 0.1, Smooth = 0.08, Visualizer = false, AntiBackstab = false, AutoDodge = false, DodgeRadius = 18 }
local m1Conn, m1Last, m1LockEnd, m1Target, m1VisPart, m1VisConn = nil, 0, 0, nil, nil, nil

local function startAutoM1()
    if m1Conn then m1Conn:Disconnect(); m1Conn = nil end
    if not m1Cfg.Enabled then return end
    m1Conn = svc.Run.Heartbeat:Connect(function()
        if not isLocalKillerRole() then return end
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local sf = getTeamFolder("Survivors")
        if not root or not sf then return end
        local now = os.clock()
        if m1Cfg.AutoLock and now < m1LockEnd and m1Target and m1Target.Parent then
            local pred = m1Target.Position + (m1Target.AssemblyLinearVelocity or Vector3.zero) * m1Cfg.Pred
            if m1Cfg.Method:find("HRP") then
                root.CFrame = root.CFrame:Lerp(CFrame.lookAt(root.Position, Vector3.new(pred.X, root.Position.Y, pred.Z)), m1Cfg.Smooth)
            end
            if m1Cfg.Method:find("Camera") and svc.WS.CurrentCamera then
                svc.WS.CurrentCamera.CFrame = svc.WS.CurrentCamera.CFrame:Lerp(CFrame.lookAt(svc.WS.CurrentCamera.CFrame.Position, pred), m1Cfg.Smooth)
            end
        end
        if (now - m1Last) < 1.85 then return end
        local bestR, bestD = nil, m1Cfg.Dist
        for _, s in ipairs(sf:GetChildren()) do
            local sr = s:FindFirstChild("HumanoidRootPart")
            local sh = s:FindFirstChildOfClass("Humanoid")
            if sr and sh and sh.Health > 0 then
                local d = (sr.Position - root.Position).Magnitude
                if d <= bestD then bestD = d; bestR = sr end
            end
        end
        if bestR then
            if m1Cfg.FacingCheck then
                local flat = Vector3.new(bestR.Position.X - root.Position.X, 0, bestR.Position.Z - root.Position.Z)
                if flat.Magnitude > 0 and flat.Unit:Dot(Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit) < 0.4 then return end
            end
            m1Last = now
            fireKillerAttack(char.Name)
            if m1Cfg.AutoLock then m1Target = bestR; m1LockEnd = now + 0.65 end
        end
    end)
end

secM1:Toggle({ Title = "Enable Auto M1", Flag = "v1pr_kp_autoM1", Default = false, Callback = function(v) m1Cfg.Enabled = v; startAutoM1() end })
secM1:Toggle({ Title = "Facing Check", Flag = "v1pr_kp_m1Face", Default = false, Callback = function(v) m1Cfg.FacingCheck = v end })
secM1:Toggle({ Title = "Auto Lock On Attack", Flag = "v1pr_kp_m1Lock", Default = false, Callback = function(v) m1Cfg.AutoLock = v end })
secM1:Dropdown({ Title = "M1 Aim Method", Flag = "v1pr_kp_m1Method", Values = { "HRP", "Camera Lock", "HRP + Camera Lock" }, Value = "HRP + Camera Lock", Callback = function(v) m1Cfg.Method = normOption(v) or "HRP + Camera Lock" end })
secM1:Slider({ Title = "M1 Distance", Flag = "v1pr_kp_m1Dist", Step = 1, Value = { Min = 5, Max = 30, Default = 15 }, Callback = function(v) m1Cfg.Dist = tonumber(v) or 15 end })
secM1:Slider({ Title = "M1 Prediction", Flag = "v1pr_kp_m1Pred", Step = 0.05, Value = { Min = 0, Max = 1, Default = 0.1 }, Callback = function(v) m1Cfg.Pred = tonumber(v) or 0.1 end })
secM1:Slider({ Title = "M1 Smoothness", Flag = "v1pr_kp_m1Smooth", Step = 0.01, Value = { Min = 0.02, Max = 0.25, Default = 0.08 }, Callback = function(v) m1Cfg.Smooth = tonumber(v) or 0.08 end })
secM1:Toggle({ Title = "M1 Hitbox Visualizer", Flag = "v1pr_kp_m1Vis", Default = false, Callback = function(v)
    m1Cfg.Visualizer = v
    if m1VisConn then m1VisConn:Disconnect(); m1VisConn = nil end
    if m1VisPart then m1VisPart:Destroy(); m1VisPart = nil end
    if v then
        local p = Instance.new("Part")
        p.Name = "V1PR_M1Hitbox"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
        p.Material = Enum.Material.ForceField; p.Color = Color3.fromRGB(255, 60, 60); p.Transparency = 0.65
        p.Size = Vector3.new(4.5, 6, 7.5); p.Parent = svc.WS
        m1VisPart = p
        m1VisConn = svc.Run.RenderStepped:Connect(function()
            if not m1VisPart or not m1VisPart.Parent then return end
            local char = lp.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root or not isLocalKillerRole() then m1VisPart.Transparency = 1; return end
            m1VisPart.Transparency = 0.65
            m1VisPart.CFrame = root.CFrame * CFrame.new(0, 0, -2)
        end)
    end
end })

local absConns = {}
local DAGGER_SND = { ["99820161736138"] = true, ["86710781315432"] = true, ["144352131"] = true }
local DODGE_SND = { ["87259391926321"] = true, ["140703210927645"] = true, ["99820161736138"] = true, ["86710781315432"] = true, ["609342351"] = true }
local function bindAntiBackstabOrDodge()
    for _, c in ipairs(absConns) do pcall(function() c:Disconnect() end) end
    table.clear(absConns)
    if not m1Cfg.AntiBackstab and not m1Cfg.AutoDodge then return end
    local lastDodge = 0
    local function onSound(snd)
        if not snd:IsA("Sound") or not isLocalKillerRole() then return end
        local id = tostring(snd.SoundId):match("%d+")
        if not id then return end
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        if m1Cfg.AntiBackstab and DAGGER_SND[id] then
            local sf = getTeamFolder("Survivors")
            if sf then
                for _, sv in ipairs(sf:GetChildren()) do
                    if sv.Name:lower():find("twotime") then
                        local sr = sv:FindFirstChild("HumanoidRootPart")
                        if sr and (sr.Position - root.Position).Magnitude <= 14 then
                            hum.AutoRotate = false
                            root.CFrame = CFrame.lookAt(root.Position, Vector3.new(sr.Position.X, root.Position.Y, sr.Position.Z))
                            task.delay(0.18, function() if hum and hum.Parent then hum.AutoRotate = true end end)
                            break
                        end
                    end
                end
            end
        end
        if m1Cfg.AutoDodge and DODGE_SND[id] and (tick() - lastDodge) > 0.8 then
            local sf = getTeamFolder("Survivors")
            if sf then
                for _, sv in ipairs(sf:GetChildren()) do
                    local sr = sv:FindFirstChild("HumanoidRootPart")
                    if sr and (sr.Position - root.Position).Magnitude <= m1Cfg.DodgeRadius then
                        local ab = (char.Name == "Slasher" and "RagingPace") or (char.Name == "JohnDoe" and "404Error")
                        if ab then
                            lastDodge = tick()
                            local mods = svc.RS:FindFirstChild("Modules")
                            local re = mods and mods:FindFirstChild("Network") and mods.Network:FindFirstChild("Network") and mods.Network.Network:FindFirstChild("RemoteEvent")
                            local buf = buffer.fromstring(string.pack("<Bi4", 3, #ab) .. ab)
                            if re then pcall(function() re:FireServer("UseActorAbility", { buf }) end) end
                        end
                        break
                    end
                end
            end
        end
    end
    local function hookS(s)
        if not s:IsA("Sound") then return end
        absConns[#absConns + 1] = s.Played:Connect(function() onSound(s) end)
    end
    for _, d in ipairs(svc.WS:GetDescendants()) do if d:IsA("Sound") then hookS(d) end end
    absConns[#absConns + 1] = svc.WS.DescendantAdded:Connect(hookS)
end
secM1:Toggle({ Title = "Anti Backstab (Turn on Two Time)", Flag = "v1pr_kp_antiBS", Default = false, Callback = function(v) m1Cfg.AntiBackstab = v; bindAntiBackstabOrDodge() end })
secM1:Toggle({ Title = "Auto Raging Pace / 404 Dodge", Flag = "v1pr_kp_autoDodge", Default = false, Callback = function(v) m1Cfg.AutoDodge = v; bindAntiBackstabOrDodge() end })
secM1:Slider({ Title = "Auto Dodge Radius", Flag = "v1pr_kp_dodgeRad", Step = 1, Value = { Min = 5, Max = 40, Default = 18 }, Callback = function(v) m1Cfg.DodgeRadius = tonumber(v) or 18 end })

local secKChar = tabKillerPlus:Section({ Title = "Killer Specific Abilities", Opened = true })
local ckCfg = { Control = false, CustomSpeed = false, Speed = 90, TPHit = false, AntiCrash = false }
local ckCtrlConn, ckSpdConn, ckTpConn, ckHooked, ckAntiCol = nil, nil, nil, false, false

secKChar:Toggle({ Title = "c00lkidd Override Control", Flag = "v1pr_kp_ckCtrl", Default = false, Callback = function(v)
    ckCfg.Control = v
    if ckCtrlConn then ckCtrlConn:Disconnect(); ckCtrlConn = nil end
    if v then
        ckCtrlConn = svc.Run.Stepped:Connect(function()
            local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            local lv = root and root:FindFirstChildWhichIsA("LinearVelocity")
            local cam = svc.WS.CurrentCamera
            if lv and cam then
                lv.LineDirection = cam.CFrame.LookVector
                local f = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                if f.Magnitude > 0 then root.CFrame = CFrame.lookAt(root.Position, root.Position + f.Unit) end
            end
        end)
    end
end })
secKChar:Toggle({ Title = "c00lkidd Override Custom Speed", Flag = "v1pr_kp_ckSpdOn", Default = false, Callback = function(v)
    ckCfg.CustomSpeed = v
    if ckSpdConn then ckSpdConn:Disconnect(); ckSpdConn = nil end
    if v then
        ckSpdConn = svc.Run.Stepped:Connect(function()
            if lp.Character and lp.Character.Name == "c00lkidd" then
                local root = lp.Character:FindFirstChild("HumanoidRootPart")
                local lv = root and root:FindFirstChildWhichIsA("LinearVelocity")
                if lv then lv.LineVelocity = ckCfg.Speed end
            end
        end)
    end
end })
secKChar:Slider({ Title = "c00lkidd Override Speed", Flag = "v1pr_kp_ckSpd", Step = 5, Value = { Min = 30, Max = 150, Default = 90 }, Callback = function(v) ckCfg.Speed = tonumber(v) or 90 end })
secKChar:Toggle({ Title = "c00lkidd Override TP Hit", Flag = "v1pr_kp_ckTP", Default = false, Callback = function(v)
    ckCfg.TPHit = v
    if ckTpConn then ckTpConn:Disconnect(); ckTpConn = nil end
    if v then
        local lastTp = 0
        ckTpConn = svc.Run.Heartbeat:Connect(function()
            if not isLocalKillerRole() or (os.clock() - lastTp) < 0.35 then return end
            local char = lp.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local sf = getTeamFolder("Survivors")
            if not hum or not root or not sf or hum.WalkSpeed < 45 then return end
            local best, bestD = nil, 30
            for _, s in ipairs(sf:GetChildren()) do
                local sr = s:FindFirstChild("HumanoidRootPart")
                local sh = s:FindFirstChildOfClass("Humanoid")
                if sr and sh and sh.Health > 0 then
                    local d = (sr.Position - root.Position).Magnitude
                    if d < bestD then bestD = d; best = sr end
                end
            end
            if best then
                lastTp = os.clock()
                local behind = best.Position - best.CFrame.LookVector * 3
                root.CFrame = CFrame.lookAt(Vector3.new(behind.X, root.Position.Y, behind.Z), best.Position)
            end
        end)
    end
end })

local rpEnabled, rpMult, rpOrigSpeed, rpHooked = false, 1.2, nil, false
local function ensureSlasherRPHook()
    if rpHooked or type(hookfunction) ~= "function" then return end
    local beh = safeRequire(findPath(svc.RS, "Assets", "Killers", "Slasher", "Behavior"))
    if beh and beh.Abilities and beh.Abilities.RagingPace and type(beh.Abilities.RagingPace.Callback) == "function" then
        rpHooked = true
        local orig
        orig = hookfunction(beh.Abilities.RagingPace.Callback, function(actor, ...)
            if actor and actor.Config and actor.Config.Speed then
                if rpOrigSpeed == nil then rpOrigSpeed = actor.Config.EnragedSpeed end
                if rpEnabled then
                    actor.Config.EnragedSpeed = actor.Config.Speed * rpMult
                elseif rpOrigSpeed ~= nil then
                    actor.Config.EnragedSpeed = rpOrigSpeed
                end
            end
            return orig(actor, ...)
        end)
    end
end
secKChar:Toggle({ Title = "Slasher Custom Raging Pace Speed", Desc = "OFF by default so Raging Pace stays normal speed", Flag = "v1pr_kp_rpOn", Default = false, Callback = function(v)
    rpEnabled = (v == true)
    if rpEnabled then ensureSlasherRPHook() end
end })
secKChar:Slider({ Title = "Raging Pace Speed Multiplier", Flag = "v1pr_kp_rpMult", Step = 0.05, Value = { Min = 1.0, Max = 3.0, Default = 1.2 }, Callback = function(v) rpMult = tonumber(v) or 1.2 end })

local noliCfg = { RushControl = false, AntiCrash = false, DashSpeed = 90, AutoNova = false }
local noliRushHooked, noliAntiCrashHooked, novaConn = false, false, nil
secKChar:Toggle({ Title = "Noli Rush Control", Flag = "v1pr_kp_noliRush", Default = false, Callback = function(v)
    noliCfg.RushControl = v
    pcall(function() svc.Run:UnbindFromRenderStep("V1PR_NoliRush") end)
    if v then
        svc.Run:BindToRenderStep("V1PR_NoliRush", Enum.RenderPriority.Camera.Value + 2, function()
            local c = lp.Character
            if not c or c.Name ~= "Noli" then return end
            local st = c:GetAttribute("VoidRushState")
            if st ~= "Dashing" then return end
            local root = c:FindFirstChild("HumanoidRootPart")
            local cam = svc.WS.CurrentCamera
            if root and cam then
                local flat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                if flat.Magnitude > 0.01 then
                    local dir = flat.Unit
                    root.CFrame = CFrame.new(root.Position, root.Position + dir)
                    root.AssemblyLinearVelocity = Vector3.new(dir.X * noliCfg.DashSpeed, root.AssemblyLinearVelocity.Y, dir.Z * noliCfg.DashSpeed)
                end
            end
        end)
    end
end })
secKChar:Slider({ Title = "Noli Dash Speed", Flag = "v1pr_kp_noliSpd", Step = 5, Value = { Min = 50, Max = 200, Default = 90 }, Callback = function(v) noliCfg.DashSpeed = tonumber(v) or 90 end })
secKChar:Toggle({ Title = "Noli Rush Anti Crash", Flag = "v1pr_kp_noliAC", Default = false, Callback = function(v)
    noliCfg.AntiCrash = v
    if v and not noliAntiCrashHooked and type(hookfunction) == "function" then
        local netMod = getNetwork()
        if netMod and type(netMod.FireServerConnection) == "function" then
            noliAntiCrashHooked = true
            local orig
            orig = hookfunction(netMod.FireServerConnection, function(self, name, kind, ...)
                if noliCfg.AntiCrash and name == lp.Name .. "VoidRushCollision" and select(1, ...) ~= nil then
                    return nil
                end
                return orig(self, name, kind, ...)
            end)
        end
    end
end })
secKChar:Toggle({ Title = "Noli Auto Detonate Nova", Flag = "v1pr_kp_autoNova", Default = false, Callback = function(v)
    noliCfg.AutoNova = v
    if novaConn then novaConn:Disconnect(); novaConn = nil end
    if v then
        local projRep = safeRequire(findPath(svc.RS, "Systems", "Player", "Game", "ProjectileReplication"))
        local det = {}
        novaConn = svc.Run.Heartbeat:Connect(function()
            if not noliCfg.AutoNova or not projRep or not projRep.Projectiles then return end
            local sf = getTeamFolder("Survivors")
            if not sf then return end
            for id, p in pairs(projRep.Projectiles) do
                if not det[id] and (p.Running ~= false or p.State == "Running") then
                    local pos = (p.Model and p.Model.Parent and p.Model:GetPivot().Position) or (typeof(p.CFrame) == "CFrame" and p.CFrame.Position)
                    if pos then
                        local name = p.Model and p.Model.Name:lower() or ""
                        if name:find("nova") or name:find("star") or name:find("void") then
                            for _, s in ipairs(sf:GetChildren()) do
                                local sr = s:FindFirstChild("HumanoidRootPart")
                                if sr and (sr.Position - pos).Magnitude <= 10 then
                                    det[id] = true
                                    fireKillerAttack("Noli")
                                    local mods = svc.RS:FindFirstChild("Modules")
                                    local re = mods and mods:FindFirstChild("Network") and mods.Network:FindFirstChild("Network") and mods.Network.Network:FindFirstChild("RemoteEvent")
                                    local nb = buffer.fromstring(string.pack("<Bi4", 3, 4) .. "Nova")
                                    if re then pcall(function() re:FireServer("UseActorAbility", { nb }) end) end
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
end })

local jdSpinOn, jdSpinSpd, jdHooked = false, 20, false
secKChar:Toggle({ Title = "John Doe Corrupt Energy Spin Aim", Flag = "v1pr_kp_jdSpin", Default = false, Callback = function(v)
    jdSpinOn = v
    if v and not jdHooked and type(hookfunction) == "function" then
        local beh = safeRequire(findPath(svc.RS, "Assets", "Killers", "JohnDoe", "Behavior"))
        if beh and beh.Abilities and beh.Abilities.CorruptEnergy and type(beh.Abilities.CorruptEnergy.Callback) == "function" then
            jdHooked = true
            local orig
            orig = hookfunction(beh.Abilities.CorruptEnergy.Callback, function(actor, ...)
                if jdSpinOn then
                    task.spawn(function()
                        local t0 = tick()
                        local sc
                        sc = svc.Run.RenderStepped:Connect(function()
                            local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                            if not jdSpinOn or (tick() - t0) > 2.6 or not root then sc:Disconnect(); return end
                            root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(jdSpinSpd), 0)
                        end)
                    end)
                end
                return orig(actor, ...)
            end)
        end
    end
end })
secKChar:Slider({ Title = "John Doe Spin Speed", Flag = "v1pr_kp_jdSpinSpd", Step = 5, Value = { Min = 10, Max = 100, Default = 20 }, Callback = function(v) jdSpinSpd = tonumber(v) or 20 end })

end

do
local tabAim = win:Tab({ Title = "Aimbot", Icon = "crosshair" })

local secSilent = tabAim:Section({ Title = "Silent Aim", Opened = true })
local silentCfg = { Enabled = false, Targets = {}, LeadTime = 0.15, Hooked = false }
local origMouseGet

local function silentPickTarget()
    local isKiller = false
    local kf = getTeamFolder("Killers")
    if lp.Character and kf and lp.Character:IsDescendantOf(kf) then isKiller = true end
    local folder = isKiller and getTeamFolder("Survivors") or kf
    if not folder or not lp.Character or not lp.Character:FindFirstChild("HumanoidRootPart") then return nil end
    local myPos = lp.Character.HumanoidRootPart.Position
    local best, bestD = nil, math.huge
    for _, m in ipairs(folder:GetChildren()) do
        local mr = m:FindFirstChild("HumanoidRootPart")
        local mh = m:FindFirstChildOfClass("Humanoid")
        if mr and (not mh or mh.Health > 0) then
            local d = (mr.Position - myPos).Magnitude
            if d < bestD then bestD = d; best = mr end
        end
    end
    return best
end

local function ensureSilentHook()
    if silentCfg.Hooked or type(hookfunction) ~= "function" then return end
    local mod = safeRequire(findPath(svc.RS, "Systems", "Player", "Miscellaneous", "GetPlayerMousePosition"))
    if type(mod) == "table" and type(mod.GetMousePos) == "function" then
        silentCfg.Hooked = true
        origMouseGet = hookfunction(mod.GetMousePos, function(...)
            if silentCfg.Enabled then
                local cname = lp.Character and (lp.Character:GetAttribute("CharacterName") or lp.Character.Name) or ""
                local abMap = {
                    Noli = "Void Star", c00lkidd = "Corrupt Nature", Sixer = "Infernal Cry",
                    Nosferatu = "Hunter's Feast", JaneDoe = "Crystal Pitch", Dusekkar = "Plasma Beam",
                }
                local wanted = abMap[cname]
                if wanted and silentCfg.Targets[wanted] then
                    local tr = silentPickTarget()
                    if tr then return tr.Position + (tr.AssemblyLinearVelocity or Vector3.zero) * (silentCfg.LeadTime + getPingSeconds() * 0.5) end
                end
            end
            return origMouseGet(...)
        end)
    end
end

secSilent:Dropdown({
    Title = "Aim Target Abilities", Flag = "v1pr_aim_silentList",
    Values = { "Void Star", "Corrupt Nature", "Infernal Cry", "Hunter's Feast", "Crystal Pitch", "Plasma Beam" },
    Multi = true, AllowNone = true, Value = {},
    Callback = function(sel)
        local map = {}
        if type(sel) == "table" then
            for k, v in pairs(sel) do
                if type(k) == "number" and type(v) == "string" then map[v] = true
                elseif v == true then map[k] = true end
            end
        end
        silentCfg.Targets = map
    end
})
secSilent:Toggle({ Title = "Enable Silent Aim", Flag = "v1pr_aim_silentOn", Default = false, Callback = function(v) silentCfg.Enabled = v; if v then ensureSilentHook() end end })
secSilent:Slider({ Title = "Silent Aim Lead (ms)", Flag = "v1pr_aim_silentLead", Step = 10, Value = { Min = 0, Max = 500, Default = 150 }, Callback = function(v) silentCfg.LeadTime = (tonumber(v) or 150) / 1000 end })

local secManual = tabAim:Section({ Title = "Manual Aimbot", Opened = true })
local aimCfg = {
    Enabled = false, Method = "HumanoidRoot Lock + Camera Lock", TargetType = "Auto",
    AimPart = "HumanoidRootPart", WallCheck = false, SingleTarget = false,
    MaxDist = 200, Pred = 0.12, PingComp = true, Smooth = 35,
}
local aimConn, lockedPart = nil, nil
local aimToggleRef

local function acquireManualTarget(myChar, myRoot, cam)
    local folder
    if aimCfg.TargetType == "Auto" then
        local kf = getTeamFolder("Killers")
        local isK = kf and myChar:IsDescendantOf(kf)
        folder = isK and getTeamFolder("Survivors") or kf
    else
        folder = getTeamFolder(aimCfg.TargetType)
    end
    if not folder then return nil end
    local best, bestD = nil, aimCfg.MaxDist
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { myChar, cam }
    for _, m in ipairs(folder:GetChildren()) do
        if m ~= myChar then
            local part = m:FindFirstChild(aimCfg.AimPart) or m:FindFirstChild("HumanoidRootPart")
            local hum = m:FindFirstChildOfClass("Humanoid")
            if part and (not hum or hum.Health > 0) then
                local d = (part.Position - myRoot.Position).Magnitude
                if d <= bestD then
                    local okVis = true
                    if aimCfg.WallCheck then
                        local hit = svc.WS:Raycast(cam.CFrame.Position, (part.Position - cam.CFrame.Position), rp)
                        if hit and not hit.Instance:IsDescendantOf(m) then okVis = false end
                    end
                    if okVis then bestD = d; best = part end
                end
            end
        end
    end
    return best
end

local function toggleAimbotLoop(on)
    aimCfg.Enabled = (on == true)
    if aimConn then aimConn:Disconnect(); aimConn = nil end
    lockedPart = nil
    if not aimCfg.Enabled then return end
    aimConn = svc.Run.Heartbeat:Connect(function(dt)
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local cam = svc.WS.CurrentCamera
        if not root or not hum or hum.Health <= 0 or not cam or AimSafe.locked(char, hum, root) then return end
        local targ = lockedPart
        if not aimCfg.SingleTarget or not targ or not targ.Parent or (targ.Position - root.Position).Magnitude > aimCfg.MaxDist then
            targ = acquireManualTarget(char, root, cam)
            lockedPart = aimCfg.SingleTarget and targ or nil
        end
        if not targ then return end
        local lead = aimCfg.Pred + (aimCfg.PingComp and getPingSeconds() * 0.5 or 0)
        local aimPos = targ.Position + (targ.AssemblyLinearVelocity or Vector3.zero) * lead
        local a = 1 - math.exp(-math.max(dt, 0.004) / math.clamp(aimCfg.Smooth / 100 * 0.6, 0.015, 0.6))
        if aimCfg.Method:find("Camera") then
            cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, aimPos), a)
        end
        if aimCfg.Method:find("HumanoidRoot") then
            local flat = Vector3.new(aimPos.X - root.Position.X, 0, aimPos.Z - root.Position.Z)
            if flat.Magnitude > 0.05 then
                root.CFrame = root.CFrame:Lerp(CFrame.lookAt(root.Position, root.Position + flat.Unit), a)
            end
        end
    end)
end

aimToggleRef = secManual:Toggle({ Title = "Enable Aimbot", Flag = "v1pr_aim_manOn", Default = false, Callback = toggleAimbotLoop })
secManual:Keybind({ Title = "Aimbot Toggle Key", Flag = "v1pr_aim_key", Value = "Q", Callback = function()
    local nextVal = not aimCfg.Enabled
    if aimToggleRef and aimToggleRef.Set then pcall(function() aimToggleRef:Set(nextVal) end) end
    toggleAimbotLoop(nextVal)
end })
secManual:Dropdown({ Title = "Aim Method", Flag = "v1pr_aim_method", Values = { "Camera Lock", "HumanoidRoot Lock", "HumanoidRoot Lock + Camera Lock" }, Value = aimCfg.Method, Callback = function(v) aimCfg.Method = normOption(v) or aimCfg.Method end })
secManual:Dropdown({ Title = "Target Type", Flag = "v1pr_aim_targType", Values = { "Auto", "Killers", "Survivors" }, Value = "Auto", Callback = function(v) aimCfg.TargetType = normOption(v) or "Auto"; lockedPart = nil end })
secManual:Dropdown({ Title = "Aim Part", Flag = "v1pr_aim_part", Values = { "HumanoidRootPart", "Head", "Torso" }, Value = "HumanoidRootPart", Callback = function(v) aimCfg.AimPart = normOption(v) or "HumanoidRootPart" end })
secManual:Toggle({ Title = "Wall Check", Flag = "v1pr_aim_wall", Default = false, Callback = function(v) aimCfg.WallCheck = v end })
secManual:Toggle({ Title = "Single Target Mode", Flag = "v1pr_aim_single", Default = false, Callback = function(v) aimCfg.SingleTarget = v; if not v then lockedPart = nil end end })
secManual:Slider({ Title = "Max Distance", Flag = "v1pr_aim_dist", Step = 5, Value = { Min = 10, Max = 500, Default = 200 }, Callback = function(v) aimCfg.MaxDist = tonumber(v) or 200 end })
secManual:Slider({ Title = "Prediction (s)", Flag = "v1pr_aim_pred", Step = 0.02, Value = { Min = 0, Max = 1, Default = 0.12 }, Callback = function(v) aimCfg.Pred = tonumber(v) or 0.12 end })
secManual:Toggle({ Title = "Ping Prediction", Flag = "v1pr_aim_ping", Default = true, Callback = function(v) aimCfg.PingComp = v end })
secManual:Slider({ Title = "Smoothness", Flag = "v1pr_aim_smooth", Step = 1, Value = { Min = 1, Max = 100, Default = 35 }, Callback = function(v) aimCfg.Smooth = tonumber(v) or 35 end })

end

do
local tabAntis = win:Tab({ Title = "Antis", Icon = "shield-off" })
local secPlayerAntis = tabAntis:Section({ Title = "Player & Status Protections", Opened = true })
local secMapAntis    = tabAntis:Section({ Title = "Map & Hazard Antis", Opened = true })

local antiState = {
    FallSlow = false, NoAbSlow = false, AntiKB = false, AntiPull = false,
    Doors = false, Trail = false, Spikes = false, Puddle = false,
    FakeGen = false, FakeNoli = false, Clone007 = false, AntiInvis = false,
}
local effectBlocked, effectHooked = {}, {}
local function hookStatusEffect(id)
    if effectHooked[id] then return end
    local seFolder = findPath(svc.RS, "Schematics", "StatusEffects")
    if not seFolder then return end
    local mod = seFolder:FindFirstChild(id)
    if not mod then
        for _, sub in ipairs({ "KillerExclusive", "SurvivorExclusive", "EventExclusive" }) do
            local sf = seFolder:FindFirstChild(sub)
            if sf and sf:FindFirstChild(id) then mod = sf[id]; break end
        end
    end
    local tbl = safeRequire(mod)
    if type(tbl) == "table" then
        effectHooked[id] = true
        for k, fn in pairs(tbl) do
            if type(fn) == "function" then
                tbl[k] = function(...)
                    if effectBlocked[id] then return end
                    return fn(...)
                end
            end
        end
    end
end

local DEBUFF_LIST = { "Bleeding", "Nausea", "Blindness", "Confusion", "Hacked", "Glitched", "Corrupted", "Hallucination", "Oblivious", "Subspaced", "Exhausted", "Fatigue", "Slateskin", "Burning" }
secPlayerAntis:Dropdown({
    Title = "Anti Debuffs", Flag = "v1pr_anti_debuffs",
    Values = DEBUFF_LIST, Multi = true, AllowNone = true, Value = {},
    Callback = function(sel)
        local active = {}
        if type(sel) == "table" then
            for k, v in pairs(sel) do
                if type(k) == "number" and type(v) == "string" then active[v] = true
                elseif v == true then active[k] = true end
            end
        end
        for _, id in ipairs(DEBUFF_LIST) do
            effectBlocked[id] = (active[id] == true)
            if effectBlocked[id] then hookStatusEffect(id) end
        end
    end
})

secPlayerAntis:Toggle({ Title = "Anti Slowness", Flag = "v1pr_anti_slow", Default = false, Callback = function(v) effectBlocked["Slowness"] = v; if v then hookStatusEffect("Slowness") end end })
secPlayerAntis:Toggle({ Title = "Anti Stunned", Desc = "OFF by default so killer stuns stay normal", Flag = "v1pr_anti_stun", Default = false, Callback = function(v) effectBlocked["Stunned"] = v; if v then hookStatusEffect("Stunned") end end })

local fallLoop
secPlayerAntis:Toggle({ Title = "Anti Fall Slowness", Flag = "v1pr_anti_fall", Default = false, Callback = function(v)
    antiState.FallSlow = v
    if fallLoop then task.cancel(fallLoop); fallLoop = nil end
    if lp.Character then pcall(function() lp.Character:SetAttribute("NoFallSlow", v) end) end
    if v then
        fallLoop = task.spawn(function()
            while antiState.FallSlow do
                if lp.Character and lp.Character:GetAttribute("NoFallSlow") ~= true then
                    lp.Character:SetAttribute("NoFallSlow", true)
                end
                task.wait(0.6)
            end
        end)
    end
end })

local abSlowConn
secPlayerAntis:Toggle({ Title = "No Slowdown From Abilities", Desc = "Survivor-only, ignores Stunned/Killer", Flag = "v1pr_anti_abSlow", Default = false, Callback = function(v)
    antiState.NoAbSlow = v
    if abSlowConn then abSlowConn:Disconnect(); abSlowConn = nil end
    if v then
        local t0 = 0
        abSlowConn = svc.Run.Heartbeat:Connect(function(dt)
            t0 = t0 + dt
            if t0 < 0.2 then return end
            t0 = 0
            local c = lp.Character
            local kf = getTeamFolder("Killers")
            if not c or (kf and c:IsDescendantOf(kf)) then return end
            if c:GetAttribute("Stunned") == true then return end
            for _, folderName in ipairs({ "SpeedMultipliers", "SpeedCapMultipliers" }) do
                local f = c:FindFirstChild(folderName)
                if f then
                    for _, nv in ipairs(f:GetChildren()) do
                        if nv:IsA("NumberValue") and nv.Value < 1 then nv.Value = 1 end
                    end
                end
            end
        end)
    end
end })

local kbConns = {}
secPlayerAntis:Toggle({ Title = "Anti Knockback / Pull", Flag = "v1pr_anti_kb", Default = false, Callback = function(v)
    antiState.AntiKB = v
    for _, c in ipairs(kbConns) do pcall(function() c:Disconnect() end) end
    table.clear(kbConns)
    if v then
        local function watch(char)
            local r = char and char:WaitForChild("HumanoidRootPart", 5)
            if not r then return end
            kbConns[#kbConns + 1] = r.ChildAdded:Connect(function(ch)
                if not antiState.AntiKB then return end
                task.wait()
                if ch.Parent and ch.Name ~= "V1PR_HDT" and (ch:IsA("BodyVelocity") or ch:IsA("BodyPosition") or ch:IsA("BodyAngularVelocity")) then
                    ch:Destroy()
                end
            end)
        end
        if lp.Character then watch(lp.Character) end
        kbConns[#kbConns + 1] = lp.CharacterAdded:Connect(watch)
    end
end })

local invisConns, invisLoop = {}, nil
secPlayerAntis:Toggle({ Title = "Anti Invisible Players", Flag = "v1pr_anti_invis", Default = false, Callback = function(v)
    antiState.AntiInvis = v
    for _, c in ipairs(invisConns) do pcall(function() c:Disconnect() end) end
    table.clear(invisConns)
    if invisLoop then task.cancel(invisLoop); invisLoop = nil end
    if v then
        local function reveal(c)
            if not c or c:GetAttribute("InvisibilityTransparency") == nil then return end
            for _, d in ipairs(c:GetDescendants()) do
                if (d:IsA("BasePart") and d.Name ~= "HumanoidRootPart") or d:IsA("Decal") then
                    if d.Transparency > 0 and d.Transparency < 1 then d.Transparency = 0 end
                end
            end
        end
        local function watchPlayer(p)
            if p == lp then return end
            if p.Character then
                reveal(p.Character)
                invisConns[#invisConns + 1] = p.Character:GetAttributeChangedSignal("InvisibilityTransparency"):Connect(function()
                    if antiState.AntiInvis and p.Character then reveal(p.Character) end
                end)
            end
            invisConns[#invisConns + 1] = p.CharacterAdded:Connect(function(c)
                task.wait(0.2)
                if antiState.AntiInvis then
                    reveal(c)
                    invisConns[#invisConns + 1] = c:GetAttributeChangedSignal("InvisibilityTransparency"):Connect(function()
                        if antiState.AntiInvis then reveal(c) end
                    end)
                end
            end)
        end
        for _, p in ipairs(svc.Players:GetPlayers()) do watchPlayer(p) end
        invisConns[#invisConns + 1] = svc.Players.PlayerAdded:Connect(watchPlayer)
        invisLoop = task.spawn(function()
            while antiState.AntiInvis do
                for _, p in ipairs(svc.Players:GetPlayers()) do
                    if p ~= lp and p.Character then reveal(p.Character) end
                end
                task.wait(0.4)
            end
        end)
    end
end })

local mapAntiConns, antiDoorCache, fakeNoliLoop = {}, {}, nil
local function purgeFakeNolis()
    local kf = getTeamFolder("Killers")
    if kf then
        local nolis = {}
        for _, ch in ipairs(kf:GetChildren()) do
            if ch:IsA("Model") then
                local ln = ch.Name:lower()
                if ln == "fake noli" or ln == "fakenoli" or ln == "noliclone" or ln == "hallucination" then
                    pcall(function() ch:Destroy() end)
                elseif ch.Name == "Noli" then
                    nolis[#nolis + 1] = ch
                    local hall = ch:FindFirstChild("Hallucination")
                    if hall then pcall(function() hall:Destroy() end) end
                end
            end
        end
        if #nolis > 1 then
            local realCount = 0
            for _, m in ipairs(nolis) do
                if svc.Players:GetPlayerFromCharacter(m) then realCount = realCount + 1 end
            end
            if realCount > 0 then
                for _, m in ipairs(nolis) do
                    if not svc.Players:GetPlayerFromCharacter(m) then
                        pcall(function() m:Destroy() end)
                    end
                end
            else
                for i = 2, #nolis do
                    pcall(function() nolis[i]:Destroy() end)
                end
            end
        end
    end
    local ig = getIngame()
    if ig then
        for _, ch in ipairs(ig:GetChildren()) do
            local ln = ch.Name:lower()
            if ln == "fake noli" or ln == "fakenoli" or ln == "noliclone" or ln == "hallucination" then
                pcall(function() ch:Destroy() end)
            end
        end
    end
end

local function restoreKillerDoors()
    for p, wasCol in pairs(antiDoorCache) do
        if p and p.Parent then pcall(function() p.CanCollide = wasCol end) end
    end
    table.clear(antiDoorCache)
end

local function rebuildMapAntiWatchers()
    for _, c in ipairs(mapAntiConns) do pcall(function() c:Disconnect() end) end
    table.clear(mapAntiConns)
    if fakeNoliLoop then task.cancel(fakeNoliLoop); fakeNoliLoop = nil end
    if not antiState.Doors then restoreKillerDoors() end
    local function handleObj(obj)
        if not obj or not obj.Parent then return end
        local nm = obj.Name
        local ln = nm:lower()
        if antiState.Trail and nm:sub(-12) == "JohnDoeTrail" then pcall(function() obj:Destroy() end) end
        if antiState.Spikes and (nm == "Spike" or nm == "SpikeCollision") then pcall(function() obj:Destroy() end) end
        if antiState.FakeGen and (ln == "fakegenerator" or ln == "fake generator" or ln == "fakegen") then pcall(function() obj:Destroy() end) end
        if antiState.FakeNoli then
            if ln == "fake noli" or ln == "fakenoli" or ln == "noliclone" or ln == "hallucination" then
                pcall(function() obj:Destroy() end)
            elseif nm == "Noli" and obj:IsA("Model") then
                task.defer(purgeFakeNolis)
            end
        end
        if antiState.Clone007 and obj:IsA("Model") and (nm == "007n7" or nm == "CloneModel" or ln == "007n7clone") then
            if not svc.Players:GetPlayerFromCharacter(obj) then
                pcall(function() obj:Destroy() end)
            end
        end
        if antiState.Puddle then
            if obj:IsA("BasePart") and (nm == "Shadow" or nm:sub(-6) == "Puddle" or ln == "digitalfootprint" or ln:find("puddle", 1, true) ~= nil) then
                obj.CanTouch = false
            elseif obj:IsA("Folder") or obj:IsA("Model") then
                if ln == "shadows" or ln == "puddles" or ln == "johndoeshadows" or ln == "bloodpuddles" then
                    for _, bp in ipairs(obj:GetDescendants()) do
                        if bp:IsA("BasePart") then pcall(function() bp.CanTouch = false end) end
                    end
                end
            end
        end
        if antiState.Doors and obj:IsA("BasePart") then
            if obj:FindFirstAncestor("KillerDoors") or obj:FindFirstAncestor("KillerDoor") or obj:FindFirstAncestor("KillerOnly") or obj:FindFirstAncestor("KillerBoundary") then
                if antiDoorCache[obj] == nil then antiDoorCache[obj] = obj.CanCollide end
                obj.CanCollide = false
            end
        end
    end
    local any = antiState.Trail or antiState.Spikes or antiState.FakeGen or antiState.FakeNoli or antiState.Clone007 or antiState.Puddle or antiState.Doors
    if not any then return end
    if antiState.FakeNoli then
        purgeFakeNolis()
        local kf = getTeamFolder("Killers")
        if kf then
            mapAntiConns[#mapAntiConns + 1] = kf.ChildAdded:Connect(function() task.defer(purgeFakeNolis) end)
            mapAntiConns[#mapAntiConns + 1] = kf.DescendantAdded:Connect(function(d)
                if d.Name == "Hallucination" or d.Name == "FakeNoli" or d.Name == "Fake Noli" then
                    pcall(function() d:Destroy() end)
                end
            end)
        end
        fakeNoliLoop = task.spawn(function()
            while antiState.FakeNoli do
                purgeFakeNolis()
                task.wait(0.25)
            end
        end)
    end
    for _, d in ipairs(svc.WS:GetDescendants()) do handleObj(d) end
    mapAntiConns[#mapAntiConns + 1] = svc.WS.DescendantAdded:Connect(function(d)
        task.defer(function() if d and d.Parent then handleObj(d) end end)
    end)
end

secMapAntis:Toggle({ Title = "Disable Killer Door Collision", Flag = "v1pr_anti_doors", Default = false, Callback = function(v) antiState.Doors = v; rebuildMapAntiWatchers() end })
secMapAntis:Toggle({ Title = "Delete John Doe Trail", Flag = "v1pr_anti_trail", Default = false, Callback = function(v) antiState.Trail = v; rebuildMapAntiWatchers() end })
secMapAntis:Toggle({ Title = "Delete John Doe Spikes", Flag = "v1pr_anti_spikes", Default = false, Callback = function(v) antiState.Spikes = v; rebuildMapAntiWatchers() end })
secMapAntis:Toggle({ Title = "Walkable John Doe / Nos Puddle", Flag = "v1pr_anti_puddle", Default = false, Callback = function(v) antiState.Puddle = v; rebuildMapAntiWatchers() end })
secMapAntis:Toggle({ Title = "Anti Fake Generators", Flag = "v1pr_anti_fakeGen", Default = false, Callback = function(v) antiState.FakeGen = v; rebuildMapAntiWatchers() end })
secMapAntis:Toggle({ Title = "Anti Fake Noli", Flag = "v1pr_anti_fakeNoli", Default = false, Callback = function(v) antiState.FakeNoli = v; rebuildMapAntiWatchers() end })
secMapAntis:Toggle({ Title = "Anti Clone 007n7", Flag = "v1pr_anti_clone007", Default = false, Callback = function(v) antiState.Clone007 = v; rebuildMapAntiWatchers() end })

end

do
local tabItems = win:Tab({ Title = "Items", Icon = "package" })
local secPickup = tabItems:Section({ Title = "Auto Pickup & Reach", Opened = true })
local secItemAct = tabItems:Section({ Title = "Item Actions", Opened = true })

local itCfg = { AutoPickup = false, InfBackpack = false, Reach = false, ReachDist = 20, Fling = false }
local itPickConn, itFlingConn, itReachOrig = nil, nil, {}

local function firePromptSafe(pr)
    if typeof(fireproximityprompt) == "function" then
        pcall(fireproximityprompt, pr, 1)
    end
end

local function dropItemTool(tool)
    local netMod = getNetwork()
    if netMod and type(netMod.FireServerConnection) == "function" then
        pcall(function() netMod:FireServerConnection("DropItem", "REMOTE_EVENT", tool) end)
    end
end

local function syncPickupLoop()
    if itPickConn then itPickConn:Disconnect(); itPickConn = nil end
    if not itCfg.AutoPickup and not itCfg.InfBackpack then return end
    local acc, cdMap = 0, setmetatable({}, { __mode = "k" })
    local reg = svc.itemReg
    -- every 0.1 s, over the registry's tracked items only (tools, gifts and gears): no map walk
    itPickConn = svc.Run.Heartbeat:Connect(function(dt)
        acc = acc + dt
        if acc < 0.1 then return end
        acc = 0
        local c = lp.Character
        local root = c and c:FindFirstChild("HumanoidRootPart")
        local sf = getTeamFolder("Survivors")
        if not root or not sf or not c or c.Parent ~= sf then return end
        local pos, now = root.Position, os.clock()
        for o, kind in pairs(reg.items) do
            local r, pr = reg.resolve(o, kind)
            if r and pr and pr.Enabled ~= false and (pos - r.Position).Magnitude <= (pr.MaxActivationDistance or 12) then
                local isTool = kind == "Tool"
                if (now - (cdMap[pr] or 0)) >= (isTool and 0.45 or 0.75) then
                    cdMap[pr] = now
                    if isTool and itCfg.InfBackpack then
                        task.spawn(function()
                            local bp = lp:FindFirstChild("Backpack")
                            local held = bp and bp:FindFirstChild(o.Name)
                            if held then dropItemTool(held); task.wait(0.08) end
                            firePromptSafe(pr)
                        end)
                    else
                        firePromptSafe(pr)
                    end
                end
            end
        end
    end)
end

local function applyItemReach(on)
    local reg = svc.itemReg
    if on then
        for o, kind in pairs(reg.items) do
            local _, pr = reg.resolve(o, kind)
            if pr then
                if not itReachOrig[pr] then itReachOrig[pr] = pr.MaxActivationDistance end
                pr.MaxActivationDistance = itCfg.ReachDist
            end
        end
    else
        for pr, orig in pairs(itReachOrig) do
            if pr and pr.Parent then pr.MaxActivationDistance = orig end
        end
        table.clear(itReachOrig)
    end
end
-- items that show up while Reach is on get it too
table.insert(svc.itemReg.hooks, function(o, kind)
    if not itCfg.Reach or not o.Parent then return end
    local _, pr = svc.itemReg.resolve(o, kind)
    if pr then
        if not itReachOrig[pr] then itReachOrig[pr] = pr.MaxActivationDistance end
        pr.MaxActivationDistance = itCfg.ReachDist
    end
end)

local function collectNamedItem(name)
    local c = lp.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    local map = getMapContent() or getIngame() or svc.WS
    if not root then return end
    for _, inst in ipairs(map:GetDescendants()) do
        if inst:IsA("Tool") and inst.Name == name and inst:FindFirstChild("ItemRoot") then
            local ir = inst.ItemRoot
            local pr = ir:FindFirstChildOfClass("ProximityPrompt") or inst:FindFirstChildWhichIsA("ProximityPrompt", true)
            if pr then
                local oldCF = root.CFrame
                root.CFrame = ir.CFrame + Vector3.new(0, 2, 0)
                task.wait(0.15)
                firePromptSafe(pr)
                task.wait(0.18)
                if root.Parent then root.CFrame = oldCF end
                return
            end
        end
    end
end

local function processWorldItems(mode)
    local c = lp.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    local map = getMapContent() or getIngame()
    if not root or not map then return end
    local oldCF = root.CFrame
    local rootsNow = {}
    for inst in pairs(svc.itemReg.roots) do rootsNow[#rootsNow + 1] = inst end
    for _, inst in ipairs(rootsNow) do
        if inst.Parent then
            root.CFrame = inst.CFrame + Vector3.new(0, 2, 0)
            task.wait(0.1)
            inst.CFrame = (mode == "bring") and oldCF or CFrame.new(0, -500, 0)
            task.wait(0.06)
        end
    end
    if root.Parent then root.CFrame = oldCF end
end

secPickup:Toggle({ Title = "Auto Pickup", Flag = "v1pr_it_auto", Default = false, Callback = function(v) itCfg.AutoPickup = v; syncPickupLoop() end })
secPickup:Toggle({ Title = "Infinite Backpack", Desc = "Drops & repicks consumables to stack", Flag = "v1pr_it_infBP", Default = false, Callback = function(v) itCfg.InfBackpack = v; syncPickupLoop() end })
secPickup:Toggle({ Title = "Pickup Reach Extender", Flag = "v1pr_it_reachOn", Default = false, Callback = function(v) itCfg.Reach = v; applyItemReach(v) end })
secPickup:Slider({ Title = "Pickup Reach Distance", Flag = "v1pr_it_reachDist", Step = 1, Value = { Min = 10, Max = 40, Default = 20 }, Callback = function(v) itCfg.ReachDist = tonumber(v) or 20; if itCfg.Reach then applyItemReach(true) end end })

secItemAct:Button({ Title = "Get Bloxy Cola", Callback = function() task.spawn(collectNamedItem, "BloxyCola") end })
secItemAct:Button({ Title = "Get Medkit", Callback = function() task.spawn(collectNamedItem, "Medkit") end })
secItemAct:Button({ Title = "Bring Items", Callback = function() task.spawn(processWorldItems, "bring") end })
secItemAct:Button({ Title = "Delete Items", Callback = function() task.spawn(processWorldItems, "delete") end })
secItemAct:Toggle({ Title = "Break Match (Fling Items)", Flag = "v1pr_it_fling", Default = false, Callback = function(v)
    itCfg.Fling = v
    if itFlingConn then itFlingConn:Disconnect(); itFlingConn = nil end
    if v then
        local big = Vector3.new(99999, 99999, 99999)
        itFlingConn = svc.Run.Heartbeat:Connect(function()
            for d in pairs(svc.itemReg.roots) do
                if d.Parent then
                    d.AssemblyLinearVelocity = big
                    d.AssemblyAngularVelocity = big
                end
            end
        end)
    end
end })

end

do
local tabMiscPlus = win:Tab({ Title = "Misc +", Icon = "wrench" })
local secVisCam = tabMiscPlus:Section({ Title = "Visual & Camera", Opened = true })
local secMov    = tabMiscPlus:Section({ Title = "Movement & Character", Opened = true })
local secDetTP  = tabMiscPlus:Section({ Title = "Staff Detector & Teleports", Opened = true })

local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")

local fbConns = {}
secVisCam:Toggle({ Title = "Full Bright + No Fog", Flag = "v1pr_mp_fb", Default = false, Callback = function(v)
    for _, c in ipairs(fbConns) do pcall(function() c:Disconnect() end) end
    table.clear(fbConns)
    if v then
        local function applyFB()
            Lighting.FogEnd = 9999
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.fromRGB(220, 220, 220)
            Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
            local atm = Lighting:FindFirstChildOfClass("Atmosphere")
            if atm then atm:Destroy() end
        end
        applyFB()
        fbConns[#fbConns + 1] = Lighting.Changed:Connect(applyFB)
        fbConns[#fbConns + 1] = Lighting.ChildAdded:Connect(applyFB)
    end
end })

secVisCam:Toggle({ Title = "Infinite Zoom + Camera Noclip", Flag = "v1pr_mp_zoom", Default = false, Callback = function(v)
    lp.CameraMaxZoomDistance = v and 10000 or 12
    pcall(function()
        local sc = debug and debug.setconstant or setconstant
        local gc = debug and debug.getconstants or getconstants
        local pop = lp.PlayerScripts.PlayerModule.CameraModule.ZoomController.Popper
        for _, fn in pairs(getgc()) do
            if type(fn) == "function" and getfenv(fn).script == pop then
                for idx, c in pairs(gc(fn)) do
                    if v and tonumber(c) == 0.25 then sc(fn, idx, 0)
                    elseif not v and tonumber(c) == 0 then sc(fn, idx, 0.25) end
                end
            end
        end
    end)
end })

local fovMult, fovConn = 1.0, nil
secVisCam:Toggle({ Title = "Custom FOV Multiplier", Flag = "v1pr_mp_fovOn", Default = false, Callback = function(v)
    if fovConn then fovConn:Disconnect(); fovConn = nil end
    if v then
        fovConn = svc.Run.RenderStepped:Connect(function()
            pcall(function() lp.Character.FOVMultipliers.FOVSetting.Value = fovMult end)
        end)
    else
        pcall(function() lp.Character.FOVMultipliers.FOVSetting.Value = 1.0 end)
    end
end })
secVisCam:Slider({ Title = "FOV Multiplier Value", Flag = "v1pr_mp_fovVal", Step = 0.1, Value = { Min = 0.5, Max = 3.0, Default = 1.0 }, Callback = function(v) fovMult = tonumber(v) or 1.0 end })

secMov:Button({ Title = "Turn on Jump", Callback = function()
    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = 50 end
end })

local resetConn
secMov:Toggle({ Title = "Allow Reset Character", Flag = "v1pr_mp_reset", Default = false, Callback = function(v)
    if resetConn then resetConn:Disconnect(); resetConn = nil end
    if v then
        pcall(function() svc.StarterGui:SetCore("ResetButtonCallback", true) end)
        resetConn = svc.Run.Heartbeat:Connect(function()
            pcall(function() svc.StarterGui:SetCore("ResetButtonCallback", true) end)
        end)
    end
end })

local noclipOn, noclipConn, noclipOff = false, nil, nil
secMov:Toggle({ Title = "Noclip", Flag = "v1pr_mp_noclip", Default = false, Callback = function(v)
    noclipOn = v
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    if noclipOff then noclipOff(); noclipOff = nil end
    if v then
        local nc = { char = nil, parts = {}, add = nil }
        noclipConn = svc.Run.Stepped:Connect(function()
            local ch = lp.Character
            if not noclipOn or not ch then return end
            if nc.char ~= ch then -- the part list is rebuilt per character, then kept current by DescendantAdded
                nc.char, nc.parts = ch, {}
                if nc.add then nc.add:Disconnect() end
                for _, p in ipairs(ch:GetDescendants()) do
                    if p:IsA("BasePart") then nc.parts[#nc.parts + 1] = p end
                end
                nc.add = ch.DescendantAdded:Connect(function(d)
                    if d:IsA("BasePart") then nc.parts[#nc.parts + 1] = d end
                end)
            end
            local parts = nc.parts
            for i = 1, #parts do
                local p = parts[i]
                if p.CanCollide then p.CanCollide = false end
            end
        end)
        noclipOff = function() if nc.add then nc.add:Disconnect(); nc.add = nil end end
    end
end })

secMov:Toggle({ Title = "Fake Injured", Flag = "v1pr_mp_fakeInj", Default = false, Callback = function(v)
    pcall(function()
        local actors = safeRequire(findPath(svc.RS, "Modules", "Gameplay", "Actors"))
        if actors and actors.CurrentActors and actors.CurrentActors[lp] then
            actors.CurrentActors[lp].AnimationType = v and "Injured" or nil
            if lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") then
                lp.Character.Humanoid.Health = lp.Character.Humanoid.Health
            end
        end
    end)
end })

local pusherOn, pusherHooked = false, false
secMov:Toggle({ Title = "Hitbox Pusher (Forward Ping Offset)", Flag = "v1pr_mp_pusher", Default = false, Callback = function(v)
    pusherOn = v
    if v and not pusherHooked and type(hookfunction) == "function" then
        local rep = safeRequire(findPath(svc.RS, "Systems", "Player", "Game", "CharacterReplication"))
        if rep and type(rep.Serialize) == "function" then
            pusherHooked = true
            local orig
            orig = hookfunction(rep.Serialize, function(cf, vel)
                if pusherOn and typeof(cf) == "CFrame" and typeof(vel) == "Vector3" then
                    local c = lp.Character
                    local pp = c and c.PrimaryPart
                    local h = c and c:FindFirstChildOfClass("Humanoid")
                    if pp and h and h.MoveDirection.Magnitude > 0.1 and (cf.Position - pp.Position).Magnitude < 15 then
                        local spd = math.max(pp.AssemblyLinearVelocity.Magnitude, h.WalkSpeed)
                        local off = math.min(spd * (getPingSeconds() * 1000) / 1400, 4)
                        local flat = Vector3.new(h.MoveDirection.X, 0, h.MoveDirection.Z)
                        if flat.Magnitude > 0 then cf = cf + flat.Unit * off end
                    end
                end
                return orig(cf, vel)
            end)
        end
    end
end })

secMov:Button({ Title = "Frontflip", Callback = function()
    local c = lp.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if not root then return end
    task.spawn(function()
        for i = 1, 18 do
            if not root.Parent then break end
            root.CFrame = root.CFrame * CFrame.Angles(math.rad(-20), 0, 0)
            svc.Run.RenderStepped:Wait()
        end
    end)
end })

local fpsGui, fpsLbl, fpsConn = nil, nil, nil
secMov:Toggle({ Title = "Auto Escape Hook (Nosferatu QTE)", Desc = "Automatically clears Nosferatu hook QTE prompts when playing as survivor", Flag = "v1pr_mp_autoEscHook", Default = vSharedVB.autoEscapeHookEnabled, Callback = function(v) vSharedVB.autoEscapeHookEnabled = v end })
secMov:Toggle({ Title = "Auto Unsprint", Desc = "Stops sprinting before hitting 0 stamina so exhaustion does not trigger", Flag = "v1pr_mp_autoUnspr", Default = vSharedVB.autoUnsprintEnabled, Callback = function(v) vSharedVB.autoUnsprintEnabled = v end })
secMov:Slider({ Title = "Unsprint At Stamina", Flag = "v1pr_mp_unsprVal", Step = 1, Value = { Min = 1, Max = 40, Default = vSharedVB.autoUnsprintThreshold }, Callback = function(v) vSharedVB.autoUnsprintThreshold = tonumber(v) or 10 end })
secMov:Toggle({ Title = "See Hidden Stats", Desc = "Locally reveals players with hidden wins and playtime", Flag = "v1pr_mp_hiddenStats", Default = vSharedVB.seeHiddenStatsEnabled, Callback = function(v) vSharedSetHiddenStats(v) end })
secMov:Toggle({ Title = "FPS Counter", Flag = "v1pr_mp_fps", Default = false, Callback = function(v)
    if fpsConn then fpsConn:Disconnect(); fpsConn = nil end
    if fpsGui then fpsGui:Destroy(); fpsGui = nil; fpsLbl = nil end
    if v then
        local sg = Instance.new("ScreenGui"); sg.Name = "V1PR_FpsCounter"; sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false; sg.Parent = gui
        local lbl = Instance.new("TextLabel", sg)
        lbl.Size = UDim2.new(0, 96, 0, 26); lbl.Position = UDim2.new(0, 12, 0, 12)
        lbl.BackgroundColor3 = Color3.fromRGB(16, 16, 20); lbl.BackgroundTransparency = 0.25
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255); lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 14; lbl.Text = "FPS: ..."
        Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
        fpsGui = sg; fpsLbl = lbl
        local cnt, tLast = 0, tick()
        fpsConn = svc.Run.RenderStepped:Connect(function()
            cnt = cnt + 1
            if tick() - tLast >= 1 then
                if fpsLbl then fpsLbl.Text = "FPS: " .. tostring(cnt) end
                cnt = 0; tLast = tick()
            end
        end)
    end
end })

local staffConns, staffRoles = {}, { ["Forsaken Developer"] = true, ["Forsaken Head Moderator"] = true, ["Forsaken Moderator"] = true }
local function checkStaffPlayer(p)
    if p == lp then return end
    local ok, role = pcall(function() return p:GetRoleInGroup(33548380) end)
    if ok and role and staffRoles[role] then
        lp:Kick("Staff Detected: " .. p.Name .. " (" .. tostring(role) .. ")")
    end
end
secDetTP:Toggle({ Title = "Leave if Staff Joins", Flag = "v1pr_mp_staff", Default = false, Callback = function(v)
    for _, c in ipairs(staffConns) do pcall(function() c:Disconnect() end) end
    table.clear(staffConns)
    if v then
        for _, p in ipairs(svc.Players:GetPlayers()) do task.spawn(checkStaffPlayer, p) end
        staffConns[#staffConns + 1] = svc.Players.PlayerAdded:Connect(function(p) task.wait(0.5); checkStaffPlayer(p) end)
    end
end })

local function tpToClosest(finder)
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local targetCF = finder(root.Position)
    if targetCF then root.CFrame = targetCF + Vector3.new(0, 3, 0) end
end
secDetTP:Button({ Title = "TP to Nearest Generator", Callback = function()
    tpToClosest(function(pos)
        local bestCF, bestD = nil, math.huge
        local map = getMapContent() or getIngame() or svc.WS
        for _, g in ipairs(map:GetDescendants()) do
            if g:IsA("Model") and g.Name == "Generator" and g:GetAttribute("Progress") ~= 100 then
                local pp = g.PrimaryPart or g:FindFirstChildWhichIsA("BasePart")
                if pp then
                    local d = (pp.Position - pos).Magnitude
                    if d < bestD then bestD = d; bestCF = pp.CFrame end
                end
            end
        end
        return bestCF
    end)
end })
secDetTP:Button({ Title = "TP to Nearest Item", Callback = function()
    tpToClosest(function(pos)
        local bestCF, bestD = nil, math.huge
        local map = getMapContent() or getIngame() or svc.WS
        for _, it in ipairs(map:GetDescendants()) do
            if it:IsA("Tool") and it:FindFirstChild("ItemRoot") then
                local d = (it.ItemRoot.Position - pos).Magnitude
                if d < bestD then bestD = d; bestCF = it.ItemRoot.CFrame end
            end
        end
        return bestCF
    end)
end })
secDetTP:Button({ Title = "TP to Killer", Callback = function()
    tpToClosest(function(pos)
        local kf = getTeamFolder("Killers")
        local bestCF, bestD = nil, math.huge
        for _, k in ipairs(kf and kf:GetChildren() or {}) do
            local r = k:FindFirstChild("HumanoidRootPart")
            if r then
                local d = (r.Position - pos).Magnitude
                if d < bestD then bestD = d; bestCF = r.CFrame end
            end
        end
        return bestCF
    end)
end })
secDetTP:Button({ Title = "TP to Nearest Survivor", Callback = function()
    tpToClosest(function(pos)
        local sf = getTeamFolder("Survivors")
        local bestCF, bestD = nil, math.huge
        for _, s in ipairs(sf and sf:GetChildren() or {}) do
            if s ~= lp.Character then
                local r = s:FindFirstChild("HumanoidRootPart")
                if r then
                    local d = (r.Position - pos).Magnitude
                    if d < bestD then bestD = d; bestCF = r.CFrame end
                end
            end
        end
        return bestCF
    end)
end })
secDetTP:Button({ Title = "Rejoin Server", Callback = function() pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp) end) end })
secDetTP:Button({ Title = "Server Hop", Callback = function() pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/zxcursedsocute/Forsaken-Script/refs/heads/main/ServerHop"))() end) end })

end

do
local tabInterface = win:Tab({ Title = "Interface", Icon = "scan" })

local secConfigs = tabInterface:Section({ Title = "Configs & Autoload", Opened = true })
local selectedCfgName = v1prConfig.activeConfig
local cfgDropdown

local function refreshCfgDropdown()
    if not cfgDropdown then return end
    local list = v1prConfig:List()
    pcall(function()
        if cfgDropdown.UpdateOptions then cfgDropdown:UpdateOptions(list, selectedCfgName)
        elseif cfgDropdown.Refresh then cfgDropdown:Refresh(list)
        elseif cfgDropdown.SetOptions then cfgDropdown:SetOptions(list) end
    end)
end

secConfigs:Input({
    Title = "Config Name",
    Desc = "Name of config to save, load, delete, or set as autoload",
    Default = selectedCfgName,
    Callback = function(v)
        local clean = sanitizeCfgName(v)
        if clean ~= "" then selectedCfgName = clean end
    end
})

cfgDropdown = secConfigs:Dropdown({
    Title = "Saved Configs",
    Values = v1prConfig:List(),
    Value = selectedCfgName,
    Callback = function(v)
        local n = normOption(v)
        if n and n ~= "" then selectedCfgName = sanitizeCfgName(n) end
    end
})

secConfigs:Button({ Title = "Save Config", Callback = function()
    v1prConfig:Save(selectedCfgName)
    refreshCfgDropdown()
    notify("Configs", "Saved config: " .. selectedCfgName, 3)
end })

secConfigs:Button({ Title = "Load Config", Callback = function()
    v1prConfig:Load(selectedCfgName, false)
end })

secConfigs:Button({ Title = "Delete Config", Callback = function()
    v1prConfig:Delete(selectedCfgName)
    refreshCfgDropdown()
end })

secConfigs:Button({ Title = "Set as Autoload", Desc = "Automatically loads this config on startup", Callback = function()
    v1prConfig:SetAutoload(selectedCfgName)
    refreshCfgDropdown()
end })

secConfigs:Toggle({
    Title = "Autoload on Startup",
    Default = v1prConfig.autoloadEnabled,
    Callback = function(on)
        v1prConfig:SetAutoloadEnabled(on)
    end
})

secConfigs:Toggle({
    Title = "Auto-Save (Every 2s)",
    Default = v1prConfig.autoSaveEnabled,
    Callback = function(on)
        v1prConfig.autoSaveEnabled = (on == true)
    end
})

secConfigs:Button({ Title = "Refresh Config List", Callback = refreshCfgDropdown })

local secUIFunctions = tabInterface:Section({ Title = "UI Functions", Opened = true })
secUIFunctions:Dropdown({
    Title = "UI Theme",
    Desc = "Switches the WindUI palette (V1prSaken is the custom obsidian/crimson/violet theme)",
    Flag = "v1pr_uiTheme",
    Values = { "V1prSaken", "Dark", "Light", "Rose", "Plant", "Red", "Indigo", "Sky", "Violet", "Amber", "Emerald", "Midnight", "Crimson", "Monokai Pro", "Cotton Candy" },
    Value = "V1prSaken",
    Callback = function(v)
        local th = normOption(v)
        if th and WindUI and WindUI.SetTheme then pcall(function() WindUI:SetTheme(th) end) end
    end
})
secUIFunctions:Toggle({
    Title = "Transparent Background",
    Flag = "v1pr_uiTransparent",
    Default = false,
    Callback = function(on)
        pcall(function()
            if realWin.ToggleTransparency then realWin:ToggleTransparency(on == true) end
        end)
    end
})
secUIFunctions:Keybind({
    Title = "UI Toggle Key",
    Flag = "v1pr_uiToggleKey",
    Value = "L",
    Callback = function(k)
        pcall(function()
            local kc = typeof(k) == "EnumItem" and k or Enum.KeyCode[tostring(k)]
            if kc then win:SetToggleKey(kc) end
        end)
    end
})
secUIFunctions:Button({ Title = "Toggle UI Window", Callback = function()
    pcall(function() if realWin.Toggle then realWin:Toggle() end end)
end })
secUIFunctions:Button({ Title = "Close UI", Callback = function()
    pcall(function()
        v1prConfig:Save(v1prConfig.activeConfig)
        win:Destroy()
    end)
end })

end

do
local tabCredits = win:Tab({ Title = "Credits", Icon = "heart" })
local secCredits = tabCredits:Section({ Title = "Credits", Opened = true })

secCredits:Paragraph({
    Title = "Cursedsaken",
    Desc = "Thanks to cursedsaken for some of the tabs. Note that all tabs arent just copied and were reworked with cursedsaken",
    Image = "code-2",
    ImageSize = 24,
})

secCredits:Paragraph({
    Title = "Samuel (@lethologicaled in Discord)",
    Desc = "thanks for being the original author of this script. A long time ago we worked on this together. It got discontinued so ill be updating it 👍",
    Image = "crown",
    ImageSize = 24,
})
end

pcall(function() realWin:SelectTab(homeTabIndex or 1) end)

pcall(function()
    local seen = CFG_ROOT .. "/seen_version.txt"
    if fs.hasFile(seen) and fs.read(seen) == VERSION then return end
    WindUI:Popup({
        Title = "What's new in " .. VERSION,
        Icon = "sparkles",
        Content = CHANGELOG[1][2],
        Buttons = { { Title = "Got it", Variant = "Primary", Callback = function() end } },
    })
    fs.write(seen, VERSION)
end)

task.spawn(function()
    task.wait(0.25)
    v1prConfig._initializing = false
    v1prConfig._dirty = false
    task.wait(0.55)
    if v1prConfig.autoloadEnabled then
        local ok = v1prConfig:Load(v1prConfig.autoloadConfig, true)
        if ok then
            notify("LevelSaken", "Autoloaded config: " .. v1prConfig.autoloadConfig, 3)
            print("[LevelSaken] Autoloaded config: " .. v1prConfig.autoloadConfig)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(2)
        if not v1prConfig._initializing and not v1prConfig._loading and v1prConfig.autoSaveEnabled and v1prConfig._dirty then
            pcall(function() v1prConfig:Save(v1prConfig.activeConfig) end)
        end
    end
end)

notify("LevelSaken", "Loaded Reworked Edition", 4)
print("[LevelSaken] ✓ Loaded successfully")

end)

if not success then
    local errMsg = tostring(err)
    warn("[LevelSaken] ✗ Error loading: " .. errMsg)
    print("[LevelSaken] Error details: " .. errMsg)
end
