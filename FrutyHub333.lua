if getgenv().FrutyHub_Authorized ~= "FRUTY_777" then game:GetService("Players").LocalPlayer:Kick("\n[FrutyHub]\nЗапускайте скрипт только через официальный скрипт!\nAccess denied!") return end
getgenv().FrutyHub_Authorized = nil

-- FRUTY HUB v2 | COMPACT UI + ESP PAGE + PLAYER PAGE + SERVER ONLINE + ANTI FLING
-- LocalScript for Roblox. Player "Select" teleports to a player for 1 second and back.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Orange = Color3.fromRGB(255, 140, 0)

local function New(class, parent, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function Corner(obj, radius)
    New("UICorner", obj, {CornerRadius = UDim.new(0, radius)})
end

local function Tween(obj, time, props, style, direction)
    local t = TweenService:Create(obj, TweenInfo.new(
        time, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out
    ), props)
    t:Play()
    return t
end

-- Иконки рисуются из рамок на сетке 24x24, поэтому не зависят от шрифта
local function Icon(parent, size, position, color, thickness)
    local box = New("Frame", parent, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = position,
        Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1
    })
    local k = size / 24
    local function Path(points, closed)
        local count = closed and #points or #points - 1
        for i = 1, count do
            local a, b = points[i], points[i % #points + 1]
            local dx, dy = b[1] - a[1], b[2] - a[2]
            local length = math.sqrt(dx * dx + dy * dy) * k + thickness * 0.6
            New("Frame", box, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale((a[1] + b[1]) / 48, (a[2] + b[2]) / 48),
                Size = UDim2.fromScale(length / size, thickness / size),
                Rotation = math.deg(math.atan2(dy, dx)),
                BackgroundColor3 = color, BorderSizePixel = 0
            })
        end
    end
    local function Circle(x, y, r)
        local c = New("Frame", box, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x / 24, y / 24),
            Size = UDim2.fromScale(r / 12, r / 12), BackgroundTransparency = 1
        })
        New("UICorner", c, {CornerRadius = UDim.new(1, 0)})
        New("UIStroke", c, {Color = color, Thickness = thickness}):SetAttribute("Icon", true)
    end
    return box, Path, Circle
end

local Gui = New("ScreenGui", PlayerGui, {
    Name = "FrutyHub", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 2147483647
})

-- Шрифт Inter на всех надписях хаба
local INTER = "rbxassetid://12187365364"
local buttonsLocked = false
local Store = {items = {}, order = {}, loading = false} -- что сохраняется в файл
function Store.add(key, get, set)
    Store.items[key] = {get = get, set = set}
    table.insert(Store.order, key)
end
local buttonTextSize = 14
local uiLang = "en" -- язык интерфейса (уведомления настраиваются отдельно)
Gui.DescendantAdded:Connect(function(obj)
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        local weight = obj.Font == Enum.Font.GothamBold
            and Enum.FontWeight.SemiBold or Enum.FontWeight.Medium
        obj.FontFace = Font.new(INTER, weight)
    end
end)

-- Уведомления как на айфоне: сама кнопка открытия расширяется и показывает текст
local Open -- создаётся ниже
local notice, noticeId = nil, 0
local noticeText, noticeClosing = nil, false
local noticeTitle, noticeLabel, noticeIcon
local NormalSize = UDim2.fromOffset(180, 44)

local function ResetNotify()
    noticeId += 1
    if notice then notice:Destroy() notice = nil end
    noticeText, noticeClosing = nil, false
    if Open then Open.Size = NormalSize end
end

local function NoticeMessage(parent, message, y)
    return New("TextLabel", parent, {
        Position = UDim2.fromOffset(50, y), Size = UDim2.new(1, -62, 0, 17),
        BackgroundTransparency = 1, Text = message, TextColor3 = Color3.new(1, 1, 1),
        TextSize = 11, Font = Enum.Font.GothamMedium,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left
    })
end

local function NoticeStar(parent, color)
    local box, Path = Icon(parent, 22, UDim2.new(0, 28, 0.5, 0), color, 1.6)
    Path({{12, 2}, {14.5, 9.5}, {22, 12}, {14.5, 14.5}, {12, 22}, {9.5, 14.5}, {2, 12}, {9.5, 9.5}}, true)
    return box
end

local function IslandNotify(message, isError)
    if not Open then return end
    -- такое же уведомление уже на экране: не повторяем
    if notice and not noticeClosing and noticeText == message then return end

    noticeId += 1
    local id = noticeId
    local color = isError and Color3.fromRGB(255, 80, 70) or Orange

    if notice then
        -- кнопка уже раскрыта: старый текст уезжает вверх, новый выезжает снизу
        local old = noticeLabel
        Tween(old, 0.18, {Position = UDim2.fromOffset(50, 17), TextTransparency = 1})
        task.delay(0.2, function() old:Destroy() end)

        noticeLabel = NoticeMessage(notice, message, 43)
        noticeLabel.TextTransparency = 1
        Tween(noticeLabel, 0.3, {Position = UDim2.fromOffset(50, 29), TextTransparency = 0})

        Tween(noticeTitle, 0.2, {TextColor3 = color})
        noticeIcon:Destroy()
        noticeIcon = NoticeStar(notice, color)
    else
        local content = New("CanvasGroup", Open, {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(20, 14, 14),
            BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 10
        })
        notice = content
        Corner(content, 30)
        noticeIcon = NoticeStar(content, color)
        noticeTitle = New("TextLabel", content, {
            Position = UDim2.fromOffset(50, 10), Size = UDim2.new(1, -62, 0, 17),
            BackgroundTransparency = 1, Text = "FrutyHub", TextColor3 = color,
            TextSize = 13, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left
        })
        noticeLabel = NoticeMessage(content, message, 29)
    end
    noticeText, noticeClosing = message, false

    Open.Visible = true -- если меню открыто, кнопка появится на время уведомления
    Tween(Open, 0.4, {Size = UDim2.fromOffset(264, 56)}, Enum.EasingStyle.Back)
    Tween(notice, 0.25, {GroupTransparency = 0})
    task.delay(2.5, function()
        if id ~= noticeId then return end
        noticeClosing = true
        Tween(notice, 0.2, {GroupTransparency = 1})
        Tween(Open, 0.3, {Size = NormalSize})
        task.wait(0.3)
        if id ~= noticeId then return end
        notice:Destroy()
        notice, noticeText, noticeClosing = nil, nil, false
        local menu = Gui:FindFirstChild("MainMenu")
        Open.Visible = not (menu and menu.Visible)
    end)
end

-- обычное сообщение справа, над кнопкой прыжка
local NotifyArea = New("Frame", Gui, {
    AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -110),
    Size = UDim2.fromOffset(220, 170), BackgroundTransparency = 1, ZIndex = 60
})
New("UIListLayout", NotifyArea, {
    Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Bottom
})
local notifyOrder = 0
local function SideNotify(message, isError)
    local shown = {}
    for _, child in ipairs(NotifyArea:GetChildren()) do
        if child:IsA("Frame") then
            if child:GetAttribute("Message") == message then return end
            table.insert(shown, child)
        end
    end
    if #shown >= 3 then
        table.sort(shown, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
        shown[1]:Destroy()
    end

    notifyOrder += 1
    local holder = New("Frame", NotifyArea, {
        Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, LayoutOrder = notifyOrder
    })
    holder:SetAttribute("Message", message)
    local card = New("Frame", holder, {
        Position = UDim2.fromOffset(250, 0), Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(20, 14, 14), BorderSizePixel = 0
    })
    Corner(card, 16)
    local color = isError and Color3.fromRGB(255, 80, 70) or Orange
    New("UIStroke", card, {Color = color, Thickness = 1.5})
    New("TextLabel", card, {
        Position = UDim2.fromOffset(14, 7), Size = UDim2.new(1, -28, 0, 16),
        BackgroundTransparency = 1, Text = "FrutyHub", TextColor3 = color,
        TextSize = 13, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left
    })
    New("TextLabel", card, {
        Position = UDim2.fromOffset(14, 26), Size = UDim2.new(1, -28, 0, 16),
        BackgroundTransparency = 1, Text = message, TextColor3 = Color3.new(1, 1, 1),
        TextSize = 11, Font = Enum.Font.GothamMedium,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left
    })
    Tween(card, 0.35, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Back)
    task.delay(3, function()
        if not card.Parent then return end
        holder:SetAttribute("Message", nil)
        Tween(card, 0.25, {Position = UDim2.fromOffset(250, 0)},
            Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        task.wait(0.25)
        holder:Destroy()
    end)
end

local notifyStyle = "island"
local language = "en"
local function T(ru, en) return language == "ru" and ru or en end
local notifyEnabled = true
local function Notify(message, isError)
    if Store.loading or not notifyEnabled then return end
    if notifyStyle == "island" then
        IslandNotify(message, isError)
    else
        SideNotify(message, isError)
    end
end

local resizing = false
local resizeDots = {}
local function Drag(obj, handle, lockable)
    local active, start, origin, lastInput
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            if lockable and buttonsLocked then return end
            active, start, origin = true, input.Position, obj.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then active = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            lastInput = input
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if active and input == lastInput and not (lockable and resizing) then
            local d = input.Position - start
            obj.Position = UDim2.new(
                origin.X.Scale, origin.X.Offset + d.X,
                origin.Y.Scale, origin.Y.Offset + d.Y
            )
        end
    end)
end

-- оранжевый кружок снизу справа: тянешь и меняешь размер кнопки
local function MakeResizable(button)
    -- плавающие кнопки: текст всегда белый, в цвет темы красится только обводка
    button:SetAttribute("Floating", true)
    local white = Color3.new(1, 1, 1)
    button.TextColor3 = white
    button:GetPropertyChangedSignal("TextColor3"):Connect(function()
        if button.TextColor3 ~= white then button.TextColor3 = white end
    end)
    local scale = New("UIScale", button, {Scale = 1})
    local dot = New("TextButton", button, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -7, 1, -5),
        Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Orange,
        BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 30
    })
    Corner(dot, 9)
    New("UIStroke", dot, {Color = Color3.new(1, 1, 1), Thickness = 1})
    table.insert(resizeDots, dot)

    local active, start, startScale, startWidth, startHeight
    dot.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
        active, resizing = input, true
        start, startScale = input.Position, scale.Scale
        startWidth = button.Size.X.Offset * scale.Scale -- видимый размер на экране
        startHeight = button.Size.Y.Offset * scale.Scale
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                active, resizing = nil, false
            end
        end)
    end)
    UIS.InputChanged:Connect(function(input)
        if not active then return end
        local mouse = active.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        if input ~= active and not mouse then return end
        local d = input.Position - start
        if Store.freeSize then
            -- кнопка растёт от центра, поэтому смещение пальца удваиваем
            scale.Scale = 1
            button.Size = UDim2.fromOffset(
                math.clamp(math.floor(startWidth + d.X * 2), 45, 220),
                math.clamp(math.floor(startHeight + d.Y * 2), 45, 220))
        else
            scale.Scale = math.clamp(startScale + (d.X + d.Y) / 160, 0.6, 1.7)
        end
    end)
    return scale
end

-- Floating open button
Open = New("TextButton", Gui, {
    Name = "OpenButton", ZIndex = 50, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(180, 44),
    Position = UDim2.new(0.5, 0, 0, 8),
    BackgroundColor3 = Color3.fromRGB(20, 14, 14), BackgroundTransparency = 0.1,
    BorderSizePixel = 0, Text = "", AutoButtonColor = false
})
Corner(Open, 30)
New("UIStroke", Open, {
    Color = Orange, Thickness = 2.35,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
})

do -- содержимое кнопки открытия
    -- кнопка перемещения (слева)
    local MoveHandle = New("TextButton", Open, {
        Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false
    })

    local _, Path = Icon(MoveHandle, 17, UDim2.fromScale(0.5, 0.5), Orange, 1.3)
    Path({{12, 2}, {12, 22}})
    Path({{2, 12}, {22, 12}})
    Path({{9, 5}, {12, 2}, {15, 5}})
    Path({{9, 19}, {12, 22}, {15, 19}})
    Path({{5, 9}, {2, 12}, {5, 15}})
    Path({{19, 9}, {22, 12}, {19, 15}})

    -- разделитель
    New("Frame", Open, {
        Position = UDim2.fromOffset(45, 0), Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Color3.fromRGB(80, 65, 60), BorderSizePixel = 0
    })

    -- звезда, такая же как в меню
    local _, StarPath, StarCircle = Icon(Open, 20, UDim2.fromOffset(66, 22), Orange, 1.6)
    StarPath({{11, 3}, {13.5, 10.5}, {20, 13}, {13.5, 15.5}, {11, 22}, {8.5, 15.5}, {2, 13}, {8.5, 10.5}}, true)
    StarPath({{20, 1}, {20, 7}})
    StarPath({{17, 4}, {23, 4}})
    StarCircle(4, 21, 1.8)

    -- название без обводки
    New("TextLabel", Open, {
        Position = UDim2.fromOffset(79, 0), Size = UDim2.new(1, -87, 1, 0),
        BackgroundTransparency = 1, Text = "FrutyHub",
        TextColor3 = Color3.new(1, 1, 1), TextSize = 17,
        Font = Enum.Font.GothamMedium
    })

    Drag(Open, MoveHandle)
end

-- Main window
local Menu = New("Frame", Gui, {
    Name = "MainMenu", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(598, 470),
    BackgroundColor3 = Color3.fromRGB(10, 4, 4), BackgroundTransparency = 0.03,
    BorderSizePixel = 0, Visible = false, ClipsDescendants = true
})
Corner(Menu, 18)
New("UIStroke", Menu, {Color = Orange, Thickness = 2})
local Scale = New("UIScale", Menu, {Scale = 1})
local function FitScale()
    local view = workspace.CurrentCamera.ViewportSize
    return math.min(view.X * 0.8 / 598, view.Y * 0.86 / 470)
end

local Header = New("Frame", Menu, {Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1})
do
    local _, Path, Circle = Icon(Header, 20, UDim2.fromOffset(24, 22), Orange, 1.6)
    Path({{11, 3}, {13.5, 10.5}, {20, 13}, {13.5, 15.5}, {11, 22}, {8.5, 15.5}, {2, 13}, {8.5, 10.5}}, true)
    Path({{20, 1}, {20, 7}})
    Path({{17, 4}, {23, 4}})
    Circle(4, 21, 1.8)
end
New("TextLabel", Header, {
    Position = UDim2.fromOffset(50, 9), Size = UDim2.fromOffset(200, 16),
    BackgroundTransparency = 1, Text = "FrutyHub", TextColor3 = Color3.new(1, 1, 1),
    TextSize = 13, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left
})
local ServerOnline = New("TextLabel", Header, {
    Position = UDim2.fromOffset(50, 25), Size = UDim2.fromOffset(200, 12),
    BackgroundTransparency = 1, Text = "Online: ...",
    TextColor3 = Color3.fromRGB(125, 110, 110), TextSize = 9,
    Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
})
local function UpdateServerOnline()
    ServerOnline.Text = (uiLang == "ru" and "Онлайн: " or "Online: ") .. tostring(Store.hubOnline or "...")
end
UpdateServerOnline()

-- сколько человек сейчас пользуется хабом (общая база Firebase)
;(function()
    local URL = "https://frutychat-default-rtdb.firebaseio.com/fruty_online"
    local send = request or http_request or (syn and syn.request)
    if not send then return end

    local Http = game:GetService("HttpService")
    local mine = Http:GenerateGUID(false) -- случайный номер запуска, без ника и ID

    local function Call(method, path, body)
        local ok, response = pcall(send, {
            Url = URL .. path .. ".json", Method = method, Body = body,
            Headers = {["Content-Type"] = "application/json"}
        })
        if not ok or type(response) ~= "table" or response.StatusCode ~= 200 then return nil end
        local decoded, data = pcall(function() return Http:JSONDecode(response.Body) end)
        if decoded then return data end
    end

    task.spawn(function()
        while Gui.Parent do
            -- отмечаемся временем сервера, часы телефона не важны
            local now = Call("PUT", "/" .. mine, '{".sv":"timestamp"}')
            local list = type(now) == "number" and Call("GET", "")
            if type(list) == "table" then
                local count, removed = 0, 0
                for id, seen in pairs(list) do
                    if type(seen) == "number" and now - seen < 30000 then
                        count += 1
                    elseif type(seen) == "number" and now - seen > 86400000 and removed < 5 then
                        removed += 1
                        Call("DELETE", "/" .. id) -- чистим старые записи
                    end
                end
                Store.hubOnline = count
            else
                Store.hubOnline = nil
            end
            if not Gui.Parent then break end
            UpdateServerOnline()
            task.wait(10)
        end
    end)
    Gui.Destroying:Connect(function()
        task.spawn(Call, "DELETE", "/" .. mine)
    end)
end)()
Drag(Menu, Header)

local Stats = game:GetService("Stats")
local PerfLabel = New("TextLabel", Header, {
    Position = UDim2.fromOffset(200, 0), Size = UDim2.new(0, 220, 1, 0),
    BackgroundTransparency = 1, Text = "FPS: ...   Ping: ...   RAM: ...",
    TextColor3 = Color3.fromRGB(170, 155, 155), TextSize = 11,
    Font = Enum.Font.GothamMedium
})
local frames, elapsed = 0, 0
local perfConnection
perfConnection = RunService.RenderStepped:Connect(function(dt)
    if not PerfLabel.Parent then perfConnection:Disconnect() return end
    frames += 1
    elapsed += dt
    if elapsed < 0.5 then return end
    local ok, ping = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    PerfLabel.Text = "FPS: " .. math.floor(frames / elapsed + 0.5)
        .. "   Ping: " .. (ok and math.floor(ping + 0.5) .. " ms" or "?")
        .. "   RAM: " .. string.format("%.1f MB", gcinfo() / 1024)
    frames, elapsed = 0, 0
end)

local function HeaderButton(x)
    local button = New("TextButton", Header, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, x, 0, 22),
        Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false
    })
    local _, Path = Icon(button, 16, UDim2.fromScale(0.5, 0.5), Orange, 1.4)
    return button, Path
end
local Minimize, MinimizePath = HeaderButton(-99)
MinimizePath({{4, 12}, {20, 12}})
local Fullscreen, FullPath = HeaderButton(-60)
FullPath({{3, 8}, {3, 3}, {8, 3}})
FullPath({{16, 3}, {21, 3}, {21, 8}})
FullPath({{21, 16}, {21, 21}, {16, 21}})
FullPath({{8, 21}, {3, 21}, {3, 16}})
local Close, ClosePath = HeaderButton(-22)
ClosePath({{5, 5}, {19, 19}})
ClosePath({{19, 5}, {5, 19}})

-- Sidebar
local Gray = Color3.fromRGB(150, 140, 140)
local Sidebar = New("Frame", Menu, {
    Position = UDim2.fromOffset(6, 45), Size = UDim2.new(0, 165, 1, -51),
    BackgroundTransparency = 1, BorderSizePixel = 0
})
local SearchFrame = New("Frame", Sidebar, {
    Size = UDim2.new(1, 0, 0, 33), BackgroundColor3 = Color3.fromRGB(37, 32, 33),
    BorderSizePixel = 0
})
Corner(SearchFrame, 17)
do
    local _, Path, Circle = Icon(SearchFrame, 17, UDim2.fromOffset(19, 16), Orange, 1.4)
    Circle(11, 11, 7.5)
    Path({{16.5, 16.5}, {21, 21}})
end
local SearchInput = New("TextBox", SearchFrame, {
    Position = UDim2.fromOffset(35, 0), Size = UDim2.new(1, -40, 1, 0),
    BackgroundTransparency = 1, PlaceholderText = "Search",
    PlaceholderColor3 = Color3.fromRGB(115, 108, 110), Text = "",
    TextColor3 = Color3.new(1, 1, 1), TextSize = 12, Font = Enum.Font.GothamMedium,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left
})
New("TextLabel", Sidebar, {
    Position = UDim2.fromOffset(10, 48), Size = UDim2.fromOffset(110, 16),
    BackgroundTransparency = 1, Text = "FrutyHub",
    TextColor3 = Color3.fromRGB(90, 80, 82), TextSize = 11,
    Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left
})
local Arrow = New("TextButton", Sidebar, {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(153, 56),
    Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Text = ""
})
local ArrowIcon, ArrowPath = Icon(Arrow, 14, UDim2.fromScale(0.5, 0.5), Orange, 1.4)
ArrowPath({{5, 15}, {12, 8}, {19, 15}})

