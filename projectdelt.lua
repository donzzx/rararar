local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

getgenv().SilentAimEnabled = false
getgenv().EspEnabled = false
getgenv().FullBrightEnabled = false
getgenv().AimbotFov = 200

local Window = Rayfield:CreateWindow({
   Name = "Project Delta | Custom Script",
   LoadingTitle = "Загрузка интерфейса...",
   LoadingSubtitle = "by Developer",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "DeltaScriptConfig",
      FileName = "MainConfig"
   }
})

local MainTab = Window:CreateTab("Главная", 4483362458)

MainTab:CreateToggle({
   Name = "Silent Aim (Аимбот)",
   CurrentValue = false,
   Callback = function(Value)
      getgenv().SilentAimEnabled = Value
   end,
})

local Player = game.Players.LocalPlayer
local Mouse = Player:GetMouse()
local Camera = workspace.CurrentCamera

local function GetClosestPlayer()
    local target = nil
    local dist = getgenv().AimbotFov
    for _, v in pairs(game.Players:GetPlayers()) do
        if v ~= Player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            local screenPos, onScreen = Camera:WorldToScreenPoint(v.Character.HumanoidRootPart.Position)
            if onScreen then
                local mouseDist = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                if mouseDist < dist then
                    dist = mouseDist
                    target = v.Character.HumanoidRootPart
                end
            end
        end
    end
    return target
end

local old; old = hookmetamethod(game, "__index", function(self, key)
    if self == Mouse and key == "Hit" and getgenv().SilentAimEnabled then
        local target = GetClosestPlayer()
        if target then return target.CFrame end
    end
    return old(self, key)
end)

MainTab:CreateToggle({
   Name = "ESP Players (ВХ и Ники)",
   CurrentValue = false,
   Callback = function(Value)
      getgenv().EspEnabled = Value
   end,
})

-- Логика ВХ (Цикл проверки)
task.spawn(function()
    while task.wait(1) do
        if getgenv().EspEnabled then
            for _, v in pairs(game.Players:GetPlayers()) do
                if v ~= Player and v.Character and v.Character:FindFirstChild("Head") then
                    local char = v.Character
                    
                    -- Бокс (BoxHandleAdornment)
                    if not char:FindFirstChild("EspBox") then
                        local esp = Instance.new("BoxHandleAdornment", char)
                        esp.Name = "EspBox"
                        esp.Adornee = char
                        esp.AlwaysOnTop = true
                        esp.Size = Vector3.new(4, 5.5, 1)
                        esp.Transparency = 0.7
                        esp.Color3 = Color3.fromRGB(255, 0, 0)
                    end
                    
                    -- Ник (BillboardGui)
                    if not char.Head:FindFirstChild("NameTag") then
                        local tag = Instance.new("BillboardGui", char.Head)
                        tag.Name = "NameTag"
                        tag.AlwaysOnTop = true
                        tag.Size = UDim2.new(0, 100, 0, 50)
                        tag.StudsOffset = Vector3.new(0, 3, 0)
                        
                        local label = Instance.new("TextLabel", tag)
                        label.BackgroundTransparency = 1
                        label.Size = UDim2.new(1, 0, 1, 0)
                        label.Text = v.Name
                        label.TextColor3 = Color3.new(1, 1, 1)
                        label.TextStrokeTransparency = 0
                        label.TextSize = 14
                    end
                end
            end
        end
    end
end)

MainTab:CreateToggle({
   Name = "FullBright (Видеть ночью)",
   CurrentValue = false,
   Callback = function(Value)
      getgenv().FullBrightEnabled = Value
      if Value then
          game:GetService("Lighting").Brightness = 2
          game:GetService("Lighting").ClockTime = 14
          game:GetService("Lighting").GlobalShadows = false
      else
          game:GetService("Lighting").Brightness = 1
          game:GetService("Lighting").ClockTime = 0 -- Возвращаем ночь
          game:GetService("Lighting").GlobalShadows = true
      end
   end,
})

MainTab:CreateSlider({
   Name = "Радиус Аима (FOV)",
   Range = {50, 800},
   Increment = 10,
   Suffix = "Пикселей",
   CurrentValue = 200,
   Callback = function(Value)
      getgenv().AimbotFov = Value
   end,
})

Rayfield:Notify({
   Title = "Готово!",
   Content = "Скрипт успешно запущен",
   Duration = 5,
   Image = 4483362458,
})
