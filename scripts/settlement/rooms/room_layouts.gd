class_name RoomLayouts
extends RefCounted
## 室內格局（資料）：五國的領主大廳與旅店，以及哪座據點的哪個門通往哪一間、誰坐在大廳裡。
## 內容分在 rooms_a.gd～rooms_e.gd（一國一檔）：ROOMS 是格局，USE 是哪座據點用哪一間。
##
## 座標是公尺：房間中心 (0, 0)，x 往東、z 往南；門在南牆正中，主座在北。
##   w 寬、d 深、h 牆高（rise 人字屋頂再高多少）；style 外殼（RoomShell）；floor [材質, 色調]；bright 整體亮度
##   dais     高台：見 RoomFloor
##   col_x／col_z 屋頂樑架與柱列的位置；cols [樣式, 高] = 每個位置左右各立一根柱（零星的柱子用 parts_list 的 column）
##   windows  牆 → [[圖, 沿牆位置, 高, 大小]]（沿牆位置：北、南牆面向牆往右為正；東、西牆站在房裡面向牆往右為正）
##   on_wall  靠牆的東西：[零件, 牆, 位置（北、南牆是 x，東、西牆是 z）, 選項]
##   parts_list 地上的東西：[零件, x, z, 轉幾度, 選項]；零件見 RoomParts
##   places   走近時顯示的地點：[名稱, x, z, 備註]，之後的任務、招募、住宿掛在這裡
##   npcs     可以搭話的人：[外觀, 稱呼, x, z, 面向, 說的話]（旅店的第一位是老闆）；lord_at 城主站的位置（人由 lord_of 決定）
##   people   走動、站著的人，格式同 TownLayouts

const S := Vector2(0, 1)
const BOOKS := {"a": preload("rooms_a.gd"), "b": preload("rooms_b.gd"), "c": preload("rooms_c.gd"), "d": preload("rooms_d.gd"), "e": preload("rooms_e.gd")}

static var ROOMS := _all()


static func _all() -> Dictionary:
	var out := {}
	for k: String in BOOKS:
		out.merge(BOOKS[k].ROOMS)
	return out


const KINGS := {"a": "a_king", "b": "b_emperor", "c": "c_king", "d": "d_chief", "e": "e_king"}


## 這座據點有哪些門進得去：[{"text", "at"（平面圖座標）, "room"}]。格局的 places 第五欄標 hall／inn；
## 一座據點只有一座大廳（有好幾個標 hall 的取第一個，keep 優先），旅店只有城鎮有
static func doors(lay: Dictionary) -> Array:
	var out := []
	if not TownStyle.S.has(lay.get("nation", "")) or not lay["kind"] in ["城鎮", "城堡"]:
		return out
	var hall: Array = []
	for want: String in ["keep", "hall", "office"]:
		for p: Array in lay["places"]:
			if hall.is_empty() and p.size() > 4 and p[4] == want:
				hall = p
	if not hall.is_empty():
		out.append({"text": hall[0], "at": Vector2(hall[1], hall[2]), "room": room_of(lay["id"], lay["nation"], "hall")})
	if lay["kind"] == "城鎮":
		for p: Array in lay["places"]:
			if p.size() > 4 and p[4] == "inn":
				out.append({"text": p[0], "at": Vector2(p[1], p[2]), "room": room_of(lay["id"], lay["nation"], "inn")})
	return out


static func room_of(town: String, nation: String, kind: String) -> String:
	var use: Array = BOOKS[nation].USE.get(town, [])
	var i := 0 if kind == "hall" else 1
	return use[i] if use.size() > i else "%s_%s" % [nation, kind]


static func title(id: String, town: String) -> String:
	return ROOMS[id]["name"] if town == "" else "%s・%s" % [TownLayouts.card(town)["name"], (ROOMS[id]["name"] as String).get_slice("・", 1)]


## 城主是誰：照世界地圖的資料（五國地圖上哪座據點用這座實景 → WorldDefs.FIVE_LORDS 的駐地、兼管）。
## 這裡是開局的城主，給從選單走進實景時用；從大地圖走進來時由 WorldVisit 換成現在的人。
## 不在大地圖上的實景才看 LordDefs 的 home。沒有 = 空字典；away = 只是兼管、平時住在自己的駐地
static func lord_of(town: String) -> Dictionary:
	if _seats.is_empty():
		for s: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(WorldGrid.DIR + WorldDefs.FIVE + ".json"))["settlements"]:
			_seats[s["scene"]] = s["id"]
	var seat: String = _seats.get(town, "")
	for key: String in ["seat", "also"]:
		for l: Dictionary in WorldDefs.FIVE_LORDS:
			if seat != "" and l.get(key, "") == seat:
				return {"id": l.get("look", "guhong"), "name": l["name"], "away": key == "also"}
	for l: Dictionary in LordDefs.LORDS:
		if l.get("home", "") == town:
			return {"id": l["id"], "name": LordDefs.full_name(l)}
	return {}


static var _seats := {}              # 實景編號 → 大地圖據點編號


## 這一間的完整格局：補上 TownScene 要的欄位與城主
static func room(id: String, town: String) -> Dictionary:
	var r: Dictionary = (ROOMS[id] as Dictionary).duplicate()
	r.merge({"id": id, "center": Vector2.ZERO, "scale": 1.0, "horses": [], "spawn": Vector2(0, float(r["d"]) * 0.5 - 1.6), "face": Vector2(0, -1), "sun": 0.0})
	r["name"] = title(id, town)
	r["places"] = (r["places"] as Array) + [["門口", 0, float(r["d"]) * 0.5 - 1.0, ""]]
	if r["kind"] == "hall":
		var lord := lord_of(town) if town != "" else {"id": KINGS[r["nation"]], "name": LordDefs.full_name(LordDefs.by_id(KINGS[r["nation"]]))}
		var at: Vector2 = r["lord_at"]
		var st: Vector2 = r["steward_at"]
		if lord.is_empty():
			r["npcs"] = [["folk", "管事", st.x, st.y, S, "領主出門在外，還沒回來。有事改天再來吧。"]]
		elif lord.get("away", false):
			r["npcs"] = [["folk", "管事", st.x, st.y, S, "這裡歸%s管，平時住在自己的駐地，難得過來一趟。" % lord["name"]]]
		else:
			r["npcs"] = [["lord:" + str(lord["id"]), lord["name"], at.x, at.y, S, "你來得正好。有事要託付你的時候，我會派人傳話。"], ["folk", "管事", st.x, st.y, S, "領主在上座，請直接過去。"]]
	return r
