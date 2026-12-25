local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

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

local Theme = {
	Bg = Color3.fromRGB(16, 17, 23),
	Panel = Color3.fromRGB(23, 25, 34),
	Card = Color3.fromRGB(30, 33, 45),
	Accent = Color3.fromRGB(112, 82, 255),
	Border = Color3.fromRGB(58, 63, 84),
	WhiteBorder = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(240, 242, 248),
	Muted = Color3.fromRGB(145, 152, 172),
	GreenBg = Color3.fromRGB(24, 54, 42),
	GreenFg = Color3.fromRGB(72, 214, 148),
	WarnFg = Color3.fromRGB(255, 188, 92),
}

local function corner(parent, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
	return c
end

local function stroke(parent, color, transparency, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Border
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0.65
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function icon(parent, assetId, sizePx, pos)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.BorderSizePixel = 0
	img.Image = "rbxassetid://" .. tostring(assetId)
	img.ImageColor3 = Theme.Text
	img.Size = UDim2.fromOffset(sizePx, sizePx)
	if pos then
		img.Position = pos
	end
	img.Parent = parent
	return img
end

-- Minimized pill
local miniButton = Instance.new("TextButton")
miniButton.Name = "MinimizedPill"
miniButton.Size = UDim2.fromOffset(84, 26)
miniButton.Position = UDim2.new(0.5, -42, 0.5, -13)
miniButton.BackgroundColor3 = Theme.Panel
miniButton.BorderSizePixel = 0
miniButton.Font = Enum.Font.GothamSemibold
miniButton.TextSize = 10
miniButton.TextColor3 = Theme.Text
miniButton.Text = Config.Name
miniButton.Visible = false
miniButton.Parent = screenGui
corner(miniButton, 13)
stroke(miniButton, Theme.WhiteBorder, 0.35, 1)

-- Main window (white border)
local initW = math.min(Config.Window.Width or 348, 348)
local initH = math.min(Config.Window.Height or 214, 214)
local minW = Config.Window.MinWidth or 270
local minH = Config.Window.MinHeight or 175
local maxW = Config.Window.MaxWidth or 680
local maxH = Config.Window.MaxHeight or 460

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(initW, initH)
mainFrame.Position = UDim2.new(0.5, -initW / 2, 0.5, -initH / 2)
mainFrame.BackgroundColor3 = Theme.Bg
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
corner(mainFrame, 11)
stroke(mainFrame, Theme.WhiteBorder, 0.2, 1)

-- Top bar
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 28)
header.BackgroundColor3 = Theme.Panel
header.BorderSizePixel = 0
header.ZIndex = 2
header.Parent = mainFrame
corner(header, 11)
stroke(header, Theme.Border, 0.55, 1)

local headerFill = Instance.new("Frame")
headerFill.Size = UDim2.new(1, 0, 0, 9)
headerFill.Position = UDim2.new(0, 0, 1, -9)
headerFill.BackgroundColor3 = Theme.Panel
headerFill.BorderSizePixel = 0
headerFill.ZIndex = 2
headerFill.Parent = header

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(6, 6)
dot.Position = UDim2.new(0, 10, 0.5, -3)
dot.BackgroundColor3 = Theme.Accent
dot.BorderSizePixel = 0
dot.ZIndex = 3
dot.Parent = header
corner(dot, 3)

local title = Instance.new("TextLabel")
title.Size = UDim2.fromOffset(48, 28)
title.Position = UDim2.fromOffset(21, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamSemibold
title.TextSize = 10
title.TextColor3 = Theme.Text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = Config.Name
title.ZIndex = 3
title.Parent = header

local verBadge = Instance.new("TextLabel")
verBadge.Size = UDim2.fromOffset(38, 15)
verBadge.Position = UDim2.new(0, 68, 0.5, -7.5)
verBadge.BackgroundColor3 = Theme.Card
verBadge.BorderSizePixel = 0
verBadge.Font = Enum.Font.GothamMedium
verBadge.TextSize = 8
verBadge.TextColor3 = Theme.Muted
verBadge.Text = "v" .. tostring(Config.Version)
verBadge.ZIndex = 3
verBadge.Parent = header
corner(verBadge, 5)
stroke(verBadge, Theme.Border, 0.65, 1)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(20, 20)
minBtn.Position = UDim2.new(1, -50, 0.5, -10)
minBtn.BackgroundColor3 = Theme.Card
minBtn.BorderSizePixel = 0
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 10
minBtn.TextColor3 = Theme.Muted
minBtn.Text = "-"
minBtn.ZIndex = 3
minBtn.Parent = header
corner(minBtn, 5)
stroke(minBtn, Theme.Border, 0.65, 1)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(20, 20)
closeBtn.Position = UDim2.new(1, -26, 0.5, -10)
closeBtn.BackgroundColor3 = Theme.Card
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 9
closeBtn.TextColor3 = Theme.Muted
closeBtn.Text = "X"
closeBtn.ZIndex = 3
closeBtn.Parent = header
corner(closeBtn, 5)
stroke(closeBtn, Theme.Border, 0.65, 1)

-- Sidebar (white border)
local sideW = 86
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, sideW, 1, -42)
sidebar.Position = UDim2.fromOffset(7, 35)
sidebar.BackgroundColor3 = Theme.Panel
sidebar.BorderSizePixel = 0
sidebar.ClipsDescendants = true
sidebar.ZIndex = 2
sidebar.Parent = mainFrame
corner(sidebar, 9)
stroke(sidebar, Theme.WhiteBorder, 0.25, 1)

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 6)
sidePad.PaddingBottom = UDim.new(0, 6)
sidePad.PaddingLeft = UDim.new(0, 5)
sidePad.PaddingRight = UDim.new(0, 5)
sidePad.Parent = sidebar

