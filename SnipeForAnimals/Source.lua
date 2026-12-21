--// Update Protección //--
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xitadoff369-cmd/WindUIForkNx/main/dist/main.lua"))()


local function GetLastGameUpdate()
 local UniverseId = game.GameId

 local Success, Response = pcall(function()
  return game:HttpGet("https://games.roblox.com/v1/games?universeIds=".. UniverseId)
 end)

 if not Success then
  return "Failed"
 end

 local Success, Data = pcall(function()
  return game:GetService("HttpService"):JSONDecode(Response)
 end)

 if not Success then
  return "Failed"
 end

 if not Data then
  return "Failed"
 end

 if not Data.data then
  return "Failed"
 end

 if not Data.data[1] then
  return "Failed"
 end

 local Update = Data.data[1].updated

 return Update
end

local function GetLastScriptUpdate()
 return loadstring(game:HttpGet("https://raw.githubusercontent.com/NyxMods000/NyxModsUniversal/refs/heads/main/SnipeForAnimals/LastUpdate.lua"))()
end

local function ScriptIsUpdate()
 local LastGameUpdate = GetLastGameUpdate()
 local LastScriptUpdate = GetLastScriptUpdate()

 return tostring(LastGameUpdate) == tostring(LastScriptUpdate)
end

local Language = nil

local ScriptUpdated = ScriptIsUpdate()
local StartScript = nil

if not ScriptUpdated then
 Library:Popup({
    Title = "Language / Idioma",
    Icon = "languages",
    Content = "Which language do you speak? / ¿Qué idioma hablas?",
    Buttons = {
        {
            Title = "English",
            Callback = function() 
             Language = "English"
            end,
            Variant = "Tertiary",
        },
        {
            Title = "Español",
            Callback = function() 
             Language = "Spanish"
            end,
            Variant = "Primary",
        }
    }
})

repeat task.wait(0.01) until Language

if Language == "English" then
 Library:Popup({
    Title = "Warning!",
    Icon = "info",
    Content = "This script is outdated and may contain bugs or unexpected issues. Using outdated versions may also increase the risk of getting banned. Please wait for the developer to release an update, or proceed at your own risk.",
    Buttons = {
        {
            Title = "Close",
            Callback = function() 
             StartScript = false
            end,
            Variant = "Tertiary",
        },
        {
            Title = "Continue",
            Callback = function() 
             StartScript = true
            end,
            Variant = "Primary",
        }
    }
})
end

if Language == "Spanish" then
 Library:Popup({
    Title = "¡Advertencia!",
    Icon = "info",
    Content = "Este script está desactualizado y podría presentar errores o comportamientos inesperados durante su uso. Además, utilizar una versión desactualizada puede aumentar el riesgo de recibir una sanción. Te recomendamos esperar a que el desarrollador publique una actualización. Si decides continuar, será bajo tu propia responsabilidad.",
    Buttons = {
        {
            Title = "Cerrar",
            Callback = function() 
             StartScript = false
            end,
            Variant = "Tertiary",
        },
        {
            Title = "Continuar",
            Callback = function() 
             StartScript = true
            end,
            Variant = "Primary",
        }
    }
})
end

else
 StartScript = true
end

repeat task.wait(0.01) until StartScript == true or StartScript == false

if not StartScript then
 return
end

--// Notas //--

--// Dependencies //--

--// Services //--
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

--// Variables //--
local Client = Players.LocalPlayer
local PlayerGui = Client.PlayerGui
local AfkStationGui = PlayerGui:WaitForChild("AfkStation")
local SideMenus = PlayerGui:WaitForChild("SideMenus")
local PetsSlot = SideMenus:WaitForChild("PetsSlot")
local Pets = PetsSlot:WaitForChild("Pets")
local Panel = Pets:WaitForChild("Panel")
local Container = Panel:WaitForChild("Container")
local Content = Container:WaitForChild("Content")
local List = Content:WaitForChild("List")

