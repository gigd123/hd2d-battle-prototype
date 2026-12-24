extends RefCounted
## 鐵峽堡（E 國城堡，暫定）：夾在兩側岩壁中間的關口。八角角台、低矮厚牆，內院有鍛造場。

const RECIPE := {
	"id": "e_castle_gorge", "name": "鐵峽堡", "kind": "城堡", "nation": "e", "note": "峽谷關口，兩側是岩壁",
	"map": 250, "mound": 1.5, "sun": -35.0,
	"ring": [Vector2(-32, 38), Vector2(-37, -4), Vector2(-24, -42), Vector2(26, -42), Vector2(38, -4), Vector2(34, 38)], "gate": 3.0,
	"crags": [1, 3], "stairs": [0, 0.4], "ladders": 2,
	"streets": [["main", 6.4, [Vector2(3, 38), Vector2(3, 4), Vector2(0, -14)]], ["main", 4.0, [Vector2(-20, 12), Vector2(22, 10)]]],
	"mods": [
		["keep", 0, -16.5, 0], ["barracks", -22, 13, 90], ["smithy", 24, 8, -90], ["stable", -22, -9, 90, {"stalls": 3}], ["training", 21, -13, 0, {"w": 11.0, "d": 10.0}],
		["part", -7, 6, 0, {"id": "well"}],
		["crag", -44, 40, 100, {"ln": 18.0, "h": 11.0}], ["crag", 46, 40, -100, {"ln": 18.0, "h": 10.0}],
	],
}
