--[[
    Wild Horses Island - Script v4 (Teleport + Fly + Funções Específicas)
    - Interface melhorada com abas (Teleport / Fly / Funções)
    - Fly GUI completo e funcional (speed customizável)
    - Coleta Automática de Itens
    - Rastreador de Cavalos por ID/Nome
    - Status de cavalos em tempo real
    - Drag & drop com suporte mobile
    - Notificações visuais
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Personagem seguro ao respawn
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
LocalPlayer.CharacterAdded:Connect(function(c)
    Character = c
end)

-- ===== SISTEMA DE NOTIFICAÇÃO =====
local NotificationQueue = {}
local function notify(text, duration, color)
    duration = duration or 3
    color = color or Color3.fromRGB(100, 200, 255)
    
    local notif = Instance.new("TextLabel")
    notif.Name = "Notification"
    notif.Text = text
    notif.Font = Enum.Font.GothamBold
    notif.TextSize = 16
    notif.TextColor3 = Color3.fromRGB(255, 255, 255)
    notif.BackgroundColor3 = color
    notif.BorderSizePixel = 0
    notif.Size = UDim2.new(0.3, 0, 0, 50)
    notif.Position = UDim2.new(0.35, 0, 0, 10 + (#NotificationQueue * 60))
    notif.Parent = MainGUI
    
    Instance.new("UICorner", notif).CornerRadius = UDim.new(0, 10)
    local stroke = Instance.new("UIStroke", notif)
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1
    
    table.insert(NotificationQueue, notif)
    
    task.delay(duration, function()
        notif:Destroy()
        table.remove(NotificationQueue, table.find(NotificationQueue, notif) or 0)
    end)
end

-- ===== GUI PRINCIPAL =====
local MainGUI = Instance.new("ScreenGui")
MainGUI.Name = "WildHorsesGUI"
MainGUI.ResetOnSpawn = false
MainGUI.IgnoreGuiInset = true
MainGUI.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Janela Principal
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = Vector2.new(0.5, 0)
MainFrame.Position = UDim2.new(0.5, 0, 0.08, 0)
MainFrame.Size = UDim2.new(0.4, 0, 0, 500)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = MainGUI

local MainCorner = Instance.new("UICorner", MainFrame)
MainCorner.CornerRadius = UDim.new(0, 15)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(100, 180, 255)
MainStroke.Thickness = 2.5
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Header com Título
local HeaderFrame = Instance.new("Frame")
HeaderFrame.Size = UDim2.new(1, 0, 0, 50)
HeaderFrame.BackgroundColor3 = Color3.fromRGB(30, 50, 80)
HeaderFrame.BorderSizePixel = 0
HeaderFrame.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner", HeaderFrame)
HeaderCorner.CornerRadius = UDim.new(0, 15)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.Text = "🐎 Wild Horses Island"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 22
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.BackgroundTransparency = 1
Title.Parent = HeaderFrame

-- Botão Minimizar
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 35, 0, 35)
MinimizeBtn.Position = UDim2.new(1, -40, 0, 7.5)
MinimizeBtn.Text = "−"
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 20
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(150, 80, 80)
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.Parent = HeaderFrame

Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(0, 8)

-- Botão Minimizado (Flutuante)
local FloatingButton = Instance.new("TextButton")
FloatingButton.Name = "FloatingButton"
FloatingButton.Size = UDim2.new(0, 140, 0, 50)
FloatingButton.Position = UDim2.new(0, 20, 1, -70)
FloatingButton.Text = "🐎 Abrir Menu"
FloatingButton.Font = Enum.Font.GothamBold
FloatingButton.TextSize = 16
FloatingButton.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingButton.BackgroundColor3 = Color3.fromRGB(50, 120, 220)
FloatingButton.BorderSizePixel = 0
FloatingButton.Visible = false
FloatingButton.Parent = MainGUI

Instance.new("UICorner", FloatingButton).CornerRadius = UDim.new(0, 12)

-- ===== ABAS =====
local TabsFrame = Instance.new("Frame")
TabsFrame.Size = UDim2.new(1, 0, 0, 40)
TabsFrame.Position = UDim2.new(0, 0, 0, 50)
TabsFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
TabsFrame.BorderSizePixel = 0
TabsFrame.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout", TabsFrame)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 5)
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local function makeTab(name, icon)
    local tab = Instance.new("TextButton")
    tab.Name = name .. "Tab"
    tab.Size = UDim2.new(0.3, -5, 1, -10)
    tab.Position = UDim2.new(0, 5, 0, 5)
    tab.Text = icon .. " " .. name
    tab.Font = Enum.Font.GothamBold
    tab.TextSize = 14
    tab.TextColor3 = Color3.fromRGB(180, 180, 180)
    tab.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    tab.BorderSizePixel = 0
    tab.Parent = TabsFrame
    Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 8)
    return tab
end

local TeleportTab = makeTab("Teleport", "📍")
local FlyTab = makeTab("Fly", "✈️")
local FuncsTab = makeTab("Funcs", "⚙️")

-- ===== CONTEÚDO DAS ABAS =====
local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, -20, 0, 400)
ContentFrame.Position = UDim2.new(0, 10, 0, 95)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- ===== ABA TELEPORT =====
local TeleportPage = Instance.new("Frame")
TeleportPage.Name = "TeleportPage"
TeleportPage.Size = UDim2.new(1, 0, 1, 0)
TeleportPage.BackgroundTransparency = 1
TeleportPage.Visible = true
TeleportPage.Parent = ContentFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 35)
StatusLabel.Position = UDim2.new(0, 0, 0, 10)
StatusLabel.Text = "Cavalos: 0 de 0"
StatusLabel.Font = Enum.Font.GothamBold
StatusLabel.TextSize = 16
StatusLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
StatusLabel.BackgroundColor3 = Color3.fromRGB(30, 50, 80)
StatusLabel.BorderSizePixel = 0
StatusLabel.Parent = TeleportPage
Instance.new("UICorner", StatusLabel).CornerRadius = UDim.new(0, 8)

