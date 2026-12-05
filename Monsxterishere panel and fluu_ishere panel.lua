-- Services
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Clean up previous instances if re-executed
local ParentGui = pcall(function() return CoreGui.Name end) and CoreGui or LocalPlayer:WaitForChild("PlayerGui")
if ParentGui:FindFirstChild("MonsxterControlPanel") then
	ParentGui.MonsxterControlPanel:Destroy()
end

-- ScreenGui Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MonsxterControlPanel"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

-- Helper: Smooth Tween
local function Tween(obj, props, duration)
	local info = TweenInfo.new(duration or 0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

-- Helper: Touch + Mouse Draggable
local function MakeDraggable(dragHandle, targetFrame)
	local dragging, dragInput, dragStart, startPos
	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Floating Re-Open Pill (Only usable after unlocking)
local TogglePill = Instance.new("TextButton")
TogglePill.Name = "TogglePill"
TogglePill.Size = UDim2.new(0, 120, 0, 36)
TogglePill.Position = UDim2.new(0.05, 0, 0.25, 0)
TogglePill.BackgroundColor3 = Color3.fromRGB(65, 165, 245)
TogglePill.BackgroundTransparency = 0.15
TogglePill.Text = "✦ Panel"
TogglePill.TextColor3 = Color3.fromRGB(255, 255, 255)
TogglePill.Font = Enum.Font.GothamBold
TogglePill.TextSize = 14
TogglePill.Visible = false
TogglePill.Parent = ScreenGui
Instance.new("UICorner", TogglePill).CornerRadius = UDim.new(1, 0)

local PillStroke = Instance.new("UIStroke")
PillStroke.Color = Color3.fromRGB(185, 230, 255)
PillStroke.Thickness = 1.5
PillStroke.Parent = TogglePill

MakeDraggable(TogglePill, TogglePill)

-- Main Window Frame (Hidden until key is verified)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 420, 0, 280)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -140)
MainFrame.BackgroundColor3 = Color3.fromRGB(70, 175, 255)
MainFrame.BackgroundTransparency = 0.22
MainFrame.ClipsDescendants = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(205, 238, 255)
MainStroke.Thickness = 1.8
MainStroke.Transparency = 0.2
MainStroke.Parent = MainFrame

local Gradient = Instance.new("UIGradient")
Gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(130, 205, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 115, 205))
})
Gradient.Rotation = 45
Gradient.Parent = MainFrame

-- Top Header Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BackgroundColor3 = Color3.fromRGB(20, 90, 170)
TopBar.BackgroundTransparency = 0.3
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 14)

MakeDraggable(TopBar, MainFrame)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -90, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "✦ MONSXTER PANEL"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

-- Minimize Button (-)
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -62, 0.5, -13)
MinBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.BackgroundTransparency = 0.8
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

-- Close / Collapse Button (X)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -32, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(235, 75, 75)
CloseBtn.BackgroundTransparency = 0.2
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- Body Container
local BodyFrame = Instance.new("Frame")
BodyFrame.Name = "BodyFrame"
BodyFrame.Size = UDim2.new(1, 0, 1, -38)
BodyFrame.Position = UDim2.new(0, 0, 0, 38)
BodyFrame.BackgroundTransparency = 1
BodyFrame.Parent = MainFrame

-- Left Sidebar (Tabs)
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 110, 1, -16)
Sidebar.Position = UDim2.new(0, 10, 0, 8)
Sidebar.BackgroundColor3 = Color3.fromRGB(15, 65, 130)
Sidebar.BackgroundTransparency = 0.45
Sidebar.Parent = BodyFrame
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local TabListLayout = Instance.new("UIListLayout")
TabListLayout.Padding = UDim.new(0, 6)
TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabListLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 8)
SidebarPadding.Parent = Sidebar

-- Right Content Area
local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -138, 1, -16)
ContentArea.Position = UDim2.new(0, 128, 0, 8)
ContentArea.BackgroundColor3 = Color3.fromRGB(15, 65, 130)
ContentArea.BackgroundTransparency = 0.55
ContentArea.Parent = BodyFrame
Instance.new("UICorner", ContentArea).CornerRadius = UDim.new(0, 10)

