--// just badly written code lol //--
--// I don't recommend copying it, to be honest. //--
--// Open source because the obfuscator breaks it :( //--

--// Services //--
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

--// Variables //--
local NyxModsUniversal = getgenv().NyxModsUniversal
if not NyxModsUniversal then return end

local Window = NyxModsUniversal.Window
if not Window then return end

local Client = Players.LocalPlayer

--// Tables //--
local Config = {
 Enabled = false,
 
 FovRadius = 100,
 FovColor = Color3.fromRGB(255,0,0),
 FovThickness = 1,
 FovCenter = false,
 
 AimCamera = false,
 Smoothness = 0.5,
 
 TargetPart = "Head",
 Prediction = 0.01,
 
 WallCheck = false,
 TeamCheck = false,
 DeadCheck = false,
 
 Highlight = false,
 FillColor = Color3.fromRGB(255,0,0),
 OutlineColor = Color3.fromRGB(255,0,0),
 FillTransparency = 0.5,
 OutlineTransparency = 0,
 
 Target = nil,
}

--// Objects //--
local Fov = Drawing.new("Circle")
Fov.Radius = Config.FovRadius
Fov.Color = Config.FovColor
Fov.Filled = false
Fov.Thickness = Config.FovThickness
Fov.Visible = false

local Highlight = Instance.new("Highlight")
Highlight.FillColor = Config.FillColor
Highlight.OutlineColor = Config.OutlineColor
Highlight.FillTransparency = Config.FillTransparency
Highlight.OutlineTransparency = Config.OutlineTransparency
Highlight.Enabled = Config.Highlight
Highlight.Parent = Workspace

--// Function //--
local function UpdateHighlight()
 if not Config.Highlight then
  Highlight.Enabled = false
  return
 end
 
 Highlight.FillColor = Config.FillColor
 Highlight.OutlineColor = Config.OutlineColor
 Highlight.FillTransparency = Config.FillTransparency
 Highlight.OutlineTransparency = Config.OutlineTransparency
 Highlight.Enabled = Config.Highlight
 
 if Config.Target then
  local Character = Config.Target.Character
  if Character then
   Highlight.Adornee = Character
  end
 else
  Highlight.Adornee = nil
  Highlight.Enabled = false
 end
 
end

local function GetCharacter(Player)
 if not Player then return nil end
 
 local Character = Player.Character
 if not Character then return nil end
 
 return Character
end

local function GetCharacterInstance(Character,InstanceName)
 if not Character then return nil end
 
 local Instance = Character:FindFirstChild(InstanceName)
 if not Instance then return nil end
 
 return Instance
end

local function GetCamera()
 local Camera = Workspace.CurrentCamera
 if not Camera then return nil end
 
 return Camera
end

local function WallCheck(Player)
 if not Player then return true end
 
 local Character = GetCharacter(Player)
 local MyCharacter = GetCharacter(Client)
 if not Character then return true end
 if not MyCharacter then return true end
 
 local RootPart = GetCharacterInstance(Character,"HumanoidRootPart")
 local Camera = GetCamera()
 if not RootPart or not Camera then return true end
 
 local Origin = Camera.CFrame.Position
 local Direction = (RootPart.Position - Origin)
 
 local Params = RaycastParams.new()
 Params.FilterType = Enum.RaycastFilterType.Exclude
 Params.FilterDescendantsInstances = {Camera, MyCharacter}
 
 local Raycast = Workspace:Raycast(Origin,Direction,Params)
 if not Raycast then return true end
 
 local Result = Raycast.Instance
 
 if not Result then return true end
 if not Result:IsA("BasePart") then return true end
 
 return not Result:IsDescendantOf(Character)
end

local function TeamCheck(PlayerA, PlayerB)
    if not PlayerA or not PlayerB then
        return false
    end
    
    if not PlayerA.Team or not PlayerB.Team then
     return false
    end

    return PlayerA.Team == PlayerB.Team
end

local function IsDead(Player)
 if not Player then return true end
 
 local Character = GetCharacter(Player)
 if not Character then return true end
 
 local Humanoid = GetCharacterInstance(Character,"Humanoid")
 if not Humanoid then return true end
 
 return Humanoid.Health <= 0
