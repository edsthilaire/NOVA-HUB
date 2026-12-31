--==============================================================
--  NOVA HUB — Blox Fruits · un archivo, sin loadstring, sin key, sin webhook
--  Mar 1: 2753915549 · Mar 2: 4442272183 · Mar 3: 7449423635
--  Executor: sethiddenproperty, getgc, getupvalues/setupvalue,
--  firetouchinterest, fireclickdetector, setclipboard, setfpscap, queue_on_teleport
--==============================================================

local CONFIG = {
    Name      = "NOVA HUB",
    ToggleKey = Enum.KeyCode.RightControl,
    Accent    = Color3.fromRGB(130, 110, 255),
    Accent2   = Color3.fromRGB(70, 140, 255),
    Bg        = Color3.fromRGB(14, 16, 32),
    BgDark    = Color3.fromRGB(22, 25, 46),
    Text      = Color3.fromRGB(225, 228, 245),
    Font      = Enum.Font.GothamSemibold,
    W         = 640,
    H         = 360,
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
    for _, n in next, { CONFIG.Name, "MiHub" } do
        local old = CoreGui:FindFirstChild(n)
        if old then old:Destroy() end
    end
end)

local function New(class, props, parent)
    local o = Instance.new(class)
    for k, v in next, props do if k ~= "Parent" then o[k] = v end end
    o.Parent = parent
    return o
end

local function Corner(p, r) return New("UICorner", { CornerRadius = UDim.new(0, r or 6) }, p) end

local function Notify(title, text)
    pcall(function()
        StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = 3 })
    end)
end
Hub.Notify = Notify

local Gui = New("ScreenGui", {
    Name = CONFIG.Name, Parent = CoreGui,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ResetOnSpawn = false,
}, CoreGui)

local Main = New("Frame", {
    Name = "Main", Parent = Gui, ClipsDescendants = true,
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, CONFIG.W, 0, CONFIG.H),
    BackgroundColor3 = CONFIG.Bg, BorderSizePixel = 0,
}, Gui)
Corner(Main, 10)
New("UIStroke", {
    Parent = Main, Thickness = 1.5, Color = CONFIG.Accent,
    Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, Main)

-- campo de estrellas (decoración estilo espacio)
local Stars = New("Frame", {
    Name = "Stars", Parent = Main, Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1, ZIndex = 0,
}, Main)
for _ = 1, 45 do
    local s = New("Frame", {
        Parent = Stars, BorderSizePixel = 0, ZIndex = 0,
        Size = UDim2.new(0, math.random(1, 2), 0, math.random(1, 2)),
        Position = UDim2.new(math.random(), 0, math.random(), 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = math.random(30, 80) / 100,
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

local Top = New("Frame", {
    Name = "Top", Parent = Main, Size = UDim2.new(1, 0, 0, 30),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 2,
}, Main)
New("UIGradient", {
    Parent = Top,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 34, 92)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 28, 62)),
    }),
}, Top)

New("TextLabel", {
    Parent = Top, BackgroundTransparency = 1, ZIndex = 3,
    Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(0, 300, 1, 0),
    Font = CONFIG.Font, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "🚀 " .. CONFIG.Name .. " · Sea " .. SEA, TextColor3 = CONFIG.Text,
}, Top)

-- botón minimizar / restaurar
local MinBtn = New("TextButton", {
    Parent = Top, ZIndex = 3, AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0, 24, 0, 22),
    BackgroundColor3 = CONFIG.Bg, BorderSizePixel = 0,
    Font = CONFIG.Font, TextSize = 16, Text = "–", TextColor3 = CONFIG.Text,
    AutoButtonColor = false,
}, Top)
Corner(MinBtn, 5)
MinBtn.MouseEnter:Connect(function()
    Tween:Create(MinBtn, TweenInfo.new(0.15), { BackgroundColor3 = CONFIG.Accent }):Play()
end)
MinBtn.MouseLeave:Connect(function()
    Tween:Create(MinBtn, TweenInfo.new(0.15), { BackgroundColor3 = CONFIG.Bg }):Play()
end)
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    MinBtn.Text = minimized and "+" or "–"
    Tween:Create(Main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = minimized and UDim2.new(0, CONFIG.W, 0, 30) or UDim2.new(0, CONFIG.W, 0, CONFIG.H) }):Play()
end)

-- drag
local function Drag(handle, target)
    local dragging, start, origin
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, origin = true, i.Position, target.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            Tween:Create(target, TweenInfo.new(0.12),
                { Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X,
                                       origin.Y.Scale, origin.Y.Offset + d.Y) }):Play()
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end
Drag(Top, Main)

local visible = true
UIS.InputBegan:Connect(function(i, gp)
    if gp or i.KeyCode ~= CONFIG.ToggleKey then return end
    visible = not visible
    Main.Visible = visible
end)

