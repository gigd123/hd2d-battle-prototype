extends RefCounted
## 急瀑寨（瀑河水寨）：瀑布落進急流的岩岸。寨子靠著山岩，前面一條河擋著，一座木橋進寨；兩岸都是瞭望塔，下游彎處停著小船。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（D 國「瀑河水寨」）；城名、格局暫定。木橋前的急流用現有的護城河玩法：先填河才架得了雲梯，橋一直都在。

const RECIPE := {
	"id": "d_castle_falls", "name": "急瀑寨", "kind": "城堡", "nation": "d", "note": "瀑布急流邊的水寨，木橋、瞭望塔、小船塢",
	"map": 280, "mound": 1.0, "sun": -34.0, "yard": 30.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-32, 36), Vector2(-38, 6), Vector2(-30, -26), Vector2(-6, -38), Vector2(24, -34), Vector2(40, -10), Vector2(42, 14), Vector2(38, 36)], "gate": 4.0, "moat": {"w": 10.0, "gap": 8.4, "river": true, "chains": false},
	"towers": {1: null, 2: null, 3: null, 4: null, 5: null, 6: null}, "crags": [0, 1, 2, 3], "crag_h": Vector2(12, 18), "ladders": 3, "side_gates": [[6, 0.5, true, "船塢門"]],
	"waters": [{"poly": [Vector2(-61, 39), Vector2(-45, 39), Vector2(-42, 48), Vector2(-64, 48)], "depth": 1.7, "soft": 1.2}, {"poly": [Vector2(74, 52), Vector2(76, 34), Vector2(90, 22), Vector2(118, 20), Vector2(142, 30), Vector2(142, 52)], "depth": 1.7, "soft": 2.4}],
	"slopes": [{"dir": Vector2(-1, 0), "from": 20.0, "to": 82.0, "h": 46.0, "fade": Vector2(24, 36)}, {"dir": Vector2(0, -1), "from": 26.0, "to": 104.0, "h": 46.0}],
	"streets": [["dirt", 6.0, [Vector2(4, 36), Vector2(4, 4)]], ["dirt", 4.4, [Vector2(-26, 10), Vector2(36, 12)]], ["dirt", 4.4, [Vector2(38, 22), Vector2(56, 24), Vector2(74, 28)]]],
	"mods": [
		["keep", 3, 0, 0], ["barracks", -20, 21, 90, {"opt": {"w": 18.0}}], ["barn", 32, 0, -90], ["row", -26, 0, 90, {"ln": 16.0, "deep": 8.0}], ["part", 18, 8, 0, {"id": "well"}], ["part", -10, 12, 0, {"id": "bonfire"}], ["part", 25, 24, 60, {"id": "logs"}],
		["crag", -40, 37, 4, {"ln": 14.0, "h": 18.0}], ["crag", -68, 38, 0, {"ln": 16.0, "h": 28.0}], ["crag", -84, 39, 4, {"ln": 20.0, "h": 34.0}], ["crag", -104, 38, 0, {"ln": 24.0, "h": 38.0}], ["crag", -53, 35, 0, {"ln": 18.0, "h": 23.0}],
		["waterfall", -53, 38.5, 0, {"w": 11.0, "h": 21.0, "y": -0.5}],
		["watch", 54, 38, 0], ["watch", -26, 62, 0], ["watch", 44, 64, 0],
		["dock", 82, 27, 135, {"ln": 7.0}], ["part", 98, 33, 80, {"id": "boat", "opt": {"y": -0.35}}], ["part", 106, 28, 100, {"id": "boat", "opt": {"y": -0.35}}], ["part", 116, 38, 95, {"id": "longship", "opt": {"y": -0.5}}], ["fishery", 72, 12, 0, {"racks": 2}],
	],
	"places": [["瀑布", -28, 57, ""]],
	"forest": {"count": 230, "keep_out": 8.0},
}
