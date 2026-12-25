extends RefCounted
## 寒原堡（森林木石堡）：藏在針葉林與雪地裡的小堡。外圈是木柵，正面與內堡是石牆，四角與林子裡立著一層層往上收的木造瞭望塔。
## 依據：Leo 2026-12-25 的據點文案（C 國城堡 2）；城名、格局暫定。

const RECIPE := {
	"id": "c_castle_east", "name": "寒原堡", "kind": "城堡", "nation": "c", "note": "針葉林裡的木石堡，木柵、多層瞭望塔",
	"map": 260, "sun": -46.0, "wall_h": 6.6, "no_flank": [-1.0, 1.0], "yard": 31.0,
	"ring": [Vector2(-34, 38), Vector2(-46, 14), Vector2(-42, -20), Vector2(-18, -42), Vector2(18, -40), Vector2(44, -22), Vector2(46, 12), Vector2(32, 38)], "gate": 2.0,
	"wood": [0, 1, 2, 3, 4, 5, 6], "towers": {1: {"part": "watch"}, 2: null, 3: {"part": "watch"}, 4: {"part": "watch"}, 5: null, 6: {"part": "watch"}}, "ladders": 3,
	"wards": [{"pts": [Vector2(-20, 4), Vector2(-20, -26), Vector2(20, -26), Vector2(20, 4)], "loop": true, "h": 5.0, "gates": [[3, 0.55, false, "石堡門"]], "towers": {0: {"r": 2.6, "h": 8.0}, 1: {"r": 2.6, "h": 8.0}, 2: {"r": 2.6, "h": 8.0}, 3: {"r": 2.6, "h": 8.0}}}],
	"streets": [["main", 5.0, [Vector2(2, 38), Vector2(-2, 4), Vector2(-1, -4)]], ["dirt", 4.0, [Vector2(-32, 14), Vector2(32, 14)]]],
	"mods": [
		["keep", 0, -6, 0, {"opt": {"w": 15.0, "d": 11.0, "h": 11.0}}], ["barracks", -29, 0, 90], ["stable", 28, -4, -90, {"stalls": 4}], ["part", 20, 24, -90, {"id": "woodshed"}], ["part", -19, 25, 60, {"id": "logs"}],
		["part", -12, 14, 0, {"id": "bonfire"}], ["part", 13, 14, 0, {"id": "well"}], ["lumber", 1, -33, 180], ["training", -25, 24, 0, {"w": 11.0, "d": 9.0, "open": true}],
		["watch", -68, 34, 0], ["watch", 70, -30, 0], ["hunters", 72, 8, -90],
	],
	"woods": [[Vector2(-128, -128), Vector2(128, -128), Vector2(128, 60), Vector2(66, 56), Vector2(52, 14), Vector2(50, -26), Vector2(20, -47), Vector2(-20, -48), Vector2(-48, -24), Vector2(-52, 16), Vector2(-66, 56), Vector2(-128, 60)]],
	"forest": {"count": 520, "keep_out": 4.0},
}