local PlayerScripts = Client.PlayerScripts
local ClientFolder = PlayerScripts:WaitForChild("Client")
local Hunt = ClientFolder:WaitForChild("Hunt")
local AfkStationScript = ClientFolder:WaitForChild("AfkStation")
local LuckySnipeSwitch = ClientFolder:WaitForChild("LuckySnipeSwitch") and require(ClientFolder:WaitForChild("LuckySnipeSwitch"))

local ShotCutScene = ClientFolder:WaitForChild("ShotCutscene") and require(ClientFolder.ShotCutscene)

local HerdView = Workspace:WaitForChild("HerdView")
local AfkStations = Workspace:WaitForChild("AfkStations")

local AfkStation = AfkStations:WaitForChild(tostring(Client.UserId))

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local ScopeReach = require(Shared:WaitForChild("ScopeReach"))
local Herd = require(Shared:WaitForChild("Herd"))
local Eggs = Shared:WaitForChild("Eggs") and require(Shared.Eggs)
local GunShop = Shared:WaitForChild("GunShop") and require(Shared.GunShop)

local ShotFx = Remotes:WaitForChild("ShotFx")
local ShotTarget = Remotes:WaitForChild("ShotTarget")
local HerdShoot = Remotes:WaitForChild("HerdShoot")

local GunShopEquip = Remotes:WaitForChild("GunShopEquip")
local GunShopBuy = Remotes:WaitForChild("GunShopBuy")

local AfkUpgrade = Remotes:WaitForChild("AfkUpgrade")
local FarmUpgrade = Remotes:WaitForChild("FarmUpgrade")

local AfkBoost = Remotes:WaitForChild("AfkBoost")
local EggAction = Remotes:WaitForChild("EggAction")

local Creatures = Shared:WaitForChild("Creatures")
local Data = Creatures:WaitForChild("Data")
local Index = Data:WaitForChild("Index") and require(Data:WaitForChild("Index"))

local Inventory = ClientFolder:WaitForChild("Inventory") and require(ClientFolder:WaitForChild("Inventory"))

local Scope = ClientFolder:WaitForChild("Scope") and require(ClientFolder.Scope)

local X2Clicked = {}
local X2TapsCount = 1

local DeleteCount = 1

--// Tables //--
local AutoShootManager = {
 Enabled = false,
 ShootCooldown = 2,

 Animals = {},
 PriorityAnimals = {},
 AnimalTiers = {
        "Common",
        "Uncommon",
        "Rare",
        "Epic",
        "Legendary",
        "Mythic",
        "Humanoid",
        "Secret",
        "Ancient",
        "Divine",
        "Ethereal",
        "Cosmic",
        "Eternal",
        "Infinite",
        "Mystery",
        "Scaled",
        "Event",
 },
 PriorityTiers = {},

 AnimalMutations = {
        "Silver",
        "Gold",
        "Ruby",
        "Rainbow",
        "Frost",
 },
 PriorityMutations = {},
}

local AutoTrainManager = {
 Enabled = false,
 AutoX2Train = false,
 AutoX2Cooldown = 1,
}

local InventoryManager = {
 AutoDelete = false,
 AutoDeleteUnder = 0,

 ExcludeLimiteds = true,
 ExcludeEquippeds = true,
 ExcludeWithHats = true,

 ExcludeTiers = {},
 ExcludeMutations = {},

 AutoEquipBest = false,
 AutoEquipBestCooldown = 1,
}

local UpgradesManager = {
 AutoEquipBestGun = false,
 AutoUpgradeGun = false,

 AutoUpgradeFarm = false,
 AutoUpgradeTraining = false,
}

local Suffixes = {
    K  = 1e3,
    M  = 1e6,
    B  = 1e9,
    T  = 1e12,
    Qa = 1e15,
    Qi = 1e18,
    Sx = 1e21,
    Sp = 1e24,
    Oc = 1e27,
    No = 1e30,
    Dc = 1e33,
    Ud = 1e36,
    Dd = 1e39,
    Td = 1e42,
}

--// Functions //--

