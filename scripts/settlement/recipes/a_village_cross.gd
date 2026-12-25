extends RefCounted
## 十字村（A 國村莊，暫定）：兩條土路交叉，路口是水井綠地，外圈是田。

const RECIPE := {
	"id": "a_village_cross", "name": "十字村", "kind": "村莊", "nation": "a", "note": "十字路口的農村",
	"map": 230, "sun": -30.0, "bumps": 0.5, "spawn": Vector2(0, 62), "forest": {"count": 200, "keep_out": 14.0},
	"streets": [["dirt", 5.0, [Vector2(-6, 118), Vector2(0, 60), Vector2(0, 8), Vector2(6, -40), Vector2(20, -118)]], ["dirt", 4.6, [Vector2(-118, 14), Vector2(-50, 2), Vector2(0, 2), Vector2(50, -6), Vector2(118, -20)]]],
	"mods": [
		["green", -9, -7, 0], ["row", -18, 8, 180, {"ln": 25.0}], ["farmstead", 14, 32, -90, {"garden": 1.0}], ["farmstead", -5, 42, 90, {"garden": -1.0}], ["row", 22, -8, 0, {"ln": 24.0}],
		["farmstead", -40, -5, 0, {"garden": -1.0}], ["barn", 14, -36, -80], ["pen", 32, 12, 180, {"w": 15.0, "d": 10.0}],
		["field", -36, 28, 0, {"w": 20.0, "d": 16.0, "crop": 1}], ["field", 34, 34, 0, {"w": 16.0, "d": 22.0, "crop": 0}], ["field", -24, -34, 6, {"w": 26.0, "d": 14.0, "crop": 1}], ["orchard", 44, -30, 0, {"w": 18.0, "d": 14.0}],
	],
	"places": [["村口", 0, 56, "出口：之後接大地圖"]],
	# 村莊戰（欄位說明在 scripts/battle/battle_town_ai.gd）
	"raid": {
		"clear": Rect2(-120, -46, 56, 110),
		"lanes": [{"from": Vector2(-94, 10), "to": [Vector2(-60, 4), Vector2(-40, 2), Vector2(-18, 2), Vector2(0, 2), Vector2(16, 0)]}, {"from": Vector2(-92, 46), "to": [Vector2(-62, 48), Vector2(-40, 48), Vector2(-20, 57), Vector2(0, 57), Vector2(0, 34), Vector2(0, 14)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-98, -22), "to": [Vector2(-70, -20), Vector2(-46, -20), Vector2(-14, -20), Vector2(3, -18), Vector2(2, -2)]},
		"foot": [[Vector2(-13, 0), Vector2(-40, 2)], [Vector2(-13, 4), Vector2(-40, 2)], [Vector2(-5, 2), Vector2(-40, 2)], [Vector2(0, 22), Vector2(0, 56)], [Vector2(2, -8), Vector2(0, -20)], [Vector2(8, 0), Vector2(-20, 2)], [Vector2(6, 6), Vector2(-20, 2)]],
		"arc": [[Vector2(0, -2), Vector2(-40, 2)], [Vector2(3, 9), Vector2(-40, 4)], [Vector2(14, -1), Vector2(-20, 2)]], "cav": [[Vector2(-2, -48), Vector2(-20, -22)], [Vector2(6, -52), Vector2(-20, -22)]], "sortie": [Vector2(-30, -46), Vector2(-50, -24)], "player": [Vector2(-102, 12), Vector2(10, 2)],
	},
}
