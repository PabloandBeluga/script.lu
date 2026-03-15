-- RAYFIELD
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "Brainrot Admin Panel",
	LoadingTitle = "Brainrot System",
	LoadingSubtitle = "Rayfield UI",
	ConfigurationSaving = {Enabled = false}
})

local Tab = Window:CreateTab("Brainrots",4483362458)

-- SERVICES
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer

--------------------------------------------------
-- INSTANT PROMPTS FOREVER
--------------------------------------------------

task.spawn(function()

	while true do

		for _,prompt in pairs(workspace:GetDescendants()) do
			if prompt:IsA("ProximityPrompt") then
				prompt.HoldDuration = 0
				prompt.RequiresLineOfSight = false
				prompt.MaxActivationDistance = 25
			end
		end

		task.wait(1)

	end

end)

--------------------------------------------------
-- CHARACTER
--------------------------------------------------

local function getHRP()
	local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	return char:WaitForChild("HumanoidRootPart")
end

--------------------------------------------------
-- PLAYER LIST
--------------------------------------------------

local playerNames = {}

for _,p in pairs(Players:GetPlayers()) do
	if p ~= LocalPlayer then
		table.insert(playerNames,p.Name)
	end
end

local selectedPlayer = nil

Tab:CreateDropdown({
	Name = "Select Player",
	Options = playerNames,
	Callback = function(opt)
		selectedPlayer = opt[1]
	end
})

--------------------------------------------------
-- TWEEN TO PLAYER
--------------------------------------------------

Tab:CreateButton({
	Name = "Tween To Player",
	Callback = function()

		if not selectedPlayer then return end

		local target = Players:FindFirstChild(selectedPlayer)
		if not target then return end

		local char = target.Character
		if not char then return end

		local thrp = char:FindFirstChild("HumanoidRootPart")
		if not thrp then return end

		local hrp = getHRP()

		local tween = TweenService:Create(
			hrp,
			TweenInfo.new(0.6),
			{CFrame = thrp.CFrame + Vector3.new(0,3,0)}
		)

		tween:Play()

	end
})

--------------------------------------------------
-- TOGGLES
--------------------------------------------------

local allowBrainrot = true
local allowNonBrainrot = false

Tab:CreateToggle({
	Name = "Allow Brainrot Above Head",
	CurrentValue = true,
	Callback = function(v)
		allowBrainrot = v
	end
})

Tab:CreateToggle({
	Name = "Allow Non Brainrot Above Head",
	CurrentValue = false,
	Callback = function(v)
		allowNonBrainrot = v
	end
})

--------------------------------------------------
-- DETECT OBJECT ABOVE HEAD
--------------------------------------------------

local function objectAboveHead()

	local char = LocalPlayer.Character
	if not char then return nil end

	for _,v in pairs(char:GetChildren()) do

		if v:IsA("Tool") or v:IsA("Model") then

			if string.find(v.Name:lower(),"brainrot") then
				return "brainrot"
			else
				return "nonbrainrot"
			end

		end

	end

	return nil
end

--------------------------------------------------
-- GIFT PLAYER
--------------------------------------------------

Tab:CreateButton({
	Name = "Gift Player",
	Callback = function()

		local typeAbove = objectAboveHead()

		if typeAbove == "brainrot" and not allowBrainrot then
			return
		end

		if typeAbove == "nonbrainrot" and not allowNonBrainrot then
			return
		end

		if not typeAbove then
			return
		end

		if not selectedPlayer then return end

		local target = Players:FindFirstChild(selectedPlayer)
		if not target then return end

		local char = target.Character
		if not char then return end

		local thrp = char:FindFirstChild("HumanoidRootPart")
		if not thrp then return end

		local hrp = getHRP()

		local tween = TweenService:Create(
			hrp,
			TweenInfo.new(0.6),
			{CFrame = thrp.CFrame + Vector3.new(0,3,0)}
		)

		tween:Play()
		tween.Completed:Wait()

		for _,v in pairs(char:GetDescendants()) do

			if v:IsA("ProximityPrompt") and string.find(v.ActionText:lower(),"gift") then

				local part = v.Parent

				if part and part:IsA("BasePart") then

					local _,visible = Camera:WorldToViewportPoint(part.Position)

					if visible then
						fireproximityprompt(v)
					end

				end

			end

		end

	end
})

--------------------------------------------------
-- TAKE OUT BRAINROT 5x
--------------------------------------------------

Tab:CreateButton({
	Name = "Take Out Brainrot 5x",
	Callback = function()

		local char = LocalPlayer.Character
		if not char then return end

		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local backpack = LocalPlayer.Backpack

		local tool = backpack:FindFirstChildOfClass("Tool") or char:FindFirstChildOfClass("Tool")

		if not tool then return end

		for i = 1,5 do

			humanoid:EquipTool(tool)
			task.wait(0.12)

			humanoid:UnequipTools()
			task.wait(0.12)

		end

	end
})

--------------------------------------------------
-- TARGET BRAINROTS
--------------------------------------------------

local targetBrainrots = {
	"Trippi_Troppi",
	"Lirili_Larila",
	"Tim_Chesee",
	"Boneca_Ambalabu",
	"Talpa_Di_Ferro",
	"Bananita_Dolphinata"
}

--------------------------------------------------
-- CHECK NAME
--------------------------------------------------

local function isTargetBrainrot(name)

	for _,brainrot in pairs(targetBrainrots) do
		if string.find(name,brainrot) then
			return true
		end
	end

	return false
end

--------------------------------------------------
-- COLLECT BRAINROT 5x
--------------------------------------------------

Tab:CreateButton({
	Name = "Collect Brainrot 5x",
	Callback = function()

		local hrp = getHRP()
		local collected = 0

		for _,model in pairs(workspace:GetDescendants()) do

			if model:IsA("Model") and isTargetBrainrot(model.Name) then

				local part = model:FindFirstChildWhichIsA("BasePart",true)
				local prompt = model:FindFirstChildWhichIsA("ProximityPrompt",true)

				if part and prompt then

					local tween = TweenService:Create(
						hrp,
						TweenInfo.new(0.35),
						{CFrame = part.CFrame + Vector3.new(0,3,0)}
					)

					tween:Play()
					tween.Completed:Wait()

					fireproximityprompt(prompt)

					collected += 1

					task.wait(0.2)

					if collected >= 5 then
						break
					end

				end

			end

		end

	end
})