local function WaitForShotCutScene(MaxTime)
 local T = os.clock()
 while not ShotCutScene.isPlaying() and os.clock() - T < MaxTime do
  task.wait(0.01)
 end

 local TT = os.clock()

 while (ShotCutScene.isPlaying() or Scope.inScene()) and os.clock() - TT < 20 do
  task.wait(0.01)
 end
end

local function ParseNumber(String)
    String = String:gsub(",", ""):gsub("%s+", "")

    local Number, Suffix = String:match("^([%d%.]+)(%a*)")

    Number = tonumber(Number)
    if not Number then
        return nil
    end

    local Multiplier = Suffixes[Suffix] or 1

    return Number * Multiplier
end

local function GetRootPart(Player)
 if not Player then return end

 local Character = Player.Character
 if not Character then return end

 local RootPart = Character:FindFirstChild("HumanoidRootPart")
 if not RootPart then return end

 return RootPart
end

local function GetAnimals()
 return HerdView:GetChildren()
end

local function IsValidAnimal(Player,Animal)
 if not Player or not Animal then return end
 if not Animal:IsA("Model") then return end

 local Position = Animal:GetPivot().Position

 return ScopeReach.canShoot(Player,Position.Z) or false
end

local function GetFarthestAnimalInRange()
 local FarthestAnimal = nil
 local FarthestZ = -math.huge

 local Animals = GetAnimals()
 if not Animals then return end

 for i,Animal in ipairs(Animals) do
  if not Animal:IsA("Model") then continue end

  local Position = Animal:GetPivot().Position
  local Z = Position.Z

  if IsValidAnimal(Client,Animal) then
   if Z > FarthestZ then
    FarthestAnimal = Animal
    FarthestZ = Z
   end
  end

 end

 return FarthestAnimal
end

local function FindAnimal(Name)
 if not Name then return end

 for i,Animal in ipairs(HerdView:GetChildren()) do
  if Animal:IsA("Model") and Animal.Name == Name then
   return Animal
  end
 end

 return nil
end

local function GetAnimalData(Animal)
 if not Animal then return end

 local AnimalName = (typeof(Animal) == "string" and Animal) or Animal.Name

 for i,Data in ipairs(Index) do
  if Data.Name == AnimalName then
   return Data
  end
 end

 return
end

local function FindAnimalByTier(Tier)
 if not Tier then return end

 for i,Animal in ipairs(HerdView:GetChildren()) do
  if Animal:IsA("Model") then
   local AnimalData = GetAnimalData(Animal)
   if not AnimalData then continue end

   local AnimalTier = AnimalData.Tier

   if AnimalTier == Tier then
    return Animal
   end

  end
 end

 return nil
end

local function FindAnimalByMutation(Mutation)
 if not Mutation then return end

 for i,Animal in ipairs(HerdView:GetChildren()) do
  if Animal:IsA("Model") then
   local AnimalData = GetAnimalData(Animal)
   if not AnimalData then continue end

   local AnimalMutation = AnimalData.Mutation

   if AnimalMutation == Mutation then
    return Animal
   end

  end
 end

 return nil
end

