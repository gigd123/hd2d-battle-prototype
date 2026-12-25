extends RefCounted
## 鹿林堡：王家獵場裡的小堡。密林圍得只剩一條林道，堡裡是獵廳、馬廄、鷹舍和獵人營地。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "a_castle_hunt", "name": "鹿林堡", "kind": "城堡", "nation": "a", "note": "王家獵場裡的小堡，密林只留一條林道",
	"map": 260, "mound": 2.0, "sun": -48.0, "ground": 0.4, "yard": 29.0, "no_flank": [-1.0, 1.0], "wall_h": 6.2,
	"ring": [Vector2(-30, 32), Vector2(-36, 0), Vector2(-20, -30), Vector2(18, -30), Vector2(36, -2), Vector2(32, 32)], "gate": 0.0,
	"towers": {1: {"r": 3.4}, 4: {"r": 3.4}}, "stairs": [0, 0.5], "ladders": 3,
	"streets": [["dirt", 5.6, [Vector2(0, 32), Vector2(0, 0)]], ["dirt", 4.0, [Vector2(-26, 8), Vector2(28, 8)]], ["dirt", 4.0, [Vector2(2, 60), Vector2(50, 58), Vector2(76, 30)]], ["dirt", 4.0, [Vector2(-4, 64), Vector2(-60, 52)]]],
	"mods": [
		["keep", 0, -4, 0, {"name": "獵廳", "opt": {"w": 18.0, "d": 10.0, "h": 9.0}}], ["stable", 25, 20, -90, {"stalls": 5}], ["barracks", -18, 19, 90, {"opt": {"w": 16.0, "d": 7.0}}], ["part", 13, 4, 0, {"id": "well"}], ["part", -22, -8, 90, {"id": "hides"}], ["part", 21, -10, 0, {"id": "woodpile"}],
		["hunters", 80, 22, -90], ["hunters", -68, 48, 90], ["watch", -58, -20, 0], ["lumber", 64, 74, -90],
	],
	"woods": [[Vector2(-128, -128), Vector2(128, -128), Vector2(128, 90), Vector2(82, 88), Vector2(46, 46), Vector2(42, 0), Vector2(24, -36), Vector2(-24, -36), Vector2(-42, 0), Vector2(-40, 46), Vector2(-76, 88), Vector2(-128, 90)]],
	"forest": {"count": 420, "keep_out": 4.0},
}
