extends RefCounted
## 南岬堡（海崖瞭望堡）：蓋在陡峭海崖上，北、東兩面直接落到海裡，不用城牆。崖頂是海岸烽火台，沿崖一排瞭望塔；西邊是山，只有一條路從南邊上來。
## 依據：Leo 2026-12-25 的據點文案（D 國城堡 2）；城名、格局暫定。攻城戰只打南面的牆，海崖不能爬。

const RECIPE := {
	"id": "d_castle_south", "name": "南岬堡", "kind": "城堡", "nation": "d", "note": "海崖上的瞭望堡，烽火台，兩面臨海",
	"map": 280, "sun": -28.0, "water_y": -13.0, "no_flank": [1.0], "yard": 30.0,
	"ring": [Vector2(-32, 40), Vector2(-40, 2), Vector2(-32, -38), Vector2(4, -50), Vector2(38, -34), Vector2(45, 4), Vector2(38, 40)], "gate": 0.0,
	"open": [2, 3, 4], "towers": {3: null, 4: null}, "stairs": [0, 0.45], "ladders": 3,
	"waters": [{"poly": [Vector2(-70, -142), Vector2(-60, -84), Vector2(-37, -43), Vector2(4, -55), Vector2(43, -38), Vector2(50, 4), Vector2(50, 44), Vector2(68, 76), Vector2(76, 142), Vector2(142, 142), Vector2(142, -142)], "depth": 15.0, "soft": 1.6}],
	"scarps": [[[Vector2(-68, -136), Vector2(-58.6, -83), Vector2(-36, -41), Vector2(4, -53.4), Vector2(41.8, -37), Vector2(48.4, 4), Vector2(48.4, 44.6), Vector2(66.4, 76.6), Vector2(74.4, 138)], 14.2, 0.0, 3.0]],
	"slopes": [{"dir": Vector2(-1, 0), "from": 36.0, "to": 118.0, "h": 44.0, "fade": Vector2(50, 90)}],
	"streets": [["dirt", 6.0, [Vector2(0, 40), Vector2(0, 10), Vector2(6, -6)]], ["dirt", 4.0, [Vector2(-28, 10), Vector2(30, 10)]], ["dirt", 4.0, [Vector2(6, 8), Vector2(26, -8), Vector2(24, -30), Vector2(4, -36)]]],
	"mods": [
		["keep", -4, -7, 0], ["barracks", 31, 21, -90], ["stable", -25, 24, 180, {"stalls": 3}], ["barn", -28, -2, 90], ["row", -26.5, -20, 90, {"ln": 12.0}],
		["beacon", 6, -40, 0, {"h": 6.0}], ["watch", 36, -12, 0], ["watch", 42, 58, 0], ["watch", -59, -58, 0], ["training", 28, 4, 0, {"w": 11.0, "d": 9.0, "open": true}],
		["part", -14, 18, 0, {"id": "well"}], ["supply", -12, -36, 0],
		["part", 82, -20, 30, {"id": "longship", "opt": {"y": -13.2}}], ["part", 96, 20, 10, {"id": "longship", "opt": {"y": -13.2}}],
		["part", 60, -54, 40, {"id": "rock", "opt": {"s": 3.0, "y": -13.6}}], ["part", 70, 34, 10, {"id": "rock", "opt": {"s": 2.6, "y": -13.6}}], ["part", -20, -72, 80, {"id": "rock", "opt": {"s": 3.2, "y": -13.6}}],
	],
	"forest": {"count": 130, "keep_out": 9.0},
}
