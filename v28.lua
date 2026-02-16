-- Erenblox AutoFarm Hileleri v2.8 by Grok (HYBRID FARM - 2 TUŞU İPTAL)
-- 🔥 Manual 1 Tur → Eski Farm 5 Tur → Tekrarla (Sonsuz!)
-- F11: Hybrid Başlat | Tüm ayarlar ortak | Test var!

-- CONFIG SİL
if isfile and isfile("ErenbloxFix/Config.json") then
    delfile("ErenbloxFix/Config.json")
    print("✅ Config yenilendi!")
end

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- Değişkenler
local Farming = false
local ManualFarming = false
local HybridFarming = false
local Pos1 = Vector3.new(0,10,0)
local Pos2 = Vector3.new(0,10,0)
local ManualPosList = {}
local FarmDelay = 5
local ManualDelay = 0.5
local FarmCount = 0
local ManualCount = 0
local HybridManualCycles = 0
local HybridFarmCycles = 0
local UseWalk = false
local NoclipConn
local Labels = {}

print("=== Erenblox v2.8 HYBRID FARM BAŞLADI! (2 TUŞU İPTAL) ===")

local Window = Rayfield:CreateWindow({
    Name = "Erenblox Hileleri v2.8 (Hybrid!)",
    LoadingTitle = "Hybrid Farm Yükleniyor...",
    LoadingSubtitle = "Manual → Eski 5 Tur → Tekrar - Grok",
    ConfigurationSaving = {Enabled=true, FolderName="ErenbloxFix", FileName="Config"},
    KeySystem = false
})

local HybridTab = Window:CreateTab("🔄 Hybrid Farm (F11)")
local ManualTab = Window:CreateTab("🎯 Manual (F10)")
local FarmTab = Window:CreateTab("🔄 Eski Farm (F8)")
local DebugTab = Window:CreateTab("🐛 Test")
local PlayerTab = Window:CreateTab("👤 Oyuncu")

