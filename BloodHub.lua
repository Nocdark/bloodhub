-- ============================================================
-- BloodHub v1.5 | Separated Categories + Full ESP + Low-Risk Visuals
-- ============================================================

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local VALIDATE_URL = "https://blue-flower-c69d.naforcadeexu.workers.dev/validate"
local KEY_FILE = "BloodHub_Key.txt"

-- ================= Executor Request =================
local function getExecutorRequest()
    return (syn and syn.request)
        or (http and http.request)
        or http_request
        or request
        or (fluxus and fluxus.request)
        or (krnl and krnl.request)
        or (solara and solara.request)
end

-- ================= Key Validation =================
local function validateKey(key)
    local req = getExecutorRequest()
    local body = HttpService:JSONEncode({ key = key })
    if req then
        local ok, res = pcall(req, {
            Url = VALIDATE_URL,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body
        })
        if not ok or type(res) ~= "table" then return false, "network_error" end
        local b = res.Body or res.body or res.Data or ""
        local code = tonumber(res.StatusCode or res.Status or res.status_code or res.status) or 0
        if code == 200 and b ~= "" then
            local ok2, data = pcall(function() return HttpService:JSONDecode(b) end)
            if ok2 and data then return data.valid == true, data.reason end
        end
        return false, "network_error"
    end
    local ok, response = pcall(function()
        return HttpService:RequestAsync({
            Url = VALIDATE_URL,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body
        })
    end)
    if not ok or not response.Success then return false, "network_error" end
    local ok2, data = pcall(function() return HttpService:JSONDecode(response.Body) end)
    if ok2 and data then return data.valid == true, data.reason end
    return false, "network_error"
end

local function loadSavedKey()
    if not isfile(KEY_FILE) then return nil end
    local ok, data = pcall(readfile, KEY_FILE)
    if ok then return data end
    return nil
end

local function saveKey(key)
    pcall(writefile, KEY_FILE, key)
end

-- ================= UI Helpers =================
local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function makeDrag(frame, dragArea)
    local dragging, dragStart, startPos
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- ================= Key UI =================
local function showKeyUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "BloodHub_KeyGate"
    gui.Parent = game.CoreGui
    gui.ResetOnSpawn = false

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bg.BackgroundTransparency = 0.25
    bg.BorderSizePixel = 0
    bg.Parent = gui

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 620, 0, 190)
    card.Position = UDim2.new(0.5, -310, 0.5, -95)
    card.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
    card.BorderSizePixel = 0
    card.Parent = bg
    corner(card, 8)
    stroke(card, Color3.fromRGB(160, 0, 0), 1)

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(0, 4, 0, 40)
    accent.Position = UDim2.new(0, 24, 0, 26)
    accent.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
    accent.BorderSizePixel = 0
    accent.Parent = card

    local logo = Instance.new("TextLabel")
    logo.Size = UDim2.new(0, 300, 0, 40)
    logo.Position = UDim2.new(0, 40, 0, 26)
    logo.BackgroundTransparency = 1
    logo.RichText = true
    logo.Text = '<font color="#CC0000"><b>Blood</b></font><font color="#E0E0E0"><b>Hub</b></font>'
    logo.Font = Enum.Font.GothamBold
    logo.TextSize = 28
    logo.TextXAlignment = Enum.TextXAlignment.Left
    logo.Parent = card

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 30, 0, 30)
    close.Position = UDim2.new(1, -42, 0, 15)
    close.BackgroundTransparency = 1
    close.Text = "X"
    close.TextColor3 = Color3.fromRGB(180, 0, 0)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 16
    close.Parent = card
    close.MouseButton1Click:Connect(function() gui:Destroy() end)

    local inputFrame = Instance.new("Frame")
    inputFrame.Size = UDim2.new(1, -48, 0, 42)
    inputFrame.Position = UDim2.new(0, 24, 0, 78)
    inputFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
    inputFrame.BorderSizePixel = 0
    inputFrame.Parent = card
    corner(inputFrame, 4)
    stroke(inputFrame, Color3.fromRGB(90, 0, 0), 1)

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -20, 1, 0)
    input.Position = UDim2.new(0, 10, 0, 0)
    input.BackgroundTransparency = 1
    input.TextColor3 = Color3.fromRGB(230, 230, 230)
    input.PlaceholderText = "Enter your Key"
    input.PlaceholderColor3 = Color3.fromRGB(90, 90, 90)
    input.Font = Enum.Font.Gotham
    input.TextSize = 14
    input.TextXAlignment = Enum.TextXAlignment.Left
    input.Parent = inputFrame

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -48, 0, 16)
    status.Position = UDim2.new(0, 24, 0, 126)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.TextColor3 = Color3.fromRGB(220, 60, 60)
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Parent = card

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 160, 0, 34)
    btn.Position = UDim2.new(1, -184, 0, 140)
    btn.BackgroundColor3 = Color3.fromRGB(140, 0, 0)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Text = "VALIDATE KEY"
    btn.Parent = card
    corner(btn, 4)
    stroke(btn, Color3.fromRGB(220, 50, 50), 1)

    btn.MouseButton1Click:Connect(function()
        local key = input.Text
        if key == "" then status.Text = "Enter a Key" return end
        status.Text = "Validating..."
        status.TextColor3 = Color3.fromRGB(200, 160, 0)
        btn.Text = "PLEASE WAIT"
        btn.Active = false
        task.spawn(function()
            local valid, reason = validateKey(key)
            if valid then
                status.Text = "Valid Key. Loading..."
                status.TextColor3 = Color3.fromRGB(0, 200, 0)
                saveKey(key)
                task.wait(0.5)
                gui:Destroy()
                loadMainUI()
            else
                local msg = "Invalid Key"
                if reason == "expired" then msg = "Expired Key"
                elseif reason == "max_uses" then msg = "Max uses reached"
                elseif reason == "network_error" then msg = "Connection error"
                end
                status.Text = msg
                status.TextColor3 = Color3.fromRGB(220, 60, 60)
                btn.Text = "VALIDATE KEY"
                btn.Active = true
            end
        end)
    end)
end

