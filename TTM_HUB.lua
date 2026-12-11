--==================================================
-- TTM HUB x JENS PRIV (FUSIÓN DEFINITIVA COMPLETA)
-- UI: WindUI | Créditos: Jean & Jens
--==================================================

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- === WHITELIST ===
local MUSCLE_LEGENDS_PLACE_ID = 3623096087
local Whitelist = { UserIds = { 11564446057, 12130219110, 8836355269 , 11726112667 }, Names = {} }

if game.PlaceId ~= MUSCLE_LEGENDS_PLACE_ID then
    return warn("[TTM HUB] Solo funciona en Muscle Legends.")
end

local isWhitelisted = false
for _, id in ipairs(Whitelist.UserIds) do
    if player.UserId == id then isWhitelisted = true break end
end
if not isWhitelisted then
    return warn("[TTM HUB] No autorizado.")
end

-- === ESTADO ===
local State = {
    AutoRepFarm = false, FastRep = false, UltraFastRep = false,
    AutoSell = { Enabled = false, SelectedPets = {}, KeepOnePerType = false },
    AutoEvo = { Enabled = false, SelectedPets = {}, KeepOneBase = false },
    AutoFarmBoss = false, BossSelection = { Boss1 = true, Boss2 = true, Boss3 = true, Boss4 = true, Boss5 = true, RainbowBoss = true },
    AutoFarmingNormal = false, AutoFarmingRebirth = false,
    AutoJoinBrawl = false, AutoBrawlKill = false, AutoKill = false, AutoKillWhitelist = {},
    AutoOpenCrystal = false, SelectedCrystal = "",
    AutoBuyPet = false, SelectedPet = "", AutoBuyAura = false, SelectedAura = "",
    AutoSpinWheel = false, AntiAFK = false, LockPosition = false, FastTools = false,
    ZeroDegreesPos = nil, Noclip = false, InfJump = false, ESP = false,
    ModoFarm = "Normal", AutoEquipWeight = false, Speed = 16, Jump = 50
}

-- === CARGAR WINDUI ===
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
WindUI.TransparencyValue = 0.45

local function tema(nombre, acento, fondo, texto)
    WindUI:AddTheme({
        Name = nombre, Accent = Color3.fromHex(acento), Dialog = Color3.fromHex(fondo),
        Outline = Color3.fromHex(acento), Text = Color3.fromHex(texto),
        Placeholder = Color3.fromHex("#9aa0a6"), Background = Color3.fromHex(fondo),
        Button = Color3.fromHex(acento), Icon = Color3.fromHex(texto),
    })
end
tema("Demon", "#e02424", "#0a0505", "#ffffff")
tema("Azul", "#1e6bff", "#0a1a3a", "#ffffff")
tema("Verde", "#22c55e", "#0a2a14", "#ffffff")
tema("Blanco", "#e8e8e8", "#f4f4f4", "#111111")

WindUI:SetTheme("Demon")

local Window = WindUI:CreateWindow({
    Title = "💀 TTM HUB x JENS",
    Author = "Créditos: Jean & Jens",
    Folder = "TTM_Jens",
    Transparent = true,
    Theme = "Demon",
})

-- === UTILIDADES ===
local function GetCharacter() return player.Character end
local function GetHRP() local c = GetCharacter(); return c and c:FindFirstChild("HumanoidRootPart") end
local function GetHum() local c = GetCharacter(); return c and c:FindFirstChildOfClass("Humanoid") end

local function GetStats()
    local ls = player:FindFirstChild("leaderstats")
    local s = ls and ls:FindFirstChild("Strength")
    local r = ls and ls:FindFirstChild("Rebirths")
    return { Str = s and tonumber(s.Value) or 0, Reb = r and tonumber(r.Value) or 0 }
end
local function GetRequiredStrength() return math.floor(5000 + 2500 * GetStats().Reb) end

local function FirePunch()
    local ev = player:FindFirstChild("muscleEvent")
    if ev then pcall(function() ev:FireServer("punch", "leftHand"); ev:FireServer("punch", "rightHand") end) end
end
local function FireRep(n)
    local ev = player:FindFirstChild("muscleEvent")
    if ev then for _ = 1, n or 1 do pcall(function() ev:FireServer("rep") end) end end
end

-- === SISTEMA DE AUTO REP ===
local function StartAutoRep()
    task.spawn(function()
        local lag = false
        while State.AutoRepFarm do
            local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
            ping = (ok and ping) or 999
            if ping > 5000 then lag = true elseif ping <= 300 then lag = false end
            if not lag then
                if State.FastRep then FireRep(100); task.wait(0.05)
                elseif State.UltraFastRep then FireRep(100); task.wait(0.01)
                else FireRep(55); task.wait(0.05) end
            else
                task.wait(0.1)
            end
        end
    end)
