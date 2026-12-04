-- NEXUS Line Speed GUI
-- Execute AFTER nexus_patched.lua has loaded (wait for universeRunning = true)
-- Drag the window by the title bar. Press RightAlt to toggle visibility.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- Wait until NEXUS exposes the state table (up to 30 seconds)
local startTime = tick()
local lineState = nil
repeat
    task.wait(0.1)
    lineState = getgenv()._nexusLineState
    if tick() - startTime > 30 then
        warn("[LineSpeedGUI] NEXUS state not found. Run nexus_patched.lua first.")
        return
    end
until lineState ~= nil

-- ══════════════════════════════════════════
--  Constants
-- ══════════════════════════════════════════
local MIN_SPEED  = 0.1
local MAX_SPEED  = 100
local STEP_FINE  = 0.1
local STEP_COARSE = 1

local ACCENT   = Color3.fromRGB(125, 85, 255)
local BG       = Color3.fromRGB(8, 12, 18)
local SURFACE  = Color3.fromRGB(14, 20, 30)
local OUTLINE  = Color3.fromRGB(50, 50, 60)
local TEXT_CLR = Color3.new(1, 1, 1)
local DIM_TEXT = Color3.fromRGB(160, 160, 180)
local TRACK_BG = Color3.fromRGB(30, 30, 45)

local W, H = 220, 148

-- ══════════════════════════════════════════
--  Build GUI
-- ══════════════════════════════════════════
local lp = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "NexusLineSpeedGUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true

local ok = pcall(function()
    local core = game:GetService("CoreGui")
    if protectgui then protectgui(gui) end
    gui.Parent = (gethui and gethui()) or core
end)
if not ok then
    gui.Parent = lp:WaitForChild("PlayerGui")
end

-- Shadow
local shadow = Instance.new("Frame", gui)
shadow.Size = UDim2.new(0, W + 6, 0, H + 6)
shadow.Position = UDim2.new(0.5, -(W/2 + 3), 0.5, -(H/2 + 3))
shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shadow.BackgroundTransparency = 0.55
shadow.BorderSizePixel = 0
Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, 7)

-- Main window
local win = Instance.new("Frame", gui)
win.Size = UDim2.new(0, W, 0, H)
win.Position = UDim2.new(0.5, -W/2, 0.5, -H/2)
win.BackgroundColor3 = BG
win.BorderSizePixel = 0
local winCorner = Instance.new("UICorner", win)
winCorner.CornerRadius = UDim.new(0, 6)
local winStroke = Instance.new("UIStroke", win)
winStroke.Color = OUTLINE
winStroke.Thickness = 1

-- Accent top bar
local topAccent = Instance.new("Frame", win)
topAccent.Size = UDim2.new(1, 0, 0, 2)
topAccent.Position = UDim2.new(0, 0, 0, 0)
topAccent.BackgroundColor3 = ACCENT
topAccent.BorderSizePixel = 0

-- Title bar (drag handle)
local titleBar = Instance.new("Frame", win)
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.Position = UDim2.new(0, 0, 0, 2)
titleBar.BackgroundColor3 = SURFACE
titleBar.BorderSizePixel = 0

local titleLabel = Instance.new("TextLabel", titleBar)
titleLabel.Size = UDim2.new(1, -36, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡  Line Speed"
titleLabel.TextColor3 = TEXT_CLR
titleLabel.TextSize = 13
titleLabel.Font = Enum.Font.GothamMedium
titleLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Close button
local closeBtn = Instance.new("TextButton", titleBar)
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -28, 0.5, -12)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
closeBtn.Text = "×"
closeBtn.TextColor3 = TEXT_CLR
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)

-- Content area
local content = Instance.new("Frame", win)
content.Size = UDim2.new(1, -20, 1, -44)
content.Position = UDim2.new(0, 10, 0, 36)
content.BackgroundTransparency = 1

