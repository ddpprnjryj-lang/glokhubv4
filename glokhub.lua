-- Glok Hub (Delta Mobile) Full Core Script

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")

-- =================
-- SETTINGS
-- =================
_G.autoFarm = false
_G.finderMenu = false
_G.espPlayers = false
_G.espBrainrot = false
_G.xray = false

local basePosition = nil

-- =================
-- FUNCTIONS
-- =================

-- Step teleport (anti snap back)
local function stepTeleport(destination)
    local distance = (hrp.Position - destination).Magnitude
    local steps = math.floor(distance / 6)
    for i = 1, steps do
        local newPos = hrp.Position:Lerp(destination, i / steps)
        hrp.CFrame = CFrame.new(newPos + Vector3.new(0,3,0))
        task.wait(0.05)
    end
    hrp.CFrame = CFrame.new(destination + Vector3.new(0,3,0))
end

-- Set base
function setBase()
    basePosition = hrp.Position
    StarterGui:SetCore("SendNotification", {
        Title = "Glok Hub",
        Text = "Base Saved",
        Duration = 3
    })
end

-- Parse money strings
local function parseMoney(str)
    str = string.lower(str)
    if string.find(str,"b") then return tonumber(str:gsub("b",""))*1000000000 end
    if string.find(str,"m") then return tonumber(str:gsub("m",""))*1000000 end
    if string.find(str,"k") then return tonumber(str:gsub("k",""))*1000 end
    return tonumber(str) or 0
end

-- Auto grab brainrot
local function grabBrainrot(model)
    if not basePosition then
        warn("Base not set!")
        return
    end
    local target = model:FindFirstChild("HumanoidRootPart")
    if target then
        stepTeleport(target.Position)
        task.wait(0.5)
        for _, v in pairs(model:GetDescendants()) do
            if v:IsA("ProximityPrompt") then
                fireproximityprompt(v)
            end
        end
        task.wait(0.5)
        stepTeleport(basePosition)
    end
end

-- =================
-- GUI
-- =================

local gui = Instance.new("ScreenGui", game.CoreGui)

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 220, 0, 300)
frame.Position = UDim2.new(0,50,0,100)
frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,30)
title.Text = "Glok Hub"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(20,20,20)

-- BUTTON CREATOR
local function createButton(text, yPos, callback)
    local button = Instance.new("TextButton", frame)
    button.Size = UDim2.new(1,-20,0,30)
    button.Position = UDim2.new(0,10,0,yPos)
    button.Text = text .. ": OFF"
    button.TextColor3 = Color3.new(1,1,1)
    button.BackgroundColor3 = Color3.fromRGB(30,30,30)

    local state = false

    button.MouseButton1Click:Connect(function()
        state = not state
        if state then
            button.Text = text .. ": ON"
            button.BackgroundColor3 = Color3.fromRGB(0,170,0)
        else
            button.Text = text .. ": OFF"
            button.BackgroundColor3 = Color3.fromRGB(30,30,30)
        end
        callback(state)
    end)
end

-- =================
-- ADD BUTTONS
-- =================

createButton("Set Base", 40, function() setBase() end)
createButton("Auto Farm", 80, function(state) _G.autoFarm = state end)
createButton("Brainrot Finder", 120, function(state) _G.finderMenu = state end)
createButton("ESP Players", 160, function(state) _G.espPlayers = state end)
createButton("ESP Brainrot", 200, function(state) _G.espBrainrot = state end)
createButton("X-Ray", 240, function(state) _G.xray = state end)

-- =================
-- AUTO FARM LOOP
-- =================
spawn(function()
    while task.wait(5) do
        if _G.autoFarm then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("TextLabel") and string.find(v.Text,"/sec") then
                    local money = parseMoney(v.Text)
                    if money >= 100000000 then
                        local model = v:FindFirstAncestorOfClass("Model")
                        if model then
                            StarterGui:SetCore("SendNotification", {
                                Title = "Brainrot Found!",
                                Text = v.Text,
                                Duration = 5
                            })
                            grabBrainrot(model)
                        end
                    end
                end
            end
        end
    end
end)
