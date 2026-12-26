class_name RoomsD
extends RefCounted
## D 斯卡德海姆王國的室內格局：4 座城鎮大廳每座不同，13 座城堡共用 5 個模板，4 間旅店。欄位說明在 room_layouts.gd 檔頭，外殼欄位在 room_parts_d.gd 檔頭。
## 長屋的骨架（柱列、屋架、兩側牆上的東西）用下面的小函式排，每間只寫自己特別的部分。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)
const DECK := [L.PLANK, Color(0.56, 0.48, 0.41)]            # 木地板
const FLAGS := [L.PAVE, Color(0.64, 0.58, 0.52)]            # 石板與踩實的土
const EARTH := [L.ADOBE, Color(0.30, 0.27, 0.24)]            # 夯土

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；城堡只寫大廳
const USE := {
	"d_town": ["d_hall", "d_inn"], "d_town_fjord": ["d_hall_fjord", "d_inn_fjord"], "d_town_cape": ["d_hall_cape", "d_inn_cape"], "d_town_hill": ["d_hall_hill", "d_inn_hill"],
	"d_castle": ["d_fort_war"], "d_castle_ring": ["d_fort_war"], "d_castle_pass": ["d_fort_war"],
	"d_castle_south": ["d_fort_sea"], "d_castle_isle": ["d_fort_sea"], "d_castle_ship": ["d_fort_sea"], "d_castle_cape": ["d_fort_sea"],
	"d_castle_iron": ["d_fort_iron"], "d_castle_falls": ["d_fort_iron"],
	"d_castle_barrow": ["d_fort_stone"], "d_castle_bog": ["d_fort_stone"],
	"d_castle_west": ["d_fort_hunt"], "d_castle_wood": ["d_fort_hunt"],
}

static var ROOMS := {
	"d_hall": _capital(), "d_hall_fjord": _fjord(), "d_hall_cape": _cape(), "d_hall_hill": _hill(),
	"d_fort_war": _war(), "d_fort_sea": _sea(), "d_fort_iron": _iron(), "d_fort_stone": _stone(), "d_fort_hunt": _hunt(),
	"d_inn": _inn(), "d_inn_fjord": _inn_fjord(), "d_inn_cape": _inn_cape(), "d_inn_hill": _inn_hill(),
}


# ---------------------------------------------------------------------------
# 骨架
# ---------------------------------------------------------------------------
static func _base(nm: String, kind: String, w: float, d: float, h: float, rise: float, px: float, zs: Array, more: Dictionary) -> Dictionary:
	var r := {"name": "斯卡德海姆・" + nm, "nation": "d", "kind": kind, "style": "stave", "w": w, "d": d, "h": h, "rise": rise, "col_x": px, "col_z": zs, "bright": 1.25,
		"floor": FLAGS, "dais_floor": DECK, "on_wall": [], "parts_list": [], "windows": {}, "smoke": [0.0]}
	r.merge(more, true)
	var bone := false
	for z: float in zs:
		if r.get("frame", "posts") == "hull":
			r["parts_list"].append(["ribfoot", 0, z, 0, {"w": w, "h": h, "rise": rise, "bone": bone and r.get("bones", false)}])
		else:
			for s: float in [-1.0, 1.0]:
				r["parts_list"].append(["post", s * px, z, -90.0 * s, {"h": RoomPartsD.post_h(r), "head": r.get("heads", kind == "hall"), "head_y": h - 0.5, "carve": r.get("carve", true)}])
		bone = not bone
	return r


## 兩側長牆照順序掛東西：list = [[零件, z, 選項]…]，東牆鏡射同樣的東西
static func _both(list: Array) -> Array:
	var out := []
	for e: Array in list:
		for side: String in ["w", "e"]:
			var o: Dictionary = (e[2] as Dictionary).duplicate()
			if o.has("pat") and side == "e":
				o["pat"] = int(o["pat"]) + 2
			out.append([e[0], side, e[1], o])
	return out


## 同一個零件放左右各一：list = [[零件, x, z, 轉, 選項]…]
static func _pair(list: Array) -> Array:
	var out := []
	for e: Array in list:
		for s: float in [1.0, -1.0]:
			out.append([e[0], s * float(e[1]), e[2], s * float(e[3]), e[4] if e.size() > 4 else {}])
	return out


