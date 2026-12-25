extends RefCounted
## 雪環寨（雪原環寨）：雪原上一座矮丘，外面土堤、中間木柵、裡面再一圈木柵，一環套一環。寨裡最大的不是房子，是過冬的牲口圍場。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（C 國「雪原環寨」）；城名、格局暫定。

const RECIPE := {
	"id": "c_castle_ring", "name": "雪環寨", "kind": "城堡", "nation": "c", "note": "雪原矮丘，土堤與兩圈木柵，大牲口圍場",
	"map": 290, "mound": 3.0, "bumps": 0.3, "sun": -36.0, "yard": 26.0, "no_flank": [-1.0, 1.0], "palisade": true, "siege": {"wall_style": "c_wood"},
	"ring": [Vector2(-34, 44), Vector2(-55.1, 14.8), Vector2(-55.1, -14.8), Vector2(-40.3, -40.3), Vector2(-14.8, -55.1), Vector2(14.8, -55.1), Vector2(40.3, -40.3), Vector2(55.1, -14.8), Vector2(55.1, 14.8), Vector2(34, 44)], "gate": 0.0,
	"towers": {0: {"part": "watch"}, 1: null, 2: {"part": "watch"}, 3: null, 4: {"part": "watch"}, 5: {"part": "watch"}, 6: null, 7: {"part": "watch"}, 8: null, 9: {"part": "watch"}}, "ladders": 4,
	"wards": [{"pts": [Vector2(-9.9, 12.3), Vector2(-25.1, -0.5), Vector2(-28.6, -20), Vector2(-18.6, -37.2), Vector2(0, -44), Vector2(18.6, -37.2), Vector2(28.6, -20), Vector2(25.1, -0.5), Vector2(9.9, 12.3)], "loop": true, "wood": true, "h": 5.0, "gates": [[8, 0.5, false, "內寨門"]], "towers": {0: null, 1: null, 2: null, 3: null, 4: null, 5: null, 6: null, 7: null, 8: null}}],
	"berms": [[[Vector2(-59.4, 37.1), Vector2(-68.1, 16), Vector2(-69.7, -6.8), Vector2(-63.8, -28.8), Vector2(-51.1, -47.8), Vector2(-33, -61.7), Vector2(-11.4, -69.1), Vector2(11.4, -69.1), Vector2(33, -61.7), Vector2(51.1, -47.8), Vector2(63.8, -28.8), Vector2(69.7, -6.8), Vector2(68.1, 16), Vector2(59.4, 37.1)], 2.6, 7.0]],
	"streets": [["dirt", 6.0, [Vector2(0, 44), Vector2(0, 8)]], ["dirt", 4.6, [Vector2(-20.5, 35.5), Vector2(-32.8, 24.6), Vector2(-39.8, 9.8), Vector2(-40.5, -6.6), Vector2(-34.7, -21.9), Vector2(-23.3, -33.7), Vector2(-8.2, -40.2), Vector2(8.2, -40.2), Vector2(23.3, -33.7), Vector2(34.7, -21.9), Vector2(40.5, -6.6), Vector2(39.8, 9.8), Vector2(32.8, 24.6), Vector2(20.5, 35.5)]]],
	"mods": [
		["keep", 0, -19, 0, {"opt": {"w": 14.0, "d": 9.0, "h": 10.0}}], ["part", 0, -4, 0, {"id": "bonfire"}], ["part", 11, -3, 0, {"id": "well"}], ["barn", -13, -9, 90, {"name": "過冬糧倉"}],
		["pen", -36, 16.5, 90, {"w": 21.0, "d": 13.0, "n": 8}], ["pen", 36, 16.5, -90, {"w": 21.0, "d": 13.0, "n": 8}], ["pen", -38, -27, 55, {"w": 17.0, "d": 9.0, "n": 5}], ["pen", 38, -27, -55, {"w": 17.0, "d": 9.0, "n": 5}],
		["part", -25, -44, 40, {"id": "haystack"}], ["part", 25, -44, -40, {"id": "haystack"}], ["row", -44, -9, 90, {"ln": 16.0, "deep": 7.0}], ["row", 44, -9, -90, {"ln": 16.0, "deep": 7.0}], ["part", 20, 35, 180, {"id": "logs"}],
	],
	"forest": {"count": 60, "keep_out": 14.0},
}
