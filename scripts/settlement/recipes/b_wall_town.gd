extends RefCounted
## 北關城（帝國官道城）：兩條官道在城中央交會，棋盤街、四座大城門，中央是寬廣場，官署在正北、兵營在東北。
## 依據：Leo 2026-12-25 的據點文案（B 國城鎮 1）；城名、格局暫定。

const RECIPE := {
	"id": "b_wall_town", "name": "北關城", "kind": "城鎮", "nation": "b", "note": "官道交會的棋盤方城，四座城門、官署",
	"map": 290, "sun": -35.0, "ground": 0.6, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-58, 56), Vector2(-58, -56), Vector2(58, -56), Vector2(58, 56)], "gate": 0.0,
	"mid_towers": [[0, 0.24], [0, 0.76], [2, 0.24], [2, 0.76]], "side_gates": [[0, 0.5, true, "西門"], [1, 0.5, false, "北門"], [2, 0.5, true, "東門"]], "stairs": [0, 0.12], "ladders": 4,
	"streets": [["main", 9.0, [Vector2(0, 56), Vector2(0, -22)]], ["main", 9.0, [Vector2(-58, 0), Vector2(58, 0)]],
		["main", 4.4, [Vector2(-29, 50), Vector2(-29, -40), Vector2(29, -40), Vector2(29, 50)]], ["main", 4.4, [Vector2(-52, 23), Vector2(-14, 23)]], ["main", 4.4, [Vector2(52, 23), Vector2(14, 23)]], ["main", 5.0, [Vector2(0, -40), Vector2(0, -56)]],
		["dirt", 8.0, [Vector2(-58, 0), Vector2(-90, 2), Vector2(-150, -6)]], ["dirt", 8.0, [Vector2(58, 0), Vector2(96, -4), Vector2(150, 4)]]],
	"mods": [
		["plaza", 0, 2, 0, {"w": 40.0, "d": 30.0, "mid": "well"}],
		["office", 0, -15.5, 0, {"name": "官署", "opt": {"w": 20.0, "d": 10.0}}],
		["row", -14.5, 39.5, 90, {"ln": 26.0, "shops": ["sword", "shield"]}], ["row", 14.5, 39.5, -90, {"ln": 26.0, "shops": ["mug", "wheat"]}],
		["row", -33.5, 39, 90, {"ln": 26.0}], ["row", 33.5, 39, -90, {"ln": 26.0}], ["row", 47.5, 39, -90, {"ln": 26.0, "deep": 6.0}],
		["row", -43, 6.5, 180, {"ln": 22.0}], ["row", -43, -6.5, 0, {"ln": 22.0}], ["stable", 43, 7, 180, {"stalls": 5}], ["market", 42, 17, 0, {"w": 18.0, "d": 6.0, "stalls": 2, "mid": "none"}],
		["barracks", 43, -6.5, 0], ["training", 43, -33, 0, {"w": 20.0, "d": 13.0, "name": "兵營校場"}], ["armoury", 42, -44.5, 0],
		["row", -34, -36, 90, {"ln": 26.0}], ["row", -16, -43, 0, {"ln": 20.0, "deep": 6.0}], ["row", 16, -43, 0, {"ln": 20.0, "deep": 6.0}],
		["row", -92, 9, 180, {"ln": 24.0, "farm": true}], ["row", 96, 5, 180, {"ln": 24.0, "farm": true}], ["field", -92, -16, 0, {"w": 30.0, "d": 16.0, "paddy": true}], ["field", 96, -22, 0, {"w": 30.0, "d": 16.0, "paddy": true}],
	],
	"trees": [[-11.5, 50, 0.7], [11.5, 50, 0.7], [-24, -20, 0.8], [24, -20, 0.8], [-24, -34, 0.8], [24, -34, 0.8], [-24, 8, 0.75], [24, 8, 0.75], [-24, 17, 0.75], [24, 17, 0.75], [-24, -8, 0.75], [24, -8, 0.75], [-33, 26, 0.8], [33, 22, 0.8]],
	"forest": {"count": 150, "keep_out": 8.0},
	# 街道戰：四四方方的官道城，攻方從南門、西門、東門三面一起進來。守軍在城中央的大廣場背靠背，三面都守，騎兵在官署旁等著補缺口
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(0, 48), "cols": 1, "to": [Vector2(0, 24), Vector2(0, 8)]},
			{"from": Vector2(-82, 0), "cols": 1, "to": [Vector2(-58, -1), Vector2(-34, -1), Vector2(-14, -1)]},
			{"from": Vector2(82, 0), "cols": 1, "to": [Vector2(58, -1), Vector2(34, -1), Vector2(14, -1)]},
		],
		"lane_order": [0, 1, 2, 0, 0],
		"cav_lane": {"from": Vector2(0, 70), "cols": 1, "to": [Vector2(0, 24), Vector2(0, 8)]},
		"foot": [[Vector2(0, 17), Vector2(0, 40)], [Vector2(-23, -2), Vector2(-50, -1)], [Vector2(23, -2), Vector2(50, -1)],
			[Vector2(-8, 16), Vector2(-4, 40)], [Vector2(8, 16), Vector2(4, 40)], [Vector2(-15, -2), Vector2(-40, -1)], [Vector2(15, -2), Vector2(40, -1)]],
		"arc": [[Vector2(0, 9), Vector2(0, 34)], [Vector2(-12, 6), Vector2(-30, 0)], [Vector2(12, 6), Vector2(30, 0)], [Vector2(0, -6), Vector2(0, 20)]],
		"cav": [[Vector2(-16, -22), Vector2(-20, -2)], [Vector2(16, -22), Vector2(20, -2)], [Vector2(-18, -32), Vector2(-18, -10)], [Vector2(18, -32), Vector2(18, -10)]],
		"sortie": [Vector2(0, 17)],
		"player": [Vector2(0, 66), Vector2(0, 4)],
	},
}
