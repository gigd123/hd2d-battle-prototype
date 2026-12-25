extends RefCounted
## 石坑村（E 國村莊，暫定）：山腳的採石與煉鐵小村，一條上坡路通到熔爐與礦坑口。

const RECIPE := {
	"id": "e_village_mine", "name": "石坑村", "kind": "村莊", "nation": "e", "note": "山腳的煉鐵小村",
	"map": 230, "sun": -35.0, "bumps": 0.4, "spawn": Vector2(-20, 58), "forest": {"count": 170, "keep_out": 14.0},
	"streets": [["dirt", 5.0, [Vector2(-34, 118), Vector2(-20, 58), Vector2(-8, 24), Vector2(0, 0), Vector2(0, -26)]], ["dirt", 4.0, [Vector2(-8, 24), Vector2(34, 20)]], ["dirt", 4.0, [Vector2(-3, 4), Vector2(-40, -2)]]],
	"mods": [
		["crag", -18, -37, 12, {"ln": 26.0, "h": 9.0}], ["crag", 18, -37, -12, {"ln": 26.0, "h": 9.0}], ["crag", -42, -30, 30, {"ln": 24.0, "h": 8.0}], ["crag", 42, -28, -32, {"ln": 24.0, "h": 8.0}],
		["smithy", 14, -14, -20], ["part", -11, -26, 10, {"id": "coal", "opt": {"s": 1.1, "ore": true}}], ["part", 0, -29.5, 0, {"id": "mine", "opt": {"w": 5.0, "d": 3.0}}], ["part", -6, -16, 70, {"id": "minecart", "opt": {"load": "coal"}}], ["part", 7, -23, 0, {"id": "hoist"}],
		["row", -24, -8, 8, {"ln": 26.0}], ["row", 18, 13, 0, {"ln": 24.0}], ["row", 20, 26, 180, {"ln": 24.0}], ["farmstead", -20, 32, 65, {"garden": 1.0}], ["pen", -34, 14, 90, {"w": 12.0, "d": 9.0, "kinds": ["goat", "goat", "sheep"]}], ["part", 3, 12, 0, {"id": "well"}],
	],
	"places": [["村口", -18, 52, "出口：之後接大地圖"], ["礦坑口", 0, -25, "室內之後再做"], ["水井", 3, 15, ""]],
	# 村莊戰（欄位說明在 scripts/battle/battle_town_ai.gd）
	"raid": {
		"clear": Rect2(-120, -20, 50, 96),
		"lanes": [{"from": Vector2(-94, 0), "to": [Vector2(-64, -2), Vector2(-40, -2), Vector2(-18, 1), Vector2(-2, 2), Vector2(2, -12)]}, {"from": Vector2(-90, 54), "to": [Vector2(-60, 58), Vector2(-36, 60), Vector2(-20, 56), Vector2(-9, 28), Vector2(-3, 10)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-98, 30), "to": [Vector2(-70, 32), Vector2(-52, 40), Vector2(-36, 50), Vector2(-17, 46), Vector2(-8, 24), Vector2(-4, 12)]},
		"foot": [[Vector2(-12, -1), Vector2(-40, -2)], [Vector2(-12, 3), Vector2(-40, -2)], [Vector2(-6, 1), Vector2(-40, -2)], [Vector2(-10, 30), Vector2(-18, 56)], [Vector2(-5, 17), Vector2(-18, 50)], [Vector2(2, -5), Vector2(-20, 0)], [Vector2(7, -3), Vector2(-20, 0)]],
		"arc": [[Vector2(-2, -9), Vector2(-40, -2)], [Vector2(4, 1), Vector2(-40, -2)], [Vector2(0, 7), Vector2(-14, 40)]], "cav": [[Vector2(18, 46), Vector2(-20, 56)], [Vector2(26, 48), Vector2(-20, 56)]], "sortie": [Vector2(4, 54), Vector2(-36, 58)], "player": [Vector2(-102, 2), Vector2(8, -8)],
	},
}
