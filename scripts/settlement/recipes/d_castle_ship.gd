extends RefCounted
## 船塢寨：把海灣一角圍進寨牆裡，長船直接划進來停在寨內水塘，造船台就在岸邊。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "d_castle_ship", "name": "船塢寨", "kind": "城堡", "nation": "d", "note": "海灣圍進寨牆，長船停在寨內",
	"map": 300, "sun": -34.0, "yard": 30.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-44, 46), Vector2(-56, 14), Vector2(-54, -30), Vector2(-22, -56), Vector2(16, -58), Vector2(50, -34), Vector2(58, 10), Vector2(48, 46)], "gate": 0.0,
	"open": [3], "towers": {3: {"h": 11.0}, 4: {"h": 11.0}, 1: null, 6: null}, "stairs": [0, 0.5], "ladders": 4,
	"waters": [{"poly": [Vector2(-16, -66), Vector2(-17, -40), Vector2(-26, -28), Vector2(-22, -12), Vector2(0, -7), Vector2(20, -12), Vector2(25, -28), Vector2(13, -40), Vector2(11, -66), Vector2(90, -74), Vector2(152, -66), Vector2(152, -152), Vector2(-152, -152), Vector2(-152, -70), Vector2(-80, -76)], "depth": 1.3, "soft": 2.6}],
	"streets": [["dirt", 6.4, [Vector2(0, 46), Vector2(0, 4)]], ["dirt", 5.0, [Vector2(-48, 8), Vector2(50, 8)]], ["dirt", 5.0, [Vector2(-33, 8), Vector2(-34, -30)]], ["dirt", 5.0, [Vector2(34, 8), Vector2(33, -32)]]],
	"mods": [
		["lord", -32, 22, 45, {"name": "領主長屋", "opt": {"w": 18.0, "d": 8.0}}], ["barracks", 21, 28, -90, {"name": "船員宿舍", "opt": {"w": 20.0}}], ["barracks", 41, 22, -90, {"name": "船員宿舍", "opt": {"w": 14.0}}], ["barn", -45, -8, 90, {"name": "帆纜倉"}], ["barn", 44, -10, -90, {"name": "漁獲倉"}],
		["dock", -8, -8.6, 180, {"ln": 9.0}], ["dock", 9, -9, 180, {"ln": 9.0}], ["part", 1, -19, 0, {"id": "longship", "opt": {"y": -0.5}}], ["part", -15, -21, 8, {"id": "longship", "opt": {"y": -0.5}}], ["part", 17, -21, -10, {"id": "longship", "opt": {"y": -0.5}}],
		["part", -40, -32, 60, {"id": "logs"}], ["part", 13, 10, 0, {"id": "well"}], ["part", -12, 13, 0, {"id": "bonfire"}],
		["shipyard", 86, -72, 180], ["part", -60, -110, 60, {"id": "longship", "opt": {"y": -0.5}}], ["part", 40, -100, 100, {"id": "longship", "opt": {"y": -0.5}}], ["fishery", -86, -54, 0, {"racks": 3}],
	],
	"places": [["寨內船塢", 0, -4, ""]],
	"forest": {"count": 130, "keep_out": 8.0},
}
