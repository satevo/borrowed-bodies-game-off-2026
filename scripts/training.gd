extends RefCounted

const ROOMS = [
	{
		"name": "Borrow and break",
		"hint": "E borrows the outlined Brute. Move right, then press Space near the gate.",
		"lesson": [
			"Move with WASD or the arrow keys. Press E to take over the nearest outlined host.",
			"The square Brute uses Space to smash. Walk up to the bronze gate and break it.",
			"Reach the lit door on the right. Press T during the drill to retry.",
		],
		"spawn": Vector2(95, 340),
		"walls": [],
		"gates": [Rect2(364, 110, 42, 470)],
		"trenches": [],
		"hosts": [[Vector2(160, 340), "brute"]],
	},
	{
		"name": "Cross the trench",
		"hint": "Borrow the triangular Skitter. Face right at the trench edge and press Space.",
		"lesson": [
			"Take the triangular Skitter with E. Its Space ability dashes in the direction you face.",
			"Walk right to the very edge of the trench. Dash across, then reach the lit door.",
			"The amber ring means time is low. A body lasts 14 seconds.",
		],
		"spawn": Vector2(95, 340),
		"walls": [],
		"gates": [],
		"trenches": [Rect2(460, 110, 66, 470)],
		"hosts": [[Vector2(168, 340), "skitter"]],
	},
	{
		"name": "Break pursuit",
		"hint": "Borrow the diamond Shade. Time Veil near the patrols, then reach the door.",
		"lesson": [
			"The diamond Shade uses Space to Veil for 2.6 seconds. Guards lose sight of you.",
			"Get close to a patrol before using Veil. You can move while hidden.",
			"If a body expires, you have 3.5 seconds as a spirit to reach a host and press E.",
		],
		"spawn": Vector2(95, 340),
		"walls": [
			Rect2(30, 110, 900, 142), Rect2(30, 429, 900, 151),
			Rect2(453, 252, 48, 72),
		],
		"gates": [],
		"trenches": [],
		"hosts": [
			[Vector2(155, 340), "shade"],
			[Vector2(542, 372), "brute", Vector2(635, 372)],
			[Vector2(758, 333), "skitter", Vector2(831, 333)],
		],
	},
]