local function GetAnimal()
 local PriorityAnimals = AutoShootManager.PriorityAnimals
 local PriorityTiers = AutoShootManager.PriorityTiers
 local PriorityMutations = AutoShootManager.PriorityMutations

 local FarthestMutationAnimal = nil
 local FarthestMutationZ = -math.huge

 --// Priorize Mutation Animal
 for i,AnimalMutation in ipairs(PriorityMutations) do
  if AnimalMutation == "" then continue end

  local Animal = FindAnimalByMutation(AnimalMutation)
  if not Animal then continue end
  if not IsValidAnimal(Client,Animal) then continue end

  local Position = Animal:GetPivot().Position
  local Z = Position.Z

  if Z > FarthestMutationZ then
   FarthestMutationAnimal = Animal
   FarthestMutationZ = Z
  end

 end

 if FarthestMutationAnimal then
  return FarthestMutationAnimal
 end

 local FarthestTierAnimal = nil
 local FarthestTierZ = -math.huge

 --// Priorize Tier Animal
 for i,AnimalTier in ipairs(PriorityTiers) do
  if AnimalTier == "" then continue end

  local Animal = FindAnimalByTier(AnimalTier)
  if not Animal then continue end
  if not IsValidAnimal(Client,Animal) then continue end

  local Position = Animal:GetPivot().Position
  local Z = Position.Z

  if Z > FarthestTierZ then
   FarthestTierAnimal = Animal
   FarthestTierZ = Z
  end
 end

 if FarthestTierAnimal then
  return FarthestTierAnimal
 end

 local FarthestPriorityAnimal = nil
 local FarthestPriorityZ = -math.huge

 --// After Priority Animal
  for i,AnimalName in ipairs(PriorityAnimals) do
   if AnimalName == "" then continue end

   local Animal = FindAnimal(AnimalName)
   if not Animal then continue end
   if not IsValidAnimal(Client,Animal) then continue end

   local Position = Animal:GetPivot().Position
   local Z = Position.Z

   if Z > FarthestPriorityZ then
    FarthestPriorityAnimal = Animal
    FarthestPriorityZ = Z
   end
  end

  if FarthestPriorityAnimal then
   return FarthestPriorityAnimal
  end

 --// Or Farthest animal
  return GetFarthestAnimalInRange()
end

local function Shoot(Animal)
 if not Animal then return end
 if not Animal:IsA("Model") then return end

 local AnimalPrimaryPart = Animal.PrimaryPart
 if not AnimalPrimaryPart then return end

 local HerdId = Animal:GetAttribute("HerdId")
 if not HerdId then return end

 Hunt.Enabled = false
 task.wait(0.1)
 Hunt.Enabled = true

 ShotFx:FireServer(AnimalPrimaryPart.Position)
 ShotTarget:FireServer(AnimalPrimaryPart,AnimalPrimaryPart.Position)
 HerdShoot:FireServer(HerdId,LuckySnipeSwitch.isOn(),"1")
end

local function AutoShoot()
 if not AutoShootManager.Enabled then return end

 local LastShoot = 0

task.spawn(function()
 while true do
  if not AutoShootManager.Enabled then break end

  local RootPart = GetRootPart(Client)
  if not RootPart then task.wait(0.01) continue end

   RootPart.CFrame = CFrame.new(-0, 4, 16)

  if os.clock() - LastShoot >= AutoShootManager.ShootCooldown then
    local Animal = GetAnimal()
    if not Animal then task.wait(0.01) continue end

    Shoot(Animal)
    WaitForShotCutScene(2)

    LastShoot = os.clock()
  end

  task.wait(0.01)
 end
end)

end

local function AutoTrain()
 task.spawn(function()
  while task.wait(0.01) do
   if not AutoTrainManager.Enabled then return end

   local RootPart = GetRootPart(Client)
   if not RootPart then continue end

   local Zone = AfkStation:FindFirstChild("Zone")
   if not Zone then continue end

   RootPart.CFrame = CFrame.new(Zone:GetPivot().Position + Vector3.new(0,3,0)) * CFrame.Angles(0,math.rad(180),0)
  end
 end)
end

local function AutoDelete()
 if not InventoryManager.AutoDelete then return end

 task.spawn(function()
  while true do
   if not InventoryManager.AutoDelete then
    break
   end

   local State = Inventory.state
   if not State then return end

   local Pets = State.Pets
   if not Pets then return end

   local ExcludeLimiteds = InventoryManager.ExcludeLimiteds
   local ExcludeEquippeds = InventoryManager.ExcludeEquippeds
   local ExcludeWithHats = InventoryManager.ExcludeWithHats

   for i,PetData in ipairs(Pets) do
    if PetData.Limited and ExcludeLimiteds then continue end
    if PetData.Equipped and ExcludeEquippeds then continue end
    if PetData.Hat and ExcludeWithHats then continue end

    local Tier = Eggs.tierOf(PetData.Animal)
    local Mutation = PetData.Mutation

    if table.find(InventoryManager.ExcludeTiers,Tier) then
     continue
    end

    if table.find(InventoryManager.ExcludeMutations,Mutation) then
     continue
    end

    local Cash = PetData.Cash
    local PetId = PetData.Id
    if not Cash then continue end
    if not PetId then continue end

    if tonumber(Cash) < tonumber(InventoryManager.AutoDeleteUnder) then
     EggAction:FireServer("Sell",PetId)
    end

    task.wait(0.01)
   end

   task.wait(0.01)
  end
 end)