-- CanvasGroup обрезает и плавно растворяет вкладки вместе с иконками
local TabHolder = New("CanvasGroup", Sidebar, {
    Position = UDim2.fromOffset(0, 73), Size = UDim2.new(1, 0, 0, 246),
    BackgroundTransparency = 1, BorderSizePixel = 0
})
local function MakeNavButton(text, y)
    local b = New("TextButton", TabHolder, {
        Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Color3.fromRGB(30, 20, 18), BackgroundTransparency = 1,
        BorderSizePixel = 0, Text = "", AutoButtonColor = false
    })
    Corner(b, 15)
    local label = New("TextLabel", b, {
        Position = UDim2.fromOffset(31, 0), Size = UDim2.new(1, -36, 1, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = Gray,
        TextSize = 11, Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    local _, Path, Circle = Icon(b, 14, UDim2.fromOffset(16, 15), Orange, 1.3)
    return b, label, Path, Circle
end
local NotifyTab, NotifyText, BellPath = MakeNavButton("Notify", 108)
BellPath({{4, 17}, {6, 14}, {6, 9}, {8, 5}, {12, 3}, {16, 5}, {18, 9}, {18, 14}, {20, 17}}, true)
BellPath({{10, 21}, {14, 21}})
local ButtonsTab, ButtonsText, TapPath, TapCircle = MakeNavButton("Buttons", 144)
TapPath({{3, 6}, {6, 3}, {18, 3}, {21, 6}, {21, 18}, {18, 21}, {6, 21}, {3, 18}}, true)
TapCircle(12, 12, 4)
local SettingsTab, SettingsText, GearPath, GearCircle = MakeNavButton("Settings", 180)
GearCircle(12, 12, 3.5)
GearPath({{10, 2}, {14, 2}, {15, 5}, {17, 6}, {20, 5}, {22, 9}, {20, 11}, {20, 13}, {22, 15}, {20, 19}, {17, 18}, {15, 19}, {14, 22}, {10, 22}, {9, 19}, {7, 18}, {4, 19}, {2, 15}, {4, 13}, {4, 11}, {2, 9}, {4, 5}, {7, 6}, {9, 5}}, true)
local Main, MainText, MainPath = MakeNavButton("Main", 0)
MainPath({{13, 2}, {4, 14}, {12, 14}, {11, 22}, {20, 10}, {12, 10}}, true)
local ESPButton, ESPText, EyePath, EyeCircle = MakeNavButton("Visuals", 36)
EyePath({{2, 12}, {5, 7.5}, {9, 5.5}, {15, 5.5}, {19, 7.5}, {22, 12}, {19, 16.5}, {15, 18.5}, {9, 18.5}, {5, 16.5}}, true)
EyeCircle(12, 12, 3)
local PlayerButton, PlayerText, UserPath, UserCircle = MakeNavButton("Player", 72)
UserPath({{4, 21}, {5, 17}, {8, 15}, {16, 15}, {19, 17}, {20, 21}})
UserCircle(12, 7, 4)
local AnimTab, AnimText, RunPath, RunCircle = MakeNavButton("Animations", 216)
RunCircle(14, 4, 2.5)
RunPath({{6, 11}, {10, 8}, {13, 9}, {15, 13}, {19, 14}})
RunPath({{13, 9}, {10, 15}, {14, 18}, {13, 22}})
RunPath({{10, 15}, {7, 19}, {3, 19}})

-- Content pages
local Content = New("Frame", Menu, {
    Name = "MainContent", Position = UDim2.fromOffset(177, 45),
    Size = UDim2.new(1, -183, 1, -51),
    BackgroundColor3 = Color3.fromRGB(22, 16, 16), BorderSizePixel = 0
})
Corner(Content, 9)
local function MakePage(name, visible)
    return New("Frame", Content, {
        Name = name, Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, Visible = visible
    })
end
local MainPage = New("ScrollingFrame", Content, {
    Name = "MainPage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Orange,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
})
local PlayerPage = MakePage("PlayerPage", false)
local NotifyPage = MakePage("NotifyPage", false)
local ButtonsPage = New("ScrollingFrame", Content, {
    Name = "ButtonsPage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    Visible = false, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Orange,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
})
local SettingsPage = MakePage("SettingsPage", false)
local CustomPage = New("ScrollingFrame", Content, {
    Name = "CustomPage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    Visible = false, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Orange,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
})

local AnimPage = New("ScrollingFrame", Content, {
    Name = "AnimPage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    Visible = false, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Orange,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
})

local function PageTitle(parent, text)
    New("TextLabel", parent, {
        Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 25),
        BackgroundTransparency = 1, Text = text, TextColor3 = Orange,
        TextSize = 15, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    })
end
PageTitle(MainPage, "Main")
PageTitle(PlayerPage, "Player List")
PageTitle(NotifyPage, "Notifications")
PageTitle(ButtonsPage, "Buttons")
PageTitle(SettingsPage, "Settings")

local function SelectPage(page)
    MainPage.Visible = page == "Main"
    PlayerPage.Visible = page == "Player"
    NotifyPage.Visible = page == "Notify"
    ButtonsPage.Visible = page == "Buttons"
    CustomPage.Visible = page == "ESP"
    SettingsPage.Visible = page == "Settings"
    AnimPage.Visible = page == "Anim"
    for name, item in pairs({Main = {Main, MainText}, ESP = {ESPButton, ESPText}, Player = {PlayerButton, PlayerText}, Notify = {NotifyTab, NotifyText}, Buttons = {ButtonsTab, ButtonsText}, Settings = {SettingsTab, SettingsText}, Anim = {AnimTab, AnimText}}) do
        item[1].BackgroundTransparency = page == name and 0 or 1
        item[2].TextColor3 = page == name and Color3.new(1, 1, 1) or Gray
    end
end
Main.Activated:Connect(function() SelectPage("Main") end)
PlayerButton.Activated:Connect(function() SelectPage("Player") end)
NotifyTab.Activated:Connect(function() SelectPage("Notify") end)
AnimTab.Activated:Connect(function() SelectPage("Anim") end)
SelectPage("Main")

-- iOS-style toggle helper
local function CreateIPhoneToggle(parent, text, y, callback, default)
    local Row = New("Frame", parent, {
        Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, 42),
        BackgroundColor3 = Color3.fromRGB(38, 29, 29),
        BackgroundTransparency = 0.1, BorderSizePixel = 0
    })
    Corner(Row, 21)
    New("TextLabel", Row, {
        Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -81, 1, 0), BackgroundTransparency = 1,
        Text = text, TextColor3 = Color3.fromRGB(240, 235, 235),
        TextSize = 12, Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    local Switch = New("TextButton", Row, {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(45, 25), BackgroundColor3 = Color3.fromRGB(75, 75, 80),
        BorderSizePixel = 0, Text = "", AutoButtonColor = false
    })
    Corner(Switch, 20)
    local Knob = New("Frame", Switch, {
        Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(19, 19),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0
    })
    Corner(Knob, 20)
    local enabled = default == true
    if enabled then
        Switch.BackgroundColor3 = (Store.switchColor or Color3.fromRGB(0, 122, 255))
        Knob.Position = UDim2.new(1, -22, 0, 3)
    end
    local function Flip()
        enabled = not enabled
        Tween(Switch, 0.2, {BackgroundColor3 = enabled and (Store.switchColor or Color3.fromRGB(0, 122, 255)) or Color3.fromRGB(75, 75, 80)})
        Tween(Knob, 0.2, {Position = enabled and UDim2.new(1, -22, 0, 3) or UDim2.fromOffset(3, 3)})
        callback(enabled)
    end
    Switch.Activated:Connect(Flip)
    if text ~= "Save Config" and text ~= "Auto Rejoin Load" then
        Store.add("toggle:" .. text, function() return enabled end,
            function(value) if (value == true) ~= enabled then Flip() end end)
    end
    return Row, function(value) if value ~= enabled then Flip() end end
end

ButtonsTab.Activated:Connect(function() SelectPage("Buttons") end)
ESPButton.Activated:Connect(function() SelectPage("ESP") end)
SettingsTab.Activated:Connect(function() SelectPage("Settings") end)
CreateIPhoneToggle(ButtonsPage, "Lock Buttons", 48, function(value)
    buttonsLocked = value
    for _, dot in ipairs(resizeDots) do dot.Visible = not value end
    Notify(value and T("Кнопки зафиксированы", "Buttons locked")
        or T("Кнопки разблокированы", "Buttons unlocked"))
end)

do -- настройки уведомлений
    CreateIPhoneToggle(NotifyPage, "Notifications", 48, function(value)
        notifyEnabled = value
        if value then
            ResetNotify()
            Open.Visible = false
            Notify(T("Уведомления включены", "Notifications enabled"))
        else
            ResetNotify()
            Open.Visible = false
            for _, child in ipairs(NotifyArea:GetChildren()) do
                if child:IsA("Frame") then child:Destroy() end
            end
        end
    end, true)

    CreateIPhoneToggle(NotifyPage, "Side Notifications", 96, function(value)
        ResetNotify()
        Open.Visible = false -- мы в меню, кнопка должна быть скрыта
        notifyStyle = value and "side" or "island"
        Notify(value and T("Сообщения справа включены", "Side notifications enabled")
            or T("Dynamic Island включён", "Dynamic Island enabled"))
    end)

    local row = New("Frame", NotifyPage, {
        Position = UDim2.fromOffset(12, 144), Size = UDim2.new(1, -24, 0, 42),
        BackgroundColor3 = Color3.fromRGB(38, 29, 29),
        BackgroundTransparency = 0.1, BorderSizePixel = 0
    })
    Corner(row, 21)
    New("TextLabel", row, {
        Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -190, 1, 0),
        BackgroundTransparency = 1, Text = "Language",
        TextColor3 = Color3.fromRGB(240, 235, 235), TextSize = 12,
        Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
    })
    local buttons = {}
    local function Paint()
        for code, button in pairs(buttons) do
            Tween(button, 0.2, {BackgroundColor3 = code == language
                and Orange or Color3.fromRGB(75, 75, 80)})
        end
    end
    local function LanguageButton(code, text, x)
        local button = New("TextButton", row, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0),
            Size = UDim2.fromOffset(74, 27), BorderSizePixel = 0, Text = text,
            BackgroundColor3 = Color3.fromRGB(75, 75, 80),
            TextColor3 = Color3.new(1, 1, 1), TextSize = 11,
            Font = Enum.Font.GothamBold, AutoButtonColor = false
        })
        Corner(button, 14)
        buttons[code] = button
        button.Activated:Connect(function()
            language = code
            Paint()
            Notify(T("Язык уведомлений: русский", "Notification language: English"))
        end)
    end
    LanguageButton("en", "English", -88)
    LanguageButton("ru", "Русский", -8)
    Paint()
    Store.add("notifyLanguage", function() return language end, function(code)
        if buttons[code] then language = code Paint() end
    end)
end

-- Anti Fling card (local collision-property protection)
local AntiFlingEnabled = false
local OriginalCollision = {}
local AntiFlingCard = New("Frame", MainPage, {
    Position = UDim2.fromOffset(12, 42), Size = UDim2.new(1, -24, 0, 46),
    BackgroundColor3 = Color3.fromRGB(38, 29, 29),
    BackgroundTransparency = 0.1, BorderSizePixel = 0
})
Corner(AntiFlingCard, 23)
New("TextLabel", AntiFlingCard, {
    Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -81, 1, 0),
    BackgroundTransparency = 1, Text = "Anti Fling", TextColor3 = Orange,
    TextSize = 14, Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
})
local AntiSwitch = New("TextButton", AntiFlingCard, {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
    Size = UDim2.fromOffset(45, 25), BackgroundColor3 = Color3.fromRGB(75, 75, 80),
    BorderSizePixel = 0, Text = "", AutoButtonColor = false
})
Corner(AntiSwitch, 20)
local AntiKnob = New("Frame", AntiSwitch, {
    Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(19, 19),
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0
})
Corner(AntiKnob, 20)

local function RestoreCollision()
    for part, oldCollision in pairs(OriginalCollision) do
        if part and part.Parent then part.CanCollide = oldCollision end
    end
    table.clear(OriginalCollision)
end
local function SetAntiFling(value)
    AntiFlingEnabled = value
    Tween(AntiSwitch, 0.2, {BackgroundColor3 = value and (Store.switchColor or Color3.fromRGB(0, 122, 255)) or Color3.fromRGB(75, 75, 80)})
    Tween(AntiKnob, 0.2, {Position = value and UDim2.new(1, -22, 0, 3) or UDim2.fromOffset(3, 3)})
    if not value then RestoreCollision() end
    Notify(value and T("Anti Fling включён", "Anti Fling enabled")
        or T("Anti Fling выключен", "Anti Fling disabled"))
end
AntiSwitch.Activated:Connect(function() SetAntiFling(not AntiFlingEnabled) end)
Store.add("toggle:Anti Fling", function() return AntiFlingEnabled end,
    function(value) if (value == true) ~= AntiFlingEnabled then SetAntiFling(value == true) end end)

do
    local parts, scanned = {}, 0
    RunService.Stepped:Connect(function()
        if not AntiFlingEnabled then scanned = 0 return end
        if os.clock() - scanned > 0.5 then -- перебор всех игроков каждый кадр сильно бил по FPS
            scanned, parts = os.clock(), {}
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    for _, part in ipairs(player.Character:GetDescendants()) do
                        if part:IsA("BasePart")
                        and not part:FindFirstAncestorOfClass("Accessory")
                        and not part:FindFirstAncestorOfClass("Tool") then
                            if OriginalCollision[part] == nil then OriginalCollision[part] = part.CanCollide end
                            table.insert(parts, part)
                        end
                    end
                end
            end
        end
        for _, part in ipairs(parts) do
            if part.CanCollide then part.CanCollide = false end
        end
    end)
end
Players.PlayerRemoving:Connect(function(player)
    if player.Character then
        for part, oldCollision in pairs(OriginalCollision) do
            if part:IsDescendantOf(player.Character) then
                if part.Parent then part.CanCollide = oldCollision end
                OriginalCollision[part] = nil
            end
        end
    end
end)

-- PLAYER PAGE: live list
local PlayerList = New("ScrollingFrame", PlayerPage, {
    Position = UDim2.fromOffset(10, 40), Size = UDim2.new(1, -20, 1, -48),
    BackgroundColor3 = Color3.fromRGB(25, 19, 19), BorderSizePixel = 0,
    ScrollBarThickness = 3, ScrollBarImageColor3 = Orange,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y
})
Corner(PlayerList, 20)
New("UIPadding", PlayerList, {
    PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7),
    PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)
})
New("UIListLayout", PlayerList, {
    Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.Name
})

local teleporting = false
local function VisitPlayer(player)
    if teleporting or player == LocalPlayer then return end
    local character = LocalPlayer.Character
    local targetRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not character or not character:FindFirstChild("HumanoidRootPart") or not targetRoot then return end

    teleporting = true
    Notify(T("Телепорт к ", "Teleporting to ") .. player.Name)
    local origin = character:GetPivot()
    character:PivotTo(targetRoot.CFrame * CFrame.new(0, 0, 3)) -- чуть позади игрока
    task.wait(1)
    local root = character:FindFirstChild("HumanoidRootPart")
    if character.Parent and root then
        character:PivotTo(origin)
        root.AssemblyLinearVelocity = Vector3.zero
    end
    teleporting = false
end

local function RefreshPlayerList()
    for _, child in ipairs(PlayerList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    local currentPlayers = Players:GetPlayers()
    table.sort(currentPlayers, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)
    for _, player in ipairs(currentPlayers) do
        local Row = New("Frame", PlayerList, {
            Name = "Player_" .. player.UserId,
            Size = UDim2.new(1, -4, 0, 38),
            BackgroundColor3 = Color3.fromRGB(42, 31, 31), BorderSizePixel = 0
        })
        Corner(Row, 19)
        New("TextLabel", Row, {
            Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -92, 1, 0),
            BackgroundTransparency = 1, Text = player.Name,
            TextColor3 = Color3.new(1, 1, 1), TextSize = 11,
            Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
        })
        local SelectButton = New("TextButton", Row, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0),
            Size = UDim2.fromOffset(65, 27), BackgroundColor3 = Orange,
            BorderSizePixel = 0, Text = "Select", TextColor3 = Color3.new(1, 1, 1),
            TextSize = 10, Font = Enum.Font.GothamBold, AutoButtonColor = false
        })
        Corner(SelectButton, 14)
        SelectButton.Activated:Connect(function() VisitPlayer(player) end)
    end
end
RefreshPlayerList()
Players.PlayerAdded:Connect(RefreshPlayerList)
Players.PlayerRemoving:Connect(RefreshPlayerList)

-- Sidebar collapse + search
local collapsed = false
local function UpdateTabs()
    local query = string.lower(SearchInput.Text)
    local y = 0
    for _, item in ipairs({{Main, "main"}, {ESPButton, "visuals"}, {PlayerButton, "player"}, {NotifyTab, "notify"}, {ButtonsTab, "buttons"}, {SettingsTab, "settings"}, {AnimTab, "animations"}}) do
        local show = string.find(item[2], query, 1, true) ~= nil
            or string.find(item[1]:FindFirstChildOfClass("TextLabel").Text, SearchInput.Text, 1, true) ~= nil
        item[1].Visible = show
        if show then
            item[1].Position = UDim2.fromOffset(0, y)
            y += 36
        end
    end
    Tween(TabHolder, 0.3, {
        Size = UDim2.new(1, 0, 0, collapsed and 0 or math.max(y - 6, 0)),
        GroupTransparency = collapsed and 1 or 0
    })
end
Arrow.Activated:Connect(function()
    collapsed = not collapsed
    Tween(ArrowIcon, 0.3, {Rotation = collapsed and 180 or 0})
    UpdateTabs()
end)
SearchInput:GetPropertyChangedSignal("Text"):Connect(UpdateTabs)

-- Open/close menu
local menuOpen, animating = false, false
-- меню вылетает из кнопки открытия и убирается обратно в неё
local function ButtonCenter()
    local p = Open.Position
    return UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset + 22)
end
local function ShowMenu()
    if animating then return end
    animating, menuOpen = true, true
    ResetNotify()
    Open.Visible = false
    Menu.Position = ButtonCenter()
    Scale.Scale = 0.05
    Menu.Visible = true
    Tween(Menu, 0.4, {Position = UDim2.fromScale(0.5, 0.5)})
    Tween(Scale, 0.4, {Scale = FitScale()}, Enum.EasingStyle.Back).Completed:Wait()
    animating = false
