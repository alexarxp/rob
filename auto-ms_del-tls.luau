-- LocalScript: taruh di StarterGui
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- isi dengan ID audio, contoh: "rbxassetid://123456789"
local ONE_BUNDLES_DONE = "rbxassetid://134383970285022" -- bunyi saat 1 cycle selesai
local SELL_BUNDLES_ALERT = "rbxassetid://137350256731861" -- bunyi saat bahan habis

--------------------------------------------------------------------------------
-- PEMBUATAN UI
--------------------------------------------------------------------------------

local ROW_COLOR = Color3.new(0.168627, 0.168627, 0.168627)
local ROW_STROKE_COLOR = Color3.new(0.219608, 0.219608, 0.219608)
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

local function create(className, properties, parent)
	local object = Instance.new(className)
	for property, value in properties do
		object[property] = value
	end
	object.Parent = parent
	return object
end

local function addCorner(parent, scale)
	create("UICorner", {CornerRadius = UDim.new(scale or 1, 0)}, parent)
end

local function addInsetShadow(parent)
	create("UIShadow", {
		Inset = true,
		BlurRadius = UDim.new(0.3, 0),
		Transparency = 0.5,
	}, parent)
end

local function createTitleLabel(parent, text)
	return create("TextLabel", {
		Size = UDim2.fromScale(0.9, 0.6),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		BorderColor3 = BLACK,
		BorderSizePixel = 0,
		Font = Enum.Font.SourceSansSemibold,
		Text = text,
		TextColor3 = WHITE,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
end

local screenGui = create("ScreenGui", {
	Name = "automs-v1",
	IgnoreGuiInset = true,
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = true,
}, nil)

local mainFrame = create("Frame", {
	Name = "test",
	Size = UDim2.fromScale(0.23, 0.525),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = BLACK,
	BackgroundTransparency = 0.2,
	BorderColor3 = BLACK,
	BorderSizePixel = 0,
}, screenGui)
addCorner(mainFrame, 0.075)
create("UIDragDetector", {}, mainFrame)

local container = create("ScrollingFrame", {
	Size = UDim2.fromScale(0.98, 0.9),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Active = true,
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 1,
	BorderColor3 = BLACK,
	BorderSizePixel = 0,
	ScrollBarImageColor3 = Color3.new(0.47451, 0.47451, 0.47451),
	ScrollBarThickness = 5,
}, mainFrame)

create("Color3Value", {Name = "Off-Color", Value = Color3.new(0.847059, 0.027451, 0.027451)}, container)
create("Color3Value", {Name = "On-Color", Value = Color3.new(0.12549, 0.847059, 0)}, container)

create("UIListLayout", {
	Padding = UDim.new(0.01, 0),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.Name,
}, container)

local function createGap(name, heightScale)
	create("Frame", {
		Name = name,
		Size = UDim2.fromScale(0.340136051, heightScale),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		BorderColor3 = BLACK,
		BorderSizePixel = 0,
	}, container)
end

local function createRow(className, name, widthScale)
	local row = create(className, {
		Name = name,
		Size = UDim2.fromScale(widthScale, 0.042883113),
		BackgroundColor3 = ROW_COLOR,
		BorderColor3 = BLACK,
		BorderSizePixel = 0,
	}, container)
	addCorner(row)
	return row
end

local function createCountRow(name, itemName, wrapperColor, strokeColor)
	local row = createRow("Frame", name, 0.938775599)
	create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = ROW_STROKE_COLOR,
	}, row)

	local wrapper = create("Frame", {
		Name = "wrapper",
		Size = UDim2.fromScale(0.181, 0.8),
		Position = UDim2.fromScale(0.989130437, 0.5),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = wrapperColor,
		BorderColor3 = BLACK,
		BorderSizePixel = 0,
	}, row)
	addCorner(wrapper)
	addInsetShadow(wrapper)
	create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		BorderStrokePosition = "Center",
		Color = strokeColor,
		Thickness = 1.5,
	}, wrapper)

	local countLabel = create("TextLabel", {
		Size = UDim2.fromScale(1, 0.8),
		Position = UDim2.fromScale(0.5, 0.416666657),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		BorderColor3 = BLACK,
		BorderSizePixel = 0,
		Font = Enum.Font.SourceSansBold,
		Text = "5",
		TextColor3 = WHITE,
		TextScaled = true,
		TextWrapped = true,
	}, wrapper)
	create("UIStroke", {}, countLabel)

	createTitleLabel(row, itemName)
