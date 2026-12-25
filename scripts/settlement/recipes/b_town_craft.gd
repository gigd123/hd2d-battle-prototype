extends RefCounted
## 鍛山城（帝國山麓工匠城）：背靠大山，城一層層往上疊。下層市集與民居、第二層工匠坊、第三層領主大廳、最上層礦坑與熔爐。
## 依據：Leo 2026-12-25 的據點文案（B 國城鎮 2）；城名、格局暫定。攻城戰只打山腳的正面牆。

const RECIPE := {
	"id": "b_town_craft", "name": "鍛山城", "kind": "城鎮", "nation": "b", "note": "山坡上疊四層，工匠坊、礦坑、熔爐",
	"map": 280, "sun": -38.0, "ground": 0.72, "yard": 31.0,
	"ring": [Vector2(-46, 50), Vector2(-52, 10), Vector2(-46, -36), Vector2(-30, -56), Vector2(30, -58), Vector2(48, -38), Vector2(52, 10), Vector2(46, 50)], "gate": 0.0,
	"towers": {2: null, 3: null, 4: null, 5: null}, "crags": [1, 2, 3, 4, 5], "stairs": [0, 0.5], "ladders": 4,
	"slopes": [{"dir": Vector2(0, -1), "from": -22.0, "to": 118.0, "h": 36.0}],
	"baileys": [
		{"poly": [Vector2(-50, -40), Vector2(-33, -60), Vector2(33, -62), Vector2(52, -42), Vector2(54, 8), Vector2(-54, 8)], "h": 3.0, "stairs": [4, 0.5, 9.0], "open": [0, 1, 2, 3, 5]},
		{"poly": [Vector2(-50, -40), Vector2(-33, -60), Vector2(33, -62), Vector2(52, -42), Vector2(53, -15), Vector2(-53, -15)], "h": 3.0, "y": 3.0, "stairs": [4, 0.66, 7.0], "open": [0, 1, 2, 3, 5]},
		{"poly": [Vector2(-48.5, -39), Vector2(-33, -60), Vector2(33, -62), Vector2(51, -41), Vector2(50.5, -39)], "h": 3.0, "y": 6.0, "stairs": [4, 0.56, 6.0], "open": [0, 1, 2, 3]}],
	"streets": [["main", 8.0, [Vector2(0, 50), Vector2(0, 17)]], ["dirt", 4.4, [Vector2(-28, 42), Vector2(-28, 14), Vector2(28, 14), Vector2(28, 42)]],
		["main", 5.0, [Vector2(-44, 2.6), Vector2(44, 2.6)]], ["main", 5.0, [Vector2(-42, -19), Vector2(42, -19)]], ["dirt", 6.0, [Vector2(-32, -43), Vector2(34, -43)]]],
	"mods": [
		["market", 0, 31, 0, {"w": 24.0, "d": 18.0, "stalls": 6}],
		["row", -14.5, 33, 90, {"ln": 28.0, "shops": ["sword", "mug"]}], ["row", 14.5, 33, -90, {"ln": 28.0, "shops": ["shield", "wheat"]}],
		["row", -31.5, 28, 90, {"ln": 26.0, "deep": 8.0}], ["row", 31.5, 28, -90, {"ln": 26.0}],
		["smithy", -36, -1.5, 0], ["smithy", 20, -1.5, 0], ["smithy", 38, -1.5, 0], ["row", 4, -1.5, 0, {"ln": 13.0, "deep": 8.0}], ["part", -7, -6, 0, {"id": "furnace", "opt": {"w": 5.0, "d": 4.4}}],
		["lord", 17, -20, 0], ["row", -29, -22.5, 0, {"ln": 28.0, "deep": 13.0}], ["armoury", 37, -23, 0],
		["mine", -14, -53.5, 0, {"ln": 7.0, "y": 9.0}], ["mine", 16, -54.5, 0, {"ln": 7.0, "y": 9.0}], ["part", 1, -51, 0, {"id": "furnace", "opt": {"w": 5.0, "d": 4.4}}], ["part", 30, -48, 0, {"id": "furnace", "opt": {"w": 5.0, "d": 4.4}}], ["part", -25, -46, 0, {"id": "coal", "opt": {"s": 1.0, "ore": true}}],
	],
	"forest": {"count": 260, "keep_out": 9.0},
}
