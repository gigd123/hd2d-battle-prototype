extends RefCounted
## 磨坊村（A 國村莊模板，暫定）：一條長街穿過木橋，溪邊水車、對岸山坡上一座風車。

const RECIPE := {
	"id": "a_village_mill", "name": "磨坊村", "kind": "村莊", "nation": "a", "note": "長街過木橋，水車與風車",
	"map": 240, "sun": -38.0, "bumps": 0.6, "spawn": Vector2(-68, 1), "face": Vector2(1, 0), "forest": {"count": 200, "keep_out": 14.0},
	"stream": {"w": 5.2, "pts": [Vector2(34, -150), Vector2(27, -90), Vector2(22, -48), Vector2(18, -22), Vector2(20, 2), Vector2(17, 26), Vector2(22, 56), Vector2(14, 96), Vector2(18, 150)]},
	"streets": [["dirt", 5.0, [Vector2(-122, -4), Vector2(-70, 1), Vector2(-20, 0), Vector2(20, 0), Vector2(48, -2), Vector2(84, 6), Vector2(122, 10)]], ["dirt", 3.4, [Vector2(-2, 0), Vector2(3, 20), Vector2(0, 44), Vector2(-14, 62)]], ["dirt", 3.4, [Vector2(44, -2), Vector2(52, -22), Vector2(56, -34)]]],
	"mods": [
		["bridge", 20, 0, 0, {"ln": 11.0, "w": 4.6}], ["row", -34, -6, 0, {"ln": 42.0}], ["row", -31, 6, 180, {"ln": 34.0}], ["house", 2, -7, 0, {"v": 2}], ["part", 11, 25, 180, {"id": "mill", "opt": {"w": 5.0, "d": 5.0, "y": 0.0}}],
		["farmstead", 38, -9, 0, {"garden": -1.0, "v": 0}], ["row", 46, 6, 180, {"ln": 24.0}], ["windmill", 60, -40, 0], ["barn", -58, 14, 180], ["pen", -13, 40, 90, {"w": 14.0, "d": 10.0}],
		["field", -40, 40, 0, {"w": 30.0, "d": 22.0, "crop": 1}], ["field", -26, -36, 0, {"w": 34.0, "d": 18.0, "crop": 1}], ["field", 82, -20, 0, {"w": 18.0, "d": 28.0, "crop": 1}], ["field", 52, 36, 0, {"w": 26.0, "d": 16.0, "crop": 0}],
		["part", 5, 23, 90, {"id": "cart"}], ["part", 9, 32, 0, {"id": "clutter", "opt": {"n": 5}}], ["part", -8, -4, 20, {"id": "signpost"}],
	],
	"places": [["村口", -62, 1, "出口：之後接大地圖"], ["水車磨坊", 11, 20, ""]],
	"people": [["folk", [Vector2(-54, 0), Vector2(-10, 0), Vector2(20, 0), Vector2(44, -1)]], ["folk", [Vector2(6, 21)], Vector2(1, 0)]],
	"raid": {
		"clear": Rect2(-120, -46, 42, 92),
		"lanes": [{"from": Vector2(-94, -2), "to": [Vector2(-70, 1), Vector2(-40, 0), Vector2(-16, 0), Vector2(8, 0), Vector2(30, 0)]}, {"from": Vector2(-94, 24), "to": [Vector2(-72, 28), Vector2(-50, 25), Vector2(-20, 22), Vector2(-4, 14), Vector2(2, 2)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-100, -30), "to": [Vector2(-70, -24), Vector2(-46, -22), Vector2(-14, -22), Vector2(-6, -14), Vector2(-4, -2)]},
		"foot": [[Vector2(-14, -2), Vector2(-40, 0)], [Vector2(-14, 3), Vector2(-40, 0)], [Vector2(-7, 0), Vector2(-40, 0)], [Vector2(-2, 14), Vector2(-20, 22)], [Vector2(9, -3), Vector2(-20, 0)], [Vector2(9, 3), Vector2(-20, 0)], [Vector2(-5, -13), Vector2(-16, -22)]],
		"arc": [[Vector2(2, -3), Vector2(-40, 0)], [Vector2(3, 4), Vector2(-40, 0)], [Vector2(30, -1), Vector2(0, 0)]], "cav": [[Vector2(8, -18), Vector2(-20, -22)], [Vector2(8, -26), Vector2(-20, -24)]], "sortie": [Vector2(-10, -23), Vector2(-46, -22)], "player": [Vector2(-104, -2), Vector2(12, -4)],
	},
}
