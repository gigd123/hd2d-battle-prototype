extends RefCounted
## 丘塔堡（土丘堡）：高高的人工土丘頂著一座主塔，丘腳是石牆圍的外院。從外院進攻，主塔在最後面俯瞰。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "a_castle_motte", "name": "丘塔堡", "kind": "城堡", "nation": "a", "note": "人工高丘頂著主塔，丘腳是外院",
	"map": 270, "sun": -36.0, "ground": 0.5, "yard": 30.0, "no_flank": [-1.0, 1.0], "wall_h": 6.2,
	"ring": [Vector2(-34, 42), Vector2(-46, 18), Vector2(-42, -8), Vector2(-26, -30), Vector2(-22, -48), Vector2(0, -58), Vector2(22, -48), Vector2(26, -30), Vector2(42, -8), Vector2(46, 18), Vector2(34, 42)], "gate": 0.0,
	"towers": {1: null, 2: {"part": "watch"}, 3: null, 4: null, 5: null, 6: null, 7: null, 8: {"part": "watch"}, 9: null}, "ladders": 3,
	"baileys": [{"poly": [Vector2(-19, -28), Vector2(-15, -46), Vector2(0, -52), Vector2(15, -46), Vector2(19, -28), Vector2(12, -20), Vector2(-12, -20)], "h": 5.2, "stairs": [5, 0.5, 5.6]},
		{"poly": [Vector2(-14, -32), Vector2(-11, -43), Vector2(0, -48), Vector2(11, -43), Vector2(14, -32)], "h": 4.4, "y": 5.2, "stairs": [4, 0.5, 4.6]}],
	"streets": [["dirt", 6.0, [Vector2(0, 42), Vector2(0, -8)]], ["dirt", 4.4, [Vector2(-36, 10), Vector2(36, 10)]]],
	"mods": [
		["tower", 0, -39.5, 0, {"opt": {"shape": "round", "r": 4.6, "h": 15.0}}],
		["lord", -23, 0, 45, {"name": "領主大廳", "opt": {"w": 14.0, "d": 7.0}}], ["barracks", 21, 26, -90, {"opt": {"w": 18.0, "d": 7.0}}], ["stable", -28, 26, 90, {"stalls": 4}], ["barn", 32, 2, -90], ["part", 13, 4, 0, {"id": "well"}], ["smithy", 25, -10, -45],
		["farmstead", -88, 24, 90], ["field", -90, -10, 0, {"w": 26.0, "d": 20.0}], ["pen", 84, 20, -90, {"w": 18.0, "d": 12.0}],
	],
	"berms": [[[Vector2(-56, 34), Vector2(-58, 6), Vector2(-50, -20), Vector2(-36, -42), Vector2(-30, -58), Vector2(0, -70), Vector2(30, -58), Vector2(36, -42), Vector2(50, -20), Vector2(58, 6), Vector2(56, 34)], 1.6, 5.0]],
	"forest": {"count": 130, "keep_out": 9.0},
}
