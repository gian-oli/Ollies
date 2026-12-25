local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")

local env = (getgenv and getgenv()) or _G
local requireModule = env.OlliesRequire
if type(requireModule) ~= "function" then
	error("[Ollies] OlliesRequire is missing; run src/loader.lua first.")
end

local Config = requireModule("modules/config.lua")

if type(env.OlliesShutdown) == "function" then
	pcall(env.OlliesShutdown)
end

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local existing = playerGui:FindFirstChild(Config.Name .. "_UI")
if existing then
	existing:Destroy()
end

local isShuttingDown = false
local connections = {}
local threads = {}

local function trackConn(conn)
	table.insert(connections, conn)
	return conn
end

local function trackThread(fn)
	local co = task.spawn(function()
		if isShuttingDown then
			return
		end
		fn()
	end)
	table.insert(threads, co)
	return co
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = Config.Name .. "_UI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local function shutdownOllies()
	if isShuttingDown then
		return
	end
	isShuttingDown = true

	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(connections)

	for _, co in ipairs(threads) do
		if coroutine.status(co) ~= "dead" then
			pcall(task.cancel, co)
		end
	end
	table.clear(threads)

	if screenGui and screenGui.Parent then
		screenGui:Destroy()
	end

	if env.OlliesShutdown == shutdownOllies then
		env.OlliesShutdown = nil
	end
	env.OlliesActive = false
end

env.OlliesShutdown = shutdownOllies
env.OlliesActive = true

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius
	corner.Parent = parent
	return corner
end

local function addStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.65
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

-- Minimized pill ("Ollies")
local miniButton = Instance.new("TextButton")
miniButton.Name = "MinimizedPill"
miniButton.Size = UDim2.fromOffset(96, 32)
miniButton.Position = UDim2.new(0.5, -48, 0.5, -16)
miniButton.BackgroundColor3 = Config.Colors.Surface
miniButton.BorderSizePixel = 0
miniButton.Font = Enum.Font.GothamSemibold
miniButton.TextSize = 12
miniButton.TextColor3 = Config.Colors.Text
miniButton.Text = Config.Name
miniButton.Visible = false
miniButton.AutoButtonColor = true
miniButton.Parent = screenGui
addCorner(miniButton, UDim.new(0, 16))
addStroke(miniButton, Config.Colors.Border, 1, 0.45)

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
addStroke(mainFrame, Config.Colors.Border, 1, 0.5)

-- Slim header (drag handle)
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Config.Colors.Surface
header.BorderSizePixel = 0
header.Parent = mainFrame
addCorner(header, Config.Window.CornerRadius)

local headerBottomFill = Instance.new("Frame")
headerBottomFill.Name = "HeaderBottomFill"
headerBottomFill.Size = UDim2.new(1, 0, 0, 10)
headerBottomFill.Position = UDim2.new(0, 0, 1, -10)
headerBottomFill.BackgroundColor3 = Config.Colors.Surface
headerBottomFill.BorderSizePixel = 0
headerBottomFill.Parent = header

local accentDot = Instance.new("Frame")
accentDot.Size = UDim2.fromOffset(7, 7)
accentDot.Position = UDim2.new(0, 12, 0.5, -3.5)
accentDot.BackgroundColor3 = Config.Colors.Accent
accentDot.BorderSizePixel = 0
accentDot.Parent = header
addCorner(accentDot, UDim.new(1, 0))

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -92, 1, 0)
title.Position = UDim2.fromOffset(25, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamSemibold
title.TextSize = 12
title.TextColor3 = Config.Colors.Text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = Config.Name
title.Parent = header

local versionTag = Instance.new("TextLabel")
versionTag.Size = UDim2.fromOffset(42, 18)
versionTag.Position = UDim2.new(0, 68, 0.5, -9)
versionTag.BackgroundColor3 = Config.Colors.Elevated
versionTag.BorderSizePixel = 0
versionTag.Font = Enum.Font.GothamMedium
versionTag.TextSize = 10
versionTag.TextColor3 = Config.Colors.Muted
versionTag.Text = "v" .. Config.Version
versionTag.Parent = header
addCorner(versionTag, UDim.new(0, 6))

local minBtn = Instance.new("TextButton")
minBtn.Name = "MinimizeBtn"
minBtn.Size = UDim2.fromOffset(24, 24)
minBtn.Position = UDim2.new(1, -58, 0.5, -12)
minBtn.BackgroundColor3 = Config.Colors.Elevated
minBtn.BorderSizePixel = 0
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 12
minBtn.TextColor3 = Config.Colors.Muted
minBtn.Text = "-"
minBtn.Parent = header
addCorner(minBtn, UDim.new(0, 6))

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.fromOffset(24, 24)
closeBtn.Position = UDim2.new(1, -30, 0.5, -12)
closeBtn.BackgroundColor3 = Config.Colors.Elevated
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 11
closeBtn.TextColor3 = Config.Colors.Muted
closeBtn.Text = "X"
closeBtn.Parent = header
addCorner(closeBtn, UDim.new(0, 6))

-- Compact curved sidebar
local sidebarWidth = 96
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, sidebarWidth, 1, -52)
sidebar.Position = UDim2.fromOffset(8, 42)
sidebar.BackgroundColor3 = Config.Colors.Surface
sidebar.BorderSizePixel = 0
sidebar.ClipsDescendants = true
sidebar.Parent = mainFrame
addCorner(sidebar, UDim.new(0, 10))
addStroke(sidebar, Config.Colors.Border, 1, 0.72)

