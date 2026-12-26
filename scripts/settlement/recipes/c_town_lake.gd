extends RefCounted
## 霜湖鎮（冰湖聚落城）：北邊整片結冰的大湖，湖岸不築牆。石基木屋沿湖岸排開，湖上有人鑿冰捕魚，城裡是漁獲市場、木材場與冬季交易市集。
## 依據：Leo 2026-12-25 的據點文案（C 國城鎮 1）；城名、格局暫定。

const RECIPE := {
	"id": "c_town_lake", "name": "霜湖鎮", "kind": "城鎮", "nation": "c", "note": "冰湖岸邊，冰釣、木材場、冬市",
	"map": 280, "sun": -42.0, "ground": 0.6, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-50, 48), Vector2(-60, 16), Vector2(-56, -22), Vector2(56, -24), Vector2(60, 14), Vector2(48, 48)], "gate": -8.0,
	"open": [2], "towers": {2: {"r": 3.2, "h": 9.6}, 3: {"r": 3.2, "h": 9.6}}, "side_gates": [[3, 0.5]], "stairs": [0, 0.5], "ladders": 4,
	"waters": [{"poly": [Vector2(-150, -30), Vector2(-96, -36), Vector2(-62, -30), Vector2(-30, -33), Vector2(4, -29), Vector2(34, -33), Vector2(62, -30), Vector2(94, -40), Vector2(150, -34), Vector2(150, -112), Vector2(80, -124), Vector2(-60, -118), Vector2(-150, -108)], "depth": 0.45, "soft": 2.4, "ice": true}],
	"streets": [["main", 7.0, [Vector2(-8, 48), Vector2(-8, 10), Vector2(-4, -4)]], ["dirt", 5.0, [Vector2(-52, -22), Vector2(-20, -23), Vector2(20, -23), Vector2(52, -23)]], ["dirt", 4.4, [Vector2(-38, 38), Vector2(-40, 8), Vector2(-40, -22)]],
		["dirt", 4.4, [Vector2(24, 38), Vector2(26, 8), Vector2(26, -22)]], ["dirt", 4.4, [Vector2(-40, 8), Vector2(46, 8)]]],
	"mods": [
		["market", -8, 27, 0, {"w": 26.0, "d": 20.0, "stalls": 8}],
		["row", -23, 27, 90, {"ln": 28.0, "shops": ["sword", "mug"]}], ["row", 7.6, 27, -90, {"ln": 28.0, "shops": ["wheat", "shield"]}],
		["row", -43, 28, 90, {"ln": 24.0, "deep": 7.0}], ["row", 29, 30, -90, {"ln": 26.0}], ["lumber", 47, 17, 0],
		["lord", 2, -2, 0], ["row", -25, 4, 0, {"ln": 22.0}], ["stable", 38, 0, 0, {"stalls": 5}],
		["fishery", -30, -16, 0, {"racks": 3, "name": "漁獲市場"}], ["fishery", 40, -15, 0, {"racks": 3, "name": "曬魚場"}],
		["dock", -12, -29.5, 180, {"ln": 8.0, "bare": true}], ["dock", 22, -31, 180, {"ln": 8.0, "bare": true}],
		["part", -18, -48, 30, {"id": "icehole"}], ["part", -4, -56, 120, {"id": "icehole"}], ["part", 14, -46, -40, {"id": "icehole"}], ["part", 34, -58, 60, {"id": "icehole"}], ["part", -44, -52, -20, {"id": "icehole"}],
		["part", -27, -58, 20, {"id": "tent", "opt": {"w": 3.4, "d": 3.6}}], ["part", 26, -48, -30, {"id": "tent", "opt": {"w": 3.4, "d": 3.6, "c": 1}}],
	],
	"people": [["folk", [Vector2(-18.6, -46.4)], Vector2(0.3, -1)], ["folk", [Vector2(12.6, -44.6)], Vector2(0.4, -1)], ["folk", [Vector2(33.0, -56.2)], Vector2(0.4, -1)], ["folk", [Vector2(-10, -36), Vector2(6, -52), Vector2(20, -38)]]],
	"places": [["結冰的湖面", 0, -42, "走得上去"]],
	"forest": {"count": 220, "keep_out": 9.0},
	# 街道戰：木屋一直蓋到冰湖邊，湖岸沒有牆。步兵守大屋兩旁通往湖岸的路，騎兵等在冰面上，從外側繞回城裡夾擊
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(-8, 40), "cols": 1, "to": [Vector2(-8, 20), Vector2(-6, 4)]},
			{"from": Vector2(-38, 38), "cols": 1, "to": [Vector2(-38, 16), Vector2(-41, -2), Vector2(-40, -16), Vector2(-16, -14)]},
			{"from": Vector2(22, 40), "cols": 1, "to": [Vector2(22, 16), Vector2(20, -2), Vector2(19, -14)]},
		],
		"lane_order": [0, 1, 2, 0, 1],
		"cav_lane": {"from": Vector2(-8, 62), "cols": 1, "to": [Vector2(-8, 20), Vector2(-6, 4)]},
		"foot": [[Vector2(-6, 3), Vector2(-8, 22)], [Vector2(-41, -4), Vector2(-39, 16)], [Vector2(20, -6), Vector2(22, 14)],
			[Vector2(2, 4), Vector2(-2, 22)], [Vector2(-12, -9), Vector2(-10, 10)], [Vector2(-37, -10), Vector2(-38, 8)], [Vector2(18, -12), Vector2(21, 8)]],
		"arc": [[Vector2(4, -3), Vector2(0, 18)], [Vector2(17, -17), Vector2(21, 4)], [Vector2(-15, -13), Vector2(-10, 8)], [Vector2(-33, -9), Vector2(-38, 10)]],
		"cav": [[Vector2(-46, -32), Vector2(-44, -10)], [Vector2(30, -34), Vector2(24, -12)], [Vector2(-36, -40), Vector2(-42, -16)], [Vector2(20, -42), Vector2(20, -18)]],
		"sortie": [Vector2(-6, 3)],
		"player": [Vector2(-8, 56), Vector2(-3, -3)],
	},
}
