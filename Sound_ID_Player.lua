-- SOUND ID PLAYER
-- A small draggable list. Each bar = one sound ID. Tap a bar to play it, tap again to stop.
-- Add or remove IDs in the IDS table below.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local LP = Players.LocalPlayer

local IDS = {
	1588058260,   -- intro glitch impact (layer 1)
	8627516764,   -- intro glitch impact (layer 2)
	4612414100,   -- intro whistle
	5713085119,   -- Bat (katana slash)
	3102797479,   -- Medusa (gunshot)
	9046862121,   -- fallback intro music
	5852470908,   -- button click
	6042053626,   -- toggle / tab sound
	3398620867,   -- toggle / tab sound
	255881176,    -- toggle sound
	12222208,     -- toggle sound
	12222200,     -- tab sound
}

-- remove an old copy if the script is run twice
pcall(function()
	for _, parent in ipairs({game:GetService("CoreGui"), LP:WaitForChild("PlayerGui")}) do
		local old = parent:FindFirstChild("SoundIDPlayer")
		if old then old:Destroy() end
	end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "SoundIDPlayer"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
if not pcall(function() gui.Parent = game:GetService("CoreGui") end) then
	gui.Parent = LP:WaitForChild("PlayerGui")
end

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 250, 0, 320)
main.Position = UDim2.new(0, 20, 0.5, -160)
main.BackgroundColor3 = Color3.fromRGB(6, 12, 30)
main.BorderSizePixel = 0
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(70, 140, 255)
mainStroke.Thickness = 1.6

-- title bar (drag here)
local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, -80, 0, 34)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "SOUND IDS"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left

local function smallBtn(text, xOffset, w, color)
	local b = Instance.new("TextButton", main)
	b.Size = UDim2.new(0, w, 0, 22)
	b.Position = UDim2.new(1, xOffset, 0, 6)
	b.BackgroundColor3 = color
	b.Text = text
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.AutoButtonColor = true
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	return b
end

local stopAllBtn = smallBtn("STOP", -78, 44, Color3.fromRGB(190, 50, 60))
local closeBtn = smallBtn("X", -30, 22, Color3.fromRGB(40, 70, 150))

-- drag
do
	local dragging, dragStart, startPos
	title.Active = true
	main.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local y = input.Position.Y - main.AbsolutePosition.Y
			if y <= 34 then
				dragging = true
				dragStart = input.Position
				startPos = main.Position
			end
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- list of bars
local list = Instance.new("ScrollingFrame", main)
list.Position = UDim2.new(0, 8, 0, 40)
list.Size = UDim2.new(1, -16, 1, -48)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder

local currentSound, currentBar
local IDLE = Color3.fromRGB(14, 36, 90)
local PLAYING = Color3.fromRGB(20, 140, 70)

local function stopCurrent()
	if currentSound then
		pcall(function() currentSound:Stop(); currentSound:Destroy() end)
		currentSound = nil
	end
	if currentBar then
		currentBar.BackgroundColor3 = IDLE
		currentBar.Text = currentBar:GetAttribute("Label")
		currentBar = nil
	end
end

for i, id in ipairs(IDS) do
	local bar = Instance.new("TextButton", list)
	bar.Size = UDim2.new(1, -6, 0, 34)
	bar.LayoutOrder = i
	bar.BackgroundColor3 = IDLE
	bar.BorderSizePixel = 0
	bar.Font = Enum.Font.GothamBold
	bar.TextSize = 13
	bar.TextColor3 = Color3.fromRGB(255, 255, 255)
	bar.AutoButtonColor = true
	local label = "▶  ID " .. i .. "  |  " .. id
	bar:SetAttribute("Label", label)
	bar.Text = label
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", bar)
	st.Color = Color3.fromRGB(90, 160, 255)
	st.Thickness = 1.2

	bar.MouseButton1Click:Connect(function()
		if currentBar == bar then
			stopCurrent()
			return
		end
		stopCurrent()
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://" .. id
		s.Volume = 1
		s.Parent = SoundService
		currentSound, currentBar = s, bar
		bar.BackgroundColor3 = PLAYING
		bar.Text = "■  ID " .. i .. "  |  " .. id
		s.Ended:Connect(function()
			if currentSound == s then stopCurrent() end
		end)
		local ok = pcall(function() s:Play() end)
		if not ok then stopCurrent() end
	end)
end

stopAllBtn.MouseButton1Click:Connect(stopCurrent)
closeBtn.MouseButton1Click:Connect(function()
	stopCurrent()
	gui:Destroy()
end)
