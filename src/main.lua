local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local env = (getgenv and getgenv()) or _G
local requireModule = env.OlliesRequire
if type(requireModule) ~= "function" then
	error("[Ollies] OlliesRequire is missing; run src/loader.lua first.")
end

local Config = requireModule("modules/config.lua")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Prevent duplicate UIs if re-executed
local existing = playerGui:FindFirstChild(Config.Name .. "_UI")
if existing then
	existing:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = Config.Name .. "_UI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(Config.Window.Width, Config.Window.Height)
mainFrame.Position = UDim2.new(0.5, -Config.Window.Width / 2, 0.5, -Config.Window.Height / 2)
mainFrame.BackgroundColor3 = Config.Colors.Background
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = Config.Window.CornerRadius
mainCorner.Parent = mainFrame

-- Header
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 38)
header.BackgroundColor3 = Config.Colors.Surface
header.BorderSizePixel = 0
header.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = Config.Window.CornerRadius
headerCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextColor3 = Config.Colors.Text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = string.format("%s v%s", Config.Name, Config.Version)
title.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(30, 30)
closeBtn.Position = UDim2.new(1, -34, 0.5, -15)
closeBtn.BackgroundTransparency = 1
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Config.Colors.Muted
closeBtn.Text = "X"
closeBtn.Parent = header

closeBtn.MouseButton1Click:Connect(function()
	screenGui:Destroy()
end)

-- Content area placeholder
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -24, 1, -54)
content.Position = UDim2.fromOffset(12, 46)
content.BackgroundTransparency = 1
content.Parent = mainFrame

-- Toggle visibility with configured key
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Config.ToggleKey then
		mainFrame.Visible = not mainFrame.Visible
	end
end)
