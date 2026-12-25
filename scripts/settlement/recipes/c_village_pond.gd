extends RefCounted
## 冰池村（C 國村莊，暫定）：木屋繞著結冰的池塘，中間一堆營火，北邊有馴鹿圍欄。

const RECIPE := {
	"id": "c_village_pond", "name": "冰池村", "kind": "村莊", "nation": "c", "note": "木屋繞著冰池",
	"map": 230, "sun": -35.0, "bumps": 0.6, "spawn": Vector2(-10, 58), "forest": {"count": 260, "keep_out": 12.0},
	"streets": [["dirt", 4.6, [Vector2(-20, 118), Vector2(-10, 60), Vector2(-14, 26), Vector2(-24, 4), Vector2(-14, -18), Vector2(10, -24), Vector2(28, -8), Vector2(26, 14), Vector2(8, 26), Vector2(-14, 26)]]],
	"mods": [
		["pond", 3, 2, 0, {"rx": 13.0, "rz": 9.0}],
		["house", -28, 18, 80], ["house", -31, 0, 90], ["house", -24, -22, 40], ["house", 0, -29, 5], ["house", 20, -26, -25], ["house", 36, -8, -80], ["house", 33, 18, -120], ["house", 10, 34, 180],
		["barn", -30, 38, 100], ["pen", 46, -34, 200, {"w": 18.0, "d": 12.0}],
		["part", -14, 14, 0, {"id": "bonfire"}], ["part", -11, 16.5, -140, {"id": "bench"}], ["part", -17.4, 14.6, 100, {"id": "bench"}], ["part", -40, 8, 90, {"id": "woodshed"}], ["part", 42, 4, -90, {"id": "woodshed"}], ["part", 12, -40, 0, {"id": "logs"}],
	],
	"places": [["村口", -10, 53, "出口：之後接大地圖"]],
	"people": [["folk", [Vector2(-12, 16)], Vector2(-0.6, -0.6)], ["folk", [Vector2(-16, 40), Vector2(-14, 26), Vector2(-24, 4)]], ["folk", [Vector2(28, -4), Vector2(26, 12)]]],
	# 村莊戰（欄位說明在 scripts/battle/battle_town_ai.gd）
	"raid": {
		"clear": Rect2(-120, -52, 56, 118),
		"lanes": [{"from": Vector2(-92, 34), "to": [Vector2(-64, 46), Vector2(-44, 58), Vector2(-12, 58), Vector2(-14, 30), Vector2(-21, 10)]}, {"from": Vector2(-92, -8), "to": [Vector2(-62, -11), Vector2(-44, -11), Vector2(-28, -11), Vector2(-19, -12), Vector2(-8, -20)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-98, -40), "to": [Vector2(-70, -44), Vector2(-36, -44), Vector2(-13, -42), Vector2(-11, -30), Vector2(-8, -22)]},
		"foot": [[Vector2(-19, -13), Vector2(-40, -11)], [Vector2(-20, -8), Vector2(-40, -11)], [Vector2(-15, 25), Vector2(-12, 54)], [Vector2(-10, 28), Vector2(-12, 54)], [Vector2(-10, -20), Vector2(-12, -40)], [Vector2(2, -22), Vector2(-20, -12)], [Vector2(-23, 6), Vector2(-40, 0)]],
		"arc": [[Vector2(-17, -2), Vector2(-40, -10)], [Vector2(-15, 8), Vector2(-14, 40)], [Vector2(6, 24), Vector2(-14, 40)]], "cav": [[Vector2(16, -48), Vector2(-20, -44)], [Vector2(24, -50), Vector2(-20, -44)]], "sortie": [Vector2(0, -50), Vector2(-34, -46)], "player": [Vector2(-102, 32), Vector2(14, 20)],
	},
}
