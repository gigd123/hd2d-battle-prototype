extends RefCounted
## 莊園村（A 國村莊模板，暫定）：林蔭路直直通到地主的莊園，兩旁是佃農的房子，後面果園、葡萄架與酒窖。

const RECIPE := {
	"id": "a_village_manor", "name": "莊園村", "kind": "村莊", "nation": "a", "note": "林蔭路通到莊園，果園與酒窖",
	"map": 240, "sun": -30.0, "bumps": 0.5, "spawn": Vector2(0, 74), "forest": {"count": 170, "keep_out": 16.0},
	"streets": [["dirt", 5.0, [Vector2(-6, 122), Vector2(0, 76), Vector2(0, -20)]], ["dirt", 4.6, [Vector2(-122, 16), Vector2(-60, 12), Vector2(0, 10), Vector2(46, 8), Vector2(56, -8)]]],
	"mods": [
		["manor", 0, -28, 0], ["row", -12, 32, 90, {"ln": 34.0}], ["row", 12, 32, -90, {"ln": 34.0}], ["row", -34, 6, 0, {"ln": 26.0}], ["winery", 40, 3, 0], ["farmstead", 30, 14, 180, {"garden": -1.0, "v": 1}], ["green", -8, -4, 0], ["stable", -20, -26, 90, {"stalls": 3}],
		["field", 44, -26, 0, {"w": 26.0, "d": 12.0, "crop": 2}], ["field", 44, -42, 0, {"w": 26.0, "d": 12.0, "crop": 2}], ["orchard", -48, -36, 0, {"w": 26.0, "d": 22.0}], ["field", -46, 34, 0, {"w": 24.0, "d": 24.0, "crop": 1}], ["field", 46, 46, 0, {"w": 26.0, "d": 18.0, "crop": 0}], ["pen", 34, 62, 0, {"w": 14.0, "d": 9.0}],
	],
	"trees": [[-4.6, 66, 0.9], [4.6, 66, 0.9], [-4.6, 57, 0.9], [4.6, 57, 0.9], [-4.6, 0, 0.8], [4.6, -4, 0.9], [4.6, -12, 0.9], [-4.6, -14, 0.9]],
	"places": [["村口", 0, 69, "出口：之後接大地圖"]],
	"people": [["folk", [Vector2(0, 60), Vector2(0, 10), Vector2(-40, 11)]], ["folk", [Vector2(1, -12), Vector2(1, 9), Vector2(28, 9)]]],
	"raid": {
		"clear": Rect2(-120, -40, 52, 110),
		"lanes": [{"from": Vector2(-94, 14), "to": [Vector2(-62, 12), Vector2(-40, 11), Vector2(-18, 10), Vector2(0, 10), Vector2(1, -8)]}, {"from": Vector2(-88, 54), "to": [Vector2(-58, 56), Vector2(-28, 58), Vector2(0, 56), Vector2(0, 34), Vector2(0, 16)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-100, -10), "to": [Vector2(-74, -14), Vector2(-60, -6), Vector2(-24, -10), Vector2(-12, -12), Vector2(-2, -14)]},
		"foot": [[Vector2(-12, 9), Vector2(-40, 11)], [Vector2(-12, 14), Vector2(-40, 11)], [Vector2(-5, 11), Vector2(-40, 11)], [Vector2(0, 24), Vector2(0, 56)], [Vector2(1, 3), Vector2(-20, 10)], [Vector2(8, 10), Vector2(-20, 10)], [Vector2(2, -10), Vector2(-20, -10)]],
		"arc": [[Vector2(-2, 4), Vector2(-40, 10)], [Vector2(3, 15), Vector2(-40, 11)], [Vector2(3, -6), Vector2(-20, 8)]], "cav": [[Vector2(20, -34), Vector2(-20, -10)], [Vector2(20, -42), Vector2(-20, -10)]], "sortie": [Vector2(14, -16), Vector2(-16, -12)], "player": [Vector2(-102, 14), Vector2(8, 4)],
	},
}
