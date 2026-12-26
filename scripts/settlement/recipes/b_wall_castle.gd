extends RefCounted
## 北關堡（帝國軍鎮）：平原上的大軍營。方正城牆、每面固定間隔的馬面，中央大校場，兩側整排軍帳，城外還有連營。
## 依據：Leo 2026-12-25 的據點文案（B 國城堡 2）；城名、格局暫定。

const RECIPE := {
	"id": "b_wall_castle", "name": "北關堡", "kind": "城堡", "nation": "b", "note": "方正軍鎮，大校場、整排軍帳、軍械庫",
	"map": 290, "sun": -34.0, "ground": 0.8, "no_flank": [-1.0, 1.0], "yard": 32.0,
	"ring": [Vector2(-56, 52), Vector2(-56, -52), Vector2(56, -52), Vector2(56, 52)], "gate": 0.0,
	"mid_towers": [[0, 0.33], [0, 0.67], [1, 0.25], [1, 0.75], [2, 0.33], [2, 0.67]], "side_gates": [[1, 0.5]], "stairs": [0, 0.5], "ladders": 4,
	"streets": [["main", 8.0, [Vector2(0, 52), Vector2(0, -20)]], ["dirt", 6.0, [Vector2(-50, 18), Vector2(50, 18)]], ["dirt", 5.0, [Vector2(-26, 46), Vector2(-26, -44), Vector2(26, -44), Vector2(26, 46)]]],
	"mods": [
		["training", -1, 2, 0, {"w": 44.0, "d": 26.0, "open": true, "name": "大校場"}],
		["keep", 0, -18, 0],
		["tents", -41, 34, 0, {"nx": 3, "ny": 3, "name": "左營"}], ["tents", 41, 34, 0, {"nx": 3, "ny": 3, "name": "右營"}],
		["barracks", -31, 2, 90], ["barracks", 31, 2, -90], ["smithy", -34, -17, 0], ["armoury", 34, -18, 0], ["stable", -34, -30, 0, {"stalls": 6}], ["stable", 34, -30, 0, {"stalls": 6}],
		["part", 17, 36, 0, {"id": "well"}], ["supply", -18, 34, 0], ["barn", -30, -42.5, 0], ["barn", 32, -42.5, 0],
		["tents", -86, 16, 0, {"nx": 4, "ny": 4, "name": "城外西營"}], ["tents", 86, 16, 0, {"nx": 4, "ny": 4, "name": "城外東營"}], ["tents", -86, -30, 0, {"nx": 4, "ny": 3, "name": "城外北營"}], ["pen", 86, -28, 0, {"w": 26.0, "d": 18.0, "kinds": ["goat", "sheep", "sheep", "pig"]}],
	],
	"forest": {"count": 130, "keep_out": 10.0},
}
