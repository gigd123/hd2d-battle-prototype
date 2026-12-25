extends Node
## 據點實景檢查（不開畫面）：
##   godot --headless --fixed-fps 60 --path . res://scenes/town_check.tscn -- a_town
##   後面的 id 可以列多個，也可以是室內格局（a_hall、b_inn…）；不加就全部據點與室內。
## 檢查：每座都蓋得起來、入口與馬沒有卡住、從入口走得到每個標了名字的地點與每個居民、居民的路線不穿牆，
## 並且真的操作玩家從入口走到每個地點（城堡另外走上城牆）。五國的城鎮要有大廳與旅店的門、城堡要有大廳的門。結尾 PASS／FAIL。

const STEP := 0.4
var ok := true
var town: TownScene
var _free := {}
var _shape := CapsuleShape3D.new()


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[town] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	var ids := []
	for a in OS.get_cmdline_user_args():
		if TownLayouts.FILES.has(a) or RoomLayouts.ROOMS.has(a):
			ids.append(a)
	for id: String in (ids if not ids.is_empty() else TownLayouts.FILES + RoomLayouts.ROOMS.keys()):
		await _check(id)
	print("[town] %s" % ("PASS" if ok else "FAIL"))
	get_tree().quit(0 if ok else 1)


## 這一格站得下嗎（膠囊離地 0.35，小台階不算擋住）
func _open(c: Vector2i) -> bool:
	if not _free.has(c):
		var p := Vector3(c.x * STEP, 0, c.y * STEP)
		p.y = town.terrain.get_height(p.x, p.z) + 0.35 + _shape.height * 0.5
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = _shape
		q.transform = Transform3D(Basis(), p)
		q.exclude = [town.player.get_rid()] + ([town.horse.get_rid()] if town.horse else [])
		_free[c] = absf(p.x) < town.terrain.size_m * 0.5 - 3.0 and absf(p.z) < town.terrain.size_m * 0.5 - 3.0 \
			and town.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
	return _free[c]


## 從 a 格往上走到 b 格會不會太陡（玩家爬得上約 46 度；斜著爬時要看整個坡面，不能只看這一步）
func _steep(a: Vector2i, b: Vector2i) -> bool:
	var h := func(c: Vector2i) -> float: return town.terrain.get_height(c.x * STEP, c.y * STEP)
	var up: float = h.call(b) - h.call(a)
	if up < STEP * 0.4:
		return false
	var side := Vector2i(b.y - a.y, a.x - b.x)
	var across: float = (h.call(b + side) - h.call(b - side)) * 0.5
	return Vector2(up, across).length() > STEP * 0.9


static func _cell(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x / STEP), roundi(p.z / STEP))


## 從入口往外淹，回傳每一格的上一格
func _flood(from: Vector2i) -> Dictionary:
	var prev := {from: from}
	var q: Array[Vector2i] = [from]
	var i := 0
	while i < q.size():
		var c := q[i]
		i += 1
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not prev.has(c + d) and _open(c + d) and not _steep(c, c + d):      # 太陡的岸走不上去，要繞橋或緩坡
				prev[c + d] = c
				q.append(c + d)
	return prev


## 走得到的格子裡離 p 最近的（超過 r 公尺回傳 null）
func _nearest(prev: Dictionary, p: Vector3, r: float) -> Variant:
	var best: Variant = null
	var bd := r
	var c0 := _cell(p)
	var n := ceili(r / STEP)
	for y in range(-n, n + 1):
		for x in range(-n, n + 1):
			var d := Vector2(x, y).length() * STEP
			if d < bd and prev.has(c0 + Vector2i(x, y)):
				bd = d
				best = c0 + Vector2i(x, y)
	return best


## 操作玩家沿著路線走（按住前進、轉鏡頭），回傳有沒有走到
func _walk(pts: Array[Vector3]) -> bool:
	Input.action_press("move_forward")
	var good := true
	for p in pts:
		var left := 60 * 8
		while left > 0:
			var d := p - town.player.global_position
			if Vector2(d.x, d.z).length() < 0.5:
				break
			town.cam_rig.yaw = atan2(-d.x, -d.z)
			await get_tree().physics_frame
			left -= 1
		if left == 0:
			print("[town]    卡在 ", town.player.global_position, " 往 ", p)
			good = false
			break
	Input.action_release("move_forward")
	return good


