class_name TownVariants
extends RefCounted
## 用同一個模板變出來的村莊（名稱都暫定），欄位見 town_vary.gd。加一座：在這裡加一筆，再登記到 TownLayouts.VARIANTS。

const V := {
	# 環綠村 → 河邊、林間、山腳
	"a_village_ring_river": {"base": "a_village_ring", "name": "柳岸村", "note": "環綠村的河邊版：漁家與碼頭", "flip": "x", "sun": 30.0,
		"swap": {0: ["orchard", 0, 0, 0, {"w": 9.0, "d": 6.0, "step": 4.5}], 12: null, 11: null, 13: null}, "without": ["waters"],
		"waters": [{"poly": [Vector2(-122, -34), Vector2(-60, -44), Vector2(-20, -50), Vector2(20, -47), Vector2(60, -54), Vector2(122, -46), Vector2(122, -78), Vector2(60, -86), Vector2(0, -80), Vector2(-60, -76), Vector2(-122, -66)], "depth": 2.4, "soft": 6.0}],
		"streets": [["dirt", 3.6, [Vector2(0, -36), Vector2(0, -46)]]],
		"mods": [["part", 11, 2, 20, {"id": "table"}], ["part", -11, -1, 0, {"id": "well"}], ["part", -12, 6, 30, {"id": "drying"}], ["harbor", 4, -48, 180, {"n": 1, "ln": 13.0, "ship": "boat"}], ["fishery", 40, -40, 180], ["part", -20, -44, 0, {"id": "fishrack"}]],
		"trees": [[-34, -42, 1.2], [-46, -40, 1.1], [18, -42, 1.1], [58, -48, 1.2], [70, -46, 1.1]], "forest": {"count": 90, "keep_out": 18.0}},
	"a_village_ring_wood": {"base": "a_village_ring", "name": "橡林村", "note": "環綠村的林間版：伐木與獵人", "flip": "y", "sun": -52.0,
		"swap": {0: ["lumber", -9, 0, 0], 9: ["orchard", 56, 14, 0, {"w": 10.0, "d": 10.0}], 10: null, 12: null},
		"woods": [[Vector2(-116, -104), Vector2(-20, -112), Vector2(-9, -38), Vector2(-40, -36), Vector2(-60, -14), Vector2(-116, -14)], [Vector2(-116, 9), Vector2(-60, 14), Vector2(-40, 26), Vector2(-24, 37), Vector2(24, 37), Vector2(48, 22), Vector2(50, -18), Vector2(40, -36), Vector2(10, -38), Vector2(18, -112), Vector2(114, -112), Vector2(114, 112), Vector2(-116, 112)]],
		"mods": [["hunters", -46, -30, 60], ["part", 2, -9, 0, {"id": "well"}], ["part", 30, -34, 20, {"id": "logs"}]], "forest": {"count": 40, "keep_out": 16.0}},
	"a_village_ring_hill": {"base": "a_village_ring", "name": "石坡村", "note": "環綠村的山腳版：牧羊與採石", "sun": -20.0,
		"swap": {10: ["pen", -50, 34, 0, {"w": 20.0, "d": 13.0, "kinds": ["sheep", "sheep", "sheep", "sheep", "goat"]}], 12: ["pen", -34, -42, 0, {"w": 20.0, "d": 12.0, "kinds": ["sheep", "sheep", "goat", "sheep"]}], 0: ["pen", 8, -1, 0, {"w": 17.0, "d": 12.0, "kinds": ["sheep", "sheep", "goat", "sheep", "sheep"]}], 13: null}, "without": ["waters"],
		"hills": [[20, -92, 50, 26], [66, -80, 44, 20], [-40, -104, 42, 18]],
		"mods": [["part", -10, 0, 0, {"id": "well"}], ["part", -14, 6, 0, {"id": "trough"}], ["crag", 10, -58, 0, {"ln": 26.0, "h": 8.0}], ["crag", 38, -54, -12, {"ln": 22.0, "h": 7.0}], ["part", 8, -50, 20, {"id": "cart"}], ["part", 22, -51, 0, {"id": "clutter", "opt": {"n": 5}}]], "forest": {"count": 110, "keep_out": 18.0}},
	# 合院村 → 湖畔、林下、山腳
	"b_village_court_lake": {"base": "b_village_court", "name": "荷塘村", "note": "合院村的湖畔版：漁家與水田", "flip": "x", "sun": -32.0,
		"swap": {17: null},
		"waters": [{"poly": [Vector2(-30, -48), Vector2(10, -50), Vector2(44, -46), Vector2(84, -52), Vector2(122, -40), Vector2(122, -122), Vector2(-122, -122), Vector2(-122, -48), Vector2(-74, -40)], "depth": 2.2, "soft": 6.0}],
		"streets": [["dirt", 3.6, [Vector2(0, -36), Vector2(0, -47)]]],
		"mods": [["dock", 1, -47, 180], ["part", 14, -56, 40, {"id": "boat", "opt": {"y": -0.35}}], ["garden", -24, -43, 0, {"name": "湖畔涼亭"}], ["field", -54, -20, 0, {"w": 16.0, "d": 16.0, "paddy": true}]],
		"forest": {"count": 90, "keep_out": 16.0}},
	"b_village_court_wood": {"base": "b_village_court", "name": "松下村", "note": "合院村的林間版：伐木與柴場", "flip": "y", "sun": 48.0,
		"swap": {13: ["lumber", -46, 17, 0], 14: null, 15: null, 9: ["part", 13, 34, 0, {"id": "table"}]},
		"woods": [[Vector2(-116, -112), Vector2(-14, -112), Vector2(-7, -56), Vector2(-26, -44), Vector2(-60, -30), Vector2(-60, -12), Vector2(-116, -12)], [Vector2(10, -112), Vector2(114, -112), Vector2(114, 112), Vector2(-116, 112), Vector2(-116, 9), Vector2(-56, 10), Vector2(-48, 34), Vector2(0, 42), Vector2(44, 34), Vector2(52, 8), Vector2(48, -14), Vector2(24, -22), Vector2(8, -56)]],
		"forest": {"count": 30, "keep_out": 16.0}},
	"b_village_court_hill": {"base": "b_village_court", "name": "望嶺村", "note": "合院村的山腳版：旱田、牧欄與果園", "sun": 60.0,
		"swap": {14: ["orchard", 36, 48, 0, {"w": 20.0, "d": 22.0}], 15: null, 16: ["pen", -46, 42, 0, {"w": 20.0, "d": 14.0, "kinds": ["goat", "goat", "sheep", "sheep"]}], 8: ["barn", 34, 5, 180]},
		"hills": [[-22, -94, 50, 28], [26, -96, 46, 24], [-70, -86, 40, 18]],
		"mods": [["crag", -26, -56, 8, {"ln": 30.0, "h": 9.0}], ["crag", 8, -60, 0, {"ln": 26.0, "h": 8.0}], ["watch", 30, -46, 0]], "forest": {"count": 130, "keep_out": 16.0}},
}