local HorseInfoLabel = Instance.new("TextLabel")
HorseInfoLabel.Size = UDim2.new(1, 0, 0, 40)
HorseInfoLabel.Position = UDim2.new(0, 0, 0, 50)
HorseInfoLabel.Text = "📌 Selecione um cavalo"
HorseInfoLabel.Font = Enum.Font.Gotham
HorseInfoLabel.TextSize = 13
HorseInfoLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
HorseInfoLabel.TextWrapped = true
HorseInfoLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
HorseInfoLabel.BorderSizePixel = 0
HorseInfoLabel.Parent = TeleportPage
Instance.new("UICorner", HorseInfoLabel).CornerRadius = UDim.new(0, 8)

local TeleportButtonsHolder = Instance.new("Frame")
TeleportButtonsHolder.Size = UDim2.new(1, 0, 0, 110)
TeleportButtonsHolder.Position = UDim2.new(0, 0, 0, 100)
TeleportButtonsHolder.BackgroundTransparency = 1
TeleportButtonsHolder.Parent = TeleportPage

local TeleportLayout = Instance.new("UIGridLayout", TeleportButtonsHolder)
TeleportLayout.CellSize = UDim2.new(0.48, 0, 0, 50)
TeleportLayout.CellPadding = UDim2.new(0, 8, 0, 8)
TeleportLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local function makeTeleportButton(txt, rgb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 1, 0)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.BackgroundColor3 = rgb
    b.BorderSizePixel = 0
    b.Parent = TeleportButtonsHolder
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    return b
end

local RefreshBtn = makeTeleportButton("🔄 Atualizar", Color3.fromRGB(100, 160, 230))
local PrevBtn = makeTeleportButton("⬅️ Anterior", Color3.fromRGB(80, 140, 200))
local NextBtn = makeTeleportButton("➡️ Próximo", Color3.fromRGB(80, 140, 200))
local TeleportBtn = makeTeleportButton("⚡ Teleportar", Color3.fromRGB(60, 180, 100))

-- ===== ABA FLY =====
local FlyPage = Instance.new("Frame")
FlyPage.Name = "FlyPage"
FlyPage.Size = UDim2.new(1, 0, 1, 0)
FlyPage.BackgroundTransparency = 1
FlyPage.Visible = false
FlyPage.Parent = ContentFrame

local FlyStatusLabel = Instance.new("TextLabel")
FlyStatusLabel.Size = UDim2.new(1, 0, 0, 35)
FlyStatusLabel.Position = UDim2.new(0, 0, 0, 10)
FlyStatusLabel.Text = "✈️ Status: Desativado"
FlyStatusLabel.Font = Enum.Font.GothamBold
FlyStatusLabel.TextSize = 16
FlyStatusLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
FlyStatusLabel.BackgroundColor3 = Color3.fromRGB(30, 50, 80)
FlyStatusLabel.BorderSizePixel = 0
FlyStatusLabel.Parent = FlyPage
Instance.new("UICorner", FlyStatusLabel).CornerRadius = UDim.new(0, 8)

