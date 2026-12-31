local CONFIG = {
    Name      = "NOVA HUB",
    ToggleKey = Enum.KeyCode.RightControl,
    Accent    = Color3.fromRGB(130, 110, 255),
    Accent2   = Color3.fromRGB(70, 140, 255),
    Bg        = Color3.fromRGB(10, 12, 26),
    BgDark    = Color3.fromRGB(22, 25, 46),
    Card      = Color3.fromRGB(18, 21, 42),
    Card2     = Color3.fromRGB(27, 31, 60),
    Row       = Color3.fromRGB(30, 34, 66),
    Text      = Color3.fromRGB(228, 231, 248),
    SubText   = Color3.fromRGB(148, 154, 190),
    Green     = Color3.fromRGB(80, 220, 150),
    Red       = Color3.fromRGB(255, 95, 110),
    Font      = Enum.Font.GothamSemibold,
    FontBold  = Enum.Font.GothamBold,
    W         = 480,
    H         = 340,
}

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local Tween        = game:GetService("TweenService")
local RunService   = game:GetService("RunService")
local CoreGui      = game:GetService("CoreGui")
local Replicated   = game:GetService("ReplicatedStorage")
local Workspace    = game:GetService("Workspace")
local HttpService  = game:GetService("HttpService")
local Teleport     = game:GetService("TeleportService")
local StarterGui   = game:GetService("StarterGui")
local VIM          = game:GetService("VirtualUser")
local Lighting     = game:GetService("Lighting")
local LP           = Players.LocalPlayer

local F = {}                 -- flags locales: un flag por toggle
local Hub = {}
local CommF = Replicated:WaitForChild("Remotes"):WaitForChild("CommF_")

-- placeIds nuevos (actualización dic 2026); si el ID no coincide, inferir por nivel
local SEA = ({ [2753915549] = 1, [4442272183] = 2, [7449423635] = 3, [85211729168715] = 1 })[game.PlaceId]
if not SEA then
    local lvl = LP.Data and LP.Data:FindFirstChild("Level") and LP.Data.Level.Value or 0
    SEA = (lvl >= 1500 and 3) or (lvl >= 700 and 2) or 1
end

local function Call(...) return pcall(CommF.InvokeServer, CommF, ...) end
local function Fire(...) pcall(CommF.FireServer, CommF, ...) end
local function Level() return LP.Data and LP.Data:FindFirstChild("Level") and LP.Data.Level.Value or 0 end

-- ------------------------- UI base -------------------------
pcall(function()
    for _, n in next, { CONFIG.Name, CONFIG.Name .. " Float", "MiHub", "WhiteScreenGui" } do
        local old = CoreGui:FindFirstChild(n)
        if old then old:Destroy() end
    end
end)

local function New(class, props, parent)
    local o = Instance.new(class)
    for k, v in next, props do if k ~= "Parent" then o[k] = v end end
    if parent then o.Parent = parent end
    return o
end

local function Corner(p, r) return New("UICorner", { CornerRadius = UDim.new(0, r or 6) }, p) end

local function Stroke(p, color, thickness, transparency)
    return New("UIStroke", {
        Color = color or CONFIG.Accent, Thickness = thickness or 1,
        Transparency = transparency or 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, p)
end

local function Gradient(p, c1, c2, rotation)
    return New("UIGradient", {
        Color = ColorSequence.new(c1 or CONFIG.Accent, c2 or CONFIG.Accent2),
        Rotation = rotation or 0,
    }, p)
end

local function Notify(title, text)
    pcall(function()
        StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = 3 })
    end)
end
Hub.Notify = Notify

-- limpieza de sesiones anteriores: corta las conexiones registradas por NOVA
pcall(function()
    local env = getgenv and getgenv() or _G
    local old = env.__NovaConnections
    if type(old) == "table" then
        for _, c in ipairs(old) do pcall(function() c:Disconnect() end) end
    end
    env.__NovaConnections = {}
end)
local function TrackConn(c)
    pcall(function()
        local env = getgenv and getgenv() or _G
        local t = env.__NovaConnections
        if type(t) == "table" then t[#t + 1] = c end
    end)
    return c
end

local Gui = New("ScreenGui", {
    Name = CONFIG.Name, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999,
}, CoreGui)

local WhiteGui = New("ScreenGui", {
    Name = "WhiteScreenGui", ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    ResetOnSpawn = false, DisplayOrder = 0,
}, CoreGui)
local WhiteOverlay = New("Frame", {
    Parent = WhiteGui, Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Visible = false,
}, WhiteGui)

local Main = New("Frame", {
    Name = "Main", ClipsDescendants = true,
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, CONFIG.W, 0, CONFIG.H),
    BackgroundColor3 = CONFIG.Bg, BorderSizePixel = 0,
}, Gui)
Corner(Main, 16)
Gradient(Main, Color3.fromRGB(20, 23, 48), Color3.fromRGB(8, 10, 22), 120)
Stroke(Main, CONFIG.Accent, 1.6, 0.45)

-- brillos de fondo
local function Blob(pos, size, color, transparency)
    local b = New("Frame", {
        Parent = Main, Position = pos, Size = size, BackgroundColor3 = color,
        BackgroundTransparency = transparency or 0.9, BorderSizePixel = 0, ZIndex = 0,
    }, Main)
    Corner(b, 999)
    return b
end
Blob(UDim2.new(1, -150, 0, -90), UDim2.new(0, 320, 0, 280), CONFIG.Accent, 0.9)
Blob(UDim2.new(0, -100, 1, -130), UDim2.new(0, 300, 0, 260), CONFIG.Accent2, 0.93)

-- campo de estrellas (decoración estilo espacio)
local Stars = New("Frame", {
    Name = "Stars", Parent = Main, Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1, ZIndex = 0,
}, Main)
for _ = 1, 60 do
    local s = New("Frame", {
        Parent = Stars, BorderSizePixel = 0, ZIndex = 0,
        Size = UDim2.new(0, math.random(1, 2), 0, math.random(1, 2)),
        Position = UDim2.new(math.random(), 0, math.random(), 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = math.random(30, 85) / 100,
    }, Stars)
    Corner(s, 2)
end
task.spawn(function()
    while Gui.Parent do
        for _, s in next, Stars:GetChildren() do
            if s:IsA("Frame") then
                Tween:Create(s, TweenInfo.new(math.random(8, 20) / 10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    { BackgroundTransparency = math.random(10, 85) / 100 }):Play()
            end
        end
        task.wait(1.2)
    end
end)

-- top bar
local Top = New("Frame", {
    Name = "Top", Parent = Main, Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 5,
}, Main)
Gradient(Top, Color3.fromRGB(40, 32, 88), Color3.fromRGB(18, 25, 56), 0)
local TopLine = New("Frame", {
    Parent = Top, Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = CONFIG.Accent, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 6,
}, Top)

local Logo = New("Frame", {
    Parent = Top, Position = UDim2.new(0, 14, 0, 9), Size = UDim2.new(0, 30, 0, 30),
    BackgroundColor3 = CONFIG.Accent, BorderSizePixel = 0, ZIndex = 6,
}, Top)
Corner(Logo, 9)
Gradient(Logo, CONFIG.Accent, CONFIG.Accent2, 45)
New("TextLabel", {
    Parent = Logo, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 7,
    Font = CONFIG.FontBold, TextSize = 16, Text = "N", TextColor3 = Color3.new(1, 1, 1),
}, Logo)

New("TextLabel", {
    Parent = Top, BackgroundTransparency = 1, ZIndex = 6,
    Position = UDim2.new(0, 52, 0, 6), Size = UDim2.new(0, 320, 0, 20),
    Font = CONFIG.FontBold, TextSize = 17, Text = CONFIG.Name, TextColor3 = CONFIG.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Top)
New("TextLabel", {
    Parent = Top, BackgroundTransparency = 1, ZIndex = 6,
    Position = UDim2.new(0, 52, 0, 25), Size = UDim2.new(0, 320, 0, 16),
    Font = CONFIG.Font, TextSize = 11, Text = "Blox Fruits  ·  Sea " .. SEA,
    TextColor3 = CONFIG.SubText, TextXAlignment = Enum.TextXAlignment.Left,
}, Top)

-- pills / botones de la barra superior
local function TopPill(text, rightOffset, width)
    local pill = New("Frame", {
        Parent = Top, ZIndex = 6, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, rightOffset, 0.5, 0), Size = UDim2.new(0, width, 0, 22),
        BackgroundColor3 = CONFIG.BgDark, BackgroundTransparency = 0.25, BorderSizePixel = 0,
    }, Top)
    Corner(pill, 7)
    Stroke(pill, Color3.fromRGB(70, 76, 130), 1, 0.5)
    local lbl = New("TextLabel", {
        Parent = pill, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 7,
        Font = CONFIG.Font, TextSize = 10, Text = text, TextColor3 = CONFIG.Text,
    }, pill)
    return lbl
end
local LevelPill = TopPill("Lv. --", -248, 58)
local KeyPill = TopPill(CONFIG.ToggleKey.Name, -154, 72)

local MinBtn = New("TextButton", {
    Parent = Top, ZIndex = 6, AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -42, 0.5, 0), Size = UDim2.new(0, 26, 0, 24),
    BackgroundColor3 = CONFIG.BgDark, BorderSizePixel = 0,
    Font = CONFIG.FontBold, TextSize = 14, Text = "–", TextColor3 = CONFIG.Text,
    AutoButtonColor = false,
}, Top)
Corner(MinBtn, 7)
Stroke(MinBtn, Color3.fromRGB(70, 76, 130), 1, 0.55)
MinBtn.MouseEnter:Connect(function()
    Tween:Create(MinBtn, TweenInfo.new(0.12), { BackgroundColor3 = CONFIG.Accent }):Play()
end)
MinBtn.MouseLeave:Connect(function()
    Tween:Create(MinBtn, TweenInfo.new(0.12), { BackgroundColor3 = CONFIG.BgDark }):Play()
end)

local CloseBtn = New("TextButton", {
    Parent = Top, ZIndex = 6, AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 26, 0, 24),
    BackgroundColor3 = CONFIG.BgDark, BorderSizePixel = 0,
    Font = CONFIG.FontBold, TextSize = 12, Text = "✕", TextColor3 = CONFIG.Text,
    AutoButtonColor = false,
}, Top)
Corner(CloseBtn, 7)
Stroke(CloseBtn, Color3.fromRGB(70, 76, 130), 1, 0.55)
CloseBtn.MouseEnter:Connect(function()
    Tween:Create(CloseBtn, TweenInfo.new(0.12), { BackgroundColor3 = CONFIG.Red }):Play()
end)
CloseBtn.MouseLeave:Connect(function()
    Tween:Create(CloseBtn, TweenInfo.new(0.12), { BackgroundColor3 = CONFIG.BgDark }):Play()
end)

-- cuerpo (sidebar + contenido)
local Body = New("Frame", {
    Name = "Body", Parent = Main, Position = UDim2.new(0, 0, 0, 48),
    Size = UDim2.new(1, 0, 1, -48), BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 2,
}, Main)

-- sidebar de tabs
local TabBar = New("ScrollingFrame", {
    Name = "Tabs", Parent = Body, Position = UDim2.new(0, 12, 0, 10),
    Size = UDim2.new(0, 158, 1, -20), BackgroundColor3 = Color3.fromRGB(12, 14, 30),
    BackgroundTransparency = 0.35, BorderSizePixel = 0, ScrollBarThickness = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 3,
}, Body)
Corner(TabBar, 12)
Stroke(TabBar, Color3.fromRGB(56, 62, 112), 1, 0.68)
New("UIPadding", {
    Parent = TabBar, PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
}, TabBar)
local TabList = New("UIListLayout", {
    Parent = TabBar, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6),
}, TabBar)

-- contenido
local ContentHolder = New("Frame", {
    Name = "Content", Parent = Body, Position = UDim2.new(0, 182, 0, 8),
    Size = UDim2.new(1, -194, 1, -16), BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 3,
}, Body)

local HeaderTitle = New("TextLabel", {
    Parent = ContentHolder, BackgroundTransparency = 1, ZIndex = 4,
    Position = UDim2.new(0, 4, 0, 0), Size = UDim2.new(1, -8, 0, 22),
    Font = CONFIG.FontBold, TextSize = 18, Text = "", TextColor3 = CONFIG.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
}, ContentHolder)
local HeaderDesc = New("TextLabel", {
    Parent = ContentHolder, BackgroundTransparency = 1, ZIndex = 4,
    Position = UDim2.new(0, 4, 0, 21), Size = UDim2.new(1, -8, 0, 16),
    Font = CONFIG.Font, TextSize = 11, Text = "", TextColor3 = CONFIG.SubText,
    TextXAlignment = Enum.TextXAlignment.Left,
}, ContentHolder)

local pages = {}
TrackConn(RunService.RenderStepped:Connect(function()
    TabBar.CanvasSize = UDim2.new(0, 0, 0, TabList.AbsoluteContentSize.Y + 20)
    for _, p in next, pages do
        if p.page.Parent then
            p.page.CanvasSize = UDim2.new(0, 0, 0, p.layout.AbsoluteContentSize.Y + 18)
        end
    end
end))

local TAB_ICONS = {
    General = "🏠", Combat = "⚔️", Players = "👥", Teleport = "🧭",
    ["Sea 1"] = "🌊", ["Sea 2"] = "🌊", ["Sea 3"] = "🌊",
    Extras = "🧩", Fruits = "🍎", Misc = "🎨",
}
local TAB_DESCS = {
    General = "Farm, skills, haki y códigos",
    Combat = "Kill Aura, Fast Attack y combate",
    Players = "Jugadores, PvP y bounty",
    Teleport = "Servidores y mares",
    ["Sea 1"] = "Contenido exclusivo del Sea 1",
    ["Sea 2"] = "Contenido exclusivo del Sea 2",
    ["Sea 3"] = "Contenido exclusivo del Sea 3",
    Extras = "Bring mobs, eventos y stats",
    Fruits = "Tienda, frutas e inventario",
    Misc = "Visual, movimiento y utilidades",
}