func _check(id: String) -> void:
	var room := RoomLayouts.ROOMS.has(id)
	TownScene.layout_id = id
	RoomScene.room_id = id
	var t0 := Time.get_ticks_msec()
	town = (load(RoomScene.ROOM if room else TownScene.SCENE) as PackedScene).instantiate()
	add_child(town)
	var ms := Time.get_ticks_msec() - t0
	for i in 10:
		await get_tree().physics_frame
	var nm: String = town.lay["name"]
	var tris := 0
	var draws := 0
	for m: MeshInstance3D in town.get_node("Buildings").find_children("*", "MeshInstance3D", true, false):
		draws += 1
		for s in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(s)
			tris += ((a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if a[Mesh.ARRAY_INDEX] != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	print("[town] == %s：蓋好 %d ms，建築 %d 個網格、%d 個三角形" % [nm, ms, draws, tris])
	_free.clear()
	_shape.radius = 0.35
	_shape.height = 1.8
	var spawn := _cell(town.player.global_position)
	chk(nm + " 入口站得下", _open(spawn))
	var prev := _flood(spawn)
	for e: Array in town.lay["places"]:
		if e[0] == "城牆走道":
			continue
		var goal: Variant = _nearest(prev, town.at(Vector2(e[1], e[2])), town.place_range - 0.6)
		if goal == null:
			chk("%s 走得到「%s」" % [nm, e[0]], false)
			continue
		# 每 5 格取一點當路線
		var cells: Array[Vector2i] = []
		var c: Vector2i = goal
		while prev[c] != c:
			cells.push_front(c)
			c = prev[c]
		var pts: Array[Vector3] = []
		for i in cells.size():
			if i % 3 == 2 or i == cells.size() - 1:
				pts.append(Vector3(cells[i].x * STEP, 0, cells[i].y * STEP))
		town.player.global_position = town.player.spawn_point
		var good := await _walk(pts)
		chk("%s 走得到「%s」" % [nm, e[0]], good and town.place_near().get("name", "") != "", "附近顯示「%s」" % town.place_near().get("name", ""))
	if OS.has_environment("DBG"):
		var a := OS.get_environment("DBG").split_floats(",")
		for z in range(int(a[2]), int(a[3])):
			var ln := "%4d " % z
			for x in range(int(a[0]) * 2, int(a[1]) * 2):
				var c := _cell(Vector3(x * 0.5, 0, z))
				ln += "." if prev.has(c) else ("o" if _open(c) else "#")
			print(ln, "  h=%.1f" % town.terrain.get_height(-17, z))
	var n := 0
	for e: Array in town.lay["people"]:
		var path: Array = e[1]
		for i in path.size():
			var a := town.at(path[i])
			var b := town.at(path[mini(i + 1, path.size() - 1)])
			var steps := maxi(ceili(a.distance_to(b) / 0.4), 1)
			for j in steps:
				var p := a.lerp(b, float(j) / steps)
				if _nearest(prev, p, 0.7) == null:
					n += 1
					print("[town]    居民 ", e, " 卡在 ", (Vector2(path[i]).lerp(path[mini(i + 1, path.size() - 1)], float(j) / steps)))
					break
	chk(nm + " 居民位置與路線沒有穿牆", n == 0, "%d 人有問題" % n)
	if room:
		await _done()
		return
	if TownStyle.S.has(town.lay.get("nation", "")) and town.lay["kind"] in ["城鎮", "城堡"]:
		var rooms := RoomLayouts.doors(town.lay).map(func(d: Dictionary) -> String: return RoomLayouts.ROOMS[d["room"]]["kind"])
		chk(nm + " 有領主大廳" + ("與旅店" if town.lay["kind"] == "城鎮" else ""), rooms.count("hall") == 1 and (rooms.has("inn") == (town.lay["kind"] == "城鎮")), str(rooms))
	# 騎馬：馬的膠囊比較粗，擋馬的地方（矮階梯、棚子）也算
	_free.clear()
	_shape.radius = 0.55
	_shape.height = 2.2
	var hs := _cell(town.horse.global_position)
	chk(nm + " 馬站得下", _open(hs))
	var hp := _flood(hs)
	chk(nm + " 騎馬走得開", hp.size() * STEP * STEP > 1500.0, "%d 平方公尺" % int(hp.size() * STEP * STEP))
	if town.lay.has("wall_walk"):
		var way: Array[Vector3] = []
		for p: Vector2 in town.lay["wall_walk"]:
			way.append(town.at(p))
		town.player.global_position = way.pop_front()
		var up := await _walk(way)
		chk(nm + " 走得上城牆", up and town.player.global_position.y > 5.0, "高度 %.1f" % town.player.global_position.y)
	await _done()


func _done() -> void:
	town.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
