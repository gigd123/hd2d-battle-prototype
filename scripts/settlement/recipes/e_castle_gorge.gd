extends RefCounted
## 鐵峽堡（艾森哈特西谷口城堡）：卡在谷口最窄的地方，正面城牆兩端直接頂著山壁，沒有路可以繞。八角角台、厚牆，內院有鍛造場，後門通往谷裡。
## 依據：Leo 2026-12-25（守谷口的據點城牆兩側接山壁；E 國城牆約是其他國家的 1.2 倍高）；城名、格局暫定。

const RECIPE := {
	"id": "e_castle_gorge", "name": "鐵峽堡", "kind": "城堡", "nation": "e", "note": "守西谷口，城牆兩端接山壁",
	"map": 260, "mound": 1.5, "sun": -35.0,
	"ring": [Vector2(-32, 38), Vector2(-37, -4), Vector2(-24, -42), Vector2(26, -42), Vector2(38, -4), Vector2(34, 38)], "gate": 3.0,
	"towers": {1: null, 4: null}, "crags": [0, 1, 3, 4], "crag_h": Vector2(13, 17), "side_gates": [[2, 0.72, true, "谷內門"]], "stairs": [2, 0.27], "ladders": 2,
	"slopes": [{"dir": Vector2(-1, 0), "from": 18.0, "to": 78.0, "h": 52.0, "fade": Vector2(29, 40), "back": Vector2(-44, -92)}, {"dir": Vector2(1, 0), "from": 18.0, "to": 78.0, "h": 52.0, "fade": Vector2(29, 40), "back": Vector2(-44, -92)},
		{"dir": Vector2(-1, 0), "from": 66.0, "to": 124.0, "h": 48.0, "fade": Vector2(29, 40)}, {"dir": Vector2(1, 0), "from": 66.0, "to": 124.0, "h": 48.0, "fade": Vector2(29, 40)}],
	"streets": [["main", 6.4, [Vector2(3, 38), Vector2(3, 4), Vector2(0, -14)]], ["main", 4.0, [Vector2(-20, 12), Vector2(22, 10)]], ["dirt", 4.4, [Vector2(3, 2), Vector2(12, -4), Vector2(12, -42), Vector2(8, -80), Vector2(12, -134)]]],
	"mods": [
		["keep", 0, -16.5, 0], ["barracks", -22, 13, 90], ["smithy", 24, 8, -90], ["stable", -22, -9, 90, {"stalls": 3}], ["training", 21, -13, 0, {"w": 11.0, "d": 10.0}],
		["part", -7, 6, 0, {"id": "well"}],
		["crag", -45, 40.5, 6, {"ln": 15.0, "h": 20.0}], ["crag", -57, 43.5, 6, {"ln": 16.0, "h": 30.0}], ["crag", -71, 42.5, -4, {"ln": 18.0, "h": 38.0}], ["crag", -87, 45.5, 6, {"ln": 20.0, "h": 44.0}], ["crag", -105, 43.5, 6, {"ln": 22.0, "h": 46.0}],
		["crag", 47, 40.5, -6, {"ln": 15.0, "h": 20.0}], ["crag", 59, 43.5, -6, {"ln": 16.0, "h": 30.0}], ["crag", 73, 42.5, 4, {"ln": 18.0, "h": 38.0}], ["crag", 89, 45.5, -6, {"ln": 20.0, "h": 44.0}], ["crag", 107, 43.5, -6, {"ln": 22.0, "h": 46.0}],
	],
	"forest": {"count": 200, "keep_out": 9.0},
}
