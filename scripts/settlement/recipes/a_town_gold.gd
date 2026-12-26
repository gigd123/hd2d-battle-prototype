extends RefCounted
## 金穗城（王國大平原城）：平原正中央的糧食與交易中心。八角城牆，城外四面是麥田、菜田、風車與莊園。
## 依據：Leo 2026-12-25 的據點文案（A 國城鎮 1）；城名、格局暫定。

const RECIPE := {
	"id": "a_town_gold", "name": "金穗城", "kind": "城鎮", "nation": "a", "note": "平原上的糧倉，城外是麥田、風車、莊園",
	"map": 300, "sun": -34.0, "ground": 0.6, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-46, 46), Vector2(-58, 18), Vector2(-58, -18), Vector2(-40, -50), Vector2(40, -50), Vector2(58, -18), Vector2(58, 18), Vector2(46, 46)], "gate": 0.0,
	"towers": {0: {"flag": true}, 7: {"flag": true}}, "side_gates": [[3, 0.5], [5, 0.5]], "stairs": [1, 0.45], "ladders": 4,
	"streets": [["main", 8.0, [Vector2(0, 46), Vector2(0, -8)]], ["main", 5.0, [Vector2(-28, 4), Vector2(28, 4)]], ["main", 5.0, [Vector2(27, 2), Vector2(58, 0)]],
		["dirt", 4.4, [Vector2(-27, 34), Vector2(-27, -34), Vector2(27, -34), Vector2(27, 34)]], ["dirt", 4.0, [Vector2(-43, 20), Vector2(-43, -18), Vector2(-30, -32)]], ["dirt", 4.0, [Vector2(43, 20), Vector2(43, -18), Vector2(30, -32)]],
		["dirt", 5.0, [Vector2(58, 0), Vector2(74, 0), Vector2(100, -8), Vector2(152, -10)]], ["dirt", 4.0, [Vector2(-10, 62), Vector2(-66, 48), Vector2(-74, 0), Vector2(-66, -60), Vector2(0, -61), Vector2(68, -56), Vector2(74, 0), Vector2(66, 48), Vector2(-4, 62)]]],
	"mods": [
		["market", 0, 25, 0, {"w": 26.0, "d": 22.0, "stalls": 8}],
		["row", -15, 25, 90, {"ln": 32.0, "shops": ["wheat", "sword"]}], ["row", 15, 25, -90, {"ln": 32.0, "shops": ["wheat", "mug"]}],
		["row", -15, -5, 0, {"ln": 18.0}], ["row", 16, -5, 0, {"ln": 18.0, "shops": ["shield"]}],
		["row", -31, 12, 90, {"ln": 34.0}], ["row", 31, 20, -90, {"ln": 22.0, "shops": ["horseshoe"]}],
		["row", -46, 0, 90, {"ln": 32.0}], ["stable", 46, -14, -90, {"stalls": 4}],
		["lord", 0, -13, 0], ["row", -31, -16, 90, {"ln": 16.0, "deep": 8.0}], ["barn", 33, -18, -90],
		["barn", -16, -37.5, 0], ["barn", 14, -37.5, 0],
		["windmill", -84, -40, 60], ["windmill", 86, -44, -50], ["windmill", 82, 34, -60],
		["manor", -104, 24, 90], ["manor", 100, 14, -90], ["manor", -34, -92, 0],
		["field", -88, 6, 0, {"w": 22.0, "d": 22.0, "crop": 1}], ["field", -86, -18, 0, {"w": 20.0, "d": 18.0, "crop": 0}], ["field", -84, 58, 0, {"w": 26.0, "d": 20.0, "crop": 1}],
		["field", 92, -22, 0, {"w": 26.0, "d": 16.0, "crop": 1}], ["field", 88, 58, 0, {"w": 28.0, "d": 22.0, "crop": 1}],
		["field", -6, -78, 0, {"w": 26.0, "d": 20.0, "crop": 1}], ["field", 24, -78, 0, {"w": 26.0, "d": 20.0, "crop": 0}], ["field", 54, -80, 0, {"w": 24.0, "d": 20.0, "crop": 1}], ["field", -68, -80, 0, {"w": 26.0, "d": 22.0, "crop": 1}],
		["field", -38, 76, 0, {"w": 30.0, "d": 20.0, "crop": 1}], ["field", 28, 76, 0, {"w": 34.0, "d": 20.0, "crop": 1}],
		["orchard", 104, 40, 0, {"w": 16.0, "d": 10.0}], ["orchard", -110, -8, 0, {"w": 14.0, "d": 16.0}],
	],
	"forest": {"count": 90, "keep_out": 6.0},
	# 街道戰：平原上的大城，街又寬又直。步兵在糧倉前的廣場排成一線，騎兵藏在東邊大路和西邊巷子，等敵人進廣場再從兩頭衝
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(0, 40), "cols": 1, "to": [Vector2(6, 25), Vector2(0, 12), Vector2(0, 2)]},
			{"from": Vector2(-28, 40), "cols": 1, "to": [Vector2(-28, 24), Vector2(-27, 8), Vector2(-8, 3)]},
			{"from": Vector2(28, 40), "cols": 1, "to": [Vector2(28, 24), Vector2(27, 8), Vector2(8, 3)]},
		],
		"lane_order": [0, 1, 2, 0, 0],
		"cav_lane": {"from": Vector2(0, 64), "cols": 1, "to": [Vector2(6, 25), Vector2(0, 12), Vector2(0, 2)]},
		"foot": [[Vector2(0, 3), Vector2(0, 24)], [Vector2(-9, 3), Vector2(-6, 24)], [Vector2(9, 3), Vector2(6, 24)],
			[Vector2(-18, 3), Vector2(-26, 20)], [Vector2(18, 3), Vector2(26, 20)], [Vector2(0, -2), Vector2(0, 20)], [Vector2(-9, -2), Vector2(-6, 20)]],
		"arc": [[Vector2(0, -8), Vector2(0, 20)], [Vector2(6, -8), Vector2(6, 20)], [Vector2(-3, -10), Vector2(-6, 20)], [Vector2(4, -13), Vector2(4, 20)]],
		"cav": [[Vector2(38, 0), Vector2(26, 4)], [Vector2(-28, -10), Vector2(-26, 4)], [Vector2(46, 0), Vector2(30, 3)], [Vector2(-28, -18), Vector2(-28, 0)]],
		"sortie": [Vector2(0, 3)],
		"player": [Vector2(0, 58), Vector2(2, -5)],
	},
}
