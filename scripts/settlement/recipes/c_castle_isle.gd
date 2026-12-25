extends RefCounted
## 霜島堡（冰湖孤島堡）：大湖中央的小島，湖面冬天結冰，四面走冰就到；石牆在正面，其餘是木柵。暖季用的船都翻在岸上過冬。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（C 國「冰湖孤島堡」）；城名、格局暫定。四面都是冰，但只有正面能進攻；其他三面是背景。

const RECIPE := {
	"id": "c_castle_isle", "name": "霜島堡", "kind": "城堡", "nation": "c", "note": "結冰大湖中央的孤島，走冰面進攻",
	"map": 310, "sun": -40.0, "wall_h": 7.0, "yard": 30.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-38, 34), Vector2(-46, 4), Vector2(-40, -24), Vector2(-16, -36), Vector2(18, -37), Vector2(42, -24), Vector2(47, 4), Vector2(40, 34)], "gate": 0.0,
	"wood": [1, 2, 3, 4, 5], "towers": {1: null, 2: {"part": "watch"}, 3: null, 4: null, 5: {"part": "watch"}, 6: null}, "side_gates": [[3, 0.5, true, "湖門"]], "stairs": [0, 0.5], "ladders": 3,
	"waters": [{"poly": [Vector2(-160, 58), Vector2(-70, 54), Vector2(-60, 42), Vector2(-58, 6), Vector2(-50, -30), Vector2(-18, -47), Vector2(22, -48), Vector2(52, -30), Vector2(58, 4), Vector2(60, 42), Vector2(70, 54), Vector2(160, 58), Vector2(160, -120), Vector2(40, -112), Vector2(-60, -118), Vector2(-160, -104)], "depth": 0.6, "soft": 4.0, "ice": true}, {"poly": [Vector2(-160, 57), Vector2(-70, 53), Vector2(70, 53), Vector2(160, 57), Vector2(160, 104), Vector2(60, 98), Vector2(-50, 102), Vector2(-160, 96)], "depth": 0.6, "soft": 4.0, "ice": true}],
	"streets": [["main", 5.6, [Vector2(0, 34), Vector2(0, 4)]], ["dirt", 4.4, [Vector2(-34, 10), Vector2(34, 10)]], ["dirt", 4.4, [Vector2(24, 10), Vector2(20, -20), Vector2(1, -30), Vector2(1, -44)]]],
	"mods": [
		["keep", 0, 0, 0, {"opt": {"w": 16.0, "d": 12.0, "h": 13.0}}], ["barracks", -23, 20, 90], ["stable", 30, 22, -90, {"stalls": 4}], ["barn", 32, -4, -90, {"name": "過冬糧倉"}], ["row", -29, -3, 90, {"ln": 14.0, "deep": 8.0}],
		["part", -11, 14, 0, {"id": "bonfire"}], ["part", 14, 12, 0, {"id": "well"}], ["part", 24, 18, -90, {"id": "woodshed"}], ["part", -20, -18, 60, {"id": "logs"}], ["part", -12, -24, 0, {"id": "drying"}],
		["part", -14, -54, 24, {"id": "boat", "opt": {"y": -0.45}}], ["part", 12, -55, -30, {"id": "boat", "opt": {"y": -0.45}}], ["dock", 1, -48, 180, {"ln": 10.0}],
		["part", -76, 10, 30, {"id": "icehole"}], ["part", -86, -14, 120, {"id": "icehole"}], ["part", 82, -10, -40, {"id": "icehole"}], ["part", 60, -76, 10, {"id": "icehole"}], ["part", 52, 78, 70, {"id": "icehole"}],
		["hunters", -84, 116, 180], ["watch", 60, 112, 0],
	],
	"forest": {"count": 190, "keep_out": 8.0},
}
