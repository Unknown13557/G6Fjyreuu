local UserInputService = game:GetService("UserInputService")
local Players                    = game:GetService("Players")
local Camera                    = workspace.CurrentCamera
local LocalPlayer            = Players.LocalPlayer
local Lighting                  = game:GetService("Lighting")

local PlayerGui        = LocalPlayer:WaitForChild("PlayerGui")
local RunService       = game:GetService("RunService")
local Workspace        = game:GetService("Workspace")
local TweenService     = game:GetService("TweenService")

local RS               = RunService
local WS               = Workspace
local UIS              = UserInputService

local nowe = false

local playerButtons = {}
local selectedButton = nil
local selectedPlayer = nil

local teleportMoveConn = nil
local teleportActive = false

local flySpeed = 100
local speaker = LocalPlayer

local TELEPORT_RATE = 30
local TELEPORT_INTERVAL = 0 / TELEPORT_RATE

local main = Instance.new("ScreenGui")

main.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
main.DisplayOrder = 19000
main.Name = "main"
main.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
main.ResetOnSpawn = false
main.IgnoreGuiInset = true


local Frame                             = Instance.new("Frame")
Frame.Parent                         = main
local LeaveVPortal               = Instance.new("TextButton")
local escape                            = Instance.new("Frame")
local toggle                             = Instance.new("TextButton")
local onof                                = Instance.new("TextButton")
local TextLabel                      = Instance.new("TextLabel")
local plus                                = Instance.new("TextButton")
local speed                             = Instance.new("TextLabel")
local mine                              = Instance.new("TextButton")
local minisizebutton           = Instance.new("TextButton")
local SettingsButton            = Instance.new("TextButton")


Frame.BackgroundColor3 = Color3.fromRGB(163, 255, 137)
Frame.BorderColor3 = Color3.fromRGB(103, 221, 213)
Frame.Position = UDim2.new(0.100320168, 0, 0.379746825, 0)
Frame.Size = UDim2.new(0, 190, 0, 57)

LeaveVPortal.Name = "LeaveVPortal"
LeaveVPortal.Parent = Frame
LeaveVPortal.BackgroundColor3 = Color3.fromRGB(79, 255, 152)
LeaveVPortal.Size = UDim2.new(0, 44, 0, 28)
LeaveVPortal.Font = Enum.Font.SourceSans
LeaveVPortal.Text = "LEAVE"
LeaveVPortal.TextColor3 = Color3.fromRGB(0, 0, 0)
LeaveVPortal.TextSize = 17

escape.Name = "escape"
escape.Parent = Frame
escape.BackgroundColor3 = Color3.fromRGB(242, 60, 255)
escape.Position = UDim2.new(0, 0, 0.50500074, 0)
escape.Size = UDim2.new(0, 44, 0, 28)
escape.BorderSizePixel = 1
escape.BorderColor3 = Color3.fromRGB(0, 0, 0)

toggle.Name = "toggle"
toggle.Parent = escape
toggle.AutoButtonColor = false
toggle.Text = ""
toggle.BackgroundColor3 = Color3.fromRGB(88, 200, 120)
toggle.Size = UDim2.fromOffset(40, 20)
toggle.Position = UDim2.fromOffset(2, 4)
toggle.ZIndex = 2
toggle.ClipsDescendants = true

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(1, 0)
toggleCorner.Parent = toggle

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(235, 235, 235)
toggleStroke.Thickness = 1
toggleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
toggleStroke.Parent = toggle

local flyKnob = Instance.new("TextButton")
flyKnob.Name = "flyKnob"
flyKnob.Parent = toggle
flyKnob.AutoButtonColor = false
flyKnob.Text = ""
flyKnob.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
flyKnob.Size = UDim2.fromOffset(16, 16)
flyKnob.ZIndex = 3

local flyKnobCorner = Instance.new("UICorner")
flyKnobCorner.CornerRadius = UDim.new(1, 0)
flyKnobCorner.Parent = flyKnob

local flyKnobStroke = Instance.new("UIStroke")
flyKnobStroke.Color = Color3.fromRGB(235, 235, 235)
flyKnobStroke.Thickness = 1
flyKnobStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
flyKnobStroke.Parent = flyKnob

flyKnob.Position = UDim2.fromOffset(2, 2)
toggle.BackgroundColor3 = Color3.fromRGB(88,200,120)



onof.Name = "onof"
onof.Parent = Frame
onof.BackgroundColor3 = Color3.fromRGB(255, 249, 74)
onof.Position = UDim2.new(0.701, 0, 0.50500074, 0)
onof.Size = UDim2.new(0, 57, 0, 28)
onof.Font = Enum.Font.SourceSans
onof.Text = "FLY"
onof.TextColor3 = Color3.fromRGB(0, 0, 0)
onof.BorderSizePixel = 1
onof.TextSize = 21
onof.ZIndex = 50

local function pointerPos(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		return Vector2.new(input.Position.X, input.Position.Y)
	end

	if UIS.GetMouseLocation then
		return UIS:GetMouseLocation()
	end
	return Vector2.new(0, 0)
end

local function over(inst, pos)
	local p, s = inst.AbsolutePosition, inst.AbsoluteSize
	return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

local function attachDrag(target, ignoreButton)

local dragging = false
	local dragStart, startPos

	target.Active = true
	target.Draggable = false

	local function clampToViewport(x, y)
		local cam = WS.CurrentCamera
		if not cam then
			return UDim2.fromOffset(x, y)
		end

		local vp = cam.ViewportSize
		local size = target.AbsoluteSize
		local anchor = target.AnchorPoint

		local minX = size.X * anchor.X
		local maxX = vp.X - size.X * (1 - anchor.X)
		local minY = size.Y * anchor.Y
		local maxY = vp.Y - size.Y * (1 - anchor.Y)

		x = math.clamp(x, minX, math.max(minX, maxX))
		y = math.clamp(y, minY, math.max(minY, maxY))

		return UDim2.fromOffset(x, y)
	end

	target.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			if ignoreButton and over(ignoreButton, pointerPos(input)) then
				return
			end

			dragging = true
			dragStart = input.Position
			startPos = target.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	target.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then

			local delta = input.Position - dragStart
			target.Position = clampToViewport(
				startPos.X.Offset + delta.X,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	task.defer(function()
		local abs = target.AbsolutePosition
		target.Position = clampToViewport(abs.X, abs.Y)
	end)

	local function hookViewportChanged()
		local cam = WS.CurrentCamera
		if not cam then return end

		cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if not dragging then
				local abs = target.AbsolutePosition
				target.Position = clampToViewport(abs.X, abs.Y)
			end
		end)
	end

	if WS.CurrentCamera then
		hookViewportChanged()
	end

	WS:GetPropertyChangedSignal("CurrentCamera"):Connect(hookViewportChanged)
end

attachDrag(Frame, onof)








TextLabel.Parent = Frame
TextLabel.BackgroundColor3 = Color3.fromRGB(242, 60, 255)
TextLabel.Position = UDim2.new(0.469327301, 0, 0, 0)
TextLabel.Size = UDim2.new(0, 101, 0, 28)
TextLabel.Font = Enum.Font.SourceSans
TextLabel.Text = "︻デ═一"
TextLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
TextLabel.TextScaled = true
TextLabel.TextSize = 14
TextLabel.TextWrapped = true
	
plus.Name = "plus"
plus.Parent = Frame
plus.BackgroundColor3 = Color3.fromRGB(133, 145, 255)
plus.Position = UDim2.new(0.237, 0, 0, 0)
plus.Size = UDim2.new(0, 44, 0, 28)
plus.Font = Enum.Font.SourceSans
plus.Text = "+"
plus.TextColor3 = Color3.fromRGB(0, 0, 0)
plus.TextScaled = true
plus.TextSize = 17
plus.TextWrapped = true

speed.Name = "speed"
speed.Parent = Frame
speed.BackgroundColor3 = Color3.fromRGB(255, 85, 0)
speed.Position = UDim2.new(0.474, 0, 0.50500074, 0)
speed.Size = UDim2.new(0, 44, 0, 28)
speed.Font = Enum.Font.SourceSans
speed.Text = "100"
speed.TextColor3 = Color3.fromRGB(0, 0, 0)
speed.TextScaled = true
speed.TextSize = 14
speed.TextWrapped = true

mine.Name = "mine"
mine.Parent = Frame
mine.BackgroundColor3 = Color3.fromRGB(123, 255, 247)
mine.Position = UDim2.new(0.237, 0, 0.50500074, 0)
mine.Size = UDim2.new(0, 44, 0, 28)
mine.Font = Enum.Font.SourceSans
mine.Text = "-"
mine.TextColor3 = Color3.fromRGB(0, 0, 0)
mine.TextScaled = true
mine.TextSize = 17
mine.TextWrapped = true

local FlyUpDownGui = Instance.new("ScreenGui")
FlyUpDownGui.Name = "FlyUpDownGui"
FlyUpDownGui.ResetOnSpawn = false
FlyUpDownGui.IgnoreGuiInset = true
FlyUpDownGui.DisplayOrder = main.DisplayOrder + 1
FlyUpDownGui.Enabled = false
FlyUpDownGui.Parent = PlayerGui

local FlyUpDownFrame = Instance.new("Frame")
FlyUpDownFrame.Name = "FlyUpDownFrame"
FlyUpDownFrame.Parent = FlyUpDownGui
FlyUpDownFrame.AnchorPoint = Vector2.new(1, 1)
FlyUpDownFrame.Size = UDim2.fromOffset(78, 76.1)
FlyUpDownFrame.Position = UDim2.new(1, -21, 1, -17)
FlyUpDownFrame.BackgroundTransparency = 1
FlyUpDownFrame.BorderSizePixel = 0

local flyUpBtn = Instance.new("TextButton")
flyUpBtn.Name = "FlyUpBtn"
flyUpBtn.Parent = FlyUpDownFrame
flyUpBtn.Size = UDim2.new(1, 0, 0, 38)
flyUpBtn.Position = UDim2.fromOffset(0, 0)
flyUpBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
flyUpBtn.BackgroundTransparency = 0.5
flyUpBtn.BorderSizePixel = 0
flyUpBtn.Text = "UP"
flyUpBtn.TextColor3 = Color3.fromRGB(225, 225, 225)
flyUpBtn.TextTransparency = 0.1
flyUpBtn.Font = Enum.Font.GothamBold
flyUpBtn.TextSize = 14

local flyUpCorner = Instance.new("UICorner")
flyUpCorner.CornerRadius = UDim.new(0, 2)
flyUpCorner.Parent = flyUpBtn

local flyUpStroke = Instance.new("UIStroke")
flyUpStroke.Parent = flyUpBtn
flyUpStroke.Color = Color3.fromRGB(210, 210, 210)
flyUpStroke.Thickness = 1
flyUpStroke.Transparency = 0.25
flyUpStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local flyDownBtn = Instance.new("TextButton")
flyDownBtn.Name = "FlyDownBtn"
flyDownBtn.Parent = FlyUpDownFrame
flyDownBtn.Size = UDim2.new(1, 0, 0, 38)
flyDownBtn.Position = UDim2.fromOffset(0, 38.1)
flyDownBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
flyDownBtn.BackgroundTransparency = 0.5
flyDownBtn.BorderSizePixel = 0
flyDownBtn.Text = "DOWN"
flyDownBtn.TextColor3 = Color3.fromRGB(225, 225, 225)
flyDownBtn.TextTransparency = 0.1
flyDownBtn.Font = Enum.Font.GothamBold
flyDownBtn.TextSize = 14

local flyDownCorner = Instance.new("UICorner")
flyDownCorner.CornerRadius = UDim.new(0, 2)
flyDownCorner.Parent = flyDownBtn

local flyDownStroke = Instance.new("UIStroke")
flyDownStroke.Parent = flyDownBtn
flyDownStroke.Color = Color3.fromRGB(210, 210, 210)
flyDownStroke.Thickness = 1
flyDownStroke.Transparency = 0.25
flyDownStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local flyVerticalDir = 0
local function setFlyVerticalDir(dir)
	flyVerticalDir = dir
end

local function setFlyUpDownVisible(visible)
	if FlyUpDownGui then
		FlyUpDownGui.Enabled = (visible == true)
	end
	if not visible then
		flyVerticalDir = 0
	end
end

flyUpBtn.MouseButton1Down:Connect(function() setFlyVerticalDir(1) end)
flyUpBtn.MouseButton1Up:Connect(function() if flyVerticalDir == 1 then setFlyVerticalDir(0) end end)
flyUpBtn.MouseLeave:Connect(function() if flyVerticalDir == 1 then setFlyVerticalDir(0) end end)

flyDownBtn.MouseButton1Down:Connect(function() setFlyVerticalDir(-1) end)
flyDownBtn.MouseButton1Up:Connect(function() if flyVerticalDir == -1 then setFlyVerticalDir(0) end end)
flyDownBtn.MouseLeave:Connect(function() if flyVerticalDir == -1 then setFlyVerticalDir(0) end end)

UIS.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or not nowe then return end
	if input.KeyCode == Enum.KeyCode.E then setFlyVerticalDir(1) end
	if input.KeyCode == Enum.KeyCode.Q then setFlyVerticalDir(-1) end
end)

UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.E and flyVerticalDir == 1 then setFlyVerticalDir(0) end
	if input.KeyCode == Enum.KeyCode.Q and flyVerticalDir == -1 then setFlyVerticalDir(0) end
end)



minisizebutton.Name = "Close"
minisizebutton.Parent = Frame
minisizebutton.BackgroundColor3 = Color3.fromRGB(225, 25, 0)
minisizebutton.Font = Enum.Font.SourceSans
minisizebutton.Size = UDim2.new(0, 44, 0, 28)
minisizebutton.Text = "-"
minisizebutton.TextSize = 30
minisizebutton.Position =  UDim2.new(0, 0, -0.99000, 27)


SettingsButton.Name = "SettingButton"
SettingsButton.Parent = Frame
SettingsButton.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
SettingsButton.Font = Enum.Font.SourceSans
SettingsButton.Size = UDim2.new(0, 44, 0, 28)
SettingsButton.TextColor3 = Color3.fromRGB(20, 20, 20)
SettingsButton.Text = "⚙"
SettingsButton.TextSize = 23
SettingsButton.Position = UDim2.new(0, 45, -0.99000, 27)


local SettingsGui = Instance.new("ScreenGui")
SettingsGui.Name = "SettingsGui"
SettingsGui.Parent = LocalPlayer.PlayerGui
SettingsGui.IgnoreGuiInset = true
SettingsGui.DisplayOrder = main.DisplayOrder + 5
SettingsGui.Enabled = false
SettingsGui.ResetOnSpawn = false



local DragFrame = Instance.new("Frame")
DragFrame.Parent = SettingsGui
DragFrame.Name = "DragFrame"



DragFrame.BackgroundColor3 = Color3.fromRGB(255,255,255)
DragFrame.BackgroundTransparency = 0.8
DragFrame.BorderSizePixel = 0
DragFrame.Active = true

local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim.new(0, 8)
dragCorner.Parent = DragFrame

local dragStroke = Instance.new("UIStroke")
dragStroke.Parent = DragFrame
dragStroke.Color = Color3.fromRGB(255, 255, 255)
dragStroke.Thickness = 1.5
dragStroke.Transparency = 0
dragStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

DragFrame:GetPropertyChangedSignal("Position"):Connect(function()
end)


local PAD = {
	L = 10,
	R = 10,
	T = 35,
	B = 10
}

local padding = Instance.new("UIPadding")
padding.Parent = DragFrame
padding.PaddingLeft   = UDim.new(0, PAD.L)
padding.PaddingRight  = UDim.new(0, PAD.R)
padding.PaddingTop    = UDim.new(0, PAD.T)
padding.PaddingBottom = UDim.new(0, PAD.B)

local SettingsFrame = Instance.new("Frame")
SettingsFrame.Parent = DragFrame
SettingsFrame.Size = UDim2.fromOffset(220, 160)
SettingsFrame.AnchorPoint = Vector2.new(0, 0)

SettingsFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
SettingsFrame.BorderSizePixel = 0
SettingsFrame.AutomaticSize = Enum.AutomaticSize.None

Instance.new("UICorner", SettingsFrame).CornerRadius = UDim.new(0,8)


DragFrame.Size = UDim2.fromOffset(
	SettingsFrame.Size.X.Offset + PAD.L + PAD.R,
	SettingsFrame.Size.Y.Offset + PAD.T + PAD.B
)

task.defer(function()
	DragFrame.AnchorPoint = Vector2.new(1, 0)
	DragFrame.Position = UDim2.new(1, 0, 0, 10)
end)


DragFrame.ZIndex = SettingsFrame.ZIndex - 1
attachDrag(DragFrame, nil)


local Scroll = Instance.new("ScrollingFrame")
Scroll.Name = "Scroll"
Scroll.Parent = SettingsFrame
Scroll.Position = UDim2.new(0, 4, 0, 4)
Scroll.Size     = UDim2.new(1, -8, 1, -8)