-- UI Component Builder Library
local Tabs = {}
local Pages = {}

local function CreateTab(tabName)
	local TabBtn = Instance.new("TextButton")
	TabBtn.Size = UDim2.new(1, -14, 0, 32)
	TabBtn.BackgroundColor3 = Color3.fromRGB(45, 135, 225)
	TabBtn.BackgroundTransparency = 0.7
	TabBtn.Text = tabName
	TabBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
	TabBtn.Font = Enum.Font.GothamBold
	TabBtn.TextSize = 12
	TabBtn.Parent = Sidebar
	Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 7)

	local Page = Instance.new("ScrollingFrame")
	Page.Name = tabName .. "Page"
	Page.Size = UDim2.new(1, -12, 1, -12)
	Page.Position = UDim2.new(0, 6, 0, 6)
	Page.BackgroundTransparency = 1
	Page.BorderSizePixel = 0
	Page.ScrollBarThickness = 3
	Page.ScrollBarImageColor3 = Color3.fromRGB(200, 235, 255)
	Page.CanvasSize = UDim2.new(0, 0, 0, 0)
	Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Page.Visible = false
	Page.Parent = ContentArea

	local PageLayout = Instance.new("UIListLayout")
	PageLayout.Padding = UDim.new(0, 8)
	PageLayout.Parent = Page

	TabBtn.MouseButton1Click:Connect(function()
		for _, btn in ipairs(Tabs) do
			Tween(btn, { BackgroundTransparency = 0.7, TextColor3 = Color3.fromRGB(220, 240, 255) }, 0.15)
		end
		for _, pg in ipairs(Pages) do
			pg.Visible = false
		end
		Tween(TabBtn, { BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(255, 255, 255) }, 0.15)
		Page.Visible = true
	end)

	table.insert(Tabs, TabBtn)
	table.insert(Pages, Page)

	-- Activate first tab automatically
	if #Tabs == 1 then
		TabBtn.BackgroundTransparency = 0.15
		TabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		Page.Visible = true
	end

	local Elements = {}

	-- Element 1: Red/Green Toggle Switch
	function Elements:AddToggle(labelText, defaultState, callback)
		local state = defaultState or false
		local Row = Instance.new("TextButton")
		Row.Size = UDim2.new(1, -4, 0, 36)
		Row.BackgroundColor3 = Color3.fromRGB(25, 85, 160)
		Row.BackgroundTransparency = 0.35
		Row.Text = ""
		Row.AutoButtonColor = false
		Row.Parent = Page
		Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 8)

		local Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(1, -54, 1, 0)
		Label.Position = UDim2.new(0, 12, 0, 0)
		Label.BackgroundTransparency = 1
		Label.Text = labelText
		Label.TextColor3 = Color3.fromRGB(255, 255, 255)
		Label.Font = Enum.Font.GothamSemibold
		Label.TextSize = 12
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.Parent = Row

		local Indicator = Instance.new("Frame")
		Indicator.Size = UDim2.new(0, 32, 0, 16)
		Indicator.Position = UDim2.new(1, -42, 0.5, -8)
		Indicator.BackgroundColor3 = state and Color3.fromRGB(65, 225, 110) or Color3.fromRGB(235, 70, 70)
		Indicator.Parent = Row
		Instance.new("UICorner", Indicator).CornerRadius = UDim.new(1, 0)

		local Knob = Instance.new("Frame")
		Knob.Size = UDim2.new(0, 12, 0, 12)
		Knob.Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
		Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Knob.Parent = Indicator
		Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

		Row.MouseButton1Click:Connect(function()
			state = not state
			Tween(Indicator, {
				BackgroundColor3 = state and Color3.fromRGB(65, 225, 110) or Color3.fromRGB(235, 70, 70)
			}, 0.2)
			Tween(Knob, {
				Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
			}, 0.2)
			if callback then callback(state) end
		end)
	end

	-- Element 2: Action Button
	function Elements:AddButton(labelText, callback)
		local Btn = Instance.new("TextButton")
		Btn.Size = UDim2.new(1, -4, 0, 34)
		Btn.BackgroundColor3 = Color3.fromRGB(40, 125, 215)
		Btn.BackgroundTransparency = 0.25
		Btn.Text = labelText
		Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		Btn.Font = Enum.Font.GothamBold
		Btn.TextSize = 12
		Btn.Parent = Page
		Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)

		Btn.MouseButton1Click:Connect(function()
			Tween(Btn, { BackgroundTransparency = 0.05 }, 0.1)
			if callback then callback() end
			task.wait(0.1)
			Tween(Btn, { BackgroundTransparency = 0.25 }, 0.15)
		end)
	end

	-- Element 3: Text Input Box + Execute
	function Elements:AddInput(placeholderText, buttonText, callback)
		local BoxFrame = Instance.new("Frame")
		BoxFrame.Size = UDim2.new(1, -4, 0, 36)
		BoxFrame.BackgroundColor3 = Color3.fromRGB(25, 85, 160)
		BoxFrame.BackgroundTransparency = 0.35
		BoxFrame.Parent = Page
		Instance.new("UICorner", BoxFrame).CornerRadius = UDim.new(0, 8)

		local Input = Instance.new("TextBox")
		Input.Size = UDim2.new(1, -76, 1, -8)
		Input.Position = UDim2.new(0, 8, 0, 4)
		Input.BackgroundColor3 = Color3.fromRGB(10, 45, 95)
		Input.BackgroundTransparency = 0.4
		Input.PlaceholderText = placeholderText
		Input.PlaceholderColor3 = Color3.fromRGB(185, 220, 255)
		Input.Text = ""
		Input.TextColor3 = Color3.fromRGB(255, 255, 255)
		Input.Font = Enum.Font.Gotham
		Input.TextSize = 12
		Input.ClearTextOnFocus = false
		Input.Parent = BoxFrame
		Instance.new("UICorner", Input).CornerRadius = UDim.new(0, 6)

		local SubmitBtn = Instance.new("TextButton")
		SubmitBtn.Size = UDim2.new(0, 58, 1, -8)
		SubmitBtn.Position = UDim2.new(1, -62, 0, 4)
		SubmitBtn.BackgroundColor3 = Color3.fromRGB(55, 160, 245)
		SubmitBtn.Text = buttonText or "Run"
		SubmitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		SubmitBtn.Font = Enum.Font.GothamBold
		SubmitBtn.TextSize = 12
		SubmitBtn.Parent = BoxFrame
		Instance.new("UICorner", SubmitBtn).CornerRadius = UDim.new(0, 6)

		SubmitBtn.MouseButton1Click:Connect(function()
			if callback then callback(Input.Text) end
		end)
	end

	-- Element 4: Text Label Card
	function Elements:AddLabel(text)
		local Card = Instance.new("Frame")
		Card.Size = UDim2.new(1, -4, 0, 36)
		Card.BackgroundColor3 = Color3.fromRGB(25, 85, 160)
		Card.BackgroundTransparency = 0.35
		Card.Parent = Page
		Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 8)

		local Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(1, -20, 1, 0)
		Label.Position = UDim2.new(0, 10, 0, 0)
		Label.BackgroundTransparency = 1
		Label.Text = text
		Label.TextColor3 = Color3.fromRGB(255, 255, 255)
		Label.Font = Enum.Font.GothamSemibold
		Label.TextSize = 12
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextWrapped = true
		Label.Parent = Card
	end

	return Elements