# ---------------------------------------------------------------------------
# 城鎮大廳：每座不同
# ---------------------------------------------------------------------------
## 赤岩（首都）：最大的一座。五堆火的長火塘、國王高座、樑下吊著一整艘長船、兩側戰利品
static func _capital() -> Dictionary:
	return _base("王座長屋", "hall", 18.0, 42.0, 4.0, 8.6, 5.4, [-14.5, -9.5, -4.5, 0.5, 5.5, 10.5, 15.5], {
		"smoke": [-4.0, 4.0, 12.0], "ship": {"z": 5.0, "half": 4.6, "y": 6.4, "top": 11.4}, "dais": [[-9.0, 9.0, -21.0, -15.6, 0.45, -6.8, 6.8, 0.8], [-4.0, 4.0, -21.0, -17.2, 0.9, -2.6, 2.6, 1.4]],
		"windows": {"n": [["small", -2.6, 9.2, 1.4], ["small", 2.6, 9.2, 1.4]], "s": [["small", -1.6, 8.0, 1.4], ["small", 1.6, 8.0, 1.4]]},
		"on_wall": _both([["shields", -7.0, {"n": 3, "y": 2.5, "pat": 0}], ["axes", -12.0, {"y": 2.5}], ["hanging", -2.2, {"y": 3.5, "h": 2.3, "w": 1.3}], ["shields", 3.0, {"n": 3, "y": 2.5, "pat": 1}], ["sconce", 5.6, {}],
				["hanging", 8.0, {"y": 3.5, "h": 2.3, "w": 1.3, "c": 1}], ["axes", 11.4, {"y": 2.5}], ["oars", 14.0, {"n": 4}], ["spears", -9.6, {"n": 5}], ["sconce", -4.4, {}], ["bench", 1.0, {"ln": 3.0, "fur": true}], ["bench", 9.4, {"ln": 3.0, "fur": true}]])
			+ [["shields", "n", -6.0, {"n": 3, "y": 3.2, "pat": 1}], ["shields", "n", 6.0, {"n": 3, "y": 3.2, "pat": 3}], ["hanging", "n", -5.0, {"y": 7.6, "h": 3.8, "w": 1.9}], ["hanging", "n", 5.0, {"y": 7.6, "h": 3.8, "w": 1.9}], ["axes", "n", 0.0, {"y": 6.0, "ln": 4.2}], ["shield", "n", 0.0, {"y": 6.0, "r": 1.25, "pat": 3}],
				["shields", "s", -4.6, {"n": 3, "y": 3.0, "pat": 2}], ["shields", "s", 4.6, {"n": 3, "y": 3.0}], ["net", "s", 0.0, {"y": 6.6, "w": 5.0}]],
		"parts_list": [["highseat", 0, -19.2, 0, {"king": true}], ["furrug", 0, -17.9, 0, {"s": 2.2}], ["longfire", 0, 1.0, 0, {"ln": 17.0, "w": 2.0, "fires": 5, "e": 9.0, "range": 16.0}],
				["furrug", 0, 13.6, 0, {"s": 3.0}], ["prowgate", 0, -20.0, 0, {"w": 2.7, "h": 6.6}], ["prowgate", 0, 14.8, 0, {"w": 3.3, "h": 6.2, "s": 1.1}], ["treasure", -6.6, -18.6, 20], ["mapboard", 6.4, -18.2, 90]]
			+ _pair([["board", 3.4, -4.6, 90, {"ln": 4.4}], ["board", 3.4, 0.8, 90, {"ln": 4.4}], ["board", 3.4, 6.2, 90, {"ln": 4.4}], ["board", 7.2, 12.4, 90, {"ln": 4.2, "side": 1}], ["rack", 4.6, 19.0, 180, {"w": 2.4}], ["sacks", 8.6, 17.6, -90], ["brazier", 8.0, -16.6, 0, {"e": 3.0}], ["brazier", 3.6, -18.9, 0, {"e": 4.0}], ["barrel", 8.0, 19.6, 0], ["barrel", 7.1, 20.1, 0], ["chest", 7.6, -13.0, -90]]),
		"places": [["王座", 0, -16.2, "任務、外交之後開放"], ["海圖桌", 5.0, -17.4, "局勢情報之後開放"], ["戰利品", -4.9, -17.4, ""], ["長火塘", 0, 11.0, ""]],
		"lord_at": Vector2(0, -18.0), "steward_at": Vector2(-3.2, -14.0),
		"people": [["guard", [Vector2(-2.6, -17.7)], S], ["guard", [Vector2(2.6, -17.7)], S], ["guard", [Vector2(-2.2, 18.4)], N], ["guard", [Vector2(2.2, 18.4)], N], ["swordsman", [Vector2(-7.4, -1.6)], E], ["swordsman", [Vector2(7.2, 4.4)], W], ["archer", [Vector2(6.8, -6.6)], Vector2(-1, 0.4)],
			["folk", [Vector2(1.9, -9.6)], Vector2(-0.3, 1)], ["folk", [Vector2(-1.9, 11.6)], Vector2(0.4, -1)], ["folk", [Vector2(6.6, 8.6), Vector2(6.6, -8.0)]], ["folk", [Vector2(-6.6, -8.0), Vector2(-6.6, 8.6)]]],
	})


## 長灣港：整座廳就是一艘倒扣的長船，沒有內柱；高座擺在真的船首裡，木甲板地面、漁網與帆具
static func _fjord() -> Dictionary:
	return _base("船廳", "hall", 13.0, 34.0, 3.4, 6.8, 3.9, [-13.6, -10.2, -6.8, -3.4, 0.0, 3.4, 6.8, 10.2, 13.6], {
		"frame": "hull", "floor": DECK, "smoke": [-3.0, 5.0], "dais": [[-6.5, 6.5, -17.0, -11.8, 0.6, -2.6, 2.6, 0.9]],
		"windows": {"s": [["small", -1.4, 6.0, 1.3], ["small", 1.4, 6.0, 1.3]]},
		"on_wall": _both([["net", -5.1, {"y": 3.1, "w": 2.9}], ["ropes", -8.5, {"n": 4}], ["shields", -1.7, {"n": 2, "y": 2.2, "pat": 0}], ["oars", 1.7, {"n": 5}], ["net", 5.1, {"y": 3.1, "w": 2.9}], ["shields", 8.5, {"n": 2, "y": 2.2, "pat": 1}], ["ropes", 12.0, {"n": 3}]])
			+ [["prow", "n", 0.0, {"s": 2.0, "y": 0.6}], ["oars", "n", -4.0, {"cross": true, "y": 3.4}], ["oars", "n", 4.0, {"cross": true, "y": 3.4}], ["fish", "s", 3.8, {"w": 3.0, "y": 2.8}], ["anchor", "s", -4.2, {}], ["shields", "s", 0.0, {"n": 4, "y": 4.2, "pat": 2}]],
		"parts_list": [["highseat", 0, -12.9, 0, {"fur": Color(0.50, 0.52, 0.54)}], ["longfire", 0, -3.0, 0, {"ln": 5.4, "w": 1.6, "fires": 2, "e": 6.0}], ["longfire", 0, 6.0, 0, {"ln": 5.4, "w": 1.6, "fires": 2, "e": 6.0}], ["mapboard", -4.1, -14.0, 90], ["chest", 4.2, -14.6, 0, {"open": true}], ["sacks", 4.6, 14.6, -90]]
			+ _pair([["board", 2.9, -3.0, 90, {"ln": 4.6}], ["board", 2.9, 6.0, 90, {"ln": 4.6}], ["brazier", 5.3, -12.6, 0]]),
		"places": [["船首高座", 0, -10.4, "任務、外交之後開放"], ["海圖桌", -3.0, -12.7, "局勢情報之後開放"], ["大鐵錨", -3.8, 15.2, "從海底撈起來的"], ["長火塘", 0, 1.6, ""]],
		"lord_at": Vector2(0, -12.0), "steward_at": Vector2(-2.8, -9.4),
		"people": [["guard", [Vector2(-1.9, -12.1)], S], ["guard", [Vector2(1.9, -12.1)], S], ["guard", [Vector2(-1.9, 15.2)], N], ["guard", [Vector2(1.9, 15.2)], N], ["swordsman", [Vector2(4.6, 1.6)], Vector2(-1, 0.3)], ["archer", [Vector2(-4.7, 1.2)], E], ["folk", [Vector2(1.6, 1.4)], W], ["folk", [Vector2(4.7, 10.6), Vector2(4.7, 1.8)]], ["folk", [Vector2(-1.3, 11.0)], Vector2(0.3, -1)]],
	})


