extends RefCounted
## 八方堡：平原上一座端正的八角堡，外圈八角、裡圈也是八角，正中央一座鼓樓看得到每一個方向。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "b_castle_eight", "name": "八方堡", "kind": "城堡", "nation": "b", "note": "平原八角雙層城，中央鼓樓",
	"map": 290, "bumps": 0.4, "sun": -42.0, "ground": 0.7, "yard": 31.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-26, 46), Vector2(-52, 20), Vector2(-52, -18), Vector2(-26, -44), Vector2(26, -44), Vector2(52, -18), Vector2(52, 20), Vector2(26, 46)], "gate": 0.0, "towers": {0: {"r": 3.4}, 7: {"r": 3.4}}, "stairs": [1, 0.6], "ladders": 2,
	"wards": [{"pts": [Vector2(-13, 9), Vector2(-30, -5), Vector2(-30, -21), Vector2(-14, -35), Vector2(14, -35), Vector2(30, -21), Vector2(30, -5), Vector2(13, 9)], "loop": true, "h": 9.5, "gates": [[7, 0.5, false, "內城門"]], "towers": {0: null, 7: null}}],
	"streets": [["main", 6.4, [Vector2(0, 46), Vector2(0, -6)]], ["main", 5.0, [Vector2(-20, 24), Vector2(-40, 14), Vector2(-40, -14), Vector2(-20, -37), Vector2(20, -37), Vector2(40, -14), Vector2(40, 14), Vector2(20, 24)]]],
	"mods": [
		["tower", 0, -12, 0, {"name": "八方樓", "door": "hall", "opt": {"r": 5.0, "h": 17.0, "top": "pav"}}], ["barn", -18, -13, 90, {"name": "糧倉"}], ["armoury", 18, -13, -90],
		["row", -42, 0, 90, {"ln": 26.0, "deep": 7.0}], ["row", 42, 0, -90, {"ln": 26.0, "deep": 7.0}], ["stable", -29, 32, 135, {"stalls": 4}], ["part", 26, 30, 0, {"id": "well"}], ["supply", 34, 24, -45],
		["tents", 90, 30, -90, {"nx": 3, "ny": 3, "name": "屯兵營"}], ["field", -92, -20, 0, {"w": 28.0, "d": 34.0}], ["farmstead", -90, 22, 90],
	],
	"forest": {"count": 90, "keep_out": 12.0},
}
