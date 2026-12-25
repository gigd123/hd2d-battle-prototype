extends RefCounted
## 驛道村（B 國村莊模板，暫定）：石板官道筆直穿過，路邊客棧、馬廄、糧商，農舍在店鋪後面。

const RECIPE := {
	"id": "b_village_road", "name": "驛道村", "kind": "村莊", "nation": "b", "note": "官道邊的客棧、馬廄與農舍",
	"map": 240, "sun": 28.0, "bumps": 0.5, "spawn": Vector2(-66, 0), "face": Vector2(1, 0), "forest": {"count": 170, "keep_out": 14.0},
	"streets": [["main", 6.0, [Vector2(-122, 0), Vector2(122, 0)]], ["dirt", 3.6, [Vector2(-4, 2), Vector2(-4, 40), Vector2(-20, 60), Vector2(-24, 122)]], ["dirt", 3.6, [Vector2(16, -2), Vector2(16, -40), Vector2(30, -60), Vector2(34, -122)]]],
	"mods": [
		["house", -29, -5, 0, {"v": 0, "opt": {"w": 14.0, "d": 7.0, "shed": "shake"}}], ["house", -12, -5, 0, {"v": 2, "opt": {"w": 12.0, "d": 6.4}}], ["part", -34, -4, 0, {"id": "banner", "opt": {"h": 5.0}}], ["part", -24.4, -4, 0, {"id": "banner", "opt": {"h": 5.0}}], ["part", -30.5, -3.8, 0, {"id": "table"}], ["part", -8, -4, 0, {"id": "clutter", "opt": {"n": 5}}], ["row", 36, -5, 0, {"ln": 28.0}], ["row", -28, 5, 180, {"ln": 34.0}], ["stable", 12, 6, 180, {"stalls": 4, "name": "驛站馬廄"}], ["house", 34, 6, 180, {"v": 0}], ["farmstead", 12, -24, 90, {"garden": -1.0}], ["farmstead", -8, 30, 90, {"garden": 1.0}], ["farmstead", 21, -30, -90, {"garden": 1.0}],
		["field", 24, 40, 0, {"w": 30.0, "d": 22.0, "crop": 1}], ["field", -38, -36, 0, {"w": 34.0, "d": 22.0, "crop": 1}], ["field", 58, -34, 0, {"w": 24.0, "d": 22.0, "crop": 2}], ["field", -48, 40, 0, {"w": 30.0, "d": 20.0, "crop": 0}], ["barn", 58, 8, 180],
		["part", -42, -4, 20, {"id": "signpost"}], ["part", 24, 5, 90, {"id": "cart", "opt": {"load": "crate"}}], ["part", 3, -4.6, 0, {"id": "well"}],
	],
	"trees": [[-50, -5, 1.2], [-50, 6, 1.1], [54, -6, 1.1], [3, 14, 1.0]],
	"places": [["村口", -60, 0, "出口：之後接大地圖"], ["水井", 3, -1.6, ""], ["客棧", -29, -2.6, "之後開放"], ["糧行", -12, -2.6, "之後開放買賣"]],
	"people": [["folk", [Vector2(-50, 1), Vector2(0, -1), Vector2(50, 1)]], ["folk", [Vector2(16, -30), Vector2(16, -2), Vector2(-2, 2), Vector2(-4, 34)]]],
	"raid": {
		"clear": Rect2(-120, -50, 48, 100),
		"lanes": [{"from": Vector2(-94, 0), "to": [Vector2(-60, 0), Vector2(-34, 0), Vector2(-12, 0), Vector2(10, 0), Vector2(34, 0)]}, {"from": Vector2(-92, 24), "to": [Vector2(-66, 24), Vector2(-40, 24), Vector2(-14, 22), Vector2(-4, 18), Vector2(-2, 4)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-100, -28), "to": [Vector2(-72, -20), Vector2(-44, -20), Vector2(-10, -20), Vector2(0, -14), Vector2(4, 0)]},
		"foot": [[Vector2(-8, -2), Vector2(-40, 0)], [Vector2(-8, 3), Vector2(-40, 0)], [Vector2(-1, 0), Vector2(-40, 0)], [Vector2(-4, 16), Vector2(-20, 22)], [Vector2(8, -2), Vector2(-20, 0)], [Vector2(8, 3), Vector2(-20, 0)], [Vector2(2, -13), Vector2(-10, -20)]],
		"arc": [[Vector2(16, 0), Vector2(-40, 0)], [Vector2(22, -1), Vector2(-40, 0)], [Vector2(30, 1), Vector2(-10, 0)]], "cav": [[Vector2(4, -42), Vector2(-10, -20)], [Vector2(4, -50), Vector2(-10, -22)]], "sortie": [Vector2(-8, -22), Vector2(-52, -20)], "player": [Vector2(-104, 0), Vector2(12, 0)],
	},
}