## 鯨岬鎮：鯨魚顎骨立成拱門、屋架一道木頭一道鯨骨；貿易城，兩側堆著各地的貨
static func _cape() -> Dictionary:
	return _base("鯨骨廳", "hall", 15.0, 31.0, 3.8, 7.0, 4.6, [-9.6, -5.4, -1.2, 3.0, 7.2, 11.4], {
		"bones": true, "heads": false, "smoke": [2.0], "dais": [[-7.5, 7.5, -15.5, -11.2, 0.6, -2.8, 2.8, 0.9]],
		"windows": {"n": [["small", 0.0, 8.2, 1.4]], "s": [["small", -1.5, 7.0, 1.3], ["small", 1.5, 7.0, 1.3]]},
		"on_wall": _both([["hanging", -3.3, {"y": 3.4, "h": 2.2, "w": 1.2, "c": 1}], ["fish", 5.0, {"w": 2.8, "y": 3.0}], ["shields", 9.4, {"n": 3, "y": 2.4, "pat": 1}], ["sconce", 1.0, {}], ["ropes", 13.4, {"n": 3}]])
			+ [["shelf", "w", -7.4, {"w": 3.0}], ["shelf", "e", -7.4, {"w": 3.0}], ["shields", "n", -5.2, {"n": 3, "y": 3.2, "pat": 1}], ["shields", "n", 5.2, {"n": 3, "y": 3.2, "pat": 2}], ["hanging", "n", 0.0, {"y": 6.8, "h": 3.0, "w": 2.0}], ["oars", "n", -4.4, {"cross": true, "y": 5.0}], ["oars", "n", 4.4, {"cross": true, "y": 5.0}], ["net", "s", -4.6, {"y": 3.6, "w": 4.0}], ["net", "s", 4.6, {"y": 3.6, "w": 4.0}]],
		"parts_list": [["whale", 0, -11.6, 0, {"w": 6.4, "h": 6.4}], ["highseat", 0, -13.6, 0], ["furrug", 0, -12.4, 0, {"s": 2.0}], ["longfire", 0, 2.0, 0, {"ln": 8.6, "w": 1.9, "fires": 3, "e": 8.0, "range": 14.0}], ["treasure", -5.6, -13.4, 25], ["treasure", 4.6, -13.8, -10], ["whale", 0, 12.8, 0, {"w": 5.4, "h": 4.8}]]
			+ _pair([["board", 3.0, 2.0, 90, {"ln": 7.0}], ["sacks", 6.7, 1.0, -90], ["crate", 6.8, 6.6, 10], ["barrel", 6.8, 7.8, 0], ["crate", 6.6, -4.6, -12], ["kegs", 7.4, 11.6, -90, {"n": 2, "rows": 1}]]),
		"places": [["高座", 0, -9.6, "任務、外交之後開放"], ["遠方來的貨", 5.4, -9.0, "局勢情報之後開放"], ["鯨骨門", 0, 11.4, ""]],
		"lord_at": Vector2(0, -12.7), "steward_at": Vector2(-3.0, -9.0),
		"people": [["guard", [Vector2(-1.8, -13.0)], S], ["guard", [Vector2(1.8, -13.0)], S], ["guard", [Vector2(-3.3, 13.6)], N], ["guard", [Vector2(3.3, 13.6)], N], ["folk", [Vector2(5.6, 4.0)], E], ["folk", [Vector2(-5.6, -2.6)], W], ["swordsman", [Vector2(-1.6, -4.6)], Vector2(0.5, 1)], ["archer", [Vector2(1.5, 9.0)], Vector2(-0.3, -1)], ["folk", [Vector2(5.5, 9.6), Vector2(5.5, -2.0)]]],
	})


