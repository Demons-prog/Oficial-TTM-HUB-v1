--==================================================
-- TTM HUB - DEMON EDITION (MODERN UI - BY JEAN)
-- Muscle Legends
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local MUSCLE_LEGENDS_PLACE_ID = 3623096087
-- AQUÍ ESTÁN LOS DOS IDs AUTORIZADOS
local Whitelist = { UserIds = { 11564446057, 12130219110 , 8836355269 , 8234753575 }, Names = {} }

if game.PlaceId ~= MUSCLE_LEGENDS_PLACE_ID then
    warn("[TTM HUB] Solo funciona en Muscle Legends.")
    return
end

local function IsWhitelisted()
    for _, id in ipairs(Whitelist.UserIds) do
        if LocalPlayer.UserId == id then return true end
    end
    for _, name in ipairs(Whitelist.Names) do
        if LocalPlayer.Name == name then return true end
    end
    return false
end

if not IsWhitelisted() then
    warn("[TTM HUB] No autorizado.")
    return
end

--==================================================
-- ESTADO
--==================================================

local State = {
    AutoRepFarm = false,
    FastRep = false,
    UltraFastRep = false,
    AutoSell = { Enabled = false, Conn = nil, Sold = 0, Status = "Idle", SelectedPets = {}, KeepOnePerType = false },
    AutoEvo  = { Enabled = false, Conn = nil, Evolved = 0, Status = "Idle", SelectedPets = {}, KeepOneBase = false },
    AutoFarmBoss = false,
    CurrentBoss = "None",
    BossSelection = { Boss1 = true, Boss2 = true, Boss3 = true, Boss4 = true, Boss5 = true, RainbowBoss = true },
    AutoFarmingRebirth = false,
    AutoFarmingNormal = false,
    AutoJoinBrawl = false,
    AutoBrawlKill = false,
    AutoKill = false,
    AutoKillWhitelist = {},
    AutoKillTargets = {},
    SpectateTarget = nil,
    AutoBuyPet = false,
    AutoBuyAura = false,
    SelectedPet = "",
    SelectedAura = "",
    AutoOpenCrystal = false,
    SelectedCrystal = "",
    AutoSpinWheel = false,
    AntiAFK = false,
    LockPosition = false,
    ShowHealthBars = true,
    AutoEquipWeight = false,
    FastTools = false,
    SelectedTools = {},
    UI_Open = true,
    UI_Key = Enum.KeyCode.RightShift,
    ZeroDegreesPos = nil,
}

--==================================================
-- UI MODERNA
--==================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TTM_Demon_Edition"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = PlayerGui

local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Size = UDim2.new(0, 50, 0, 50)
FloatingBtn.Position = UDim2.new(0, 20, 0, 80)
FloatingBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
FloatingBtn.Text = "💀"
FloatingBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
FloatingBtn.TextSize = 24
FloatingBtn.Font = Enum.Font.GothamBold
FloatingBtn.BorderSizePixel = 0
FloatingBtn.Active = true
FloatingBtn.Draggable = true
FloatingBtn.Parent = ScreenGui
Instance.new("UICorner", FloatingBtn).CornerRadius = UDim.new(0, 12)
local FloatStroke = Instance.new("UIStroke", FloatingBtn)
FloatStroke.Color = Color3.fromRGB(180, 0, 0)
FloatStroke.Thickness = 2

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 520, 0, 340)
Main.Position = UDim2.new(0.5, -260, 0.5, -170)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)
local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Color3.fromRGB(60, 60, 70)
Stroke.Thickness = 1.5

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundTransparency = 1
TitleBar.Parent = Main

local Title = Instance.new("TextLabel", TitleBar)
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "💀 TTM HUB"
Title.TextColor3 = Color3.fromRGB(240, 240, 240)
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left

local Close = Instance.new("TextButton", TitleBar)
Close.Size = UDim2.new(0, 30, 0, 30)
Close.Position = UDim2.new(1, -75, 0, 5)
Close.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
Close.Text = "X"; Close.TextColor3 = Color3.fromRGB(200, 200, 200)
Close.Font = Enum.Font.GothamBold; Close.TextSize = 14
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 8)

local Minimize = Instance.new("TextButton", TitleBar)
Minimize.Size = UDim2.new(0, 30, 0, 30)
Minimize.Position = UDim2.new(1, -40, 0, 5)
Minimize.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
Minimize.Text = "-"; Minimize.TextColor3 = Color3.fromRGB(200, 200, 200)
Minimize.Font = Enum.Font.GothamBold; Minimize.TextSize = 16
Instance.new("UICorner", Minimize).CornerRadius = UDim.new(0, 8)

local Divider = Instance.new("Frame", Main)
Divider.Size = UDim2.new(1, -20, 0, 1)
Divider.Position = UDim2.new(0, 10, 0, 40)
Divider.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
Divider.BorderSizePixel = 0

local function SetUIVisible(v)
    State.UI_Open = v
    Main.Visible = v
    TweenService:Create(FloatingBtn, TweenInfo.new(0.2), {
        BackgroundColor3 = v and Color3.fromRGB(20, 20, 25) or Color3.fromRGB(40, 40, 45)
    }):Play()
end
Close.MouseButton1Click:Connect(function() SetUIVisible(false) end)
Minimize.MouseButton1Click:Connect(function() SetUIVisible(false) end)
FloatingBtn.MouseButton1Click:Connect(function() SetUIVisible(not State.UI_Open) end)
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == State.UI_Key then SetUIVisible(not State.UI_Open) end
end)

