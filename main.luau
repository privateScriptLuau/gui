-- NovaLib GUI Framework
-- Fluent/Rayfield-Style In-Game GUI für Roblox
-- Nutzung: loadstring(game:HttpGet("..."))()

local NovaLib = {}
NovaLib.__index = NovaLib

-- Services
local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local LocalPlayer      = Players.LocalPlayer
local PlayerGui        = LocalPlayer:WaitForChild("PlayerGui")

-- Farben / Theme
local Theme = {
    Background     = Color3.fromRGB(17, 17, 20),
    BackgroundDark = Color3.fromRGB(13, 13, 16),
    Surface        = Color3.fromRGB(22, 22, 28),
    Border         = Color3.fromRGB(40, 40, 55),
    Accent         = Color3.fromRGB(124, 110, 230),
    AccentLight    = Color3.fromRGB(160, 140, 244),
    Text           = Color3.fromRGB(200, 200, 216),
    TextMuted      = Color3.fromRGB(90, 90, 110),
    ToggleOn       = Color3.fromRGB(101, 84, 212),
    ToggleOff      = Color3.fromRGB(35, 35, 48),
    Success        = Color3.fromRGB(60, 200, 120),
    Danger         = Color3.fromRGB(220, 80, 80),
}

-- Hilfsfunktionen
local function tween(obj, props, t, style, dir)
    local info = TweenInfo.new(t or 0.15, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    TweenService:Create(obj, info, props):Play()
end

local function makeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function makePadding(parent, top, right, bottom, left)
    local p = Instance.new("UIPadding")
    p.PaddingTop    = UDim.new(0, top    or 8)
    p.PaddingRight  = UDim.new(0, right  or 10)
    p.PaddingBottom = UDim.new(0, bottom or 8)
    p.PaddingLeft   = UDim.new(0, left   or 10)
    p.Parent = parent
    return p
end

local function makeStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color     = color or Theme.Border
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function makeLabel(parent, text, size, color, weight)
    local l = Instance.new("TextLabel")
    l.Text              = text
    l.TextSize          = size or 13
    l.TextColor3        = color or Theme.Text
    l.Font              = weight or Enum.Font.GothamMedium
    l.BackgroundTransparency = 1
    l.AutomaticSize     = Enum.AutomaticSize.XY
    l.TextXAlignment    = Enum.TextXAlignment.Left
    l.Parent            = parent
    return l
end

-- Notification System
function NovaLib:Notify(title, description, duration)
    duration = duration or 3
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "NovaNotif"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = PlayerGui

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 220, 0, 0)
    Frame.Position = UDim2.new(1, -230, 0, 20)
    Frame.AutomaticSize = Enum.AutomaticSize.Y
    Frame.BackgroundColor3 = Theme.BackgroundDark
    Frame.BackgroundTransparency = 0.05
    Frame.Parent = ScreenGui
    makeCorner(Frame, 8)
    makeStroke(Frame)
    makePadding(Frame, 10, 12, 10, 12)

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 4)
    Layout.Parent = Frame

    local AccentBar = Instance.new("Frame")
    AccentBar.Size = UDim2.new(0, 3, 1, 0)
    AccentBar.Position = UDim2.new(0, 0, 0, 0)
    AccentBar.BackgroundColor3 = Theme.Accent
    AccentBar.Parent = Frame
    makeCorner(AccentBar, 2)

    makeLabel(Frame, title, 13, Theme.Text, Enum.Font.GothamBold)
    if description then
        makeLabel(Frame, description, 11, Theme.TextMuted, Enum.Font.Gotham)
    end

    local ProgressBg = Instance.new("Frame")
    ProgressBg.Size = UDim2.new(1, 0, 0, 2)
    ProgressBg.BackgroundColor3 = Theme.Border
    ProgressBg.Parent = Frame
    makeCorner(ProgressBg, 2)

    local Progress = Instance.new("Frame")
    Progress.Size = UDim2.new(1, 0, 1, 0)
    Progress.BackgroundColor3 = Theme.Accent
    Progress.Parent = ProgressBg
    makeCorner(Progress, 2)

    tween(Progress, {Size = UDim2.new(0, 0, 1, 0)}, duration, Enum.EasingStyle.Linear)

    task.delay(duration, function()
        tween(Frame, {Position = UDim2.new(1, 20, 0, 20)}, 0.3)
        task.wait(0.35)
        ScreenGui:Destroy()
    end)
