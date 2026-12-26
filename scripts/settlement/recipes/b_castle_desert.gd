extends RefCounted
## 沙泉堡（荒漠邊塞堡）：西部荒漠邊的夯土城，四角高角樓；城裡挖了蓄水池，糧倉、營區排得整整齊齊，城外商隊紮營。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（B 國「荒漠邊塞堡」）；城名、格局暫定。

const RECIPE := {
	"id": "b_castle_desert", "name": "沙泉堡", "kind": "城堡", "nation": "b", "note": "荒漠夯土城，高角樓、蓄水池、糧倉",
	"map": 290, "bumps": 0.3, "sun": -48.0, "yard": 30.0, "no_flank": [-1.0, 1.0], "skin": "earth", "dirt_tint": Color(1.12, 0.98, 0.78), "grass_tint": Color(1.06, 0.98, 0.84),
	"look": {"grass": "field/sand", "alt": "field/sand", "trees": {"round": 1}, "leaf": Color(1, 0.92, 0.62), "plants": [["field/dry", 2400, 0.75, 0.75, 0], ["plains/tuft", 260, 0.7, 0.7, 0]], "sun_c": Color(1, 0.94, 0.82), "fog": Color(0.88, 0.82, 0.72), "cloud": 0.25},
	"ring": [Vector2(-46, 42), Vector2(-46, -42), Vector2(46, -42), Vector2(46, 42)], "gate": 0.0,
	"towers": {0: {"r": 4.6, "h": 15.0}, 1: {"r": 4.6, "h": 15.0}, 2: {"r": 4.6, "h": 15.0}, 3: {"r": 4.6, "h": 15.0}}, "mid_towers": [[0, 0.5], [1, 0.5], [2, 0.5]], "stairs": [0, 0.72], "ladders": 4,
	"waters": [{"poly": [Vector2(-34, -14), Vector2(-14, -14), Vector2(-14, 1), Vector2(-34, 1)], "depth": 1.1, "soft": 0.8}],
	"streets": [["dirt", 7.0, [Vector2(0, 42), Vector2(0, -8)]], ["dirt", 5.0, [Vector2(-36, 8), Vector2(36, 8)]], ["dirt", 6.0, [Vector2(0, 60), Vector2(60, 66), Vector2(145, 40)]]],
	"mods": [
		["keep", 3, -14, 0, {"name": "都護府"}], ["barracks", -22, 25, 90, {"opt": {"w": 22.0}}], ["barracks", 21, 25, -90, {"opt": {"w": 22.0}}], ["barn", 32, 3, 0, {"name": "糧倉"}], ["barn", 32, -8, 0, {"name": "糧倉"}], ["barn", 32, -19, 0, {"name": "糧倉"}],
		["stable", -27, -28, 0, {"stalls": 5}], ["armoury", 27, -31, 0], ["part", -10, -4, 0, {"id": "well"}],
		["tents", 82, 22, 0, {"nx": 3, "ny": 2, "name": "商隊營地"}], ["supply", 82, 42, 0], ["stable", 106, 20, 0, {"stalls": 3, "name": "商隊牲口棚"}], ["beacon", -78, -40, 0, {"h": 7.0, "name": "沙丘烽火台"}], ["beacon", 90, -56, 0, {"h": 7.0, "name": "北烽火台"}],
	],
	"places": [["蓄水池", -24, 4.6, ""]],
	"forest": {"count": 26, "keep_out": 14.0},
}
