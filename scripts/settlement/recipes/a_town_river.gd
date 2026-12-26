extends RefCounted
## 河灣鎮（河岸商業城）：沿著大河拉長的老鎮，城裡是大市集與商業街，東門外整排貨運碼頭，城南一座石橋通往西部各地。
## 依據：Leo 2026-12-25 的據點文案（A 國城鎮 2）；城名、格局暫定。

const RECIPE := {
	"id": "a_town_river", "name": "河灣鎮", "kind": "城鎮", "nation": "a", "note": "沿河拉長，貨運碼頭、大市集、石橋",
	"map": 290, "sun": -30.0, "ground": 0.62, "no_flank": [1.0],
	"ring": [Vector2(-36, 50), Vector2(-42, 10), Vector2(-38, -40), Vector2(-14, -64), Vector2(30, -66), Vector2(46, -40), Vector2(48, 10), Vector2(44, 50)], "gate": 4.0,
	"towers": {2: {"shape": "square", "r": 2.8, "h": 9.0}, 3: {"flag": true}, 5: {"shape": "square", "r": 2.8, "h": 9.0}},
	"side_gates": [[5, 0.6, true, "碼頭門"]], "stairs": [0, 0.5], "ladders": 3,
	"stream": {"w": 30.0, "depth": 2.0, "pts": [Vector2(96, -150), Vector2(82, -70), Vector2(80, 0), Vector2(82, 66), Vector2(100, 150)]},
	"streets": [["main", 8.0, [Vector2(4, 50), Vector2(4, 12)]], ["main", 6.0, [Vector2(20, -6), Vector2(47, -10), Vector2(62, -10)]], ["dirt", 4.4, [Vector2(-24, 40), Vector2(-25, 8), Vector2(-23, -34), Vector2(-14, -41), Vector2(24, -41)]],
		["dirt", 4.4, [Vector2(29.6, 40), Vector2(29.6, 12), Vector2(30, -14), Vector2(26, -40)]],
		["pave", 12.0, [Vector2(59, -44), Vector2(59, 40)]], ["dirt", 6.0, [Vector2(4, 62), Vector2(40, 70), Vector2(66, 70)]], ["dirt", 6.0, [Vector2(97, 70), Vector2(120, 66), Vector2(148, 50)]], ["dirt", 4.4, [Vector2(59, 40), Vector2(56, 66)]]],
	"mods": [
		["market", 3, -2, 0, {"w": 38.0, "d": 27.0, "stalls": 10}],
		["row", -9.6, 33, 90, {"ln": 30.0, "shops": ["sword", "shield"]}], ["row", 17.6, 33, -90, {"ln": 30.0, "shops": ["mug", "wheat"]}],
		["row", -18, -2, 90, {"ln": 26.0, "shops": ["mug"], "deep": 8.6}], ["row", 33, 27, -90, {"ln": 26.0, "shops": ["horseshoe"], "deep": 9.0}],
		["row", -27.6, 26, 90, {"ln": 26.0, "deep": 7.0}], ["lord", 3, -19, 0], ["row", 30.5, -19, 0, {"ln": 16.0}],
		["row", 2, -45, 0, {"ln": 38.0}], ["row", -28, -26, 90, {"ln": 14.0, "deep": 7.0}], ["barn", 39, 6.5, 180, {"opt": {"w": 9.0, "d": 7.0}}],
		["harbor", 65.4, 10, 90, {"n": 3, "gap": 17.0, "ln": 13.0, "ship": "cog", "crane": true, "name": "貨運碼頭"}], ["harbor", 65.0, -36, 90, {"n": 1, "ln": 11.0, "ship": "cog", "name": "北碼頭"}],
		["fishery", 58, 44, 90, {"racks": 2}],
		["bridge", 81.5, 70, 0, {"ln": 36.0, "w": 7.0, "arch": true, "name": "大石橋"}],
		["farmstead", 112, 54, 180], ["farmstead", 112, 82, 0], ["field", 122, 24, 0, {"w": 20.0, "d": 24.0, "crop": 1}],
		["field", -72, -10, 0, {"w": 24.0, "d": 26.0, "crop": 1}], ["field", -70, -40, 0, {"w": 24.0, "d": 22.0, "crop": 0}], ["farmstead", -78, 20, 90],
	],
	"forest": {"count": 170, "keep_out": 10.0},
	# 街道戰：城外就是貨運碼頭，攻方有一路沿著河岸繞到東邊的碼頭門。守軍主力在大市集的攤位之間，一隊堵住碼頭門進來的街
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(4, 42), "cols": 1, "to": [Vector2(4, 14), Vector2(4, 2)]},
			{"from": Vector2(-24, 42), "cols": 1, "to": [Vector2(-24, 14), Vector2(-10, 13), Vector2(0, 4)]},
			{"from": Vector2(59, 62), "cols": 1, "to": [Vector2(60, 30), Vector2(60, -6), Vector2(46, -10), Vector2(30, -10), Vector2(10, -6)]},
		],
		"lane_order": [0, 1, 2, 0, 0],
		"cav_lane": {"from": Vector2(4, 64), "cols": 1, "to": [Vector2(4, 14), Vector2(4, 2)]},
		"foot": [[Vector2(4, 7), Vector2(4, 26)], [Vector2(-6, 8), Vector2(-16, 16)], [Vector2(38, -10), Vector2(58, -10)],
			[Vector2(12, 6), Vector2(8, 24)], [Vector2(-3, 2), Vector2(0, 20)], [Vector2(28, -10), Vector2(50, -10)], [Vector2(9, -1), Vector2(6, 20)]],
		"arc": [[Vector2(-2, -8), Vector2(2, 16)], [Vector2(8, -8), Vector2(6, 16)], [Vector2(27, -15), Vector2(44, -10)], [Vector2(-9, -3), Vector2(-6, 16)]],
		"cav": [[Vector2(20, -22), Vector2(14, -4)], [Vector2(-14, -20), Vector2(-8, 0)], [Vector2(21, -30), Vector2(20, -12)], [Vector2(-16, -30), Vector2(-14, -12)]],
		"sortie": [Vector2(4, 7)],
		"player": [Vector2(4, 58), Vector2(4, -10)],
	},
}
