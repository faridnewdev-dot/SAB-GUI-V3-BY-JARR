--[[
    🌟🌟🌟 AMBARUS BRAINROT GOD MODE 🌟🌟🌟
    💎 30+ FITUR | PLAYER SELECTOR | REAL DATA | VISIBLE HITBOX 💎
    👑 Dipersembahkan untuk TUANKU AmbaQu 👑
    🔮 JMK48 | King dari segala King 🔮
    🧠 STEAL A BRAINROT - GOD EDITION 🧠
    🛡️ ENHANCED ANTI DETECTION | SMART TELEPORT 🛡️
]]

-- ============================================
-- ENHANCED ANTI DETECTION SYSTEM
-- ============================================
task.spawn(function()
    -- Hook metamethod untuk block semua kick/ban
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local args = {...}
        local method = getnamecallmethod()
        local selfStr = tostring(self):lower()
        
        if method == "Kick" or method == "Ban" then
            return nil
        end
        
        if selfStr:find("ban") or selfStr:find("kick") or selfStr:find("detect") or selfStr:find("anticheat") then
            return nil
        end
        
        if method == "FireServer" and (selfStr:find("report") or selfStr:find("moderate")) then
            return nil
        end
        
        return oldNamecall(self, ...)
    end)
    
    -- Hook index untuk block detection
    local oldIndex
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        if tostring(key):lower():find("detected") or tostring(key):lower():find("flagged") then
            return false
        end
        return oldIndex(self, key)
    end)
end)

-- Remote Destroyer
for _, v in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
    pcall(function()
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            local n = v.Name:lower()
            if n:find("ban") or n:find("kick") or n:find("anticheat") or n:find("detect") or n:find("report") then
                v:Destroy()
            end
        end
    end)
end

-- ============================================
-- SERVICES
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VU = game:GetService("VirtualUser")
local WS = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Cam = WS.CurrentCamera
local CG = (gethui and gethui()) or game:GetService("CoreGui")
local RS = game:GetService("ReplicatedStorage")

local Plr = Players.LocalPlayer
local Char = Plr.Character or Plr.CharacterAdded:Wait()
local Hum = Char:WaitForChild("Humanoid")
local Root = Char:WaitForChild("HumanoidRootPart")

-- ============================================
-- FLAGS
-- ============================================
local F = {
    AutoTake = false, TargetPlayer = nil, TargetBrainrotName = nil,
    SmartTeleport = true, ReturnToBase = true,
    DupeEnabled = false, DupeBrainrotName = nil, DupeAmount = 1,
    DupeBatch = false, DupeCooldown = 0.1,
    FreezeTrade = false,
    HitboxVisible = false, HitboxSize = 5,
    AntiStun = false, AntiGrab = false,
    SpeedWalk = false, SpeedAmount = 50,
    Fly = false, FlySpd = 50,
    Noclip = false, InfJump = false,
    AntiVoid = false, AntiAFK = true,
    ESP = false, BrainrotESP = false,
    FullBright = false, NoFall = false,
}

local ESPObjs = {}
local HitboxCircle = nil
local SavedBasePos = nil

-- ============================================
-- DATA COLLECTOR - AMBIL DATA REAL DARI GAME!
-- ============================================
local function ScanGameBrainrots()
    local brainrots = {}
    local seen = {}
    
    -- Scan workspace
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("Tool") or v:IsA("Model") then
            local name = v.Name
            if not seen[name] and (name:lower():find("brainrot") or name:lower():find("skibidi") or name:lower():find("sigma") or name:lower():find("ohio") or name:lower():find("rizzler") or name:lower():find("gyatt")) then
                seen[name] = true
                table.insert(brainrots, {Name = name, Object = v, Location = v:GetPivot() or (v.PrimaryPart and v.PrimaryPart.CFrame)})
            end
        end
    end
    
    -- Scan player inventories
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            for _, v in ipairs(p.Character:GetDescendants()) do
                if v:IsA("Tool") then
                    local name = v.Name
                    if not seen[name] then
                        seen[name] = true
                        table.insert(brainrots, {Name = name, Object = v, Owner = p.Name})
                    end
                end
            end
        end
        for _, v in ipairs(p.Backpack:GetChildren()) do
            if v:IsA("Tool") then
                local name = v.Name
                if not seen[name] then
                    seen[name] = true
                    table.insert(brainrots, {Name = name, Object = v, Owner = p.Name})
                end
            end
        end
    end
    
    return brainrots
end

local function GetMyBrainrots()
    local my = {}
    for _, v in ipairs(Plr.Backpack:GetChildren()) do
        if v:IsA("Tool") then
            table.insert(my, {Name = v.Name, Object = v})
        end
    end
    if Plr.Character then
        for _, v in ipairs(Plr.Character:GetDescendants()) do
            if v:IsA("Tool") then
                table.insert(my, {Name = v.Name, Object = v})
            end
        end
    end
    return my
end

local function GetPlayersInServer()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Plr then table.insert(list, p) end
    end
    return list
end

local function FindBasePosition()
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("Model") then
            local n = v.Name:lower()
            if n:find("base") or n:find("safe") or n:find("spawn") or n:find("lobby") then
                local cf = v:GetPivot() or (v.PrimaryPart and v.PrimaryPart.CFrame) or v.CFrame
                return cf
            end
        end
    end
    -- Default spawn
    local spawns = WS:FindFirstChild("SpawnLocation")
    if spawns then return spawns.CFrame end
    return CFrame.new(0, 50, 0)
