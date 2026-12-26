extends RefCounted
## 臨湖堡（B 國城堡，暫定）：東邊是湖。前低後高，主殿在高台上，斜城牆、灰磚。

const RECIPE := {
	"id": "b_castle_lake", "name": "臨湖堡", "kind": "城堡", "nation": "b", "note": "湖邊的兩層城堡，主殿在高台",
	"map": 250, "mound": 3.0, "sun": -40.0,
	"ring": [Vector2(-31, 42), Vector2(-43, 20), Vector2(-34, -36), Vector2(28, -40), Vector2(40, 8), Vector2(35, 42)], "gate": 0.0,
	"towers": {0: {"top": "flat", "h": 9.6, "r": 2.9}, 5: {"top": "flat", "h": 9.6, "r": 2.9}}, "mid_towers": [[1, 0.5]],
	"stairs": [4, 0.35], "ladders": 3, "no_flank": [1.0],
	"stream": {"w": 58.0, "depth": 2.2, "pts": [Vector2(104, -130), Vector2(98, -40), Vector2(100, 40), Vector2(110, 130)]},
	"bailey": {"poly": [Vector2(-25, -32), Vector2(20, -34), Vector2(20, -8), Vector2(-25, -8)], "h": 4.0, "stairs": [2, 0.5, 8.0]},
	"streets": [["main", 7.0, [Vector2(0, 42), Vector2(0, 8), Vector2(-2.5, 4)]], ["main", 3.6, [Vector2(-28, 22), Vector2(28, 22)]]],
	"mods": [
		["keep", -2.5, -12.4, 0, {"opt": {"w": 17.0, "d": 8.0}}], ["barracks", -27, 18, 0], ["barracks", 25, 18, 0, {"opt": {"w": 17.0}}], ["stable", 24, 30, 180, {"stalls": 4}],
		["training", -25, 30, 0, {"w": 11.0, "d": 10.0}], ["part", -9, 12, 0, {"id": "well"}], ["dock", 68, -4, 90],
	],
	"trees": [[-21, -27, 0.8], [16, -29, 0.8], [30, -20, 1.0], [-35, -8, 0.9]],
}
