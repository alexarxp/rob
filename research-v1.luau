
--==============================================================
-- DELETE TOOLS + WORKSPACE VISUAL CLEANER
-- FULL CLIENT SIDE ONLY
-- LocalScript
--==============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

--==============================================================
-- CONFIGURATION
--==============================================================

local TOOL_NAME = "delete"

local DELETE_KEY = Enum.KeyCode.LeftAlt
local CANCEL_KEY = Enum.KeyCode.F4

local SELECT_COLOR = Color3.fromRGB(255, 0, 0)
local SELECT_TRANSPARENCY = 0.5

local deleteEnabled = false
local deleteTool

local deleteGui
local deletePanel
local cancelButton
local deleteButton

local selectedPart

--==============================================================
-- WORKSPACE VISUAL CLEANER
--==============================================================

local function clearVisualContent(obj)

	-- ImageLabel / ImageButton
	if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
		pcall(function()
			obj.Image = ""
		end)

		pcall(function()
			obj.ImageContent = Content.none
		end)

		-- Decal
	elseif obj:IsA("Decal") then
		obj.Texture = ""

		-- Texture
	elseif obj:IsA("Texture") then
		obj.Texture = ""

		-- MeshPart
	elseif obj:IsA("MeshPart") then
		obj.TextureID = ""

		-- SpecialMesh
	elseif obj:IsA("SpecialMesh") then
		obj.TextureId = ""

		-- SurfaceAppearance
	elseif obj:IsA("SurfaceAppearance") then
		obj.ColorMap = ""
		obj.MetalnessMap = ""
		obj.NormalMap = ""
		obj.RoughnessMap = ""

		-- ParticleEmitter
	elseif obj:IsA("ParticleEmitter") then
		obj.Texture = ""

		-- Trail
	elseif obj:IsA("Trail") then
		obj.Texture = ""

		-- Beam
	elseif obj:IsA("Beam") then
		obj.Texture = ""

		-- Fire / Smoke / Sparkles
	elseif obj:IsA("Fire") then
		obj.Enabled = false

	elseif obj:IsA("Smoke") then
		obj.Enabled = false

	elseif obj:IsA("Sparkles") then
		obj.Enabled = false

		-- Sky
	elseif obj:IsA("Sky") then
		obj.SkyboxBk = ""
		obj.SkyboxDn = ""
		obj.SkyboxFt = ""
		obj.SkyboxLf = ""
		obj.SkyboxRt = ""
		obj.SkyboxUp = ""
		obj.SunTextureId = ""
		obj.MoonTextureId = ""
	end
end

-- Clear existing Workspace descendants
for _, obj in ipairs(Workspace:GetDescendants()) do
	clearVisualContent(obj)
end

-- Clear newly added Workspace descendants
Workspace.DescendantAdded:Connect(function(obj)
	task.defer(function()
		if obj:IsDescendantOf(Workspace) then
			clearVisualContent(obj)
		end
	end)
end)

--==============================================================
-- HELPERS
--==============================================================

local function create(className, name, parent, properties)
	local object = Instance.new(className)
	object.Name = name or className

	if properties then
		for property, value in pairs(properties) do
			pcall(function()
				object[property] = value
			end)
		end
	end

	object.Parent = parent
	return object
end

local function corner(parent, radius, tl, tr, bl, br)
	local item = create("UICorner", "UICorner", parent, {
		CornerRadius = UDim.new(radius, 0)
	})

	if tl ~= nil then
		item.TopLeftRadius = UDim.new(tl, 0)
		item.TopRightRadius = UDim.new(tr, 0)
		item.BottomLeftRadius = UDim.new(bl, 0)
		item.BottomRightRadius = UDim.new(br, 0)
	end

	return item
end

local function shadow(parent, blur, transparency, inset)
	pcall(function()
		local item = Instance.new("UIShadow")
		item.BlurRadius = UDim.new(blur, 0)
		item.Transparency = transparency
		item.Inset = inset or false
		item.Parent = parent
	end)
end

--==============================================================
-- SELECTION
--==============================================================

local function updateDeletePanel()
	if not deletePanel then
		return
	end

	local active = selectedPart ~= nil

	deletePanel.GroupTransparency = 0

	if cancelButton then
		cancelButton.AutoButtonColor = active
		cancelButton.BackgroundTransparency = active and 0 or 0.35
	end

	if deleteButton then
		deleteButton.AutoButtonColor = active
		deleteButton.BackgroundTransparency = active and 0 or 0.35
	end
end

local function deselectPart()
	local data = selectedPart

	if not data then
		return
	end

	selectedPart = nil

	if data.connection then
		data.connection:Disconnect()
	end

	local part = data.part

	if part and part.Parent then
		pcall(function()
			part.Color = data.color
			part.Transparency = data.transparency

			if part:IsA("PartOperation") then
				part.UsePartColor = data.usePartColor
			end
		end)
	end

	updateDeletePanel()
end

local function selectPart(part)
	if not part or not part:IsA("BasePart") then
		deselectPart()
		return
	end

	if selectedPart and selectedPart.part == part then
		return
	end

	deselectPart()

	-- Ensure visual content is cleared before selection
	for _, obj in ipairs(part:GetDescendants()) do
		clearVisualContent(obj)
	end

	clearVisualContent(part)

	local data = {
		part = part,
		color = part.Color,
		transparency = part.Transparency
	}

	if part:IsA("PartOperation") then
		data.usePartColor = part.UsePartColor
		part.UsePartColor = true
	end

	-- Apply selection highlight
	part.Color = SELECT_COLOR
	part.Transparency = SELECT_TRANSPARENCY

	data.connection = part.AncestryChanged:Connect(function()
		if not part:IsDescendantOf(Workspace) then
			deselectPart()
		end
	end)

	selectedPart = data

	updateDeletePanel()