local SpeedContainer = Instance.new("Frame")
SpeedContainer.Size = UDim2.new(1, 0, 0, 50)
SpeedContainer.Position = UDim2.new(0, 0, 0, 55)
SpeedContainer.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
SpeedContainer.BorderSizePixel = 0
SpeedContainer.Parent = FlyPage
Instance.new("UICorner", SpeedContainer).CornerRadius = UDim.new(0, 8)

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(0, 100, 1, 0)
SpeedLabel.Position = UDim2.new(0, 10, 0, 0)
SpeedLabel.Text = "Velocidade:"
SpeedLabel.Font = Enum.Font.GothamBold
SpeedLabel.TextSize = 14
SpeedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Parent = SpeedContainer

local SpeedTextBox = Instance.new("TextBox")
SpeedTextBox.Size = UDim2.new(0, 60, 0, 30)
SpeedTextBox.Position = UDim2.new(0, 120, 0.5, -15)
SpeedTextBox.Text = "50"
SpeedTextBox.Font = Enum.Font.Gotham
SpeedTextBox.TextSize = 14
SpeedTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedTextBox.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
SpeedTextBox.BorderSizePixel = 0
SpeedTextBox.Parent = SpeedContainer
Instance.new("UICorner", SpeedTextBox).CornerRadius = UDim.new(0, 6)

local FlyButtonsHolder = Instance.new("Frame")
FlyButtonsHolder.Size = UDim2.new(1, 0, 0, 150)
FlyButtonsHolder.Position = UDim2.new(0, 0, 0, 115)
FlyButtonsHolder.BackgroundTransparency = 1
FlyButtonsHolder.Parent = FlyPage

local FlyLayout = Instance.new("UIListLayout", FlyButtonsHolder)
FlyLayout.FillDirection = Enum.FillDirection.Vertical
FlyLayout.Padding = UDim.new(0, 10)
FlyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local function makeFlyButton(txt, rgb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 45)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.BackgroundColor3 = rgb
    b.BorderSizePixel = 0
    b.Parent = FlyButtonsHolder
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    return b
end

local FlyStartBtn = makeFlyButton("▶️ Iniciar Voo", Color3.fromRGB(80, 180, 100))
local FlyStopBtn = makeFlyButton("⏹️ Parar Voo", Color3.fromRGB(200, 80, 80))

-- ===== ABA FUNÇÕES =====
local FuncsPage = Instance.new("Frame")
FuncsPage.Name = "FuncsPage"
FuncsPage.Size = UDim2.new(1, 0, 1, 0)
FuncsPage.BackgroundTransparency = 1
FuncsPage.Visible = false
FuncsPage.Parent = ContentFrame

-- Rastreador
local TrackerContainer = Instance.new("Frame")
TrackerContainer.Size = UDim2.new(1, 0, 0, 90)
TrackerContainer.Position = UDim2.new(0, 0, 0, 10)
TrackerContainer.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
TrackerContainer.BorderSizePixel = 0
TrackerContainer.Parent = FuncsPage
Instance.new("UICorner", TrackerContainer).CornerRadius = UDim.new(0, 8)

local TrackerLabel = Instance.new("TextLabel")
TrackerLabel.Size = UDim2.new(1, -10, 0, 25)
TrackerLabel.Position = UDim2.new(0, 5, 0, 5)
TrackerLabel.Text = "🔍 Rastreador de Cavalos"
TrackerLabel.Font = Enum.Font.GothamBold
TrackerLabel.TextSize = 13
TrackerLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
TrackerLabel.BackgroundTransparency = 1
TrackerLabel.Parent = TrackerContainer

local TrackerInput = Instance.new("TextBox")
TrackerInput.Size = UDim2.new(0.7, -5, 0, 25)
TrackerInput.Position = UDim2.new(0, 5, 0, 35)
TrackerInput.PlaceholderText = "ID ou Nome"
TrackerInput.Font = Enum.Font.Gotham
TrackerInput.TextSize = 12
TrackerInput.TextColor3 = Color3.fromRGB(255, 255, 255)
TrackerInput.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
TrackerInput.BorderSizePixel = 0
TrackerInput.Parent = TrackerContainer
Instance.new("UICorner", TrackerInput).CornerRadius = UDim.new(0, 6)

