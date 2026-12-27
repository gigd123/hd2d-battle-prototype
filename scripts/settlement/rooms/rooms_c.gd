class_name RoomsC
extends RefCounted
## C 伊斯卡爾王國的室內：灰色野石厚牆、低矮、粗原木、獸皮鹿角。欄位說明在 room_layouts.gd 檔頭。
## 內容分三個檔：rooms_c_town.gd 城鎮大廳（每座不同）、rooms_c_castle.gd 城堡大廳（模板＋每座的領主擺設）、rooms_c_inn.gd 旅店。

const TOWN := preload("rooms_c_town.gd")
const INN := preload("rooms_c_inn.gd")
const CASTLE := preload("rooms_c_castle.gd")

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 c_hall、c_inn。城堡只寫大廳
static var USE := _use()
static var ROOMS := _all()


static func _use() -> Dictionary:
	var out := {"c_town": ["c_hall", "c_inn"], "c_town_herd": ["c_hall_herd", "c_inn_herd"], "c_town_lake": ["c_hall_lake", "c_inn_lake"], "c_town_spring": ["c_hall_spring", "c_inn_spring"]}
	for id: String in CASTLE.CASTLES:
		out[id] = [id + "_hall"]
	return out


static func _all() -> Dictionary:
	var out: Dictionary = TOWN.ROOMS.duplicate()
	out.merge(INN.ROOMS)
	for id: String in CASTLE.CASTLES:
		out[id + "_hall"] = CASTLE.make(id)
	return out
