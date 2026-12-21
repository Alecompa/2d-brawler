extends RefCounted

# Left half of each salvo in simulation units. Mirror around the raft.
const ORIGIN = Vector2(392, 548)
const RADIUS = 20.0
const CUE = 150
const SPLASH = 30
const WAVES = [
	{"start": 300, "flight": 132, "arch": 278, "impact": Vector2(480, 308)},
	{"start": 348, "flight": 156, "arch": 328, "impact": Vector2(208, 440)}
]
