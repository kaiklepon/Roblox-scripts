
-- KBBI FINDER V3
-- Arceus X

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local URL = "https://raw.githubusercontent.com/damzaky/kumpulan-kata-bahasa-indonesia-KBBI/master/list_1.0.0.txt"

local gui = Instance.new("ScreenGui")
gui.Name = "KBBIFinderV3"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(290,380)
frame.Position = UDim2.new(0.5,-145,0.5,-190)
frame.BackgroundColor3 = Color3.fromRGB(24,24,32)
frame.Parent = gui

local title = Instance.new("TextButton")
title.Size = UDim2.new(1,0,0,40)
title.Text = "KBBI FINDER V3"
title.BackgroundColor3 = Color3.fromRGB(55,55,80)
title.TextColor3 = Color3.new(1,1,1)
title.Parent = frame

local input = Instance.new("TextBox")
input.Position = UDim2.fromOffset(10,50)
input.Size = UDim2.new(1,-20,0,35)
input.PlaceholderText = "Masukkan kata..."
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
output.Text = "Mengunduh kamus..."
output.Parent = frame

local dictionary = {}
local enabled = true
local lastWord = ""

local function loadDictionary()
    local ok, data = pcall(function()
        return game:HttpGet(URL)
    end)

    if not ok then
        output.Text = "Gagal mengunduh kamus.\nExecutor tidak mendukung HTTP."
        return
    end

    for word in data:gmatch("[^\r\n]+") do
        word = word:lower():gsub("%s+","")
        if word:match("^[a-z]+$") then
            table.insert(dictionary,word)
        end
    end

    table.sort(dictionary)
    output.Text = "KBBI dimuat: "..#dictionary.." kata"
end

local function getEnding(word)
    word = word:lower():gsub("[^a-z]","")
    local vowel = nil

    for i = #word,1,-1 do
        if word:sub(i,i):match("[aiueo]") then
            vowel = i
            break
        end
    end

    if not vowel then return word end

    local start = vowel
    if start > 1 and not word:sub(start-1,start-1):match("[aiueo]") then
        start = start - 1
    end

    return word:sub(start)
end

local function findWords(word)
    local key = getEnding(word)
    local found = {}

    for _,candidate in ipairs(dictionary) do
        if candidate:sub(1,#key) == key
            and candidate ~= word:lower() then
            table.insert(found,candidate)
        end
    end

    output.Text = "Kata: "..word
        .."\nAkhiran perkiraan: "..key
        .."\nJumlah: "..#found
        .."\n\n"..table.concat(found,"\n")
end

search.MouseButton1Click:Connect(function()
    if input.Text ~= "" then
        findWords(input.Text)
    end
end)

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    toggle.Text = enabled and "AUTO: ON" or "AUTO: OFF"
end)

-- Deteksi label GUI bernama CurrentWord
task.spawn(function()
    while task.wait(0.5) do
        if enabled then
            local label = player.PlayerGui:FindFirstChild("CurrentWord",true)

            if label and label:IsA("TextLabel") then
                local word = label.Text

                if word ~= "" and word ~= lastWord then
                    lastWord = word
                    input.Text = word
                    findWords(word)
                end
            end
        end
    end
end)

-- Geser menu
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
    if dragging then
        local delta = obj.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function()
    dragging = false
end)

task.spawn(loadDictionary)
