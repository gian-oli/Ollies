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

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius
	corner.Parent = parent
	return corner
end

local function addStroke(parent, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

-- Minimized pill ("Ollies")
local miniButton = Instance.new("TextButton")
miniButton.Name = "MinimizedPill"
miniButton.Size = UDim2.fromOffset(112, 36)
miniButton.Position = UDim2.new(0.5, -56, 0.5, -18)
miniButton.BackgroundColor3 = Config.Colors.Surface
miniButton.BorderSizePixel = 0
miniButton.Font = Enum.Font.GothamBold
miniButton.TextSize = 13
miniButton.TextColor3 = Config.Colors.Text
miniButton.Text = Config.Name
miniButton.Visible = false
miniButton.AutoButtonColor = true
miniButton.Parent = screenGui
addCorner(miniButton, UDim.new(0, 18))
addStroke(miniButton, Config.Colors.Border, 1)

-- Main window
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(Config.Window.Width, Config.Window.Height)
mainFrame.Position = UDim2.new(0.5, -Config.Window.Width / 2, 0.5, -Config.Window.Height / 2)
mainFrame.BackgroundColor3 = Config.Colors.Background
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
addCorner(mainFrame, Config.Window.CornerRadius)
addStroke(mainFrame, Config.Colors.Border, 1)

-- Header (drag handle)
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 40)
header.BackgroundColor3 = Config.Colors.Surface
header.BorderSizePixel = 0
header.Parent = mainFrame
addCorner(header, Config.Window.CornerRadius)

-- Square off only the bottom edge of the header so it sits flush with Content
local headerBottomFill = Instance.new("Frame")
headerBottomFill.Name = "HeaderBottomFill"
headerBottomFill.Size = UDim2.new(1, 0, 0, 12)
headerBottomFill.Position = UDim2.new(0, 0, 1, -12)
headerBottomFill.BackgroundColor3 = Config.Colors.Surface
headerBottomFill.BorderSizePixel = 0
headerBottomFill.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -86, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextColor3 = Config.Colors.Text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = string.format("%s v%s", Config.Name, Config.Version)
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Name = "MinimizeBtn"
minBtn.Size = UDim2.fromOffset(28, 28)
minBtn.Position = UDim2.new(1, -66, 0.5, -14)
minBtn.BackgroundColor3 = Config.Colors.Background
minBtn.BorderSizePixel = 0
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.TextColor3 = Config.Colors.Text
minBtn.Text = "-"
minBtn.Parent = header
addCorner(minBtn, UDim.new(0, 8))

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.fromOffset(28, 28)
closeBtn.Position = UDim2.new(1, -34, 0.5, -14)
closeBtn.BackgroundColor3 = Config.Colors.Background
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.TextColor3 = Config.Colors.Muted
closeBtn.Text = "X"
closeBtn.Parent = header
addCorner(closeBtn, UDim.new(0, 8))

-- Curved content container
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -24, 1, -64)
content.Position = UDim2.fromOffset(12, 48)
content.BackgroundColor3 = Config.Colors.Surface
content.BorderSizePixel = 0
content.ClipsDescendants = true
content.Parent = mainFrame
addCorner(content, UDim.new(0, 10))
addStroke(content, Config.Colors.Border, 1)

-- Bottom-right resize grip
local resizeHandle = Instance.new("TextButton")
resizeHandle.Name = "ResizeHandle"
resizeHandle.Size = UDim2.fromOffset(22, 22)
resizeHandle.Position = UDim2.new(1, -24, 1, -24)
resizeHandle.BackgroundColor3 = Config.Colors.Accent
resizeHandle.BorderSizePixel = 0
resizeHandle.Font = Enum.Font.GothamBold
resizeHandle.TextSize = 11
resizeHandle.TextColor3 = Config.Colors.Text
resizeHandle.Text = "//"
resizeHandle.Parent = mainFrame
addCorner(resizeHandle, UDim.new(0, 7))

-- Shared pointer drag/resize state (works for touch on Delta + mouse)
local dragState = nil

local function clamp(value, minVal, maxVal)
	if value < minVal then
		return minVal
	end
	if value > maxVal then
		return maxVal
	end
	return value
end

local function beginDrag(mode, targetGui, input)
	local startPos = targetGui.AbsolutePosition
	local startSize = targetGui.AbsoluteSize
	dragState = {
		mode = mode,
		target = targetGui,
		input = input,
		startInputPos = input.Position,
		startPos = startPos,
		startSize = startSize,
		moved = false,
	}
end

header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		beginDrag("move", mainFrame, input)
	end
end)

miniButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		beginDrag("move", miniButton, input)
	end
end)

resizeHandle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		beginDrag("resize", mainFrame, input)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragState or input ~= dragState.input then
		return
	end

	local delta = input.Position - dragState.startInputPos
	if delta.Magnitude > 5 then
		dragState.moved = true
	end

	if dragState.mode == "move" then
		local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local targetSize = dragState.target.AbsoluteSize
		local maxX = math.max(0, viewport.X - targetSize.X)
		local maxY = math.max(0, viewport.Y - targetSize.Y)

		local nextX = clamp(dragState.startPos.X + delta.X, 0, maxX)
		local nextY = clamp(dragState.startPos.Y + delta.Y, 0, maxY)
		dragState.target.Position = UDim2.fromOffset(nextX, nextY)
	elseif dragState.mode == "resize" then
		local nextW = clamp(dragState.startSize.X + delta.X, Config.Window.MinWidth, Config.Window.MaxWidth)
		local nextH = clamp(dragState.startSize.Y + delta.Y, Config.Window.MinHeight, Config.Window.MaxHeight)
		mainFrame.Size = UDim2.fromOffset(nextW, nextH)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if dragState and input == dragState.input then
		dragState = nil
	end
end)

local function setMinimized(minimized)
	if minimized then
		miniButton.Position = UDim2.fromOffset(mainFrame.AbsolutePosition.X, mainFrame.AbsolutePosition.Y)
		mainFrame.Visible = false
		miniButton.Visible = true
	else
		mainFrame.Position = UDim2.fromOffset(miniButton.AbsolutePosition.X, miniButton.AbsolutePosition.Y)
		miniButton.Visible = false
		mainFrame.Visible = true
	end
end

minBtn.MouseButton1Click:Connect(function()
	setMinimized(true)
end)

miniButton.MouseButton1Click:Connect(function()
	if dragState and dragState.moved then
		return
	end
	setMinimized(false)
end)

closeBtn.MouseButton1Click:Connect(function()
	screenGui:Destroy()
end)

-- Toggle visibility with configured key
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Config.ToggleKey then
		if screenGui.Parent then
			if miniButton.Visible then
				setMinimized(false)
			else
				mainFrame.Visible = not mainFrame.Visible
			end
		end
	end
end)
