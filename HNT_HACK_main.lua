
-- HNT AURORA | PRIVATE GAME EDITION
-- LocalScript - Roblox Studio
-- NPC folder: Workspace.Enemies
-- Requires NPC Humanoid + HumanoidRootPart

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- CLEAN OLD GUI
local old = playerGui:FindFirstChild("HNTAurora")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(9,17,27),
    card = Color3.fromRGB(16,31,42),
    green = Color3.fromRGB(0,255,170),
    blue = Color3.fromRGB(0,190,255),
    text = Color3.fromRGB(224,255,255),
    red = Color3.fromRGB(255,90,90)
}

local state = {
    farm = false,
    avatar = true,
    currentPage = "Trang chủ",
    target = nil,
    status = "Đang chờ",
    speed = 16
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local gui = make("ScreenGui", {
    Name = "HNTAurora",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local main = make("Frame", {
    Name = "Dashboard",
    Size = UDim2.fromScale(0.5,0.5),
    Position = UDim2.fromScale(0.25,0.25),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0
}, gui)

make("UICorner",{CornerRadius=UDim.new(0,14)},main)
make("UIStroke",{Color=C.blue,Thickness=1.5},main)

local title = make("TextLabel", {
    Size = UDim2.new(1,-50,0,42),
    Position = UDim2.fromOffset(12,3),
    BackgroundTransparency = 1,
    Text = "HNT • AURORA",
    TextColor3 = C.text,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left
},main)

local close = make("TextButton", {
    Size = UDim2.fromOffset(32,30),
    Position = UDim2.new(1,-40,0,8),
    Text = "×",
    TextSize = 22,
    TextColor3 = C.red,
    BackgroundColor3 = C.card
},main)

local search = make("TextBox", {
    Size = UDim2.new(1,-20,0,32),
    Position = UDim2.fromOffset(10,48),
    BackgroundColor3 = C.card,
    TextColor3 = C.text,
    PlaceholderText = "Tìm chức năng...",
    Text = "",
    ClearTextOnFocus = false,
    TextSize = 13
},main)
make("UICorner",{CornerRadius=UDim.new(0,7)},search)

local sidebar = make("ScrollingFrame", {
    Position = UDim2.fromOffset(10,88),
    Size = UDim2.new(0.32,-10,1,-98),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
},main)

make("UIListLayout", {
    Padding = UDim.new(0,6),
    SortOrder = Enum.SortOrder.LayoutOrder
},sidebar)

local content = make("ScrollingFrame", {
    Position = UDim2.new(0.32,5,0,88),
    Size = UDim2.new(0.68,-15,1,-98),
    BackgroundColor3 = C.card,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
},main)

make("UICorner",{CornerRadius=UDim.new(0,10)},content)

local layout = make("UIListLayout", {
    Padding = UDim.new(0,8),
    SortOrder = Enum.SortOrder.LayoutOrder
},content)

local padding = make("UIPadding", {
    PaddingTop = UDim.new(0,10),
    PaddingLeft = UDim.new(0,10),
    PaddingRight = UDim.new(0,10),
    PaddingBottom = UDim.new(0,10)
},content)

local pageLabel = make("TextLabel", {
    Size = UDim2.new(1,0,0,30),
    BackgroundTransparency = 1,
    Text = "Trang chủ",
    TextColor3 = C.green,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 0
},content)

local function clearPage()
    for _,v in ipairs(content:GetChildren()) do
        if v ~= layout and v ~= padding and v ~= pageLabel then
            v:Destroy()
        end
    end
end

local function label(text)
    return make("TextLabel", {
        Size = UDim2.new(1,0,0,35),
        BackgroundColor3 = C.bg,
        Text = text,
        TextColor3 = C.text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        LayoutOrder = 10
    },content)
end

local function button(text, callback)
    local b = make("TextButton", {
        Size = UDim2.new(1,0,0,38),
        BackgroundColor3 = C.bg,
        Text = text,
        TextColor3 = C.text,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        LayoutOrder = 10
    },content)
    make("UICorner",{CornerRadius=UDim.new(0,7)},b)
    b.Activated:Connect(callback)
    return b
end

-- CHARACTER HELPERS
local function character()
    return player.Character
end

local function root()
    local ch = character()
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local ch = character()
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

local function nearestEnemy()
    local folder = workspace:FindFirstChild("Enemies")
    local r = root()
    if not folder or not r then return nil end

    local nearest, distance = nil, math.huge

    for _,npc in ipairs(folder:GetChildren()) do
        local h = npc:FindFirstChildOfClass("Humanoid")
        local nr = npc:FindFirstChild("HumanoidRootPart")

        if h and nr and h.Health > 0 then
            local d = (nr.Position-r.Position).Magnitude
            if d < distance then
                nearest = npc
                distance = d
            end
        end
    end

    return nearest
end

local function activateTool()
    local ch = character()
    if not ch then return end

    local tool = ch:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    end
end

local function moveToEnemy(npc)
    local r = root()
    local nr = npc and npc:FindFirstChild("HumanoidRootPart")
    local h = humanoid()

    if not r or not nr or not h then return end

    local path = PathfindingService:CreatePath({
        AgentRadius = 2,
        AgentHeight = 5,
        AgentCanJump = true
    })

    local ok = pcall(function()
        path:ComputeAsync(r.Position,nr.Position)
    end)

    if not ok or path.Status ~= Enum.PathStatus.Success then
        h:MoveTo(nr.Position)
        h.MoveToFinished:Wait(1.5)
        return
    end

    for _,waypoint in ipairs(path:GetWaypoints()) do
        if not state.farm then break end
        if not npc.Parent then break end

        if waypoint.Action == Enum.PathWaypointAction.Jump then
            h.Jump = true
        end

        h:MoveTo(waypoint.Position)
        h.MoveToFinished:Wait(2)
    end
end

-- FARM LOOP
task.spawn(function()
    while task.wait(0.25) do
        if state.farm then
            local npc = nearestEnemy()
            state.target = npc

            if npc then
                state.status = "Đang tiếp cận: "..npc.Name
                local nr = npc:FindFirstChild("HumanoidRootPart")
                local r = root()

                if nr and r then
                    if (nr.Position-r.Position).Magnitude > 12 then
                        moveToEnemy(npc)
                    else
                        activateTool()
                        task.wait(0.35)
                    end
                end
            else
                state.status = "Không tìm thấy NPC"
                state.target = nil
            end
        end
    end
end)

-- PAGES
local function showPage(name)
    state.currentPage = name
    pageLabel.Text = name
    clearPage()

    if name == "Trang chủ" then
        label("HNT AURORA ADMIN")
        label("Người chơi: "..player.Name)
        label("User ID: "..player.UserId)
        label("Trạng thái: "..state.status)

        button("Làm mới thông tin",function()
            showPage("Trang chủ")
        end)

    elseif name == "Farm" then
        label("AUTO FARM • NPC")
        label("Khu vực NPC: Workspace.Enemies")

        button(state.farm and "Tắt Auto Farm" or "Bật Auto Farm",function()
            state.farm = not state.farm
            showPage("Farm")
        end)

        label("Trạng thái: "..state.status)
        label("Mục tiêu: "..(state.target and state.target.Name or "Chưa có"))

        button("Dừng di chuyển",function()
            state.farm = false
            local h = humanoid()
            if h then h:MoveTo(root().Position) end
            state.status = "Đã dừng"
            showPage("Farm")
        end)

    elseif name == "PvP" then
        label("PVP • PLAYER MONITOR")
        label("Hiển thị người chơi khác trong máy chủ.")

        for _,p in ipairs(Players:GetPlayers()) do
            if p ~= player then
                local ch = p.Character
                local h = ch and ch:FindFirstChildOfClass("Humanoid")
                label(p.Name.." | Máu: "..(h and math.floor(h.Health) or 0))
            end
        end

    elseif name == "Dịch chuyển" then
        label("DỊCH CHUYỂN")
        label("Chức năng dịch chuyển cần các điểm đến do game của bạn khai báo.")
        button("Về điểm hồi sinh",function()
            local ch = character()
            local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation",true)
            if ch and spawn then
                ch:PivotTo(spawn.CFrame + Vector3.new(0,4,0))
            end
        end)

    elseif name == "Hiển thị" then
        label("HIỂN THỊ")
        button("Ẩn / hiện Dashboard",function()
            main.Visible = not main.Visible
        end)
        button("Ẩn / hiện Avatar nổi",function()
            state.avatar = not state.avatar
            showPage("Hiển thị")
        end)
        label("Avatar nổi: "..(state.avatar and "Bật" or "Tắt"))

    elseif name == "Cài đặt" then
        label("CÀI ĐẶT")
        button("Đặt lại vị trí Dashboard",function()
            main.Position = UDim2.fromScale(0.25,0.25)
        end)
        button("Đóng Dashboard",function()
            main.Visible = false
        end)
        label("Cấu hình hiện tại chỉ lưu trong phiên chơi.")
    end
end

-- TAB BUTTONS
local tabs = {
    "Trang chủ","PvP","Farm",
    "Dịch chuyển","Hiển thị","Cài đặt"
}

local tabButtons = {}

for _,name in ipairs(tabs) do
    local b = make("TextButton", {
        Size = UDim2.new(1,-4,0,38),
        BackgroundColor3 = C.card,
        Text = name,
        TextColor3 = C.text,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold
    },sidebar)

    make("UICorner",{CornerRadius=UDim.new(0,7)},b)
    tabButtons[#tabButtons+1] = b

    b.Activated:Connect(function()
        showPage(name)
    end)
end

search:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(search.Text)
    for i,b in ipairs(tabButtons) do
        b.Visible = q == "" or string.find(
            string.lower(tabs[i]),q,1,true
        ) ~= nil
    end
end)

-- DRAG DASHBOARD
local dragging = false
local dragStart, startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position-dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,startPos.X.Offset+delta.X,
            startPos.Y.Scale,startPos.Y.Offset+delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- FLOATING AVATAR BUTTON
local avatar = make("TextButton", {
    Name = "HNTAvatar",
    Size = UDim2.fromOffset(52,52),
    Position = UDim2.new(0,15,0.5,0),
    BackgroundColor3 = C.card,
    Text = "HNT",
    TextColor3 = C.green,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    Visible = state.avatar
},gui)

make("UICorner",{CornerRadius=UDim.new(1,0)},avatar)
make("UIStroke",{Color=C.blue,Thickness=2},avatar)

avatar.Activated:Connect(function()
    main.Visible = not main.Visible
end)

close.Activated:Connect(function()
    main.Visible = false
end)

-- LIVE STATUS REFRESH
task.spawn(function()
    while gui.Parent do
        task.wait(1)
        if state.currentPage == "Farm" and main.Visible then
            showPage("Farm")
        end
        avatar.Visible = state.avatar
    end
end)

showPage("Trang chủ")