end

-- ==========================================
-- 1. SHIFTLOCK CAMERA OFFSET LOGIC
-- ==========================================
local shiftLockEnabled = true
local shiftOffset = Vector3.new(1.2, 0.8, 0) -- side, height, depth
local normalOffset = Vector3.new(0, 0, 0)

local humanoid
local isShiftLocked = false

local function resetCameraOffset()
	isShiftLocked = false
	if humanoid then
		humanoid.CameraOffset = normalOffset
	end
end

local function onCharacterAdded(character)
	humanoid = character:WaitForChild("Humanoid")
	humanoid.CameraOffset = normalOffset
	isShiftLocked = false
end

LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

if LocalPlayer.Character then
	onCharacterAdded(LocalPlayer.Character)
end

RunService.RenderStepped:Connect(function()
	if not humanoid then return end

	if not shiftLockEnabled then
		if isShiftLocked then
			resetCameraOffset()
		end
		return
	end

	if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		if not isShiftLocked then
			isShiftLocked = true
			humanoid.CameraOffset = shiftOffset
		end
	else
		if isShiftLocked then
			resetCameraOffset()
		end
	end
end)

-- ==========================================
-- 2. GUN ANIMATION STOPPER & SOUND LOGIC
-- ==========================================
local SOUND_ID = "rbxassetid://6968135315"
local TARGET_TOOL_NAME = "Gun"
local COOLDOWN_DURATION = 5