end

-- === PETS ===
local function GetAllPets()
    local out = {}
    local f = player:FindFirstChild("petsFolder")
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
    local eq = player:FindFirstChild("equippedPets")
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
    local r = RS:FindFirstChild("rEvents")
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
    State.AutoSell.Enabled = true
    task.spawn(function()
        local remote = FindSellRemote()
        if not remote then State.AutoSell.Enabled = false; return end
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
                    SellPet(remote, list[i])
                    task.wait(0.03)
                end
            end
            task.wait(0.3)
        end
    end)
end

local function FindEvoRemote()
    local r = RS:FindFirstChild("rEvents")
    if not r then return nil end
    for _, n in ipairs({"evolvePetEvent","evolvePetRemote","evoPetEvent","evoPetRemote","petEvolutionEvent"}) do
        local o = r:FindFirstChild(n)
        if o and (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) then return o end
    end
end

local function StartAutoEvo()
    if State.AutoEvo.Enabled then return end
    State.AutoEvo.Enabled = true
    task.spawn(function()
        local remote = FindEvoRemote()
        if not remote then State.AutoEvo.Enabled = false; return end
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
                    task.wait(0.08)
                end
            end
            task.wait(0.5)
        end
    end)
end

-- === BOSSES ===
local BOSS_DISPLAY = { Boss1 = "Common", Boss2 = "Rare", Boss3 = "Epic", Boss4 = "Legendary", Boss5 = "Mythical", RainbowBoss = "Rainbow" }
local ChestSeen = setmetatable({}, { __mode = "k" })

local function MakeHitbox(boss)
    if not boss then return nil end
    local e = boss:FindFirstChild("Hitbox")
    if e and e:IsA("BasePart") then return e end
    local base = boss:FindFirstChild("BossDamageHitbox", true) or boss:FindFirstChild("HumanoidRootPart", true) or boss.PrimaryPart or boss:FindFirstChildWhichIsA("BasePart")
    if not base then return nil end
    local hb = Instance.new("Part")
    hb.Name = "Hitbox"; hb.Size = Vector3.new(12,12,12); hb.Transparency = 1; hb.CanCollide = false; hb.CanTouch = true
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
    local bp = player:FindFirstChild("Backpack")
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
        if prompt and prompt.Parent and type(fireproximityprompt) == "function" then ok = pcall(fireproximityprompt, prompt) end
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
                if chest and part then ClaimChest(chest, prompt, part); return end
                local hrp = GetHRP()
                local best, bestD = nil, math.huge
                for _, b in ipairs(GetBossList()) do
                    local hp = GetBossHealth(b)
                    if hp == nil or hp > 0 then
                        local base = b:FindFirstChild("BossDamageHitbox", true) or b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart", true)
                        local d = (hrp and base) and (hrp.Position - base.Position).Magnitude or 0
                        if d < bestD then best = b; bestD = d end
                    end
                end
                if not best then return end
                local hb = best:FindFirstChild("BossDamageHitbox", true)
                if not (hb and hb:IsA("BasePart")) then hb = MakeHitbox(best) end
                if hb then AttackTarget(best, hb) end
            end)
            task.wait(0.02)
        end
    end)
end

-- === REBIRTH ===
local REBIRTH_PACK_PETS = {"Swift Samurai","Omega Overlord","Mythic Boss Pet","Legendary Boss Pet","Rainbow Boss Pet","Zeus Spark","Epic Boss Pet"}
local function EquipPetsByName(names, count)
    local folder = player:FindFirstChild("petsFolder")
    local r = RS:FindFirstChild("rEvents")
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

local function DoRebirthLoop(flagKey, usePacks)
    task.spawn(function()
        while State[flagKey] do
            if usePacks then pcall(function() EquipPetsByName(REBIRTH_PACK_PETS, 12) end) end
            task.wait(0.5)
            local need = GetRequiredStrength()
            while GetStats().Str < need and State[flagKey] do
                FireRep(31); task.wait()
            end
            if not State[flagKey] then break end
            local before = GetStats().Reb
            repeat
                pcall(function() RS.rEvents.rebirthRemote:InvokeServer("rebirthRequest") end)
                task.wait(0.3)
            until GetStats().Reb > before or not State[flagKey]
            task.wait(1)
        end
    end)
end

-- === UI WINDUI ===