end

local function AutoEquipBest()
 task.spawn(function()
  local Last = 0
  while true do
   if not InventoryManager.AutoEquipBest then
    break
   end

   if os.clock() - Last >= InventoryManager.AutoEquipBestCooldown then
    EggAction:FireServer("EquipBest")
    Last = os.clock()
   end
   task.wait(0.01)
  end
 end)
end

local function GetPlayerMoney()
 return Client:GetAttribute("Money") or 0
end

local function GetBestGunData()
 return GunShop.best(Client)
end

local function GetGunData(GunId,IsOrder)
 if not IsOrder then
  return GunShop.ById[GunId]
 else
  local Data = GunShop.Guns[GunId]
  if not Data then return end

  local Id = Data[1]
  if not Id then return end

  return GunShop.ById[Id]
 end
end

local function EquipGun(GunId)
 if not GunId then return end
 local CurrentGunId = Client:GetAttribute("GunId")

 if CurrentGunId ~= GunId then
  GunShopEquip:FireServer(GunId)
 end
end

local function BuyGun(GunId)
 if not GunId then return end

 local GunsList = GunShop.owned(Client)
 if not GunsList then return end

 if GunsList[GunId] then
  return
 end

 GunShopBuy:FireServer(GunId)
end

local function AutoUpgradeGun()
 task.spawn(function()
  while true do
   if not UpgradesManager.AutoUpgradeGun then
    break
   end

   local Money = GetPlayerMoney()
   local BestGunData = GetBestGunData()
   if not Money then task.wait(0.01) continue end
   if not BestGunData then task.wait(0.01) continue end

   local GunOrder = BestGunData.Order
   if not GunOrder or not tonumber(GunOrder) then task.wait(0.01) continue end

   local NextGunOrder = tonumber(GunOrder) + 1
   if not NextGunOrder then task.wait(0.01) continue end

   local NextGunData = GetGunData(NextGunOrder,true)
   if not NextGunData then task.wait(0.01) continue end

   local NextGunPrice = NextGunData.Price
   local NextGunId = NextGunData.Id
   if not NextGunPrice then task.wait(0.01) continue end
   if not NextGunId then task.wait(0.01) continue end

   if Money < NextGunPrice then
    task.wait(0.01)
    continue
   end

   local RootPart = GetRootPart(Client)
   if not RootPart then
    task.wait(0.01)
    continue
   end

   local OldCF = RootPart.CFrame

   RootPart.CFrame = CFrame.new(-77, 4, 9)
   task.wait(0.1)
   BuyGun(tonumber(NextGunId))
   task.wait(0.1)
   RootPart.CFrame = OldCF

   task.wait(0.01)
  end
 end)
end

local function AutoEquipBestGun()
 task.spawn(function()
  while true do
   if not UpgradesManager.AutoEquipBestGun then
    break
   end

   local BestGunData = GetBestGunData()
   if not BestGunData then
    task.wait(0.01)
    continue
   end

   local Id = BestGunData.Id
   if not Id then
    task.wait(0.01)
    continue
   end

   local CurrentGunId = Client:GetAttribute("GunId")
   if not CurrentGunId then
    task.wait(0.01)
    continue
   end

   if Id == CurrentGunId then
    task.wait(0.01)
    continue
   end

   local RootPart = GetRootPart(Client)
   if not RootPart then
    task.wait(0.01)
    continue
   end

   local OldCF = RootPart.CFrame

   RootPart.CFrame = CFrame.new(-77, 4, 9)
   task.wait(0.1)
   EquipGun(tonumber(Id))
   task.wait(0.1)
   RootPart.CFrame = OldCF

   task.wait(0.01)
  end
 end)
end

