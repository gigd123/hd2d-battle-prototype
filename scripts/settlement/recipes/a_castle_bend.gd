extends RefCounted
## 河曲堡：河在這裡繞了一個大彎，把堡三面包住；只有正面那條窄窄的陸地能走進來。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "a_castle_bend", "name": "河曲堡", "kind": "城堡", "nation": "a", "note": "河彎三面環抱，只有一條窄地能進",
	"map": 290, "sun": -34.0, "yard": 30.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-34, 36), Vector2(-42, 6), Vector2(-34, -26), Vector2(-8, -42), Vector2(20, -40), Vector2(42, -20), Vector2(44, 10), Vector2(34, 36)], "gate": 0.0,
	"towers": {1: null, 6: null}, "side_gates": [[3, 0.5, true, "渡口門"]], "stairs": [0, 0.5], "ladders": 3,
	"waters": [{"poly": [Vector2(-70, 150), Vector2(-62, 74), Vector2(-50, 40), Vector2(-54, 6), Vector2(-45, -33), Vector2(-14, -55), Vector2(25, -53), Vector2(53, -28), Vector2(57, 10), Vector2(50, 40), Vector2(62, 74), Vector2(74, 150), Vector2(96, 150), Vector2(84, 70), Vector2(74, 34), Vector2(80, 8), Vector2(72, -40), Vector2(34, -76), Vector2(-20, -78), Vector2(-66, -46), Vector2(-77, 6), Vector2(-72, 38), Vector2(-84, 74), Vector2(-94, 150)], "depth": 1.5, "soft": 2.6}],
	"streets": [["main", 6.0, [Vector2(0, 36), Vector2(0, 4)]], ["dirt", 4.4, [Vector2(-30, 10), Vector2(32, 10)]], ["dirt", 4.4, [Vector2(25, 10), Vector2(22, -20), Vector2(6, -30), Vector2(6, -52)]], ["dirt", 5.0, [Vector2(6, -78), Vector2(10, -110), Vector2(0, -150)]]],
	"mods": [
		["keep", -2, -4, 0, {"opt": {"w": 18.0, "d": 13.0, "h": 15.0}}], ["barracks", -21, 21, 90], ["stable", 29, 23, -90, {"stalls": 4}], ["smithy", 28, -2, -90], ["barn", -27, -6, 90], ["part", 15, 7, 0, {"id": "well"}],
		["dock", 6, -53, 180, {"ln": 7.0}], ["part", 1, -64, 80, {"id": "boat", "opt": {"y": -0.35}}],
		["windmill", -92, -52, 60], ["farmstead", -104, 20, 90], ["field", -108, -20, 0, {"w": 26.0, "d": 26.0}], ["pen", 104, -10, -90, {"w": 18.0, "d": 12.0}], ["farmstead", 102, 24, -90],
	],
	"forest": {"count": 170, "keep_out": 8.0},
}