-- 1. FARM & REPS
local TabFarm = Window:Tab({ Title = "Farm & Reps", Icon = "dumbbell" })
TabFarm:Dropdown({
    Title = "Velocidad de Reps",
    Values = { "Normal (55 r/s)", "Fast Rep (100 r/s)", "Ultra Fast (1000 r/s)" },
    Value = "Normal (55 r/s)",
    Callback = function(o)
        State.FastRep = (o == "Fast Rep (100 r/s)")
        State.UltraFastRep = (o == "Ultra Fast (1000 r/s)")
    end,
})
TabFarm:Toggle({ Title = "Auto Rep Farm", Value = false, Callback = function(e) State.AutoRepFarm = e; if e then StartAutoRep() end end })
TabFarm:Toggle({ Title = "Auto Equipar Pesa", Value = false, Callback = function(e)
    task.spawn(function()
        while e do
            local bp = player:FindFirstChild("Backpack")
            local char = GetCharacter()
            if bp and char then
                for _, t in ipairs(bp:GetChildren()) do
                    if t:IsA("Tool") and string.find(string.lower(t.Name), "weight") then t.Parent = char end
                end
            end
            task.wait(1)
        end
    end)
end })

-- 2. REBIRTHS
local TabReb = Window:Tab({ Title = "Rebirths", Icon = "refresh-cw" })
TabReb:Toggle({ Title = "Auto Rebirth Normal (Farm + Renace)", Value = false, Callback = function(e) State.AutoFarmingNormal = e; if e then DoRebirthLoop("AutoFarmingNormal", false) end end })
TabReb:Toggle({ Title = "Auto Rebirth Packs (Equipa mascotas + Renace)", Value = false, Callback = function(e) State.AutoFarmingRebirth = e; if e then DoRebirthLoop("AutoFarmingRebirth", true) end end })

-- 3. BOSSES
local TabBoss = Window:Tab({ Title = "Bosses", Icon = "swords" })
TabBoss:Toggle({ Title = "Auto Farm Boss Arena", Value = false, Callback = function(e) State.AutoFarmBoss = e; if e then StartBossFarm() end end })
for _, boss in ipairs({"Boss1", "Boss2", "Boss3", "Boss4", "Boss5", "RainbowBoss"}) do
    TabBoss:Toggle({ Title = "Farmear " .. (BOSS_DISPLAY[boss] or boss), Value = true, Callback = function(e) State.BossSelection[boss] = e end })
end

-- 4. PETS
local TabPets = Window:Tab({ Title = "Pets (Vender/Evo)", Icon = "paw-print" })
TabPets:Dropdown({ Title = "Mascota a Vender", Values = {"Spore Beast","Rift Hydra","Phase Mantis","Nebula Moth","Lunar Slug","UFO Axolotl"}, Callback = function(o) State.AutoSell.SelectedPets[o] = true end })
TabPets:Toggle({ Title = "Mantener 1 por tipo (Vender)", Value = false, Callback = function(e) State.AutoSell.KeepOnePerType = e end })
TabPets:Toggle({ Title = "AUTO SELL", Value = false, Callback = function(e) if e then StartAutoSell() else State.AutoSell.Enabled = false end end })
TabPets:Dropdown({ Title = "Mascota a Evolucionar", Values = {"Spore Beast","Rift Hydra","Phase Mantis","Nebula Moth"}, Callback = function(o) State.AutoEvo.SelectedPets[o] = true end })
TabPets:Toggle({ Title = "AUTO EVO", Value = false, Callback = function(e) if e then StartAutoEvo() else State.AutoEvo.Enabled = false end end })

-- 5. COMBATE / KILLS
local TabKills = Window:Tab({ Title = "Kills & Brawl", Icon = "skull" })
TabKills:Toggle({ Title = "Auto Kill Jugadores", Value = false, Callback = function(e) State.AutoKill = e end })
TabKills:Button({ Title = "Whitelist: Agregar TODOS mis amigos", Callback = function()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and player:IsFriendsWith(plr.UserId) then State.AutoKillWhitelist[plr.Name] = true end
    end
end })
TabKills:Button({ Title = "Whitelist: Limpiar Lista", Callback = function() State.AutoKillWhitelist = {} end })
TabKills:Toggle({ Title = "Auto Join Brawl", Value = false, Callback = function(e) State.AutoJoinBrawl = e end })
TabKills:Toggle({ Title = "Auto Win Brawl", Value = false, Callback = function(e) State.AutoBrawlKill = e end })