end
local function HideMenu()
    if animating or not menuOpen then return end
    animating, menuOpen = true, false
    SearchInput:ReleaseFocus()
    Tween(Menu, 0.3, {Position = ButtonCenter()}, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    Tween(Scale, 0.3, {Scale = 0.05}, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
    Menu.Visible = false
    Open.Visible = true
    animating = false
end
Open.Activated:Connect(function()
    if menuOpen then HideMenu() else ShowMenu() end
end)
Minimize.Activated:Connect(HideMenu)

-- Fullscreen
local fullscreen = false
Fullscreen.Activated:Connect(function()
    fullscreen = not fullscreen
    local view, k = workspace.CurrentCamera.ViewportSize, FitScale()
    Menu.Position = UDim2.fromScale(0.5, 0.5)
    Tween(Menu, 0.2, {Size = fullscreen
        and UDim2.fromOffset(view.X * 0.97 / k, view.Y * 0.94 / k)
        or UDim2.fromOffset(598, 470)})
end)

-- Close confirmation (затемняет только само меню)
local Dim = New("TextButton", Menu, {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", Visible = false,
    AutoButtonColor = false, ZIndex = 19
})
Corner(Dim, 18)
-- TextButton, чтобы нажатие по самому окну не попадало на затемнение
local Confirm = New("TextButton", Menu, {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(272, 128), BackgroundColor3 = Color3.fromRGB(62, 32, 10),
    BorderSizePixel = 0, Text = "", Visible = false,
    AutoButtonColor = false, ZIndex = 20
})
Corner(Confirm, 26)
local ConfirmScale = New("UIScale", Confirm, {Scale = 1})
New("TextLabel", Confirm, {
    Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 20),
    BackgroundTransparency = 1, Text = "Close Window",
    TextColor3 = Color3.new(1, 1, 1), TextSize = 15,
    Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left
})
New("TextLabel", Confirm, {
    Position = UDim2.fromOffset(16, 42), Size = UDim2.new(1, -32, 0, 34),
    BackgroundTransparency = 1,
    Text = "Do you want to close this window? You will not be able to open it again.",
    TextColor3 = Color3.fromRGB(190, 165, 145), TextSize = 12, TextWrapped = true,
    Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top
})
local function ConfirmButton(text, x, color)
    local b = New("TextButton", Confirm, {
        Position = UDim2.fromOffset(x, 88), Size = UDim2.fromOffset(123, 30),
        BackgroundColor3 = color, BorderSizePixel = 0, Text = text,
        TextColor3 = Color3.new(1, 1, 1), TextSize = 12,
        Font = Enum.Font.GothamBold, AutoButtonColor = false
    })
    Corner(b, 15)
    return b
end
local No = ConfirmButton("Cancel", 10, Color3.fromRGB(82, 48, 24))
local Yes = ConfirmButton("Close Window", 139, Color3.fromRGB(176, 90, 18))
local warningBusy = false
local function ShowWarning()
    if warningBusy then return end
    warningBusy = true
    SearchInput:ReleaseFocus()
    Dim.Visible, Confirm.Visible = true, true
    ConfirmScale.Scale = 0.85
    Tween(Dim, 0.2, {BackgroundTransparency = 0.4})
    Tween(ConfirmScale, 0.2, {Scale = 1}).Completed:Wait()
    warningBusy = false
end
local function HideWarning()
    if warningBusy then return end
    warningBusy = true
    Tween(Dim, 0.15, {BackgroundTransparency = 1})
    Tween(ConfirmScale, 0.15, {Scale = 0.85}).Completed:Wait()
    Confirm.Visible, Dim.Visible = false, false
    warningBusy = false
end
Close.Activated:Connect(ShowWarning)
No.Activated:Connect(HideWarning)
Dim.Activated:Connect(HideWarning)
Yes.Activated:Connect(function()
    RestoreCollision()
    Gui:Destroy()
end)

-- BOMB LOADER
do
    local Debris = game:GetService("Debris")
    local Config = {Loaded = false, Cooldown = 3, Amount = 1, JumpPower = 50,
        On = {}, Owned = {}, Asked = {}, Fuse = {gold = 3, fake = 20}, Wait = {}, ReadyAt = {}}
    local TOOL_PREFIX = "FuseBomb_"
    local MESH_ID = "rbxassetid://104516854"
    local TEXTURE_ID = "rbxassetid://111999858263148"
    local ICON_ID = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=70754337097792"
    local BOMB_SCALE = 1.5
    local GOLD_GRIP = CFrame.new(-0.60, 0.05, -0.46) * CFrame.Angles(0.5, math.rad(200), 0)

    local function BuildGoldBomb()
        local part = New("Part", nil, {
            Name = "Handle", Size = Vector3.new(1.6, 0.7, 1.3) * BOMB_SCALE,
            Color = Color3.new(1, 1, 1), Material = Enum.Material.SmoothPlastic,
            CanCollide = true, Anchored = false
        })
        New("SpecialMesh", part, {
            MeshType = Enum.MeshType.FileMesh, MeshId = MESH_ID, TextureId = TEXTURE_ID,
            Scale = Vector3.new(BOMB_SCALE, BOMB_SCALE, BOMB_SCALE)
        })
        return part
    end

    local function AddWarningImage(bomb)
        local billboard = New("BillboardGui", bomb, {
            Name = "BombWarning", Adornee = bomb, Size = UDim2.fromOffset(55, 55),
            StudsOffset = Vector3.new(0, 0.25, 0), LightInfluence = 0, MaxDistance = math.huge
        })
        New("ImageLabel", billboard, {
            BackgroundTransparency = 1, Size = UDim2.fromOffset(55, 55),
            Image = "rbxassetid://104564194", ScaleType = Enum.ScaleType.Fit
        })
        task.spawn(function()
            local started = os.clock()
            while bomb.Parent do
                billboard.Enabled = not billboard.Enabled
                task.wait(os.clock() - started >= 1.5 and 0.1 or 0.3)
            end
        end)
    end

    local function MakeConfetti(position)
        local part = New("Part", workspace, {
            Name = "ConfettiBurst", Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1,
            Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false,
            Position = position
        })
        local colors = {
            Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 220, 60), Color3.fromRGB(80, 255, 120),
            Color3.fromRGB(80, 180, 255), Color3.fromRGB(220, 80, 255), Color3.new(1, 1, 1)
        }
        local points = {}
        for i, color in ipairs(colors) do
            points[i] = ColorSequenceKeypoint.new((i - 1) / 5, color)
        end
        local emitter = New("ParticleEmitter", part, {
            Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 0,
            Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(16, 28), Drag = 1,
            Acceleration = Vector3.new(0, -10, 0), SpreadAngle = Vector2.new(180, 180),
            Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-500, 500),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.26), NumberSequenceKeypoint.new(0.35, 0.22),
                NumberSequenceKeypoint.new(0.75, 0.14), NumberSequenceKeypoint.new(1, 0.02)
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.75, 0),
                NumberSequenceKeypoint.new(1, 1)
            }),
            Color = ColorSequence.new(points)
        })
        emitter:Emit(350)
        Debris:AddItem(part, 5)
    end

    local function FindBombs()
        local found = {}
        for _, container in ipairs({LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}) do
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and item.Name:match("^" .. TOOL_PREFIX) then
                    table.insert(found, item)
                end
            end
        end
        return found
    end

    local function ClearBombs()
        for _, tool in ipairs(FindBombs()) do tool:Destroy() end
    end

    -- у инструмента нет Activated, поэтому нажатия по экрану ничего не делают
    local function GiveBombs()
        ClearBombs()
        if not Config.On.visual then return end
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if not backpack then return end
        for i = 1, Config.Amount do
            local tool = New("Tool", nil, {
                Name = TOOL_PREFIX .. i, RequiresHandle = true, CanBeDropped = false,
                TextureId = ICON_ID, Grip = GOLD_GRIP
            })
            BuildGoldBomb().Parent = tool
            tool:SetAttribute("Ready", true)
            tool.Parent = backpack
        end
    end

    -- твоя настоящая бомба из инвентаря: "gold" или "fake"
    local function FindOwnBomb(mode)
        for _, container in ipairs({LocalPlayer.Character, LocalPlayer:FindFirstChildOfClass("Backpack")}) do
            for _, item in ipairs(container:GetChildren()) do
                local name = string.lower(item.Name):gsub("[%s_]", "")
                if item:IsA("Tool") and name:find("bomb") then
                    local gold = name:find("gold") ~= nil
                    if (mode == "gold" and gold)
                    or (mode == "fake" and (name == "fakebomb" or name == "prankbomb")) then
                        return item
                    end
                end
            end
        end
    end

    -- твои игрушки: запоминаем только то, что игра сама тебе уже выдала
    local function Remember(mode)
        local own = FindOwnBomb(mode)
        if own then Config.Owned[mode] = own.Name end
        return own
    end

    -- берём свою бомбу так же, как из меню игры (Emotes)
    local function TakeToy(mode)
        if Remember(mode) then return true end
        local label = mode == "gold" and "Gold Bomb" or "Fake Bomb"
        local name = Config.Owned[mode]
        if not name then
            Notify(T("Один раз возьми " .. label .. " через Emotes, я запомню",
                "Take " .. label .. " from Emotes once, I will remember"), true)
            return false
        end
        local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        local extras = remotes and remotes:FindFirstChild("Extras")
        local request = extras and extras:FindFirstChild("ReplicateToy")
        if not request or not request:IsA("RemoteFunction") then
            Notify(T("Не нашёл выдачу игрушек, возьми через Emotes", "Toy request not found, use Emotes"), true)
            return false
        end
        if os.clock() - (Config.Asked[mode] or -10) > 1.5 then
            Config.Asked[mode] = os.clock()
            task.spawn(function()
                pcall(function() request:InvokeServer(name) end)
            end)
        end
        local started = os.clock()
        repeat task.wait(0.1) until Remember(mode) or os.clock() - started > 1.5
        return FindOwnBomb(mode) ~= nil
    end

    -- перезарядка: берём из самой бомбы, если она там записана, иначе по памяти
    local function RealCooldown(tool, mode)
        for _, object in ipairs({tool, table.unpack(tool:GetDescendants())}) do
            for name, value in pairs(object:GetAttributes()) do
                local key = string.lower(name)
                if type(value) == "number" and value > 0
                and (key:find("cooldown") or key:find("reload")) then
                    return value
                end
            end
            local key = string.lower(object.Name)
            if (object:IsA("NumberValue") or object:IsA("IntValue")) and object.Value > 0
            and (key:find("cooldown") or key:find("reload")) then
                return object.Value
            end
        end
        return Config.Fuse[mode]
    end

    -- кнопки на экране: у каждого вида бомбы своя
    local jumping = false

    local function Press(mode)
        if jumping or not Config.On[mode] then return end

        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then return end

        if mode ~= "visual" then -- настоящая бомба: достаём и кидаем так же, как нашу
            local own = Remember(mode)
            if not own then
                jumping = true
                TakeToy(mode)
                jumping = false
                return
            end
            if (Config.ReadyAt[mode] or 0) > os.clock() then
                Notify(T("Бомба перезаряжается", "Bomb is reloading"), true)
                return
            end
            jumping = true
            if own.Parent ~= character then -- уже в руке: кидаем без задержки
                humanoid:EquipTool(own)
                task.wait(0.1)
            end
            if own.Parent ~= character then jumping = false return end -- убрали: без прыжка

            -- сначала бросок, потом прыжок: можно сразу убирать бомбу (трикшоты)
            local legs = humanoid.RigType == Enum.HumanoidRigType.R6 and 2 or humanoid.HipHeight
            local feet = root.Position - Vector3.new(0, root.Size.Y / 2 + legs, 0)
            local remote = own:FindFirstChild("Remote")
                or own:FindFirstChildWhichIsA("RemoteEvent", true)
            if remote and remote:IsA("RemoteEvent") then
                remote:FireServer(CFrame.new(feet), 50)
            else
                own:Activate()
                Notify(T("У бомбы нет пульта броска", "Bomb has no throw remote"), true)
            end
            local wait = RealCooldown(own, mode)
            Config.Wait[mode] = wait
            Config.ReadyAt[mode] = os.clock() + wait

            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            RunService.Heartbeat:Wait() -- та же высота прыжка, что и с нашей
            local v = root.AssemblyLinearVelocity
            if Config.JumpPower > 0 then root.AssemblyLinearVelocity = Vector3.new(v.X, Config.JumpPower, v.Z) end
            jumping = false
            return
        end

        local tool
        for _, item in ipairs(FindBombs()) do
            if item:GetAttribute("Ready") then tool = item break end
        end
        if not tool then
            Notify(T("Бомба перезаряжается", "Bomb is reloading"), true)
            return
        end

        jumping = true
        tool:SetAttribute("Ready", false)
        humanoid:EquipTool(tool)
        task.wait(0.1)

        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        RunService.Heartbeat:Wait() -- иначе обычный прыжок перебивает высоту 65
        local v = root.AssemblyLinearVelocity
        if Config.JumpPower > 0 then root.AssemblyLinearVelocity = Vector3.new(v.X, Config.JumpPower, v.Z) end

        local bomb = BuildGoldBomb()
        bomb.Name = "DroppedFuseBomb"
        bomb.CFrame = root.CFrame * CFrame.new(0, -2.5, -1)
        bomb.Parent = workspace
        AddWarningImage(bomb)
        local push = New("BodyVelocity", bomb, {
            MaxForce = Vector3.new(1e5, 1e5, 1e5),
            Velocity = root.CFrame.LookVector * 25 + Vector3.new(0, 10, 0)
        })
        Debris:AddItem(push, 0.1)

        local handle = tool:FindFirstChild("Handle")
        if handle then handle.Transparency = 1 end

        local fuse = Config.Cooldown
        tool:SetAttribute("Fuse", fuse)
        tool:SetAttribute("ReadyAt", os.clock() + fuse)
        task.delay(fuse, function()
            if bomb.Parent then
                local position = bomb.Position
                bomb:Destroy()
                MakeConfetti(position)
            end
            if handle then handle.Transparency = 0 end
            tool:SetAttribute("Ready", true)
        end)

        jumping = false -- бомба остаётся в руке, паузу задаёт только перезарядка
    end

    local bombButtons = {}
    local function MakeButton(mode, label, y, saveKey)
        local Button = New("TextButton", Gui, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -195, 1, y),
            Size = UDim2.fromOffset(70, 70), BackgroundColor3 = Color3.fromRGB(20, 14, 14),
            BackgroundTransparency = 0.15, BorderSizePixel = 0, Text = label,
            TextColor3 = Color3.new(1, 1, 1), TextSize = 14, Font = Enum.Font.GothamBold,
            AutoButtonColor = false, Visible = false, ZIndex = 0
        })
        Corner(Button, 18)
        New("UIStroke", Button, {Color = Orange, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        if saveKey then Button:SetAttribute("SaveKey", saveKey) end

        local pressedAt = Button.Position
        Button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                pressedAt = Button.Position
            end
        end)
        Drag(Button, Button, true)
        MakeResizable(Button)
        Button.Activated:Connect(function()
            -- если кнопку перетаскивали, прыжок не нужен
            if math.abs(Button.Position.X.Offset - pressedAt.X.Offset) > 8
            or math.abs(Button.Position.Y.Offset - pressedAt.Y.Offset) > 8 then return end
            Press(mode)
        end)
        bombButtons[mode] = Button
    end
    MakeButton("visual", "BOMB\nJUMP", -65)
    MakeButton("gold", "GOLD\nJUMP", -145, "bombGold")
    MakeButton("fake", "FAKE\nJUMP", -225, "bombFake")

    -- свободный режим: тап по экрану, и бомба летит под ноги (без кнопок)
    local function Tap()
        if not (Config.On.free or Config.On.auto) or jumping then return end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return end

        -- только если ты сам взял бомбу в руку из инвентаря
        local held = character:FindFirstChildOfClass("Tool")
        if not held then return end
        for _, mode in ipairs({"gold", "fake"}) do
            if Config.On[mode] and held == FindOwnBomb(mode) then
                if (Config.ReadyAt[mode] or 0) <= os.clock() then Press(mode) end
                return
            end
        end
    end
    local tapConnection = UIS.TouchTapInWorld:Connect(function(_, onUi)
        if not onUi then Tap() end
    end)
    Gui.Destroying:Connect(function() tapConnection:Disconnect() end)

    -- авто экипировка: выбранные бомбы сами лежат в инвентаре, в руку берёшь сам
    local giving, lastGive = false, -10
    local function AutoGive()
        if not Config.On.auto or giving or jumping or os.clock() - lastGive < 3 then return end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return end

        local missing = {}
        for _, mode in ipairs({"gold", "fake"}) do
            if Config.On[mode] and Config.Owned[mode] and not FindOwnBomb(mode) then
                table.insert(missing, mode)
            end
        end
        if #missing == 0 then return end

        giving, lastGive = true, os.clock()
        task.spawn(function()
            for _, mode in ipairs(missing) do -- по очереди: сначала одна, потом вторая
                pcall(TakeToy, mode)
                task.wait(0.4)
            end
            giving, lastGive = false, os.clock()
        end)
    end

    -- таймеры на кнопках, пока бомба не готова
    local labels = {
        visual = {"BOMB\nJUMP", "БОМБ\nДЖАМП"},
        gold = {"GOLD\nJUMP", "ГОЛД\nДЖАМП"},
        fake = {"FAKE\nJUMP", "ФЕЙК\nДЖАМП"}
    }
    local timerConnection
    timerConnection = RunService.Heartbeat:Connect(function()
        if not Gui.Parent then timerConnection:Disconnect() return end
        if os.clock() - (Config.Checked or 0) < 0.1 then return end
        Config.Checked = os.clock()
        AutoGive()
        for _, mode in ipairs({"gold", "fake"}) do
            local own = Remember(mode)
            if own then
                -- глушим бросок самой игры, иначе бомба летит в точку тапа
                local feetOnly = (Config.On.free or Config.On.auto) == true and Config.On[mode] == true
                if feetOnly then
                    if not own.ManualActivationOnly then
                        own.ManualActivationOnly = true
                        own:SetAttribute("FrutyManual", true)
                    end
                    for _, child in ipairs(own:GetDescendants()) do
                        if child:IsA("LocalScript") and not child.Disabled then
                            child.Disabled = true
                            child:SetAttribute("FrutyOff", true)
                        end
                    end
                else
                    if own:GetAttribute("FrutyManual") then
                        own.ManualActivationOnly = false
                        own:SetAttribute("FrutyManual", nil)
                    end
                    for _, child in ipairs(own:GetDescendants()) do
                        if child:GetAttribute("FrutyOff") then
                            child.Disabled = false
                            child:SetAttribute("FrutyOff", nil)
                        end
                    end
                end
            end
        end
        for mode, Button in pairs(bombButtons) do
            if Config.On[mode] then
                local nearest, fuse
                if mode == "visual" then
                    for _, tool in ipairs(FindBombs()) do
                        if tool:GetAttribute("Ready") then nearest = nil break end
                        local left = (tool:GetAttribute("ReadyAt") or 0) - os.clock()
                        if not nearest or left < nearest then
                            nearest, fuse = left, tool:GetAttribute("Fuse") or 0
                        end
                    end
                else
                    nearest, fuse = (Config.ReadyAt[mode] or 0) - os.clock(), Config.Wait[mode] or 0
                end
                if mode ~= "visual" and not FindOwnBomb(mode) then
                    Button.Text = mode == "gold" and "GIVE\nGOLD" or "GIVE\nFAKE"
                elseif not nearest or nearest <= 0 then
                    Button.Text = labels[mode][uiLang == "ru" and 2 or 1]
                else
                    -- целая перезарядка: 3, 2, 1; дробная (например 2.5): с десятичными
                    Button.Text = (uiLang == "ru" and "ОТКАТ\n" or "RELOAD\n") .. (fuse % 1 == 0 and tostring(math.ceil(nearest))
                        or string.format((fuse * 10) % 1 == 0 and "%.1f" or "%.2f", nearest))
                end
                Button.TextSize = buttonTextSize
            end
        end
    end)

    -- два овала с настройками под Bomb Loader
    local Holder = New("CanvasGroup", MainPage, {
        Position = UDim2.fromOffset(12, 144), Size = UDim2.new(1, -24, 0, 378),
        BackgroundTransparency = 1, BorderSizePixel = 0
    })
    local function InputRow(y, text, key, minimum, maximum, onChange)
        local oval = New("Frame", Holder, {
            Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 42),
            BackgroundColor3 = Color3.fromRGB(38, 29, 29),
            BackgroundTransparency = 0.1, BorderSizePixel = 0
        })
        Corner(oval, 21)
        New("TextLabel", oval, {
            Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -110, 1, 0),
            BackgroundTransparency = 1, Text = text,
            TextColor3 = Color3.fromRGB(240, 235, 235), TextSize = 12,
            Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
        })
        local box = New("TextBox", oval, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(72, 28), BackgroundColor3 = Color3.fromRGB(55, 42, 40),
            BorderSizePixel = 0, Text = tostring(Config[key]), TextColor3 = Color3.new(1, 1, 1),
            TextSize = 12, Font = Enum.Font.GothamBold, ClearTextOnFocus = false
        })
        Corner(box, 14)
        New("UIStroke", box, {Color = Orange, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        local function Commit()
            local value = tonumber((box.Text:gsub(",", "."))) -- принимаем и 0.25, и 0,25
            if value and value == value then -- отсекаем не числа
                if key == "Amount" then value = math.floor(value) end -- бомбы только целые
                local new = math.clamp(value, minimum, maximum)
                if new ~= Config[key] then
                    Config[key] = new
                    if onChange then onChange() end
                end
            end
            box.Text = tostring(Config[key])
        end
        box.FocusLost:Connect(Commit)
        Store.add("bomb:" .. key, function() return Config[key] end,
            function(value) box.Text = tostring(value) Commit() end)
        return oval
    end
    local CooldownOval = InputRow(240, "Visual cooldown (sec)", "Cooldown", 0, 60)
    local AmountOval = InputRow(288, "Visual bomb amount (1-10)", "Amount", 1, 10, function()
        if Config.Loaded then GiveBombs() end
    end)

    -- высота прыжка: 0 значит только толчок самой бомбы
    local PowerOval = InputRow(336, "Jump height (0-100)", "JumpPower", 0, 100)

    -- три независимых рычажка: каждый включает свою кнопку
    local modeRows = {}
    local names = {gold = "Gold Bomb", fake = "Fake Bomb", visual = "Visual Bomb", free = "Free Mode", auto = "Auto Equip"}
    local function SetOn(mode, value)
        Config.On[mode] = value
        Config.Loaded = Config.On.visual == true
        -- в свободном режиме кнопки золотой и обычной бомбы прячутся
        for name, button in pairs(bombButtons) do
            button.Visible = Config.On[name] == true and (name == "visual" or not Config.On.free)
        end
        for _, item in ipairs(modeRows) do
            if item.mode == mode then
                Tween(item.switch, 0.2, {BackgroundColor3 = value and (Store.switchColor or Color3.fromRGB(0, 122, 255))
                    or Color3.fromRGB(75, 75, 80)})
                Tween(item.knob, 0.2, {Position = value and UDim2.new(1, -22, 0, 3) or UDim2.fromOffset(3, 3)})
            end
        end
        if mode == "visual" then
            if value then GiveBombs() else ClearBombs() end
        elseif (mode == "gold" or mode == "fake") and value and not Store.loading then
            task.spawn(TakeToy, mode)
        elseif mode == "free" and value and not Store.loading then
            task.spawn(function()
                for _, name in ipairs({"gold", "fake"}) do
                    if Config.On[name] then TakeToy(name) end
                end
            end)
        end
        if mode == "auto" and value then
            for _, name in ipairs({"gold", "fake"}) do
                if Config.On[name] and not Config.Owned[name] and not Store.loading then
                    Notify(T("Один раз возьми " .. names[name] .. " через Emotes, я запомню",
                        "Take " .. names[name] .. " from Emotes once, I will remember"), true)
                end
            end
        end
        Notify(names[mode] .. (value and T(" включён", " enabled") or T(" выключен", " disabled")))
    end
    for index, data in ipairs({{"gold", "Gold Bomb"}, {"fake", "Fake Bomb"}, {"visual", "Visual Bomb"}, {"free", "Free Mode"}, {"auto", "Auto Equip"}}) do
        local oval = New("Frame", Holder, {
            Position = UDim2.fromOffset(0, (index - 1) * 48), Size = UDim2.new(1, 0, 0, 42),
            BackgroundColor3 = Color3.fromRGB(38, 29, 29),
            BackgroundTransparency = 0.1, BorderSizePixel = 0
        })
        Corner(oval, 21)
        New("TextLabel", oval, {
            Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -81, 1, 0),
            BackgroundTransparency = 1, Text = data[2],
            TextColor3 = Color3.fromRGB(240, 235, 235), TextSize = 12,
            Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
        })
        local switch = New("TextButton", oval, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(45, 25), BorderSizePixel = 0, Text = "", AutoButtonColor = false,
            BackgroundColor3 = Color3.fromRGB(75, 75, 80)
        })
        Corner(switch, 20)
        local knob = New("Frame", switch, {
            Position = UDim2.fromOffset(3, 3),
            Size = UDim2.fromOffset(19, 19), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0
        })
        Corner(knob, 20)
        switch.Activated:Connect(function() SetOn(data[1], not Config.On[data[1]]) end)
        if data[1] == "gold" or data[1] == "fake" then -- что куплено, отдельно для каждого аккаунта
            Store.add("owned:" .. tostring(LocalPlayer.UserId) .. ":" .. data[1],
                function() return Config.Owned[data[1]] end,
                function(value) if type(value) == "string" then Config.Owned[data[1]] = value end end)
        end
        Store.add("bomb:on:" .. data[1], function() return Config.On[data[1]] == true end,
            function(value) if (value == true) ~= (Config.On[data[1]] == true) then SetOn(data[1], value == true) end end)
        table.insert(modeRows, {mode = data[1], oval = oval, switch = switch, knob = knob})
    end
    local row = New("Frame", MainPage, {
        Position = UDim2.fromOffset(12, 98), Size = UDim2.new(1, -24, 0, 42),
        BackgroundColor3 = Color3.fromRGB(38, 29, 29), BackgroundTransparency = 0.1,
        BorderSizePixel = 0, ZIndex = 2
    })
    Corner(row, 21)
    New("TextLabel", row, {
        Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -81, 1, 0), BackgroundTransparency = 1,
        Text = "Bomb Loader", TextColor3 = Orange, TextSize = 14, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local ArrowButton = New("TextButton", row, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -30, 0.5, 0),
        Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Text = ""
    })
    local Chevron, ChevronPath = Icon(ArrowButton, 14, UDim2.fromScale(0.5, 0.5), Orange, 1.4)
    ChevronPath({{5, 15}, {12, 8}, {19, 15}})

    local hidden = false
    ArrowButton.Activated:Connect(function()
        hidden = not hidden
        Holder.Interactable = not hidden
        Tween(Chevron, 0.3, {Rotation = hidden and 180 or 0})
        -- овалы уезжают вверх, в Bomb Loader, и так же выезжают обратно
        for index, item in ipairs(modeRows) do
            Tween(item.oval, 0.3, {Position = UDim2.fromOffset(0, hidden and -48 or (index - 1) * 48)})
        end
        Tween(CooldownOval, 0.3, {Position = UDim2.fromOffset(0, hidden and -48 or 240)})
        Tween(AmountOval, 0.3, {Position = UDim2.fromOffset(0, hidden and -48 or 288)})
        Tween(PowerOval, 0.3, {Position = UDim2.fromOffset(0, hidden and -48 or 336)})
        Tween(Holder, 0.3, {Size = UDim2.new(1, -24, 0, hidden and 0 or 378)})
        Tween(Holder, 0.3, {GroupTransparency = hidden and 1 or 0})
        MainPage:SetAttribute("BombHidden", hidden)
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(1)
        jumping = false
        table.clear(Config.ReadyAt) -- после возрождения бомба снова готова
        if Config.Loaded and Gui.Parent then GiveBombs() end
        task.wait(1)
        for _, mode in ipairs({"gold", "fake"}) do
            if Gui.Parent and Config.On[mode] and Config.Owned[mode] then TakeToy(mode) end
        end
    end)
    Gui.Destroying:Connect(function()
        Config.Loaded = false
        table.clear(Config.On)
        ClearBombs()
    end)