Scroll.CanvasSize = UDim2.new(0,0,0,0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.ScrollBarThickness = 3
Scroll.VerticalScrollBarInset = Enum.ScrollBarInset.Always
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ZIndex = 1
Scroll.ScrollingDirection = Enum.ScrollingDirection.Y


local listLayout = Instance.new("UIListLayout")
listLayout.Parent = Scroll
listLayout.FillDirection = Enum.FillDirection.Vertical
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder



local UpdateController = {}

UpdateController.Character = nil
UpdateController.Humanoid = nil
UpdateController.HRP = nil



local function BindCharacter(char)

	UpdateController.Character = char

	task.spawn(function()

		local hum = char:WaitForChild("Humanoid")
		local hrp = char:WaitForChild("HumanoidRootPart")

		if UpdateController.Character ~= char then
			return
		end

		UpdateController.Humanoid = hum
		UpdateController.HRP = hrp

	end)

end

if LocalPlayer.Character then
	BindCharacter(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(BindCharacter)



UpdateController.HeartbeatParallel = {}
UpdateController.RenderParallel = {}

UpdateController.HeartbeatList = {}
UpdateController.RenderList = {}

UpdateController.HeartbeatOverrideStack = {}
UpdateController.RenderOverrideStack = {}

UpdateController.Events = {}

UpdateController.HBConn = nil
UpdateController.RSConn = nil


function UpdateController:On(eventName,callback)

	self.Events[eventName] = self.Events[eventName] or {}

	local connection = {Callback = callback}

	table.insert(self.Events[eventName],connection)

	function connection:Disconnect()

		local list = UpdateController.Events[eventName]
		if not list then return end

		for i,v in ipairs(list) do
			if v == connection then
				table.remove(list,i)
				break
			end
		end

	end

	return connection

end

function UpdateController:Emit(eventName,data)

	local listeners = self.Events[eventName]
	if not listeners then return end

	for i=1,#listeners do
		listeners[i].Callback(data)
	end

end



local function RemoveFromList(list,name)

	for i=#list,1,-1 do
		if list[i].Name == name then
			table.remove(list,i)
		end
	end

end



local function InsertOverride(stack,config)

	local pr = config.Priority or 0

	for i = #stack,1,-1 do

		local other = stack[i]
		local opr = other.Priority or 0

		if pr >= opr then
			table.insert(stack,i+1,config)
			return
		end

	end

	table.insert(stack,1,config)

end


function UpdateController:ForceDisable(name)

	self.HeartbeatParallel[name] = nil
	self.RenderParallel[name] = nil

	RemoveFromList(self.HeartbeatList,name)
	RemoveFromList(self.RenderList,name)

	RemoveFromList(self.HeartbeatOverrideStack,name)
	RemoveFromList(self.RenderOverrideStack,name)

	self:Emit("ForceDisable",name)

end


function UpdateController:Start()

	if not self.HBConn then

		self.HBConn = RunService.Heartbeat:Connect(function(dt)

			local char = self.Character
			local hum = self.Humanoid
			local hrp = self.HRP

			if not char or not hum or not hrp then return end
			if hum.Health <= 0 then return end

			for i=1,#self.HeartbeatList do

				local data = self.HeartbeatList[i]

				local ok,err = pcall(function()
					data.Callback(dt,char,hum,hrp)
				end)

				if not ok then
					warn("[HB ERROR]",data.Name,err)
				end

			end

			local top = self.HeartbeatOverrideStack[#self.HeartbeatOverrideStack]

			if top then

				local ok,err = pcall(function()
					top.Callback(dt,char,hum,hrp)
				end)

				if not ok then
					warn("[HB OVERRIDE ERROR]",top.Name,err)
				end

			end

		end)

	end

	if not self.RSConn then

		self.RSConn = RunService.RenderStepped:Connect(function(dt)

			local char = self.Character
			local hum = self.Humanoid
			local hrp = self.HRP

			if not char or not hum or not hrp then return end
			if hum.Health <= 0 then return end

			for i=1,#self.RenderList do

				local data = self.RenderList[i]

				local ok,err = pcall(function()
					data.Callback(dt,char,hum,hrp)
				end)

				if not ok then
					warn("[RS ERROR]",data.Name,err)
				end

			end

			local top = self.RenderOverrideStack[#self.RenderOverrideStack]

			if top then

				local ok,err = pcall(function()
					top.Callback(dt,char,hum,hrp)
				end)

				if not ok then
					warn("[RS OVERRIDE ERROR]",top.Name,err)
				end

			end

		end)

	end

end

function UpdateController:AddHeartbeat(name,config)

	if self.HeartbeatParallel[name] then return end

	config.Name = name

	self.HeartbeatParallel[name] = config
	table.insert(self.HeartbeatList,config)

	self:Start()

end

function UpdateController:AddRender(name,config)

	if self.RenderParallel[name] then return end

	config.Name = name

	self.RenderParallel[name] = config
	table.insert(self.RenderList,config)

	self:Start()

end

function UpdateController:PushHeartbeatOverride(name,config)

	RemoveFromList(self.HeartbeatOverrideStack,name)

	config.Name = name
	InsertOverride(self.HeartbeatOverrideStack,config)

	self:Start()

end

function UpdateController:PushRenderOverride(name,config)

	RemoveFromList(self.RenderOverrideStack,name)

	config.Name = name
	InsertOverride(self.RenderOverrideStack,config)

	self:Start()

end



function UpdateController:Shutdown()

	if self.HBConn then
		self.HBConn:Disconnect()
		self.HBConn = nil
	end

	if self.RSConn then
		self.RSConn:Disconnect()
		self.RSConn = nil
	end

	table.clear(self.HeartbeatParallel)
	table.clear(self.RenderParallel)

	table.clear(self.HeartbeatList)
	table.clear(self.RenderList)

	table.clear(self.HeartbeatOverrideStack)
	table.clear(self.RenderOverrideStack)

end


local function SetSlotState(slot,state)

	slot.State = state

	if state then
		slot.Pill.BackgroundColor3 = Color3.fromRGB(120,200,120)
		slot.SlotKnob.Position = UDim2.fromOffset(20,2)
	else
		slot.Pill.BackgroundColor3 = Color3.fromRGB(80,80,80)
		slot.SlotKnob.Position = UDim2.fromOffset(2,2)
	end

end



local function BindSlot(slot,config)

	local name = config.Name
	local type = config.Type

	slot.State = config.Default or false
	SetSlotState(slot,slot.State)

	

	local function Enable()

		if type == "HeartbeatParallel" then
			UpdateController:AddHeartbeat(name,config)

		elseif type == "RenderParallel" then
			UpdateController:AddRender(name,config)

		elseif type == "HeartbeatOverride" then
			UpdateController:PushHeartbeatOverride(name,config)

		elseif type == "RenderOverride" then
			UpdateController:PushRenderOverride(name,config)
		end

	end

	

	local function Disable()
		UpdateController:ForceDisable(name)
	end

	

	if slot.State then
		Enable()
	end

	

	slot.Pill.MouseButton1Click:Connect(function()

		slot.State = not slot.State
		SetSlotState(slot,slot.State)

		if slot.State then
			Enable()
		else
			Disable()
		end

	end)

	

	UpdateController:On("ForceDisable",function(disabledName)

		if disabledName == name then
			if slot.State then
				SetSlotState(slot,false)
			end
		end

	end)

end



local lastApplyTime = 0
local APPLY_INTERVAL = 1/60

local noclipUsers = 0

local sharedNoclipConn = nil
local flyNoclipConn = nil

local flyHasNoclipPriority = false

local function applyNoclipOnce()

	local now = os.clock()

	if now - lastApplyTime < APPLY_INTERVAL then
		return
	end

	lastApplyTime = now

	local char = LocalPlayer.Character
	if not char then return end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if part.CanCollide then
				part.CanCollide = false
			end
		end
	end

end

local function restoreCollision()

	lastApplyTime = 0

	local char = LocalPlayer.Character
	if not char then return end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if not part.CanCollide then
				part.CanCollide = true
			end
		end
	end

end

local function startSharedNoclip()

	if sharedNoclipConn then return end

	applyNoclipOnce()

	sharedNoclipConn =
	RunService.Heartbeat:Connect(function()
		applyNoclipOnce()
	end)

end

local function stopSharedNoclip()

	if sharedNoclipConn then
		sharedNoclipConn:Disconnect()
		sharedNoclipConn = nil
	end

	if not flyHasNoclipPriority then
		restoreCollision()
	end

end

local function addNoclipUser()

	noclipUsers += 1

	if noclipUsers == 1 then
		startSharedNoclip()
	end

end

local function removeNoclipUser()

	noclipUsers = math.max(0, noclipUsers - 1)

	if noclipUsers == 0 then
		stopSharedNoclip()
	end

end

local function forceResetSharedNoclip()

	noclipUsers = 0
	lastApplyTime = 0

	if sharedNoclipConn then
		sharedNoclipConn:Disconnect()
		sharedNoclipConn = nil
	end

	if not flyHasNoclipPriority then
		restoreCollision()
	end

end

local function updateFlyNoclip(state)

	if state then

		if flyNoclipConn then return end

		flyHasNoclipPriority = true

		applyNoclipOnce()

		flyNoclipConn =
		RunService.Heartbeat:Connect(function()
			applyNoclipOnce()
		end)

	else

		if flyNoclipConn then
			flyNoclipConn:Disconnect()
			flyNoclipConn = nil
		end

		flyHasNoclipPriority = false

		lastApplyTime = 0

		if noclipUsers == 0 then
			restoreCollision()
		else
			startSharedNoclip()
		end

	end

end


local Slots = {}

for i = 1, 10 do

	local slot = Instance.new("Frame")
	slot.Name = "Slot"..i
	slot.Parent = Scroll
	slot.BackgroundColor3 = Color3.fromRGB(60,60,60)
	slot.BorderSizePixel = 0
	slot.Size = UDim2.new(1, -2, 0, 35)
	slot.LayoutOrder = i
	slot.ClipsDescendants = true

	Instance.new("UICorner", slot).CornerRadius = UDim.new(0,8)

	local content = Instance.new("Frame")
	content.Parent = slot
	content.BackgroundTransparency = 1
	content.Size = UDim2.new(1, -12, 1, 0)
	content.Position = UDim2.fromOffset(6, 0)

	local label = Instance.new("TextLabel")
	label.Parent = content
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.7, 1)
	label.Font = Enum.Font.SourceSansBold
	label.TextSize = 18
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = Color3.fromRGB(220,220,220)
	label.Text = "Slot "..i

	local pill = Instance.new("TextButton")
	pill.Parent = content
	pill.Size = UDim2.fromOffset(36, 18)
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.Position = UDim2.fromScale(1, 0.5)
	pill.BackgroundColor3 = Color3.fromRGB(80,80,80)
	pill.Text = ""
	pill.AutoButtonColor = false
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Parent = pill
	knob.Size = UDim2.fromOffset(14, 14)
	knob.Position = UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = Color3.fromRGB(220,220,220)
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	Slots[i] = {
		Frame = slot,
		Label = label,
		Pill = pill,
		SlotKnob = knob,
		State = false
	}

end




local onofDefaultTextColor = onof.TextColor3
local onofDefaultBG        = onof.BackgroundColor3
local onofDefaultText      = onof.Text

local flyRainbowConn
local flyHueTime = 0
local function startFlyVisuals()
	onof.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	onof.TextStrokeTransparency = 1
	if flyRainbowConn then flyRainbowConn:Disconnect() end
	flyRainbowConn = RS.RenderStepped:Connect(function(dt)
		flyHueTime += dt
		local hue = (flyHueTime * 0.25) % 1
		onof.TextColor3 = Color3.fromHSV(hue, 1, 1)
	end)
end

local function stopFlyVisuals()
	if flyRainbowConn then
		flyRainbowConn:Disconnect()
		flyRainbowConn = nil
	end

	onof.BackgroundColor3 = onofDefaultBG
	onof.TextColor3       = onofDefaultTextColor
	onof.Text             = onofDefaultText
	onof.TextStrokeTransparency = 1
end

local tpwalking = false
local tpGen = 0

local flyStepConn = nil
local flyStepAccum = 0
local flyStepInterval = 0.05
local savedAnimateEnabled = true
local flyUsingNoclip = false
local flyToggleDebounce = false
local flyCharAddedConn = nil

local flyFloorPart = nil
local flyFloorOffset = 3.2
local flyFloorLockedY = nil

local function ensureFlyFloor(hrp)
	if not hrp then return nil end
	if flyFloorPart and flyFloorPart.Parent then
		return flyFloorPart
	end

	local part = Instance.new("Part")
	part.Name = "FlyVirtualFloor"
	part.Size = Vector3.new(10, 1, 10)
	part.Anchored = true
	part.CanCollide = true
	part.Transparency = 1
	part.Parent = workspace.Terrain

	flyFloorPart = part
	return part
end

local function destroyFlyFloor()
	flyFloorLockedY = nil
	if flyFloorPart then
		flyFloorPart:Destroy()
		flyFloorPart = nil
	end
end

local function updateFlyFloor(hrp, verticalDir)
	local part = ensureFlyFloor(hrp)
	if not part or not hrp then return end

	local pos = hrp.Position
	local desiredY = pos.Y - flyFloorOffset

	if flyFloorLockedY == nil then
		flyFloorLockedY = desiredY
	elseif verticalDir ~= 0 then
		flyFloorLockedY = desiredY
	elseif pos.Y < flyFloorLockedY + (part.Size.Y * 0.5) then
		flyFloorLockedY = math.min(flyFloorLockedY, desiredY)
	end

	part.CFrame = CFrame.new(
		pos.X,
		flyFloorLockedY - (part.Size.Y * 0.5),
		pos.Z
	)
end

local function setFlyNoclipPriority(enabled)
	if enabled then
		flyHasNoclipPriority = true
		if not flyUsingNoclip then
			flyUsingNoclip = true
			addNoclipUser()
		end
		if not flyNoclipConn then
			applyNoclipOnce()
			flyNoclipConn = RunService.Heartbeat:Connect(function()
				applyNoclipOnce()
			end)
		end
	else
		if flyNoclipConn then
			flyNoclipConn:Disconnect()
			flyNoclipConn = nil
		end
		flyHasNoclipPriority = false
		if flyUsingNoclip then
			flyUsingNoclip = false
			removeNoclipUser()
		end
	end
end

local function setFlyAnimateLock(char, hum, locked)
	if not char then return end
	local animScript = char:FindFirstChild("Animate")
	if locked then
		if animScript and animScript:IsA("LuaSourceContainer") then
			savedAnimateEnabled = animScript.Enabled
			animScript.Enabled = false
		end
		if hum then
			local animator = hum:FindFirstChildOfClass("Animator")
			if animator then
				for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
					t:Stop(0)
				end
			end
		end
	else
		if animScript and animScript:IsA("LuaSourceContainer") then
			animScript.Enabled = savedAnimateEnabled
		end
	end
end

local function stopFlyLoop()
	if flyStepConn then
		flyStepConn:Disconnect()
		flyStepConn = nil
	end
	if flyCharAddedConn then
		flyCharAddedConn:Disconnect()
		flyCharAddedConn = nil
	end
	flyVerticalDir = 0
	flyStepAccum = 0
	destroyFlyFloor()
	setFlyUpDownVisible(false)
end

local function startFlyLoop()
	if flyStepConn then return end
	flyStepAccum = flyStepInterval
	flyFloorLockedY = nil
	local initChar = LocalPlayer.Character
	local initHRP = initChar and initChar:FindFirstChild("HumanoidRootPart")
	if initHRP then
		ensureFlyFloor(initHRP)
	end
	setFlyUpDownVisible(true)

	if not flyCharAddedConn then
		flyCharAddedConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
			if not nowe then return end
			local hum = newChar:WaitForChild("Humanoid", 10)
			local hrp = newChar:WaitForChild("HumanoidRootPart", 10)
			if not nowe or not hum or not hrp then return end
			hum.PlatformStand = false
			hrp.Anchored = false
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			flyFloorLockedY = nil
			ensureFlyFloor(hrp)
			setFlyNoclipPriority(true)
			setFlyAnimateLock(newChar, hum, true)
		end)
	end

	flyStepConn = RunService.Heartbeat:Connect(function(dt)
		if not nowe then return end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not char or not char.Parent or not hum or not hrp or not hrp.Parent or hum.Health <= 0 then
			return
		end

		updateFlyFloor(hrp, flyVerticalDir)

		local moveDir = hum.MoveDirection
		local dir = Vector3.new(moveDir.X, 0, moveDir.Z)
		if flyVerticalDir ~= 0 then
			dir += Vector3.new(0, flyVerticalDir, 0)
		end

		if dir.Magnitude > 0 then
			dir = dir.Unit
			flyStepAccum += dt
			if flyStepAccum >= flyStepInterval then
				local delta = math.min(flyStepAccum, 0.2)
				flyStepAccum = 0

				local step = math.min((tonumber(flySpeed) or 3) * delta, 10)
				local nextPos = hrp.Position + dir * step
				local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
				local lookPos = nextPos + (flatDir.Magnitude > 0.05 and flatDir or hrp.CFrame.LookVector)
				char:PivotTo(CFrame.lookAt(nextPos, lookPos))
			end
		else
			flyStepAccum = flyStepInterval
		end

		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
	end)
end

local function forceUnlockHumanoid(hum)
	if not hum then return end
	pcall(function()
		hum.PlatformStand = false
		hum.Sit = false
		hum.AutoRotate = true
		for _, state in ipairs(Enum.HumanoidStateType:GetEnumItems()) do
			pcall(function()
				hum:SetStateEnabled(state, true)
			end)
		end
		if hum.UseJumpPower then
			if hum.JumpPower <= 0 then hum.JumpPower = 50 end
		else
			if hum.JumpHeight <= 0 then hum.JumpHeight = 7.2 end
		end
		if hum.Health > 0 then
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
	end)
end

local function forceResetCharacter(char)
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	pcall(function()
		hum.Health = 0
		hum:ChangeState(Enum.HumanoidStateType.Dead)
	end)
	task.delay(0.25, function()
		if char.Parent and hum.Parent and hum.Health > 0 then
			pcall(function()
				char:BreakJoints()
			end)
		end
	end)
end

onof.MouseButton1Down:Connect(function()
	if flyToggleDebounce then return end
	flyToggleDebounce = true
	task.delay(0.12, function()
		flyToggleDebounce = false
	end)

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not hrp then return end

	if nowe == true then
		nowe = false
		stopFlyVisuals()
		stopFlyLoop()
		tpwalking = false
		tpGen = tpGen + 1
		setFlyNoclipPriority(false)
		setFlyAnimateLock(char, hum, false)

		pcall(function()
			hrp.Anchored = false
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end)
		forceUnlockHumanoid(hum)
	else
		nowe = true
		hum.PlatformStand = false
		hrp.Anchored = false
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		startFlyVisuals()
		setFlyNoclipPriority(true)
		setFlyAnimateLock(char, hum, true)
		startFlyLoop()
	end
end)

local function syncFlySpeedText()
	speed.Text = tostring(flySpeed)
end

syncFlySpeedText()

plus.MouseButton1Down:Connect(function()
	flySpeed = math.clamp((tonumber(flySpeed) or 3) + 10, 1, 10000)
	syncFlySpeedText()
end)

mine.MouseButton1Down:Connect(function()
	flySpeed = math.clamp((tonumber(flySpeed) or 3) - 10, 1, 10000)
	syncFlySpeedText()
end)



local yTeleportBox
local spTeleportBox

pcall(function()

local TeleportY= Slots[8]
TeleportY.Label.Text = "Y Teleport"
TeleportY.Frame.ClipsDescendants = true

local rowTeleportY = Instance.new("Frame")
rowTeleportY.Parent = TeleportY.Frame
rowTeleportY.Size = UDim2.new(1,-12,1,-8)
rowTeleportY.Position = UDim2.fromOffset(4,4)
rowTeleportY.BackgroundTransparency = 1
rowTeleportY.ZIndex = 20

local layoutTeleportY = Instance.new("UIListLayout")
layoutTeleportY.Parent = rowTeleportY
layoutTeleportY.FillDirection = Enum.FillDirection.Horizontal
layoutTeleportY.VerticalAlignment = Enum.VerticalAlignment.Center
layoutTeleportY.Padding = UDim.new(0,4)

local MIN_INPUT_TARGET_VALUE = -1000
local MAX_INPUT_TARGET_VALUE = 50000000

local MIN_SPEED_VALUE = 1
local MAX_SPEED_VALUE = 10000

yTeleportBox = Instance.new("TextBox")
yTeleportBox.Parent = rowTeleportY
yTeleportBox.Size = UDim2.fromOffset(97,28)
yTeleportBox.Text = "5000000"
yTeleportBox.PlaceholderText = "Y"
yTeleportBox.ClearTextOnFocus = false
yTeleportBox.Font = Enum.Font.SourceSansBold
yTeleportBox.TextSize = 14
yTeleportBox.TextColor3 = Color3.fromRGB(230,230,230)
yTeleportBox.BackgroundColor3 = Color3.fromRGB(40,40,40)
yTeleportBox.BorderSizePixel = 0
yTeleportBox.ZIndex = 21
Instance.new("UICorner",yTeleportBox).CornerRadius = UDim.new(0,6)

spTeleportBox = Instance.new("TextBox")
spTeleportBox.Parent = rowTeleportY
spTeleportBox.Size = UDim2.fromOffset(97,28)
spTeleportBox.Text = "500"
spTeleportBox.PlaceholderText = "Speed"
spTeleportBox.ClearTextOnFocus = false
spTeleportBox.Font = Enum.Font.SourceSansBold
spTeleportBox.TextSize = 14
spTeleportBox.TextColor3 = Color3.fromRGB(230,230,230)
spTeleportBox.BackgroundColor3 = Color3.fromRGB(40,40,40)
spTeleportBox.BorderSizePixel = 0
spTeleportBox.ZIndex = 21
Instance.new("UICorner",spTeleportBox).CornerRadius = UDim.new(0,6)

local function filterNumber(text)
	text = text:gsub("[^%d%-]","")
	if text == "" then return "" end
	local num = tonumber(text)
	if not num then return "" end
	return tostring(num)
end

yTeleportBox:GetPropertyChangedSignal("Text"):Connect(function()
	local filtered = filterNumber(yTeleportBox.Text)
	if filtered ~= yTeleportBox.Text then
		yTeleportBox.Text = filtered
	end
	local num = tonumber(filtered)
	if num then
		num = math.clamp(num,MIN_INPUT_TARGET_VALUE,MAX_INPUT_TARGET_VALUE)
		yTeleportBox.Text = tostring(num)
	end
end)

spTeleportBox:GetPropertyChangedSignal("Text"):Connect(function()
	local filtered = filterNumber(spTeleportBox.Text)
	if filtered ~= spTeleportBox.Text then
		spTeleportBox.Text = filtered
	end
	local num = tonumber(filtered)
	if num then
		num = math.clamp(num,MIN_SPEED_VALUE,MAX_SPEED_VALUE)
		spTeleportBox.Text = tostring(num)
	end
end)

end)

pcall(function()

local RANGE_XZ = 700
local BASE_Y = 100000
local STEP_Y = 10000
local MAX_Y = 200000

local function inVPortalZone(pos)
	if math.abs(pos.X) > RANGE_XZ then return false end
	if math.abs(pos.Z) > RANGE_XZ then return false end

	if pos.Y < BASE_Y or pos.Y > MAX_Y then
		return false
	end

	return true
end

local function getSnapY(y)
	local level = math.floor((y - BASE_Y) / STEP_Y + 0.5)
	local snapped = BASE_Y + level * STEP_Y

	return snapped + 200
end

LeaveVPortal.MouseButton1Click:Connect(function()
	local char = LocalPlayer.Character
	if not char then return end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local pos = hrp.Position

	if not inVPortalZone(pos) then
		return
	end

	local targetY = getSnapY(pos.Y)

	hrp.CFrame = CFrame.new(0, targetY, 0)
end)


end)

local destroyEscapeSystem
local EscapeStop
local EscapeStart

local ESCAPE_HP_LOW = 40
local ESCAPE_HP_HIGH = 80

local escapeEnabled = false
local escapeActive = false
local escapeDebounce = false
local escapeConn = nil

pcall(function()

local function readEscapeConfig()
	local y = tonumber(yTeleportBox.Text)
	local sp = tonumber(spTeleportBox.Text)
	return y or 500000, sp or 450
end

local function getHealthPercent()
	local char = LocalPlayer.Character
	if not char then return 100 end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.MaxHealth <= 0 then
		return 100
	end

	return (hum.Health / hum.MaxHealth) * 100
end

EscapeStop = function()
	if escapeConn then
		escapeConn:Disconnect()
		escapeConn = nil
	end
end

EscapeStart = function()
	if escapeConn then return end

	-- Sử dụng Heartbeat thay cho RenderStepped để xử lý vật lý mượt mà hơn
	escapeConn = RunService.Heartbeat:Connect(function(dt)
		if not escapeEnabled or not escapeActive then return end

		local char = LocalPlayer.Character
		if not char then return end

		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		local targetY, speed = readEscapeConfig()
		local currentPos = hrp.Position

		local hp = getHealthPercent()
		if hp > ESCAPE_HP_HIGH then
			escapeActive = false
			EscapeStop()
			return
		end

		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero

		if currentPos.Y < targetY then
			local nextY = currentPos.Y + (speed * dt)
			
			if nextY > targetY then
				nextY = targetY
			end
			
			hrp.CFrame = CFrame.new(currentPos.X, nextY, currentPos.Z)
		else
			hrp.CFrame = CFrame.new(currentPos.X, targetY, currentPos.Z)
		end
	end)
end

RunService.Heartbeat:Connect(function()
	if not escapeEnabled then return end

	local hp = getHealthPercent()

	if hp < ESCAPE_HP_LOW then
		if not escapeActive then
			escapeActive = true
			EscapeStart()
		end
	end
end)

local function syncEscapeUI(state)
	if state then
		toggle.BackgroundColor3 = Color3.fromRGB(88,200,120)
		flyKnob:TweenPosition(
			UDim2.fromOffset(22,2),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.15,
			true
		)
	else
		toggle.BackgroundColor3 = Color3.fromRGB(220,50,50)
		flyKnob:TweenPosition(
			UDim2.fromOffset(2,2),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.15,
			true
		)
	end
end

local function toggleEscape()
	if escapeDebounce then return end
	escapeDebounce = true

	task.delay(0.15,function()
		escapeDebounce = false
	end)

	escapeEnabled = not escapeEnabled
	syncEscapeUI(escapeEnabled)

	if not escapeEnabled then
		escapeActive = false
		EscapeStop()
	else
		local hp = getHealthPercent()
		if hp < ESCAPE_HP_LOW then
			escapeActive = true
			EscapeStart()
		end
	end
end

toggle.Activated:Connect(toggleEscape)
flyKnob.Activated:Connect(toggleEscape)

escapeEnabled = false
syncEscapeUI(false)

LocalPlayer.CharacterAdded:Connect(function()
	EscapeStop()
	if escapeActive then
		EscapeStart()
	end
end)

destroyEscapeSystem = function()
	escapeEnabled = false
	escapeActive = false
	if escapeConn then
		escapeConn:Disconnect()
		escapeConn = nil
	end
end

end)

local HP_DISABLE = 45
local HP_ENABLE = 80

local hpPercent = 100

local function computeHPPercent()

	local char = LocalPlayer.Character
	if not char then
		return 100
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.MaxHealth <= 0 then
		return 100
	end

	return (hum.Health / hum.MaxHealth) * 100

end

RunService.Heartbeat:Connect(function()

	hpPercent = computeHPPercent()

end)

local function updateHPState(state)

	if hpPercent < HP_DISABLE then
		return false
	elseif hpPercent > HP_ENABLE then
		return true
	end

	return state

end



local LocalInformation = Slots[6]  
LocalInformation.Label.Text = "Information"  
LocalInformation.Frame.ClipsDescendants = true  

local rowLocalInformation = Instance.new("Frame")  
rowLocalInformation.Parent = LocalInformation.Frame  
rowLocalInformation.Size = UDim2.new(1,-12,1,-8)  
rowLocalInformation.Position = UDim2.fromOffset(120,4)  
rowLocalInformation.BackgroundTransparency = 1  
rowLocalInformation.ZIndex = 20  

local layoutLocalInformation = Instance.new("UIListLayout")  
layoutLocalInformation.Parent = rowLocalInformation  
layoutLocalInformation.FillDirection = Enum.FillDirection.Horizontal  
layoutLocalInformation.VerticalAlignment = Enum.VerticalAlignment.Center  
layoutLocalInformation.Padding = UDim.new(0,6)  

local copyLocalInformationBtn = Instance.new("TextButton")  
copyLocalInformationBtn.Parent = rowLocalInformation  
copyLocalInformationBtn.Size = UDim2.fromOffset(40,28)  
copyLocalInformationBtn.Text = "Copy"  
copyLocalInformationBtn.Font = Enum.Font.SourceSansBold  
copyLocalInformationBtn.TextSize = 14  
copyLocalInformationBtn.TextColor3 = Color3.fromRGB(0,0,0)  
copyLocalInformationBtn.BackgroundColor3 = Color3.fromRGB(120,200,120)  
copyLocalInformationBtn.BorderSizePixel = 0  
copyLocalInformationBtn.ZIndex = 21  
Instance.new("UICorner",copyLocalInformationBtn).CornerRadius = UDim.new(0,6)  

local positionLocalInformationGui
local frameLocalInformation
local positionLocalInformationLabel
local speedLocalInformationLabel

local function createGui()

	if positionLocalInformationGui then return end

	positionLocalInformationGui = Instance.new("ScreenGui")
	positionLocalInformationGui.Name = "PositionDisplayGui"
	positionLocalInformationGui.ResetOnSpawn = false
	positionLocalInformationGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

	frameLocalInformation = Instance.new("Frame")
	frameLocalInformation.Parent = positionLocalInformationGui
	frameLocalInformation.Size = UDim2.fromOffset(180,50)
	frameLocalInformation.Position = UDim2.fromOffset(10,10)
	frameLocalInformation.BackgroundColor3 = Color3.fromRGB(20,20,20)
	frameLocalInformation.BackgroundTransparency = 0.3
	frameLocalInformation.BorderSizePixel = 0
	frameLocalInformation.ZIndex = 9990
	Instance.new("UICorner",frameLocalInformation).CornerRadius = UDim.new(0,8)

	positionLocalInformationLabel = Instance.new("TextLabel")
	positionLocalInformationLabel.Parent = frameLocalInformation
	positionLocalInformationLabel.Size = UDim2.new(1,-10,0,28)
	positionLocalInformationLabel.Position = UDim2.fromOffset(5,0)
	positionLocalInformationLabel.BackgroundTransparency = 1
	positionLocalInformationLabel.Font = Enum.Font.SourceSansBold
	positionLocalInformationLabel.TextSize = 18
	positionLocalInformationLabel.TextColor3 = Color3.fromRGB(0,255,180)
	positionLocalInformationLabel.TextXAlignment = Enum.TextXAlignment.Left
	positionLocalInformationLabel.Text = "X:0 Y:0 Z:0"
	positionLocalInformationLabel.ZIndex = 10000

	speedLocalInformationLabel = Instance.new("TextLabel")
	speedLocalInformationLabel.Parent = frameLocalInformation
	speedLocalInformationLabel.Size = UDim2.new(1,-10,0,28)
	speedLocalInformationLabel.Position = UDim2.fromOffset(5,20)
	speedLocalInformationLabel.BackgroundTransparency = 1
	speedLocalInformationLabel.Font = Enum.Font.SourceSansBold
	speedLocalInformationLabel.TextSize = 16
	speedLocalInformationLabel.TextColor3 = Color3.fromRGB(0,170,255)
	speedLocalInformationLabel.TextXAlignment = Enum.TextXAlignment.Left
	speedLocalInformationLabel.Text = "Speed:0"
	speedLocalInformationLabel.ZIndex = 10000

end

local lastVector  
local lastTime = os.clock()  
local lastPosString = ""  
local threshold = 0.01  

local lastX,lastY,lastZ = nil,nil,nil  

BindSlot(LocalInformation,{
	Name = "LocalInformation",
	Type = "RenderParallel",
	Priority = 0,

	Default = true,

	AutoClearOnDeath = false,
	AutoResetOnRespawn = false,

	Callback = function(_,char,hum,hrp)

		if not hrp then return end

		if not positionLocalInformationGui or not positionLocalInformationGui.Parent then
			createGui()
		end

		local pos = hrp.Position  
		local x = math.floor(pos.X)  
		local y = math.floor(pos.Y)  
		local z = math.floor(pos.Z)  

		if x ~= lastX or y ~= lastY or z ~= lastZ then  

			positionLocalInformationLabel.Text = "X: "..x.." Y: "..y.." Z: "..z  
			lastPosString = x..", "..y..", "..z  

			lastX,lastY,lastZ = x,y,z  
		end  

		local now = os.clock()
      local delta = now - lastTime
      if delta <= 0 then return end

if lastVector then

    local dx = pos.X - lastVector.X
    local dy = pos.Y - lastVector.Y
    local dz = pos.Z - lastVector.Z

    local dist = math.sqrt(dx*dx + dy*dy + dz*dz)

    if dist < threshold then
        speedLocalInformationLabel.Text = "Speed: 0"
    else

        local speed = dist / delta

        speedLocalInformationLabel.Text =
            "Speed: "..math.floor(speed).." studs/s"

        if speed >= 350 then
            speedLocalInformationLabel.TextColor3 =
                Color3.fromRGB(255,0,0)
        else
            speedLocalInformationLabel.TextColor3 =
                Color3.fromRGB(0,170,255)
        end
    end
end

       lastVector = pos
       lastTime = now
	end
})

copyLocalInformationBtn.MouseButton1Click:Connect(function()

	if lastPosString ~= "" and setclipboard then
		pcall(function()
			setclipboard(lastPosString)
		end)
	end

end)

UpdateController:On("ForceDisable",function(name)

	if name ~= "LocalInformation" then return end

	if positionLocalInformationGui then
		positionLocalInformationGui:Destroy()
		positionLocalInformationGui = nil
	end

end)



local JumpForce = Slots[4]
JumpForce.Label.Text = "Jump"
JumpForce.Frame.ClipsDescendants = true

local jumpValue = 100

local rowJumpForce = Instance.new("Frame")
rowJumpForce.Parent = JumpForce.Frame
rowJumpForce.Size = UDim2.new(1,-12,1,-8)
rowJumpForce.Position = UDim2.fromOffset(120,4)
rowJumpForce.BackgroundTransparency = 1

local layoutJumpForce = Instance.new("UIListLayout")
layoutJumpForce.Parent = rowJumpForce
layoutJumpForce.FillDirection = Enum.FillDirection.Horizontal
layoutJumpForce.VerticalAlignment = Enum.VerticalAlignment.Center
layoutJumpForce.Padding = UDim.new(0,1)

local jumpBox = Instance.new("TextBox")
jumpBox.Parent = rowJumpForce
jumpBox.Size = UDim2.fromOffset(40,28)
jumpBox.Text = tostring(jumpValue)
jumpBox.PlaceholderText = "Jump"
jumpBox.ClearTextOnFocus = false
jumpBox.Font = Enum.Font.SourceSansBold
jumpBox.TextSize = 14
jumpBox.TextXAlignment = Enum.TextXAlignment.Center
jumpBox.TextColor3 = Color3.fromRGB(200,200,200)
jumpBox.BackgroundColor3 = Color3.fromRGB(40,40,40)
jumpBox.BorderSizePixel = 0
Instance.new("UICorner",jumpBox).CornerRadius = UDim.new(0,6)

local MIN_JUMP = 1
local MAX_JUMP = 10000

local function readJump()
	return jumpValue
end

JumpForce.ReadJumpForce = readJump

jumpBox:GetPropertyChangedSignal("Text"):Connect(function()

	local filtered = jumpBox.Text:gsub("%D","")

	if filtered == "" then
		jumpBox.Text = ""
		return
	end

	local num = tonumber(filtered)
	if not num then return end

	num = math.clamp(num,MIN_JUMP,MAX_JUMP)

	if jumpBox.Text ~= tostring(num) then
		jumpBox.Text = tostring(num)
	end

	jumpValue = num

end)

BindSlot(JumpForce,{
	Name = "JumpForce",
	Type = "HeartbeatParallel",
	Default = false,

	Callback = function(dt,char,hum,hrp)

		if not hum.Jump then return end

		local vel = hrp.AssemblyLinearVelocity

		hrp.AssemblyLinearVelocity = Vector3.new(
			vel.X,
			jumpValue,
			vel.Z
		)

	end
})


local SpeedForce = Slots[3]
SpeedForce.Label.Text = "Speed"
SpeedForce.Frame.ClipsDescendants = true

local accel = 1
local speedValue = 210

local rowSpeedForce = Instance.new("Frame")
rowSpeedForce.Parent = SpeedForce.Frame
rowSpeedForce.Size = UDim2.new(1,-12,1,-8)
rowSpeedForce.Position = UDim2.fromOffset(120,4)
rowSpeedForce.BackgroundTransparency = 1

local layoutSpeedForce = Instance.new("UIListLayout")
layoutSpeedForce.Parent = rowSpeedForce
layoutSpeedForce.FillDirection = Enum.FillDirection.Horizontal
layoutSpeedForce.VerticalAlignment = Enum.VerticalAlignment.Center

local SpeedForceBox = Instance.new("TextBox")
SpeedForceBox.Parent = rowSpeedForce
SpeedForceBox.Size = UDim2.fromOffset(40,28)
SpeedForceBox.Text = tostring(speedValue)
SpeedForceBox.PlaceholderText = "Speed"
SpeedForceBox.ClearTextOnFocus = false
SpeedForceBox.Font = Enum.Font.SourceSansBold
SpeedForceBox.TextSize = 14
SpeedForceBox.TextXAlignment = Enum.TextXAlignment.Center
SpeedForceBox.TextColor3 = Color3.fromRGB(200,200,200)
SpeedForceBox.BackgroundColor3 = Color3.fromRGB(40,40,40)
SpeedForceBox.BorderSizePixel = 0
Instance.new("UICorner",SpeedForceBox).CornerRadius = UDim.new(0,6)

local MIN_SPEED = 1
local MAX_SPEED = 10000

SpeedForceBox:GetPropertyChangedSignal("Text"):Connect(function()

	local filtered = SpeedForceBox.Text:gsub("%D","")

	if filtered == "" then
		SpeedForceBox.Text = ""
		return
	end

	local num = tonumber(filtered)
	if not num then return end

	num = math.clamp(num,MIN_SPEED,MAX_SPEED)

	if SpeedForceBox.Text ~= tostring(num) then
		SpeedForceBox.Text = tostring(num)
	end

	speedValue = num

end)

BindSlot(SpeedForce,{
	Name = "SpeedForce",
	Type = "HeartbeatParallel",
	Default = false,

	Callback = function(dt,char,hum,hrp)

		local dir = hum.MoveDirection
		local vel = hrp.AssemblyLinearVelocity

		if dir.Magnitude > 0 then

			local targetX = dir.X * speedValue
			local targetZ = dir.Z * speedValue

			hrp.AssemblyLinearVelocity = Vector3.new(
				vel.X + (targetX - vel.X)*accel,
				vel.Y,
				vel.Z + (targetZ - vel.Z)*accel
			)

		else
			hrp.AssemblyLinearVelocity = Vector3.new(
				vel.X*0.8,
				vel.Y,
				vel.Z*0.8
			)

		end

	end
})

UpdateController:On("ForceDisable",function(name)

	if name ~= "SpeedForce" then return end

	local char = LocalPlayer.Character
	if not char then return end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local vel = hrp.AssemblyLinearVelocity

	hrp.AssemblyLinearVelocity = Vector3.new(
		0,
		vel.Y,
		0
	)

end)





local selectedPlayer = nil
local selectedButton = nil
local playerButtons = {}

pcall(function()

local PlayerList= Slots[1]
PlayerList.Label.Text = "Player List"
PlayerList.Label.TextColor3 = Color3.fromRGB(230,50,50)
PlayerList.State = false
PlayerList.Frame.ClipsDescendants = false
PlayerList.Pill.Visible = false
PlayerList.SlotKnob.Visible = false

PlayerList.Label.Size = UDim2.new(1, -30, 1, 0)
PlayerList.Label.TextXAlignment = Enum.TextXAlignment.Left

local arrowIcon = Instance.new("ImageLabel")
arrowIcon.Parent = PlayerList.Frame
arrowIcon.Size = UDim2.fromOffset(18,18)
arrowIcon.AnchorPoint = Vector2.new(1,0.5)
arrowIcon.Position = UDim2.new(1,-8,0.5,0)
arrowIcon.BackgroundTransparency = 1
arrowIcon.Image = "rbxassetid://6034818372"
arrowIcon.Rotation = -90
arrowIcon.ScaleType = Enum.ScaleType.Fit
arrowIcon.ZIndex = 50

local clickArea = Instance.new("TextButton")
clickArea.Parent = PlayerList.Frame
clickArea.Size = UDim2.new(1,0,1,0)
clickArea.BackgroundTransparency = 1
clickArea.Text = ""
clickArea.AutoButtonColor = false
clickArea.ZIndex = 40

local PlayerListFrame = Instance.new("Frame")
PlayerListFrame.Parent = SettingsGui
PlayerListFrame.Size = UDim2.fromOffset(180,205)
PlayerListFrame.BackgroundColor3 = Color3.fromRGB(35,35,35)
PlayerListFrame.BorderSizePixel = 0
PlayerListFrame.Visible = false
PlayerListFrame.ZIndex = 200
Instance.new("UICorner", PlayerListFrame).CornerRadius = UDim.new(0,8)

local stroke = Instance.new("UIStroke")
stroke.Parent = PlayerListFrame
stroke.Color = Color3.fromRGB(255,255,255)
stroke.Thickness = 1.5
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local PlayerScroll = Instance.new("ScrollingFrame")
PlayerScroll.Parent = PlayerListFrame
PlayerScroll.Position = UDim2.new(0,6,0,6)
PlayerScroll.Size = UDim2.new(1,-12,1,-12)
PlayerScroll.CanvasSize = UDim2.new(0,0,0,0)
PlayerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
PlayerScroll.ScrollBarThickness = 4
PlayerScroll.BackgroundTransparency = 1
PlayerScroll.BorderSizePixel = 0
PlayerScroll.ZIndex = 201

local layout = Instance.new("UIListLayout")
layout.Parent = PlayerScroll
layout.Padding = UDim.new(0,4)

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
PlayerScroll.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 4)
end)

local function selectPlayer(plr, btn)

if selectedButton then    
	selectedButton.BackgroundColor3 = Color3.fromRGB(60,60,60)    
end    

selectedPlayer = plr    
selectedButton = btn    

btn.BackgroundColor3 = Color3.fromRGB(90,120,255)

end

local function addPlayer(plr)

if plr == LocalPlayer then return end    
if playerButtons[plr] then return end    

local btn = Instance.new("TextButton")    
btn.Size = UDim2.new(1,-4,0,28)    
btn.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"    
btn.Font = Enum.Font.SourceSansBold    
btn.TextSize = 14    
btn.BackgroundColor3 = Color3.fromRGB(60,60,60)    
btn.TextColor3 = Color3.fromRGB(230,230,230)    
btn.BorderSizePixel = 0    
btn.Parent = PlayerScroll    
btn.ZIndex = 202    

Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)    

