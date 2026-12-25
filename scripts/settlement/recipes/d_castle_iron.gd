extends RefCounted
## 鐵砂寨：靠著礦坡的煉鐵寨。背後岩壁上開了礦口，寨裡炭堆、熔爐日夜冒煙，造的都是斧頭和盾牌。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "d_castle_iron", "name": "鐵砂寨", "kind": "城堡", "nation": "d", "note": "礦坡下的煉鐵寨，礦口與熔爐",
	"map": 280, "sun": -38.0, "ground": 0.8, "yard": 29.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-40, 38), Vector2(-50, 10), Vector2(-44, -26), Vector2(44, -26), Vector2(52, 10), Vector2(42, 38)], "gate": 0.0,
	"towers": {2: null, 3: null, 1: null, 4: null}, "crags": [2], "crag_h": Vector2(13, 19), "stairs": [0, 0.5], "ladders": 4,
	"slopes": [{"dir": Vector2(0, -1), "from": 22.0, "to": 96.0, "h": 52.0}],
	"streets": [["dirt", 6.4, [Vector2(0, 38), Vector2(0, 2)]], ["dirt", 5.0, [Vector2(-42, 8), Vector2(44, 8)]], ["dirt", 4.4, [Vector2(-28, 8), Vector2(-28, -20)]], ["dirt", 4.4, [Vector2(28, 8), Vector2(28, -20)]]],
	"mods": [
		["mine", -28, -21, 0], ["mine", 29, -21, 0], ["lord", 0, -6, 0, {"name": "爐主長屋", "opt": {"w": 18.0, "d": 8.0}}], ["barracks", -24, 25, 90, {"opt": {"w": 18.0}}], ["smithy", 22, 25, -90], ["smithy", 38, 12, -90], ["smithy", -37, -4, 90], ["barn", 39, -7, -90, {"name": "鐵料倉"}],
		["part", -14, -18, 0, {"id": "furnace"}], ["part", 14, -18, 0, {"id": "furnace"}], ["part", -36, 26, 0, {"id": "coal", "opt": {"s": 1.4}}], ["part", 13, 5, 0, {"id": "well"}], ["part", 0, -19, 0, {"id": "coal", "opt": {"s": 1.2}}],
		["lumber", -78, 30, 90], ["lumber", 80, 26, -90], ["watch", 58, 56, 0],
	],
	"forest": {"count": 170, "keep_out": 9.0},
}