-- tabs
local TabBar = New("ScrollingFrame", {
    Parent = Main, Position = UDim2.new(0, 8, 0, 38),
    Size = UDim2.new(0, 140, 1, -46), BackgroundTransparency = 1,
    ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
}, Main)
local TabList = New("UIListLayout", {
    Parent = TabBar, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6),
}, TabBar)

local PageHolder = New("Frame", {
    Parent = Main, Position = UDim2.new(0, 156, 0, 38),
    Size = UDim2.new(1, -164, 1, -46), BackgroundTransparency = 1,
}, Main)

local pages = {}
RunService.RenderStepped:Connect(function()
    TabBar.CanvasSize = UDim2.new(0, 0, 0, TabList.AbsoluteContentSize.Y + 10)
    for _, p in next, pages do
        p.page.CanvasSize = UDim2.new(0, 0, 0, p.layout.AbsoluteContentSize.Y + 10)
    end
end)

function Hub.Tab(name)
    local btn = New("TextButton", {
        Parent = TabBar, Size = UDim2.new(1, 0, 0, 28),
        BackgroundColor3 = CONFIG.BgDark, BorderSizePixel = 0,
        Font = CONFIG.Font, TextSize = 13, Text = name,
        TextColor3 = CONFIG.Text, AutoButtonColor = false,
    }, TabBar)
    Corner(btn, 6)
    New("UIStroke", {
        Parent = btn, Thickness = 1, Color = CONFIG.Accent, Transparency = 0.7,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, btn)

    local page = New("ScrollingFrame", {
        Parent = PageHolder, Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1, ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0), Visible = false,
    }, PageHolder)
    local layout = New("UIListLayout", {
        Parent = page, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6),
    }, page)
    New("UIPadding", { Parent = page, PaddingTop = UDim.new(0, 2) }, page)


    local api = {}
    pages[#pages + 1] = { btn = btn, page = page, layout = layout }

    if #pages == 1 then
        page.Visible = true
        btn.BackgroundColor3 = CONFIG.Accent
    end

    btn.MouseButton1Click:Connect(function()
        for _, p in next, pages do
            p.page.Visible = false
            Tween:Create(p.btn, TweenInfo.new(0.15), { BackgroundColor3 = CONFIG.BgDark }):Play()
        end
        page.Visible = true
        Tween:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = CONFIG.Accent }):Play()
    end)

    function api.Separator(self, text)
        New("TextLabel", {
            Parent = page, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
            Font = CONFIG.Font, TextSize = 12, Text = text,
            TextColor3 = CONFIG.Accent, TextXAlignment = Enum.TextXAlignment.Left,
        }, page)
    end

    function api.Label(self, text)
        local l = New("TextLabel", {
            Parent = page, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
            Font = CONFIG.Font, TextSize = 12, Text = text,
            TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
        }, page)
        return function(s) l.Text = s end
    end

    function api.Button(self, text, cb)
        local b = New("TextButton", {
            Parent = page, Size = UDim2.new(1, 0, 0, 28), BorderSizePixel = 0,
            BackgroundColor3 = CONFIG.BgDark, Font = CONFIG.Font, TextSize = 13,
            Text = text, TextColor3 = CONFIG.Text, AutoButtonColor = false,
        }, page)
        Corner(b, 5)
        b.MouseEnter:Connect(function()
            Tween:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = CONFIG.Accent }):Play()
        end)
        b.MouseLeave:Connect(function()
            Tween:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = CONFIG.BgDark }):Play()
        end)
        b.MouseButton1Click:Connect(function() pcall(cb) end)
    end

    function api.Toggle(self, text, default, cb)
        local state = default and true or false
        local row = New("TextButton", {
            Parent = page, Size = UDim2.new(1, 0, 0, 28), BorderSizePixel = 0,
            BackgroundColor3 = CONFIG.BgDark, Text = "", AutoButtonColor = false,
        }, page)
        Corner(row, 5)
        New("TextLabel", {
            Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0),
            Size = UDim2.new(1, -50, 1, 0), Font = CONFIG.Font, TextSize = 13,
            Text = text, TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local dot = New("Frame", {
            Parent = row, AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 30, 0, 14),
            BackgroundColor3 = Color3.fromRGB(70, 70, 70), BorderSizePixel = 0,
        }, row)
        Corner(dot, 7)
        local knob = New("Frame", {
            Parent = dot, Position = UDim2.new(0, 2, 0, 2),
            Size = UDim2.new(0, 10, 0, 10),
            BackgroundColor3 = Color3.fromRGB(220, 220, 220), BorderSizePixel = 0,
        }, dot)
        Corner(knob, 5)

        local function paint(on)
            Tween:Create(dot, TweenInfo.new(0.15), { BackgroundColor3 = on and CONFIG.Accent or Color3.fromRGB(70, 70, 70) }):Play()
            knob:TweenPosition(on and UDim2.new(1, -12, 0, 2) or UDim2.new(0, 2, 0, 2), "Out", "Quad", 0.15, true)
        end

        row.MouseButton1Click:Connect(function()
            state = not state
            paint(state)
            pcall(cb, state)
        end)
        paint(state)
        if state then pcall(cb, true) end
    end

    function api.Slider(self, text, min, max, default, cb)
        local row = New("Frame", {
            Parent = page, Size = UDim2.new(1, 0, 0, 40),
            BackgroundColor3 = CONFIG.BgDark, BorderSizePixel = 0,
        }, page)
        Corner(row, 5)
        local val = default
        local lbl = New("TextLabel", {
            Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 2),
            Size = UDim2.new(1, -20, 0, 16), Font = CONFIG.Font, TextSize = 12,
            Text = text .. ": " .. tostring(val), TextColor3 = CONFIG.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local bar = New("Frame", {
            Parent = row, Position = UDim2.new(0, 10, 0, 24),
            Size = UDim2.new(1, -20, 0, 6),
            BackgroundColor3 = Color3.fromRGB(70, 70, 70), BorderSizePixel = 0,
        }, row)
        Corner(bar, 3)
        local fill = New("Frame", {
            Parent = bar, Size = UDim2.new((val - min) / (max - min), 0, 1, 0),
            BackgroundColor3 = CONFIG.Accent, BorderSizePixel = 0,
        }, bar)
        Corner(fill, 3)

        local held = false
        local function set(x)
            if bar.AbsoluteSize.X <= 0 then return end
            local pct = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            val = math.floor(min + (max - min) * pct + 0.5)
            fill.Size = UDim2.new(pct, 0, 1, 0)
            lbl.Text = text .. ": " .. tostring(val)
            pcall(cb, val)
        end
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then held = true; set(i.Position.X) end
        end)
        UIS.InputChanged:Connect(function(i)
            if held and i.UserInputType == Enum.UserInputType.MouseMovement then set(i.Position.X) end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then held = false end
        end)
        pcall(cb, val)
    end

    function api.Dropdown(self, text, options, cb)
        local open = false
        local box = New("Frame", {
            Parent = page, Size = UDim2.new(1, 0, 0, 28), ClipsDescendants = true,
            BackgroundColor3 = CONFIG.BgDark, BorderSizePixel = 0,
        }, page)
        Corner(box, 5)
        local title = New("TextButton", {
            Parent = box, Size = UDim2.new(1, 0, 0, 28), BorderSizePixel = 0,
            BackgroundColor3 = CONFIG.BgDark, Font = CONFIG.Font, TextSize = 13,
            Text = text, TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
        }, box)
        New("UIPadding", { Parent = title, PaddingLeft = UDim.new(0, 10) }, title)

        local scroll = New("ScrollingFrame", {
            Parent = box, Position = UDim2.new(0, 0, 0, 28),
            Size = UDim2.new(1, 0, 0, 90), BackgroundTransparency = 1,
            ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
        }, box)
        local lay = New("UIListLayout", {
            Parent = scroll, SortOrder = Enum.SortOrder.LayoutOrder,
        }, scroll)

        local api2 = {}
        local function add(opt)
            local o = New("TextButton", {
                Parent = scroll, Size = UDim2.new(1, 0, 0, 22), BorderSizePixel = 0,
                BackgroundColor3 = CONFIG.Bg, Font = CONFIG.Font, TextSize = 12,
                Text = tostring(opt), TextColor3 = CONFIG.Text, AutoButtonColor = false,
            }, scroll)
            o.MouseButton1Click:Connect(function()
                title.Text = text .. ": " .. tostring(opt)
                open = false
                box.Size = UDim2.new(1, 0, 0, 28)
                pcall(cb, opt)
            end)
        end
        function api2.Add(o) add(o) scroll.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y) end
        function api2.Clear()
            for _, c in next, scroll:GetChildren() do
                if c:IsA("TextButton") then c:Destroy() end
            end
        end
        for _, o in next, options do add(o) end

        title.MouseButton1Click:Connect(function()
            open = not open
            box.Size = open and UDim2.new(1, 0, 0, 118) or UDim2.new(1, 0, 0, 28)
        end)
        return api2
    end

    function api.Textbox(self, text, cb)
        local box = New("Frame", {
            Parent = page, Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = CONFIG.BgDark, BorderSizePixel = 0,
        }, page)
        Corner(box, 5)
        New("TextLabel", {
            Parent = box, BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0),
            Size = UDim2.new(0.5, 0, 1, 0), Font = CONFIG.Font, TextSize = 12,
            Text = text, TextColor3 = CONFIG.Text, TextXAlignment = Enum.TextXAlignment.Left,
        }, box)
        local tb = New("TextBox", {
            Parent = box, Position = UDim2.new(0.55, 0, 0, 3),
            Size = UDim2.new(0.4, 0, 0, 22), BackgroundColor3 = CONFIG.Bg,
            Font = CONFIG.Font, TextSize = 12, Text = "",
            TextColor3 = CONFIG.Text, PlaceholderText = "...",
            ClearTextOnFocus = true, BorderSizePixel = 0,
        }, box)
        Corner(tb, 4)
        tb.FocusLost:Connect(function() pcall(cb, tb.Text) end)
    end

    return api
