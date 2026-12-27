class_name RoomsE
extends RefCounted
## E 艾森哈特王國：國王與領主同一個家族、團結尚武。深灰石牆、鐵箍木樑、克制的木雕、同一款鐵砧家徽；領主座與家族座幾乎同高。
## 室內格局，欄位說明在 room_layouts.gd 檔頭。外殼與專屬零件在 room_parts_e.gd（壁柱對齊 col_z，窗戶與靠牆的東西要避開）。
## 依據：Leo 2026-12-25 的提案與概念圖（只當參考）；城鎮大廳每座不同、城堡 2 個模板共用、旅店只在城鎮。人物台詞、擺設是暫定。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)
const FLAG := [L.SLAB, Color(0.56, 0.60, 0.70)]          # 大廳的石板地
const STEP := [L.ASHLAR, Color(0.36, 0.39, 0.47)]        # 低台
const LAMP := Color(1.0, 0.76, 0.40, 0.0)

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 e_hall、e_inn。城堡只寫大廳
const USE := {
	"e_town_royal": ["e_hall_royal", "e_inn_royal"], "e_town_valley": ["e_hall_valley", "e_inn_valley"],
	"e_castle": ["e_keep_war"], "e_castle_gorge": ["e_keep_war"],
	"e_castle_kin": ["e_keep_kin"], "e_castle_old": ["e_keep_kin"],
}