local function AutoUpgradeTraining()
 task.spawn(function()
  local LastUpgrade = 0

  while true do
   if not UpgradesManager.AutoUpgradeTraining then
    break
   end
   
   local DummyLevel = AfkStation and AfkStation:GetAttribute("Level")

   if os.clock() - LastUpgrade >= 1 then
    AfkUpgrade:FireServer(DummyLevel + 1)
    LastUpgrade = os.clock()
   end
   task.wait(0.01)
  end
 end)
end

local function AutoUpgradeFarm()
 task.spawn(function()
  local LastUpgrade = 0

  while true do
   if not UpgradesManager.AutoUpgradeFarm then
    break
   end

   if os.clock() - LastUpgrade >= 1 then
    FarmUpgrade:FireServer()
    LastUpgrade = os.clock()
   end
   task.wait(0.01)
  end
 end)
end

--// Ui //--
local Window = Library:CreateWindow({
  Title = "Snipe For Animals | NyxMods",
  Icon = "rbxassetid://86507528059862",
  Author = "NyxMods",
  Background = "rbxassetid://86507528059862",
  BackgroundImageTransparency = 0.5,
})

Window:EditOpenButton({
 Title = "SFA | NyxMods"
})

Window:Tag({
 Title = "Full"
})

local AutoShootTab = Window:Tab({
 Title = "Hunting",
 Icon = "crosshair",
})

AutoShootTab:Section({
 Title = "Auto Hunt",
})

AutoShootTab:Toggle({
    Title = "Auto Hunt",
    Desc = "Automatically hunts animals within shooting range.",
    Value = AutoShootManager.Enabled,
    Callback = function(Value)
     AutoShootManager.Enabled = Value

     if Value then
      AutoShoot()
     end

    end
})

AutoShootTab:Section({
 Title = "Hunting Settings",
})

AutoShootTab:Slider({
    Title = "Shot Delay",
    Desc = "Set the delay between consecutive shots.",
    Step = 0.01,
    Value = {
        Min = 0.01,
        Max = 10,
        Default = AutoShootManager.ShootCooldown,
    },
    Callback = function(Value)
     AutoShootManager.ShootCooldown = Value
    end,
})

AutoShootTab:Dropdown({
    Title = "Mutation Priority",
    Desc = "Prioritize animals with selected mutations.",
    Values = AutoShootManager.AnimalMutations,
    Value = {""},
    Multi = true,
    AllowNone = true,
    Callback = function(Option) 
     AutoShootManager.PriorityMutations = Option
    end
})

AutoShootTab:Dropdown({
    Title = "Tier Priority",
    Desc = "Prioritize animals based on their tier.",
    Values = AutoShootManager.AnimalTiers,
    Value = {""},
    Multi = true,
    AllowNone = true,
    Callback = function(Option) 
     AutoShootManager.PriorityTiers = Option
    end
})

local AnimalsDropdown = AutoShootTab:Dropdown({
    Title = "Preferred Animals",
    Desc = "Select specific animals to prioritize.",
    Values = AutoShootManager.Animals,
    Value = {""},
    Multi = true,
    AllowNone = true,
    Callback = function(Option) 
     AutoShootManager.PriorityAnimals = Option
    end
})

local AutoTrainTab = Window:Tab({
 Title = "Training",
 Icon = "dumbbell"
})

AutoTrainTab:Section({
 Title = "Auto Train",
})

AutoTrainTab:Toggle({
    Title = "Auto Train",
    Desc = "Automatically moves your character to the training zone.",
    Value = AutoTrainManager.Enabled,
    Callback = function(Value)
     AutoTrainManager.Enabled = Value

     if Value then
      AutoTrain()
     end

    end
})

AutoTrainTab:Toggle({
    Title = "Auto Claim X2",
    Desc = "Automatically claims available X2 training boosts.",
    Value = AutoTrainManager.AutoX2Train,
    Callback = function(Value)
     AutoTrainManager.AutoX2Train = Value
    end
})

