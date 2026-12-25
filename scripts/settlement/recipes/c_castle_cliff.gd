extends RefCounted
## 寒崖堡（寒林高崖堡）：森林深處、背靠高崖。後面三面就是岩壁，正面一道石腳木牆，密林把整座堡遮住，走近了才看得到。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（C 國「寒林高崖堡」）；城名、格局暫定。

const RECIPE := {
	"id": "c_castle_cliff", "name": "寒崖堡", "kind": "城堡", "nation": "c", "note": "密林深處，背靠高崖，正面石腳木牆",
	"map": 270, "sun": -44.0, "yard": 30.0, "no_flank": [-1.0, 1.0], "palisade": true, "siege": {"wall_style": "c_wood"},
	"ring": [Vector2(-34, 36), Vector2(-42, 10), Vector2(-38, -20), Vector2(-12, -34), Vector2(18, -34), Vector2(40, -18), Vector2(42, 12), Vector2(36, 36)], "gate": 2.0,
	"towers": {0: {"part": "watch"}, 7: {"part": "watch"}, 1: null, 2: null, 3: null, 4: null, 5: null, 6: null}, "crags": [1, 2, 3, 4, 5], "crag_h": Vector2(17, 26), "ladders": 3,
	"slopes": [{"dir": Vector2(0, -1), "from": 4.0, "to": 74.0, "h": 66.0}, {"dir": Vector2(-1, 0), "from": 38.0, "to": 104.0, "h": 34.0, "fade": Vector2(20, 60)}, {"dir": Vector2(1, 0), "from": 38.0, "to": 104.0, "h": 34.0, "fade": Vector2(20, 60)}],
	"streets": [["dirt", 5.6, [Vector2(2, 36), Vector2(2, 4)]], ["dirt", 4.0, [Vector2(-28, 12), Vector2(30, 12)]]],
	"mods": [
		["keep", 1, -5, 0, {"opt": {"w": 16.0, "d": 12.0, "h": 13.0}}], ["barracks", -21, 20, 90], ["row", 24, 20, -90, {"ln": 16.0, "deep": 7.0}], ["stable", -27, -5, 90, {"stalls": 4}], ["smithy", 27, -4, -90],
		["part", -11, 12, 0, {"id": "bonfire"}], ["part", 14, 11, 0, {"id": "well"}], ["part", 17, 30, 180, {"id": "logs"}], ["part", -12, -20, 20, {"id": "logs"}], ["part", 17, -20, -20, {"id": "woodshed"}],
		["hunters", 74, 62, -90], ["lumber", -78, 66, 90], ["watch", -58, 46, 0],
	],
	"woods": [[Vector2(-134, -134), Vector2(134, -134), Vector2(134, 92), Vector2(74, 84), Vector2(52, 46), Vector2(48, 12), Vector2(44, -24), Vector2(20, -40), Vector2(-14, -40), Vector2(-44, -24), Vector2(-48, 10), Vector2(-44, 44), Vector2(-70, 84), Vector2(-134, 92)]],
	"forest": {"count": 520, "keep_out": 4.0},
}