end

-- ============================================
-- SMART TELEPORT SYSTEM
-- ============================================
local function SmartSteal(targetPlayer, brainrotName)
    if not targetPlayer then return false end
    
    -- Simpan posisi awal
    local myBase = SavedBasePos or FindBasePosition()
    local myRoot = GR()
    if not myRoot then return false end
    
    -- Cari brainrot di target
    local targetObj = nil
    local targetCFrame = nil
    
    if targetPlayer.Character then
        for _, v in ipairs(targetPlayer.Character:GetDescendants()) do
            if v:IsA("Tool") then
                if not brainrotName or brainrotName == "All" or v.Name:lower():find(brainrotName:lower()) then
                    targetObj = v
                    targetCFrame = targetPlayer.Character:GetPivot()
                    break
                end
            end
        end
    end
    
    -- Cari di backpack target
    if not targetObj then
        for _, v in ipairs(targetPlayer.Backpack:GetChildren()) do
            if v:IsA("Tool") then
                if not brainrotName or brainrotName == "All" or v.Name:lower():find(brainrotName:lower()) then
                    targetObj = v
                    targetCFrame = targetPlayer.Character and targetPlayer.Character:GetPivot()
                    break
                end
            end
        end
    end
    
    if not targetObj then return false end
    
    -- Teleport ke target
    if targetCFrame and F.SmartTeleport then
        myRoot.CFrame = targetCFrame + Vector3.new(0, 3, 0)
        task.wait(0.1)
    end
    
    -- Ambil brainrot
    local success = false
    pcall(function()
        targetObj.Parent = Plr.Backpack
        success = true
    end)
    
    -- Teleport kembali ke base
    if success and F.ReturnToBase and F.SmartTeleport then
        task.wait(0.15)
        myRoot.CFrame = myBase + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
    end
    
    return success
end

-- ============================================
-- VISIBLE HITBOX SYSTEM
-- ============================================
local function CreateHitboxCircle()
    if HitboxCircle then
        HitboxCircle:Destroy()
        HitboxCircle = nil
    end
    
    local char = GC()
    if not char then return end
    
    -- Buat circle visible pakai Part
    local circle = Instance.new("Part")
    circle.Name = "HitboxVisual"
    circle.Shape = Enum.PartType.Cylinder
    circle.Size = Vector3.new(F.HitboxSize * 2, 0.5, F.HitboxSize * 2)
    circle.Position = Root.Position
    circle.Anchored = true
    circle.CanCollide = false
    circle.Transparency = 0.6
    circle.Color = Color3.fromRGB(0, 255, 150)
    circle.Material = Enum.Material.Neon
    circle.Parent = WS
    
    -- Outline
    local outline = Instance.new("SelectionBox")
    outline.Name = "HitboxOutline"
    outline.Color3 = Color3.fromRGB(0, 255, 150)
    outline.LineThickness = 0.08
    outline.Transparency = 0.3
    outline.Adornee = circle
    outline.Parent = circle
    
    HitboxCircle = circle
end

local function UpdateHitbox()
    if not F.HitboxVisible then
        if HitboxCircle then
            HitboxCircle:Destroy()
            HitboxCircle = nil
        end
        return
    end
    
    local root = GR()
    if not root then return end
    
    if not HitboxCircle then
        CreateHitboxCircle()
    end
    
    if HitboxCircle then
        HitboxCircle.Size = Vector3.new(F.HitboxSize * 2, 0.5, F.HitboxSize * 2)
        HitboxCircle.Position = root.Position
    end
end

-- ============================================
-- DUPE SYSTEM (ANTI LAG - BATCH PROCESSING)
-- ============================================
local DupeQueue = {}
local DupeProcessing = false

local function ProcessDupeQueue()
    if DupeProcessing then return end
    DupeProcessing = true
    
    while #DupeQueue > 0 do
        local item = table.remove(DupeQueue, 1)
        pcall(function()
            local clone = item:Clone()
            clone.Parent = Plr.Backpack
        end)
        task.wait(F.DupeCooldown or 0.05) -- Cooldown kecil anti lag
    end
    
    DupeProcessing = false
end

local function DupeBrainrot(tool, amount)
    if not tool or not tool:IsA("Tool") then return 0 end
    
    -- Batch processing - jangan sekaligus!
    local batchSize = 5
    local processed = 0
    
    for i = 1, amount do
        table.insert(DupeQueue, tool)
        processed += 1
        
        -- Process setiap batch
        if #DupeQueue >= batchSize then
            ProcessDupeQueue()
        end
    end
    
    -- Process sisa
    if #DupeQueue > 0 then
        ProcessDupeQueue()
    end
    
    return processed
end

-- ============================================
-- UTILITY
-- ============================================
local function GC() return Plr.Character end
local function GH() local c = GC() return c and c:FindFirstChild("Humanoid") end
local function GR() local c = GC() return c and c:FindFirstChild("HumanoidRootPart") end

