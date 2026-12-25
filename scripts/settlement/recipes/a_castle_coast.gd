extends RefCounted
## 望潮堡（海岸領主堡）：面向陸地是又高又厚的城牆，靠海那面不築牆，是領主的居所、小港和高瞭望塔。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（A 國「海岸領主堡」）；城名、格局暫定。文案寫西側海岸，五國地圖只有南邊、東邊靠海，放上地圖時要換到南岸。

const RECIPE := {
	"id": "a_castle_coast", "name": "望潮堡", "kind": "城堡", "nation": "a", "note": "陸側高牆、海側瞭望塔與小港",
	"map": 290, "sun": -30.0, "wall_h": 8.0, "no_flank": [-1.0, 1.0], "yard": 30.0,
	"ring": [Vector2(-44, 40), Vector2(-52, 4), Vector2(-48, -28), Vector2(50, -28), Vector2(52, 6), Vector2(42, 40)], "gate": -4.0,
	"open": [2], "towers": {0: {"r": 4.4, "h": 13.0}, 5: {"r": 4.4, "h": 13.0}}, "mid_towers": [[0, 0.55], [4, 0.45]], "stairs": [0, 0.28], "ladders": 4,
	"waters": [{"poly": [Vector2(-150, -44), Vector2(-96, -40), Vector2(-60, -36), Vector2(-20, -35), Vector2(30, -35), Vector2(62, -36), Vector2(100, -44), Vector2(150, -40), Vector2(150, -150), Vector2(-150, -150)], "depth": 2.4, "soft": 3.4}],
	"streets": [["main", 6.4, [Vector2(-4, 40), Vector2(-4, 4), Vector2(2, -4)]], ["dirt", 5.0, [Vector2(-42, -26), Vector2(44, -26)]], ["dirt", 4.4, [Vector2(-34, 10), Vector2(36, 10)]], ["dirt", 4.4, [Vector2(26, 10), Vector2(26, -26)]]],
	"mods": [
		["keep", 0, -5, 0, {"opt": {"w": 19.0, "d": 12.0, "h": 13.0}, "name": "領主居所"}], ["barracks", -38, 12, 90], ["stable", 35, 20, -90, {"stalls": 4}], ["smithy", -28, -6, 0], ["training", 24, 30, 0, {"w": 13.0, "d": 10.0, "open": true}], ["part", 20, -2, 0, {"id": "well"}],
		["tower", 40, -18, 0, {"opt": {"r": 4.2, "h": 20.0, "flag": true}, "name": "海防瞭望塔"}],
		["harbor", -16, -34.5, 180, {"n": 3, "gap": 13.0, "ln": 14.0, "ship": "cog", "crane": true, "name": "城堡小港"}],
		["watch", -92, -20, 0], ["watch", 92, -20, 0], ["beacon", 72, -26, 0, {"h": 5.0}],
		["part", 34, -72, 30, {"id": "cog", "opt": {"y": -0.5}}],
	],
	"forest": {"count": 140, "keep_out": 10.0},
}
