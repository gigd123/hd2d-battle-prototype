extends RefCounted
## 巨木寨：深林裡砍出一塊空地，用原木圍成的長形寨子。伐木場、鋸木架、一堆堆原木，寨外就是樹。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "d_castle_wood", "name": "巨木寨", "kind": "城堡", "nation": "d", "note": "深林空地的長形木寨，伐木場",
	"map": 270, "sun": -50.0, "yard": 29.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-28, 44), Vector2(-32, 0), Vector2(-28, -48), Vector2(26, -48), Vector2(32, 0), Vector2(30, 44)], "gate": 0.0, "side_gates": [[2, 0.5, true, "林門"]], "stairs": [0, 0.35], "ladders": 2,
	"streets": [["dirt", 6.0, [Vector2(0, 44), Vector2(0, -4)]], ["dirt", 4.6, [Vector2(0, 8), Vector2(-17, 2), Vector2(-17, -36), Vector2(-2, -48), Vector2(-2, -80)]], ["dirt", 4.6, [Vector2(0, 60), Vector2(60, 58)]]],
	"mods": [
		["lord", 3, -12, 0, {"name": "領主長屋", "opt": {"w": 20.0, "d": 8.0}}], ["barracks", 19, 28, -90, {"opt": {"w": 18.0}}], ["row", -18, 28, 90, {"ln": 18.0, "deep": 7.0}], ["lumber", 11, -34, 0], ["stable", 25, 4, -90, {"stalls": 3}], ["part", -11, 10, 0, {"id": "bonfire"}], ["part", 13, 6, 0, {"id": "well"}], ["part", -25, -18, 90, {"id": "logs"}], ["part", -25, -28, 80, {"id": "logs"}],
		["lumber", 70, 62, -90], ["part", 58, 72, 30, {"id": "logs"}], ["hunters", -66, 54, 90], ["watch", -52, -20, 0], ["watch", 54, -28, 0],
	],
	"woods": [[Vector2(-134, -134), Vector2(134, -134), Vector2(134, 96), Vector2(84, 90), Vector2(44, 50), Vector2(38, 0), Vector2(33, -54), Vector2(6, -54), Vector2(4, -134), Vector2(-8, -134), Vector2(-10, -54), Vector2(-34, -54), Vector2(-38, 0), Vector2(-36, 52), Vector2(-78, 90), Vector2(-134, 96)]],
	"forest": {"count": 480, "keep_out": 4.0},
}