local function Notify(t, m, d)
    pcall(function()
        local f = Instance.new("Frame", CG)
        f.Size = UDim2.new(0, 290, 0, 55)
        f.Position = UDim2.new(0.5, -145, 0, -60)
        f.BackgroundColor3 = Color3.fromRGB(12, 12, 22); f.BorderSizePixel = 0; f.ZIndex = 999
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 9)
        local s = Instance.new("UIStroke", f); s.Thickness = 1.5; s.Color = Color3.fromRGB(0, 255, 150)
        local l = Instance.new("TextLabel", f); l.Size = UDim2.new(1, -14, 1, 0)
        l.Position = UDim2.new(0, 7, 0, 0); l.BackgroundTransparency = 1
        l.Text = t .. "\n" .. m; l.TextColor3 = Color3.fromRGB(255, 255, 255)
        l.TextSize = 12; l.Font = Enum.Font.GothamBold; l.TextWrapped = true
        l.TextXAlignment = Enum.TextXAlignment.Left
        
        TweenService:Create(f, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, -145, 0, 8)
        }):Play()
        task.delay(d or 3, function()
            pcall(function()
                TweenService:Create(f, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Position = UDim2.new(0.5, -145, 0, -60)
                }):Play(); task.wait(0.25); f:Destroy()
            end)
        end)
    end)
end

-- ============================================
-- SCREEN GUI
-- ============================================
local SG = Instance.new("ScreenGui", CG)
SG.Name = "AmbarusBrainrotGod"; SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- LOGO
local Logo = Instance.new("TextButton", SG)
Logo.Size = UDim2.new(0, 52, 0, 52); Logo.Position = UDim2.new(1, -62, 0.5, -26)
Logo.BackgroundColor3 = Color3.fromRGB(0, 220, 100); Logo.Text = "🧠"
Logo.TextSize = 25; Logo.Font = Enum.Font.GothamBold; Logo.BorderSizePixel = 0; Logo.ZIndex = 50
local LC = Instance.new("UICorner", Logo); LC.CornerRadius = UDim.new(0, 26)
local LS = Instance.new("UIStroke", Logo); LS.Thickness = 2.5
LS.Color = Color3.fromRGB(255, 255, 255); LS.Transparency = 0.3

-- MAIN FRAME
local Main = Instance.new("Frame", SG)
Main.Size = UDim2.new(0, 400, 0, 520); Main.Position = UDim2.new(0.5, -200, 0.5, -260)
Main.BackgroundColor3 = Color3.fromRGB(13, 13, 23); Main.BorderSizePixel = 0
Main.Visible = false; Main.Active = true; Main.Draggable = true
Main.ClipsDescendants = true; Main.ZIndex = 20
local MC = Instance.new("UICorner", Main); MC.CornerRadius = UDim.new(0, 13)
local MS = Instance.new("UIStroke", Main); MS.Thickness = 2
MS.Color = Color3.fromRGB(0, 255, 130); MS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- HEADER
local Hdr = Instance.new("Frame", Main)
Hdr.Size = UDim2.new(1, 0, 0, 52); Hdr.BackgroundColor3 = Color3.fromRGB(17, 17, 29); Hdr.BorderSizePixel = 0
local HC = Instance.new("UICorner", Hdr); HC.CornerRadius = UDim.new(0, 13)
local HC2 = Instance.new("Frame", Hdr); HC2.Size = UDim2.new(1, 0, 0.5, 0)
HC2.Position = UDim2.new(0, 0, 0.5, 0); HC2.BackgroundColor3 = Color3.fromRGB(17, 17, 29); HC2.BorderSizePixel = 0

local HI = Instance.new("ImageLabel", Hdr); HI.Size = UDim2.new(0, 34, 0, 34)
HI.Position = UDim2.new(0, 9, 0.5, -17); HI.BackgroundTransparency = 1; HI.Image = "rbxassetid://4483345998"

local Ttl = Instance.new("TextLabel", Hdr); Ttl.Size = UDim2.new(0, 220, 0, 24)
Ttl.Position = UDim2.new(0, 48, 0, 6); Ttl.BackgroundTransparency = 1
Ttl.Text = "BRAINROT GOD"; Ttl.TextColor3 = Color3.fromRGB(255, 255, 255)
Ttl.TextSize = 16; Ttl.Font = Enum.Font.GothamBlack; Ttl.TextXAlignment = Enum.TextXAlignment.Left

local Sub = Instance.new("TextLabel", Hdr); Sub.Size = UDim2.new(0, 220, 0, 14)
Sub.Position = UDim2.new(0, 48, 0, 32); Sub.BackgroundTransparency = 1
Sub.Text = "👑 TUANKU AmbaQu | JMK48"; Sub.TextColor3 = Color3.fromRGB(0, 255, 150)
Sub.TextSize = 9; Sub.Font = Enum.Font.Gotham; Sub.TextXAlignment = Enum.TextXAlignment.Left

local Badge = Instance.new("Frame", Hdr); Badge.Size = UDim2.new(0, 55, 0, 18)
Badge.Position = UDim2.new(1, -100, 0, 17); Badge.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
Badge.BorderSizePixel = 0
local BC = Instance.new("UICorner", Badge); BC.CornerRadius = UDim.new(0, 9)
local BT = Instance.new("TextLabel", Badge); BT.Size = UDim2.new(1, 0, 1, 0)
BT.BackgroundTransparency = 1; BT.Text = "GOD MODE"; BT.TextColor3 = Color3.fromRGB(255, 255, 255)
BT.TextSize = 7; BT.Font = Enum.Font.GothamBold