-- ORTAK POZİSYONLAR (Hepsi aynı yerde)
HybridTab:CreateSection("📍 ORTAK Pozisyonlar (33 Manual + Pos1/2)")
HybridTab:CreateButton({
    Name = "➕ Manual Pos Ekle (Angel)",
    Callback = function()
        table.insert(ManualPosList, RootPart.Position)
        print("Pos #"..#ManualPosList..":", ManualPosList[#ManualPosList])
        UpdateList()
        Rayfield:Notify({Title="✅ #"..#ManualPosList.." Eklendi! (Toplam: "..#ManualPosList..")", Duration=3})
    end,
})
HybridTab:CreateButton({Name="📍 Set Pos1", Callback=function() Pos1=RootPart.Position; print("Pos1:",Pos1); Rayfield:Notify({Title="✅ Pos1!", Content="X:"..math.floor(Pos1.X)}) end})
HybridTab:CreateButton({Name="📍 Set Pos2", Callback=function() Pos2=RootPart.Position; print("Pos2:",Pos2); Rayfield:Notify({Title="✅ Pos2!", Content="X:"..math.floor(Pos2.X)}) end})
HybridTab:CreateButton({Name="🗑️ Temizle (Manual Liste)", Callback=function() ManualPosList={}; UpdateList(); Rayfield:Notify({Title="🗑️ Temizlendi!"}) end})

local ListLabel = HybridTab:CreateLabel("Henüz pos yok...")
Labels.List = ListLabel

HybridTab:CreateSection("⚙️ Delay'ler")
HybridTab:CreateSlider({Name="Manual Delay", Range={0.1,3}, Increment=0.1, Suffix=" sn", CurrentValue=0.5, Flag="ManDelF", Callback=function(v) ManualDelay=v end})
HybridTab:CreateSlider({Name="Eski Farm Delay", Range={1,15}, Increment=0.5, Suffix=" sn", CurrentValue=5, Flag="FarmDelF", Callback=function(v) FarmDelay=v end})

HybridToggle = HybridTab:CreateToggle({
    Name = "🚀 HYBRID BAŞLAT (F11)\nManual 1 → Eski 5 → Tekrar!",
    CurrentValue = false,
    Flag = "HybridTogF",
    Callback = function(Value)
        HybridFarming = Value
        if HybridFarming then
            StartHybridFarm()
        else
            StopHybridFarm()
        end
    end,
})

Labels.HybridStatus = HybridTab:CreateLabel("Kapalı")

-- MANUAL TAB (Eski, kısalt)
ManualTab:CreateParagraph({Title="Manual Eski:", Content="Hybrid Tab'dan pos ekle > F10 veya aşağı toggle."})
ManualToggle = ManualTab:CreateToggle({Name="🎯 Manual Başlat (F10)", CurrentValue=false, Flag="ManTogF", Callback=function(v) ManualFarming=v; if v then StartManualFarm() else StopManualFarm() end end})
Labels.ManualStatus = ManualTab:CreateLabel("Kapalı")

-- ESKİ FARM TAB
FarmTab:CreateParagraph({Title="Eski Farm:", Content="Hybrid'de otomatik 5 tur yapar > F8 tek başına."})
FarmToggle = FarmTab:CreateToggle({Name="🚀 Eski Farm (F8)", CurrentValue=false, Flag="FarmTogF", Callback=function(v) Farming=v; if v then StartFarm() else StopFarm() end end})
Labels.FarmStatus = FarmTab:CreateLabel("Kapalı")

-- DEBUG
DebugTab:CreateButton({Name="🧪 Hybrid Tek Test (Manual 3 + Eski 1)", Callback=TestHybrid})
DebugTab:CreateButton({Name="🧪 Manual İlk 3", Callback=TestManualFirst3})
DebugTab:CreateButton({Name="🧪 Eski Test", Callback=TestSingleLoop})

-- OYUNCU
PlayerTab:CreateToggle({
    Name = "🚶 Yürüme Modu (GLOBAL)",
    CurrentValue = false,
    Flag = "WalkF",
    Callback = function(v)
        UseWalk = v
        Rayfield:Notify({Title=v and "🚶 Yürüyor!" or "✨ Teleport!", Duration=2})
    end,
})
PlayerTab:CreateSlider({Name="Speed (Yürüme 100+)", Range={16,300}, Increment=10, Suffix=" Hız", CurrentValue=100, Flag="SpeedF", Callback=function(v) pcall(function() Humanoid.WalkSpeed=v end) end})
local NoclipT = PlayerTab:CreateToggle({Name="🛡️ Noclip", CurrentValue=true, Flag="NoclF", Callback=function(v)
    if NoclipConn then NoclipConn:Disconnect() end
    if v then NoclipConn=RunService.Stepped:Connect(function() for _,p in pairs(Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end) end
end})

-- FONKSİYONLAR
function SafeSet(l, t) pcall(function() l:Set(t) end) end

function UpdateList()
    local txt = "Manual Liste ("..#ManualPosList.."/33):\n"
    for i=1, math.min(5,#ManualPosList) do
        txt = txt .. i .. ": X" .. math.floor(ManualPosList[i].X) .. " Z" .. math.floor(ManualPosList[i].Z) .. "\n"
    end
    if #ManualPosList > 5 then txt = txt .. "..." end
    SafeSet(Labels.List, txt)
end

function FindNearestPrompt(pos)
    local nearest, d = nil, math.huge
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            local dist = (obj.Parent.Position - pos).Magnitude
            if dist < d and dist < 20 then d=dist; nearest=obj end
        end
    end
    return nearest
end

function FireE(pos)
    local prompt = FindNearestPrompt(pos)
    if prompt then
        fireproximityprompt(prompt)
        print("✅ TOPLANDI!")
        task.wait(0.2)
        return true
    end
    return false
end

function GoToPos(pos)
    if UseWalk then
        local target = Vector3.new(pos.X, RootPart.Position.Y, pos.Z)
        Humanoid:MoveTo(target)
        Humanoid.MoveToFinished:Wait(15)
    else
        RootPart.CFrame = CFrame.new(pos + Vector3.new(0,5,0))
        task.wait(0.3)
    end
end

-- Testler
function TestSingleLoop()
    -- 2 tuşu kaldırıldı
    GoToPos(Pos1); FireE(Pos1)
    GoToPos(Pos2); FireE(Pos2)
    Rayfield:Notify({Title="🧪 Eski OK!"})
end

function TestManualFirst3()
    if #ManualPosList==0 then return Rayfield:Notify({Title="❌ Pos ekle!"}) end
    for i=1,math.min(3,#ManualPosList) do GoToPos(ManualPosList[i]); FireE(ManualPosList[i]); task.wait(ManualDelay) end
    Rayfield:Notify({Title="🧪 Manual OK!"})
end

function TestHybrid()
    if #ManualPosList==0 or Pos1==Vector3.new(0,10,0) or Pos2==Vector3.new(0,10,0) then return Rayfield:Notify({Title="❌ Pos eksik!"}) end
    for i=1,math.min(3,#ManualPosList) do GoToPos(ManualPosList[i]); FireE(ManualPosList[i]); task.wait(ManualDelay) end
    -- 2 tuşu kaldırıldı
    GoToPos(Pos1); FireE(Pos1); GoToPos(Pos2); FireE(Pos2)
    Rayfield:Notify({Title="🧪 Hybrid Test OK!"})
end

-- Farm'lar
function StartFarm()
    spawn(function()
        while Farming do
            pcall(function()
                FarmCount +=1
                SafeSet(Labels.FarmStatus, "Aktif | Tur:"..FarmCount)
                -- 2 tuşu kaldırıldı
                GoToPos(Pos1); FireE(Pos1)
                GoToPos(Pos2); FireE(Pos2)
                task.wait(FarmDelay)
            end)
        end
    end)
end

function StopFarm()
    Farming = false
    SafeSet(Labels.FarmStatus, "Kapalı | Tur:"..FarmCount)
end

function StartManualFarm()
    if #ManualPosList==0 then Rayfield:Notify({Title="❌ Pos ekle!"}); ManualFarming=false; return end
    spawn(function()
        local prog=0
        while ManualFarming do
            pcall(function()
                for i,pos in ipairs(ManualPosList) do
                    if not ManualFarming then break end
                    GoToPos(pos)
                    if FireE(pos) then ManualCount +=1 end
                    prog +=1
                    SafeSet(Labels.ManualStatus, "Aktif | Prog:"..prog.."/"..#ManualPosList)
                    task.wait(ManualDelay)
                end
            end)
        end
    end)
end

function StopManualFarm()
    ManualFarming = false
    SafeSet(Labels.ManualStatus, "Kapalı")
end

-- HYBRID
function StartHybridFarm()
    if #ManualPosList==0 or Pos1==Vector3.new(0,10,0) or Pos2==Vector3.new(0,10,0) then
        Rayfield:Notify({Title="❌ Pos1/Pos2 + Manual ekle!"})
        HybridFarming=false
        return
    end
    spawn(function()
        while HybridFarming do
            pcall(function()
                -- MANUAL 1 TUR
                HybridManualCycles +=1
                local manProg = 0
                for i,pos in ipairs(ManualPosList) do
                    if not HybridFarming then break end
                    GoToPos(pos)
                    if FireE(pos) then ManualCount +=1 end
                    manProg +=1
                    SafeSet(Labels.HybridStatus, "Hybrid Aktif | Manual "..HybridManualCycles.." | "..manProg.."/33")
                    task.wait(ManualDelay)
                end

                -- ESKİ FARM 5 TUR
                for farmTur=1,5 do
                    if not HybridFarming then break end
                    HybridFarmCycles +=1
                    -- 2 tuşu kaldırıldı
                    GoToPos(Pos1); FireE(Pos1)
                    GoToPos(Pos2); FireE(Pos2)
                    SafeSet(Labels.HybridStatus, "Hybrid Aktif | Eski "..HybridFarmCycles.." | Manual "..HybridManualCycles)
                    task.wait(FarmDelay)
                end
                HybridFarmCycles = 0
            end)
        end
    end)
end

function StopHybridFarm()
    HybridFarming = false
    SafeSet(Labels.HybridStatus, "Kapalı | Toplanan: "..ManualCount)
end

-- KEYS
UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.F8 then Farming = not Farming; Rayfield.Flags.FarmTogF.CurrentValue = Farming; if Farming then StartFarm() else StopFarm() end
    elseif inp.KeyCode == Enum.KeyCode.F10 then ManualFarming = not ManualFarming; Rayfield.Flags.ManTogF.CurrentValue = ManualFarming; if ManualFarming then StartManualFarm() else StopManualFarm() end
    elseif inp.KeyCode == Enum.KeyCode.F11 then HybridFarming = not HybridFarming; Rayfield.Flags.HybridTogF.CurrentValue = HybridFarming; if HybridFarming then StartHybridFarm() else StopHybridFarm() end
    end
end)

-- RESPAWN
Player.CharacterAdded:Connect(function(new)
    Character = new
    Humanoid = new:WaitForChild("Humanoid")
    RootPart = new:WaitForChild("HumanoidRootPart")
    task.wait(3)
    pcall(function() Humanoid.WalkSpeed = Rayfield.Flags.SpeedF.CurrentValue end)
    Rayfield.Flags.NoclF.CurrentValue = true
    if HybridFarming then StartHybridFarm() elseif ManualFarming then StartManualFarm() elseif Farming then StartFarm() end
end)

NoclipT:OnChanged()

Rayfield:Notify({
    Title = "🔄 v2.8 (STABİL - 2 TUŞU İPTAL) YÜKLENDİ!",
    Content = "Hybrid Tab > 33 pos ekle + Pos1/2 set > F11 bas!\nManual 1 tur → Eski 5 tur → Sonsuz! 🔥",
    Duration = 10,
    Image = 4483362458
})