end

createGap("!-gap", 0.00142943719)

-- baris toggle auto MS
local toggleRow = createRow("Frame", "1-autoMSToggle", 0.938775599)
create("UIStroke", {
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	BorderStrokePosition = "Center",
	Color = ROW_STROKE_COLOR,
}, toggleRow)
create("StringValue", {Name = "status", Value = "false"}, toggleRow)

local toggleButton = create("TextButton", {
	Size = UDim2.fromScale(0.181159422, 0.8),
	Position = UDim2.fromScale(0.989130437, 0.5),
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundColor3 = Color3.new(0.847059, 0.027451, 0.027451),
	BorderColor3 = BLACK,
	BorderSizePixel = 0,
	Font = Enum.Font.SourceSans,
	Text = "",
	TextColor3 = BLACK,
	TextSize = 14,
}, toggleRow)
addCorner(toggleButton)
addInsetShadow(toggleButton)
createTitleLabel(toggleRow, "Auto MS {R = Lalt + Comma}")

-- baris estimasi waktu
local estimationRow = createRow("Frame", "111-estimation", 0.938775599)
create("UIStroke", {
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	BorderStrokePosition = "Center",
	Color = ROW_STROKE_COLOR,
}, estimationRow)
createTitleLabel(estimationRow, "estimation: -")

createGap("1111-zzz", 0.00142943719)

createCountRow("2-sugarblockbagCount", "Sugar Block Bag",
	Color3.new(0.72549, 0.564706, 0.388235), Color3.new(0.34902, 0.290196, 0.172549))
createCountRow("3-gelatinCount", "Gelatin",
	Color3.new(0.913725, 0.658824, 0.721569), Color3.new(0.282353, 0.227451, 0.34902))
createCountRow("4-waterCount", "Water",
	Color3.new(0.513726, 0.788235, 0.956863), Color3.new(0.14902, 0.27451, 0.407843))
createCountRow("5-smallBag", "Small Marshmallow Bag",
	Color3.new(0.658824, 0.835294, 0.729412), Color3.new(0.14902, 0.27451, 0.407843))

createGap("5-a", 0.00428831158)

createCountRow("6-mediumBag", "Medium Marshmallow Bag",
	Color3.new(0.909804, 0.831373, 0.545098), Color3.new(0.14902, 0.27451, 0.407843))
createCountRow("7-largeBag", "Large Marshmallow Bag",
	Color3.new(0.607843, 0.686275, 0.772549), Color3.new(0.14902, 0.27451, 0.407843))

-- baris status dan progressbar
local statusRow = createRow("CanvasGroup", "11-status", 0.939)
create("UIStroke", {
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	BorderStrokePosition = "Center",
	Color = ROW_STROKE_COLOR,
}, statusRow)

local progressFrame = create("Frame", {
	Name = "progressbar",
	Size = UDim2.fromScale(1, 1),
	Position = UDim2.fromScale(0, 0.5),
	AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = Color3.new(0.764706, 0, 0),
	BorderColor3 = BLACK,
	BorderSizePixel = 0,
}, statusRow)
addCorner(progressFrame)
create("UIShadow", {BlurRadius = UDim.new(0.5, 0), Transparency = 0.5}, progressFrame)
addInsetShadow(progressFrame)

local statusTitle = createTitleLabel(statusRow, "status:")
statusTitle.ZIndex = 2
create("UIShadow", {
	Inset = true,
	BlurRadius = UDim.new(0.3, 0),
	Mode = "Text",
	Transparency = 0.5,
}, statusTitle)

screenGui.Parent = playerGui

local doneSound = create("Sound", {Name = "oneBundleDone", SoundId = ONE_BUNDLES_DONE}, screenGui)
local sellSound = create("Sound", {Name = "sellBundlesAlert", SoundId = SELL_BUNDLES_ALERT}, screenGui)

