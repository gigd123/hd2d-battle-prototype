extends RefCounted
## 環綠村（A 國村莊模板，暫定）：房子繞著一片橢圓綠地，中間水井、老樹與鴨塘；南邊、西邊各一條路。

const RECIPE := {
	"id": "a_village_ring", "name": "環綠村", "kind": "村莊", "nation": "a", "note": "房子圍著綠地與鴨塘",
	"map": 240, "sun": -34.0, "bumps": 0.5, "spawn": Vector2(0, 60), "forest": {"count": 170, "keep_out": 16.0},
	"streets": [["dirt", 4.6, [Vector2(4, 122), Vector2(0, 62), Vector2(0, 19), Vector2(-16, 17), Vector2(-26, 8), Vector2(-27, -5), Vector2(-17, -16), Vector2(0, -18), Vector2(18, -16), Vector2(27, -4), Vector2(26, 9), Vector2(15, 17), Vector2(0, 19)]], ["dirt", 4.6, [Vector2(-122, 10), Vector2(-60, 4), Vector2(-27, 2)]]],
	"waters": [{"poly": [Vector2(6, -6), Vector2(11, -9), Vector2(17, -7), Vector2(19, -1), Vector2(15, 4), Vector2(8, 3)], "depth": 0.8, "soft": 3.0}],
	"mods": [
		["green", -7, 1, 0], ["row", 0, -22, 0, {"ln": 44.0}], ["row", 32, 1, -90, {"ln": 26.0}], ["row", -19, 23, 180, {"ln": 25.0}], ["row", 19, 23, 180, {"ln": 25.0}],
		["house", -32, -11, 90, {"v": 1}], ["house", -32, 15, 90, {"v": 0}], ["farmstead", -48, -4, 0, {"garden": -1.0}], ["barn", 38, -28, -45], ["pen", 54, 14, -90, {"w": 15.0, "d": 11.0}],
		["field", -50, 34, 0, {"w": 26.0, "d": 20.0, "crop": 1}], ["field", 50, 42, 0, {"w": 22.0, "d": 18.0, "crop": 0}], ["orchard", -40, -38, 0, {"w": 20.0, "d": 14.0}], ["part", 3, 9, 150, {"id": "bench"}],
	],
	"places": [["村口", 0, 55, "出口：之後接大地圖"], ["鴨塘", 12, 6, ""]],
	"people": [["folk", [Vector2(0, 40), Vector2(0, 19), Vector2(-16, 17), Vector2(-27, 4)]], ["folk", [Vector2(26, 6), Vector2(18, -15), Vector2(-4, -18)]]],
	"raid": {
		"clear": Rect2(-120, -46, 56, 92),
		"lanes": [{"from": Vector2(-90, 8), "to": [Vector2(-60, 4), Vector2(-30, 2), Vector2(-24, 10), Vector2(-4, 19), Vector2(14, 17)]}, {"from": Vector2(-90, -24), "to": [Vector2(-62, -22), Vector2(-28, -6), Vector2(-16, -15), Vector2(4, -18), Vector2(20, -14)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-98, 30), "to": [Vector2(-72, 50), Vector2(-30, 54), Vector2(0, 46), Vector2(0, 24), Vector2(8, 12)]},
		"foot": [[Vector2(-20, -2), Vector2(-40, 2)], [Vector2(-20, 5), Vector2(-40, 3)], [Vector2(-14, 14), Vector2(-30, 4)], [Vector2(-2, 20), Vector2(0, 60)], [Vector2(-12, -14), Vector2(-28, -6)], [Vector2(0, -13), Vector2(-20, -4)], [Vector2(20, 8), Vector2(0, 10)]],
		"arc": [[Vector2(-13, -6), Vector2(-40, 2)], [Vector2(-12, 8), Vector2(-40, 2)], [Vector2(3, 12), Vector2(-20, 4)]], "cav": [[Vector2(4, -42), Vector2(-40, -30)], [Vector2(14, -42), Vector2(-40, -30)]], "sortie": [Vector2(-20, -46), Vector2(-54, -24)], "player": [Vector2(-100, 8), Vector2(2, 12)],
	},
}
