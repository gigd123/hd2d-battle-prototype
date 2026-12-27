extends RefCounted
## 望雪堡（邊境軍事要塞）：守著往伊斯卡爾王國的大路。內外兩道城牆、每隔一段一座瞭望塔，兩牆之間是大馬廄與集結場。
## 依據：Leo 2026-12-25 的據點文案（A 國城堡 2）；城名、格局暫定。攻城戰只打外牆正面，內牆是背景。

const RECIPE := {
	"id": "a_castle_north", "name": "望雪堡", "kind": "城堡", "nation": "a", "note": "內外兩道城牆、瞭望塔、大馬廄",
	"map": 270, "mound": 2.0, "sun": -40.0, "yard": 31.0,
	"ring": [Vector2(-44, 44), Vector2(-54, 34), Vector2(-54, -38), Vector2(-44, -48), Vector2(44, -48), Vector2(54, -38), Vector2(54, 34), Vector2(44, 44)], "gate": 0.0,
	"towers": {0: {"shape": "square", "r": 3.4, "h": 12.0}, 1: null, 2: null, 3: {"shape": "square", "r": 3.4, "h": 12.0}, 4: {"shape": "square", "r": 3.4, "h": 12.0}, 5: null, 6: null, 7: {"shape": "square", "r": 3.4, "h": 12.0}},
	"mid_towers": [[1, 0.18], [1, 0.82], [3, 0.5], [5, 0.18], [5, 0.82]], "stairs": [1, 0.5], "ladders": 4,
	"wards": [{"pts": [Vector2(-25, 7), Vector2(-25, -30), Vector2(25, -30), Vector2(25, 7)], "loop": true, "h": 8.4, "gates": [[3, 0.5, false, "內城門"]],
		"towers": {0: {"shape": "round", "r": 3.6, "h": 13.0, "roof_h": 8.0}, 1: {"shape": "round", "r": 3.6, "h": 13.0, "roof_h": 8.0}, 2: {"shape": "round", "r": 3.6, "h": 13.0, "roof_h": 8.0}, 3: {"shape": "round", "r": 3.6, "h": 13.0, "roof_h": 8.0}}}],
	"streets": [["main", 7.0, [Vector2(0, 44), Vector2(0, 0)]], ["dirt", 5.0, [Vector2(-34, 20), Vector2(34, 20)]], ["dirt", 5.0, [Vector2(-36, 26), Vector2(-36, -36), Vector2(36, -36), Vector2(36, 26)]]],
	"mods": [
		["keep", 0, -5, 0, {"opt": {"w": 20.0, "d": 12.0, "h": 15.0}}],
		["stable", -45, -10, 90, {"stalls": 6}], ["stable", 45, 6, -90, {"stalls": 6}], ["stable", -31, 35.5, 180, {"stalls": 4}],
		["barracks", 43, -20, -90], ["smithy", 28, 31.5, 180], ["supply", -46, 22, 0], ["training", -20, -39, 0, {"w": 26.0, "d": 9.0, "open": true}], ["part", 20, 22, 0, {"id": "well"}], ["part", 22, -39, 0, {"id": "table"}],
	],
}
