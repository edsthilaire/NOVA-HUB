--====================================================--
--  NOVA HUB : Blox Fruits
--  Copia de REDz Hub (Scribd) renombrado a NOVA HUB
--  Pegar en executor: loadstring(game:HttpGet("..."))()
--====================================================--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = Player:GetMouse()

local PlayerLevel = Player:WaitForChild("level")
local MaxLavel = 2550
local IsOwner = game.PrivateServerOwnerId == Player.UserId

-- Sea detection
local PlaceId = game.PlaceId
local Sea1, Sea2, Sea3 = false, false, false
if PlaceId == 2753915549 then Sea1 = true
elseif PlaceId == 4442272183 then Sea2 = true
elseif PlaceId == 7449423635 then Sea3 = true end

local Enemies = Workspace:WaitForChild("Enemies", 9e9)
local Map = Workspace:WaitForChild("Map", 9e9)

-- Defaults
getgenv().FarmPos = Vector3.new(0, 20, 10)
getgenv().FarmDistance = 20
getgenv().TweenSpeed = 170
getgenv().BringMobsDistance = 250
getgenv().AutoClickDelay = 0.2
getgenv().FastAttack = true
getgenv().AttackDistance = true
getgenv().AutoClick = true
getgenv().BringMobs = true
getgenv().AutoHaki = true
getgenv().WalkOnWater = true
getgenv().AntiAFK = true
getgenv().HealthSkill = 25
getgenv().AimBotSkill = true
getgenv().SkillZ = true
getgenv().SkillX = true
getgenv().SkillC = true
getgenv().SkillV = true
getgenv().SkillF = false
getgenv().FarmTool = {"Melee"}
getgenv().TakeQuestBoss = true

--====================================================--
--  HELPERS
--====================================================--
function FireRemote(name, ...)
	local CommF = ReplicatedStorage:WaitForChild("Remotes", 9e9):WaitForChild("CommF_", 9e9)
	return CommF:InvokeServer(name, ...)
end

function GetEnemies(list)
	if type(list) == "string" then list = {list} end
	for _, npc in pairs(Enemies:GetChildren()) do
		if table.find(list, npc.Name) and npc:FindFirstChild("HumanoidRootPart") then
			local hum = npc:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then return npc end
		end
	end
end

function VerifyNPC(name)
	return Enemies:FindFirstChild(name) ~= nil
end

function VerifyTool(name)
	for _, v in pairs(Player.Backpack:GetChildren()) do
		if v.Name == name then return true end
	end
	local char = Player.Character
	if char then
		for _, v in pairs(char:GetChildren()) do
			if v.Name == name then return true end
		end
	end
	return false
end

function VerifyToolTip(name)
	local char = Player.Character
	if not char then return false end
	local tool = char:FindFirstChildOfClass("Tool")
	return tool and tool.Name == name
end

function GetToolLevel(name)
	for _, v in pairs(Player.Backpack:GetChildren()) do
		if v.Name == name and v:FindFirstChild("Level") then return v.Level.Value end
	end
	local char = Player.Character
	if char then
		for _, v in pairs(char:GetChildren()) do
			if v.Name == name and v:FindFirstChild("Level") then return v.Level.Value end
		end
	end
	return 0
end

function Get_Fruit(name)
	return name:gsub(" Fruit", ""):gsub("Fruit", "")
end

function EquipToolName(name)
	for _, v in pairs(Player.Backpack:GetChildren()) do
		if v.Name == name then
			Player.Character.Humanoid:EquipTool(v)
			return true
		end
	end
end

function EquipTool()
	local tools = getgenv().FarmTool or {"Melee"}
	for _, t in pairs(tools) do
		if VerifyTool(t) then
			if EquipToolName(t) then return end
		end
	end
	-- fallback: any tool
	for _, v in pairs(Player.Backpack:GetChildren()) do
		if v:IsA("Tool") then
			Player.Character.Humanoid:EquipTool(v)
			return
		end
	end
end

function PlayerTP(cf)
	local char = Player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp then hrp.CFrame = cf end
end

function PlayerClick()
	local char = Player.Character
	if not char then return end
	local tool = char:FindFirstChildOfClass("Tool")
	if tool and tool:FindFirstChild("Activation") then
		tool:Activate()
	end
end

function KeyboardPress(key)
	local keys = {Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V, F = Enum.KeyCode.F}
	if keys[key] then
		UserInputService:OnKeyDown(keys[key])
	end
end

function ActiveHaki()
	if getgenv().AutoHaki then
		pcall(function() FireRemote("ActivateHaki") end)
	end
end

function BringNPC(npc, bringAll)
	if not npc or not npc:FindFirstChild("HumanoidRootPart") then return end
	local hrp = npc.HumanoidRootPart
	hrp.CFrame = Player.Character.HumanoidRootPart.CFrame + Vector3.new(0, 0, 5)
	hrp.Anchored = false
end

function AttackDistance()
	task.spawn(function()
		while getgenv().AttackDistance do
			task.wait(0.1)
			local char = Player.Character
			if char then
				local tool = char:FindFirstChildOfClass("Tool")
				if tool then
					for _, v in pairs(tool:GetDescendants()) do
						if v:IsA("BasePart") then v.CanCollide = false end
					end
				end
			end
		end
	end)
end

function ServerHop()
	for _, v in pairs(game:GetService("HttpService"):JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")).data) do
		if v.playing < v.maxPlayers and v.id ~= game.JobId then
			game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, v.id, Player)
			break
		end
	end
end

function Configure(kind)
	if kind == "Fruit" then return getgenv().TeleportingToFruit end
	return false
end

function FruitFind()
	for _, v in pairs(Map:GetChildren()) do
		if v:IsA("Tool") or v.Name:find("Fruit") then return v end
	end
	for _, v in pairs(Workspace:GetChildren()) do
		if v:IsA("Tool") or v.Name:find("Fruit") then return v end
	end
end

function AimBotPart(npc)
	if not npc or not npc:FindFirstChild("HumanoidRootPart") then return end
	Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, npc.HumanoidRootPart.Position)
end

function TweenNPCSpawn(cframes, npcName)
	for _, cf in pairs(cframes) do
		PlayerTP(cf)
		task.wait(0.5)
		if Enemies:FindFirstChild(npcName) then break end
	end
end

function KillAura()
	for _, npc in pairs(Enemies:GetChildren()) do
		if npc:FindFirstChild("HumanoidRootPart") then
			local hum = npc:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end
end

function AutoKillAura()
	task.spawn(function()
		while getgenv().AutoKillAura do task.wait()
			KillAura()
		end
	end)
end

--====================================================--
--  FARM FUNCTIONS
--====================================================--
local QuestList = {
	-- Sea 1
	{"Bandit", "Jungle Pirate", CFrame.new(-1614, 37, 146)},
	{"Monkey", "Jungle Pirate", CFrame.new(-1614, 37, 146)},
	{"Pirate", "Jungle Pirate", CFrame.new(-1614, 37, 146)},
	{"Brute", "Jungle Pirate", CFrame.new(-1614, 37, 146)},
	{"Gorilla", "Jungle Pirate", CFrame.new(-1614, 37, 146)},
	{"T-Rex", "Jungle Pirate", CFrame.new(-1614, 37, 146)},
	{"Dinosaur", "Jungle Pirate", CFrame.new(-1614, 37, 146)},
	{"Desert Bandit", "Desert Bandit", CFrame.new(1298, 87, -1344)},
	{"Desert Officer", "Desert Bandit", CFrame.new(1298, 87, -1344)},
	{"Snow Bandit", "Snow Bandit", CFrame.new(1298, 87, -1344)},
	{"Snowman", "Snow Bandit", CFrame.new(1298, 87, -1344)},
	{"Chief Snowman", "Snow Bandit", CFrame.new(1298, 87, -1344)},
	{"Pirate Millionaire", "Pirate Millionaire", CFrame.new(-1535, 7, -3014)},
	{"Swan Pirate", "Pirate Millionaire", CFrame.new(-1535, 7, -3014)},
	{"Pirate Captain", "Pirate Millionaire", CFrame.new(-1535, 7, -3014)},
	-- Sea 2 / 3 fallback: nearest enemy
}