AutoTrainTab:Slider({
    Title = "Claim Delay",
    Desc = "Set the delay before claiming each boost.",
    Step = 0.1,
    Value = {
        Min = 0,
        Max = 3,
        Default = AutoTrainManager.AutoX2Cooldown,
    },
    Callback = function(Value)
     AutoTrainManager.AutoX2Cooldown = Value
    end,
})

local InventoryTab = Window:Tab({
 Title = "Pet Manager",
 Icon = "backpack"
})

InventoryTab:Section({
 Title = "Auto Sell"
})

InventoryTab:Toggle({
    Title = "Auto Sell",
    Desc = "Automatically sells pets below the specified value.",
    Value = InventoryManager.AutoDelete,
    Callback = function(Value)
     InventoryManager.AutoDelete = Value

     if Value then
      AutoDelete()
     end

    end
})

InventoryTab:Input({
    Title = "Sell Below Value",
    Desc = "Pets with a cash value below this amount will be sold.",
    Value = InventoryManager.AutoDeleteUnder,
    Type = "Input",
    Placeholder = "Enter Number...",
    Callback = function(Input) 
        InventoryManager.AutoDeleteUnder = Input
    end
})

InventoryTab:Toggle({
    Title = "Keep Hat Pets",
    Desc = "Prevent currently Hat pets from being sold.",
    Value = InventoryManager.ExcludeWithHats,
    Callback = function(Value)
     InventoryManager.ExcludeWithHats = Value
    end
})

InventoryTab:Toggle({
    Title = "Keep Limited Pets",
    Desc = "Prevent limited pets from being sold.",
    Value = InventoryManager.ExcludeLimiteds,
    Callback = function(Value)
     InventoryManager.ExcludeLimiteds = Value
    end
})

InventoryTab:Toggle({
    Title = "Keep Equipped Pets",
    Desc = "Prevent currently equipped pets from being sold.",
    Value = InventoryManager.ExcludeEquippeds,
    Callback = function(Value)
     InventoryManager.ExcludeEquippeds = Value
    end
})

InventoryTab:Dropdown({
    Title = "Protected Tiers",
    Desc = "Select tiers that should be excluded from auto selling.",
    Values = AutoShootManager.AnimalTiers,
    Value = {""},
    Multi = true,
    AllowNone = true,
    Callback = function(Option) 
     InventoryManager.ExcludeTiers = Option
    end
})

InventoryTab:Dropdown({
    Title = "Protected Mutations",
    Desc = "Select mutations that should be excluded from auto selling.",
    Values = AutoShootManager.AnimalMutations,
    Value = {""},
    Multi = true,
    AllowNone = true,
    Callback = function(Option) 
     InventoryManager.ExcludeMutations = Option
    end
})

InventoryTab:Section({
 Title = "Auto Equip"
})

InventoryTab:Toggle({
    Title = "Auto Equip Best",
    Desc = "Automatically equips the pets with the highest cash values.",
    Value = InventoryManager.AutoEquipBest,
    Callback = function(Value)
     InventoryManager.AutoEquipBest = Value

     if Value then
      AutoEquipBest()
     end

    end
})

InventoryTab:Slider({
    Title = "Equip Cooldown",
    Desc = "Set how often the best pets are equipped.",
    Step = 0.1,
    Value = {
        Min = 0,
        Max = 10,
        Default = InventoryManager.AutoEquipBestCooldown,
    },
    Callback = function(Value)
     InventoryManager.AutoEquipBestCooldown = Value
    end,
})

local UpgradesTab = Window:Tab({
 Title = "Upgrades",
 Icon = "arrow-big-up"
})

UpgradesTab:Section({
 Title = "Gun Upgrades",
})

UpgradesTab:Toggle({
    Title = "Auto Buy Best Gun",
    Desc = "Automatically purchases the best available gun.",
    Value = UpgradesManager.AutoUpgradeGun,
    Callback = function(Value)
     UpgradesManager.AutoUpgradeGun = Value

     if Value then
      AutoUpgradeGun()
     end

    end
})

UpgradesTab:Toggle({
    Title = "Auto Equip Best Gun",
    Desc = "Automatically equips the best gun you own.",
    Value = UpgradesManager.AutoEquipBestGun,
    Callback = function(Value)
     UpgradesManager.AutoEquipBestGun = Value

     if Value then
      AutoEquipBestGun()
     end

    end
})