local NotifHolder = Instance.new("Frame", ScreenGui)
NotifHolder.Size = UDim2.new(0, 250, 1, -40)
NotifHolder.Position = UDim2.new(1, -260, 0, 20)
NotifHolder.BackgroundTransparency = 1
Instance.new("UIListLayout", NotifHolder).Padding = UDim.new(0, 10)

local function Notify(title, text)
    local N = Instance.new("Frame", NotifHolder)
    N.Size = UDim2.new(1, 0, 0, 50)
    N.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    Instance.new("UICorner", N).CornerRadius = UDim.new(0, 8)
    local NS = Instance.new("UIStroke", N)
    NS.Color = Color3.fromRGB(180, 0, 0)
    
    local T = Instance.new("TextLabel", N)
    T.Size = UDim2.new(1, -10, 0, 20)
    T.Position = UDim2.new(0, 5, 0, 5)
    T.BackgroundTransparency = 1
    T.Text = title
    T.TextColor3 = Color3.fromRGB(255, 255, 255)
    T.TextSize = 12
    T.Font = Enum.Font.GothamBold
    T.TextXAlignment = Enum.TextXAlignment.Left
    
    local D = Instance.new("TextLabel", N)
    D.Size = UDim2.new(1, -10, 0, 20)
    D.Position = UDim2.new(0, 5, 0, 25)
    D.BackgroundTransparency = 1
    D.Text = text
    D.TextColor3 = Color3.fromRGB(180, 180, 180)
    D.TextSize = 11
    D.Font = Enum.Font.Gotham
    D.TextXAlignment = Enum.TextXAlignment.Left
    
    task.delay(3, function()
        TweenService:Create(N, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
        TweenService:Create(NS, TweenInfo.new(0.3), {Transparency = 1}):Play()
        TweenService:Create(T, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
        TweenService:Create(D, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
        task.wait(0.4)
        N:Destroy()
    end)
end

local Tabs = Instance.new("ScrollingFrame", Main)
Tabs.Size = UDim2.new(0, 120, 1, -55)
Tabs.Position = UDim2.new(0, 10, 0, 45)
Tabs.BackgroundTransparency = 1
Tabs.BorderSizePixel = 0; Tabs.ScrollBarThickness = 0
Tabs.CanvasSize = UDim2.new(0, 0, 0, 0)
Tabs.AutomaticCanvasSize = Enum.AutomaticSize.Y
local TabLayout = Instance.new("UIListLayout", Tabs)
TabLayout.Padding = UDim.new(0, 5)

local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1, -145, 1, -55)
Content.Position = UDim2.new(0, 135, 0, 45)
Content.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
Content.BorderSizePixel = 0
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 12)

local CurrentPage
local Pages = {}

local function CreatePage(name)
    local P = Instance.new("ScrollingFrame")
    P.Size = UDim2.new(1, -10, 1, -10)
    P.Position = UDim2.new(0, 5, 0, 5)
    P.BackgroundTransparency = 1; P.BorderSizePixel = 0
    P.ScrollBarThickness = 2; P.Visible = false
    P.CanvasSize = UDim2.new(0, 0, 0, 0)
    P.AutomaticCanvasSize = Enum.AutomaticSize.Y
    P.Parent = Content
    local L = Instance.new("UIListLayout", P); L.Padding = UDim.new(0, 8)
    Pages[name] = P
    return P
end

local function CreateLabel(parent, title, desc)
    local L = Instance.new("TextLabel", parent)
    L.Size = UDim2.new(1, -10, 0, 45)
    L.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    L.TextColor3 = Color3.new(1, 1, 1); L.TextSize = 12
    L.Font = Enum.Font.Gotham; L.TextWrapped = true
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.Text = "  " .. title .. "\n  " .. desc
    Instance.new("UICorner", L).CornerRadius = UDim.new(0, 8)
    return L
end

local function CreateButton(parent, title, cb)
    local B = Instance.new("TextButton", parent)
    B.Size = UDim2.new(1, -10, 0, 32)
    B.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    B.Text = "  " .. title; B.TextColor3 = Color3.fromRGB(220, 220, 220)
    B.TextSize = 12; B.Font = Enum.Font.Gotham
    B.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 6)
    
    B.MouseEnter:Connect(function()
        TweenService:Create(B, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(40, 40, 45)}):Play()
    end)
    B.MouseLeave:Connect(function()
        TweenService:Create(B, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(30, 30, 35)}):Play()
    end)
    
    B.MouseButton1Click:Connect(cb)
    return B
end

local function CreateToggle(parent, title, default, cb)
    local B = Instance.new("TextButton", parent)
    B.Size = UDim2.new(1, -10, 0, 32)
    B.BackgroundColor3 = default and Color3.fromRGB(180, 0, 0) or Color3.fromRGB(30, 30, 35)
    B.Text = "  " .. title
    B.TextColor3 = Color3.new(1, 1, 1); B.TextSize = 12
    B.Font = Enum.Font.Gotham
    B.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 6)
    
    local Ind = Instance.new("Frame", B)
    Ind.Size = UDim2.new(0, 16, 0, 16)
    Ind.Position = UDim2.new(1, -24, 0.5, -8)
    Ind.BackgroundColor3 = default and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 85)
    Instance.new("UICorner", Ind).CornerRadius = UDim.new(1, 0)
    
    local on = default
    B.MouseButton1Click:Connect(function()
        on = not on
        TweenService:Create(B, TweenInfo.new(0.2), {
            BackgroundColor3 = on and Color3.fromRGB(180, 0, 0) or Color3.fromRGB(30, 30, 35)
        }):Play()
        TweenService:Create(Ind, TweenInfo.new(0.2), {
            BackgroundColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 85)
        }):Play()
        cb(on)
    end)
    return B
