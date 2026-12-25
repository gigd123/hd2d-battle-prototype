class_name RoomsB
extends RefCounted
## B 東方王朝：室內格局。欄位說明在 room_layouts.gd 檔頭；B 國多的欄位：
##   style 是 RoomPartsB.WALLS 的一種；blank 牆 → 不開窗的間（從 0 數，[-1] = 整面不開）
##   sym   中軸左右對稱的東西，格式同 parts_list，會自動鏡射一份到另一邊；sym_wall 同理，對 on_wall
## 展開後才是 RoomLayouts 要的格局（_open）。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)

const CARPET := Color(0.34, 0.08, 0.07)
const SLATE_FLOOR := [L.ASHLAR, Color(0.44, 0.47, 0.48)]

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 b_hall、b_inn。城堡只寫大廳
const USE := {}

const PLANS := {
	# 都城大殿：最大的一座。兩排柱、兩層高台、七扇山水屏風、編鐘，文東武西
	"b_hall": {
		"name": "東方王朝・大殿", "nation": "b", "kind": "hall", "style": "court", "w": 25.0, "d": 30.0, "h": 7.8, "door": "red_door", "door_scale": 1.6, "bright": 1.3,
		"floor": SLATE_FLOOR, "dais_floor": [L.ASHLAR, Color(0.60, 0.60, 0.58)], "dais": [[-7.2, 7.2, -15.0, -6.4, 1.0, -2.6, 2.6, 2.4], [-4.2, 4.2, -15.0, -10.0, 1.5, -2.0, 2.0, 1.0]],
		"blank": {"n": [-1]},
		"on_wall": [["swag", "n", 0.0, {"w": 9.0, "y": 5.9, "n": 5, "ln": 4.0}]],
		"sym_wall": [["banner", "n", 6.4, {"y": 5.7, "w": 1.5, "ln": 3.4}], ["banner", "n", 10.4, {"y": 5.7, "w": 1.5, "ln": 3.4}], ["shelf", "e", 11.6, {"id": "books", "s": 1.8}]],
		"parts_list": [["frame", 0, 0, 0, {"x": [6.0], "z": [-7.4, -2.8, 1.8, 6.4, 11.0], "w": 12.5, "d": 15.0, "h": 7.8}], ["screen", 0, -14.0, 0, {"n": 7, "pw": 1.0, "ph": 2.7, "theme": "mountain", "bend": 7.0}], ["throne", 0, -12.2, 0],
			["rug", 0, 5.0, 0, {"w": 2.6, "d": 18.0, "c": CARPET}]],
		"sym": [["floorlamp", 2.6, -12.0, 0, {"light": true, "h": 1.9}], ["vase", 3.6, -13.6, 0], ["rail", 4.95, -6.55, 0, {"ln": 4.5}], ["rail", 7.05, -8.6, 90, {"ln": 4.0}], ["weapons", 5.4, -8.0, 0, {"ln": 2.0}],
			["basin", 4.3, -5.0, 0, {"light": true}], ["seat", 4.4, -2.0, -90], ["seat", 4.4, 0.2, -90, {"set": "books"}], ["seat", 4.4, 2.4, -90], ["seat", 4.4, 4.6, -90, {"set": "books"}],
			["weapons", 7.4, 0.6, 90, {"ln": 3.0, "n": 8}], ["floorlamp", 6.0, 3.4, 0], ["floorlamp", 6.0, 7.6, 0, {"light": true}], ["floorlamp", 7.2, -4.4, 0, {"light": true}], ["basin", 10.0, 8.6, 0, {"light": true}], ["floorlamp", 11.4, 0.6, 0, {"light": true, "range": 8.0}], ["vase", 11.6, 5.2, 0], ["armor", 11.2, -8.6, -90], ["armor", 11.2, -6.2, -90],
			["flags", 3.2, 12.6, 0], ["banner", 6.0, 0.4, 90, {"free": true, "y": 6.1, "w": 1.0, "ln": 2.6}], ["banner", 6.0, 4.8, 90, {"free": true, "y": 6.1, "w": 1.0, "ln": 2.6}], ["banner", 6.0, 9.0, 90, {"free": true, "y": 6.1, "w": 1.0, "ln": 2.6}]],
		"solo": [["chimes", -10.2, -12.6, 30, {"ln": 3.2}], ["drum", 10.2, -12.6, -30, {"s": 1.1}]],
		"places": [["御座", 0, -8.2, "任務、外交之後開放"], ["文官席", -3.0, 1.0, "局勢情報之後開放"], ["武官席", 3.0, 1.0, ""], ["編鐘", -9.6, -10.6, ""]],
		"lord_at": Vector2(0, -11.2), "steward_at": Vector2(-3.0, -8.8),
		"people": [["guard", [Vector2(-3.4, -5.4)], S], ["guard", [Vector2(3.4, -5.4)], S], ["guard", [Vector2(-2.4, 13.4)], N], ["guard", [Vector2(2.4, 13.4)], N], ["swordsman", [Vector2(5.0, -0.9)], W], ["swordsman", [Vector2(5.0, 3.5)], W], ["folk", [Vector2(-5.0, -0.9)], E], ["folk", [Vector2(-5.0, 1.3)], E], ["folk", [Vector2(-9.4, 9.0), Vector2(-9.2, -4.0)]], ["archer", [Vector2(9.2, -9.4)], S]],
	},
	# 旅店（大）：三面樓座、中央大木梯、櫃檯與酒罈架在東邊
	"b_inn": {
		"name": "東方王朝・旅店", "nation": "b", "kind": "inn", "style": "tower", "w": 19.0, "d": 16.0, "h": 6.8, "door": "red_door", "door_scale": 1.15, "bright": 1.35,
		"floor": [L.ASHLAR, Color(0.50, 0.50, 0.48)], "blank": {"e": [0, 1]},
		"on_wall": [["gallery", "n", 0.0, {"w": 19.0, "d": 3.0, "y": 3.2, "post_h": 6.5}], ["gallery", "w", 1.5, {"w": 13.0, "d": 2.9, "y": 3.2, "post_h": 6.5}], ["gallery", "e", 1.5, {"w": 13.0, "d": 2.9, "y": 3.2, "post_h": 6.5}],
			["jarrack", "e", -5.2, {"n": 6}], ["jarrack", "e", -1.6, {"n": 6}], ["hang", "w", 5.0, {"id": "scroll3", "y": 1.95, "s": 1.3}], ["hang", "e", 5.6, {"id": "notices", "y": 1.8, "s": 1.8}],
			["hang", "n", -5.4, {"id": "scroll2", "y": 5.2, "s": 1.5}], ["hang", "n", 5.4, {"id": "scroll1", "y": 5.2, "s": 1.5}], ["jars", "n", -8.2, {"n": 8}], ["jars", "n", 1.2, {"n": 8}]],
		"parts_list": [["steps", -5.4, -3.95, 0, {"h": 3.2, "run": 4.6, "w": 2.0}],
			["counter", 5.4, -2.6, -90, {"ln": 5.0}], ["abacus", 5.4, -2.2, -90], ["counter", 7.0, 0.3, 0, {"ln": 2.4}],
			["btable", -2.4, 1.2, 0, {"set": "feast"}], ["btable", 1.7, 0.6, 0, {"set": "tea"}], ["btable", -2.5, 5.0, 0, {"set": "tea"}], ["btable", 1.8, 4.6, 0, {"set": "mugs"}],
			["btable", -7.4, 1.6, 0, {"set": "tea", "skip": [3]}], ["btable", -7.4, 5.8, 0, {"set": "books", "skip": [3]}], ["divider", -7.4, 3.7, 0, {"ln": 2.6}], ["btable", 7.4, 4.6, 0, {"set": "mugs", "skip": [1]}], ["divider", 7.4, 2.4, 0, {"ln": 2.6}],
			["btable", 0.6, -6.0, 0, {"r": 0.55, "set": "tea", "skip": [2]}], ["firepot", -4.9, 6.9, 0], ["pine", 4.6, 7.3, 0], ["sacks", 2.8, -7.8, 0, {"n": 4}],
			["loft", -6.4, -6.5, 0, {"y": 3.2}], ["loft", -1.6, -6.5, 0, {"y": 3.2}], ["loft", 3.2, -6.5, 0, {"y": 3.2}], ["loft", 7.8, -6.5, 0, {"y": 3.2, "side": false}], ["loft", -8.0, 0.4, 90, {"y": 3.2}], ["loft", -8.0, 5.0, 90, {"y": 3.2, "side": false}], ["loft", 8.0, 0.4, 90, {"y": 3.2}], ["loft", 8.0, 5.0, 90, {"y": 3.2, "side": false}],
			["blind", -6.4, -5.1, 0, {"y": 6.3, "w": 2.2, "ln": 0.7}], ["blind", 0.0, -5.1, 0, {"y": 6.3, "w": 2.2, "ln": 0.7}], ["blind", 6.4, -5.1, 0, {"y": 6.3, "w": 2.2, "ln": 0.7}], ["curtain", -3.2, -5.1, 0, {"y": 6.3, "w": 0.7, "ln": 2.4}], ["curtain", 3.2, -5.1, 0, {"y": 6.3, "w": 0.7, "ln": 2.4}],
			["lamp", -3.2, -4.9, 0, {"y": 5.4, "top": 6.4}], ["lamp", 0.0, -4.9, 0, {"y": 5.4, "top": 6.4, "light": true, "range": 8.0}], ["lamp", 3.2, -4.9, 0, {"y": 5.4, "top": 6.4}], ["lamp", -0.2, -4.8, 0, {"y": 2.4, "top": 3.1}], ["lamp", 3.2, -4.8, 0, {"y": 2.4, "top": 3.1, "light": true}],
			["lamp", -6.4, 0.0, 0, {"y": 2.4, "top": 3.1, "light": true}], ["lamp", -6.4, 4.2, 0, {"y": 2.4, "top": 3.1}], ["lamp", 6.4, 0.0, 0, {"y": 2.4, "top": 3.1, "light": true}], ["lamp", 6.4, 4.2, 0, {"y": 2.4, "top": 3.1, "light": true}], ["lamp", -6.4, 2.0, 0, {"y": 5.4, "top": 6.4, "light": true}], ["lamp", 6.4, 2.0, 0, {"y": 5.4, "top": 6.4}],
			["lamp", 0.0, 2.8, 0, {"y": 4.9, "top": 6.6, "r": 0.36, "light": true, "range": 11.0, "e": 2.6}]],
		"places": [["櫃檯", 4.4, -2.4, "住宿之後開放"], ["傭兵桌", 5.6, 4.6, "傭兵招募之後開放"], ["布告", 8.2, 6.8, "情報之後開放"], ["樓梯", -6.3, -3.6, "樓上雅座之後開放"], ["雅座", -5.6, 5.8, ""]],
		"npcs": [["folk", "旅店掌櫃", 6.4, -2.6, W, "客官裡面請，熱茶馬上來。"], ["swordsman", "退伍軍官", 6.0, 3.5, Vector2(0.6, 1), "軍中兄弟都散了，要找人得過些日子。"], ["folk", "趕路的文士", -6.0, 6.9, Vector2(-1, -0.6), "北邊的消息？等我把這封信寫完再說。"]],
		"people": [["folk", [Vector2(-1.3, 2.1)], Vector2(-1, -1)], ["folk", [Vector2(0.6, -0.4)], Vector2(1, 1)], ["folk", [Vector2(-3.6, 4.0)], Vector2(1, 1)], ["folk", [Vector2(3.6, -1.2), Vector2(-0.2, 2.8), Vector2(-0.2, 6.6)]], ["archer", [Vector2(2.9, 5.7)], Vector2(-1, -1)], ["folk", [Vector2(-5.4, 0.4), Vector2(-5.2, 4.4)]]],
	},
}

static var ROOMS := _open()


static func _open() -> Dictionary:
	var out := {}
	for id: String in PLANS:
		out[id] = _plan(PLANS[id])
	return out


## 把 sym、sym_wall、solo 併進 parts_list 與 on_wall
static func _plan(p: Dictionary) -> Dictionary:
	var r := p.duplicate()
	var parts: Array = (p["parts_list"] as Array) + p.get("solo", [])
	for e: Array in p.get("sym", []):
		var opt: Dictionary = e[4] if e.size() > 4 else {}
		parts.append([e[0], e[1], e[2], e[3], opt])
		parts.append([e[0], -float(e[1]), e[2], -float(e[3]), opt])
	var walls: Array = (p.get("on_wall", []) as Array).duplicate()
	for e: Array in p.get("sym_wall", []):
		walls.append(e)
		walls.append([e[0], {"e": "w", "w": "e"}.get(e[1], e[1]), e[2] if e[1] in ["e", "w"] else -float(e[2]), e[3]])
	r["parts_list"] = parts
	r["on_wall"] = walls
	for q: String in ["sym", "sym_wall", "solo"]:
		r.erase(q)
	return r
