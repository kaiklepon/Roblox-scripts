
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "KBBITest"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.fromOffset(220,60)
button.Position = UDim2.new(0.5,-110,0.5,-30)
button.BackgroundColor3 = Color3.fromRGB(30,120,220)
button.TextColor3 = Color3.new(1,1,1)
button.TextSize = 20
button.Text = "KBBI GUI BERHASIL"
button.Parent = gui