end

local function CreateTab(name, page)
    local B = Instance.new("TextButton", Tabs)
    B.Size = UDim2.new(1, 0, 0, 32)
    B.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
    B.Text = name; B.TextColor3 = Color3.fromRGB(180, 180, 180)
    B.TextSize = 12; B.Font = Enum.Font.GothamBold
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 8)
    
    B.MouseButton1Click:Connect(function()
        if CurrentPage then 
            CurrentPage.Visible = false 
            for _, btn in ipairs(Tabs:GetChildren()) do
                if btn:IsA("TextButton") then
                    TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(22, 22, 26), TextColor3 = Color3.fromRGB(180, 180, 180)}):Play()
                end
            end
        end
        CurrentPage = page
        page.Visible = true
        TweenService:Create(B, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(180, 0, 0), TextColor3 = Color3.new(1, 1, 1)}):Play()
    end)
end

--==================================================
-- UTILIDADES Y LÓGICA
--==================================================

local function GetCharacter() return LocalPlayer.Character end
local function GetHRP()
    local c = GetCharacter(); return c and c:FindFirstChild("HumanoidRootPart")
end

local function GetStats()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local s = ls and ls:FindFirstChild("Strength")
    local r = ls and ls:FindFirstChild("Rebirths")
    local d = ls and ls:FindFirstChild("Durability")
    return { Str = s and tonumber(s.Value) or 0, Dur = d and tonumber(d.Value) or 0, Reb = r and tonumber(r.Value) or 0 }
end

local function GetRequiredStrength() return math.floor(5000 + 2500 * GetStats().Reb) end

local function FirePunch()
    local ev = LocalPlayer:FindFirstChild("muscleEvent")
    if ev then pcall(function()
        ev:FireServer("punch", "leftHand"); ev:FireServer("punch", "rightHand")
    end) end
end

local function FireRep(n)
    local ev = LocalPlayer:FindFirstChild("muscleEvent")
    if ev then for _ = 1, n or 1 do pcall(function() ev:FireServer("rep") end) end end
end

local function StartAutoRep()
    task.spawn(function()
        local lag = false
        while State.AutoRepFarm do
            local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
            ping = (ok and ping) or 999
            if ping > 5000 then lag = true elseif ping <= 300 then lag = false end
            if not lag then FireRep(55) end
            task.wait(0.05)
        end
    end)
end

task.spawn(function()
    while true do
        if State.FastRep then
            FireRep(100)
            task.wait(0.05)
        elseif State.UltraFastRep then
            FireRep(100)
            task.wait(0.01) 
        else
            task.wait(0.1)
        end
    end
end)

--==================================================
-- PETS
--==================================================

local function GetAllPets()
    local out = {}
    local f = LocalPlayer:FindFirstChild("petsFolder")
    if not f then return out end
    for _, s in ipairs(f:GetChildren()) do
        if s:IsA("Folder") and not string.find(string.lower(s.Name), "aura") then
            for _, p in ipairs(s:GetChildren()) do table.insert(out, p) end
        elseif not string.find(string.lower(s.Name), "aura") then
            table.insert(out, s)
        end
    end
    return out
end

local function IsPetEquipped(pet)
    local eq = LocalPlayer:FindFirstChild("equippedPets")
    if not eq then return false end
    for _, h in ipairs(eq:GetChildren()) do
        if h == pet then return true end
        for _, d in ipairs(h:GetDescendants()) do
            if d:IsA("ObjectValue") and d.Value == pet then return true end
        end
    end
    return false
end

local function FindSellRemote()
    local r = ReplicatedStorage:FindFirstChild("rEvents")
    if not r then return nil end
    for _, n in ipairs({"sellPetEvent","sellPetRemote","sellPet","sellPetsEvent","sellPetFunction"}) do
        local o = r:FindFirstChild(n)
        if o and (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) then return o end
    end
end

local function SellPet(remote, pet)
    if not remote or not pet or not pet.Parent then return false end
    return pcall(function()
        if remote:IsA("RemoteFunction") then remote:InvokeServer("sellPet", pet)
        else remote:FireServer("sellPet", pet) end
    end)
end

