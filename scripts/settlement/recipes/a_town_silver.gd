extends RefCounted
## 銀脈城（礦業城）：背靠山脈，城後岩壁就是礦坑口；礦石從木板道拉到熔爐，工匠街連到城門。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（A 國城鎮「銀脈礦業城」）；城名、格局暫定。

const RECIPE := {
	"id": "a_town_silver", "name": "銀脈城", "kind": "城鎮", "nation": "a", "note": "山腳礦城，礦坑、冶煉爐、工匠街",
	"map": 290, "sun": -40.0, "ground": 0.78, "yard": 32.0,
	"ring": [Vector2(-46, 48), Vector2(-56, 14), Vector2(-50, -30), Vector2(-24, -48), Vector2(26, -50), Vector2(52, -32), Vector2(58, 12), Vector2(48, 48)], "gate": 2.0,
	"towers": {3: null, 4: null}, "crags": [2, 3, 4], "crag_h": Vector2(11, 15), "mid_towers": [[0, 0.5]], "side_gates": [[6, 0.5, true, "礦石門"]], "stairs": [1, 0.35], "ladders": 4, "no_flank": [1.0],
	"slopes": [{"dir": Vector2(0, -1), "from": 34.0, "to": 116.0, "h": 50.0}],
	"streets": [["main", 7.0, [Vector2(2, 48), Vector2(2, 10), Vector2(0, -4)]], ["dirt", 6.0, [Vector2(-44, -24), Vector2(-20, -34), Vector2(22, -35), Vector2(44, -24)]], ["dirt", 5.0, [Vector2(-48, 8), Vector2(52, 8)]], ["dirt", 4.4, [Vector2(-30, 40), Vector2(-30, 8), Vector2(-30, -26)]], ["dirt", 4.4, [Vector2(32, 40), Vector2(32, 8), Vector2(32, -26)]], ["dirt", 5.0, [Vector2(53, 30), Vector2(78, 24), Vector2(100, 0), Vector2(100, -30)]]],
	"mods": [
		["market", 2, 27, 0, {"w": 23.0, "d": 16.0, "stalls": 6}],
		["row", -13, 30, 90, {"ln": 26.0, "shops": ["sword", "shield"]}], ["row", 17, 30, -90, {"ln": 26.0, "shops": ["horseshoe", "mug"]}], ["row", -34, 27, 90, {"ln": 24.0}], ["row", 36, 28, -90, {"ln": 24.0}],
		["lord", 1, -2, 0, {"opt": {"w": 16.0, "d": 10.0}, "name": "礦務大廳"}], ["smithy", -20, 5, 0], ["smithy", 20, 5, 0], ["row", 43, 5, 0, {"ln": 12.0}], ["barn", -42, 4, 0, {"opt": {"w": 9.0, "d": 6.5}, "name": "礦石倉"}],
		["mine", -12, -43, 0, {"ln": 7.0}], ["mine", 16, -44, 0, {"ln": 7.0}], ["part", 2, -40, 0, {"id": "furnace", "opt": {"w": 5.0, "d": 4.4}}], ["part", -30, -36, 25, {"id": "furnace", "opt": {"w": 5.0, "d": 4.4}}], ["part", 32, -37, -25, {"id": "furnace", "opt": {"w": 5.0, "d": 4.4}}],
		["part", -21, -26, 0, {"id": "coal", "opt": {"s": 1.2, "ore": true}}], ["part", 22, -27, 0, {"id": "coal", "opt": {"s": 1.2, "ore": true}}], ["part", -44, -14, 0, {"id": "coal", "opt": {"s": 1.0}}], ["part", 42, -10, 0, {"id": "logs"}],
		["mine", 104, -42, 0, {"ln": 9.0}], ["crag", 88, -44, 4, {"ln": 22.0, "h": 12.0}], ["crag", 120, -44, -4, {"ln": 22.0, "h": 13.0}], ["part", 112, -26, 0, {"id": "coal", "opt": {"s": 1.4, "ore": true}}], ["lumber", 86, -14, 90], ["farmstead", 112, 18, -90],
	],
	"forest": {"count": 220, "keep_out": 9.0},
	# 街道戰：工匠街全部讓出來，守軍退到城後礦坑口的空地。攻方得從官署兩旁或熔爐外側擠過去，一出來就碰上排好的步兵，騎兵再從兩邊衝
	"raid": {
		"clear": Rect2(-60, -24, 66, 48), "stand": true,
		"lanes": [
			{"from": Vector2(2, 42), "cols": 1, "to": [Vector2(8, 26), Vector2(2, 12), Vector2(8, -3), Vector2(14, -12), Vector2(14, -22)]},
			{"from": Vector2(-29, 42), "cols": 1, "to": [Vector2(-29, 24), Vector2(-33, 10), Vector2(-33, -8), Vector2(-20, -20)]},
			{"from": Vector2(31, 42), "cols": 1, "to": [Vector2(31, 24), Vector2(32, 10), Vector2(33, -8), Vector2(20, -20)]},
		],
		"lane_order": [0, 1, 2, 0, 0],
		"cav_lane": {"from": Vector2(2, 64), "cols": 1, "to": [Vector2(8, 26), Vector2(2, 12), Vector2(-7, -3), Vector2(-14, -12), Vector2(-14, -22)]},
		"foot": [[Vector2(14, -23), Vector2(13, -6)], [Vector2(-14, -23), Vector2(-13, -6)], [Vector2(26, -20), Vector2(32, -4)],
			[Vector2(-26, -20), Vector2(-32, -4)], [Vector2(6, -25), Vector2(12, -8)], [Vector2(-6, -25), Vector2(-12, -8)], [Vector2(0, -30), Vector2(0, -20)]],
		"arc": [[Vector2(10, -31), Vector2(13, -8)], [Vector2(-6, -32), Vector2(-13, -8)], [Vector2(24, -28), Vector2(30, -6)], [Vector2(-23, -29), Vector2(-30, -6)]],
		"cav": [[Vector2(43, -26), Vector2(33, -10)], [Vector2(-43, -24), Vector2(-33, -10)], [Vector2(38, -31), Vector2(30, -14)], [Vector2(-37, -31), Vector2(-30, -14)]],
		"sortie": [Vector2(14, -23)],
		"player": [Vector2(2, 58), Vector2(0, -27)],
	},
}