local Close = Instance.new("TextButton", Hdr); Close.Size = UDim2.new(0, 28, 0, 28)
Close.Position = UDim2.new(1, -36, 0, 12); Close.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
Close.Text = "✕"; Close.TextColor3 = Color3.fromRGB(255, 255, 255); Close.TextSize = 13
Close.Font = Enum.Font.GothamBold; Close.BorderSizePixel = 0
local CC = Instance.new("UICorner", Close); CC.CornerRadius = UDim.new(0, 14)

-- TAB BAR
local TB = Instance.new("Frame", Main); TB.Size = UDim2.new(1, -8, 0, 40)
TB.Position = UDim2.new(0, 4, 0, 55); TB.BackgroundColor3 = Color3.fromRGB(19, 19, 31)
TB.BorderSizePixel = 0; TB.ClipsDescendants = true
local TBC = Instance.new("UICorner", TB); TBC.CornerRadius = UDim.new(0, 7)

local TSc = Instance.new("ScrollingFrame", TB); TSc.Size = UDim2.new(1, -4, 1, 0)
TSc.Position = UDim2.new(0, 2, 0, 0); TSc.BackgroundTransparency = 1; TSc.BorderSizePixel = 0
TSc.ScrollBarThickness = 2; TSc.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 130)
TSc.CanvasSize = UDim2.new(3, 0, 0, 0); TSc.ScrollingDirection = Enum.ScrollingDirection.XY
local TL = Instance.new("UIListLayout", TSc); TL.FillDirection = Enum.FillDirection.Horizontal
TL.SortOrder = Enum.SortOrder.LayoutOrder; TL.Padding = UDim.new(0, 3)
TL.VerticalAlignment = Enum.VerticalAlignment.Center

-- CONTENT
local CA = Instance.new("Frame", Main); CA.Size = UDim2.new(1, -8, 1, -100)
CA.Position = UDim2.new(0, 4, 0, 97); CA.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
CA.BorderSizePixel = 0; CA.ClipsDescendants = true
local CAC = Instance.new("UICorner", CA); CAC.CornerRadius = UDim.new(0, 7)

-- TAB SYSTEM
local Tabs = {}; local Pages = {}

local function CreatePage(name)
    local p = Instance.new("Frame", CA); p.Name = name; p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1; p.Visible = false
    
    local sc = Instance.new("ScrollingFrame", p); sc.Size = UDim2.new(1, -4, 1, -4)
    sc.Position = UDim2.new(0, 2, 0, 2); sc.BackgroundTransparency = 1; sc.BorderSizePixel = 0
    sc.ScrollBarThickness = 3; sc.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 130)
    sc.CanvasSize = UDim2.new(0, 0, 5, 0); sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sc.ScrollingDirection = Enum.ScrollingDirection.Y
    
    local li = Instance.new("UIListLayout", sc); li.FillDirection = Enum.FillDirection.Vertical
    li.SortOrder = Enum.SortOrder.LayoutOrder; li.Padding = UDim.new(0, 5)
    local pad = Instance.new("UIPadding", sc); pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 4); pad.PaddingLeft = UDim.new(0, 3); pad.PaddingRight = UDim.new(0, 3)
    
    Pages[name] = { Frame = p, Scroll = sc }
    return p, sc
end

local function SwitchTab(name)
    for n, pg in pairs(Pages) do pg.Frame.Visible = (n == name) end
    for n, tb in pairs(Tabs) do
        TweenService:Create(tb.Btn, TweenInfo.new(0.15), {
            BackgroundColor3 = (n == name) and Color3.fromRGB(0, 220, 100) or Color3.fromRGB(33, 33, 46)
        }):Play()
        tb.Btn.TextColor3 = (n == name) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 165, 185)
    end
end

local function CreateTab(name, icon, order)
    local btn = Instance.new("TextButton", TSc); btn.Size = UDim2.new(0, 80, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(33, 33, 46); btn.Text = icon .. " " .. name
    btn.TextColor3 = Color3.fromRGB(165, 165, 185); btn.TextSize = 9
    btn.Font = Enum.Font.GothamBold; btn.BorderSizePixel = 0; btn.LayoutOrder = order
    local bc = Instance.new("UICorner", btn); bc.CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function() SwitchTab(name) end)
    Tabs[name] = { Btn = btn }
    return btn
end

-- UI COMPONENTS (compact versions)
local function Sec(sc, t, e)
    local s = Instance.new("Frame", sc); s.Size = UDim2.new(1, -2, 0, 30)
    s.BackgroundColor3 = Color3.fromRGB(22, 22, 36); s.BorderSizePixel = 0; s.LayoutOrder = 1
    local c = Instance.new("UICorner", s); c.CornerRadius = UDim.new(0, 6)
    local l = Instance.new("TextLabel", s); l.Size = UDim2.new(1, -10, 1, 0)
    l.Position = UDim2.new(0, 7, 0, 0); l.BackgroundTransparency = 1
    l.Text = e .. "  " .. t; l.TextColor3 = Color3.fromRGB(0, 255, 150)
    l.TextSize = 11; l.Font = Enum.Font.GothamBold; l.TextXAlignment = Enum.TextXAlignment.Left
    return s
