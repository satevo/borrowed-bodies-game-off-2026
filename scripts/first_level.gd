extends RefCounted

const ROOMS = [
	{
		"name": "Intake",
		"hint": "Smash or dash to take a shortcut. Watch for a patrol on the long way around.",
		"spawn": Vector2(95, 340),
		"walls": [],
		"gates": [Rect2(310, 232, 28, 348)],
		"trenches": [Rect2(620, 110, 58, 345)],
		"hosts": [
			[Vector2(160, 340), "brute"], [Vector2(460, 340), "skitter"],
			[Vector2(755, 518), "brute", Vector2(860, 518)],
		],
	},
	{
		"name": "Fork",
		"hint": "Upper path: Skitter dash. Lower path: Brute smash.",
		"spawn": Vector2(95, 340),
		"walls": [Rect2(452, 264, 66, 150), Rect2(680, 305, 95, 65)],
		"gates": [Rect2(452, 414, 66, 166)],
		"trenches": [Rect2(452, 110, 66, 154)],
		"hosts": [
			[Vector2(158, 290), "skitter"], [Vector2(158, 390), "brute"],
			[Vector2(675, 226), "skitter"], [Vector2(715, 465), "brute"],
		],
	},
	{
		"name": "Lockdown",
		"hint": "Patrols guard the outer lanes. The diamond Shade can Veil to slip by.",
		"spawn": Vector2(95, 340),
		"walls": [Rect2(140, 430, 112, 39), Rect2(744, 415, 94, 40)],
		"gates": [Rect2(666, 252, 28, 328)],
		"trenches": [Rect2(310, 110, 62, 310)],
		"hosts": [
			[Vector2(158, 340), "skitter"], [Vector2(498, 340), "brute"],
			[Vector2(88, 458), "shade", Vector2(88, 530)],
			[Vector2(420, 502), "skitter", Vector2(554, 502)],
			[Vector2(748, 160), "brute", Vector2(867, 160)],
		],
	},
]
