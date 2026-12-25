extends RefCounted
## 鹿原鎮（雪原牧業城）：雪原與針葉林的交界。東半邊是一格格的大牲畜圍欄，西北邊挨著森林是獵人營地，城外還有放牧場。
## 依據：Leo 2026-12-25 的據點文案（C 國城鎮 2）；城名、格局暫定。

const RECIPE := {
	"id": "c_town_herd", "name": "鹿原鎮", "kind": "城鎮", "nation": "c", "note": "雪原邊的牧業城，大圍欄、獵人營地",
	"map": 290, "sun": -36.0, "ground": 0.55, "no_flank": [1.0], "yard": 32.0,
	"ring": [Vector2(-48, 44), Vector2(-52, 4), Vector2(-40, -34), Vector2(-8, -50), Vector2(44, -48), Vector2(66, -18), Vector2(64, 24), Vector2(46, 44)], "gate": -14.0,
	"towers": {2: {"shape": "square", "r": 3.0, "h": 10.0}, 5: {"shape": "square", "r": 3.0, "h": 10.0}, 6: null}, "side_gates": [[5, 0.5, true, "牧場門"], [2, 0.5, true, "獵人門"]], "stairs": [1, 0.4], "ladders": 4,
	"streets": [["main", 7.0, [Vector2(-14, 44), Vector2(-14, 4), Vector2(-10, -10)]], ["dirt", 5.0, [Vector2(-14, 6), Vector2(65, 3)]], ["dirt", 4.4, [Vector2(-32, 34), Vector2(-33, 2), Vector2(-26, -22), Vector2(-24, -42)]],
		["dirt", 6.0, [Vector2(65, 3), Vector2(90, 0), Vector2(120, 10)]], ["dirt", 4.4, [Vector2(-24, -42), Vector2(-34, -56), Vector2(-46, -64)]]],
	"mods": [
		["market", -14, 25, 0, {"w": 22.0, "d": 18.0, "stalls": 6}],
		["row", 0.5, 25, -90, {"ln": 28.0, "shops": ["horseshoe", "wheat"]}], ["row", -36, 22, 90, {"ln": 32.0, "deep": 7.6}],
		["lord", -8, -16, 0], ["row", -30, -8, 70, {"ln": 18.0, "deep": 7.0}], ["row", 14, 1, 0, {"ln": 20.0}], ["barn", 17, 11, 180], ["stable", 19, 34, 180, {"stalls": 5}],
		["pen", 37, 17, 0, {"w": 17.0, "d": 13.0, "n": 4}], ["pen", 53, 17, 0, {"w": 12.0, "d": 13.0, "n": 2}], ["pen", 38, 33, 0, {"w": 14.0, "d": 11.0}],
		["pen", 36, -13, 180, {"w": 20.0, "d": 18.0, "n": 6}], ["pen", 53, -13, 180, {"w": 11.0, "d": 18.0, "n": 3}], ["barn", 32, -36, 0], ["barn", 14, -30, 0], ["part", 47, -32, 0, {"id": "woodshed"}],
		["hunters", -54, -70, 30], ["hunters", -76, -44, 80],
		["pen", 98, -26, 180, {"w": 34.0, "d": 26.0, "n": 8}], ["pen", 100, 32, 0, {"w": 32.0, "d": 24.0, "n": 7}], ["farmstead", 84, -54, 0],
	],
	"woods": [[Vector2(-140, -140), Vector2(-20, -140), Vector2(-30, -92), Vector2(-66, -84), Vector2(-92, -50), Vector2(-80, 0), Vector2(-86, 40), Vector2(-140, 50)]],
	"forest": {"count": 330, "keep_out": 5.0},
}