end

-- FLICK + WALL HOP
do
    local busy = false
    local turnCamera = false -- true при шифт-локе или виде от первого лица

    local function CameraLocked(humanoid)
        local camera = workspace.CurrentCamera
        local firstPerson = (camera.CFrame.Position - camera.Focus.Position).Magnitude < 1
        local settings = UserSettings():GetService("UserGameSettings")
        return firstPerson
            or settings.RotationType == Enum.RotationType.CameraRelative
            or UIS.MouseBehavior == Enum.MouseBehavior.LockCenter
            or not humanoid.AutoRotate
    end

    -- плавный поворот персонажа, не моментальный
    local function Turn(root, degrees, duration, onStep)
        local elapsed, done = 0, 0
        while done < 1 and root.Parent do
            elapsed += RunService.Heartbeat:Wait()
            local alpha = math.min(elapsed / duration, 1)
            local rotation = CFrame.Angles(0, math.rad(degrees) * (alpha - done), 0)
            root.CFrame = root.CFrame * rotation
            if turnCamera then -- камера крутится вместе с персонажем
                local camera = workspace.CurrentCamera
                local focus = camera.Focus.Position
                camera.CFrame = CFrame.new(focus) * rotation * CFrame.new(-focus) * camera.CFrame
            end
            done = alpha
            if onStep then onStep(alpha) end
        end
    end

    local function Run(move, speed)
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if busy or not humanoid or not root or humanoid.Health <= 0 then return end
        busy = true
        turnCamera = CameraLocked(humanoid)
        local autoRotate = humanoid.AutoRotate
        humanoid.AutoRotate = false
        local ok, err = pcall(move, humanoid, root, speed)
        humanoid.AutoRotate = autoRotate
        busy = false
        if not ok then warn(err) end
    end

    local function Flick(_, root, speed)
        Turn(root, -180, 0.1 / speed) -- вправо
        task.wait(0.03 / speed)
        Turn(root, 180, 0.1 / speed) -- обратно
    end

    local hopDegrees, hopMethod = 90, "button" -- "button": по кнопке, "wall": двойной прыжок у стены

    local function WallHop(humanoid, root, speed)
        local jumped = false
        Turn(root, -hopDegrees, 0.1 / speed, function(alpha)
            -- прыжок в самом начале, примерно на 10 градусах поворота
            if not jumped and alpha >= math.min(10 / hopDegrees, 1) then
                jumped = true
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
        Turn(root, hopDegrees, 0.1 / speed)
    end

    -- есть ли стена вплотную: лучи во все стороны
    local function NearWall(character, root)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {character}
        params.RespectCanCollide = true
        for step = 0, 7 do
            local angle = math.rad(step * 45)
            local direction = Vector3.new(math.cos(angle) * 2.5, 0, math.sin(angle) * 2.5)
            if workspace:Raycast(root.Position, direction, params) then return true end
        end
        return false
    end

    local loaders = {}
    local function Relayout()
        local y = MainPage:GetAttribute("BombHidden") and 146 or 530
        for _, item in ipairs(loaders) do
            Tween(item.row, 0.3, {Position = UDim2.fromOffset(12, y)})
            Tween(item.holder, 0.3, {
                Position = UDim2.fromOffset(12, item.hidden and y or y + 46),
                Size = UDim2.new(1, -24, 0, item.hidden and 0 or item.height),
                GroupTransparency = item.hidden and 1 or 0
            })
            y += item.hidden and 48 or item.height + 52
        end
    end
    MainPage:GetAttributeChangedSignal("BombHidden"):Connect(Relayout)

    local function Loader(name, label, x, rowY, move)
        local speed = 1
        local button = New("TextButton", Gui, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, x, 1, -65),
            Size = UDim2.fromOffset(70, 70), BackgroundColor3 = Color3.fromRGB(20, 14, 14),
            BackgroundTransparency = 0.15, BorderSizePixel = 0, Text = label,
            TextColor3 = Color3.new(1, 1, 1), TextSize = 14, Font = Enum.Font.GothamBold,
            AutoButtonColor = false, Visible = false, ZIndex = 0
        })
        Corner(button, 18)
        New("UIStroke", button, {Color = Orange, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})

        local pressedAt = button.Position
        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                pressedAt = button.Position
            end
        end)
        Drag(button, button, true)
        MakeResizable(button)
        button.Activated:Connect(function()
            if math.abs(button.Position.X.Offset - pressedAt.X.Offset) > 8
            or math.abs(button.Position.Y.Offset - pressedAt.Y.Offset) > 8 then return end
            Run(move, speed)
        end)

        local isHop, enabled = move == WallHop, false
        local row = CreateIPhoneToggle(MainPage, name, rowY, function(value)
            enabled = value
            button.Visible = value and not (isHop and hopMethod == "wall")
            Notify(name .. (value and T(" включён", " enabled") or T(" выключен", " disabled")))
        end)
        row.Name, row.ZIndex = name, 2
        local title = row:FindFirstChildOfClass("TextLabel")
        title.TextColor3, title.TextSize = Orange, 14

        -- овал со скоростью: 1 обычная, 2 вдвое быстрее
        local holder = New("CanvasGroup", MainPage, {
            Position = UDim2.fromOffset(12, rowY + 46), Size = UDim2.new(1, -24, 0, 42),
            BackgroundTransparency = 1, BorderSizePixel = 0
        })
        local oval = New("Frame", holder, {
            Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = Color3.fromRGB(38, 29, 29),
            BackgroundTransparency = 0.1, BorderSizePixel = 0
        })
        Corner(oval, 21)
        New("TextLabel", oval, {
            Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -110, 1, 0),
            BackgroundTransparency = 1, Text = "Speed",
            TextColor3 = Color3.fromRGB(240, 235, 235), TextSize = 12,
            Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
        })
        local box = New("TextBox", oval, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(72, 28), BackgroundColor3 = Color3.fromRGB(55, 42, 40),
            BorderSizePixel = 0, Text = "1", TextColor3 = Color3.new(1, 1, 1),
            TextSize = 12, Font = Enum.Font.GothamBold, ClearTextOnFocus = false
        })
        Corner(box, 14)
        New("UIStroke", box, {Color = Orange, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        local function Commit()
            local value = tonumber((box.Text:gsub(",", ".")))
            if value and value == value then speed = math.clamp(value, 0.1, 10) end
            box.Text = tostring(speed)
        end
        box.FocusLost:Connect(Commit)
        Store.add("speed:" .. name, function() return speed end,
            function(value) box.Text = tostring(value) Commit() end)

        local item = {row = row, holder = holder, hidden = false, height = 42}

        if isHop then -- градус поворота и способ
            item.height = 138
            holder.Size = UDim2.new(1, -24, 0, 138)
            local function Oval(y, text)
                local frame = New("Frame", holder, {
                    Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 42),
                    BackgroundColor3 = Color3.fromRGB(38, 29, 29),
                    BackgroundTransparency = 0.1, BorderSizePixel = 0
                })
                Corner(frame, 21)
                New("TextLabel", frame, {
                    Position = UDim2.fromOffset(18, 0), Size = UDim2.fromOffset(80, 42),
                    BackgroundTransparency = 1, Text = text,
                    TextColor3 = Color3.fromRGB(240, 235, 235), TextSize = 12,
                    Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
                })
                return frame
            end

            local degreeBox = New("TextBox", Oval(48, "Degrees"), {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(72, 28), BackgroundColor3 = Color3.fromRGB(55, 42, 40),
                BorderSizePixel = 0, Text = "90", TextColor3 = Color3.new(1, 1, 1),
                TextSize = 12, Font = Enum.Font.GothamBold, ClearTextOnFocus = false
            })
            Corner(degreeBox, 14)
            New("UIStroke", degreeBox, {Color = Orange, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
            local function SetDegrees()
                local value = tonumber((degreeBox.Text:gsub(",", ".")))
                if value and value == value then hopDegrees = math.clamp(math.floor(value), 10, 180) end
                degreeBox.Text = tostring(hopDegrees)
            end
            degreeBox.FocusLost:Connect(SetDegrees)
            Store.add("wallhop:degrees", function() return hopDegrees end,
                function(value) degreeBox.Text = tostring(value) SetDegrees() end)

            local methodRow, choices = Oval(96, "Method"), {}
            local function Pick(value)
                hopMethod = value
                for key, choice in pairs(choices) do
                    Tween(choice, 0.2, {BackgroundColor3 = key == value and Orange or Color3.fromRGB(75, 75, 80)})
                end
                button.Visible = enabled and value == "button"
            end
            for index, data in ipairs({{"button", "Button"}, {"wall", "Wall Jump"}}) do
                local choice = New("TextButton", methodRow, {
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8 - (2 - index) * 88, 0.5, 0),
                    Size = UDim2.fromOffset(82, 28), BorderSizePixel = 0, Text = data[2],
                    BackgroundColor3 = data[1] == hopMethod and Orange or Color3.fromRGB(75, 75, 80),
                    TextColor3 = Color3.new(1, 1, 1), TextSize = 11, Font = Enum.Font.GothamBold,
                    AutoButtonColor = false
                })
                Corner(choice, 14)
                choices[data[1]] = choice
                choice.Activated:Connect(function() Pick(data[1]) end)
            end
            Store.add("wallhop:method", function() return hopMethod end,
                function(value) if choices[value] then Pick(value) end end)

            -- Wall Jump: первый прыжок обычный, повторный в воздухе у стены делает валл хоп
            local lastPress, lastHop = 0, 0
            local jumpConnection = UIS.JumpRequest:Connect(function()
                local now = os.clock()
                local fresh = now - lastPress > 0.15 -- удержание кнопки не считается
                lastPress = now
                if not fresh or not enabled or hopMethod ~= "wall" or now - lastHop < 0.25 then return end
                local character = LocalPlayer.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if not humanoid or not root then return end
                local state = humanoid:GetState()
                if state ~= Enum.HumanoidStateType.Freefall and state ~= Enum.HumanoidStateType.Jumping then return end
                if not NearWall(character, root) then return end
                lastHop = now
                Run(move, speed)
            end)
            Gui.Destroying:Connect(function() jumpConnection:Disconnect() end)
        end
        table.insert(loaders, item)

        local arrow = New("TextButton", row, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -76, 0.5, 0),
            Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Text = ""
        })
        local chevron, chevronPath = Icon(arrow, 14, UDim2.fromScale(0.5, 0.5), Orange, 1.4)
        chevronPath({{5, 15}, {12, 8}, {19, 15}})
        arrow.Activated:Connect(function()
            item.hidden = not item.hidden
            holder.Interactable = not item.hidden
            Tween(chevron, 0.3, {Rotation = item.hidden and 180 or 0})
            Relayout()
        end)
    end

    Loader("Flick", "FLICK", -275, 530, Flick)
    Loader("Wall Hop", "WALL\nHOP", -355, 624, WallHop)
end

-- ползунок: палец можно вести по всей полоске
local function Slider(page, parent, y, text, minimum, maximum, value, onChange)
    local row = New("Frame", parent, {
        Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, 42),
        BackgroundColor3 = Color3.fromRGB(38, 29, 29), BorderSizePixel = 0
    })
    Corner(row, 21)
    New("TextLabel", row, {
        Position = UDim2.fromOffset(18, 0), Size = UDim2.fromOffset(100, 42),
        BackgroundTransparency = 1, Text = text, TextColor3 = Color3.fromRGB(240, 235, 235),
        TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
    })
    local number = New("TextLabel", row, {
        Position = UDim2.new(1, -50, 0, 0), Size = UDim2.fromOffset(38, 42),
        BackgroundTransparency = 1, Text = tostring(value), TextColor3 = Color3.new(1, 1, 1),
        TextSize = 12, Font = Enum.Font.GothamBold
    })
    local hit = New("TextButton", row, {
        Position = UDim2.fromOffset(128, 6), Size = UDim2.new(1, -190, 0, 30),
        BackgroundTransparency = 1, Text = ""
    })
    local bar = New("Frame", hit, {
        Position = UDim2.new(0, 0, 0.5, -3), Size = UDim2.new(1, 0, 0, 6),
        BackgroundColor3 = Color3.fromRGB(75, 75, 80), BorderSizePixel = 0
    })
    Corner(bar, 3)
    local fill = New("Frame", bar, {BackgroundColor3 = Orange, BorderSizePixel = 0})
    Corner(fill, 3)
    local knob = New("Frame", bar, {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0
    })
    Corner(knob, 9)

    local function Set(new)
        value = math.clamp(math.floor(new + 0.5), minimum, maximum)
        local ratio = (value - minimum) / (maximum - minimum)
        fill.Size = UDim2.fromScale(ratio, 1)
        knob.Position = UDim2.fromScale(ratio, 0.5)
        number.Text = tostring(value)
        onChange(value)
    end
    Set(value)

    local active
    local function Follow(input)
        Set(minimum + (maximum - minimum) * (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X)
    end
    hit.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
        active = input
        if page then page.ScrollingEnabled = false end -- чтобы страница не ехала вместе с пальцем
        Follow(input)
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                active = nil
                if page then page.ScrollingEnabled = true end
            end
        end)
    end)
    UIS.InputChanged:Connect(function(input)
        if not active then return end
        local mouse = active.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        if input == active or mouse then Follow(input) end
    end)
    Store.add("slider:" .. text, function() return value end,
        function(new) if type(new) == "number" then Set(new) end end)
    return Set
end

