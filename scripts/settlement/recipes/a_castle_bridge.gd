extends RefCounted
## 石渡堡（A 國城堡，暫定）：守著西邊的石橋。六角形、城門偏東，主堡在西北斜對城門。

const RECIPE := {
	"id": "a_castle_bridge", "name": "石渡堡", "kind": "城堡", "nation": "a", "note": "河邊的橋頭堡，城門偏東",
	"mound": 2.5, "sun": -48.0,
	"ring": [Vector2(-40, 36), Vector2(-44, 0), Vector2(-30, -34), Vector2(12, -38), Vector2(36, -14), Vector2(36, 36)], "gate": 10.0,
	"towers": {1: {"shape": "square", "r": 3.4, "h": 11.0}, 3: {"flag": true}, 4: {"shape": "square", "r": 3.4, "h": 11.0}},
	"stairs": [0, 0.45], "ladders": 3, "no_flank": [-1.0],
	"stream": {"w": 13.0, "depth": 1.4, "pts": [Vector2(-74, -124), Vector2(-66, -60), Vector2(-72, 0), Vector2(-64, 62), Vector2(-76, 124)]},
	"streets": [["main", 6.0, [Vector2(10, 36), Vector2(10, 4), Vector2(-10, 0)]], ["dirt", 4.6, [Vector2(10, 6), Vector2(4, -18)]], ["dirt", 4.0, [Vector2(6, 10), Vector2(-26, 20)]],
		["dirt", 7.0, [Vector2(10, 58), Vector2(-30, 64), Vector2(-64, 62), Vector2(-124, 54)]]],
	"mods": [
		["keep", -14, -2, 35], ["barracks", 25.5, 13, -90], ["stable", -26, 23, 180, {"stalls": 4}], ["smithy", 2, -22, 0],
		["training", 21, -10, 0, {"w": 14.0, "d": 10.0}], ["supply", -35, 9, 0], ["part", 4, 6, 0, {"id": "well"}],
		["bridge", -64.6, 62, 0, {"ln": 17.0, "w": 6.4, "arch": true, "name": "石橋"}],
	],
}
