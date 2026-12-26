extends RefCounted
## 艾森哈特王都（王室直轄城）：左右對稱、房子整排同一個樣式。中央廣場正對王室官邸，兩側是四座家族宅邸。
## 依據：Leo 2026-12-25 的據點文案（E 國城鎮 1）；E 國方向還沒定案，沿用已選的深灰石外觀，城名、格局暫定。

const RECIPE := {
	"id": "e_town_royal", "name": "艾森哈特王都", "kind": "城鎮", "nation": "e", "note": "左右對稱，王室官邸、家族宅邸、中央廣場",
	"map": 290, "sun": -34.0, "ground": 0.6, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-50, 52), Vector2(-60, 36), Vector2(-60, -40), Vector2(-46, -56), Vector2(46, -56), Vector2(60, -40), Vector2(60, 36), Vector2(50, 52)], "gate": 0.0,
	"towers": {1: null, 6: null}, "mid_towers": [[1, 0.3], [1, 0.7], [5, 0.3], [5, 0.7]], "side_gates": [[3, 0.5]], "stairs": [1, 0.5], "ladders": 4,
	"streets": [["main", 9.0, [Vector2(0, 52), Vector2(0, -10)]], ["main", 5.0, [Vector2(-54, 19), Vector2(54, 19)]], ["main", 5.0, [Vector2(-25.5, 46), Vector2(-25.5, 19)]], ["main", 5.0, [Vector2(25.5, 46), Vector2(25.5, 19)]],
		["main", 4.6, [Vector2(-42, 46), Vector2(-42, -39), Vector2(42, -39), Vector2(42, 46)]]],
	"mods": [
		["plaza", 0, 2, 0, {"w": 38.0, "d": 28.0, "mid": "well", "name": "王室廣場"}],
		["keep", 0, -13, 0, {"name": "王室官邸", "opt": {"w": 22.0, "d": 15.0, "h": 13.5}}],
		["lord", -20, 8, 90, {"name": "家族宅邸", "opt": {"w": 14.0, "d": 10.0}}], ["lord", 20, 8, -90, {"name": "家族宅邸", "opt": {"w": 14.0, "d": 10.0}}],
		["lord", -20, -12, 90, {"name": "內務府", "opt": {"w": 14.0, "d": 10.0}}], ["lord", 20, -12, -90, {"name": "鐵務府", "opt": {"w": 14.0, "d": 10.0}}],
		["row", -14, 36, 90, {"ln": 26.0, "shops": ["sword", "shield"], "v": 0}], ["row", 14, 36, -90, {"ln": 26.0, "shops": ["mug", "wheat"], "v": 0}],
		["row", -30, 35, 90, {"ln": 24.0, "v": 0}], ["row", 30, 35, -90, {"ln": 24.0, "v": 0}],
		["row", -46, 35, 90, {"ln": 22.0, "v": 3}], ["row", 46, 35, -90, {"ln": 22.0, "v": 3}],
		["row", -46, -10, 90, {"ln": 46.0, "v": 0}], ["row", 46, -10, -90, {"ln": 46.0, "v": 0}],
		["barracks", -24, -43, 0, {"name": "王室衛隊"}], ["barracks", 24, -43, 0, {"name": "王室衛隊"}],
	],
	"trees": [[-10.5, 46, 0.7], [10.5, 46, 0.7], [-17, -20, 0.75], [17, -20, 0.75], [-17, -30, 0.75], [17, -30, 0.75]],
	"forest": {"count": 160, "keep_out": 10.0},
	# 街道戰：四大家族的宅邸圍出王宮前的大廣場。重裝步兵守南邊的廣場口，宅邸中間的兩條窄巷也各堵一隊，攻方有兩路會從外側的大路繞到窄巷
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(0, 45), "cols": 1, "to": [Vector2(0, 24), Vector2(5, 8), Vector2(3, -8)]},
			{"from": Vector2(-25, 45), "cols": 1, "to": [Vector2(-25, 20), Vector2(-41, 18), Vector2(-41, -1), Vector2(-20, -1.5), Vector2(-4, -6)]},
			{"from": Vector2(25, 45), "cols": 1, "to": [Vector2(25, 20), Vector2(41, 18), Vector2(41, -1), Vector2(20, -1.5), Vector2(4, -6)]},
		],
		"lane_order": [0, 1, 2, 0, 0],
		"cav_lane": {"from": Vector2(0, 68), "cols": 1, "to": [Vector2(0, 24), Vector2(5, 8), Vector2(3, -8)]},
		"foot": [[Vector2(0, 15), Vector2(0, 36)], [Vector2(-20, -1.5), Vector2(-40, -1)], [Vector2(20, -1.5), Vector2(40, -1)],
			[Vector2(-8, 15), Vector2(-5, 36)], [Vector2(8, 15), Vector2(5, 36)], [Vector2(-15, -3), Vector2(-30, -1)], [Vector2(15, -3), Vector2(30, -1)]],
		"arc": [[Vector2(0, 9), Vector2(0, 32)], [Vector2(-7, 8), Vector2(-4, 32)], [Vector2(7, 8), Vector2(4, 32)], [Vector2(0, -8), Vector2(0, 20)]],
		"cav": [[Vector2(-16, -24), Vector2(-12, -6)], [Vector2(16, -24), Vector2(12, -6)], [Vector2(-22, -30), Vector2(-16, -14)], [Vector2(22, -30), Vector2(16, -14)]],
		"sortie": [Vector2(0, 15)],
		"player": [Vector2(0, 62), Vector2(0, 4)],
	},
}
