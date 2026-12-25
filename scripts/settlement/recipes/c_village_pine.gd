extends RefCounted
## 雪林村（C 國村莊模板，暫定）：林子裡清出來的伐木村，木屋沿著彎路排開，中間營火，東邊兩座鋸木場。

const RECIPE := {
	"id": "c_village_pine", "name": "雪林村", "kind": "村莊", "nation": "c", "note": "林間的伐木村，營火與鋸木場",
	"map": 240, "sun": -44.0, "bumps": 0.6, "spawn": Vector2(-66, 4), "face": Vector2(1, 0), "forest": {"count": 40, "keep_out": 12.0},
	"streets": [["dirt", 4.8, [Vector2(-122, 10), Vector2(-60, 4), Vector2(-20, 0), Vector2(12, -4), Vector2(40, -2), Vector2(62, -14), Vector2(74, -50), Vector2(76, -122)]], ["dirt", 4.0, [Vector2(0, -2), Vector2(4, 28), Vector2(0, 60), Vector2(6, 122)]]],
	"mods": [
		["row", -32, -5, 0, {"ln": 40.0}], ["house", -42, 10, 180, {"v": 0}], ["house", -26, 9, 180, {"v": 1}], ["part", 17, 8, 0, {"id": "bonfire"}], ["part", 20, 11, -140, {"id": "bench"}], ["part", 13.6, 8.6, 100, {"id": "bench"}],
		["house", 5, -12, 0, {"v": 0}], ["barn", 24, -11, 0, {"name": "木料倉"}], ["lumber", 42, 11, 0], ["lumber", 54, -34, 90], ["house", -3, 26, 90, {"v": 1}], ["house", 9, 32, -90, {"v": 0}], ["house", 7, 46, -90, {"v": 1}], ["hunters", -22, -36, 20],
		["pen", -36, 34, 0, {"w": 18.0, "d": 12.0, "n": 4}], ["part", -12, 9, 180, {"id": "woodshed"}], ["part", 36, -12, 0, {"id": "logs"}], ["part", -4, 7, 0, {"id": "well"}], ["part", 30, 24, 20, {"id": "logs"}],
	],
	"woods": [[Vector2(-114, -114), Vector2(66, -114), Vector2(62, -56), Vector2(40, -50), Vector2(30, -28), Vector2(0, -28), Vector2(-60, -24), Vector2(-114, -14)], [Vector2(84, -114), Vector2(114, -114), Vector2(114, 114), Vector2(12, 114), Vector2(8, 62), Vector2(26, 50), Vector2(34, 32), Vector2(64, 24), Vector2(70, -6)], [Vector2(-114, 24), Vector2(-60, 24), Vector2(-50, 46), Vector2(-12, 46), Vector2(-6, 62), Vector2(0, 114), Vector2(-114, 114)]],
	"places": [["村口", -60, 4, "出口：之後接大地圖"], ["營火", 17, 12, ""], ["水井", -4, 10, ""]],
	"people": [["folk", [Vector2(-52, 3), Vector2(-20, 0), Vector2(12, -4), Vector2(38, -2)]], ["folk", [Vector2(4, 40), Vector2(4, 28), Vector2(0, -1)]], ["folk", [Vector2(16, 11)], Vector2(0, -1)]],
	"raid": {
		"clear": Rect2(-120, -46, 50, 92),
		"lanes": [{"from": Vector2(-94, 6), "to": [Vector2(-60, 4), Vector2(-34, 1), Vector2(-14, 0), Vector2(8, -3), Vector2(28, -3)]}, {"from": Vector2(-92, 24), "to": [Vector2(-66, 24), Vector2(-48, 24), Vector2(-20, 24), Vector2(-9, 18), Vector2(0, 8)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-98, -26), "to": [Vector2(-68, -22), Vector2(-44, -20), Vector2(-14, -20), Vector2(-4, -18), Vector2(-3, -5)]},
		"foot": [[Vector2(-10, -2), Vector2(-40, 2)], [Vector2(-10, 2), Vector2(-40, 2)], [Vector2(-3, 1), Vector2(-40, 2)], [Vector2(2, 18), Vector2(-20, 24)], [Vector2(8, 1), Vector2(-20, 0)], [Vector2(13, -4), Vector2(-20, 0)], [Vector2(-4, -14), Vector2(-14, -20)]],
		"arc": [[Vector2(14, 0), Vector2(-40, 2)], [Vector2(21, -1), Vector2(-40, 2)], [Vector2(8, 14), Vector2(-20, 20)]], "cav": [[Vector2(44, -20), Vector2(0, -20)], [Vector2(44, -26), Vector2(0, -22)]], "sortie": [Vector2(16, -22), Vector2(-40, -20)], "player": [Vector2(-104, 8), Vector2(24, 3)],
	},
}