local sideList = Instance.new("UIListLayout")
sideList.SortOrder = Enum.SortOrder.LayoutOrder
sideList.Padding = UDim.new(0, 4)
sideList.Parent = sidebar

-- Content panel
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -(sideW + 21), 1, -42)
content.Position = UDim2.fromOffset(sideW + 14, 35)
content.BackgroundColor3 = Theme.Panel
content.BorderSizePixel = 0
content.ClipsDescendants = true
content.ZIndex = 2
content.Parent = mainFrame
corner(content, 9)
stroke(content, Theme.Border, 0.45, 1)

local tabSpecs = {
	{ Name = "Home", Icon = 7733960981 },
	{ Name = "Farm", Icon = 7734053495 },
	{ Name = "Pets", Icon = 7733771880 },
	{ Name = "Events", Icon = 7733992424 },
	{ Name = "Settings", Icon = 7734053426 },
}

local pages = {}
local navBtns = {}

for _, spec in ipairs(tabSpecs) do
	local page = Instance.new("ScrollingFrame")
	page.Name = spec.Name .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 2
	page.ScrollBarImageColor3 = Theme.Border
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.ZIndex = 2
	page.Parent = content

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 22)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = page

	pages[spec.Name] = page
end

-- Home Page
local homePage = pages.Home

local profileCard = Instance.new("Frame")
profileCard.Size = UDim2.new(1, 0, 0, 58)
profileCard.BackgroundColor3 = Theme.Card
profileCard.BorderSizePixel = 0
profileCard.Parent = homePage
corner(profileCard, 8)
stroke(profileCard, Theme.Border, 0.5, 1)

local avatarRing = Instance.new("Frame")
avatarRing.Size = UDim2.fromOffset(42, 42)
avatarRing.Position = UDim2.fromOffset(8, 8)
avatarRing.BackgroundColor3 = Theme.Panel
avatarRing.BorderSizePixel = 0
avatarRing.Parent = profileCard
corner(avatarRing, 21)
stroke(avatarRing, Theme.Accent, 0.55, 1)

