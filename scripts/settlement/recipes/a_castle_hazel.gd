extends RefCounted
## 榛丘堡（高地領主城堡）：高地上的厚牆大堡，主堡立在正中央的高台，門內是整片騎士訓練場，城外山坡上是領主的莊園。
## 依據：Leo 2026-12-25 的據點文案（A 國城堡 1）；城名、格局暫定。

const RECIPE := {
	"id": "a_castle_hazel", "name": "榛丘堡", "kind": "城堡", "nation": "a", "note": "高地大堡，中央主堡、騎士訓練場、城外莊園",
	"map": 280, "mound": 7.0, "hill": true, "sun": -44.0, "wall_h": 7.6, "no_flank": [1.0], "yard": 32.0,
	"ring": [Vector2(-40, 40), Vector2(-52, 10), Vector2(-42, -28), Vector2(-10, -44), Vector2(28, -40), Vector2(50, -12), Vector2(44, 40)], "gate": 6.0,
	"towers": {1: {"shape": "square", "r": 3.6, "h": 12.0}, 3: {"flag": true, "h": 14.0}, 5: {"shape": "square", "r": 3.6, "h": 12.0}}, "mid_towers": [[1, 0.5], [4, 0.5]],
	"stairs": [0, 0.5], "ladders": 4,
	"bailey": {"poly": [Vector2(-18, -28), Vector2(18, -30), Vector2(20, -3), Vector2(-18, -3)], "h": 3.4, "stairs": [2, 0.42, 8.0]},
	"streets": [["main", 7.0, [Vector2(6, 40), Vector2(5, 14), Vector2(4, 8)]], ["dirt", 4.4, [Vector2(-30, 14), Vector2(30, 14)]], ["dirt", 4.4, [Vector2(-30, 14), Vector2(-28, -22), Vector2(-8, -35), Vector2(24, -34), Vector2(30, -8), Vector2(30, 14)]],
		["dirt", 5.0, [Vector2(8, 60), Vector2(50, 62), Vector2(80, 30), Vector2(84, -20)]]],
	"mods": [
		["keep", 1, -8, 0, {"opt": {"w": 20.0, "d": 13.0, "h": 17.0}}], ["training", -24, 27, 0, {"w": 26.0, "d": 19.0, "name": "騎士訓練場"}],
		["stable", 34, 26, -90, {"stalls": 5}], ["barracks", -38, 4, 90], ["smithy", 35.5, 2, -90], ["barn", -25.5, -20, 60], ["part", 23, 18, 0, {"id": "well"}], ["supply", 36, -18, 0],
		["manor", 82, -34, -90, {"name": "領主莊園"}], ["manor", 86, 4, -90, {"name": "騎士莊園"}], ["windmill", 88, 40, -60],
		["field", 104, -56, 0, {"w": 26.0, "d": 18.0, "crop": 1}], ["field", 70, -62, 0, {"w": 28.0, "d": 18.0, "crop": 1}], ["orchard", 112, -20, 0, {"w": 14.0, "d": 24.0}],
	],
	"trees": [[-14, -25, 0.8], [15, -26, 0.8], [-36, -14, 0.9]],
}
