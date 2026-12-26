extends RefCounted
## 漁岸村（D 國村莊模板，暫定）：一長排漁家面海，棧橋停長船，岸邊船台與曬魚架。

const RECIPE := {
	"id": "d_village_shore", "name": "漁岸村", "kind": "村莊", "nation": "d", "note": "面海的漁村，棧橋、船台與曬魚架",
	"map": 250, "sun": 34.0, "bumps": 0.5, "spawn": Vector2(-66, 6), "face": Vector2(1, 0), "forest": {"count": 170, "keep_out": 14.0},
	"waters": [{"poly": [Vector2(-140, 44), Vector2(-90, 40), Vector2(-50, 36), Vector2(-14, 33), Vector2(20, 33), Vector2(52, 35), Vector2(90, 44), Vector2(140, 40), Vector2(140, 140), Vector2(-140, 140)], "depth": 2.4, "soft": 6.0}],
	"streets": [["dirt", 5.0, [Vector2(-126, 2), Vector2(-66, 6), Vector2(0, 7), Vector2(60, 6), Vector2(126, 0)]], ["dirt", 4.0, [Vector2(0, 7), Vector2(0, 28)]], ["dirt", 3.6, [Vector2(4, 6), Vector2(4, -22), Vector2(12, -50), Vector2(10, -126)]]],
	"mods": [
		["row", -26, 1, 0, {"ln": 46.0}], ["row", 31, 1, 0, {"ln": 42.0}], ["harbor", 0, 33, 0, {"n": 2, "ln": 15.0, "gap": 15.0}], ["shipyard", 38, 32.5, 0, {"done": false}], ["fishery", -30, 25, 0], ["house", -46, 13, 180, {"v": 0}], ["house", 58, 13, 180, {"v": 1}], ["watch", -62, 24, 0],
		["farmstead", -10, -26, 90, {"garden": 1.0, "v": 1}], ["barn", 22, -24, 0], ["pen", 40, -28, 0, {"w": 15.0, "d": 11.0, "kinds": ["goat", "goat", "sheep", "pig"]}], ["field", -42, -28, 0, {"w": 28.0, "d": 18.0, "crop": 1}],
		["part", -12, 14, 0, {"id": "well"}], ["part", 16, 13, 30, {"id": "fishrack"}], ["part", -14, 22, 90, {"id": "fishrack"}], ["part", 11, 18, 0, {"id": "clutter", "opt": {"n": 5}}],
	],
	"places": [["村口", -60, 6, "出口：之後接大地圖"], ["水井", -12, 17, ""]],
	"people": [["folk", [Vector2(-54, 6), Vector2(0, 7), Vector2(54, 6)]], ["folk", [Vector2(0, 26), Vector2(0, 7), Vector2(4, -20)]]],
	"raid": {
		"clear": Rect2(-124, -46, 56, 80),
		"lanes": [{"from": Vector2(-96, 4), "to": [Vector2(-62, 6), Vector2(-38, 7), Vector2(-16, 7), Vector2(4, 7), Vector2(24, 7)]}, {"from": Vector2(-94, 24), "to": [Vector2(-74, 24), Vector2(-50, 24), Vector2(-40, 17), Vector2(-18, 14), Vector2(-4, 14)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-100, -34), "to": [Vector2(-72, -42), Vector2(-42, -42), Vector2(-20, -42), Vector2(2, -30), Vector2(4, -6)]},
		"foot": [[Vector2(-12, 5), Vector2(-40, 7)], [Vector2(-12, 9), Vector2(-40, 7)], [Vector2(-5, 7), Vector2(-40, 7)], [Vector2(-2, 18), Vector2(-18, 14)], [Vector2(4, -9), Vector2(2, -30)], [Vector2(8, 5), Vector2(-20, 7)], [Vector2(8, 9), Vector2(-20, 7)]],
		"arc": [[Vector2(1, 3), Vector2(-40, 7)], [Vector2(14, 7), Vector2(-40, 7)], [Vector2(3, 13), Vector2(-20, 14)]], "cav": [[Vector2(24, -46), Vector2(-30, -44)], [Vector2(32, -48), Vector2(-30, -44)]], "sortie": [Vector2(-6, -46), Vector2(-54, -42)], "player": [Vector2(-106, 4), Vector2(18, 7)],
	},
}