local function StartAutoSell()
    if State.AutoSell.Enabled then return end
    State.AutoSell.Enabled = true; State.AutoSell.Sold = 0
    State.AutoSell.Conn = task.spawn(function()
        local remote = FindSellRemote()
        if not remote then State.AutoSell.Status = "No sell remote"; State.AutoSell.Enabled = false; return end
        State.AutoSell.Status = "Running"
        while State.AutoSell.Enabled do
            local groups = {}
            for _, p in ipairs(GetAllPets()) do
                if State.AutoSell.SelectedPets[p.Name] and not IsPetEquipped(p) then
                    groups[p.Name] = groups[p.Name] or {}
                    table.insert(groups[p.Name], p)
                end
            end
            for _, list in pairs(groups) do
                local limit = State.AutoSell.KeepOnePerType and (#list - 1) or #list
                for i = 1, math.max(0, limit) do
                    if not State.AutoSell.Enabled then break end
                    if SellPet(remote, list[i]) then State.AutoSell.Sold = State.AutoSell.Sold + 1 end
                    task.wait(0.03)
                end
            end
            State.AutoSell.Status = "Sold: " .. State.AutoSell.Sold
            task.wait(0.3)
        end
    end)
end

local function StopAutoSell()
    State.AutoSell.Enabled = false
    if State.AutoSell.Conn then task.cancel(State.AutoSell.Conn); State.AutoSell.Conn = nil end
    State.AutoSell.Status = "Idle"
end

local function FindEvoRemote()
    local r = ReplicatedStorage:FindFirstChild("rEvents")
    if not r then return nil end
    for _, n in ipairs({"evolvePetEvent","evolvePetRemote","evoPetEvent","evoPetRemote","petEvolutionEvent"}) do
        local o = r:FindFirstChild(n)
        if o and (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) then return o end
    end
end

local function StartAutoEvo()
    if State.AutoEvo.Enabled then return end
    State.AutoEvo.Enabled = true; State.AutoEvo.Evolved = 0
    State.AutoEvo.Conn = task.spawn(function()
        local remote = FindEvoRemote()
        if not remote then State.AutoEvo.Status = "No evo remote"; State.AutoEvo.Enabled = false; return end
        State.AutoEvo.Status = "Running"
        while State.AutoEvo.Enabled do
            local groups = {}
            for _, p in ipairs(GetAllPets()) do
                if State.AutoEvo.SelectedPets[p.Name] then
                    groups[p.Name] = groups[p.Name] or {}
                    table.insert(groups[p.Name], p)
                end
            end
            for _, list in pairs(groups) do
                local keep = State.AutoEvo.KeepOneBase and 1 or 0
                for i = 1, #list - keep do
                    if not State.AutoEvo.Enabled then break end
                    pcall(function()
                        if remote:IsA("RemoteFunction") then remote:InvokeServer("evolvePet", list[i])
                        else remote:FireServer("evolvePet", list[i]) end
                    end)
                    State.AutoEvo.Evolved = State.AutoEvo.Evolved + 1
                    task.wait(0.08)
                end
            end
            State.AutoEvo.Status = "Evolved: " .. State.AutoEvo.Evolved
            task.wait(0.5)
        end
    end)
end

local function StopAutoEvo()
    State.AutoEvo.Enabled = false
    if State.AutoEvo.Conn then task.cancel(State.AutoEvo.Conn); State.AutoEvo.Conn = nil end
    State.AutoEvo.Status = "Idle"
end

--==================================================
-- BOSS + CHEST
--==================================================

local BOSS_DISPLAY = {
    Boss1 = "Common Boss", Boss2 = "Rare Boss", Boss3 = "Epic Boss",
    Boss4 = "Legendary Boss", Boss5 = "Mythical Boss", RainbowBoss = "Rainbow Boss",
}
local ChestSeen = setmetatable({}, { __mode = "k" })

local function MakeHitbox(boss)
    if not boss then return nil end
    local e = boss:FindFirstChild("Hitbox")
    if e and e:IsA("BasePart") then return e end
    local base = boss:FindFirstChild("BossDamageHitbox", true)
        or boss:FindFirstChild("HumanoidRootPart", true)
        or boss.PrimaryPart
        or boss:FindFirstChildWhichIsA("BasePart")
    if not base then return nil end
    local hb = Instance.new("Part")
    hb.Name = "Hitbox"; hb.Size = Vector3.new(12,12,12)
    hb.Transparency = 1; hb.CanCollide = false; hb.CanTouch = true
    hb.Massless = true; hb.Anchored = false; hb.CFrame = base.CFrame
    local w = Instance.new("WeldConstraint"); w.Part0 = base; w.Part1 = hb; w.Parent = hb
    hb.Parent = boss
    return hb
end

local function GetBossList()
    local list = {}
    local ev = Workspace:FindFirstChild("Events")
    local arena = ev and ev:FindFirstChild("BossArena")
    if arena then
        for _, c in ipairs(arena:GetChildren()) do
            if c:IsA("Model") and State.BossSelection[c.Name] then table.insert(list, c) end
        end
    end
    for _, c in ipairs(CollectionService:GetTagged("BossEventBoss")) do
        if State.BossSelection[c.Name] then table.insert(list, c) end
    end
    return list
end

local function GetBossHealth(boss)
    local s = boss:FindFirstChild("stats")
    local hp = s and s:FindFirstChild("Health")
    if hp and hp:IsA("ValueBase") and type(hp.Value) == "number" then return hp.Value end
    local hum = boss:FindFirstChildOfClass("Humanoid")
    if hum then return hum.Health end
end

local function AttackTarget(target, hitbox)
    local char = GetCharacter()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local punch = char:FindFirstChild("Punch") or (bp and bp:FindFirstChild("Punch"))
    if punch and punch.Parent == bp then hum:EquipTool(punch) end
    local head = target:FindFirstChild("Head", true)
    local pos = head and head.Position or (hitbox.Position + Vector3.new(0, hitbox.Size.Y * 0.35, 0))
    hrp.CFrame = CFrame.lookAt(pos + Vector3.new(0, 8, 0), pos)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    local lh, rh = char:FindFirstChild("LeftHand"), char:FindFirstChild("RightHand")
    if lh and rh then
        pcall(function()
            firetouchinterest(hitbox, rh, 0); firetouchinterest(hitbox, rh, 1)
            firetouchinterest(hitbox, lh, 0); firetouchinterest(hitbox, lh, 1)
        end)
    end
    FirePunch()
    if punch and punch.Parent == char then pcall(function() punch:Activate() end) end
end

local function ClaimChest(boss, prompt, part)
    ChestSeen[boss] = true
    task.wait(0.3)
    local hrp = GetHRP()
    if hrp and part.Parent then
        pcall(function()
            hrp.CFrame = CFrame.lookAt(part.Position + Vector3.new(0,3,4), part.Position)
            hrp.AssemblyLinearVelocity = Vector3.zero
        end)
    end
    task.wait(0.2)
    for _ = 1, 6 do
        if not State.AutoFarmBoss or not boss.Parent then break end
        local ok = false
        if prompt and prompt.Parent and type(fireproximityprompt) == "function" then
            ok = pcall(fireproximityprompt, prompt)
        end
        if not ok then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.1)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end)
        end
        task.wait(0.5)
    end