local TrackerBtn = Instance.new("TextButton")
TrackerBtn.Size = UDim2.new(0.25, -5, 0, 25)
TrackerBtn.Position = UDim2.new(0.75, 0, 0, 35)
TrackerBtn.Text = "🔎 Buscar"
TrackerBtn.Font = Enum.Font.GothamBold
TrackerBtn.TextSize = 12
TrackerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TrackerBtn.BackgroundColor3 = Color3.fromRGB(100, 160, 230)
TrackerBtn.BorderSizePixel = 0
TrackerBtn.Parent = TrackerContainer
Instance.new("UICorner", TrackerBtn).CornerRadius = UDim.new(0, 6)

-- Coleta de Itens
local CollectorContainer = Instance.new("Frame")
CollectorContainer.Size = UDim2.new(1, 0, 0, 90)
CollectorContainer.Position = UDim2.new(0, 0, 0, 110)
CollectorContainer.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
CollectorContainer.BorderSizePixel = 0
CollectorContainer.Parent = FuncsPage
Instance.new("UICorner", CollectorContainer).CornerRadius = UDim.new(0, 8)

local CollectorLabel = Instance.new("TextLabel")
CollectorLabel.Size = UDim2.new(1, -10, 0, 25)
CollectorLabel.Position = UDim2.new(0, 5, 0, 5)
CollectorLabel.Text = "💰 Coleta Automática de Itens"
CollectorLabel.Font = Enum.Font.GothamBold
CollectorLabel.TextSize = 13
CollectorLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
CollectorLabel.BackgroundTransparency = 1
CollectorLabel.Parent = CollectorContainer

local RangeLabel = Instance.new("TextLabel")
RangeLabel.Size = UDim2.new(0.5, -5, 0, 20)
RangeLabel.Position = UDim2.new(0, 5, 0, 35)
RangeLabel.Text = "Alcance (studs):"
RangeLabel.Font = Enum.Font.Gotham
RangeLabel.TextSize = 11
RangeLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
RangeLabel.BackgroundTransparency = 1
RangeLabel.Parent = CollectorContainer

local RangeInput = Instance.new("TextBox")
RangeInput.Size = UDim2.new(0.3, -5, 0, 20)
RangeInput.Position = UDim2.new(0.55, 0, 0, 35)
RangeInput.Text = "50"
RangeInput.Font = Enum.Font.Gotham
RangeInput.TextSize = 11
RangeInput.TextColor3 = Color3.fromRGB(255, 255, 255)
RangeInput.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
RangeInput.BorderSizePixel = 0
RangeInput.Parent = CollectorContainer
Instance.new("UICorner", RangeInput).CornerRadius = UDim.new(0, 5)

local CollectorStartBtn = Instance.new("TextButton")
CollectorStartBtn.Size = UDim2.new(0.45, -5, 0, 25)
CollectorStartBtn.Position = UDim2.new(0, 5, 0, 60)
CollectorStartBtn.Text = "▶️ Iniciar Coleta"
CollectorStartBtn.Font = Enum.Font.GothamBold
CollectorStartBtn.TextSize = 12
CollectorStartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CollectorStartBtn.BackgroundColor3 = Color3.fromRGB(80, 180, 100)
CollectorStartBtn.BorderSizePixel = 0
CollectorStartBtn.Parent = CollectorContainer
Instance.new("UICorner", CollectorStartBtn).CornerRadius = UDim.new(0, 6)

local CollectorStopBtn = Instance.new("TextButton")
CollectorStopBtn.Size = UDim2.new(0.45, -5, 0, 25)
CollectorStopBtn.Position = UDim2.new(0.55, 0, 0, 60)
CollectorStopBtn.Text = "⏹️ Parar Coleta"
CollectorStopBtn.Font = Enum.Font.GothamBold
CollectorStopBtn.TextSize = 12
CollectorStopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CollectorStopBtn.BackgroundColor3 = Color3.fromRGB(200, 80, 80)
CollectorStopBtn.BorderSizePixel = 0
CollectorStopBtn.Parent = CollectorContainer
Instance.new("UICorner", CollectorStopBtn).CornerRadius = UDim.new(0, 6)

-- ===== ESTADO =====
local validModels = {}
local currentModelIndex = 1
local FlyEnabled = false
local FlyConnection = nil
local FlySpeed = 50
local CollectorEnabled = false
local CollectorConnection = nil
local CollectorRange = 50

