-- Telekinesis Multi-Vehicle Pull Tool (Hold everything until unequip)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Create Tool
local tool = Instance.new("Tool")
tool.Name = "Telekinesis carry"
tool.RequiresHandle = false
tool.Parent = player.Backpack

local heldObjects = {}
local MIN_DISTANCE = 5
local MAX_DISTANCE = 10

-- Grab object/vehicle
local function grabObject(target)
    if target and not target.Anchored and not heldObjects[target] then
        local obj = {}
        obj.part = target
        target.CanCollide = false

        obj.bp = Instance.new("BodyPosition")
        obj.bp.MaxForce = Vector3.new(1e6,1e6,1e6)
        obj.bp.P = 1e5
        obj.bp.D = 50
        obj.bp.Position = target.Position
        obj.bp.Parent = target

        obj.bg = Instance.new("BodyGyro")
        obj.bg.MaxTorque = Vector3.new(1e6,1e6,1e6)
        obj.bg.P = 1e5
        obj.bg.CFrame = target.CFrame
        obj.bg.Parent = target

        heldObjects[target] = obj
    end
end

-- Release all objects
local function releaseAll()
    for target, _ in pairs(heldObjects) do
        if heldObjects[target] then
            heldObjects[target].bp:Destroy()
            heldObjects[target].bg:Destroy()
            heldObjects[target].part.CanCollide = true
            heldObjects[target] = nil
        end
    end
end

-- Click to grab objects
tool.Activated:Connect(function()
    local target = mouse.Target
    if target then
        -- Handle models like vehicles
        if target:IsA("Model") then
            local primary = target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")
            if primary then target = primary end
        end

        grabObject(target) -- Grab it (no toggle/release)
    end
end)

-- Smooth pull loop
RunService.RenderStepped:Connect(function()
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    for _, obj in pairs(heldObjects) do
        local distance = (obj.part.Position - hrp.Position).Magnitude
        if distance > MIN_DISTANCE then
            local direction = (hrp.Position - obj.part.Position).Unit
            local targetPos = hrp.Position - direction * MAX_DISTANCE
            obj.bp.Position = obj.bp.Position:Lerp(targetPos, 0.15)
        end
    end
end)

-- Unequip releases everything
tool.Unequipped:Connect(function()
    releaseAll()
end)

-- Telekinesis Smooth Push Tool
local Players = game:GetService("Players")
local workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Create Tool
local tool = Instance.new("Tool")
tool.Name = "Telekinesis Push"
tool.RequiresHandle = false
tool.Parent = player.Backpack

local PUSH_FORCE = 67 -- Adjust speed of push

tool.Activated:Connect(function()
    local target = mouse.Target
    if target then
        local part
        if target:IsA("BasePart") then
            part = target
        elseif target:IsA("Model") then
            part = target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")
        end

        if part and not part.Anchored then
            -- Direction away from player
            local direction = (part.Position - player.Character.HumanoidRootPart.Position).Unit
            -- Create BodyVelocity to push smoothly
            local bv = Instance.new("BodyVelocity")
            bv.Velocity = direction * PUSH_FORCE
            bv.MaxForce = Vector3.new(1e5,1e5,1e5)
            bv.P = 1e4
            bv.Parent = part

            -- Remove the BodyVelocity after a short time
            Debris:AddItem(bv, 0.3)
        end
    end
end)

-- Telekinesis Jump/Flip Tool
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Create Tool
local tool = Instance.new("Tool")
tool.Name = "Telekinesis Flip"
tool.RequiresHandle = false
tool.Parent = player.Backpack

-- Adjustable settings
local PUSH_UP_FORCE = 100   -- How high the object jumps
local ROTATION_FORCE = Vector3.new(100, 100, 100) -- How fast it spins

tool.Activated:Connect(function()
    local target = mouse.Target
    if target then
        local part
        if target:IsA("BasePart") then
            part = target
        elseif target:IsA("Model") then
            part = target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")
        end

        if part and not part.Anchored then
            -- BodyVelocity to make it jump
            local bv = Instance.new("BodyVelocity")
            bv.Velocity = Vector3.new(0, PUSH_UP_FORCE, 0)
            bv.MaxForce = Vector3.new(1e5,1e5,1e5)
            bv.P = 1e4
            bv.Parent = part

            -- BodyAngularVelocity to make it flip
            local bav = Instance.new("BodyAngularVelocity")
            bav.AngularVelocity = Vector3.new(
                math.random(-ROTATION_FORCE.X, ROTATION_FORCE.X),
                math.random(-ROTATION_FORCE.Y, ROTATION_FORCE.Y),
                math.random(-ROTATION_FORCE.Z, ROTATION_FORCE.Z)
            )
            bav.MaxTorque = Vector3.new(1e5,1e5,1e5)
            bav.P = 1e4
            bav.Parent = part

            -- Remove forces after short time so object can land
            game:GetService("Debris"):AddItem(bv, 0.3)
            game:GetService("Debris"):AddItem(bav, 0.3)
        end
    end
end)

-- Multi-Object Smooth Telekinesis with proper toggle
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local mouse = player:GetMouse()

-- Create Telekinesis Tool
local tool = Instance.new("Tool")
tool.Name = "Telekinesis"
tool.RequiresHandle = false
tool.Parent = player.Backpack

local heldObjects = {}

