extends RefCounted
## 霜門堡（C 國城堡，暫定）：背靠山壁的隘口小堡。城牆高、正面短，只架得了兩道雲梯。

const RECIPE := {
	"id": "c_castle_west", "name": "霜門堡", "kind": "城堡", "nation": "c", "note": "背靠山壁，牆高、正面短",
	"mound": 4.0, "sun": -40.0, "wall_h": 7.6,
	"ring": [Vector2(-34, 30), Vector2(-39, -6), Vector2(-24, -37), Vector2(24, -37), Vector2(37, -8), Vector2(30, 30)], "gate": -6.0,
	"crags": [2], "stairs": [3, 0.45], "ladders": 2,
	"streets": [["main", 6.0, [Vector2(-6, 30), Vector2(-4, 6), Vector2(3, -8)]], ["dirt", 4.0, [Vector2(-22, 6), Vector2(16, 6)]]],
	"mods": [
		["keep", 4, -10.5, 0], ["barracks", -26, 7, 90], ["stable", 17, 5, -90, {"stalls": 4}], ["training", 18, 21, 0, {"w": 13.0, "d": 8.0}],
		["part", -25, -15, 60, {"id": "woodshed"}], ["part", -14, -12, 20, {"id": "logs"}], ["part", -5, 8, 0, {"id": "bonfire"}], ["part", 25, -16, -50, {"id": "woodshed"}], ["part", -9, -4, 0, {"id": "well"}],
	],
}
