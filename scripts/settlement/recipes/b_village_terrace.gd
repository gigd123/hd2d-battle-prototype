extends RefCounted
## 梯田村（B 國村莊模板，暫定）：一排農舍靠著山腳，屋後三層水田一階一階往上。

const RECIPE := {
	"id": "b_village_terrace", "name": "梯田村", "kind": "村莊", "nation": "b", "note": "山腳一排農舍，屋後三層梯田",
	"map": 240, "sun": -30.0, "bumps": 0.4, "spawn": Vector2(-66, 14), "face": Vector2(1, 0), "forest": {"count": 200, "keep_out": 12.0},
	"slopes": [{"dir": Vector2(0, -1), "from": 58.0, "to": 118.0, "h": 24.0}],
	"baileys": [
		{"poly": [Vector2(-54, -66), Vector2(54, -66), Vector2(54, -14), Vector2(-54, -14)], "h": 1.5, "stairs": [2, 0.5, 3.4], "open": [0]},
		{"poly": [Vector2(-54, -66), Vector2(54, -66), Vector2(54, -32), Vector2(-54, -32)], "h": 1.5, "y": 1.5, "stairs": [2, 0.5, 3.4], "open": [0]},
		{"poly": [Vector2(-54, -66), Vector2(54, -66), Vector2(54, -50), Vector2(-54, -50)], "h": 1.5, "y": 3.0, "stairs": [2, 0.5, 3.4], "open": [0]}],
	"streets": [["dirt", 5.0, [Vector2(-122, 18), Vector2(-66, 14), Vector2(0, 12), Vector2(60, 14), Vector2(122, 22)]], ["dirt", 3.2, [Vector2(0, 12), Vector2(0, -8)]], ["dirt", 3.4, [Vector2(10, 12), Vector2(14, 40), Vector2(8, 122)]]],
	"mods": [
		["row", -28, 7, 0, {"ln": 48.0, "deep": 6.5}], ["row", 28, 7, 0, {"ln": 48.0, "deep": 6.5}], ["row", -22, 18, 180, {"ln": 26.0}], ["house", 28, 18, 180, {"v": 0}], ["barn", 50, 20, 180], ["pen", -44, 28, 0, {"w": 14.0, "d": 10.0}], ["part", 3.6, 17, 0, {"id": "well"}], ["part", 18, 22, 0, {"id": "drying"}],
		["field", -28, -23.5, 0, {"w": 46.0, "d": 13.0, "paddy": true}], ["field", 28, -23.5, 0, {"w": 46.0, "d": 13.0, "paddy": true}], ["field", -28, -41.5, 0, {"w": 46.0, "d": 13.0, "paddy": true}], ["field", 28, -41.5, 0, {"w": 46.0, "d": 13.0, "paddy": true}], ["field", -28, -58.5, 0, {"w": 46.0, "d": 11.0, "paddy": true}], ["field", 28, -58.5, 0, {"w": 46.0, "d": 11.0, "paddy": true}],
		["field", 36, 46, 0, {"w": 28.0, "d": 18.0, "crop": 2}], ["orchard", -20, 48, 0, {"w": 26.0, "d": 16.0}],
	],
	"places": [["村口", -60, 14, "出口：之後接大地圖"], ["梯田", 0, -20, ""], ["水井", 3.6, 20, ""]],
	"people": [["folk", [Vector2(-52, 13), Vector2(0, 12), Vector2(52, 14)]], ["folk", [Vector2(0, -44), Vector2(0, 8)]]],
	"raid": {
		"clear": Rect2(-120, -10, 64, 80),
		"lanes": [{"from": Vector2(-94, 16), "to": [Vector2(-62, 14), Vector2(-40, 13), Vector2(-16, 12), Vector2(4, 12), Vector2(26, 13)]}, {"from": Vector2(-90, 42), "to": [Vector2(-62, 44), Vector2(-41, 37.5), Vector2(-14, 34), Vector2(6, 34), Vector2(10, 16)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-100, 54), "to": [Vector2(-66, 62), Vector2(-20, 64), Vector2(10, 60), Vector2(13, 42), Vector2(11, 16)]},
		"foot": [[Vector2(-10, 10), Vector2(-40, 13)], [Vector2(-10, 14.5), Vector2(-40, 13)], [Vector2(-3, 12), Vector2(-40, 13)], [Vector2(10, 28), Vector2(-14, 36)], [Vector2(5, 10), Vector2(-20, 12)], [Vector2(6, 15), Vector2(-20, 12)], [Vector2(0, 3), Vector2(-10, 12)]],
		"arc": [[Vector2(14, 12), Vector2(-40, 13)], [Vector2(20, 13), Vector2(-40, 13)], [Vector2(14, 20), Vector2(-10, 30)]], "cav": [[Vector2(52, 38), Vector2(10, 66)], [Vector2(60, 38), Vector2(10, 66)]], "sortie": [Vector2(48, 60), Vector2(16, 64)], "player": [Vector2(-104, 16), Vector2(12, 13)],
	},
}
