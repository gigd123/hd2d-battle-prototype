extends RefCounted
## 盤龍堡（盤山長城堡）：堡壘騎在山脊上，兩邊長城彎彎曲曲沿著山勢爬出去，一座座烽火台互相看得見；堡裡還有第二道關門。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（B 國「盤山長城堡」）；城名、格局暫定。

const RECIPE := {
	"id": "b_castle_ridge", "name": "盤龍堡", "kind": "城堡", "nation": "b", "note": "長城沿山脊蜿蜒，烽火台相望",
	"map": 320, "mound": 4.0, "sun": -34.0, "yard": 30.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-34, 38), Vector2(-40, 6), Vector2(-32, -36), Vector2(28, -38), Vector2(40, -4), Vector2(36, 38)], "gate": 2.0, "side_gates": [[2, 0.84, true, "北門"]],
	"towers": {0: {"h": 11.0, "r": 3.8}, 5: {"h": 11.0, "r": 3.8}}, "stairs": [0, 0.5], "ladders": 3,
	"slopes": [{"dir": Vector2(-1, 0), "from": 40.0, "to": 128.0, "h": 40.0, "fade": Vector2(44, 82)}, {"dir": Vector2(1, 0), "from": 40.0, "to": 128.0, "h": 44.0, "fade": Vector2(44, 82)}, {"dir": Vector2(0, -1), "from": 46.0, "to": 140.0, "h": 26.0}],
	"wards": [{"pts": [Vector2(-35, 5), Vector2(37, 5)], "towers": {0: null, 1: null}, "h": 7.5, "gates": [[0, 0.52, false, "二關門"]]},
		{"pts": [Vector2(-126, 14), Vector2(-112, -2), Vector2(-94, 2), Vector2(-80, 20), Vector2(-62, 18), Vector2(-50, 32), Vector2(-37, 37)], "towers": {0: {"r": 3.6, "h": 12.0, "top": "pav"}, 1: null, 2: {"r": 3.2, "h": 11.0, "top": "pav"}, 3: null, 4: {"r": 3.2, "h": 11.0, "top": "pav"}, 5: null, 6: null}, "h": 5.0, "climb": true},
		{"pts": [Vector2(39, 37), Vector2(52, 30), Vector2(64, 12), Vector2(84, 10), Vector2(98, -10), Vector2(114, -8), Vector2(130, -26)], "towers": {0: null, 1: null, 2: {"r": 3.2, "h": 11.0, "top": "pav"}, 3: null, 4: {"r": 3.2, "h": 11.0, "top": "pav"}, 5: null, 6: {"r": 3.6, "h": 12.0, "top": "pav"}}, "h": 5.0, "climb": true}],
	"streets": [["main", 6.4, [Vector2(2, 38), Vector2(2, -8)]], ["dirt", 4.0, [Vector2(-26, 20), Vector2(28, 20)]]],
	"mods": [
		["barracks", -18, 18, 90, {"opt": {"w": 15.0, "d": 10.0}}], ["stable", 30, 21, -90, {"stalls": 4}],
		["keep", 1, -13.5, 0, {"opt": {"w": 17.0, "d": 9.0}}], ["armoury", -25, -9, 90], ["row", 28, -11, -90, {"ln": 12.0, "deep": 6.0}], ["part", 18, 0, 0, {"id": "well"}],
		["beacon", -66, -16, 0, {"h": 6.0, "name": "西烽火台"}], ["beacon", 74, -22, 0, {"h": 6.0, "name": "東烽火台"}], ["beacon", 4, -62, 0, {"h": 6.0, "name": "北烽火台"}],
	],
	"forest": {"count": 230, "keep_out": 8.0},
}