end

local function FindChest()
    for _, c in ipairs(CollectionService:GetTagged("BossEventChest")) do
        if c:IsDescendantOf(Workspace) and not ChestSeen[c] then
            local p = c:FindFirstChild("bossChestPrompt", true)
            local part = p and p.Parent or c:FindFirstChildWhichIsA("BasePart", true)
            if part and part:IsA("BasePart") then return c, p, part end
        end
    end
end

local function StartBossFarm()
    if State.AutoFarmBoss then return end
    State.AutoFarmBoss = true
    task.spawn(function()
        while State.AutoFarmBoss do
            pcall(function()
                local chest, prompt, part = FindChest()
                if chest and part then
                    State.CurrentBoss = "Claiming chest..."
                    ClaimChest(chest, prompt, part); return
                end
                local hrp = GetHRP()
                local best, bestD = nil, math.huge
                for _, b in ipairs(GetBossList()) do
                    local hp = GetBossHealth(b)
                    if hp == nil or hp > 0 then
                        local base = b:FindFirstChild("BossDamageHitbox", true)
                            or b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart", true)
                        local d = (hrp and base) and (hrp.Position - base.Position).Magnitude or 0
                        if d < bestD then best = b; bestD = d end
                    end
                end
                if not best then State.CurrentBoss = "Waiting for boss..."; return end
                local hb = best:FindFirstChild("BossDamageHitbox", true)
                if not (hb and hb:IsA("BasePart")) then hb = MakeHitbox(best) end
                if hb then
                    State.CurrentBoss = BOSS_DISPLAY[best.Name] or best.Name
                    AttackTarget(best, hb)
                end
            end)
            task.wait(0.02)
        end
    end)
end

local function StopBossFarm()
    State.AutoFarmBoss = false
    State.CurrentBoss = "None"
    local hrp = GetHRP()
    if hrp then pcall(function() hrp.Anchored = false end) end
end

--==================================================
-- REBIRTH
--==================================================

local REBIRTH_PACK_PETS = {
    "Swift Samurai","Omega Overlord","Mythic Boss Pet","Legendary Boss Pet",
    "Rainbow Boss Pet","Zeus Spark","Epic Boss Pet",
}
local REBIRTH_NORMAL_PETS = { "Tribal Overlord", "Titanium Hydra", "Eclipse Devourer" }

local function EquipPetsByName(names, count)
    local folder = LocalPlayer:FindFirstChild("petsFolder")
    local r = ReplicatedStorage:FindFirstChild("rEvents")
    local eq = r and r:FindFirstChild("equipPetEvent")
    if not folder or not eq then return end
    local n = 0
    for _, want in ipairs(names) do
        for _, sub in ipairs(folder:GetChildren()) do
            if sub:IsA("Folder") then
                for _, pet in ipairs(sub:GetChildren()) do
                    if pet.Name == want then
                        eq:FireServer("equipPet", pet)
                        n = n + 1
                        if n >= count then return end
                    end
                end
            end
        end
    end
end

local function DoRebirthLoop(flagKey, pets)
    task.spawn(function()
        while State[flagKey] do
            local need = GetRequiredStrength()
            while GetStats().Str < need and State[flagKey] do
                FireRep(31); task.wait()
            end
            if not State[flagKey] then break end
            if pets then pcall(function() EquipPetsByName(pets, 12) end) end
            local before = GetStats().Reb
            repeat
                pcall(function()
                    ReplicatedStorage.rEvents.rebirthRemote:InvokeServer("rebirthRequest")
                end)
                task.wait(0.3)
            until GetStats().Reb > before or not State[flagKey]
        end
    end)
end

--==================================================
-- AUTO EQUIP WEIGHT
--==================================================

local function StartAutoEquipWeight()
    task.spawn(function()
        while State.AutoEquipWeight do
            local char = GetCharacter()
            local bp = LocalPlayer:FindFirstChild("Backpack")
            if char and bp then
                for _, t in ipairs(bp:GetChildren()) do
                    if t:IsA("Tool") and string.find(string.lower(t.Name), "weight") then
                        t.Parent = char
                    end
                end
            end
            task.wait(1)
        end
    end)
end

--==================================================
-- FAST TOOLS
--==================================================

local ToolsThread