local function SelectTab(entry)
    for _, p in next, pages do
        p.page.Visible = false
        p.btn.BackgroundColor3 = CONFIG.BgDark
        p.btn.BackgroundTransparency = 0.25
        if p.grad then p.grad.Enabled = false end
        p.icon.TextColor3 = CONFIG.SubText
        p.label.TextColor3 = CONFIG.Text
        p.stroke.Transparency = 0.7
    end
    entry.page.Visible = true
    entry.btn.BackgroundColor3 = CONFIG.Accent
    entry.btn.BackgroundTransparency = 0
    if entry.grad then entry.grad.Enabled = true end
    entry.icon.TextColor3 = Color3.new(1, 1, 1)
    entry.label.TextColor3 = Color3.new(1, 1, 1)
    entry.stroke.Transparency = 0.25
    HeaderTitle.Text = entry.name
    HeaderDesc.Text = entry.desc or ""
end

function Hub.Tab(name)
    local desc = TAB_DESCS[name]
    local icon = TAB_ICONS[name] or "✦"

    local btn = New("TextButton", {
        Parent = TabBar, Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = CONFIG.BgDark, BackgroundTransparency = 0.25,
        BorderSizePixel = 0, Text = "", AutoButtonColor = false,
    }, TabBar)
    Corner(btn, 9)
    local bStroke = Stroke(btn, CONFIG.Accent, 1, 0.7)
    local bGrad = Gradient(btn, CONFIG.Accent, CONFIG.Accent2, 0)
    bGrad.Enabled = false
    local iconLbl = New("TextLabel", {
        Parent = btn, BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 0),
        Size = UDim2.new(0, 20, 1, 0), Font = CONFIG.Font, TextSize = 14, Text = icon,
        TextColor3 = CONFIG.SubText, TextXAlignment = Enum.TextXAlignment.Center,
    }, btn)
    local nameLbl = New("TextLabel", {
        Parent = btn, BackgroundTransparency = 1, Position = UDim2.new(0, 32, 0, 0),
        Size = UDim2.new(1, -38, 1, 0), Font = CONFIG.Font, TextSize = 13, Text = name,
        TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
    }, btn)

    local page = New("ScrollingFrame", {
        Parent = ContentHolder, Position = UDim2.new(0, 0, 0, 42),
        Size = UDim2.new(1, 0, 1, -42), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = CONFIG.Accent,
        ScrollBarImageTransparency = 0.25, CanvasSize = UDim2.new(0, 0, 0, 0), Visible = false,
    }, ContentHolder)
    local layout = New("UIListLayout", {
        Parent = page, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10),
    }, page)
    New("UIPadding", {
        Parent = page, PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 10),
        PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 12),
    }, page)

    local entry = {
        name = name, desc = desc, btn = btn, page = page, layout = layout,
        grad = bGrad, stroke = bStroke, icon = iconLbl, label = nameLbl,
    }
    pages[#pages + 1] = entry

    btn.MouseEnter:Connect(function()
        if entry.page.Visible then return end
        Tween:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 0.05 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        if entry.page.Visible then return end
        Tween:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 0.25 }):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        SelectTab(entry)
    end)

    if #pages == 1 then SelectTab(entry) end

    -- tarjetas / secciones
    local cardCount, rowOrder = 0, 0
    local currentCard = nil

    local function newCard(title)
        cardCount = cardCount + 1
        local card = New("Frame", {
            Parent = page, LayoutOrder = cardCount, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = CONFIG.Card,
            BackgroundTransparency = 0.08, BorderSizePixel = 0,
        }, page)
        Corner(card, 10)
        Stroke(card, Color3.fromRGB(62, 68, 120), 1, 0.65)
        New("UIListLayout", {
            Parent = card, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6),
        }, card)
        New("UIPadding", {
            Parent = card, PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
        }, card)
        if title and title ~= "" then
            local head = New("Frame", {
                Parent = card, LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 14),
                BackgroundTransparency = 1,
            }, card)
            local dot = New("Frame", {
                Parent = head, Size = UDim2.new(0, 4, 0, 10),
                Position = UDim2.new(0, 0, 0.5, -5), BackgroundColor3 = CONFIG.Accent,
                BorderSizePixel = 0,
            }, head)
            Corner(dot, 2)
            Gradient(dot, CONFIG.Accent, CONFIG.Accent2, 90)
            New("TextLabel", {
                Parent = head, BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0),
                Size = UDim2.new(1, -10, 1, 0), Font = CONFIG.FontBold, TextSize = 11,
                Text = string.upper(tostring(title)), TextColor3 = Color3.fromRGB(166, 160, 255),
                TextXAlignment = Enum.TextXAlignment.Left,
            }, head)
        end
        rowOrder = 0
        currentCard = card
        return card
    end

    local function ensureCard()
        if not currentCard or not currentCard.Parent then
            return newCard(nil)
        end
        return currentCard
    end

    local function nextOrder()
        rowOrder = rowOrder + 1
        return rowOrder
    end

    local api = {}

    function api.Separator(self, text)
        newCard(text)
    end

    function api.Label(self, text)
        local card = ensureCard()
        local l = New("TextLabel", {
            Parent = card, LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1, Font = CONFIG.Font, TextSize = 12, Text = text,
            TextColor3 = CONFIG.SubText, TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        return function(s) l.Text = s end
    end

    function api.Button(self, text, cb)
        local card = ensureCard()
        local b = New("TextButton", {
            Parent = card, LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 32),
            BorderSizePixel = 0, BackgroundColor3 = CONFIG.Card2, Font = CONFIG.Font,
            TextSize = 13, Text = text, TextColor3 = CONFIG.Text,
            TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false,
        }, card)
        Corner(b, 8)
        Stroke(b, Color3.fromRGB(70, 76, 125), 1, 0.6)
        New("UIPadding", { Parent = b, PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 24) }, b)
        New("TextLabel", {
            Parent = b, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 14, 0, 14),
            Font = CONFIG.FontBold, TextSize = 13, Text = "›", TextColor3 = CONFIG.SubText,
        }, b)
        b.MouseEnter:Connect(function()
            Tween:Create(b, TweenInfo.new(0.14), { BackgroundColor3 = CONFIG.Accent }):Play()
        end)
        b.MouseLeave:Connect(function()
            Tween:Create(b, TweenInfo.new(0.14), { BackgroundColor3 = CONFIG.Card2 }):Play()
        end)
        b.MouseButton1Click:Connect(function() pcall(cb) end)
    end

    function api.Toggle(self, text, default, cb)
        local card = ensureCard()
        local state = default and true or false
        local row = New("TextButton", {
            Parent = card, LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 32),
            BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        }, card)
        Corner(row, 7)
        New("TextLabel", {
            Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 4, 0, 0),
            Size = UDim2.new(1, -84, 1, 0), Font = CONFIG.Font, TextSize = 13,
            Text = text, TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local sw = New("Frame", {
            Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
            Size = UDim2.new(0, 38, 0, 20), BackgroundColor3 = Color3.fromRGB(52, 56, 86),
            BorderSizePixel = 0,
        }, row)
        Corner(sw, 10)
        local swStroke = Stroke(sw, Color3.fromRGB(86, 92, 136), 1, 0.45)
        local knob = New("Frame", {
            Parent = sw, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0),
            Size = UDim2.new(0, 16, 0, 16), BackgroundColor3 = Color3.fromRGB(196, 200, 222),
            BorderSizePixel = 0,
        }, sw)
        Corner(knob, 8)

        local function paint(on, anim)
            local info = TweenInfo.new(anim and 0.16 or 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            Tween:Create(sw, info, {
                BackgroundColor3 = on and CONFIG.Accent or Color3.fromRGB(52, 56, 86),
            }):Play()
            Tween:Create(swStroke, info, {
                Color = on and CONFIG.Accent2 or Color3.fromRGB(86, 92, 136),
                Transparency = on and 0.1 or 0.45,
            }):Play()
            Tween:Create(knob, info, {
                BackgroundColor3 = on and Color3.new(1, 1, 1) or Color3.fromRGB(196, 200, 222),
                Position = on and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
            }):Play()
        end

        row.MouseEnter:Connect(function()
            Tween:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = 0.93 }):Play()
        end)
        row.MouseLeave:Connect(function()
            Tween:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
        end)
        row.MouseButton1Click:Connect(function()
            state = not state
            paint(state, true)
            pcall(cb, state)
        end)
        paint(state, false)
        if state then pcall(cb, true) end
    end

    function api.Slider(self, text, min, max, default, cb)
        local card = ensureCard()
        local row = New("Frame", {
            Parent = card, LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 44),
            BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        }, card)
        local val = default
        New("TextLabel", {
            Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 4, 0, 2),
            Size = UDim2.new(1, -72, 0, 16), Font = CONFIG.Font, TextSize = 12,
            Text = text, TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local pill = New("Frame", {
            Parent = row, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 1),
            Size = UDim2.new(0, 44, 0, 18), BackgroundColor3 = CONFIG.Accent,
            BackgroundTransparency = 0.8, BorderSizePixel = 0,
        }, row)
        Corner(pill, 6)
        local valLbl = New("TextLabel", {
            Parent = pill, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
            Font = CONFIG.FontBold, TextSize = 11, Text = tostring(val),
            TextColor3 = Color3.fromRGB(205, 200, 255),
        }, pill)
        local bar = New("Frame", {
            Parent = row, Position = UDim2.new(0, 4, 0, 27), Size = UDim2.new(1, -8, 0, 6),
            BackgroundColor3 = Color3.fromRGB(42, 46, 78), BorderSizePixel = 0,
        }, row)
        Corner(bar, 3)
        local fill = New("Frame", {
            Parent = bar, Size = UDim2.new((val - min) / (max - min), 0, 1, 0),
            BackgroundColor3 = CONFIG.Accent, BorderSizePixel = 0,
        }, bar)
        Corner(fill, 3)
        Gradient(fill, CONFIG.Accent, CONFIG.Accent2, 0)
        local knob = New("Frame", {
            Parent = bar, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2,
            Position = UDim2.new((val - min) / (max - min), 0, 0.5, 0),
            Size = UDim2.new(0, 14, 0, 14), BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
        }, bar)
        Corner(knob, 7)
        Stroke(knob, CONFIG.Accent, 2, 0)

        local function paint(pct)
            fill.Size = UDim2.new(pct, 0, 1, 0)
            knob.Position = UDim2.new(pct, 0, 0.5, 0)
        end
        local function set(x)
            if bar.AbsoluteSize.X <= 0 then return end
            local pct = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            val = math.clamp(math.floor(min + (max - min) * pct + 0.5), min, max)
            paint((val - min) / (max - min))
            valLbl.Text = tostring(val)
            pcall(cb, val)
        end
        local held = false
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
                held = true
                set(i.Position.X)
            end
        end)
        TrackConn(UIS.InputChanged:Connect(function(i)
            if held and (i.UserInputType == Enum.UserInputType.MouseMovement
            or i.UserInputType == Enum.UserInputType.Touch) then
                set(i.Position.X)
            end
        end))
        TrackConn(UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
                held = false
            end
        end))
        pcall(cb, val)
    end

    function api.Dropdown(self, text, options, cb)
        local card = ensureCard()
        local box = New("Frame", {
            Parent = card, LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 32),
            ClipsDescendants = true, BackgroundColor3 = CONFIG.Card2, BorderSizePixel = 0,
        }, card)
        Corner(box, 8)
        Stroke(box, Color3.fromRGB(70, 76, 125), 1, 0.6)
        local title = New("TextButton", {
            Parent = box, Size = UDim2.new(1, 0, 0, 32), BorderSizePixel = 0,
            BackgroundTransparency = 1, Font = CONFIG.Font, TextSize = 13,
            Text = text, TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
        }, box)
        New("UIPadding", { Parent = title, PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 26) }, title)
        local arrow = New("TextLabel", {
            Parent = box, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, 16),
            Size = UDim2.new(0, 14, 0, 14), BackgroundTransparency = 1, Font = CONFIG.FontBold,
            TextSize = 11, Text = "▾", TextColor3 = CONFIG.SubText,
        }, box)
        local scroll = New("ScrollingFrame", {
            Parent = box, Position = UDim2.new(0, 0, 0, 32), Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1, ScrollBarThickness = 2, ScrollBarImageColor3 = CONFIG.Accent,
            ScrollBarImageTransparency = 0.3, CanvasSize = UDim2.new(0, 0, 0, 0),
        }, box)
        local lay = New("UIListLayout", {
            Parent = scroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2),
        }, scroll)
        New("UIPadding", {
            Parent = scroll, PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6),
        }, scroll)

        local open = false
        local maxList = 132
        local function fit()
            task.defer(function()
                if not box.Parent then return end
                local contentH = lay.AbsoluteContentSize.Y + 8
                scroll.CanvasSize = UDim2.new(0, 0, 0, contentH)
                if open then
                    local h = math.clamp(contentH, 0, maxList)
                    scroll.Size = UDim2.new(1, 0, 0, h)
                    box.Size = UDim2.new(1, 0, 0, 32 + h)
                else
                    scroll.Size = UDim2.new(1, 0, 0, 0)
                    box.Size = UDim2.new(1, 0, 0, 32)
                end
            end)
        end

        local api2 = {}
        local function add(opt)
            local o = New("TextButton", {
                Parent = scroll, Size = UDim2.new(1, 0, 0, 26), BorderSizePixel = 0,
                BackgroundColor3 = CONFIG.Row, BackgroundTransparency = 0.15,
                Font = CONFIG.Font, TextSize = 12, Text = tostring(opt),
                TextColor3 = CONFIG.Text, AutoButtonColor = false,
            }, scroll)
            Corner(o, 6)
            o.MouseEnter:Connect(function()
                Tween:Create(o, TweenInfo.new(0.1), { BackgroundTransparency = 0 }):Play()
            end)
            o.MouseLeave:Connect(function()
                Tween:Create(o, TweenInfo.new(0.1), { BackgroundTransparency = 0.15 }):Play()
            end)
            o.MouseButton1Click:Connect(function()
                title.Text = text .. ": " .. tostring(opt)
                open = false
                arrow.Text = "▾"
                fit()
                pcall(cb, opt)
            end)
            scroll.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 10)
        end
        function api2.Add(o)
            add(o)
            scroll.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 10)
            fit()
        end
        function api2.Clear()
            for _, c in next, scroll:GetChildren() do
                if c:IsA("TextButton") then c:Destroy() end
            end
            scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
            fit()
        end
        for _, o in next, options do add(o) end

        title.MouseButton1Click:Connect(function()
            open = not open
            arrow.Text = open and "▴" or "▾"
            fit()
        end)
        return api2
    end

    function api.Textbox(self, text, cb)
        local card = ensureCard()
        local box = New("Frame", {
            Parent = card, LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = CONFIG.Card2, BorderSizePixel = 0,
        }, card)
        Corner(box, 8)
        Stroke(box, Color3.fromRGB(70, 76, 125), 1, 0.6)
        New("TextLabel", {
            Parent = box, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 0),
            Size = UDim2.new(0.5, 0, 1, 0), Font = CONFIG.Font, TextSize = 12,
            Text = text, TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
        }, box)
        local tb = New("TextBox", {
            Parent = box, Position = UDim2.new(0.55, 0, 0, 5), Size = UDim2.new(0.4, -4, 0, 22),
            BackgroundColor3 = CONFIG.Bg, Font = CONFIG.Font, TextSize = 12, Text = "",
            TextColor3 = CONFIG.Text, PlaceholderText = "...", PlaceholderColor3 = CONFIG.SubText,
            ClearTextOnFocus = false, BorderSizePixel = 0,
        }, box)
        Corner(tb, 6)
        tb.FocusLost:Connect(function() pcall(cb, tb.Text) end)
    end

    return api
