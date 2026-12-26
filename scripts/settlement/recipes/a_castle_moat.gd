extends RefCounted
## 環水堡（平原護城河堡）：河邊的方形城堡，引河水繞城一圈。吊橋、外城門之後還有內城門。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（A 國「護城河堡」）；城名、格局暫定。

const RECIPE := {
	"id": "a_castle_moat", "name": "環水堡", "kind": "城堡", "nation": "a", "note": "寬護城河繞城一圈，吊橋、雙重城門",
	"map": 280, "sun": -38.0, "no_flank": [-1.0, 1.0], "yard": 30.0, "wall_h": 7.4,
	"ring": [Vector2(-37, 34), Vector2(-37, -36), Vector2(37, -36), Vector2(37, 34)], "gate": 0.0, "moat": {"w": 8.0, "gap": 9.0},
	"mid_towers": [[0, 0.5], [1, 0.5], [2, 0.5]], "stairs": [0, 0.75], "ladders": 4,
	"wards": [{"pts": [Vector2(-17, 0), Vector2(-17, -30), Vector2(17, -30), Vector2(17, 0)], "loop": true, "h": 9.0, "gates": [[3, 0.5, false, "內城門"]]}],
	"waters": [{"poly": [Vector2(-72, -20), Vector2(-50, -18), Vector2(-50, -10), Vector2(-72, -8)], "depth": 1.7, "soft": 1.4}, {"poly": [Vector2(-150, -146), Vector2(-96, -146), Vector2(-88, -70), Vector2(-86, -10), Vector2(-92, 40), Vector2(-88, 90), Vector2(-96, 146), Vector2(-150, 146), Vector2(-112, 90), Vector2(-114, 40), Vector2(-108, -10), Vector2(-112, -70)], "depth": 2.0, "soft": 3.0}, {"poly": [Vector2(-92, -24), Vector2(-68, -21), Vector2(-68, -7), Vector2(-92, -4)], "depth": 1.7, "soft": 1.4}],
	"streets": [["main", 6.4, [Vector2(0, 34), Vector2(0, 0), Vector2(0, -8)]], ["dirt", 4.4, [Vector2(-28, 14), Vector2(28, 14)]], ["dirt", 4.4, [Vector2(0, 60), Vector2(50, 66), Vector2(84, 40), Vector2(86, -30)]]],
	"mods": [
		["keep", 0, -10, 0, {"opt": {"w": 16.0, "d": 11.0, "h": 15.0}}], ["barracks", -27.4, 8, 90], ["stable", 30, 18, -90, {"stalls": 4}], ["smithy", 26, -9, -90], ["barn", -28.5, -24, 90, {"opt": {"w": 9.0, "d": 6.0}}],
		["part", -20, 22, 0, {"id": "well"}], ["supply", 28, -28, 0], ["training", -26, 24, 0, {"w": 10.0, "d": 9.0, "open": true}],
		["farmstead", 92, -34, -90], ["farmstead", 94, 6, -90], ["field", 78, -62, 0, {"w": 26.0, "d": 18.0, "crop": 1}], ["field", 112, -14, 0, {"w": 18.0, "d": 26.0, "crop": 1}],
	],
	"forest": {"count": 190, "keep_out": 14.0},
}