btn.MouseButton1Click:Connect(function()    
	selectPlayer(plr, btn)    
end)    

playerButtons[plr] = btn

end

local function removePlayer(plr)

if selectedPlayer == plr then    
	selectedPlayer = nil    
	selectedButton = nil    
end    

if playerButtons[plr] then    
	playerButtons[plr]:Destroy()    
	playerButtons[plr] = nil    
end

end

for _, plr in ipairs(Players:GetPlayers()) do
addPlayer(plr)
end

local playerAddedConn = Players.PlayerAdded:Connect(addPlayer)
local playerRemovingConn = Players.PlayerRemoving:Connect(removePlayer)

local NEAR_DISTANCE = 5000
local nearestConn = nil

local function getNearestPlayer()

local char = LocalPlayer.Character    
if not char then return nil end    

local hrp = char:FindFirstChild("HumanoidRootPart")    
if not hrp then return nil end    

local nearest = nil    
local bestDist = NEAR_DISTANCE    

for plr,btn in pairs(playerButtons) do    

	local char2 = plr.Character    
	local hrp2 = char2 and char2:FindFirstChild("HumanoidRootPart")    

	if hrp2 then    

		local dist =    
		(hrp.Position - hrp2.Position).Magnitude    

		if dist < bestDist then    
			bestDist = dist    
			nearest = plr    
		end    

	end    

