extends RefCounted
## 白帆港（白帆漁港城）：城沿著平緩海灣彎成一彎，靠海是石碼頭、魚市和漁民小屋，灣口防波堤頭立著燈塔。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（A 國城鎮「白帆漁港城」）；城名、格局暫定。

const RECIPE := {
	"id": "a_town_port", "name": "白帆港", "kind": "城鎮", "nation": "a", "note": "海灣漁港，魚市、石碼頭、燈塔",
	"map": 310, "sun": -28.0, "ground": 0.62, "no_flank": [-1.0, 1.0], "yard": 32.0,
	"ring": [Vector2(-48, 50), Vector2(-66, 18), Vector2(-70, -26), Vector2(66, -30), Vector2(64, 16), Vector2(46, 50)], "gate": -2.0,
	"open": [2], "towers": {2: {"r": 3.0, "h": 10.0}, 3: {"r": 3.0, "h": 10.0}}, "mid_towers": [[0, 0.5]], "side_gates": [[3, 0.5, true, "東門"]], "stairs": [4, 0.5], "ladders": 4,
	"waters": [{"poly": [Vector2(-160, -20), Vector2(-112, -30), Vector2(-78, -36), Vector2(-52, -26), Vector2(-26, -19), Vector2(4, -17), Vector2(34, -22), Vector2(58, -32), Vector2(74, -42), Vector2(98, -58), Vector2(124, -62), Vector2(160, -56), Vector2(160, -160), Vector2(-160, -160)], "depth": 2.4, "soft": 4.0}],
	"streets": [["main", 7.0, [Vector2(-2, 50), Vector2(-2, 12), Vector2(0, -8)]], ["pave", 6.0, [Vector2(-66, -26), Vector2(-46, -17), Vector2(-22, -10), Vector2(4, -8), Vector2(32, -13), Vector2(56, -23)]], ["dirt", 4.4, [Vector2(-56, 12), Vector2(56, 10)]], ["dirt", 4.4, [Vector2(28, 44), Vector2(28, 10), Vector2(28, -10)]], ["dirt", 4.4, [Vector2(-32, 42), Vector2(-34, 10), Vector2(-34, -10)]], ["dirt", 5.0, [Vector2(65, -7), Vector2(90, -20), Vector2(112, -16), Vector2(150, 10)]]],
	"mods": [
		["market", -2, 29, 0, {"w": 23.0, "d": 17.0, "stalls": 6}],
		["row", -17, 32, 90, {"ln": 26.0, "shops": ["mug", "sword"]}], ["row", 13, 32, -90, {"ln": 26.0, "shops": ["wheat", "shield"]}], ["row", -37, 29, 90, {"ln": 24.0, "shops": ["mug"]}], ["row", 33, 28, -90, {"ln": 26.0}],
		["row", -47, 4, 0, {"ln": 18.0}], ["lord", -14, 7, 0, {"opt": {"w": 16.0, "d": 9.0}, "name": "港務大廳"}], ["row", 14, 6, 0, {"ln": 18.0}], ["row", 45, 4, 0, {"ln": 20.0}],
		["fishery", -52, -10, 0, {"racks": 3, "name": "魚市場"}], ["fishery", 46, -12, 0, {"racks": 3, "name": "曬網場"}],
		["harbor", -4, -17, 180, {"n": 4, "gap": 13.0, "ln": 15.0, "ship": "cog", "crane": true, "name": "石碼頭"}],
		["part", 88, -72, -65, {"id": "breakwater", "opt": {"ln": 42.0, "y": 0.0}}], ["lighthouse", 84, -44, 0, {"h": 16.0}],
		["part", 48, -62, 40, {"id": "cog", "opt": {"y": -0.5}}], ["part", -52, -66, -30, {"id": "cog", "opt": {"y": -0.5}}], ["part", -30, -88, 20, {"id": "boat", "opt": {"y": -0.35}}], ["part", 18, -56, 70, {"id": "boat", "opt": {"y": -0.35}}],
		["farmstead", 92, 2, 0], ["farmstead", 116, -2, 0], ["farmstead", 104, 34, 180], ["dock", 112, -57, 180, {"ln": 8.0}],
	],
	"forest": {"count": 130, "keep_out": 9.0},
	# 街道戰：前半城不守，全部退到碼頭。海邊一排大倉庫只留三個開口通碼頭，一個開口堵一隊，騎兵沿著碼頭來回補
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(-2, 42), "cols": 1, "to": [Vector2(4, 29), Vector2(-1, 12), Vector2(0, -2), Vector2(0, -12)]},
			{"from": Vector2(-32, 42), "cols": 1, "to": [Vector2(-32, 14), Vector2(-31, 0), Vector2(-31, -12)]},
			{"from": Vector2(28, 42), "cols": 1, "to": [Vector2(28, 14), Vector2(30, 0), Vector2(30, -12)]},
		],
		"lane_order": [0, 1, 2, 0, 1],
		"cav_lane": {"from": Vector2(-2, 64), "cols": 1, "to": [Vector2(4, 29), Vector2(-1, 12), Vector2(0, -2), Vector2(0, -12)]},
		"foot": [[Vector2(0, -9), Vector2(0, 10)], [Vector2(-31, -8), Vector2(-31, 12)], [Vector2(30, -8), Vector2(29, 12)],
			[Vector2(-7, -12), Vector2(0, 2)], [Vector2(8, -12), Vector2(0, 2)], [Vector2(-26, -13), Vector2(-31, 2)], [Vector2(24, -13), Vector2(30, 2)]],
		"arc": [[Vector2(2, -15), Vector2(0, 10)], [Vector2(-10, -15), Vector2(-2, 4)], [Vector2(-36, -12), Vector2(-32, 10)], [Vector2(35, -12), Vector2(30, 10)]],
		"cav": [[Vector2(16, -15), Vector2(2, -8)], [Vector2(-18, -15), Vector2(-3, -8)], [Vector2(44, -21), Vector2(31, -8)], [Vector2(-44, -19), Vector2(-32, -8)]],
		"sortie": [Vector2(0, -9)],
		"player": [Vector2(-2, 58), Vector2(0, -15)],
	},
}
