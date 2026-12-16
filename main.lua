
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("CariKataKBBI")

local gui = Instance.new("ScreenGui")
gui.Name = "KamusKBBI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(290, 370)
frame.Position = UDim2.new(0.5, -145, 0.5, -185)
frame.BackgroundColor3 = Color3.fromRGB(25,25,32)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,38)
title.Text = "KAMUS SAMBUNG KATA"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(45,45,60)
title.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Position = UDim2.fromOffset(10,45)
toggle.Size = UDim2.fromOffset(125,32)
toggle.Text = "AUTO: ON"
toggle.Parent = frame

local searchButton = Instance.new("TextButton")
searchButton.Position = UDim2.fromOffset(145,45)
searchButton.Size = UDim2.fromOffset(135,32)
searchButton.Text = "CARI KATA"
searchButton.Parent = frame

local input = Instance.new("TextBox")
input.Position = UDim2.fromOffset(10,85)
input.Size = UDim2.new(1,-20,0,35)
input.PlaceholderText = "Kata yang muncul..."
input.Text = ""
input.Parent = frame

local output = Instance.new("TextLabel")
output.Position = UDim2.fromOffset(10,130)
output.Size = UDim2.new(1,-20,1,-140)
output.BackgroundColor3 = Color3.fromRGB(38,38,48)
output.TextColor3 = Color3.new(1,1,1)
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = true
output.TextSize = 15
output.Text = "Menunggu kata..."
output.Parent = frame

local enabled = true
local lastDetected = ""

local function search()
    local word = input.Text:lower():gsub("%s+","")
    if word == "" then return end

    output.Text = "Sedang mencari..."
    local success, results, total, ending = pcall(function()
        return remote:InvokeServer(word)
    end)

    if not success then
        output.Text = "Gagal mencari kata."
        return
    end

    if total == 0 then
        output.Text = "Tidak ditemukan.\nSuku kata: " .. ending
        return
    end

    output.Text = "Kata: " .. word
        .. "\nAkhiran: " .. ending
        .. "\nDitemukan: " .. total
        .. "\n\n" .. table.concat(results, "\n")
end

searchButton.MouseButton1Click:Connect(search)

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    toggle.Text = enabled and "AUTO: ON" or "AUTO: OFF"
end)

task.spawn(function()
    while task.wait(0.4) do
        if enabled then
            local label = player.PlayerGui:FindFirstChild("CurrentWord", true)

            if label and label:IsA("TextLabel") then
                local current = label.Text

                if current ~= "" and current ~= lastDetected then
                    lastDetected = current
                    input.Text = current
                    search()
                end
            end
        end
    end
end)

-- Geser menu dengan menarik bagian judul
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(obj)
    if obj.UserInputType == Enum.UserInputType.Touch
        or obj.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = obj.Position
        startPosition = frame.Position
    end
end)

UIS.InputChanged:Connect(function(obj)
    if dragging and (
        obj.UserInputType == Enum.UserInputType.Touch
        or obj.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = obj.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(obj)
    if obj.UserInputType == Enum.UserInputType.Touch
        or obj.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)
