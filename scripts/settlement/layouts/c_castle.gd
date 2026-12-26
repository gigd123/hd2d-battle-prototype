extends RefCounted
## C 國城堡：方形內院、四角矮胖圓塔、主堡靠北牆。照 Leo 2026-12-24 平面圖（C國_實景/城堡_平面圖.jpg）換算成公尺：x 東、y 南，原點 = 內院中央。

const LAYOUT := {
	"id": "c_castle", "name": "北方雪國城堡", "kind": "城堡", "nation": "c", "parts": "c", "snow": true,
	"scale": 1.0, "center": Vector2(0, 0), "map": 240, "sun": -40.0,
	"spawn": Vector2(0, 36), "face": Vector2(0, -1), "horse": Vector2(4, 38),
	"wall_h": 6.8, "mound": 6.0,
	"paint": [
		["dirt", "line", 6.0, [Vector2(0, 24), Vector2(0, 46), Vector2(-8, 70), Vector2(-16, 120)]],
		["dirt", "line", 6.0, [Vector2(0, 28), Vector2(0, 8), Vector2(0, -9)]],
		["dirt", "line", 4.5, [Vector2(-20, 14), Vector2(-9, 6), Vector2(0, 0), Vector2(10, -6), Vector2(17, -15)]],
		["dirt", "line", 4.0, [Vector2(-22, -14), Vector2(-10, -4), Vector2(0, 0), Vector2(12, 4), Vector2(22, 3)]],
		["dirt", "poly", [Vector2(11, 7), Vector2(24, 7), Vector2(24, 19), Vector2(11, 19)], 0.72],
		["straw", "poly", [Vector2(-27, -3), Vector2(-20, -3), Vector2(-20, 15), Vector2(-27, 15)]],
	],
	"walls": [
		[Vector2(-32, -26), Vector2(32, -26), {"rail": true, "inner": 0.0, "rail_gap": Vector2(-17.0, -13.6)}], [Vector2(32, -26), Vector2(32, 26)],
		[Vector2(32, 26), Vector2(8.6, 26)], [Vector2(-8.6, 26), Vector2(-32, 26)], [Vector2(-32, 26), Vector2(-32, -26)],
	],
	"parts_list": [
		["gate", 0, 26, 180, {"shape": "square", "h": 8.2, "wall_h": 6.8, "gap": 7.0, "r": 3.0}],
		["tower", -32, -26, 0, {"r": 4.4, "h": 9.2}], ["tower", 32, -26, 0, {"r": 4.4, "h": 9.2}], ["tower", 32, 26, 0, {"r": 4.4, "h": 9.2}], ["tower", -32, 26, 0, {"r": 4.4, "h": 9.2}],
		["wall_stairs", -20, -23.65, 0, {"ln": 8.6, "w": 1.9}],
		["keep", 0, -17.5, 0, {"w": 17.0, "d": 13.0}],
		["house", 18.5, -20, 0, {"w": 11.0, "d": 6.0, "floors": 1, "wall": "wood", "door": 0.0, "chimney": 0.7}],
		["house", 25.6, -9, -90, {"w": 9.0, "d": 6.5, "floors": 1, "wall": "wood", "ridge": "z", "door": 0.0, "chimney": -0.6}], ["woodshed", 28.6, -1.6, -90, {}],
		["stable", -25.4, 6, 90, {"w": 17.0, "d": 5.0, "stalls": 5}],
		["well", 9.5, -5, 0, {}], ["logs", -11, 18.5, 90, {"n": 3}], ["logs", -26, -15, 0, {"n": 3}], ["logs", -21.5, -17.5, 90, {"n": 2}], ["clutter", 12, -15.4, 0, {"n": 4}], ["clutter", 21, -3.4, 60, {"n": 4}],
		["dummy", 15, 9, 0, {}], ["dummy", 18, 8.4, 0, {}], ["target", 21, 9.5, -25, {}], ["target", 23.4, 12, -60, {}], ["rack", 11.5, 11.5, 90, {"w": 2.8}], ["rack", 13.5, 18.4, 20, {"w": 2.6}], ["rack", 19.5, 18.4, -15, {"w": 2.6}],
		["trough", -19.6, 3, 90, {"w": 3.0}], ["trough", -19.6, 10, 90, {"w": 3.0}], ["cart", -13, 10, 40, {"load": "crate"}], ["cart", 5.5, 41, 20, {"load": "crate"}], ["haystack", -24, 18, 0, {"s": 0.8}],
		["brazier", -5.2, 20.4, 0, {}], ["brazier", 5.2, 20.4, 0, {}], ["flagpole", -9.6, -5.5, 0, {}], ["rock", -14, 48, 20, {}], ["rock", 18, 44, -30, {"s": 1.3}],
	],
	"fences": [["rail", [Vector2(25.5, 8), Vector2(25.5, 18.5), Vector2(23.4, 20)]], ["rail", [Vector2(9.8, 7), Vector2(9.8, 9)]], ["rail", [Vector2(9.8, 14.5), Vector2(9.8, 19.8), Vector2(11, 20)]]],
	"trees": [],
	"forest": {"count": 190, "keep_out": 14.0},
	"places": [
		["南城門", 0, 33, "出口：之後接大地圖"], ["主堡", 0, -4.5, "", "keep"], ["兵營", 18.5, -15, "室內之後再做"], ["馬廄", -18, 6, ""], ["訓練場", 16.5, 13, ""], ["水井", 9.5, -1.6, ""], ["城牆走道", -20, -26, ""],
	],
	"wall_walk": [Vector2(-25.6, -20.8), Vector2(-25.2, -23.65), Vector2(-15.2, -23.65), Vector2(-15.2, -25.8), Vector2(-20, -25.8)],
	"people": [
		["guard", [Vector2(-3.4, 32.5)], Vector2(0, 1)], ["guard", [Vector2(3.4, 32.5)], Vector2(0, 1)], ["guard", [Vector2(-3, -5.6)], Vector2(0, 1)], ["guard", [Vector2(3, -5.6)], Vector2(0, 1)],
		["swordsman", [Vector2(15, 10.6)], Vector2(0, -1)], ["swordsman", [Vector2(18, 10)], Vector2(0, -1)], ["archer", [Vector2(17.5, 15)], Vector2(0.6, -1)], ["archer", [Vector2(20, 15.6)], Vector2(0.6, -0.6)],
		["folk", [Vector2(9.5, -2.2)], Vector2(0, -1)], ["folk", [Vector2(-15.5, 7), Vector2(-3, 5), Vector2(4, -2)]], ["guard", [Vector2(2, 18), Vector2(2, 0)]], ["folk", [Vector2(-18.2, 11)], Vector2(-1, 0)],
	],
	# 守城戰（欄位見 scripts/siege/siege_layout.gd）：正面是南牆，左右各 28 m，兩端是矮胖圓塔；退守時站在主堡前的內院
	"siege": {"faces": [{
		"plan_gate": Vector2(0, 28), "plan_out": Vector2(0, 1), "wall_style": "c",
		"wall_h": 6.8, "wall_ends": Vector2(-28.0, 28.0), "end_towers": [], "ladder_run": 3.5, "tower_h": 2.8,
		"ladder_z": [-23.0, -13.0, 20.0], "ramp_z": [-17.5, 13.5],
		"keep": false, "inner_x": 33.0, "inner_half": 12.0,
		"def_archers": ["gate", "tower-", "tower+", -18.0, 15.5, -26.0, 24.5, -11.6],
		"reserve_x": 24.0, "reserve_z": [-9.0, 0.0, 9.0],
		"yard": [Vector2(30, -5), Vector2(30, 5), Vector2(33, -11), Vector2(33, 11), Vector2(37, -4), Vector2(37, 4)],
		"def_player": Vector2(10.0, -14.0), "def_horse": Vector2(26.0, -5.0),
		"att_archer_z": [-36.0, -25.0, -13.0, -6.0, 6.0, 13.0, 25.0, 36.0, -44.0, 44.0],
		"clear": [Rect2(11, -20, 28, 46), Rect2(-20, -25, 30, 50)],
		"flanks": [[Vector2(20, 40), Vector2(12, 58), Vector2(12, 122)], [Vector2(20, -40), Vector2(12, -58), Vector2(12, -122)]],
	}]},
	"horses": [[-25.4, -0.6, 90], [-25.4, 6, 90], [-25.4, 9.6, 90]],
}