local gunSystemEnabled = true
local gunSoundEnabled = true
local lastUnequippedTime = 0

local actionSound = Instance.new("Sound")
actionSound.SoundId = SOUND_ID
actionSound.Volume = 1
actionSound.Parent = SoundService

local function playGunSound()
	if gunSystemEnabled and gunSoundEnabled then
		actionSound:Play()
	end
end

local function bindCharacterGunSystem(character)
	local charHumanoid = character:WaitForChild("Humanoid", 10)
	local animator = charHumanoid and charHumanoid:WaitForChild("Animator", 10)
	lastUnequippedTime = 0

	if animator then
		animator.AnimationPlayed:Connect(function(track)
			if not gunSystemEnabled then return end

			local tool = character:FindFirstChildOfClass("Tool")
			local isHoldingGun = (tool and tool.Name == TARGET_TOOL_NAME)

			local timeSinceUnequip = tick() - lastUnequippedTime
			local withinCooldown = timeSinceUnequip <= COOLDOWN_DURATION

			if isHoldingGun or withinCooldown then
				if track.Priority == Enum.AnimationPriority.Action then
					track:Stop()
				end
			end
		end)
	end

	character.ChildAdded:Connect(function(child)
		if child:IsA("Tool") and child.Name == TARGET_TOOL_NAME then
			playGunSound()
		end
	end)

	character.ChildRemoved:Connect(function(child)
		if child:IsA("Tool") and child.Name == TARGET_TOOL_NAME then
			playGunSound()
			lastUnequippedTime = tick()
		end
	end)
end