end    

return nearest

end

local function updateNearestHighlight()

local nearest = getNearestPlayer()    

for plr,btn in pairs(playerButtons) do    

	if plr == nearest then    

		btn.TextColor3 =    
		Color3.fromRGB(255,40,40)    

		btn.LayoutOrder = -100    

	else    

		btn.TextColor3 =    
		Color3.fromRGB(230,230,230)    

		btn.LayoutOrder = 0    

	end    

end

end

local function startNearestLoop()

if nearestConn then return end    

nearestConn =    
RunService.Heartbeat:Connect(updateNearestHighlight)

end

local function stopNearestLoop()

if nearestConn then    
	nearestConn:Disconnect()    
	nearestConn = nil    
end

end

local function updatePlayerListPosition()

local abs = DragFrame.AbsolutePosition    
local Y_OFFSET = 58    

local x = abs.X - PlayerListFrame.Size.X.Offset - 1    
local y = abs.Y + Y_OFFSET    

if x < 0 then    
	x = abs.X + DragFrame.AbsoluteSize.X + 1    
end    

PlayerListFrame.Position = UDim2.fromOffset(x, y)

end

local dragConn = DragFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(updatePlayerListPosition)

clickArea.MouseButton1Click:Connect(function()

PlayerList.State = not PlayerList.State    

if PlayerList.State then    

	updatePlayerListPosition()    
	PlayerListFrame.Visible = true    
	arrowIcon.Rotation = 90    

	startNearestLoop()    

else    

	PlayerListFrame.Visible = false    
	arrowIcon.Rotation = -90    

	stopNearestLoop()    

end

end)

