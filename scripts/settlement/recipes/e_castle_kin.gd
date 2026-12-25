extends RefCounted
## 黑爐堡（家族領地堡）：腹地的方形雙圈城堡。內圈是主堡、家族宅邸和中庭，外圈兩側是私兵兵營；東牆外就是自家的礦坑與鍛造場。
## 依據：Leo 2026-12-25 的據點文案（E 國城堡 2）；E 國方向還沒定案，沿用已選的深灰石外觀，城名、格局暫定。

const RECIPE := {
	"id": "e_castle_kin", "name": "黑爐堡", "kind": "城堡", "nation": "e", "note": "內圈家族宅邸，外圈私兵，堡旁是礦坑",
	"map": 280, "mound": 1.0, "sun": -36.0, "yard": 31.0, "no_flank": [1.0],
	"ring": [Vector2(-44, 44), Vector2(-50, -30), Vector2(-34, -48), Vector2(36, -48), Vector2(50, -30), Vector2(46, 44)], "gate": 2.0,
	"towers": {2: {"r": 2.8, "h": 11.8}, 3: {"r": 2.8, "h": 11.8}}, "side_gates": [[4, 0.3, true, "礦坑門"]], "stairs": [0, 0.7], "ladders": 4,
	"wards": [{"pts": [Vector2(-26, 8), Vector2(-26, -39), Vector2(28, -39), Vector2(28, 8)], "loop": true, "h": 9.0, "gates": [[3, 0.48, false, "內院門"]]}],
	"streets": [["main", 6.4, [Vector2(2, 44), Vector2(2, -8)]], ["main", 4.4, [Vector2(-34, 22), Vector2(36, 22)]], ["dirt", 5.0, [Vector2(36, 22), Vector2(35, -15), Vector2(50, -8), Vector2(62, -4)]]],
	"mods": [
		["plaza", 2, -5, 0, {"w": 20.0, "d": 14.0, "mid": "well", "name": "中庭"}], ["keep", 10, -14, 0], ["lord", -9.5, -10, 90, {"name": "家族宅邸", "opt": {"w": 14.0, "d": 9.0}}],
		["barracks", -36, 4, 90, {"name": "私兵兵營"}], ["barracks", 38, 28, -90, {"name": "私兵兵營"}], ["stable", -34, 32, 90, {"stalls": 4}], ["armoury", -36, -20, 90], ["training", 24, 33, 0, {"w": 13.0, "d": 12.0}],
		["mine", 74, -4, -90, {"ln": 10.0}], ["crag", 77, 14, -90, {"ln": 26.0, "h": 9.0}], ["crag", 77, -23, -90, {"ln": 28.0, "h": 10.0}], ["smithy", 64, 22, -90], ["part", 62, -18, 0, {"id": "coal", "opt": {"s": 1.2, "ore": true}}], ["part", 66, -26, 20, {"id": "logs"}],
	],
	"slopes": [{"dir": Vector2(1, 0), "from": 74.0, "to": 128.0, "h": 40.0, "fade": Vector2(44, 80)}],
	"forest": {"count": 220, "keep_out": 9.0},
}