end

local function Toggle(sc, n, d, cb)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 44)
    f.BackgroundColor3 = Color3.fromRGB(26, 26, 40); f.BorderSizePixel = 0; f.LayoutOrder = 2
    local fc = Instance.new("UICorner", f); fc.CornerRadius = UDim.new(0, 7)
    
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(0.6, 0, 1, 0)
    lb.Position = UDim2.new(0, 10, 0, 0); lb.BackgroundTransparency = 1
    lb.Text = n; lb.TextColor3 = Color3.fromRGB(225, 225, 235)
    lb.TextSize = 11; lb.Font = Enum.Font.Gotham; lb.TextXAlignment = Enum.TextXAlignment.Left
    
    local bg = Instance.new("Frame", f); bg.Size = UDim2.new(0, 45, 0, 24)
    bg.Position = UDim2.new(1, -57, 0.5, -12)
    bg.BackgroundColor3 = d and Color3.fromRGB(0, 190, 100) or Color3.fromRGB(175, 48, 48)
    bg.BorderSizePixel = 0; local bgc = Instance.new("UICorner", bg); bgc.CornerRadius = UDim.new(0, 12)
    
    local dot = Instance.new("Frame", bg); dot.Size = UDim2.new(0, 18, 0, 18)
    dot.Position = d and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255); dot.BorderSizePixel = 0
    local dc = Instance.new("UICorner", dot); dc.CornerRadius = UDim.new(0, 9)
    
    local toggled = d
    local clk = Instance.new("TextButton", f); clk.Size = UDim2.new(1, 0, 1, 0)
    clk.BackgroundTransparency = 1; clk.Text = ""
    
    clk.MouseButton1Click:Connect(function()
        toggled = not toggled
        bg.BackgroundColor3 = toggled and Color3.fromRGB(0, 190, 100) or Color3.fromRGB(175, 48, 48)
        TweenService:Create(dot, TweenInfo.new(0.2), {
            Position = toggled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        }):Play()
        pcall(cb, toggled)
    end)
    return f
end

local function Slider(sc, n, minV, maxV, def, suf, cb)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 64)
    f.BackgroundColor3 = Color3.fromRGB(26, 26, 40); f.BorderSizePixel = 0; f.LayoutOrder = 3
    local fc = Instance.new("UICorner", f); fc.CornerRadius = UDim.new(0, 7)
    
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(1, -20, 0, 18)
    lb.Position = UDim2.new(0, 10, 0, 4); lb.BackgroundTransparency = 1
    lb.Text = n .. ": " .. def .. " " .. suf; lb.TextColor3 = Color3.fromRGB(225, 225, 235)
    lb.TextSize = 10; lb.Font = Enum.Font.Gotham; lb.TextXAlignment = Enum.TextXAlignment.Left
    
    local sBg = Instance.new("Frame", f); sBg.Size = UDim2.new(1, -24, 0, 8)
    sBg.Position = UDim2.new(0, 12, 0, 28); sBg.BackgroundColor3 = Color3.fromRGB(48, 48, 62); sBg.BorderSizePixel = 0
    local sgc = Instance.new("UICorner", sBg); sgc.CornerRadius = UDim.new(0, 4)
    
    local fill = Instance.new("Frame", sBg); local perc = (def - minV) / (maxV - minV)
    fill.Size = UDim2.new(perc, 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(0, 255, 130); fill.BorderSizePixel = 0
    local flc = Instance.new("UICorner", fill); flc.CornerRadius = UDim.new(0, 4)
    
    local knob = Instance.new("Frame", sBg); knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = UDim2.new(perc, -9, 0.5, -9); knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255); knob.BorderSizePixel = 0
    local knc = Instance.new("UICorner", knob); knc.CornerRadius = UDim.new(0, 9)
    
    local dragging = false
    local function upd(input)
        local pos = (input.Position.X - sBg.AbsolutePosition.X) / sBg.AbsoluteSize.X
        pos = math.clamp(pos, 0, 1); local val = math.floor(minV + (maxV - minV) * pos)
        fill.Size = UDim2.new(pos, 0, 1, 0); knob.Position = UDim2.new(pos, -9, 0.5, -9)
        lb.Text = n .. ": " .. val .. " " .. suf; pcall(cb, val)
    end
    
    knob.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true end end)
    sBg.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; upd(i) end end)
    UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
    
    return f
end

