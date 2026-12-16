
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
frame.Size = UDim2.fromOffset(280, 340)
frame.Position = UDim2.new(0.5, -140, 0.5, -170)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 38)
title.Text = "KAMUS KBBI"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(45,45,60)
title.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Position = UDim2.fromOffset(10, 48)
toggle.Size = UDim2.fromOffset(125, 32)
toggle.Text = "AUTO: ON"
toggle.Parent = frame

local refresh = Instance.new("TextButton")
refresh.Position = UDim2.fromOffset(145, 48)
refresh.Size = UDim2.fromOffset(125, 32)
refresh.Text = "CARI"
refresh.Parent = frame

local input = Instance.new("TextBox")
input.Position = UDim2.fromOffset(10, 88)
input.Size = UDim2.new(1, -20, 0, 35)
input.PlaceholderText = "Masukkan awalan kata..."
input.Text = ""
input.Parent = frame

local output = Instance.new("TextLabel")
output.Position = UDim2.fromOffset(10, 130)
output.Size = UDim2.new(1, -20, 1, -140)
output.BackgroundColor3 = Color3.fromRGB(38,38,48)
output.TextColor3 = Color3.new(1,1,1)
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = true
output.Text = "Menunggu kata..."
output.Parent = frame

local enabled = true

local function search()
    local ending = input.Text:lower():gsub("%s+", "")
    if ending == "" then return end

    output.Text = "Mencari..."
    local ok, results, total = pcall(function()
        return remote:InvokeServer(ending, 0)
    end)

    if not ok then
        output.Text = "Gagal menghubungi server."
        return
    end

    if #results == 0 then
        output.Text = "Tidak ditemukan."
        return
    end

    output.Text = "Ditemukan: " .. total .. " kata\n\n"
        .. table.concat(results, "\n")
end

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    toggle.Text = enabled and "AUTO: ON" or "AUTO: OFF"
end)

refresh.MouseButton1Click:Connect(search)

-- Deteksi TextLabel bernama CurrentWord
task.spawn(function()
    while task.wait(0.5) do
        if enabled then
            local label = player.PlayerGui:FindFirstChild("CurrentWord", true)
            if label and label:IsA("TextLabel") then
                local value = label.Text
                if value ~= "" and input.Text ~= value then
                    input.Text = value
                    search()
                end
            end
        end
    end
end)

-- Menu bisa digeser
local dragging, dragStart, startPos

title.InputBegan:Connect(function(inputObject)
    if inputObject.UserInputType == Enum.UserInputType.MouseButton1
        or inputObject.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inputObject.Position
        startPos = frame.Position
    end
end)

UIS.InputChanged:Connect(function(inputObject)
    if dragging and (inputObject.UserInputType == Enum.UserInputType.MouseMovement
        or inputObject.UserInputType == Enum.UserInputType.Touch) then
        local delta = inputObject.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(inputObject)
    if inputObject.UserInputType == Enum.UserInputType.MouseButton1
        or inputObject.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
