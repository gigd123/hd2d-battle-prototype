extends RefCounted
## 北關城（B 國城鎮，暫定）：方方正正的棋盤街，南北大街、門內就是市集，領主大廳在正北。

const RECIPE := {
	"id": "b_wall_town", "name": "北關城", "kind": "城鎮", "nation": "b", "note": "棋盤街的方城",
	"map": 270, "sun": -35.0, "ground": 0.6,
	"ring": [Vector2(-52, 48), Vector2(-52, -48), Vector2(52, -48), Vector2(52, 48)], "gate": 0.0,
	"mid_towers": [[0, 0.5], [2, 0.5]], "side_gates": [[1, 0.5]], "stairs": [0, 0.3], "ladders": 4,
	"streets": [["main", 8.0, [Vector2(0, 48), Vector2(0, -10)]], ["main", 5.0, [Vector2(-28, 6), Vector2(28, 6)]], ["main", 4.0, [Vector2(-28, 40), Vector2(-28, -36), Vector2(28, -36), Vector2(28, 40)]]],
	"mods": [
		["market", 0, 28, 0, {"w": 25.0, "d": 19.0, "stalls": 6}],
		["row", -14.5, 27, 90, {"ln": 30.0, "shops": ["sword", "shield"]}], ["row", 14.5, 27, -90, {"ln": 30.0, "shops": ["mug", "wheat"]}],
		["row", -32, 2, 90, {"ln": 76.0}], ["row", 32, 2, -90, {"ln": 76.0}],
		["lord", 0, -13, 0], ["row", -20, -4, 0, {"ln": 11.0, "deep": 6.0}], ["row", 20, -4, 0, {"ln": 11.0, "deep": 6.0}],
		["stable", -21, -20, 0, {"stalls": 3}], ["supply", 21, -22, 0],
	],
}