local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.new(1, -4, 1, -4)
avatar.Position = UDim2.fromOffset(2, 2)
avatar.BackgroundTransparency = 1
avatar.Image = ""
avatar.Parent = avatarRing
corner(avatar, 20)

local displayLbl = Instance.new("TextLabel")
displayLbl.Size = UDim2.new(1, -60, 0, 14)
displayLbl.Position = UDim2.fromOffset(56, 7)
displayLbl.BackgroundTransparency = 1
displayLbl.Font = Enum.Font.GothamBold
displayLbl.TextSize = 11
displayLbl.TextColor3 = Theme.Text
displayLbl.TextXAlignment = Enum.TextXAlignment.Left
displayLbl.TextTruncate = Enum.TextTruncate.AtEnd
displayLbl.Text = localPlayer.DisplayName
displayLbl.Parent = profileCard

local userLbl = Instance.new("TextLabel")
userLbl.Size = UDim2.new(1, -60, 0, 12)
userLbl.Position = UDim2.fromOffset(56, 21)
userLbl.BackgroundTransparency = 1
userLbl.Font = Enum.Font.Gotham
userLbl.TextSize = 9
userLbl.TextColor3 = Theme.Muted
userLbl.TextXAlignment = Enum.TextXAlignment.Left
userLbl.TextTruncate = Enum.TextTruncate.AtEnd
userLbl.Text = "@" .. localPlayer.Name
userLbl.Parent = profileCard

local statusPill = Instance.new("Frame")
statusPill.Size = UDim2.fromOffset(62, 14)
statusPill.Position = UDim2.fromOffset(56, 36)
statusPill.BackgroundColor3 = Theme.GreenBg
statusPill.BorderSizePixel = 0
statusPill.Parent = profileCard
corner(statusPill, 7)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.fromOffset(4, 4)
statusDot.Position = UDim2.new(0, 6, 0.5, -2)
statusDot.BackgroundColor3 = Theme.GreenFg
statusDot.BorderSizePixel = 0
statusDot.Parent = statusPill
corner(statusDot, 2)

local statusTxt = Instance.new("TextLabel")
statusTxt.Size = UDim2.new(1, -13, 1, 0)
statusTxt.Position = UDim2.fromOffset(12, 0)
statusTxt.BackgroundTransparency = 1
statusTxt.Font = Enum.Font.GothamMedium
statusTxt.TextSize = 8
statusTxt.TextColor3 = Theme.GreenFg
statusTxt.TextXAlignment = Enum.TextXAlignment.Left
statusTxt.Text = "Connected"
statusTxt.Parent = statusPill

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
rejoinBtn.Size = UDim2.new(1, 0, 0, 32)
rejoinBtn.Position = UDim2.fromOffset(0, 68)
rejoinBtn.BackgroundColor3 = Theme.Accent
rejoinBtn.BorderSizePixel = 0
rejoinBtn.Text = ""
rejoinBtn.AutoButtonColor = true
rejoinBtn.Parent = homePage
corner(rejoinBtn, 8)
stroke(rejoinBtn, Theme.Border, 0.65, 1)

local rejoinIcon = icon(rejoinBtn, 7734053495, 12, UDim2.new(0.5, -44, 0.5, -6))
rejoinIcon.ImageColor3 = Theme.Text

local rejoinLbl = Instance.new("TextLabel")
rejoinLbl.Size = UDim2.new(1, -24, 1, 0)
rejoinLbl.Position = UDim2.fromOffset(16, 0)
rejoinLbl.BackgroundTransparency = 1
rejoinLbl.Font = Enum.Font.GothamSemibold
rejoinLbl.TextSize = 10
rejoinLbl.TextColor3 = Theme.Text
rejoinLbl.Text = "Rejoin Server"
rejoinLbl.Parent = rejoinBtn