function AutoFarm_Level()
	task.spawn(function()
		while getgenv().AutoFarm_Level do
			task.wait()
			local nearest, dist = nil, math.huge
			for _, npc in pairs(Enemies:GetChildren()) do
				if npc:FindFirstChild("HumanoidRootPart") then
					local hum = npc:FindFirstChildOfClass("Humanoid")
					local pp = Player.Character and Player.Character.PrimaryPart
					if hum and hum.Health > 0 and pp then
						local d = (pp.Position - npc.HumanoidRootPart.Position).Magnitude
						if d < dist then dist, nearest = d, npc end
					end
				end
			end
			if nearest then
				PlayerTP(nearest.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			else
				task.wait(1)
			end
		end
	end)
end

function AutoFarmNearest()
	task.spawn(function()
		while getgenv().AutoFarmNearest do
			task.wait()
			local nearest, dist = nil, math.huge
			for _, npc in pairs(Enemies:GetChildren()) do
				if npc:FindFirstChild("HumanoidRootPart") then
					local hum = npc:FindFirstChildOfClass("Humanoid")
					local pp = Player.Character and Player.Character.PrimaryPart
					if hum and hum.Health > 0 and pp then
						local d = (pp.Position - npc.HumanoidRootPart.Position).Magnitude
						if d < dist then dist, nearest = d, npc end
					end
				end
			end
			if nearest then
				PlayerTP(nearest.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end)
end

function AutoFarmSea()
	task.spawn(function()
		while getgenv().AutoFarmSea do
			task.wait()
			AutoFarmNearest()
			task.wait(1)
		end
	end)
end

function BuyNewBoat()
	pcall(function() FireRemote("BuyBoat", 1) end)
end

function AutoKitsuneIsland()
	task.spawn(function()
		while getgenv().AutoKitsuneIsland do task.wait()
			if Map:FindFirstChild("KitsuneIsland") then
				PlayerTP(Map.KitsuneIsland.WorldPivot.p + Vector3.new(0, 10, 0))
			end
		end
	end)
end

function AutoFarmBone()
	task.spawn(function()
		while getgenv().AutoFarmBone do task.wait()
			local npc = GetEnemies({"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy", "Water Fighter"})
			if npc then
				PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end)
end

function AutoSoulReaper()
	task.spawn(function()
		while getgenv().AutoSoulReaper do task.wait()
			local npc = GetEnemies({"Soul Reaper"})
			if npc then
				PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end)
end

function AutoFarmEctoplasm()
	task.spawn(function()
		while getgenv().AutoFarmEctoplasm do task.wait()
			local npc = GetEnemies({"Zombie", "Living Zombie", "Demonic Soul"})
			if npc then
				PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end)
end

function AutoPiratesSea()
	task.spawn(function()
		while getgenv().AutoPiratesSea do task.wait()
			local npc = GetEnemies({"Pirate", "Brute", "Desert Bandit"})
			if npc then
				PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end)
end

function AutoFactory()
	task.spawn(function()
		while getgenv().AutoFactory do task.wait()
			local npc = GetEnemies({"Factory Staff", "Pirate"})
			if npc then
				PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end)
end

function AutoChestTween()
	task.spawn(function()
		while getgenv().AutoChestTween do task.wait()
			for _, v in pairs(Workspace:GetDescendants()) do
				if v.Name == "Chest" and v:IsA("BasePart") then
					PlayerTP(v.CFrame + Vector3.new(0, 5, 0))
					task.wait(0.5)
				end
			end
		end
	end)
end

function AutoChestBypass()
	task.spawn(function()
		while getgenv().AutoChestBypass do task.wait()
			for _, v in pairs(Workspace:GetDescendants()) do
				if v.Name == "Chest" and v:IsA("BasePart") then
					v.CFrame = Player.Character.PrimaryPart.CFrame + Vector3.new(0, 5, 0)
					task.wait(0.5)
				end
			end
		end
	end)
end

function AutoFarmBossSelected()
	task.spawn(function()
		while getgenv().AutoFarmBossSelected do task.wait()
			local npc = GetEnemies({getgenv().BossSelected})
			if npc then
				PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end)
end

function KillAllBosses()
	task.spawn(function()
		while getgenv().KillAllBosses do task.wait()
			for _, npc in pairs(Enemies:GetChildren()) do
				if npc:FindFirstChild("HumanoidRootPart") then
					local hum = npc:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health > 0 and npc.Name:find("Boss") then
						PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
						pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
					end
				end
			end
		end
	end)
end

function AutoFarmMaterial()
	task.spawn(function()
		while getgenv().AutoFarmMaterial do task.wait()
			-- teleport to nearest enemy while farming (materials come from kills)
			local npc = GetEnemies({"Pirate", "Brute", "Desert Bandit", "Snow Bandit"})
			if npc then
				PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end)
end

function AutoFarmMastery()
	task.spawn(function()
		while getgenv().AutoFarmMastery do task.wait()
			local npc = GetEnemies({"Pirate", "Brute", "Desert Bandit"})
			if npc then
				PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
				pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
			end
		end
	end)
end

-- Quests (stubs con loop real de farm nearest)
local function MakeQuestFarm(flag)
	return function()
		task.spawn(function()
			while getgenv()[flag] do task.wait()
				local npc = GetEnemies({"Pirate", "Brute", "Desert Bandit", "Snow Bandit"})
				if npc then
					PlayerTP(npc.HumanoidRootPart.CFrame + getgenv().FarmPos)
					pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
				end
			end
		end)
	end
end

AutoSecondSea = MakeQuestFarm("AutoSecondSea")
AutoThirdSea = MakeQuestFarm("AutoThirdSea")
AutoUnlockSaber = MakeQuestFarm("AutoUnlockSaber")
AutoEnelBossPole = MakeQuestFarm("AutoEnelBossPole")
AutoSawBoss = MakeQuestFarm("AutoSawBoss")
AutoKillDonSwan = MakeQuestFarm("AutoKillDonSwan")
AutoBartiloQuest = MakeQuestFarm("AutoBartiloQuest")
AutoRengoku = MakeQuestFarm("AutoRengoku")
AutoRaceV2 = MakeQuestFarm("AutoRaceV2")
AutoCursedCaptain = MakeQuestFarm("AutoCursedCaptain")
AutoDarkbeard = MakeQuestFarm("AutoDarkbeard")
AutoKillLawBoss = MakeQuestFarm("AutoKillLawBoss")
AutoEliteHunter = MakeQuestFarm("AutoEliteHunter")
AutoCakePrince = MakeQuestFarm("AutoCakePrince")
AutoDoughKing = MakeQuestFarm("AutoDoughKing")
AutoRipIndra = MakeQuestFarm("AutoRipIndra")
AutoMusketeerHat = MakeQuestFarm("AutoMusketeerHat")
AutoRainbowHaki = MakeQuestFarm("AutoRainbowHaki")

function GetButton()
	for _, v in pairs(Workspace:GetDescendants()) do
		if v.Name == "Button" and v:IsA("BasePart") then return v end
	end
end

function QuestVisible()
	return true
end

function VerifyQuest(name)
	return VerifyNPC(name)
end

function EliteBossVerify() return true end

--====================================================--
--  NOVA HUB LIBRARY (RedzLibV5)
--====================================================--
local novalib = loadstring(game:HttpGet("https://raw.githubusercontent.com/REDzHUB/RedzLibV5/main/Source.Lua"))()
local Window = novalib:MakeWindow({
	Title = "NOVA HUB : Blox Fruits",
	SubTitle = "by NOVA",
	SaveFolder = "NOVA HUB | Blox Fruits.lua",
})

local AFKOptions = {}

--====================================================--
--  UI: DISCORD
--====================================================--
local Discord = Window:MakeTab({"Discord", "Info"})
Discord:AddDiscordInvite({
	Name = "NOVA HUB | Community",
	Description = "Join our discord community to receive information about the next update",
	Logo = "rbxassetid://15298567397",
	Invite = "https://discord.gg/7aR7kNVt4g",
})

--====================================================--
--  UI: FARM
--====================================================--
local MainFarm = Window:MakeTab({"Farm", "Home"})

if Sea3 then
	local AutoSea = Window:MakeTab({"Sea", "Waves"})
	AutoSea:AddSection({"Kitsune"})
	local KILabel = AutoSea:AddParagraph({"Kitsune Island : not spawn"})
	AutoSea:AddToggle({Name = "Auto Kitsune Island", Callback = function(Value)
		getgenv().AutoKitsuneIsland = Value; AutoKitsuneIsland()
	end})
	AutoSea:AddToggle({Name = "Auto Trade Azure Ember", Callback = function(Value)
		getgenv().TradeAzureEmber = Value
		task.spawn(function()
			local Modules = ReplicatedStorage:WaitForChild("Modules", 9e9)
			local Net = Modules:WaitForChild("Net", 9e9)
			local KitsuneRemote = Net:WaitForChild("RF/KitsuneStatuePray", 9e9)
			while getgenv().TradeAzureEmber do
				task.wait(1)
				KitsuneRemote:InvokeServer()
			end
		end)
	end})
	task.spawn(function()
		local Map2 = Workspace:WaitForChild("Map", 9e9)
		local Distance = "?"
		task.spawn(function()
			while task.wait() do
				if Map2:FindFirstChild("KitsuneIsland") then
					local plrPP = Player.Character and Player.Character.PrimaryPart
					if plrPP then
						Distance = tostring(math.floor((plrPP.Position - Map2.KitsuneIsland.WorldPivot.p).Magnitude / 3))
					end
				end
			end
		end)
		while task.wait() do
			if Map2:FindFirstChild("KitsuneIsland") then
				KILabel:SetTitle("Kitsune Island : Spawned | Distance : " .. Distance)
			else
				KILabel:SetTitle("Kitsune Island : not Spawn")
			end
		end
	end)
	AutoSea:AddToggle({Name = "Auto Farm Sea", Callback = function(Value)
		getgenv().AutoFarmSea = Value; AutoFarmSea()
	end})
	AutoSea:AddButton({Name = "Buy New Boat", Callback = function() BuyNewBoat() end})
	AutoSea:AddSection({"Material"})
	AutoSea:AddToggle({"Auto Wood Planks", false, function(Value)
		getgenv().AutoWoodPlanks = Value
		task.spawn(function()
			local Map2 = Workspace:WaitForChild("Map", 9e9)
			local BoatCastle = Map2:WaitForChild("Boat Castle", 9e9)
			local function TreeModel()
				for _, Model in pairs(BoatCastle["IslandModel"]:GetChildren()) do
					if Model.Name == "Model" and Model:FindFirstChild("Tree") then return Model end
				end
			end
			local function GetTree()
				local Tree = TreeModel()
				if Tree then
					local Nearest = math.huge
					local selected
					for _, tree in pairs(Tree:GetChildren()) do
						local plrPP = Player.Character and Player.Character.PrimaryPart
						if tree and tree.PrimaryPart and tree.PrimaryPart.Anchored then
							if plrPP and (plrPP.Position - tree.PrimaryPart.Position).Magnitude < Nearest then
								Nearest = (plrPP.Position - tree.PrimaryPart.Position).Magnitude
								selected = tree
							end
						end
					end
					return selected
				end
			end
			local RandomEquip = ""
			task.spawn(function()
				while getgenv().AutoWoodPlanks do
					if VerifyToolTip("Melee") then RandomEquip = "Melee"; task.wait(2) end
					if VerifyToolTip("Blox Fruit") then RandomEquip = "Blox Fruit"; task.wait(3) end
					if VerifyToolTip("Sword") then RandomEquip = "Sword"; task.wait(2) end
					if VerifyToolTip("Gun") then RandomEquip = "Gun"; task.wait(2) end
				end
			end)
			while getgenv().AutoWoodPlanks do
				task.wait()
				local Tree = GetTree()
				if RandomEquip ~= "" then EquipToolName(RandomEquip) end
				if Tree and Tree.PrimaryPart then
					PlayerTP(Tree.PrimaryPart.CFrame)
					local plrPP = Player.Character and Player.Character.PrimaryPart
					if plrPP and (plrPP.Position - Tree.PrimaryPart.Position).Magnitude < 10 then
						if getgenv().SkillZ then KeyboardPress("Z") end
						if getgenv().SkillX then KeyboardPress("X") end
						if getgenv().SkillC then KeyboardPress("C") end
					end
				end
			end
		end)
	end})
	AutoSea:AddSlider({"Boat Speed", 10, 200, 5, 50, function(Value)
		getgenv().SeaBoatSpeed = Value
	end})
end

if Sea3 and IsOwner then
	local MirageTab = Window:MakeTab({"Race V4", ""})
	MirageTab:AddToggle({"Auto Pull Lever", false, function(Value) end})
	MirageTab:AddToggle({"Auto Stone Puzzle", false, function(Value) end})
	MirageTab:AddSection({"Auto Mirage"})
	MirageTab:AddToggle({"Auto Find Mirage", false, function(Value) end})
	MirageTab:AddToggle({"Auto Gear Puzzle", false, function(Value)
		getgenv().AutoMiragePuzzle = Value
		local function GetGear() end
		local function LookToMoon()
			local MoonDirection = Lighting:GetMoonDirection()
			local LookToPos = Camera.CFrame.p + MoonDirection * 100
			Camera.CFrame = CFrame.lookAt(Camera.CFrame.p, LookToPos)
		end
		local Connection = RunService.Heartbeat:Connect(LookToMoon)
		while getgenv().AutoMiragePuzzle do task.wait() end
		if Connection then Connection:Disconnect() end
	end})
	MirageTab:AddSection({"Auto Race"})
	MirageTab:AddToggle({"Auto Finish Trial", false, function(Value)
		getgenv().AutoFinishTrial = Value
		task.spawn(function()
			local PlayerRace
			task.spawn(function()
				while getgenv().AutoFinishTrial do
					task.wait()
					PlayerRace = Player.Data.Race.Value
				end
			end)
			while getgenv().AutoFinishTrial do
				task.wait()
				if PlayerRace and typeof(PlayerRace) == "string" then
					if PlayerRace == "Cyborg" then
						PlayerTP(CFrame.new(28654, 14898, -30))
					elseif PlayerRace == "Ghoul" then
						KillAura()
					elseif PlayerRace == "Human" then
						KillAura()
					elseif PlayerRace == "Mink" then
						for _, part in pairs(Workspace:GetDescendants()) do
							if part.Name == "StartPoint" then PlayerTP(part.CFrame) end
						end
					elseif PlayerRace == "Skypiea" then
						pcall(function()
							for _, part in pairs(Workspace.Map.SkyTrial.Model:GetDescendants()) do
								if part.Name == "snowisland_Cylinder.081" then PlayerTP(part.CFrame) end
							end
						end)
					end
				end
			end
		end)
	end})
end

local QuestsTabs = Window:MakeTab({"Quests/Items", "Swords"})
local FruitAndRaid = Window:MakeTab({"Fruit/Raid", "Cherry"})

if PlayerLevel.Value < MaxLavel then
	local StatsTab = Window:MakeTab({"Stats", "signal"})
	local PointsSlider, Melee, Defense, Sword, Gun, DemonFruit = 1, false, false, false, false, false
	local function AutoStats()
		task.spawn(function()
			local function AddStats(Stats)
				if Player.Data.Points.Value >= 1 then
					local Points = math.clamp(PointsSlider, 1, Player.Data.Points.Value)
					FireRemote("AddPoint", Stats, Points)
				end
			end
			while getgenv().AutoStats do
				task.wait()
				if Melee then AddStats("Melee") end
				if Defense then AddStats("Defense") end
				if Sword then AddStats("Sword") end
				if Gun then AddStats("Gun") end
				if DemonFruit then AddStats("Demon Fruit") end
			end
		end)
	end
	StatsTab:AddToggle({Name = "Auto Stats", Flag = "Stats/AutoStats", Callback = function(Value)
		getgenv().AutoStats = Value; AutoStats()
	end})
	StatsTab:AddSlider({Name = "Select Points", Flag = "Stats/SelectPoints", Min = 1, Max = 100, Increase = 1, Default = 1, Callback = function(Value)
		PointsSlider = Value
	end})
	StatsTab:AddSection({"Select Stats"})
	StatsTab:AddToggle({Name = "Melee", Flag = "Stats/SelectMelee", Callback = function(Value) Melee = Value end})
	StatsTab:AddToggle({Name = "Defense", Flag = "Stats/SelectDefense", Callback = function(Value) Defense = Value end})
	StatsTab:AddToggle({Name = "Sword", Flag = "Stats/SelectSword", Callback = function(Value) Sword = Value end})
	StatsTab:AddToggle({Name = "Gun", Flag = "Stats/SelectGun", Callback = function(Value) Gun = Value end})
	StatsTab:AddToggle({Name = "Demon Fruit", Flag = "Stats/SelectDemonFruit", Callback = function(Value) DemonFruit = Value end})
end

local Teleport = Window:MakeTab({"Teleport", "Locate"})
local Visual = Window:MakeTab({"Visual", "User"})
local Shop = Window:MakeTab({"Shop", "ShoppingCart"})
local Misc = Window:MakeTab({"Misc", "Settings"})

MainFarm:AddDropdown({Name = "Farm Tool", Options = {"Melee", "Sword", "Blox Fruit"}, Default = {"Melee"}, Flag = "Main/FarmTool", Callback = function(Value)
	getgenv().FarmTool = Value
end})

if PlayerLevel.Value >= MaxLavel and Sea3 then
	MainFarm:AddToggle({Name = "Start Multi Farm < BETA >", Callback = function(Value)
		table.foreach(AFKOptions, function(_, Val)
			task.spawn(function() Val:Set(Value) end)
		end)
	end})
end

MainFarm:AddSection({"Farm"})
MainFarm:AddToggle({"Auto Farm Level", false, function(Value)
	getgenv().AutoFarm_Level = Value; AutoFarm_Level()
end, Description = "Level Farm"})
MainFarm:AddToggle({"Auto Farm Nearest", false, function(Value)
	getgenv().AutoFarmNearest = Value; AutoFarmNearest()
end})
if Sea3 then
	table.insert(AFKOptions, MainFarm:AddToggle({"Auto Pirates Sea", false, function(Value)
		getgenv().AutoPiratesSea = Value; AutoPiratesSea()
	end}))
elseif Sea2 then
	MainFarm:AddToggle({"Auto Factory", false, function(Value)
		getgenv().AutoFactory = Value; AutoFactory()
	end})
end

if Sea3 then
	MainFarm:AddSection({"Bone"})
	table.insert(AFKOptions, MainFarm:AddToggle({Name = "Auto Farm Bone", Callback = function(Value)
		getgenv().AutoFarmBone = Value; AutoFarmBone()
	end}))
	table.insert(AFKOptions, MainFarm:AddToggle({Name = "Auto Hallow Scythe", Callback = function(Value)
		getgenv().AutoSoulReaper = Value; AutoSoulReaper()
	end}))
	table.insert(AFKOptions, MainFarm:AddToggle({Name = "Auto Trade Bone", Callback = function(Value)
		getgenv().AutoTradeBone = Value
		while getgenv().AutoTradeBone do
			task.wait()
			FireRemote("Bones", "Buy", 1, 1)
		end
	end}))
elseif Sea2 then
	MainFarm:AddSection({"Ectoplasm"})
	MainFarm:AddToggle({Name = "Auto Farm Ectoplasm", Callback = function(Value)
		getgenv().AutoFarmEctoplasm = Value; AutoFarmEctoplasm()
	end})
end

MainFarm:AddSection({"Chest"})
MainFarm:AddToggle({Name = "Auto Chest < Tween >", Callback = function(Value)
	getgenv().AutoChestTween = Value; AutoChestTween()
end})
MainFarm:AddToggle({Name = "Auto Chest < Bypass >", Callback = function(Value)
	getgenv().AutoChestBypass = Value; AutoChestBypass()
end})

MainFarm:AddSection({"Bosses"})
MainFarm:AddButton({Name = "Update Boss List", Callback = function()
	pcall(function() UpdateBossList() end)
end})
local BossListT = {"Fasher", "Saber", "Magma Admiral", "Diamond", "Awakened Ice Admiral", "King of Desert", "Sweet Officer", "Darkbeard", "Order", "Tide Keeper", "Cursed Captain", "Stone Boss", "Deandre", "Diablo", "Urban", "Longma", "Cake Prince", "Dough King", "rip_indra True Form"}
local BossList = MainFarm:AddDropdown({Name = "Boss List", Callback = function(Value)
	getgenv().BossSelected = Value
end})
function UpdateBossList()
	local NewOptions = {}
	for _, NameBoss in pairs(BossListT) do
		if VerifyNPC(NameBoss) then table.insert(NewOptions, NameBoss) end
	end
	BossList:Set(NewOptions, true)
end
UpdateBossList()
MainFarm:AddToggle({Name = "Auto Farm Boss Selected", Callback = function(Value)
	getgenv().AutoFarmBossSelected = Value; AutoFarmBossSelected()
end})
MainFarm:AddToggle({Name = "Auto Farm All Boss", Callback = function(Value)
	getgenv().KillAllBosses = Value; KillAllBosses()
end})
MainFarm:AddToggle({Name = "Take Quest", Default = true, Callback = function(Value)
	getgenv().TakeQuestBoss = Value
end})
MainFarm:AddButton({Name = "Server HOP", Callback = function() ServerHop() end})

MainFarm:AddSection({"Material"})
local MaterialList = {}
if Sea1 then
	MaterialList = {"Angel Wings", "Leather + Scrap Metal", "Magma Ore", "Fish Tail"}
elseif Sea2 then
	MaterialList = {"Leather + Scrap Metal", "Magma Ore", "Mystic Droplet", "Radiactive Material", "Vampire Fang"}
elseif Sea3 then
	MaterialList = {"Leather + Scrap Metal", "Fish Tail", "Gunpowder", "Mini Tusk", "Conjured Cocoa", "Dragon Scale"}
end
MainFarm:AddDropdown({Name = "Material List", Options = MaterialList, Flag = "Material/Selected", Callback = function(Value)
	getgenv().MaterialSelected = Value
end})
MainFarm:AddToggle({Name = "Auto Farm Material", Callback = function(Value)
	getgenv().AutoFarmMaterial = Value; AutoFarmMaterial()
end})

MainFarm:AddSection({"Mastery"})
MainFarm:AddSlider({Name = "Select Health", Min = 10, Max = 100, Default = 25, Callback = function(Value)
	getgenv().HealthSkill = Value
end})
MainFarm:AddDropdown({Name = "Select Tool", Options = {"Blox Fruit"}, Default = {"Blox Fruit"}, Callback = function(Value)
	getgenv().ToolMastery = Value
end})
MainFarm:AddToggle({Name = "Auto Farm Mastery", Callback = function(Value)
	getgenv().AutoFarmMastery = Value; AutoFarmMastery()
end})

MainFarm:AddSection({"Skill"})
MainFarm:AddToggle({Name = "AimBot Skill Enemie", Flag = "Sea/Aimbot", Default = true, Callback = function(Value)
	getgenv().AimBotSkill = Value
end})
MainFarm:AddToggle({Name = "Skill Z", Flag = "Sea/Z", Default = true, Callback = function(Value)
	getgenv().SkillZ = Value
end})
MainFarm:AddToggle({Name = "Skill X", Flag = "Sea/X", Default = true, Callback = function(Value)
	getgenv().SkillX = Value
end})
MainFarm:AddToggle({Name = "Skill C", Flag = "Sea/C", Default = true, Callback = function(Value)
	getgenv().SkillC = Value
end})
MainFarm:AddToggle({Name = "Skill V", Flag = "Sea/V", Default = true, Callback = function(Value)
	getgenv().SkillV = Value
end})
MainFarm:AddToggle({Name = "Skill F", Flag = "Sea/F", Callback = function(Value)
	getgenv().SkillF = Value
end})

--====================================================--
--  UI: FRUIT / RAID
--====================================================--
FruitAndRaid:AddSection({"Fruits"})
local Fruit_BlackList = {}
FruitAndRaid:AddToggle({Name = "Auto Store Fruits", Flag = "Fruits/AutoStore", Callback = function(Value)
	getgenv().AutoStoreFruits = Value
	task.spawn(function()
		local Remote = ReplicatedStorage:WaitForChild("Remotes", 9e9):WaitForChild("CommF_", 9e9)
		while getgenv().AutoStoreFruits do
			task.wait()
			for _, Fruit in pairs(Player.Backpack:GetChildren()) do
				if not table.find(Fruit_BlackList, Fruit.Name) and Fruit:IsA("Tool") and Fruit:FindFirstChild("Fruit") then
					if Remote:InvokeServer("StoreFruit", Get_Fruit(Fruit.Name), Fruit) ~= true then
						table.insert(Fruit_BlackList, Fruit.Name)
					end
				end
			end
			if Player.Character then
				for _, Fruit in pairs(Player.Character:GetChildren()) do
					if not table.find(Fruit_BlackList, Fruit.Name) and Fruit:IsA("Tool") and Fruit:FindFirstChild("Fruit") then
						if Remote:InvokeServer("StoreFruit", Get_Fruit(Fruit.Name), Fruit) ~= true then
							table.insert(Fruit_BlackList, Fruit.Name)
						end
					end
				end
			end
		end
	end)
end})
table.insert(AFKOptions, FruitAndRaid:AddToggle({Name = "Teleport to Fruits", Flag = "Fruits/Teleport", Callback = function(Value)
	getgenv().TeleportToFruit = Value
	task.spawn(function()
		while getgenv().TeleportToFruit do
			task.wait()
			if Configure("Fruit") then
				getgenv().TeleportingToFruit = false
			else
				local Fruit = FruitFind()
				if Fruit then
					PlayerTP(Fruit.CFrame)
					getgenv().TeleportingToFruit = true
				else
					getgenv().TeleportingToFruit = false
				end
			end
		end
	end)
end}))
FruitAndRaid:AddToggle({Name = "Auto Random Fruit", Flag = "Fruits/AutoRandom", Callback = function(Value)
	getgenv().AutoRandomFruit = Value
	task.spawn(function()
		while getgenv().AutoRandomFruit do
			task.wait(1)
			FireRemote("Cousin", "Buy")
		end
	end)
end})

FruitAndRaid:AddSection({"Raid"})
if Sea1 then
	FruitAndRaid:AddParagraph({"Only on Sea 2 and 3"})
elseif Sea2 or Sea3 then
	local Raids_Chip = {}
	local Raids = require(ReplicatedStorage.Raids)
	table.foreach(Raids.advancedRaids, function(a, b) table.insert(Raids_Chip, b) end)
	table.foreach(Raids.raids, function(a, b) table.insert(Raids_Chip, b) end)
	FruitAndRaid:AddDropdown({Name = "Select Raid", Options = Raids_Chip, Flag = "Raid/SelectedChip", Callback = function(Value)
		getgenv().SelectRaidChip = Value
	end})
	FruitAndRaid:AddToggle({Name = "Auto Farm Raid", Callback = function(Value)
		getgenv().AutoFarmRaid = Value
		task.spawn(function()
			local Islands = Workspace:WaitForChild("_WorldOrigin", 9e9):WaitForChild("Locations", 9e9)
			local function GetIsland(Island)
				local plrChar = Player and Player.Character
				local plrPP = plrChar and plrChar.PrimaryPart
				for _, island in pairs(Islands:GetChildren()) do
					if island and island.Name == Island and plrPP and (island.Position - plrPP.Position).Magnitude < 3000 then
						return island
					end
				end
			end
			task.spawn(function()
				while getgenv().AutoFarmRaid do
					task.wait(0.5)
					if not Configure("Raid") then
						FireRemote("Awakener", "Check"); FireRemote("Awakener", "Awaken")
					end
				end
			end)
			task.spawn(function()
				while getgenv().AutoFarmRaid do
					task.wait(0.5)
					if getgenv().SelectRaidChip == "Rumble" then
						FireRemote("ThunderGodTalk", true)
						FireRemote("ThunderGodTalk")
					end
				end
			end)
			task.spawn(function()
				while getgenv().AutoFarmRaid do
					task.wait()
					if Configure("Raid") then
						getgenv().FarmingRaid = false
					else
						if Player.PlayerGui.Main.Timer.Visible then EquipTool() end
						local Island1 = GetIsland("Island 1")
						local Island2 = GetIsland("Island 2")
						local Island3 = GetIsland("Island 3")
						local Island4 = GetIsland("Island 4")
						local Island5 = GetIsland("Island 5")
						if Island5 then
							getgenv().FarmingRaid = true
							PlayerTP(Island5.CFrame + Vector3.new(0, 70, 0))
						elseif Island4 then
							getgenv().FarmingRaid = true
							PlayerTP(Island4.CFrame + Vector3.new(0, 70, 0))
						elseif Island3 then
							getgenv().FarmingRaid = true
							PlayerTP(Island3.CFrame + Vector3.new(0, 70, 0))
						elseif Island2 then
							getgenv().FarmingRaid = true
							PlayerTP(Island2.CFrame + Vector3.new(0, 70, 0))
						elseif Island1 then
							getgenv().FarmingRaid = true
							PlayerTP(Island1.CFrame + Vector3.new(0, 70, 0))
						else
							getgenv().FarmingRaid = false
						end
					end
				end
			end)
			while getgenv().AutoFarmRaid do
				task.wait()
				if not Configure("Raid") then
					if not Player.PlayerGui.Main.Timer.Visible and VerifyTool("Special Microchip") then
						if not GetIsland("Island 1") and not GetIsland("Island 2") and not GetIsland("Island 3") and not GetIsland("Island 4") and not GetIsland("Island 5") then
							pcall(function()
								if Sea2 then
									fireclickdetector(Workspace.Map.CircleIsland.RaidSummon2.Button.Main.ClickDetector)
									repeat task.wait() until GetIsland("Island 1"); task.wait(1)
								elseif Sea3 then
									fireclickdetector(Workspace.Map["Boat Castle"].RaidSummon2.Button.Main.ClickDetector)
									repeat task.wait() until GetIsland("Island 1"); task.wait(1)
								end
							end)
						end
					end
				end
			end
		end)
		getgenv().AutoKillAura = Value
		AutoKillAura()
	end})
	FruitAndRaid:AddToggle({"Auto Buy Chip", false, function(Value)
		getgenv().AutoBuyChip = Value
		task.spawn(function()
			while getgenv().AutoBuyChip do
				task.wait()
				if not VerifyTool("Special Microchip") then
					FireRemote("RaidsNpc", "Select", getgenv().SelectRaidChip); task.wait(1)
				end
			end
		end)
	end})
end

--====================================================--
--  UI: QUESTS (Sea 1 / 2 / 3)
--====================================================--
if Sea1 then
	QuestsTabs:AddSection({"Second Sea"})
	QuestsTabs:AddToggle({Name = "Auto Second Sea", Callback = function(Value)
		getgenv().AutoSecondSea = Value; AutoSecondSea()
	end})
	QuestsTabs:AddSection({"Saber"})
	QuestsTabs:AddToggle({Name = "Auto Unlock Saber < Level +200 >", Callback = function(Value)
		getgenv().AutoUnlockSaber = Value; AutoUnlockSaber()
	end})
	QuestsTabs:AddSection({"God Boss"})
	QuestsTabs:AddToggle({Name = "Auto Pole V1", Callback = function(Value)
		getgenv().AutoEnelBossPole = Value; AutoEnelBossPole()
	end})
	QuestsTabs:AddSection({"The Saw"})
	QuestsTabs:AddToggle({Name = "Auto Saw Sword", Callback = function(Value)
		getgenv().AutoSawBoss = Value; AutoSawBoss()
	end})
elseif Sea2 then
	QuestsTabs:AddSection({"Third Sea"})
	QuestsTabs:AddToggle({Name = "Auto Third Sea", Callback = function(Value)
		getgenv().AutoThirdSea = Value; AutoThirdSea()
	end})
	QuestsTabs:AddToggle({Name = "Auto Kill Don Swan", Callback = function(Value)
		getgenv().AutoKillDonSwan = Value; AutoKillDonSwan()
	end})
	QuestsTabs:AddToggle({Name = "Auto Don Swan Hop", Callback = function(Value)
		getgenv().AutoDonSwanHop = Value
	end})
	QuestsTabs:AddSection({"Bartilo Quest"})
	QuestsTabs:AddToggle({Name = "Auto Bartilo Quest", Callback = function(Value)
		getgenv().AutoBartiloQuest = Value; AutoBartiloQuest()
	end})
	QuestsTabs:AddSection({"Rengoku"})
	QuestsTabs:AddToggle({Name = "Auto Rengoku", Callback = function(Value)
		getgenv().AutoRengoku = Value; AutoRengoku()
	end})
	QuestsTabs:AddToggle({Name = "Auto Rengoku Hop", Callback = function(Value)
		getgenv().AutoRengokuHop = Value
	end})
	QuestsTabs:AddSection({"Legendary Sword"})
	QuestsTabs:AddToggle({"Auto Buy Legendary Sword", false, function(Value)
		getgenv().AutoLegendarySword = Value
		task.spawn(function()
			while getgenv().AutoLegendarySword do
				task.wait(0.5)
				FireRemote("LegendarySwordDealer", "1")
				FireRemote("LegendarySwordDealer", "2")
				FireRemote("LegendarySwordDealer", "3")
			end
		end)
	end, "Buy/LegendarySword"})
	QuestsTabs:AddToggle({Name = "Auto Buy True Triple Katana", Flag = "Buy/TTK", Callback = function(Value)
		getgenv().AutoTTK = Value
		task.spawn(function()
			while getgenv().AutoTTK do
				task.wait()
				FireRemote("MysteriousMan", "1")
				FireRemote("MysteriousMan", "2")
			end
		end)
	end})
	QuestsTabs:AddSection({"Race"})
	QuestsTabs:AddToggle({Name = "Auto Evo Race V2", Callback = function(Value)
		getgenv().AutoRaceV2 = Value; AutoRaceV2()
	end})
	QuestsTabs:AddSection({"Cursed Captain"})
	QuestsTabs:AddToggle({Name = "Auto Cursed Captain", Callback = function(Value)
		getgenv().AutoCursedCaptain = Value; AutoCursedCaptain()
	end})
	QuestsTabs:AddSection({"Dark Beard"})
	QuestsTabs:AddToggle({Name = "Auto Dark Beard", Callback = function(Value)
		getgenv().AutoDarkbeard = Value; AutoDarkbeard()
	end})
	QuestsTabs:AddSection({"Law"})
	QuestsTabs:AddToggle({Name = "Auto Buy Law Chip", Callback = function(Value)
		getgenv().AutoBuyLawChip = Value
		task.spawn(function()
			while getgenv().AutoBuyLawChip do
				task.wait()
				if not VerifyNPC("Order") and not VerifyTool("Microchip") then
					FireRemote("BlackbeardReward", "Microchip", "2")
				end
			end
		end)
	end})
	QuestsTabs:AddToggle({Name = "Auto Start Law Raid", Callback = function(Value)
		getgenv().AutoStartLawRaid = Value
		task.spawn(function()
			while getgenv().AutoStartLawRaid do
				task.wait()
				if not VerifyNPC("Order") and VerifyTool("Microchip") then
					pcall(function()
						fireclickdetector(Workspace.Map.CircleIsland.RaidSummon.Button.Main.ClickDetector)
					end)
				end
			end
		end)
	end})
	QuestsTabs:AddToggle({Name = "Auto Kill Law Boss", Callback = function(Value)
		getgenv().AutoKillLawBoss = Value; AutoKillLawBoss()
	end})
elseif Sea3 then
	QuestsTabs:AddSection({"Elite Hunter"})
	local LabelElite = QuestsTabs:AddParagraph({"Elite Stats : not Spawn"})
	local LabelElit3 = QuestsTabs:AddParagraph({"Elite Hunter progress : 0"})
	task.spawn(function()
		while task.wait() do
			if VerifyNPC("Urban") or VerifyNPC("Deandre") or VerifyNPC("Diablo") then
				LabelElite:SetTitle("Elite Stats : Spawned")
			else
				LabelElite:SetTitle("Elite Stats : not Spawn")
			end
		end
	end)
	if not IsOwner then
		task.spawn(function()
			while task.wait(1) do
				LabelElit3:SetTitle("Elite Hunter progress : " .. FireRemote("EliteHunter", "Progress"))
			end
		end)
	end
	table.insert(AFKOptions, QuestsTabs:AddToggle({Name = "Auto Elite Hunter", Callback = function(Value)
		getgenv().AutoEliteHunter = Value; AutoEliteHunter()
	end}))
	table.insert(AFKOptions, QuestsTabs:AddToggle({Name = "Auto Collect Yama < Need 30 >", Flag = "Collect/Yama", Callback = function(Value)
		getgenv().AutoCollectYama = Value
		task.spawn(function()
			while getgenv().AutoCollectYama do
				task.wait()
				pcall(function()
					if FireRemote("EliteHunter", "Progress") >= 30 then
						fireclickdetector(Workspace.Map.Waterfall.SealedKatana.Handle.ClickDetector)
					end
				end)
			end
		end)
	end}))
	QuestsTabs:AddToggle({Name = "Auto Elite Hunter Hop", Callback = function(Value)
		getgenv().AutoEliteHunterHop = Value
	end})
	QuestsTabs:AddSection({"Tushita"})
	local LabelRipIndra = QuestsTabs:AddParagraph({"Rip Indra Stats : not Spawn"})
	task.spawn(function()
		while task.wait(0.5) do
			if VerifyNPC("rip_indra True Form") then
				LabelRipIndra:SetTitle("Rip Indra Stats : Spawned")
			else
				LabelRipIndra:SetTitle("Rip Indra Stats : not Spawn")
			end
		end
	end)
	QuestsTabs:AddToggle({Name = "Auto Tushita", Callback = function(Value)
		getgenv().AutoTushita = Value
		task.spawn(function()
			local Map2 = Workspace:WaitForChild("Map", 9e9)
			local Turtle = Map2:WaitForChild("Turtle", 9e9)
			local QuestTorches = Turtle:WaitForChild("QuestTorches", 9e9)
			local Active1, Active2, Active3, Active4, Active5 = false, false, false, false, false
			while getgenv().AutoTushita do
				task.wait()
				if not Turtle:FindFirstChild("TushitaGate") then
					local Enemie = Enemies:FindFirstChild("Longma")
					if Enemie and Enemie:FindFirstChild("HumanoidRootPart") then
						PlayerTP(Enemie.HumanoidRootPart.CFrame + getgenv().FarmPos)
						pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
					else
						PlayerTP(CFrame.new(-10218, 333, -9444))
					end
				elseif VerifyNPC("rip_indra True Form") then
					if not VerifyTool("Holy Torch") then
						PlayerTP(CFrame.new(5152, 142, 912))
					else
						local Torch1 = QuestTorches:FindFirstChild("Torch1")
						local Torch2 = QuestTorches:FindFirstChild("Torch2")
						local Torch3 = QuestTorches:FindFirstChild("Torch3")
						local Torch4 = QuestTorches:FindFirstChild("Torch4")
						local Torch5 = QuestTorches:FindFirstChild("Torch5")
						local args1 = Torch1 and Torch1:FindFirstChild("Particles") and Torch1.Particles:FindFirstChild("PointLight") and not Torch1.Particles.PointLight.Enabled
						local args2 = Torch2 and Torch2:FindFirstChild("Particles") and Torch2.Particles:FindFirstChild("PointLight") and not Torch2.Particles.PointLight.Enabled
						local args3 = Torch3 and Torch3:FindFirstChild("Particles") and Torch3.Particles:FindFirstChild("PointLight") and not Torch3.Particles.PointLight.Enabled
						local args4 = Torch4 and Torch4:FindFirstChild("Particles") and Torch4.Particles:FindFirstChild("PointLight") and not Torch4.Particles.PointLight.Enabled
						local args5 = Torch5 and Torch5:FindFirstChild("Particles") and Torch5.Particles:FindFirstChild("PointLight") and not Torch5.Particles.PointLight.Enabled
						if not Active1 and args1 then
							PlayerTP(Torch1.CFrame)
						elseif not Active2 and args2 then
							PlayerTP(Torch2.CFrame); Active1 = true
						elseif not Active3 and args3 then
							PlayerTP(Torch3.CFrame); Active2 = true
						elseif not Active4 and args4 then
							PlayerTP(Torch4.CFrame); Active3 = true
						elseif not Active5 and args5 then
							PlayerTP(Torch5.CFrame); Active4 = true
						else
							Active5 = true
						end
					end
				else
					if VerifyTool("God's Chalice") then
						EquipToolName("God's Chalice")
						PlayerTP(CFrame.new(-5561, 314, -2663))
					else
						local NPC = "EliteBossVerify"
						QuestVisible()
						if VerifyQuest("Diablo") then NPC = "Diablo"
						elseif VerifyQuest("Deandre") then NPC = "Deandre"
						elseif VerifyQuest("Urban") then NPC = "Urban"
						else task.spawn(function() FireRemote("EliteHunter") end) end
						local EliteBoss = GetEnemies({NPC})
						if EliteBoss and EliteBoss:FindFirstChild("HumanoidRootPart") then
							PlayerTP(EliteBoss.HumanoidRootPart.CFrame + getgenv().FarmPos)
							pcall(function() PlayerClick() ActiveHaki() EquipTool() end)
						elseif not VerifyNPC("Deandre") and not VerifyNPC("Diablo") and not VerifyNPC("Urban") then
							if getgenv().AutoTushitaHop then ServerHop() end
						end
					end
				end
			end
		end)
	end})
	QuestsTabs:AddToggle({Name = "Auto Tushita Hop", Callback = function(Value)
		getgenv().AutoTushitaHop = Value
	end})
	QuestsTabs:AddSection({"Cake Prince + Dough King"})
	local CakeLabel = QuestsTabs:AddParagraph({"Stats : 0"})
	if not IsOwner then
		task.spawn(function()
			while task.wait(1) do
				if VerifyNPC("Dough King") then
					CakeLabel:SetTitle("Stats : Spawned | Dough King")
				elseif VerifyNPC("Cake Prince") then
					CakeLabel:SetTitle("Stats : Spawned | Cake Prince")
				else
					local EnemiesCake = FireRemote("CakePrinceSpawner", true)
					CakeLabel:SetTitle("Stats : " .. string.gsub(tostring(EnemiesCake), "%D", ""))
				end
			end
		end)
	end
	local CakePrinceToggle = QuestsTabs:AddToggle({"Auto Cake Prince", false, function(Value)
		getgenv().AutoCakePrince = Value; AutoCakePrince()
	end})
	local DoughKingToggle = QuestsTabs:AddToggle({"Auto Dough King", false, function(Value)
		getgenv().AutoDoughKing = Value; AutoDoughKing()
	end})
	CakePrinceToggle:Callback(function() DoughKingToggle:Set(false) end)
	DoughKingToggle:Callback(function() CakePrinceToggle:Set(false) end)
	QuestsTabs:AddSection({"Rip Indra"})
	local ActiveButtonToggle = QuestsTabs:AddToggle({"Auto Active Button Haki Color", false, function(Value)
		getgenv().RipIndraLegendaryHaki = Value
		task.spawn(function()
			while getgenv().RipIndraLegendaryHaki do
				task.wait()
				local plrChar = Player and Player.Character and Player.Character.PrimaryPart
				if plrChar and (plrChar.Position - Vector3.new(-5415, 314, -2212)).Magnitude < 5 then
					FireRemote("activateColor", "Pure Red")
				elseif plrChar and (plrChar.Position - Vector3.new(-4972, 336, -3720)).Magnitude < 5 then
					FireRemote("activateColor", "Snow White")
				elseif plrChar and (plrChar.Position - Vector3.new(-5420, 1089, -2667)).Magnitude < 5 then
					FireRemote("activateColor", "Winter Sky")
				end
			end
		end)
		task.spawn(function()
			while getgenv().RipIndraLegendaryHaki do
				task.wait()
				if not getgenv().AutoFarm_Level and not getgenv().AutoFarmBone and not getgenv().AutoCakePrince then
					if GetButton() then
						PlayerTP(GetButton().CFrame)
					elseif not GetButton() and not getgenv().AutoRipIndra then
						PlayerTP(CFrame.new(-5119, 315, -2964))
					end
				end
			end
		end)
	end})
	local RipIndraToggle = QuestsTabs:AddToggle({"Auto Rip Indra", false, function(Value)
		getgenv().AutoRipIndra = Value; AutoRipIndra()
	end})
	RipIndraToggle:Callback(function() ActiveButtonToggle:Set(false) end)
	ActiveButtonToggle:Callback(function() RipIndraToggle:Set(false) end)
	QuestsTabs:AddSection({"Musketeer Hat"})
	QuestsTabs:AddToggle({Name = "Auto Musketeer Hat", Callback = function(Value)
		getgenv().AutoMusketeerHat = Value; AutoMusketeerHat()
	end})
	QuestsTabs:AddButton({Name = "Server HOP", Callback = function() ServerHop() end})
end

if Sea2 or Sea3 then
	QuestsTabs:AddSection({"Fighting Style"})
	QuestsTabs:AddToggle({Name = "Auto Death Step", Callback = function(Value)
		getgenv().AutoDeathStep = Value
		task.spawn(function()
			local MasteryBlackLeg = 0
			local KeyFind = false
			local function GetProxyNPC()
				local Distance = math.huge
				local NPC = nil
				local plrChar = Player and Player.Character and Player.Character.PrimaryPart
				for _, npc in pairs(Enemies:GetChildren()) do
					if npc.Name == "Reborn Skeleton" or npc.Name == "Living Zombie" or npc.Name == "Demonic Soul" or npc.Name == "Posessed Mummy" or npc.Name == "Water Fighter" then
						if plrChar and npc and npc:FindFirstChild("HumanoidRootPart") and (plrChar.Position - npc.HumanoidRootPart.Position).Magnitude <= Distance then
							Distance = (plrChar.Position - npc.HumanoidRootPart.Position).Magnitude
							NPC = npc
						end
					end
				end
				return NPC
			end
			while getgenv().AutoDeathStep do
				task.wait()
				if VerifyTool("Black Leg") then MasteryBlackLeg = GetToolLevel("Black Leg") end
				if MasteryBlackLeg >= 400 and Sea3 then FireRemote("TravelDressrosa") end
				if KeyFind then FireRemote("BuyDeathStep") end
				if VerifyTool("Death Step") then
					EquipToolName("Death Step")
				elseif not VerifyTool("Black Leg") and MasteryBlackLeg < 400 then
					FireRemote("BuyBlackLeg")
				elseif VerifyTool("Black Leg") and MasteryBlackLeg < 400 then
					EquipToolName("Black Leg")
					local Enemie = GetProxyNPC()
					if Enemie and Enemie:FindFirstChild("HumanoidRootPart") then
						PlayerTP(Enemie.HumanoidRootPart.CFrame + getgenv().FarmPos)
						pcall(function() PlayerClick() ActiveHaki() BringNPC(Enemie) end)
					else
						if Sea3 then PlayerTP(CFrame.new(-9513, 164, 5786))
						else PlayerTP(CFrame.new(-3350, 282, -10527)) end
					end
				end
			end
		end)
	end})
	QuestsTabs:AddToggle({Name = "Auto Electric Claw <BETA>", Callback = function(Value)
		getgenv().AutoElectricClaw = Value
		task.spawn(function()
			local MasteryElectro = 0
			local MasteryElectricClaw = 0
			local function GetProxyNPC()
				local Distance = math.huge
				local NPC = nil
				local plrChar = Player and Player.Character and Player.Character.PrimaryPart
				for _, npc in pairs(Enemies:GetChildren()) do
					if npc.Name == "Reborn Skeleton" or npc.Name == "Living Zombie" or npc.Name == "Demonic Soul" or npc.Name == "Posessed Mummy" or npc.Name == "Water Fighter" then
						if plrChar and npc and npc:FindFirstChild("HumanoidRootPart") and (plrChar.Position - npc.HumanoidRootPart.Position).Magnitude <= Distance then
							Distance = (plrChar.Position - npc.HumanoidRootPart.Position).Magnitude
							NPC = npc
						end
					end
				end
				return NPC
			end
			while getgenv().AutoElectricClaw do
				task.wait()
				if VerifyTool("Electro") then MasteryElectro = GetToolLevel("Electro")
				elseif VerifyTool("Electric Claw") then MasteryElectricClaw = GetToolLevel("Electric Claw") end
				if MasteryElectro < 400 then
					if not VerifyTool("Electro") then FireRemote("BuyElectro")
					else EquipToolName("Electro") end
				elseif MasteryElectricClaw < 600 then
					if not VerifyTool("Electric Claw") then FireRemote("BuyElectricClaw")
					else EquipToolName("Electric Claw") end
				end
				local Enemie = GetProxyNPC()
				if Enemie and Enemie:FindFirstChild("HumanoidRootPart") then
					PlayerTP(Enemie.HumanoidRootPart.CFrame + getgenv().FarmPos)
					pcall(function() PlayerClick() ActiveHaki() BringNPC(Enemie) end)
				else
					if Sea3 then PlayerTP(CFrame.new(-9513, 164, 5786))
					else PlayerTP(CFrame.new(-3350, 282, -10527)) end
				end
			end
		end)
	end})
	QuestsTabs:AddToggle({Name = "Auto Sharkman Karate", Callback = function(Value)
		getgenv().AutoSharkmanKarate = Value
		task.spawn(function()
			local MasteryFishmanKarate = 0
			local MasterySharkmanKarate = 0
			local SharkmanStats = 0
			task.spawn(function()
				while getgenv().AutoSharkmanKarate do
					task.wait()
					SharkmanStats = FireRemote("BuySharkmanKarate", true)
				end
			end)
			while getgenv().AutoSharkmanKarate do
				task.wait()
				if VerifyTool("Fishman Karate") then MasteryFishmanKarate = GetToolLevel("Fishman Karate")
				elseif VerifyTool("Sharkman Karate") then MasterySharkmanKarate = GetToolLevel("Sharkman Karate") end
				if SharkmanStats == 1 then
					FireRemote("BuySharkmanKarate")
				elseif VerifyTool("Sharkman Karate") then
					EquipToolName("Sharkman Karate")
					local Enemie = Enemies:FindFirstChild("Water Fighter")
					if Enemie and Enemie:FindFirstChild("HumanoidRootPart") then
						PlayerTP(Enemie.HumanoidRootPart.CFrame + getgenv().FarmPos)
						pcall(function() PlayerClick() ActiveHaki() BringNPC(Enemie, true) end)
					else
						TweenNPCSpawn({CFrame.new(-3339, 290, -10412), CFrame.new(-3518, 290, -10419), CFrame.new(-3536, 290, -10607), CFrame.new(-3345, 280, -10667)}, "Water Fighter")
					end
				elseif VerifyTool("Water Key") and MasteryFishmanKarate >= 400 then
					FireRemote("BuySharkmanKarate", true)
				elseif not VerifyTool("Water Key") and MasteryFishmanKarate >= 400 then
					local Enemie = Enemies:FindFirstChild("Water Fighter")
					if Enemie and Enemie:FindFirstChild("HumanoidRootPart") then
						PlayerTP(Enemie.HumanoidRootPart.CFrame + getgenv().FarmPos)
						pcall(function() PlayerClick() ActiveHaki() EquipTool() BringNPC(Enemie, true) end)
					else
						TweenNPCSpawn({CFrame.new(-3339, 290, -10412), CFrame.new(-3518, 290, -10419), CFrame.new(-3536, 290, -10607), CFrame.new(-3345, 280, -10667)}, "Water Fighter")
					end
				elseif not VerifyTool("Fishman Karate") and MasteryFishmanKarate < 400 then
					FireRemote("BuyFishmanKarate")
				elseif VerifyTool("Fishman Karate") and MasteryFishmanKarate < 400 then
					EquipToolName("Fishman Karate")
					local Enemie = Enemies:FindFirstChild("Water Fighter")
					if Enemie and Enemie:FindFirstChild("HumanoidRootPart") then
						PlayerTP(Enemie.HumanoidRootPart.CFrame + getgenv().FarmPos)
						pcall(function() PlayerClick() ActiveHaki() BringNPC(Enemie, true) end)
					else
						TweenNPCSpawn({CFrame.new(-3339, 290, -10412), CFrame.new(-3518, 290, -10419), CFrame.new(-3536, 290, -10607), CFrame.new(-3345, 280, -10667)}, "Water Fighter")
					end
				end
			end
		end)
	end})
end

QuestsTabs:AddSection({"Haki Color"})
table.insert(AFKOptions, QuestsTabs:AddToggle({
	Name = "Auto Buy Haki Color",
	Flag = "Buy/HakiColor",
	Callback = function(Value)
		getgenv().AutoBuyHakiColor = Value
		task.spawn(function()
			while getgenv().AutoBuyHakiColor do
				task.wait(0.5)
				pcall(function()
					FireRemote("ColorsDealer", "1")
					FireRemote("ColorsDealer", "2")
				end)
			end
		end)
	end
}))
if Sea3 then
	QuestsTabs:AddToggle({Name = "Auto Rainbow Haki", Callback = function(Value)
		getgenv().AutoRainbowHaki = Value; AutoRainbowHaki()
	end})
	QuestsTabs:AddToggle({Name = "Auto Rainbow Haki HOP", Callback = function(Value)
		getgenv().RainbowHakiHop = Value
	end})
end

--====================================================--
--  UI: TELEPORT
--====================================================--
Teleport:AddSection({"Teleport to Sea"})
Teleport:AddButton({Name = "Teleport to Sea 1", Callback = function() FireRemote("TravelMain") end})
Teleport:AddButton({Name = "Teleport to Sea 2", Callback = function() FireRemote("TravelDressrosa") end})
Teleport:AddButton({Name = "Teleport to Sea 3", Callback = function() FireRemote("TravelZou") end})

Teleport:AddSection({"Islands"})
local IslandsList = {}
if Sea1 then
	IslandsList = {"WindMill", "Marine", "Middle Town", "Jungle", "Pirate Village", "Desert", "Snow Island", "MarineFord", "Colosseum", "Sky Island 1", "Sky Island 2", "Sky Island 3", "Prison", "Magma Village", "Under Water Island", "Fountain City"}
elseif Sea2 then
	IslandsList = {"The Cafe", "Frist Spot", "Dark Area", "Flamingo Mansion", "Flamingo Room", "Green Zone", "Zombie Island", "Two Snow Mountain", "Punk Hazard", "Cursed Ship", "Ice Castle", "Forgotten Island", "Ussop Island"}
elseif Sea3 then
	IslandsList = {"Mansion", "Port Town", "Great Tree", "Castle On The Sea", "Hydra Island", "Floating Turtle", "Haunted Castle", "Ice Cream Island", "Peanut Island", "Cake Island", "Candy Cane Island", "Tiki Outpost"}
end
Teleport:AddDropdown({Name = "Select Island", Options = IslandsList, Default = "", Callback = function(Value)
	getgenv().TeleportIslandSelect = Value
end})
local TPToggle = Teleport:AddToggle({Name = "Teleport To Island", Callback = function(Value)
	getgenv().TeleportToIsland = Value
	task.spawn(function()
		while getgenv().TeleportToIsland do
			task.wait()
			local Island = getgenv().TeleportIslandSelect
			if Sea1 then
				if Island == "Middle Town" then PlayerTP(CFrame.new(-688, 15, 1585))
				elseif Island == "MarineFord" then PlayerTP(CFrame.new(-4810, 21, 4359))
				elseif Island == "Marine" then PlayerTP(CFrame.new(-2728, 25, 2056))
				elseif Island == "WindMill" then PlayerTP(CFrame.new(889, 17, 1434))
				elseif Island == "Desert" then PlayerTP(CFrame.new(0, 0, 0))
				elseif Island == "Snow Island" then PlayerTP(CFrame.new(1298, 87, -1344))
				elseif Island == "Pirate Village" then PlayerTP(CFrame.new(-1173, 45, 3837))
				elseif Island == "Jungle" then PlayerTP(CFrame.new(-1614, 37, 146))
				elseif Island == "Prison" then PlayerTP(CFrame.new(4870, 6, 736))
				elseif Island == "Under Water Island" then PlayerTP(CFrame.new(61164, 5, 1820))
				elseif Island == "Colosseum" then PlayerTP(CFrame.new(-1535, 7, -3014))
				elseif Island == "Magma Village" then PlayerTP(CFrame.new(-5290, 9, 8349))
				elseif Island == "Sky Island 1" then PlayerTP(CFrame.new(-4814, 718, -2551))
				elseif Island == "Sky Island 2" then PlayerTP(CFrame.new(-4652, 873, -1754))
				elseif Island == "Sky Island 3" then PlayerTP(CFrame.new(-7895, 5547, -380))
				elseif Island == "Fountain City" then PlayerTP(CFrame.new(0, 0, 0)) end
			elseif Sea2 then
				if Island == "The Cafe" then PlayerTP(CFrame.new(-382, 73, 290))
				elseif Island == "Frist Spot" then PlayerTP(CFrame.new(-11, 29, 2771))
				elseif Island == "Dark Area" then PlayerTP(CFrame.new(3494, 13, -3259))
				elseif Island == "Flamingo Mansion" then PlayerTP(CFrame.new(-317, 331, 597))
				elseif Island == "Flamingo Room" then PlayerTP(CFrame.new(2285, 15, 905))
				elseif Island == "Green Zone" then PlayerTP(CFrame.new(-2258, 73, -2696))
				elseif Island == "Zombie Island" then PlayerTP(CFrame.new(-5552, 194, -776))
				elseif Island == "Two Snow Mountain" then PlayerTP(CFrame.new(752, 408, -5277))
				elseif Island == "Punk Hazard" then PlayerTP(CFrame.new(-5897, 18, -5096))
				elseif Island == "Cursed Ship" then PlayerTP(CFrame.new(919, 125, 32869))
				elseif Island == "Ice Castle" then PlayerTP(CFrame.new(5505, 40, -6178))
				elseif Island == "Forgotten Island" then PlayerTP(CFrame.new(-3050, 240, -10178))
				elseif Island == "Ussop Island" then PlayerTP(CFrame.new(4816, 8, 2863)) end
			elseif Sea3 then
				if Island == "Mansion" then PlayerTP(CFrame.new(-12471, 374, -7551))
				elseif Island == "Port Town" then PlayerTP(CFrame.new(-334, 7, 5300))
				elseif Island == "Castle On The Sea" then PlayerTP(CFrame.new(-5073, 315, -3153))
				elseif Island == "Hydra Island" then PlayerTP(CFrame.new(5756, 610, -282))
				elseif Island == "Great Tree" then PlayerTP(CFrame.new(2681, 1682, -7190))
				elseif Island == "Floating Turtle" then PlayerTP(CFrame.new(-12528, 332, -8658))
				elseif Island == "Haunted Castle" then PlayerTP(CFrame.new(-9517, 142, 5528))
				elseif Island == "Ice Cream Island" then PlayerTP(CFrame.new(-902, 79, -10988))
				elseif Island == "Peanut Island" then PlayerTP(CFrame.new(-2062, 50, -10232))
				elseif Island == "Cake Island" then PlayerTP(CFrame.new(-1897, 14, -11576))
				elseif Island == "Candy Cane Island" then PlayerTP(CFrame.new(-1038, 10, -14076))
				elseif Island == "Tiki Outpost" then PlayerTP(CFrame.new(-16224, 9, 439)) end
			end
		end
	end)
end})
TPToggle:Callback(function(Value)
	if Value then
		local Mag = math.huge
		repeat
			task.wait()
			local plrPP = Player.Character and Player.Character.PrimaryPart
			if plrPP then Mag = (plrPP.Position - TeleportPos).Magnitude end
		until not getgenv().TeleportToIsland or Mag < 15
		TPToggle:Set(false)
	end
end)
if Sea3 then
	Teleport:AddSection({"Race V4"})
	Teleport:AddButton({"Teleport To Temple of Time", function()
		for i = 1, 5 do
			task.wait()
			Player.Character:SetPrimaryPartCFrame(CFrame.new(28286, 14897, 103))
		end
	end})
end

--====================================================--
--  UI: MISC
--====================================================--
Misc:AddSection({"Join Server"})
local ServerId = ""
Misc:AddTextBox({Name = "Input Job Id", Default = "", PlaceholderText = "Job ID", Callback = function(Value)
	ServerId = Value
end})
Misc:AddButton({"Join Server", function()
	loadstring(game:HttpGet("https://raw.githubusercontent.com/REDzHUB/Webhook/main/BloxFruits.lua"))():Teleport(ServerId)
end})
Misc:AddSection({"Configs"})
Misc:AddSlider({"Farm Distance", 5, 30, 1, 20, function(Value)
	getgenv().FarmPos = Vector3.new(0, Value or 15, Value or 10)
	getgenv().FarmDistance = Value
end, "Misc/FarmDistance"})
Misc:AddSlider({"Tween Speed", 50, 300, 5, 170, function(Value)
	getgenv().TweenSpeed = Value
end, "Misc/TweenSpeed"})
Misc:AddSlider({"Bring Mobs Distance", 50, 500, 10, 250, function(Value)
	getgenv().BringMobsDistance = Value or 250
end, "Misc/BringMobsDistance"})
Misc:AddSlider({"Auto Click Delay", 0.15, 1, 0.01, 0.2, function(Value)
	getgenv().AutoClickDelay = Value
end, "Misc/AutoClickDelay"})
Misc:AddToggle({"Fast Attack", true, function(Value)
	getgenv().FastAttack = Value
end, "Misc/FastAttack"})
Misc:AddToggle({"Increase Attack Distance", true, function(Value)
	getgenv().AttackDistance = Value
	task.spawn(AttackDistance)
end, "Misc/IncreaseAttackDistance"})
Misc:AddToggle({"Auto Click", true, function(Value)
	getgenv().AutoClick = Value
end, "Misc/AutoClick"})
Misc:AddToggle({"Bring Mobs", true, function(Value)
	getgenv().BringMobs = Value
end, "Misc/BringMobs"})
Misc:AddToggle({"Auto Haki", true, function(Value)
	getgenv().AutoHaki = Value
end, "Misc/AutoHaki"})

Misc:AddSection({"Codes"})
Misc:AddButton({Name = "Redeem all Codes", Callback = function()
	local Codes = {"REWARDFUN", "Chandler", "NEWTROLL", "KITT_RESET", "Sub2CaptainMaui", "DEVSCOOKING", "kittgaming", "Sub2Fer999", "Enyu_is_Pro", "Magicbus", "JCWK", "Starcodeheo", "Bluxxy", "fudd10_v2", "SUB2GAMERROBOT_EXP1", "Sub2NoobMaster123", "Sub2UncleKizaru", "Sub2Daigrock", "Axiore", "TantaiGaming", "StrawHatMaine", "Sub2OfficialNoobie", "Fudd10", "Bignews", "TheGreatAce", "DRAGONABUSE", "SECRET_ADMIN", "ADMIN_TROLL", "STAFFBATTLE", "ADMIN_STRENGTH", "JULYUPDATE_RESET", "NOOB_REFUND", "15B_BESTBROTHERS", "CINCODEMAYO_BOOST", "ADMINGIVEAWAY", "GAMER_ROBOT_1M", "SUBGAMERROBOT_RESET", "SUB2GAMERROBOT_RESET1", "GAMERROBOT_YT", "TY_FOR_WATCHING", "EXP_5B", "RESET_5B", "UPD16", "3BVISITS", "2BILLION", "UPD15", "THIRDSEA", "1MLIKES_RESET", "UPD14", "1BILLION", "ShutDownFix2", "XmasExp", "XmasReset", "Update11", "PointsReset", "Update10", "Control", "SUB2OFFICIALNOOBIE", "AXIORE", "BIGNEWS", "BLUXXY", "CHANDLER", "ENYU_IS_PRO", "FUDD10", "FUDD10_V2", "KITTGAMING", "MAGICBUS", "STARCODEHEO", "STRAWHATMAINE", "SUB2CAPTAINMAUI", "SUB2DAIGROCK", "SUB2FER999", "SUB2NOOBMASTER123", "SUB2UNCLEKIZARU", "TANTAIGAMING", "THEGREATACE", "CONTROL", "UPDATE11", "XMASEXP", "Colosseum"}
	for _, code in pairs(Codes) do
		task.spawn(function() ReplicatedStorage.Remotes.Redeem:InvokeServer(code) end)
	end
end})

Misc:AddSection({"Team"})
Misc:AddButton({"Join Pirates Team", function() FireRemote("SetTeam", "Pirates") end})
Misc:AddButton({"Join Marines Team", function() FireRemote("SetTeam", "Marines") end})

Misc:AddSection({"Menu"})
Misc:AddButton({"Devil Fruit Shop", function()
	FireRemote("GetFruits")
	Player.PlayerGui.Main.FruitShop.Visible = true
end})
Misc:AddButton({"Titles", function()
	FireRemote("getTitles")
	Player.PlayerGui.Main.Titles.Visible = true
end})
Misc:AddButton({"Haki Color", function()
	Player.PlayerGui.Main.Colors.Visible = true
end})

Misc:AddSection({"Visual"})
Misc:AddButton({"Remove Fog", function()
	local LightingLayers, Sky = Lighting:FindFirstChild("LightingLayers"), Lighting:FindFirstChild("Sky")
	if Sky then Sky:Destroy() end
	if LightingLayers then LightingLayers:Destroy() end
end})

Misc:AddSection({"More FPS"})
Misc:AddToggle({"Remove Damage", true, function(Value)
	ReplicatedStorage.Assets.GUI.DamageCounter.Enabled = not Value
end, "Misc/RemoveDamage"})
table.insert(AFKOptions, Misc:AddToggle({"Remove Notifications", false, function(Value)
	Player.PlayerGui.Notifications.Enabled = not Value
end, "Misc/RemoveNotifications"}))

Misc:AddSection({"Others"})
Misc:AddToggle({"Walk On Water", true, function(Value)
	getgenv().WalkOnWater = Value
	task.spawn(function()
		local Map2 = Workspace:WaitForChild("Map", 9e9)
		while getgenv().WalkOnWater do
			task.wait(0.1)
			Map2:WaitForChild("WaterBase-Plane", 9e9).Size = Vector3.new(1000, 113, 1000)
		end
		Map2:WaitForChild("WaterBase-Plane", 9e9).Size = Vector3.new(1000, 80, 1000)
	end)
end, "Misc/WalkOnWater"})
Misc:AddToggle({"Anti AFK", true, function(Value)
	getgenv().AntiAFK = Value
	task.spawn(function()
		while getgenv().AntiAFK do
			VirtualUser:CaptureController()
			VirtualUser:ClickButton1(Vector2.new(math.huge, math.huge))
			task.wait(600)
		end
	end)
end, "Misc/AntiAFK"})

--====================================================--
--  UI: SHOP
--====================================================--
Shop:AddSection({"Frags"})
Shop:AddButton({"Race Rerol", function()
	FireRemote("BlackbeardReward", "Reroll", "1")
	FireRemote("BlackbeardReward", "Reroll", "2")
end})
Shop:AddButton({"Reset Stats", function()
	FireRemote("BlackbeardReward", "Refund", "1")
	FireRemote("BlackbeardReward", "Refund", "2")
end})
Shop:AddSection({"Fighting Style"})
Shop:AddButton({"Buy Black Leg", function() FireRemote("BuyBlackLeg") end})
Shop:AddButton({"Buy Electro", function() FireRemote("BuyElectro") end})
Shop:AddButton({"Buy Fishman Karate", function() FireRemote("BuyFishmanKarate") end})
Shop:AddButton({"Buy Dragon Claw", function()
	FireRemote("BlackbeardReward", "DragonClaw", "1")
	FireRemote("BlackbeardReward", "DragonClaw", "2")
end})
Shop:AddButton({"Buy Superhuman", function() FireRemote("BuySuperhuman") end})
Shop:AddButton({"Buy Death Step", function() FireRemote("BuyDeathStep") end})
Shop:AddButton({"Buy Sharkman Karate", function() FireRemote("BuySharkmanKarate") end})
Shop:AddButton({"Buy Electric Claw", function() FireRemote("BuyElectricClaw") end})
Shop:AddButton({"Buy Dragon Talon", function() FireRemote("BuyDragonTalon") end})
Shop:AddButton({"Buy GodHuman", function() FireRemote("BuyGodhuman") end})
Shop:AddButton({"Buy Sanguine Art", function() FireRemote("BuySanguineArt") end})
Shop:AddSection({"Ability Teacher"})
Shop:AddButton({"Buy Geppo", function() FireRemote("BuyHaki", "Geppo") end})
Shop:AddButton({"Buy Buso", function() FireRemote("BuyHaki", "Buso") end})
Shop:AddButton({"Buy Soru", function() FireRemote("BuyHaki", "Soru") end})
Shop:AddSection({"Sword"})
Shop:AddButton({"Buy Katana", function() FireRemote("BuyItem", "Katana") end})
Shop:AddButton({"Buy Cutlass", function() FireRemote("BuyItem", "Cutlass") end})
Shop:AddButton({"Buy Dual Katana", function() FireRemote("BuyItem", "Dual Katana") end})
Shop:AddButton({"Buy Iron Mace", function() FireRemote("BuyItem", "Iron Mace") end})
Shop:AddButton({"Buy Triple Katana", function() FireRemote("BuyItem", "Triple Katana") end})
Shop:AddButton({"Buy Pipe", function() FireRemote("BuyItem", "Pipe") end})
Shop:AddButton({"Buy Dual-Headed Blade", function() FireRemote("BuyItem", "Dual-Headed Blade") end})
Shop:AddButton({"Buy Soul Cane", function() FireRemote("BuyItem", "Soul Cane") end})
Shop:AddButton({"Buy Bisento", function() FireRemote("BuyItem", "Bisento") end})
Shop:AddSection({"Gun"})
Shop:AddButton({"Buy Musket", function() FireRemote("BuyItem", "Musket") end})
Shop:AddButton({"Buy Slingshot", function() FireRemote("BuyItem", "Slingshot") end})
Shop:AddButton({"Buy Flintlock", function() FireRemote("BuyItem", "Flintlock") end})
Shop:AddButton({"Buy Refined Slingshot", function() FireRemote("BuyItem", "Refined Slingshot") end})
Shop:AddButton({"Buy Refined Flintlock", function() FireRemote("BuyItem", "Refined Flintlock") end})
Shop:AddButton({"Buy Cannon", function() FireRemote("BuyItem", "Cannon") end})
Shop:AddButton({"Buy Kabucha", function()
	FireRemote("BlackbeardReward", "Slingshot", "1")
	FireRemote("BlackbeardReward", "Slingshot", "2")
end})
Shop:AddSection({"Accessories"})
Shop:AddButton({"Buy Black Cape", function() FireRemote("BuyItem", "Black Cape") end})
Shop:AddButton({"Buy Swordsman Hat", function() FireRemote("BuyItem", "Swordsman Hat") end})
Shop:AddButton({"Buy Tomoe Ring", function() FireRemote("BuyItem", "Tomoe Ring") end})
Shop:AddSection({"Race"})
Shop:AddButton({"Ghoul Race", function() FireRemote("Ectoplasm", "Change", 4) end})
Shop:AddButton({"Cyborg Race", function() FireRemote("CyborgTrainer", "Buy") end})

--====================================================--
--  UI: VISUAL
--====================================================--
local NotifiFruits = false
local NotifiTime = 15
Workspace.ChildAdded:Connect(function(part)
	if NotifiFruits then
		if part:IsA("Tool") or string.find(part.Name, "Fruit") then
			novalib:MakeNotify({
				Name = "Fruit Notifier",
				Text = "The fruit '" .. part.Name .. "' Spawned on the Map",
				Time = NotifiTime,
			})
		end
	end
end)
Visual:AddSection({"Notifications"})
Visual:AddSlider({Name = "Nofication Time", Max = 120, Min = 5, Increase = 1, Default = 15, Callback = function(Value)
	NotifiTime = Value
end, Flag = "Notify/Time"})
Visual:AddToggle({Name = "Fruit Spawn", Callback = function(Value)
	NotifiFruits = Value
end, Flag = "Notify/Fruit"})
Visual:AddSection({"ESP"})
if Sea2 then
	Visual:AddToggle({Name = "ESP Flowers", Callback = function(Value)
		getgenv().EspFlowers = Value; EspFlowers()
	end})
end
Visual:AddToggle({Name = "ESP Players", Callback = function(Value)
	getgenv().EspPlayer = Value; EspPlayer()
end})
Visual:AddToggle({Name = "ESP Fruits", Callback = function(Value)
	getgenv().EspFruits = Value; EspFruits()
end, Flag = "ESP/Fruits"})
Visual:AddToggle({Name = "ESP Chests", Callback = function(Value)
	getgenv().EspChests = Value; EspChests()
end})
Visual:AddToggle({Name = "ESP Islands", Callback = function(Value)
	getgenv().EspIslands = Value; EspIslands()
end})

if IsOwner then
	Visual:AddSection({"Fruits"})
	Visual:AddButton({"Rain Fruit", function(value)
		for _, Fruit in pairs(game:GetObjects("rbxassetid://14759368201")[1]:GetChildren()) do
			Fruit.Parent = Map
			Fruit:MoveTo(Player.Character.PrimaryPart.Position + Vector3.new(math.random(-50, 50), 80, math.random(-50, 50)))
			Fruit:WaitForChild("Handle").Touched:Connect(function(part)
				if part.Parent:FindFirstChild("Humanoid") then
					Fruit.Parent = Players[part.Parent.Name].Backpack
				end
			end)
			pcall(function()
				Fruit.Fruit["AnimationController"]:LoadAnimation(Fruit.Fruit.Idle):Play()
			end)
		end
	end})
	Visual:AddButton({"Bring Fruits", function()
		for _, Fruit in pairs(Map:GetChildren()) do
			if Fruit:IsA("Tool") or Fruit.Name:find("Fruit") then
				Fruit.Parent = Player.Backpack
			end
		end
	end})
end

Visual:AddSection({"Fake"})
Visual:AddParagraph({"Fake Stats"})
Visual:AddTextBox({Name = "Fake Defense", Default = "", PlaceholderText = "Defense", Callback = function(Value)
	Player.Data.Stats.Defense.Level.Value = Value
end})
Visual:AddTextBox({Name = "Fake Fruit", Default = "", PlaceholderText = "Fruit", Callback = function(Value)
	Player.Data.Stats["Demon Fruit"].Level.Value = Value
end})
Visual:AddTextBox({Name = "Fake Gun", Default = "", PlaceholderText = "Gun", Callback = function(Value)
	Player.Data.Stats.Gun.Level.Value = Value
end})
Visual:AddTextBox({Name = "Fake Melee", Default = "", PlaceholderText = "Melee", Callback = function(Value)
	Player.Data.Stats.Melee.Level.Value = Value
end})
Visual:AddTextBox({Name = "Fake Sword", Default = "", PlaceholderText = "Sword", Callback = function(Value)
	Player.Data.Stats.Sword.Level.Value = Value
end})
Visual:AddParagraph({"Fake Mode"})
Visual:AddTextBox({Name = "Fake Level", Default = "", PlaceholderText = "Level", Callback = function(Value)
	PlayerLevel.Value = Value
end})
Visual:AddTextBox({Name = "Fake Points", Default = "", PlaceholderText = "Points", Callback = function(Value)
	Player.Data.Points.Value = Value
end})
Visual:AddTextBox({Name = "Fake Bounty", Default = "", PlaceholderText = "Bounty", Callback = function(Value)
	Player.leaderstats["Bounty/Honor"].Value = Value
end})
Visual:AddTextBox({Name = "Fake Energy", Default = "", PlaceholderText = "Energy", Callback = function(Value)
	local plrEnergy = Player and Player.Character and Player.Character:FindFirstChild("Energy")
	if plrEnergy then
		plrEnergy.Max = Value
		plrEnergy.Value = Value
	end
end})
Visual:AddTextBox({Name = "Fake Health", Default = "", PlaceholderText = "Health", Callback = function(Value)
	local plrHealth = Player and Player.Character and Player.Character:FindFirstChild("Humanoid")
	if plrHealth then
		plrHealth.MaxHealth = Value
		plrHealth.Health = Value
	end
end})
Visual:AddTextBox({Name = "Fake Money", Default = "", PlaceholderText = "Money", Callback = function(Value)
	Player.Data.Beli.Value = Value
end})
Visual:AddTextBox({Name = "Fake Fragments", Default = "", PlaceholderText = "Fragments", Callback = function(Value)
	Player.Data.Fragments.Value = Value
end})

--====================================================--
--  ESP STUBS (para que los toggles no rompan)
--====================================================--
function EspFlowers() end
function EspPlayer() end
function EspFruits() end
function EspChests() end
function EspIslands() end

--====================================================--
--  FINAL
--====================================================--
task.spawn(function()
	local EffectContainer = ReplicatedStorage:WaitForChild("Effect", 9e9):WaitForChild("Container", 9e9)
	RunService.RenderStepped:Connect(function()
		local DeathEffect = EffectContainer:FindFirstChild("Death")
		if DeathEffect then DeathEffect:Destroy() end
	end)
	hookfunction(error, function() end)
	hookfunction(warn, function() end)
end)