if LocalPlayer.Character then
	bindCharacterGunSystem(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(bindCharacterGunSystem)

-- ==========================================
-- 3. FULLBRIGHT / FPS BOOST LIGHTING LOGIC
-- ==========================================
local fpsLightingEnabled = false
local lightingChildConn
local workspaceLightConn

local savedLighting = {
	Technology = Lighting.Technology,
	GlobalShadows = Lighting.GlobalShadows,
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	ExposureCompensation = Lighting.ExposureCompensation,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	FogStart = Lighting.FogStart,
	FogEnd = Lighting.FogEnd,
	FogColor = Lighting.FogColor,
	EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
	EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
}

local function isPostEffect(obj)
	return obj:IsA("Atmosphere")
		or obj:IsA("BloomEffect")
		or obj:IsA("SunRaysEffect")
		or obj:IsA("ColorCorrectionEffect")
		or obj:IsA("DepthOfFieldEffect")
end

local function isLightSource(obj)
	return obj:IsA("PointLight")
		or obj:IsA("SpotLight")
		or obj:IsA("SurfaceLight")
end

local function setFpsLighting(enabled)
	fpsLightingEnabled = enabled

	if lightingChildConn then
		lightingChildConn:Disconnect()
		lightingChildConn = nil
	end
	if workspaceLightConn then
		workspaceLightConn:Disconnect()
		workspaceLightConn = nil
	end

	if enabled then
		for _, v in ipairs(Lighting:GetChildren()) do
			if isPostEffect(v) then
				v:Destroy()
			end
		end

		pcall(function() Lighting.Technology = Enum.Technology.Compatibility end)
		Lighting.GlobalShadows = false
		Lighting.Brightness = 2.12
		Lighting.ClockTime = 14
		Lighting.ExposureCompensation = 0
		Lighting.Ambient = Color3.fromRGB(148, 148, 148)
		Lighting.OutdoorAmbient = Color3.fromRGB(148, 148, 148)
		Lighting.FogStart = 100000
		Lighting.FogEnd = 100000
		Lighting.FogColor = Color3.fromRGB(255, 255, 255)
		Lighting.EnvironmentDiffuseScale = 0
		Lighting.EnvironmentSpecularScale = 0

		pcall(function()
			Lighting.ColorShift_Top = Color3.new(0, 0, 0)
			Lighting.ColorShift_Bottom = Color3.new(0, 0, 0)
		end)

		lightingChildConn = Lighting.ChildAdded:Connect(function(obj)
			if fpsLightingEnabled and isPostEffect(obj) then
				task.wait()
				if obj.Parent then
					obj:Destroy()
				end
			end
		end)

		for _, obj in ipairs(Workspace:GetDescendants()) do
			if isLightSource(obj) then
				obj.Enabled = false
			end
		end

		workspaceLightConn = Workspace.DescendantAdded:Connect(function(obj)
			if fpsLightingEnabled and isLightSource(obj) then
				obj.Enabled = false
			end
		end)
	else
		pcall(function() Lighting.Technology = savedLighting.Technology end)
		Lighting.GlobalShadows = savedLighting.GlobalShadows
		Lighting.Brightness = savedLighting.Brightness
		Lighting.ClockTime = savedLighting.ClockTime
		Lighting.ExposureCompensation = savedLighting.ExposureCompensation
		Lighting.Ambient = savedLighting.Ambient
		Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
		Lighting.FogStart = savedLighting.FogStart
		Lighting.FogEnd = savedLighting.FogEnd
		Lighting.FogColor = savedLighting.FogColor
		Lighting.EnvironmentDiffuseScale = savedLighting.EnvironmentDiffuseScale
		Lighting.EnvironmentSpecularScale = savedLighting.EnvironmentSpecularScale

		for _, obj in ipairs(Workspace:GetDescendants()) do
			if isLightSource(obj) then
				obj.Enabled = true
			end
		end
	end
end

-- ==========================================
-- 4. REMOTE LOADSTRING LOGIC
-- ==========================================
local CNP_PANEL_URL = "https://raw.githubusercontent.com/monsxter/Cnp/refs/heads/main/Painel%20cnp"
local SPEED_GLITCH_URL = "https://raw.githubusercontent.com/monsxter/Speed-glitch-op/refs/heads/main/Speed%20glitch%20monsxter"
local DUSCK_CC_URL = "https://raw.githubusercontent.com/NotSeal99xk/cc-admin-commands/refs/heads/main/DUSCK_CC_COMMANDS_Minimizable-2.lua"
local BOMBA_UNIVERSAL_URL = "https://raw.githubusercontent.com/monsxter/Bomb-monsxter/refs/heads/main/Bomba%20universal"
local AASLAN_CC_URL = "https://raw.githubusercontent.com/aaslan13/p-_-A-_-i-NEL-cc-comands/refs/heads/main/d"

local function runRemoteUrl(url)
	if not url or url == "" then return end
	pcall(function()
		local source = game:HttpGet(url)
		local fn = loadstring(source)
		if fn then
			fn()
		end
	end)
end

-- ==========================================
-- TABS & CONTROLS
-- ==========================================

local MainTab = CreateTab("Main")

MainTab:AddToggle("ShiftLock Offset", shiftLockEnabled, function(enabled)
	shiftLockEnabled = enabled
	if not enabled then
		resetCameraOffset()
	end
end)

MainTab:AddInput("Offset X, Y, Z (1.2, 0.8, 0)", "Set", function(text)
	local x, y, z = text:match("^%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*$")
	if x and y and z then
		shiftOffset = Vector3.new(tonumber(x), tonumber(y), tonumber(z))
		if isShiftLocked and humanoid and shiftLockEnabled then
			humanoid.CameraOffset = shiftOffset
		end
	end
end)

MainTab:AddButton("Reset Offset (0, 0, 0)", function()
	shiftOffset = Vector3.new(0, 0, 0)
	if humanoid then
		humanoid.CameraOffset = normalOffset
	end
end)

local GunTab = CreateTab("Gun")

GunTab:AddToggle("Stop Gun Anims (5s)", gunSystemEnabled, function(enabled)
	gunSystemEnabled = enabled
end)

GunTab:AddToggle("Equip/Unequip Sound", gunSoundEnabled, function(enabled)
	gunSoundEnabled = enabled
end)

GunTab:AddInput("Cooldown Seconds (5)", "Set", function(text)
	local num = tonumber(text)
	if num and num >= 0 then
		COOLDOWN_DURATION = num
	end
end)

GunTab:AddInput("Tool Name (Gun)", "Set", function(text)
	if text and text ~= "" then
		TARGET_TOOL_NAME = text
	end
end)

local VisualsTab = CreateTab("Visuals")

VisualsTab:AddToggle("FPS / Fullbright Mode", fpsLightingEnabled, function(enabled)
	setFpsLighting(enabled)
end)

VisualsTab:AddInput("Brightness (2.12)", "Set", function(text)
	local num = tonumber(text)
	if num then
		Lighting.Brightness = num
	end
end)

local RemoteTab = CreateTab("Remote")

RemoteTab:AddButton("Run Painel CNP", function()
	runRemoteUrl(CNP_PANEL_URL)
end)

RemoteTab:AddButton("Run Speed Glitch Monsxter", function()
	runRemoteUrl(SPEED_GLITCH_URL)
end)

RemoteTab:AddButton("Run DUSCK CC Commands", function()
	runRemoteUrl(DUSCK_CC_URL)
end)

RemoteTab:AddButton("Run Bomba Universal", function()
	runRemoteUrl(BOMBA_UNIVERSAL_URL)
end)

RemoteTab:AddButton("Run Aaslan CC Commands", function()
	runRemoteUrl(AASLAN_CC_URL)
end)

RemoteTab:AddInput("Custom Raw URL...", "Exec", function(text)
	runRemoteUrl(text)
end)

local CreditsTab = CreateTab("Credits")
CreditsTab:AddLabel("who created this panel @monsxterishere")
CreditsTab:AddLabel("Who helped me create it @fluu_ishere")

-- Minimize & Close Controls
local isMinimized = false
local FullSize = UDim2.new(0, 420, 0, 280)
local MinSize = UDim2.new(0, 420, 0, 38)

MinBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		BodyFrame.Visible = false
		Tween(MainFrame, { Size = MinSize }, 0.25)
	else
		Tween(MainFrame, { Size = FullSize }, 0.25).Completed:Wait()
		BodyFrame.Visible = true
	end
end)

CloseBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	TogglePill.Visible = true
end)

TogglePill.MouseButton1Click:Connect(function()
	TogglePill.Visible = false
	MainFrame.Visible = true
end)

-- ==========================================
-- 5. KEY SYSTEM GATE ("geminisodumb")
-- ==========================================
local REQUIRED_KEY = "geminisodumb"
local isUnlocked = false

local KeyFrame = Instance.new("Frame")
KeyFrame.Name = "KeyFrame"
KeyFrame.Size = UDim2.new(0, 320, 0, 175)
KeyFrame.Position = UDim2.new(0.5, -160, 0.5, -87)
KeyFrame.BackgroundColor3 = Color3.fromRGB(70, 175, 255)
KeyFrame.BackgroundTransparency = 0.2
KeyFrame.ClipsDescendants = true
KeyFrame.Parent = ScreenGui
Instance.new("UICorner", KeyFrame).CornerRadius = UDim.new(0, 14)

local KeyStroke = Instance.new("UIStroke")
KeyStroke.Color = Color3.fromRGB(205, 238, 255)
KeyStroke.Thickness = 1.8
KeyStroke.Transparency = 0.2
KeyStroke.Parent = KeyFrame

local KeyGradient = Instance.new("UIGradient")
KeyGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(130, 205, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 115, 205))
})
KeyGradient.Rotation = 45
KeyGradient.Parent = KeyFrame

