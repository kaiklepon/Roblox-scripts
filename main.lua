
-- KBBI FINDER V2
-- Arceus X | Local Lua

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "KBBIFinder"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local words = {}
local enabled = true
local lastWord = ""

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(290,390)
frame.Position = UDim2.new(0.5,-145,0.5,-195)
frame.BackgroundColor3 = Color3.fromRGB(25,25,32)
frame.Parent = gui

local title = Instance.new("TextButton")
title.Size = UDim2.new(1,0,0,40)
title.Text = "KBBI FINDER V2"
title.BackgroundColor3 = Color3.fromRGB(55,55,80)
title.TextColor3 = Color3.new(1,1,1)
title.Parent = frame

local input = Instance.new("TextBox")
input.Position = UDim2.fromOffset(10,50)
input.Size = UDim2.new(1,-20,0,35)
input.PlaceholderText = "Kata saat ini..."
input.Text = ""
input.Parent = frame

local search = Instance.new("TextButton")
search.Position = UDim2.fromOffset(10,95)
search.Size = UDim2.fromOffset(125,35)
search.Text = "CARI"
search.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Position = UDim2.fromOffset(145,95)
toggle.Size = UDim2.fromOffset(135,35)
toggle.Text = "AUTO: ON"
toggle.Parent = frame

local output = Instance.new("TextLabel")
output.Position = UDim2.fromOffset(10,140)
output.Size = UDim2.new(1,-20,1,-150)
output.BackgroundColor3 = Color3.fromRGB(40,40,50)
output.TextColor3 = Color3.new(1,1,1)
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = true
output.TextSize = 14
output.Text = "Memuat kamus..."
output.Parent = frame

local function loadWords()
    local url = "https://raw.githubusercontent.com/damzaky/kumpulan-kata-bahasa-indonesia-KBBI/master/list_1.0.0.txt"

    local ok,data = pcall(function()
        return game:HttpGet(url)
    end)

    if not ok then
        output.Text = "Gagal memuat kamus."
        return
    end

    for word in data:gmatch("[^\r\n]+") do
        word = word:lower():gsub("%s+","")
        if word:match("^[a-z]+$") then
            table.insert(words,word)
        end
    end

    table.sort(words)
    output.Text = "Kamus siap: "..#words.." kata"
end

local function findWords()
    local key = input.Text:lower():gsub("%s+","")
    if key == "" then return end

    local found = {}

    for _,word in ipairs(words) do
        if word:sub(1,#key) == key and word ~= key then
            table.insert(found,word)
        end
    end

    output.Text = "Kata kunci: "..key
        .."\nJumlah: "..#found
        .."\n\n"..table.concat(found,"\n")
end

search.MouseButton1Click:Connect(findWords)

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    toggle.Text = enabled and "AUTO: ON" or "AUTO: OFF"
end)

-- Deteksi teks GUI bernama CurrentWord
task.spawn(function()
    while task.wait(0.5) do
        if enabled then
            local label = player.PlayerGui:FindFirstChild("CurrentWord",true)

            if label and label:IsA("TextLabel") then
                if label.Text ~= lastWord and label.Text ~= "" then
                    lastWord = label.Text
                    input.Text = label.Text
                    findWords()
                end
            end
        end
    end
end)

-- Drag menu
local dragging = false
local dragStart
local startPos

title.InputBegan:Connect(function(obj)
    if obj.UserInputType == Enum.UserInputType.Touch
        or obj.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = obj.Position
        startPos = frame.Position
    end
end)

UIS.InputChanged:Connect(function(obj)
    if dragging then
        local delta = obj.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale,startPos.X.Offset+delta.X,
            startPos.Y.Scale,startPos.Y.Offset+delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function()
    dragging = false
end)

task.spawn(loadWords)
