extends RefCounted
## C 國村莊：彎曲的雪路、六戶石木農家、結冰的小池塘、馴鹿圍欄。座標用 Leo 2026-12-24 平面圖（C國_實景/村莊_平面圖.jpg，1344×756）的像素。
## 圖是斜看的，直接用會太扁，所以南北照抄、東西也不縮；比例 0.115 公尺／像素。

const LAYOUT := {
	"id": "c_village", "name": "北方雪國村莊", "kind": "村莊", "nation": "c", "parts": "c", "snow": true,
	"scale": 0.115, "center": Vector2(660, 400), "map": 240, "sun": 20.0, "bumps": 0.8,
	"spawn": Vector2(165, 690), "face": Vector2(1, -0.7), "horse": Vector2(130, 672),
	"paint": [
		["dirt", "line", 4.6, [Vector2(-300, 950), Vector2(120, 710), Vector2(260, 640), Vector2(400, 565), Vector2(500, 500), Vector2(590, 445), Vector2(640, 395), Vector2(600, 345), Vector2(500, 290), Vector2(440, 225), Vector2(370, 150), Vector2(240, 95), Vector2(60, 50), Vector2(-300, -60)]],
		["dirt", "line", 4.2, [Vector2(640, 395), Vector2(760, 445), Vector2(860, 452), Vector2(960, 425)]], ["dirt", "line", 3.2, [Vector2(860, 452), Vector2(900, 500), Vector2(940, 540)]],
		["dirt", "line", 2.4, [Vector2(530, 300), Vector2(560, 285)]], ["dirt", "line", 2.4, [Vector2(690, 372), Vector2(660, 395)]], ["dirt", "line", 2.4, [Vector2(530, 445), Vector2(540, 470)]], ["dirt", "line", 2.4, [Vector2(400, 505), Vector2(410, 555)]], ["dirt", "line", 2.4, [Vector2(600, 560), Vector2(560, 470)]],
		["straw", "poly", [Vector2(960, 470), Vector2(1130, 470), Vector2(1130, 560), Vector2(990, 570)]], ["pave", "poly", [Vector2(879, 655), Vector2(867, 681), Vector2(834, 701), Vector2(790, 708), Vector2(745, 701), Vector2(712, 681), Vector2(700, 655), Vector2(712, 628), Vector2(745, 608), Vector2(790, 601), Vector2(834, 608), Vector2(867, 628)]], ["dirt", "poly", [Vector2(910, 520), Vector2(1010, 520), Vector2(1010, 620), Vector2(910, 610)], 0.62],
	],
	"walls": [],
	"parts_list": [
		["house", 575, 215, 0, {"w": 9.5, "d": 7.0, "floors": 1, "wall": "wood", "ridge": "z", "chimney": 0.4, "door": 0.0}], ["house", 735, 300, -30, {"w": 9.5, "d": 7.0, "floors": 1, "wall": "wood", "chimney": 0.8, "door": 0.0, "awning": [0.0, 3.0, "shake"]}],
		["house", 460, 380, 60, {"w": 8.0, "d": 10.0, "floors": 1, "wall": "wood", "ridge": "z", "chimney": 0.2, "door": 0.0}], ["woodshed", 372, 352, 0, {}],
		["house", 330, 470, 40, {"w": 8.0, "d": 9.5, "floors": 1, "wall": "wood", "ridge": "z", "chimney": 0.4, "door": 0.0}], ["woodshed", 238, 460, 10, {}],
		["house", 640, 540, 180, {"w": 9.5, "d": 7.5, "floors": 1, "wall": "wood", "chimney": 0.5, "door": 0.0}], ["woodshed", 730, 545, 180, {}],
		["house", 890, 210, -10, {"w": 9.5, "d": 7.0, "floors": 1, "wall": "wood", "chimney": -0.6, "door": 0.0}], ["house", 1090, 250, -40, {"w": 8.5, "d": 7.0, "floors": 1, "wall": "wood", "ridge": "z", "chimney": 0.5, "door": 0.0}],
		["barn", 975, 340, 0, {"w": 10.0, "d": 7.5, "roof": "shake"}], ["well", 815, 385, 0, {}],
		["stable", 1080, 470, 0, {"w": 7.5, "d": 4.2, "stalls": 1}], ["pond", 790, 655, 0, {"rx": 10.0, "rz": 6.0}],
		["woodpile", 610, 275, 0, {}], ["woodpile", 520, 340, 60, {}], ["woodpile", 300, 520, 30, {}], ["logs", 900, 385, 90, {}], ["cart", 880, 420, 10, {"load": "crate"}], ["clutter", 780, 350, 0, {"n": 3}], ["clutter", 415, 500, 30, {"n": 3}], ["clutter", 560, 500, 0, {"n": 2}],
		["bales", 1125, 500, 20, {}], ["haystack", 1010, 500, 0, {"s": 0.7}], ["trough", 1090, 580, 0, {"w": 2.6}], ["signpost", 700, 470, 20, {}], ["brazier", 768, 402, 0, {}],
		["rock", 235, 260, 20, {"s": 1.4}], ["rock", 200, 300, -10, {}], ["rock", 1150, 365, 30, {"s": 1.5}], ["rock", 200, 570, 0, {}], ["rock", 945, 212, 0, {}],
	],
	"fences": [
		["rail", [Vector2(490, 260), Vector2(490, 190), Vector2(520, 165)]], ["rail", [Vector2(640, 165), Vector2(665, 200), Vector2(660, 260)]], ["rail", [Vector2(670, 340), Vector2(655, 310), Vector2(690, 255)]], ["rail", [Vector2(790, 255), Vector2(820, 300), Vector2(790, 330)]],
		["rail", [Vector2(400, 425), Vector2(330, 390), Vector2(330, 340), Vector2(400, 310)]], ["pale", [Vector2(200, 490), Vector2(200, 440), Vector2(260, 420)]], ["rail", [Vector2(270, 545), Vector2(200, 490)]], ["pale", [Vector2(350, 550), Vector2(290, 560)]],
		["rail", [Vector2(560, 575), Vector2(560, 625), Vector2(680, 625)]],
		["rail", [Vector2(930, 520), Vector2(880, 520), Vector2(880, 640), Vector2(1190, 640), Vector2(1190, 450), Vector2(1130, 450)]], ["rail", [Vector2(975, 520), Vector2(975, 450), Vector2(1030, 450)]],
	],
	"trees": [[440, 130, 1.1], [150, 160, 1.2], [90, 240, 1.1], [60, 420, 1.2], [110, 500, 1.1], [150, 620, 0.9], [420, 660, 1.1], [500, 690, 0.9], [1240, 420, 1.2], [1250, 600, 1.1], [980, 150, 1.1], [1190, 160, 1.2], [780, 130, 1.1], [700, 110, 1.0], [320, 210, 1.0], [1020, 690, 0.9], [560, 720, 0.7]],
	"forest": {"count": 330, "keep_out": 6.0},
	"places": [
		["村口", 165, 690, "出口：之後接大地圖"], ["農家", 560, 290, ""], ["水井", 815, 418, ""], ["穀倉", 960, 400, ""], ["馴鹿圍欄", 945, 545, ""], ["結冰的池塘", 690, 640, ""], ["柴棚", 372, 392, ""],
	],
	"people": [
		["folk", [Vector2(560, 292)], Vector2(0, 1)], ["folk", [Vector2(790, 412)], Vector2(1, -0.6)], ["folk", [Vector2(925, 415)], Vector2(-1, 0)], ["folk", [Vector2(1045, 540)], Vector2(-1, 0.4)], ["folk", [Vector2(372, 385)], Vector2(0, -1)],
		["folk", [Vector2(270, 632), Vector2(400, 563), Vector2(590, 445), Vector2(640, 397)]], ["folk", [Vector2(455, 245), Vector2(505, 292), Vector2(595, 343)]],
	],
	"horses": [[1000, 590, 60, "reindeer"], [1070, 610, -110, "reindeer"], [1130, 560, 200, "reindeer"], [1080, 474, 0, "reindeer"]],
	# 村莊戰（欄位說明在 scripts/battle/battle_town_ai.gd）
	"raid": {
		"clear": Rect2(-120, -50, 56, 126),
		"lanes": [{"from": Vector2(-130, 820), "to": [Vector2(120, 710), Vector2(260, 640), Vector2(400, 565), Vector2(500, 500), Vector2(590, 445), Vector2(680, 405)]}, {"from": Vector2(-130, 110), "to": [Vector2(60, 50), Vector2(240, 95), Vector2(370, 150), Vector2(440, 225), Vector2(500, 290), Vector2(600, 345)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-190, 960), "to": [Vector2(60, 860), Vector2(300, 740), Vector2(520, 660), Vector2(515, 570), Vector2(540, 490)]},
		"foot": [[Vector2(478, 490), Vector2(300, 610)], [Vector2(500, 530), Vector2(300, 610)], [Vector2(540, 478), Vector2(400, 565)], [Vector2(480, 300), Vector2(370, 150)], [Vector2(545, 315), Vector2(440, 225)], [Vector2(610, 430), Vector2(500, 500)], [Vector2(640, 360), Vector2(500, 290)]],
		"arc": [[Vector2(600, 470), Vector2(400, 565)], [Vector2(645, 435), Vector2(500, 500)], [Vector2(625, 335), Vector2(500, 290)]], "cav": [[Vector2(740, 510), Vector2(540, 490)], [Vector2(780, 495), Vector2(540, 490)]], "sortie": [Vector2(700, 640), Vector2(600, 690), Vector2(420, 700)], "player": [Vector2(-240, 830), Vector2(700, 420)],
	},
}
