extends RefCounted
## 南關堡（帝國山脊關隘）：卡在兩座山中間的窄路。三道牆、三座門一關接一關，城牆順著山脊往兩邊爬，山上有高瞭望塔。
## 依據：Leo 2026-12-25 的據點文案（B 國城堡 1）；城名、格局暫定。攻城戰只打最前面那道牆，後面兩關是背景。

const RECIPE := {
	"id": "b_wall_south", "name": "南關堡", "kind": "城堡", "nation": "b", "note": "兩山之間三道關門，城牆爬上山脊",
	"map": 280, "sun": -36.0, "wall_h": 8.0,
	"ring": [Vector2(-32, 46), Vector2(-33, -58), Vector2(33, -58), Vector2(32, 46)], "gate": 0.0,
	"towers": {0: {"h": 11.5, "r": 3.8}, 3: {"h": 11.5, "r": 3.8}}, "crags": [0, 2], "side_gates": [[1, 0.5, true, "北關門"]], "ladders": 2,
	"slopes": [{"dir": Vector2(-1, 0), "from": 18.0, "to": 88.0, "h": 46.0, "fade": Vector2(46, 78)}, {"dir": Vector2(1, 0), "from": 18.0, "to": 88.0, "h": 46.0, "fade": Vector2(46, 78)}],
	"wards": [{"pts": [Vector2(-31, 9), Vector2(31, 9)], "towers": {0: null, 1: null}, "h": 8.0, "gates": [[0, 0.5, false, "中關門"]]},
		{"pts": [Vector2(-31, -26), Vector2(31, -26)], "towers": {0: null, 1: null}, "h": 8.0, "gates": [[0, 0.5, false, "內關門"]]},
		{"pts": [Vector2(-92, 28), Vector2(-72, 34), Vector2(-52, 40), Vector2(-36, 46)], "towers": {0: {"r": 3.6, "h": 15.0, "top": "pav"}, 1: {"r": 3.0, "h": 10.0}, 2: {"r": 3.0, "h": 11.0}, 3: null}, "h": 5.4, "climb": true},
		{"pts": [Vector2(36, 46), Vector2(52, 41), Vector2(70, 36), Vector2(90, 26)], "towers": {0: null, 1: {"r": 3.0, "h": 11.0}, 2: {"r": 3.0, "h": 10.0}, 3: {"r": 3.6, "h": 15.0, "top": "pav"}}, "h": 5.4, "climb": true}],
	"streets": [["main", 7.0, [Vector2(0, 46), Vector2(0, -58)]], ["dirt", 7.0, [Vector2(0, -58), Vector2(4, -90), Vector2(-4, -144)]]],
	"mods": [
		["training", -21, 26, 0, {"w": 15.0, "d": 18.0}], ["stable", 25, 27, -90, {"stalls": 6}],
		["keep", -8, -8.5, 90, {"opt": {"w": 16.0, "d": 9.0}}], ["barracks", 11, -8.5, -90, {"opt": {"w": 19.0}}],
		["row", -9, -42, 90, {"ln": 24.0, "deep": 6.0}], ["armoury", 18, -34, 0], ["supply", 18, -48, 0], ["part", -22, -50, 0, {"id": "well"}],
		["tower", -23, -38.5, 0, {"opt": {"r": 3.2, "h": 16.0, "top": "pav"}, "name": "瞭望塔"}],
	],
	"forest": {"count": 260, "keep_out": 8.0},
}
