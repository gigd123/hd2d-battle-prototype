extends RefCounted
## 合院村（B 國村莊模板，暫定）：一座座灰磚合院排成兩排，中間一條巷子；村口大樹下有涼亭，前面是曬穀場。

const RECIPE := {
	"id": "b_village_court", "name": "合院村", "kind": "村莊", "nation": "b", "note": "兩排合院、村口大樹與涼亭",
	"map": 240, "sun": 24.0, "bumps": 0.5, "spawn": Vector2(0, 66), "forest": {"count": 170, "keep_out": 14.0},
	"streets": [["dirt", 5.0, [Vector2(6, 122), Vector2(0, 68), Vector2(0, 30), Vector2(0, -40)]], ["dirt", 4.6, [Vector2(-122, 4), Vector2(-60, 0), Vector2(0, 0), Vector2(44, 0)]]],
	"mods": [
		["house", -14, -4, 0, {"farm": false, "v": 0, "opt": {"kind": "village"}}], ["house", -32, -4, 0, {"farm": false, "v": 2, "opt": {"kind": "village"}}], ["house", 14, -4, 0, {"farm": false, "v": 2, "opt": {"kind": "village"}}], ["house", 32, -4, 0, {"farm": false, "v": 0, "opt": {"kind": "village"}}], ["row", -25, -22, 0, {"ln": 38.0}], ["row", 24, -22, 0, {"ln": 34.0}],
		["house", -14, 4, 180, {"farm": false, "v": 2, "opt": {"kind": "village"}}], ["house", 15, 4, 180, {"farm": false, "v": 0, "opt": {"kind": "village"}}], ["farmstead", 34, 5, 180, {"garden": -1.0}], ["garden", 13, 34, 0, {"name": "村口涼亭"}], ["barn", -20, 30, 90], ["part", -8, 34, 0, {"id": "drying"}], ["part", -8, 40, 15, {"id": "drying"}], ["pen", -44, 16, 0, {"w": 14.0, "d": 10.0}],
		["field", 34, 40, 0, {"w": 22.0, "d": 14.0, "paddy": true}], ["field", 34, 56, 0, {"w": 22.0, "d": 14.0, "paddy": true}], ["field", -46, 42, 0, {"w": 26.0, "d": 20.0, "crop": 2}], ["field", 54, -22, 0, {"w": 16.0, "d": 26.0, "crop": 0}], ["part", 6, 24, 0, {"id": "well"}],
	],
	"trees": [[7, 44, 1.7], [-6, -36, 1.1], [7, -38, 1.0]],
	"places": [["村口", 0, 60, "出口：之後接大地圖"], ["曬穀場", -8, 37, ""], ["水井", 6, 27, ""]],
	"people": [["folk", [Vector2(0, 52), Vector2(0, 0), Vector2(-40, 0)]], ["folk", [Vector2(36, 0), Vector2(0, 0), Vector2(0, -32)]], ["folk", [Vector2(-4, 37)], Vector2(-1, 0)]],
	"raid": {
		"clear": Rect2(-120, -46, 56, 100),
		"lanes": [{"from": Vector2(-94, 3), "to": [Vector2(-62, 0), Vector2(-40, 0), Vector2(-18, 0), Vector2(0, 0), Vector2(18, 0)]}, {"from": Vector2(-90, 28), "to": [Vector2(-64, 28), Vector2(-34, 30), Vector2(-14, 24), Vector2(0, 28), Vector2(0, 10)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-98, -24), "to": [Vector2(-70, -20), Vector2(-52, -18), Vector2(-24, -19.5), Vector2(0, -20), Vector2(0, -6)]},
		"foot": [[Vector2(-11, -1.4), Vector2(-40, 0)], [Vector2(-11, 1.8), Vector2(-40, 0)], [Vector2(-4, 0), Vector2(-40, 0)], [Vector2(0, 20), Vector2(0, 50)], [Vector2(3, -1), Vector2(-20, 0)], [Vector2(3, 3), Vector2(-20, 0)], [Vector2(0, -16), Vector2(-24, -19.5)]],
		"arc": [[Vector2(10, 0), Vector2(-40, 0)], [Vector2(16, 0), Vector2(-40, 0)], [Vector2(24, 0), Vector2(-10, 0)]], "cav": [[Vector2(44, -3), Vector2(0, -40)], [Vector2(50, -3), Vector2(0, -40)]], "sortie": [Vector2(22, -20), Vector2(0, -24)], "player": [Vector2(-104, 3), Vector2(8, 0)],
	},
}
