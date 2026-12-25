extends RefCounted
## 翠微行宮（皇家行宮堡）：山林盆地裡的行宮。外圍是城牆，裡面一進又一進的院落、池邊亭台，東側是獨立的禁衛軍營。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（B 國「皇家行宮堡」）；城名、格局暫定。

const RECIPE := {
	"id": "b_castle_palace", "name": "翠微行宮", "kind": "城堡", "nation": "b", "note": "山林盆地的行宮，院落、亭台、禁衛營",
	"map": 310, "sun": -44.0, "yard": 30.0, "ground": 0.3, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-54, 48), Vector2(-60, 0), Vector2(-52, -46), Vector2(-16, -62), Vector2(22, -62), Vector2(56, -44), Vector2(62, 2), Vector2(54, 48)], "gate": -4.0,
	"towers": {1: null, 6: null}, "stairs": [0, 0.5], "ladders": 4,
	"slopes": [{"dir": Vector2(-1, 0), "from": 66.0, "to": 146.0, "h": 46.0, "fade": Vector2(48, 96)}, {"dir": Vector2(1, 0), "from": 68.0, "to": 146.0, "h": 46.0, "fade": Vector2(48, 96)}, {"dir": Vector2(0, -1), "from": 66.0, "to": 146.0, "h": 50.0}],
	"bailey": {"poly": [Vector2(-30, -51), Vector2(-15, -57), Vector2(20, -57), Vector2(30, -53), Vector2(30, -22), Vector2(-30, -22)], "h": 2.4, "stairs": [4, 0.5, 9.0]},
	"wards": [{"pts": [Vector2(28, 16), Vector2(28, 45)], "towers": {0: null, 1: null}, "h": 4.0, "gates": [[0, 0.44, false, "禁衛營門"]]}],
	"waters": [{"poly": [Vector2(-47, 10), Vector2(-40, 16), Vector2(-28, 14), Vector2(-24, 4), Vector2(-28, -8), Vector2(-38, -14), Vector2(-48, -8), Vector2(-51, 2)], "depth": 1.1, "soft": 1.6}],
	"streets": [["main", 7.0, [Vector2(-4, 48), Vector2(-4, 10), Vector2(0, -14)]], ["main", 4.4, [Vector2(-46, 20), Vector2(24, 18)]], ["main", 4.0, [Vector2(-18, 20), Vector2(-18, -16), Vector2(-44, -20)]], ["main", 4.4, [Vector2(38, 8), Vector2(38, -30)]]],
	"mods": [
		["keep", 0, -30, 0, {"name": "御殿", "opt": {"w": 24.0, "d": 12.0, "base": 2.0, "h": 6.0}}],
		["lord", -4, 14, 0, {"name": "前殿", "opt": {"w": 18.0, "d": 8.0}}], ["row", 17, 6, -90, {"ln": 20.0, "v": 0}],
		["garden", -45, -23, 90, {"name": "聽松亭"}], ["garden", -20, -3, -90, {"name": "望池亭"}], ["garden", -48, 30, 0, {"name": "春和亭"}], ["garden", 44, -20, 0, {"name": "攬翠亭"}], ["row", -31, 41, 180, {"ln": 18.0, "v": 1}],
		["barracks", 40, 30, -90, {"name": "禁衛軍營", "opt": {"w": 20.0, "d": 11.0}}], ["part", 33, 26, 0, {"id": "rack"}], ["armoury", 48, 4, -90], ["stable", 48, -8, -90, {"stalls": 3}],
		["orchard", -38, -36, 0, {"w": 8.0, "d": 10.0}], ["orchard", 42, -36, 0, {"w": 10.0, "d": 8.0}],
	],
	"places": [["荷池", -36, 18, ""]],
	"woods": [[Vector2(-150, -150), Vector2(150, -150), Vector2(150, 44), Vector2(74, 44), Vector2(68, 0), Vector2(62, -48), Vector2(24, -68), Vector2(-18, -68), Vector2(-58, -50), Vector2(-67, 0), Vector2(-62, 44), Vector2(-150, 44)]],
	"forest": {"count": 400, "keep_out": 5.0},
}