-- tekan "-" untuk tampilkan/sembunyikan UI (logika tetap jalan)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.Minus then
		screenGui.Enabled = not screenGui.Enabled
	end
end)

--------------------------------------------------------------------------------
-- LOGIKA 1: autoMSLogic
--------------------------------------------------------------------------------
task.spawn(function()
	local button = container["1-autoMSToggle"].TextButton
	local status = button.Parent.status
	local statusLabel = container["11-status"].TextLabel
	local progressBar = container["11-status"]:WaitForChild("progressbar")

	-- Warna untuk tiap status
	local colors = {
		["true"] = Color3.fromRGB(32, 216, 0),
		["false"] = Color3.fromRGB(216, 7, 7),
	}

	-- Urutan cycle
	local steps = {
		{toolName = "Water"},
		{delay = 22},
		{toolName = "Sugar Block Bag"},
		{toolName = "Gelatin"},
		{delay = 47},
		{toolName = "Empty Bag"},
	}

	-- Animasi progressbar
	local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)

	-- Progress disimpan di sini, jadi tidak hilang saat status false
	local stepIndex = 1
	local waitEndTime = 0
	local currentTool = nil
	local currentCharacter = nil
	local hasInteracted = false
	local lastProgress = nil
	local progressTween = nil

	-- ProximityPrompt tombol E yang sedang tampil di layar
	local visiblePrompts = {}

	ProximityPromptService.PromptShown:Connect(function(prompt)
		if prompt.KeyboardKeyCode == Enum.KeyCode.E then
			visiblePrompts[prompt] = true
		end
	end)

	ProximityPromptService.PromptHidden:Connect(function(prompt)
		visiblePrompts[prompt] = nil
	end)

	-- Tampilkan progress di TextLabel
	local function setStatusText(text)
		statusLabel.Text = "status: " .. text
	end

	-- progress: 0 = 0%, 1 = 100%
	local function setProgress(progress)
		if progress == lastProgress then
			return
		end
		lastProgress = progress

		if progressTween then
			progressTween:Cancel()
		end

		local size = UDim2.new(progress, 0, progressBar.Size.Y.Scale, progressBar.Size.Y.Offset)

		-- Reset ke 0 langsung, tanpa animasi
		if progress == 0 then
			progressBar.Size = size
			return
		end

		progressTween = TweenService:Create(progressBar, tweenInfo, {Size = size})
		progressTween:Play()
	end

	local function getPrompt()
		for prompt in pairs(visiblePrompts) do
			if prompt.Parent and prompt.Enabled then
				return prompt
			end
			visiblePrompts[prompt] = nil
		end
		return nil
	end

	-- Cari tool di tangan dulu, baru di Backpack
	local function findTool(character, toolName)
		for _, location in ipairs({character, player:FindFirstChildOfClass("Backpack")}) do
			local tool = location:FindFirstChild(toolName)
			if tool and tool:IsA("Tool") then
				return tool
			end
		end
		return nil
	end

	local function resetTool()
		currentTool = nil
		hasInteracted = false
	end

	local function nextStep()
		local finishedStep = stepIndex
		stepIndex = stepIndex % #steps + 1
		resetTool()

		-- 1 cycle selesai
		if finishedStep == #steps and ONE_BUNDLES_DONE ~= "" then
			doneSound:Play()
		end

		-- Timer langsung jalan begitu masuk step delay
		local step = steps[stepIndex]
		if step.delay then
			waitEndTime = os.clock() + step.delay
		end

		if status.Value == "true" then
			setProgress(finishedStep / #steps)

			-- Tahan sebentar supaya 100% kelihatan
			if finishedStep == #steps then
				task.wait(tweenInfo.Time)
			end
		end
	end

	local function interact(prompt)
		prompt:InputHoldBegin()

		local endTime = os.clock() + prompt.HoldDuration + 0.1
		while os.clock() < endTime and status.Value == "true" and visiblePrompts[prompt] do
			task.wait()
		end

		prompt:InputHoldEnd()
	end

	-- Ubah warna tombol sesuai nilai status
	local function updateColor()
		local color = colors[status.Value]
		if color then
			button.BackgroundColor3 = color
		end
	end

	button.Activated:Connect(function()
		status.Value = status.Value == "true" and "false" or "true"
	end)

	status.Changed:Connect(updateColor)
	updateColor()
	setProgress(0)

	-- matikan toggle dan ulang cycle dari awal
	local function resetCycle()
		status.Value = "false"
		stepIndex = 1
		waitEndTime = 0
		resetTool()
		setProgress(0)
		setStatusText("off")
	end

	-- keybind reset: RightAlt + ","
	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Comma
			and UserInputService:IsKeyDown(Enum.KeyCode.RightAlt)
			and not UserInputService:GetFocusedTextBox() then
			resetCycle()
		end
	end)

	local estimationLabel = container["111-estimation"].TextLabel

	-- bahan untuk 1 bundle
	local BUNDLE_ITEMS = {"Water", "Sugar Block Bag", "Gelatin"}
	-- perkiraan waktu equip + jeda script tiap interact (detik)
	local ACTION_TIME = 1.5
	local sellAlerted = false

	local function countTool(toolName)
		local count = 0
		for _, location in {player:FindFirstChildOfClass("Backpack"), player.Character} do
			for _, child in location:GetChildren() do
				if child:IsA("Tool") and child.Name == toolName then
					count += 1
				end
			end
		end
		return count
	end

	-- lama hold prompt, diingat dari prompt terakhir yang tampil
	local holdDuration = 0

	-- total waktu dari step tertentu sampai akhir cycle
	local function getCycleTime(fromStep)
		local total = 0
		for index = fromStep, #steps do
			local step = steps[index]
			if not step.delay then
				total += ACTION_TIME + holdDuration
			elseif index == stepIndex and fromStep > 1 then
				total += math.max(waitEndTime - os.clock(), 0)
			else
				total += step.delay
			end
		end
		return total
	end

	local function updateInfo()
		if status.Value ~= "true" then
			estimationLabel.Text = "estimation: -"
			sellAlerted = false
			return
		end

		local prompt = getPrompt()
		if prompt then
			holdDuration = prompt.HoldDuration
		end

		local bundles = math.huge
		local hasAnyItem = false
		for _, toolName in BUNDLE_ITEMS do
			local count = countTool(toolName)
			bundles = math.min(bundles, count)
			hasAnyItem = hasAnyItem or count > 0
		end

		-- bundle yang belum diproses + sisa cycle yang sedang jalan
		local total = bundles * getCycleTime(1)
		if stepIndex > 1 then
			total += getCycleTime(stepIndex)
		end
		estimationLabel.Text = "estimation: " .. math.ceil(total / 60) .. " min"

		-- alert sekali saat bahan habis dan cycle terakhir sudah selesai
		if hasAnyItem then
			sellAlerted = false
		elseif stepIndex == 1 and not sellAlerted and not doneSound.IsPlaying then
			sellAlerted = true
			if SELL_BUNDLES_ALERT ~= "" then
				sellSound:Play()
			end
		end
	end

	status.Changed:Connect(updateInfo)

	task.spawn(function()
		while true do
			-- lewati saat character/Backpack belum siap
			if player.Character and player:FindFirstChildOfClass("Backpack") then
				updateInfo()
			end
			task.wait(0.5)
		end
	end)

	-- Loop utama
	while true do
		task.wait(0.2)
		local step = steps[stepIndex]

		-- Delay tetap dihitung walaupun status false
		if step.delay then
			local remaining = math.ceil(waitEndTime - os.clock())
			if remaining <= 0 then
				nextStep()
			elseif status.Value == "true" then
				setStatusText("wait " .. remaining .. "s")
				setProgress((stepIndex - 1 + (step.delay - remaining) / step.delay) / #steps)
			else
				setStatusText("wait " .. remaining .. "s (off)")
			end
			continue
		end

		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		-- Kalau mati atau respawn, tool yang hilang tidak dianggap selesai
		if not humanoid or humanoid.Health <= 0 or character ~= currentCharacter then
			resetTool()
			currentCharacter = character
			if not humanoid or humanoid.Health <= 0 then
				setStatusText("waiting character")
				continue
			end
		end

		-- Tool hilang / unhold / ganti nama setelah di-interact = step selesai
		if currentTool and hasInteracted and (currentTool.Parent ~= character or currentTool.Name ~= step.toolName) then
			nextStep()
			continue
		end

		if status.Value ~= "true" then
			resetTool()
			setStatusText("off")
			continue
		end

		-- Tidak ada prompt = jangan hold, jangan interact, progressbar berhenti
		local prompt = getPrompt()
		if not prompt then
			setStatusText("waiting prompt")
			continue
		end

		setProgress((stepIndex - 1) / #steps)

		if not currentTool or currentTool.Parent ~= character then
			resetTool()
			currentTool = findTool(character, step.toolName)
			if currentTool then
				setStatusText('holding "' .. step.toolName .. '"')
				humanoid:EquipTool(currentTool)
				task.wait(0.3)
			else
				setStatusText('"' .. step.toolName .. '" not found')
			end
			continue
		end

		setStatusText('interacting "' .. step.toolName .. '"')
		interact(prompt)
		hasInteracted = true
		task.wait(0.5)
	end
end)

--------------------------------------------------------------------------------
-- LOGIKA 2: autosizeWrap-TextLbl
--------------------------------------------------------------------------------
task.spawn(function()
	-- nama frame pembungkus (huruf besar/kecil harus sama persis)
	local WRAPPER_NAME = "wrapper"

	-- padding kiri dan kanan (scale terhadap lebar item)
	local PADDING_SCALE = 0.05

	-- daftar item yang sedang dipantau beserta koneksinya
	local items = {}

	local function setupItem(item)
		if not item:IsA("Frame") or items[item] then
			return
		end

		local connections = {}
		items[item] = connections

		-- tunggu wrapper dan TextLabel selesai dimuat
		local frame = item:WaitForChild(WRAPPER_NAME, 10)
		local label = frame and frame:WaitForChild("TextLabel", 10)

		-- batal kalau tidak lengkap atau item sudah dihapus saat menunggu
		if not label or items[item] ~= connections then
			return
		end

		local requestId = 0

		-- hitung ulang ukuran wrapper
		local function updateSize()
			requestId += 1
			local currentId = requestId

			local itemSize = item.AbsoluteSize
			local frameHeight = frame.AbsoluteSize.Y
			local labelHeight = label.AbsoluteSize.Y
			if itemSize.X <= 0 or itemSize.Y <= 0 or frameHeight <= 0 or labelHeight <= 0 then
				return
			end

			-- tentukan ukuran font yang dipakai
			local textSize = label.TextSize
			if label.TextScaled then
				local lineCount = #string.split(label.ContentText, "\n")
				textSize = math.floor(labelHeight / (lineCount * label.LineHeight))

				local constraint = label:FindFirstChildOfClass("UITextSizeConstraint")
				if constraint then
					textSize = math.clamp(textSize, constraint.MinTextSize, constraint.MaxTextSize)
				end
			end

			local params = Instance.new("GetTextBoundsParams")
			params.Text = label.Text
			params.Font = label.FontFace
			params.Size = math.clamp(textSize, 1, 100)
			params.RichText = label.RichText
			params.Width = math.huge

			local success, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)

			-- abaikan hasil lama kalau sudah ada update baru atau item dihapus
			if not success or currentId ~= requestId or items[item] ~= connections then
				return
			end

			-- dilebihkan 2% supaya teks tidak turun baris
			local textScale = (bounds.X * 1.02) / itemSize.X
			local frameScaleX = textScale + PADDING_SCALE * 2

			-- ubah offset bawaan (kalau ada) jadi scale
			local frameScaleY = frame.Size.Y.Scale + frame.Size.Y.Offset / itemSize.Y
			local labelScaleY = label.Size.Y.Scale + label.Size.Y.Offset / frameHeight
			local labelPositionY = label.Position.Y.Scale + label.Position.Y.Offset / frameHeight

			frame.Size = UDim2.fromScale(frameScaleX, frameScaleY)

			-- label selalu di tengah, sisa kiri kanan jadi padding
			label.AnchorPoint = Vector2.new(0.5, label.AnchorPoint.Y)
			label.Position = UDim2.fromScale(0.5, labelPositionY)
			label.Size = UDim2.fromScale(textScale / frameScaleX, labelScaleY)
		end

		-- update otomatis kalau ada yang berubah
		for _, property in {"Text", "FontFace", "TextSize", "TextScaled", "RichText", "LineHeight", "AbsoluteSize"} do
			table.insert(connections, label:GetPropertyChangedSignal(property):Connect(updateSize))
		end

		table.insert(connections, item:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSize))

		updateSize()
	end

	-- putuskan koneksi kalau item dihapus dari container
	local function removeItem(item)
		local connections = items[item]
		if not connections then
			return
		end

		for _, connection in connections do
			connection:Disconnect()
		end
		items[item] = nil
	end

	container.ChildAdded:Connect(setupItem)
	container.ChildRemoved:Connect(removeItem)

	-- proses semua frame yang sudah ada
	for _, item in container:GetChildren() do
		task.spawn(setupItem, item)
	end