end

local function InFov(Player)
 local Character = Player.Character
 if not Character then return false end
 
 local RootPart = GetCharacterInstance(Character,"HumanoidRootPart")
 local Camera = Workspace.CurrentCamera
 if not RootPart then return false end
 if not Camera then return false end
 
 local ScreenPosition, OnScreen = Camera:WorldToViewportPoint(RootPart.Position)
 if not OnScreen then return false end
 
 local D2Position = Vector2.new(ScreenPosition.X,ScreenPosition.Y)
 local Distance = (Fov.Position - D2Position).Magnitude
 
 return (Distance <= Fov.Radius and true) or (Distance > Fov.Radius and false)
end

local function GetDistanceToFov(Player)
 local Character = Player.Character
 if not Character then return false end
 
 local RootPart = GetCharacterInstance(Character,"HumanoidRootPart")
 local Camera = Workspace.CurrentCamera
 if not RootPart then return false end
 if not Camera then return false end
 
 local ScreenPosition, OnScreen = Camera:WorldToViewportPoint(RootPart.Position)
 if not OnScreen then return false end
 
 local D2Position = Vector2.new(ScreenPosition.X,ScreenPosition.Y)
 local Distance = (Fov.Position - D2Position).Magnitude
 
 return Distance
end

--// Ui //--
local Tab = Window:Tab({
 Title = "Silent Aim",
 Icon = "crosshair",
})

Tab:Section({
 Title = "Toggle"
})

Tab:Toggle({
    Title = "Enable",
    Value = false,
    Callback = function(Value)
     if not setreadonly or not getrawmetatable then
      pcall(function()
       Notify("Silent Aim", "Your executor doesn't support this feature.", 3) 
      end)
      return
     end
     
     Config.Enabled = Value
    end,
})

Tab:Section({
 Title = "Camera Config"
})

Tab:Toggle({
    Title = "Aim Camera (Enable if your game is first person)",
    Value = Config.AimCamera,
    Callback = function(Value)
     Config.AimCamera = Value
    end,
})

Tab:Slider({
    Title = "Camera Smoothness (Recommended 0.5)",
    Step = 0.01,
    Value = {
        Min = 0.01,
        Max = 1,
        Default = Config.Smoothness,
    },
    Callback = function(Value)
     Config.Smoothness = Value
    end,
})

Tab:Section({
 Title = "Aim Config"
})

Tab:Dropdown({
    Title = "Target Part",
    Values = {"Head","HumanoidRootPart"},
    Value = Config.TargetPart,
    Callback = function(Value)
     Config.TargetPart = Value
    end,
})

Tab:Slider({
    Title = "Prediction (More = More Prediction)",
    Step = 0.01,
    Value = {
        Min = 0.01,
        Max = 1,
        Default = Config.Prediction,
    },
    Callback = function(Value)
     Config.Prediction = Value
    end,
})

Tab:Toggle({
    Title = "WallCheck",
    Value = false,
    Callback = function(Value)
     Config.WallCheck = Value
    end,
})

Tab:Toggle({
    Title = "TeamCheck",
    Value = false,
    Callback = function(Value)
     Config.TeamCheck = Value
    end,
})

Tab:Toggle({
    Title = "Ignore Dead",
    Value = false,
    Callback = function(Value)
     Config.DeadCheck = Value
    end,
})

Tab:Section({
 Title = "Fov Config"
})

Tab:Toggle({
    Title = "Fov Center",
    Value = Config.FovCenter,
    Callback = function(Value)
     Config.FovCenter = Value
    end,
})

Tab:Slider({
    Title = "Fov Radius",
    Step = 1,
    Value = {
        Min = 0,
        Max = 1000,
        Default = Config.FovRadius,
    },
    Callback = function(Value)
     Config.FovRadius = Value
    end,
})

Tab:Slider({
    Title = "Fov Thickness",
    Step = 0.01,
    Value = {
        Min = 0,
        Max = 10,
        Default = Config.FovThickness,
    },
    Callback = function(Value)
     Config.FovThickness = Value
    end,
})

