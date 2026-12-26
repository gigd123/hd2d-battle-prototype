extends RefCounted
## B 國村莊：小溪斜斜穿過，土路過木橋，水車、水田、灰磚木造農舍。座標用 Leo 2026-12-24 平面圖（B國_實景/村莊_平面圖.jpg，1344×756）的像素。
## 農舍不用概念圖的白牆：下半舊灰磚、上半木板或土牆，屋頂灰瓦、木板、茅草混著用（Leo 同日指定）。

const LAYOUT := {
	"id": "b_village", "name": "東方王朝村莊", "kind": "村莊", "nation": "b", "parts": "b",
	"scale": 0.125, "center": Vector2(660, 410), "map": 260, "sun": 25.0, "bumps": 0.7,
	"spawn": Vector2(95, 640), "face": Vector2(1, -0.4), "horse": Vector2(80, 615),
	"stream": {"w": 5.0, "pts": [Vector2(1720, -700), Vector2(1300, -200), Vector2(1090, 30), Vector2(940, 120), Vector2(880, 180), Vector2(740, 240), Vector2(570, 300), Vector2(505, 380), Vector2(518, 480), Vector2(500, 560), Vector2(420, 625), Vector2(300, 695), Vector2(160, 790), Vector2(-100, 1050), Vector2(-500, 1500)]},
	"paint": [
		["dirt", "line", 5.2, [Vector2(-420, 800), Vector2(60, 655), Vector2(230, 590), Vector2(330, 540), Vector2(400, 487), Vector2(518, 484), Vector2(650, 470), Vector2(760, 440), Vector2(900, 402), Vector2(990, 330), Vector2(1025, 240), Vector2(980, 165), Vector2(905, 152), Vector2(800, 152), Vector2(640, 205), Vector2(480, 290), Vector2(425, 380), Vector2(405, 487)]],
		["dirt", "line", 4.4, [Vector2(440, 345), Vector2(330, 372), Vector2(200, 335), Vector2(0, 315), Vector2(-420, 300)]],
		["dirt", "line", 4.4, [Vector2(980, 165), Vector2(1080, 90), Vector2(1240, 40), Vector2(1700, -100)]],
		["dirt", "line", 2.6, [Vector2(655, 415), Vector2(655, 470)]], ["dirt", "line", 2.6, [Vector2(830, 335), Vector2(905, 380)]], ["dirt", "line", 2.6, [Vector2(335, 300), Vector2(340, 370)]],
		["dirt", "line", 2.6, [Vector2(210, 500), Vector2(230, 580)]], ["dirt", "line", 2.6, [Vector2(790, 450), Vector2(815, 540)]], ["dirt", "line", 3.0, [Vector2(960, 370), Vector2(1040, 385)]],
		["dirt", "poly", [Vector2(275, 255), Vector2(430, 255), Vector2(430, 335), Vector2(275, 335)], 0.8], ["dirt", "poly", [Vector2(140, 455), Vector2(320, 455), Vector2(320, 520), Vector2(140, 520)], 0.8],
		["dirt", "poly", [Vector2(595, 370), Vector2(760, 370), Vector2(760, 430), Vector2(595, 430)], 0.8], ["dirt", "poly", [Vector2(770, 285), Vector2(900, 285), Vector2(900, 345), Vector2(770, 345)], 0.8],
		["dirt", "poly", [Vector2(770, 525), Vector2(975, 525), Vector2(975, 600), Vector2(770, 600)], 0.8],
		["straw", "poly", [Vector2(985, 325), Vector2(1110, 325), Vector2(1110, 392), Vector2(985, 392)]], ["dirt", "poly", [Vector2(1030, 412), Vector2(1190, 412), Vector2(1190, 490), Vector2(1030, 490)], 0.9],
		["dirt", "poly", [Vector2(555, 582), Vector2(655, 582), Vector2(655, 515), Vector2(555, 515)]], ["dirt", "poly", [Vector2(520, 600), Vector2(745, 600), Vector2(745, 760), Vector2(520, 760)]],
		["soil", "poly", [Vector2(500, 160), Vector2(610, 160), Vector2(610, 215), Vector2(500, 215)]], ["soil", "poly", [Vector2(60, 370), Vector2(170, 370), Vector2(170, 435), Vector2(60, 435)]],
		["soil", "poly", [Vector2(1070, 170), Vector2(1240, 170), Vector2(1240, 265), Vector2(1070, 265)]], ["soil", "poly", [Vector2(790, 612), Vector2(950, 612), Vector2(950, 665), Vector2(790, 665)]],
	],
	"walls": [],
	"parts_list": [
		["bridge", 518, 484, 2, {"ln": 9.6, "w": 4.2, "y": 0.02}], ["bridge", 905, 152, 0, {"ln": 11.0, "w": 4.0, "y": 0.02}],
		["mill", 434, 560, 129, {"y": 0.0}],
		# 農舍（正面大多朝南）
		["farm", 345, 232, 0, {"w": 13.0, "d": 6.0, "shed": "thatch"}], ["farm", 272, 285, 90, {"w": 7.0, "d": 4.4, "upper": "mud", "roof": "shake"}],
		["farm", 205, 425, 0, {"w": 10.5, "d": 5.8, "upper": "mud"}], ["farm", 300, 440, 0, {"w": 7.5, "d": 5.0, "roof": "shake"}],
		["farm", 660, 345, 0, {"w": 12.0, "d": 6.0}], ["farm", 760, 390, -90, {"w": 7.5, "d": 4.8, "upper": "mud", "roof": "thatch"}],
		["farm", 835, 258, 0, {"w": 11.0, "d": 5.6, "upper": "mud", "shed": "shake"}],
		["farm", 835, 498, 0, {"w": 12.0, "d": 6.0}], ["farm", 965, 565, -90, {"w": 8.0, "d": 5.0, "roof": "thatch"}], ["farm", 762, 575, 90, {"w": 5.5, "d": 4.2, "roof": "shake"}],
		["barn", 1048, 325, 0, {"w": 11.0, "d": 7.0}],
		["stable", 1165, 428, 0, {"w": 6.0, "d": 3.6, "stalls": 2, "roof": "thatch"}],
		["well", 885, 446, 0, {}],
		# 水田與旱田
		["paddy", 605, 549, 0, {"w": 11.0, "d": 7.0}], ["paddy", 575, 640, 0, {"w": 11.0, "d": 7.6}], ["paddy", 690, 640, 0, {"w": 11.0, "d": 7.6}], ["paddy", 575, 720, 0, {"w": 11.0, "d": 8.0}], ["paddy", 690, 720, 0, {"w": 11.0, "d": 8.0}],
		["field", 555, 187, 0, {"w": 13.0, "d": 6.4, "crop": 0}], ["field", 110, 402, 0, {"w": 13.0, "d": 7.4, "crop": 2}], ["field", 1155, 217, 0, {"w": 20.0, "d": 11.0, "crop": 1}], ["field", 870, 638, 0, {"w": 19.0, "d": 6.0, "crop": 0}],
		# 道具與牲畜
		["cart", 1000, 385, 20, {"load": "hay"}], ["haystack", 1105, 350, 0, {}], ["bales", 985, 345, 60, {}], ["woodpile", 620, 384, 0, {}], ["clutter", 700, 392, 0, {"n": 4}], ["clutter", 390, 300, 0, {"n": 4}],
		["drying", 800, 540, 10, {}], ["clutter", 900, 535, 0, {"n": 4}], ["drying", 250, 490, 0, {}], ["clutter", 330, 482, 0, {"n": 3}], ["signpost", 372, 452, 20, {}], ["clutter", 505, 610, 0, {"n": 3}], ["cart", 160, 640, -20, {}], ["trough", 1100, 470, 0, {"w": 2.4}],
		["animal", 1065, 440, 30, {"kind": "sheep"}], ["animal", 1090, 455, 110, {"kind": "sheep"}], ["animal", 1130, 440, -60, {"kind": "goat"}], ["animal", 1060, 475, 80, {"kind": "goat"}], ["animal", 1150, 470, 10, {"kind": "pig"}],
		["animal", 690, 415, 40, {"kind": "chicken"}], ["animal", 640, 405, 160, {"kind": "chicken"}], ["animal", 860, 550, -70, {"kind": "chicken"}], ["animal", 370, 320, 0, {"kind": "chicken"}],
	],
	"fences": [
		["stone", [Vector2(260, 335), Vector2(310, 335)]], ["wattle", [Vector2(365, 335), Vector2(420, 325), Vector2(432, 250)]],
		["wattle", [Vector2(130, 520), Vector2(185, 522)]], ["wattle", [Vector2(240, 520), Vector2(330, 510)]], ["stone", [Vector2(130, 520), Vector2(130, 440)]],
		["stone", [Vector2(585, 375), Vector2(585, 432), Vector2(630, 434)]], ["wattle", [Vector2(682, 434), Vector2(762, 418)]],
		["stone", [Vector2(765, 230), Vector2(765, 345), Vector2(800, 347)]], ["wattle", [Vector2(860, 330), Vector2(905, 320), Vector2(912, 250)]],
		["wattle", [Vector2(745, 610), Vector2(780, 612)]], ["stone", [Vector2(985, 605), Vector2(985, 520)]], ["wattle", [Vector2(980, 676), Vector2(775, 676), Vector2(775, 612)]],
		["rail", [Vector2(1030, 420), Vector2(1030, 492), Vector2(1195, 492), Vector2(1195, 410), Vector2(1080, 410)]],
	],
	"trees": [[440, 235, 1.0], [250, 210, 1.0], [150, 555, 1.0], [40, 470, 1.1], [705, 300, 1.0], [905, 225, 0.9], [1220, 340, 1.1], [1010, 480, 0.9], [60, 250, 1.0], [130, 180, 1.1], [600, 110, 1.0], [760, 90, 1.0], [400, 140, 1.0], [1040, 640, 1.0], [1130, 580, 1.1], [330, 610, 0.8], [250, 640, 0.9]],
	"forest": {"count": 230, "keep_out": 9.0},
	"places": [
		["村口", 95, 640, "出口：之後接大地圖"], ["木橋", 470, 482, ""], ["水車", 465, 520, ""], ["水井", 885, 462, ""], ["穀倉", 1048, 372, ""], ["牲畜圍欄", 1050, 405, ""], ["農家", 655, 410, ""], ["水田", 660, 500, ""],
	],
	"people": [
		["folk", [Vector2(648, 410)], Vector2(0, 1)], ["folk", [Vector2(905, 455)], Vector2(-1, 0)], ["folk", [Vector2(830, 545)], Vector2(0, 1)], ["folk", [Vector2(340, 300)], Vector2(0, 1)], ["folk", [Vector2(1010, 402)], Vector2(1, 0)],
		["folk", [Vector2(600, 474), Vector2(760, 440), Vector2(895, 402), Vector2(985, 330)]], ["folk", [Vector2(120, 632), Vector2(330, 540), Vector2(395, 490)]], ["folk", [Vector2(425, 400), Vector2(480, 292), Vector2(640, 207)]],
	],
	"horses": [[1000, 378, 90]],
	# 村莊戰（欄位說明在 scripts/battle/battle_town_ai.gd）
	"raid": {
		"clear": Rect2(-120, -20, 46, 72),
		"lanes": [{"from": Vector2(-90, 700), "to": [Vector2(60, 655), Vector2(230, 590), Vector2(330, 540), Vector2(400, 487), Vector2(518, 484), Vector2(650, 470)]}, {"from": Vector2(-90, 310), "to": [Vector2(60, 318), Vector2(200, 335), Vector2(330, 372), Vector2(425, 400), Vector2(450, 470), Vector2(540, 482)]}],
		"lane_order": [0, 1, 0, 0, 1], "cav_lane": {"from": Vector2(-130, 500), "to": [Vector2(0, 490), Vector2(110, 555), Vector2(235, 585), Vector2(340, 535), Vector2(410, 490), Vector2(600, 474)]},
		"foot": [[Vector2(395, 462), Vector2(300, 550)], [Vector2(415, 508), Vector2(300, 550)], [Vector2(455, 478), Vector2(330, 540)], [Vector2(390, 362), Vector2(250, 345)], [Vector2(575, 474), Vector2(450, 480)], [Vector2(620, 474), Vector2(450, 480)], [Vector2(720, 452), Vector2(520, 484)]],
		"arc": [[Vector2(470, 440), Vector2(330, 540)], [Vector2(655, 462), Vector2(520, 484)], [Vector2(690, 455), Vector2(520, 484)]], "cav": [[Vector2(700, 510), Vector2(520, 484)], [Vector2(730, 520), Vector2(520, 484)]], "sortie": [Vector2(620, 474), Vector2(480, 490), Vector2(420, 500)], "player": [Vector2(-150, 700), Vector2(600, 450)],
	},
}