local function FindToolByKeywords(kws)
    local char = GetCharacter()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local containers = {}
    if char then table.insert(containers, char) end
    if bp then table.insert(containers, bp) end
    for _, c in ipairs(containers) do
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") then
                local ln = string.lower(t.Name)
                for _, k in ipairs(kws) do
                    if string.find(ln, k) then return t end
                end
            end
        end
    end
end

local function StartFastTools()
    if ToolsThread then task.cancel(ToolsThread) end
    ToolsThread = task.spawn(function()
        while State.FastTools do
            pcall(function()
                local char = GetCharacter()
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 then return end
                local tool = FindToolByKeywords({ "punch", "weight", "push", "sit" })
                if tool then
                    if tool.Parent ~= char then hum:EquipTool(tool) end
                    if tool:FindFirstChild("attackTime") then tool.attackTime.Value = 0 end
                    for _ = 1, 6 do pcall(function() tool:Activate() end) end
                end
                FireRep(6)
            end)
            task.wait(0.01)
        end
    end)
end

--==================================================
-- BRAWL
--==================================================

local brawlEvent = ReplicatedStorage:FindFirstChild("rEvents")
brawlEvent = brawlEvent and brawlEvent:FindFirstChild("brawlEvent")
local savedPos = nil
local inBrawl = false

if brawlEvent then
    brawlEvent.OnClientEvent:Connect(function(msg)
        if msg == "brawlStarting" and State.AutoJoinBrawl and not inBrawl then
            inBrawl = true
            local char = GetCharacter()
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then savedPos = hrp.CFrame end
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            pcall(function() brawlEvent:FireServer("joinBrawl") end)
        elseif msg == "endBrawl" and inBrawl then
            task.wait(1.5)
            local hrp = GetHRP()
            if hrp and savedPos then
                hrp.CFrame = savedPos
                hrp.AssemblyLinearVelocity = Vector3.zero
            end
            inBrawl = false
        end
    end)
end

task.spawn(function()
    while true do
        if State.AutoBrawlKill and inBrawl then
            pcall(function()
                local char = GetCharacter()
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                        local thrp = plr.Character:FindFirstChild("HumanoidRootPart")
                        if hum and hum.Health > 0 and thrp then
                            hrp.CFrame = thrp.CFrame * CFrame.new(0, 0, 2.5)
                            local bp = LocalPlayer:FindFirstChild("Backpack")
                            local punch = char:FindFirstChild("Punch") or (bp and bp:FindFirstChild("Punch"))
                            local myHum = char:FindFirstChildOfClass("Humanoid")
                            if punch and punch.Parent == bp and myHum then myHum:EquipTool(punch) end
                            if punch and punch.Parent == char then
                                if punch:FindFirstChild("attackTime") then punch.attackTime.Value = 0 end
                                pcall(function() punch:Activate() end)
                            end
                            FirePunch()
                            break
                        end
                    end
                end
            end)
        end
        task.wait(0.02)
    end
end)

--==================================================
-- KILLS
--==================================================

task.spawn(function()
    while true do
        if State.AutoKill then
            pcall(function()
                local char = GetCharacter()
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local rh = char and char:FindFirstChild("RightHand")
                local lh = char and char:FindFirstChild("LeftHand")
                local bp = LocalPlayer:FindFirstChild("Backpack")
                local punch = bp and bp:FindFirstChild("Punch")
                if punch and char then punch.Parent = char end
                if punch and punch:FindFirstChild("attackTime") then punch.attackTime.Value = 0 end
                if punch then pcall(function() punch:Activate() end) end

                if hrp and rh and lh then
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer and not State.AutoKillWhitelist[plr.Name] and plr.Character then
                            local thrp = plr.Character:FindFirstChild("HumanoidRootPart")
                            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                            if thrp and hum and hum.Health > 0 then
                                pcall(function()
                                    hrp.CFrame = thrp.CFrame * CFrame.new(0, 0, 2)
                                    firetouchinterest(rh, thrp, 1)
                                    firetouchinterest(lh, thrp, 1)
                                    firetouchinterest(rh, thrp, 0)
                                    firetouchinterest(lh, thrp, 0)
                                end)
                                FirePunch()
                                break
                            end
                        end
                    end
                end
            end)
        end
        task.wait(0.01)
    end
end)

task.spawn(function()
    while true do
        if State.SpectateTarget then
            local plr = Players:FindFirstChild(State.SpectateTarget)
            if plr and plr.Character then
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hum then Workspace.CurrentCamera.CameraSubject = hum end
            end
        end
        task.wait(0.2)
    end
end)

--==================================================
-- CRYSTALS
--==================================================

task.spawn(function()
    while true do
        if State.AutoOpenCrystal and State.SelectedCrystal ~= "" then
            pcall(function()
                local r = ReplicatedStorage:FindFirstChild("rEvents")
                local rf = r and r:FindFirstChild("openCrystalRemote")
                if rf then rf:InvokeServer("openCrystal", State.SelectedCrystal) end
            end)
            task.wait(0.3)
        else
            task.wait(0.5)
        end
    end
end)

local CPetShopFolder = ReplicatedStorage:FindFirstChild("cPetShopFolder")
local CPetShopRemote = ReplicatedStorage:FindFirstChild("cPetShopRemote")