local metaBar = Instance.new("Frame")
metaBar.Size = UDim2.new(1, 0, 0, 24)
metaBar.Position = UDim2.fromOffset(0, 108)
metaBar.BackgroundColor3 = Theme.Card
metaBar.BorderSizePixel = 0
metaBar.Parent = homePage
corner(metaBar, 7)
stroke(metaBar, Theme.Border, 0.55, 1)

local metaLbl = Instance.new("TextLabel")
metaLbl.Size = UDim2.new(1, -12, 1, 0)
metaLbl.Position = UDim2.fromOffset(6, 0)
metaLbl.BackgroundTransparency = 1
metaLbl.Font = Enum.Font.GothamMedium
metaLbl.TextSize = 8
metaLbl.TextColor3 = Theme.Muted
metaLbl.TextTruncate = Enum.TextTruncate.AtEnd
metaLbl.Parent = metaBar

trackThread(function()
	while not isShuttingDown and metaLbl.Parent do
		local pingMs = 0
		pcall(function()
			local item = Stats.Network.ServerStatsItem["Data Ping"]
			if item then
				pingMs = math.floor(item:GetValue() + 0.5)
			end
		end)
		local jobState = (game.JobId ~= "") and "Verified" or "Local"
		metaLbl.Text = string.format("Place %d  |  Ping %dms  |  JobId: %s", game.PlaceId, pingMs, jobState)
		task.wait(2)
	end
end)

local isRejoining = false
local fallbackToAnyServer = false

trackConn(TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
	if isShuttingDown or player ~= localPlayer then
		return
	end
	warn("[Ollies] TeleportInitFailed:", tostring(teleportResult), tostring(errorMessage))
	if fallbackToAnyServer then
		fallbackToAnyServer = false
		pcall(function()
			TeleportService:Teleport(game.PlaceId, localPlayer)
		end)
	end
	if rejoinLbl.Parent then
		rejoinLbl.TextColor3 = Theme.WarnFg
		rejoinLbl.Text = "Retry Failed"
		task.delay(2, function()
			if not isShuttingDown and rejoinLbl.Parent then
				isRejoining = false
				rejoinLbl.TextColor3 = Theme.Text
				rejoinLbl.Text = "Rejoin Server"
			end
		end)
	end
end))

trackConn(rejoinBtn.MouseButton1Click:Connect(function()
	if isShuttingDown or isRejoining then
		return
	end
	isRejoining = true
	rejoinLbl.TextColor3 = Theme.Text
	rejoinLbl.Text = "Rejoining..."

	local placeId = game.PlaceId
	local jobId = game.JobId

	task.spawn(function()
		local queued = (type(queue_on_teleport) == "function")
		if queued then
			pcall(queue_on_teleport, string.format(
				'loadstring(game:HttpGet("https://raw.githubusercontent.com/gian-oli/Ollies/develop/src/loader.lua"))()'
			))
		end

		if jobId ~= "" then
			fallbackToAnyServer = true
			local ok, err = pcall(function()
				TeleportService:TeleportToPlaceInstance(placeId, jobId, localPlayer)
			end)
			if not ok then
				warn("[Ollies] TeleportToPlaceInstance error:", tostring(err))
				fallbackToAnyServer = false
				pcall(function()
					TeleportService:Teleport(placeId, localPlayer)
				end)
			end
		else
			fallbackToAnyServer = false
			local ok, err = pcall(function()
				TeleportService:Teleport(placeId, localPlayer)
			end)
			if not ok then
				warn("[Ollies] Teleport error:", tostring(err))
			end
		end

		task.wait(5)
		if not isShuttingDown and rejoinLbl.Parent then
			isRejoining = false
			fallbackToAnyServer = false
			rejoinLbl.TextColor3 = Theme.Text
			rejoinLbl.Text = "Rejoin Server"
		end
	end)
end))

