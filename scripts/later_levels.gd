extends RefCounted

const LEVEL_TWO = [
	{
		"name": "Crosswatch",
		"hint": "Use the baffles to break sight between the two patrols.",
		"spawn": Vector2(95, 340),
		"walls": [
			Rect2(30, 110, 900, 150), Rect2(30, 430, 900, 150),
			Rect2(328, 260, 38, 98), Rect2(590, 329, 42, 101),
		],
		"gates": [],
		"trenches": [],
		"hosts": [
			[Vector2(155, 340), "shade"], [Vector2(188, 400), "skitter"],
			[Vector2(456, 389), "skitter", Vector2(544, 389)],
			[Vector2(708, 304), "brute", Vector2(850, 304)],
		],
	},
	{
		"name": "Relay",
		"hint": "Both routes meet at a guarded junction. Have a way through the patrol.",
		"spawn": Vector2(95, 340),
		"walls": [
			Rect2(465, 276, 62, 134),
			Rect2(708, 232, 52, 45), Rect2(708, 408, 52, 45),
		],
		"gates": [Rect2(465, 110, 62, 166)],
		"trenches": [Rect2(465, 410, 62, 170)],
		"hosts": [
			[Vector2(154, 269), "brute"], [Vector2(163, 411), "skitter"],
			[Vector2(628, 282), "shade", Vector2(628, 468)],
			[Vector2(606, 170), "brute", Vector2(685, 170)],
			[Vector2(781, 340), "skitter", Vector2(856, 340)],
		],
	},
]

const LEVEL_THREE = [
	{
		"name": "Switchyard",
		"hint": "The shortcuts are on opposite sides. Use cover if you take the long route.",
		"spawn": Vector2(95, 340),
		"walls": [Rect2(438, 261, 68, 118), Rect2(740, 338, 75, 54)],
		"gates": [Rect2(330, 270, 32, 310)],
		"trenches": [Rect2(610, 110, 64, 324)],
		"hosts": [
			[Vector2(153, 340), "brute"], [Vector2(100, 439), "shade"],
			[Vector2(503, 204), "skitter"],
			[Vector2(551, 294), "brute", Vector2(551, 414)],
			[Vector2(457, 479), "skitter", Vector2(562, 479)],
			[Vector2(756, 514), "brute", Vector2(860, 514)],
		],
	},
	{
		"name": "Final Run",
		"hint": "The routes reverse at the second barrier. Switch bodies or cross the guarded yard.",
		"spawn": Vector2(95, 340),
		"walls": [
			Rect2(336, 276, 58, 134), Rect2(626, 265, 58, 141),
			Rect2(451, 335, 57, 63),
			Rect2(788, 293, 44, 75),
		],
		"gates": [Rect2(336, 410, 58, 170), Rect2(626, 110, 58, 155)],
		"trenches": [Rect2(336, 110, 58, 166), Rect2(626, 406, 58, 174)],
		"hosts": [
			[Vector2(154, 282), "skitter"], [Vector2(150, 406), "brute"],
			[Vector2(510, 210), "brute"], [Vector2(487, 467), "skitter"],
			[Vector2(542, 200), "shade", Vector2(542, 475)],
			[Vector2(829, 451), "brute", Vector2(875, 451)],
		],
	},
]
