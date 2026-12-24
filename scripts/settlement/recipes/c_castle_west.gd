extends RefCounted
## 霜門堡（雪山隘口堡）：卡在高聳雪山的窄口。左右沒有城牆，直接接上山壁；入口只有一條窄路，兩旁岩壁夾著，城牆高、正面短，只架得了兩道雲梯。
## 依據：Leo 2026-12-25 的據點文案（C 國城堡 1）；城名、格局暫定。

const RECIPE := {
	"id": "c_castle_west", "name": "霜門堡", "kind": "城堡", "nation": "c", "note": "雪山窄口，城牆接山壁，正面短",
	"map": 260, "sun": -40.0, "wall_h": 8.4,
	"ring": [Vector2(-30, 34), Vector2(-37, -4), Vector2(-28, -36), Vector2(26, -38), Vector2(36, -6), Vector2(26, 34)], "gate": -4.0,
	"towers": {1: null, 2: null, 3: null, 4: null, 0: {"r": 4.4, "h": 12.5}, 5: {"r": 4.4, "h": 12.5}}, "crags": [0, 1, 2, 3, 4], "ladders": 2,
	"slopes": [{"dir": Vector2(-1, 0), "from": 14.0, "to": 86.0, "h": 52.0, "fade": Vector2(40, 74)}, {"dir": Vector2(1, 0), "from": 14.0, "to": 86.0, "h": 52.0, "fade": Vector2(40, 74)}, {"dir": Vector2(0, -1), "from": 20.0, "to": 104.0, "h": 46.0}],
	"streets": [["main", 6.0, [Vector2(-4, 34), Vector2(-3, 6), Vector2(3, -8)]], ["dirt", 4.0, [Vector2(-22, 6), Vector2(16, 6)]]],
	"mods": [
		["keep", 3, -10.0, 0, {"opt": {"h": 15.0}}], ["barracks", -23, 4, 90], ["stable", 21, 6, -90, {"stalls": 4}], ["part", 18, 23, -90, {"id": "woodshed"}],
		["part", -26, -16, 60, {"id": "woodshed"}], ["part", -15, -14, 20, {"id": "logs"}], ["part", -4, 8, 0, {"id": "bonfire"}], ["part", 25, -16, -50, {"id": "woodshed"}], ["part", -10, -5, 0, {"id": "well"}], ["part", -20, 20, 90, {"id": "rack"}],
		["tower", -46, 14, 0, {"opt": {"shape": "square", "r": 3.0, "h": 13.0}}], ["tower", 45, 12, 0, {"opt": {"shape": "square", "r": 3.0, "h": 13.0}}],
	],
	"forest": {"count": 230, "keep_out": 10.0},
}
