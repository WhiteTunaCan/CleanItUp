--!strict
export type TaskDef = {
	id: string,
	role: string,
	title: string,
	actionText: string,
	tag: string,
	holdDuration: number,
	messChance: number,
	messTypes: { string },
}

local TaskDefinitions = {}

TaskDefinitions.Tasks = {
	-- FATHER (Utility & Repairs)
	{
		id = "Father_FuseBox",
		role = "Father",
		title = "Reset Breaker Box",
		actionText = "Fix Breakers",
		tag = "Task_Father_FuseBox",
		holdDuration = 2.5,
		messChance = 0.65,
		messTypes = { "Dust", "Trash" },
	},
	{
		id = "Father_TightenPipe",
		role = "Father",
		title = "Tighten Kitchen Pipe",
		actionText = "Wrench Pipe",
		tag = "Task_Father_Pipe",
		holdDuration = 2.0,
		messChance = 0.80,
		messTypes = { "Spill" },
	},
	{
		id = "Father_FixTV",
		role = "Father",
		title = "Tune Living Room TV",
		actionText = "Adjust Antenna",
		tag = "Task_Father_TV",
		holdDuration = 2.0,
		messChance = 0.50,
		messTypes = { "Dust", "Trash" },
	},
	{
		id = "Father_UnpackTools",
		role = "Father",
		title = "Organize Toolbox",
		actionText = "Sort Tools",
		tag = "Task_Father_Tools",
		holdDuration = 1.8,
		messChance = 0.70,
		messTypes = { "Dust", "Trash" },
	},

	{
		id = "Father_DeclogCR",
		role = "Father",
		title = "Declog the CR",
		actionText = "Declog Toilet",
		tag = "Task_Father_Toilet",
		holdDuration = 2.5,
		messChance = 0.85,
		messTypes = { "Spill" },
	},
	{
		id = "Father_FixPlumbing",
		role = "Father",
		title = "Fix House Plumbing",
		actionText = "Fix Plumbing",
		tag = "Task_Father_Plumbing",
		holdDuration = 2.5,
		messChance = 0.80,
		messTypes = { "Spill" },
	},
	{
		id = "Father_RepairChair",
		role = "Father",
		title = "Repair Broken Chair",
		actionText = "Repair Chair",
		tag = "Task_Father_Chair",
		holdDuration = 2.2,
		messChance = 0.65,
		messTypes = { "Dust", "Trash" },
	},
	-- MOTHER (Kitchen & Dining)
	{
		id = "Mother_CookStove",
		role = "Mother",
		title = "Cook Family Dinner",
		actionText = "Cook Meal",
		tag = "Task_Mother_Stove",
		holdDuration = 3.0,
		messChance = 0.85,
		messTypes = { "Spill", "Trash" },
	},
	{
		id = "Mother_PrepCounter",
		role = "Mother",
		title = "Chop Vegetables",
		actionText = "Prep Food",
		tag = "Task_Mother_Counter",
		holdDuration = 2.2,
		messChance = 0.75,
		messTypes = { "Trash", "Spill" },
	},
	{
		id = "Mother_StockFridge",
		role = "Mother",
		title = "Restock Groceries",
		actionText = "Unpack Groceries",
		tag = "Task_Mother_Fridge",
		holdDuration = 2.0,
		messChance = 0.70,
		messTypes = { "Trash" },
	},
	{
		id = "Mother_SetTable",
		role = "Mother",
		title = "Set Dining Table",
		actionText = "Set Plates",
		tag = "Task_Mother_Table",
		holdDuration = 1.8,
		messChance = 0.55,
		messTypes = { "Dust", "Trash" },
	},

	{
		id = "Mother_DoLaundry",
		role = "Mother",
		title = "Do the Laundry",
		actionText = "Wash Laundry",
		tag = "Task_Mother_Laundry",
		holdDuration = 2.5,
		messChance = 0.60,
		messTypes = { "Dust", "Spill" },
	},
	{
		id = "Mother_LoadDishes",
		role = "Mother",
		title = "Load Dirty Dishes",
		actionText = "Load Dishes",
		tag = "Task_Mother_Dishwasher",
		holdDuration = 2.0,
		messChance = 0.75,
		messTypes = { "Spill", "Trash" },
	},
	-- SON (Tech & Study)
	{
		id = "Son_RebootRouter",
		role = "Son",
		title = "Reboot Wi-Fi Router",
		actionText = "Restart Router",
		tag = "Task_Son_Router",
		holdDuration = 2.0,
		messChance = 0.60,
		messTypes = { "Dust", "Trash" },
	},
	{
		id = "Son_UpdatePC",
		role = "Son",
		title = "Install System Update",
		actionText = "Run Update",
		tag = "Task_Son_Computer",
		holdDuration = 2.5,
		messChance = 0.75,
		messTypes = { "Trash", "Spill" },
	},
	{
		id = "Son_SortBoxes",
		role = "Son",
		title = "Stack Storage Boxes",
		actionText = "Stack Boxes",
		tag = "Task_Son_Boxes",
		holdDuration = 2.2,
		messChance = 0.80,
		messTypes = { "Dust", "Trash" },
	},
	{
		id = "Son_ChargeConsole",
		role = "Son",
		title = "Dock Gaming Controllers",
		actionText = "Dock Gear",
		tag = "Task_Son_Console",
		holdDuration = 1.5,
		messChance = 0.65,
		messTypes = { "ScatteredToys", "Trash" },
	},

	{
		id = "Son_WipeWindows",
		role = "Son",
		title = "Wipe the Windows",
		actionText = "Wipe Window",
		tag = "Task_Son_Window",
		holdDuration = 1.8,
		messChance = 0.60,
		messTypes = { "Spill", "Dust" },
	},
	-- DAUGHTER (Decor & Tidying)
	{
		id = "Daughter_WaterPlants",
		role = "Daughter",
		title = "Water Indoor Plants",
		actionText = "Water Plant",
		tag = "Task_Daughter_Plant",
		holdDuration = 1.8,
		messChance = 0.85,
		messTypes = { "Spill", "Dust" },
	},
	{
		id = "Daughter_SortBooks",
		role = "Daughter",
		title = "Arrange Bookshelf",
		actionText = "Sort Books",
		tag = "Task_Daughter_Bookshelf",
		holdDuration = 2.2,
		messChance = 0.65,
		messTypes = { "Dust" },
	},
	{
		id = "Daughter_FixFrames",
		role = "Daughter",
		title = "Straighten Wall Frames",
		actionText = "Align Frames",
		tag = "Task_Daughter_Frames",
		holdDuration = 1.5,
		messChance = 0.50,
		messTypes = { "Dust" },
	},
	{
		id = "Daughter_TidyShelf",
		role = "Daughter",
		title = "Organize Toy Shelf",
		actionText = "Organize Shelf",
		tag = "Task_Daughter_Toys",
		holdDuration = 2.0,
		messChance = 0.90,
		messTypes = { "ScatteredToys" },
	},
	{
		id = "Daughter_ReplaceVaseWater",
		role = "Daughter",
		title = "Replace Vase Water",
		actionText = "Change Water",
		tag = "Task_Daughter_Vase",
		holdDuration = 1.8,
		messChance = 0.85,
		messTypes = { "Spill" },
	},
} :: { TaskDef }

TaskDefinitions.Hazard = {
	id = "Hazard_FloodingSink",
	title = "FLOODING SINK! Repair the pipe!",
	actionText = "Stop Flood",
	tag = "FloodingSink",
	holdDuration = 2.5,
}

function TaskDefinitions.GetTasksForRole(role: string): { TaskDef }
	local result: { TaskDef } = {}
	for _, taskDef in ipairs(TaskDefinitions.Tasks) do
		if taskDef.role == role then
			table.insert(result, taskDef)
		end
	end
	return result
end

function TaskDefinitions.GetById(id: string): TaskDef?
	for _, taskDef in ipairs(TaskDefinitions.Tasks) do
		if taskDef.id == id then
			return taskDef
		end
	end
	return nil
end

return TaskDefinitions