-- Empty template lists for Farm, Pets, Events, Settings
for _, tabName in ipairs({ "Farm", "Pets", "Events", "Settings" }) do
	local list = Instance.new("Frame")
	list.Name = tabName .. "List"
	list.Size = UDim2.new(1, 0, 1, 0)
	list.BackgroundTransparency = 1
	list.Parent = pages[tabName]

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.Parent = list
end

local function selectTab(name)
	for pageName, page in pairs(pages) do
		page.Visible = (pageName == name)
	end
	for tabName, item in pairs(navBtns) do
		local active = (tabName == name)
		item.btn.BackgroundColor3 = active and Theme.Accent or Theme.Card
		item.btn.BackgroundTransparency = active and 0 or 1
		item.label.TextColor3 = active and Theme.Text or Theme.Muted
		item.icon.ImageColor3 = active and Theme.Text or Theme.Muted
	end
end

for i, spec in ipairs(tabSpecs) do
	local btn = Instance.new("TextButton")
	btn.Name = spec.Name .. "Tab"
	btn.LayoutOrder = i
	btn.Size = UDim2.new(1, 0, 0, 26)
	btn.BackgroundColor3 = Theme.Accent
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = true
	btn.Parent = sidebar
	corner(btn, 7)

	local ic = icon(btn, spec.Icon, 11, UDim2.new(0, 8, 0.5, -5.5))
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -26, 1, 0)
	lbl.Position = UDim2.fromOffset(24, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 10
	lbl.TextColor3 = Theme.Muted
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = spec.Name
	lbl.Parent = btn

	navBtns[spec.Name] = { btn = btn, icon = ic, label = lbl }

	trackConn(btn.MouseButton1Click:Connect(function()
		if not isShuttingDown then
			selectTab(spec.Name)
		end
	end))
end

selectTab("Home")

-- Bottom-right resize handle (layered above content, no outside clip)
local resizeHandle = Instance.new("TextButton")
resizeHandle.Name = "ResizeHandle"
resizeHandle.Size = UDim2.fromOffset(14, 14)
resizeHandle.Position = UDim2.new(1, -16, 1, -16)
resizeHandle.BackgroundColor3 = Theme.Card
resizeHandle.BorderSizePixel = 0
resizeHandle.Font = Enum.Font.GothamBold
resizeHandle.TextSize = 8
resizeHandle.TextColor3 = Theme.Text
resizeHandle.Text = "◢"
resizeHandle.ZIndex = 6
resizeHandle.Parent = mainFrame
corner(resizeHandle, 4)
stroke(resizeHandle, Theme.WhiteBorder, 0.45, 1)

-- Drag & resize
local dragState = nil

local function clamp(v, lo, hi)
	return v < lo and lo or (v > hi and hi or v)
end

local function beginDrag(mode, target, input)
	if isShuttingDown then
		return
	end
	dragState = {
		mode = mode,
		target = target,
		input = input,
		startInput = input.Position,
		startPos = target.AbsolutePosition,
		startSize = target.AbsoluteSize,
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
	local delta = input.Position - dragState.startInput
	if delta.Magnitude > 5 then
		dragState.moved = true
	end
	if dragState.mode == "move" then
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local sz = dragState.target.AbsoluteSize
		local x = clamp(dragState.startPos.X + delta.X, 0, math.max(0, vp.X - sz.X))
		local y = clamp(dragState.startPos.Y + delta.Y, 0, math.max(0, vp.Y - sz.Y))
		dragState.target.Position = UDim2.fromOffset(x, y)
	elseif dragState.mode == "resize" then
		local nextW = clamp(dragState.startSize.X + delta.X, minW, maxW)
		local nextH = clamp(dragState.startSize.Y + delta.Y, minH, maxH)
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

trackConn(UserInputService.InputBegan:Connect(function(input, gp)
	if isShuttingDown or gp then
		return
	end
	if input.KeyCode == Config.ToggleKey and screenGui.Parent then
		if miniButton.Visible then
			setMinimized(false)
		else
			mainFrame.Visible = not mainFrame.Visible
		end
	end
end))
