extends RefCounted
## 鎮海堡：守在海邊的灰磚大堡。臨海一面是高台與烽火台，水師碼頭在牆外；陸地那面一道長牆擋住來路。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "b_castle_sea", "name": "鎮海堡", "kind": "城堡", "nation": "b", "note": "海邊高台炮壘般的灰磚堡，水師碼頭",
	"map": 310, "sun": -28.0, "yard": 31.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-56, 44), Vector2(-60, 4), Vector2(-52, -34), Vector2(50, -34), Vector2(60, 4), Vector2(58, 44)], "gate": 0.0, "mid_towers": [[2, 0.25], [2, 0.75]], "side_gates": [[2, 0.5, true, "水師門"]], "stairs": [0, 0.5], "ladders": 4,
	"bailey": {"poly": [Vector2(-54, -28), Vector2(-50, -30), Vector2(-16, -30), Vector2(-16, -8), Vector2(-57, -8)], "h": 3.4, "stairs": [3, 0.4, 7.0]},
	"waters": [{"poly": [Vector2(-160, -48), Vector2(-70, -44), Vector2(70, -44), Vector2(160, -50), Vector2(160, -160), Vector2(-160, -160)], "depth": 2.6, "soft": 5.0}],
	"streets": [["main", 7.0, [Vector2(0, 44), Vector2(0, -44)]], ["main", 5.0, [Vector2(-50, 6), Vector2(52, 6)]]],
	"mods": [
		["office", 25, -9, 0, {"name": "水師提督府", "opt": {"w": 20.0, "d": 9.0}}], ["barracks", -20, 27, 90, {"name": "水師營", "opt": {"w": 22.0}}], ["barracks", 20, 27, -90, {"name": "水師營", "opt": {"w": 22.0}}], ["barn", -45, 26, 90, {"name": "糧倉"}], ["barn", 47, 26, -90, {"name": "船料倉"}],
		["beacon", -44, -19, 0, {"h": 7.0, "name": "海防烽火台"}], ["armoury", -26, -20, 0], ["part", 13, 2, 0, {"id": "well"}], ["stable", 49, -2, -90, {"stalls": 3}],
		["harbor", 0, -46, 180, {"n": 4, "gap": 14.0, "ln": 17.0, "ship": "cog", "crane": true, "name": "水師碼頭"}], ["lighthouse", 78, -38, 0, {"h": 13.0}],
		["part", -70, -90, 60, {"id": "cog", "opt": {"y": -0.5}}], ["part", 84, -96, 110, {"id": "cog", "opt": {"y": -0.5}}], ["part", 46, -78, 0, {"id": "breakwater", "opt": {"ln": 34.0, "y": 0.0}}],
		["fishery", -86, -30, 0, {"racks": 3}], ["row", -92, 0, 90, {"ln": 26.0, "deep": 7.0}],
	],
	"forest": {"count": 110, "keep_out": 10.0},
}
