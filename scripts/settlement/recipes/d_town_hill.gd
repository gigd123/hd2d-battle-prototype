extends RefCounted
## 丘頂鎮（D 國城鎮，暫定）：長屋貼著尖樁牆圍一圈，中央空地是市集，領主長屋在北邊高地。

const RECIPE := {
	"id": "d_town_hill", "name": "丘頂鎮", "kind": "城鎮", "nation": "d", "note": "長屋圍成一圈，領主住高地",
	"map": 260, "mound": 3.0, "sun": -32.0, "ground": 0.66,
	"ring": [Vector2(-34, 46), Vector2(-52, 20), Vector2(-54, -12), Vector2(-36, -42), Vector2(2, -52), Vector2(38, -42), Vector2(54, -10), Vector2(50, 22), Vector2(34, 46)], "gate": 2.0,
	"towers": {4: {"r": 2.4, "h": 9.5}}, "side_gates": [[5, 0.5]], "stairs": [2, 0.55], "ladders": 3,
	"bailey": {"poly": [Vector2(-18, -42), Vector2(16, -44), Vector2(24, -22), Vector2(-20, -18)], "h": 4.4, "stairs": [2, 0.5, 6.4]},
	"streets": [["dirt", 7.0, [Vector2(2, 46), Vector2(2, 12), Vector2(3, -8)]], ["dirt", 4.5, [Vector2(-20, 30), Vector2(-37, 14), Vector2(-38, -10), Vector2(-26, -26)]],
		["dirt", 4.5, [Vector2(22, 30), Vector2(36, 16), Vector2(39, -8), Vector2(30, -24)]], ["dirt", 4.5, [Vector2(-37, 6), Vector2(38, 6)]]],
	"wall_rows": [[0, 10.0, {}], [1, 10.0, {}], [2, 10.0, {"t": 0.35, "ln": 14.0}], [5, 10.0, {"t": 0.8, "ln": 12.0}], [6, 10.0, {}], [7, 10.0, {}]],
	"mods": [
		["market", 2, 28, 0, {"w": 22.0, "d": 16.0, "stalls": 6}],
		["row", -12, 30, 90, {"ln": 24.0, "shops": ["sword", "mug"]}], ["row", 16, 30, -90, {"ln": 24.0, "shops": ["shield", "wheat"]}],
		["lord", 0, -25.5, -4], ["row", -20, -1, 0, {"ln": 22.0}], ["row", 22, -4, 0, {"ln": 22.0}], ["barn", -24, 12, 180],
	],
}
