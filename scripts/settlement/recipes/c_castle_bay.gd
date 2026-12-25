extends RefCounted
## 冰灣堡（冰灣守望堡）：守在北方海灣口的岩岸上。高塔朝海，岸邊一排矮牆與火盆，灣裡的冰面是冬天的漁場。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（C 國「冰灣守望堡」）；城名、格局暫定。臨海三面不能進攻或登陸；進攻走陸地那一面。

const RECIPE := {
	"id": "c_castle_bay", "name": "冰灣堡", "kind": "城堡", "nation": "c", "note": "海灣口岩岸，面海高塔，灣裡是冰上漁場",
	"map": 310, "sun": -30.0, "water_y": -6.0, "yard": 30.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-36, 38), Vector2(-44, 4), Vector2(-34, -30), Vector2(2, -46), Vector2(36, -32), Vector2(46, 2), Vector2(40, 38)], "gate": 0.0,
	"towers": {2: {"r": 4.6, "h": 13.0}, 3: {"r": 5.4, "h": 20.0}, 4: {"r": 4.6, "h": 13.0}, 1: null, 5: null}, "side_gates": [[5, 0.4, true, "漁場門"]], "stairs": [0, 0.5], "ladders": 4,
	"waters": [{"poly": [Vector2(-160, 62), Vector2(-84, 54), Vector2(-58, 34), Vector2(-56, 2), Vector2(-44, -40), Vector2(2, -60), Vector2(46, -44), Vector2(62, -40), Vector2(84, -60), Vector2(100, -104), Vector2(96, -160), Vector2(-160, -160)], "depth": 8.0, "soft": 2.0}, {"poly": [Vector2(100, -64), Vector2(118, -104), Vector2(160, -104), Vector2(160, 40), Vector2(120, 34), Vector2(98, 6)], "depth": 1.2, "soft": 6.0, "ice": true}],
	"scarps": [[[Vector2(-150, 60.6), Vector2(-83, 52.6), Vector2(-56.6, 33.4), Vector2(-54.4, 2), Vector2(-43, -39), Vector2(2, -58.2), Vector2(46, -42.4), Vector2(63, -38.6), Vector2(85.6, -59), Vector2(101.6, -104), Vector2(97.6, -150)], 7.0, 0.0, 2.6]],
	"streets": [["main", 5.6, [Vector2(0, 38), Vector2(0, 4)]], ["dirt", 4.4, [Vector2(-30, 10), Vector2(38, 10)]], ["dirt", 4.4, [Vector2(28, 10), Vector2(28, -16), Vector2(4, -30)]], ["dirt", 4.4, [Vector2(43, 14), Vector2(66, 8), Vector2(96, -10)]]],
	"mods": [
		["keep", 0, 0, 0, {"opt": {"w": 15.0, "d": 12.0, "h": 14.0}}], ["barracks", -22, 22, 90], ["stable", 30, 24, -90, {"stalls": 3}], ["barn", -30, -4, 90, {"name": "魚乾倉"}], ["armoury", -20, -19, 45], ["part", 22, -20, 0, {"id": "woodshed"}],
		["part", -11, 14, 0, {"id": "bonfire"}], ["part", 14, 13, 0, {"id": "well"}],
		["part", -50, -14, 0, {"id": "brazier"}], ["part", -20, -46, 0, {"id": "brazier"}], ["part", 24, -47, 0, {"id": "brazier"}], ["part", 52, -34, 0, {"id": "brazier"}], ["watch", 72, -32, 0], ["beacon", -66, 66, 0, {"h": 7.0, "name": "灣口烽火台"}],
		["fishery", 80, 14, 0, {"racks": 3}], ["hunters", 78, 44, 180], ["part", 126, -20, 30, {"id": "icehole"}], ["part", 136, -44, 100, {"id": "icehole"}], ["part", 122, -62, -30, {"id": "icehole"}], ["part", 142, 4, 60, {"id": "icehole"}],
		["part", -30, -96, 60, {"id": "cog", "opt": {"y": -6.4}}], ["part", -100, -40, 100, {"id": "longship", "opt": {"y": -6.2}}], ["part", 30, -80, 20, {"id": "rock", "opt": {"s": 2.6, "y": -6.6}}], ["part", -72, -10, 70, {"id": "rock", "opt": {"s": 2.4, "y": -6.6}}],
	],
	"places": [["冰上漁場", 112, -20, ""]],
	"forest": {"count": 120, "keep_out": 9.0},
}