local sidebarPadding = Instance.new("UIPadding")
sidebarPadding.PaddingTop = UDim.new(0, 6)
sidebarPadding.PaddingBottom = UDim.new(0, 6)
sidebarPadding.PaddingLeft = UDim.new(0, 6)
sidebarPadding.PaddingRight = UDim.new(0, 6)
sidebarPadding.Parent = sidebar

local sidebarList = Instance.new("UIListLayout")
sidebarList.SortOrder = Enum.SortOrder.LayoutOrder
sidebarList.Padding = UDim.new(0, 4)
sidebarList.Parent = sidebar

-- Curved content container
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -(sidebarWidth + 22), 1, -52)
content.Position = UDim2.fromOffset(sidebarWidth + 14, 42)
content.BackgroundColor3 = Config.Colors.Surface
content.BorderSizePixel = 0
content.ClipsDescendants = true
content.Parent = mainFrame
addCorner(content, UDim.new(0, 10))
addStroke(content, Config.Colors.Border, 1, 0.72)

-- Pages
local pages = {}
local navItems = {}
local navTabs = { "Home", "Farm", "Pets", "Events", "Settings" }

local function createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = Config.Colors.Border
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = content

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 10)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = page

	pages[name] = page
	return page
end

for _, tabName in ipairs(navTabs) do
	createPage(tabName)
end

-- Home Page: Compact Profile + Direct Rejoin
local homePage = pages.Home

local profileCard = Instance.new("Frame")
profileCard.Name = "ProfileCard"
profileCard.Size = UDim2.new(1, 0, 0, 62)
profileCard.BackgroundColor3 = Config.Colors.Background
profileCard.BorderSizePixel = 0
profileCard.Parent = homePage
addCorner(profileCard, UDim.new(0, 9))
addStroke(profileCard, Config.Colors.Border, 1, 0.75)

local avatar = Instance.new("ImageLabel")
avatar.Name = "Avatar"
avatar.Size = UDim2.fromOffset(44, 44)
avatar.Position = UDim2.fromOffset(9, 9)
avatar.BackgroundColor3 = Config.Colors.Elevated
avatar.BorderSizePixel = 0
avatar.Image = ""
avatar.Parent = profileCard
addCorner(avatar, UDim.new(1, 0))

local displayNameLabel = Instance.new("TextLabel")
displayNameLabel.Size = UDim2.new(1, -66, 0, 18)
displayNameLabel.Position = UDim2.fromOffset(60, 11)
displayNameLabel.BackgroundTransparency = 1
displayNameLabel.Font = Enum.Font.GothamSemibold
displayNameLabel.TextSize = 13
displayNameLabel.TextColor3 = Config.Colors.Text
displayNameLabel.TextXAlignment = Enum.TextXAlignment.Left
displayNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
displayNameLabel.Text = localPlayer.DisplayName
displayNameLabel.Parent = profileCard

local usernameLabel = Instance.new("TextLabel")
usernameLabel.Size = UDim2.new(1, -66, 0, 16)
usernameLabel.Position = UDim2.fromOffset(60, 31)
usernameLabel.BackgroundTransparency = 1
usernameLabel.Font = Enum.Font.Gotham
usernameLabel.TextSize = 11
usernameLabel.TextColor3 = Config.Colors.Muted
usernameLabel.TextXAlignment = Enum.TextXAlignment.Left
usernameLabel.TextTruncate = Enum.TextTruncate.AtEnd
usernameLabel.Text = "@" .. localPlayer.Name
usernameLabel.Parent = profileCard

trackThread(function()
	local ok, thumb = pcall(function()
		return Players:GetUserThumbnailAsync(
			localPlayer.UserId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size150x150
		)
	end)
	if not isShuttingDown and ok and thumb and avatar.Parent then
		avatar.Image = thumb
	end
end)

