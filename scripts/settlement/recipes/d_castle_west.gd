extends RefCounted
## 赤木堡（D 國城堡，暫定）：圓形山寨，尖樁牆繞一圈，長屋在中央高地。正面最寬，四道雲梯。

const RECIPE := {
	"id": "d_castle_west", "name": "赤木堡", "kind": "城堡", "nation": "d", "note": "圓形山寨，正面寬、牆較矮",
	"mound": 5.0, "sun": -35.0,
	"ring": [Vector2(-38, 30), Vector2(-47, 8), Vector2(-45, -14), Vector2(-30, -32), Vector2(-6, -40), Vector2(20, -36), Vector2(40, -18), Vector2(45, 6), Vector2(36, 30)], "gate": 0.0,
	"towers": {2: null, 6: null}, "stairs": [0, 0.45], "ladders": 4, "yard": 30.0,
	"bailey": {"poly": [Vector2(-18, -31), Vector2(14, -33), Vector2(22, -15), Vector2(-15, -13)], "h": 4.0, "stairs": [2, 0.5, 6.0]},
	"streets": [["dirt", 6.0, [Vector2(0, 30), Vector2(1, 12), Vector2(3, -2)]], ["dirt", 3.6, [Vector2(-28, 12), Vector2(0, 14), Vector2(26, 12)]]],
	"mods": [
		["keep", 1, -18.0, -4], ["barracks", -30, 2, 90], ["barracks", 31, 0, -90], ["stable", -25, 20, 180, {"stalls": 3}], ["barn", 24, 19, -90],
		["training", 0, 17, 0, {"w": 17.0, "d": 9.0, "open": true}], ["part", -20, 8, 0, {"id": "well"}], ["supply", 27, -19, 0],
	],
	"trees": [[-32, -20, 1.0], [-22, -34, 0.8], [33, -14, 0.9]],
}
