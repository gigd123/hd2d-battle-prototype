extends RefCounted
## 鐘丘城（修院丘城）：圓圓的山丘，鎮繞著丘腳圍一圈，石階往上兩層，丘頂是修道院、迴廊園子和果樹。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "a_town_abbey", "name": "鐘丘城", "kind": "城鎮", "nation": "a", "note": "圓丘上的修院，城鎮繞著丘腳圍一圈",
	"map": 290, "mound": 3.0, "sun": -40.0, "ground": 0.45, "yard": 30.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-36, 50), Vector2(-54, 26), Vector2(-58, -6), Vector2(-44, -38), Vector2(-14, -56), Vector2(18, -56), Vector2(46, -36), Vector2(58, -4), Vector2(54, 28), Vector2(38, 50)], "gate": 0.0,
	"towers": {1: null, 3: null, 6: null, 8: null}, "stairs": [0, 0.5], "ladders": 4,
	"baileys": [{"poly": [Vector2(-34, -4), Vector2(-28, -28), Vector2(-10, -42), Vector2(14, -42), Vector2(30, -28), Vector2(35, -4), Vector2(24, 9), Vector2(-23, 9)], "h": 3.0, "stairs": [6, 0.5, 8.0]},
		{"poly": [Vector2(-24, -12), Vector2(-18, -29), Vector2(-6, -37), Vector2(10, -37), Vector2(20, -29), Vector2(25, -12)], "h": 3.0, "y": 3.0, "stairs": [5, 0.5, 6.6]}],
	"streets": [["main", 7.0, [Vector2(0, 50), Vector2(0, 16)]], ["main", 4.6, [Vector2(-24, 20), Vector2(-43, 2), Vector2(-42, -22), Vector2(-14, -49), Vector2(18, -49), Vector2(42, -22), Vector2(45, 2), Vector2(26, 20), Vector2(-24, 20)]]],
	"mods": [
		["market", 0, 33, 0, {"w": 23.0, "d": 14.0, "stalls": 6}], ["row", -14, 34, 90, {"ln": 24.0, "shops": ["mug", "wheat"], "deep": 9.0}], ["row", 14, 34, -90, {"ln": 24.0, "shops": ["sword", "shield"], "deep": 9.0}],
		["row", -45, 2, 90, {"ln": 26.0, "deep": 8.0}], ["row", 45.5, 2, -90, {"ln": 26.0, "deep": 8.0}],
		["office", 0, -24, 0, {"name": "修道院", "opt": {"w": 18.0, "d": 9.0}}], ["orchard", -27, -8, 0, {"w": 8.0, "d": 12.0}], ["orchard", 28, -8, 0, {"w": 8.0, "d": 12.0}], ["part", -14, 3, 0, {"id": "well"}],
		["manor", -92, 10, 90], ["field", -96, -24, 0, {"w": 26.0, "d": 22.0}], ["windmill", 88, -20, -90], ["field", 96, 16, 0, {"w": 24.0, "d": 24.0, "crop": 1}],
	],
	"forest": {"count": 150, "keep_out": 9.0},
	# 街道戰：全鎮繞著一座丘，上丘只有正面一道石階。步兵守在石階頂，弓兵分站兩層平台往下射，騎兵躲在丘腳環路的兩側
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(0, 42), "cols": 1, "to": [Vector2(6, 33), Vector2(1, 20), Vector2(0.5, 10), Vector2(0.5, -2)]},
			{"from": Vector2(-30, 42), "cols": 1, "to": [Vector2(-30, 24), Vector2(-20, 19), Vector2(-2, 18), Vector2(0.5, 10), Vector2(0.5, -2)]},
			{"from": Vector2(30, 42), "cols": 1, "to": [Vector2(30, 24), Vector2(20, 19), Vector2(3, 18), Vector2(0.5, 10), Vector2(0.5, -2)]},
		],
		"lane_order": [0, 1, 2, 0, 1],
		"cav_lane": {"from": Vector2(0, 64), "cols": 1, "to": [Vector2(6, 33), Vector2(1, 20), Vector2(0.5, 10), Vector2(0.5, -2)]},
		"foot": [[Vector2(0.5, -2), Vector2(0.5, 18)], [Vector2(-7, -1), Vector2(0, 14)], [Vector2(8, -1), Vector2(1, 14)],
			[Vector2(0.5, -6), Vector2(0.5, 18)], [Vector2(-14, 0), Vector2(0, 14)], [Vector2(15, 0), Vector2(1, 14)], [Vector2(0.5, -16), Vector2(0.5, 10)]],
		"arc": [[Vector2(-12, 4.5), Vector2(-6, 24)], [Vector2(13, 4.5), Vector2(7, 24)], [Vector2(-9, -14), Vector2(-3, 18)], [Vector2(10, -14), Vector2(4, 18)]],
		"cav": [[Vector2(-29, 14), Vector2(-6, 18)], [Vector2(30, 14), Vector2(8, 18)], [Vector2(-37, 6), Vector2(-24, 18)], [Vector2(38, 6), Vector2(26, 18)]],
		"sortie": [Vector2(0.5, -2)],
		"player": [Vector2(0, 58), Vector2(0.5, -5)],
	},
}
