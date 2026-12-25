extends RefCounted
## 沙月城（綠洲商城）：沙漠裡一彎月牙形的湖，城就抱著湖蓋。夯土城牆、商隊市集、成排客棧，湖邊種樹。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "b_town_oasis", "name": "沙月城", "kind": "城鎮", "nation": "b", "note": "沙漠綠洲，城抱著一彎月牙湖",
	"map": 300, "bumps": 0.5, "sun": -46.0, "ground": 0.5, "yard": 31.0, "no_flank": [-1.0, 1.0], "skin": "earth", "dirt_tint": Color(1.12, 0.98, 0.78), "grass_tint": Color(1.06, 0.98, 0.84),
	"look": {"grass": "field/sand", "alt": "field/sand", "trees": {"round": 1}, "leaf": Color(1, 0.92, 0.62), "plants": [["field/dry", 2400, 0.75, 0.75, 0], ["plains/tuft", 260, 0.7, 0.7, 0]], "sun_c": Color(1, 0.94, 0.82), "fog": Color(0.88, 0.82, 0.72), "cloud": 0.25},
	"ring": [Vector2(-46, 50), Vector2(-58, 18), Vector2(-54, -24), Vector2(-30, -54), Vector2(26, -58), Vector2(54, -30), Vector2(60, 14), Vector2(48, 50)], "gate": 0.0,
	"towers": {1: {"r": 3.6, "h": 12.0}, 6: {"r": 3.6, "h": 12.0}}, "stairs": [0, 0.64], "ladders": 4,
	"waters": [{"poly": [Vector2(-34, -16), Vector2(-24, -7), Vector2(-8, -4), Vector2(10, -5), Vector2(26, -12), Vector2(34, -24), Vector2(22, -19), Vector2(6, -16), Vector2(-12, -17), Vector2(-26, -22)], "depth": 1.1, "soft": 1.6}],
	"streets": [["dirt", 8.0, [Vector2(0, 50), Vector2(0, 6)]], ["dirt", 6.0, [Vector2(-50, 6), Vector2(52, 6)]], ["dirt", 5.0, [Vector2(-42, 6), Vector2(-44, -26), Vector2(-20, -42), Vector2(24, -44), Vector2(46, -26), Vector2(47, 6)]], ["dirt", 7.0, [Vector2(0, 66), Vector2(-70, 70), Vector2(-150, 50)]]],
	"mods": [
		["market", 0, 32, 0, {"w": 24.0, "d": 18.0, "stalls": 10, "name": "商隊市集"}], ["row", -15, 33, 90, {"ln": 26.0, "shops": ["mug", "sword"]}], ["row", 15, 33, -90, {"ln": 26.0, "shops": ["horseshoe", "wheat"]}], ["stable", -40, 37, 90, {"stalls": 4, "name": "商隊牲口棚"}], ["row", 44, 28, -90, {"ln": 24.0, "deep": 7.0}],
		["office", 2, -30, 0, {"name": "城主府", "opt": {"w": 16.0, "d": 8.0}}], ["row", -24, -31, 0, {"ln": 16.0, "deep": 7.0}], ["garden", 26, -34, 0, {"name": "月湖亭"}], ["barn", 46, -10, -90, {"name": "貨倉"}], ["row", -47, -12, 90, {"ln": 18.0, "deep": 7.0}],
		["tents", -86, 40, 90, {"nx": 3, "ny": 2, "name": "商隊營地"}], ["beacon", 90, -30, 0, {"h": 7.0, "name": "沙丘烽火台"}], ["part", 6, 9, 0, {"id": "well"}],
	],
	"trees": [[-30, -4, 1.0], [-14, 1, 0.9], [14, 0, 1.0], [30, -6, 1.1], [38, -20, 0.9], [-38, -22, 1.0], [-6, -21, 0.8], [14, -20, 0.8]],
	"places": [["月牙湖", 0, 0, ""]],
	"forest": {"count": 26, "keep_out": 14.0},
	# 街道戰：守軍退到月牙湖的北岸。弓兵隔著湖射，敵人只能從湖的東西兩端繞過來，步兵就排在城主府前
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true, "deep": true,
		"lanes": [
			{"from": Vector2(0, 41), "cols": 1, "to": [Vector2(6, 32), Vector2(0, 16), Vector2(-32, 2), Vector2(-40, -10), Vector2(-38, -26), Vector2(-10, -28)]},
			{"from": Vector2(-32, 42), "cols": 1, "to": [Vector2(-32, 16), Vector2(-40, 2), Vector2(-40, -10), Vector2(-38, -26), Vector2(-10, -28)]},
			{"from": Vector2(32, 42), "cols": 1, "to": [Vector2(33, 16), Vector2(39, 2), Vector2(40, -10), Vector2(38, -26), Vector2(10, -28)]},
		],
		"lane_order": [0, 2, 1, 0, 2],
		"cav_lane": {"from": Vector2(0, 64), "cols": 1, "to": [Vector2(6, 32), Vector2(0, 16), Vector2(32, 2), Vector2(40, -10), Vector2(38, -26), Vector2(10, -28)]},
		"foot": [[Vector2(-22, -27), Vector2(-40, -20)], [Vector2(22, -27), Vector2(40, -20)], [Vector2(-15, -27), Vector2(-40, -22)],
			[Vector2(15, -27), Vector2(40, -22)], [Vector2(0, -26), Vector2(0, -10)], [Vector2(-19, -32), Vector2(-40, -24)], [Vector2(19, -33), Vector2(40, -24)]],
		"arc": [[Vector2(-5, -20), Vector2(0, 6)], [Vector2(6, -20), Vector2(2, 6)], [Vector2(-15, -22), Vector2(-14, 6)], [Vector2(17, -22), Vector2(16, 6)]],
		"cav": [[Vector2(-12, -34), Vector2(-36, -20)], [Vector2(27, -40), Vector2(36, -20)], [Vector2(-20, -42), Vector2(-30, -26)], [Vector2(20, -44), Vector2(30, -26)]],
		"sortie": [Vector2(-22, -27)],
		"player": [Vector2(0, 60), Vector2(0, -23)],
	},
}