end

-- notificaciones internas (toasts)
local ToastHolder = New("Frame", {
    Name = "Toasts", Parent = Main, ZIndex = 70, BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -14),
    Size = UDim2.new(0, 280, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
}, Main)
New("UIListLayout", {
    Parent = ToastHolder, SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right,
    Padding = UDim.new(0, 6),
}, ToastHolder)

function Hub.Toast(title, text, color)
    local col = color or CONFIG.Accent
    local t = New("Frame", {
        Parent = ToastHolder, Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = CONFIG.Card2,
        BorderSizePixel = 0, BackgroundTransparency = 1,
    }, ToastHolder)
    Corner(t, 9)
    local st = Stroke(t, col, 1, 1)
    local bar = New("Frame", {
        Parent = t, Size = UDim2.new(0, 4, 1, -14), Position = UDim2.new(0, 8, 0, 7),
        BackgroundColor3 = col, BorderSizePixel = 0, BackgroundTransparency = 1,
    }, t)
    Corner(bar, 2)
    local tt = New("TextLabel", {
        Parent = t, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0, 6),
        Size = UDim2.new(1, -26, 0, 14), Font = CONFIG.FontBold, TextSize = 12,
        Text = title, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1,
    }, t)
    local tx = New("TextLabel", {
        Parent = t, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0, 22),
        Size = UDim2.new(1, -26, 0, 20), Font = CONFIG.Font, TextSize = 11,
        Text = text, TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd,
    }, t)
    local info = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    Tween:Create(t, info, { BackgroundTransparency = 0.04 }):Play()
    Tween:Create(st, info, { Transparency = 0.45 }):Play()
    Tween:Create(bar, info, { BackgroundTransparency = 0 }):Play()
    Tween:Create(tt, info, { TextTransparency = 0 }):Play()
    Tween:Create(tx, info, { TextTransparency = 0 }):Play()
    task.delay(4.5, function()
        if not t.Parent then return end
        Tween:Create(t, info, { BackgroundTransparency = 1 }):Play()
        Tween:Create(st, info, { Transparency = 1 }):Play()
        Tween:Create(bar, info, { BackgroundTransparency = 1 }):Play()
        Tween:Create(tt, info, { TextTransparency = 1 }):Play()
        Tween:Create(tx, info, { TextTransparency = 1 }):Play()
        task.delay(0.3, function() if t.Parent then t:Destroy() end end)
    end)
end

-- botón flotante para reabrir cuando la ventana está oculta
local Float = New("TextButton", {
    Name = "FloatBtn", Parent = Gui, ZIndex = 100, AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.new(0, 42, 0, 42),
    BackgroundColor3 = CONFIG.Accent, BorderSizePixel = 0, Text = "N",
    Font = CONFIG.FontBold, TextSize = 17, TextColor3 = Color3.new(1, 1, 1),
    AutoButtonColor = false, Visible = false,
}, Gui)
Corner(Float, 12)
Gradient(Float, CONFIG.Accent, CONFIG.Accent2, 45)
Stroke(Float, Color3.new(1, 1, 1), 1, 0.6)

local visible = true
local minimized = false
local function SetVisible(v)
    visible = v
    Main.Visible = v
    Float.Visible = not v
end
Float.MouseButton1Click:Connect(function() SetVisible(true) end)

local function ApplyMinimized(min)
    minimized = min
    MinBtn.Text = min and "+" or "–"
    Body.Visible = not min
    Tween:Create(Main, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = min and UDim2.new(0, CONFIG.W, 0, 48) or UDim2.new(0, CONFIG.W, 0, CONFIG.H),
    }):Play()
end
MinBtn.MouseButton1Click:Connect(function() ApplyMinimized(not minimized) end)
CloseBtn.MouseButton1Click:Connect(function() SetVisible(false) end)

-- drag
local function Drag(handle, target)
    local dragging, start, origin
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, origin = true, i.Position, target.Position
        end
    end)
    TrackConn(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X,
                                        origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end))
    TrackConn(UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
end
Drag(Top, Main)

TrackConn(UIS.InputBegan:Connect(function(i, gp)
    if gp or i.KeyCode ~= CONFIG.ToggleKey then return end
    SetVisible(not visible)
end))

-- nivel del jugador en la barra superior
task.spawn(function()
    while Gui.Parent do
        pcall(function()
            local lvl = Level()
            if lvl and lvl > 0 then LevelPill.Text = "Lv. " .. tostring(lvl) end
        end)
        task.wait(1)
    end
end)

-- ------------------------- helpers de juego -------------------------
local function Char() return LP.Character end
local function HRP() local c = Char() return c and c:FindFirstChild("HumanoidRootPart") end
local function Hum() local c = Char() return c and c:FindFirstChildOfClass("Humanoid") end
local function Alive()
    local h, hrp = Hum(), HRP()
    return h and hrp and h.Health > 0
end

local function ResetVel(hrp)
    if not hrp then return end
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
end

local tpTween
function Hub.TP(pos, speed)
    local hrp = HRP()
    if not hrp or not pos then return end
    if tpTween then tpTween:Cancel(); tpTween = nil end
    local d = (pos.Position - hrp.Position).Magnitude
    if d < 60 then hrp.CFrame = pos; ResetVel(hrp); return end
    tpTween = Tween:Create(hrp, TweenInfo.new(d / (speed or 300), Enum.EasingStyle.Linear), { CFrame = pos })
    tpTween:Play()
end

function Hub.Equip(name)
    local char, pack = Char(), LP.Backpack
    if char and char:FindFirstChild(name) then return end
    local tool = pack and pack:FindFirstChild(name)
    if tool and char then pcall(function() char.Humanoid:EquipTool(tool) end) end
end

function Hub.Haki()
    local char = Char()
    if char and not char:FindFirstChild("HasBuso") then Call("BuyHaki", "Buso") end
end

local hopping = false
function Hub.Hop()
    if hopping then return end
    hopping = true
    task.delay(4, function() hopping = false end)
    local ok, res = pcall(function()
        return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId
            .. "/servers/Public?sortOrder=Asc&limit=100")
    end)
    if not ok then return end
    local ok2, data = pcall(function() return HttpService:JSONDecode(res).data end)
    if not ok2 then return end
    for _, s in next, data do
        if s.playing < s.maxPlayers then
            pcall(function() Teleport:TeleportToPlaceInstance(game.PlaceId, s.id, LP) end)
            return
        end
    end
end

function Hub.Enemies()
    local e = Workspace:FindFirstChild("Enemies")
    return e and e:GetChildren() or {}
end

function Hub.FindMob(name)
    -- los mobs ya no traen el sufijo "[Lv. X]" en el nombre; aceptar ambos formatos
    local base = (name:gsub("%s*%[Lv%.%s*%d+%]%s*$", ""))
    local hrp = HRP()
    local best, bestD = nil, math.huge
    for _, m in next, Hub.Enemies() do
        local h = m:FindFirstChildOfClass("Humanoid")
        local mh = m:FindFirstChild("HumanoidRootPart")
        if h and mh and h.Health > 0
            and (m.Name == name or m.Name == base or m.Name:sub(1, #base) == base) then
            local d = hrp and (mh.Position - hrp.Position).Magnitude or 0
            if d < bestD then bestD = d; best = m end
        end
    end
    return best
end

-- busca un spawn base en Workspace._WorldOrigin.EnemySpawns por nombre prefijo
-- p.ej. FindMobSpawn("Desert Officer") devuelve la CFrame del spawn correspondiente
function Hub.FindMobSpawn(baseName)
    local spawns = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("EnemySpawns")
    if not spawns then return nil end
    local hrp = HRP()
    local best, bestD = nil, math.huge
    for _, s in next, spawns:GetChildren() do
        -- el nombre del spawn trae "[Lv. X]", quitamos ese sufijo para comparar
        local sBase = (s.Name:gsub("%s*%[Lv%.%s*%d+%]%s*$", ""))
        if s.Name:find(baseName) or sBase:find(baseName) then
            local pos = s.Position
            local d = hrp and (pos - hrp.Position).Magnitude or 0
            if d < bestD then bestD = d; best = s.CFrame end
        end
    end
    return best
end

-- ------------------------- Bring Mobs / Hover -------------------------
-- Bring Mobs: junta a todos los NPCs cercanos en un solo punto y los congela
local frozen = {}
local lastAnchor, lastAnchorAt = nil, 0

local function GatherActive()
    return F.BringMob or F.Magnet or F.BringFast or F.SuperBring
end

local function GatherSpacing()
    if F.SuperBring then return 2 end
    if F.BringFast then return 2.5 end
    return math.clamp(tonumber(F.BringDist) or 3, 1, 10)
end

local function UnfreezeMob(mob)
    local info = frozen[mob]
    if not info then return end
    frozen[mob] = nil
    local hrp = info.hrp
    if hrp and hrp.Parent then pcall(function() hrp.Anchored = info.anchored end) end
end

function Hub.ReleaseBrought()
    for mob in next, frozen do
        local info = frozen[mob]
        frozen[mob] = nil
        local hrp = info and info.hrp
        if hrp and hrp.Parent then pcall(function() hrp.Anchored = info.anchored end) end
    end
    lastAnchor = nil
end

local groundRay = RaycastParams.new()
groundRay.FilterType = Enum.RaycastFilterType.Exclude
local function GroundCenter(hrp)
    local char = Char()
    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    groundRay.FilterDescendantsInstances = { char, enemiesFolder }
    local hit = Workspace:Raycast(hrp.Position, Vector3.new(0, -120, 0), groundRay)
    local y = hit and (hit.Position.Y + 3) or (hrp.Position.Y - 3)
    return Vector3.new(hrp.Position.X, y, hrp.Position.Z)
end

-- Y de la superficie del agua por encima de 'pos' (nil si no hay agua)
local function WaterSurfaceY(pos)
    local origin = pos + Vector3.new(0, 50, 0)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local okc, char = pcall(function() return Char() end)
    if okc and char then params.FilterDescendantsInstances = { char } end
    local okr, hit = pcall(function()
        return Workspace:Raycast(origin, Vector3.new(0, -1, 0), params)
    end)
    if okr and hit then return hit.Position.Y end
    return nil
end

local function MobAlive(m)
    if not m or not m:IsDescendantOf(Workspace) then return false end
    local h = m:FindFirstChildOfClass("Humanoid")
    local mh = m:FindFirstChild("HumanoidRootPart")
    return h and mh and h.Health > 0
end

local function MoveToRing(m, center, idx, spacing)
    local mh = m:FindFirstChild("HumanoidRootPart")
    if not mh then return end
    local ang = idx * 2.39996323
    local rad = spacing * math.sqrt(idx)
    local pos = center + Vector3.new(math.cos(ang) * rad, 0, math.sin(ang) * rad)
    if not mh.Anchored then mh.Anchored = true end
    mh.CFrame = CFrame.new(pos)
end

function Hub.BringNearby(anchorMob, radius, spacing)
    local hrp = HRP()
    if not hrp then return end
    radius = radius or 130
    spacing = spacing or 3
    -- liberar mobs muertos o que ya no existen
    for mob in next, frozen do
        local h = mob:FindFirstChildOfClass("Humanoid")
        local mh = mob:FindFirstChild("HumanoidRootPart")
        if not mob:IsDescendantOf(Workspace) or not h or h.Health <= 0 or not mh then
            UnfreezeMob(mob)
        end
    end
    -- El mob ancla se queda quieto en el centro (el jugador se pone encima
    -- de el) y los demas forman un anillo a su alrededor. Si llega la
    -- llamada de Magnet sin ancla en el mismo frame, se reutiliza el ancla
    -- reciente para que ambos bucles no se peleen ni el grupo derive.
    local now = os.clock()
    local anchor = anchorMob
    if not MobAlive(anchor) then anchor = nil end
    if not anchor and MobAlive(lastAnchor) and (now - lastAnchorAt) < 0.2 then
        anchor = lastAnchor
    end
    local center, skip
    if anchor then
        lastAnchor, lastAnchorAt = anchor, now
        center = anchor.HumanoidRootPart.Position
        skip = anchor
    else
        center = GroundCenter(hrp)
        skip = nil
    end
    if skip then
        local mh = skip.HumanoidRootPart
        if not frozen[skip] or frozen[skip].hrp ~= mh then
            frozen[skip] = { hrp = mh, anchored = mh.Anchored }
        end
        if not mh.Anchored then mh.Anchored = true end
    end
    local idx = 0
    for _, m in next, Hub.Enemies() do
        if m ~= skip then
            local mh = m:FindFirstChild("HumanoidRootPart")
            local h = m:FindFirstChildOfClass("Humanoid")
            if mh and h and h.Health > 0 and (mh.Position - hrp.Position).Magnitude <= radius then
                if not frozen[m] or frozen[m].hrp ~= mh then
                    frozen[m] = { hrp = mh, anchored = mh.Anchored }
                end
                idx = idx + 1
                MoveToRing(m, center, idx, spacing)
            end
        end
    end
end

-- compatibilidad con llamadas viejas
function Hub.BringMob(mob, dist)
    Hub.BringNearby(mob, 130, dist)
end

-- coloca al jugador 'height' studs (15-30) encima del objetivo
function Hub.HoverAbove(target, height)
    local hrp = HRP()
    if not hrp or not target then return end
    local part = target
    if not target:IsA("BasePart") then
        part = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
    end
    if not part then return end
    local h = math.clamp(tonumber(height or F.FarmHeight) or 24, 15, 30)
    hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, h, 0))
    -- sin resetear velocidad la gravedad se acumula entre frames y el jugador
    -- se hunde poco a poco hasta quedar al alcance melee del NPC
    ResetVel(hrp)