-- Variáveis para Fly
local Camera = workspace.CurrentCamera
local RootPart = Character:FindFirstChild("HumanoidRootPart")

-- ===== FUNÇÕES DO TELEPORT =====
local function removeHighlights()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Highlight") and obj.Name == "TeleportHighlight" then
            obj:Destroy()
        end
    end
end

local function getSearchRoot()
    return workspace:FindFirstChild("Islands") or workspace
end

local function findValidModels()
    local root = getSearchRoot()
    if not root then return {} end
    
    removeHighlights()
    local found = {}
    
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("Model")
            and d:FindFirstChildOfClass("Humanoid")
            and d:FindFirstChild("HumanoidRootPart")
            and d.Name:match("^%b{}$") then
            
            local highlight = Instance.new("Highlight")
            highlight.Name = "TeleportHighlight"
            highlight.FillColor = Color3.fromRGB(0, 170, 255)
            highlight.OutlineColor = Color3.fromRGB(0, 85, 170)
            highlight.FillTransparency = 0.5
            highlight.OutlineTransparency = 0
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Adornee = d
            highlight.Parent = d
            
            table.insert(found, {
                Model = d,
                RootPart = d:FindFirstChild("HumanoidRootPart")
            })
        end
    end
    
    table.sort(found, function(a, b)
        return a.Model.Name < b.Model.Name
    end)
    
    return found
end

local function updateTeleportUI()
    local total = #validModels
    if total == 0 then
        StatusLabel.Text = "Cavalos: 0 de 0"
        HorseInfoLabel.Text = "❌ Nenhum cavalo encontrado"
        return
    end
    
    StatusLabel.Text = string.format("Cavalos: %d de %d", currentModelIndex, total)
    local target = validModels[currentModelIndex]
    if target then
        local pos = target.RootPart.Position
        HorseInfoLabel.Text = string.format("📌 Cavalo %d\n📍 Posição: (%.1f, %.1f, %.1f)", 
            currentModelIndex, pos.X, pos.Y, pos.Z)
    end
end

local function teleportToCurrentModel()
    if #validModels == 0 then
        notify("Nenhum cavalo disponível!", 2, Color3.fromRGB(200, 80, 80))
        return
    end
    
    local target = validModels[currentModelIndex]
    if not (target and target.RootPart and Character) then return end
    
    Character:PivotTo(CFrame.new(target.RootPart.Position + Vector3.new(0, 3, 0)))
    notify("✅ Teleportado com sucesso!", 2, Color3.fromRGB(80, 200, 100))
    
    TeleportBtn.Text = "✅ Teleportado!"
    task.delay(0.7, function()
        TeleportBtn.Text = "⚡ Teleportar"
    end)
end

local function goToNextModel()
    if #validModels == 0 then return end
    currentModelIndex += 1
    if currentModelIndex > #validModels then currentModelIndex = 1 end
    updateTeleportUI()
end

local function goToPrevModel()
    if #validModels == 0 then return end
    currentModelIndex -= 1
    if currentModelIndex < 1 then currentModelIndex = #validModels end
    updateTeleportUI()
end