-- Speed label row
local speedLabel = Instance.new("TextLabel", content)
speedLabel.Size = UDim2.new(0.6, 0, 0, 18)
speedLabel.Position = UDim2.new(0, 0, 0, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Extend Speed"
speedLabel.TextColor3 = DIM_TEXT
speedLabel.TextSize = 12
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextXAlignment = Enum.TextXAlignment.Left

local speedValue = Instance.new("TextLabel", content)
speedValue.Size = UDim2.new(0.4, 0, 0, 18)
speedValue.Position = UDim2.new(0.6, 0, 0, 0)
speedValue.BackgroundTransparency = 1
speedValue.TextColor3 = ACCENT
speedValue.TextSize = 13
speedValue.Font = Enum.Font.GothamBold
speedValue.TextXAlignment = Enum.TextXAlignment.Right

-- Slider track
local trackBg = Instance.new("Frame", content)
trackBg.Size = UDim2.new(1, 0, 0, 10)
trackBg.Position = UDim2.new(0, 0, 0, 24)
trackBg.BackgroundColor3 = TRACK_BG
trackBg.BorderSizePixel = 0
Instance.new("UICorner", trackBg).CornerRadius = UDim.new(0, 5)

local trackFill = Instance.new("Frame", trackBg)
trackFill.Size = UDim2.new(0, 0, 1, 0)
trackFill.BackgroundColor3 = ACCENT
trackFill.BorderSizePixel = 0
Instance.new("UICorner", trackFill).CornerRadius = UDim.new(0, 5)

local thumb = Instance.new("Frame", trackBg)
thumb.Size = UDim2.new(0, 14, 0, 14)
thumb.Position = UDim2.new(0, -7, 0.5, -7)
thumb.BackgroundColor3 = Color3.new(1, 1, 1)
thumb.BorderSizePixel = 0
Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)
local thumbStroke = Instance.new("UIStroke", thumb)
thumbStroke.Color = ACCENT
thumbStroke.Thickness = 2

-- Preset buttons row
local presetLabel = Instance.new("TextLabel", content)
presetLabel.Size = UDim2.new(1, 0, 0, 14)
presetLabel.Position = UDim2.new(0, 0, 0, 44)
presetLabel.BackgroundTransparency = 1
presetLabel.Text = "Presets"
presetLabel.TextColor3 = DIM_TEXT
presetLabel.TextSize = 11
presetLabel.Font = Enum.Font.Gotham
presetLabel.TextXAlignment = Enum.TextXAlignment.Left

local presets = {
    { label = "0.5×", value = 0.5 },
    { label = "1×",   value = 1   },
    { label = "5×",   value = 5   },
    { label = "15×",  value = 15  },
    { label = "50×",  value = 50  },
}

local presetRow = Instance.new("Frame", content)
presetRow.Size = UDim2.new(1, 0, 0, 24)
presetRow.Position = UDim2.new(0, 0, 0, 60)
presetRow.BackgroundTransparency = 1

local listLayout = Instance.new("UIListLayout", presetRow)
listLayout.FillDirection = Enum.FillDirection.Horizontal
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
listLayout.Padding = UDim.new(0, 4)

-- TextBox for exact input
local inputLabel = Instance.new("TextLabel", content)
inputLabel.Size = UDim2.new(0.45, 0, 0, 14)
inputLabel.Position = UDim2.new(0, 0, 0, 92)
inputLabel.BackgroundTransparency = 1
inputLabel.Text = "Manual input"
inputLabel.TextColor3 = DIM_TEXT
inputLabel.TextSize = 11
inputLabel.Font = Enum.Font.Gotham
inputLabel.TextXAlignment = Enum.TextXAlignment.Left

local inputBox = Instance.new("TextBox", content)
inputBox.Size = UDim2.new(0.52, 0, 0, 22)
inputBox.Position = UDim2.new(0.48, 0, 0, 88)
inputBox.BackgroundColor3 = SURFACE
inputBox.TextColor3 = TEXT_CLR
inputBox.TextSize = 12
inputBox.Font = Enum.Font.GothamMedium
inputBox.PlaceholderText = "0.1 – 100"
inputBox.PlaceholderColor3 = DIM_TEXT
inputBox.Text = ""
inputBox.ClearTextOnFocus = true
inputBox.BorderSizePixel = 0
Instance.new("UICorner", inputBox).CornerRadius = UDim.new(0, 4)
local ibStroke = Instance.new("UIStroke", inputBox)
ibStroke.Color = OUTLINE
ibStroke.Thickness = 1

-- ══════════════════════════════════════════
--  State helpers
-- ══════════════════════════════════════════
local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end
local function round(v, dp)
    local m = 10^dp
    return math.floor(v * m + 0.5) / m
end

local function toFraction(v)
    return (v - MIN_SPEED) / (MAX_SPEED - MIN_SPEED)
end

local function updateDisplay(v)
    v = round(clamp(v, MIN_SPEED, MAX_SPEED), 1)
    lineState.IncreaseLineDistance = v

    local frac = toFraction(v)
    trackFill.Size = UDim2.new(frac, 0, 1, 0)
    thumb.Position = UDim2.new(frac, -7, 0.5, -7)
    speedValue.Text = tostring(v)
    inputBox.Text = tostring(v)
end

-- Init display to current value
updateDisplay(lineState.IncreaseLineDistance)

