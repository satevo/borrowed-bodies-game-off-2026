extends RefCounted

const LEVEL_FOUR = [
	{
		"name": "Cold Storage",
		"hint": "Cross the trench or circle below it. The far gate leaves a high bypass.",
		"spawn": Vector2(95, 340),
		"walls": [Rect2(407, 395, 77, 52), Rect2(738, 263, 59, 100)],
		"gates": [Rect2(641, 302, 30, 278)],
		"trenches": [Rect2(342, 110, 62, 254)],
		"hosts": [
			[Vector2(150, 290), "skitter"], [Vector2(154, 390), "brute"],
			[Vector2(532, 267), "shade"], [Vector2(489, 365), "brute", Vector2(579, 365)],
			[Vector2(785, 186), "skitter", Vector2(862, 186)],
		],
	},
	{
		"name": "Pressure Lock",
		"hint": "Pick a crossing, then use the cover to approach the inner gate.",
		"spawn": Vector2(95, 340),
		"walls": [
			Rect2(446, 256, 64, 159), Rect2(551, 284, 55, 119),
			Rect2(789, 403, 66, 72),
		],
		"gates": [Rect2(446, 110, 64, 146), Rect2(710, 246, 29, 334)],
		"trenches": [Rect2(446, 415, 64, 165)],
		"hosts": [
			[Vector2(152, 260), "brute"], [Vector2(154, 416), "skitter"],
			[Vector2(620, 373), "brute"], [Vector2(587, 190), "shade", Vector2(668, 190)],
			[Vector2(839, 340), "skitter", Vector2(879, 340)],
		],
	},
]

const LEVEL_FIVE = [
	{
		"name": "Runoff",
		"hint": "The trenches leave opposite banks open. Use the islands to shake pursuit.",
		"spawn": Vector2(95, 340),
		"walls": [
			Rect2(425, 250, 77, 51), Rect2(430, 414, 85, 53),
			Rect2(758, 378, 65, 78),
		],
		"gates": [],
		"trenches": [Rect2(311, 254, 63, 326), Rect2(616, 110, 65, 297)],
		"hosts": [
			[Vector2(159, 340), "skitter"], [Vector2(137, 413), "shade"],
			[Vector2(509, 348), "skitter", Vector2(553, 348)],
			[Vector2(450, 179), "brute", Vector2(558, 179)],
			[Vector2(781, 310), "shade", Vector2(870, 310)],
		],
	},
	{
		"name": "Extraction",
		"hint": "The last gate has a high detour. The exit guard watches the open approach.",
		"spawn": Vector2(95, 340),
		"walls": [
			Rect2(397, 266, 54, 145), Rect2(533, 271, 71, 104),
			Rect2(774, 270, 62, 58), Rect2(774, 430, 62, 58),
		],
		"gates": [Rect2(397, 411, 54, 169), Rect2(698, 260, 32, 320)],
		"trenches": [Rect2(397, 110, 54, 156)],
		"hosts": [
			[Vector2(154, 270), "skitter"], [Vector2(153, 415), "brute"],
			[Vector2(586, 188), "shade"], [Vector2(573, 477), "brute"],
			[Vector2(637, 390), "skitter", Vector2(638, 514)],
			[Vector2(817, 370), "brute", Vector2(873, 370)],
		],
	},
]
