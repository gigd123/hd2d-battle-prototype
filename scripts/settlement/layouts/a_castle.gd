extends RefCounted
## A 國城堡（內院）。座標用 Leo 2026-12-24 平面圖（城堡_平面圖.jpg）的像素；欄位說明在 town_layouts.gd。
## 南門是進出口；西北的內門樓放下鐵柵、關著。北牆東段有樓梯可以上到城牆走道，俯瞰訓練場。

const LAYOUT := {
	"id": "a_castle", "name": "騎士王國城堡", "kind": "城堡", "nation": "a", "parts": "a",
	"scale": 0.118, "center": Vector2(664, 385), "map": 240, "sun": -52.0,
	"spawn": Vector2(664, 730), "face": Vector2(0, -1), "horse": Vector2(700, 745),
	"wall_h": 7.0, "mound": 3.0,
	"paint": [
		["dirt", "poly", [Vector2(325, 300), Vector2(500, 130), Vector2(850, 130), Vector2(1025, 300), Vector2(1025, 460), Vector2(840, 630), Vector2(325, 630)], 0.74],
		["dirt", "line", 8.5, [Vector2(664, 560), Vector2(664, 760), Vector2(650, 900), Vector2(560, 1200)]],
		["pave", "line", 6.6, [Vector2(664, 690), Vector2(664, 480), Vector2(560, 400), Vector2(470, 320), Vector2(425, 270)]],
		["pave", "line", 5.6, [Vector2(664, 480), Vector2(730, 440), Vector2(800, 370), Vector2(890, 290)]],
		["pave", "line", 5.0, [Vector2(520, 345), Vector2(790, 345)]],
		["dirt", "line", 5.0, [Vector2(350, 380), Vector2(560, 385)]],
		["dirt", "line", 5.0, [Vector2(740, 430), Vector2(880, 500)]],
		["pave", "poly", [Vector2(600, 365), Vector2(725, 365), Vector2(655, 445)]],
		["straw", "poly", [Vector2(560, 165), Vector2(806, 165), Vector2(806, 290), Vector2(780, 318), Vector2(585, 318), Vector2(560, 290)]],
		["dirt", "poly", [Vector2(445, 395), Vector2(530, 395), Vector2(600, 465), Vector2(600, 520), Vector2(445, 520)]],
		["straw", "poly", [Vector2(845, 410), Vector2(895, 352), Vector2(1000, 352), Vector2(1000, 450), Vector2(880, 560), Vector2(845, 540)]],
	],
	"walls": [
		[Vector2(335, 290), Vector2(320, 305), {"h": 7.0}], [Vector2(478, 138), Vector2(495, 124)],
		[Vector2(495, 124), Vector2(552, 124)], [Vector2(622, 124), Vector2(852, 124), {"rail": true, "gap_plan": [826, 848], "t": 2.8}],
		[Vector2(852, 124), Vector2(890, 160)], [Vector2(1000, 270), Vector2(1030, 298)], [Vector2(1030, 298), Vector2(1030, 342), {}],
		[Vector2(1030, 418), Vector2(1030, 460)], [Vector2(1030, 460), Vector2(985, 505)], [Vector2(915, 572), Vector2(842, 636)],
		[Vector2(842, 636), Vector2(772, 636)], [Vector2(556, 636), Vector2(343, 636), {"hoard": true}], [Vector2(316, 604), Vector2(316, 417), {"hoard": true}], [Vector2(316, 342), Vector2(316, 305)],
	],
	"parts_list": [
		["gate", 664, 640, 180, {"gap": 8.0, "r": 4.3, "h": 13.0, "wall_h": 7.0}],
		["gate", 405, 215, 45, {"gap": 7.6, "r": 4.6, "h": 13.5, "wall_h": 8.0, "closed": true}],
		["tower", 587, 116, 0, {"shape": "square", "r": 4.0, "h": 12.0}],
		["tower", 305, 380, 0, {"shape": "square", "r": 4.0, "h": 11.5}],
		["tower", 305, 642, 0, {"shape": "round", "r": 4.0, "h": 12.0, "roof_h": 8.5, "flag": true}],
		["tower", 1040, 380, 0, {"shape": "round", "r": 3.9, "h": 12.0, "roof_h": 8.5}],
		["tower", 950, 540, 45, {"shape": "square", "r": 3.9, "h": 11.5}],
		# 東北：主堡，大門朝西南
		["keep", 955, 208, -45, {"w": 20.0, "d": 13.0, "h": 15.0}],
		["wall_stairs", 797, 0, 0, {"ln": 8.6, "along_wall": 124, "w": 1.9}],
		# 兵營：西牆與南牆邊
		["house", 366, 495, 90, {"w": 20.0, "d": 8.0, "floors": 2, "ridge": "x", "dormer": 3, "chimney": 0.7, "door": 2.0, "awning": [-5.0, 6.0, "shake"]}],
		["house", 490, 584, 180, {"w": 18.5, "d": 7.0, "floors": 2, "ridge": "x", "dormer": 2, "chimney": -0.7, "door": -1.0, "awning": [5.5, 5.0, "shake"]}],
		# 馬廄：東牆與東南斜牆
		["stable", 978, 408, -90, {"w": 13.0, "d": 5.4, "stalls": 4, "roof": "slate"}],
		["stable", 900, 522, -137, {"w": 12.5, "d": 5.0, "stalls": 3}],
		# 補給棚與車場
		["stable", 772, 588, 180, {"w": 10.5, "d": 4.6, "stalls": 2, "roof": "slate"}],
		["cart", 722, 545, 70, {"load": "crate"}], ["cart", 822, 560, 20, {}], ["clutter", 790, 552, 0, {"n": 6}], ["clutter", 745, 552, 0, {"n": 5}],
		["well", 643, 396, 0, {}], ["trough", 678, 408, -58, {"w": 3.0}],
		["dummy", 660, 215, 0, {}], ["dummy", 685, 222, 20, {}], ["dummy", 640, 230, -20, {}], ["dummy", 665, 252, 10, {}],
		["target", 582, 200, 90, {}], ["target", 582, 220, 90, {}], ["target", 582, 240, 90, {}], ["target", 582, 260, 90, {}],
		["rack", 620, 304, 180, {"w": 3.0}], ["rack", 745, 304, 180, {"w": 3.0}], ["bales", 780, 270, 90, {}], ["bales", 575, 180, 0, {}],
		["rack", 412, 440, 90, {"w": 3.2}], ["table", 470, 470, 0, {}], ["table", 515, 490, 20, {}], ["clutter", 440, 535, 0, {"n": 6}], ["woodpile", 410, 545, 90, {}],
		["haystack", 868, 385, 0, {"s": 0.85}], ["bales", 925, 372, 0, {}], ["trough", 905, 440, 30, {}], ["forge", 590, 548, 180, {}],
		["flagpole", 800, 325, 0, {"h": 7.5}], ["flagpole", 870, 372, 0, {"h": 7.5}], ["clutter", 480, 300, 0, {"n": 4}], ["clutter", 350, 345, 0, {"n": 4}],
		["cart", 455, 345, -30, {}],
	],
	"fences": [
		["rail", [Vector2(558, 160), Vector2(558, 215)]], ["rail", [Vector2(558, 250), Vector2(558, 292), Vector2(585, 320), Vector2(646, 320)]],
		["rail", [Vector2(716, 320), Vector2(781, 320), Vector2(808, 292), Vector2(808, 250)]], ["rail", [Vector2(808, 215), Vector2(808, 172)]],
		["rail", [Vector2(454, 391), Vector2(525, 391), Vector2(550, 418)]], ["pale", [Vector2(577, 450), Vector2(602, 477), Vector2(602, 511)]],
		["rail", [Vector2(836, 440), Vector2(836, 408), Vector2(895, 348), Vector2(985, 348)]], ["rail", [Vector2(836, 478), Vector2(836, 545)]],
	],
	"trees": [[350, 320, 0.7], [1010, 330, 0.7]],
	"forest": {"count": 200, "keep_out": 20.0},
	"places": [
		["南門", 664, 675, "出口：之後接大地圖"], ["主堡", 890, 275, "室內之後再做"], ["兵營", 420, 495, "室內之後再做"], ["訓練場", 682, 290, ""], ["馬廄", 885, 460, ""],
		["內門樓", 440, 255, "目前關著"], ["城牆走道", 700, 126, ""], ["補給場", 770, 545, ""],
	],
	"wall_walk": [Vector2(745, 155), Vector2(752, 140), Vector2(838, 140), Vector2(838, 126), Vector2(640, 126)],
	"people": [
		["guard", [Vector2(640, 672)], Vector2(0, 1)], ["guard", [Vector2(688, 672)], Vector2(0, 1)], ["guard", [Vector2(853, 284)], Vector2(-1, 1)], ["guard", [Vector2(893, 310)], Vector2(-1, 1)],
		["swordsman", [Vector2(652, 226)], Vector2(1, -1)], ["swordsman", [Vector2(690, 240)], Vector2(0, -1)], ["archer", [Vector2(640, 262)], Vector2(-1, 0)], ["archer", [Vector2(632, 206)], Vector2(-1, 0)],
		["swordsman", [Vector2(725, 262)], Vector2(-1, 0)], ["guard", [Vector2(712, 262)], Vector2(1, 0)],
		["folk", [Vector2(700, 450), Vector2(660, 560), Vector2(662, 620)]], ["guard", [Vector2(500, 345), Vector2(790, 345), Vector2(700, 440), Vector2(560, 390)]],
		["folk", [Vector2(480, 455)], Vector2(0, 1)], ["folk", [Vector2(890, 420), Vector2(860, 470), Vector2(760, 440)]],
	],
	# 守城戰（欄位見 scripts/siege/siege_layout.gd）：正面是南牆，南門到西南角塔 38 m、到東南斜牆 21 m
	"siege": {"faces": [{
		"plan_gate": Vector2(664, 653), "plan_out": Vector2(0, 1),
		"wall_h": 7.0, "wall_ends": Vector2(-38.6, 21.5), "end_towers": [], "wall_tex": "town/ashlar",
		"bastion_z": Vector2(3.0, 7.2), "tower_h": 3.4, "stair_run": 5.6, "stair_z1": 12.8, "tower_spot": Vector2(7.9, 3.8),
		"ladder_z": [-31.0, -19.0, 16.6], "ladder_run": 3.6, "ramp_z": [-9.0, 19.4],
		"keep": false, "inner_x": 34.0, "inner_half": 14.0,
		"def_archers": ["gate", "tower-", "tower+", -25.0, 18.5, -15.0, -35.0],
		"reserve_x": 28.0, "reserve_z": [-13.0, 0.0, 13.0],
		"def_player": Vector2(10.0, -15.0), "def_horse": Vector2(26.0, -10.0),
		"att_archer_z": [-37.0, -25.0, -13.0, -6.0, 6.0, 11.0, 23.0, 30.0, -45.0, 38.0],
		"clear": [Rect2(12, -20, 34, 44)],
		"flanks": [[Vector2(21, 39), Vector2(12, 58), Vector2(12, 122)], [Vector2(9, -48), Vector2(12, -66), Vector2(12, -122)]],
	}]},
	"horses": [[985, 367, -90], [985, 425, -90], [897, 527, -137], [880, 540, -137]],
}
