extends RefCounted
## 暖泉鎮（溫泉谷鎮）：雪山圍著的地熱山谷，鎮裡到處是冒煙的熱泉。谷底是木造大浴場，石屋沿著山坡，商隊在這裡過冬休息。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（C 國城鎮「溫泉谷鎮」）；城名、格局暫定。

const RECIPE := {
	"id": "c_town_spring", "name": "暖泉鎮", "kind": "城鎮", "nation": "c", "note": "雪山裡的地熱山谷，溫泉浴場冒著煙",
	"map": 300, "sun": -34.0, "ground": 0.6, "yard": 31.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-40, 50), Vector2(-52, 14), Vector2(-50, -30), Vector2(-26, -58), Vector2(24, -60), Vector2(50, -32), Vector2(54, 12), Vector2(42, 50)], "gate": 0.0,
	"towers": {1: null, 2: null, 3: null, 4: null, 5: null, 6: null}, "crags": [1, 2, 3, 4, 5], "crag_h": Vector2(10, 15), "stairs": [0, 0.42], "ladders": 4,
	"slopes": [{"dir": Vector2(-1, 0), "from": 48.0, "to": 122.0, "h": 58.0, "fade": Vector2(44, 84)}, {"dir": Vector2(1, 0), "from": 50.0, "to": 122.0, "h": 58.0, "fade": Vector2(44, 84)}, {"dir": Vector2(0, -1), "from": 54.0, "to": 132.0, "h": 60.0}],
	"streets": [["main", 6.4, [Vector2(0, 50), Vector2(0, 8)]], ["main", 5.0, [Vector2(-38, 10), Vector2(42, 10)]], ["main", 4.6, [Vector2(-27, 10), Vector2(-29, -36), Vector2(28, -38), Vector2(30, 10)]]],
	"mods": [
		["market", 0, 33, 0, {"w": 23.0, "d": 16.0, "stalls": 6}], ["row", -14, 33, 90, {"ln": 26.0, "shops": ["mug", "wheat"]}], ["row", 14, 33, -90, {"ln": 26.0, "shops": ["mug", "sword"]}], ["row", -28, 33, 90, {"ln": 22.0, "deep": 7.0}], ["row", 29, 33, -90, {"ln": 22.0, "deep": 7.0}],
		["springs", -8, -1, 0, {"name": "大溫泉"}], ["lord", 1, -15, 0, {"name": "木造大浴場", "door": "", "opt": {"w": 20.0, "d": 11.0}}], ["springs", 6, -49, 0, {"name": "谷底熱泉"}],
		["row", -34, -16, 90, {"ln": 30.0, "deep": 9.0}], ["row", 35, -16, -90, {"ln": 30.0, "deep": 9.0}], ["office", -20, -40, 0, {"name": "鎮長石屋", "opt": {"w": 10.0, "d": 7.0}}],
		["part", 17, 1, 0, {"id": "spring", "opt": {"rx": 4.2, "rz": 3.0}}], ["stable", 66, 58, -90, {"stalls": 3, "name": "商隊牲口棚"}], ["part", 22, 3, 0, {"id": "well"}],
		["tents", 66, 76, -90, {"nx": 2, "ny": 2, "name": "商隊營地"}], ["springs", -70, 78, 20, {"name": "谷口野泉"}], ["hunters", -58, 104, 180],
	],
	"forest": {"count": 260, "keep_out": 8.0},
	# 街道戰：溫泉谷裡的小鎮，中間兩棟長屋擋住直路。步兵守長屋的東西兩側，騎兵在大廳後面，看哪一邊撐不住就從那邊衝出去
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(0, 42), "cols": 1, "to": [Vector2(0, 18), Vector2(8, 8), Vector2(10, -8)]},
			{"from": Vector2(-25.5, 42), "cols": 1, "to": [Vector2(-25.5, 16), Vector2(-26, 2), Vector2(-26, -10), Vector2(-10, -14)]},
			{"from": Vector2(26, 42), "cols": 1, "to": [Vector2(26, 16), Vector2(27, 2), Vector2(26, -10), Vector2(12, -17)]},
		],
		"lane_order": [0, 1, 2, 0, 2],
		"cav_lane": {"from": Vector2(0, 64), "cols": 1, "to": [Vector2(0, 18), Vector2(8, 8), Vector2(10, -8)]},
		"foot": [[Vector2(9, -5), Vector2(8, 18)], [Vector2(-26, -4), Vector2(-26, 16)], [Vector2(27, -6), Vector2(26, 16)],
			[Vector2(17, -7), Vector2(14, 16)], [Vector2(-24, -10), Vector2(-26, 8)], [Vector2(6, -11), Vector2(8, 8)], [Vector2(20, -13), Vector2(20, 8)]],
		"arc": [[Vector2(4, -13), Vector2(7, 10)], [Vector2(13, -13), Vector2(12, 10)], [Vector2(-20, -14), Vector2(-25, 6)], [Vector2(28, -13), Vector2(26, 8)]],
		"cav": [[Vector2(20, -26), Vector2(14, -8)], [Vector2(-20, -26), Vector2(-24, -8)], [Vector2(22, -36), Vector2(20, -16)], [Vector2(-24, -36), Vector2(-24, -16)]],
		"sortie": [Vector2(9, -5)],
		"player": [Vector2(0, 58), Vector2(2, -15)],
	},
}