-- ══════════════════════════════════════════
--  Preset buttons
-- ══════════════════════════════════════════
for _, p in ipairs(presets) do
    local btn = Instance.new("TextButton", presetRow)
    btn.Size = UDim2.new(0, 34, 1, 0)
    btn.BackgroundColor3 = SURFACE
    btn.Text = p.label
    btn.TextColor3 = DIM_TEXT
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamMedium
    btn.BorderSizePixel = 0
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    local s = Instance.new("UIStroke", btn)
    s.Color = OUTLINE
    s.Thickness = 1

    btn.MouseButton1Click:Connect(function()
        updateDisplay(p.value)
        s.Color = ACCENT
        task.delay(0.3, function() s.Color = OUTLINE end)
    end)
    btn.MouseEnter:Connect(function()
        btn.TextColor3 = TEXT_CLR
    end)
    btn.MouseLeave:Connect(function()
        btn.TextColor3 = DIM_TEXT
    end)
end

-- ══════════════════════════════════════════
--  Slider drag
-- ══════════════════════════════════════════
local dragging = false
local dragConn

local function onSliderInput(x)
    local abs = trackBg.AbsolutePosition
    local sz  = trackBg.AbsoluteSize
    local frac = clamp((x - abs.X) / sz.X, 0, 1)
    local v = MIN_SPEED + frac * (MAX_SPEED - MIN_SPEED)
    updateDisplay(v)
end

trackBg.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or
       inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        onSliderInput(inp.Position.X)
    end
end)

UserInputService.InputChanged:Connect(function(inp)
    if not dragging then return end
    if inp.UserInputType == Enum.UserInputType.MouseMovement or
       inp.UserInputType == Enum.UserInputType.Touch then
        onSliderInput(inp.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or
       inp.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Mouse wheel on window = fine-tune ±0.1
win.InputChanged:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseWheel then
        local delta = inp.Position.Z > 0 and STEP_FINE or -STEP_FINE
        updateDisplay(lineState.IncreaseLineDistance + delta)
    end
end)

-- ══════════════════════════════════════════
--  TextBox confirm on Enter / focus lost
-- ══════════════════════════════════════════
local function applyInput()
    local n = tonumber(inputBox.Text)
    if n then
        updateDisplay(n)
        ibStroke.Color = ACCENT
        task.delay(0.4, function() ibStroke.Color = OUTLINE end)
    else
        ibStroke.Color = Color3.fromRGB(220, 50, 50)
        task.delay(0.4, function() ibStroke.Color = OUTLINE end)
        inputBox.Text = tostring(lineState.IncreaseLineDistance)
    end
end

inputBox.FocusLost:Connect(function(enterPressed)
    applyInput()
end)

-- ══════════════════════════════════════════
--  Window drag
-- ══════════════════════════════════════════
local winDragging = false
local winDragStart, winPosStart

titleBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or
       inp.UserInputType == Enum.UserInputType.Touch then
        winDragging = true
        winDragStart = inp.Position
        winPosStart  = win.Position
        shadow.Position = UDim2.new(
            win.Position.X.Scale, win.Position.X.Offset - 3,
            win.Position.Y.Scale, win.Position.Y.Offset - 3
        )
    end
end)

UserInputService.InputChanged:Connect(function(inp)
    if not winDragging then return end
    if inp.UserInputType == Enum.UserInputType.MouseMovement or
       inp.UserInputType == Enum.UserInputType.Touch then
        local delta = inp.Position - winDragStart
        win.Position = UDim2.new(
            winPosStart.X.Scale,
            winPosStart.X.Offset + delta.X,
            winPosStart.Y.Scale,
            winPosStart.Y.Offset + delta.Y
        )
        shadow.Position = UDim2.new(
            win.Position.X.Scale, win.Position.X.Offset - 3,
            win.Position.Y.Scale, win.Position.Y.Offset - 3
        )
    end
end)

UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or
       inp.UserInputType == Enum.UserInputType.Touch then
        winDragging = false
    end
end)

-- ══════════════════════════════════════════
--  Toggle visibility: RightAlt
-- ══════════════════════════════════════════
UserInputService.InputBegan:Connect(function(inp, gpe)
    if gpe then return end
    if inp.KeyCode == Enum.KeyCode.RightAlt then
        win.Visible = not win.Visible
        shadow.Visible = win.Visible
    end
end)

-- Close button
closeBtn.MouseButton1Click:Connect(function()
    win.Visible = false
    shadow.Visible = false
end)

-- ══════════════════════════════════════════
--  Live sync display (keeps label accurate
--  if the in-menu slider is also moved)
-- ══════════════════════════════════════════
local syncConn = RunService.Heartbeat:Connect(function()
    if not win.Visible then return end
    local live = round(lineState.IncreaseLineDistance, 1)
    if tonumber(speedValue.Text) ~= live and not dragging then
        local frac = toFraction(live)
        trackFill.Size = UDim2.new(frac, 0, 1, 0)
        thumb.Position = UDim2.new(frac, -7, 0.5, -7)
        speedValue.Text = tostring(live)
    end
end)

print("[LineSpeedGUI] Loaded. RightAlt = toggle, scroll wheel on window = fine-tune ±0.1")