task.spawn(function()
    while true do
        if State.AutoBuyPet and State.SelectedPet ~= "" and CPetShopFolder and CPetShopRemote then
            local name = State.SelectedPet:match("^(.-)%s*%(") or State.SelectedPet
            local obj = CPetShopFolder:FindFirstChild(name)
            if obj then pcall(function() CPetShopRemote:InvokeServer(obj) end) end
            task.wait(0.2)
        elseif State.AutoBuyAura and State.SelectedAura ~= "" and CPetShopFolder and CPetShopRemote then
            local name = State.SelectedAura:match("^(.-)%s*%(") or State.SelectedAura
            local obj = CPetShopFolder:FindFirstChild(name)
            if obj then pcall(function() CPetShopRemote:InvokeServer(obj) end) end
            task.wait(0.2)
        else
            task.wait(0.5)
        end
    end
end)

--==================================================
-- MISC (ANTI-AFK, SPIN, LOCK)
--==================================================

local antiAfkConn
local lockConn
local lockCFrame

task.spawn(function()
    while true do
        if State.AutoSpinWheel then
            pcall(function()
                local r = ReplicatedStorage:FindFirstChild("rEvents")
                local rf = r and r:FindFirstChild("openFortuneWheelRemote")
                if rf then rf:InvokeServer("openFortuneWheel") end
            end)
        end
        task.wait(0.5)
    end
end)

local function ApplyAntiAFK(on)
    if on then
        if antiAfkConn then antiAfkConn:Disconnect() end
        antiAfkConn = LocalPlayer.Idled:Connect(function()
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end)
    elseif antiAfkConn then
        antiAfkConn:Disconnect(); antiAfkConn = nil
    end
end

local function ApplyLock(on)
    if on then
        local hrp = GetHRP()
        if hrp then lockCFrame = hrp.CFrame end
        if lockConn then lockConn:Disconnect() end
        lockConn = RunService.Heartbeat:Connect(function()
            if not State.LockPosition then return end
            local hrp2 = GetHRP()
            if hrp2 and lockCFrame then
                hrp2.AssemblyLinearVelocity = Vector3.zero
                hrp2.CFrame = lockCFrame
            end
        end)
    else
        if lockConn then lockConn:Disconnect(); lockConn = nil end
        lockCFrame = nil
    end
end

--==================================================
-- CREAR PESTAÑAS Y CONECTAR (UI)
--==================================================

-- HOME
local HomePage = CreatePage("Home")
CreateLabel(HomePage, "TTM HUB", "Demon Edition - By Jean")
CreateLabel(HomePage, "Jugador", LocalPlayer.Name .. " (" .. LocalPlayer.UserId .. ")")
CreateLabel(HomePage, "Juego", "Muscle Legends")
CreateLabel(HomePage, "Créditos", "Creado por Jean")
CreateTab("Home", HomePage)

-- STATS / FARM
local FarmPage = CreatePage("Farm")
CreateLabel(FarmPage, "Farm", "Auto Rep y estadísticas")
CreateToggle(FarmPage, "Fast Rep: 100 reps/s", false, function(v)
    State.FastRep = v
    if v then State.UltraFastRep = false end
end)
CreateToggle(FarmPage, "Ultra Fast Rep: 1000 reps/s", false, function(v)
    State.UltraFastRep = v
    if v then State.FastRep = false end
end)
CreateToggle(FarmPage, "Auto Rep Farm", false, function(v)
    State.AutoRepFarm = v
    if v then StartAutoRep() end
end)
CreateToggle(FarmPage, "Auto Equip Weight", false, function(v)
    State.AutoEquipWeight = v
    if v then StartAutoEquipWeight() end
end)
CreateTab("Farm", FarmPage)

-- PETS
local PetsPage = CreatePage("Pets")
CreateLabel(PetsPage, "Pets", "Auto Sell / Auto Evo")
for _, petName in ipairs({"Spore Beast","Rift Hydra","Phase Mantis","Nebula Moth","Lunar Slug","UFO Axolotl"}) do
    CreateToggle(PetsPage, "Vender " .. petName, false, function(v)
        State.AutoSell.SelectedPets[petName] = v
    end)
end
CreateToggle(PetsPage, "Mantener 1 por tipo (sell)", false, function(v) State.AutoSell.KeepOnePerType = v end)
CreateToggle(PetsPage, "AUTO SELL", false, function(v)
    if v then StartAutoSell() else StopAutoSell() end
end)
CreateLabel(PetsPage, "Auto Evo", "Selecciona abajo las que quieras evolucionar")
for _, petName in ipairs({"Spore Beast","Rift Hydra","Phase Mantis","Nebula Moth"}) do
    CreateToggle(PetsPage, "Evo " .. petName, false, function(v)
        State.AutoEvo.SelectedPets[petName] = v
    end)
end
CreateToggle(PetsPage, "Mantener 1 base (evo)", false, function(v) State.AutoEvo.KeepOneBase = v end)
CreateToggle(PetsPage, "AUTO EVO", false, function(v)
    if v then StartAutoEvo() else StopAutoEvo() end
end)
CreateTab("Pets", PetsPage)

-- BOSSES
local BossPage = CreatePage("Bosses")
CreateLabel(BossPage, "Bosses", "Auto Farm Arena")
CreateToggle(BossPage, "AUTO FARM BOSS ARENA", false, function(v)
    if v then StartBossFarm() else StopBossFarm() end
end)
for _, bossKey in ipairs({"Boss1","Boss2","Boss3","Boss4","Boss5","RainbowBoss"}) do
    CreateToggle(BossPage, "Farmear " .. (BOSS_DISPLAY[bossKey] or bossKey), true, function(v)
        State.BossSelection[bossKey] = v
    end)
