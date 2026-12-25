extends RefCounted
## 雪階堡：蓋在雪峰斜坡上的堡，三層平台一階一階往上退，最高處的主堡看得到整座山谷。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "c_castle_steps", "name": "雪階堡", "kind": "城堡", "nation": "c", "note": "雪峰斜坡上三層平台，主堡在最高處",
	"map": 280, "sun": -36.0, "yard": 30.0, "no_flank": [-1.0, 1.0], "wall_h": 7.6,
	"ring": [Vector2(-38, 44), Vector2(-44, 8), Vector2(-38, -28), Vector2(-18, -54), Vector2(18, -54), Vector2(38, -28), Vector2(46, 8), Vector2(40, 44)], "gate": 0.0,
	"towers": {1: null, 2: null, 3: null, 4: null, 5: null, 6: null}, "crags": [1, 2, 3, 4, 5], "crag_h": Vector2(13, 20), "stairs": [0, 0.4], "ladders": 3,
	"slopes": [{"dir": Vector2(0, -1), "from": 26.0, "to": 112.0, "h": 62.0}, {"dir": Vector2(-1, 0), "from": 48.0, "to": 124.0, "h": 34.0, "fade": Vector2(30, 70)}],
	"baileys": [
		{"poly": [Vector2(-42, -30), Vector2(-21, -57), Vector2(21, -57), Vector2(42, -30), Vector2(48, 4), Vector2(-46, 4)], "h": 3.4, "stairs": [4, 0.5, 7.0], "open": [0, 1, 2, 3, 5]},
		{"poly": [Vector2(-36, -38), Vector2(-21, -57), Vector2(21, -57), Vector2(41, -32), Vector2(42, -22), Vector2(-42, -22), Vector2(-42, -30)], "h": 3.4, "y": 3.4, "stairs": [4, 0.25, 6.0], "open": [0, 1, 2, 3, 5, 6]}],
	"streets": [["main", 6.0, [Vector2(0, 44), Vector2(0, 14)]], ["dirt", 4.4, [Vector2(-34, 16), Vector2(36, 16)]], ["dirt", 4.4, [Vector2(-34, -8), Vector2(36, -8)]]],
	"mods": [
		["keep", -4, -30, 0, {"opt": {"w": 16.0, "d": 11.0, "h": 15.0}}], ["barracks", -23, 29, 90], ["stable", 32, 30, -90, {"stalls": 4}], ["part", -11, 18, 0, {"id": "bonfire"}], ["part", 14, 20, 0, {"id": "well"}],
		["row", -28, -10, 0, {"ln": 18.0, "deep": 8.0}], ["barn", 2, -10.5, 0, {"name": "過冬糧倉"}], ["part", -40, -2, 80, {"id": "woodshed"}], ["part", 24, -38, 20, {"id": "brazier"}], ["part", -24, -34, 0, {"id": "brazier"}],
		["hunters", 76, 50, -90], ["watch", -66, 58, 0],
	],
	"forest": {"count": 250, "keep_out": 8.0},
}