local function ShutdownPlayerList()

PlayerListFrame.Visible = false    

if playerAddedConn then    
	playerAddedConn:Disconnect()    
	playerAddedConn = nil    
end    

if playerRemovingConn then    
	playerRemovingConn:Disconnect()    
	playerRemovingConn = nil    
end    

if dragConn then    
	dragConn:Disconnect()    
	dragConn = nil    
end    

stopNearestLoop()    

for plr,_ in pairs(playerButtons) do    
	removePlayer(plr)    
end    

selectedPlayer = nil    
selectedButton = nil    

if PlayerList then    
	PlayerList.State = false    
end

end

_G.StopPlayerListLoop = function()

if ShutdownPlayerList then    
	ShutdownPlayerList()    
end

end

end)

local SpectatorPlayer = Slots[2]
SpectatorPlayer.Label.Text = "Spectator Player"
SpectatorPlayer.Frame.ClipsDescendants = true

local currentSpectatedPlayer = nil
local targetHumanoid = nil

local characterConn = nil
local removeConn = nil
local respawnConn = nil
local targetChangeConn = nil

local spectatorAllowed = true

local function resetCamera()

	local char = LocalPlayer.Character
	if not char then return end

	local hum = char:FindFirstChild("Humanoid")
	if not hum then return end

	Camera.CameraType = Enum.CameraType.Custom
	Camera.CameraSubject = hum

end

local function clearTarget()

	targetHumanoid = nil
	currentSpectatedPlayer = nil

	if characterConn then
		characterConn:Disconnect()
		characterConn = nil
	end

	if removeConn then
		removeConn:Disconnect()
		removeConn = nil
	end

end

local function disableSpectator()

	clearTarget()

	if respawnConn then
		respawnConn:Disconnect()
		respawnConn = nil
	end

	if targetChangeConn then
		targetChangeConn:Disconnect()
		targetChangeConn = nil
	end

	resetCamera()

	if SpectatorPlayer.State then

		SpectatorPlayer.State = false

		SpectatorPlayer.Pill.BackgroundColor3 =
		Color3.fromRGB(80,80,80)

		SpectatorPlayer.SlotKnob:TweenPosition(
			UDim2.fromOffset(2,2),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.15,
			true
		)

	end

end

local function attachCamera(char)

	if not char then return end

	local humanoid =
	char:FindFirstChild("Humanoid")
	if not humanoid then return end

	targetHumanoid = humanoid

	Camera.CameraType = Enum.CameraType.Custom
	Camera.CameraSubject = humanoid

end

local function bindPlayer(player)

	if player == currentSpectatedPlayer then
		return
	end

	clearTarget()

	currentSpectatedPlayer = player

	if not player then
		disableSpectator()
		return
	end

	if player.Character then
		attachCamera(player.Character)
	end

	characterConn =
	player.CharacterAdded:Connect(function(char)

		task.delay(0.1,function()

			if SpectatorPlayer.State then
				attachCamera(char)
			end

		end)

	end)

	removeConn =
	player.AncestryChanged:Connect(function(_,parent)

		if not parent then
			disableSpectator()
		end

	end)

end

local function enableSpectator()

	bindPlayer(selectedPlayer)

	targetChangeConn =
	RunService.Heartbeat:Connect(function()

		if not SpectatorPlayer.State then return end

		spectatorAllowed =
		updateHPState(spectatorAllowed)

		if not spectatorAllowed then
			disableSpectator()
			return
		end

		if selectedPlayer ~= currentSpectatedPlayer then
			bindPlayer(selectedPlayer)
		end

	end)

	respawnConn =
	LocalPlayer.CharacterAdded:Connect(function()

		disableSpectator()

	end)

end

SpectatorPlayer.Pill.MouseButton1Click:Connect(function()

	spectatorAllowed =
	updateHPState(spectatorAllowed)

	if not spectatorAllowed then
		return
	end

	SpectatorPlayer.State =
	not SpectatorPlayer.State

	if SpectatorPlayer.State then

		SpectatorPlayer.Pill.BackgroundColor3 =
		Color3.fromRGB(120,200,120)

		SpectatorPlayer.SlotKnob:TweenPosition(
			UDim2.fromOffset(20,2),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.15,
			true
		)

		enableSpectator()

	else

		SpectatorPlayer.Pill.BackgroundColor3 =
		Color3.fromRGB(80,80,80)

		SpectatorPlayer.SlotKnob:TweenPosition(
			UDim2.fromOffset(2,2),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.15,
			true
		)

		disableSpectator()

	end

end)

UpdateController:On("ForceDisable",function(name)

	if name == "SpectatorPlayer" then
		disableSpectator()
	end

end)




local espCache = {}    
local espLoopConn = nil    
    
local UPDATE_RATE = 0.12    
local nextUpdate = 0    

local PlayerESP= Slots[5]   
PlayerESP.Label.Text = "ESP Player"    
PlayerESP.Frame.ClipsDescendants = true    
    
local function createBillboard()    
    local billboard = Instance.new("BillboardGui")    
    billboard.Name = "PlayerESP"    
    billboard.Size = UDim2.new(0,360,0,70)    
    billboard.StudsOffset = Vector3.new(0,2.6,0) 
    billboard.AlwaysOnTop = true    
    
    local label = Instance.new("TextLabel")    
    label.Name = "Loading..."    
    label.Parent = billboard    
    label.Size = UDim2.new(1,0,1,0)    
    label.BackgroundTransparency = 1    
    label.RichText = true    
    label.Font = Enum.Font.SourceSansBold    
    label.TextSize = 20    
    label.TextStrokeTransparency = 0    
    label.TextStrokeColor3 = Color3.fromRGB(10,10,10)    
    
    return billboard, label    
end    
    
local function getHealthColor(percent)    
    if percent < 30 then    
        return Color3.fromRGB(255,0,0)    
    elseif percent < 70 then    
        return Color3.fromRGB(255,200,0)    
    else    
        return Color3.fromRGB(0,255,0)    
    end    
end    
    
local function attachESP(player)    
    if player == LocalPlayer then return end    
    if espCache[player] then return end    
    
    local billboard, label = createBillboard()    
    espCache[player] = {    
        gui = billboard,    
        label = label,    
        lastText = ""    
    }    
end    
    
local function removeESP(player)    
    local data = espCache[player]    
    if not data then return end    
    if data.gui then    
        data.gui:Destroy()    
    end    
    espCache[player] = nil    
end    
    
local function updateESP()    
    local now = tick()    
    if now < nextUpdate then return end    
    nextUpdate = now + UPDATE_RATE    
    
    local myChar = LocalPlayer.Character    
    if not myChar then return end    
    
    local myHRP = myChar:FindFirstChild("HumanoidRootPart")    
    if not myHRP then return end    
    
    local camera = workspace.CurrentCamera    
    if not camera then return end
    
    local camCF = camera.CFrame
    
    for player, data in pairs(espCache) do    
        local char = player.Character    
        local hrp = char and char:FindFirstChild("HumanoidRootPart")    
        local hum = char and char:FindFirstChild("Humanoid")
        
        if not char or not hrp or not hum then 
            if data.gui then data.gui.Enabled = false end
            continue 
        end    
    
        if data.gui.Parent ~= hrp then    
            data.gui.Parent = hrp  
        end    
    
        local dir = hrp.Position - camCF.Position
        if dir.Magnitude == 0 then continue end

        local dot = camCF.LookVector:Dot(dir.Unit)

        if dot <= 0 then
            data.gui.Enabled = false
            continue
        else
            data.gui.Enabled = true
        end
    
        local distance = (myHRP.Position - hrp.Position).Magnitude    
    
        if hum.Health <= 0 then    
            local txt = player.Name.." [ DEAD ]"    
            if txt ~= data.lastText then    
                data.lastText = txt    
                data.label.Text = txt    
                data.label.TextColor3 = Color3.fromRGB(255, 0, 0)    
            end    
            continue    
        end    
    
        local health = hum.Health    
        local maxHealth = hum.MaxHealth    
        if maxHealth <= 0 then continue end    
    
        local percent = (health / maxHealth) * 100    
        
        local healthFormat
        if health >= maxHealth then
            healthFormat = string.format("[ %.0f/%.0f ]", health, maxHealth)
        else
            healthFormat = string.format("[ %.5f/%.0f ]", health, maxHealth)
        end
        
        local newText = string.format("<b>%s [ %.0fm ]</b>\n%s", player.Name, distance, healthFormat)    
    
        if newText ~= data.lastText then    
            data.lastText = newText    
            data.label.Text = newText    
            data.label.TextColor3 = getHealthColor(percent)    
        end    
    end    
