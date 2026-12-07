--!strict
-- TableManager: server-authoritative "Set Dining Table" chore.
-- Each chair gets an adjacent interaction space. Players repeatedly interact
-- to place a mat, plate, utensils and glass. Finishing every seat completes the task.

local CollectionService = game:GetService("CollectionService")

local TableManager = {}

local STAGES = { "Mat", "Plate", "Utensils", "Glass" }
local SEAT_ITEMS_FOLDER = "TableSettings"

type Seat = {
	part: BasePart,
	direction: Vector3,
	placePosition: Vector3,
	stage: number,
	prompt: ProximityPrompt?,
}

local seats: { Seat } = {}
local decorations: Folder? = nil
local activePlayer: Player? = nil
local onProgress: (() -> ())? = nil
local onComplete: (() -> ())? = nil

local function findFirstByName(root: Instance, name: string): Instance?
	return root:FindFirstChild(name, true)
end

local function getFurniture(): Instance?
	local mainLocation = workspace:FindFirstChild("MainLocation")
	if not mainLocation then
		return nil
	end
	return findFirstByName(mainLocation, "Furniture")
end

local function getDiningTop(): BasePart?
	local furniture = getFurniture()
	if not furniture then
		return nil
	end
	local top = furniture:FindFirstChild("DiningTop", true)
	if top and top:IsA("BasePart") then
		return top
	end
	return nil
end

local function clearDecorationFolders()
	local furniture = getFurniture()
	if furniture then
		for _, descendant in ipairs(furniture:GetDescendants()) do
			if descendant.Name == SEAT_ITEMS_FOLDER then
				descendant:Destroy()
			end
		end
	end
	decorations = nil
end

local function ensureDecorations(): Folder
	if decorations and decorations.Parent then
		return decorations
	end
	clearDecorationFolders()
	local folder = Instance.new("Folder")
	folder.Name = SEAT_ITEMS_FOLDER
	folder.Parent = getFurniture() or workspace
	decorations = folder
	return folder
end

