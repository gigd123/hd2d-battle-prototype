extends RefCounted
## A 國城鎮（主街＋市集廣場）。座標直接用 Leo 2026-12-24 平面圖（城鎮_平面圖.jpg，1344×756）的像素：
## x 往右 = 東、y 往下 = 南，scale = 一像素幾公尺。要改格局，改這裡的數字就好。
## 欄位說明在 town_layouts.gd。

const LAYOUT := {
	"id": "a_town", "name": "瓦爾德馬克城鎮", "kind": "城鎮", "nation": "a", "parts": "a",
	"scale": 0.135, "center": Vector2(662, 378), "map": 240, "sun": -28.0,
	"spawn": Vector2(662, 700), "face": Vector2(0, -1), "horse": Vector2(700, 712),
	"wall_h": 6.0,
	"paint": [
		["dirt", "poly", [Vector2(186, 134), Vector2(1155, 134), Vector2(1155, 448), Vector2(997, 448), Vector2(997, 628), Vector2(186, 628)], 0.62],
		["dirt", "line", 13.0, [Vector2(662, 40), Vector2(662, 756), Vector2(640, 900), Vector2(600, 1180)]],
		["pave", "line", 9.0, [Vector2(662, 100), Vector2(662, 668)]],
		["pave", "line", 6.4, [Vector2(662, 290), Vector2(900, 290), Vector2(990, 312)]],
		["pave", "line", 6.0, [Vector2(915, 300), Vector2(917, 520), Vector2(890, 531), Vector2(662, 531)]],
		["pave", "line", 6.4, [Vector2(662, 388), Vector2(368, 388)]],
		["pave", "poly", [Vector2(690, 305), Vector2(905, 305), Vector2(905, 510), Vector2(690, 510)]],
		["dirt", "poly", [Vector2(840, 200), Vector2(955, 200), Vector2(955, 262), Vector2(840, 262)]],
		["straw", "poly", [Vector2(845, 185), Vector2(952, 185), Vector2(952, 228), Vector2(845, 228)]],
		["dirt", "poly", [Vector2(420, 440), Vector2(530, 440), Vector2(545, 620), Vector2(420, 620)]],
		["dirt", "poly", [Vector2(900, 540), Vector2(985, 460), Vector2(985, 620), Vector2(890, 620)]],
		["grass", "poly", [Vector2(195, 145), Vector2(370, 145), Vector2(370, 255), Vector2(195, 255)]],
		["grass", "poly", [Vector2(195, 520), Vector2(395, 520), Vector2(395, 615), Vector2(195, 615)]],
		["soil", "poly", [Vector2(215, 160), Vector2(350, 160), Vector2(350, 205), Vector2(215, 205)]],
		["soil", "poly", [Vector2(215, 548), Vector2(370, 548), Vector2(370, 600), Vector2(215, 600)]],
	],
	# 城牆：順時針（城內在前進方向的右手邊）；每段 [起點, 終點, 選項]
	"walls": [
		[Vector2(196, 128), Vector2(583, 128)], [Vector2(742, 128), Vector2(1140, 128)], [Vector2(1155, 143), Vector2(1155, 434)],
		[Vector2(1140, 448), Vector2(1012, 448)], [Vector2(997, 463), Vector2(997, 613)], [Vector2(982, 629), Vector2(742, 629)],
		[Vector2(583, 629), Vector2(196, 629)], [Vector2(180, 613), Vector2(180, 144)],
	],
	"parts_list": [
		["gate", 662, 629, 180, {"gap": 8.2, "r": 3.1, "h": 11.5, "wall_h": 6.0, "top": "hip"}],
		["gate", 662, 128, 0, {"gap": 8.2, "r": 3.1, "h": 11.5, "wall_h": 6.0, "closed": true}],
		["tower", 180, 128, 0, {"shape": "round", "r": 3.0, "h": 9.5, "flag": true}],
		["tower", 1155, 128, 0, {"shape": "round", "r": 3.0, "h": 9.5}],
		["tower", 1155, 448, 0, {"shape": "square", "r": 2.6, "h": 9.0}],
		["tower", 997, 448, 0, {"shape": "square", "r": 2.6, "h": 9.0}],
		["tower", 997, 629, 0, {"shape": "round", "r": 2.8, "h": 9.5}],
		["tower", 180, 629, 0, {"shape": "round", "r": 3.0, "h": 9.5}],
		# 東：領主大廳（平面圖 LORD'S HALL），大門朝西對著廣場
		["hall", 1072, 311, -90, {"w": 25.0, "d": 12.0, "h": 9.0, "grand": true}],
		# 西：大宅，大門朝東
		["hall", 268, 388, 90, {"w": 22.0, "d": 11.0, "h": 7.0}],
		# 主街西側
		["house", 572, 213, 90, {"w": 13.0, "d": 10.5, "floors": 2, "ridge": "x", "dormer": 2, "chimney": 0.8, "door": -1.0, "shop": "sword", "awning": [3.6, 4.6, "shake"]}],
		["house", 572, 314, 90, {"w": 11.0, "d": 10.5, "floors": 2, "ridge": "z", "chimney": -0.8, "door": 1.6, "shop": "shield", "sign_x": 3.2, "awning": [-2.6, 4.0, "cloth", 1]}],
		["house", 574, 472, 90, {"w": 12.5, "d": 11.0, "floors": 3, "ridge": "z", "chimney": 0.6, "door": 0.0, "shop": "mug", "jetty": 0.3}],
		["house", 586, 562, 90, {"w": 10.0, "d": 8.0, "floors": 2, "ridge": "x", "dormer": 1, "chimney": -0.7, "door": 2.4, "ground": "stone"}],
		["house", 455, 578, 90, {"w": 7.5, "d": 10.5, "floors": 1, "ridge": "z", "wall": "wood", "roof": "shake", "door": 0.0}],
		["house", 492, 208, -90, {"w": 9.0, "d": 7.5, "floors": 2, "ridge": "z", "chimney": 0.7, "door": 0.0}],
		["house", 470, 322, 0, {"w": 10.0, "d": 7.0, "floors": 2, "ridge": "x", "dormer": 1, "chimney": 0.7, "door": 1.8}],
		# 主街東側：平面圖的 L 形紅屋
		["house", 736, 208, -90, {"w": 12.0, "d": 7.6, "floors": 2, "ridge": "x", "dormer": 1, "chimney": 0.8, "door": 1.5, "shop": "horseshoe", "awning": [-3.0, 4.4, "shake"]}],
		["house", 790, 222, 0, {"w": 7.8, "d": 8.6, "floors": 2, "ridge": "z", "wall": "timber", "door": 0.0}],
		["stable", 898, 168, 0, {"w": 14.0, "d": 5.6, "stalls": 4}],
		# 廣場南側靠城牆
		["house", 780, 590, 180, {"w": 9.0, "d": 6.5, "floors": 2, "ridge": "z", "chimney": 0.5, "door": 0.0, "shop": "wheat"}],
		["house", 851, 592, 180, {"w": 8.4, "d": 6.0, "floors": 2, "ridge": "x", "wall": "stone", "dormer": 1, "chimney": 0.7, "door": -1.2}],
		["house", 712, 590, 180, {"w": 7.6, "d": 6.5, "floors": 2, "ridge": "z", "door": 1.0}],
		# 市集
		["well", 803, 405, 0, {}],
		["stall", 725, 398, 90, {"w": 3.8, "c": 0}], ["stall", 725, 437, 90, {"w": 3.8, "c": 1}],
		["stall", 881, 398, -90, {"w": 3.8, "c": 3}], ["stall", 881, 437, -90, {"w": 3.8, "c": 0}],
		["stall", 772, 488, 0, {"w": 5.0, "c": 0}], ["stall", 845, 488, 0, {"w": 5.0, "c": 2}],
		["stall", 742, 352, 40, {"w": 3.6, "c": 3}],
		["clutter", 700, 470, 60, {"n": 5}], ["clutter", 905, 480, 0, {"n": 4}], ["clutter", 812, 470, 0, {"n": 3}],
		["trough", 803, 345, 0, {}], ["flagpole", 860, 335, 0, {"h": 7.0}], ["flagpole", 745, 325, 0, {"h": 7.0}],
		# 鐵匠院子、旅店門口、貨場
		["forge", 520, 250, 90, {}], ["rack", 628, 262, 90, {"w": 2.4}], ["clutter", 630, 180, 90, {"n": 4}],
		["table", 640, 440, 90, {}], ["table", 640, 462, 90, {}], ["clutter", 627, 510, 90, {"n": 5}], ["clutter", 520, 520, 0, {"n": 6}],
		["cart", 624, 585, 80, {"load": "crate"}], ["bales", 962, 225, 80, {}], ["haystack", 955, 190, 0, {"s": 0.8}],
		["clutter", 965, 495, 90, {"n": 6}], ["clutter", 965, 545, 90, {"n": 6}], ["clutter", 920, 598, 0, {"n": 6}], ["cart", 935, 560, 25, {"load": "crate"}],
		["woodpile", 500, 440, 0, {}], ["trough", 868, 238, 0, {"w": 2.8}], ["signpost", 705, 520, 20, {}],
		["cart", 712, 660, 100, {}], ["clutter", 615, 665, 0, {"n": 3}],
		["flagpole", 420, 360, 0, {"h": 7.0}], ["flagpole", 420, 416, 0, {"h": 7.0}],
		["field", 282, 182, 0, {"w": 18.0, "d": 6.0, "crop": 0}], ["field", 292, 574, 0, {"w": 20.0, "d": 7.0, "crop": 2}],
	],
	"fences": [
		["yard", [Vector2(388, 138), Vector2(388, 265)]], ["yard", [Vector2(190, 266), Vector2(355, 266)]],
		["yard", [Vector2(190, 510), Vector2(362, 510)]],
		["yard", [Vector2(531, 428), Vector2(505, 428)]], ["yard", [Vector2(480, 428), Vector2(460, 428), Vector2(410, 510), Vector2(410, 620)]],
		["yard", [Vector2(832, 138), Vector2(832, 252), Vector2(850, 252)]], ["yard", [Vector2(890, 252), Vector2(934, 252), Vector2(964, 222), Vector2(964, 138)]],
		["yard", [Vector2(934, 252), Vector2(934, 282)]], ["yard", [Vector2(934, 340), Vector2(934, 445), Vector2(980, 445)]],
	],
	"trees": [[400, 240, 0.9], [430, 160, 1.0], [360, 230, 0.8], [225, 230, 0.9], [225, 530, 0.8], [385, 590, 1.0], [975, 160, 1.0], [1010, 180, 0.8], [1125, 170, 1.0], [985, 420, 0.8],
		[440, 470, 0.7], [1130, 420, 0.8]],
	"forest": {"count": 170, "keep_out": 14.0},
	"places": [
		["城門", 662, 655, "出口：之後接大地圖"], ["武器店", 625, 222, "之後開放買賣"], ["防具店", 625, 305, "之後開放買賣"], ["旅店", 630, 472, "", "inn"],
		["馬商", 702, 200, "之後開放買賣"], ["市集", 803, 440, "之後開放買賣"], ["領主大廳", 985, 311, "", "hall"], ["大宅", 365, 388, "室內之後再做"],
		["北門", 662, 170, "目前關著"],
	],
	# [外觀, 圖層, 路線（兩點以上會來回走）, 選項]
	"people": [
		["guard", [Vector2(631, 652)], Vector2(0, 1)], ["guard", [Vector2(693, 652)], Vector2(0, 1)], ["guard", [Vector2(975, 285)], Vector2(-1, 0)], ["guard", [Vector2(975, 338)], Vector2(-1, 0)],
		["folk", [Vector2(740, 398)], Vector2(-1, 0)], ["folk", [Vector2(866, 437)], Vector2(1, 0)], ["folk", [Vector2(772, 505)], Vector2(0, -1)], ["folk", [Vector2(850, 508)], Vector2(0, -1)],
		["folk", [Vector2(790, 422)], Vector2(1, -1)], ["folk", [Vector2(657, 452)], Vector2(-1, 0)],
		["folk", [Vector2(672, 600), Vector2(676, 300), Vector2(650, 170)]], ["folk", [Vector2(650, 250), Vector2(655, 390), Vector2(420, 392)]],
		["folk", [Vector2(700, 531), Vector2(912, 515), Vector2(908, 325), Vector2(700, 290)]], ["folk", [Vector2(760, 375), Vector2(850, 380), Vector2(845, 455), Vector2(770, 460)]],
	],
	# 兩段式攻城的第一段：守南牆（欄位見 scripts/siege/siege_layout.gd）。城牆後面緊貼著一排房子，登城坡道開在房子中間的空地
	"siege": {"faces": [{
		"plan_gate": Vector2(662, 644), "plan_out": Vector2(0, 1),
		"wall_h": 6.0, "wall_ends": Vector2(-61.5, 42.0), "end_towers": [], "wall_tex": "town/ashlar",
		"ladder_z": [-36.0, -20.0, 22.0], "ramp_z": [-18.4, 34.0],
		"keep": false, "inner_x": 32.0, "inner_half": 4.0,
		"def_archers": ["gate", "tower-", "tower+", -28.0, 14.0, 30.0, -44.0, -14.0],
		"gate_guard": Vector2(22.5, 2.2), "reserve_x": 27.0, "reserve_z": [-2.0, 5.0, 12.0],
		"gate_block": [Vector2(16.5, -1.5), Vector2(20.0, -1.5), Vector2(23.0, 0.0), Vector2(26.0, 5.0), Vector2(26.0, -2.0), Vector2(29.0, 2.0)],
		"def_player": Vector2(10.0, -14.0), "def_horse": Vector2(24.0, 1.0),
		"clear": [Rect2(12, -46, 26, 38), Rect2(12, -8, 10, 54)],
		"flanks": [[Vector2(12, 52), Vector2(12, 122)], [Vector2(12, -73), Vector2(12, -122)]],
	}]},
	# 第二段：街道戰（欄位見 scripts/battle/battle_town_ai.gd）。主街一路、西邊住宅一路、東邊貨場一路，都打向市集廣場；
	# 守方堵主街和兩條側路的出口，北門開著，潰散的守軍從那裡逃
	"raid": {
		"clear": Rect2(-60, -24, 66, 48),
		"lanes": [
			{"from": Vector2(655, 640), "cols": 1, "to": [Vector2(655, 500), Vector2(660, 400), Vector2(760, 375)]},
			{"from": Vector2(530, 585), "cols": 1, "to": [Vector2(500, 450), Vector2(510, 390), Vector2(655, 390)]},
			{"from": Vector2(920, 585), "cols": 1, "to": [Vector2(905, 520), Vector2(803, 455)]},
		],
		"lane_order": [0, 1, 2, 0, 0],
		"cav_lane": {"from": Vector2(655, 750), "cols": 1, "to": [Vector2(655, 560), Vector2(660, 400), Vector2(760, 375)]},
		"foot": [[Vector2(755, 380), Vector2(655, 400)], [Vector2(755, 330), Vector2(655, 370)], [Vector2(830, 440), Vector2(890, 520)],
			[Vector2(755, 455), Vector2(655, 470)], [Vector2(790, 350), Vector2(655, 390)], [Vector2(780, 300), Vector2(655, 300)], [Vector2(860, 380), Vector2(880, 500)]],
		"arc": [[Vector2(835, 370), Vector2(655, 390)], [Vector2(835, 330), Vector2(655, 380)], [Vector2(845, 410), Vector2(655, 400)], [Vector2(930, 311), Vector2(655, 390)]],
		"cav": [[Vector2(700, 285), Vector2(665, 400)], [Vector2(870, 300), Vector2(690, 290)], [Vector2(662, 240), Vector2(660, 400)], [Vector2(910, 290), Vector2(690, 290)]],
		"sortie": [Vector2(660, 400)],
		"player": [Vector2(655, 670), Vector2(700, 340)],
	},
	"horses": [[870, 175, 0], [927, 175, 0], [830, 270, 90]],
}