end

--==============================================================
-- DELETE
--==============================================================

local function deleteSelectedPart()
	if not selectedPart then
		return
	end

	local data = selectedPart
	local part = data.part

	selectedPart = nil

	if data.connection then
		data.connection:Disconnect()
	end

	if part and part.Parent then
		part:Destroy()
	end

	updateDeletePanel()
end

--==============================================================
-- BUTTONS
--==============================================================

local function createDeleteButton(parent, name, text, color, position, anchor)
	local button = create("TextButton", name, parent, {
		Size = UDim2.fromScale(0.475, 0.8),
		Position = position,
		AnchorPoint = anchor,

		BackgroundColor3 = color,
		BackgroundTransparency = 0.35,

		BorderSizePixel = 0,

		Text = text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,

		AutoButtonColor = false,

		ZIndex = 102
	})

	create("UIPadding", "UIPadding", button, {
		PaddingTop = UDim.new(0.2, 0),
		PaddingBottom = UDim.new(0.2, 0)
	})

	if name == "cancel" then
		corner(button, 0.2, 1, 0.25, 1, 0.25)
	else
		corner(button, 0.2, 0.25, 1, 0.25, 1)
	end

	shadow(button, 0.3, 0.2, true)

	return button
end

--==============================================================
-- PANEL
--==============================================================

local function openDeletePanel()
	if deletePanel then
		return
	end

	deleteGui = playerGui:FindFirstChild("DeleteToolsGui")

	if not deleteGui then
		deleteGui = create("ScreenGui", "DeleteToolsGui", playerGui, {
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Global,
			DisplayOrder = 999
		})
	end

	deletePanel = create("CanvasGroup", "DeleteToolPanel", deleteGui, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.05),
		Size = UDim2.fromScale(0.201492533, 0.0570469797),

		BackgroundColor3 = Color3.fromRGB(59, 59, 59),
		BackgroundTransparency = 0,

		BorderSizePixel = 0,

		GroupTransparency = 0,

		ZIndex = 101
	})

	corner(deletePanel, 1)
	shadow(deletePanel, 0.3, 0.5, false)

	cancelButton = createDeleteButton(
		deletePanel,
		"cancel",
		"cancel[" .. CANCEL_KEY.Name .. "]",
		Color3.fromRGB(141, 141, 141),
		UDim2.fromScale(0.015, 0.5),
		Vector2.new(0, 0.5)
	)

	deleteButton = createDeleteButton(
		deletePanel,
		"delete",
		"delete[" .. DELETE_KEY.Name .. "]",
		Color3.fromRGB(165, 0, 0),
		UDim2.fromScale(0.985, 0.5),
		Vector2.new(1, 0.5)
	)

	cancelButton.Activated:Connect(deselectPart)
	deleteButton.Activated:Connect(deleteSelectedPart)

	updateDeletePanel()
end

local function closeDeletePanel()
	deselectPart()

	if deletePanel then
		deletePanel:Destroy()

		deletePanel = nil
		cancelButton = nil
		deleteButton = nil
	end
end

--==============================================================
-- TOOL
--==============================================================

local function removeDeleteTool()
	closeDeletePanel()

	if deleteTool then
		deleteTool:Destroy()
		deleteTool = nil
	end
end

local function giveDeleteTool(backpack)
	removeDeleteTool()

	local tool = create("Tool", TOOL_NAME, backpack, {
		RequiresHandle = false,
		CanBeDropped = false
	})

	tool.Equipped:Connect(function()
		local character = localPlayer.Character
		local mouse = localPlayer:GetMouse()

		mouse.TargetFilter = character

		openDeletePanel()
	end)

	tool.Unequipped:Connect(function()
		local mouse = localPlayer:GetMouse()

		mouse.TargetFilter = nil

		closeDeletePanel()
	end)

	tool.Activated:Connect(function()
		if not deletePanel then
			return
		end

		local mouse = localPlayer:GetMouse()
		local target = mouse.Target

		if target and target:IsA("BasePart") then
			selectPart(target)
		else
			deselectPart()
		end
	end)

	deleteTool = tool
end

--==============================================================
-- INPUT
--==============================================================

UserInputService.InputBegan:Connect(function(input)
	if UserInputService:GetFocusedTextBox() then
		return
	end

	if input.KeyCode == DELETE_KEY then
		deleteSelectedPart()

	elseif input.KeyCode == CANCEL_KEY then
		deselectPart()
	end
end)

--==============================================================
-- CHARACTER
--==============================================================

localPlayer.CharacterRemoving:Connect(function()
	closeDeletePanel()
end)

localPlayer.ChildAdded:Connect(function(child)
	if deleteEnabled and child:IsA("Backpack") then
		giveDeleteTool(child)
	end
end)

--==============================================================
-- ENABLE / DISABLE
--==============================================================

local function setDeleteEnabled(enabled)
	enabled = enabled == true

	if enabled == deleteEnabled then
		return
	end

	deleteEnabled = enabled

	if deleteEnabled then
		giveDeleteTool(localPlayer:WaitForChild("Backpack"))
	else
		removeDeleteTool()
	end
end

--==============================================================
-- START
--==============================================================

setDeleteEnabled(true)

-- Disable:
-- setDeleteEnabled(false)
