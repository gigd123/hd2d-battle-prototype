extends RefCounted
## 水巷村（B 國村莊模板，暫定）：房子臨著水道兩岸，拱橋與木橋相連，船停在門前，外圈是水田。

const RECIPE := {
	"id": "b_village_canal", "name": "水巷村", "kind": "村莊", "nation": "b", "note": "臨水人家、拱橋與水田",
	"map": 240, "sun": 32.0, "bumps": 0.4, "spawn": Vector2(-66, 0), "face": Vector2(1, 0), "forest": {"count": 170, "keep_out": 14.0},
	"stream": {"w": 7.0, "pts": [Vector2(-10, -150), Vector2(-4, -90), Vector2(2, -54), Vector2(0, -26), Vector2(0, 0), Vector2(0, 26), Vector2(-3, 54), Vector2(4, 90), Vector2(10, 150)]},
	"streets": [["dirt", 4.8, [Vector2(-122, 4), Vector2(-60, 0), Vector2(0, 0), Vector2(60, 0), Vector2(122, -6)]], ["pave", 3.2, [Vector2(-7.5, -36), Vector2(-7.5, 34)]], ["pave", 3.2, [Vector2(7.5, -36), Vector2(7.5, 34)]], ["pave", 3.2, [Vector2(-7.5, -25), Vector2(7.5, -25)]]],
	"mods": [
		["bridge", 0, 0, 0, {"ln": 13.0, "w": 4.6, "arch": true, "name": "拱橋"}], ["bridge", 0, -25, 0, {"ln": 13.0, "w": 3.2, "name": "小木橋"}], ["row", -11, -20, 90, {"ln": 32.0}], ["row", -11, 19, 90, {"ln": 30.0}], ["row", 11, -20, -90, {"ln": 32.0}], ["row", 11, 19, -90, {"ln": 30.0}],
		["row", -36, -5, 0, {"ln": 26.0}], ["house", -32, 5, 180, {"v": 0}], ["farmstead", 34, -6, 0, {"garden": 1.0}], ["barn", 34, 6, 180], ["part", -5.4, 13, 90, {"id": "dock", "opt": {"ln": 3.0, "w": 2.0, "y": 0.0}}], ["part", -0.6, 17, 5, {"id": "boat", "opt": {"y": -0.35}}], ["part", 0.8, -14, 175, {"id": "boat", "opt": {"y": -0.35}}], ["part", 9.5, 37, 0, {"id": "fishrack"}],
		["field", 40, 28, 0, {"w": 24.0, "d": 14.0, "paddy": true}], ["field", 40, 44, 0, {"w": 24.0, "d": 14.0, "paddy": true}], ["field", -42, 30, 0, {"w": 24.0, "d": 14.0, "paddy": true}], ["field", -42, 46, 0, {"w": 24.0, "d": 14.0, "paddy": true}], ["field", 42, -34, 0, {"w": 26.0, "d": 16.0, "crop": 0}], ["field", -44, -34, 0, {"w": 24.0, "d": 16.0, "crop": 1}],
	],
	"trees": [[-6, 40, 1.1], [6.5, -40, 1.1], [-5.5, -40, 1.0], [24, 3, 0.9]],
	"places": [["村口", -60, 0, "出口：之後接大地圖"]],
	"people": [["folk", [Vector2(-50, 0), Vector2(-8, 0), Vector2(8, 0), Vector2(46, 0)]], ["folk", [Vector2(-7.5, 28), Vector2(-7.5, -25), Vector2(7.5, -25), Vector2(7.5, 28)]]],
	"raid": {
		"clear": Rect2(-120, -46, 52, 92),
		"lanes": [{"from": Vector2(-94, 2), "to": [Vector2(-60, 0), Vector2(-34, 0), Vector2(-14, 0), Vector2(8, 0), Vector2(26, 0)]}, {"from": Vector2(-92, -22), "to": [Vector2(-66, -22), Vector2(-30, -22), Vector2(-24, -38), Vector2(-8, -36), Vector2(-7.5, -8)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-98, 24), "to": [Vector2(-68, 20), Vector2(-28, 20), Vector2(-24, 37), Vector2(-9, 37), Vector2(-7.5, 8)]},
		"foot": [[Vector2(-13, -1), Vector2(-40, 0)], [Vector2(-13, 2), Vector2(-40, 0)], [Vector2(-7.5, -7), Vector2(-20, 0)], [Vector2(-7.5, 8), Vector2(-20, 0)], [Vector2(8, 0), Vector2(-20, 0)], [Vector2(8, -8), Vector2(-7, -10)], [Vector2(8, 8), Vector2(-7, 10)]],
		"arc": [[Vector2(13, 0), Vector2(-40, 0)], [Vector2(8, -15), Vector2(-7, -20)], [Vector2(8, 15), Vector2(-7, 20)]], "cav": [[Vector2(26, -14), Vector2(8, -36)], [Vector2(28, -20), Vector2(8, -36)]], "sortie": [Vector2(26, -30), Vector2(10, -36)], "player": [Vector2(-104, 2), Vector2(18, 0)],
	},
}