end

    
local function enableESP()    
    for _,player in ipairs(Players:GetPlayers()) do    
        attachESP(player)    
    end    
    
    if not espLoopConn then    
        espLoopConn = RunService.Heartbeat:Connect(updateESP)    
    end    
end    
    
local function disableESP()    
    if espLoopConn then    
        espLoopConn:Disconnect()    
        espLoopConn = nil    
    end    
    
    for player in pairs(espCache) do    
        removeESP(player)    
    end    
end    
    
Players.PlayerAdded:Connect(function(player)    
    if PlayerESP.State then    
        attachESP(player)    
    end    
end)    
    
Players.PlayerRemoving:Connect(removeESP)    
    
local function setToggle(state)    
    PlayerESP.State = state    
    if state then    
        PlayerESP.Pill.BackgroundColor3 = Color3.fromRGB(120,200,120)    
        PlayerESP.SlotKnob.Position = UDim2.fromOffset(20,2)    
        enableESP()    
    else    
        PlayerESP.Pill.BackgroundColor3 = Color3.fromRGB(80,80,80)    
        PlayerESP.SlotKnob.Position = UDim2.fromOffset(2,2)    
        disableESP()    
    end    
end    
    
PlayerESP.Pill.MouseButton1Click:Connect(function()    
    setToggle(not PlayerESP.State)    
end)    
    
setToggle(true)   
    
_G.StopESPPlayerLoop = function()    
    if espLoopConn then    
        espLoopConn:Disconnect()    
        espLoopConn = nil    
    end    
    
    for player, data in pairs(espCache) do    
        if data.gui then    
            data.gui:Destroy()    
        end    
    end    
    
    table.clear(espCache)    
    
    if PlayerESP then    
        PlayerESP.State = false    
    end    
end


pcall(function()

local System = Slots[9]
System.Label.Text = "System"
System.State = false
System.Frame.ClipsDescendants = true
System.Pill.Visible = false

local rowSystem = Instance.new("Frame")
rowSystem.Parent = System.Frame
rowSystem.Size = UDim2.new(1,-12,1,-8)
rowSystem.Position = UDim2.fromOffset(4,4)
rowSystem.BackgroundTransparency = 1
rowSystem.ZIndex = 20

local layoutSystem = Instance.new("UIListLayout")
layoutSystem.Parent = rowSystem
layoutSystem.FillDirection = Enum.FillDirection.Horizontal
layoutSystem.VerticalAlignment = Enum.VerticalAlignment.Center
layoutSystem.Padding = UDim.new(0,4)

local function attachConfirmLogic(btn,normal,hover,down,action)

	local CONFIRM_BG = Color3.fromRGB(0,0,0)
	local CONFIRM_TXT = Color3.fromRGB(255,255,255)

	local lastClick = 0
	local confirming = false

	local function resetVisual()
		btn.BackgroundColor3 = normal
		btn.TextColor3 = Color3.fromRGB(240,240,240)
		confirming = false
	end

	btn.BackgroundColor3 = normal
	btn.TextColor3 = Color3.fromRGB(240,240,240)

	btn.MouseEnter:Connect(function()
		if not confirming then
			btn.BackgroundColor3 = hover
		end
	end)

	btn.MouseLeave:Connect(function()
		if not confirming then
			btn.BackgroundColor3 = normal
		end
	end)

	btn.MouseButton1Down:Connect(function()
		if not confirming then
			btn.BackgroundColor3 = down
		end
	end)

	btn.MouseButton1Click:Connect(function()

		local now = tick()

		if now - lastClick <= 1 then
			lastClick = 0
			resetVisual()
			action()
			return
		end

		lastClick = now
		confirming = true
		btn.BackgroundColor3 = CONFIRM_BG
		btn.TextColor3 = CONFIRM_TXT

		task.delay(1,function()
			if tick() - lastClick >= 1 then
				resetVisual()
			end
		end)

	end)

end

local resetBtn = Instance.new("TextButton")
resetBtn.Parent = rowSystem
resetBtn.Size = UDim2.fromOffset(97,28)
resetBtn.Text = "Reset"
resetBtn.AutoButtonColor = false
resetBtn.Font = Enum.Font.SourceSansBold
resetBtn.TextSize = 14
resetBtn.BorderSizePixel = 0
resetBtn.ZIndex = 21

Instance.new("UICorner",resetBtn).CornerRadius = UDim.new(0,6)

attachConfirmLogic(
	resetBtn,
	Color3.fromRGB(70,180,120),
	Color3.fromRGB(90,200,140),
	Color3.fromRGB(50,150,100),
	function()

		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if hum then
			hum.Health = 0
		end

	end
)

local rejoinBtn = Instance.new("TextButton")
rejoinBtn.Parent = rowSystem
rejoinBtn.Size = UDim2.fromOffset(97,28)
rejoinBtn.Text = "Rejoin"
rejoinBtn.AutoButtonColor = false
rejoinBtn.Font = Enum.Font.SourceSansBold
rejoinBtn.TextSize = 14
rejoinBtn.BorderSizePixel = 0
rejoinBtn.ZIndex = 21

Instance.new("UICorner",rejoinBtn).CornerRadius = UDim.new(0,6)

attachConfirmLogic(
	rejoinBtn,
	Color3.fromRGB(80,140,200),
	Color3.fromRGB(100,160,220),
	Color3.fromRGB(60,120,180),
	function()

		game:GetService("TeleportService")
		:Teleport(game.PlaceId,LocalPlayer)

	end
)
end)


pcall(function()

local Server = Slots[10]
Server.Label.Text = "Server"
Server.State = false
Server.Frame.ClipsDescendants = true
Server.Pill.Visible = false

local rowServer = Instance.new("Frame")
rowServer.Parent = Server.Frame
rowServer.Size = UDim2.new(1,-12,1,-8)
rowServer.Position = UDim2.fromOffset(4,4)
rowServer.BackgroundTransparency = 1
rowServer.ZIndex = 20

local layoutServer = Instance.new("UIListLayout")
layoutServer.Parent = rowServer
layoutServer.FillDirection = Enum.FillDirection.Horizontal
layoutServer.VerticalAlignment = Enum.VerticalAlignment.Center
layoutServer.Padding = UDim.new(0,4)

local function attachConfirmLogic(btn,normal,hover,down,action)

	local CONFIRM_BG = Color3.fromRGB(0,0,0)
	local CONFIRM_TXT = Color3.fromRGB(255,255,255)

	local lastClick = 0
	local confirming = false

	local function resetVisual()
		btn.BackgroundColor3 = normal
		btn.TextColor3 = Color3.fromRGB(240,240,240)
		confirming = false
	end

	btn.BackgroundColor3 = normal
	btn.TextColor3 = Color3.fromRGB(240,240,240)

	btn.MouseEnter:Connect(function()
		if not confirming then
			btn.BackgroundColor3 = hover
		end
	end)

	btn.MouseLeave:Connect(function()
		if not confirming then
			btn.BackgroundColor3 = normal
		end
	end)

	btn.MouseButton1Down:Connect(function()
		if not confirming then
			btn.BackgroundColor3 = down
		end
	end)

	btn.MouseButton1Click:Connect(function()

		local now = tick()

		if now - lastClick <= 1 then
			lastClick = 0
			resetVisual()
			action()
			return
		end

		lastClick = now
		confirming = true
		btn.BackgroundColor3 = CONFIRM_BG
		btn.TextColor3 = CONFIRM_TXT

		task.delay(1,function()
			if tick() - lastClick >= 1 then
				resetVisual()
			end
		end)

	end)

end

local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local PlaceID = game.PlaceId
local JobID = game.JobId

local visitedServers = {}

local function serverHop()

	local cursor = ""

	while true do

		local url =
		"https://games.roblox.com/v1/games/"..
		PlaceID..
		"/servers/Public?sortOrder=Asc&limit=100&cursor="..
		cursor

		local success,data = pcall(function()
			return HttpService:JSONDecode(game:HttpGet(url))
		end)

		if success and data and data.data then

			for _,server in pairs(data.data) do

				if server.playing < server.maxPlayers
				and server.id ~= JobID
				and not visitedServers[server.id] then

					visitedServers[server.id] = true

					TeleportService:TeleportToPlaceInstance(
						PlaceID,
						server.id,
						LocalPlayer
					)

					task.wait(3)

				end

			end

			cursor = data.nextPageCursor or ""

		end

		task.wait(1)

	end

end

local hopBtn = Instance.new("TextButton")
hopBtn.Parent = rowServer
hopBtn.Size = UDim2.fromOffset(97,28)
hopBtn.Text = "Hop"
hopBtn.AutoButtonColor = false
hopBtn.Font = Enum.Font.SourceSansBold
hopBtn.TextSize = 14
hopBtn.BorderSizePixel = 0
hopBtn.ZIndex = 21

Instance.new("UICorner",hopBtn).CornerRadius = UDim.new(0,6)

attachConfirmLogic(
	hopBtn,
	Color3.fromRGB(130,80,200), 
	Color3.fromRGB(150,100,220), 
	Color3.fromRGB(100,60,170), 
	function()

		task.spawn(serverHop)

	end
)

local leaveBtn = Instance.new("TextButton")
leaveBtn.Parent = rowServer
leaveBtn.Size = UDim2.fromOffset(97,28)
leaveBtn.Text = "Leave"
leaveBtn.AutoButtonColor = false
leaveBtn.Font = Enum.Font.SourceSansBold
leaveBtn.TextSize = 14
leaveBtn.BorderSizePixel = 0
leaveBtn.ZIndex = 21

Instance.new("UICorner",leaveBtn).CornerRadius = UDim.new(0,6)

attachConfirmLogic(
	leaveBtn,
	Color3.fromRGB(200,80,80),
	Color3.fromRGB(220,100,100),
	Color3.fromRGB(170,60,60),
	function()

		game:Shutdown()

	end
)


end)



pcall(function()

local NoclipSlot = Slots[7]
NoclipSlot.Label.Text = "Noclip"
NoclipSlot.Frame.ClipsDescendants = true

local function disableNoclipSlot()

	removeNoclipUser()

	if NoclipSlot.State then

		NoclipSlot.State = false

		NoclipSlot.Pill.BackgroundColor3 =
		Color3.fromRGB(80,80,80)

		NoclipSlot.SlotKnob:TweenPosition(
			UDim2.fromOffset(2,2),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.15,
			true
		)

	end

end

NoclipSlot.Pill.MouseButton1Click:Connect(function()

	NoclipSlot.State =
	not NoclipSlot.State

	if NoclipSlot.State then

		NoclipSlot.Pill.BackgroundColor3 =
		Color3.fromRGB(120,200,120)

		NoclipSlot.SlotKnob:TweenPosition(
			UDim2.fromOffset(20,2),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.15,
			true
		)

		addNoclipUser()

	else

		NoclipSlot.Pill.BackgroundColor3 =
		Color3.fromRGB(80,80,80)

		NoclipSlot.SlotKnob:TweenPosition(
			UDim2.fromOffset(2,2),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.15,
			true
		)

		removeNoclipUser()

	end

end)

UpdateController:On("ForceDisable",function(name)

	if name == "NoclipSlot" then
		disableNoclipSlot()
	end

end)
end)


