
-- TeleportSystem.lua
-- One-file teleport system (Server + Client)
-- UI is created fully by code

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create or get RemoteEvent
local remote = ReplicatedStorage:FindFirstChild("TeleportEvent")
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "TeleportEvent"
    remote.Parent = ReplicatedStorage
end

-------------------------------------------------
-- SERVER SIDE
-------------------------------------------------
if RunService:IsServer() then
    local savedPositions = {}

    remote.OnServerEvent:Connect(function(player, action, position)
        if action == "Set" then
            savedPositions[player] = position

        elseif action == "Teleport" then
            local character = player.Character
            if character and savedPositions[player] then
                local hrp = character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.CFrame = CFrame.new(savedPositions[player])
                end
            end
        end
    end)
end

-------------------------------------------------
-- CLIENT SIDE (UI)
-------------------------------------------------
if RunService:IsClient() then
    local player = Players.LocalPlayer

    -- ScreenGui
    local gui = Instance.new("ScreenGui")
    gui.Name = "TeleportGui"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local function makeButton(text, position)
        local button = Instance.new("TextButton")
        button.Size = UDim2.fromScale(0.25, 0.08)
        button.Position = position
        button.Text = text
        button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        button.TextColor3 = Color3.new(1, 1, 1)
        button.TextScaled = true
        button.Parent = gui
        return button
    end

    local setButton = makeButton("Set TP Location", UDim2.fromScale(0.05, 0.8))
    local tpButton  = makeButton("TP To Location", UDim2.fromScale(0.05, 0.7))

    setButton.MouseButton1Click:Connect(function()
        local character = player.Character or player.CharacterAdded:Wait()
        local hrp = character:WaitForChild("HumanoidRootPart")
        remote:FireServer("Set", hrp.Position)
    end)

    tpButton.MouseButton1Click:Connect(function()
        remote:FireServer("Teleport")
    end)
end