UpgradesTab:Section({
 Title = "Other Upgrades",
})

UpgradesTab:Toggle({
    Title = "Auto Upgrade Farm",
    Desc = "Automatically upgrades your farm.",
    Value = UpgradesManager.AutoUpgradeFarm,
    Callback = function(Value)
     UpgradesManager.AutoUpgradeFarm = Value

     if Value then
      AutoUpgradeFarm()
     end
    end
})

UpgradesTab:Toggle({
    Title = "Auto Upgrade Training",
    Desc = "Automatically upgrades your training facilities.",
    Value = UpgradesManager.AutoUpgradeTraining,
    Callback = function(Value)
     UpgradesManager.AutoUpgradeTraining = Value

     if Value then
      AutoUpgradeTraining()
     end
    end
})

local InfoTab = Window:Tab({
 Title = "Info",
 Icon = "scroll-text"
})

InfoTab:Section({
 Title = "Credits To:",
})

InfoTab:Paragraph({
 Title = "NyxMods",
 Desc = "Developer of NyxMods Universal and others"
})

InfoTab:Paragraph({
 Title = "Coffee",
 Desc = "Essential fuel for the development process"
})

InfoTab:Section({
 Title = "Social",
})

InfoTab:Paragraph({
 Title = "Youtube:",
 Desc = "NyxMods_0000 // NyxMods"
})

InfoTab:Paragraph({
 Title = "TikTok:",
 Desc = "nyxmods // NyxM0ds"
})

InfoTab:Paragraph({
 Title = "Discord Server:",
 Desc = "NyxMods Community"
})

InfoTab:Section({
 Title = "Links",
})

InfoTab:Button({
    Title = "Copy Youtube Link:",
    Callback = function()
     setclipboard("https://youtube.com/@nyxmods_0000?si=_q8cIZ1LB6WKqboy")
    end
})

InfoTab:Button({
    Title = "Copy TikTok Link:",
    Callback = function()
     setclipboard("https://www.tiktok.com/@nyxmods?_r=1&_t=ZS-9CJBHDRCSwf")
    end
})

InfoTab:Button({
    Title = "Copy Discord Link:",
    Callback = function()
     setclipboard("https://discord.gg/NZn7bcMeMd")
    end
})

--// Init //--

for i,Animal in ipairs(HerdView:GetChildren()) do
 if not Animal:IsA("Model") then continue end

 local Name = Animal.Name

 if not table.find(AutoShootManager.Animals,Name) then
  table.insert(AutoShootManager.Animals,Name)
  AnimalsDropdown:Refresh(AutoShootManager.Animals)
 end

end

--// Events //--
AfkStations.ChildAdded:Connect(function(Child)
 if Child and Child:IsA("Model") and Child.Name == tostring(Client.UserId) then
  AfkStation = Child
 end
end)

HerdView.ChildAdded:Connect(function(Child)
 if not Child:IsA("Model") then return end

 local Name = Child.Name

 if not table.find(AutoShootManager.Animals,Name) then
  table.insert(AutoShootManager.Animals,Name)
  AnimalsDropdown:Refresh(AutoShootManager.Animals)
 end
end)

AfkStationGui.ChildAdded:Connect(function(Child)
 if Child.Name ~= "Tap" then
  return
 end

 local Button = Child:FindFirstChild("Button") or Child:WaitForChild("Button",0.5)

 if not Button then
  return
 end

 Button.MouseButton1Click:Connect(function()
  if not table.find(X2Clicked,Button) then
  X2TapsCount = X2TapsCount + 1
  table.insert(X2Clicked,Button)
  end
 end)

 if AutoTrainManager.AutoX2Train then
  task.wait(AutoTrainManager.AutoX2Cooldown)
  AfkBoost:FireServer(tostring(X2TapsCount))
  task.wait(0.1)
  Child:Destroy()
 end

end)

--// Loops //--

--// Hooks //--

--// Info //-- 