extends RefCounted
## 長灣港（峽灣港口城）：峽灣深入內陸的盡頭，兩岸是高山。城沿著東岸拉長，水邊不築牆：長船碼頭、漁市、造船場一字排開，木屋一排排面海。
## 依據：Leo 2026-12-25 的據點文案（D 國城鎮 1）；城名、格局暫定。

const RECIPE := {
	"id": "d_town_fjord", "name": "長灣港", "kind": "城鎮", "nation": "d", "note": "峽灣岸邊，長船碼頭、造船場、漁市",
	"map": 300, "sun": -36.0, "ground": 0.66, "no_flank": [-1.0], "yard": 32.0,
	"ring": [Vector2(-33, 48), Vector2(-34, 10), Vector2(-34, -30), Vector2(-33, -58), Vector2(28, -62), Vector2(46, -30), Vector2(48, 12), Vector2(40, 48)], "gate": 8.0,
	"open": [0, 1, 2], "towers": {1: null, 2: null, 5: null}, "stairs": [5, 0.45], "ladders": 3,
	"waters": [{"poly": [Vector2(-70, 152), Vector2(-66, 72), Vector2(-40, 53), Vector2(-37, 20), Vector2(-37, -20), Vector2(-38, -60), Vector2(-50, -88), Vector2(-74, -98), Vector2(-98, -76), Vector2(-104, 0), Vector2(-100, 70), Vector2(-112, 152)], "depth": 2.4, "soft": 5.0}],
	"slopes": [{"dir": Vector2(-1, 0), "from": 100.0, "to": 142.0, "h": 46.0}, {"dir": Vector2(1, 0), "from": 38.0, "to": 118.0, "h": 40.0, "fade": Vector2(44, 80)}, {"dir": Vector2(0, -1), "from": 58.0, "to": 138.0, "h": 40.0}],
	"bailey": {"poly": [Vector2(4, -52), Vector2(27, -53), Vector2(38, -30), Vector2(36, -18), Vector2(4, -18)], "h": 4.2, "stairs": [3, 0.6, 6.4]},
	"streets": [["dirt", 7.0, [Vector2(8, 48), Vector2(8, 10), Vector2(-8, 0)]], ["dirt", 8.0, [Vector2(-28, 42), Vector2(-28, -52)]], ["dirt", 4.5, [Vector2(-28, 0), Vector2(36, 2)]], ["dirt", 4.5, [Vector2(-4, 0), Vector2(-6, -50), Vector2(-26, -50)]], ["dirt", 4.4, [Vector2(32, 38), Vector2(33, 4)]]],
	"mods": [
		["market", 8, 28, 0, {"w": 23.0, "d": 18.0, "stalls": 6}],
		["row", -6, 28, 90, {"ln": 26.0, "shops": ["mug", "sword"]}], ["row", 22, 28, -90, {"ln": 26.0, "shops": ["shield", "wheat"]}],
		["row", -21.4, 26, -90, {"ln": 30.0}], ["row", 34, 20, -90, {"ln": 26.0}],
		["harbor", -37.4, 22, -90, {"n": 4, "gap": 11.5, "ln": 14.0, "ship": "longship", "name": "長船碼頭"}],
		["fishery", -27.5, -7, -90, {"racks": 3}], ["shipyard", -38, -29, -90],
		["lord", 21, -27, 0, {"name": "領主長屋"}], ["row", 29, -2.5, 0, {"ln": 14.0}],
		["row", -13, -49, 0, {"ln": 24.0}], ["barn", -2, -34, 90], ["part", -27, 46, 0, {"id": "reeds"}],
		["part", -80, -20, 25, {"id": "longship", "opt": {"y": -0.5}}], ["part", -70, 60, 170, {"id": "longship", "opt": {"y": -0.5}}],
	],
	"forest": {"count": 260, "keep_out": 9.0},
}