end

-- ============================================================
--  COMBATE (Blox Fruits dic 2026)
--  El arma real se dispara con RegisterAttack + RegisterHit
--  (ReplicatedStorage.Modules.Net). El cliente arma su caja de
--  golpe con las partes etiquetadas "WeaponHitbox"/"Blade"; por eso
--  ademas agregamos una parte gigante invisible al personaje para
--  que los clics normales tambien conecten a distancia (Hitbox Extender).
-- ============================================================
local CombatUtil, HitRemote, AttackRemote
local nextCombatTry = 0

local function EnsureCombat()
    if HitRemote and AttackRemote then return true end
    local now = os.clock()
    if now < nextCombatTry then return false end
    nextCombatTry = now + 1
    pcall(function()
        local modules = Replicated:FindFirstChild("Modules")
        if not modules then return end
        if not CombatUtil then
            local cu = modules:FindFirstChild("CombatUtil")
            if cu then CombatUtil = require(cu) end
        end
        local netMod = modules:FindFirstChild("Net")
        if netMod then
            local net = require(netMod)
            HitRemote = HitRemote or net:RemoteEvent("RegisterHit")
            AttackRemote = AttackRemote or net:RemoteEvent("RegisterAttack")
        end
    end)
    return HitRemote ~= nil and AttackRemote ~= nil
end
task.spawn(function() pcall(EnsureCombat) end)

local HIT_PARTS = {
    "LeftFoot", "RightFoot", "UpperTorso", "LowerTorso", "Head",
    "LeftHand", "RightHand", "LeftLowerArm", "RightLowerArm",
    "Torso", "Left Leg", "Right Leg", "Left Arm", "Right Arm", "HumanoidRootPart",
}

local function HitPartOf(mob)
    if not mob then return nil end
    for _, n in ipairs(HIT_PARTS) do
        local p = mob:FindFirstChild(n)
        if p and p:IsA("BasePart") then return p end
    end
    for _, d in ipairs(mob:GetDescendants()) do
        if d:IsA("BasePart") then return d end
    end
end

local MELEE_TOOLS = {
    "Combat", "Black Leg", "Electro", "Fishman Karate", "Superhuman",
    "Death Step", "Sharkman Karate", "Electric Claw", "Dragon Talon",
}

local function EnsureWeapon()
    local char = Char()
    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then return tool end
    -- sin arma equipada: buscar cualquier estilo de pelea en la mochila
    for _, n in ipairs(MELEE_TOOLS) do
        if char:FindFirstChild(n) then return char:FindFirstChild(n) end
        if LP.Backpack and LP.Backpack:FindFirstChild(n) then
            Hub.Equip(n)
            local t = char:FindFirstChild(n)
            if t then return t end
        end
    end
    return char:FindFirstChildOfClass("Tool")
end

local attackCombo = 0
function Hub.SendHit(mob, partOverride)
    if not mob then return false end
    local char, hrp = Char(), HRP()
    local hum = Hum()
    if not char or not hrp or not hum or hum.Health <= 0 then return false end
    local mobHum = mob:FindFirstChildOfClass("Humanoid")
    if not mobHum or mobHum.Health <= 0 then return false end
    local part = partOverride or HitPartOf(mob)
    if not part then return false end
    -- el servidor valida el alcance: < 40 studs (margen de seguridad 39)
    if (part.Position - hrp.Position).Magnitude > 39 then return false end
    local tool = EnsureWeapon()
    if not tool then return false end
    if EnsureCombat() then
        attackCombo = (attackCombo % 4) + 1
        local combo = attackCombo
        pcall(function() AttackRemote:FireServer(0.5, combo) end)
        task.delay(0.04, function()
            if part and part.Parent and mobHum.Parent and mobHum.Health > 0 then
                pcall(function() HitRemote:FireServer(part, {}) end)
            end
        end)
        return true
    end
    -- respaldo: ataque real del controlador (solo alcanza cerca / con hitbox)
    local ok = pcall(function()
        local controllers = Replicated:FindFirstChild("Controllers")
        local cc = controllers and controllers:FindFirstChild("CombatController")
        local tool = EnsureWeapon()
        if cc and tool then require(cc):Attack(tool) end
    end)
    return ok
end

-- Hitbox Extender: parte invisible gigante con tag WeaponHitbox
local function UpdateHitbox(hrp)
    local char = Char()
    if not char then return end
    local box = char:FindFirstChild("NovaAuraHitbox")
    if not (F.KillAura and hrp) then
        if box then box:Destroy() end
        return
    end
    if not box then
        box = Instance.new("Part")
        box.Name = "NovaAuraHitbox"
        box.Anchored = true
        box.CanCollide = false
        box.CanQuery = false
        box.CanTouch = false
        box.Transparency = 1
        box.Parent = char
        pcall(function() box:AddTag("WeaponHitbox") end)
    end
    local range = math.clamp(tonumber(F.KillAuraRange) or 25, 5, 39)
    local size = (range + 2) * 2
    box.Size = Vector3.new(size, size, size)
    box.CFrame = CFrame.new(hrp.Position)
end

