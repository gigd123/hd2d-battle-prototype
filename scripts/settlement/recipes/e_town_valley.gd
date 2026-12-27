extends RefCounted
## 谷口鎮（艾森哈特東北谷口，山谷世襲城）：城塞住谷口，正面城牆兩端直接頂著山壁。城小，但市集、大廳、兵營、鍛造場、糧倉樣樣齊；後門進去是肥沃的山谷，沿小溪是田、果園和農家。
## 依據：Leo 2026-12-25 的據點文案（E 國城鎮 2），以及同日決定：守谷口的據點城牆兩側接山壁、E 國城牆約是其他國家的 1.2 倍高。E 國方向還沒定案，城名、格局暫定。

const RECIPE := {
	"id": "e_town_valley", "name": "谷口鎮", "kind": "城鎮", "nation": "e", "note": "守東北谷口，城牆接山壁，城後是山谷農田",
	"map": 290, "sun": -38.0, "ground": 0.62, "yard": 32.0,
	"ring": [Vector2(-34, 42), Vector2(-42, 8), Vector2(-32, -34), Vector2(6, -46), Vector2(38, -32), Vector2(44, 8), Vector2(36, 42)], "gate": 2.0,
	"towers": {1: null, 2: null, 4: null, 5: null}, "crags": [0, 1, 4, 5], "crag_h": Vector2(12, 16), "stairs": [3, 0.5], "ladders": 3, "side_gates": [[2, 0.23, true, "谷內門"]],
	"slopes": [{"dir": Vector2(-1, 0), "from": 24.0, "to": 86.0, "h": 52.0, "fade": Vector2(33, 44), "back": Vector2(-34, -84)}, {"dir": Vector2(1, 0), "from": 26.0, "to": 88.0, "h": 54.0, "fade": Vector2(33, 44), "back": Vector2(-34, -84)},
		{"dir": Vector2(-1, 0), "from": 82.0, "to": 138.0, "h": 48.0, "fade": Vector2(33, 44)}, {"dir": Vector2(1, 0), "from": 82.0, "to": 138.0, "h": 50.0, "fade": Vector2(33, 44)}],
	"stream": {"w": 7.0, "depth": 1.1, "pts": [Vector2(74, -147), Vector2(56, -108), Vector2(28, -80), Vector2(-20, -76), Vector2(-52, -90), Vector2(-66, -147)]},
	"streets": [["main", 7.0, [Vector2(2, 42), Vector2(2, 8), Vector2(0, -8)]], ["main", 4.4, [Vector2(-34, 4), Vector2(36, 4)]], ["dirt", 4.4, [Vector2(-20.5, 32), Vector2(-20.5, 4), Vector2(-24, -26), Vector2(-23.5, -37)]],
		["dirt", 4.6, [Vector2(-23.5, -37), Vector2(-26, -60), Vector2(-26, -98), Vector2(-14, -147)]], ["dirt", 3.6, [Vector2(-25, -56), Vector2(20, -62), Vector2(48, -66)]]],
	"mods": [
		["market", 2, 24, 0, {"w": 22.0, "d": 16.0, "stalls": 4}],
		["row", -12, 25, 90, {"ln": 25.0, "shops": ["sword", "wheat"]}], ["row", 16, 25, -90, {"ln": 25.0, "shops": ["shield", "mug"]}],
		["row", -25, 21, 90, {"ln": 22.0}], ["barracks", 29, 21, -90], ["lord", 0, -11, 0], ["stable", -26, 0, 90, {"stalls": 3}], ["smithy", 26, -4, 0], ["barn", 23, -20, 0], ["row", 1, -31, 0, {"ln": 24.0}], ["training", -16.5, -19, 0, {"w": 8.0, "d": 9.0}],
		["bridge", -26, -77.5, 90, {"ln": 12.0, "w": 5.0, "arch": true, "name": "石橋"}],
		["farmstead", 0, -108, 0, {"v": 0}], ["farmstead", 56, -76, -90, {"v": 1}], ["farmstead", -44, -64, 90, {"v": 0}], ["field", 30, -107, 0, {"w": 18.0, "d": 22.0, "crop": 1}], ["field", -40, -112, 0, {"w": 16.0, "d": 20.0, "crop": 0}], ["orchard", 26, -55, 0, {"w": 18.0, "d": 7.0}],
		["crag", -44, 44.5, 6, {"ln": 15.0, "h": 20.0}], ["crag", -56, 47.5, 6, {"ln": 16.0, "h": 30.0}], ["crag", -70, 46.5, -4, {"ln": 18.0, "h": 38.0}], ["crag", -86, 49.5, 6, {"ln": 20.0, "h": 44.0}], ["crag", -104, 47.5, 6, {"ln": 22.0, "h": 46.0}],
		["crag", 48, 44.5, -6, {"ln": 15.0, "h": 20.0}], ["crag", 60, 47.5, -6, {"ln": 16.0, "h": 30.0}], ["crag", 74, 46.5, 4, {"ln": 18.0, "h": 38.0}], ["crag", 90, 49.5, -6, {"ln": 20.0, "h": 44.0}], ["crag", 108, 47.5, -6, {"ln": 22.0, "h": 46.0}],
	],
	"forest": {"count": 260, "keep_out": 9.0},
	# 街道戰：山壁夾著的小城，三條平行的窄街都通到大廳前的橫街。重裝步兵一條街口堵一隊，打不過就從後門退進山谷
	"raid": {
		"clear": Rect2(-60, -24, 66, 48),
		"lanes": [
			{"from": Vector2(2, 37), "cols": 1, "to": [Vector2(8, 24), Vector2(3, 7), Vector2(1, -5)]},
			{"from": Vector2(-22, 36), "cols": 1, "to": [Vector2(-22, 16), Vector2(-20, 4), Vector2(-3, 0)]},
			{"from": Vector2(26, 36), "cols": 1, "to": [Vector2(24.5, 22), Vector2(25, 6), Vector2(6, 2)]},
		],
		"lane_order": [0, 1, 2, 0, 0],
		"cav_lane": {"from": Vector2(2, 60), "cols": 1, "to": [Vector2(8, 24), Vector2(3, 7), Vector2(1, -5)]},
		"foot": [[Vector2(2, 6), Vector2(4, 24)], [Vector2(-20, 4), Vector2(-22, 20)], [Vector2(24, 5), Vector2(25, 20)],
			[Vector2(-4, 1), Vector2(0, 20)], [Vector2(8, 1), Vector2(6, 20)], [Vector2(-12, 0), Vector2(-18, 12)], [Vector2(15, 1), Vector2(22, 12)]],
		"arc": [[Vector2(1, -6), Vector2(3, 20)], [Vector2(-5, -5), Vector2(-2, 20)], [Vector2(8, -6), Vector2(8, 20)], [Vector2(13, -5), Vector2(10, 20)]],
		"cav": [[Vector2(-24, -14), Vector2(-20, 0)], [Vector2(13, -13), Vector2(12, 2)], [Vector2(-26, -26), Vector2(-22, -6)], [Vector2(13, -26), Vector2(13, -8)]],
		"sortie": [Vector2(2, 2)],
		"player": [Vector2(2, 54), Vector2(2, -8)],
	},
}