-- 6. JUGADOR / MISC (ESTADÍSTICAS Y RULETA)
local TabMisc = Window:Tab({ Title = "Jugador & Extras", Icon = "user" })
TabMisc:Slider({ Title = "Velocidad", Value = { Min = 16, Max = 250, Default = 16 }, Callback = function(v) if GetHum() then GetHum().WalkSpeed = v end end })
TabMisc:Slider({ Title = "Salto", Value = { Min = 50, Max = 300, Default = 50 }, Callback = function(v) if GetHum() then GetHum().UseJumpPower = true; GetHum().JumpPower = v end end })
TabMisc:Toggle({ Title = "Noclip", Value = false, Callback = function(e) State.Noclip = e end })
TabMisc:Toggle({ Title = "Salto Infinito", Value = false, Callback = function(e) State.InfJump = e end })
TabMisc:Toggle({ Title = "Anti-AFK", Value = false, Callback = function(e) State.AntiAFK = e end })
TabMisc:Toggle({ Title = "Auto Girar Ruleta (Fortune Wheel)", Value = false, Callback = function(e) State.AutoSpinWheel = e end })

local StatLabel = TabMisc:Paragraph({ Title = "Rendimiento de Fuerza", Desc = "Calculando..." })
task.spawn(function()
    local lastStr = GetStats().Str
    local lastTime = tick()
    while true do
        task.wait(5)
        local currentStr = GetStats().Str
        local currentTime = tick()
        local timeDiff = currentTime - lastTime
        if timeDiff > 0 then
            local rate = (currentStr - lastStr) / timeDiff
            local function format(n)
                if n >= 1e12 then return string.format("%.2fT", n/1e12)
                elseif n >= 1e9 then return string.format("%.2fB", n/1e9)
                elseif n >= 1e6 then return string.format("%.2fM", n/1e6)
                elseif n >= 1e3 then return string.format("%.2fK", n/1e3)
                else return string.format("%.0f", n) end
            end
            local txt = string.format("Hora: %s\nDía: %s\nSemana: %s\nMes: %s", format(rate*3600), format(rate*86400), format(rate*604800), format(rate*2592000))
            if StatLabel and StatLabel.SetDesc then StatLabel:SetDesc(txt) end
            lastStr = currentStr
            lastTime = currentTime
        end
    end
end)

TabMisc:Button({ Title = "1. Guardar Ubicación (Portal Cero Grados)", Callback = function() local hrp = GetHRP(); if hrp then State.ZeroDegreesPos = hrp.CFrame end end })
TabMisc:Button({ Title = "2. Teletransportarse al Portal", Callback = function() local hrp = GetHRP(); if hrp and State.ZeroDegreesPos then hrp.CFrame = State.ZeroDegreesPos; hrp.AssemblyLinearVelocity = Vector3.zero end end })

-- 7. AJUSTES / TEMAS
local TabSet = Window:Tab({ Title = "Ajustes", Icon = "settings" })
TabSet:Dropdown({ Title = "Color del Menú", Values = { "Demon (Rojo)", "Azul", "Verde", "Blanco" }, Value = "Demon (Rojo)", Callback = function(c)
    if c == "Azul" then WindUI:SetTheme("Azul")
    elseif c == "Verde" then WindUI:SetTheme("Verde")
    elseif c == "Blanco" then WindUI:SetTheme("Blanco")
    else WindUI:SetTheme("Demon") end
end })

-- === LÓGICA DE JUGADOR (NOCLIP / INFJUMP) ===
RunService.Stepped:Connect(function()
    if State.Noclip and GetCharacter() then
        for _, p in ipairs(GetCharacter():GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
end)
UIS.JumpRequest:Connect(function()
    if State.InfJump and GetHum() then GetHum():ChangeState(Enum.HumanoidStateType.Jumping) end
end)
player.Idled:Connect(function()
    if State.AntiAFK then VU:CaptureController(); VU:ClickButton2(Vector2.new()) end
end)

-- === AUTO KILL Y RULETA (LÓGICA) ===
task.spawn(function()
    while true do
        if State.AutoKill then
            pcall(function()
                local char = GetCharacter()
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= player and not State.AutoKillWhitelist[plr.Name] and plr.Character then
                            local thrp = plr.Character:FindFirstChild("HumanoidRootPart")
                            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                            if thrp and hum and hum.Health > 0 then
                                hrp.CFrame = thrp.CFrame * CFrame.new(0, 0, 2)
                                FirePunch()
                                break
                            end
                        end
                    end
                end
            end)
        end
        task.wait(0.1)
    end
end)

task.spawn(function()
    while true do
        if State.AutoSpinWheel then
            pcall(function()
                local r = RS:FindFirstChild("rEvents")
                local rf = r and r:FindFirstChild("openFortuneWheelRemote")
                if rf then rf:InvokeServer("openFortuneWheel") end
            end)
        end
        task.wait(0.5)
    end
end)

print("[TTM HUB x JENS] Fusion cargada correctamente.")
print("[TTM HUB] Créditos: Jean & Jens.")