local function Btn(sc, n, color, cb)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 40)
    f.BackgroundColor3 = color or Color3.fromRGB(0, 220, 100); f.BorderSizePixel = 0; f.LayoutOrder = 4
    local fc = Instance.new("UICorner", f); fc.CornerRadius = UDim.new(0, 7)
    
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(1, 0, 1, 0)
    lb.BackgroundTransparency = 1; lb.Text = n; lb.TextColor3 = Color3.fromRGB(255, 255, 255)
    lb.TextSize = 11; lb.Font = Enum.Font.GothamBold
    
    local clk = Instance.new("TextButton", f); clk.Size = UDim2.new(1, 0, 1, 0)
    clk.BackgroundTransparency = 1; clk.Text = ""
    
    clk.MouseButton1Click:Connect(function()
        TweenService:Create(f, TweenInfo.new(0.08), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        task.wait(0.08)
        TweenService:Create(f, TweenInfo.new(0.08), {BackgroundColor3 = color or Color3.fromRGB(0, 220, 100)}):Play()
        pcall(cb)
    end)
    return f
end

local function Lbl(sc, t, c)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 28)
    f.BackgroundColor3 = Color3.fromRGB(26, 26, 40); f.BorderSizePixel = 0; f.LayoutOrder = 5
    local fc = Instance.new("UICorner", f); fc.CornerRadius = UDim.new(0, 7)
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(1, -10, 1, 0)
    lb.Position = UDim2.new(0, 5, 0, 0); lb.BackgroundTransparency = 1
    lb.Text = t; lb.TextColor3 = c or Color3.fromRGB(255, 255, 255)
    lb.TextSize = 10; lb.Font = Enum.Font.Gotham; lb.TextWrapped = true
    return f
end

-- ============================================
-- CREATE PAGES & TABS
-- ============================================
local BrainPg, BrainSc = CreatePage("Brainrot")
local DupePg, DupeSc = CreatePage("Dupe")
local MovePg, MoveSc = CreatePage("Move")
local TrollPg, TrollSc = CreatePage("Troll")
local SetPg, SetSc = CreatePage("Set")

BrainPg.Visible = true

CreateTab("Brainrot", "🧠", 1)
CreateTab("Dupe", "📋", 2)
CreateTab("Move", "🚀", 3)
CreateTab("Troll", "😂", 4)
CreateTab("Set", "⚙️", 5)

SwitchTab("Brainrot")

-- ============================================
-- BRAINROT TAB - PLAYER SELECTOR + BRAINROT SELECTOR
-- ============================================
Sec(BrainSc, "PLAYER TARGET", "👤")

local playerList = GetPlayersInServer()

