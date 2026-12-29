--[[
    HUB V1 - FULL CLIENT SIDE
    Install: StarterPlayer > StarterPlayerScripts > LocalScript

    Satu ScreenGui dibuat oleh script ini.
    Seluruh konfigurasi UI menggunakan Instance hierarchy termasuk StringValue.
    Seluruh perubahan karakter/world bersifat lokal pada client ini.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

--==============================================================
-- CONFIGURATION
--==============================================================

local ON_COLOR = Color3.fromRGB(0, 255, 94)
local OFF_COLOR = Color3.fromRGB(212, 0, 0)

local DEFAULT_BIGHEAD_STATUS = "f"
local DEFAULT_HEAD_SIZE = "2.5, 2.5, 2.5"
local DEFAULT_HEAD_COLOR = "255, 0, 0"
local DEFAULT_WHITELIST = ""

local HEAD_TRANSPARENCY = 0.5
local FOG_DISTANCE = 100000
local BATCH_SIZE = 1000

local TOOL_NAME = "delete"
local DELETE_KEY = Enum.KeyCode.LeftAlt
local CANCEL_KEY = Enum.KeyCode.F4
local SELECT_COLOR = Color3.fromRGB(255, 0, 0)
local SELECT_TRANSPARENCY = 0.5
local IDLE_GROUP_TRANSPARENCY = 0.5
local ACTIVE_GROUP_TRANSPARENCY = 0

local WARN_COLOR = Color3.fromRGB(242, 186, 42)
local MAX_HEAD_SIZE = Vector3.new(6, 6, 6)

--==============================================================
-- INSTANCE HELPERS
--==============================================================

local function create(className, name, parent, properties)
	local object = Instance.new(className)
	object.Name = name or className

	if properties then
		for property, value in pairs(properties) do
			local ok, message = pcall(function()
				object[property] = value
			end)
			if not ok then
				warn(("UI property %s failed on %s: %s"):format(property, object.Name, tostring(message)))
			end
		end
	end

	object.Parent = parent
	return object
end

local function corner(parent, radius, topLeft, topRight, bottomLeft, bottomRight)
	local item = create("UICorner", "UICorner", parent, {
		CornerRadius = UDim.new(radius, 0),
	})

	if topLeft ~= nil then
		pcall(function()
			item.TopLeftRadius = UDim.new(topLeft, 0)
			item.TopRightRadius = UDim.new(topRight, 0)
			item.BottomLeftRadius = UDim.new(bottomLeft, 0)
			item.BottomRightRadius = UDim.new(bottomRight, 0)
		end)
	end

	return item
end

local function shadow(parent, blur, transparency, inset)
	-- UIShadow bukan class standar pada semua versi Roblox.
	-- Jika tersedia, properti dipasang; jika tidak, UI tetap berjalan.
	pcall(function()
		local item = Instance.new("UIShadow")
		item.BlurRadius = UDim.new(blur, 0)
		item.Transparency = transparency
		if inset then
			item.Inset = true
		end
		item.Parent = parent
	end)
end

local function label(parent, name, text, size, position, anchor, properties)
	local values = {
		Text = text,
		Size = size,
		Position = position,
		AnchorPoint = anchor or Vector2.zero,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 14,
		TextWrapped = true,
		TextScaled = true,
		Font = Enum.Font.RobotoMono,
		TextXAlignment = Enum.TextXAlignment.Left,
	}

	if properties then
		for key, value in pairs(properties) do
			values[key] = value
		end
	end

	return create("TextLabel", name, parent, values)
end

---------------------------------------------------------------------------------------

local function makeRow(parent, name, titleText, inputKind, initialValue, placeholder)
	local row = create("Frame", name, parent, {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Color3.fromRGB(49, 49, 49),
		BorderSizePixel = 0,
	})

	local status = create("StringValue", "status", row, {
		Value = initialValue or "",
	})

	local wrapper = create("Frame", "wrapper", row, {
		Size = UDim2.new(0.99, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})

	create("UIListLayout", "UIListLayout", wrapper, {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})

	if inputKind == "toggle" then
		local button = create("TextButton", "TextButton", wrapper, {
			Size = UDim2.new(0, 50, 0.8, 0),
			BackgroundColor3 = OFF_COLOR,
			BorderSizePixel = 0,
			Text = "",
			TextTransparency = 1,
			AutoButtonColor = true,
		})
		if name == "2-deleteTools" then
			corner(button, 0.2, 0.2, 0.2, 0.2, 1)
		else
			corner(button, 0.2, 0.2, 1, 0.2, 0.2)
		end

		label(row, "title", titleText,
			UDim2.new(0.949, 0, 0.55, 0),
			UDim2.new(0.5, 0, 0.5, 0),
			Vector2.new(0.5, 0.5))

		return row, status, button
	end

	local box = create("TextBox", "TextBox", wrapper, {
		Size = UDim2.new(0, 100, 0, 24),
		BackgroundColor3 = Color3.fromRGB(81, 81, 81),
		BorderSizePixel = 0,
		Font = Enum.Font.RobotoMono,
		TextSize = 14,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		PlaceholderColor3 = Color3.fromRGB(127, 127, 127),
		PlaceholderText = placeholder or "",
		Text = initialValue or "",
		TextWrapped = true,
		ClearTextOnFocus = name == "2-bigHead-configSize"
			or name == "3-bigHead-configColor",
	})
	if name == "4-bigHead-whitelist" then
		corner(box, 0.2, 0.2, 0.2, 0.2, 1)
	else
		corner(box, 0.2)
	end

	label(row, "title", titleText,
		UDim2.new(0.949, 0, 0.55, 0),
		UDim2.new(0.5, 0, 0.5, 0),
		Vector2.new(0.5, 0.5))

	return row, status, box
end

--==============================================================
-- SINGLE SCREEN GUI + COMPLETE UI HIERARCHY
--==============================================================

local oldGui = playerGui:FindFirstChild("HubV1Gui")
if oldGui then
	oldGui:Destroy()
end

local screenGui = create("ScreenGui", "HubV1Gui", playerGui, {
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = false,
})

local mainFrame = create("CanvasGroup", "main-frame", screenGui, {
	Size = UDim2.new(0.27, 0, 0.63, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BorderSizePixel = 0,
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.3,
	GroupTransparency = 0,
})

local mainCorner = corner(mainFrame, 0.06, 0.06, 0.06, 0.06, 0.06)
shadow(mainFrame, 0.1, 0.5, false)

local navbar = create("Frame", "navbar", mainFrame, {
	Size = UDim2.new(0.97, 0, 0.075, 0),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.0125, 0),
	BorderSizePixel = 0,
	BackgroundColor3 = Color3.fromRGB(66, 66, 66),
	ZIndex = 3,
})
corner(navbar, 1, 1, 1, 0.25, 0.25)
shadow(navbar, 0.5, 0.5, false)

local buttonWrapper = create("Frame", "button-wrapper", navbar, {
	Size = UDim2.new(0.98, 0, 1, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
})

create("UIListLayout", "UIListLayout", buttonWrapper, {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0.01, 0),
})

local closeButton = create("TextButton", "2-close", buttonWrapper, {
	Size = UDim2.new(0.1, 0, 0.8, 0),
	BackgroundColor3 = Color3.fromRGB(113, 113, 113),
	BorderSizePixel = 0,
	Text = "",
	TextTransparency = 1,
})

corner(closeButton, 0.25, 0.25, 1, 0.25, 0.25)

-- CLOSE: UIShadow 1
shadow(closeButton, 0.25, 0.5, false)

-- CLOSE: UIShadow 2
shadow(closeButton, 0.300000012, 0.200000003, true)

label(closeButton, "X", "X", UDim2.new(1, 0, 0.8, 0),
	UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), {
		Font = Enum.Font.FredokaOne,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Color3.fromRGB(193, 193, 193),
	})

local minimizeButton = create("TextButton", "1-minimize", buttonWrapper, {
	Size = UDim2.new(0, 36, 0.8, 0),
	BackgroundColor3 = Color3.fromRGB(113, 113, 113),
	BorderSizePixel = 0,
	Text = "",
	TextTransparency = 1,
})

corner(minimizeButton, 0.25)

-- MINIMIZE: UIShadow 1
shadow(minimizeButton, 0.25, 0.5, false)

-- MINIMIZE: UIShadow 2
shadow(minimizeButton, 0.300000012, 0.200000003, true)

local stripIcon = create("Frame", "strip-icon", minimizeButton, {
	Size = UDim2.new(0, 14, 0, 3),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Color3.fromRGB(193, 193, 193),
	BorderSizePixel = 0,
})

corner(stripIcon, 1)

local squareIcon = create("Frame", "square-icon", minimizeButton, {
	Size = UDim2.new(0, 10, 0, 10),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
})
corner(squareIcon, 0.2)
create("UIStroke", "UIStroke", squareIcon, {
	Color = Color3.fromRGB(193, 193, 193),
	Thickness = 2,
})

label(navbar, "title", "hub-v1 by kanx",
	UDim2.new(0.949, 0, 0.8, 0),
	UDim2.new(0.5, 0, 0.5, 0),
	Vector2.new(0.5, 0.5), {
		Font = Enum.Font.RobotoMono,
	})

local layout = create("ScrollingFrame", "layout", mainFrame, {
	Size = UDim2.new(0.97, 0, 0.87, 0),
	Position = UDim2.new(0.5, 0, 0.98, 0),
	AnchorPoint = Vector2.new(0.5, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100),
	ScrollBarThickness = 6,
	Active = true,
	ZIndex = 2,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
})

create("UIListLayout", "UIListLayout", layout, {
	Padding = UDim.new(0, 5),
	SortOrder = Enum.SortOrder.LayoutOrder,
})

local category1 = create("CanvasGroup", "1-category", layout, {
	Size = UDim2.new(0.975, 0, 0, 120),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 1,
})
corner(category1, 0.12)
create("UIListLayout", "30px", category1, {
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
})

local bigHeadRow, bigHeadStatus, bigHeadButton =
	makeRow(category1, "1-bigHead", "big-head", "toggle", DEFAULT_BIGHEAD_STATUS)
bigHeadRow.LayoutOrder = 1

local sizeRow, sizeStatus, sizeBox =
	makeRow(category1, "2-bigHead-configSize", "big-head.config.size", "text",
		DEFAULT_HEAD_SIZE, "X, Y, Z")
sizeRow.LayoutOrder = 2

local colorRow, colorStatus, colorBox =
	makeRow(category1, "3-bigHead-configColor", "big-head.config.color", "text",
		DEFAULT_HEAD_COLOR, "RRR, GGG, BBB")
colorRow.LayoutOrder = 3

local whitelistRow, whitelistStatus, whitelistBox =
	makeRow(category1, "4-bigHead-whitelist", "big-head.whitelist", "text",
		DEFAULT_WHITELIST, "username.usr")
whitelistRow.LayoutOrder = 4

local category2 = create("CanvasGroup", "2-category", layout, {
	Size = UDim2.new(0.975, 0, 0, 60),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 2,
})
corner(category2, 0.25)
create("UIListLayout", "30px", category2, {
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
})

local potatoRow, potatoStatus, potatoButton =
	makeRow(category2, "1-potatoGraphics", "potato-graphics[can't undo]", "toggle", "f")
potatoRow.LayoutOrder = 1

local potatoTitle = potatoRow:FindFirstChild("title")
potatoTitle.RichText = true
potatoTitle.Text = 'potato-graphics<font color="#' .. WARN_COLOR:ToHex() .. '">[can\'t undo]</font>'

--------------------------------------------------------------------------------------

local deleteRow, deleteStatus, deleteToggleButton =
	makeRow(category2, "2-deleteTools", "get:delete-tools", "toggle", "f")
deleteRow.LayoutOrder = 2

local deleteTitle = deleteRow:FindFirstChild("title")
deleteTitle.RichText = true
deleteTitle.Text = 'get:<font color="#' .. WARN_COLOR:ToHex() .. '">delete-tools</font>'

--==============================================================
-- FRAME LOGIC: MINIMIZE + DRAG
--==============================================================

local originalSize = mainFrame.Size
local originalNavbarPosition = navbar.Position
local originalNavbarSize = navbar.Size

local originalCorners = {
	mainCorner.TopLeftRadius,
	mainCorner.TopRightRadius,
	mainCorner.BottomLeftRadius,
	mainCorner.BottomRightRadius,
}

local minimized = false
local function keepFrameInsideScreen()
	local screenSize = screenGui.AbsoluteSize
	local framePosition = mainFrame.AbsolutePosition - screenGui.AbsolutePosition
	local frameSize = mainFrame.AbsoluteSize

	local offsetX, offsetY = 0, 0

	if framePosition.X < 0 then
		offsetX = -framePosition.X
	elseif framePosition.X + frameSize.X > screenSize.X then
		offsetX = screenSize.X - (framePosition.X + frameSize.X)
	end

	if framePosition.Y < 0 then
		offsetY = -framePosition.Y
	elseif framePosition.Y + frameSize.Y > screenSize.Y then
		offsetY = screenSize.Y - (framePosition.Y + frameSize.Y)
	end

	mainFrame.Position = UDim2.new(
		mainFrame.Position.X.Scale,
		mainFrame.Position.X.Offset + offsetX,
		mainFrame.Position.Y.Scale,
		mainFrame.Position.Y.Offset + offsetY
	)
end

minimizeButton.Activated:Connect(function()
	minimized = not minimized

	if minimized then
		stripIcon.Visible = false
		squareIcon.Visible = true
		layout.Visible = false

		mainFrame.Size = UDim2.new(
			mainFrame.Size.X.Scale,
			mainFrame.Size.X.Offset,
			0.067,
			0
		)

		mainCorner.TopLeftRadius = UDim.new(1, 0)
		mainCorner.TopRightRadius = UDim.new(1, 0)
		mainCorner.BottomLeftRadius = UDim.new(0.25, 0)
		mainCorner.BottomRightRadius = UDim.new(0.25, 0)

		navbar.Position = UDim2.new(
			navbar.Position.X.Scale,
			navbar.Position.X.Offset,
			0.125,
			0
		)
		navbar.Size = UDim2.new(
			navbar.Size.X.Scale,
			navbar.Size.X.Offset,
			0.751,
			0
		)
	else
		stripIcon.Visible = true
		squareIcon.Visible = false
		layout.Visible = true

		mainFrame.Size = originalSize

		mainCorner.TopLeftRadius = originalCorners[1]
		mainCorner.TopRightRadius = originalCorners[2]
		mainCorner.BottomLeftRadius = originalCorners[3]
		mainCorner.BottomRightRadius = originalCorners[4]

		navbar.Position = originalNavbarPosition
		navbar.Size = originalNavbarSize
	end

	task.defer(keepFrameInsideScreen)
end)

closeButton.Activated:Connect(function()
	screenGui.Enabled = false
end)

local dragging = false
local dragStart
local startPosition
local dragInput

navbar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = mainFrame.Position
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (
		input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		) then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
		dragInput = nil
	end
end)

--==============================================================
-- BIGHEAD LOGIC
--==============================================================

local bigHeadEnabled = false
local headSize
local headColor
local whitelist = {}
local headRecords = {}
local playerConnections = {}

local function restoreHead(head)
	local record = headRecords[head]
	if not record then
		return
	end

	headRecords[head] = nil

	for _, connection in ipairs(record.connections) do
		connection:Disconnect()
	end

	if head.Parent then
		pcall(function()
			head.Size = record.size
			head.Color = record.color
			head.Transparency = record.transparency
			head.Massless = record.massless
		end)
	end

	if record.mesh and record.mesh.Parent then
		pcall(function()
			record.mesh.Scale = record.meshScale
		end)
	end
end

local function applyHead(player)
	if player == localPlayer then
		return
	end

	local character = player.Character
	local head = character and character:FindFirstChild("Head")

	if not head or not head:IsA("BasePart") then
		return
	end

	if not bigHeadEnabled or whitelist[string.lower(player.Name)] then
		restoreHead(head)
		return
	end

	local record = headRecords[head]
	if not record then
		record = {
			size = head.Size,
			color = head.Color,
			transparency = head.Transparency,
			massless = head.Massless,
			connections = {},
		}

		local mesh = head:FindFirstChildWhichIsA("SpecialMesh")
		if mesh and mesh.MeshType == Enum.MeshType.FileMesh then
			record.mesh = mesh
			record.meshScale = mesh.Scale
		end

		headRecords[head] = record

		local applying = false
		local function reapply()
			if applying or not bigHeadEnabled or not head.Parent then
				return
			end
			applying = true
			task.defer(function()
				if head.Parent and bigHeadEnabled then
					pcall(function()
						head.Massless = true
						head.Transparency = HEAD_TRANSPARENCY
						if headSize then
							head.Size = headSize
							if record.mesh and record.mesh.Parent then
								local base = record.size
								if base.X ~= 0 and base.Y ~= 0 and base.Z ~= 0 then
									record.mesh.Scale = Vector3.new(
										record.meshScale.X * headSize.X / base.X,
										record.meshScale.Y * headSize.Y / base.Y,
										record.meshScale.Z * headSize.Z / base.Z
									)
								end
							end
						end
						if headColor then
							head.Color = headColor
						end
					end)
				end
				applying = false
			end)
		end

		table.insert(record.connections, head:GetPropertyChangedSignal("Size"):Connect(reapply))
		table.insert(record.connections, head:GetPropertyChangedSignal("Color"):Connect(reapply))
		table.insert(record.connections, head:GetPropertyChangedSignal("Transparency"):Connect(reapply))
		table.insert(record.connections, head.AncestryChanged:Connect(function()
			if not head:IsDescendantOf(game) then
				restoreHead(head)
			end
		end))
	end

	pcall(function()
		head.Massless = true
		head.Transparency = HEAD_TRANSPARENCY

		if headSize then
			head.Size = headSize
			if record.mesh and record.mesh.Parent then
				local base = record.size
				if base.X ~= 0 and base.Y ~= 0 and base.Z ~= 0 then
					record.mesh.Scale = Vector3.new(
						record.meshScale.X * headSize.X / base.X,
						record.meshScale.Y * headSize.Y / base.Y,
						record.meshScale.Z * headSize.Z / base.Z
					)
				end
			end
		end

		if headColor then
			head.Color = headColor
		end
	end)
end

local function updateAllHeads()
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer then
			applyHead(player)
		end
	end
end

local function parseToggle(value)
	if value == "t" then
		return true
	elseif value == "f" then
		return false
	end
	return nil
end

local function parseTriple(value)
	local a, b, c = string.match(value, "^%s*([^,]+),%s*([^,]+),%s*([^,]+)%s*$")
	a, b, c = tonumber(a), tonumber(b), tonumber(c)
	if a and b and c then
		return a, b, c
	end
	return nil
end

local function parseSize(value)
	local x, y, z

	local single = tonumber(string.match(value, "^%s*([^,]+)%s*$"))

	if single then
		x, y, z = single, single, single
	else
		x, y, z = parseTriple(value)
	end

	if not x then
		return nil
	end

	if x <= 0 or y <= 0 or z <= 0 then
		return nil
	end

	if x > MAX_HEAD_SIZE.X
		or y > MAX_HEAD_SIZE.Y
		or z > MAX_HEAD_SIZE.Z then
		return nil
	end

	return Vector3.new(x, y, z)
end

local function parseColor(value)
	local r, g, b = parseTriple(value)
	if not r then
		return nil
	end

	for _, number in ipairs({r, g, b}) do
		if not (number >= 0 and number <= 255 and number % 1 == 0) then
			return nil
		end
	end

	return Color3.fromRGB(r, g, b)
end

local function parseWhitelist(value)
	local names = {}
	for name in string.gmatch(value, "[^%.%s]+") do
		names[string.lower(name)] = true
	end
	return names
end

local function bindTextValue(status, textBox, parser, callback)
	local lastValid = status.Value

	local function refresh()
		local result = parser(status.Value)
		if result == nil then
			status.Value = lastValid
			textBox.Text = lastValid
			return
		end

		lastValid = status.Value
		textBox.Text = status.Value
		callback(result)
	end

	status.Changed:Connect(refresh)

	textBox.FocusLost:Connect(function()
		if parser(textBox.Text) ~= nil then
			status.Value = textBox.Text
		else
			textBox.Text = status.Value
		end
	end)

	refresh()
end

bindTextValue(sizeStatus, sizeBox, parseSize, function(value)
	headSize = value
	updateAllHeads()
end)

bindTextValue(colorStatus, colorBox, parseColor, function(value)
	headColor = value
	updateAllHeads()
end)

bindTextValue(whitelistStatus, whitelistBox, parseWhitelist, function(value)
	whitelist = value
	updateAllHeads()
end)

local lastBigHeadStatus = DEFAULT_BIGHEAD_STATUS

local function refreshBigHead()
	local result = parseToggle(bigHeadStatus.Value)
	if result == nil then
		bigHeadStatus.Value = lastBigHeadStatus
		return
	end

	lastBigHeadStatus = bigHeadStatus.Value
	bigHeadEnabled = result
	bigHeadButton.BackgroundColor3 = if result then ON_COLOR else OFF_COLOR
	updateAllHeads()
end

bigHeadStatus.Changed:Connect(refreshBigHead)
refreshBigHead()

bigHeadButton.Activated:Connect(function()
	bigHeadStatus.Value = if bigHeadEnabled then "f" else "t"
end)

local function watchPlayer(player)
	if player == localPlayer or playerConnections[player] then
		return
	end

	local connection = player.CharacterAdded:Connect(function(character)
		local head = character:WaitForChild("Head", 10)
		if head and player.Parent == Players then
			applyHead(player)
		end
	end)

	playerConnections[player] = connection

	if player.Character then
		task.spawn(function()
			local head = player.Character:WaitForChild("Head", 10)
			if head and player.Parent == Players then
				applyHead(player)
			end
		end)
	end
end

Players.PlayerAdded:Connect(watchPlayer)

Players.PlayerRemoving:Connect(function(player)
	local connection = playerConnections[player]
	if connection then
		connection:Disconnect()
		playerConnections[player] = nil
	end

	if player.Character then
		local head = player.Character:FindFirstChild("Head")
		if head then
			restoreHead(head)
		end
	end
end)

for _, player in ipairs(Players:GetPlayers()) do
	watchPlayer(player)
end

--==============================================================
-- POTATO GRAPHICS LOGIC
--==============================================================

local potatoEnabled = false
local potatoConnections = {}
local POTATO_ATTRIBUTE = "PotatoMode"

local function keepEmpty(instance, property)
	local function clear()
		pcall(function()
			if instance[property] ~= "" then
				instance[property] = ""
			end
		end)
	end

	local ok, connection = pcall(function()
		return instance:GetPropertyChangedSignal(property):Connect(clear)
	end)

	if ok and connection then
		table.insert(potatoConnections, connection)
	end

	clear()
end

local function keepNoFog()
	if Lighting.FogStart ~= FOG_DISTANCE then
		Lighting.FogStart = FOG_DISTANCE
	end
	if Lighting.FogEnd ~= FOG_DISTANCE then
		Lighting.FogEnd = FOG_DISTANCE
	end
end

local function cleanInstance(instance)
	if instance:IsA("Decal")
		or instance:IsA("SurfaceAppearance")
		or instance:IsA("Atmosphere")
		or instance:IsA("Clouds") then
		instance:Destroy()

	elseif instance:IsA("ImageLabel") then
		keepEmpty(instance, "Image")

	elseif instance:IsA("ImageButton") then
		keepEmpty(instance, "Image")
		keepEmpty(instance, "HoverImage")
		keepEmpty(instance, "PressedImage")

	elseif instance:IsA("MeshPart") then
		keepEmpty(instance, "TextureID")

	elseif instance:IsA("SpecialMesh") then
		keepEmpty(instance, "TextureId")
	end
end

local function safeClean(instance)
	pcall(cleanInstance, instance)
end

local function enablePotato()
	if potatoEnabled then
		return
	end
	potatoEnabled = true

	local roots = {workspace, Lighting, playerGui}

	for _, root in ipairs(roots) do
		table.insert(potatoConnections, root.DescendantAdded:Connect(function(instance)
			task.defer(safeClean, instance)
		end))
	end

	table.insert(potatoConnections, Lighting:GetPropertyChangedSignal("FogStart"):Connect(keepNoFog))
	table.insert(potatoConnections, Lighting:GetPropertyChangedSignal("FogEnd"):Connect(keepNoFog))
	keepNoFog()

	task.spawn(function()
		local count = 0
		for _, root in ipairs(roots) do
			for _, instance in ipairs(root:GetDescendants()) do
				if not potatoEnabled then
					return
				end
				safeClean(instance)
				count += 1
				if count % BATCH_SIZE == 0 then
					task.wait()
				end
			end
		end
	end)
end

local function refreshPotato()
	if potatoStatus.Value ~= "t" and potatoStatus.Value ~= "f" then
		potatoStatus.Value = if potatoEnabled then "t" else "f"
		return
	end

	local requested = potatoStatus.Value == "t"
	potatoButton.BackgroundColor3 = if requested then ON_COLOR else OFF_COLOR

	-- Sesuai logic sumber: Potato Graphics bersifat permanen setelah diaktifkan.
	if requested and not potatoEnabled then
		localPlayer:SetAttribute(POTATO_ATTRIBUTE, true)
		enablePotato()
	elseif potatoEnabled then
		potatoStatus.Value = "t"
	end
end

potatoStatus.Value = if localPlayer:GetAttribute(POTATO_ATTRIBUTE) then "t" else "f"
potatoStatus.Changed:Connect(refreshPotato)
refreshPotato()

potatoButton.Activated:Connect(function()
	if not potatoEnabled then
		potatoStatus.Value = "t"
	end
end)

--==============================================================
-- DELETE TOOLS LOGIC (PANEL REUSES THE SAME SCREEN GUI)
--==============================================================

local deleteEnabled = false
local deleteTool
local deletePanel
local cancelButton
local deleteButton
local selectedPart

local function updateDeletePanel()
	if not deletePanel then
		return
	end

	local active = selectedPart ~= nil
	deletePanel.GroupTransparency = if active then ACTIVE_GROUP_TRANSPARENCY else IDLE_GROUP_TRANSPARENCY

	if cancelButton then
		cancelButton.AutoButtonColor = active
	end
	if deleteButton then
		deleteButton.AutoButtonColor = active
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

			if part:IsA("MeshPart") then
				part.TextureID = data.texture
			elseif part:IsA("PartOperation") then
				part.UsePartColor = data.usePartColor
			end

			if data.mesh and data.mesh.Parent then
				data.mesh.TextureId = data.meshTexture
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

	local data = {
		part = part,
		color = part.Color,
		transparency = part.Transparency,
	}

	if part:IsA("MeshPart") then
		data.texture = part.TextureID
		part.TextureID = ""
	elseif part:IsA("PartOperation") then
		data.usePartColor = part.UsePartColor
		part.UsePartColor = true
	end

	local mesh = part:FindFirstChildWhichIsA("SpecialMesh")
	if mesh then
		data.mesh = mesh
		data.meshTexture = mesh.TextureId
		mesh.TextureId = ""
	end

	part.Color = SELECT_COLOR
	part.Transparency = SELECT_TRANSPARENCY

	data.connection = part.AncestryChanged:Connect(function()
		if not part:IsDescendantOf(workspace) then
			deselectPart()
		end
	end)

	selectedPart = data
	updateDeletePanel()
end

local function deleteSelectedPart()
	if not selectedPart then
		return
	end

	local part = selectedPart.part
	if selectedPart.connection then
		selectedPart.connection:Disconnect()
	end

	selectedPart = nil

	if part and part.Parent then
		part:Destroy()
	end

	updateDeletePanel()
end

local function createDeleteButton(parent, name, text, color, position, anchor, radius, topRight)
	local button = create("TextButton", name, parent, {
		Text = text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		AnchorPoint = anchor,
		Position = position,
		Size = UDim2.fromScale(0.475, 0.8),
		AutoButtonColor = false,
	})

	local padding = create("UIPadding", "UIPadding", button, {
		PaddingTop = UDim.new(0.2, 0),
		PaddingBottom = UDim.new(0.2, 0),
	})

	if name == "cancel" then
		corner(button, 0.2, 1, 0.25, 1, 0.25)
	else
		corner(button, 0.2, 0.25, 1, 0.25, 1)
	end

	shadow(button, 0.3, 0.2, true)

	return button
end

local function openDeletePanel()
	if deletePanel then
		return
	end

	deletePanel = create("CanvasGroup", "DeleteToolPanel", screenGui, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.05),
		Size = UDim2.fromScale(0.201492533, 0.0570469797),
		BackgroundColor3 = Color3.fromRGB(59, 59, 59),
		BorderSizePixel = 0,
		GroupTransparency = IDLE_GROUP_TRANSPARENCY,
		ZIndex = 20,
	})
	corner(deletePanel, 1)
	shadow(deletePanel, 0.3, 0.5, false)

	cancelButton = createDeleteButton(
		deletePanel,
		"cancel",
		"cancel[" .. CANCEL_KEY.Name .. "]",
		Color3.fromRGB(141, 141, 141),
		UDim2.fromScale(0.015, 0.5),
		Vector2.new(0, 0.5),
		1,
		0.25
	)

	deleteButton = createDeleteButton(
		deletePanel,
		"delete",
		"delete[" .. DELETE_KEY.Name .. "]",
		Color3.fromRGB(165, 0, 0),
		UDim2.fromScale(0.985, 0.5),
		Vector2.new(1, 0.5),
		0.25,
		1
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
		CanBeDropped = false,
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
		local mouse = localPlayer:GetMouse()
		if not deletePanel then
			return
		end

		local target = mouse.Target
		if target and target:IsA("BasePart") then
			selectPart(target)
		else
			deselectPart()
		end
	end)

	deleteTool = tool