local function refreshHorseList()
    validModels = findValidModels()
    currentModelIndex = (#validModels > 0) and 1 or 0
    updateTeleportUI()
    notify("🔄 Lista atualizada!", 1.5, Color3.fromRGB(100, 180, 230))
    
    RefreshBtn.Text = "✔️ Atualizado"
    task.delay(0.6, function() RefreshBtn.Text = "🔄 Atualizar" end)
end

-- ===== FUNÇÕES DO FLY =====
local function startFly()
    if FlyEnabled then return end
    FlyEnabled = true
    
    local humanoid = Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    FlySpeed = tonumber(SpeedTextBox.Text) or 50
    RootPart = Character:FindFirstChild("HumanoidRootPart")
    
    if RootPart:FindFirstChild("FlyVelocity") then
        RootPart:FindFirstChild("FlyVelocity"):Destroy()
    end
    
    local BodyVelocity = Instance.new("BodyVelocity")
    BodyVelocity.Name = "FlyVelocity"
    BodyVelocity.Velocity = Vector3.new(0, 0, 0)
    BodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    BodyVelocity.Parent = RootPart
    
    FlyConnection = RunService.RenderStepped:Connect(function()
        if not FlyEnabled or not RootPart or not BodyVelocity then return end
        
        local moveDirection = Vector3.new(0, 0, 0)
        
        if UIS:IsKeyDown(Enum.KeyCode.W) then
            moveDirection = moveDirection + (Camera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
        end
        if UIS:IsKeyDown(Enum.KeyCode.S) then
            moveDirection = moveDirection - (Camera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
        end
        if UIS:IsKeyDown(Enum.KeyCode.A) then
            moveDirection = moveDirection - Camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.D) then
            moveDirection = moveDirection + Camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            moveDirection = moveDirection + Vector3.new(0, 1, 0)
        end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            moveDirection = moveDirection - Vector3.new(0, 1, 0)
        end
        
        if moveDirection.Magnitude > 0 then
            BodyVelocity.Velocity = moveDirection.Unit * FlySpeed
        else
            BodyVelocity.Velocity = Vector3.new(0, 0, 0)
        end
    end)
    
    FlyStatusLabel.Text = "✈️ Status: Voando"
    FlyStatusLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
    notify("✈️ Voo iniciado! Use WASD, ESPAÇO/CTRL para subir/descer", 3, Color3.fromRGB(100, 180, 230))
end

local function stopFly()
    if not FlyEnabled then return end
    FlyEnabled = false
    
    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end
    
    if RootPart and RootPart:FindFirstChild("FlyVelocity") then
        RootPart:FindFirstChild("FlyVelocity"):Destroy()
    end
    
    FlyStatusLabel.Text = "✈️ Status: Desativado"
    FlyStatusLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    notify("⏹️ Voo interrompido!", 1.5, Color3.fromRGB(200, 100, 100))
end

-- ===== FUNÇÕES DO RASTREADOR =====
local function findHorseBySearch(searchTerm)
    if not searchTerm or searchTerm == "" then
        notify("Digite um ID ou nome!", 2, Color3.fromRGB(200, 80, 80))
        return nil
    end
    
    local root = getSearchRoot()
    if not root then return nil end
    
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("Model") and d:FindFirstChild("HumanoidRootPart") then
            -- Busca por nome exato
            if d.Name:lower():find(searchTerm:lower(), 1, true) then
                return d
            end
            -- Busca por ID parcial
            if d.Name:match(searchTerm) then
                return d
            end
        end
    end
    
    return nil
end

local function trackerSearch()
    local searchTerm = TrackerInput.Text:gsub("%s+", "")
    if searchTerm == "" then
        notify("Digite um ID ou nome para buscar!", 2, Color3.fromRGB(200, 80, 80))
        return
    end
    
    local foundHorse = findHorseBySearch(searchTerm)
    if foundHorse and foundHorse:FindFirstChild("HumanoidRootPart") then
        local rootPart = foundHorse:FindFirstChild("HumanoidRootPart")
        Character:PivotTo(CFrame.new(rootPart.Position + Vector3.new(0, 3, 0)))
        notify("✅ Cavalo encontrado e teleportado!", 2, Color3.fromRGB(80, 200, 100))
        
        -- Destaque
        local highlight = Instance.new("Highlight")
        highlight.FillColor = Color3.fromRGB(255, 200, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 150, 0)
        highlight.FillTransparency = 0.3
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Adornee = foundHorse
        highlight.Parent = foundHorse
        task.delay(5, function() highlight:Destroy() end)
    else
        notify("❌ Cavalo não encontrado!", 2, Color3.fromRGB(200, 80, 80))
    end
end

-- ===== FUNÇÕES DE COLETA =====
local function startCollector()
    if CollectorEnabled then return end
    CollectorEnabled = true
    CollectorRange = tonumber(RangeInput.Text) or 50
    
    notify("💰 Coleta iniciada! Alcance: " .. CollectorRange .. " studs", 2, Color3.fromRGB(100, 200, 100))
    
    CollectorConnection = RunService.Heartbeat:Connect(function()
        if not CollectorEnabled or not Character or not RootPart then return end
        
        local items = workspace:FindPartBySummaryPrimary() 
        local descendants = workspace:GetDescendants()
        
        for _, item in ipairs(descendants) do
            if item:IsA("BasePart") and item.Parent and not item.Parent:FindFirstChildOfClass("Humanoid") then
                -- Verifica se é um item (não é parte de um modelo de jogador/cavalo)
                if item.Name:lower():find("item") or item.Name:lower():find("drop") or 
                   item.Name:lower():find("collect") or item.ClassName == "Part" then
                    
                    local distance = (item.Position - RootPart.Position).Magnitude
                    if distance <= CollectorRange then
                        -- Move o item para o jogador
                        item.CFrame = RootPart.CFrame + RootPart.CFrame.LookVector * 5
                    end
                end
            end
        end
    end)
    
    CollectorStartBtn.BackgroundColor3 = Color3.fromRGB(100, 220, 100)
end

local function stopCollector()
    if not CollectorEnabled then return end
    CollectorEnabled = false
    
    if CollectorConnection then
        CollectorConnection:Disconnect()
        CollectorConnection = nil
    end
    
    CollectorStartBtn.BackgroundColor3 = Color3.fromRGB(80, 180, 100)
    notify("⏹️ Coleta interrompida!", 1.5, Color3.fromRGB(200, 100, 100))
end

-- ===== SISTEMA DE ABAS =====
local function switchTab(tabName)
    TeleportPage.Visible = (tabName == "Teleport")
    FlyPage.Visible = (tabName == "Fly")
    FuncsPage.Visible = (tabName == "Funcs")
    
    TeleportTab.BackgroundColor3 = (tabName == "Teleport") and Color3.fromRGB(80, 140, 200) or Color3.fromRGB(40, 40, 60)
    FlyTab.BackgroundColor3 = (tabName == "Fly") and Color3.fromRGB(80, 140, 200) or Color3.fromRGB(40, 40, 60)
    FuncsTab.BackgroundColor3 = (tabName == "Funcs") and Color3.fromRGB(80, 140, 200) or Color3.fromRGB(40, 40, 60)
    
    TeleportTab.TextColor3 = (tabName == "Teleport") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 180)
    FlyTab.TextColor3 = (tabName == "Fly") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 180)
    FuncsTab.TextColor3 = (tabName == "Funcs") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 180)
