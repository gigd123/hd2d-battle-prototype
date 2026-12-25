extends RefCounted
## 江心寨（江心水寨）：大江中央的岩島，三面深水，水軍碼頭、大倉庫；正面靠石橋上岸，枯水期橋下露出淺灘。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（B 國「江心水寨」）；城名、格局暫定。攻城戰改成從枯水期的淺灘涉水進攻，石橋算守軍已經拆掉。

const RECIPE := {
	"id": "b_castle_isle", "name": "江心寨", "kind": "城堡", "nation": "b", "note": "江中岩島，石橋與淺灘，水軍碼頭",
	"map": 310, "sun": -32.0, "yard": 30.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-40, 36), Vector2(-48, 6), Vector2(-42, -28), Vector2(-14, -40), Vector2(20, -40), Vector2(46, -26), Vector2(50, 6), Vector2(42, 36)], "gate": 0.0,
	"towers": {2: {"top": "pav"}, 5: {"top": "pav"}}, "side_gates": [[3, 0.5, true, "水門"]], "stairs": [0, 0.5], "ladders": 4,
	"waters": [{"poly": [Vector2(-160, 58), Vector2(-66, 54), Vector2(-60, 44), Vector2(-57, 6), Vector2(-50, -34), Vector2(-17, -52), Vector2(23, -52), Vector2(55, -32), Vector2(59, 6), Vector2(62, 44), Vector2(68, 54), Vector2(160, 58), Vector2(160, -112), Vector2(60, -104), Vector2(-40, -110), Vector2(-160, -100)], "depth": 2.6, "soft": 5.0}, {"poly": [Vector2(-160, 53), Vector2(160, 53), Vector2(160, 98), Vector2(60, 92), Vector2(-40, 96), Vector2(-160, 90)], "depth": 0.5, "soft": 3.0}],
	"scarps": [[[Vector2(-59, 40), Vector2(-56.4, 6), Vector2(-49.6, -33.4), Vector2(-17, -51)], 3.4, 0.0, 1.6], [[Vector2(24, -51), Vector2(54, -31.4), Vector2(58, 6), Vector2(61, 40)], 3.4, 0.0, 1.6]],
	"streets": [["main", 6.4, [Vector2(0, 36), Vector2(0, 4)]], ["main", 5.0, [Vector2(-36, 8), Vector2(38, 8)]], ["pave", 5.0, [Vector2(2, -22), Vector2(3, -50)]], ["dirt", 4.4, [Vector2(24, 6), Vector2(23, -20), Vector2(3, -26)]]],
	"mods": [
		["keep", 1, 2, 0], ["barracks", -20.5, 19, 90, {"name": "水軍營", "opt": {"w": 22.0}}], ["barracks", 21, 21, -90, {"name": "水軍營", "opt": {"w": 20.0}}],
		["barn", -28, -9, 0, {"name": "物資大倉"}], ["barn", -26, -20, 0, {"name": "物資大倉"}], ["barn", 34, -4, 0, {"name": "糧倉"}], ["armoury", 31, -17, 0], ["part", 14, 0, 0, {"id": "well"}],
		["harbor", 3, -52, 180, {"n": 3, "gap": 14.0, "ln": 15.0, "ship": "cog", "crane": true, "name": "水軍碼頭"}],
		["part", 0, 74, 90, {"id": "bridge", "opt": {"ln": 46.0, "w": 6.4, "y": 0.0, "arch": true, "front": true}}],
		["part", -90, -20, 80, {"id": "cog", "opt": {"y": -0.5}}], ["part", 92, 10, 100, {"id": "cog", "opt": {"y": -0.5}}], ["part", 52, -80, 60, {"id": "cog", "opt": {"y": -0.5}}], ["part", -74, 95, 75, {"id": "boat", "opt": {"y": -0.35}}], ["farmstead", -80, 112, 180],
	],
	"places": [["淺灘", 24, 74, "枯水期走得過去"]],
	"forest": {"count": 120, "keep_out": 8.0},
}