end
CreateTab("Bosses", BossPage)

-- REBIRTHS
local RebirthPage = CreatePage("Rebirths")
CreateLabel(RebirthPage, "Rebirths", "Normal + Packs")
CreateToggle(RebirthPage, "AUTO REBIRTH NORMAL", false, function(v)
    State.AutoFarmingNormal = v
    if v then DoRebirthLoop("AutoFarmingNormal", nil) end
end)
CreateToggle(RebirthPage, "AUTO REBIRTH PACKS", false, function(v)
    State.AutoFarmingRebirth = v
    if v then DoRebirthLoop("AutoFarmingRebirth", REBIRTH_PACK_PETS) end
end)
CreateTab("Rebirths", RebirthPage)

-- BRAWL
local BrawlPage = CreatePage("Brawl")
CreateLabel(BrawlPage, "Brawl", "Auto Join / Auto Win")
CreateToggle(BrawlPage, "AUTO JOIN BRAWL", false, function(v) State.AutoJoinBrawl = v end)
CreateToggle(BrawlPage, "AUTO WIN BRAWL", false, function(v) State.AutoBrawlKill = v end)
CreateTab("Brawl", BrawlPage)

-- KILLS
local KillsPage = CreatePage("Kills")
CreateLabel(KillsPage, "Kills", "Auto Kill + Whitelist amigos")
CreateToggle(KillsPage, "AUTO KILL", false, function(v) State.AutoKill = v end)
CreateButton(KillsPage, "Whitelist: agregar TODOS mis amigos", function()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and LocalPlayer:IsFriendsWith(plr.UserId) then
            State.AutoKillWhitelist[plr.Name] = true
        end
    end
end)
CreateButton(KillsPage, "Whitelist: limpiar", function()
    State.AutoKillWhitelist = {}
end)
CreateTab("Kills", KillsPage)

-- CRYSTALS
local CrystalPage = CreatePage("Crystals")
CreateLabel(CrystalPage, "Crystals", "Auto Open / Buy Pets / Buy Auras")
for _, c in ipairs({"Blue Crystal","Green Crystal","Frost Crystal","Mythical Crystal","Inferno Crystal","Legends Crystal","Alien Crystal","Jungle Crystal","Industrial Crystal","Zero Degrees Crystal","Galaxy Oracle Crystal"}) do
    CreateButton(CrystalPage, "Seleccionar: " .. c, function()
        State.SelectedCrystal = c
    end)
end
CreateToggle(CrystalPage, "AUTO OPEN CRYSTAL", false, function(v) State.AutoOpenCrystal = v end)
CreateLabel(CrystalPage, "Buy Pets", "Compra mascotas de la tienda")
for _, p in ipairs({"Spore Beast","Rift Hydra","Phase Mantis","Nebula Moth","Core Pup","Volt Talon","Reactor Beast","Plasma Ravager"}) do
    CreateButton(CrystalPage, "Pet: " .. p, function() State.SelectedPet = p end)
end
CreateToggle(CrystalPage, "AUTO BUY PET", false, function(v) State.AutoBuyPet = v end)
CreateTab("Crystals", CrystalPage)

-- EXTRAS
local ExtrasPage = CreatePage("Extras")
CreateLabel(ExtrasPage, "Extras", "Anti-AFK, Spin, Lock, Fast Tools, Teletransporte")
CreateToggle(ExtrasPage, "ANTI-AFK", false, function(v)
    State.AntiAFK = v
    ApplyAntiAFK(v)
end)
CreateToggle(ExtrasPage, "SPIN FORTUNE WHEEL", false, function(v) State.AutoSpinWheel = v end)
CreateToggle(ExtrasPage, "BLOQUEAR POSICIÓN", false, function(v)
    State.LockPosition = v
    ApplyLock(v)
end)
CreateToggle(ExtrasPage, "FAST TOOLS", false, function(v)
    State.FastTools = v
    if v then StartFastTools() elseif ToolsThread then task.cancel(ToolsThread); ToolsThread = nil end
end)
CreateLabel(ExtrasPage, "Gimnasio de Cero Grados", "Ponte frente al portal y presiona el botón de abajo para guardar la ubicación.")
CreateButton(ExtrasPage, "1. Guardar mi ubicación actual (Portal)", function()
    local hrp = GetHRP()
    if hrp then
        State.ZeroDegreesPos = hrp.CFrame
        Notify("Guardado", "Posición del portal guardada.")
    end
end)
CreateButton(ExtrasPage, "2. Teletransportarse al Portal", function()
    local hrp = GetHRP()
    if hrp and State.ZeroDegreesPos then
        hrp.CFrame = State.ZeroDegreesPos
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end)
CreateTab("Extras", ExtrasPage)

--==================================================
-- INICIALIZACIÓN
--==================================================

CurrentPage = HomePage
HomePage.Visible = true
for _, btn in ipairs(Tabs:GetChildren()) do
    if btn:IsA("TextButton") and btn.Text == "Home" then
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(180, 0, 0), TextColor3 = Color3.new(1, 1, 1)}):Play()
    end
end

print("[TTM HUB] Demon Edition cargado correctamente.")
print("[TTM HUB] Creado por Jean 💀.")