-- CUSTOM: свой прицел шифт-лока и его вращение
do
    local DEFAULT_IMAGES = {
        "rbxasset://textures/MouseLockedCursor.png",
        "rbxasset://textures/MouseLockedCursor@2x.png"
    }
    local PRESETS = {
        "83443180873532", "136704057390118", "95925534261852", "70415918669014",
        "136291017758662", "110970856284154", "125299717043343", "106771633237515",
        "92171097812480", "80365933712283", "123066282804999", "130820173728340",
        "86867462006638", "92104309771570", "93839976680281", "132782590439670",
        "94422136876896", "124324922920553", "120839586609926", "105737560480211",
        "139233692290840", "82795152915228", "131282318808514", "85589621698616",
        "106530090546723", "100039962813284", "139226612742365",
        "114149417173252", "6157762618", "87642604695954", "11767037107",
        "86835630127919", "82113401829625", "110312595891409"
    }
    -- новые ID грузим как миниатюры: так показываются и Image, и Decal
    local THUMBS = {}
    for i = #PRESETS - 6, #PRESETS do THUMBS[PRESETS[i]] = true end
    local function ImageUrl(id)
        return THUMBS[id] and ("rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420")
            or ("rbxassetid://" .. id)
    end

    local enabled, spinning = false, false
    local cursorId, cursorSize, spinSpeed = "rbxassetid://" .. PRESETS[1], 32, 1
    local objects = {} -- объект шифт-лока -> его исходный вид

    local function IsShiftObject(v)
        if not (v:IsA("ImageLabel") or v:IsA("ImageButton")) or v:IsDescendantOf(Gui) then
            return false
        end
        local name = string.lower(v.Name)
        return table.find(DEFAULT_IMAGES, v.Image) ~= nil
            or name:find("shift") ~= nil or name:find("lock") ~= nil
    end

    local function Apply(v)
        local original = objects[v]
        if enabled then
            v.Image = cursorId
            v.Size = UDim2.fromOffset(cursorSize, cursorSize)
            v.ImageTransparency = cursorSize == 0 and 1 or 0
            v.BackgroundTransparency = 1
            v.ScaleType = Enum.ScaleType.Fit
        else
            for property, value in pairs(original) do v[property] = value end
        end
    end

    local function Track(v)
        if objects[v] or not IsShiftObject(v) then return end
        objects[v] = {
            Image = v.Image, Size = v.Size, ImageTransparency = v.ImageTransparency,
            BackgroundTransparency = v.BackgroundTransparency, ScaleType = v.ScaleType
        }
        if enabled then Apply(v) end
    end

    local function Scan()
        for v in pairs(objects) do
            if not v.Parent then objects[v] = nil end
        end
        for _, v in ipairs(game:GetDescendants()) do pcall(Track, v) end
    end

    local function ApplyAll()
        for v in pairs(objects) do
            if v.Parent then Apply(v) end
        end
    end

    local addedConnection = game.DescendantAdded:Connect(function(v)
        if not (enabled or spinning) then return end
        task.delay(1, function()
            if (enabled or spinning) and v.Parent then pcall(Track, v) end
        end)
    end)
    local spinConnection = RunService.RenderStepped:Connect(function(dt)
        if not spinning then return end
        for v in pairs(objects) do
            v.Rotation = (v.Rotation + spinSpeed * 180 * dt) % 360
        end
    end)
    Gui.Destroying:Connect(function()
        addedConnection:Disconnect()
        spinConnection:Disconnect()
        enabled, spinning = false, false
        ApplyAll()
        for v in pairs(objects) do v.Rotation = 0 end
    end)

    -- интерфейс: список сам подтягивается, когда настройки скрываются
    New("UIListLayout", CustomPage, {
        Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center
    })
    New("TextLabel", CustomPage, {
        Size = UDim2.new(1, -24, 0, 34), BackgroundTransparency = 1, Text = "Visuals",
        TextColor3 = Orange, TextSize = 15, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1
    })

    local function Section(name, order, height, callback)
        local row, setSwitch = CreateIPhoneToggle(CustomPage, name, 0, callback)
        row.LayoutOrder = order
        local title = row:FindFirstChildOfClass("TextLabel")
        title.TextColor3, title.TextSize = Orange, 14

        local group = New("CanvasGroup", CustomPage, {
            Size = UDim2.new(1, -24, 0, height), BackgroundTransparency = 1,
            BorderSizePixel = 0, LayoutOrder = order + 1
        })
        local panel = New("Frame", group, {
            Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Color3.fromRGB(32, 24, 24),
            BorderSizePixel = 0
        })
        Corner(panel, 21)

        local arrow = New("TextButton", row, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -76, 0.5, 0),
            Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Text = ""
        })
        local chevron, path = Icon(arrow, 14, UDim2.fromScale(0.5, 0.5), Orange, 1.4)
        path({{5, 15}, {12, 8}, {19, 15}})
        local hidden = false
        arrow.Activated:Connect(function()
            hidden = not hidden
            group.Interactable = not hidden
            Tween(chevron, 0.3, {Rotation = hidden and 180 or 0})
            Tween(group, 0.3, {
                Size = UDim2.new(1, -24, 0, hidden and 0 or height),
                GroupTransparency = hidden and 1 or 0
            })
        end)
        return panel, setSwitch
    end

    local function Box(parent, position, size, text)
        local box = New("TextBox", parent, {
            Position = position, Size = size, BackgroundColor3 = Color3.fromRGB(55, 42, 40),
            BorderSizePixel = 0, Text = text, TextColor3 = Color3.new(1, 1, 1),
            TextSize = 11, Font = Enum.Font.GothamMedium, ClearTextOnFocus = false,
            TextTruncate = Enum.TextTruncate.AtEnd
        })
        Corner(box, 15)
        New("UIStroke", box, {Color = Orange, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        return box
    end

    local function Button(parent, position, size, text)
        local button = New("TextButton", parent, {
            Position = position, Size = size, BackgroundColor3 = Orange, BorderSizePixel = 0,
            Text = text, TextColor3 = Color3.new(1, 1, 1), TextSize = 12,
            Font = Enum.Font.GothamBold, AutoButtonColor = false
        })
        Corner(button, 15)
        return button
    end

    local function Label(parent, y, text)
        New("TextLabel", parent, {
            Position = UDim2.fromOffset(18, y), Size = UDim2.new(1, -120, 0, 30),
            BackgroundTransparency = 1, Text = text, TextColor3 = Color3.fromRGB(240, 235, 235),
            TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
        })
    end

    local function Changed()
        if enabled then
            Scan()
            ApplyAll()
        else
            Notify(T("Включи Custom Shift", "Turn on Custom Shift"), true)
        end
    end

    local shift = Section("Custom Shift", 14, 464, function(value)
        enabled = value
        Scan()
        ApplyAll()
        Notify(value and T("Custom Shift включён", "Custom Shift enabled")
            or T("Custom Shift выключен", "Custom Shift disabled"))
    end)

    local idBox = Box(shift, UDim2.fromOffset(12, 10), UDim2.new(1, -108, 0, 32), cursorId)
    idBox.PlaceholderText = "Image ID"
    local applyButton = Button(shift, UDim2.new(1, -88, 0, 10), UDim2.fromOffset(76, 32), "Apply")

    local grid = New("Frame", shift, {
        Position = UDim2.fromOffset(12, 50), Size = UDim2.new(1, -24, 0, 232),
        BackgroundTransparency = 1
    })
    New("UIGridLayout", grid, {
        CellSize = UDim2.fromOffset(40, 40), CellPadding = UDim2.fromOffset(8, 8),
        SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center
    })
    local selection = New("UIStroke", nil, {Color = Orange, Thickness = 2.5})
    local function Select(id, item)
        cursorId = ImageUrl(id)
        idBox.Text = "rbxassetid://" .. id
        selection.Parent = item
        Changed()
    end
    for index, id in ipairs(PRESETS) do
        local item = New("ImageButton", grid, {
            BackgroundColor3 = Color3.fromRGB(55, 42, 40), BorderSizePixel = 0,
            Image = ImageUrl(id), ScaleType = Enum.ScaleType.Fit, LayoutOrder = index
        })
        Corner(item, 12)
        if index == 1 then selection.Parent = item end
        item.Activated:Connect(function() Select(id, item) end)
    end
    applyButton.Activated:Connect(function()
        local text = idBox.Text:gsub("%s+", "")
        local id = text:match("^rbxassetid://(%d+)$") or text:match("^(%d+)$")
        if id then
            Select(id, nil)
        else
            Notify(T("Неверный ID картинки", "Invalid image ID"), true)
        end
    end)

    Label(shift, 290, "Size (0-100)")
    local sizeBox = Box(shift, UDim2.new(1, -88, 0, 291), UDim2.fromOffset(76, 28), "32")
    local function CommitSize()
        local value = tonumber(sizeBox.Text)
        if value and value == value then
            cursorSize = math.clamp(math.floor(value), 0, 100)
            Changed()
        end
        sizeBox.Text = tostring(cursorSize)
    end
    sizeBox.FocusLost:Connect(CommitSize)
    Store.add("shiftSize", function() return cursorSize end,
        function(value) sizeBox.Text = tostring(value) CommitSize() end)
    Store.add("shiftImage", function() return cursorId:match("%d+") end, function(id)
        if type(id) ~= "string" or not id:match("^%d+$") then return end
        local index, found = table.find(PRESETS, id), nil
        for _, item in ipairs(grid:GetChildren()) do
            if item:IsA("ImageButton") and item.LayoutOrder == index then found = item end
        end
        Select(id, found)
    end)

    Button(shift, UDim2.fromOffset(12, 332), UDim2.new(1, -24, 0, 36), "Reset Shift").Activated:Connect(function()
        cursorSize = 32
        sizeBox.Text = "32"
        cursorId = "rbxassetid://" .. PRESETS[1]
        idBox.Text = cursorId
        selection.Parent = nil
        Scan()
        ApplyAll()
    end)

    CreateIPhoneToggle(shift, "Spin", 376, function(value)
        spinning = value
        if value then
            Scan()
        else
            for v in pairs(objects) do v.Rotation = 0 end
        end
        Notify(value and T("Spin включён", "Spin enabled") or T("Spin выключен", "Spin disabled"))
    end)
    Label(shift, 424, "Spin speed")
    local speedBox = Box(shift, UDim2.new(1, -88, 0, 425), UDim2.fromOffset(76, 28), "1")
    local function CommitSpin()
        local value = tonumber((speedBox.Text:gsub(",", ".")))
        if value and value == value then spinSpeed = math.clamp(value, 0.1, 10) end
        speedBox.Text = tostring(spinSpeed)
    end
    speedBox.FocusLost:Connect(CommitSpin)
    Store.add("spinSpeed", function() return spinSpeed end,
        function(value) speedBox.Text = tostring(value) CommitSpin() end)

    -- растяг экрана и FOV
    local fovOn, fovValue, stretchOn, stretchValue = false, 90, false, 30
    local savedFov
    RunService:BindToRenderStep("FrutyCamera", Enum.RenderPriority.Camera.Value + 1, function()
        local camera = workspace.CurrentCamera
        if fovOn then camera.FieldOfView = fovValue end
        if stretchOn then
            camera.CFrame = camera.CFrame
                * CFrame.new(0, 0, 0, 1, 0, 0, 0, 1 - stretchValue / 100, 0, 0, 0, 1)
        end
    end)
    Gui.Destroying:Connect(function()
        RunService:UnbindFromRenderStep("FrutyCamera")
        if fovOn and savedFov then workspace.CurrentCamera.FieldOfView = savedFov end
    end)

    local stretchPanel = Section("Stretch", 10, 54, function(value)
        stretchOn = value
        Notify(value and T("Растяг включён", "Stretch enabled") or T("Растяг выключен", "Stretch disabled"))
    end)
    Slider(CustomPage, stretchPanel, 6, "Strength", 0, 50, stretchValue, function(v) stretchValue = v end)

    local fovPanel = Section("FOV", 12, 54, function(value)
        fovOn = value
        if value then
            savedFov = workspace.CurrentCamera.FieldOfView
        elseif savedFov then
            workspace.CurrentCamera.FieldOfView = savedFov
        end
        Notify(value and T("FOV включён", "FOV enabled") or T("FOV выключен", "FOV disabled"))
    end)
    Slider(CustomPage, fovPanel, 6, "FOV", 40, 120, fovValue, function(v) fovValue = v end)

    -- ШРИФТЫ: строки стоят на месте, свайп и стрелки меняют их текст (чтобы не лагало)
    ;(function()
        local names = {}
        local faces = {}
        for name in string.gmatch([[Gotham GothamBold GothamBlack BuilderSans SourceSans SourceSansBold
            Arial Legacy Highway SciFi Fantasy Antique Garamond Cartoon Code Arcade Bodoni AmaticSC
            Bangers Creepster DenkOne Fondamento FredokaOne GrenzeGotisch IndieFlower JosefinSans
            Jura Kalam LuckiestGuy Merriweather Michroma Nunito Oswald PatrickHand PermanentMarker
            Roboto RobotoMono Sarpanch SpecialElite TitilliumWeb Ubuntu]], "%S+") do
            local ok, face = pcall(function() return Font.fromEnum(Enum.Font[name]) end)
            if ok and face then
                table.insert(names, name)
                faces[name] = face
            end
        end

        local enabled, chosen = false, "Gotham"
        local customOn, customId, customFace = false, "", nil
        local function Current() -- свой шрифт по ID важнее списка
            if customOn and customFace then return customFace end
            if enabled then return faces[chosen] end
        end
        local originals = setmetatable({}, {__mode = "k"}) -- шрифт, который был до замены

        local function IsText(object)
            return object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")
        end

        local function Paint(object)
            if not IsText(object) then return end
            -- экранные кнопки настраиваются в Buttons, образцы в списке не трогаем
            if object:GetAttribute("Floating") or object:GetAttribute("FontSample") then return end
            local face = Current()
            if face then
                if originals[object] == nil then originals[object] = object.FontFace end
                object.FontFace = face
            elseif originals[object] then
                object.FontFace = originals[object]
                originals[object] = nil
            end
        end

        -- меню хаба и надписи игры: интерфейс игрока и таблички на карте
        local watchers = {}
        local function ApplyFont()
            local failed
            for _, root in ipairs({PlayerGui, workspace}) do
                for _, object in ipairs(root:GetDescendants()) do
                    local ok, err = pcall(Paint, object)
                    if not ok then failed = failed or tostring(err) end
                end
            end
            -- если Roblox не дал поменять шрифт, показываем почему
            if failed then Notify("Font error: " .. string.sub(failed, -60), true) end
            -- следим за новыми надписями, только пока шрифт включён
            if Current() and #watchers == 0 then
                for _, root in ipairs({PlayerGui, workspace}) do
                    table.insert(watchers, root.DescendantAdded:Connect(function(object)
                        if IsText(object) then task.defer(pcall, Paint, object) end
                    end))
                end
            elseif not Current() then
                for _, watcher in ipairs(watchers) do watcher:Disconnect() end
                table.clear(watchers)
            end
            Store.hubFont = Current()
            if Store.fontChanged then Store.fontChanged() end
        end
        Gui.Destroying:Connect(function()
            enabled, customOn = false, false
            ApplyFont() -- возвращаем игре её шрифты
        end)

        local ROWS = 5
        local setCustomSwitch
        local panel, setFontSwitch = Section("Fonts", 14, ROWS * 34 + 12, function(value)
            enabled = value
            ApplyFont()
        end)
        local list = New("Frame", panel, {
            Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 0, ROWS * 34),
            BackgroundTransparency = 1, Active = true
        })
        local rows, offset = {}, 0
        local press, startY, startOffset, moved = nil, 0, 0, false

        local function Draw()
            for i, row in ipairs(rows) do
                local name = names[offset + i]
                row.name = name
                row.button.Visible = name ~= nil
                if name then
                    row.button.Text = name
                    row.button.FontFace = faces[name]
                    row.button.BackgroundColor3 = name == chosen and Orange or Color3.fromRGB(75, 75, 80)
                end
            end
        end

        local function Scroll(value)
            value = math.clamp(value, 0, math.max(#names - ROWS, 0))
            if value ~= offset then
                offset = value
                Draw()
            end
        end

        local function Begin(input)
            if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
                press, startY, startOffset, moved = input, input.Position.Y, offset, false
                CustomPage.ScrollingEnabled = false
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        press = nil
                        CustomPage.ScrollingEnabled = true
                    end
                end)
            end
        end
        list.InputBegan:Connect(Begin)
        local dragged = UIS.InputChanged:Connect(function(input)
            if not press then return end
            local mouse = press.UserInputType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseMovement
            if input ~= press and not mouse then return end
            local delta = input.Position.Y - startY
            if math.abs(delta) > 14 then moved = true end
            Scroll(startOffset - math.floor(delta / 30 + 0.5))
        end)
        Gui.Destroying:Connect(function() dragged:Disconnect() end)

        for i = 1, ROWS do
            local button = New("TextButton", list, {
                Position = UDim2.fromOffset(0, (i - 1) * 34), Size = UDim2.new(1, -44, 0, 30),
                BackgroundColor3 = Color3.fromRGB(75, 75, 80), BorderSizePixel = 0, Text = "",
                TextColor3 = Color3.new(1, 1, 1), TextSize = 14, AutoButtonColor = false
            })
            button:SetAttribute("FontSample", true)
            Corner(button, 13)
            local row = {button = button}
            rows[i] = row
            button.InputBegan:Connect(Begin)
            button.Activated:Connect(function()
                if moved or not row.name then return end
                chosen = row.name
                Draw()
                -- нажал на шрифт = включил: рычажок включается сам, свой ID уступает списку
                if customOn and customFace then setCustomSwitch(false) end
                if enabled then ApplyFont() else setFontSwitch(true) end
                Notify(T("Шрифт: ", "Font: ") .. chosen, true)
            end)
        end
        for _, data in ipairs({{0, "▲", -1}, {ROWS * 17, "▼", 1}}) do
            local arrow = New("TextButton", list, {
                Position = UDim2.new(1, -38, 0, data[1]), Size = UDim2.fromOffset(38, ROWS * 17 - 4),
                BackgroundColor3 = Color3.fromRGB(75, 75, 80), BorderSizePixel = 0, Text = data[2],
                TextColor3 = Color3.new(1, 1, 1), TextSize = 14, Font = Enum.Font.GothamBold,
                AutoButtonColor = false
            })
            Corner(arrow, 13)
            arrow.Activated:Connect(function() Scroll(offset + data[3] * ROWS) end)
        end
        Draw()

        -- КАСТОМ ШРИФТ: любой шрифт из Creator Store по его ID
        local customPanel, customSwitch = Section("Custom Font", 16, 54, function(value)
            customOn = value
            ApplyFont()
            if value and not customFace then
                Notify(T("Впиши ID шрифта", "Type a font ID"), true)
            end
        end)
        setCustomSwitch = customSwitch
        local idBox = New("TextBox", customPanel, {
            Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 34),
            BackgroundColor3 = Color3.fromRGB(55, 42, 40), BorderSizePixel = 0, Text = "",
            PlaceholderText = "Font ID", PlaceholderColor3 = Color3.fromRGB(150, 140, 140),
            TextColor3 = Color3.new(1, 1, 1), TextSize = 13, Font = Enum.Font.GothamBold,
            ClearTextOnFocus = false
        })
        Corner(idBox, 14)
        New("UIStroke", idBox, {Color = Orange, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        local function SetCustom()
            customId = string.match(idBox.Text, "%d+") or ""
            idBox.Text = customId
            customFace = nil
            if customId ~= "" then
                local ok, face = pcall(function() return Font.new("rbxassetid://" .. customId) end)
                if ok then customFace = face end
            end
            ApplyFont()
        end
        idBox.FocusLost:Connect(SetCustom)
        Store.add("customfont", function() return customId end, function(value)
            idBox.Text = tostring(value)
            SetCustom()
        end)

        Store.add("hubfont", function() return chosen end, function(value)
            if faces[value] then
                chosen = value
                Draw()
                ApplyFont()
            end
        end)
    end)()
end


-- BUTTONS: шрифт, размер текста и прозрачность кнопок Bomb Loader / Flick / Wall Hop
do
    local function Each(action)
        for _, dot in ipairs(resizeDots) do action(dot.Parent) end
    end

    local row = New("Frame", ButtonsPage, {
        Position = UDim2.fromOffset(12, 96), Size = UDim2.new(1, -24, 0, 42),
        BackgroundColor3 = Color3.fromRGB(38, 29, 29), BorderSizePixel = 0
    })
    Corner(row, 21)
    New("TextLabel", row, {
        Position = UDim2.fromOffset(18, 0), Size = UDim2.fromOffset(70, 42),
        BackgroundTransparency = 1, Text = "Font", TextColor3 = Color3.fromRGB(240, 235, 235),
        TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
    })
    local fonts = {
        {"Inter", Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold)},
        {"Gotham", Font.fromEnum(Enum.Font.GothamBlack)},
        {"Arcade", Font.fromEnum(Enum.Font.Arcade)},
        {"Comic", Font.fromEnum(Enum.Font.Cartoon)}
    }
    local choices, fontIndex = {}, 1
    local useHub, picked = false, false
    local function ApplyButtonFont()
        local face = Font.fromEnum(Enum.Font.GothamBold)
        if useHub then
            face = Store.hubFont or face
        elseif picked then
            face = fonts[fontIndex][2]
        end
        Each(function(button) button.FontFace = face end)
    end
    Store.fontChanged = function()
        if useHub then ApplyButtonFont() end
    end
    local function PickFont(i)
        picked = true
        fontIndex = i
        for n, other in ipairs(choices) do
            Tween(other, 0.2, {BackgroundColor3 = n == i and Orange or Color3.fromRGB(75, 75, 80)})
        end
        ApplyButtonFont()
    end
    for i, info in ipairs(fonts) do
        local choice = New("TextButton", row, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8 - (#fonts - i) * 70, 0.5, 0),
            Size = UDim2.fromOffset(65, 27), BorderSizePixel = 0, Text = info[1],
            BackgroundColor3 = i == 1 and Orange or Color3.fromRGB(75, 75, 80),
            TextColor3 = Color3.new(1, 1, 1), TextSize = 11, Font = Enum.Font.GothamBold,
            AutoButtonColor = false
        })
        Corner(choice, 14)
        choices[i] = choice
        choice.Activated:Connect(function() PickFont(i) end)
    end
    CreateIPhoneToggle(ButtonsPage, "Hub Font", 288, function(value)
        useHub = value
        ApplyButtonFont()
    end)
    Store.add("font", function() return fontIndex end,
        function(i) if fonts[i] then PickFont(i) end end)

    -- скругление: 0 квадрат, 35 круг
    Slider(ButtonsPage, ButtonsPage, 144, "Radius", 0, 35, 18, function(value)
        Each(function(button)
            local corner = button:FindFirstChildOfClass("UICorner")
            if corner then corner.CornerRadius = UDim.new(0, value) end
        end)
    end)
    Slider(ButtonsPage, ButtonsPage, 192, "Transparency", 0, 100, 15, function(value)
        local amount = value / 100
        Each(function(button)
            button.BackgroundTransparency = amount
            local stroke = button:FindFirstChildOfClass("UIStroke")
            if stroke then stroke.Transparency = math.max(0, (amount - 0.15) / 0.85) end
        end)
    Slider(ButtonsPage, ButtonsPage, 240, "Text Size", 8, 26, buttonTextSize, function(value)
        buttonTextSize = value
        Each(function(button) button.TextSize = value end)
    end)
    end)
end

-- VISUALS: туман и время суток (видно только тебе)
;(function()
    local Lighting = game:GetService("Lighting")
    local originals = {} -- объект -> {свойство = как было}
    local noFog, clock = false, nil
    local fogOn, fogValue, colorIndex = false, 30, 1
    local fogColors = {
        {"Pink", Color3.fromRGB(255, 105, 180)}, {"Red", Color3.fromRGB(255, 0, 0)},
        {"Blue", Color3.fromRGB(0, 191, 255)}, {"Purple", Color3.fromRGB(148, 0, 211)},
        {"Green", Color3.fromRGB(50, 205, 50)}, {"White", Color3.fromRGB(255, 255, 255)},
        {"Black", Color3.fromRGB(0, 0, 0)}
    }

    local function Set(group, object, property, value)
        originals[group] = originals[group] or {}
        local saved = originals[group]
        saved[object] = saved[object] or {}
        if saved[object][property] == nil then saved[object][property] = object[property] end
        object[property] = value
    end

    local function Restore(group)
        for object, properties in pairs(originals[group] or {}) do
            for property, value in pairs(properties) do
                pcall(function() object[property] = value end)
            end
        end
        originals[group] = nil
    end

    local function Apply()
        if fogOn or noFog then -- свой туман важнее, чем No Fog
            if fogOn then
                Set("fog", Lighting, "FogStart", 0)
                Set("fog", Lighting, "FogEnd", fogValue)
                Set("fog", Lighting, "FogColor", fogColors[colorIndex][2])
            else
                Set("fog", Lighting, "FogEnd", 100000)
            end
            for _, child in ipairs(Lighting:GetChildren()) do
                if child:IsA("Atmosphere") then -- Atmosphere перекрывает обычный туман
                    Set("fog", child, "Density", 0)
                    Set("fog", child, "Haze", 0)
                end
            end
        end
        if clock then Set("time", Lighting, "ClockTime", clock) end
    end

    local function RefreshFog()
        Restore("fog")
        Apply()
    end

    -- игра меняет свет при смене карты, поэтому подправляем его постоянно
    local applied = 0
    local connection = RunService.Heartbeat:Connect(function()
        if os.clock() - applied < 0.3 then return end
        applied = os.clock()
        Apply()
    end)
    Gui.Destroying:Connect(function()
        connection:Disconnect()
        noFog, clock, fogOn = false, nil, false
        Restore("fog")
        Restore("time")
    end)

    local noFogRow = CreateIPhoneToggle(CustomPage, "No Fog", 0, function(value)
        noFog = value
        RefreshFog()
        Notify(value and T("Туман убран", "Fog removed") or T("Туман возвращён", "Fog restored"))
    end)
    local fogRow = CreateIPhoneToggle(CustomPage, "Fog", 0, function(value)
        fogOn = value
        RefreshFog()
        Notify(value and T("Свой туман включён", "Custom fog enabled")
            or T("Свой туман выключен", "Custom fog disabled"))
    end)
    noFogRow.LayoutOrder, fogRow.LayoutOrder = 2, 3
    for _, item in ipairs({noFogRow, fogRow}) do
        local title = item:FindFirstChildOfClass("TextLabel")
        title.TextColor3, title.TextSize = Orange, 14
    end

    local function FogRow(order, text)
        local frame = New("Frame", CustomPage, {
            LayoutOrder = order, Size = UDim2.new(1, -24, 0, 42),
            BackgroundColor3 = Color3.fromRGB(38, 29, 29),
            BackgroundTransparency = 0.1, BorderSizePixel = 0
        })
        Corner(frame, 21)
        New("TextLabel", frame, {
            Position = UDim2.fromOffset(18, 0), Size = UDim2.fromOffset(150, 42),
            BackgroundTransparency = 1, Text = text, TextColor3 = Color3.fromRGB(240, 235, 235),
            TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
        })
        return frame
    end

    local colorButton = New("TextButton", FogRow(4, "Fog color"), {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(90, 28), BackgroundColor3 = Color3.fromRGB(55, 42, 40),
        BorderSizePixel = 0, Text = fogColors[1][1], TextColor3 = fogColors[1][2],
        TextSize = 12, Font = Enum.Font.GothamBold, AutoButtonColor = false
    })
    Corner(colorButton, 14)
    New("UIStroke", colorButton, {Color = Orange, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    local function PickColor(index)
        colorIndex = index
        local name, color = fogColors[colorIndex][1], fogColors[colorIndex][2]
        colorButton.Text = name
        -- чёрный текст на тёмной кнопке не видно
        colorButton.TextColor3 = name == "Black" and Color3.fromRGB(150, 150, 150) or color
        Apply()
    end
    colorButton.Activated:Connect(function() PickColor(colorIndex % #fogColors + 1) end)
    Store.add("fogColor", function() return colorIndex end,
        function(index) if fogColors[index] then PickColor(index) end end)

    local input = New("TextBox", FogRow(6, "Fog distance (0-1000)"), {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(72, 28), BackgroundColor3 = Color3.fromRGB(55, 42, 40),
        BorderSizePixel = 0, Text = tostring(fogValue), TextColor3 = Color3.new(1, 1, 1),
        TextSize = 12, Font = Enum.Font.GothamBold, ClearTextOnFocus = false
    })
    Corner(input, 14)
    New("UIStroke", input, {Color = Orange, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})

    local holder = New("Frame", CustomPage, {
        LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1
    })
    local setFog = Slider(CustomPage, holder, 0, "Distance", 0, 1000, fogValue, function(value)
        fogValue = value
        input.Text = tostring(value)
        Apply()
    end)
    input.FocusLost:Connect(function()
        local number = tonumber(input.Text)
        if number and number == number then setFog(number) else input.Text = tostring(fogValue) end
    end)

    local row = New("Frame", CustomPage, {
        LayoutOrder = 7, Size = UDim2.new(1, -24, 0, 42),
        BackgroundColor3 = Color3.fromRGB(38, 29, 29),
        BackgroundTransparency = 0.1, BorderSizePixel = 0
    })
    Corner(row, 21)
    New("TextLabel", row, {
        Position = UDim2.fromOffset(18, 0), Size = UDim2.fromOffset(60, 42),
        BackgroundTransparency = 1, Text = "Time", TextColor3 = Color3.fromRGB(240, 235, 235),
        TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
    })
    local times = {{"Default"}, {"Day", 14}, {"Sunset", 17.8}, {"Night", 0}}
    local buttons, timeIndex = {}, 1
    local function PickTime(i)
        timeIndex = i
        clock = times[i][2]
        if clock then Apply() else Restore("time") end
        for n, other in ipairs(buttons) do
            Tween(other, 0.2, {BackgroundColor3 = n == i and Orange or Color3.fromRGB(75, 75, 80)})
        end
    end
    for i, option in ipairs(times) do
        local button = New("TextButton", row, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8 - (#times - i) * 75, 0.5, 0),
            Size = UDim2.fromOffset(70, 27), BorderSizePixel = 0, Text = option[1],
            BackgroundColor3 = i == 1 and Orange or Color3.fromRGB(75, 75, 80),
            TextColor3 = Color3.new(1, 1, 1), TextSize = 11, Font = Enum.Font.GothamBold,
            AutoButtonColor = false
        })
        Corner(button, 14)
        buttons[i] = button
        button.Activated:Connect(function() PickTime(i) end)
    end
    Store.add("time", function() return timeIndex end,
        function(i) if times[i] then PickTime(i) end end)
end)()

-- REJOIN и смена сервера
;(function()
    local Teleport = game:GetService("TeleportService")
    local Http = game:GetService("HttpService")
    local busy = false

    local function Go(message, action)
        if busy then return end
        busy = true
        Notify(message)
        task.spawn(function()
            local ok, err = pcall(action)
            if not ok then
                warn("FrutyHub teleport: " .. tostring(err))
                Notify(T("Не удалось перейти", "Teleport failed"), true)
            end
            task.wait(5) -- чтобы не нажимали много раз подряд
            busy = false
        end)
    end

    local function Rejoin()
        if #Players:GetPlayers() <= 1 then -- свой пустой сервер закроется, берём любой
            Teleport:Teleport(game.PlaceId, LocalPlayer)
        else
            Teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end
    end

    local function Hop()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId
            .. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"
        local data = Http:JSONDecode(game:HttpGet(url))
        local servers = {}
        for _, server in ipairs(data.data) do
            if server.id ~= game.JobId and server.playing and server.playing < server.maxPlayers then
                table.insert(servers, server.id)
            end
        end
        if #servers == 0 then error("нет свободных серверов", 0) end
        Teleport:TeleportToPlaceInstance(game.PlaceId, servers[math.random(#servers)], LocalPlayer)
    end

    local function ServerButton(text, position, onClick)
        local button = New("TextButton", SettingsPage, {
            Position = position, Size = UDim2.new(0.5, -15, 0, 42),
            BackgroundColor3 = Color3.fromRGB(38, 29, 29), BackgroundTransparency = 0.1,
            BorderSizePixel = 0, Text = text, TextColor3 = Orange, TextSize = 13,
            Font = Enum.Font.GothamBold, AutoButtonColor = false
        })
        Corner(button, 21)
        button.Activated:Connect(onClick)
    end
    ServerButton("Rejoin", UDim2.fromOffset(12, 192), function()
        Go(T("Перезаходим...", "Rejoining..."), Rejoin)
    end)
    ServerButton("Server Hop", UDim2.new(0.5, 3, 0, 192), function()
        Go(T("Ищем другой сервер...", "Finding a server..."), Hop)
    end)
end)()

-- ANIMATIONS: готовые паки и свой набор (только R15)
;(function()
    -- только наборы от Roblox; false = в наборе нет такой анимации
    -- порядок id: стойка 1, стойка 2, ходьба, бег, прыжок, падение, лазание, плавание, в воде на месте
    local Names = {"Default", "Astronaut", "Bubbly", "Cartoony", "Elder", "Knight", "Levitation", "Mage", "Ninja", "Old School", "Pirate", "Robot", "Stylish", "Superhero", "Toy", "Vampire", "Werewolf", "Zombie", "Rthro", "Bold", "Confident", "Cowboy", "Patrol", "Popstar", "Princess", "Sneaky", "Stylized Female", "Adidas Sports", "Adidas Community", "Catwalk Glam", "NFL", "No Boundaries", "Wicked Popular", "Wicked Dancing", "Amazon Unboxed"}
    local Packs = {
        ["Default"] = {"507766666","507766951","507777826","507767714","507765000","507767968","507765644","507784897","507785072"},
        ["Astronaut"] = {"891621366","891633237","891667138","10921039308","891627522","891617961","10921032124","891663592","891663592"},
        ["Bubbly"] = {"910004836","910009958","910034870","10921057244","910016857","910001910",false,"910028158","910030921"},
        ["Cartoony"] = {"742637544","742638445","742640026","10921076136","742637942","742637151","742636889","10921079380","10921079380"},
        ["Elder"] = {"10921101664","10921102574","10921111375","10921104374","10921107367","10921105765","845392038","10921108971","10921110146"},
        ["Knight"] = {"657595757","657568135","10921127095","10921121197","910016857","10921122579","10921125160","10921125160","10921125935"},
        ["Levitation"] = {"616006778","616008087","616013216","616010382","616008936","616005863","10921132092","10921138209","10921139478"},
        ["Mage"] = {"707742142","707855907","707897309","10921148209","10921149743","707829716","707826056","707876443","707894699"},
        ["Ninja"] = {"656117400","656118341","656121766","656118852","656117878","656115606","656114359","656119721","656118341"},
        ["Old School"] = {"10921230744","10921232093","10921244891","10921240218","10921242013","10921241244","10921229866","10921243048","10921244018"},
        ["Pirate"] = {"750781874","750782770","750785693","750783738","750782230","750780242",false,"750784579","750785176"},
        ["Robot"] = {"616088211","616089559","616095330","10921250460","616090535","616087089","616086039","10921253142","10921253767"},
        ["Stylish"] = {"616136790","616138447","616146177","10921276116","616139451","616134815","10921271391","10921281000","10921281964"},
        ["Superhero"] = {"10921288909","10921290167","10921298616","10921291831","10921294559","10921293373","10921286911","10921295495","10921297391"},
        ["Toy"] = {"782841498","782845736","782843345","10921306285","10921308158","782846423","10921300839","10921309319","10921310341"},
        ["Vampire"] = {"1083445855","1083450166","1083473930","10921320299","1083455352","1083443587","1083439238","10921324408","10921325443"},
        ["Werewolf"] = {"1083195517","1083214717","1083178339","10921336997","1083218792","1083189019","10921329322","10921340419","10921341319"},
        ["Zombie"] = {"616158929","616160636","616168032","616163682","616161997","616157476","616156119","616165109","616166655"},
        ["Rthro"] = {"2510196951","2510197257","10921269718","10921261968","10921263860","10921262864","10921257536","10921264784","10921265698"},
        ["Bold"] = {"16738333868","16738334710","16738340646","16738337225","16738336650","16738333171","16738332169","16738339158","16738339817"},
        ["Confident"] = {"1069977950","1069987858","1070017263","1070001516","1069984524","1069973677","1069946257","1070009914","1070012133"},
        ["Cowboy"] = {"1014390418","1014398616","1014421541","1014401683","1014394726","1014384571","1014380606","1014406523","1014411816"},
        ["Patrol"] = {"1149612882","1150842221","1151231493","1150967949","1148811837","1148863382","1148811837","1151204998","1151221899"},
        ["Popstar"] = {"1212900985","1150842221","1212980338","1212980348","1212954642","1212900995","1213044953","1212998578","1212998578"},
        ["Princess"] = {"941003647","941013098","941028902","941015281","941008832","941000007","940996062","941018893","941025398"},
        ["Sneaky"] = {"1132473842","1132477671","1132510133","1132494274","1132489853","1132469004","1132461372","1132500520","1132506407"},
        ["Stylized Female"] = {"4708191566","4708192150","4708193840","4708192705","4708188025","4708186162","4708184253",false,false},
        ["Adidas Sports"] = {"18537376492","18537371272","18537392113","18537384940","18537380791","18537367238","18537363391","18537389531","18537387180"},
        ["Adidas Community"] = {"122257458498464","102357151005774","122150855457006","82598234841035","75290611992385","98600215928904","88763136693023","133308483266208","109346520324160"},
        ["Catwalk Glam"] = {"133806214992291","94970088341563","109168724482748","81024476153754","116936326516985","92294537340807","119377220967554","134591743181628","98854111361360"},
        ["NFL"] = {"92080889861410","74451233229259","110358958299415","117333533048078","119846112151352","129773241321032","134630013742019","132697394189921","79090109939093"},
        ["No Boundaries"] = {"18747067405","18747063918","18747074203","18747070484","18747069148","18747062535","18747060903","18747073181","18747071682"},
        ["Wicked Popular"] = {"118832222982049","76049494037641","92072849924640","72301599441680","104325245285198","121152442762481","131326830509784","99384245425157","113199415118199"},
        ["Wicked Dancing"] = {"92849173543269","132238900951109","73718308412641","135515454877967","78508480717326","78147885297412","129447497744818","110657013921774","129183123083281"},
        ["Amazon Unboxed"] = {"98281136301627","138183121662404","90478085024465","134824450619865","121454505477205","94788218468396","121145883950231","105962919001086","129126268464847"}
    }
    local Slots = {
        {"Standing", "idle", "Animation1"}, {"Standing 2", "idle", "Animation2"},
        {"Walking", "walk", "WalkAnim"}, {"Running", "run", "RunAnim"},
        {"Jumping", "jump", "JumpAnim"}, {"Falling", "fall", "FallAnim"},
        {"Climbing", "climb", "ClimbAnim"}, {"Swimming", "swim", "Swim"},
        {"Floating", "swimidle", "SwimIdle"}
    }
    local OWN = "My own" -- своя анимация аватара, скрипт её не трогает
    local chosen = {}
    for i = 1, #Slots do chosen[i] = OWN end
    -- система как в Gaze: меняем id в скрипте Animate и заставляем персонажа перезапустить анимацию
    local originals = setmetatable({}, {__mode = "k"}) -- твои анимации, для кнопки Clear
    local applying, pending = false, false

    local function Change()
        local char = LocalPlayer.Character
        local animate = char and char:FindFirstChild("Animate")
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if not animate or not humanoid then return end

        local changes = {}
        for i, slot in ipairs(Slots) do
            local folder = animate:FindFirstChild(slot[2])
            local list = {}
            if folder then
                if slot[2] == "idle" then
                    table.insert(list, folder:FindFirstChild(slot[3]))
                else -- в некоторых играх в папке несколько анимаций или другое имя: меняем все
                    for _, child in ipairs(folder:GetChildren()) do
                        if child:IsA("Animation") then table.insert(list, child) end
                    end
                end
            end
            for _, anim in ipairs(list) do
                local id = originals[anim]
                if chosen[i] ~= OWN then id = "http://www.roblox.com/asset/?id=" .. Packs[chosen[i]][i] end
                if id and anim.AnimationId ~= id then table.insert(changes, {anim, id}) end
            end
        end
        if #changes == 0 then return end
        if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
            Notify(T("Анимации работают только на R15", "Animations work only on R15"), true)
            return
        end

        -- на долю секунды замораживаем, как в оригинале; потом отпускаем только то, что заморозили сами
        local anchored = {}
        humanoid.PlatformStand = true
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and not part.Anchored then
                part.Anchored = true
                table.insert(anchored, part)
            end
        end
        task.wait(0.1)
        local ok, message = pcall(function()
            for _, track in ipairs(humanoid:GetPlayingAnimationTracks()) do track:Stop(0) end
            for _, change in ipairs(changes) do
                local anim = change[1]
                originals[anim] = originals[anim] or anim.AnimationId
                anim.AnimationId = change[2]
            end
            -- перезапуск Animate: иначе он может держать старый прыжок в памяти
            if not animate.Disabled then
                animate.Disabled = true
                task.wait(0.1)
                animate.Disabled = false
                task.wait()
            end
            humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
        end)
        if not ok then warn("FrutyHub animations: " .. tostring(message)) end
        task.wait(0.1)
        if not ok then animate.Disabled = false end
        humanoid.PlatformStand = false
        for _, part in ipairs(anchored) do part.Anchored = false end
    end

    -- быстрые нажатия не накладываются друг на друга
    local function Apply()
        pending = true
        if applying then return end
        applying = true
        task.spawn(function()
            while pending do
                pending = false
                local ok, message = pcall(Change)
                if not ok then warn("FrutyHub animations: " .. tostring(message)) end
            end
            applying = false
        end)
    end

    PageTitle(AnimPage, "Animations")

    local DARK_ROW, GREY = Color3.fromRGB(38, 29, 29), Color3.fromRGB(75, 75, 80)
    local Kinds = { -- кнопки разделов и какие слоты они меняют
        {"All"}, {"Bundles"}, {"Idle", {1, 2}}, {"Walk", {3}}, {"Run", {4}},
        {"Jump", {5}}, {"Fall", {6}}, {"Climb", {7}}, {"Swim", {8}}, {"Float", {9}}
    }
    local view, chips, rows = "Bundles", {}, {}

    local function Pill(parent, props)
        props.BorderSizePixel, props.AutoButtonColor = 0, false
        props.BackgroundColor3 = props.BackgroundColor3 or GREY
        props.TextColor3, props.Font = Color3.new(1, 1, 1), Enum.Font.GothamBold
        props.TextSize = props.TextSize or 11
        local button = New("TextButton", parent, props)
        Corner(button, 13)
        return button
    end

    local search = New("TextBox", AnimPage, {
        Position = UDim2.fromOffset(12, 36), Size = UDim2.new(1, -24, 0, 28),
        BackgroundColor3 = DARK_ROW, BorderSizePixel = 0, Text = "", PlaceholderText = "Search",
        PlaceholderColor3 = Color3.fromRGB(130, 120, 122), TextColor3 = Color3.new(1, 1, 1),
        TextSize = 11, Font = Enum.Font.GothamMedium, ClearTextOnFocus = false
    })
    Corner(search, 14)

    local grid = New("Frame", AnimPage, {
        Position = UDim2.fromOffset(12, 70), Size = UDim2.new(1, -24, 0, 56), BackgroundTransparency = 1
    })
    New("UIGridLayout", grid, {
        CellSize = UDim2.new(0.2, -5, 0, 26), CellPadding = UDim2.fromOffset(6, 4),
        SortOrder = Enum.SortOrder.LayoutOrder
    })

    -- кнопки стоят на месте, свайп меняет их текст и значение
    local ROWS = 6
    local list = New("Frame", AnimPage, {
        Position = UDim2.fromOffset(12, 132), Size = UDim2.new(1, -24, 0, ROWS * 37),
        BackgroundTransparency = 1, BorderSizePixel = 0, Active = true
    })

    local function Active(row)
        for _, i in ipairs(row.slots) do
            if Packs[row.pack][i] and chosen[i] ~= row.pack then return false end
        end
        return true
    end

    local function Refresh()
        for _, row in ipairs(rows) do
            if row.button.Visible then
                row.button.BackgroundColor3 = Active(row) and Orange or DARK_ROW
            end
        end
    end

    local function Choose(pack, slots)
        for _, i in ipairs(slots) do chosen[i] = Packs[pack][i] and pack or OWN end
        Refresh()
        Apply()
    end

    local ALL_SLOTS = {1, 2, 3, 4, 5, 6, 7, 8, 9}

    local items, offset = {}, 0
    local press, startY, startOffset, moved = nil, 0, 0, false
    local Draw

    local function Begin(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            press, startY, startOffset, moved = input, input.Position.Y, offset, false
        end
    end

    local function Scroll(value)
        value = math.clamp(value, 0, math.max(#items - ROWS, 0))
        if value ~= offset then
            offset = value
            Draw()
        end
    end

    for i = 1, ROWS do
        local row = {button = Pill(list, {
            Position = UDim2.fromOffset(0, (i - 1) * 37), Size = UDim2.new(1, -44, 0, 32), TextSize = 12
        })}
        rows[i] = row
        row.button.InputBegan:Connect(Begin)
        row.button.Activated:Connect(function()
            if not moved and row.pack then Choose(row.pack, row.slots) end
        end)
    end

    local function Arrow(y, text, direction)
        local button = Pill(list, {Position = UDim2.new(1, -38, 0, y), Size = UDim2.fromOffset(38, 90), Text = text, TextSize = 14})
        button.Activated:Connect(function() Scroll(offset + direction * ROWS) end)
    end
    Arrow(0, "▲", -1)
    Arrow(128, "▼", 1)
    local counter = New("TextLabel", list, {
        Position = UDim2.new(1, -38, 0, 92), Size = UDim2.fromOffset(38, 34), BackgroundTransparency = 1,
        Text = "", TextColor3 = Color3.fromRGB(150, 140, 140), TextSize = 9, Font = Enum.Font.GothamBold
    })

    Draw = function()
        for i, row in ipairs(rows) do
            local item = items[offset + i]
            if item then
                row.pack, row.slots = item[1], item[3]
                row.button.Text = item[1] .. "  -  " .. item[2]
                row.button.Visible = true
            else
                row.pack = nil
                row.button.Visible = false
            end
        end
        counter.Text = math.min(offset + ROWS, #items) .. "/" .. #items
        Refresh()
    end

    list.InputBegan:Connect(Begin)
    local moveConnection = UIS.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseWheel then
            if AnimPage.Visible and Menu.Visible then Scroll(offset - math.sign(input.Position.Z)) end
            return
        end
        if not press then return end
        if input ~= press and not (press.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement) then return end
        local delta = startY - input.Position.Y
        if math.abs(delta) > 8 then moved = true end
        if moved then Scroll(startOffset + math.floor(delta / (37 * Scale.Scale) + 0.5)) end
    end)
    local endConnection = UIS.InputEnded:Connect(function(input)
        if input == press or input.UserInputType == Enum.UserInputType.MouseButton1 then press = nil end
    end)
    Gui.Destroying:Connect(function()
        moveConnection:Disconnect()
        endConnection:Disconnect()
    end)

    local function Show()
        local query = string.lower(search.Text)
        items = {}
        local function Add(pack, title, slots)
            if query ~= "" and not string.find(string.lower(pack .. " " .. title), query, 1, true) then return end
            table.insert(items, {pack, title, slots})
        end
        for _, kind in ipairs(Kinds) do
            local name, slots = kind[1], kind[2]
            if name ~= "All" and (view == "All" or view == name) then
                for _, pack in ipairs(Names) do
                    if name == "Bundles" then
                        Add(pack, "Full pack", ALL_SLOTS)
                    elseif Packs[pack][slots[1]] then
                        Add(pack, name, slots)
                    end
                end
            end
        end
        offset = 0
        for name, chip in pairs(chips) do chip.BackgroundColor3 = name == view and Orange or GREY end
        Draw()
    end

    for order, kind in ipairs(Kinds) do
        local name = kind[1]
        local chip = Pill(grid, {Text = name, LayoutOrder = order})
        chips[name] = chip
        chip.Activated:Connect(function()
            view = name
            Show()
        end)
    end
    search:GetPropertyChangedSignal("Text"):Connect(Show)

    local clear = Pill(AnimPage, {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -6),
        Size = UDim2.new(1, -24, 0, 34), Text = "Clear", TextSize = 12
    })
    clear.Activated:Connect(function()
        for i = 1, #Slots do chosen[i] = OWN end
        Refresh()
        Apply()
        Notify(T("Твои анимации вернулись", "Your animations are back"))
    end)

    for i = 1, #Slots do
        Store.add("anim:" .. i, function() return chosen[i] end, function(name)
            if name == OWN or (Packs[name] and Packs[name][i]) then
                chosen[i] = name
                Refresh()
                Apply()
            end
        end)
    end

    Show()

    LocalPlayer.CharacterAdded:Connect(function(char)
        if not char:WaitForChild("Humanoid", 10) or not char:WaitForChild("Animate", 10) then return end
        task.wait(1)
        if Gui.Parent then Apply() end
    end)
end)()

-- SETTINGS: язык интерфейса и темы (всегда последняя вкладка)
do
    local RU = {
        ["Main"] = "Главная", ["Player"] = "Игроки", ["Notify"] = "Уведом.", ["Buttons"] = "Кнопки",
        ["Custom"] = "Кастом", ["Settings"] = "Настройки", ["Search"] = "Поиск",
        ["Animations"] = "Анимации", ["Full pack (changes everything)"] = "Полный набор (меняет всё)",
        ["Or mix your own"] = "Или собери свой", ["Standing"] = "Стоит", ["Standing 2"] = "Стоит 2",
        ["Walking"] = "Ходьба", ["Running"] = "Бег", ["Jumping"] = "Прыжок", ["Falling"] = "Падение",
        ["Climbing"] = "Лазание", ["Swimming"] = "Плавание", ["Floating"] = "На воде",
        ["Reset animations"] = "Сбросить анимации", ["All"] = "Все", ["Bundles"] = "Наборы",
        ["Idle"] = "Стойка", ["Walk"] = "Ходьба", ["Run"] = "Бег", ["Jump"] = "Прыжок", ["Fall"] = "Падение",
        ["Climb"] = "Лазание", ["Swim"] = "Плавание", ["Float"] = "На воде", ["Clear"] = "Очистить",
        ["Visuals"] = "Визуал", ["No Fog"] = "Без тумана", ["Fog"] = "Туман",
        ["Fog color"] = "Цвет тумана", ["Distance"] = "Дальность", ["Fog distance (0-1000)"] = "Дальность (0-1000)",
        ["Time"] = "Время", ["Day"] = "День", ["Sunset"] = "Закат", ["Night"] = "Ночь",
        ["Save Config"] = "Сохранение настроек и функций",
        ["Auto Rejoin Load"] = "Автозапуск после перезахода", ["Rejoin"] = "Перезайти", ["Server Hop"] = "Другой сервер", ["Player List"] = "Список игроков",
        ["Notifications"] = "Уведомления", ["Side Notifications"] = "Сообщения справа",
        ["Language"] = "Язык", ["Theme"] = "Тема", ["Graphics"] = "Графика", ["Low"] = "Низкая", ["High"] = "Красивая",
        ["Stretch"] = "Растяг", ["Strength"] = "Сила", ["Font"] = "Шрифт",
        ["Radius"] = "Радиус", ["Text Size"] = "Размер текста", ["Free Size"] = "Свободный размер",
        ["Anti Fling Button"] = "Кнопка Anti Fling", ["Stretch Button"] = "Кнопка Растяга",
        ["FOV Button"] = "Кнопка FOV", ["No Fog Button"] = "Кнопка Без тумана",
        ["Fog Button"] = "Кнопка Тумана", ["Custom Shift Button"] = "Кнопка Кастом Шифта", ["Transparency"] = "Прозрачность", ["Default"] = "Базовая",
        ["Halloween"] = "Хэллоуин", ["New Year"] = "Новый год", ["Summer"] = "Лето", ["Spring"] = "Весна",
        ["Select"] = "Выбрать", ["Lock Buttons"] = "Закрепить кнопки",
        ["Visual cooldown (sec)"] = "Откат визуальной (сек)", ["Fonts"] = "Шрифты", ["Hub Font"] = "Шрифт хаба", ["Jump height (0-100)"] = "Высота прыжка (0-100)", ["Visual bomb amount (1-10)"] = "Визуальных бомб (1-10)",
        ["Speed"] = "Скорость", ["Spin speed"] = "Скорость вращения", ["Spin"] = "Вращение",
        ["Size (0-100)"] = "Размер (0-100)", ["Apply"] = "Готово", ["Reset Shift"] = "Сбросить шифт",
        ["Image ID"] = "ID картинки", ["Cancel"] = "Отмена", ["Close Window"] = "Закрыть",
        ["Do you want to close this window? You will not be able to open it again."] =
            "Закрыть окно? Открыть его снова уже не получится.",
        ["BOMB\nJUMP"] = "БОМБ\nДЖАМП", ["GOLD\nJUMP"] = "ГОЛД\nДЖАМП",
        ["FAKE\nJUMP"] = "ФЕЙК\nДЖАМП"
    }

    local function Translate(obj)
        if obj:IsA("TextBox") then
            local key = obj:GetAttribute("En") or (RU[obj.PlaceholderText] and obj.PlaceholderText)
            if key then
                obj:SetAttribute("En", key)
                obj.PlaceholderText = uiLang == "ru" and RU[key] or key
            end
        elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then
            local key = obj:GetAttribute("En") or (RU[obj.Text] and obj.Text)
            if key then
                obj:SetAttribute("En", key)
                obj.Text = uiLang == "ru" and RU[key] or key
            end
        end
    end

    local theme = "default"
    local WHITE = Color3.new(1, 1, 1)
    local BASE_ACCENT = Orange
    local SNOW_ACCENT = Color3.fromRGB(254, 254, 255) -- отличается от обычного белого
    local DARK = Color3.fromRGB(30, 30, 34)
    local SUMMER_ACCENT = Color3.fromRGB(65, 215, 95)
    local SPRING_ACCENT = Color3.fromRGB(255, 130, 185)
    local SWITCH_BLUE, SWITCH_GREEN = Color3.fromRGB(0, 122, 255), Color3.fromRGB(66, 216, 96)
    local SWITCH_PINK = Color3.fromRGB(255, 131, 186)

    -- фоны: {обычный, новогодний, летний, весенний}. Оттенки все разные, чтобы вернуться без ошибок
    local function RGB(r, g, b) return Color3.fromRGB(r, g, b) end
    local PALETTE = {
        {RGB(62, 32, 10), RGB(38, 40, 48), RGB(14, 52, 24), RGB(70, 30, 50)},   -- окно закрытия
        {RGB(82, 48, 24), RGB(68, 70, 80), RGB(30, 80, 40), RGB(90, 45, 66)},
        {RGB(176, 90, 18), RGB(125, 130, 145), RGB(40, 150, 60), RGB(190, 75, 130)},
        {RGB(10, 4, 4), RGB(10, 4, 4), RGB(10, 26, 15), RGB(24, 12, 18)},       -- главное окно
        {RGB(20, 14, 14), RGB(20, 14, 14), RGB(10, 26, 16), RGB(24, 12, 19)},   -- плавающие кнопки
        {RGB(22, 16, 16), RGB(22, 16, 16), RGB(14, 32, 20), RGB(32, 17, 25)},   -- область вкладок
        {RGB(25, 19, 19), RGB(25, 19, 19), RGB(20, 42, 25), RGB(40, 22, 30)},   -- карточки и вкладки
        {RGB(30, 20, 18), RGB(30, 20, 18), RGB(20, 42, 26), RGB(40, 22, 31)},
        {RGB(32, 24, 24), RGB(32, 24, 24), RGB(20, 42, 27), RGB(40, 22, 32)},
        {RGB(37, 32, 33), RGB(37, 32, 33), RGB(21, 42, 26), RGB(41, 22, 31)},
        {RGB(38, 29, 29), RGB(38, 29, 29), RGB(21, 43, 26), RGB(41, 23, 31)},
        {RGB(42, 31, 31), RGB(42, 31, 31), RGB(22, 43, 27), RGB(42, 23, 32)},
        {RGB(55, 42, 40), RGB(55, 42, 40), RGB(32, 62, 40), RGB(62, 36, 50)},
        {RGB(80, 65, 60), RGB(80, 65, 60), RGB(44, 78, 52), RGB(80, 50, 66)}
    }

    local function Recolor(obj, property)
        if property == "TextColor3" and obj:GetAttribute("Floating") then
            obj.TextColor3 = WHITE
            return
        end
        local color = obj[property]
        if color == BASE_ACCENT or color == SNOW_ACCENT or color == SUMMER_ACCENT or color == SPRING_ACCENT then
            if color ~= Orange then obj[property] = Orange end
            return
        end
        if property == "BackgroundColor3" and (color == SWITCH_BLUE or color == SWITCH_GREEN or color == SWITCH_PINK) then
            local wanted = theme == "summer" and SWITCH_GREEN or theme == "spring" and SWITCH_PINK or SWITCH_BLUE
            if color ~= wanted then obj[property] = wanted end
            return
        end
        local column = theme == "newyear" and 2 or theme == "summer" and 3 or theme == "spring" and 4 or 1
        for _, set in ipairs(PALETTE) do
            if color == set[1] or color == set[2] or color == set[3] or color == set[4] then
                if color ~= set[column] then obj[property] = set[column] end
                return
            end
        end
    end

    local function Paint(obj)
        if obj:IsA("UIStroke") then
            Recolor(obj, "Color")
        elseif obj:IsA("GuiObject") then
            Recolor(obj, "BackgroundColor3")
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                Recolor(obj, "TextColor3")
            end
            if obj:IsA("ScrollingFrame") then Recolor(obj, "ScrollBarImageColor3") end
        end
    end

    -- на белых кнопках текст делаем тёмным, иначе его не видно
    local function Contrast(button)
        if button:GetAttribute("Floating") then
            button.TextColor3 = WHITE
            return
        end
        local color = button.BackgroundColor3
        if (color == SNOW_ACCENT or color == SUMMER_ACCENT or color == SPRING_ACCENT) and button.BackgroundTransparency < 1 then
            button:SetAttribute("Darkened", true)
            button.TextColor3 = DARK
        elseif button:GetAttribute("Darkened") then
            button:SetAttribute("Darkened", nil)
            button.TextColor3 = WHITE
        end
    end

    local function Watch(obj)
        if not obj:IsA("TextButton") then return end
        obj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
            Recolor(obj, "BackgroundColor3") -- цвет, поставленный позже, тоже подгоняется под тему
            Contrast(obj)
        end)
        Contrast(obj)
    end

    Gui.DescendantAdded:Connect(function(obj)
        Paint(obj)
        Watch(obj)
        task.defer(Translate, obj)
    end)
    for _, obj in ipairs(Gui:GetDescendants()) do Watch(obj) end -- всё, что создано раньше

    -- украшения Хэллоуина
    local decorations = {}

    local function Blob(parent, x, y, w, h, color, rotation, radius)
        local part = New("Frame", parent, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h), BackgroundColor3 = color, BorderSizePixel = 0,
            Rotation = rotation or 0
        })
        New("UICorner", part, {CornerRadius = UDim.new(radius or 1, 0)})
        return part
    end

    -- тыква из округлых деталей: дольки, хвостик, светящиеся глаза и улыбка
    local function Pumpkin(parent, position, size)
        local box, Path = Icon(parent, size, position, Color3.fromRGB(255, 232, 90), math.max(size / 24, 1.2))
        local function Lobe(x, w, h)
            local lobe = Blob(box, x, 0.58, w, h, Color3.new(1, 1, 1))
            New("UIGradient", lobe, {Rotation = 90, Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 170, 50)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 82, 0))
            })})
            New("UIStroke", lobe, {Color = Color3.fromRGB(135, 52, 0), Thickness = 1})
        end
        Blob(box, 0.53, 0.17, 0.13, 0.24, Color3.fromRGB(70, 140, 55), 20, 0.35) -- хвостик
        Blob(box, 0.66, 0.19, 0.2, 0.09, Color3.fromRGB(95, 175, 70), -20)       -- листик
        Lobe(0.28, 0.5, 0.66)
        Lobe(0.72, 0.5, 0.66)
        Lobe(0.5, 0.56, 0.74)
        for _, x in ipairs({0.35, 0.65}) do -- глаза со свечением
            local eye = Blob(box, x, 0.5, 0.13, 0.13, Color3.fromRGB(255, 232, 90), 45, 0.2)
            New("UIStroke", eye, {Color = Color3.fromRGB(255, 205, 40), Thickness = 2, Transparency = 0.55})
        end
        Path({{6, 16}, {8.5, 18.5}, {10.5, 17}, {12, 19}, {13.5, 17}, {15.5, 18.5}, {18, 16}})
        box.ZIndex, box.Visible = 15, false
        table.insert(decorations, box)
        return box
    end

    -- настоящая паутина в углу: лучи из угла и провисающие нити между ними
    local function Web(position, size, flipX, flipY)
        local box, Path = Icon(Menu, size, position, Color3.fromRGB(215, 215, 225), 1)
        local function Point(angle, radius)
            local x = math.cos(math.rad(angle)) * radius
            local y = math.sin(math.rad(angle)) * radius
            return {flipX and 24 - x or x, flipY and 24 - y or y}
        end
        local angles = {0, 22, 45, 68, 90}
        for _, angle in ipairs(angles) do
            Path({Point(angle, 0), Point(angle, (angle == 0 or angle == 90) and 24 or 26)})
        end
        for _, radius in ipairs({6, 11, 16.5, 22}) do
            for i = 1, #angles - 1 do
                local middle = (angles[i] + angles[i + 1]) / 2
                Path({Point(angles[i], radius), Point(middle, radius * 0.86), Point(angles[i + 1], radius)})
            end
        end
        for _, line in ipairs(box:GetChildren()) do line.BackgroundTransparency = 0.5 end
        box.ZIndex, box.Visible = 15, false
        table.insert(decorations, box)
    end

    -- 7 пикселей отступа: угол окна скруглён, без отступа нити торчат наружу
    Web(UDim2.fromOffset(7 + 42, 7 + 42), 84, false, false)
    Web(UDim2.new(1, -(7 + 48), 1, -(7 + 48)), 96, true, true)
    Pumpkin(Menu, UDim2.new(0, 44, 1, -42), 68)
    Pumpkin(Open, UDim2.new(1, -10, 0, 6), 22)

    -- арбузная корка: неровные рваные полосы позади всего содержимого
    local Rind = New("CanvasGroup", Menu, {
        Name = "Rind", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, GroupTransparency = 0.25, Visible = false, ZIndex = 0
    })
    Corner(Rind, 18)
    local rindBuilt = false
    local function BuildRind() -- полосы рисуются только при первом включении Лета
        if rindBuilt then return end
        rindBuilt = true
        local seed = 41
        local function Random(low, high) -- свой генератор: рисунок всегда одинаковый
            seed = (seed * 1103515245 + 12345) % 2147483648
            return low + (seed / 2147483648) * (high - low)
        end
        local DEEP, MIDDLE = Color3.fromRGB(7, 62, 35), Color3.fromRGB(10, 78, 44)
        local function Segment(x1, y1, x2, y2, width, color, round)
            local dx, dy = x2 - x1, y2 - y1
            local part = New("Frame", Rind, {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2),
                Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + width * 0.6, width),
                Rotation = math.deg(math.atan2(dy, dx)),
                BackgroundColor3 = color, BorderSizePixel = 0
            })
            New("UICorner", part, {CornerRadius = UDim.new(0, round or math.floor(width * 0.35))})
            New("UIGradient", part, {Rotation = 90, Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 228, 220)),
                ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 228, 220))
            })})
        end
        -- {место по ширине, толщина}
        for _, stripe in ipairs({{30, 22}, {118, 13}, {206, 28}, {312, 16}, {408, 25}, {500, 11}, {566, 20}}) do
            local center, base = stripe[1], stripe[2]
            local x, y, drift, width = center, -10, 0, base
            while y < 480 do
                local nextY = y + Random(8, 14)
                drift = math.clamp(drift + Random(-4, 4), -13, 13)
                local nextX = center + drift + Random(-1.5, 1.5)
                -- толщина меняется плавно: полоса то сужается, то расплывается
                width = math.clamp(width + Random(-0.2, 0.2) * base, base * 0.5, base * 1.25)
                Segment(x, y, nextX, nextY, width, MIDDLE)
                -- рваные края: сужающиеся язычки, уходящие от полосы
                for _, side in ipairs({-1, 1}) do
                    if Random(0, 1) < 0.55 then
                        local fromX = nextX + side * width * 0.32
                        local length, fall = Random(3, 9) + base * 0.15, Random(-4, 9)
                        local midX, midY = fromX + side * length * 0.6, nextY + fall * 0.6
                        Segment(fromX, nextY, midX, midY, Random(5, 8), MIDDLE, 3)
                        Segment(midX, midY, fromX + side * length * 1.3, nextY + fall * 1.4,
                            Random(2, 3.5), MIDDLE, 2)
                    end
                end
                if Random(0, 1) < 0.2 then -- мелкие крапинки между полосами
                    local sx = nextX + (Random(0, 1) < 0.5 and -1 or 1) * (base * 0.5 + Random(8, 24))
                    Segment(sx, nextY, sx + Random(-2, 2), nextY + Random(2, 6), Random(2, 4), DEEP)
                end
                -- тёмная мраморность внутри полосы
                if Random(0, 1) < 0.3 then
                    local mx = nextX + Random(-0.2, 0.2) * width
                    Segment(mx, y, mx + Random(-4, 4), nextY, width * Random(0.2, 0.4), DEEP)
                end
                x, y = nextX, nextY
            end
        end
    end

    -- розово-белый градиент на рамке окна и кнопки открытия
    local frames = {}
    for _, target in ipairs({Menu, Open}) do
        local stroke = target:FindFirstChildOfClass("UIStroke")
        table.insert(frames, {stroke, New("UIGradient", stroke, {
            Rotation = 45, Enabled = false, Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 130, 185)),
                ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 130, 185))
            })
        })})
    end

    -- снег только внутри меню, нажатиям не мешает
    local Snow = New("Frame", Menu, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 16
    })
    local flakes = {}

    local function Dot(parent, size, transparency)
        local dot = New("Frame", parent, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(size, size), BackgroundColor3 = WHITE,
            BackgroundTransparency = transparency, BorderSizePixel = 0
        })
        New("UICorner", dot, {CornerRadius = UDim.new(1, 0)})
        return dot
    end

    for i = 1, 48 do
        local frame, size
        if i <= 10 then -- снежинки с лучами
            size = math.random(10, 18)
            local box, Path = Icon(Snow, size, UDim2.fromScale(0, 0), WHITE, 1)
            for _, angle in ipairs({0, 60, 120}) do
                local x, y = math.cos(math.rad(angle)) * 11, math.sin(math.rad(angle)) * 11
                Path({{12 - x, 12 - y}, {12 + x, 12 + y}})
            end
            local transparency = math.random(35, 65) / 100
            for _, line in ipairs(box:GetChildren()) do line.BackgroundTransparency = transparency end
            frame = box
        else -- мягкие полупрозрачные комочки разного размера
            size = math.random(3, 11)
            frame = Dot(Snow, size, math.random(45, 75) / 100)
            if size >= 7 then Dot(frame, math.floor(size / 2), 0.35) end
        end
        flakes[i] = {
            frame = frame, x = math.random(3, 97) / 100, y = math.random(),
            speed = 0.03 + size * 0.006, sway = math.random(8, 25) / 1000,
            phase = math.random() * 6, spin = i <= 10 and math.random(-40, 40) or 0
        }
    end

    local snowConnection
    snowConnection = RunService.Heartbeat:Connect(function(dt)
        if not Snow.Parent then snowConnection:Disconnect() return end
        if not (Snow.Visible and Menu.Visible) then return end
        Store.snow = (Store.snow or 0) + dt
        if Store.snow < 1 / 30 then return end -- снег 30 раз в секунду
        dt, Store.snow = Store.snow, 0
        for _, flake in ipairs(flakes) do
            flake.y += flake.speed * dt
            if flake.y > 0.97 then flake.y, flake.x = 0.02, math.random(3, 97) / 100 end
            flake.frame.Position = UDim2.fromScale(
                flake.x + math.sin(os.clock() + flake.phase) * flake.sway, flake.y)
            flake.frame.Rotation += flake.spin * dt
        end
    end)

    local function ApplyTheme(value)
        theme = value
        -- меняем сам акцентный цвет, поэтому новые элементы тоже получают его
        Orange = value == "newyear" and SNOW_ACCENT or value == "summer" and SUMMER_ACCENT
            or value == "spring" and SPRING_ACCENT or BASE_ACCENT
        Store.switchColor = value == "summer" and SWITCH_GREEN or value == "spring" and SWITCH_PINK or SWITCH_BLUE
        if value == "summer" then BuildRind() end
        Rind.Visible = value == "summer"
        Content.BackgroundTransparency = value == "summer" and 0.45 or 0 -- полосы видны сквозь панель
        for _, obj in ipairs(Gui:GetDescendants()) do Paint(obj) end
        for _, item in ipairs(decorations) do item.Visible = value == "halloween" end
        Snow.Visible = value == "newyear"
        for _, pair in ipairs(frames) do
            local stroke, gradient = pair[1], pair[2]
            gradient.Enabled = value == "spring"
            -- под градиентом обводка белая, иначе цвета смешаются
            stroke.Color = value == "spring" and WHITE or Orange
        end
    end

    local function ApplyLanguage(value)
        uiLang = value
        for _, obj in ipairs(Gui:GetDescendants()) do Translate(obj) end
        UpdateServerOnline()
    end

    local function ChoiceRow(y, text, options, current, onPick)
        local row = New("Frame", SettingsPage, {
            Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, 42),
            BackgroundColor3 = Color3.fromRGB(38, 29, 29),
            BackgroundTransparency = 0.1, BorderSizePixel = 0
        })
        Corner(row, 21)
        New("TextLabel", row, {
            Position = UDim2.fromOffset(18, 0), Size = UDim2.fromOffset(80, 42),
            BackgroundTransparency = 1, Text = text,
            TextColor3 = Color3.fromRGB(240, 235, 235), TextSize = 12,
            Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
        })
        local buttons = {}
        -- с четырьмя вариантами кнопки уже, чтобы не наезжать на подпись
        local width, step = 84, 90
        if #options > 4 then width, step = 58, 61
        elseif #options > 3 then width, step = 66, 70 end
        local function Highlight(selected)
            for code, button in pairs(buttons) do
                Tween(button, 0.2, {BackgroundColor3 = code == selected
                    and Orange or Color3.fromRGB(75, 75, 80)})
            end
        end
        for i, option in ipairs(options) do
            local code = option[1]
            local button = New("TextButton", row, {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -8 - (#options - i) * step, 0.5, 0),
                Size = UDim2.fromOffset(width, 27), BorderSizePixel = 0, Text = option[2],
                BackgroundColor3 = Color3.fromRGB(75, 75, 80), TextColor3 = WHITE,
                TextSize = 11, Font = Enum.Font.GothamBold, AutoButtonColor = false
            })
            Corner(button, 14)
            if #options > 4 then -- узкие кнопки: длинное слово само уменьшится
                button.TextScaled = true
                New("UITextSizeConstraint", button, {MaxTextSize = 10, MinTextSize = 7})
            end
            buttons[code] = button
            button.Activated:Connect(function()
                current = code
                onPick(code) -- сначала тема, потом подсветка новым цветом
                Highlight(code)
            end)
        end
        Highlight(current)
        Store.add("choice:" .. text, function() return current end, function(code)
            if buttons[code] and code ~= current then
                current = code
                onPick(code)
                Highlight(code)
            end
        end)
    end

    -- графика: базовая / низкая (больше FPS) / красивая
    local Lighting = game:GetService("Lighting")
    local saved, added, watcher = {}, {}, nil

    local function Change(object, property, value)
        saved[object] = saved[object] or {}
        if saved[object][property] == nil then saved[object][property] = object[property] end
        object[property] = value
    end

    local function Simplify(object)
        if object:IsA("BasePart") then
            Change(object, "Material", Enum.Material.SmoothPlastic)
            Change(object, "CastShadow", false)
            Change(object, "Reflectance", 0)
        elseif object:IsA("ParticleEmitter") or object:IsA("Trail")
            or object:IsA("Smoke") or object:IsA("Fire") or object:IsA("Sparkles")
            or object:IsA("PostEffect") then
            Change(object, "Enabled", false)
        end
    end

    local function RestoreGraphics()
        if watcher then watcher:Disconnect() watcher = nil end
        for object, properties in pairs(saved) do
            for property, value in pairs(properties) do
                pcall(function() object[property] = value end)
            end
        end
        table.clear(saved)
        for _, effect in ipairs(added) do effect:Destroy() end
        table.clear(added)
    end

    local function ApplyGraphics(mode)
        RestoreGraphics()
        if mode == "low" then
            Change(Lighting, "GlobalShadows", false)
            for _, object in ipairs(Lighting:GetChildren()) do pcall(Simplify, object) end
            for _, object in ipairs(workspace:GetDescendants()) do pcall(Simplify, object) end
            watcher = workspace.DescendantAdded:Connect(function(object) pcall(Simplify, object) end)
        elseif mode == "high" then
            Change(Lighting, "GlobalShadows", true)
            table.insert(added, New("BloomEffect", Lighting, {Intensity = 0.45, Size = 24, Threshold = 1.1}))
            table.insert(added, New("ColorCorrectionEffect", Lighting, {
                Saturation = 0.18, Contrast = 0.1, Brightness = 0.01
            }))
            table.insert(added, New("SunRaysEffect", Lighting, {Intensity = 0.08, Spread = 0.8}))
        end
    end
    Gui.Destroying:Connect(RestoreGraphics)

    Store.decor = Pumpkin
    Store.repaint = function() ApplyTheme(theme) end

    ChoiceRow(48, "Language", {{"en", "English"}, {"ru", "Русский"}}, "en", ApplyLanguage)
    ChoiceRow(96, "Theme",
        {{"default", "Default"}, {"halloween", "Halloween"}, {"newyear", "New Year"}, {"summer", "Summer"}, {"spring", "Spring"}},
        "default", ApplyTheme)
    ChoiceRow(144, "Graphics",
        {{"default", "Default"}, {"low", "Low"}, {"high", "High"}},
        "default", ApplyGraphics)

    -- запоминаем английские тексты и обводки у всего, что уже создано
    for _, obj in ipairs(Gui:GetDescendants()) do
        Watch(obj)
        Translate(obj)
    end
end

-- БЫСТРЫЕ КНОПКИ ON/OFF и свободный размер (в своей функции, чтобы не тратить локальные переменные)
;(function()
    CreateIPhoneToggle(ButtonsPage, "Free Size", 288, function(value)
        Store.freeSize = value
        Notify(value and T("Свободный размер включён", "Free Size enabled")
            or T("Свободный размер выключен", "Free Size disabled"))
    end)

    local quick = {}

    -- имя рычажка, надпись на кнопке, место на экране
    local function Quick(name, label, x, y, menuY)
        local item = Store.items["toggle:" .. name]
        local button = New("TextButton", Gui, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, x, 1, y),
            Size = UDim2.fromOffset(70, 70), BackgroundColor3 = Color3.fromRGB(20, 14, 14),
            BackgroundTransparency = 0.15, BorderSizePixel = 0, Text = label .. "\nOFF",
            TextColor3 = Color3.new(1, 1, 1), TextSize = buttonTextSize, Font = Enum.Font.GothamBold,
            AutoButtonColor = false, Visible = false, ZIndex = 0
        })
        Corner(button, 18)
        local stroke = New("UIStroke", button, {
            Color = Orange, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        })
        Store.decor(button, UDim2.new(1, -10, 0, 8), 20) -- видна только в Хэллоуин

        local pressedAt = button.Position
        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                pressedAt = button.Position
            end
        end)
        Drag(button, button, true)
        MakeResizable(button)

        local shownState, shownAccent
        local function Refresh()
            local on = item.get()
            if on == shownState and Orange == shownAccent then return end
            shownState, shownAccent = on, Orange
            button.Text = label .. (on and "\nON" or "\nOFF")
            button.TextColor3 = Color3.new(1, 1, 1)
            stroke.Color = Orange
        end
        table.insert(quick, Refresh)

        button.Activated:Connect(function()
            -- если кнопку перетаскивали, функцию не переключаем
            if math.abs(button.Position.X.Offset - pressedAt.X.Offset) > 8
            or math.abs(button.Position.Y.Offset - pressedAt.Y.Offset) > 8 then return end
            item.set(not item.get()) -- тот же рычажок, что и в меню
            Refresh()
        end)

        CreateIPhoneToggle(ButtonsPage, name .. " Button", menuY, function(value)
            button.Visible = value
        end)
    end

    Quick("Anti Fling", "FLING", -195, -145, 336)
    Quick("Stretch", "STRETCH", -275, -145, 384)
    Quick("FOV", "FOV", -355, -145, 432)
    Quick("No Fog", "NO FOG", -195, -225, 480)
    Quick("Fog", "FOG", -275, -225, 528)
    Quick("Custom Shift", "SHIFT", -355, -225, 576)

    local refreshed = 0
    local connection = RunService.Heartbeat:Connect(function()
        if os.clock() - refreshed < 0.3 then return end
        refreshed = os.clock()
        for _, refresh in ipairs(quick) do refresh() end
    end)
    Gui.Destroying:Connect(function() connection:Disconnect() end)

    -- место и размер всех экранных кнопок (Bomb Jump, Flick, Wall Hop и быстрых)
    local count = 0
    for _, dot in ipairs(resizeDots) do
        local button = dot.Parent
        local key = button:GetAttribute("SaveKey")
        if not key then
            count += 1
            key = count
        end
        local scale = button:FindFirstChildOfClass("UIScale")
        Store.add("button:" .. key, function()
            local p = button.Position
            return {p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset,
                button.Size.X.Offset, button.Size.Y.Offset, scale.Scale}
        end, function(data)
            if type(data) ~= "table" then return end
            for i = 1, 7 do
                if type(data[i]) ~= "number" then return end
            end
            button.Position = UDim2.new(data[1], data[2], data[3], data[4])
            button.Size = UDim2.fromOffset(math.clamp(data[5], 45, 220), math.clamp(data[6], 45, 220))
            scale.Scale = math.clamp(data[7], 0.6, 1.7)
        end)
    end

    -- кнопки появились после ползунков, поэтому сразу даём им тот же замок
    if buttonsLocked then
        for _, dot in ipairs(resizeDots) do dot.Visible = false end
    end