## 丘頂鎮：不是長廳，是寬而方的議事廳。圓形大火塘在正中，長凳圍成一圈，每家的盾掛一整圈
static func _hill() -> Dictionary:
	var ring := []
	for i in 10:                                    # 三層圈凳，南北各留一個口
		var a := 36.0 * i + 18.0
		if absf(sin(deg_to_rad(a))) < 0.35:
			continue
		for e: Array in [[3.5, 1.9], [4.7, 2.5]]:
			ring.append(["bench", sin(deg_to_rad(a)) * float(e[0]), 1.0 + cos(deg_to_rad(a)) * float(e[0]), a, {"ln": e[1], "fur": i % 2 == 0}])
	return _base("圍火議事廳", "hall", 22.0, 25.0, 3.8, 8.0, 6.6, [-7.0, -1.6, 3.8, 9.2], {
		"smoke": [1.0], "dais": [[-7.0, 7.0, -12.5, -8.6, 0.5, -3.0, 3.0, 0.8]],
		"windows": {"n": [["small", -1.8, 8.4, 1.4], ["small", 1.8, 8.4, 1.4]], "s": [["small", -1.8, 7.6, 1.4], ["small", 1.8, 7.6, 1.4]]},
		"on_wall": _both([["shields", -4.4, {"n": 4, "y": 2.6, "pat": 0, "zig": -0.5}], ["shields", 1.0, {"n": 4, "y": 2.6, "pat": 2, "zig": -0.5}], ["shields", 6.4, {"n": 4, "y": 2.6, "pat": 4, "zig": -0.5}], ["hide", 10.4, {}]])
			+ [["shields", "n", -7.6, {"n": 5, "y": 2.8, "pat": 1, "zig": -0.5}], ["shields", "n", 7.6, {"n": 5, "y": 2.8, "pat": 3, "zig": -0.5}], ["hanging", "n", -3.0, {"y": 5.6, "h": 3.2, "w": 1.6}], ["hanging", "n", 3.0, {"y": 5.6, "h": 3.2, "w": 1.6, "c": 1}], ["axes", "n", 0.0, {"y": 6.0, "ln": 2.4}], ["shields", "s", -6.4, {"n": 5, "y": 2.8, "pat": 0, "zig": -0.5}], ["shields", "s", 6.4, {"n": 5, "y": 2.8, "pat": 2, "zig": -0.5}], ["axes", "s", 0.0, {"y": 4.6, "ln": 2.0}]],
		"parts_list": ring + [["firering", 0, 1.0, 0, {"r": 1.8, "e": 9.0, "range": 16.0}], ["highseat", 0, -10.9, 0], ["furrug", 0, -9.8, 0, {"s": 2.0}], ["loom", 9.6, -9.4, -45], ["loom", 10.4, -6.6, -90, {"c": 1}], ["mapboard", -9.0, -8.6, 0]]
			+ _pair([["bench", 4.0, -11.0, 0, {"ln": 3.0, "fur": true}], ["brazier", 6.2, -9.6, 0], ["board", 9.2, 6.6, 90, {"ln": 4.2, "side": 1}], ["barrel", 10.2, 11.4, 0], ["chest", 5.6, -11.8, 0]]),
		"places": [["高座", 0, -7.0, "任務、外交之後開放"], ["議事火圈", 0, 4.8, "各家頭目開會的地方"], ["海圖桌", -7.6, -7.4, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -9.8), "steward_at": Vector2(-3.4, -6.6),
		"people": [["guard", [Vector2(-2.0, -10.2)], S], ["guard", [Vector2(2.0, -10.2)], S], ["guard", [Vector2(-2.2, 11.0)], N], ["guard", [Vector2(2.2, 11.0)], N], ["folk", [Vector2(9.0, -7.4)], E], ["swordsman", [Vector2(5.6, 3.4)], Vector2(-1, -0.4)], ["swordsman", [Vector2(-5.8, 1.2)], E], ["archer", [Vector2(-4.2, 5.2)], Vector2(1, -1)], ["folk", [Vector2(8.0, 0.6), Vector2(8.0, 10.4), Vector2(0.6, 10.4)]]],
	})


# ---------------------------------------------------------------------------
# 城堡大廳：5 個模板
# ---------------------------------------------------------------------------
## 戰士寨：兩側一格格睡鋪，戰士就睡在領主的廳裡；武器架、長矛
static func _war() -> Dictionary:
	return _base("戰士長屋", "hall", 13.0, 25.0, 3.4, 6.0, 4.3, [-7.0, -2.6, 1.8, 6.2, 10.6], {
		"heads": false, "smoke": [1.0], "dais": [[-6.5, 6.5, -12.5, -8.8, 0.45, -2.6, 2.6, 0.7]],
		"windows": {"n": [["small", 0.0, 6.6, 1.3]], "s": [["small", 0.0, 6.4, 1.3]]},
		"on_wall": _both([["bunk", -2.6, {"n": 2}], ["bunk", 3.6, {"n": 2, "c": 2}], ["spears", 8.6, {"n": 6}], ["shields", -7.2, {"n": 2, "y": 2.3, "pat": 1}], ["sconce", 6.6, {}]])
			+ [["shields", "n", -4.2, {"n": 3, "y": 2.8, "pat": 0}], ["shields", "n", 4.2, {"n": 3, "y": 2.8, "pat": 1}], ["axes", "n", 0.0, {"y": 5.0, "ln": 2.2}], ["axes", "s", -4.0, {"y": 2.6}], ["axes", "s", 4.0, {"y": 2.6}]],
		"parts_list": [["highseat", 0, -10.9, 0], ["furrug", 0, -9.8, 0, {"s": 1.9}], ["longfire", 0, 1.0, 0, {"ln": 7.0, "w": 1.3, "fires": 2, "e": 7.0}], ["armor", -4.8, -10.6, 30], ["armor", 4.8, -10.6, -30], ["dummy", -4.6, 11.0, 150], ["barrel", 5.6, 11.6, 0], ["barrel", 4.8, 11.8, 0]]
			+ _pair([["board", 2.85, 1.0, 90, {"ln": 5.6}], ["brazier", 2.6, -9.6, 0]]),
		"places": [["高座", 0, -7.4, "任務、外交之後開放"], ["武器架", 4.8, 8.6, ""], ["戰士睡鋪", -4.3, 6.6, ""]],
		"lord_at": Vector2(0, -9.9), "steward_at": Vector2(-2.6, -6.8),
		"people": [["guard", [Vector2(-1.8, -10.2)], S], ["guard", [Vector2(1.8, -10.2)], S], ["guard", [Vector2(1.9, 10.6)], N], ["swordsman", [Vector2(3.4, 7.8)], Vector2(-1, -0.4)], ["swordsman", [Vector2(-1.6, 6.4)], Vector2(0.4, -1)], ["archer", [Vector2(1.6, -4.4)], Vector2(-0.4, 1)], ["folk", [Vector2(-4.5, 7.4), Vector2(-1.4, 7.4), Vector2(1.0, 7.8)]]],
	})


## 船寨：窄長的船底廳，沒有內柱；槳、網、船首高座
static func _sea() -> Dictionary:
	return _base("槳手長屋", "hall", 11.0, 26.0, 3.2, 5.6, 3.3, [-9.6, -6.4, -3.2, 0.0, 3.2, 6.4, 9.6], {
		"frame": "hull", "floor": DECK, "smoke": [1.5], "dais": [[-5.5, 5.5, -13.0, -9.2, 0.5, -2.4, 2.4, 0.8]],
		"windows": {"s": [["small", 0.0, 5.6, 1.3]]},
		"on_wall": _both([["oars", -4.8, {"n": 5}], ["shields", -1.6, {"n": 2, "y": 2.1, "pat": 0}], ["ropes", 1.6, {"n": 3}], ["net", 4.8, {"y": 3.0, "w": 2.7}], ["shields", 8.0, {"n": 2, "y": 2.1, "pat": 2}]])
			+ [["prow", "n", 0.0, {"s": 1.4, "y": 1.3}], ["oars", "n", -3.4, {"cross": true, "y": 3.0}], ["oars", "n", 3.4, {"cross": true, "y": 3.0}], ["fish", "s", 3.4, {"w": 2.4, "y": 2.6}], ["ropes", "s", -3.4, {"n": 3}]],
		"parts_list": [["highseat", 0, -10.4, 0, {"fur": Color(0.50, 0.52, 0.54)}], ["longfire", 0, 1.5, 0, {"ln": 7.4, "w": 1.3, "fires": 2, "e": 7.0}], ["mapboard", -3.6, -11.4, 90], ["chest", 3.8, -11.8, 0], ["kegs", 5.4, 11.4, -90, {"n": 2, "rows": 1}], ["sacks", -5.4, 11.6, 90]]
			+ _pair([["board", 2.75, 1.5, 90, {"ln": 6.0}], ["brazier", 4.5, -9.8, 0]]),
		"places": [["船首高座", 0, -7.6, "任務、外交之後開放"], ["海圖桌", -2.4, -10.0, "局勢情報之後開放"], ["晾著的漁網", 4.2, 6.2, ""]],
		"lord_at": Vector2(0, -9.5), "steward_at": Vector2(-2.4, -7.0),
		"people": [["guard", [Vector2(-1.9, -9.6)], S], ["guard", [Vector2(1.9, -9.6)], S], ["guard", [Vector2(1.9, 11.4)], N], ["swordsman", [Vector2(1.4, -4.2)], Vector2(-0.4, 1)], ["archer", [Vector2(-1.4, 7.2)], Vector2(0.4, -1)], ["folk", [Vector2(4.3, 7.6), Vector2(4.3, 3.2)]]],
	})


## 爐寨：煉鐵的寨子。廳裡就有鍛爐與鐵砧，牆上全是自家打的斧頭
static func _iron() -> Dictionary:
	return _base("爐主長屋", "hall", 14.0, 23.0, 3.6, 6.2, 4.6, [-6.4, -1.8, 2.8, 7.4], {
		"heads": false, "smoke": [1.0], "bright": 1.2, "dais": [[-7.0, 7.0, -11.5, -8.0, 0.45, -2.6, 2.6, 0.7]],
		"windows": {"n": [["small", 0.0, 7.0, 1.3]], "s": [["small", 0.0, 6.6, 1.3]]},
		"on_wall": _both([["axes", -4.0, {"y": 2.4}], ["axes", 0.4, {"y": 2.4}], ["shields", 5.0, {"n": 2, "y": 2.3, "pat": 0}], ["spears", 8.4, {"n": 6}]])
			+ [["axes", "n", -4.4, {"y": 3.0, "ln": 1.9}], ["axes", "n", 4.4, {"y": 3.0, "ln": 1.9}], ["shields", "n", 0.0, {"n": 3, "y": 5.0, "pat": 3}], ["axes", "s", -4.0, {"y": 2.8, "single": true, "ln": 2.0}], ["axes", "s", 4.0, {"y": 2.8, "single": true, "ln": 2.0}]],
		"parts_list": [["highseat", 0, -10.0, 0, {"fur": Color(0.36, 0.33, 0.32)}], ["longfire", 0, 1.0, 0, {"ln": 6.0, "w": 2.2, "fires": 2, "e": 8.0, "spit": false}], ["forge", -5.8, 1.0, 90], ["anvil", -4.0, 3.2, 90], ["rack", -5.8, 7.6, 90, {"w": 2.2}], ["board", 4.4, 9.4, 0, {"ln": 2.6}], ["ore", -5.6, -2.6, 90], ["ore", 5.4, 6.2, 180], ["board", 3.1, 1.0, 90, {"ln": 5.6}], ["chest", -5.6, -10.4, 0], ["chest", 5.6, -10.4, 0, {"open": true}], ["barrel", 6.0, -3.4, 0], ["barrel", 6.2, -2.4, 0]]
			+ _pair([["brazier", 2.6, -8.8, 0]]),
		"places": [["高座", 0, -6.6, "任務、外交之後開放"], ["廳內鍛爐", -3.6, 2.0, ""], ["鐵砂與鐵錠", 4.2, 5.2, ""]],
		"lord_at": Vector2(0, -8.9), "steward_at": Vector2(-2.6, -6.0),
		"people": [["guard", [Vector2(-1.8, -9.3)], S], ["guard", [Vector2(1.8, -9.3)], S], ["guard", [Vector2(1.9, 9.6)], N], ["folk", [Vector2(-3.9, 0.6)], W], ["folk", [Vector2(-3.0, 3.6)], W], ["swordsman", [Vector2(1.8, 5.6)], Vector2(-0.5, -1)], ["folk", [Vector2(5.6, 4.8), Vector2(5.6, -1.0)]]],
	})


## 祖石寨：地面夯土、沒有窗，廳裡立著一排刻螺旋紋的祖先石；最暗、最古老
static func _stone() -> Dictionary:
	return _base("祖石長屋", "hall", 12.0, 26.0, 3.2, 5.6, 3.9, [-7.6, -3.2, 1.2, 5.6, 10.0], {
		"heads": false, "logs": true, "floor": EARTH, "smoke": [-4.0, 4.0], "bright": 1.12, "dais": [[-6.0, 6.0, -13.0, -9.4, 0.45, -2.4, 2.4, 0.7]],
		"on_wall": _both([["hide", -5.4, {"y": 1.9}], ["shields", -1.0, {"n": 2, "y": 2.0, "pat": 0}], ["hide", 3.4, {"y": 1.9}], ["shields", 7.8, {"n": 2, "y": 2.0, "pat": 1}], ["peat", 11.6, {}]])
			+ [["hanging", "n", -3.6, {"y": 3.8, "h": 2.6, "w": 1.4}], ["hanging", "n", 3.6, {"y": 3.8, "h": 2.6, "w": 1.4}], ["shield", "n", 0.0, {"y": 5.4, "r": 0.9, "pat": 3}], ["spears", "s", 3.8, {"n": 5}], ["axes", "s", -3.8, {"y": 2.6}]],
		"parts_list": [["highseat", 0, -11.4, 0, {"fur": Color(0.34, 0.28, 0.24)}], ["furrug", 0, -10.4, 0, {"s": 1.9}], ["longfire", 0, 4.0, 0, {"ln": 5.0, "w": 1.4, "fires": 2, "e": 6.4}], ["firering", 0, -4.6, 0, {"r": 1.0, "e": 4.0, "range": 10.0}]]
			+ _pair([["stone", 2.6, -11.6, 0, {"h": 3.0}], ["stone", 2.5, -6.6, -70, {"h": 2.5}], ["stone", 2.7, -4.0, -90, {"h": 2.2}], ["stone", 2.5, -1.6, -110, {"h": 2.4}], ["board", 2.7, 4.0, 90, {"ln": 4.4}], ["brazier", 4.4, -10.6, 0]]),
		"places": [["高座", 0, -8.0, "任務、外交之後開放"], ["祖先石", 1.6, -3.0, "每位戰死的頭目一塊"]],
		"lord_at": Vector2(0, -10.4), "steward_at": Vector2(-1.7, -7.6),
		"people": [["guard", [Vector2(-1.7, -10.7)], S], ["guard", [Vector2(1.7, -10.7)], S], ["guard", [Vector2(1.9, 11.4)], N], ["folk", [Vector2(0.0, -2.5)], N], ["swordsman", [Vector2(-1.5, 8.0)], Vector2(0.4, -1)], ["folk", [Vector2(4.8, 9.0), Vector2(4.8, -2.0)]]],
	})


## 獵寨：疊木牆、獸皮與樹樁凳；巨木當柱子
static func _hunt() -> Dictionary:
	var stumps := []
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		stumps.append(["stump", sin(a) * 3.0, 2.0 + cos(a) * 3.0, 0, {"r": 0.27}])
	return _base("獵手長屋", "hall", 13.0, 23.0, 3.4, 6.0, 4.2, [-6.2, -1.4, 3.4, 8.2], {
		"heads": false, "carve": false, "logs": true, "floor": DECK, "smoke": [2.0], "dais": [[-6.5, 6.5, -11.5, -8.0, 0.45, -2.6, 2.6, 0.7]],
		"windows": {"n": [["small", 0.0, 6.8, 1.3]], "s": [["small", -1.2, 5.6, 1.2], ["small", 1.2, 5.6, 1.2]]},
		"on_wall": _both([["hide", -3.8, {"y": 2.0, "s": 2.8}], ["axes", 1.0, {"y": 2.2}], ["hide", 5.8, {"y": 2.0, "s": 2.4}], ["sconce", 3.4, {}]])
			+ [["hide", "n", -4.0, {"y": 2.8, "s": 3.0}], ["hide", "n", 4.0, {"y": 2.8, "s": 3.0}], ["shields", "n", 0.0, {"n": 3, "y": 4.8, "pat": 1}], ["hang", "n", 0.0, {"id": "antlers", "y": 5.9, "s": 1.6, "z": 0.2}], ["spears", "s", 4.0, {"n": 6}], ["shields", "s", -4.0, {"n": 3, "y": 2.4, "pat": 0}]],
		"parts_list": stumps + [["firering", 0, 2.0, 0, {"r": 1.3, "e": 7.0, "range": 14.0}], ["highseat", 0, -10.0, 0, {"fur": Color(0.42, 0.31, 0.22)}], ["furrug", 0, -8.9, 0, {"s": 2.0}], ["woodpile", -5.4, 9.6, 90], ["woodpile", -5.4, 7.6, 90], ["barrel", 5.6, 10.4, 0], ["chest", 5.4, -10.4, 0], ["furrug", 0, 6.4, 40, {"s": 2.4}]]
			+ _pair([["board", 5.0, 0.8, 90, {"ln": 4.6, "side": 1}], ["brazier", 2.6, -8.8, 0]]),
		"places": [["高座", 0, -6.6, "任務、外交之後開放"], ["火圈", 0, 5.6, ""]],
		"lord_at": Vector2(0, -8.9), "steward_at": Vector2(-2.6, -6.0),
		"people": [["guard", [Vector2(-1.8, -9.3)], S], ["guard", [Vector2(1.8, -9.3)], S], ["archer", [Vector2(1.9, 9.6)], N], ["archer", [Vector2(-3.4, 5.4)], Vector2(1, -1)], ["swordsman", [Vector2(3.4, -2.6)], Vector2(-1, 1)], ["folk", [Vector2(-2.0, -3.4), Vector2(2.0, -3.6)]]],
	})


# ---------------------------------------------------------------------------
# 旅店：四座城鎮各一間
# ---------------------------------------------------------------------------
const INN_SAY := "坐！今晚的麥酒管夠。"

## 首都：最熱鬧，吧檯後一整面酒桶，中間長火塘
static func _inn() -> Dictionary:
	return _base("旅店", "inn", 14.0, 22.0, 3.5, 6.0, 4.7, [-6.0, -1.6, 2.8, 7.2], {
		"smoke": [1.8], "bright": 1.35,
		"windows": {"n": [["small", 0.0, 6.6, 1.4]], "s": [["small", -1.2, 5.6, 1.2], ["small", 1.2, 5.6, 1.2]], "e": [["small", 5.0, 2.1, 1.2]], "w": [["small", -5.0, 2.1, 1.2]]},
		"on_wall": _both([["shields", 0.6, {"n": 3, "y": 2.3, "pat": 0}], ["sconce", 2.8, {}], ["net", 7.2, {"y": 3.2, "w": 3.0}], ["bench", -3.8, {"ln": 2.6, "fur": true}]])
			+ [["kegs", "n", -4.0, {"n": 4, "rows": 2}], ["shelf", "n", 0.0, {"w": 2.4}], ["kegs", "n", 4.0, {"n": 4, "rows": 2}], ["axes", "n", 0.0, {"y": 4.4, "ln": 2.0}], ["shields", "n", -3.4, {"n": 3, "y": 3.4, "pat": 1}], ["shields", "n", 3.4, {"n": 3, "y": 3.4, "pat": 2}], ["oars", "s", 4.6, {"n": 4}], ["ropes", "s", 3.0, {"n": 1}], ["hang", "s", -3.4, {"id": "notices", "y": 1.8, "s": 1.7, "z": 0.18}], ["shields", "s", 0.0, {"n": 4, "y": 4.0, "pat": 0}]],
		"parts_list": [["counter", 0, -7.0, 0, {"w": 6.4}], ["longfire", 0, 1.8, 0, {"ln": 7.4, "w": 1.7, "fires": 3, "e": 8.0, "range": 13.0}], ["board", 3.1, -0.6, 90, {"ln": 3.6}], ["board", -3.1, -0.6, 90, {"ln": 3.6}], ["board", 3.1, 4.4, 90, {"ln": 3.6}], ["board", -3.1, 4.4, 90, {"ln": 3.6}], ["rtable", 5.3, 8.6, 0, {"n": 3, "r": 0.62}], ["furrug", 0, 8.0, 0, {"s": 2.4}], ["barrel", -6.2, 9.9, 0], ["barrel", -5.4, 10.2, 0, {"s": 0.9}], ["crate", -6.1, 8.9, 14], ["chandelier", 0, -4.6, 0, {"y": 3.8, "r": 0.9, "top": 8.2}]],
		"places": [["吧檯", 0, -5.4, "住宿之後開放"], ["傭兵桌", 4.0, 7.6, "傭兵招募之後開放"], ["布告", -3.4, 9.6, "情報之後開放"], ["長火塘", 0, 6.2, ""]],
		"npcs": [["folk", "旅店老闆", 0, -8.2, S, INN_SAY], ["swordsman", "遠征傭兵", 5.9, 7.2, Vector2(-0.6, 1), "等船修好，咱們再談出海的價碼。"], ["archer", "老船長", 3.0, -4.4, Vector2(-0.4, -1), "峽灣外頭的風向，問我就對了。"]],
		"people": [["folk", [Vector2(-1.8, -5.0)], N], ["folk", [Vector2(1.5, -2.8)], Vector2(-0.3, 1)], ["swordsman", [Vector2(-5.4, 1.8)], E], ["folk", [Vector2(1.6, 6.8)], Vector2(-0.6, -1)], ["folk", [Vector2(-1.58, 8.6), Vector2(-1.58, -3.0)]], ["guard", [Vector2(5.4, -2.6)], Vector2(-1, 0.3)]],
	})


## 長灣港：吧檯做成船舷，漁網掛滿，給水手睡的鋪位
static func _inn_fjord() -> Dictionary:
	return _base("旅店", "inn", 12.0, 21.0, 3.3, 5.4, 3.6, [-7.2, -3.6, 0.0, 3.6, 7.2], {
		"frame": "hull", "floor": DECK, "smoke": [2.4], "ship": {"z": -2.4, "half": 1.9, "y": 4.6, "top": 8.0}, "bright": 1.35,
		"windows": {"s": [["small", 0.0, 5.4, 1.3]], "e": [["small", -1.8, 2.1, 1.2]], "w": [["small", 1.8, 2.1, 1.2]]},
		"on_wall": [["bunk", "w", -5.4, {"n": 1}], ["bunk", "e", -5.4, {"n": 1, "c": 1}], ["net", "w", -1.8, {"y": 3.1, "w": 3.0}], ["net", "e", 1.8, {"y": 3.1, "w": 3.0}], ["ropes", "w", 5.4, {"n": 4}], ["ropes", "e", 5.4, {"n": 4}], ["oars", "w", 8.8, {"n": 4}],
			["kegs", "n", -3.6, {"n": 3, "rows": 2}], ["shelf", "n", 0.0, {"w": 3.0}], ["kegs", "n", 3.6, {"n": 3, "rows": 2}], ["shields", "n", 0.0, {"n": 5, "y": 3.5, "pat": 0}], ["oars", "n", 0.0, {"cross": true, "y": 5.0}], ["fish", "s", 3.8, {"w": 3.0, "y": 2.7}], ["hang", "s", -3.2, {"id": "notices", "y": 1.8, "s": 1.7, "z": 0.18}]],
		"parts_list": [["counter", 0, -6.8, 0, {"w": 6.0, "ship": true}], ["longfire", 0, 2.4, 0, {"ln": 5.4, "w": 1.5, "fires": 2, "e": 7.0}], ["board", 3.1, 2.4, 90, {"ln": 4.8}], ["board", -3.1, 2.4, 90, {"ln": 4.8}], ["rtable", 4.2, 7.9, 0, {"n": 3, "r": 0.6}], ["barrel", -5.2, 7.2, 0], ["chandelier", 0, 7.4, 0, {"y": 3.7, "r": 0.8, "top": 7.8}]],
		"places": [["船舷吧檯", 0, -5.4, "住宿之後開放"], ["傭兵桌", 3.0, 7.0, "傭兵招募之後開放"], ["布告", -3.2, 9.1, "情報之後開放"], ["水手鋪位", -3.9, -4.2, "住宿之後開放"]],
		"npcs": [["folk", "旅店老闆", 0, -8.0, S, "魚湯剛起鍋，先把鞋上的沙抖一抖。"], ["swordsman", "遠征傭兵", 4.9, 6.6, Vector2(-0.5, 1), "只要有船，哪個岸邊我都敢上。"], ["archer", "老船長", 2.6, -4.4, Vector2(-0.5, -1), "霧來之前鳥會先走，記住這個。"]],
		"people": [["folk", [Vector2(-1.7, -5.2)], N], ["folk", [Vector2(0.9, -1.4)], Vector2(-0.4, 1)], ["swordsman", [Vector2(-4.6, 0.6)], E], ["folk", [Vector2(-1.4, 7.6), Vector2(-1.4, -2.8)]]],
	})


## 鯨岬鎮：各地商人歇腳的地方，貨箱與隔間多
static func _inn_cape() -> Dictionary:
	return _base("旅店", "inn", 15.0, 20.0, 3.5, 5.8, 5.0, [-5.0, 0.0, 5.0], {
		"bones": true, "smoke": [0.0], "bright": 1.35,
		"windows": {"n": [["small", -1.4, 6.0, 1.3], ["small", 1.4, 6.0, 1.3]], "s": [["small", -1.4, 5.6, 1.2], ["small", 1.4, 5.6, 1.2]]},
		"on_wall": [["shelf", "w", -4.4, {"w": 3.0}], ["shelf", "e", -4.4, {"w": 3.0}], ["hanging", "w", 0.6, {"y": 3.1, "h": 1.9, "w": 1.2}], ["hanging", "e", 0.6, {"y": 3.1, "h": 1.9, "w": 1.2, "c": 1}], ["fish", "w", 5.4, {"w": 2.6, "y": 2.8}], ["sconce", "e", 3.0, {}], ["sconce", "w", 3.0, {}],
			["kegs", "n", -4.6, {"n": 3, "rows": 2}], ["shelf", "n", 0.0, {"w": 2.8}], ["kegs", "n", 4.6, {"n": 3, "rows": 2}], ["shields", "n", 0.0, {"n": 5, "y": 3.6, "pat": 1}], ["net", "s", 5.0, {"y": 3.4, "w": 3.6}], ["hang", "s", -3.6, {"id": "notices", "y": 1.8, "s": 1.7, "z": 0.18}]],
		"parts_list": [["counter", 0, -6.2, 0, {"w": 6.4}], ["firering", 0, 0.4, 0, {"r": 1.3, "e": 7.0, "range": 14.0}], ["board", 0, 4.6, 0, {"ln": 3.6}], ["board", -3.4, 0.4, 90, {"ln": 3.4}], ["board", 3.4, 0.4, 90, {"ln": 3.4}], ["rtable", 5.8, 7.4, 0, {"n": 3, "r": 0.6}], ["crate", -6.6, 8.9, 8], ["crate", -5.6, 9.2, -14], ["sacks", -7.4, 7.0, 90], ["barrel", 6.8, 9.3, 0], ["screen", 5.6, 4.0, 0, {"w": 3.4, "h": 1.9}], ["screen", -5.6, 4.0, 0, {"w": 3.4, "h": 1.9}], ["chandelier", 0, -3.6, 0, {"y": 3.8, "r": 0.9, "top": 8.0}], ["chandelier", 0, 7.4, 0, {"y": 3.8, "r": 0.9, "top": 8.0}]],
		"places": [["吧檯", 0, -4.7, "住宿之後開放"], ["傭兵桌", 4.6, 6.4, "傭兵招募之後開放"], ["布告", -3.6, 8.6, "情報之後開放"], ["商人歇腳處", -5.0, 5.4, ""]],
		"npcs": [["folk", "旅店老闆", 0, -7.4, S, "鹽、鐵、琥珀，你帶什麼來換酒？"], ["swordsman", "護船傭兵", 6.5, 6.2, Vector2(-0.4, 1), "商船要過岬角，少不了我們。"], ["folk", "遠來的商人", -4.6, 6.6, Vector2(0.6, -1), "這趟的貨比上回好，價錢也是。"]],
		"people": [["folk", [Vector2(1.8, -4.4)], N], ["archer", [Vector2(-1.8, -2.4)], Vector2(0.5, 1)], ["folk", [Vector2(2.6, 7.6), Vector2(-2.4, 7.4)]], ["guard", [Vector2(6.0, -2.0)], Vector2(-1, 0.4)]],
	})


## 丘頂鎮：最小、最像家的一間；疊木牆、織布機、火圈
static func _inn_hill() -> Dictionary:
	return _base("旅店", "inn", 12.0, 18.0, 3.2, 5.2, 4.2, [-4.4, 0.4, 5.2], {
		"logs": true, "carve": false, "floor": DECK, "smoke": [1.6], "bright": 1.35,
		"windows": {"n": [["small", 0.0, 5.6, 1.3]], "s": [["small", 0.0, 5.2, 1.3]], "e": [["small", 6.6, 1.9, 1.2]], "w": [["small", -6.6, 1.9, 1.2]]},
		"on_wall": [["bunk", "e", -2.0, {"n": 1}], ["loom", "w", -2.6, {}], ["hide", "w", 1.0, {"y": 2.0}], ["shields", "e", 2.8, {"n": 3, "y": 2.2, "pat": 0}], ["hide", "e", 6.0, {"y": 2.0}], ["shields", "w", 4.4, {"n": 2, "y": 2.2, "pat": 1}],
			["kegs", "n", -3.4, {"n": 3, "rows": 2}], ["shelf", "n", 0.0, {"w": 2.6}], ["shelf", "n", 3.4, {"w": 2.6}], ["axes", "n", 0.0, {"y": 3.9, "ln": 1.8}], ["hang", "s", -3.0, {"id": "notices", "y": 1.8, "s": 1.7, "z": 0.18}], ["spears", "s", 3.6, {"n": 4}]],
		"parts_list": [["counter", 0, -5.6, 0, {"w": 5.2}], ["firering", 0, 1.6, 0, {"r": 1.2, "e": 7.0, "range": 13.0}], ["board", 3.0, 1.6, 90, {"ln": 3.6}], ["board", -3.0, 1.6, 90, {"ln": 3.6}], ["rtable", 4.4, 7.3, 0, {"n": 3, "r": 0.6}], ["woodpile", -5.2, 7.4, 90], ["furrug", 0, 5.6, 20, {"s": 2.4}], ["chandelier", 0, -2.8, 0, {"y": 3.5, "r": 0.8, "top": 7.2}]],
		"places": [["吧檯", 0, -4.1, "住宿之後開放"], ["傭兵桌", 2.8, 7.4, "傭兵招募之後開放"], ["布告", -3.0, 7.7, "情報之後開放"]],
		"npcs": [["folk", "旅店老闆", 0, -6.8, S, "火邊暖，自己找位子坐。"], ["swordsman", "退役戰士", 3.2, 6.6, Vector2(1, 0.6), "膝蓋不行了，斧頭還行。"], ["archer", "山裡的獵人", -1.6, -2.6, Vector2(0.4, 1), "往北那條路最近狼多。"]],
		"people": [["folk", [Vector2(1.8, -3.9)], N], ["folk", [Vector2(-4.4, -2.6)], W], ["folk", [Vector2(1.8, 6.4), Vector2(-1.8, 6.2)]]],
	})
