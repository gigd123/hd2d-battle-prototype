extends RefCounted
## 百橋城（運河水運城）：兩條運河在城裡交會，河道穿城牆進出；石橋連著各區，岸邊都是貨運碼頭和大倉庫。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（B 國城鎮「運河水運城」）；城名、格局暫定。

const RECIPE := {
	"id": "b_town_canal", "name": "百橋城", "kind": "城鎮", "nation": "b", "note": "運河穿城，石橋、碼頭、大倉庫",
	"map": 310, "sun": -36.0, "ground": 0.5, "yard": 32.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-56, 50), Vector2(-62, 20), Vector2(-62, 7), Vector2(-62, -9), Vector2(-60, -58), Vector2(9, -60), Vector2(25, -60), Vector2(60, -58), Vector2(64, -9), Vector2(64, 7), Vector2(62, 20), Vector2(56, 50)], "gate": -2.0,
	"open": [2, 5, 8], "towers": {1: null, 2: {"h": 10.4, "top": "pav"}, 3: {"h": 10.4, "top": "pav"}, 5: {"h": 10.4, "top": "pav"}, 6: {"h": 10.4, "top": "pav"}, 8: {"h": 10.4, "top": "pav"}, 9: {"h": 10.4, "top": "pav"}, 10: null}, "stairs": [0, 0.5], "ladders": 4,
	"waters": [{"poly": [Vector2(-160, 5), Vector2(160, 5), Vector2(160, -7), Vector2(-160, -7)], "depth": 1.2, "soft": 1.8}, {"poly": [Vector2(11.5, -2), Vector2(22.5, -2), Vector2(22.5, -160), Vector2(11.5, -160)], "depth": 1.2, "soft": 1.8}],
	"streets": [["main", 8.0, [Vector2(-2, 50), Vector2(-2, -46)]], ["main", 5.0, [Vector2(-54, 10), Vector2(56, 10)]], ["main", 5.0, [Vector2(-54, -12), Vector2(8, -12)]], ["main", 5.0, [Vector2(26, -12), Vector2(58, -12)]], ["main", 5.0, [Vector2(-36, 40), Vector2(-36, -50)]], ["main", 5.0, [Vector2(40, 40), Vector2(40, -50)]], ["main", 5.0, [Vector2(-36, -34), Vector2(40, -34)]]],
	"mods": [
		["market", -2, 32, 0, {"w": 23.0, "d": 16.0, "stalls": 8, "mid": "none"}], ["row", -17, 33, 90, {"ln": 23.0, "shops": ["mug", "sword"]}], ["row", 13, 33, -90, {"ln": 26.0, "shops": ["wheat", "shield"]}], ["row", -40, 32, 90, {"ln": 26.0, "deep": 8.0}], ["row", 45, 32, -90, {"ln": 26.0, "deep": 8.0}],
		["part", -2, -1, 90, {"id": "bridge", "opt": {"ln": 15.0, "w": 7.0, "y": 0.0, "arch": true}}], ["part", -36, -1, 90, {"id": "bridge", "opt": {"ln": 15.0, "w": 4.6, "y": 0.0, "arch": true}}], ["part", 40, -1, 90, {"id": "bridge", "opt": {"ln": 15.0, "w": 4.6, "y": 0.0, "arch": true}}], ["part", 17, -34, 0, {"id": "bridge", "opt": {"ln": 14.0, "w": 5.0, "y": 0.0, "arch": true}}],
		["office", -17, -18, 0, {"name": "漕運司", "opt": {"w": 15.0, "d": 8.0}}], ["barn", -48, -20, 90, {"name": "漕糧大倉"}], ["barn", -48, -38, 90, {"name": "漕糧大倉"}], ["barn", 50, -20, -90, {"name": "貨倉"}], ["barn", 50, -38, -90, {"name": "貨倉"}], ["barn", 30.5, -20, -90, {"name": "貨倉"}],
		["row", -18, -39, 0, {"ln": 26.0, "deep": 14.0}], ["row", 32, -50, 0, {"ln": 12.0, "deep": 6.0}],
		["part", -18, 1.6, 90, {"id": "cog", "opt": {"y": -0.5}}], ["part", 18, 1.0, 90, {"id": "cog", "opt": {"y": -0.5}}], ["part", 56, 1.0, 90, {"id": "cog", "opt": {"y": -0.5}}], ["part", 17, -20, 0, {"id": "boat", "opt": {"y": -0.35}}], ["part", 17, -48, 0, {"id": "cog", "opt": {"y": -0.5}}], ["part", -90, -1, 90, {"id": "cog", "opt": {"y": -0.5}}], ["part", 96, -1, 90, {"id": "cog", "opt": {"y": -0.5}}],
		["part", -26, 7.4, 0, {"id": "crane"}], ["part", 28, 7.4, 0, {"id": "crane"}], ["part", 8.6, -24, 0, {"id": "clutter", "opt": {"n": 6}}], ["part", 26.5, -40, 0, {"id": "clutter", "opt": {"n": 6}}], ["part", -20, 7.6, 0, {"id": "clutter", "opt": {"n": 6}}], ["part", 34, 8.0, 0, {"id": "clutter", "opt": {"n": 5}}],
		["farmstead", -92, 24, 0], ["farmstead", 94, -24, 180], ["field", -92, -34, 0, {"w": 30.0, "d": 30.0, "paddy": true}], ["field", 96, -56, 0, {"w": 30.0, "d": 26.0, "paddy": true}],
	],
	"places": [["運河碼頭", -22, 8.4, ""]],
	"forest": {"count": 170, "keep_out": 9.0},
	# 街道戰：三座橋。守軍退到運河北岸堵橋頭，弓兵隔著河射；涉水過得去，但走得很慢。東橋過去還要再過一座橋才到主街
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true, "deep": true,
		"lanes": [
			{"from": Vector2(-2, 42), "cols": 1, "to": [Vector2(-2, 12), Vector2(-2, -12), Vector2(-2, -28)]},
			{"from": Vector2(-34, 40), "cols": 1, "to": [Vector2(-36, 10), Vector2(-36, -12), Vector2(-16, -10), Vector2(-3, -14)]},
			{"from": Vector2(39, 40), "cols": 1, "to": [Vector2(40, 10), Vector2(40, -14), Vector2(41, -34), Vector2(0, -34)]},
		],
		"lane_order": [0, 1, 2, 0, 1],
		"cav_lane": {"from": Vector2(-2, 64), "cols": 1, "to": [Vector2(-2, 12), Vector2(-2, -12), Vector2(-2, -28)]},
		"foot": [[Vector2(-2, -12), Vector2(-2, 10)], [Vector2(-36, -13), Vector2(-36, 10)], [Vector2(40, -13), Vector2(40, 10)],
			[Vector2(-2, -18), Vector2(-2, 10)], [Vector2(-29, -12), Vector2(-36, 6)], [Vector2(6, -14), Vector2(-2, 4)], [Vector2(27, -34), Vector2(40, -20)]],
		"arc": [[Vector2(6, -10), Vector2(0, 12)], [Vector2(-15, -10), Vector2(-8, 12)], [Vector2(-28, -10), Vector2(-34, 12)], [Vector2(32, -10), Vector2(38, 12)]],
		"cav": [[Vector2(-3, -30), Vector2(-2, -12)], [Vector2(-40, -26), Vector2(-36, -12)], [Vector2(5, -36), Vector2(-2, -14)], [Vector2(42, -30), Vector2(40, -14)]],
		"sortie": [Vector2(-2, -16)],
		"player": [Vector2(-2, 58), Vector2(-2, -22)],
	},
}