end

-- Hauptfenster erstellen
function NovaLib:CreateWindow(config)
    config = config or {}
    local title   = config.Title   or "NovaLib"
    local size    = config.Size    or UDim2.new(0, 320, 0, 420)
    local keybind = config.Keybind or Enum.KeyCode.RightShift

    local Window = {}
    Window.Tabs = {}
    Window.ActiveTab = nil

    -- ScreenGui
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "NovaLib_" .. title
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = PlayerGui

    -- Hauptframe
    local MainFrame = Instance.new("Frame")
    MainFrame.Size = size
    MainFrame.Position = UDim2.new(0.5, -size.X.Offset/2, 0.5, -size.Y.Offset/2)
    MainFrame.BackgroundColor3 = Theme.Background
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui
    makeCorner(MainFrame, 10)
    makeStroke(MainFrame)

    -- Titlebar
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 38)
    TitleBar.BackgroundColor3 = Theme.BackgroundDark
    TitleBar.Parent = MainFrame
    makeStroke(TitleBar)

    local TitleLayout = Instance.new("UIListLayout")
    TitleLayout.FillDirection = Enum.FillDirection.Horizontal
    TitleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    TitleLayout.Padding = UDim.new(0, 8)
    TitleLayout.Parent = TitleBar
    makePadding(TitleBar, 0, 12, 0, 12)

    local IconFrame = Instance.new("Frame")
    IconFrame.Size = UDim2.new(0, 22, 0, 22)
    IconFrame.BackgroundColor3 = Theme.Accent
    IconFrame.Parent = TitleBar
    makeCorner(IconFrame, 5)
    local IconLabel = Instance.new("TextLabel")
    IconLabel.Text = string.upper(string.sub(title, 1, 1))
    IconLabel.Size = UDim2.new(1, 0, 1, 0)
    IconLabel.TextSize = 12
    IconLabel.Font = Enum.Font.GothamBold
    IconLabel.TextColor3 = Color3.new(1,1,1)
    IconLabel.BackgroundTransparency = 1
    IconLabel.Parent = IconFrame

    makeLabel(TitleBar, title, 13, Theme.Text, Enum.Font.GothamBold)

    -- Close Button
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 20, 0, 20)
    CloseBtn.Position = UDim2.new(1, -30, 0.5, -10)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 80, 80)
    CloseBtn.BackgroundTransparency = 0.7
    CloseBtn.Text = "✕"
    CloseBtn.TextSize = 10
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextColor3 = Color3.fromRGB(220, 80, 80)
    CloseBtn.Parent = MainFrame
    makeCorner(CloseBtn, 10)
    CloseBtn.MouseButton1Click:Connect(function()
        tween(MainFrame, {Size = UDim2.new(0, size.X.Offset, 0, 0)}, 0.2)
        task.wait(0.22)
        ScreenGui:Destroy()
    end)

    -- Tab Bar
    local TabBar = Instance.new("Frame")
    TabBar.Size = UDim2.new(1, 0, 0, 34)
    TabBar.Position = UDim2.new(0, 0, 0, 38)
    TabBar.BackgroundColor3 = Theme.BackgroundDark
    TabBar.Parent = MainFrame

    local TabLayout = Instance.new("UIListLayout")
    TabLayout.FillDirection = Enum.FillDirection.Horizontal
    TabLayout.Parent = TabBar

    -- Content Area
    local ContentFrame = Instance.new("Frame")
    ContentFrame.Size = UDim2.new(1, 0, 1, -72)
    ContentFrame.Position = UDim2.new(0, 0, 0, 72)
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.Parent = MainFrame

    -- Draggable
    do
        local dragging, dragStart, startPos = false, nil, nil
        TitleBar.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                dragStart = inp.Position
                startPos = MainFrame.Position
            end
        end)
        UserInputService.InputChanged:Connect(function(inp)
            if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = inp.Position - dragStart
                MainFrame.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end)
        UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
    end

    -- Keybind Toggle
    UserInputService.InputBegan:Connect(function(inp, gp)
        if not gp and inp.KeyCode == keybind then
            MainFrame.Visible = not MainFrame.Visible
        end
    end)

    -- Tab erstellen
    function Window:AddTab(tabName)
        local Tab = {}
        Tab.Name = tabName

        local TabBtn = Instance.new("TextButton")
        TabBtn.Size = UDim2.new(0, 80, 1, 0)
        TabBtn.BackgroundTransparency = 1
        TabBtn.Text = tabName
        TabBtn.TextSize = 11
        TabBtn.Font = Enum.Font.GothamMedium
        TabBtn.TextColor3 = Theme.TextMuted
        TabBtn.Parent = TabBar

        local TabUnderline = Instance.new("Frame")
        TabUnderline.Size = UDim2.new(0, 0, 0, 2)
        TabUnderline.Position = UDim2.new(0.5, 0, 1, -2)
        TabUnderline.AnchorPoint = Vector2.new(0.5, 0)
        TabUnderline.BackgroundColor3 = Theme.Accent
        TabUnderline.Parent = TabBtn

        -- Scroll Frame für Tab-Inhalt
        local TabScroll = Instance.new("ScrollingFrame")
        TabScroll.Size = UDim2.new(1, 0, 1, 0)
        TabScroll.BackgroundTransparency = 1
        TabScroll.ScrollBarThickness = 3
        TabScroll.ScrollBarImageColor3 = Theme.Border
        TabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        TabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        TabScroll.Visible = false
        TabScroll.Parent = ContentFrame

        local ItemLayout = Instance.new("UIListLayout")
        ItemLayout.Padding = UDim.new(0, 5)
        ItemLayout.SortOrder = Enum.SortOrder.LayoutOrder
        ItemLayout.Parent = TabScroll
        makePadding(TabScroll, 8, 10, 8, 10)

        Tab.Frame = TabScroll

        -- Tab aktivieren
        local function activateTab()
            for _, t in ipairs(Window.Tabs) do
                t.Frame.Visible = false
                tween(t.Button, {TextColor3 = Theme.TextMuted}, 0.15)
                tween(t.Underline, {Size = UDim2.new(0, 0, 0, 2), Position = UDim2.new(0.5, 0, 1, -2)}, 0.15)
            end
            TabScroll.Visible = true
            tween(TabBtn, {TextColor3 = Theme.AccentLight}, 0.15)
            tween(TabUnderline, {Size = UDim2.new(0.7, 0, 0, 2), Position = UDim2.new(0.15, 0, 1, -2)}, 0.15)
            Window.ActiveTab = Tab
        end

        Tab.Button    = TabBtn
        Tab.Underline = TabUnderline
        Tab.Activate  = activateTab

        TabBtn.MouseButton1Click:Connect(activateTab)

        if #Window.Tabs == 0 then
            activateTab()
        end

        table.insert(Window.Tabs, Tab)

        -- Section Label
        function Tab:AddSection(name)
            local SectionLabel = Instance.new("TextLabel")
            SectionLabel.Size = UDim2.new(1, 0, 0, 20)
            SectionLabel.BackgroundTransparency = 1
            SectionLabel.Text = string.upper(name)
            SectionLabel.TextSize = 10
            SectionLabel.Font = Enum.Font.GothamBold
            SectionLabel.TextColor3 = Theme.TextMuted
            SectionLabel.TextXAlignment = Enum.TextXAlignment.Left
            SectionLabel.LayoutOrder = #TabScroll:GetChildren()
            SectionLabel.Parent = TabScroll
        end

        -- Toggle
        function Tab:AddToggle(config)
            config = config or {}
            local toggleName = config.Name     or "Toggle"
            local desc       = config.Desc     or ""
            local default    = config.Default  or false
            local callback   = config.Callback or function() end

            local isOn = default

            local Row = Instance.new("Frame")
            Row.Size = UDim2.new(1, 0, 0, desc ~= "" and 46 or 34)
            Row.BackgroundColor3 = Theme.Surface
            Row.LayoutOrder = #TabScroll:GetChildren()
            Row.Parent = TabScroll
            makeCorner(Row, 6)
            makeStroke(Row)
            makePadding(Row, 8, 10, 8, 10)

            local RowLayout = Instance.new("UIListLayout")
            RowLayout.FillDirection = Enum.FillDirection.Horizontal
            RowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            RowLayout.Parent = Row

            local TextBlock = Instance.new("Frame")
            TextBlock.Size = UDim2.new(1, -44, 1, 0)
            TextBlock.BackgroundTransparency = 1
            TextBlock.Parent = Row

            local TBLayout = Instance.new("UIListLayout")
            TBLayout.Parent = TextBlock

            makeLabel(TextBlock, toggleName, 12, Theme.Text, Enum.Font.GothamMedium)
            if desc ~= "" then
                makeLabel(TextBlock, desc, 10, Theme.TextMuted, Enum.Font.Gotham)
            end

            local ToggleBg = Instance.new("Frame")
            ToggleBg.Size = UDim2.new(0, 36, 0, 20)
            ToggleBg.BackgroundColor3 = isOn and Theme.ToggleOn or Theme.ToggleOff
            ToggleBg.Parent = Row
            makeCorner(ToggleBg, 10)

            local ToggleCircle = Instance.new("Frame")
            ToggleCircle.Size = UDim2.new(0, 14, 0, 14)
            ToggleCircle.Position = isOn and UDim2.new(0, 19, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
            ToggleCircle.BackgroundColor3 = Color3.new(1,1,1)
            ToggleCircle.Parent = ToggleBg
            makeCorner(ToggleCircle, 7)

            local ClickArea = Instance.new("TextButton")
            ClickArea.Size = UDim2.new(1, 0, 1, 0)
            ClickArea.BackgroundTransparency = 1
            ClickArea.Text = ""
            ClickArea.Parent = Row

            ClickArea.MouseButton1Click:Connect(function()
                isOn = not isOn
                tween(ToggleBg, {BackgroundColor3 = isOn and Theme.ToggleOn or Theme.ToggleOff}, 0.15)
                tween(ToggleCircle, {Position = isOn and UDim2.new(0, 19, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)}, 0.15)
                callback(isOn)
            end)

            return {
                SetValue = function(val)
                    isOn = val
                    tween(ToggleBg, {BackgroundColor3 = isOn and Theme.ToggleOn or Theme.ToggleOff}, 0.15)
                    tween(ToggleCircle, {Position = isOn and UDim2.new(0, 19, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)}, 0.15)
                    callback(isOn)
                end
            }
        end

        -- Slider
        function Tab:AddSlider(config)
            config = config or {}
            local sliderName = config.Name     or "Slider"
            local min        = config.Min      or 0
            local max        = config.Max      or 100
            local default    = config.Default  or min
            local suffix     = config.Suffix   or ""
            local callback   = config.Callback or function() end

            local currentVal = math.clamp(default, min, max)

            local Row = Instance.new("Frame")
            Row.Size = UDim2.new(1, 0, 0, 52)
            Row.BackgroundColor3 = Theme.Surface
            Row.LayoutOrder = #TabScroll:GetChildren()
            Row.Parent = TabScroll
            makeCorner(Row, 6)
            makeStroke(Row)
            makePadding(Row, 8, 10, 8, 10)

            local RowLayout = Instance.new("UIListLayout")
            RowLayout.Padding = UDim.new(0, 6)
            RowLayout.Parent = Row

            local TopRow = Instance.new("Frame")
            TopRow.Size = UDim2.new(1, 0, 0, 16)
            TopRow.BackgroundTransparency = 1
            TopRow.Parent = Row

            local TopLayout = Instance.new("UIListLayout")
            TopLayout.FillDirection = Enum.FillDirection.Horizontal
            TopLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
            TopLayout.Parent = TopRow

            makeLabel(TopRow, sliderName, 12, Theme.Text, Enum.Font.GothamMedium)

            local ValLabel = makeLabel(TopRow, tostring(currentVal) .. suffix, 11, Theme.AccentLight, Enum.Font.GothamMedium)
            ValLabel.TextXAlignment = Enum.TextXAlignment.Right

            local TrackBg = Instance.new("Frame")
            TrackBg.Size = UDim2.new(1, 0, 0, 4)
            TrackBg.BackgroundColor3 = Theme.ToggleOff
            TrackBg.Parent = Row
            makeCorner(TrackBg, 2)

            local TrackFill = Instance.new("Frame")
            TrackFill.Size = UDim2.new((currentVal - min) / (max - min), 0, 1, 0)
            TrackFill.BackgroundColor3 = Theme.Accent
            TrackFill.Parent = TrackBg
            makeCorner(TrackFill, 2)

            local Thumb = Instance.new("Frame")
            Thumb.Size = UDim2.new(0, 14, 0, 14)
            Thumb.Position = UDim2.new((currentVal - min) / (max - min), -7, 0.5, -7)
            Thumb.BackgroundColor3 = Color3.new(1,1,1)
            Thumb.Parent = TrackBg
            makeCorner(Thumb, 7)

            local dragging = false
            local DragArea = Instance.new("TextButton")
            DragArea.Size = UDim2.new(1, 0, 0, 20)
            DragArea.Position = UDim2.new(0, 0, 0.5, -10)
            DragArea.BackgroundTransparency = 1
            DragArea.Text = ""
            DragArea.Parent = TrackBg

            local function updateSlider(x)
                local rel = math.clamp((x - TrackBg.AbsolutePosition.X) / TrackBg.AbsoluteSize.X, 0, 1)
                currentVal = math.floor(min + rel * (max - min))
                ValLabel.Text = tostring(currentVal) .. suffix
                TrackFill.Size = UDim2.new(rel, 0, 1, 0)
                Thumb.Position = UDim2.new(rel, -7, 0.5, -7)
                callback(currentVal)
            end

            DragArea.MouseButton1Down:Connect(function() dragging = true end)
            UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
            end)
            UserInputService.InputChanged:Connect(function(inp)
                if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
                    updateSlider(inp.Position.X)
                end
            end)
            DragArea.MouseButton1Down:Connect(function(x, y)
                updateSlider(UserInputService:GetMouseLocation().X)
            end)
        end

        -- Button
        function Tab:AddButton(config)
            config = config or {}
            local btnName  = config.Name     or "Button"
            local callback = config.Callback or function() end

            local Btn = Instance.new("TextButton")
            Btn.Size = UDim2.new(1, 0, 0, 34)
            Btn.BackgroundColor3 = Theme.Surface
            Btn.Text = btnName
            Btn.TextSize = 12
            Btn.Font = Enum.Font.GothamBold
            Btn.TextColor3 = Theme.AccentLight
            Btn.LayoutOrder = #TabScroll:GetChildren()
            Btn.Parent = TabScroll
            makeCorner(Btn, 6)
            makeStroke(Btn, Theme.Accent, 1)

            Btn.MouseEnter:Connect(function()
                tween(Btn, {BackgroundColor3 = Color3.fromRGB(30, 28, 50)}, 0.12)
            end)
            Btn.MouseLeave:Connect(function()
                tween(Btn, {BackgroundColor3 = Theme.Surface}, 0.12)
            end)
            Btn.MouseButton1Click:Connect(function()
                tween(Btn, {BackgroundColor3 = Theme.Accent}, 0.08)
                task.wait(0.1)
                tween(Btn, {BackgroundColor3 = Theme.Surface}, 0.15)
                callback()
            end)
        end

        -- Dropdown
        function Tab:AddDropdown(config)
            config = config or {}
            local ddName   = config.Name     or "Dropdown"
            local options  = config.Options  or {}
            local default  = config.Default  or options[1] or "Select..."
            local callback = config.Callback or function() end

            local selected = default
            local open = false

            local Container = Instance.new("Frame")
            Container.Size = UDim2.new(1, 0, 0, 34)
            Container.BackgroundColor3 = Theme.Surface
            Container.ClipsDescendants = false
            Container.LayoutOrder = #TabScroll:GetChildren()
            Container.ZIndex = 10
            Container.Parent = TabScroll
            makeCorner(Container, 6)
            makeStroke(Container)

            local HeaderBtn = Instance.new("TextButton")
            HeaderBtn.Size = UDim2.new(1, 0, 0, 34)
            HeaderBtn.BackgroundTransparency = 1
            HeaderBtn.Text = ""
            HeaderBtn.Parent = Container

            local HeaderLayout = Instance.new("UIListLayout")
            HeaderLayout.FillDirection = Enum.FillDirection.Horizontal
            HeaderLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            HeaderLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
            HeaderLayout.Padding = UDim.new(0, 8)
            HeaderLayout.Parent = HeaderBtn
            makePadding(HeaderBtn, 0, 10, 0, 10)

            makeLabel(HeaderBtn, ddName, 12, Theme.Text, Enum.Font.GothamMedium)
            local SelectedLabel = makeLabel(HeaderBtn, selected, 11, Theme.AccentLight, Enum.Font.Gotham)

            local DropFrame = Instance.new("Frame")
            DropFrame.Size = UDim2.new(1, 0, 0, 0)
            DropFrame.Position = UDim2.new(0, 0, 1, 2)
            DropFrame.BackgroundColor3 = Theme.BackgroundDark
            DropFrame.ClipsDescendants = true
            DropFrame.ZIndex = 20
            DropFrame.Parent = Container
            makeCorner(DropFrame, 6)
            makeStroke(DropFrame)

            local DropLayout = Instance.new("UIListLayout")
            DropLayout.Parent = DropFrame

            for _, opt in ipairs(options) do
                local OptBtn = Instance.new("TextButton")
                OptBtn.Size = UDim2.new(1, 0, 0, 28)
                OptBtn.BackgroundTransparency = 1
                OptBtn.Text = opt
                OptBtn.TextSize = 11
                OptBtn.Font = Enum.Font.Gotham
                OptBtn.TextColor3 = Theme.Text
                OptBtn.TextXAlignment = Enum.TextXAlignment.Left
                OptBtn.ZIndex = 21
                OptBtn.Parent = DropFrame
                makePadding(OptBtn, 0, 10, 0, 10)

                OptBtn.MouseEnter:Connect(function()
                    tween(OptBtn, {BackgroundTransparency = 0.85}, 0.1)
                    OptBtn.BackgroundColor3 = Theme.Accent
                end)
                OptBtn.MouseLeave:Connect(function()
                    tween(OptBtn, {BackgroundTransparency = 1}, 0.1)
                end)
                OptBtn.MouseButton1Click:Connect(function()
                    selected = opt
                    SelectedLabel.Text = opt
                    open = false
                    tween(DropFrame, {Size = UDim2.new(1, 0, 0, 0)}, 0.15)
                    tween(Container, {Size = UDim2.new(1, 0, 0, 34)}, 0.15)
                    callback(opt)
                end)
            end

            HeaderBtn.MouseButton1Click:Connect(function()
                open = not open
                local targetH = open and math.min(#options * 28, 140) or 0
                tween(DropFrame, {Size = UDim2.new(1, 0, 0, targetH)}, 0.15)
                tween(Container, {Size = UDim2.new(1, 0, 0, 34 + targetH + 4)}, 0.15)
            end)
        end

        return Tab
    end

    -- Öffnungsanimation
    MainFrame.Size = UDim2.new(0, size.X.Offset, 0, 0)
    tween(MainFrame, {Size = size}, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    return Window
end

return NovaLib
