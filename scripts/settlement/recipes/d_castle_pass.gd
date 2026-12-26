extends RefCounted
## 鷹道堡（山道掠襲堡）：內陸山道高處的小寨。兩面靠山岩，前後兩道門卡住山路，裡面一半是馬廄和集合場，隨時衝得出去。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（D 國「山道掠襲堡」）；城名、格局暫定。

const RECIPE := {
	"id": "d_castle_pass", "name": "鷹道堡", "kind": "城堡", "nation": "d", "note": "山道高處的小寨，前後門卡住山路",
	"map": 270, "mound": 7.0, "hill": true, "sun": -38.0, "yard": 29.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-29, 32), Vector2(-34, 6), Vector2(-27, -26), Vector2(-10, -33), Vector2(16, -33), Vector2(30, -24), Vector2(35, 6), Vector2(30, 32)], "gate": 0.0,
	"towers": {1: null, 2: null, 5: null, 6: null}, "crags": [0, 1, 5, 6], "crag_h": Vector2(9, 14), "side_gates": [[3, 0.5, true, "後寨門"]], "ladders": 2,
	"slopes": [{"dir": Vector2(-1, 0), "from": 24.0, "to": 92.0, "h": 50.0, "fade": Vector2(26, 66)}, {"dir": Vector2(1, 0), "from": 24.0, "to": 92.0, "h": 50.0, "fade": Vector2(26, 66)}],
	"streets": [["dirt", 6.0, [Vector2(0, 32), Vector2(3, -33)]], ["dirt", 6.0, [Vector2(3, -33), Vector2(10, -70), Vector2(-6, -100), Vector2(2, -134)]], ["dirt", 4.0, [Vector2(-22, 8), Vector2(24, 8)]]],
	"mods": [
		["lord", -11, -7, 45, {"name": "頭領長屋", "opt": {"w": 13.0, "d": 7.0}}], ["stable", 22, 18, -90, {"stalls": 5}], ["stable", 21, -7, -90, {"stalls": 4}], ["barracks", -17, 18, 90, {"opt": {"w": 14.0, "d": 7.0}}], ["part", -20, 4, 0, {"id": "rack"}], ["part", 13, 5, 0, {"id": "well"}],
		["watch", -46, 52, 0], ["watch", 54, 38, 0], ["watch", 30, -64, 0], ["part", 14, -18, 0, {"id": "logs"}],
	],
	"trees": [[-40, 46, 1.0], [44, 50, 0.9]],
	"forest": {"count": 260, "keep_out": 8.0},
}