end

-- ------------------------- helpers de juego -------------------------
local function Char() return LP.Character end
local function HRP() local c = Char() return c and c:FindFirstChild("HumanoidRootPart") end
local function Hum() local c = Char() return c and c:FindFirstChildOfClass("Humanoid") end
local function Alive()
    local h, hrp = Hum(), HRP()
    return h and hrp and h.Health > 0
end

local tpTween
function Hub.TP(pos, speed)
    local hrp = HRP()
    if not hrp or not pos then return end
    if tpTween then tpTween:Cancel(); tpTween = nil end
    local d = (pos.Position - hrp.Position).Magnitude
    if d < 60 then hrp.CFrame = pos return end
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
    local list = Hub.Enemies()
    for _, m in next, list do
        local h = m:FindFirstChildOfClass("Humanoid")
        if (m.Name == name or m.Name == base) and m:FindFirstChild("HumanoidRootPart") and h and h.Health > 0 then
            return m
        end
    end
    for _, m in next, list do
        local h = m:FindFirstChildOfClass("Humanoid")
        if m.Name:sub(1, #base) == base and m:FindFirstChild("HumanoidRootPart") and h and h.Health > 0 then
            return m
        end
    end
end

function Hub.BringMob(mob, dist)
    local hrp = HRP()
    if not mob or not hrp then return end
    local mhrp = mob:FindFirstChild("HumanoidRootPart")
    if not mhrp then return end
    local ok, h = pcall(function() return mob.Humanoid end)
    if ok and h then h.AutoRotate = false end
    mhrp.CFrame = hrp.CFrame * CFrame.new(0, 0, dist or -4)
end

-- ataque real de combate: funciona en el aire y en movimiento
local CombatFramework, RegisterAttack, RegisterHit
task.spawn(function()
    pcall(function()
        CombatFramework = require(LP:WaitForChild("PlayerScripts"):WaitForChild("CombatFramework", 10))
    end)
    -- si la ruta del módulo cambió, buscar la tabla del framework en la GC
    if not CombatFramework and getgc then
        pcall(function()
            for _, v in next, getgc(true) do
                if typeof(v) == "table" and rawget(v, "activeController") then
                    CombatFramework = v
                    break
                end
            end
        end)
    end
    pcall(function()
        local Net = require(Replicated:WaitForChild("Modules", 10):WaitForChild("Net", 10))
        RegisterAttack = Net:RemoteEvent("RegisterAttack")
        RegisterHit = Net:RemoteEvent("RegisterHit")
    end)
end)

local function CurrentBlade()
    local ac = CombatFramework and CombatFramework.activeController
    local blade = ac and ac.blades and ac.blades[1]
    local char = Char()
    if not blade or not char then return nil end
    while blade.Parent and blade.Parent ~= char do blade = blade.Parent end
    return blade.Parent == char and blade or nil
end

local function AttackAir(mobs)
    local ac = CombatFramework and CombatFramework.activeController
    if not ac then return false end
    local char = Char()
    if char and not char:FindFirstChildOfClass("Tool") then Hub.Equip("Combat") end
    -- hitbox gigante + sin cooldown: el propio juego registra los golpes
    -- con la firma correcta de sus remotes (válido en el aire)
    pcall(function()
        ac.hitboxMagnitude = math.max(F.KillAuraRange or 15, 60)
        ac.timeToNextAttack = 0
        ac.increment = 3
        ac.focusStart = 0
        ac.attacking = false
        ac.blocking = false
    end)
    local hit = pcall(function() ac:attack() end)
    -- respaldo: remotes directos por si el controlador no ataca
    if RegisterAttack and RegisterHit then
        local blade = CurrentBlade()
        if blade then
            pcall(function()
                RegisterAttack:FireServer()
                for _, m in next, mobs do
                    local mh = m:FindFirstChildOfClass("Humanoid")
                    local mhrp = m:FindFirstChild("HumanoidRootPart")
                    if mh and mhrp and mh.Health > 0 then
                        RegisterHit:FireServer(mhrp, { { mh, mhrp } }, blade, ac.attackNumber or 1)
                    end
                end
            end)
        end
    end
    -- respaldo final: clic virtual; con el hitbox ampliado alcanza a todos
    pcall(function()
        VIM:CaptureController()
        VIM:Button1Down(Vector2.new(1280, 672))
        VIM:Button1Up(Vector2.new(1280, 672))
    end)
    return hit
end
Hub.AttackAir = AttackAir

local function Attack(mob)
    local hrp, char = HRP(), Char()
    if not hrp or not mob or not char then return end
    local mhrp = mob:FindFirstChild("HumanoidRootPart")
    if not mhrp then return end
    -- el juego ya no auto-equipa el arma; sin tool no hay daño
    if not char:FindFirstChildOfClass("Tool") then Hub.Equip("Combat") end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool and tool:FindFirstChild("RemoteFunctionShoot") then
        pcall(function() tool.RemoteFunctionShoot:InvokeServer(mhrp.Position, mhrp) end)
    else
        pcall(function()
            VIM:CaptureController()
            VIM:Button1Down(Vector2.new(1280, 672))
            VIM:Button1Up(Vector2.new(1280, 672))
        end)
    end
end

function Hub.FastAttack(mob, speed)
    local hrp, hum = HRP(), Hum()
    if not hrp or not hum or hum.Health <= 0 or not mob then return end
    local mhrp = mob:FindFirstChild("HumanoidRootPart")
    if not mhrp then return end
    local ok, hr = pcall(function() return mob.Humanoid end)
    if ok and hr then hr.AutoRotate = false end
    if mhrp:FindFirstChild("BodyGyro") then mhrp.BodyGyro.Enabled = false end
    if AttackAir({ mob }) then return end
    -- solo teletransportar si está lejos: con Bring Mob activo, re-TP cada frame
    -- hace que jugador y mob se persigan y se alejen sin parar (drift)
    if (mhrp.Position - hrp.Position).Magnitude > 8 then
        hrp.CFrame = mhrp.CFrame * CFrame.new(0, 0, 2)
    end
    for _ = 1, speed or 5 do Attack(mob) end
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
--  FEATURES
-- ============================================================
local General = Hub.Tab("General")
local Combat  = Hub.Tab("Combat")
local PlayersT = Hub.Tab("Players")
local TeleportT = Hub.Tab("Teleport")
local Misc = Hub.Tab("Misc")
local Sea2 = SEA == 2 and Hub.Tab("Sea 2")
local Sea3 = SEA == 3 and Hub.Tab("Sea 3")
local Sea1 = SEA == 1 and Hub.Tab("Sea 1")

-- General
General:Separator("FARM")
General:Toggle("Auto Farm", false, function(on) F.AutoFarm = on end)
General:Toggle("Auto Quest", false, function(on) F.AutoQuest = on end)
General:Toggle("Auto Haki", true, function(on) F.AutoHaki = on end)
General:Toggle("Bring Mob", false, function(on) F.BringMob = on end)
General:Slider("Bring Mob Distance", 1, 20, 4, function(v) F.BringDist = v end)
General:Toggle("Fast Attack", false, function(on) F.FastAttack = on end)
General:Slider("Fast Attack Speed", 1, 20, 5, function(v) F.FastSpeed = v end)
General:Toggle("Lock Level Farm", false, function(on) F.LockLevel = on end)
General:Slider("Lock Level", 1, 2600, 1, function(v) F.LockLv = v end)
General:Toggle("Auto Farm Boss", false, function(on) F.AutoBoss = on end)
General:Toggle("Auto Farm All Boss", false, function(on) F.AutoAllBoss = on end)
General:Toggle("Auto Farm All Boss Hop", false, function(on) F.AutoAllBossHop = on end)
General:Toggle("Auto Second Sea", false, function(on) F.AutoSecondSea = on end)
General:Toggle("Auto Third Sea", false, function(on) F.AutoThirdSea = on end)

General:Separator("SKILLS")
General:Toggle("Skill Z", true, function(on) F.SkillZ = on end)
General:Toggle("Skill X", true, function(on) F.SkillX = on end)
General:Toggle("Skill C", true, function(on) F.SkillC = on end)
General:Toggle("Skill V", true, function(on) F.SkillV = on end)
General:Toggle("Infinite Energy", false, function(on) F.InfEnergy = on end)

General:Separator("HAKI / MELEE")
General:Button("Buy Buso", function() Call("BuyHaki", "Buso") end)
General:Button("Buy Geppo", function() Call("BuyHaki", "Geppo") end)
General:Button("Buy Soru", function() Call("BuyHaki", "Soru") end)
General:Button("Buy Black Leg", function() Call("BuyBlackLeg") end)
General:Button("Buy Electro", function() Call("BuyElectro") end)
General:Button("Buy Fishman Karate", function() Call("BuyFishmanKarate") end)
General:Button("Buy Superhuman", function() Call("BuySuperhuman") end)
General:Button("Buy Sharkman Karate", function() Call("BuySharkmanKarate", true) end)
General:Button("Buy Electric Claw", function() Call("BuyElectricClaw", "Start") end)
General:Button("Buy Dragon Talon", function() Call("BuyDragonTalon") end)
General:Button("Buy Death Step", function() Call("BuyDeathStep") end)
General:Toggle("Auto Superhuman", false, function(on) F.AutoSuperhuman = on end)
General:Toggle("Auto DeathStep", false, function(on) F.AutoDeathStep = on end)
General:Toggle("Auto Sharkman Karate", false, function(on) F.AutoSharkman = on end)
General:Toggle("Auto Electric Claw", false, function(on) F.AutoElectricClaw = on end)
General:Toggle("Auto Dragon Talon", false, function(on) F.AutoDragonTalon = on end)
General:Toggle("Auto Rainbow Haki", false, function(on) F.AutoRainbowHaki = on end)
General:Toggle("Auto Observation Haki v2", false, function(on) F.AutoObservation = on end)

General:Separator("MISC")
General:Toggle("Auto SetSpawn Point", true, function(on)
    F.AutoSpawn = on
    if on then Call("SetSpawnPoint") end
end)
General:Toggle("Auto Farm BF Mastery", false, function(on) F.AutoBFMastery = on end)
General:Toggle("Auto Farm Gun Mastery", false, function(on) F.AutoGunMastery = on end)
General:Toggle("Auto Farm Factory", false, function(on) F.AutoFactory = on end)
General:Toggle("Auto Mystic Island", false, function(on) F.AutoMystic = on end)
General:Toggle("Auto Farm Ectoplasm", false, function(on) F.AutoEctoplasm = on end)
General:Toggle("Auto Yama", false, function(on) F.AutoYama = on end)
General:Toggle("Auto Evo Race (V2)", false, function(on) F.AutoEvoRace = on end)
General:Toggle("Auto Bartlio Quest", false, function(on) F.AutoBartilo = on end)
General:Toggle("Auto Holy Torch", false, function(on) F.AutoHolyTorch = on end)
General:Toggle("Auto Elite Hunter", false, function(on) F.AutoEliteHunter = on end)
General:Toggle("Auto Elite Hunter Hop", false, function(on) F.AutoEliteHunterHop = on end)
General:Toggle("Auto Kill Admin Boss", false, function(on) F.AutoAdminBoss = on end)
General:Toggle("Auto Kill Admin Boss Hop", false, function(on) F.AutoAdminBossHop = on end)

-- Combat
Combat:Separator("ATTACK")
Combat:Toggle("Kill Aura", false, function(on) F.KillAura = on end)
Combat:Slider("Kill Aura Range", 5, 50, 15, function(v) F.KillAuraRange = v end)
Combat:Toggle("Auto Farm Dungeon", false, function(on) F.AutoDungeon = on end)
Combat:Toggle("Auto Awakener", false, function(on) F.AutoAwakener = on end)
Combat:Toggle("Auto Select Dungeon", false, function(on) F.AutoSelectDungeon = on end)
Combat:Toggle("Auto Buy Chip", false, function(on) F.AutoBuyChip = on end)
Combat:Toggle("Auto Start Raid", false, function(on) F.AutoStartRaid = on end)
Combat:Dropdown("Raid Chip", {"Flame", "Quake", "Rumble", "Light", "Dark", "Ice", "Magma", "Buddha", "Love", "Spider", "Tiger", "Dough", "Phoenix", "Venom", "Blizzard", "Soul"}, function(v) F.SelectChip = v end)

-- Players
PlayersT:Separator("PLAYER")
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
PlayersT:Toggle("Auto Farm Bounty", false, function(on) F.AutoBounty = on end)
PlayersT:Toggle("Auto Farm Bounty Hop", false, function(on) F.AutoBountyHop = on end)
PlayersT:Textbox("Player Name", function(v) F.TargetPlayer = v end)

-- Teleport
TeleportT:Separator("TELEPORT")
TeleportT:Button("Server Hop", function() Hub.Hop() end)
TeleportT:Button("Copy Server ID", function()
    if setclipboard then pcall(function() setclipboard(game.JobId) end) end
end)
TeleportT:Button("Teleport Sea 1", function() pcall(function() Teleport:Teleport(2753915549, LP) end) end)
TeleportT:Button("Teleport Sea 2", function() pcall(function() Teleport:Teleport(4442272183, LP) end) end)
TeleportT:Button("Teleport Sea 3", function() pcall(function() Teleport:Teleport(7449423635, LP) end) end)

-- Misc
Misc:Separator("VISUAL")
Misc:Toggle("ESP Player", false, function(on) F.ESPPlayer = on end)
Misc:Toggle("ESP Chest", false, function(on) F.ESPChest = on end)
Misc:Toggle("ESP Fruit", false, function(on) F.ESPFruit = on end)
Misc:Toggle("ESP Flower", false, function(on) F.ESPFlower = on end)
Misc:Toggle("ESP Island", false, function(on) F.ESPIsland = on end)
Misc:Toggle("Remove Fog", false, function(on)
    F.RemoveFog = on
    pcall(function() Lighting.FogEnd = on and math.huge or 1000 end)
end)
Misc:Toggle("NoClip", false, function(on) F.NoClip = on end)
Misc:Toggle("Walk on Water", false, function(on) F.WalkWater = on end)
Misc:Toggle("Highlight Mode", false, function(on) F.HighlightMode = on end)
Misc:Toggle("Infinite Ability", false, function(on) F.InfAbility = on end)
Misc:Toggle("Infinite Geppo", false, function(on) F.InfGeppo = on end)
Misc:Toggle("Infinite Soru", false, function(on) F.InfSoru = on end)
Misc:Toggle("Dodge No Cooldown", false, function(on) F.DodgeNoCd = on end)
Misc:Toggle("Auto Active Race", false, function(on) F.AutoRace = on end)
Misc:Slider("FPS Cap", 30, 240, 60, function(v)
    if setfpscap then pcall(function() setfpscap(v) end) end
end)

-- Sea 1
if Sea1 then
    Sea1:Separator("SEA 1")
    Sea1:Toggle("Auto Saber", false, function(on) F.AutoSaber = on end)
    Sea1:Toggle("Auto Saber Hop", false, function(on) F.AutoSaberHop = on end)
    Sea1:Toggle("Auto Legendary Sword", false, function(on) F.AutoLegendary = on end)
    Sea1:Toggle("Auto Legendary Sword Hop", false, function(on) F.AutoLegendaryHop = on end)
    Sea1:Toggle("Auto Buddy Sword", false, function(on) F.AutoBuddy = on end)
    Sea1:Toggle("Auto Buddy Sword Hop", false, function(on) F.AutoBuddyHop = on end)
    Sea1:Toggle("Auto Order Sword", false, function(on) F.AutoOrder = on end)
    Sea1:Toggle("Auto Order Sword Hop", false, function(on) F.AutoOrderHop = on end)
    Sea1:Toggle("Auto Musketeer Hat", false, function(on) F.AutoMusketeer = on end)
end

-- Sea 2
if Sea2 then
    Sea2:Separator("SEA 2")
    Sea2:Toggle("Auto Swan Glasses", false, function(on) F.AutoSwan = on end)
    Sea2:Toggle("Auto Swan Glasses Hop", false, function(on) F.AutoSwanHop = on end)
    Sea2:Toggle("Auto Farm Observation", false, function(on) F.AutoObservationFarm = on end)
    Sea2:Toggle("Auto Farm Observation Hop", false, function(on) F.AutoObservationHop = on end)
    Sea2:Toggle("Auto Rengoku", false, function(on) F.AutoRengoku = on end)
    Sea2:Toggle("Auto Enchancement Colour", false, function(on) F.AutoEnhance = on end)
    Sea2:Toggle("Auto Enchancement Hop", false, function(on) F.AutoEnhanceHop = on end)
end

-- Sea 3
if Sea3 then
    Sea3:Separator("SEA 3")
    Sea3:Toggle("Auto Hallow Scythe", false, function(on) F.AutoHallow = on end)
    Sea3:Toggle("Auto Hallow Scythe Hop", false, function(on) F.AutoHallowHop = on end)
    Sea3:Toggle("Auto Farm Bone", false, function(on) F.AutoBone = on end)
    Sea3:Toggle("Auto Random Surprise", false, function(on) F.AutoRandomBone = on end)
end

-- Devil Fruits
local Fruits = Hub.Tab("Fruits")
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

-- ============================================================
--  UN SOLO BUCLE
-- ============================================================
local tickAcc = 0
RunService.Heartbeat:Connect(function(dt)
    tickAcc = tickAcc + dt
    local slow = tickAcc > 0.25
    if slow then tickAcc = 0 end
    pcall(function()
        local hrp, hum = HRP(), Hum()
        if not hrp or not hum or hum.Health <= 0 then return end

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
                if mob then
                    if F.BringMob then Hub.BringMob(mob, F.BringDist or 4) end
                    if F.FastAttack then Hub.FastAttack(mob, F.FastSpeed or 5)
                    else Hub.TP(mob.HumanoidRootPart.CFrame, 300); Attack(mob) end
                elseif q[7] then
                    Call("requestEntrance", q[7])
                elseif slow then
                    -- sin mobs a la vista (streaming): volver al área de la quest
                    Hub.TP(q[6], 300)
                end
            end
        end

        if F.AutoBoss then
            local boss = Hub.Enemies()[1]
            local bhrp = boss and boss:FindFirstChild("HumanoidRootPart")
            if bhrp then
                if F.BringMob then Hub.BringMob(boss, F.BringDist or 4) end
                if F.FastAttack then Hub.FastAttack(boss, F.FastSpeed or 5)
                else Hub.TP(bhrp.CFrame, 300) end
            end
        end

        if F.KillAura then
            local targets = {}
            for _, m in next, Hub.Enemies() do
                local mh = m:FindFirstChildOfClass("Humanoid")
                local mhrp = m:FindFirstChild("HumanoidRootPart")
                if mh and mhrp and mh.Health > 0
                    and (mhrp.Position - hrp.Position).Magnitude <= (F.KillAuraRange or 15) then
                    targets[#targets + 1] = m
                end
            end
            if #targets > 0 and not AttackAir(targets) then
                for _, m in next, targets do Attack(m) end
            end
        end

        if F.AutoBounty then
            for _, pl in next, Players:GetPlayers() do
                local ph = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
                local prp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
                if pl ~= LP and ph and prp and ph.Health > 0 then
                    Hub.TP(prp.CFrame, 300)
                    Attack(pl.Character)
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
end)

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
Gui.DisplayOrder = 999
local WhiteGui = New("ScreenGui", { Name = "WhiteScreenGui", Parent = CoreGui,
    DisplayOrder = 0, ResetOnSpawn = false }, CoreGui)
local WhiteOverlay = New("Frame", { Parent = WhiteGui, Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Visible = false }, WhiteGui)

local Extras = Hub.Tab("Extras")
Extras:Separator("ATTACK")
Extras:Toggle("White Screen", false, function(on) F.WhiteScreen = on; WhiteOverlay.Visible = on end)
Extras:Toggle("Magnet", false, function(on) F.Magnet = on end)
Extras:Toggle("Bring Mob Fast", false, function(on) F.BringFast = on end)
Extras:Toggle("Super Bring Mob", false, function(on) F.SuperBring = on end)
Extras:Toggle("Remove Attack", false, function(on) F.RemoveAttack = on end)
Extras:Toggle("Delete Attack FIx", false, function(on) F.DeleteAttackFix = on end)
Extras:Toggle("Remove Damage", false, function(on) F.RemoveDamage = on end)
Extras:Toggle("Auto Dought Boss", false, function(on) F.AutoDoughtBoss = on end)
Extras:Separator("VISUAL / MISC")
Extras:Toggle("RTX Mode", false, function(on) F.RTX = on end)
Extras:Toggle("Infinite Obversation Range", false, function(on) F.InfObRange = on end)
Extras:Toggle("Start Bounty Lock", false, function(on) F.StartBountyLock = on end)
Extras:Separator("STATS")
Extras:Toggle("Melee", false, function(on) F.StatMelee = on end)
Extras:Toggle("Defense", false, function(on) F.StatDefense = on end)
Extras:Toggle("Sword", false, function(on) F.StatSword = on end)
Extras:Toggle("Gun", false, function(on) F.StatGun = on end)
Extras:Toggle("Devil Fruit", false, function(on) F.StatFruit = on end)

local function FarmMob(name)
    local mob = Hub.FindMob(name)
    if mob then
        if F.BringMob or F.BringFast or F.SuperBring then Hub.BringMob(mob, F.SuperBring and 1 or (F.BringFast and 2 or (F.BringDist or 4))) end
        if F.FastAttack then Hub.FastAttack(mob, F.FastSpeed or 5)
        else Hub.TP(mob.HumanoidRootPart.CFrame, 300); Attack(mob) end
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
RunService.Heartbeat:Connect(function(dt)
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

        -- Magnet: trae todos los mobs cercanos
        if F.Magnet or F.BringFast or F.SuperBring then
            for _, m in next, Hub.Enemies() do
                local mhrp = m:FindFirstChild("HumanoidRootPart")
                if mhrp and (mhrp.Position - hrp.Position).Magnitude < 300 then
                    Hub.BringMob(m, F.SuperBring and 1 or (F.BringFast and 2 or 4))
                end
            end
        end

        -- Remove Attack: limpia partes de ataque del personaje
        if F.RemoveAttack or F.DeleteAttackFix then
            pcall(function()
                for _, d in next, Char():GetDescendants() do
                    if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.CanCollide = false end
                end
            end)
        end

        -- Walk on water: solo sube si está nadando, si no volaría sin parar
        if F.WalkWater and hum:GetState() == Enum.HumanoidStateType.Swimming then
            pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(0, 1, 0) end)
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
        if F.AutoObservation and slow2 then Call("BuyHaki", "Observation") end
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
        if F.AutoAllBoss and slow2 then
            local boss = Hub.Enemies()[1]
            local bhrp = boss and boss:FindFirstChild("HumanoidRootPart")
            if bhrp then Hub.TP(bhrp.CFrame, 300); Attack(boss) end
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
        if F.AutoFarmPlayer and slow2 then
            for _, pl in next, Players:GetPlayers() do
                if pl ~= LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") then
                    Hub.TP(pl.Character.HumanoidRootPart.CFrame, 300)
                    Attack(pl.Character)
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
end)