local rejoinBtn = Instance.new("TextButton")
rejoinBtn.Name = "RejoinButton"
rejoinBtn.Size = UDim2.new(1, 0, 0, 34)
rejoinBtn.Position = UDim2.fromOffset(0, 72)
rejoinBtn.BackgroundColor3 = Config.Colors.Accent
rejoinBtn.BorderSizePixel = 0
rejoinBtn.Font = Enum.Font.GothamSemibold
rejoinBtn.TextSize = 12
rejoinBtn.TextColor3 = Config.Colors.Text
rejoinBtn.Text = "Rejoin Server"
rejoinBtn.AutoButtonColor = true
rejoinBtn.Parent = homePage
addCorner(rejoinBtn, UDim.new(0, 8))

trackConn(rejoinBtn.MouseButton1Click:Connect(function()
	if isShuttingDown then
		return
	end
	local placeId = game.PlaceId
	local jobId = game.JobId
	if jobId ~= "" then
		pcall(function()
			TeleportService:TeleportToPlaceInstance(placeId, jobId, localPlayer)
		end)
	else
		pcall(function()
			TeleportService:Teleport(placeId, localPlayer)
		end)
	end
end))

-- Empty template lists for remaining tabs
for _, tabName in ipairs({ "Farm", "Pets", "Events", "Settings" }) do
	local page = pages[tabName]
	local list = Instance.new("Frame")
	list.Name = tabName .. "List"
	list.Size = UDim2.new(1, 0, 1, 0)
	list.BackgroundTransparency = 1
	list.Parent = page

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = list
end

local function selectTab(tabName)
	for name, page in pairs(pages) do
		page.Visible = (name == tabName)
	end
	for name, item in pairs(navItems) do
		local active = (name == tabName)
		item.button.BackgroundColor3 = active and Config.Colors.Elevated or Color3.fromRGB(0, 0, 0)
		item.button.BackgroundTransparency = active and 0 or 1
		item.button.TextColor3 = active and Config.Colors.Text or Config.Colors.Muted
		item.indicator.Visible = active
	end
end

for i, tabName in ipairs(navTabs) do
	local btn = Instance.new("TextButton")
	btn.Name = tabName .. "Tab"
	btn.LayoutOrder = i
	btn.Size = UDim2.new(1, 0, 0, 28)
	btn.BackgroundColor3 = Config.Colors.Elevated
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 11
	btn.TextColor3 = Config.Colors.Muted
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Text = "   " .. tabName
	btn.AutoButtonColor = true
	btn.Parent = sidebar
	addCorner(btn, UDim.new(0, 7))

	local indicator = Instance.new("Frame")
	indicator.Name = "Indicator"
	indicator.Size = UDim2.fromOffset(3, 14)
	indicator.Position = UDim2.new(0, 4, 0.5, -7)
	indicator.BackgroundColor3 = Config.Colors.Accent
	indicator.BorderSizePixel = 0
	indicator.Visible = false
	indicator.Parent = btn
	addCorner(indicator, UDim.new(1, 0))

	navItems[tabName] = { button = btn, indicator = indicator }

	trackConn(btn.MouseButton1Click:Connect(function()
		if not isShuttingDown then
			selectTab(tabName)
		end
	end))
end

selectTab("Home")

-- Subtle bottom-right resize grip
local resizeHandle = Instance.new("TextButton")
resizeHandle.Name = "ResizeHandle"
resizeHandle.Size = UDim2.fromOffset(18, 18)
resizeHandle.Position = UDim2.new(1, -22, 1, -22)
resizeHandle.BackgroundColor3 = Config.Colors.Elevated
resizeHandle.BorderSizePixel = 0
resizeHandle.Font = Enum.Font.GothamBold
resizeHandle.TextSize = 10
resizeHandle.TextColor3 = Config.Colors.Muted
resizeHandle.Text = "//"
resizeHandle.Parent = mainFrame
addCorner(resizeHandle, UDim.new(0, 6))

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
	if isShuttingDown then
		return
	end
	dragState = {
		mode = mode,
		target = targetGui,
		input = input,
		startInputPos = input.Position,
		startPos = targetGui.AbsolutePosition,
		startSize = targetGui.AbsoluteSize,
		moved = false,
	}
end

trackConn(header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		beginDrag("move", mainFrame, input)
	end
end))

trackConn(miniButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		beginDrag("move", miniButton, input)
	end
end))

trackConn(resizeHandle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		beginDrag("resize", mainFrame, input)
	end
end))

trackConn(UserInputService.InputChanged:Connect(function(input)
	if isShuttingDown or not dragState or input ~= dragState.input then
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
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if dragState and input == dragState.input then
		dragState = nil
	end
end))

local function setMinimized(minimized)
	if isShuttingDown then
		return
	end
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

trackConn(minBtn.MouseButton1Click:Connect(function()
	setMinimized(true)
end))

trackConn(miniButton.MouseButton1Click:Connect(function()
	if dragState and dragState.moved then
		return
	end
	setMinimized(false)
end))

trackConn(closeBtn.MouseButton1Click:Connect(function()
	shutdownOllies()
end))

trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if isShuttingDown or gameProcessed then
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
end))