end)

--------------------------------------------------------------------------------
-- LOGIKA 3: countLogic
--------------------------------------------------------------------------------
task.spawn(function()
	-- nama frame pembungkus (huruf besar/kecil harus sama persis)
	local WRAPPER_NAME = "wrapper"

	-- padding kiri dan kanan (scale terhadap lebar item)
	local PADDING_SCALE = 0.05

	-- daftar item yang sedang dipantau beserta koneksinya
	local items = {}

	-- fungsi update jumlah untuk setiap item
	local counters = {}

	-- hitung tool di Backpack dan yang sedang dipegang
	local function getCount(toolName)
		local count = 0

		local function countIn(parent)
			if not parent then
				return
			end

			for _, child in parent:GetChildren() do
				if child:IsA("Tool") and child.Name == toolName then
					count += 1
				end
			end
		end

		countIn(player:FindFirstChildOfClass("Backpack"))
		countIn(player.Character)

		return count
	end

	local function updateAllCounts()
		for _, updateCount in counters do
			updateCount()
		end
	end

	local function setupItem(item)
		if not item:IsA("Frame") or items[item] then
			return
		end

		local connections = {}
		items[item] = connections

		-- tunggu semua bagian item selesai dimuat
		local nameLabel = item:WaitForChild("TextLabel", 10)
		local frame = item:WaitForChild(WRAPPER_NAME, 10)
		local countLabel = frame and frame:WaitForChild("TextLabel", 10)

		-- batal kalau tidak lengkap atau item sudah dihapus saat menunggu
		if not nameLabel or not countLabel or items[item] ~= connections then
			return
		end

		local requestId = 0

		-- hitung ulang ukuran wrapper mengikuti teks jumlah
		local function updateSize()
			requestId += 1
			local currentId = requestId

			local itemSize = item.AbsoluteSize
			local frameHeight = frame.AbsoluteSize.Y
			local labelHeight = countLabel.AbsoluteSize.Y
			if itemSize.X <= 0 or itemSize.Y <= 0 or frameHeight <= 0 or labelHeight <= 0 then
				return
			end

			-- tentukan ukuran font yang dipakai
			local textSize = countLabel.TextSize
			if countLabel.TextScaled then
				local lineCount = #string.split(countLabel.ContentText, "\n")
				textSize = math.floor(labelHeight / (lineCount * countLabel.LineHeight))

				local constraint = countLabel:FindFirstChildOfClass("UITextSizeConstraint")
				if constraint then
					textSize = math.clamp(textSize, constraint.MinTextSize, constraint.MaxTextSize)
				end
			end

			local params = Instance.new("GetTextBoundsParams")
			params.Text = countLabel.Text
			params.Font = countLabel.FontFace
			params.Size = math.clamp(textSize, 1, 100)
			params.RichText = countLabel.RichText
			params.Width = math.huge

			local success, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)

			-- abaikan hasil lama kalau sudah ada update baru atau item dihapus
			if not success or currentId ~= requestId or items[item] ~= connections then
				return
			end

			-- dilebihkan 2% supaya teks tidak turun baris
			local textScale = (bounds.X * 1.02) / itemSize.X
			local frameScaleX = textScale + PADDING_SCALE * 2

			-- ubah offset bawaan (kalau ada) jadi scale
			local frameScaleY = frame.Size.Y.Scale + frame.Size.Y.Offset / itemSize.Y
			local labelScaleY = countLabel.Size.Y.Scale + countLabel.Size.Y.Offset / frameHeight
			local labelPositionY = countLabel.Position.Y.Scale + countLabel.Position.Y.Offset / frameHeight

			frame.Size = UDim2.fromScale(frameScaleX, frameScaleY)

			-- label selalu di tengah, sisa kiri kanan jadi padding
			countLabel.AnchorPoint = Vector2.new(0.5, countLabel.AnchorPoint.Y)
			countLabel.Position = UDim2.fromScale(0.5, labelPositionY)
			countLabel.Size = UDim2.fromScale(textScale / frameScaleX, labelScaleY)
		end

		-- tampilkan jumlah tool sesuai nama di nameLabel
		local function updateCount()
			local toolName = string.match(nameLabel.ContentText, "^%s*(.-)%s*$")
			countLabel.Text = tostring(getCount(toolName))
		end

		-- update ukuran otomatis kalau ada yang berubah
		for _, property in {"Text", "FontFace", "TextSize", "TextScaled", "RichText", "LineHeight", "AbsoluteSize"} do
			table.insert(connections, countLabel:GetPropertyChangedSignal(property):Connect(updateSize))
		end

		table.insert(connections, item:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSize))

		-- hitung ulang kalau nama tool diganti
		table.insert(connections, nameLabel:GetPropertyChangedSignal("Text"):Connect(updateCount))

		counters[item] = updateCount
		updateCount()
		updateSize()
	end

	-- putuskan koneksi kalau item dihapus dari container
	local function removeItem(item)
		local connections = items[item]
		if not connections then
			return
		end

		for _, connection in connections do
			connection:Disconnect()
		end
		items[item] = nil
		counters[item] = nil
	end

	-- tool yang namanya sudah dipantau
	local watchedTools = {}

	-- hitung ulang kalau nama tool berubah (contoh: Sugar Block Bag jadi Empty Bag)
	local function watchName(tool)
		if not tool:IsA("Tool") or watchedTools[tool] then
			return
		end
		watchedTools[tool] = true

		tool:GetPropertyChangedSignal("Name"):Connect(updateAllCounts)
		tool.Destroying:Connect(function()
			watchedTools[tool] = nil
		end)
	end

	-- pantau tool yang masuk dan keluar
	local function watchTools(parent)
		parent.ChildAdded:Connect(function(child)
			if child:IsA("Tool") then
				watchName(child)
				updateAllCounts()
			end
		end)
		parent.ChildRemoved:Connect(function(child)
			if child:IsA("Tool") then
				updateAllCounts()
			end
		end)

		for _, child in parent:GetChildren() do
			watchName(child)
		end
		updateAllCounts()
	end

	-- Backpack dan Character diganti baru setiap respawn
	player.ChildAdded:Connect(function(child)
		if child:IsA("Backpack") then
			watchTools(child)
		end
	end)
	player.CharacterAdded:Connect(watchTools)

	local currentBackpack = player:FindFirstChildOfClass("Backpack")
	if currentBackpack then
		watchTools(currentBackpack)
	end
	if player.Character then
		watchTools(player.Character)
	end

	container.ChildAdded:Connect(setupItem)
	container.ChildRemoved:Connect(removeItem)

	-- proses semua frame yang sudah ada
	for _, item in container:GetChildren() do
		task.spawn(setupItem, item)
	end
end)



-------------------------------------------------
--=============================================--
-------------------------------------------------


--==============================================================
-- DELETE TOOLS - FULL CLIENT SIDE
-- LocalScript
--==============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- CONFIGURATION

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
		transparency = part.Transparency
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
			IgnoreGuiInset = false,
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