Tab:Colorpicker({
    Title = "Fov Color",
    Color = Config.FovColor,
    Callback = function(Color)
     Config.FovColor = Color
    end,
})

Tab:Section({
 Title = "Highlight Config"
})

Tab:Toggle({
    Title = "Enable Highlight",
    Value = false,
    Callback = function(Value)
     Config.Highlight = Value
    end,
})

Tab:Slider({
    Title = "Highlight Fill Transparency",
    Value = {
        Min = 0,
        Max = 1,
        Default = 0,
    },
    Step = 0.1,
    Callback = function(Value)
        Config.FillTransparency = Value
    end,
})

Tab:Slider({
    Title = "Highlight Outline Transparency",
    Value = {
        Min = 0,
        Max = 1,
        Default = 0,
    },
    Step = 0.1,
    Callback = function(Value)
        Config.OutlineTransparency = Value
    end,
})

Tab:Colorpicker({
    Title = "Highlight Fill Color",
    Color = Config.FillColor,
    Callback = function(Color)
     Config.FillColor = Color
    end,
})

Tab:Colorpicker({
    Title = "Highlight Outline Color",
    Color = Config.OutlineColor,
    Callback = function(Color)
     Config.OutlineColor = Color
    end,
})

--// Init //--

--// Events //--

--// Loops --//
RunService.RenderStepped:Connect(function(DeltaTime)
 if not Config.Enabled then
  Fov.Visible = false
  UpdateHighlight()
  return
 end
 
 local Camera = GetCamera()
 local Mouse = Client:GetMouse()
 if not Camera then return nil end
 
 Fov.Visible = true
 Fov.Radius = Config.FovRadius
 Fov.Color = Config.FovColor
 Fov.Thickness = Config.FovThickness
 
 if Config.FovCenter then
  Fov.Position = Camera.ViewportSize / 2
 else
  local Inset = GuiService:GetGuiInset()
  Fov.Position = Vector2.new(Mouse.X,Mouse.Y + Inset.Y)
 end
 
 local WallCheckEnabled = Config.WallCheck
 local TeamCheckEnabled = Config.TeamCheck
 local DeadCheckEnabled = Config.DeadCheck
 
 local Target = nil
 local TargetFound = false
 local MaxDistance = math.huge
 for i,Player in ipairs(Players:GetPlayers()) do
  if Player == Client then continue end
  
  if not InFov(Player) then
   continue
  end
  
  if WallCheckEnabled then
   if WallCheck(Player) then
    continue
   end
  end
  
  if TeamCheckEnabled then
   if TeamCheck(Client,Player) then
    continue
   end
  end
  
  if DeadCheckEnabled then
   if IsDead(Player) then
    continue
   end
  end
  
  local Distance = GetDistanceToFov(Player)
  if not Distance then
   continue
  end
  
  if Distance < MaxDistance then
   MaxDistance = Distance
   Target = Player
   TargetFound = true
  end
 end
 
 Config.Target = Target
 
 if Config.AimCamera and Config.Target then
  local Character = GetCharacter(Config.Target)
  if Character then
   local TargetPart = GetCharacterInstance(Character,Config.TargetPart)
   if TargetPart then
    local Velocity = TargetPart.AssemblyLinearVelocity
    local Prediction = Config.Prediction
    local PredictFrame = TargetPart.CFrame * CFrame.new(Velocity * Prediction)
    
    local CurrentCFrame = Camera.CFrame
    local TargetCFrame = CFrame.lookAt(CurrentCFrame.Position,PredictFrame.Position)
    
    Camera.CFrame = CurrentCFrame:Lerp(TargetCFrame,Config.Smoothness)
   end
  end
 end
 
 if not TargetFound then
  Config.Target = nil
 end
 
 UpdateHighlight()
end)
--// Hooks //--

