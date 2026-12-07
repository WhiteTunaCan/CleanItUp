----!strict
--local GameConfig = {
--	-- Set to true while testing solo in Studio; set to false for live multiplayer
--	DEBUG_SOLO_MODE = false,
--	SOLO_TEST_ROLE = "Father", -- Change to "Robot", "Mother", etc. when testing specific roles

--	MIN_PLAYERS = 4,
--	MAX_PLAYERS = 5,

--	INTERMISSION_TIME = 10,
--	ROUND_END_TIME = 6,

--	FAMILY_ROLES = { "Father", "Mother", "Son", "Daughter" },
--	ROBOT_ROLE = "Robot",

--	-- Base settings for Level 1 (scales up in later levels)
--	BASE_ROUND_TIME = 120,
--	TASKS_PER_FAMILY_PLAYER = 3,
--	INITIAL_MESS_COUNT = 5,
--}

--return GameConfig

--!strict
local GameConfig = {
	-- Set to true while testing solo in Studio; set to false for live 4-5 player matches
	DEBUG_SOLO_MODE = true,
	SOLO_TEST_ROLE = "Father", -- Change to "Robot", "Mother", etc. when testing specific roles

	MIN_PLAYERS = 4,
	MAX_PLAYERS = 5,

	INTERMISSION_TIME = 10,
	ROUND_END_TIME = 6,

	FAMILY_ROLES = { "Father", "Mother", "Son", "Daughter" },
	PARENT_ROLES = { "Father", "Mother" },
	CHILD_ROLES = { "Son", "Daughter" },
	ROBOT_ROLE = "Robot",

	-- Base settings for Level 1 (scales up in later levels)
	BASE_ROUND_TIME = 120,
	TASKS_PER_FAMILY_PLAYER = 3,
	INITIAL_MESS_COUNT = 5,
}

return GameConfig