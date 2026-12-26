extends RefCounted
## 四道堡（十字大道堡）：四條大路在這裡交會，四面各一座城門，中央一座高塔看著四方；城外有騎士營地和商旅驛站。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（A 國「十字大道堡」）；城名、格局暫定。四面城門都開著可以走，攻城戰只打南門。

const RECIPE := {
	"id": "a_castle_cross", "name": "四道堡", "kind": "城堡", "nation": "a", "note": "四面城門、中央高塔，城外騎士營與驛站",
	"map": 290, "sun": -32.0, "no_flank": [-1.0, 1.0], "yard": 29.0,
	"ring": [Vector2(-34, 42), Vector2(-46, 30), Vector2(-46, -30), Vector2(-34, -42), Vector2(34, -42), Vector2(46, -30), Vector2(46, 30), Vector2(34, 42)], "gate": 0.0,
	"towers": {1: {"shape": "square", "r": 3.0, "h": 9.6}, 2: {"shape": "square", "r": 3.0, "h": 9.6}, 5: {"shape": "square", "r": 3.0, "h": 9.6}, 6: {"shape": "square", "r": 3.0, "h": 9.6}},
	"side_gates": [[1, 0.5, true, "西門"], [3, 0.5, true, "北門"], [5, 0.5, true, "東門"]], "stairs": [1, 0.18], "ladders": 3,
	"streets": [["main", 7.0, [Vector2(0, 42), Vector2(0, 8)]], ["main", 7.0, [Vector2(-46, 0), Vector2(46, 0)]], ["main", 7.0, [Vector2(0, -8), Vector2(0, -42)]], ["dirt", 6.0, [Vector2(-46, 0), Vector2(-90, 2), Vector2(-146, -8)]], ["dirt", 6.0, [Vector2(46, 0), Vector2(90, -4), Vector2(146, 6)]], ["dirt", 6.0, [Vector2(0, -42), Vector2(2, -90), Vector2(-6, -146)]]],
	"mods": [
		["tower", 0, 0, 0, {"opt": {"shape": "square", "r": 5.0, "h": 23.0, "flag": true}, "name": "中央高塔"}],
		["keep", 22, -16, 0, {"opt": {"w": 17.0, "d": 11.0, "h": 11.0}, "name": "騎士大廳"}], ["barracks", -22, -11, 0], ["armoury", -20, -28, 0], ["stable", 33, 22, -90, {"stalls": 5}], ["smithy", -34, 20, 90], ["part", 9, -11, 0, {"id": "well"}],
		["tents", 86, 28, 0, {"nx": 4, "ny": 2, "name": "騎士駐地"}], ["tents", 86, -34, 0, {"nx": 4, "ny": 2, "name": "騎士駐地"}], ["training", 120, -34, 0, {"w": 18.0, "d": 14.0}],
		["row", -78, -8, 0, {"ln": 34.0, "shops": ["mug", "horseshoe"]}], ["market", -80, 22, 0, {"w": 24.0, "d": 16.0, "stalls": 6}], ["stable", -108, -10, 0, {"stalls": 5, "name": "商旅馬棚"}], ["supply", -108, 16, 0],
	],
	"forest": {"count": 170, "keep_out": 10.0},
}
