
-- KAI AUTO WORD SOLVER V4
-- GUI + DATABASE + WORD SEARCH

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local database = require(
    game:GetService("ReplicatedStorage"):WaitForChild("WordDatabase")
)

local words = database.Words

local gui = Instance.new("ScreenGui")
gui.Name = "KaiAutoWord"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280,340)
frame.Position = UDim2.new(.5,-140,.3,0)
frame.BackgroundColor3 = Color3.fromRGB(25,25,38)
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local function make(class,text,y,height)
    local obj = Instance.new(class)
    obj.Size = UDim2.new(1,-16,0,height)
    obj.Position = UDim2.fromOffset(8,y)
    obj.Text = text
    obj.Parent = frame
    return obj
end

local title = make("TextLabel","KAI AUTO WORD V4",5,32)
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(40,70,120)

local status = make("TextLabel","DATABASE: "..(database.Loaded and "READY" or "FAILED"),42,25)

local detected = make("TextLabel","KATA: MENUNGGU",72,30)

local output = make("TextLabel","JAWABAN:\n-",108,170)
output.TextWrapped = true
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextColor3 = Color3.fromRGB(100,255,150)

local toggle = make("TextButton","AUTO DETECT: ON",285,25)
local copy = make("TextButton","COPY JAWABAN",312,25)

local enabled = true
local lastWord = ""
local currentAnswer = ""

local function lastSyllable(word)
    local vowels = "aiueo"
    local last = 0

    for i = #word,1,-1 do
        if vowels:find(word:sub(i,i),1,true) then
            last = i
            break
        end
    end

    if last == 0 then return "" end

    local start = last

    if start > 1 and not vowels:find(
        word:sub(start-1,start-1),1,true
    ) then
        start -= 1
    end

    return word:sub(start)
end

local function solve(word)
    local suffix = lastSyllable(word)
    local answers = {}

    for candidate in pairs(words) do
        if candidate ~= word and
            candidate:sub(1,#suffix) == suffix then

            table.insert(answers,candidate)
        end
    end

    table.sort(answers)

    currentAnswer = answers[1] or ""

    detected.Text = "KATA: "..word:upper()

    if #answers == 0 then
        output.Text = "TIDAK ADA JAWABAN"
        return
    end

    local shown = {}

    for i = 1,math.min(20,#answers) do
        table.insert(shown,i..". "..answers[i]:upper())
    end

    output.Text = "AWALAN: "..suffix:upper()..
        "\n\n"..table.concat(shown,"\n")
end

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    toggle.Text = enabled and "AUTO DETECT: ON" or "AUTO DETECT: OFF"
end)

copy.MouseButton1Click:Connect(function()
    if currentAnswer ~= "" then
        if typeof(setclipboard) == "function" then
            setclipboard(currentAnswer)
            copy.Text = "TERSALIN!"
            task.wait(1)
            copy.Text = "COPY JAWABAN"
        end
    end
end)

-- Isi dengan nama TextLabel kata dari map milikmu.
local TARGET_LABEL_NAME = "WordLabel"

local function scan()
    while gui.Parent do
        if enabled then
            for _,obj in ipairs(player.PlayerGui:GetDescendants()) do
                if obj:IsA("TextLabel")
                    and obj.Name == TARGET_LABEL_NAME
                    and obj.Visible then

                    local word = obj.Text:lower():gsub("%s+","")

                    if word:match("^[a-z]+$")
                        and word ~= lastWord then

                        lastWord = word
                        solve(word)
                    end
                end
            end
        end

        task.wait(.4)
    end
end

task.spawn(scan)