end)()

-- СОХРАНЕНИЕ И АВТОЗАПУСК (в своей функции, чтобы не тратить локальные переменные хаба)
;(function()
    local FILE = "FrutyHub_Config.json"
    local LOAD_CODE = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/tatik777/MyScript/main/checking"))()'
    local Http = game:GetService("HttpService")
    local saveOn, rejoinOn, lastSaved = false, false, nil
    local stored = {} -- настройки из файла

    local function Write()
        pcall(function()
            if saveOn then
                for _, key in ipairs(Store.order) do
                    local ok, value = pcall(Store.items[key].get)
                    if ok and value ~= nil then stored[key] = value end
                end
            end
            local encoded = Http:JSONEncode({SaveConfig = saveOn, AutoRejoin = rejoinOn, Settings = stored})
            if encoded ~= lastSaved then
                writefile(FILE, encoded)
                lastSaved = encoded
            end
        end)
    end

    local data
    pcall(function()
        if isfile(FILE) then data = Http:JSONDecode(readfile(FILE)) end
    end)
    if type(data) ~= "table" then data = {} end
    if type(data.Settings) == "table" then stored = data.Settings end

    local ready = false -- пока идёт загрузка, файл не перезаписываем
    local function Changed()
        if ready then Write() end
    end

    CreateIPhoneToggle(SettingsPage, "Save Config", 240, function(value)
        saveOn = value
        if value and ready and type(writefile) ~= "function" then
            Notify(T("Запускатор не умеет сохранять файлы", "Your executor cannot save files"), true)
        end
        Changed()
    end, data.SaveConfig == true)

    local function Queue()
        local queue = (syn and syn.queue_on_teleport) or queue_on_teleport
        if type(queue) ~= "function" then return false end
        return pcall(queue, LOAD_CODE)
    end

    CreateIPhoneToggle(SettingsPage, "Auto Rejoin Load", 288, function(value)
        rejoinOn = value
        if value and ready and type((syn and syn.queue_on_teleport) or queue_on_teleport) ~= "function" then
            Notify(T("Запускатор не поддерживает автозапуск", "Auto load is not supported"), true)
        end
        Changed()
    end, data.AutoRejoin == true)
    saveOn, rejoinOn = data.SaveConfig == true, data.AutoRejoin == true

    local queued = false
    pcall(function()
        LocalPlayer.OnTeleport:Connect(function(state)
            if state == Enum.TeleportState.Failed then
                queued = false
            else
                Write() -- последнее сохранение перед телепортом
                if rejoinOn and not queued then queued = Queue() end
            end
        end)
    end)

    local function Load(key)
        if stored[key] == nil or not Store.items[key] then return end
        local ok, message = pcall(Store.items[key].set, stored[key])
        if not ok then warn("FrutyHub config " .. key .. ": " .. tostring(message)) end
    end

    if saveOn then
        Store.loading = true
        Load("choice:Theme") -- тема первой, чтобы всё дальше красилось уже в её цвет
        for _, toggles in ipairs({false, true}) do -- потом значения, потом рычажки
            for _, key in ipairs(Store.order) do
                if key ~= "choice:Theme" and (key:sub(1, 7) == "toggle:") == toggles then
                    Load(key)
                end
            end
        end
        Store.repaint()
        Store.loading = false
        ResetNotify()
        Open.Visible = not menuOpen

        -- ещё раз, когда Roblox достроит интерфейс и закончатся анимации цвета
        task.delay(0.6, function()
            if not Gui.Parent then return end
            for _, key in ipairs(Store.order) do
                if key == "font" or key == "slider:Text Size" or key == "slider:Radius"
                or key == "slider:Transparency" or key:sub(1, 7) == "button:" then
                    local ok, value = pcall(Store.items[key].get)
                    -- берём то, что стоит сейчас: пользователь мог уже что-то поменять
                    if ok then
                        if key == "font" then value = stored.font or value end
                        pcall(Store.items[key].set, value)
                    end
                end
            end
            task.delay(0.3, Store.repaint)
        end)
    end
    ready = true

    -- без фонового цикла: сохраняем только после действия в самом хабе
    local ticket = 0
    local function SaveSoon()
        if not (ready and saveOn) then return end
        ticket += 1
        local mine = ticket
        task.delay(0.35, function() -- даём рычажку или кнопке закончить изменение
            if mine == ticket and Gui.Parent then Write() end
        end)
    end

    local presses = setmetatable({}, {__mode = "k"}) -- нажатия, начатые на хабе, а не в игре
    local function Watch(obj)
        if obj:IsA("TextBox") then
            obj.FocusLost:Connect(SaveSoon)
        elseif obj:IsA("GuiButton") then
            obj.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 then
                    presses[input] = true
                end
            end)
        end
    end
    for _, obj in ipairs(Gui:GetDescendants()) do Watch(obj) end
    local addedConnection = Gui.DescendantAdded:Connect(Watch)

    -- палец отпущен: переключили рычажок, отпустили ползунок, перетащили или изменили кнопку
    local releaseConnection = UIS.InputEnded:Connect(function(input)
        if presses[input] then
            presses[input] = nil
            SaveSoon()
        end
    end)
    Gui.Destroying:Connect(function()
        addedConnection:Disconnect()
        releaseConnection:Disconnect()
    end)
end)()

Notify(T("Скрипт запущен", "Script loaded"))