-- Grab object
local function grabObject(target)
    if target and not target.Anchored and not heldObjects[target] then
        local obj = {}
        obj.part = target
        target.CanCollide = false

        local cam = workspace.CurrentCamera
        obj.distance = (target.Position - cam.CFrame.Position).Magnitude

        obj.bp = Instance.new("BodyPosition")
        obj.bp.MaxForce = Vector3.new(1e6,1e6,1e6)
        obj.bp.P = 1e5
        obj.bp.D = 50
        obj.bp.Position = target.Position
        obj.bp.Parent = target

        obj.bg = Instance.new("BodyGyro")
        obj.bg.MaxTorque = Vector3.new(1e6,1e6,1e6)
        obj.bg.P = 1e5
        obj.bg.CFrame = target.CFrame
        obj.bg.Parent = target

        heldObjects[target] = obj
    end
end

-- Release object
local function releaseObject(target)
    if heldObjects[target] then
        if heldObjects[target].bp then heldObjects[target].bp:Destroy() end
        if heldObjects[target].bg then heldObjects[target].bg:Destroy() end
        target.CanCollide = true
        heldObjects[target] = nil
    end
end

-- Click to toggle grab/release
tool.Activated:Connect(function()
    local target = mouse.Target
    if target then
        if heldObjects[target] then
            releaseObject(target)
        else
            grabObject(target)
        end
    end
end)

-- Smooth follow loop
RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    local mouseRay = cam:ScreenPointToRay(mouse.X, mouse.Y)

    for _, obj in pairs(heldObjects) do
        local targetPos = mouseRay.Origin + mouseRay.Direction * obj.distance
        obj.bp.Position = obj.bp.Position:Lerp(targetPos, 0.15)
    end
end)

-- Unequip: release all objects
tool.Unequipped:Connect(function()
    for target, _ in pairs(heldObjects) do
        releaseObject(target)
    end
end)


local player = game.Players:GetPlayers()[1]
local char = player.Character or player.CharacterAdded:Wait()

-- Wait for character parts
local hrp = char:WaitForChild("HumanoidRootPart")
local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
local limbs = {}
for _, part in ipairs(char:GetChildren()) do
	if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
		table.insert(limbs, part)
	end
end

-- CREATE GUI BUTTON
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.new(0,200,0,50)
button.Position = UDim2.new(0.5,-100,0.85,0)
button.BackgroundColor3 = Color3.fromRGB(30,30,30)
button.TextColor3 = Color3.fromRGB(255,255,255)
button.Font = Enum.Font.GothamBold
button.TextSize = 22
button.Text = "Invisibility: OFF"
button.Parent = screenGui

-- Make button movable
local UserInputService = game:GetService("UserInputService")
local dragging, dragStart, startPos
button.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = button.Position
	end
end)
button.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		button.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- Toggle invisibility
local invisible = false
button.MouseButton1Click:Connect(function()
	invisible = not invisible
	button.Text = invisible and "Invisibility: ON" or "Invisibility: OFF"

	for _, part in ipairs(limbs) do
		part.Transparency = invisible and 1 or 0
		part.CanCollide = not invisible
	end

	-- HumanoidRootPart can stay visible to avoid falling through floor
end)

print("👻 Invisibility toggle button created!")

local player = game.Players:GetPlayers()[1]
local mouse = player:GetMouse()
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")

-- CREATE TOOL
local tool = Instance.new("Tool")
tool.Name = "Vecna Teleport"
tool.RequiresHandle = false
tool.CanBeDropped = false
tool.Parent = player.Backpack

-- TELEPORT FUNCTION
tool.Activated:Connect(function()
	local targetPos = mouse.Hit.Position
	if targetPos then
		-- Move character
		hrp.CFrame = CFrame.new(targetPos + Vector3.new(0,3,0)) -- offset 3 studs above ground
	end
end)

print("⚡ Vecna Teleport tool added to Backpack")

local player = game.Players:GetPlayers()[1]
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local humanoid = char:WaitForChild("Humanoid")
local RunService = game:GetService("RunService")
local uis = game:GetService("UserInputService")

-- CREATE GUI BUTTON
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.new(0,200,0,50)
button.Position = UDim2.new(0.5,-100,0.85,0)
button.BackgroundColor3 = Color3.fromRGB(30,30,30)
button.TextColor3 = Color3.fromRGB(255,255,255)
button.Font = Enum.Font.GothamBold
button.TextSize = 22
button.Text = "Float Mid Air: OFF"
button.Parent = screenGui

-- Make button draggable
local dragging, dragStart, startPos
button.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = button.Position
	end
end)
button.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)
uis.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		button.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- FLOAT TOGGLE
local floating = false
local bv

button.MouseButton1Click:Connect(function()
	floating = not floating
	button.Text = floating and "Float Mid Air: ON" or "Float Mid Air: OFF"

	if floating then
		-- CREATE BODYVELOCITY
		bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(1e5,1e5,1e5)
		bv.Velocity = Vector3.new(0,0,0)
		bv.Parent = hrp

		-- Disable automatic falling animation
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)
	else
		if bv then bv:Destroy() end
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end)

-- MAINTAIN FLOAT
RunService.Heartbeat:Connect(function()
	if floating and bv then
		bv.Velocity = Vector3.new(0,0,0) -- stay in place
	end
end)

