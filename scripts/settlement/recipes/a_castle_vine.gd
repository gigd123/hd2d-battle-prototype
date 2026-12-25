extends RefCounted
## 葡藤堡（葡萄丘陵堡）：城堡在丘頂一層疊一層，最高處是主堡；丘坡上是葡萄架、果園、莊園與酒窖。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（A 國「葡萄丘陵堡」）；城名、格局暫定。

const RECIPE := {
	"id": "a_castle_vine", "name": "葡藤堡", "kind": "城堡", "nation": "a", "note": "丘陵上三層城堡，坡上葡萄園、酒窖",
	"map": 300, "mound": 8.0, "hill": true, "sun": -46.0, "no_flank": [-1.0, 1.0], "yard": 29.0,
	"ring": [Vector2(-32, 38), Vector2(-42, 8), Vector2(-36, -30), Vector2(-10, -46), Vector2(22, -46), Vector2(42, -26), Vector2(44, 10), Vector2(34, 38)], "gate": 0.0,
	"towers": {2: null, 5: null}, "stairs": [0, 0.5], "ladders": 3,
	"baileys": [{"poly": [Vector2(-29, -25), Vector2(-9, -37), Vector2(20, -37), Vector2(35, -22), Vector2(35, -2), Vector2(-29, -2)], "h": 3.2, "stairs": [4, 0.52, 7.0]}, {"poly": [Vector2(-12, -32), Vector2(17, -32), Vector2(17, -11), Vector2(-12, -11)], "h": 3.2, "y": 3.2, "stairs": [2, 0.5, 6.0]}],
	"streets": [["main", 6.0, [Vector2(0, 38), Vector2(2, 10)]], ["dirt", 4.0, [Vector2(-28, 12), Vector2(34, 12)]], ["dirt", 4.6, [Vector2(0, 56), Vector2(-44, 64), Vector2(-84, 44), Vector2(-92, -20)]], ["dirt", 4.6, [Vector2(0, 56), Vector2(46, 64), Vector2(84, 42), Vector2(92, -24)]]],
	"mods": [
		["keep", 2, -14.5, 0, {"opt": {"w": 17.0, "d": 11.0, "h": 14.0}}], ["barracks", 29, -10, -90, {"opt": {"w": 12.0}}], ["barn", -23, -10, 90, {"opt": {"w": 9.0, "d": 6.0}}], ["stable", -26, 26, 90, {"stalls": 3}], ["smithy", 27, 18, -90], ["part", 17, 22, 0, {"id": "well"}],
		["winery", 84, -8, -90, {"name": "酒窖"}], ["manor", 92, 28, -90, {"name": "葡萄莊園"}], ["manor", -92, 30, 90, {"name": "果園莊園"}], ["winery", -86, -12, 90, {"name": "榨酒坊"}],
		["field", 66, -30, 20, {"w": 22.0, "d": 16.0, "crop": 2}], ["field", 58, -56, 35, {"w": 24.0, "d": 16.0, "crop": 2}], ["field", 92, -48, 20, {"w": 24.0, "d": 18.0, "crop": 2}], ["field", 20, -76, 0, {"w": 30.0, "d": 14.0, "crop": 2}], ["field", -18, -76, 0, {"w": 30.0, "d": 14.0, "crop": 2}], ["field", 0, -100, 0, {"w": 40.0, "d": 14.0, "crop": 2}],
		["field", -62, -32, -20, {"w": 20.0, "d": 16.0, "crop": 2}], ["orchard", -62, -64, 0, {"w": 26.0, "d": 20.0}], ["orchard", -98, -48, 0, {"w": 20.0, "d": 26.0}],
	],
	"forest": {"count": 150, "keep_out": 12.0},
}
