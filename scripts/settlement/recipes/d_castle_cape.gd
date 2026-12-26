extends RefCounted
## 高岬王寨（海岬王寨）：海面上高高突出的岬角，三面斷崖。最高處是大集會廳與領主長屋，船員宿舍排成兩列，陸地那面是石腳木牆。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（D 國「海岬王寨」）；城名、格局暫定。三面斷崖不能登陸，只打陸地那面。

const RECIPE := {
	"id": "d_castle_cape", "name": "高岬王寨", "kind": "城堡", "nation": "d", "note": "高聳岬角上的王寨，三面斷崖",
	"map": 310, "sun": -26.0, "water_y": -19.0, "yard": 31.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-46, 46), Vector2(-52, 10), Vector2(-48, -28), Vector2(-24, -58), Vector2(4, -68), Vector2(32, -56), Vector2(52, -26), Vector2(54, 12), Vector2(48, 46)], "gate": 0.0,
	"open": [2, 3, 4, 5], "towers": {3: null, 4: null, 5: null, 0: {"h": 12.0}, 8: {"h": 12.0}}, "stairs": [0, 0.5], "ladders": 4,
	"bailey": {"poly": [Vector2(-26, -50), Vector2(4, -61), Vector2(33, -49), Vector2(40, -26), Vector2(-34, -26)], "h": 4.0, "stairs": [3, 0.5, 8.0]},
	"waters": [{"poly": [Vector2(-160, 74), Vector2(-96, 70), Vector2(-64, 48), Vector2(-58, 10), Vector2(-54, -32), Vector2(-28, -65), Vector2(4, -76), Vector2(36, -63), Vector2(58, -30), Vector2(60, 12), Vector2(66, 50), Vector2(98, 72), Vector2(160, 76), Vector2(160, -160), Vector2(-160, -160)], "depth": 22.0, "soft": 1.6}],
	"scarps": [[[Vector2(-152, 72), Vector2(-95, 68), Vector2(-62.4, 47), Vector2(-56.4, 10), Vector2(-52.4, -31.4), Vector2(-27, -63.4), Vector2(4, -74.2), Vector2(35, -61.6), Vector2(56.4, -29.4), Vector2(58.4, 12), Vector2(64.4, 51), Vector2(97, 74), Vector2(152, 78)], 20.0, 0.0, 3.4]],
	"streets": [["dirt", 7.0, [Vector2(0, 46), Vector2(2, -26)]], ["dirt", 5.0, [Vector2(-44, 8), Vector2(46, 8)]], ["dirt", 4.4, [Vector2(-22, 8), Vector2(-22, -18), Vector2(26, -18), Vector2(26, 8)]]],
	"mods": [
		["keep", 3, -39, 0, {"name": "王座長屋"}], ["lord", -24, -5, 45, {"name": "大集會廳", "opt": {"w": 20.0, "d": 9.0}}],
		["barracks", -26, 28, 90, {"name": "船員宿舍", "opt": {"w": 20.0}}], ["barracks", 27, 28, -90, {"name": "船員宿舍", "opt": {"w": 20.0}}], ["barracks", 32, -7, -90, {"name": "船員宿舍", "opt": {"w": 18.0}}],
		["barn", -36, 28, 90], ["part", -11, 14, 0, {"id": "bonfire"}], ["part", 14, 12, 0, {"id": "well"}], ["beacon", 24, -46, 0, {"h": 6.0, "name": "岬頭烽火台"}], ["watch", 76, 64, 0],
		["part", -92, -20, 20, {"id": "longship", "opt": {"y": -19.2}}], ["part", 96, 0, 160, {"id": "longship", "opt": {"y": -19.2}}], ["part", 60, -100, 60, {"id": "longship", "opt": {"y": -19.2}}], ["part", -50, -88, 40, {"id": "rock", "opt": {"s": 4.0, "y": -19.8}}], ["part", 82, -48, 10, {"id": "rock", "opt": {"s": 3.6, "y": -19.8}}],
	],
	"forest": {"count": 100, "keep_out": 10.0},
}
