extends RefCounted
## 祖脈堡（王族祖堡）：高地上的老城堡。厚石牆順著地勢圍一圈，東邊整塊是家族墓園，正中立著祖先紀念碑，主堡在西北高台上看著它。
## 依據：Leo 2026-12-25 的據點文案（E 國城堡 1）；E 國方向還沒定案，沿用已選的深灰石外觀，城名、格局暫定。

const RECIPE := {
	"id": "e_castle_old", "name": "祖脈堡", "kind": "城堡", "nation": "e", "note": "高地祖堡，家族墓園與祖先紀念碑",
	"map": 270, "mound": 8.0, "hill": true, "sun": -46.0, "wall_h": 7.0,
	"ring": [Vector2(-38, 42), Vector2(-54, 14), Vector2(-46, -28), Vector2(-14, -46), Vector2(26, -48), Vector2(54, -22), Vector2(52, 18), Vector2(38, 42)], "gate": -2.0,
	"towers": {3: {"r": 3.0, "h": 12.0}, 4: {"r": 3.0, "h": 12.0}}, "stairs": [1, 0.78], "ladders": 4,
	"bailey": {"poly": [Vector2(-32, -34), Vector2(6, -39), Vector2(8, -6), Vector2(-32, -6)], "h": 3.6, "stairs": [2, 0.55, 7.0]},
	"streets": [["main", 6.4, [Vector2(-2, 42), Vector2(-4, 14), Vector2(-14, 5)]], ["main", 4.4, [Vector2(-34, 12), Vector2(-4, 12), Vector2(30, 4)]]],
	"mods": [
		["keep", -13, -11, 0], ["graveyard", 29, -15, 0, {"w": 26.0, "d": 25.0, "h": 11.0}], ["barracks", -39, 0, 90], ["smithy", -29, 26, 90], ["stable", 40, 18, -90, {"stalls": 4}], ["part", 18, 24, 0, {"id": "well"}], ["barn", 28, 32, 180, {"opt": {"w": 9.0}}],
	],
	"trees": [[20, -31, 0.95], [44, -29, 0.95], [47, -4, 0.9], [15, -40, 0.9], [-28, -30, 0.8]],
	"forest": {"count": 200, "keep_out": 12.0},
}