-- Scheduler: un golpe por intervalo global (Fast Attack = varios por segundo)
local lastHitAt = 0
local attackCursor = 0
function Hub.AttackTargets(targets)
    if not targets or #targets == 0 then return false end
    local interval = 0.4
    if F.FastAttack then
        local speed = math.clamp(tonumber(F.FastSpeed) or 5, 1, 20)
        -- minimo 0.2s: el servidor limita a ~2.5-3 golpes/s; por debajo solo
        -- se desperdician intentos (el dano real no sube)
        interval = math.max(0.2, math.min(0.4, 1 / speed))
    end
    local now = os.clock()
    if now - lastHitAt < interval then return false end
    -- jitter para no quedar sincronizado con el rate-limit del servidor
    -- (si no, con varios objetivos se reparten siempre igual y algunos no reciben)
    lastHitAt = now + interval * (math.random() * 0.4 - 0.2)
    attackCursor = attackCursor + 1
    local mob = targets[(attackCursor % #targets) + 1]
    return Hub.SendHit(mob)
end

local function Attack(mob)
    if mob then Hub.AttackTargets({ mob }) end
end

function Hub.FastAttack(mob, speed)
    if mob then Hub.AttackTargets({ mob }) end
end

function Hub.AttackAir(mobs)
    if mobs and #mobs > 0 then Hub.AttackTargets(mobs) end
end

-- ------------------------- quests por nivel -------------------------
-- {min, max, mob, quest, stage, cf, entrance}
-- ------------------------- quests por nivel -------------------------
-- {min, max, "Nombre [Lv. X]", "Quest", etapa, CFrame, [entrada]}
-- Indice 1 = inicio Pirata - Indice 2 = inicio Marine
local QUESTS1 = {
    {1,9,"Bandit [Lv. 5]","BanditQuest1",1,CFrame.new(1059.37195,15.4495068,1550.4231,0.939700544,0,-0.341998369,0,1,0,0.341998369,0,0.939700544)},
    {1,9,"Trainee [Lv. 5]","MarineQuest1",1,CFrame.new(-2566.4296875,6.8556680679321,2045.2561035156)},
    {10,14,"Monkey [Lv. 14]","JungleQuest",1,CFrame.new(-1598.08911,35.5501175,153.377838,0,0,1,0,1,0,-1,0,0)},
    {15,29,"Gorilla [Lv. 20]","JungleQuest",2,CFrame.new(-1598.08911,35.5501175,153.377838,0,0,1,0,1,0,-1,0,0)},
    {30,39,"Pirate [Lv. 35]","BuggyQuest1",1,CFrame.new(-1141.07483,4.10001802,3831.5498,0.965929627,0,-0.258804798,0,1,0,0.258804798,0,0.965929627)},
    {40,59,"Brute [Lv. 45]","BuggyQuest1",2,CFrame.new(-1141.07483,4.10001802,3831.5498,0.965929627,0,-0.258804798,0,1,0,0.258804798,0,0.965929627)},
    {60,74,"Desert Bandit [Lv. 60]","DesertQuest",1,CFrame.new(894.488647,5.14000702,4392.43359,0.819155693,0,-0.573571265,0,1,0,0.573571265,0,0.819155693)},
    {75,89,"Desert Officer [Lv. 75]","DesertQuest",2,CFrame.new(894.488647,5.14000702,4392.43359,0.819155693,0,-0.573571265,0,1,0,0.573571265,0,0.819155693)},
    {90,99,"Snow Bandit [Lv. 90]","SnowQuest",1,CFrame.new(1389.74451,88.1519318,-1298.90796,-0.342042685,0,0.939684391,0,1,0,-0.939684391,0,-0.342042685)},
    {100,119,"Snowman [Lv. 100]","SnowQuest",2,CFrame.new(1389.74451,88.1519318,-1298.90796,-0.342042685,0,0.939684391,0,1,0,-0.939684391,0,-0.342042685)},
    {120,149,"Chief Petty Officer [Lv. 120]","MarineQuest2",1,CFrame.new(-5039.58643,27.3500385,4324.68018,0,0,-1,0,1,0,1,0,0)},
    {150,174,"Sky Bandit [Lv. 150]","SkyQuest",1,CFrame.new(-4839.53027,716.368591,-2619.44165,0.866007268,0,0.500031412,0,1,0,-0.500031412,0,0.866007268)},
    {175,189,"Dark Master [Lv. 175]","SkyQuest",2,CFrame.new(-4839.53027,716.368591,-2619.44165,0.866007268,0,0.500031412,0,1,0,-0.500031412,0,0.866007268)},
    {190,209,"Prisoner [Lv. 190]","PrisonerQuest",1,CFrame.new(5308.93115,1.65517521,475.120514,-0.0894274712,0,-0.995993316,0,1,0,0.995993316,0,-0.0894274712)},
    {210,219,"Dangerous Prisoner [Lv. 210]","PrisonerQuest",2,CFrame.new(5308.93115,1.65517521,475.120514,-0.0894274712,0,-0.995993316,0,1,0,0.995993316,0,-0.0894274712)},
    {220,249,"Ruthless Prisoner [Lv. 220]","PrisonerQuest",3,CFrame.new(5308.93115,1.65517521,475.120514,-0.0894274712,0,-0.995993316,0,1,0,0.995993316,0,-0.0894274712)},
    {250,274,"Toga Warrior [Lv. 250]","ColosseumQuest",1,CFrame.new(-1580.04663,6.35000277,-2986.47534,-0.515037298,0,-0.857167721,0,1,0,0.857167721,0,-0.515037298)},
    {275,299,"Gladiator [Lv. 275]","ColosseumQuest",2,CFrame.new(-1580.04663,6.35000277,-2986.47534,-0.515037298,0,-0.857167721,0,1,0,0.857167721,0,-0.515037298)},
    {300,324,"Military Soldier [Lv. 300]","MagmaQuest",1,CFrame.new(-5313.37012,10.9500084,8515.29395,-0.499959469,0,0.866048813,0,1,0,-0.866048813,0,-0.499959469)},
    {325,374,"Military Spy [Lv. 325]","MagmaQuest",2,CFrame.new(-5313.37012,10.9500084,8515.29395,-0.499959469,0,0.866048813,0,1,0,-0.866048813,0,-0.499959469)},
    {375,399,"Fishman Warrior [Lv. 375]","FishmanQuest",1,CFrame.new(61122.65234375,18.497442245483,1569.3997802734),Vector3.new(61163.8515625,11.6796875,1819.7841796875)},
    {400,449,"Fishman Commando [Lv. 400]","FishmanQuest",2,CFrame.new(61122.65234375,18.497442245483,1569.3997802734),Vector3.new(61163.8515625,11.6796875,1819.7841796875)},
    {450,474,"God's Guard [Lv. 450]","SkyExp1Quest",1,CFrame.new(-4721.88867,843.874695,-1949.96643,0.996191859,0,-0.0871884301,0,1,0,0.0871884301,0,0.996191859),Vector3.new(-4607.82275,872.54248,-1667.55688)},
    {475,524,"Shanda [Lv. 475]","SkyExp1Quest",2,CFrame.new(-7859.09814,5544.19043,-381.476196,-0.422592998,0,0.906319618,0,1,0,-0.906319618,0,-0.422592998),Vector3.new(-7894.6176757813,5547.1416015625,-380.29119873047)},
    {525,549,"Royal Squad [Lv. 525]","SkyExp2Quest",1,CFrame.new(-7906.81592,5634.6626,-1411.99194,0,0,-1,0,1,0,1,0,0)},
    {550,624,"Royal Soldier [Lv. 550]","SkyExp2Quest",2,CFrame.new(-7906.81592,5634.6626,-1411.99194,0,0,-1,0,1,0,1,0,0)},
    {625,649,"Galley Pirate [Lv. 625]","FountainQuest",1,CFrame.new(5259.81982,37.3500175,4050.0293,0.087131381,0,0.996196866,0,1,0,-0.996196866,0,0.087131381)},
    {650,math.huge,"Galley Captain [Lv. 650]","FountainQuest",2,CFrame.new(5259.81982,37.3500175,4050.0293,0.087131381,0,0.996196866,0,1,0,-0.996196866,0,0.087131381)},
    -- Nuevos enemigos Sea 1 (etapas 3 y jefes, rangos 3000+ para no romper CheckQuest en niveles bajos):
    {3000,3024,"Gorilla King [Lv. 20] [Boss]","JungleQuest",3,CFrame.new(-1193.9,10.7,-549.8)},
    {3025,3049,"Yeti [Lv. 105] [Boss]","SnowQuest",3,CFrame.new(1181.7,104.0,-1616.9)},
    {3050,3074,"Chef [Lv. 55] [Boss]","BuggyQuest1",3,CFrame.new(-1120.5,54.7,4121.2)},
    {3075,3099,"Vice Admiral [Lv. 130] [Boss]","MarineQuest2",2,CFrame.new(-5010.8,15.1,4383.7)},
    {3100,3124,"Magma General [Lv. 350] [Boss]","MagmaQuest",3,CFrame.new(-5625.7,55.4,8623.0)},
    {3125,3149,"Fishman Lord [Lv. 425] [Boss]","FishmanQuest",3,CFrame.new(61352.9,67.2,1029.1)},
    {3150,3174,"Wysper [Lv. 500] [Boss]","SkyExp1Quest",3,CFrame.new(-6271.6,5472.8,1887.8)},
    {3175,3199,"Thunder God [Lv. 575] [Boss]","SkyExp2Quest",3,CFrame.new(-7125.4,5596.1,111.5)},
    {3200,3224,"Cyborg [Lv. 675] [Boss]","FountainQuest",3,CFrame.new(6252.4,9.3,4941.4)},
    {3225,3249,"Ice Admiral [Lv. 700] [Boss]","FountainQuest",3,CFrame.new(1212.4,20.4,-1429.6)},
    {3250,3274,"Saber Expert [Lv. 200] [Boss]","ColosseumQuest",3,CFrame.new(-1527.2,34.1,-33.2)},
    -- Lower Skylands (Nv. 150 - 175): islas flotantes después del muelle
    {150,174,"Sky Bandit [Lv. 150]","LowerSkyQuest",1,CFrame.new(-492.71,65.22,3951.22,0.97,0,0.23,0,1,0,-0.23,0,0.97)},
    {175,199,"Dark Master [Lv. 175]","LowerSkyQuest",2,CFrame.new(-512.34,78.45,4021.89,-0.13,0,-0.99,0,1,0,0.13,0,-0.99)},
    -- Upper Skylands Zona 1 (Nv. 450 - 500): entrada y ruinas (primeras nubes)
    {450,474,"God's Guard [Lv. 450]","UpperSkyQuest",1,CFrame.new(-2180.54,27.82,-6741.55,-0.97,0,0.26,0,1,0,-0.26,0,-0.97)},
    {475,499,"Shanda [Lv. 475]","UpperSkyQuest",2,CFrame.new(5446.88,601.63,749.46)},
    {500,524,"Sky Warlord [Lv. 500]","UpperSkyQuest",3,CFrame.new(-6271.6,5472.8,1887.8)}, -- Antes Wysper
    -- Upper Skylands Zona 2 (Nv. 525 - 575): segunda sub-isla y palacio
    {525,549,"Royal Squad [Lv. 525]","UpperSkyQuest",4,CFrame.new(2180.54,28.73,-6740.06)},
    {550,574,"Royal Soldier [Lv. 550]","UpperSkyQuest",5,CFrame.new(2179.99,28.73,-6740.06)},
    {575,599,"Lightning God [Lv. 575]","UpperSkyQuest",6,CFrame.new(-7125.4,5596.1,111.5)}, -- Antes Thunder God
},
}
local QUESTS2 = {
{700,724,"Raider [Lv. 700]","Area1Quest",1,CFrame.new(-429.54,71.77,1836.18,-0.22,0,-0.97,0,1,0,0.97,0,-0.22)},
    {725,774,"Mercenary [Lv. 725]","Area1Quest",2,CFrame.new(-429.54,71.77,1836.18,-0.22,0,-0.97,0,1,0,0.97,0,-0.22)},
    {775,799,"Swan Pirate [Lv. 775]","Area2Quest",1,CFrame.new(638.44,71.77,918.28,0.14,0,0.99,0,1,0,-0.99,0,0.14)},
    {800,874,"Factory Staff [Lv. 800]","Area2Quest",2,CFrame.new(632.70,73.11,918.67,0,0,-1,0,1,0,1,0,0)},
    {875,899,"Marine Lieutenant [Lv. 875]","MarineQuest3",1,CFrame.new(-2440.80,71.71,-3216.07,0.87,0,0.50,0,1,0,-0.50,0,0.87)},
    {900,949,"Marine Captain [Lv. 900]","MarineQuest3",2,CFrame.new(-2440.80,71.71,-3216.07,0.87,0,0.50,0,1,0,-0.50,0,0.87)},
    {950,974,"Zombie [Lv. 950]","ZombieQuest",1,CFrame.new(-5497.06,47.59,-795.24,-0.29,0,-0.96,0,1,0,0.96,0,-0.29)},
    {975,999,"Vampire [Lv. 975]","ZombieQuest",2,CFrame.new(-5497.06,47.59,-795.24,-0.29,0,-0.96,0,1,0,0.96,0,-0.29)},
    {1000,1049,"Snow Trooper [Lv. 1000]","SnowMountainQuest",1,CFrame.new(609.86,400.12,-5372.26,-0.37,0,0.93,0,1,0,-0.93,0,-0.37)},
    {1050,1099,"Winter Warrior [Lv. 1050]","SnowMountainQuest",2,CFrame.new(609.86,400.12,-5372.26,-0.37,0,0.93,0,1,0,-0.93,0,-0.37)},
    {1100,1124,"Lab Subordinate [Lv. 1100]","IceSideQuest",1,CFrame.new(-6064.07,15.24,-4902.98,0.45,0,-0.89,0,1,0,0.89,0,0.45)},
    {1125,1174,"Horned Warrior [Lv. 1125]","IceSideQuest",2,CFrame.new(-6064.07,15.24,-4902.98,0.45,0,-0.89,0,1,0,0.89,0,0.45)},
    {1175,1199,"Magma Ninja [Lv. 1175]","FireSideQuest",1,CFrame.new(-5428.03,15.06,-5299.43,-0.88,0,0.47,0,1,0,-0.47,0,-0.88)},
    {1200,1249,"Lava Pirate [Lv. 1200]","FireSideQuest",2,CFrame.new(-5428.03,15.06,-5299.43,-0.88,0,0.47,0,1,0,-0.47,0,-0.88)},
    {1250,1274,"Ship Deckhand [Lv. 1250]","ShipQuest1",1,CFrame.new(1037.80,125.09,32911.60),Vector3.new(923.21,126.98,32852.83)},
    {1275,1299,"Ship Engineer [Lv. 1275]","ShipQuest1",2,CFrame.new(1037.80,125.09,32911.60),Vector3.new(923.21,126.98,32852.83)},
    {1300,1324,"Ship Steward [Lv. 1300]","ShipQuest2",1,CFrame.new(968.81,125.09,33244.13),Vector3.new(923.21,126.98,32852.83)},
    {1325,1349,"Ship Officer [Lv. 1325]","ShipQuest2",2,CFrame.new(968.81,125.09,33244.13),Vector3.new(923.21,126.98,32852.83)},
    {1350,1374,"Arctic Warrior [Lv. 1350]","FrostQuest",1,CFrame.new(5667.66,26.80,-6486.09,-0.93,0,-0.36,0,1,0,0.36,0,-0.93),Vector3.new(-6508.56,5000.03,-132.84)},
    {1375,1424,"Snow Lurker [Lv. 1375]","FrostQuest",2,CFrame.new(5667.66,26.80,-6486.09,-0.93,0,-0.36,0,1,0,0.36,0,-0.93)},
    {1425,1449,"Sea Soldier [Lv. 1425]","ForgottenQuest",1,CFrame.new(-3054.44,235.54,-10142.82,0.99,0,-0.14,0,1,0,0.14,0,0.99)},
    {1450,1499,"Water Fighter [Lv. 1450]","ForgottenQuest",2,CFrame.new(-3054.44,235.54,-10142.82,0.99,0,-0.14,0,1,0,0.14,0,0.99)},
    -- Nuevos enemigos Sea 2 (rangos 2000+ para no romper CheckQuest en niveles bajos):
    {2000,2024,"Diamond [Lv. 750]","Area2Quest",3,CFrame.new(-429.54,71.77,1836.18,-0.22,0,-0.97,0,1,0,0.97,0,-0.22)},
    {2025,2049,"Jeremy [Lv. 850]","Area2Quest",3,CFrame.new(638.44,71.77,918.28,0.14,0,0.99,0,1,0,-0.99,0,0.14)},
    {2050,2074,"Orbitus [Lv. 925]","MarineQuest3",3,CFrame.new(-2440.80,71.71,-3216.07,0.87,0,0.50,0,1,0,-0.50,0,0.87)},
    {2075,2099,"Smoke Admiral [Lv. 1150]","FireSideQuest",3,CFrame.new(-5428.03,15.06,-5299.43,-0.88,0,0.47,0,1,0,-0.47,0,-0.88)},
    {2100,2124,"Ice Admiral [Lv. 1400]","FrostQuest",3,CFrame.new(5667.66,26.80,-6486.09,-0.93,0,-0.36,0,1,0,0.36,0,-0.93)},
    {2125,2149,"Tide Keeper [Lv. 1475]","ForgottenQuest",3,CFrame.new(-3054.44,235.54,-10142.82,0.99,0,-0.14,0,1,0,0.14,0,0.99)},
    {2150,2174,"Darkbeard [Lv. 1000] (Raid Boss)","Area2Quest",3,CFrame.new(-429.54,71.77,1836.18,-0.22,0,-0.97,0,1,0,0.97,0,-0.22)},
}
local QUESTS3 = {
{1500,1524,"Pirate Millionaire [Lv. 1500]","PiratePortQuest",1,CFrame.new(-290.07,42.90,5581.59,0.97,0,-0.26,0,1,0,0.26,0,0.97)},
    {1525,1574,"Pistol Billionaire [Lv. 1525]","PiratePortQuest",2,CFrame.new(-290.07,42.90,5581.59,0.97,0,-0.26,0,1,0,0.26,0,0.97)},
    {1575,1599,"Dragon Crew Warrior [Lv. 1575]","AmazonQuest",1,CFrame.new(5832.84,51.68,-1101.52,0.90,0,-0.44,0,1,0,0.44,0,0.90)},
    {1600,1624,"Dragon Crew Archer [Lv. 1600]","AmazonQuest",2,CFrame.new(5833.11,51.60,-1103.07)},
    {1625,1649,"Female Islander [Lv. 1625]","AmazonQuest2",1,CFrame.new(5446.88,601.63,749.46)},
    {1650,1699,"Giant Islander [Lv. 1650]","AmazonQuest2",2,CFrame.new(5446.88,601.63,749.46)},
    {1700,1724,"Marine Commodore [Lv. 1700]","MarineTreeIsland",1,CFrame.new(2180.54,27.82,-6741.55,-0.97,0,0.26,0,1,0,-0.26,0,-0.97)},
    {1725,1774,"Marine Rear Admiral [Lv. 1725]","MarineTreeIsland",2,CFrame.new(2179.99,28.73,-6740.06)},
    {1775,1799,"Fishman Raider [Lv. 1775]","DeepForestIsland3",1,CFrame.new(-10581.66,330.87,-8761.19,-0.88,0,0.47,0,1,0,-0.47,0,-0.88)},
    {1800,1824,"Fishman Captain [Lv. 1800]","DeepForestIsland3",2,CFrame.new(-10581.66,330.87,-8761.19,-0.88,0,0.47,0,1,0,-0.47,0,-0.88)},
    {1825,1849,"Forest Pirate [Lv. 1825]","DeepForestIsland",1,CFrame.new(-13234.04,331.49,-7625.40,0.71,0,-0.71,0,1,0,0.71,0,0.71)},
    {1850,1899,"Mythological Pirate [Lv. 1850]","DeepForestIsland",2,CFrame.new(-13234.04,331.49,-7625.40,0.71,0,-0.71,0,1,0,0.71,0,0.71)},
    {1900,1924,"Jungle Pirate [Lv. 1900]","DeepForestIsland2",1,CFrame.new(-12680.38,389.97,-9902.02,-0.09,0,1.00,0,1,0,-1.00,0,-0.09)},
    {1925,1974,"Musketeer Pirate [Lv. 1925]","DeepForestIsland2",2,CFrame.new(-12680.38,389.97,-9902.02,-0.09,0,1.00,0,1,0,-1.00,0,-0.09)},
    {1975,1999,"Reborn Skeleton [Lv. 1975]","HauntedQuest1",1,CFrame.new(-9479.22,141.22,5566.09,0,0,1,0,1,0,-1,0,0)},
    {2000,2024,"Living Zombie [Lv. 2000]","HauntedQuest1",2,CFrame.new(-9479.22,141.22,5566.09,0,0,1,0,1,0,-1,0,0)},
    {2025,2049,"Demonic Soul [Lv. 2025]","HauntedQuest2",1,CFrame.new(-9516.99,172.02,6078.47,0,0,-1,0,1,0,1,0,0)},
    {2050,2074,"Posessed Mummy [Lv. 2050]","HauntedQuest2",2,CFrame.new(-9516.99,172.02,6078.47,0,0,-1,0,1,0,1,0,0)},
    {2075,2099,"Peanut Scout [Lv. 2075]","NutsIslandQuest",1,CFrame.new(-2104.39,38.10,-10194.22,0,0,-1,0,1,0,1,0,0)},
    {2100,2124,"Peanut President [Lv. 2100]","NutsIslandQuest",2,CFrame.new(-2104.39,38.10,-10194.22,0,0,-1,0,1,0,1,0,0)},
    {2125,2149,"Ice Cream Chef [Lv. 2125]","IceCreamIslandQuest",1,CFrame.new(-820.65,65.82,-10965.80,0,0,-1,0,1,0,1,0,0)},
    {2150,2199,"Ice Cream Commander [Lv. 2150]","IceCreamIslandQuest",2,CFrame.new(-820.65,65.82,-10965.80,0,0,-1,0,1,0,1,0,0)},
    {2200,2224,"Cookie Crafter [Lv. 2200]","CakeQuest1",1,CFrame.new(-2021.32,37.80,-12028.73,0.96,0,0.29,0,1,0,-0.29,0,0.96)},
    {2225,2249,"Cake Guard [Lv. 2225]","CakeQuest1",2,CFrame.new(-2021.32,37.80,-12028.73,0.96,0,0.29,0,1,0,-0.29,0,0.96)},
    {2250,2274,"Baking Staff [Lv. 2250]","CakeQuest2",1,CFrame.new(-1927.92,37.80,-12842.54,-0.97,0,0.25,0,1,0,-0.25,0,-0.97)},
    {2275,2624,"Head Baker [Lv. 2275]","CakeQuest2",2,CFrame.new(-1927.92,37.80,-12842.54,-0.97,0,0.25,0,1,0,-0.25,0,-0.97)},
    -- Nuevos enemigos Sea 3 (rangos 2625+ para no romper CheckQuest):
    {2625,2649,"Stone [Lv. 1550]","PiratePortQuest",3,CFrame.new(-290.07,42.90,5581.59,0.97,0,-0.26,0,1,0,0.26,0,0.97)},
    {2650,2674,"Captain Elephant [Lv. 1875]","DeepForestIsland3",3,CFrame.new(-10581.66,330.87,-8761.19,-0.88,0,0.47,0,1,0,-0.47,0,-0.88)},
    {2675,2699,"Kilo Admiral [Lv. 1750]","MarineTreeIsland",3,CFrame.new(2180.54,27.82,-6741.55,-0.97,0,0.26,0,1,0,-0.26,0,-0.97)},
    {2700,2724,"Beautiful Pirate [Lv. 1950]","DeepForestIsland",3,CFrame.new(-13234.04,331.49,-7625.40,0.71,0,-0.71,0,1,0,0.71,0,0.71)},
    {2725,2749,"Darkbeard [Lv. 1000] (Raid Boss)","CakeQuest2",3,CFrame.new(-1927.92,37.80,-12028.73,0.96,0,0.29,0,1,0,-0.29,0,0.96)},
}

local function CheckQuest()
    local lvl = Level()
    local quests = SEA == 1 and QUESTS1 or SEA == 2 and QUESTS2 or SEA == 3 and QUESTS3
    if not quests then return end

    if SEA == 1 and lvl <= 9 then
        local marine = LP.Team and LP.Team.Name == "Marines"
        return marine and QUESTS1[2] or QUESTS1[1]
    end

    for _, q in next, quests do
        if lvl >= q[1] and lvl <= q[2] then return q end
    end
end


-- ============================================================
--  CÓDIGOS (canje automático de todos los códigos de Blox Fruits)
-- ============================================================
local CODE_LIST = {
    -- 2x EXP / resets / recompensas primero
    "Sub2UncleKizaru", "SUB2GAMERROBOT_EXP1", "Sub2Fer999", "EASTEREXP",
    "KITT_RESET", "SUB2GAMERROBOT_RESET1",
    "fudd10", "fudd10_V2", "BIGNEWS", "Chandler",
    -- resto de códigos activos conocidos
    "Enyu_is_Pro", "JCWK", "StarcodeHEO", "MagicBUS", "KittGaming",
    "Sub2CaptainMaui", "Sub2OfficialNoobie", "TheGreatAce", "Sub2NoobMaster123",
    "Sub2Daigrock", "Axiore", "StrawHatMaine", "TantaiGaming", "Bluxxy",
}
local codeDone = {}     -- code -> "ok" | "used"
local codeBusy = false
local setCodeStatus = nil

local function RedeemCodes(manual)
    if codeBusy then return end
    codeBusy = true
    task.spawn(function()
        local remotes = Replicated:FindFirstChild("Remotes")
        local redeem = remotes and remotes:FindFirstChild("Redeem")
        if not redeem then
            codeBusy = false
            if setCodeStatus then setCodeStatus("Codes: Redeem no disponible") end
            Hub.Toast("Codes", "Redeem no disponible", CONFIG.Red)
            return
        end

        local pending = {}
        for _, c in ipairs(CODE_LIST) do
            if manual or not codeDone[c] then pending[#pending + 1] = c end
        end
        local total = #pending
        local okN, usedN, badN, blockedN = 0, 0, 0, 0

        for i, c in ipairs(pending) do
            if not F.AutoRedeem and not manual then break end
            local ok, res = pcall(function() return redeem:InvokeServer(c) end)
            res = tostring(res)
            local low = string.lower(res)
            if ok and res == "SUCCESS!" then
                okN = okN + 1
                codeDone[c] = "ok"
            elseif low:find("already used", 1, true) or low:find("already redeemed", 1, true) then
                usedN = usedN + 1
                codeDone[c] = "used"
            elseif low:find("blocked", 1, true) or low:find("cooldown", 1, true)
                or low:find("too many", 1, true) or low:find("try again", 1, true) then
                blockedN = blockedN + 1
            else
                badN = badN + 1
            end
            if setCodeStatus then
                setCodeStatus(string.format("Codes: %d/%d · nuevos %d · ya usados %d", i, total, okN, usedN))
            end
            task.wait(0.7)
        end

        local msg = string.format("Codes: %d nuevos · %d ya usados · %d inválidos", okN, usedN, badN)
        if blockedN > 0 then msg = msg .. " · " .. blockedN .. " bloqueados" end
        if setCodeStatus then setCodeStatus(msg) end
        Hub.Toast("Codes", msg, okN > 0 and CONFIG.Green or CONFIG.Accent)
        Notify(CONFIG.Name, msg)
        codeBusy = false
    end)
end

-- ============================================================
--  FEATURES (solo se crean las del mar actual)
-- ============================================================
local General   = Hub.Tab("General")
local Combat    = Hub.Tab("Combat")
local PlayersT  = Hub.Tab("Players")
local TeleportT = Hub.Tab("Teleport")
local SeaTab    = Hub.Tab("Sea " .. SEA)
local Fruits    = Hub.Tab("Fruits")
local Misc      = Hub.Tab("Misc")

-- General ----------------------------------------------------
General:Separator("FARM")
General:Toggle("Auto Farm", false, function(on) F.AutoFarm = on end)
General:Toggle("Auto Quest", false, function(on) F.AutoQuest = on end)
General:Toggle("Auto Haki", true, function(on) F.AutoHaki = on end)
General:Toggle("Bring Mob", false, function(on) F.BringMob = on end)
General:Slider("Bring Mob Spacing", 1, 10, 3, function(v) F.BringDist = v end)
General:Toggle("Fast Attack", false, function(on) F.FastAttack = on end)
General:Slider("Fast Attack Speed", 1, 20, 5, function(v) F.FastSpeed = v end)
General:Slider("Farm Hover Height", 15, 30, 24, function(v) F.FarmHeight = v end)
General:Toggle("Lock Level Farm", false, function(on) F.LockLevel = on end)
General:Slider("Lock Level", 1, 2600, 1, function(v) F.LockLv = v end)
General:Toggle("Auto Farm Boss", false, function(on) F.AutoBoss = on end)
General:Toggle("Auto Farm All Boss", false, function(on) F.AutoAllBoss = on end)
General:Toggle("Auto Farm All Boss Hop", false, function(on) F.AutoAllBossHop = on end)

General:Separator("CÓDIGOS")
General:Toggle("Auto Redeem Codes", true, function(on)
    F.AutoRedeem = on
    if on then RedeemCodes(false) end
end)
General:Button("Redeem Codes Now", function() RedeemCodes(true) end)
setCodeStatus = General:Label("Codes: listo (" .. #CODE_LIST .. " códigos)")

General:Separator("SKILLS")
General:Toggle("Skill Z", true, function(on) F.SkillZ = on end)
General:Toggle("Skill X", true, function(on) F.SkillX = on end)
General:Toggle("Skill C", true, function(on) F.SkillC = on end)
General:Toggle("Skill V", true, function(on) F.SkillV = on end)
General:Toggle("Infinite Energy", false, function(on) F.InfEnergy = on end)

General:Separator("MISC")
General:Toggle("Auto SetSpawn Point", true, function(on)
    F.AutoSpawn = on
    if on then Call("SetSpawnPoint") end
end)
General:Toggle("Auto Kill Admin Boss", false, function(on) F.AutoAdminBoss = on end)
General:Toggle("Auto Kill Admin Boss Hop", false, function(on) F.AutoAdminBossHop = on end)

-- Combat -----------------------------------------------------
Combat:Separator("ATAQUE")
Combat:Toggle("Kill Aura", false, function(on) F.KillAura = on end)
Combat:Slider("Kill Aura Range", 5, 39, 30, function(v) F.KillAuraRange = v end)
Combat:Separator("BRING MOBS")
Combat:Toggle("Magnet", false, function(on) F.Magnet = on end)
Combat:Toggle("Bring Mob Fast", false, function(on) F.BringFast = on end)
Combat:Toggle("Super Bring Mob", false, function(on) F.SuperBring = on end)
Combat:Separator("COMBATE")
Combat:Toggle("Remove Attack", false, function(on) F.RemoveAttack = on end)
Combat:Toggle("Delete Attack Fix", false, function(on) F.DeleteAttackFix = on end)
Combat:Toggle("Remove Damage", false, function(on) F.RemoveDamage = on end)

-- Players ----------------------------------------------------
PlayersT:Separator("JUGADORES")
PlayersT:Toggle("Spectate Player", false, function(on) F.Spectate = on end)
PlayersT:Toggle("Teleport to Player", false, function(on) F.TeleportPlayer = on end)
PlayersT:Toggle("Auto Farm Player", false, function(on) F.AutoFarmPlayer = on end)
PlayersT:Toggle("Aimbot Gun", false, function(on) F.AimbotGun = on end)
PlayersT:Toggle("Aimbot Skill", false, function(on) F.AimbotSkill = on end)
PlayersT:Toggle("Enabled PvP", false, function(on)
    F.PvP = on
    if on then Call("EnablePvp", true) end
end)
PlayersT:Toggle("Safe Mode", false, function(on) F.SafeMode = on end)
PlayersT:Textbox("Player Name", function(v) F.TargetPlayer = v end)
PlayersT:Separator("BOUNTY")
PlayersT:Toggle("Auto Farm Bounty", false, function(on) F.AutoBounty = on end)
PlayersT:Toggle("Auto Farm Bounty Hop", false, function(on) F.AutoBountyHop = on end)
PlayersT:Toggle("Start Bounty Lock", false, function(on) F.StartBountyLock = on end)

-- Teleport ---------------------------------------------------
TeleportT:Separator("TELEPORT")
TeleportT:Button("Server Hop", function() Hub.Hop() end)
TeleportT:Button("Copy Server ID", function()
    if setclipboard then pcall(function() setclipboard(game.JobId) end) end
end)
TeleportT:Button("Teleport Sea 1", function() pcall(function() Teleport:Teleport(2753915549, LP) end) end)
TeleportT:Button("Teleport Sea 2", function() pcall(function() Teleport:Teleport(4442272183, LP) end) end)
TeleportT:Button("Teleport Sea 3", function() pcall(function() Teleport:Teleport(7449423635, LP) end) end)

-- Sea actual ------------------------------------------------
if SEA == 1 then
    SeaTab:Separator("ARMAS / JEFES · SEA 1")
    SeaTab:Toggle("Auto Saber", false, function(on) F.AutoSaber = on end)
    SeaTab:Toggle("Auto Saber Hop", false, function(on) F.AutoSaberHop = on end)
    SeaTab:Toggle("Auto Legendary Sword", false, function(on) F.AutoLegendary = on end)
    SeaTab:Toggle("Auto Legendary Sword Hop", false, function(on) F.AutoLegendaryHop = on end)
    SeaTab:Toggle("Auto Buddy Sword", false, function(on) F.AutoBuddy = on end)
    SeaTab:Toggle("Auto Buddy Sword Hop", false, function(on) F.AutoBuddyHop = on end)
    SeaTab:Toggle("Auto Order Sword", false, function(on) F.AutoOrder = on end)
    SeaTab:Toggle("Auto Order Sword Hop", false, function(on) F.AutoOrderHop = on end)

    SeaTab:Separator("MAESTRÍA · SEA 1")
    SeaTab:Toggle("Auto Farm BF Mastery", false, function(on) F.AutoBFMastery = on end)
    SeaTab:Toggle("Auto Farm Gun Mastery", false, function(on) F.AutoGunMastery = on end)

    SeaTab:Separator("HAKI / ESTILOS · SEA 1")
    SeaTab:Button("Buy Buso", function() Call("BuyHaki", "Buso") end)
    SeaTab:Button("Buy Geppo", function() Call("BuyHaki", "Geppo") end)
    SeaTab:Button("Buy Soru", function() Call("BuyHaki", "Soru") end)
    SeaTab:Button("Buy Black Leg", function() Call("BuyBlackLeg") end)
    SeaTab:Button("Buy Electro", function() Call("BuyElectro") end)
    SeaTab:Button("Buy Fishman Karate", function() Call("BuyFishmanKarate") end)
    SeaTab:Toggle("Auto Observation Haki (V1)", false, function(on) F.AutoObservation = on end)

    SeaTab:Separator("AVANZAR")
    SeaTab:Toggle("Auto Second Sea", false, function(on) F.AutoSecondSea = on end)
elseif SEA == 2 then
    SeaTab:Separator("ARMAS / ÍTEMS · SEA 2")
    SeaTab:Toggle("Auto Swan Glasses", false, function(on) F.AutoSwan = on end)
    SeaTab:Toggle("Auto Swan Glasses Hop", false, function(on) F.AutoSwanHop = on end)
    SeaTab:Toggle("Auto Farm Observation", false, function(on) F.AutoObservationFarm = on end)
    SeaTab:Toggle("Auto Farm Observation Hop", false, function(on) F.AutoObservationHop = on end)
    SeaTab:Toggle("Auto Rengoku", false, function(on) F.AutoRengoku = on end)
    SeaTab:Toggle("Auto Enchancement Colour", false, function(on) F.AutoEnhance = on end)
    SeaTab:Toggle("Auto Enchancement Hop", false, function(on) F.AutoEnhanceHop = on end)

    SeaTab:Separator("HAKI / ESTILOS · SEA 2")
    SeaTab:Button("Buy Superhuman", function() Call("BuySuperhuman") end)
    SeaTab:Button("Buy Sharkman Karate", function() Call("BuySharkmanKarate", true) end)
    SeaTab:Button("Buy Death Step", function() Call("BuyDeathStep") end)
    SeaTab:Toggle("Auto Superhuman", false, function(on) F.AutoSuperhuman = on end)
    SeaTab:Toggle("Auto DeathStep", false, function(on) F.AutoDeathStep = on end)
    SeaTab:Toggle("Auto Sharkman Karate", false, function(on) F.AutoSharkman = on end)

    SeaTab:Separator("AVANZAR · SEA 2")
    SeaTab:Toggle("Auto Evo Race (V2)", false, function(on) F.AutoEvoRace = on end)
    SeaTab:Toggle("Auto Bartilo Quest", false, function(on) F.AutoBartilo = on end)
    SeaTab:Toggle("Auto Farm Factory", false, function(on) F.AutoFactory = on end)
    SeaTab:Toggle("Auto Third Sea", false, function(on) F.AutoThirdSea = on end)

    SeaTab:Separator("RAIDS · SEA 2")
    SeaTab:Toggle("Auto Farm Dungeon", false, function(on) F.AutoDungeon = on end)
    SeaTab:Toggle("Auto Awakener", false, function(on) F.AutoAwakener = on end)
    SeaTab:Toggle("Auto Select Dungeon", false, function(on) F.AutoSelectDungeon = on end)
    SeaTab:Toggle("Auto Buy Chip", false, function(on) F.AutoBuyChip = on end)
    SeaTab:Toggle("Auto Start Raid", false, function(on) F.AutoStartRaid = on end)
    SeaTab:Dropdown("Raid Chip", {"Flame", "Quake", "Rumble", "Light", "Dark", "Ice", "Magma", "Buddha", "Love", "Spider", "Tiger", "Dough", "Phoenix", "Venom", "Blizzard", "Soul"}, function(v) F.SelectChip = v end)
    SeaTab:Button("Buy Awakener NPC", function() Call("Awakener", "Buy") end)
elseif SEA == 3 then
    SeaTab:Separator("ARMAS / JEFES · SEA 3")
    SeaTab:Toggle("Auto Hallow Scythe", false, function(on) F.AutoHallow = on end)
    SeaTab:Toggle("Auto Hallow Scythe Hop", false, function(on) F.AutoHallowHop = on end)
    SeaTab:Toggle("Auto Farm Bone", false, function(on) F.AutoBone = on end)
    SeaTab:Toggle("Auto Random Surprise", false, function(on) F.AutoRandomBone = on end)
    SeaTab:Toggle("Auto Farm Ectoplasm", false, function(on) F.AutoEctoplasm = on end)
    SeaTab:Toggle("Auto Yama", false, function(on) F.AutoYama = on end)
    SeaTab:Toggle("Auto Holy Torch", false, function(on) F.AutoHolyTorch = on end)
    SeaTab:Toggle("Auto Elite Hunter", false, function(on) F.AutoEliteHunter = on end)
    SeaTab:Toggle("Auto Elite Hunter Hop", false, function(on) F.AutoEliteHunterHop = on end)
    SeaTab:Toggle("Auto Musketeer Hat", false, function(on) F.AutoMusketeer = on end)
    SeaTab:Toggle("Auto Dought Boss", false, function(on) F.AutoDoughtBoss = on end)
    SeaTab:Toggle("Auto Mystic Island", false, function(on) F.AutoMystic = on end)

    SeaTab:Separator("HAKI / ESTILOS · SEA 3")
    SeaTab:Toggle("Auto Rainbow Haki", false, function(on) F.AutoRainbowHaki = on end)
    SeaTab:Button("Buy Electric Claw", function() Call("BuyElectricClaw", "Start") end)
    SeaTab:Button("Buy Dragon Talon", function() Call("BuyDragonTalon") end)
    SeaTab:Toggle("Auto Electric Claw", false, function(on) F.AutoElectricClaw = on end)
    SeaTab:Toggle("Auto Dragon Talon", false, function(on) F.AutoDragonTalon = on end)
    SeaTab:Toggle("Auto Observation Haki (V2)", false, function(on) F.AutoObservationV2 = on end)
end

-- Fruits -----------------------------------------------------
Fruits:Separator("FRUITS")
Fruits:Toggle("Auto Buy Fruit Sniper", false, function(on) F.AutoBuyFruit = on end)
Fruits:Toggle("Auto Eat Fruit", false, function(on) F.AutoEatFruit = on end)
Fruits:Toggle("Auto Eat Fruit Hop", false, function(on) F.AutoEatFruitHop = on end)
Fruits:Toggle("Auto Random Fruit", false, function(on) F.AutoRandomFruit = on end)
Fruits:Toggle("Auto Drop Fruit", false, function(on) F.AutoDropFruit = on end)
Fruits:Toggle("Auto Store Fruit", false, function(on) F.AutoStoreFruit = on end)
Fruits:Toggle("Grab Fruit", false, function(on) F.GrabFruit = on end)
Fruits:Toggle("Bring All Fruit", false, function(on) F.BringAllFruit = on end)
Fruits:Dropdown("Select Fruit", {"Dragon", "Kitsune", "Rumble", "Quake", "Light", "Dark", "Love", "Venom", "Buddha", "Flame", "Ice", "Magma", "Diamond", "Ghost", "Rubber", "Barrier", "Phoenix", "Dough", "Spider", "Tiger", "Blizzard", "Sound", "Portal", "Gravity", "Control", "Yeti", "Mammoth", "Shadow", "Fish", "Lucky"}, function(v) F.SelectFruit = v end)

-- Misc -------------------------------------------------------
Misc:Separator("VISUAL")
Misc:Toggle("ESP Player", false, function(on) F.ESPPlayer = on end)
Misc:Toggle("ESP Chest", false, function(on) F.ESPChest = on end)
Misc:Toggle("ESP Fruit", false, function(on) F.ESPFruit = on end)
Misc:Toggle("ESP Flower", false, function(on) F.ESPFlower = on end)
Misc:Toggle("ESP Island", false, function(on) F.ESPIsland = on end)
Misc:Toggle("Highlight Mode", false, function(on) F.HighlightMode = on end)
Misc:Toggle("Remove Fog", false, function(on)
    F.RemoveFog = on
    pcall(function() Lighting.FogEnd = on and math.huge or 1000 end)
end)
Misc:Toggle("RTX Mode", false, function(on) F.RTX = on end)
Misc:Toggle("White Screen", false, function(on) F.WhiteScreen = on; WhiteOverlay.Visible = on end)
Misc:Toggle("Infinite Observation Range", false, function(on) F.InfObRange = on end)
Misc:Slider("FPS Cap", 30, 240, 60, function(v)
    if setfpscap then pcall(function() setfpscap(v) end) end
end)

Misc:Separator("MOVIMIENTO")
Misc:Toggle("NoClip", false, function(on) F.NoClip = on end)
Misc:Toggle("Walk on Water", false, function(on) F.WalkWater = on end)
Misc:Toggle("Auto Active Race", false, function(on) F.AutoRace = on end)

Misc:Separator("HABILIDADES")
Misc:Toggle("Infinite Ability", false, function(on) F.InfAbility = on end)
Misc:Toggle("Infinite Geppo", false, function(on) F.InfGeppo = on end)
Misc:Toggle("Infinite Soru", false, function(on) F.InfSoru = on end)
Misc:Toggle("Dodge No Cooldown", false, function(on) F.DodgeNoCd = on end)

Misc:Separator("STATS (AUTO PUNTOS)")
Misc:Toggle("Melee", false, function(on) F.StatMelee = on end)
Misc:Toggle("Defense", false, function(on) F.StatDefense = on end)
Misc:Toggle("Sword", false, function(on) F.StatSword = on end)
Misc:Toggle("Gun", false, function(on) F.StatGun = on end)
Misc:Toggle("Devil Fruit", false, function(on) F.StatFruit = on end)


-- ============================================================
--  UN SOLO BUCLE
-- ============================================================
local tickAcc = 0
TrackConn(RunService.Heartbeat:Connect(function(dt)
    tickAcc = tickAcc + dt
    local slow = tickAcc > 0.25
    if slow then tickAcc = 0 end
    pcall(function()
        local hrp, hum = HRP(), Hum()
        if not hrp or not hum or hum.Health <= 0 then return end

        UpdateHitbox(hrp)

        -- si se apagan Bring Mob / Magnet / BringFast / SuperBring, soltar a los NPCs congelados
        if next(frozen) and not GatherActive() then
            Hub.ReleaseBrought()
        end

        if sethiddenproperty then
            pcall(function() sethiddenproperty(LP, "SimulationRadius", 100) end)
        end

        if F.NoClip then
            pcall(function()
                for _, p in next, Char():GetDescendants() do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end)
        end

        if F.InfEnergy then
            pcall(function()
                local e = LP.Character:FindFirstChild("Energy")
                if e then e.Value = 100 end
            end)
        end

        if F.AutoHaki and slow then Hub.Haki() end

        -- Auto Farm
        if F.AutoFarm then
            local q = CheckQuest()
            if q then
                local mob = Hub.FindMob(q[3])
                local hasQuest = false
                pcall(function() hasQuest = LP.PlayerGui.HUDRoot.Root.HUD.CoreSafeArea.QuestWindow.Visible end)
                if not hasQuest then
                    pcall(function() hasQuest = LP.PlayerGui.Main.Quest.Visible end)
                end
                if F.AutoQuest and not hasQuest and slow then
                    Hub.TP(q[6], 300)
                    Call("StartQuest", q[4], q[5])
                end
                -- Si no encontramos mob vivo, intentar ir a un spawn (mobs no cargados aún / streaming)
                if not mob then
                    local spawn = Hub.FindMobSpawn(q[3])
                    if spawn then
                        -- teletransportar al spawn (respetar hover height)
                        local hrp = HRP()
                        if hrp then
                            Hub.TP(spawn, 400)
                            -- esperar un momento y hacer hover encima del spawn
                            task.wait(0.5)
                            Hub.HoverAbove(spawn, F.FarmHeight or 24)
                        end
                        -- ahora intentar encontrar el mob recién cargado
                        mob = Hub.FindMob(q[3])
                    else
                        -- ni spawns disponibles: volver al área de la quest
                        Hub.TP(q[6], 300)
                    end
                end
                if mob and mob:FindFirstChild("HumanoidRootPart") then
                    if GatherActive() then Hub.BringNearby(mob, 130, GatherSpacing()) end
                    -- Auto Farm seguro: 15-30 studs encima del mob (fuera de su melee)
                    Hub.HoverAbove(mob, F.FarmHeight or 24)
                    Hub.AttackTargets({ mob })
                elseif q[7] then
                    Call("requestEntrance", q[7])
                elseif slow then
                    -- sin mobs a la vista (streaming): volver al área de la quest
                    Hub.TP(q[6], 300)
                end
            end
        end

        if F.AutoBoss then
            local boss = nil
            for _, m in next, Hub.Enemies() do
                local h = m:FindFirstChildOfClass("Humanoid")
                local mh = m:FindFirstChild("HumanoidRootPart")
                if h and mh and h.Health > 0 then boss = m; break end
            end
            local bhrp = boss and boss:FindFirstChild("HumanoidRootPart")
            if bhrp then
                if GatherActive() then Hub.BringNearby(boss, 150, GatherSpacing()) end
                Hub.HoverAbove(boss, F.FarmHeight or 24)
                Hub.AttackTargets({ boss })
            end
        end

        if F.KillAura then
            local range = math.min(tonumber(F.KillAuraRange) or 25, 39)
            local targets = {}
            for _, m in next, Hub.Enemies() do
                local mh = m:FindFirstChildOfClass("Humanoid")
                local mhrp = m:FindFirstChild("HumanoidRootPart")
                if mh and mhrp and mh.Health > 0
                    and (mhrp.Position - hrp.Position).Magnitude <= range then
                    targets[#targets + 1] = m
                end
            end
            if #targets > 1 then
                table.sort(targets, function(a, b)
                    local ah, bh = a:FindFirstChild("HumanoidRootPart"), b:FindFirstChild("HumanoidRootPart")
                    return ah and bh and (ah.Position - hrp.Position).Magnitude < (bh.Position - hrp.Position).Magnitude
                end)
            end
            if #targets > 0 then Hub.AttackTargets(targets) end
        end

        if F.AutoBounty then
            for _, pl in next, Players:GetPlayers() do
                local ch = pl.Character
                local ph = ch and ch:FindFirstChildOfClass("Humanoid")
                local prp = ch and ch:FindFirstChild("HumanoidRootPart")
                if pl ~= LP and ph and prp and ph.Health > 0 then
                    Hub.HoverAbove(prp, F.FarmHeight or 24)
                    Hub.AttackTargets({ ch })
                    break
                end
            end
        end

        if F.AutoEatFruit then
            local tool = Char():FindFirstChildOfClass("Tool")
            if tool and tool:FindFirstChild("Eat") then
                pcall(function() tool.Eat:FireServer() end)
            end
        end

        if F.AutoStoreFruit and slow then
            Call("StoreFruit", true)
        end

        if F.GrabFruit then
            for _, f in next, Workspace:GetChildren() do
                if f:IsA("Tool") and f:FindFirstChild("Handle") then
                    Hub.TP(f.Handle.CFrame, 300)
                    if firetouchinterest then
                        pcall(function() firetouchinterest(hrp, f.Handle, true) end)
                        pcall(function() firetouchinterest(hrp, f.Handle, false) end)
                    end
                end
            end
        end

        if F.AutoEatFruitHop and slow then Hub.Hop() end
        if F.AutoAllBossHop and slow and not Hub.Enemies()[1] then Hub.Hop() end
        if F.AutoBountyHop and slow then Hub.Hop() end
    end)
end))

-- ESP (un solo sistema, fusionado en el segundo bucle)
local ESPs = {}
local function ESP(obj, color, tag)
    if not obj or ESPs[obj] then return end
    local h = Instance.new("Highlight")
    h.FillColor = color or Color3.fromRGB(255, 60, 60)
    h.OutlineColor = Color3.new(1, 1, 1)
    h.Parent = obj
    ESPs[obj] = { h = h, tag = tag }
end
local function ClearESP(tag)
    for obj, e in next, ESPs do
        if e.tag == tag then e.h:Destroy(); ESPs[obj] = nil end
    end
end
local espAcc = 0
local function ESPUpdate(dt)
    espAcc = espAcc + dt
    if espAcc < 0.5 then return end
    espAcc = 0
    for obj, e in next, ESPs do
        if not obj:IsDescendantOf(Workspace) then e.h:Destroy(); ESPs[obj] = nil end
    end
    if not F.ESPPlayer then ClearESP("player") end
    if not F.ESPFruit then ClearESP("fruit") end
    if not F.ESPChest then ClearESP("chest") end
    if not F.ESPFlower then ClearESP("flower") end
    if not F.ESPIsland then ClearESP("island") end
    if not F.HighlightMode then ClearESP("mob") end
    local desc = Workspace:GetDescendants()
    for _, c in next, desc do
        if F.ESPChest and c.Name == "Chest" then ESP(c, Color3.fromRGB(0, 200, 255), "chest")
        elseif F.ESPFlower and c.Name == "Flower" then ESP(c, Color3.fromRGB(200, 0, 200), "flower")
        elseif F.ESPIsland and c.Name == "Island" then ESP(c, Color3.fromRGB(0, 255, 100), "island") end
    end
    if F.ESPFruit then
        for _, f in next, Workspace:GetChildren() do
            if f:IsA("Tool") and f:FindFirstChild("Handle") then ESP(f.Handle, Color3.fromRGB(255, 200, 0), "fruit") end
        end
    end
    if F.ESPPlayer then
        for _, pl in next, Players:GetPlayers() do
            if pl ~= LP and pl.Character then ESP(pl.Character, Color3.fromRGB(255, 60, 60), "player") end
        end
    end
    if F.HighlightMode then
        for _, m in next, Hub.Enemies() do ESP(m, CONFIG.Accent, "mob") end
    end
end

Notify(CONFIG.Name, "Cargado · Sea " .. SEA .. " · Tecla: " .. CONFIG.ToggleKey.Name)
-- ============================================================
--  EXTRAS + SEGUNDO BUCLE (features del original)
-- ============================================================
local function FarmMob(name)
    local mob = Hub.FindMob(name)
    if mob and mob:FindFirstChild("HumanoidRootPart") then
        if GatherActive() then Hub.BringNearby(mob, 160, GatherSpacing()) end
        Hub.HoverAbove(mob, F.FarmHeight or 24)
        Hub.AttackTargets({ mob })
        return true
    end
    return false
end

local function FireSkill(key)
    local tool = Char() and Char():FindFirstChildOfClass("Tool")
    if not tool then return end
    local act = tool:FindFirstChild("Activation")
    local skill = act and act:FindFirstChild(key)
    if skill and skill:IsA("RemoteEvent") then pcall(function() skill:FireServer() end) end
end

local function UseSkill(key)
    local tool = Char() and Char():FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
    FireSkill(key)
end

local function AddStat(name, amt)
    pcall(function() Call("AddPoint", name, amt or 100) end)
end

local acc2 = 0
TrackConn(RunService.Heartbeat:Connect(function(dt)
    ESPUpdate(dt)
    acc2 = acc2 + dt
    local slow2 = acc2 > 0.25
    if slow2 then acc2 = 0 end
    pcall(function()
        local hrp, hum = HRP(), Hum()
        if not hrp or not hum or hum.Health <= 0 then return end

        -- Skills
        if F.SkillZ and slow2 then UseSkill("Z") end
        if F.SkillX and slow2 then UseSkill("X") end
        if F.SkillC and slow2 then UseSkill("C") end
        if F.SkillV and slow2 then UseSkill("V") end

        -- Infinite stats
        if F.InfEnergy then
            pcall(function()
                local e = LP.Character:FindFirstChild("Energy")
                if e then e.Value = 100 end
            end)
        end
        if F.InfAbility or F.InfGeppo or F.InfSoru then
            pcall(function()
                local c = LP.Character
                local e = c and c:FindFirstChild("Energy")
                if e then e.Value = 100 end
            end)
        end
        if F.DodgeNoCd then
            pcall(function()
                local d = LP.Character and LP.Character:FindFirstChild("DodgeCooldown")
                if d then d.Value = 0 end
            end)
        end
        if F.RemoveDamage then
            pcall(function() hum.MaxHealth = math.huge end)
        end

        -- Magnet: trae todos los mobs cercanos, los agrupa y los congela
        if F.Magnet or F.BringFast or F.SuperBring then
            Hub.BringNearby(nil, 300, GatherSpacing())
        end

        -- Remove Attack: limpia partes de ataque del personaje
        if F.RemoveAttack or F.DeleteAttackFix then
            pcall(function()
                for _, d in next, Char():GetDescendants() do
                    if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.CanCollide = false end
                end
            end)
        end

        -- Walk on water: mientras nadando, sube hasta salir del agua
        if F.WalkWater and hum:GetState() == Enum.HumanoidStateType.Swimming then
            local wy = hrp.Position.Y
            local surfY = WaterSurfaceY(hrp.Position)
            local targetY = surfY and (surfY + 2) or nil
            if targetY and targetY > wy then
                pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(0, targetY - wy, 0) end)
                ResetVel(hrp)
            elseif not targetY then
                -- sin superficie detectable: avance muy lento
                pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(0, 0.2, 0) end)
                ResetVel(hrp)
            end
        end

        -- Lock Level
        if F.LockLevel and slow2 then
            pcall(function() Call("SetLevelLock", F.LockLv or 1) end)
        end

        -- Stats
        if F.StatMelee and slow2 then AddStat("Melee") end
        if F.StatDefense and slow2 then AddStat("Defense") end
        if F.StatSword and slow2 then AddStat("Sword") end
        if F.StatGun and slow2 then AddStat("Gun") end
        if F.StatFruit and slow2 then AddStat("Devil Fruit") end

        -- Melee autos
        if F.AutoSuperhuman and slow2 then Call("BuySuperhuman") end
        if F.AutoDeathStep and slow2 then Call("BuyDeathStep") end
        if F.AutoSharkman and slow2 then Call("BuySharkmanKarate", true) end
        if F.AutoElectricClaw and slow2 then Call("BuyElectricClaw", "Start") end
        if F.AutoDragonTalon and slow2 then Call("BuyDragonTalon") end
        if F.AutoRainbowHaki and slow2 then Call("BuyHaki", "RainbowHaki") end
        if F.AutoObservation and slow2 then Call("KenTalk", "Buy") end
        if F.AutoObservationV2 and slow2 then Call("KenTalk2", "Buy") end
        if F.AutoRace and slow2 then Call("RaceActive") end

        -- Bosses por nombre (Sea 1)
        if F.AutoSaber and not FarmMob("Saber") and slow2 then Hub.Hop() end
        if F.AutoLegendary and not FarmMob("Legendary Sword") then end
        if F.AutoBuddy and not FarmMob("Buddy Sword") then end
        if F.AutoOrder and not FarmMob("Order Sword") then end
        if F.AutoDoughtBoss and not FarmMob("Dough King") then end
        if F.AutoMusketeer and not FarmMob("Musketeer Hat") then end
        if F.AutoSwan and not FarmMob("Swan Glasses") then end
        if F.AutoRengoku and not FarmMob("Rengoku") then end
        if F.AutoHallow and not FarmMob("Hallow Scythe") then end
        if F.AutoBone and not FarmMob("Bone") then end
        if F.AutoRandomBone and not FarmMob("Random Bone") then end

        -- Bosses genéricos
        if F.AutoAllBoss then
            local boss
            for _, m in next, Hub.Enemies() do
                local h = m:FindFirstChildOfClass("Humanoid")
                local mh = m:FindFirstChild("HumanoidRootPart")
                if h and mh and h.Health > 0 then boss = m; break end
            end
            local bhrp = boss and boss:FindFirstChild("HumanoidRootPart")
            if bhrp then
                if GatherActive() then Hub.BringNearby(boss, 150, GatherSpacing()) end
                Hub.HoverAbove(boss, F.FarmHeight or 24)
                Hub.AttackTargets({ boss })
            end
        end
        if F.AutoAllBossHop and slow2 and not Hub.Enemies()[1] then Hub.Hop() end
        if F.AutoSaberHop and slow2 and not Hub.FindMob("Saber") then Hub.Hop() end
        if F.AutoLegendaryHop and slow2 and not Hub.FindMob("Legendary Sword") then Hub.Hop() end
        if F.AutoBuddyHop and slow2 and not Hub.FindMob("Buddy Sword") then Hub.Hop() end
        if F.AutoOrderHop and slow2 and not Hub.FindMob("Order Sword") then Hub.Hop() end
        if F.AutoSwanHop and slow2 and not Hub.FindMob("Swan Glasses") then Hub.Hop() end
        if F.AutoHallowHop and slow2 and not Hub.FindMob("Hallow Scythe") then Hub.Hop() end
        if F.AutoEliteHunter and slow2 then Call("EliteHunter") end
        if F.AutoEliteHunterHop and slow2 then Hub.Hop() end
        if F.AutoAdminBoss and slow2 then Call("AdminBoss", "Spawn") end
        if F.AutoAdminBossHop and slow2 then Hub.Hop() end

        -- Mastery
        if F.AutoBFMastery then FarmMob("Fishman Warrior") end
        if F.AutoGunMastery then FarmMob("Pirate") end
        if F.AutoFactory and slow2 then Call("Factory", "Start") end
        if F.AutoMystic and slow2 then Call("MysticIsland", "Start") end
        if F.AutoEctoplasm and slow2 then Call("Ectoplasm") end
        if F.AutoYama and slow2 then Call("Yama", "Start") end
        if F.AutoEvoRace and slow2 then Call("RaceEvolve") end
        if F.AutoBartilo and slow2 then Call("BartiloQuest", "Start") end
        if F.AutoHolyTorch and slow2 then Call("HolyTorch", "Start") end

        -- Sea 2 / 3
        if F.AutoSecondSea and slow2 then Call("TravelDressrosa") end
        if F.AutoThirdSea and slow2 then Call("TravelThirdSea") end
        if F.AutoObservationFarm and slow2 then FarmMob("Observation") end
        if F.AutoObservationHop and slow2 then Hub.Hop() end
        if F.AutoEnhance and slow2 then Call("Enhance", "Start") end
        if F.AutoEnhanceHop and slow2 then Hub.Hop() end

        -- Raids
        if F.AutoSelectDungeon and slow2 then Call("RaidsNpc", "Select", F.SelectChip or "Flame") end
        if F.AutoBuyChip and slow2 then Call("RaidsNpc", "Buy", F.SelectChip or "Flame") end
        if F.AutoStartRaid and slow2 then Call("RaidsNpc", "Start") end
        if F.AutoDungeon and slow2 then Call("RaidsNpc", "Start") end
        if F.AutoAwakener and slow2 then Call("Awakener", "Awaken") end

        -- Players
        if F.AimbotGun and slow2 then
            for _, pl in next, Players:GetPlayers() do
                if pl ~= LP and pl.Character then
                    local t = pl.Character:FindFirstChild("HumanoidRootPart")
                    if t then Hub.TP(t.CFrame, 300) end
                    break
                end
            end
        end
        if F.AimbotSkill and slow2 then UseSkill("Z") end
        if F.Spectate and F.TargetPlayer then
            local pl = Players:FindFirstChild(F.TargetPlayer)
            if pl and pl.Character then pcall(function() Workspace.CurrentCamera.CameraSubject = pl.Character:FindFirstChildOfClass("Humanoid") end) end
        end
        if F.TeleportPlayer and F.TargetPlayer then
            local pl = Players:FindFirstChild(F.TargetPlayer)
            local t = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
            if t then Hub.TP(t.CFrame, 300) end
        end
        if F.AutoFarmPlayer then
            for _, pl in next, Players:GetPlayers() do
                if pl ~= LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") then
                    Hub.HoverAbove(pl.Character, F.FarmHeight or 24)
                    Hub.AttackTargets({ pl.Character })
                    break
                end
            end
        end
        if F.StartBountyLock and slow2 then Call("LockBounty", true) end

        -- Fruits
        if F.AutoBuyFruit and slow2 then Call("PurchaseRawFruit", F.SelectFruit or "Dragon") end
        if F.AutoRandomFruit and slow2 then Call("Cousin", "Buy") end
        if F.AutoDropFruit and slow2 then Call("DropFruit") end
        if F.BringAllFruit and slow2 then
            for _, f in next, Workspace:GetChildren() do
                if f:IsA("Tool") and f:FindFirstChild("Handle") then
                    Hub.TP(f.Handle.CFrame, 300)
                    if firetouchinterest then
                        pcall(function() firetouchinterest(hrp, f.Handle, true) end)
                        pcall(function() firetouchinterest(hrp, f.Handle, false) end)
                    end
                end
            end
        end
    end)
end))