if not getrawmetatable or not setreadonly then return end

 local MetaTable = getrawmetatable(game)
 setreadonly(MetaTable,false)
 
 local OldIndex = MetaTable.__index
 MetaTable.__index = function(Self,Property)
  if not Config.Enabled then
   return OldIndex(Self,Property)
  end
  
  if checkcaller() then
   return OldIndex(Self,Property)
  end
  
  local Mouse = Client:GetMouse()
  if Self ~= Mouse and typeof(Self) ~= "InputObject" then
   return OldIndex(Self,Property)
  end
  
  if Property ~= "Target" and Property ~= "Hit" and Property ~= "X" and Property ~= "Y" and Property ~= "Position" then
   return OldIndex(Self,Property)
  end
  
  local Target = Config.Target
  if not Target then
   return OldIndex(Self,Property)
  end
  
  local Character = GetCharacter(Target)
  if not Character then
   return OldIndex(Self,Property)
  end
  
  local TargetPart = GetCharacterInstance(Character,Config.TargetPart)
  if not TargetPart then
   return OldIndex(Self,Property)
  end
  
  local Prediction = Config.Prediction
  local Velocity = TargetPart.AssemblyLinearVelocity
  local PredictFrame = TargetPart.CFrame * CFrame.new(Velocity * Prediction)
  
  if Property == "Target" and Self == Mouse then
   return TargetPart
  elseif Property == "Hit" and Self == Mouse then
   return PredictFrame
  elseif Property == "X" and Self == Mouse then
   local Camera = GetCamera()
   if not Camera then
    return OldIndex(Self,Property)
   end
   
   local ScreenPosition, OnScreen = Camera:WorldToViewportPoint(PredictFrame.Position)
   if not OnScreen then
    return OldIndex(Self,Property)
   end
   
   return ScreenPosition.X
  elseif Property == "Y" and Self == Mouse then
   local Camera = GetCamera()
   if not Camera then
    return OldIndex(Self,Property)
   end
   
   local ScreenPosition, OnScreen = Camera:WorldToViewportPoint(PredictFrame.Position)
   if not OnScreen then
    return OldIndex(Self,Property)
   end
   
   local Inset = GuiService:GetGuiInset()
   
   return ScreenPosition.Y - Inset.Y
  elseif typeof(Self) == "InputObject" and Property == "Position" then
   local Camera = GetCamera()
   if not Camera then
    return OldIndex(Self,Property)
   end
   
   local ScreenPosition, OnScreen = Camera:WorldToViewportPoint(PredictFrame.Position)
   if not OnScreen then
    return OldIndex(Self,Property)
   end
   
   local Inset = GuiService:GetGuiInset()
   
   return Vector3.new(ScreenPosition.X,ScreenPosition.Y - Inset.Y,ScreenPosition.Z)
  end
  
  return OldIndex(Self,Property)
 end
 
local OldNameCall = MetaTable.__namecall
MetaTable.__namecall = function(Self,...)
 if not Config.Enabled then
  return OldNameCall(Self,...)
 end
 
 if checkcaller() then
   return OldNameCall(Self,...)
  end
 
 if Self ~= UserInputService then
  return OldNameCall(Self,...)
 end
 
 local Method = getnamecallmethod()
 if Method ~= "GetMouseLocation" then
  return OldNameCall(Self,...)
 end
 
 local Target = Config.Target
  if not Target then
   return OldNameCall(Self,...)
  end
  
  local Character = GetCharacter(Target)
  if not Character then
   return OldNameCall(Self,...)
  end
  
  local TargetPart = GetCharacterInstance(Character,Config.TargetPart)
  if not TargetPart then
   return OldNameCall(Self,...)
  end
  
  local Prediction = Config.Prediction
  local Velocity = TargetPart.AssemblyLinearVelocity
  local PredictFrame = TargetPart.CFrame * CFrame.new(Velocity * Prediction)
  
  local Camera = GetCamera()
  if not Camera then
   return OldNameCall(Self,...)
  end
  
  local ScreenPosition, OnScreen = Camera:WorldToViewportPoint(PredictFrame.Position)
  if not OnScreen then
   return OldNameCall(Self,...)
  end
  
  local Inset = GuiService:GetGuiInset()
  
  local D2Position = Vector2.new(ScreenPosition.X,ScreenPosition.Y - Inset.Y)
  return D2Position
end

setreadonly(MetaTable,true)