SettingsButton.MouseButton1Click:Connect(function()

	local existingPopup = LocalPlayer.PlayerGui:FindFirstChild("ExitConfirmGui")

	if existingPopup then
		existingPopup:Destroy()
		return
	end


	if SettingsGui and SettingsGui.Parent then
		SettingsGui.Enabled = not SettingsGui.Enabled
	end
end)



local MiniGui = nil
local MiniFrame = nil
local wasSettingsOpen = false

Frame.AnchorPoint = Vector2.new(0,0)

minisizebutton.MouseButton1Click:Connect(function()

	wasSettingsOpen = SettingsGui and SettingsGui.Enabled or false

	Frame.Visible = false
	DragFrame.Visible = false

	if SettingsGui then
		SettingsGui.Enabled = false
	end

	if not MiniGui then
		MiniGui = Instance.new("ScreenGui")
		MiniGui.Name = "MiniGui"
		MiniGui.ResetOnSpawn = false
		MiniGui.IgnoreGuiInset = true
		MiniGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		MiniGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

		MiniFrame = Instance.new("Frame")
		MiniFrame.Parent = MiniGui
		MiniFrame.Size = UDim2.fromOffset(80, 32)
		MiniFrame.BackgroundColor3 = Color3.fromRGB(50,50,50)
		MiniFrame.ZIndex = 99999999
		MiniFrame.AnchorPoint = Vector2.new(0,0)

      local stroke = Instance.new("UIStroke")
      stroke.Parent = MiniFrame
      stroke.Thickness = 2
      stroke.Color = Color3.fromRGB(0, 255, 120)
      stroke.Transparency = 0

		local corner = Instance.new("UICorner", MiniFrame)
		corner.CornerRadius = UDim.new(0,3)

		local label = Instance.new("TextLabel")
      label.Parent = MiniFrame
      label.Size = UDim2.fromScale(1, 1)
      label.BackgroundTransparency = 1
      label.Text = "MENU"
      label.TextColor3 = Color3.fromRGB(0, 255, 120)
      label.TextScaled = false
      label.TextSize = 19
      label.Font = Enum.Font.SourceSansBold
      label.TextXAlignment = Enum.TextXAlignment.Center
      label.TextYAlignment = Enum.TextYAlignment.Center

		attachDrag(MiniFrame, nil)

		local dragging = false
		local moved = false

		MiniFrame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

				dragging = true
				moved = false
				local startPos = input.Position

				local conn
				conn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						conn:Disconnect()

						if not moved then
							Frame.Visible = true
							DragFrame.Visible = true

							if SettingsGui then
								SettingsGui.Enabled = wasSettingsOpen
							end

							MiniGui.Enabled = false
						end
					end
				end)

				task.spawn(function()
					while dragging do
						if (input.Position - startPos).Magnitude > 10 then
							moved = true
							break
						end
						task.wait()
					end
				end)
			end
		end)
	end

	MiniFrame.Position = Frame.Position
	MiniGui.Enabled = true
end)


local isUnloading = false
local lifecycleConns = {}

local function trackLifecycleConn(conn)
	if conn then
		table.insert(lifecycleConns, conn)
	end
	return conn
end

local function disconnectLifecycleConns()
	for i = #lifecycleConns, 1, -1 do
		local conn = lifecycleConns[i]
		lifecycleConns[i] = nil
		if conn and conn.Disconnect then
			pcall(function()
				conn:Disconnect()
			end)
		end
	end
end

local function safeDisconnect(conn)
	if conn and conn.Disconnect then
		pcall(function()
			conn:Disconnect()
		end)
	end
	return nil
end

local function forceUnlockHumanoid(hum)
	if not hum then return end
	pcall(function()
		hum.PlatformStand = false
		hum.Sit = false
		hum.AutoRotate = true
		for _, state in ipairs(Enum.HumanoidStateType:GetEnumItems()) do
			pcall(function()
				hum:SetStateEnabled(state, true)
			end)
		end
		if hum.UseJumpPower then
			if hum.JumpPower <= 0 then hum.JumpPower = 50 end
		else
			if hum.JumpHeight <= 0 then hum.JumpHeight = 7.2 end
		end
		if hum.Health > 0 then
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
	end)
end

local function resetCharacterState(char)
	if not char then return end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")

	if hrp and hrp:IsA("BasePart") then
		pcall(function()
			hrp.Anchored = false
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end)
	end

	if hum then
		forceUnlockHumanoid(hum)
		pcall(function()
			local animator = hum:FindFirstChildOfClass("Animator")
			if animator then
				for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
					pcall(function()
						track:Stop(0)
						track:AdjustSpeed(1)
					end)
				end
			else
				for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
					pcall(function()
						track:AdjustSpeed(1)
					end)
				end
			end
		end)
	end

	local anim = char:FindFirstChild("Animate")
	if anim then
		pcall(function()
			if anim:IsA("LuaSourceContainer") then
				anim.Enabled = true
			end
			anim.Disabled = false
		end)
	end
end

local function cleanupVirtualFloor()
	if typeof(destroyFlyFloor) == "function" then
		pcall(destroyFlyFloor)
	end
	if workspace and workspace:FindFirstChild("Terrain") then
		local leftover = workspace.Terrain:FindFirstChild("FlyVirtualFloor")
		if leftover then
			pcall(function()
				leftover:Destroy()
			end)
		end
	end
end

local function hardDisableFlyOnly()
	nowe = false
	tpwalking = false
	tpGen = (tpGen or 0) + 1
	flyVerticalDir = 0
	flyStepAccum = 0
	flyToggleDebounce = false

	if typeof(stopFlyLoop) == "function" then
		pcall(stopFlyLoop)
	end

	if flyStepConn then
		flyStepConn = safeDisconnect(flyStepConn)
	end
	if flyCharAddedConn then
		flyCharAddedConn = safeDisconnect(flyCharAddedConn)
	end

	cleanupVirtualFloor()

	if typeof(setFlyUpDownVisible) == "function" then
		pcall(setFlyUpDownVisible, false)
	end

	if typeof(stopFlyVisuals) == "function" then
		pcall(stopFlyVisuals)
	end

	if typeof(setFlyNoclipPriority) == "function" then
		pcall(setFlyNoclipPriority, false)
	else
		flyHasNoclipPriority = false
		flyUsingNoclip = false
		flyNoclipConn = safeDisconnect(flyNoclipConn)
	end

	local char = LocalPlayer and LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if char and typeof(setFlyAnimateLock) == "function" then
		pcall(setFlyAnimateLock, char, hum, false)
	end
end

local function resetFlySystem()
	hardDisableFlyOnly()

	if isUnloading then
		noclipUsers = 0
		if typeof(forceResetSharedNoclip) == "function" then
			pcall(forceResetSharedNoclip)
		else
			sharedNoclipConn = safeDisconnect(sharedNoclipConn)
			if typeof(restoreCollision) == "function" then
				pcall(restoreCollision)
			end
		end
	else
		if noclipUsers <= 0 then
			noclipUsers = 0
			sharedNoclipConn = safeDisconnect(sharedNoclipConn)
			if typeof(restoreCollision) == "function" then
				pcall(restoreCollision)
			end
		elseif typeof(startSharedNoclip) == "function" then
			pcall(startSharedNoclip)
		end
	end
end

local function forceResetCharacter(char)
	char = char or (LocalPlayer and LocalPlayer.Character)
	if not char then return end

	hardDisableFlyOnly()

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	pcall(function()
		hum.Health = 0
		hum:ChangeState(Enum.HumanoidStateType.Dead)
	end)
	task.delay(0.25, function()
		if char.Parent and hum.Parent and hum.Health > 0 then
			pcall(function()
				char:BreakJoints()
			end)
		end
	end)
end

local function shutdownAndUnload()
	if isUnloading then return end
	isUnloading = true

	resetFlySystem()
	disconnectLifecycleConns()

	if typeof(EscapeStop) == "function" then
		pcall(EscapeStop)
	end
	if typeof(destroyEscapeSystem) == "function" then
		pcall(destroyEscapeSystem)
		destroyEscapeSystem = nil
	end

	for _, fnName in ipairs({
		"StopTPInstantLoop",
		"StopForceFieldLoop",
		"ResetCatchPlayer",
		"StopESPPlayerLoop",
		"StopPlayerListLoop",
		"DestroyFreeCam",
	}) do
		local fn = _G[fnName]
		if type(fn) == "function" then
			pcall(fn)
		end
		_G[fnName] = nil
	end

	if typeof(disableSpectator) == "function" then
		pcall(disableSpectator)
	end

	if Slots then
		for _, slot in pairs(Slots) do
			if slot then
				slot.State = false
				if slot.Pill then
					slot.Pill.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
				end
				if slot.SlotKnob then
					slot.SlotKnob.Position = UDim2.fromOffset(2, 2)
				end
			end
		end
	end

	if UpdateController then
		for name in pairs(UpdateController.HeartbeatParallel or {}) do
			pcall(function() UpdateController:ForceDisable(name) end)
		end
		for name in pairs(UpdateController.RenderParallel or {}) do
			pcall(function() UpdateController:ForceDisable(name) end)
		end
		for _, data in ipairs(UpdateController.HeartbeatOverrideStack or {}) do
			if data and data.Name then
				pcall(function() UpdateController:ForceDisable(data.Name) end)
			end
		end
		for _, data in ipairs(UpdateController.RenderOverrideStack or {}) do
			if data and data.Name then
				pcall(function() UpdateController:ForceDisable(data.Name) end)
			end
		end
		if typeof(UpdateController.Shutdown) == "function" then
			pcall(function() UpdateController:Shutdown() end)
		end
		UpdateController.HBConn = safeDisconnect(UpdateController.HBConn)
		UpdateController.RSConn = safeDisconnect(UpdateController.RSConn)
		table.clear(UpdateController.HeartbeatParallel or {})
		table.clear(UpdateController.RenderParallel or {})
		table.clear(UpdateController.HeartbeatList or {})
		table.clear(UpdateController.RenderList or {})
		table.clear(UpdateController.HeartbeatOverrideStack or {})
		table.clear(UpdateController.RenderOverrideStack or {})
		UpdateController = nil
	end

	for _, guiRef in ipairs({
		positionLocalInformationGui,
		FlyUpDownGui,
		MiniGui,
		SettingsGui,
		main,
	}) do
		if guiRef then
			pcall(function()
				guiRef:Destroy()
			end)
		end
	end
	positionLocalInformationGui = nil
	FlyUpDownGui = nil
	MiniGui = nil
	SettingsGui = nil
	main = nil

	if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
		for _, guiName in ipairs({
			"PositionDisplayGui",
			"FlyUpDownGui",
			"MiniGui",
			"SettingsGui",
			"ExitConfirmGui",
			"main",
		}) do
			local extra = LocalPlayer.PlayerGui:FindFirstChild(guiName)
			if extra then
				pcall(function()
					extra:Destroy()
				end)
			end
		end
	end

	local currentChar = LocalPlayer and LocalPlayer.Character
	resetCharacterState(currentChar)
	task.defer(function()
		if LocalPlayer and LocalPlayer.Character then
			resetCharacterState(LocalPlayer.Character)
		end
	end)

	if getgenv then
		pcall(function()
			getgenv().Shutdown = nil
		end)
	end
end

getgenv().Shutdown = function()
	shutdownAndUnload()
end

trackLifecycleConn(LocalPlayer.CharacterRemoving:Connect(function()
	hardDisableFlyOnly()
	if isUnloading then return end
	resetFlySystem()
end))

trackLifecycleConn(LocalPlayer.CharacterAdded:Connect(function(char)
	hardDisableFlyOnly()
	if isUnloading then return end

	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	if not hrp then
		hardDisableFlyOnly()
		return
	end

	RunService.Heartbeat:Wait()
	hardDisableFlyOnly()
	if isUnloading then return end

	resetFlySystem()
	task.wait(0.1)
	if isUnloading then return end

	resetCharacterState(char)
end))
