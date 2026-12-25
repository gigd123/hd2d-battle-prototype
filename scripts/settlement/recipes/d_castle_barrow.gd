extends RefCounted
## 石塚寨：歷代領主葬在這片草坡，寨子守著祖墳。周圍是一座座圓土塚，寨後一圈立石。
## 第三批（2026-12-25）：Leo 說城鎮城堡可以繼續做，這一座沒有文案，地形、防禦、名稱都是 Claude 設計的，暫定。

const RECIPE := {
	"id": "d_castle_barrow", "name": "石塚寨", "kind": "城堡", "nation": "d", "note": "守著祖墳的寨子，土塚與一圈立石",
	"map": 290, "mound": 2.0, "sun": -26.0, "yard": 29.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-34, 36), Vector2(-44, 8), Vector2(-34, -24), Vector2(0, -38), Vector2(34, -24), Vector2(44, 8), Vector2(34, 36)], "gate": 0.0,
	"towers": {1: null, 5: null}, "side_gates": [[3, 0.4, true, "祭道門"]], "stairs": [0, 0.5], "ladders": 3,
	"berms": [[[Vector2(-71, 24), Vector2(-69, 24)], 6.0, 14.0], [[Vector2(-95, 2), Vector2(-93, 2)], 4.6, 11.0], [[Vector2(-67, -14), Vector2(-65, -14)], 5.0, 12.0], [[Vector2(71, 30), Vector2(73, 30)], 5.2, 12.0], [[Vector2(91, 0), Vector2(93, 0)], 6.4, 15.0], [[Vector2(63, -24), Vector2(65, -24)], 4.6, 11.0], [[Vector2(-19, -74), Vector2(-17, -74)], 7.0, 17.0], [[Vector2(-53, -58), Vector2(-51, -58)], 4.6, 11.0], [[Vector2(53, -66), Vector2(55, -66)], 5.0, 12.0], [[Vector2(-89, 56), Vector2(-87, 56)], 4.4, 11.0], [[Vector2(93, 62), Vector2(95, 62)], 4.6, 11.0]],
	"streets": [["dirt", 6.0, [Vector2(0, 36), Vector2(0, 4)]], ["dirt", 4.4, [Vector2(-30, 9), Vector2(32, 9)]], ["dirt", 4.0, [Vector2(24, 9), Vector2(24, -14), Vector2(14, -32), Vector2(16, -52)]]],
	"mods": [
		["lord", -4, -5, 0, {"name": "領主長屋", "opt": {"w": 20.0, "d": 8.0}}], ["barracks", -22, 21, 90, {"opt": {"w": 17.0}}], ["barracks", 22, 21, -90, {"opt": {"w": 17.0}}], ["barn", 32, -4, -90], ["part", -28, -8, 60, {"id": "logs"}], ["part", 13, 3, 0, {"id": "well"}], ["part", -11, 11, 0, {"id": "bonfire"}],
		["part", 16, -58, 0, {"id": "menhirs", "opt": {"r": 7.5, "n": 11}}], ["part", -58, 60, 0, {"id": "menhirs", "opt": {"r": 4.0, "n": 6}}], ["graveyard", 58, 66, 200, {"w": 16.0, "d": 14.0, "h": 5.0}], ["watch", 40, -46, 0],
	],
	"places": [["祭祀立石", 16, -56, ""]],
	"forest": {"count": 60, "keep_out": 14.0},
}
