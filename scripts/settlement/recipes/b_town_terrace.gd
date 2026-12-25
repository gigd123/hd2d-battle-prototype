extends RefCounted
## 雲階城（梯田山城）：城順著山坡一階一階往上，石階街道連著每一層；城外兩側山坡全是梯田，村子散在田邊。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（B 國城鎮「梯田山城」）；城名、格局暫定。

const RECIPE := {
	"id": "b_town_terrace", "name": "雲階城", "kind": "城鎮", "nation": "b", "note": "山坡上四層街，城外兩側全是梯田",
	"map": 300, "sun": -42.0, "ground": 0.66, "yard": 31.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-42, 52), Vector2(-50, 8), Vector2(-46, -46), Vector2(-20, -62), Vector2(24, -62), Vector2(48, -46), Vector2(52, 8), Vector2(44, 52)], "gate": 2.0,
	"towers": {1: null, 2: null, 3: null, 4: null, 5: null, 6: null}, "crags": [1, 2, 3, 4, 5], "stairs": [0, 0.4], "ladders": 3,
	"slopes": [{"dir": Vector2(0, -1), "from": 40.0, "to": 124.0, "h": 46.0}],
	"baileys": [
		{"poly": [Vector2(-49, -48), Vector2(-22, -65), Vector2(26, -65), Vector2(51, -48), Vector2(54, 10), Vector2(-52, 10)], "h": 2.6, "stairs": [4, 0.5, 8.0], "open": [0, 1, 2, 3, 5]},
		{"poly": [Vector2(-49, -48), Vector2(-22, -65), Vector2(26, -65), Vector2(51, -48), Vector2(53, -13), Vector2(-51, -13)], "h": 2.6, "y": 2.6, "stairs": [4, 0.3, 7.0], "open": [0, 1, 2, 3, 5]},
		{"poly": [Vector2(-49, -48), Vector2(-22, -65), Vector2(26, -65), Vector2(51, -48), Vector2(51.5, -36), Vector2(-49.5, -36)], "h": 2.6, "y": 5.2, "stairs": [4, 0.61, 7.0], "open": [0, 1, 2, 3, 5]},
		{"poly": [Vector2(-118, -40), Vector2(-66, -40), Vector2(-66, 30), Vector2(-118, 30)], "h": 1.7, "y": 0.0, "open": [0, 1, 3]},
		{"poly": [Vector2(-118, -40), Vector2(-66, -40), Vector2(-66, 13), Vector2(-118, 13)], "h": 1.7, "y": 1.7, "open": [0, 1, 3]},
		{"poly": [Vector2(-118, -40), Vector2(-66, -40), Vector2(-66, -4), Vector2(-118, -4)], "h": 1.7, "y": 3.4, "open": [0, 1, 3]},
		{"poly": [Vector2(-118, -40), Vector2(-66, -40), Vector2(-66, -21), Vector2(-118, -21)], "h": 1.7, "y": 5.1, "open": [0, 1, 3]},
		{"poly": [Vector2(66, -40), Vector2(118, -40), Vector2(118, 30), Vector2(66, 30)], "h": 1.7, "y": 0.0, "open": [0, 1, 3]},
		{"poly": [Vector2(66, -40), Vector2(118, -40), Vector2(118, 13), Vector2(66, 13)], "h": 1.7, "y": 1.7, "open": [0, 1, 3]},
		{"poly": [Vector2(66, -40), Vector2(118, -40), Vector2(118, -4), Vector2(66, -4)], "h": 1.7, "y": 3.4, "open": [0, 1, 3]},
		{"poly": [Vector2(66, -40), Vector2(118, -40), Vector2(118, -21), Vector2(66, -21)], "h": 1.7, "y": 5.1, "open": [0, 1, 3]}],
	"streets": [["main", 7.0, [Vector2(2, 52), Vector2(2, 18)]], ["main", 5.0, [Vector2(-40, 4), Vector2(42, 4)]], ["main", 5.0, [Vector2(-40, -18), Vector2(42, -18)]], ["main", 5.0, [Vector2(-36, -41), Vector2(38, -41)]], ["dirt", 5.0, [Vector2(2, 64), Vector2(-60, 66), Vector2(-92, 44)]], ["dirt", 5.0, [Vector2(2, 64), Vector2(60, 66), Vector2(92, 44)]]],
	"mods": [
		["market", 2, 35, 0, {"w": 23.0, "d": 17.0, "stalls": 6}], ["row", -13, 36, 90, {"ln": 26.0, "shops": ["wheat", "mug"]}], ["row", 17, 36, -90, {"ln": 26.0, "shops": ["sword", "wheat"]}], ["row", -28, 33, 90, {"ln": 22.0, "deep": 7.0}], ["row", 32, 33, -90, {"ln": 22.0, "deep": 7.0}],
		["row", -26, 1, 0, {"ln": 30.0, "deep": 9.0}], ["row", 28, 1, 0, {"ln": 32.0, "deep": 9.0}],
		["row", -31, -21, 0, {"ln": 26.0, "deep": 13.0}], ["barn", 34, -21, 0, {"name": "大糧倉"}], ["row", 14, -21, 0, {"ln": 20.0, "deep": 9.0}],
		["lord", -4, -42.5, 0, {"opt": {"w": 16.0, "d": 8.0}, "name": "縣衙"}], ["row", -27, -44, 0, {"ln": 16.0, "deep": 6.0}], ["row", 27, -44, 0, {"ln": 18.0, "deep": 6.0}],
		["field", -91, 21.5, 0, {"w": 40.0, "d": 13.0, "paddy": true}], ["field", -92, 4.5, 0, {"w": 46.0, "d": 13.0, "paddy": true}], ["field", -91, -12.5, 0, {"w": 40.0, "d": 13.0, "paddy": true}], ["field", -92, -30.0, 0, {"w": 46.0, "d": 13.0, "paddy": true}], ["field", 91, 21.5, 0, {"w": 40.0, "d": 13.0, "paddy": true}], ["field", 92, 4.5, 0, {"w": 46.0, "d": 13.0, "paddy": true}], ["field", 91, -12.5, 0, {"w": 40.0, "d": 13.0, "paddy": true}], ["field", 92, -30.0, 0, {"w": 46.0, "d": 13.0, "paddy": true}],
		["farmstead", -82, 40, 0], ["farmstead", -106, 42, 0], ["farmstead", 82, 40, 0], ["farmstead", 106, 42, 0], ["green", -94, 56, 0], ["green", 94, 56, 0],
	],
	"forest": {"count": 230, "keep_out": 7.0},
}
