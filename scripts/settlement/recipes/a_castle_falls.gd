extends RefCounted
## 懸瀑堡（瀑布峽谷堡）：背後與兩側是峭壁，瀑布從西邊的岩壁落下，河水橫過城前；只有一座窄石橋通到城門。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（A 國「瀑布峽谷堡」）；城名、格局暫定。攻城戰沿用護城河玩法：石橋一直在，雲梯前面要先把河填平。

const RECIPE := {
	"id": "a_castle_falls", "name": "懸瀑堡", "kind": "城堡", "nation": "a", "note": "瀑布與河擋在城前，一座石橋進城",
	"map": 280, "mound": 1.0, "sun": -30.0, "yard": 30.0, "no_flank": [-1.0, 1.0], "wall_h": 7.6,
	"ring": [Vector2(-30, 34), Vector2(-37, -2), Vector2(-26, -36), Vector2(24, -38), Vector2(36, -6), Vector2(30, 34)], "gate": 2.0, "moat": {"w": 9.0, "gap": 8.6, "river": true, "arch": true},
	"towers": {1: null, 2: null, 3: null, 4: null}, "crags": [0, 1, 2, 3, 4], "crag_h": Vector2(12, 17), "ladders": 2,
	"waters": [{"poly": [Vector2(-63, 38), Vector2(-47, 38), Vector2(-44, 46), Vector2(-66, 46)], "depth": 1.7, "soft": 1.2}],
	"slopes": [{"dir": Vector2(-1, 0), "from": 18.0, "to": 80.0, "h": 46.0, "fade": Vector2(22, 34)}, {"dir": Vector2(1, 0), "from": 18.0, "to": 80.0, "h": 46.0, "fade": Vector2(22, 34)}, {"dir": Vector2(0, -1), "from": 24.0, "to": 100.0, "h": 44.0}],
	"streets": [["main", 5.6, [Vector2(2, 34), Vector2(2, 6), Vector2(0, -8)]], ["dirt", 4.0, [Vector2(-20, 8), Vector2(22, 8)]]],
	"mods": [
		["keep", 0, -10, 0, {"opt": {"w": 18.0, "d": 12.0, "h": 17.0}}], ["barracks", -23, 11, 90], ["stable", 25, 14, -90, {"stalls": 3}], ["smithy", 22, -4, -90], ["part", -16, -10, 0, {"id": "well"}],
		["crag", -40, 35, 4, {"ln": 14.0, "h": 19.0}], ["crag", -70, 37, 0, {"ln": 16.0, "h": 30.0}], ["crag", -86, 38, 4, {"ln": 20.0, "h": 34.0}], ["crag", -106, 37, 0, {"ln": 24.0, "h": 38.0}],
		["crag", 41, 35, -4, {"ln": 15.0, "h": 19.0}], ["crag", 55, 37, -4, {"ln": 16.0, "h": 27.0}], ["crag", 70, 37, 2, {"ln": 18.0, "h": 32.0}], ["crag", 87, 38, -4, {"ln": 20.0, "h": 36.0}], ["crag", 107, 37, 0, {"ln": 24.0, "h": 38.0}], ["crag", -55, 34, 0, {"ln": 18.0, "h": 24.0}],
		["waterfall", -55, 37.5, 0, {"w": 11.0, "h": 22.0, "y": -0.5}],
	],
	"places": [["瀑布", -30, 60, ""]],
	"forest": {"count": 190, "keep_out": 9.0},
}