const ROOMS := {
	# 原版城鎮：中央長桌、右邊大壁爐與兩張小桌、左邊一排盔甲與兵器架
	"e_hall": {
		"name": "艾森哈特・領主大廳", "nation": "e", "kind": "hall", "style": "stone_hall", "w": 17.0, "d": 22.0, "h": 7.4, "bright": 1.35,
		"floor": FLAG, "dais_floor": STEP, "dais": [[-5.6, 5.6, -11.0, -7.2, 0.4, -5.0, 5.0, 0.9]], "col_z": [-7.6, -2.6, 2.6, 7.6], "posts_n": [-5.2, 5.2],
		"windows": {"e": [["tall_window", -5.1, 5.2, 1.8], ["tall_window", 5.1, 5.2, 1.8]], "w": [["tall_window", -5.1, 5.2, 1.8], ["tall_window", 0.0, 5.2, 1.8], ["tall_window", 5.1, 5.2, 1.8]], "n": [["tall_window", -6.8, 5.2, 1.7], ["tall_window", 6.8, 5.2, 1.7]]},
		"on_wall": [["banner", "n", -3.7, {"y": 6.3, "w": 1.3, "ln": 2.9}], ["banner", "n", 3.7, {"y": 6.3, "w": 1.3, "ln": 2.9}],
			["hang", "n", 0.0, {"id": "portrait3", "y": 5.1, "s": 2.7}], ["hang", "n", -1.7, {"id": "portrait1", "y": 4.8, "s": 1.9}], ["hang", "n", 1.7, {"id": "portrait2", "y": 4.8, "s": 1.9}],
			["fireplace", "e", 0.0, {"w": 2.6, "h": 1.7, "top": 7.4, "e": 6.4, "range": 13.0, "crest": true}], ["weaponwall", "e", 5.1, {"n": 7, "y": 2.8}], ["shelf", "e", -5.1, {"id": "books", "s": 1.5}],
			["hang", "w", -5.1, {"id": "portrait2", "y": 2.3, "s": 1.7}], ["banner", "s", -4.6, {"y": 5.8, "w": 1.2, "ln": 2.6}], ["banner", "s", 4.6, {"y": 5.8, "w": 1.2, "ln": 2.6}]],
		"parts_list": [["throne", 0, -9.4, 0], ["throne", -1.7, -9.4, 0, {"big": false}], ["throne", 1.7, -9.4, 0, {"big": false}], ["throne", -3.3, -9.4, 0, {"big": false}], ["throne", 3.3, -9.4, 0, {"big": false}], ["candles", -4.9, -9.6, 0, {"light": true}], ["candles", 4.9, -9.6, 0, {"light": true}],
			["table", 0, -0.4, 90, {"ln": 7.0, "w": 1.3, "set": "feast"}], ["rtable", 5.0, -4.6, 0, {"r": 0.8, "square": true, "n": 0, "set": "map"}], ["chair", 5.0, -5.9, 0], ["chair", 5.0, -3.3, 180], ["chair", 3.7, -4.6, 90],
			["rtable", 5.0, 4.4, 0, {"r": 0.8, "square": true, "n": 0, "set": "mugs"}], ["chair", 5.0, 3.1, 0], ["chair", 5.0, 5.7, 180], ["chair", 3.7, 4.4, 90],
			["rack", -7.6, -5.1, 90, {"w": 3.0}], ["armor", -7.4, -1.6, 90], ["armor", -7.4, 0.0, 90], ["armor", -7.4, 1.6, 90], ["rack", -7.6, 5.1, 90, {"w": 3.0}], ["woodpile", 7.6, 2.0, -90, {"rows": 3}], ["chest", -7.6, 9.4, 90],
			["chandelier", 0, -4.4, 0, {"y": 4.9, "kind": "iron", "r": 1.15, "top": 7.0, "e": 3.0}], ["chandelier", 0, 3.6, 0, {"y": 4.9, "kind": "iron", "r": 1.15, "top": 7.0, "e": 3.0}], ["chandelier", -5.4, 0, 0, {"y": 4.7, "kind": "iron", "r": 0.7, "n": 6, "top": 7.0, "e": 1.8}]],
		"places": [["領主座位", 0, -6.4, "任務、外交之後開放"], ["家族長桌", 1.9, -0.4, "局勢情報之後開放"], ["會客桌", 3.4, 4.4, ""], ["先祖肖像", -2.6, -8.0, ""]],
		"lord_at": Vector2(0, -8.2), "steward_at": Vector2(-3.4, -5.6),
		"people": [["guard", [Vector2(-5.9, -6.6)], S], ["guard", [Vector2(5.9, -6.6)], S], ["guard", [Vector2(-1.9, 10.0)], N], ["guard", [Vector2(1.9, 10.0)], N], ["swordsman", [Vector2(2.5, 1.6)], Vector2(-1, -0.4)], ["folk", [Vector2(3.0, 6.0)], Vector2(1, -0.6)], ["folk", [Vector2(-4.6, 7.0), Vector2(-4.6, -4.4)]], ["folk", [Vector2(6.2, -2.4)], E]],
	},
	# 艾森哈特王都：最大。兩排石柱、兩座相對的壁爐、五張幾乎同高的座位、祖傳鐵砧；兩側分成議事、書房、武備、會客四角
	"e_hall_royal": {
		"name": "艾森哈特・王室大廳", "nation": "e", "kind": "hall", "style": "stone_hall", "w": 23.0, "d": 30.0, "h": 8.8, "band": 3.9, "bright": 1.35,
		"floor": FLAG, "dais_floor": STEP, "dais": [[-7.4, 7.4, -15.0, -10.0, 0.4, -7.0, 7.0, 0.9]], "col_x": 6.6, "col_z": [-9.0, -3.0, 3.0, 9.0], "posts_n": [-6.6, 6.6], "posts_s": [-6.6, 6.6],
		"windows": {"e": [["tall_window", -12.0, 6.1, 2.1], ["tall_window", -6.0, 6.1, 2.1], ["tall_window", 6.0, 6.1, 2.1], ["tall_window", 12.0, 6.1, 2.1]], "w": [["tall_window", -12.0, 6.1, 2.1], ["tall_window", -6.0, 6.1, 2.1], ["tall_window", 6.0, 6.1, 2.1], ["tall_window", 12.0, 6.1, 2.1]], "n": [["tall_window", -9.0, 6.1, 2.1], ["tall_window", 9.0, 6.1, 2.1]]},
		"on_wall": [["banner", "n", -4.9, {"y": 7.6, "w": 1.7, "ln": 3.9}], ["banner", "n", 4.9, {"y": 7.6, "w": 1.7, "ln": 3.9}], ["hang", "n", -2.6, {"id": "portrait1", "y": 5.5, "s": 2.7}], ["hang", "n", 2.6, {"id": "portrait2", "y": 5.5, "s": 2.7}], ["hang", "n", 0.0, {"id": "portrait3", "y": 6.3, "s": 3.2}],
			["fireplace", "e", 0.0, {"w": 3.2, "h": 1.9, "top": 8.8, "e": 6.0, "range": 13.0, "crest": true}], ["fireplace", "w", 0.0, {"w": 3.2, "h": 1.9, "top": 8.8, "e": 6.0, "range": 13.0, "crest": true}],
			["hang", "e", -6.0, {"id": "map", "y": 2.5, "s": 2.4}], ["weaponwall", "e", 6.0, {"n": 8, "y": 2.8}], ["shelf", "w", -7.2, {"id": "books", "s": 1.6}], ["shelf", "w", -4.9, {"id": "books", "s": 1.6}], ["hang", "w", 5.2, {"id": "portrait2", "y": 2.4, "s": 1.9}], ["hang", "w", 6.8, {"id": "portrait1", "y": 2.4, "s": 1.9}],
			["banner", "e", -12.0, {"y": 4.6, "w": 1.2, "ln": 2.4}], ["banner", "w", -12.0, {"y": 4.6, "w": 1.2, "ln": 2.4}], ["banner", "s", -4.6, {"y": 6.8, "w": 1.5, "ln": 3.2}], ["banner", "s", 4.6, {"y": 6.8, "w": 1.5, "ln": 3.2}]],
		"parts_list": [["throne", 0, -12.8, 0], ["throne", -1.8, -12.8, 0, {"big": false}], ["throne", 1.8, -12.8, 0, {"big": false}], ["throne", -3.5, -12.8, 0, {"big": false}], ["throne", 3.5, -12.8, 0, {"big": false}], ["candles", -5.2, -12.8, 0, {"light": true}], ["candles", 5.2, -12.8, 0, {"light": true}],
			["statue", -8.9, -13.2, 0], ["statue", 8.9, -13.2, 0],
			["column", -6.6, -9.0, 0, {"h": 8.6}], ["column", 6.6, -9.0, 0, {"h": 8.6}], ["column", -6.6, -3.0, 0, {"h": 8.6}], ["column", 6.6, -3.0, 0, {"h": 8.6}], ["column", -6.6, 3.0, 0, {"h": 8.6}], ["column", 6.6, 3.0, 0, {"h": 8.6}], ["column", -6.6, 9.0, 0, {"h": 8.6}], ["column", 6.6, 9.0, 0, {"h": 8.6}],
			["rug", 0, -2.2, 0, {"w": 5.6, "d": 11.4}], ["table", 0, -2.2, 90, {"ln": 9.0, "w": 1.5, "bench": false, "set": "feast"}], ["throne", 0, -7.5, 0, {"big": false}],
			["chair", -1.35, -5.6, 90], ["chair", -1.35, -4.2, 90], ["chair", -1.35, -2.8, 90], ["chair", -1.35, -1.4, 90], ["chair", -1.35, 0.0, 90], ["chair", -1.35, 1.4, 90], ["chair", 1.35, -5.6, -90], ["chair", 1.35, -4.2, -90], ["chair", 1.35, -2.8, -90], ["chair", 1.35, -1.4, -90], ["chair", 1.35, 0.0, -90], ["chair", 1.35, 1.4, -90],
			["heirloom", 0, 7.0, 0], ["rug", 0, 11.6, 0, {"w": 2.4, "d": 5.6}],
			["sandtable", 9.0, -6.0, 90], ["desk", -8.6, -6.0, 90, {"ln": 2.0}], ["armor", 10.4, 3.9, -90], ["armor", 10.4, 8.1, -90], ["rack", 8.2, 11.6, 180, {"w": 3.2}], ["xbowrack", 10.9, 11.6, -90],
			["rug", -9.0, 6.0, 0, {"w": 3.6, "d": 4.6}], ["rtable", -9.0, 6.0, 0, {"r": 0.8, "square": true, "n": 0, "set": "mugs"}], ["chair", -9.0, 4.6, 0], ["chair", -9.0, 7.4, 180], ["chair", -7.7, 6.0, -90], ["chest", -10.7, 11.4, 90], ["bench", -8.2, 12.6, 0, {"ln": 2.6}], ["woodpile", 10.6, 2.35, -90, {"rows": 2}],
			["chandelier", 0, -6.2, 0, {"y": 5.6, "kind": "iron", "r": 1.5, "n": 10, "top": 8.4, "e": 3.4, "range": 11.0}], ["chandelier", 0, 1.4, 0, {"y": 5.6, "kind": "iron", "r": 1.5, "n": 10, "top": 8.4, "e": 3.4, "range": 11.0}], ["chandelier", 0, 8.6, 0, {"y": 5.6, "kind": "iron", "r": 1.5, "n": 10, "top": 8.4, "e": 3.0, "range": 11.0}],
			["chandelier", 9.0, -6.0, 0, {"y": 4.4, "kind": "iron", "r": 0.7, "n": 6, "top": 8.4, "e": 1.8}], ["chandelier", -9.0, 6.0, 0, {"y": 4.4, "kind": "iron", "r": 0.7, "n": 6, "top": 8.4, "e": 1.8}]],
		"places": [["王座與家族座", 0, -9.0, "任務、外交之後開放"], ["家族議事桌", 2.7, -2.0, "局勢情報之後開放"], ["祖傳鐵砧", 0, 8.8, "開國先祖留下的鐵砧"], ["軍事沙盤", 7.0, -6.0, ""], ["王室書房", -7.0, -6.0, ""], ["會客區", -6.6, 5.6, ""], ["武備區", 7.6, 6.2, ""]],
		"lord_at": Vector2(0, -11.4), "steward_at": Vector2(-3.8, -8.2),
		"people": [["guard", [Vector2(-5.4, -10.8)], S], ["guard", [Vector2(5.4, -10.8)], S], ["guard", [Vector2(-5.2, 9.0)], E], ["guard", [Vector2(5.2, 9.0)], W], ["guard", [Vector2(-2.0, 13.8)], N], ["guard", [Vector2(2.0, 13.8)], N],
			["swordsman", [Vector2(7.2, -4.6)], Vector2(1, -0.8)], ["archer", [Vector2(9.0, -3.6)], N], ["folk", [Vector2(-9.0, -3.6)], N], ["folk", [Vector2(-7.4, 7.4)], Vector2(-1, -0.6)], ["folk", [Vector2(-4.0, 6.0), Vector2(-4.0, -6.0)]], ["folk", [Vector2(4.2, -6.4), Vector2(4.2, 7.2)]], ["folk", [Vector2(8.6, 0.4)], E]],
	},
	# 谷口鎮：領主跟鎮民、礦工一起開會的議事廳。寬而淺，中間是民眾長凳，旁邊是守谷口的地圖桌
	"e_hall_valley": {
		"name": "艾森哈特・谷口議事廳", "nation": "e", "kind": "hall", "style": "stone_hall", "w": 20.0, "d": 17.0, "h": 6.4, "band": 3.3, "bright": 1.4,
		"floor": FLAG, "dais_floor": STEP, "dais": [[-5.4, 5.4, -8.5, -5.2, 0.4, -4.8, 4.8, 0.9]], "col_z": [-5.2, 0.2, 5.6], "posts_n": [-5.0, 5.0], "posts_s": [-5.0, 5.0],
		"windows": {"e": [["tall_window", -2.5, 4.7, 1.6], ["tall_window", 2.9, 4.7, 1.6]], "w": [["tall_window", 2.5, 4.7, 1.6]], "n": [["tall_window", -7.4, 4.7, 1.6], ["tall_window", 7.4, 4.7, 1.6]], "s": [["tall_window", -7.4, 4.7, 1.6], ["tall_window", 7.4, 4.7, 1.6]]},
		"on_wall": [["banner", "n", -3.5, {"y": 5.6, "w": 1.3, "ln": 2.5}], ["banner", "n", 3.5, {"y": 5.6, "w": 1.3, "ln": 2.5}], ["hang", "n", 0.0, {"id": "crest_e", "y": 4.6, "s": 3.2, "c": Color(0.36, 0.38, 0.44)}],
			["fireplace", "w", 2.9, {"w": 2.6, "h": 1.6, "top": 6.4, "e": 5.8, "range": 12.0, "crest": true}], ["hang", "w", -2.5, {"id": "notices", "y": 1.9, "s": 2.4}], ["xbowrack", "e", -2.5, {}], ["weaponwall", "e", 2.9, {"n": 6, "y": 2.6}],
			["hang", "n", -7.4, {"id": "portrait1", "y": 2.2, "s": 1.8}], ["hang", "n", 7.4, {"id": "portrait3", "y": 2.2, "s": 1.8}]],
		"parts_list": [["throne", 0, -7.2, 0], ["throne", -1.8, -7.2, 0, {"big": false}], ["throne", 1.8, -7.2, 0, {"big": false}], ["candles", -4.4, -7.2, 0, {"light": true}], ["candles", 4.4, -7.2, 0, {"light": true}],
			["bench", -2.6, 0.4, 0, {"ln": 3.0}], ["bench", 2.6, 0.4, 0, {"ln": 3.0}], ["bench", -2.6, 1.9, 0, {"ln": 3.0}], ["bench", 2.6, 1.9, 0, {"ln": 3.0}], ["bench", -2.6, 3.4, 0, {"ln": 3.0}], ["bench", 2.6, 3.4, 0, {"ln": 3.0}],
			["table", 7.0, 0.2, 90, {"ln": 3.6, "w": 1.6, "bench": false, "set": "map"}], ["desk", -7.4, -3.4, 0, {"ln": 1.9}], ["chair", -7.4, -2.1, 180],
			["sacks", 8.8, 6.6, -90, {"n": 5}], ["sacks", 6.8, 7.8, 180, {"n": 5}], ["barrel", 8.8, 7.8, 0], ["ore", -8.8, 6.8, 90], ["minecart", -6.6, 7.5, 6], ["woodpile", -9.2, 0.6, 90, {"rows": 2}], ["armor", 8.6, -6.6, -30], ["chest", -8.8, -7.4, 0],
			["chandelier", -2.6, 0.8, 0, {"y": 4.0, "kind": "iron", "r": 1.0, "top": 6.0, "e": 2.6}], ["chandelier", 2.6, 0.8, 0, {"y": 4.0, "kind": "iron", "r": 1.0, "top": 6.0, "e": 2.6}], ["chandelier", 7.0, 0.2, 0, {"y": 3.8, "kind": "iron", "r": 0.6, "n": 6, "top": 6.0, "e": 1.6}]],
		"places": [["領主座位", 0, -4.2, "任務、外交之後開放"], ["防務地圖桌", 5.4, 0.2, "局勢情報之後開放"], ["議事長凳", 0, 2.0, "鎮民開會的地方"], ["登記桌", -5.8, -2.6, ""], ["稅糧與礦石", 7.0, 6.2, ""]],
		"lord_at": Vector2(0, -6.0), "steward_at": Vector2(-3.4, -3.4),
		"people": [["guard", [Vector2(-5.9, -5.8)], S], ["guard", [Vector2(5.9, -5.8)], S], ["guard", [Vector2(-1.9, 7.4)], N], ["guard", [Vector2(1.9, 7.4)], N], ["archer", [Vector2(8.4, 1.6)], Vector2(-1, -0.6)], ["swordsman", [Vector2(5.6, -1.4)], Vector2(1, 0.6)],
			["folk", [Vector2(-3.2, 1.15)], N], ["folk", [Vector2(-1.8, 1.15)], N], ["folk", [Vector2(2.2, 1.15)], N], ["folk", [Vector2(3.4, 2.65)], N], ["folk", [Vector2(-2.6, 2.65)], N], ["folk", [Vector2(-5.4, 5.6), Vector2(-5.4, -1.2)]], ["folk", [Vector2(5.2, 6.4)], Vector2(1, 0.4)]],
	},
	# 城堡模板一（守谷口的軍堡）：低矮、沙盤在正中，兵器、弩架、伙食桌；駐軍隨時能集合
	"e_keep_war": {
		"name": "艾森哈特・軍堡大廳", "nation": "e", "kind": "hall", "style": "stone_hall", "w": 15.0, "d": 18.0, "h": 5.8, "band": 3.1, "bright": 1.35,
		"floor": FLAG, "dais_floor": STEP, "dais": [[-4.6, 4.6, -9.0, -6.2, 0.2, -4.2, 4.2, 0.45]], "col_z": [-5.0, 0.2, 5.4], "posts_n": [-4.4, 4.4],
		"windows": {"e": [["tall_window", 2.8, 4.3, 1.3]], "w": [["tall_window", 2.4, 4.3, 1.3], ["tall_window", -2.8, 4.3, 1.3]], "n": [["tall_window", -6.0, 4.3, 1.3], ["tall_window", 6.0, 4.3, 1.3]]},
		"on_wall": [["banner", "n", -3.0, {"y": 5.0, "w": 1.2, "ln": 2.2}], ["banner", "n", 3.0, {"y": 5.0, "w": 1.2, "ln": 2.2}], ["hang", "n", 0.0, {"id": "map", "y": 3.8, "s": 2.3}],
			["fireplace", "e", -2.4, {"w": 2.4, "h": 1.5, "top": 5.8, "e": 5.4, "range": 11.0, "crest": true}], ["weaponwall", "w", -2.4, {"n": 7, "y": 2.6}], ["xbowrack", "w", 2.8, {}], ["weaponwall", "e", 2.8, {"n": 5, "y": 2.6, "spears": false}]],
		"parts_list": [["throne", 0, -7.8, 0], ["throne", -1.7, -7.8, 0, {"big": false}], ["throne", 1.7, -7.8, 0, {"big": false}], ["candles", -3.8, -7.9, 0, {"light": true}], ["candles", 3.8, -7.9, 0, {"light": true}],
			["sandtable", 0, -1.6, 0], ["table", 4.2, 5.0, 90, {"ln": 3.8, "w": 0.95, "set": "feast"}], ["armor", -6.4, -6.6, 40], ["armor", 6.4, -6.6, -40], ["rack", -4.4, 6.6, 180, {"w": 3.0}],
			["barrel", 6.7, 8.2, 0], ["barrel", 5.9, 8.3, 0, {"s": 0.9}], ["crate", -6.6, 8.0, 0], ["sacks", -6.9, 5.6, 90, {"n": 4}], ["woodpile", 6.7, -0.2, -90, {"rows": 2}], ["chest", -3.9, -8.4, 0],
			["chandelier", 0, -1.6, 0, {"y": 3.7, "kind": "iron", "r": 1.0, "top": 5.4, "e": 3.0}], ["chandelier", 0, 4.6, 0, {"y": 3.7, "kind": "iron", "r": 1.0, "top": 5.4, "e": 2.6}]],
		"places": [["領主座位", 0, -5.4, "任務、外交之後開放"], ["軍事沙盤", 0, 0.2, "局勢情報之後開放"], ["伙食桌", 2.9, 5.0, ""], ["武備牆", -5.8, -2.4, ""]],
		"lord_at": Vector2(0, -6.7), "steward_at": Vector2(-3.2, -4.9),
		"people": [["guard", [Vector2(-5.2, -5.0)], S], ["guard", [Vector2(5.2, -5.0)], S], ["guard", [Vector2(-1.8, 7.8)], N], ["guard", [Vector2(1.8, 7.8)], N], ["swordsman", [Vector2(-2.3, -1.2)], E], ["archer", [Vector2(2.3, -1.9)], W], ["archer", [Vector2(-5.4, 3.4)], W], ["folk", [Vector2(2.4, 6.4)], Vector2(1, -0.6)], ["folk", [Vector2(-2.6, 2.6), Vector2(1.4, 2.8)]]],
	},
	# 城堡模板二（家族老堡）：先祖像、家族名牌牆、肖像、藏書，像一座家廟兼客廳
	"e_keep_kin": {
		"name": "艾森哈特・家族大廳", "nation": "e", "kind": "hall", "style": "stone_hall", "w": 16.0, "d": 20.0, "h": 6.6, "band": 3.5, "bright": 1.35,
		"floor": FLAG, "dais_floor": STEP, "dais": [[-5.0, 5.0, -10.0, -6.8, 0.4, -4.4, 4.4, 0.9]], "col_z": [-5.8, 0.0, 5.8], "posts_n": [-4.9, 4.9],
		"windows": {"e": [["tall_window", 2.9, 5.0, 1.5]], "w": [["tall_window", 2.9, 5.0, 1.5], ["tall_window", -2.9, 5.0, 1.5]], "n": [["tall_window", -6.4, 5.0, 1.5], ["tall_window", 6.4, 5.0, 1.5]]},
		"on_wall": [["kinwall", "n", 0.0, {"y": 4.6, "n": 9}], ["banner", "n", -3.7, {"y": 5.7, "w": 1.1, "ln": 2.4}], ["banner", "n", 3.7, {"y": 5.7, "w": 1.1, "ln": 2.4}],
			["fireplace", "e", -2.9, {"w": 2.6, "h": 1.6, "top": 6.6, "e": 5.8, "range": 12.0, "crest": true}], ["shelf", "e", 1.9, {"id": "books", "s": 1.5}], ["shelf", "e", 3.9, {"id": "books", "s": 1.5}],
			["hang", "w", 1.7, {"id": "portrait1", "y": 2.4, "s": 1.8}], ["hang", "w", 2.9, {"id": "portrait3", "y": 2.5, "s": 2.0}], ["hang", "w", 4.1, {"id": "portrait2", "y": 2.4, "s": 1.8}]],
		"parts_list": [["throne", 0, -8.6, 0], ["throne", -1.7, -8.6, 0, {"big": false}], ["throne", 1.7, -8.6, 0, {"big": false}], ["candles", -4.2, -8.8, 0, {"light": true}], ["candles", 4.2, -8.8, 0, {"light": true}],
			["statue", -6.7, -2.9, 90], ["candles", -6.6, -4.6, 0], ["candles", -6.6, -1.2, 0, {"light": true}],
			["rug", 0, 0.6, 0, {"w": 5.0, "d": 8.6}], ["table", 0, 0.6, 90, {"ln": 5.6, "w": 1.3, "bench": false, "set": "feast"}], ["throne", 0, -3.0, 0, {"big": false}], ["chair", -1.25, -1.2, 90], ["chair", -1.25, 0.6, 90], ["chair", -1.25, 2.4, 90], ["chair", 1.25, -1.2, -90], ["chair", 1.25, 0.6, -90], ["chair", 1.25, 2.4, -90],
			["desk", 5.6, 4.0, -90, {"ln": 1.8}], ["bench", -7.0, 2.9, 90, {"ln": 3.0}], ["armor", -7.0, 7.4, 90], ["armor", 7.0, 7.4, -90], ["anvil", 6.7, -7.4, 0], ["chest", -6.8, -8.8, 0], ["woodpile", 7.2, -0.6, -90, {"rows": 2}],
			["chandelier", 0, -2.0, 0, {"y": 4.3, "kind": "iron", "r": 1.1, "top": 6.2, "e": 2.8}], ["chandelier", 0, 3.8, 0, {"y": 4.3, "kind": "iron", "r": 1.1, "top": 6.2, "e": 2.8}]],
		"places": [["領主座位", 0, -5.8, "任務、外交之後開放"], ["家族長桌", 2.6, 0.6, "局勢情報之後開放"], ["先祖像", -5.0, -2.9, "開國先祖"], ["家族名牌", -2.8, -7.6, "每塊鐵牌是一位先人"], ["藏書", 6.2, 1.8, ""]],
		"lord_at": Vector2(0, -7.4), "steward_at": Vector2(-3.2, -5.2),
		"people": [["guard", [Vector2(-5.6, -6.4)], S], ["guard", [Vector2(5.6, -6.4)], S], ["guard", [Vector2(-1.8, 9.0)], N], ["guard", [Vector2(1.8, 9.0)], N], ["folk", [Vector2(-5.0, -1.6)], Vector2(-1, -0.7)], ["folk", [Vector2(5.2, 0.6)], E], ["folk", [Vector2(-3.8, 6.4), Vector2(-3.8, -3.6)]], ["swordsman", [Vector2(4.0, -2.4)], Vector2(1, -0.2)]],
	},
	# 原版城鎮的旅店：左邊大壁爐與工具牆、北邊吧檯與酒桶、右邊三間包廂
	"e_inn": {
		"name": "艾森哈特・旅店", "nation": "e", "kind": "inn", "style": "stone_inn", "w": 18.0, "d": 14.5, "h": 4.9, "door": "door", "door_scale": 1.1, "bright": 1.45,
		"floor": [L.SLAB, Color(0.62, 0.62, 0.68)], "col_z": [-4.4, 0.6, 5.0], "posts_n": [-4.4, 6.0],
		"windows": {"w": [["stone_window", 5.8, 2.9, 1.5]], "n": [["stone_window", -5.8, 2.9, 1.5], ["stone_window", -3.0, 2.9, 1.5]], "s": [["stone_window", 5.6, 2.9, 1.5]]},
		"on_wall": [["fireplace", "w", -1.9, {"w": 2.4, "h": 1.5, "top": 4.9, "e": 5.4, "range": 11.0}], ["toolwall", "w", 2.8, {}], ["kegs", "n", 0.6, {"n": 3, "rows": 2}], ["kegs", "n", 3.8, {"n": 3, "rows": 2}], ["shelf", "n", 7.4, {"id": "jars", "s": 1.2}], ["hang", "s", 4.7, {"id": "notices", "y": 1.9, "s": 1.9}],
			["hang", "e", 2.8, {"id": "crest_e", "y": 3.1, "s": 2.0, "c": Color(0.34, 0.36, 0.42)}]],
		"parts_list": [["counter", 2.2, -4.3, 0, {"ln": 6.4}], ["stool", 0.0, -3.4, 0], ["stool", 1.2, -3.4, 0], ["stool", 3.2, -3.4, 0], ["stool", 4.4, -3.4, 0],
			["partition", 7.2, -1.8, 0, {"ln": 3.4}], ["partition", 7.2, 1.2, 0, {"ln": 3.4}], ["partition", 7.2, 4.2, 0, {"ln": 3.4}],
			["table", 7.4, -0.3, 0, {"ln": 2.4, "w": 0.8, "set": "mugs"}], ["table", 7.4, 2.7, 0, {"ln": 2.4, "w": 0.8, "set": "feast"}], ["table", 7.4, 5.7, 0, {"ln": 2.4, "w": 0.8, "set": "books"}], ["scales", 6.6, 5.7, 0],
			["table", -5.4, -5.4, 0, {"ln": 2.4, "w": 0.9, "set": "mugs"}], ["table", -4.4, -1.6, 0, {"ln": 3.0, "w": 0.95, "set": "feast"}], ["table", -4.4, 3.2, 0, {"ln": 3.0, "w": 0.95, "set": "mugs"}], ["table", 2.4, 1.6, 90, {"ln": 3.4, "w": 0.95, "set": "feast"}],
			["woodpile", -8.3, 0.4, 90, {"rows": 3}], ["ore", -7.6, 5.0, 60], ["barrel", -8.3, 6.5, 0], ["barrel", -7.5, 6.7, 0, {"s": 0.9}], ["crate", 3.4, 6.5, 0], ["sacks", -3.0, 6.9, 180, {"n": 4}],
			["chandelier", -3.6, 0.6, 0, {"y": 3.4, "kind": "iron", "r": 0.85, "top": 4.6, "e": 2.6}], ["chandelier", 2.4, 0.0, 0, {"y": 3.4, "kind": "iron", "r": 0.85, "top": 4.6, "e": 2.6}], ["lantern", 7.4, 1.2, 0, {"y": 3.0, "top": 4.6, "r": 0.16, "c": LAMP, "light": true, "range": 6.0, "e": 1.8}]],
		"places": [["櫃檯", 2.2, -3.0, "住宿之後開放"], ["傭兵桌", 0.9, 1.6, "傭兵招募之後開放"], ["布告", 4.6, 6.2, "情報之後開放"], ["包廂", 5.2, 2.6, ""], ["礦工工具牆", -7.4, 2.8, ""], ["壁爐", -6.6, -1.9, ""]],
		"npcs": [["folk", "旅店老闆", 2.2, -5.1, S, "礦上剛下工，位子不多，自己找地方坐。"], ["swordsman", "傭兵隊長", 0.8, 0.6, E, "按月算，不賒帳。等我把人湊齊再說。"], ["folk", "老鐵匠", -2.2, -2.6, Vector2(-1, 0.6), "好鋼要慢慢打，急不得。"]],
		"people": [["folk", [Vector2(-5.2, 4.7)], N], ["folk", [Vector2(-3.4, 1.9)], S], ["folk", [Vector2(5.2, 5.2)], E], ["folk", [Vector2(5.3, -0.2)], E], ["archer", [Vector2(4.0, 2.4)], W], ["folk", [Vector2(-1.2, 4.6), Vector2(-1.4, -2.2)]], ["folk", [Vector2(-3.4, -5.4)], W]],
	},
	# 艾森哈特王都的旅店：最大，商隊與工坊代表談生意的地方。兩排木柱、兩條長桌、五間包廂、帳桌與天平
	"e_inn_royal": {
		"name": "艾森哈特・旅店", "nation": "e", "kind": "inn", "style": "stone_inn", "w": 23.0, "d": 17.0, "h": 5.4, "door": "door", "door_scale": 1.2, "bright": 1.45,
		"floor": [L.PLANK, Color(0.62, 0.53, 0.48)], "col_x": 5.6, "col_z": [-4.8, 0.4, 5.6], "posts_n": [-5.6, 5.6], "posts_s": [-5.6, 5.6],
		"windows": {"e": [["stone_window", 7.2, 3.2, 1.6]], "n": [["stone_window", -8.6, 3.2, 1.6], ["stone_window", 8.6, 3.2, 1.6]], "s": [["stone_window", -8.6, 3.2, 1.6], ["stone_window", 8.6, 3.2, 1.6], ["stone_window", -3.6, 3.2, 1.6], ["stone_window", 3.6, 3.2, 1.6]]},
		"on_wall": [["fireplace", "w", -2.2, {"w": 2.8, "h": 1.6, "top": 5.4, "e": 5.8, "range": 12.0, "crest": true}], ["kegs", "n", -2.9, {"n": 4, "rows": 2}], ["kegs", "n", 2.9, {"n": 4, "rows": 2}], ["shelf", "n", 0.0, {"id": "cups", "s": 1.5, "y": 1.3}], ["hang", "n", 0.0, {"id": "crest_e", "y": 4.2, "s": 2.4, "c": Color(0.34, 0.36, 0.42)}],
			["hang", "w", 3.0, {"id": "map", "y": 2.6, "s": 2.4}], ["hang", "s", -6.9, {"id": "notices", "y": 1.9, "s": 1.9}], ["shelf", "w", 7.0, {"id": "books", "s": 1.4}]],
		"parts_list": [["counter", 0, -5.4, 0, {"ln": 9.0}], ["stool", -3.6, -4.5, 0], ["stool", -2.4, -4.5, 0], ["stool", -1.2, -4.5, 0], ["stool", 1.2, -4.5, 0], ["stool", 2.4, -4.5, 0], ["stool", 3.6, -4.5, 0],
			["column", -5.6, -4.8, 0, {"h": 5.2, "wood": true}], ["column", 5.6, -4.8, 0, {"h": 5.2, "wood": true}], ["column", -5.6, 0.4, 0, {"h": 5.2, "wood": true}], ["column", 5.6, 0.4, 0, {"h": 5.2, "wood": true}], ["column", -5.6, 5.6, 0, {"h": 5.2, "wood": true}], ["column", 5.6, 5.6, 0, {"h": 5.2, "wood": true}],
			["partition", 9.7, -5.4, 0, {"ln": 3.4}], ["partition", 9.7, -2.4, 0, {"ln": 3.4}], ["partition", 9.7, 0.6, 0, {"ln": 3.4}], ["partition", 9.7, 3.6, 0, {"ln": 3.4}], ["partition", 9.7, 6.6, 0, {"ln": 3.4}],
			["table", 9.9, -3.9, 0, {"ln": 2.4, "w": 0.8, "set": "mugs"}], ["table", 9.9, -0.9, 0, {"ln": 2.4, "w": 0.8, "set": "books"}], ["scales", 9.1, -0.9, 0], ["table", 9.9, 2.1, 0, {"ln": 2.4, "w": 0.8, "set": "feast"}], ["table", 9.9, 5.1, 0, {"ln": 2.4, "w": 0.8, "set": "mugs"}],
			["table", -2.6, 1.2, 90, {"ln": 5.4, "w": 1.1, "set": "feast"}], ["table", 2.6, 1.2, 90, {"ln": 5.4, "w": 1.1, "set": "feast"}], ["rtable", -7.9, -5.6, 0, {"n": 3, "set": "mugs"}],
			["desk", -9.6, 3.0, 90, {"ln": 2.2}], ["scales", -9.6, 3.0, 90], ["desk", -8.0, 6.6, 180, {"ln": 1.9}], ["goods", -3.8, 7.6, 0], ["goods", 3.9, 7.6, 180], ["crate", 5.2, 7.6, 10], ["ore", 7.6, 7.7, 180], ["woodpile", -10.8, 0.5, 90, {"rows": 2}], ["barrel", -10.7, -7.6, 0], ["barrel", -9.9, -7.7, 0, {"s": 0.9}],
			["chandelier", -2.6, 0.6, 0, {"y": 3.8, "kind": "iron", "r": 1.0, "top": 5.0, "e": 2.6}], ["chandelier", 2.6, 0.6, 0, {"y": 3.8, "kind": "iron", "r": 1.0, "top": 5.0, "e": 2.6}], ["chandelier", 0, 5.6, 0, {"y": 3.8, "kind": "iron", "r": 0.8, "top": 5.0, "e": 2.0}], ["lantern", 9.7, -2.4, 0, {"y": 3.2, "top": 5.2, "r": 0.16, "c": LAMP, "light": true, "range": 6.0, "e": 1.8}], ["lantern", 9.7, 3.6, 0, {"y": 3.2, "top": 5.2, "r": 0.16, "c": LAMP, "light": true, "range": 6.0, "e": 1.8}], ["lantern", -8.6, 4.8, 0, {"y": 3.2, "top": 5.2, "r": 0.16, "c": LAMP, "light": true, "range": 6.0, "e": 1.8}]],
		"places": [["櫃檯", 0, -4.0, "住宿之後開放"], ["傭兵桌", 1.2, 2.2, "傭兵招募之後開放"], ["布告", -6.9, 7.4, "情報之後開放"], ["包廂", 7.4, 2.0, ""], ["商會帳桌", -7.9, 3.0, ""], ["壁爐", -9.0, -2.2, ""], ["商隊貨物", 3.9, 6.6, ""]],
		"npcs": [["folk", "旅店老闆", 0, -6.3, S, "王都的規矩是先來先坐，國王來了也一樣排隊。"], ["swordsman", "傭兵隊長", 1.0, 0.8, E, "我的人都在磨刀。要談價錢，過幾天再來。"], ["folk", "商會帳房", -7.9, 4.2, Vector2(-1, -0.8), "一車鐵錠換三車麥子，今年是這個價。"], ["folk", "跑長途的商人", 7.4, -0.6, E, "東邊和西邊的谷口都走過，還是帶護衛好。"]],
		"people": [["folk", [Vector2(-4.3, 0.2)], E], ["folk", [Vector2(-4.3, 2.4)], E], ["folk", [Vector2(-1.0, 3.2)], W], ["folk", [Vector2(4.3, 1.6)], W], ["archer", [Vector2(4.3, -0.6)], W], ["folk", [Vector2(7.5, 5.0)], E], ["folk", [Vector2(-8.0, -2.4)], W], ["folk", [Vector2(0.0, 6.4), Vector2(0.0, -3.0)]], ["folk", [Vector2(6.9, 6.6), Vector2(6.9, -6.4)]], ["guard", [Vector2(-1.9, 7.6)], N]],
	},
	# 谷口鎮的旅店：小而擠，過谷口的商隊、礦工、農家。吧檯在西側，中間一座鑄鐵爐
	"e_inn_valley": {
		"name": "艾森哈特・旅店", "nation": "e", "kind": "inn", "style": "stone_inn", "w": 15.5, "d": 13.0, "h": 4.6, "door": "door", "door_scale": 1.1, "bright": 1.45,
		"floor": [L.PLANK, Color(0.66, 0.57, 0.50)], "col_z": [-3.6, 0.8, 4.8], "posts_n": [-2.6, 2.6],
		"windows": {"e": [["stone_window", -5.0, 2.7, 1.4], ["stone_window", 2.8, 2.7, 1.4]], "n": [["stone_window", 0.0, 2.7, 1.4], ["stone_window", 5.2, 2.7, 1.4]], "w": [["stone_window", -5.6, 2.7, 0.9]]},
		"on_wall": [["kegs", "w", -1.4, {"n": 4, "rows": 2}], ["shelf", "w", 2.8, {"id": "cups", "s": 1.4, "y": 1.2}], ["stove", "e", -1.4, {"top": 4.6, "e": 5.0}], ["toolwall", "n", -5.2, {}], ["hang", "s", 2.2, {"id": "notices", "y": 1.9, "s": 1.8}], ["hang", "e", 2.8, {"id": "crest_e", "y": 1.6, "s": 1.6, "c": Color(0.34, 0.36, 0.42)}]],
		"parts_list": [["counter", -5.0, 0.2, 90, {"ln": 5.4}], ["stool", -4.1, -1.6, 0], ["stool", -4.1, -0.4, 0], ["stool", -4.1, 0.8, 0], ["stool", -4.1, 2.0, 0],
			["table", 0.2, -4.4, 0, {"ln": 3.4, "w": 0.95, "set": "feast"}], ["rtable", 3.4, 0.4, 0, {"n": 4, "set": "mugs"}], ["rtable", -0.6, 0.4, 0, {"n": 3, "set": "feast"}], ["partition", 6.0, 1.9, 0, {"ln": 3.2}], ["table", 6.2, 3.4, 0, {"ln": 2.2, "w": 0.8, "set": "books"}], ["scales", 5.5, 3.4, 0], ["partition", 6.0, 4.9, 0, {"ln": 3.2}],
			["minecart", 5.6, -5.4, 8], ["goods", -3.4, 5.7, 90], ["goods", 3.0, 5.8, 180], ["sacks", -7.4, 5.0, 90, {"n": 5}], ["barrel", -5.8, 5.9, 0], ["crate", 3.2, -5.9, 0], ["woodpile", 7.1, 0.7, -90, {"rows": 2}],
			["chandelier", 0.6, -1.6, 0, {"y": 3.2, "kind": "iron", "r": 0.85, "top": 4.3, "e": 2.8}], ["lantern", -5.0, 3.2, 0, {"y": 2.6, "top": 4.4, "r": 0.16, "c": LAMP, "light": true, "range": 6.0, "e": 1.8}], ["lantern", 5.8, 3.4, 0, {"y": 2.7, "top": 4.4, "r": 0.16, "c": LAMP, "light": true, "range": 6.0, "e": 1.6}]],
		"places": [["櫃檯", -3.6, 0.2, "住宿之後開放"], ["傭兵桌", 0.2, -3.0, "傭兵招募之後開放"], ["布告", 2.2, 4.8, "情報之後開放"], ["包廂", 4.0, 3.4, ""], ["鐵爐", 5.2, -1.4, ""], ["礦工工具牆", -5.0, -5.0, ""]],
		"npcs": [["folk", "旅店老闆", -5.9, 0.6, E, "過谷口的都在這兒歇腳，今晚只剩大通鋪。"], ["swordsman", "傭兵隊長", 1.6, -3.1, Vector2(-0.6, -1), "我們守過谷口。想僱人，等我把帳算完。"], ["folk", "礦工工頭", 1.8, 1.4, E, "新礦脈挖到了，人手還是不夠。"]],
		"people": [["folk", [Vector2(-1.2, -2.9)], N], ["archer", [Vector2(-2.3, -5.0)], E], ["folk", [Vector2(4.6, 1.2)], Vector2(-1, -0.4)], ["folk", [Vector2(-2.0, 1.4)], E], ["folk", [Vector2(1.4, 4.6), Vector2(1.6, -1.6), Vector2(-2.4, -1.8)]], ["folk", [Vector2(5.4, -3.4)], E]],
	},
}