end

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

localPlayer.CharacterRemoving:Connect(function()
	closeDeletePanel()
end)

localPlayer.ChildAdded:Connect(function(child)
	if deleteEnabled and child:IsA("Backpack") then
		giveDeleteTool(child)
	end
end)

local function refreshDeleteToggle()
	local result = parseToggle(deleteStatus.Value)

	if result == nil then
		deleteStatus.Value = if deleteEnabled then "t" else "f"
		return
	end

	deleteToggleButton.BackgroundColor3 = if result then ON_COLOR else OFF_COLOR

	if result == deleteEnabled then
		return
	end

	deleteEnabled = result

	if deleteEnabled then
		giveDeleteTool(localPlayer:WaitForChild("Backpack"))
	else
		removeDeleteTool()
	end
end

deleteStatus.Changed:Connect(refreshDeleteToggle)
refreshDeleteToggle()

deleteToggleButton.Activated:Connect(function()
	deleteStatus.Value = if deleteEnabled then "f" else "t"
end)

--==============================================================
-- CLEANUP
--==============================================================

screenGui.Destroying:Connect(function()
	for _, connection in pairs(playerConnections) do
		connection:Disconnect()
	end

	for head in pairs(headRecords) do
		restoreHead(head)
	end

	for _, connection in ipairs(potatoConnections) do
		connection:Disconnect()
	end

	removeDeleteTool()
end)
