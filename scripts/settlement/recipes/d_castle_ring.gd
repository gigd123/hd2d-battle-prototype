extends RefCounted
## 圓環寨（環形木寨）：大草原上一座正圓的木寨，東西南北四座門，兩條大路在正中央的集會廣場交會。佔地很大，裡面就是領主長屋和幾排營房。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（D 國「環形木寨」）；城名、格局暫定。四座門都能走，但攻城只打南門。

const RECIPE := {
	"id": "d_castle_ring", "name": "圓環寨", "kind": "城堡", "nation": "d", "note": "大草原上的圓形木寨，四座對稱城門",
	"map": 290, "bumps": 0.4, "sun": -44.0, "ground": 0.35, "yard": 30.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-34, 46), Vector2(-50, 28), Vector2(-57, 12), Vector2(-57, -12), Vector2(-47, -34), Vector2(-32, -48), Vector2(-12, -57), Vector2(12, -57), Vector2(32, -48), Vector2(47, -34), Vector2(57, -12), Vector2(57, 12), Vector2(50, 28), Vector2(34, 46)], "gate": 0.0,
	"towers": {0: null, 13: null, 2: null, 3: null, 6: null, 7: null, 10: null, 11: null, 4: null, 9: null, 5: null, 8: null, 1: null, 12: null}, "side_gates": [[2, 0.5, true, "西門"], [6, 0.5, true, "北門"], [10, 0.5, true, "東門"]], "stairs": [0, 0.5], "ladders": 4,
	"streets": [["dirt", 6.4, [Vector2(0, 46), Vector2(0, -57)]], ["dirt", 6.4, [Vector2(-57, 0), Vector2(57, 0)]], ["dirt", 4.4, [Vector2(-21.5, 37.2), Vector2(-31.8, 29), Vector2(-39.1, 18), Vector2(-42.7, 5.3), Vector2(-42.3, -7.9), Vector2(-37.9, -20.3), Vector2(-29.9, -30.9), Vector2(-19.2, -38.5), Vector2(-6.6, -42.5), Vector2(6.6, -42.5), Vector2(19.2, -38.5), Vector2(29.9, -30.9), Vector2(37.9, -20.3), Vector2(42.3, -7.9), Vector2(42.7, 5.3), Vector2(39.1, 18), Vector2(31.8, 29), Vector2(21.5, 37.2)]], ["dirt", 6.0, [Vector2(-57, 0), Vector2(-100, 6), Vector2(-150, -4)]], ["dirt", 6.0, [Vector2(57, 0), Vector2(104, -8), Vector2(150, 4)]], ["dirt", 6.0, [Vector2(0, -57), Vector2(6, -100), Vector2(0, -150)]]],
	"mods": [
		["plaza", 0, 4, 0, {"mid": "none"}], ["lord", 0, -14, 0, {"name": "領主長屋", "opt": {"w": 26.0, "d": 9.0}}],
		["barracks", -31, 19, 90, {"opt": {"w": 18.0}}], ["barracks", 31, 19, -90, {"opt": {"w": 18.0}}], ["row", -28, -15, 90, {"ln": 24.0, "deep": 9.0}], ["row", 28, -15, -90, {"ln": 24.0, "deep": 9.0}],
		["stable", -22, -42, 0, {"stalls": 4}], ["barn", 22, -40, 0], ["part", -11, 14, 0, {"id": "bonfire"}], ["part", 12, 14, 0, {"id": "well"}], ["training", 19, 34, 0, {"w": 10.0, "d": 9.0, "open": true}],
		["pen", -92, -34, 40, {"w": 22.0, "d": 14.0}], ["pen", 90, 34, 200, {"w": 22.0, "d": 14.0}], ["farmstead", 98, -40, -90], ["tents", -88, 40, 90, {"nx": 2, "ny": 2}],
	],
	"forest": {"count": 46, "keep_out": 18.0},
}
