extends RefCounted
## 冰池村（C 國村莊，暫定）：木屋繞著結冰的池塘，中間一堆營火，北邊有馴鹿圍欄。

const RECIPE := {
	"id": "c_village_pond", "name": "冰池村", "kind": "村莊", "nation": "c", "note": "木屋繞著冰池",
	"map": 230, "sun": -35.0, "bumps": 0.6, "spawn": Vector2(-10, 58), "forest": {"count": 260, "keep_out": 12.0},
	"streets": [["dirt", 4.6, [Vector2(-20, 118), Vector2(-10, 60), Vector2(-14, 26), Vector2(-24, 4), Vector2(-14, -18), Vector2(10, -24), Vector2(28, -8), Vector2(26, 14), Vector2(8, 26), Vector2(-14, 26)]]],
	"mods": [
		["pond", 3, 2, 0, {"rx": 13.0, "rz": 9.0}],
		["house", -28, 18, 80], ["house", -31, 0, 90], ["house", -24, -22, 40], ["house", 0, -29, 5], ["house", 20, -26, -25], ["house", 36, -8, -80], ["house", 33, 18, -120], ["house", 10, 34, 180],
		["barn", -30, 38, 100], ["pen", 46, -34, 200, {"w": 18.0, "d": 12.0}],
		["part", -14, 14, 0, {"id": "bonfire"}], ["part", -11, 16.5, -140, {"id": "bench"}], ["part", -17.4, 14.6, 100, {"id": "bench"}], ["part", -40, 8, 90, {"id": "woodshed"}], ["part", 42, 4, -90, {"id": "woodshed"}], ["part", 12, -40, 0, {"id": "logs"}],
	],
	"places": [["村口", -10, 53, "出口：之後接大地圖"]],
	"people": [["folk", [Vector2(-12, 16)], Vector2(-0.6, -0.6)], ["folk", [Vector2(-16, 40), Vector2(-14, 26), Vector2(-24, 4)]], ["folk", [Vector2(28, -4), Vector2(26, 12)]]],
}
