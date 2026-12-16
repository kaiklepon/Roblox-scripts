
-- KAI AUTO WORD SOLVER
-- StarterPlayerScripts > KaiAutoWord

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("KaiWordSearch")

local gui = Instance.new("ScreenGui")
gui.Name = "KaiAutoWord"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 320)
frame.Position = UDim2.new(0.5, -140, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 38)
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local function create(class, text, y, height)
    local obj = Instance.new(class)
    obj.Size = UDim2.new(1, -16, 0, height)
    obj.Position = UDim2.fromOffset(8, y)
    obj.Text = text
    obj.Parent = frame
    return obj
end

local title = create("TextLabel", "KAI AUTO WORD V3", 5, 35)
title.BackgroundColor3 = Color3.fromRGB(40, 70, 120)
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 18

local toggle = create("TextButton", "AUTO DETECT: ON", 45, 32)
toggle.BackgroundColor3 = Color3.fromRGB(30,130,80)
toggle.TextColor3 = Color3.new(1,1,1)

local detected = create("TextLabel", "KATA: MENUNGGU", 85, 35)
detected.TextColor3 = Color3.new(1,1,1)

local status = create("TextLabel", "DATABASE: MEMUAT", 125, 25)
status.TextColor3 = Color3.fromRGB(255,220,100)

local output = create("TextBox", "JAWABAN AKAN MUNCUL DI SINI", 155, 145)
output.BackgroundColor3 = Color3.fromRGB(40,40,55)
output.TextColor3 = Color3.fromRGB(100,255,160)
output.TextSize = 16
output.TextWrapped = true
output.TextYAlignment = Enum.TextYAlignment.Top
output.ClearTextOnFocus = false
output.MultiLine = true

local enabled = true
local lastWord = ""

-- Perkiraan suku kata terakhir bahasa Indonesia.
local function lastSyllable(word)
    local lastVowel = 0

    for i = #word, 1, -1 do
        if word:sub(i,i):match("[aiueo]") then
            lastVowel = i
            break
        end
    end

    if lastVowel == 0 then
        return ""
    end

    local start = lastVowel

    if start > 1 and
        not word:sub(start-1,start-1):match("[aiueo]") then
        start = start - 1
    end

    return word:sub(start)
end

local function solve(word)
    detected.Text = "KATA: " .. word:upper()

    local prefix = lastSyllable(word)

    if prefix == "" then
        output.Text = "Suku kata tidak ditemukan"
        return
    end

    status.Text = "MENCARI: " .. prefix:upper()

    local success, data = pcall(function()
        return remote:InvokeServer(prefix, word)
    end)

    if not success or not data then
        status.Text = "KONEKSI ERROR"
        return
    end

    if data.status == "loading" then
        status.Text = "DATABASE MASIH MEMUAT"
        return
    end

    if data.status ~= "success" then
        status.Text = "PENCARIAN GAGAL"
        return
    end

    status.Text = "DATABASE: " .. data.total .. " KATA"

    if #data.results == 0 then
        output.Text = "Tidak ditemukan jawaban"
        return
    end

    output.Text = "AWALAN: " .. prefix:upper()
        .. "\n\n" .. table.concat(data.results, "\n"):upper()
end

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled

    toggle.Text = enabled
        and "AUTO DETECT: ON"
        or "AUTO DETECT: OFF"

    toggle.BackgroundColor3 = enabled
        and Color3.fromRGB(30,130,80)
        or Color3.fromRGB(150,50,50)
end)

task.spawn(function()
    while gui.Parent do
        if enabled then
            for _, obj in ipairs(player.PlayerGui:GetDescendants()) do
                if obj:IsA("TextLabel")
                    and not obj:IsDescendantOf(gui)
                    and obj.Visible then

                    local word = obj.Text:lower():match("^%s*([a-z]+)%s*$")

                    if word and #word >= 3 and #word <= 20
                        and word ~= lastWord then

                        lastWord = word
                        solve(word)
                        break
                    end
                end
            end
        end

        task.wait(0.5)
    end
end)