-- ================= Main UI =================
function loadMainUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "BloodHub_Main"
    gui.Parent = game.CoreGui
    gui.ResetOnSpawn = false

    local win = Instance.new("Frame")
    win.Size = UDim2.new(0, 780, 0, 480)
    win.Position = UDim2.new(0.5, -390, 0.5, -240)
    win.BackgroundColor3 = Color3.fromRGB(7, 7, 7)
    win.BorderSizePixel = 0
    win.Parent = gui
    corner(win, 6)
    stroke(win, Color3.fromRGB(140, 0, 0), 1)

    -- Title Bar
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 36)
    titleBar.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = win
    corner(titleBar, 6)
    makeDrag(win, titleBar)

    local titleAccent = Instance.new("Frame")
    titleAccent.Size = UDim2.new(0, 3, 0, 18)
    titleAccent.Position = UDim2.new(0, 14, 0, 9)
    titleAccent.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
    titleAccent.BorderSizePixel = 0
    titleAccent.Parent = titleBar

    local titleText = Instance.new("TextLabel")
    titleText.Size = UDim2.new(0, 160, 1, 0)
    titleText.Position = UDim2.new(0, 24, 0, 0)
    titleText.BackgroundTransparency = 1
    titleText.RichText = true
    titleText.Text = '<font color="#CC0000"><b>Blood</b></font><font color="#D0D0D0"><b>Hub</b></font>'
    titleText.Font = Enum.Font.GothamBold
    titleText.TextSize = 14
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    titleText.Parent = titleBar

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 28, 0, 28)
    minBtn.Position = UDim2.new(1, -68, 0, 4)
    minBtn.BackgroundTransparency = 1
    minBtn.Text = "-"
    minBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 16
    minBtn.Parent = titleBar

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -36, 0, 4)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(200, 0, 0)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    closeBtn.Parent = titleBar
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

    -- Sidebar
    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 160, 1, -36)
    sidebar.Position = UDim2.new(0, 0, 0, 36)
    sidebar.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    sidebar.BorderSizePixel = 0
    sidebar.Parent = win
    stroke(sidebar, Color3.fromRGB(35, 0, 0), 1)

    local sideTitle = Instance.new("TextLabel")
    sideTitle.Size = UDim2.new(1, -16, 0, 24)
    sideTitle.Position = UDim2.new(0, 12, 0, 10)
    sideTitle.BackgroundTransparency = 1
    sideTitle.Text = "CATEGORIES"
    sideTitle.TextColor3 = Color3.fromRGB(130, 0, 0)
    sideTitle.Font = Enum.Font.GothamBold
    sideTitle.TextSize = 10
    sideTitle.TextXAlignment = Enum.TextXAlignment.Left
    sideTitle.Parent = sidebar

    local sideFooter = Instance.new("TextLabel")
    sideFooter.Size = UDim2.new(1, -16, 0, 16)
    sideFooter.Position = UDim2.new(0, 12, 1, -22)
    sideFooter.BackgroundTransparency = 1
    sideFooter.Text = "BloodHub v1.5"
    sideFooter.TextColor3 = Color3.fromRGB(120, 0, 0)
    sideFooter.Font = Enum.Font.Gotham
    sideFooter.TextSize = 10
    sideFooter.TextXAlignment = Enum.TextXAlignment.Left
    sideFooter.Parent = sidebar

    -- Content Area
    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, -160, 1, -36)
    contentArea.Position = UDim2.new(0, 160, 0, 36)
    contentArea.BackgroundTransparency = 1
    contentArea.Parent = win

    local pageTitle = Instance.new("TextLabel")
    pageTitle.Size = UDim2.new(1, -24, 0, 28)
    pageTitle.Position = UDim2.new(0, 12, 0, 8)
    pageTitle.BackgroundTransparency = 1
    pageTitle.Text = "AIMBOT"
    pageTitle.TextColor3 = Color3.fromRGB(180, 0, 0)
    pageTitle.Font = Enum.Font.GothamBold
    pageTitle.TextSize = 13
    pageTitle.TextXAlignment = Enum.TextXAlignment.Left
    pageTitle.Parent = contentArea

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -20, 1, -50)
    content.Position = UDim2.new(0, 10, 0, 40)
    content.BackgroundTransparency = 1
    content.Parent = contentArea

    local function clearContent()
        for _, c in ipairs(content:GetChildren()) do c:Destroy() end
    end

    -- ================= State =================
    local aimbotEnabled = false
    local aimForce = 0.45
    local aimSensitivity = 1.0
    local fovRadius = 220
    local aimMaxDistance = 1000
    local humanization = 0.0
    local aimPart = "Head"
    local aimbotConn = nil
    local lockedTarget = nil

    local espEnabled = false
    local espObjects = {}
    local espMode = "Skeleton"
    local espShowHeader = true
    local espShowHealthNum = true
    local espShowDistance = true
    local espDistance = 500
    local espColor = Color3.fromRGB(220, 0, 0)
    local espInfoColor = Color3.fromRGB(255, 255, 255)
    local espOutlineEnabled = true
    local espThickness = 2
    local espHeaderScale = 14
    local espHeaderOpacity = 0.35

    local espTrack = {}
    local espHide = {}

    -- Low-risk visuals
    local fovCircleEnabled = true
    local fovCircleColor = Color3.fromRGB(200, 0, 0)
    local tracersEnabled = false
    local tracersColor = Color3.fromRGB(255, 255, 255)
    local crosshairEnabled = true
    local crosshairColor = Color3.fromRGB(220, 0, 0)
    local crosshairSize = 8
    local watermarkEnabled = true

    local menuKeybind = Enum.KeyCode.K
    local aimbotKeybind = Enum.KeyCode.T
    local espKeybind = Enum.KeyCode.L

    -- Drawing objects for low-risk visuals
    local fovCircle = nil
    local crosshairObjs = {}
    local watermarkText = nil
    local tracerLines = {}

    local function newDrawing(class, props)
        local ok, obj = pcall(function() return Drawing.new(class) end)
        if not ok or not obj then return nil end
        for k, v in pairs(props) do obj[k] = v end
        return obj
    end

    fovCircle = newDrawing("Circle", {
        Color = fovCircleColor,
        Thickness = 1.5,
        Transparency = 0.7,
        Filled = false,
        Visible = fovCircleEnabled,
        NumSides = 64
    })

    for i = 1, 2 do
        crosshairObjs[i] = newDrawing("Line", {
            Color = crosshairColor,
            Thickness = 1.5,
            Visible = crosshairEnabled
        })
    end

    watermarkText = newDrawing("Text", {
        Color = Color3.fromRGB(220, 220, 220),
        Size = 13,
        Outline = true,
        OutlineColor = Color3.fromRGB(0, 0, 0),
        Position = Vector2.new(12, 12),
        Visible = watermarkEnabled
    })

    -- ================= Aimbot =================
    local function isValidAimTarget(player)
        if player == LocalPlayer then return false end
        local char = player.Character
        if not char then return false end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        local part = char:FindFirstChild(aimPart)
        if not hum or hum.Health <= 0 or not part or not root then return false end
        local dist3d = (Camera.CFrame.Position - root.Position).Magnitude
        if dist3d > aimMaxDistance then return false end
        local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then return false end
        local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
        return dist <= fovRadius
    end

    local function getClosestTarget()
        local closest, shortest = nil, fovRadius
        local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        for _, p in ipairs(Players:GetPlayers()) do
            if isValidAimTarget(p) then
                local part = p.Character:FindFirstChild(aimPart)
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if dist < shortest then shortest = dist; closest = p end
                end
            end
        end
        return closest
    end

    local function startAimbot()
        if aimbotConn then return end
        aimbotConn = RunService.RenderStepped:Connect(function()
            if not aimbotEnabled then return end
            if lockedTarget and not isValidAimTarget(lockedTarget) then lockedTarget = nil end
            if not lockedTarget then lockedTarget = getClosestTarget() end
            if not lockedTarget then return end
            local part = lockedTarget.Character:FindFirstChild(aimPart)
            if not part then lockedTarget = nil; return end
            local predicted = part.Position + (part.Velocity * 0.02)

            -- Humanization jitter (local camera noise)
            if humanization > 0 then
                local t = tick()
                local jx = math.noise(t * 3, 0) * humanization
                local jy = math.noise(0, t * 3) * humanization
                predicted = predicted + Vector3.new(jx, jy, 0)
            end

            local lookCF = CFrame.new(Camera.CFrame.Position, predicted)
            local alpha = math.clamp(aimForce * aimSensitivity, 0.01, 1)
            Camera.CFrame = Camera.CFrame:Lerp(lookCF, alpha)
        end)
    end

    local function stopAimbot()
        if aimbotConn then aimbotConn:Disconnect(); aimbotConn = nil end
        lockedTarget = nil
    end

    local function setAimbotState(state)
        aimbotEnabled = state
        if state then startAimbot() else stopAimbot() end
    end

    -- ================= ESP =================
    local SKELETON = {
        {"Head", "UpperTorso"}, {"Head", "Torso"},
        {"UpperTorso", "LowerTorso"},
        {"LowerTorso", "RightUpperLeg"}, {"LowerTorso", "LeftUpperLeg"},
        {"RightUpperLeg", "RightLowerLeg"}, {"LeftUpperLeg", "LeftLowerLeg"},
        {"RightLowerLeg", "RightFoot"}, {"LeftLowerLeg", "LeftFoot"},
        {"UpperTorso", "RightUpperArm"}, {"UpperTorso", "LeftUpperArm"},
        {"RightUpperArm", "RightLowerArm"}, {"LeftUpperArm", "LeftLowerArm"},
        {"RightLowerArm", "RightHand"}, {"LeftLowerArm", "LeftHand"},
        {"Torso", "Right Arm"}, {"Torso", "Left Arm"},
        {"Torso", "Right Leg"}, {"Torso", "Left Leg"},
    }

    local function getBoxCorners(char)
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head") or char:FindFirstChild("Torso")
        if not hrp or not head then return nil end
        local topPos = head.Position + Vector3.new(0, 1.5, 0)
        local bottomPos = hrp.Position - Vector3.new(0, 3, 0)
        local topScreen, onTop = Camera:WorldToViewportPoint(topPos)
        local bottomScreen, onBottom = Camera:WorldToViewportPoint(bottomPos)
        if not onTop or not onBottom then return nil end
        local height = math.abs(bottomScreen.Y - topScreen.Y)
        local width = height * 0.55
        return Vector2.new(topScreen.X - width / 2, topScreen.Y), Vector2.new(bottomScreen.X + width / 2, bottomScreen.Y)
    end

    local function createESP(player)
        if player == LocalPlayer or espObjects[player] then return end
        local obj = {
            Lines = {},
            Outlines = {},
            BoxLines = {},
            HeaderBG = nil,
            HeaderText = nil,
            Highlight = nil,
            Tracer = nil
        }
        for i = 1, #SKELETON do
            obj.Outlines[i] = newDrawing("Line", { Color = Color3.fromRGB(0, 0, 0), Thickness = espThickness + 2, Transparency = 0.1, Visible = false, ZIndex = 1 })
            obj.Lines[i] = newDrawing("Line", { Color = espColor, Thickness = espThickness, Transparency = 0.1, Visible = false, ZIndex = 2 })
        end
        for i = 1, 4 do
            obj.BoxLines[i] = newDrawing("Line", { Color = espColor, Thickness = 1.5, Visible = false, ZIndex = 3 })
        end
        obj.HeaderBG = newDrawing("Square", { Color = Color3.fromRGB(0, 0, 0), Thickness = 1, Filled = true, Transparency = espHeaderOpacity, Visible = false, ZIndex = 4 })
        obj.HeaderText = newDrawing("Text", { Color = espInfoColor, Size = espHeaderScale, Center = true, Outline = true, OutlineColor = Color3.fromRGB(0, 0, 0), Visible = false, ZIndex = 6 })
        obj.Tracer = newDrawing("Line", { Color = tracersColor, Thickness = 1.2, Visible = false, ZIndex = 2 })

        local hl = Instance.new("Highlight")
        hl.Name = "BloodHub_HL_" .. player.Name
        hl.Adornee = player.Character
        hl.FillColor = espColor
        hl.OutlineColor = Color3.fromRGB(0, 0, 0)
        hl.FillTransparency = 0.55
        hl.OutlineTransparency = 0
        hl.Enabled = false
        hl.Parent = player.Character
        obj.Highlight = hl

        espObjects[player] = obj
    end

    local function removeESP(player)
        local obj = espObjects[player]
        if not obj then return end
        for _, l in ipairs(obj.Lines) do if l then l:Remove() end end
        for _, l in ipairs(obj.Outlines) do if l then l:Remove() end end
        for _, l in ipairs(obj.BoxLines) do if l then l:Remove() end end
        if obj.HeaderBG then obj.HeaderBG:Remove() end
        if obj.HeaderText then obj.HeaderText:Remove() end
        if obj.Tracer then obj.Tracer:Remove() end
        if obj.Highlight then obj.Highlight:Destroy() end
        espObjects[player] = nil
    end

    -- Visual update loop (ESP + FOV + Crosshair + Watermark)
    RunService.RenderStepped:Connect(function()
        local vp = Camera.ViewportSize
        local center = Vector2.new(vp.X / 2, vp.Y / 2)

        -- FOV Circle
        if fovCircle then
            fovCircle.Visible = fovCircleEnabled and fovCircleEnabled
            fovCircle.Color = fovCircleColor
            fovCircle.Position = center
            fovCircle.Radius = fovRadius
        end

        -- Crosshair
        if crosshairObjs[1] and crosshairObjs[2] then
            for i = 1, 2 do crosshairObjs[i].Visible = crosshairEnabled end
            if crosshairEnabled then
                crosshairObjs[1].Color = crosshairColor
                crosshairObjs[2].Color = crosshairColor
                crosshairObjs[1].From = Vector2.new(center.X - crosshairSize, center.Y)
                crosshairObjs[1].To   = Vector2.new(center.X + crosshairSize, center.Y)
                crosshairObjs[2].From = Vector2.new(center.X, center.Y - crosshairSize)
                crosshairObjs[2].To   = Vector2.new(center.X, center.Y + crosshairSize)
            end
        end

        -- Watermark
        if watermarkText then
            watermarkText.Visible = watermarkEnabled
            if watermarkEnabled then
                local ping = 0
                pcall(function()
                    local pingItem = Stats.Network.ServerStatsItem["Data Ping"]
                    if pingItem then ping = math.floor(pingItem:GetValue()) end
                end)
                local fps = math.floor(1 / math.max(RunService.RenderStepped:Wait(), 0.001))
                watermarkText.Text = string.format(
                    "BloodHub v1.5 | FPS %d | Ping %dms | Players %d | Aimbot %s | ESP %s",
                    fps, ping, #Players:GetPlayers(),
                    aimbotEnabled and "ON" or "OFF",
                    espEnabled and "ON" or "OFF"
                )
            end
        end

        if not espEnabled then return end

        for player, obj in pairs(espObjects) do
            local ignored = table.find(espHide, player) ~= nil
            local tracked = table.find(espTrack, player) ~= nil
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local dist = (char and root) and (Camera.CFrame.Position - root.Position).Magnitude or 99999
            local distOk = dist <= espDistance

            if not char or not hum or not root or hum.Health <= 0 or not distOk or ignored then
                for _, l in ipairs(obj.Lines) do l.Visible = false end
                for _, l in ipairs(obj.Outlines) do l.Visible = false end
                for _, l in ipairs(obj.BoxLines) do l.Visible = false end
                obj.HeaderBG.Visible = false
                obj.HeaderText.Visible = false
                obj.Tracer.Visible = false
                if obj.Highlight then obj.Highlight.Enabled = false end
            else
                local color = tracked and Color3.fromRGB(255, 200, 0) or espColor
                local mode = espMode

                if obj.Highlight then
                    if mode == "Highlight" or mode == "Skeleton + Box" then
                        obj.Highlight.Adornee = char
                        obj.Highlight.FillColor = color
                        obj.Highlight.Enabled = true
                    else
                        obj.Highlight.Enabled = false
                    end
                end

                if mode == "Skeleton" or mode == "Skeleton + Box" then
                    for i, conn in ipairs(SKELETON) do
                        local p1 = char:FindFirstChild(conn[1])
                        local p2 = char:FindFirstChild(conn[2])
                        local line = obj.Lines[i]
                        local outline = obj.Outlines[i]
                        if p1 and p2 and p1:IsA("BasePart") and p2:IsA("BasePart") then
                            local sp1, on1 = Camera:WorldToViewportPoint(p1.Position)
                            local sp2, on2 = Camera:WorldToViewportPoint(p2.Position)
                            if on1 and on2 then
                                local from, to = Vector2.new(sp1.X, sp1.Y), Vector2.new(sp2.X, sp2.Y)
                                line.From = from; line.To = to
                                line.Color = color; line.Thickness = espThickness; line.Visible = true
                                if espOutlineEnabled then
                                    outline.From = from; outline.To = to
                                    outline.Thickness = espThickness + 2; outline.Visible = true
                                else
                                    outline.Visible = false
                                end
                            else
                                line.Visible = false; outline.Visible = false
                            end
                        else
                            line.Visible = false; outline.Visible = false
                        end
                    end
                else
                    for i = 1, #SKELETON do
                        obj.Lines[i].Visible = false
                        obj.Outlines[i].Visible = false
                    end
                end

                if mode == "Box" or mode == "Skeleton + Box" then
                    local corners = getBoxCorners(char)
                    if corners then
                        local tl, br = corners[1], corners[2]
                        local tr = Vector2.new(br.X, tl.Y)
                        local bl = Vector2.new(tl.X, br.Y)
                        local pts = {{tl, tr}, {tr, br}, {br, bl}, {bl, tl}}
                        for i = 1, 4 do
                            local bline = obj.BoxLines[i]
                            bline.From = pts[i][1]
                            bline.To = pts[i][2]
                            bline.Color = color
                            bline.Visible = true
                        end
                    else
                        for i = 1, 4 do obj.BoxLines[i].Visible = false end
                    end
                else
                    for i = 1, 4 do obj.BoxLines[i].Visible = false end
                end

                -- Single Horizontal Header with abbreviations
                local head = char:FindFirstChild("Head") or char:FindFirstChild("Torso")
                if head and espShowHeader then
                    local sp, onScreen = Camera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local hp = math.floor(hum.Health)
                        local parts = {}
                        table.insert(parts, (tracked and "[T] " or "") .. player.DisplayName)
                        if espShowHealthNum then table.insert(parts, "HP " .. tostring(hp)) end
                        if espShowDistance then table.insert(parts, "STUDS " .. tostring(math.floor(dist))) end
                        local txt = table.concat(parts, "  |  ")

                        local fontSize = espHeaderScale
                        local textWidth = math.max(80, #txt * fontSize * 0.58)
                        local barHeight = fontSize + 6
                        local barX = sp.X - textWidth / 2
                        local barY = sp.Y - barHeight - 14

                        obj.HeaderBG.Size = Vector2.new(textWidth + 10, barHeight)
                        obj.HeaderBG.Position = Vector2.new(barX - 5, barY)
                        obj.HeaderBG.Color = Color3.fromRGB(0, 0, 0)
                        obj.HeaderBG.Transparency = espHeaderOpacity
                        obj.HeaderBG.Visible = true

                        obj.HeaderText.Text = txt
                        obj.HeaderText.Size = fontSize
                        obj.HeaderText.Color = tracked and Color3.fromRGB(255, 200, 0) or espInfoColor
                        obj.HeaderText.Position = Vector2.new(sp.X, barY + barHeight / 2)
                        obj.HeaderText.Visible = true
                    else
                        obj.HeaderBG.Visible = false
                        obj.HeaderText.Visible = false
                    end
                else
                    obj.HeaderBG.Visible = false
                    obj.HeaderText.Visible = false
                end

                -- Tracers
                if tracersEnabled and root then
                    local sp, onScreen = Camera:WorldToViewportPoint(root.Position)
                    if onScreen then
                        obj.Tracer.From = Vector2.new(vp.X / 2, vp.Y)
                        obj.Tracer.To = Vector2.new(sp.X, sp.Y)
                        obj.Tracer.Color = tracked and Color3.fromRGB(255, 200, 0) or tracersColor
                        obj.Tracer.Visible = true
                    else
                        obj.Tracer.Visible = false
                    end
                else
                    obj.Tracer.Visible = false
                end
            end
        end
    end)

    -- ================= UI Components =================
    local function addToggle(parent, label, y, default, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 34)
        frame.Position = UDim2.new(0, 0, 0, y)
        frame.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
        frame.BorderSizePixel = 0
        frame.Parent = parent
        corner(frame, 4); stroke(frame, Color3.fromRGB(45, 0, 0), 1)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -50, 1, 0)
        txt.Position = UDim2.new(0, 12, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.TextColor3 = Color3.fromRGB(220, 220, 220)
        txt.Font = Enum.Font.Gotham
        txt.TextSize = 12
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Parent = frame

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 32, 0, 16)
        btn.Position = UDim2.new(1, -40, 0.5, -8)
        btn.BackgroundColor3 = default and Color3.fromRGB(160, 0, 0) or Color3.fromRGB(30, 30, 30)
        btn.Text = ""
        btn.Parent = frame
        corner(btn, 8)

        local state = default
        btn.MouseButton1Click:Connect(function()
            state = not state
            btn.BackgroundColor3 = state and Color3.fromRGB(160, 0, 0) or Color3.fromRGB(30, 30, 30)
            callback(state)
        end)
        return btn
    end

    local function addSlider(parent, label, y, min, max, default, suffix, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 42)
        frame.Position = UDim2.new(0, 0, 0, y)
        frame.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
        frame.BorderSizePixel = 0
        frame.Parent = parent
        corner(frame, 4); stroke(frame, Color3.fromRGB(45, 0, 0), 1)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(0.6, 0, 0, 18)
        txt.Position = UDim2.new(0, 12, 0, 2)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.TextColor3 = Color3.fromRGB(220, 220, 220)
        txt.Font = Enum.Font.Gotham
        txt.TextSize = 11
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Parent = frame

        local val = Instance.new("TextLabel")
        val.Size = UDim2.new(0.4, -12, 0, 18)
        val.Position = UDim2.new(0.6, 0, 0, 2)
        val.BackgroundTransparency = 1
        val.Text = string.format("%.2f", default) .. (suffix or "")
        val.TextColor3 = Color3.fromRGB(220, 60, 60)
        val.Font = Enum.Font.GothamBold
        val.TextSize = 11
        val.TextXAlignment = Enum.TextXAlignment.Right
        val.Parent = frame

        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, -24, 0, 6)
        track.Position = UDim2.new(0, 12, 0, 28)
        track.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
        track.BorderSizePixel = 0
        track.Parent = frame
        corner(track, 3)

        local fill = Instance.new("Frame")
        local initRel = (default - min) / (max - min)
        fill.Size = UDim2.new(initRel, 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
        fill.BorderSizePixel = 0
        fill.Parent = track
        corner(fill, 3)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 12, 0, 12)
        knob.AnchorPoint = Vector2.new(0.5, 0.5)
        knob.Position = UDim2.new(initRel, 0, 0.5, 0)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        knob.Parent = track
        corner(knob, 6)

        local dragging = false
        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
            end
        end)
        track.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        RunService.RenderStepped:Connect(function()
            if not dragging or not track.Parent then return end
            local mouse = UserInputService:GetMouseLocation()
            local rel = (mouse.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
            rel = math.clamp(rel, 0, 1)
            local value = min + (max - min) * rel
            fill.Size = UDim2.new(rel, 0, 1, 0)
            knob.Position = UDim2.new(rel, 0, 0.5, 0)
            val.Text = string.format("%.2f", value) .. (suffix or "")
            callback(value)
        end)
    end

    local function addDropdown(parent, label, y, options, default, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 34)
        frame.Position = UDim2.new(0, 0, 0, y)
        frame.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
        frame.BorderSizePixel = 0
        frame.Parent = parent
        corner(frame, 4); stroke(frame, Color3.fromRGB(45, 0, 0), 1)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(0.6, 0, 1, 0)
        txt.Position = UDim2.new(0, 12, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.TextColor3 = Color3.fromRGB(220, 220, 220)
        txt.Font = Enum.Font.Gotham
        txt.TextSize = 12
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Parent = frame

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 110, 0, 22)
        btn.Position = UDim2.new(1, -120, 0, 6)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 10
        btn.Text = default
        btn.Parent = frame
        corner(btn, 4)

        local idx = table.find(options, default) or 1
        btn.MouseButton1Click:Connect(function()
            idx = idx + 1
            if idx > #options then idx = 1 end
            btn.Text = options[idx]
            callback(options[idx])
        end)
    end

    -- Full RGB Color Picker (R, G, B sliders + preview)
    local function addColorPicker(parent, label, y, defaultColor, callback)
        local holder = Instance.new("Frame")
        holder.Size = UDim2.new(1, 0, 0, 112)
        holder.Position = UDim2.new(0, 0, 0, y)
        holder.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
        holder.BorderSizePixel = 0
        holder.Parent = parent
        corner(holder, 4); stroke(holder, Color3.fromRGB(45, 0, 0), 1)

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(0.6, 0, 0, 18)
        title.Position = UDim2.new(0, 12, 0, 4)
        title.BackgroundTransparency = 1
        title.Text = label
        title.TextColor3 = Color3.fromRGB(220, 220, 220)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 11
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = holder

        local preview = Instance.new("Frame")
        preview.Size = UDim2.new(0, 46, 0, 18)
        preview.Position = UDim2.new(1, -58, 0, 4)
        preview.BackgroundColor3 = defaultColor
        preview.BorderSizePixel = 0
        preview.Parent = holder
        corner(preview, 3); stroke(preview, Color3.fromRGB(255, 255, 255), 1)

        local cur = { R = math.floor(defaultColor.R * 255), G = math.floor(defaultColor.G * 255), B = math.floor(defaultColor.B * 255) }

        local function makeChannel(chName, offsetY)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -16, 0, 24)
            row.Position = UDim2.new(0, 8, 0, offsetY)
            row.BackgroundTransparency = 1
            row.Parent = holder

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0, 16, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = chName
            lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 10
            lbl.Parent = row

            local track = Instance.new("Frame")
            track.Size = UDim2.new(1, -56, 0, 6)
            track.Position = UDim2.new(0, 20, 0.5, -3)
            track.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
            track.BorderSizePixel = 0
            track.Parent = row
            corner(track, 3)

            local fill = Instance.new("Frame")
            fill.Size = UDim2.new(cur[chName] / 255, 0, 1, 0)
            fill.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
            fill.BorderSizePixel = 0
            fill.Parent = track
            corner(fill, 3)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 10, 0, 10)
            knob.AnchorPoint = Vector2.new(0.5, 0.5)
            knob.Position = UDim2.new(cur[chName] / 255, 0, 0.5, 0)
            knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            knob.BorderSizePixel = 0
            knob.Parent = track
            corner(knob, 5)

            local valLbl = Instance.new("TextLabel")
            valLbl.Size = UDim2.new(0, 32, 1, 0)
            valLbl.Position = UDim2.new(1, -32, 0, 0)
            valLbl.BackgroundTransparency = 1
            valLbl.Text = tostring(cur[chName])
            valLbl.TextColor3 = Color3.fromRGB(220, 60, 60)
            valLbl.Font = Enum.Font.GothamBold
            valLbl.TextSize = 10
            valLbl.Parent = row

            local dragging = false
            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                end
            end)
            track.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
            RunService.RenderStepped:Connect(function()
                if not dragging or not track.Parent then return end
                local mouse = UserInputService:GetMouseLocation()
                local rel = (mouse.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
                rel = math.clamp(rel, 0, 1)
                local v = math.floor(rel * 255)
                cur[chName] = v
                fill.Size = UDim2.new(rel, 0, 1, 0)
                knob.Position = UDim2.new(rel, 0, 0.5, 0)
                valLbl.Text = tostring(v)
                local col = Color3.fromRGB(cur.R, cur.G, cur.B)
                preview.BackgroundColor3 = col
                callback(col)
            end)
        end

        makeChannel("R", 28)
        makeChannel("G", 54)
        makeChannel("B", 80)
    end

    -- ================= Pages =================
    local showAimbot, showESP, showVisuals, showSettings

    local function setActiveSide(activeBtn)
        for _, b in ipairs(sidebar:GetChildren()) do
            if b:IsA("TextButton") then
                b.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
                local ind = b:FindFirstChild("Indicator")
                if ind then ind.BackgroundColor3 = Color3.fromRGB(40, 0, 0) end
            end
        end
        if activeBtn then
            activeBtn.BackgroundColor3 = Color3.fromRGB(18, 4, 4)
            local ind = activeBtn:FindFirstChild("Indicator")
            if ind then ind.BackgroundColor3 = Color3.fromRGB(180, 0, 0) end
        end
    end

    local function sideBtn(label, y, onClick)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -16, 0, 38)
        b.Position = UDim2.new(0, 8, 0, y)
        b.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        b.Text = ""
        b.Parent = sidebar
        corner(b, 4)

        local ind = Instance.new("Frame")
        ind.Name = "Indicator"
        ind.Size = UDim2.new(0, 3, 1, -12)
        ind.Position = UDim2.new(0, 0, 0, 6)
        ind.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
        ind.BorderSizePixel = 0
        ind.Parent = b

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -16, 1, 0)
        txt.Position = UDim2.new(0, 14, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.TextColor3 = Color3.fromRGB(220, 220, 220)
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 12
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Parent = b

        b.MouseButton1Click:Connect(function()
            setActiveSide(b)
            onClick()
        end)
        return b
    end

    -- AIMBOT PAGE
    showAimbot = function()
        pageTitle.Text = "AIMBOT"
        clearContent()

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.new(1, 0, 1, 0)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = Color3.fromRGB(140, 0, 0)
        scroll.CanvasSize = UDim2.new(0, 0, 0, 520)
        scroll.Parent = content

        addToggle(scroll, "Enable Aimbot", 0, false, function(v) setAimbotState(v) end)
        addSlider(scroll, "Force", 40, 0.05, 1.0, aimForce, "", function(v) aimForce = v end)
        addSlider(scroll, "Sensitivity", 84, 0.5, 2.0, aimSensitivity, "", function(v) aimSensitivity = v end)
        addSlider(scroll, "FOV Radius", 128, 50, 500, fovRadius, " px", function(v) fovRadius = v end)
        addSlider(scroll, "Max Distance", 172, 50, 2000, aimMaxDistance, " studs", function(v) aimMaxDistance = v end)
        addSlider(scroll, "Humanization", 216, 0, 2.0, humanization, "", function(v) humanization = v end)
        addDropdown(scroll, "Aim Part", 260, {"Head", "UpperTorso", "Torso", "HumanoidRootPart"}, aimPart, function(v) aimPart = v end)
        addToggle(scroll, "FOV Circle", 300, true, function(v) fovCircleEnabled = v end)
        addColorPicker(scroll, "FOV Circle Color", 336, fovCircleColor, function(c) fovCircleColor = c end)
    end

    -- ESP PAGE
    showESP = function()
        pageTitle.Text = "ESP"
        clearContent()

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.new(1, 0, 1, 0)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = Color3.fromRGB(140, 0, 0)
        scroll.CanvasSize = UDim2.new(0, 0, 0, 1060)
        scroll.Parent = content

        local function header(text, y)
            local h = Instance.new("TextLabel")
            h.Size = UDim2.new(1, 0, 0, 20)
            h.Position = UDim2.new(0, 0, 0, y)
            h.BackgroundTransparency = 1
            h.Text = text
            h.TextColor3 = Color3.fromRGB(180, 0, 0)
            h.Font = Enum.Font.GothamBold
            h.TextSize = 11
            h.TextXAlignment = Enum.TextXAlignment.Left
            h.Parent = scroll
        end

        header("ESP CORE", 0)
        addToggle(scroll, "Enable ESP", 24, false, function(v)
            espEnabled = v
            if v then
                for _, p in pairs(Players:GetPlayers()) do createESP(p) end
            else
                for p, _ in pairs(espObjects) do removeESP(p) end
            end
        end)
        addDropdown(scroll, "ESP Mode", 62, {"Skeleton", "Box", "Highlight", "Skeleton + Box"}, "Skeleton", function(v) espMode = v end)
        addColorPicker(scroll, "ESP Color", 100, espColor, function(c) espColor = c end)
        addColorPicker(scroll, "Info Bar Color", 216, espInfoColor, function(c) espInfoColor = c end)

        header("ESP HEADER BAR", 336)
        addToggle(scroll, "Header Bar", 360, true, function(v) espShowHeader = v end)
        addToggle(scroll, "Show HP Number", 398, true, function(v) espShowHealthNum = v end)
        addToggle(scroll, "Show Distance", 436, true, function(v) espShowDistance = v end)
        addSlider(scroll, "Header Scale", 474, 10, 24, espHeaderScale, "", function(v) espHeaderScale = v end)
        addSlider(scroll, "Header Opacity", 518, 0.1, 0.8, espHeaderOpacity, "", function(v) espHeaderOpacity = v end)

        header("ESP RENDER", 566)
        addToggle(scroll, "Skeleton Outline", 590, true, function(v) espOutlineEnabled = v end)
        addSlider(scroll, "Max Distance", 628, 50, 1500, espDistance, " studs", function(v) espDistance = v end)
        addSlider(scroll, "Skeleton Thickness", 672, 1, 6, espThickness, "", function(v) espThickness = v end)
        addToggle(scroll, "Tracers", 716, false, function(v) tracersEnabled = v end)
        addColorPicker(scroll, "Tracers Color", 754, tracersColor, function(c) tracersColor = c end)

        header("ESP TARGET SELECTION (TRACK / HIDE)", 874)
        local listFrame = Instance.new("Frame")
        listFrame.Size = UDim2.new(1, 0, 0, 100)
        listFrame.Position = UDim2.new(0, 0, 0, 898)
        listFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
        listFrame.BorderSizePixel = 0
        listFrame.Parent = scroll
        corner(listFrame, 4); stroke(listFrame, Color3.fromRGB(45, 0, 0), 1)

        local function refreshESPList()
            for _, c in ipairs(listFrame:GetChildren()) do
                if c:IsA("Frame") then c:Destroy() end
            end
            local yOff = 4
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    local row = Instance.new("Frame")
                    row.Size = UDim2.new(1, -8, 0, 22)
                    row.Position = UDim2.new(0, 4, 0, yOff)
                    row.BackgroundTransparency = 1
                    row.Parent = listFrame

                    local nameLbl = Instance.new("TextLabel")
                    nameLbl.Size = UDim2.new(0.55, 0, 1, 0)
                    nameLbl.BackgroundTransparency = 1
                    nameLbl.Text = p.DisplayName .. " (@" .. p.Name .. ")"
                    nameLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
                    nameLbl.Font = Enum.Font.Gotham
                    nameLbl.TextSize = 11
                    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
                    nameLbl.Parent = row

                    local trackBtn = Instance.new("TextButton")
                    trackBtn.Size = UDim2.new(0, 55, 0, 18)
                    trackBtn.Position = UDim2.new(1, -120, 0, 2)
                    trackBtn.BackgroundColor3 = table.find(espTrack, p) and Color3.fromRGB(180, 140, 0) or Color3.fromRGB(30, 30, 30)
                    trackBtn.Text = "TRACK"
                    trackBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                    trackBtn.Font = Enum.Font.GothamBold
                    trackBtn.TextSize = 9
                    trackBtn.Parent = row
                    corner(trackBtn, 3)
                    trackBtn.MouseButton1Click:Connect(function()
                        local idx = table.find(espTrack, p)
                        if idx then table.remove(espTrack, idx) else table.insert(espTrack, p) end
                        refreshESPList()
                    end)

                    local hideBtn = Instance.new("TextButton")
                    hideBtn.Size = UDim2.new(0, 55, 0, 18)
                    hideBtn.Position = UDim2.new(1, -60, 0, 2)
                    hideBtn.BackgroundColor3 = table.find(espHide, p) and Color3.fromRGB(90, 90, 90) or Color3.fromRGB(30, 30, 30)
                    hideBtn.Text = "HIDE"
                    hideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                    hideBtn.Font = Enum.Font.GothamBold
                    hideBtn.TextSize = 9
                    hideBtn.Parent = row
                    corner(hideBtn, 3)
                    hideBtn.MouseButton1Click:Connect(function()
                        local idx = table.find(espHide, p)
                        if idx then table.remove(espHide, idx) else table.insert(espHide, p) end
                        refreshESPList()
                    end)

                    yOff = yOff + 24
                end
            end
            listFrame.Size = UDim2.new(1, 0, 0, math.max(28, yOff + 4))
            scroll.CanvasSize = UDim2.new(0, 0, 0, 898 + listFrame.Size.Y.Offset + 20)
        end
        refreshESPList()

        Players.PlayerAdded:Connect(function() task.wait(0.5); if scroll.Parent then refreshESPList() end end)
        Players.PlayerRemoving:Connect(function() task.wait(0.2); if scroll.Parent then refreshESPList() end end)
    end

    -- WORLD / VISUALS PAGE
    showVisuals = function()
        pageTitle.Text = "WORLD / VISUALS"
        clearContent()

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.new(1, 0, 1, 0)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = Color3.fromRGB(140, 0, 0)
        scroll.CanvasSize = UDim2.new(0, 0, 0, 300)
        scroll.Parent = content

        addToggle(scroll, "Custom Crosshair", 0, crosshairEnabled, function(v) crosshairEnabled = v end)
        addSlider(scroll, "Crosshair Size", 40, 3, 20, crosshairSize, "", function(v) crosshairSize = v end)
        addColorPicker(scroll, "Crosshair Color", 84, crosshairColor, function(c) crosshairColor = c end)
        addToggle(scroll, "Watermark", 204, watermarkEnabled, function(v) watermarkEnabled = v end)

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 180, 0, 30)
        btn.Position = UDim2.new(0, 0, 0, 244)
        btn.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.Text = "RESET VISUALS"
        btn.Parent = scroll
        corner(btn, 4)
        btn.MouseButton1Click:Connect(function()
            crosshairEnabled = true
            crosshairSize = 8
            crosshairColor = Color3.fromRGB(220, 0, 0)
            watermarkEnabled = true
        end)
    end

    -- SETTINGS PAGE
    showSettings = function()
        pageTitle.Text = "SETTINGS"
        clearContent()

        local function kbRow(label, y, getKey, setKey)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, 0, 0, 36)
            frame.Position = UDim2.new(0, 0, 0, y)
            frame.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
            frame.BorderSizePixel = 0
            frame.Parent = content
            corner(frame, 4); stroke(frame, Color3.fromRGB(45, 0, 0), 1)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0.6, 0, 1, 0)
            lbl.Position = UDim2.new(0, 12, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = label
            lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 12
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = frame

            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0, 100, 0, 24)
            btn.Position = UDim2.new(1, -112, 0, 6)
            btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 11
            btn.Text = getKey().Name
            btn.Parent = frame
            corner(btn, 4)

            local capturing = false
            btn.MouseButton1Click:Connect(function()
                capturing = true
                btn.Text = "..."
            end)

            UserInputService.InputBegan:Connect(function(input, processed)
                if processed then return end
                if capturing and input.UserInputType == Enum.UserInputType.Keyboard then
                    setKey(input.KeyCode)
                    btn.Text = input.KeyCode.Name
                    capturing = false
                end
            end)
        end

        kbRow("Toggle Menu", 0, function() return menuKeybind end, function(k) menuKeybind = k end)
        kbRow("Toggle Aimbot", 44, function() return aimbotKeybind end, function(k) aimbotKeybind = k end)
        kbRow("Toggle ESP", 88, function() return espKeybind end, function(k) espKeybind = k end)

        local resetBtn = Instance.new("TextButton")
        resetBtn.Size = UDim2.new(0, 200, 0, 30)
        resetBtn.Position = UDim2.new(0, 0, 0, 140)
        resetBtn.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
        resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        resetBtn.Font = Enum.Font.GothamBold
        resetBtn.TextSize = 11
        resetBtn.Text = "RESET ALL SETTINGS"
        resetBtn.Parent = content
        corner(resetBtn, 4)
        resetBtn.MouseButton1Click:Connect(function()
            aimForce = 0.45
            aimSensitivity = 1.0
            fovRadius = 220
            aimMaxDistance = 1000
            humanization = 0.0
            espMode = "Skeleton"
            espShowHeader = true
            espShowHealthNum = true
            espShowDistance = true
            espDistance = 500
            espColor = Color3.fromRGB(220, 0, 0)
            espInfoColor = Color3.fromRGB(255, 255, 255)
            espOutlineEnabled = true
            espThickness = 2
            espHeaderScale = 14
            espHeaderOpacity = 0.35
            fovCircleEnabled = true
            fovCircleColor = Color3.fromRGB(200, 0, 0)
            tracersEnabled = false
            tracersColor = Color3.fromRGB(255, 255, 255)
            crosshairEnabled = true
            crosshairColor = Color3.fromRGB(220, 0, 0)
            crosshairSize = 8
            watermarkEnabled = true
        end)
    end

    local aimbotBtn = sideBtn("Aimbot", 42, function() showAimbot() end)
    local espBtn = sideBtn("ESP", 84, function() showESP() end)
    local visualsBtn = sideBtn("World / Visuals", 126, function() showVisuals() end)
    local settingsBtn = sideBtn("Settings", 168, function() showSettings() end)

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == menuKeybind then
            win.Visible = not win.Visible
        elseif input.KeyCode == aimbotKeybind then
            setAimbotState(not aimbotEnabled)
        elseif input.KeyCode == espKeybind then
            espEnabled = not espEnabled
            if espEnabled then
                for _, p in pairs(Players:GetPlayers()) do createESP(p) end
            else
                for p, _ in pairs(espObjects) do removeESP(p) end
            end
        end
    end)

    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        sidebar.Visible = not minimized
        contentArea.Visible = not minimized
        minBtn.Text = minimized and "+" or "-"
        win.Size = minimized and UDim2.new(0, 780, 0, 36) or UDim2.new(0, 780, 0, 480)
    end)

    setActiveSide(aimbotBtn)
    showAimbot()
end

-- ================= Init =================
local savedKey = loadSavedKey()
if savedKey then
    local valid = validateKey(savedKey)
    if valid then loadMainUI() else showKeyUI() end
else
    showKeyUI()
end