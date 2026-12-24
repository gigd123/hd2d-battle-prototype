extends RefCounted
## 河灣鎮（A 國城鎮，暫定）：沿河長出來的不規則老鎮，大街轉一個彎才看到領主大廳，東邊有碼頭。

const RECIPE := {
	"id": "a_town_river", "name": "河灣鎮", "kind": "城鎮", "nation": "a", "note": "河邊的不規則老鎮",
	"map": 260, "sun": -30.0, "ground": 0.62,
	"ring": [Vector2(-47, 42), Vector2(-52, 0), Vector2(-36, -40), Vector2(8, -50), Vector2(42, -34), Vector2(49, 6), Vector2(41, 42)], "gate": -6.0,
	"towers": {2: {"shape": "square", "r": 2.8, "h": 9.0}, 4: {"shape": "square", "r": 2.8, "h": 9.0}, 3: {"flag": true}},
	"side_gates": [[4, 0.55]], "stairs": [1, 0.5], "ladders": 3, "no_flank": [1.0],
	"stream": {"w": 16.0, "depth": 1.6, "pts": [Vector2(84, -134), Vector2(72, -60), Vector2(76, 0), Vector2(70, 64), Vector2(84, 134)]},
	"streets": [["main", 8.0, [Vector2(-6, 42), Vector2(-6, 8), Vector2(0, -6), Vector2(2, -22)]], ["main", 4.6, [Vector2(-34, 6), Vector2(-6, 8), Vector2(22, 4)]],
		["dirt", 4.0, [Vector2(-33, 34), Vector2(-33, -8), Vector2(-18, -20)]], ["dirt", 4.0, [Vector2(22, 34), Vector2(22, 0), Vector2(16, -20)]], ["dirt", 5.0, [Vector2(48, -12), Vector2(66, -6)]]],
	"mods": [
		["market", -6, 25, 0, {"w": 24.0, "d": 18.0, "stalls": 6}],
		["row", -21, 25, 90, {"ln": 27.0, "shops": ["sword", "mug"]}], ["row", 9, 25, -90, {"ln": 27.0, "shops": ["shield", "wheat"]}],
		["row", -36, 14, 90, {"ln": 42.0}], ["row", 25.5, 18, -90, {"ln": 32.0, "shops": ["horseshoe"]}],
		["lord", 2, -24, -8], ["row", -26, -18, 50, {"ln": 19.0}], ["row", 25, -12, -70, {"ln": 20.0}], ["row", -20, 0, 0, {"ln": 18.0}],
		["dock", 65, -6, 90],
	],
}