end

-- ===== CONEXÕES DE BOTÕES =====
TeleportBtn.MouseButton1Click:Connect(teleportToCurrentModel)
RefreshBtn.MouseButton1Click:Connect(refreshHorseList)
PrevBtn.MouseButton1Click:Connect(goToPrevModel)
NextBtn.MouseButton1Click:Connect(goToNextModel)

FlyStartBtn.MouseButton1Click:Connect(startFly)
FlyStopBtn.MouseButton1Click:Connect(stopFly)

TrackerBtn.MouseButton1Click:Connect(trackerSearch)
CollectorStartBtn.MouseButton1Click:Connect(startCollector)
CollectorStopBtn.MouseButton1Click:Connect(stopCollector)

TeleportTab.MouseButton1Click:Connect(function() switchTab("Teleport") end)
FlyTab.MouseButton1Click:Connect(function() switchTab("Fly") end)
FuncsTab.MouseButton1Click:Connect(function() switchTab("Funcs") end)

-- Minimizar/Restaurar
MinimizeBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatingButton.Visible = true
end)

FloatingButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    FloatingButton.Visible = false
end)

-- ===== DRAG & DROP =====
do
    local dragging, dragInput, startPos, dragStart
    
    local function updateDrag(input)
        local delta = (input.UserInputType == Enum.UserInputType.Touch)
            and (input.Position - dragStart)
            or (UIS:GetMouseLocation() - dragStart)
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
    
    local function makeDraggable(dragArea)
        dragArea.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragInput = input
                dragStart = (input.UserInputType == Enum.UserInputType.Touch) and input.Position or UIS:GetMouseLocation()
                startPos = MainFrame.Position
                input.Changed:Connect(function()
                    if dragInput and dragInput.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        
        dragArea.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)
        
        UIS.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                updateDrag(input)
            end
        end)
    end
    
    makeDraggable(HeaderFrame)
    makeDraggable(FloatingButton)
end

-- ===== ATUALIZAR PERSONAGEM AO RESPAWN =====
LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    RootPart = Character:FindFirstChild("HumanoidRootPart")
    if FlyEnabled then
        stopFly()
    end
    if CollectorEnabled then
        stopCollector()
    end
    task.wait(0.5)
    refreshHorseList()
end)

-- ===== INICIALIZAÇÃO =====
task.wait(0.5)
refreshHorseList()
switchTab("Teleport")
MainFrame.Visible = true
FloatingButton.Visible = false

notify("🐎 Wild Horses Script Carregado!", 3, Color3.fromRGB(100, 200, 100))
