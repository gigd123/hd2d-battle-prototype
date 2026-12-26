extends RefCounted
## 鯨岬鎮（海岬貿易城）：伸進海裡的岬角，三面是海。東岸是大港，外面一道彎彎的防波堤；城往西北一路高上去，最高的岬頭點著烽火。
## 依據：Leo 2026-12-25 的據點文案（D 國城鎮 2）；城名、格局暫定。攻城戰只打岬角根部那道牆。

const RECIPE := {
	"id": "d_town_cape", "name": "鯨岬鎮", "kind": "城鎮", "nation": "d", "note": "三面環海，大港、防波堤，城往岬頭高上去",
	"map": 300, "sun": -30.0, "ground": 0.66, "no_flank": [-1.0, 1.0], "yard": 32.0,
	"ring": [Vector2(-40, 46), Vector2(-47, 8), Vector2(-36, -36), Vector2(-2, -53), Vector2(32, -40), Vector2(42, -8), Vector2(43, 46)], "gate": 4.0,
	"open": [1, 2, 3, 4, 5], "towers": {2: null, 3: null, 4: null, 5: null}, "stairs": [0, 0.4], "ladders": 4,
	"waters": [{"poly": [Vector2(-152, 70), Vector2(-84, 66), Vector2(-54, 46), Vector2(-52, 8), Vector2(-41, -41), Vector2(-2, -59), Vector2(36, -45), Vector2(47, -12), Vector2(47, 40), Vector2(62, 58), Vector2(90, 72), Vector2(152, 74), Vector2(152, -152), Vector2(-152, -152)], "depth": 2.6, "soft": 4.0}],
	"baileys": [
		{"poly": [Vector2(-39, -38), Vector2(-2, -56), Vector2(8, -30), Vector2(-6, 8), Vector2(-50, 8)], "h": 4.2, "stairs": [2, 0.55, 6.4], "open": [0, 4]},
		{"poly": [Vector2(-28, -43), Vector2(-2, -56), Vector2(6, -34), Vector2(-22, -26)], "h": 3.4, "y": 4.2, "stairs": [2, 0.62, 5.0], "open": [0]}],
	"scarps": [[[Vector2(-50, 8), Vector2(-39, -38), Vector2(-28, -43.4)], 5.4, 4.2], [[Vector2(-28, -43.4), Vector2(-2, -56), Vector2(5, -38)], 9.0, 7.6]],
	"streets": [["dirt", 7.0, [Vector2(4, 46), Vector2(4, 12), Vector2(14, -6), Vector2(18, -34)]], ["dirt", 7.0, [Vector2(38, 38), Vector2(38, -14), Vector2(28, -36)]], ["dirt", 4.5, [Vector2(4, 11), Vector2(38, 9)]], ["dirt", 4.5, [Vector2(-28, 38), Vector2(-28, 14), Vector2(2, 13)]], ["dirt", 4.5, [Vector2(-4, -10), Vector2(-40, -10)]]],
	"mods": [
		["market", 4, 28, 0, {"w": 23.0, "d": 17.0, "stalls": 8}],
		["row", -10, 28, 90, {"ln": 26.0, "shops": ["mug", "sword"]}], ["row", 18.4, 28, -90, {"ln": 26.0, "shops": ["wheat", "shield"]}], ["row", -32, 27, 90, {"ln": 26.0}],
		["harbor", 47.4, 14, 90, {"n": 4, "gap": 13.0, "ln": 15.0, "ship": "longship", "crane": true, "name": "大港"}],
		["part", 65, -41, -12, {"id": "breakwater", "opt": {"ln": 40.0, "y": 0.0}}], ["part", 87, -22, -72, {"id": "breakwater", "opt": {"ln": 32.0, "y": 0.0}}], ["part", 91.4, -7, 0, {"id": "brazier", "opt": {"y": 1.1}}],
		["part", 78, 2, 80, {"id": "cog", "opt": {"y": -0.5}}], ["part", 96, 30, 40, {"id": "longship", "opt": {"y": -0.5}}], ["part", -84, -30, 150, {"id": "longship", "opt": {"y": -0.5}}],
		["fishery", 26, -27, 0, {"racks": 3}], ["barn", 24, 2, 0],
		["lord", -27, -8, 0, {"name": "領主長屋"}],
		["row", -28, 0, 180, {"ln": 26.0}], ["row", 32.6, 26, 90, {"ln": 28.0}], ["row", 17.5, -12, 0, {"ln": 12.0}], ["beacon", -7, -42.5, 0, {"h": 5.0}],
	],
	"forest": {"count": 110, "keep_out": 8.0},
	# 街道戰：三面環海的岬角。盾牆堵在港口街上，弓兵站在西邊的岬角高台，從側面往港口射
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(4, 39), "cols": 1, "to": [Vector2(10, 27), Vector2(6, 12), Vector2(10, 0), Vector2(12, -12)]},
			{"from": Vector2(-24, 39), "cols": 1, "to": [Vector2(-24, 12), Vector2(0, 12), Vector2(8, 3), Vector2(12, -12)]},
			{"from": Vector2(37, 40), "cols": 1, "to": [Vector2(37, 20), Vector2(37, 6), Vector2(36, -6), Vector2(20, -10)]},
		],
		"lane_order": [0, 1, 2, 0, 1],
		"cav_lane": {"from": Vector2(4, 62), "cols": 1, "to": [Vector2(10, 27), Vector2(6, 12), Vector2(10, 0), Vector2(12, -12)]},
		"foot": [[Vector2(8, 5), Vector2(6, 24)], [Vector2(37, 3), Vector2(37, 24)], [Vector2(12, 0), Vector2(8, 20)],
			[Vector2(2, 11), Vector2(-16, 12)], [Vector2(14, -7), Vector2(10, 14)], [Vector2(35, -6), Vector2(37, 14)], [Vector2(22, -9), Vector2(30, 8)]],
		"arc": [[Vector2(-9, 2), Vector2(4, 16)], [Vector2(-6, -4), Vector2(8, 12)], [Vector2(0, -19), Vector2(14, 0)], [Vector2(1.5, -24), Vector2(16, -4)]],
		"cav": [[Vector2(10, -20), Vector2(12, 0)], [Vector2(36, -16), Vector2(36, 2)], [Vector2(15, -27), Vector2(14, -8)], [Vector2(25, -34), Vector2(24, -14)]],
		"sortie": [Vector2(8, 5)],
		"player": [Vector2(4, 56), Vector2(12, -5)],
	},
}