local KeyHeader = Instance.new("Frame")
KeyHeader.Size = UDim2.new(1, 0, 0, 36)
KeyHeader.BackgroundColor3 = Color3.fromRGB(20, 90, 170)
KeyHeader.BackgroundTransparency = 0.3
KeyHeader.BorderSizePixel = 0
KeyHeader.Parent = KeyFrame
Instance.new("UICorner", KeyHeader).CornerRadius = UDim.new(0, 14)

MakeDraggable(KeyHeader, KeyFrame)

local KeyTitle = Instance.new("TextLabel")
KeyTitle.Size = UDim2.new(1, -20, 1, 0)
KeyTitle.Position = UDim2.new(0, 14, 0, 0)
KeyTitle.BackgroundTransparency = 1
KeyTitle.Text = "✦ MONSXTER KEY SYSTEM"
KeyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyTitle.Font = Enum.Font.GothamBlack
KeyTitle.TextSize = 14
KeyTitle.TextXAlignment = Enum.TextXAlignment.Left
KeyTitle.Parent = KeyHeader

local KeyStatus = Instance.new("TextLabel")
KeyStatus.Size = UDim2.new(1, -24, 0, 22)
KeyStatus.Position = UDim2.new(0, 12, 0, 44)
KeyStatus.BackgroundTransparency = 1
KeyStatus.Text = "Enter key to unlock panel"
KeyStatus.TextColor3 = Color3.fromRGB(225, 242, 255)
KeyStatus.Font = Enum.Font.GothamSemibold
KeyStatus.TextSize = 12
KeyStatus.Parent = KeyFrame

local KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(1, -28, 0, 34)
KeyInput.Position = UDim2.new(0, 14, 0, 72)
KeyInput.BackgroundColor3 = Color3.fromRGB(15, 60, 120)
KeyInput.BackgroundTransparency = 0.35
KeyInput.PlaceholderText = "Enter key here..."
KeyInput.PlaceholderColor3 = Color3.fromRGB(185, 220, 255)
KeyInput.Text = ""
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.Font = Enum.Font.GothamSemibold
KeyInput.TextSize = 13
KeyInput.ClearTextOnFocus = false
KeyInput.Parent = KeyFrame
Instance.new("UICorner", KeyInput).CornerRadius = UDim.new(0, 8)

local SubmitKeyBtn = Instance.new("TextButton")
SubmitKeyBtn.Size = UDim2.new(1, -28, 0, 36)
SubmitKeyBtn.Position = UDim2.new(0, 14, 0, 118)
SubmitKeyBtn.BackgroundColor3 = Color3.fromRGB(40, 130, 220)
SubmitKeyBtn.BackgroundTransparency = 0.15
SubmitKeyBtn.Text = "Unlock Panel"
SubmitKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SubmitKeyBtn.Font = Enum.Font.GothamBold
SubmitKeyBtn.TextSize = 13
SubmitKeyBtn.Parent = KeyFrame
Instance.new("UICorner", SubmitKeyBtn).CornerRadius = UDim.new(0, 8)

local function attemptUnlock()
	if isUnlocked then return end
	local entered = KeyInput.Text:gsub("^%s+", ""):gsub("%s+$", ""):lower()
	if entered == REQUIRED_KEY:lower() then
		isUnlocked = true
		KeyStatus.Text = "Key accepted! Opening panel..."
		KeyStatus.TextColor3 = Color3.fromRGB(120, 255, 160)
		Tween(SubmitKeyBtn, { BackgroundColor3 = Color3.fromRGB(65, 225, 110) }, 0.15)
		task.wait(0.25)
		KeyFrame.Visible = false
		MainFrame.Visible = true
	else
		KeyStatus.Text = "Invalid key (" .. entered .. ")"
		KeyStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
		Tween(SubmitKeyBtn, { BackgroundColor3 = Color3.fromRGB(235, 70, 70) }, 0.15)
		task.wait(0.35)
		Tween(SubmitKeyBtn, { BackgroundColor3 = Color3.fromRGB(40, 130, 220) }, 0.2)
	end
end

SubmitKeyBtn.MouseButton1Click:Connect(attemptUnlock)
KeyInput.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		attemptUnlock()
	end
end)
