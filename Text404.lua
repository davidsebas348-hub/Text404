repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")

local function SendNotif(title, text)
    StarterGui:SetCore("SendNotification", {
        Title = title,
        Text = text,
        Duration = 3
    })
end

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Backpack = LocalPlayer:WaitForChild("Backpack")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

local ItemsFolder = Workspace:WaitForChild("Map"):WaitForChild("Util"):WaitForChild("Items")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PickupRemote = Remotes:WaitForChild("RequestPickupItem")
local DropRemote = Remotes:WaitForChild("RequestDropItem")

-- 🔥 TOOL ACTUAL
local function GetToolByName(name)
    -- Character
    for _, tool in pairs(Character:GetChildren()) do
        if tool:IsA("Tool") and tool.Name == name then
            return tool
        end
    end
    -- Backpack
    for _, tool in pairs(Backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.Name == name then
            return tool
        end
    end
end

local function DropTool(tool)
    if tool then
        local handle = tool:FindFirstChild("Handle")
        if handle then
            DropRemote:FireServer(tool, HumanoidRootPart.Position)
        end
    end
end

-- 🔥 LOOP PRINCIPAL
local function GrabAndDropAll()
    local sessionDropped = {}

    for _, item in pairs(ItemsFolder:GetChildren()) do
        if item:IsA("Tool") and not table.find(sessionDropped, item) then
            local handle = item:FindFirstChild("Handle")
            if handle then
                -- vaciar slot si ya hay Tool del mismo tipo
                local currentTool = GetToolByName(item.Name)
                if currentTool then
                    DropTool(currentTool)
                    repeat task.wait() until not GetToolByName(item.Name)
                end

                -- intentar recoger
                PickupRemote:FireServer(item)

                -- 🔥 ESPERA INTELIGENTE
                local gotTool = false
                for i = 1,10 do -- 1 segundo
                    if GetToolByName(item.Name) then
                        gotTool = true
                        break
                    end
                    task.wait(0.1)
                end

                -- si sí fue tool → tirarla al HumanoidRootPart
                if gotTool then
                    local toolAfterPickup = GetToolByName(item.Name)
                    if toolAfterPickup then
                        DropTool(toolAfterPickup)
                        repeat task.wait() until not GetToolByName(item.Name)
                    end
                end

                table.insert(sessionDropped, item)
                task.wait(0.1)
            end
        end
    end

    SendNotif("HACK", "SE RECOGIERON TODOS LOS ITEMS")
end

-- Ejecutar solo cuando quieras
GrabAndDropAll()