local function createItem(
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material,
	shape: Enum.PartType?,
	transparency: number?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	if shape then
		part.Shape = shape
	end
	part.Transparency = transparency or 0
	part.Parent = ensureDecorations()
	return part
end

local function cframeForSeat(seat: Seat): CFrame
	return CFrame.lookAt(seat.placePosition, seat.placePosition + seat.direction)
end

local function decorateStage(seat: Seat, stage: number)
	local base = cframeForSeat(seat)

	if stage == 1 then
		-- Place mat
		createItem(
			"Mat",
			Vector3.new(2.2, 0.06, 1.4),
			base * CFrame.new(0, 0.05, 0),
			Color3.fromRGB(196, 166, 120),
			Enum.Material.Fabric
		)
	elseif stage == 2 then
		-- Plate (flat cylinder)
		createItem(
			"Plate",
			Vector3.new(0.1, 1.35, 1.35),
			base * CFrame.new(0, 0.14, 0) * CFrame.Angles(0, 0, math.rad(90)),
			Color3.fromRGB(245, 245, 245),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Cylinder
		)
	elseif stage == 3 then
		-- Fork and knife either side of the plate
		createItem(
			"Fork",
			Vector3.new(0.12, 0.08, 1.05),
			base * CFrame.new(-0.9, 0.18, 0),
			Color3.fromRGB(205, 210, 220),
			Enum.Material.Metal
		)
		createItem(
			"Knife",
			Vector3.new(0.12, 0.08, 1.05),
			base * CFrame.new(0.9, 0.18, 0),
			Color3.fromRGB(205, 210, 220),
			Enum.Material.Metal
		)
	elseif stage == 4 then
		-- Glass (upright cylinder)
		createItem(
			"Glass",
			Vector3.new(0.9, 0.55, 0.55),
			base * CFrame.new(0.9, 0.55, 0.35) * CFrame.Angles(0, 0, math.rad(90)),
			Color3.fromRGB(175, 220, 240),
			Enum.Material.Glass,
			Enum.PartType.Cylinder,
			0.35
		)
	end
end

local function destroyPrompts()
	for _, seat in ipairs(seats) do
		if seat.prompt then
			seat.prompt.Enabled = false
			seat.prompt:Destroy()
			seat.prompt = nil
		end
	end
end

local function isComplete(): boolean
	for _, seat in ipairs(seats) do
		if seat.stage < #STAGES then
			return false
		end
	end
	return true
end

local function updateSeatPrompt(seat: Seat)
	local prompt = seat.prompt
	if not prompt then
		return
	end
	local nextStage = STAGES[seat.stage + 1]
	if nextStage then
		prompt.ActionText = "Place " .. nextStage
	end
end

local function handleTriggered(seat: Seat, player: Player)
	if player ~= activePlayer then
		return
	end
	if seat.stage >= #STAGES then
		return
	end

	seat.stage += 1
	decorateStage(seat, seat.stage)
	updateSeatPrompt(seat)

	if seat.stage >= #STAGES then
		if seat.prompt then
			seat.prompt.Enabled = false
			seat.prompt:Destroy()
			seat.prompt = nil
		end
	end

	if onProgress then
		onProgress()
	end

	if isComplete() then
		destroyPrompts()
		if onComplete then
			onComplete()
		end
	end
end

local function createPrompt(seat: Seat, player: Player)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TableSettingPrompt"
	prompt.ObjectText = "Dining Table"
	prompt.ActionText = "Place " .. STAGES[1]
	prompt.HoldDuration = 0.35
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("PromptCategory", "Task")
	prompt:SetAttribute("AssignedRole", player:GetAttribute("Role") or "Mother")
	prompt:SetAttribute("IsActive", true)
	prompt:SetAttribute("PlayerUserId", player.UserId)
	prompt.Parent = seat.part
	prompt.Triggered:Connect(function(triggeringPlayer: Player)
		handleTriggered(seat, triggeringPlayer)
	end)
	seat.prompt = prompt
end

function TableManager.Setup(): number
	seats = {}
	clearDecorationFolders()

	local top = getDiningTop()
	local furniture = getFurniture()
	if not furniture then
		warn("[TableManager] Could not find MainLocation.FamilyHouse.Furniture")
		return 0
	end

	local chairSeats: { BasePart } = {}
	for _, descendant in ipairs(furniture:GetDescendants()) do
		if descendant:IsA("BasePart") and descendant.Name == "DiningChairSeat" then
			table.insert(chairSeats, descendant)
		end
	end

	table.sort(chairSeats, function(a, b)
		if math.abs(a.Position.X - b.Position.X) > 0.1 then
			return a.Position.X < b.Position.X
		end
		return a.Position.Z < b.Position.Z
	end)

	local center = top and top.Position or Vector3.new(20, 4.3, -438)
	local tableTopY = top and (top.Position.Y + top.Size.Y / 2) or 4.5

	for _, chairSeat in ipairs(chairSeats) do
		local flat = Vector3.new(center.X - chairSeat.Position.X, 0, center.Z - chairSeat.Position.Z)
		local direction = if flat.Magnitude > 0.1 then flat.Unit else Vector3.new(0, 0, 1)
		local placePosition = chairSeat.Position + direction * 2
		placePosition = Vector3.new(placePosition.X, tableTopY, placePosition.Z)

		table.insert(seats, {
			part = chairSeat,
			direction = direction,
			placePosition = placePosition,
			stage = 0,
			prompt = nil,
		})
	end

	if top then
		CollectionService:AddTag(top, "Task_Mother_Table")
	end

	ensureDecorations()
	print(("[TableManager] Ready with %d dining seats."):format(#seats))
	return #seats
end

function TableManager.GetSeatCount(): number
	return #seats
end

function TableManager.GetCenterPosition(): Vector3
	local top = getDiningTop()
	if top then
		return top.Position + Vector3.new(0, top.Size.Y / 2 + 1, 0)
	end
	return Vector3.new(20, 5, -438)
end

function TableManager.Reset()
	destroyPrompts()
	clearDecorationFolders()
	for _, seat in ipairs(seats) do
		seat.stage = 0
	end
	activePlayer = nil
	onProgress = nil
	onComplete = nil
	ensureDecorations()
end

function TableManager.BindTask(
	player: Player,
	progressCallback: (() -> ())?,
	completeCallback: (() -> ())?
)
	if #seats == 0 then
		TableManager.Setup()
	end
	TableManager.Reset()

	activePlayer = player
	onProgress = progressCallback
	onComplete = completeCallback

	for _, seat in ipairs(seats) do
		seat.stage = 0
		createPrompt(seat, player)
	end
end

function TableManager.EndRound()
	TableManager.Reset()
end

return TableManager