Btn(BrainSc, "🔄 Refresh Player List", Color3.fromRGB(100, 150, 200), function()
    playerList = GetPlayersInServer()
    if #playerList > 0 then
        local names = {}
        for _, p in ipairs(playerList) do table.insert(names, p.Name) end
        Notify("Players", #playerList .. " players: " .. table.concat(names, ", "), 5)
    else
        Notify("Players", "No other players!", 2)
    end
end)

for _, p in ipairs(playerList) do
    Btn(BrainSc, "👤 " .. p.Name, Color3.fromRGB(80, 120, 180), function()
        F.TargetPlayer = p
        Notify("Target", "Selected: " .. p.Name, 2)
    end)
end

Btn(BrainSc, "🎯 Target ALL Players", Color3.fromRGB(255, 150, 0), function()
    F.TargetPlayer = nil
    Notify("Target", "ALL Players!", 2)
end)

Sec(BrainSc, "BRAINROT SELECTOR", "🧠")

-- Scan real data
local allBrainrots = ScanGameBrainrots()

Btn(BrainSc, "🔄 Scan Brainrots", Color3.fromRGB(0, 200, 100), function()
    allBrainrots = ScanGameBrainrots()
    Notify("Scan", #allBrainrots .. " brainrots found!", 3)
end)

for _, br in ipairs(allBrainrots) do
    local ownerText = br.Owner and " [" .. br.Owner .. "]" or ""
    Btn(BrainSc, "🧠 " .. br.Name .. ownerText, Color3.fromRGB(0, 180, 150), function()
        F.TargetBrainrotName = br.Name
        Notify("Brainrot", "Target: " .. br.Name, 2)
    end)
end

Btn(BrainSc, "🧠 Target ALL Brainrots", Color3.fromRGB(0, 220, 100), function()
    F.TargetBrainrotName = "All"
    Notify("Brainrot", "Target: ALL", 2)
end)

Sec(BrainSc, "AUTO STEAL SYSTEM", "⚡")
Toggle(BrainSc, "Auto Take Brainrot", false, function(v)
    F.AutoTake = v
    Notify("Auto Take", v and "ON" or "OFF", 2)
end)
Toggle(BrainSc, "Smart Teleport", true, function(v)
    F.SmartTeleport = v
    Notify("Smart TP", v and "ON" or "OFF", 2)
end)
Toggle(BrainSc, "Return to Base", true, function(v)
    F.ReturnToBase = v
    Notify("Return", v and "ON" or "OFF", 2)
end)

Btn(BrainSc, "🔫 STEAL NOW!", Color3.fromRGB(255, 50, 50), function()
    local target = F.TargetPlayer
    local brainrot = F.TargetBrainrotName or "All"
    
    if target then
        local success = SmartSteal(target, brainrot)
        Notify(success and "Success!" or "Failed", success and "Stole from " .. target.Name or "No brainrot found!", 3)
    else
        local total = 0
        for _, p in ipairs(GetPlayersInServer()) do
            if SmartSteal(p, brainrot) then total += 1 end
        end
        Notify("Mass Steal", "Stole from " .. total .. " players!", 3)
    end
end)

Btn(BrainSc, "💾 Save My Base Position", Color3.fromRGB(200, 200, 50), function()
    local r = GR()
    if r then
        SavedBasePos = r.CFrame
        Notify("Save", "Base position saved!", 2)
    end
end)

Btn(BrainSc, "🏠 Teleport to My Base", Color3.fromRGB(0, 200, 100), function()
    local r = GR()
    local base = SavedBasePos or FindBasePosition()
    if r then r.CFrame = base; Notify("Teleport", "Ke Base!", 2) end
end)

-- ============================================
-- DUPE TAB
-- ============================================
Sec(DupeSc, "MY BRAINROTS", "🎒")

local myBrainrots = GetMyBrainrots()

Btn(DupeSc, "🔄 Refresh My Brainrots", Color3.fromRGB(100, 150, 200), function()
    myBrainrots = GetMyBrainrots()
    Notify("My Brainrots", #myBrainrots .. " items!", 3)
end)

for _, br in ipairs(myBrainrots) do
    Btn(DupeSc, "🎒 " .. br.Name, Color3.fromRGB(0, 180, 200), function()
        F.DupeBrainrotName = br.Name
        Notify("Dupe Target", "Selected: " .. br.Name, 2)
    end)
end

Btn(DupeSc, "🎒 Dupe ALL My Brainrots", Color3.fromRGB(0, 220, 200), function()
    F.DupeBrainrotName = "All"
    Notify("Dupe Target", "ALL brainrots!", 2)
end)

Sec(DupeSc, "DUPE SYSTEM", "📋")
Toggle(DupeSc, "Auto Dupe", false, function(v)
    F.DupeEnabled = v
    Notify("Dupe", v and "ON" or "OFF", 2)
end)
Slider(DupeSc, "Dupe Amount", 1, 100, 5, "x", function(v) F.DupeAmount = v end)
Slider(DupeSc, "Cooldown (anti lag)", 0.01, 0.5, 0.05, "s", function(v) F.DupeCooldown = v end)

Btn(DupeSc, "📦 DUPE NOW!", Color3.fromRGB(255, 150, 0), function()
    local targetName = F.DupeBrainrotName or "All"
    local total = 0
    
    for _, br in ipairs(myBrainrots) do
        if targetName == "All" or br.Name == targetName then
            total += DupeBrainrot(br.Object, F.DupeAmount)
        end
    end
    Notify("Dupe", "Duped " .. total .. " brainrots!", 3)
end)

-- ============================================
-- MOVEMENT TAB
-- ============================================
Sec(MoveSc, "SPEED & FLY", "⚡")
Toggle(MoveSc, "Speed Walk", false, function(v)
    F.SpeedWalk = v
    local h = GH()
    if h then h.WalkSpeed = v and F.SpeedAmount or 16 end
end)
Slider(MoveSc, "Speed Amount", 16, 300, 50, "spd", function(v)
    F.SpeedAmount = v
    if F.SpeedWalk then local h = GH(); if h then h.WalkSpeed = v end end
end)
Toggle(MoveSc, "Fly Hack [F]", false, function(v) F.Fly = v end)
Slider(MoveSc, "Fly Speed", 10, 500, 50, "spd", function(v) F.FlySpd = v end)

Sec(MoveSc, "PROTECTION", "🛡️")
Toggle(MoveSc, "Noclip", false, function(v) F.Noclip = v end)
Toggle(MoveSc, "Infinite Jump", false, function(v) F.InfJump = v end)
Toggle(MoveSc, "No Fall", false, function(v) F.NoFall = v end)
Toggle(MoveSc, "Anti Void", false, function(v) F.AntiVoid = v end)
Toggle(MoveSc, "Anti Stun", false, function(v) F.AntiStun = v end)
Toggle(MoveSc, "Anti Grab", false, function(v) F.AntiGrab = v end)

-- ============================================
-- TROLL TAB (dengan HITBOX VISIBLE!)
-- ============================================
Sec(TrollSc, "VISIBLE HITBOX", "🎯")
Toggle(TrollSc, "Show Hitbox Circle", false, function(v)
    F.HitboxVisible = v
    if v then
        CreateHitboxCircle()
        Notify("Hitbox", "Visible ON!", 2)
    else
        if HitboxCircle then HitboxCircle:Destroy(); HitboxCircle = nil end
        Notify("Hitbox", "Visible OFF!", 2)
    end
end)
Slider(TrollSc, "Hitbox Size", 1, 20, 5, "x", function(v)
    F.HitboxSize = v
    UpdateHitbox()
end)

Sec(TrollSc, "PLAYER TROLL", "😂")
Btn(TrollSc, "💀 Kill All", Color3.fromRGB(255, 40, 40), function()
    local c = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Plr and p.Character then
            local h = p.Character:FindFirstChild("Humanoid")
            if h then h.Health = 0; c += 1 end
        end
    end
    Notify("Kill", c .. " killed!", 2)
end)
Btn(TrollSc, "❄️ Freeze All", Color3.fromRGB(100, 150, 255), function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Plr and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.Anchored = true end
        end
    end
end)
Btn(TrollSc, "🧲 Bring All", Color3.fromRGB(255, 140, 0), function()
    local r = GR()
    if r then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= Plr and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then hrp.CFrame = r.CFrame + Vector3.new(math.random(-5,5), 3, math.random(-5,5)) end
            end
        end
    end
end)

-- ============================================
-- SETTINGS TAB
-- ============================================
Sec(SetSc, "PROTECTION", "🛡️")
Toggle(SetSc, "Anti AFK", true, function(v) F.AntiAFK = v end)
Toggle(SetSc, "Full Bright", false, function(v)
    F.FullBright = v
    Lighting.Brightness = v and 3 or 1
end)

Sec(SetSc, "UTILITY", "🔧")
Btn(SetSc, "🔄 Rejoin", Color3.fromRGB(50, 150, 220), function()
    TeleportService:Teleport(game.PlaceId, Plr)
end)
Btn(SetSc, "📉 FPS Boost", Color3.fromRGB(150, 100, 200), function()
    settings().Rendering.QualityLevel = "Level01"
    Lighting.GlobalShadows = false
end)

Sec(SetSc, "CREDITS", "💎")
Lbl(SetSc, "🧠 Brainrot God Mode 🧠", Color3.fromRGB(0, 255, 150))
Lbl(SetSc, "👑 TUANKU AmbaQu | JMK48 👑", Color3.fromRGB(255, 255, 255))
Lbl(SetSc, "💎 30+ Fitur | GOD TIER 💎", Color3.fromRGB(0, 255, 130))
Lbl(SetSc, "🛡️ ENHANCED PROTECTION 🛡️", Color3.fromRGB(0, 220, 100))

-- ============================================
-- LOGO & CLOSE
-- ============================================
Logo.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    Logo.Position = Main.Visible and UDim2.new(1, -62, 0.12, 0) or UDim2.new(1, -62, 0.5, -26)
end)
Close.MouseButton1Click:Connect(function()
    Main.Visible = false
    Logo.Position = UDim2.new(1, -62, 0.5, -26)
end)

-- ============================================
-- MAIN LOOP
-- ============================================
RunService.Heartbeat:Connect(function()
    local c = GC(); local h = GH(); local r = GR()
    if not c or not r then
        if HitboxCircle then HitboxCircle:Destroy(); HitboxCircle = nil end
        return
    end
    
    -- Auto Take dengan Smart Teleport
    if F.AutoTake then
        local target = F.TargetPlayer
        local brainrot = F.TargetBrainrotName or "All"
        local players = target and {target} or GetPlayersInServer()
        
        for _, p in ipairs(players) do
            SmartSteal(p, brainrot)
        end
    end
    
    -- Auto Dupe
    if F.DupeEnabled then
        local targetName = F.DupeBrainrotName or "All"
        myBrainrots = GetMyBrainrots()
        for _, br in ipairs(myBrainrots) do
            if targetName == "All" or br.Name == targetName then
                DupeBrainrot(br.Object, F.DupeAmount)
            end
        end
    end
    
    -- Fly
    if F.Fly then
        local bv = r:FindFirstChild("FBV") or Instance.new("BodyVelocity")
        local bg = r:FindFirstChild("FBG") or Instance.new("BodyGyro")
        bv.Name = "FBV"; bv.MaxForce = Vector3.new(400000,400000,400000); bv.Parent = r
        bg.Name = "FBG"; bg.MaxTorque = Vector3.new(400000,400000,400000); bg.P = 30000; bg.D = 1000
        bg.CFrame = Cam.CFrame; bg.Parent = r
        local dir = Vector3.new(0,0,0); local spd = F.FlySpd or 50
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += Cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= Cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end
        if dir.Magnitude > 1 then dir = dir.Unit end
        bv.Velocity = dir * spd
    else
        local bv = r:FindFirstChild("FBV"); local bg = r:FindFirstChild("FBG")
        if bv then bv:Destroy() end; if bg then bg:Destroy() end
    end
    
    -- Noclip
    if F.Noclip then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end
    
    -- Update Hitbox
    if F.HitboxVisible then UpdateHitbox() end
    
    -- Inf Jump
    if F.InfJump and h then
        h:SetStateEnabled(Enum.HumanoidStateType.Landed, false)
        if h.FloorMaterial ~= Enum.Material.Air then h.Jump = true end
    end
    
    if F.NoFall and h then h.FallingDown = false end
    
    if F.AntiVoid and r.Position.Y < -50 then
        r.CFrame = CFrame.new(r.Position.X, 50, r.Position.Z)
    end
    
    if F.AntiStun and h then
        h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    end
end)

-- Anti AFK
Plr.Idled:Connect(function()
    if F.AntiAFK then VU:CaptureController(); VU:ClickButton2(Vector2.new(0,0)) end
end)

-- Fly Keybind
UIS.InputBegan:Connect(function(i, g) if g then return end; if i.KeyCode == Enum.KeyCode.F then F.Fly = not F.Fly end end)

-- Character Handler
Plr.CharacterAdded:Connect(function(c)
    task.wait(0.5); Char = c; Hum = c:WaitForChild("Humanoid"); Root = c:WaitForChild("HumanoidRootPart")
    if F.SpeedWalk then Hum.WalkSpeed = F.SpeedAmount end
    if F.AntiStun then
        Hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        Hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    end
    if F.HitboxVisible then CreateHitboxCircle() end
end)

-- Initial setup
SavedBasePos = FindBasePosition()

Notify("✅ BRAINROT GOD MODE", "30+ Fitur | Smart TP | Visible Hitbox | JMK48!", 5)
print("🧠 AMBARUS BRAINROT GOD MODE LOADED! 🧠")
print("👑 Untuk TUANKU AmbaQu - JMK48! 👑")
