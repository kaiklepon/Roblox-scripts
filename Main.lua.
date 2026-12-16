
-- KAI AUTO WORD SOLVER V3

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local words = require(
    game:GetService("ReplicatedStorage"):WaitForChild("WordDatabase")
)

local gui = Instance.new("ScreenGui")
gui.Name = "KaiAutoWord"
gui.ResetOnSpawn = false
gui.Parent = player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280,330)
frame.Position = UDim2.new(.5,-140,.3,0)
frame.BackgroundColor3 = Color3.fromRGB(25,25,38)
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local function create(class,text,y,height)
    local obj = Instance.new(class)
    obj.Size = UDim2.new(1,-16,0,height)
    obj.Position = UDim2.fromOffset(8,y)
    obj.Text = text
    obj.Parent = frame
    return obj
end

local title = create("TextLabel","KAI AUTO WORD V3",5,35)
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(40,70,120)

local detected = create("TextLabel","KATA: MENUNGGU",45,35)
detected.TextColor3 = Color3.new(1,1,1)

local output = create("TextLabel","JAWABAN:\n-",85,165)
output.TextColor3 = Color3.fromRGB(100,255,150)
output.TextWrapped = true
output.TextYAlignment = Enum.TextYAlignment.Top

local toggle = create("TextButton","AUTO DETECT: ON",255,30)
local copy = create("TextButton","COPY JAWABAN",290,30)

local enabled = true
local lastWord = ""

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

    detected.Text = "KATA: "..word:upper()

    if #answers == 0 then
        output.Text = "TIDAK ADA JAWABAN"
    else
        output.Text = "AWALAN: "..suffix:upper()..
            "\n\n"..table.concat(answers,"\n",1,20):upper()
    end
end

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    toggle.Text = enabled and "AUTO DETECT: ON"
        or "AUTO DETECT: OFF"
end)

copy.MouseButton1Click:Connect(function()
    local first = output.Text:match("\n\n([A-Z]+)")
    if first and setclipboard then
        setclipboard(first:lower())
        copy.Text = "TERSALIN!"
        task.wait(1)
        copy.Text = "COPY JAWABAN"
    end
end)

while task.wait(.5) do
    if enabled then
        for _,obj in ipairs(player.PlayerGui:GetDescendants()) do
            if obj:IsA("TextLabel")
                and not obj:IsDescendantOf(gui)
                and obj.Visible then

                local word = obj.Text:lower():gsub("%s+","")

                if word:match("^[a-z]+$")
                    and #word >= 3
                    and #word <= 20
                    and word ~= lastWord then

                    lastWord = word
                    solve(word)
                    break
                end
            end
        end
    end
end
