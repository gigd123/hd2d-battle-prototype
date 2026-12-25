class_name RoomsC
extends RefCounted
## C 北方雪國的室內：灰色野石厚牆、低矮、粗原木、獸皮鹿角。欄位說明在 room_layouts.gd 檔頭。
## 內容分三個檔：rooms_c_town.gd 城鎮大廳（每座不同）、rooms_c_castle.gd 城堡大廳（模板＋每座的領主擺設）、rooms_c_inn.gd 旅店。

const TOWN := preload("rooms_c_town.gd")
const INN := preload("rooms_c_inn.gd")

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 c_hall、c_inn。城堡只寫大廳
static var USE := {}
static var ROOMS := _all()


static func _all() -> Dictionary:
	var out: Dictionary = TOWN.ROOMS.duplicate()
	out.merge(INN.ROOMS)
	return out
