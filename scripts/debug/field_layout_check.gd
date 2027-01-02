extends Node3D
## 野戰版型檢查：godot --headless --path . res://scenes/field_layout_check.tscn
## 每個版型 × 尺寸 × 地利 × 幾個種子：兩軍走得到對方、佈陣的地方空著、坡度走得動、有利的一方真的比較高；再檢查上場人數怎麼分。結尾 PASS／FAIL。
## -- --map=資料夾 另外輸出每個版型的俯視圖（西方＝藍軍在左）

var bad := 0


func chk(what: String, ok: bool, note := "") -> void:
	bad += int(not ok)
	print("%s %s%s" % ["ok  " if ok else "FAIL", what, "（%s）" % note if note != "" else ""])


func _ready() -> void:
	var only := ""                          # 加 -- plains 或 -- hills 只跑那種場地的版型
	for a in OS.get_cmdline_user_args():
		if BattleTerrain.TYPE_KEYS.has(a):
			only = a
	if only == "":
		_picks()
		_men()
		await _physics()
	for type in FieldLayout.ALL:
		if only == "" or only == BattleTerrain.TYPE_KEYS[type]:
			for d in FieldLayout.options(type):
				_layout(type, d)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--map="):
			_maps(a.get_slice("=", 1))
	print("PASS" if bad == 0 else "FAIL %d" % bad)
	get_tree().quit(int(bad > 0))


func _make(type: int, id: String, ground: String, sd: int, size: int) -> BattleTerrain:
	var s := BattleSetup.new()
	s.layout = id
	s.ground = ground
	s.seed_value = sd
	s.map_size = size
	var t := BattleTerrain.new()
	t.terrain_type = type
	t.size_m = size
	t.seed_value = sd
	t.field = FieldLayout.create(type, s)
	t.build()
	return t


func _picks() -> void:
	for type in FieldLayout.ALL:
		var n := {-1: 0, 0: 0, 1: 0}
		var ids := {}
		for i in 8000:
			var p := FieldLayout.pick(type, "auto", "auto", i)
			n[p["ground"]] += 1
			ids[p["id"]] = ids.get(p["id"], 0) + 1
		chk("%s：一半公平、兩方有利各四分之一，版型平均" % BattleTerrain.TYPE_NAMES[type], absi(n[-1] - 4000) < 250 and absi(n[0] - 2000) < 200 and absi(n[1] - 2000) < 200
			and ids.size() == 4 and ids.values().min() > 1800, "%s %s" % [n, ids])
		for k in 3:
			var want: String = FieldLayout.GROUNDS[k + 1]
			chk("指定「%s」" % FieldLayout.GROUND_NAMES[k + 1], range(200).all(func(i): return FieldLayout.pick(type, "auto", want, i)["ground"] == k - 1))
	chk("舊地形、沒有版型的場地不受影響", FieldLayout.pick(1, "classic", "auto", 1).is_empty() and FieldLayout.pick(BattleTerrain.Type.RIVER, "auto", "auto", 1).is_empty()
		and BattleSetup.from_dict({}).layout == "classic")


func _men() -> void:
	var good := true
	for c in [[600, 300, 600, [400, 200]], [1000, 1000, 2000, [1000, 1000]], [1900, 100, 1000, [950, 50]], [500, 200, 1000, [500, 200]], [2000, 30, 200, [180, 20]], [5, 900, 200, [5, 195]]]:
		good = good and BattleSetup.field_caps(c[0], c[1], c[2]) == c[3]
	chk("上場人數照兵力比例分", good)
	good = true
	for cap in BattleSetup.FIELD_OPTIONS:
		for n in [[90, 40], [640, 1210], [1000, 1000]]:
			var s := BattleSetup.new()
			s.apply_nation(0, "a", n[0])
			s.apply_nation(1, "b:guhong", n[1])
			s.armies[1].push_front({"unit": 2, "loadout": LordDefs.config_id("b_xiedong"), "count": 1})
			var f := BattleSetup.from_dict(s.fielded(cap).to_dict())
			good = good and f.total() == mini(cap, s.total())
			for t in 2:
				var sum := func(rows: Array) -> Dictionary:
					var d := {}
					for r in rows:
						d[r["loadout"]] = d.get(r["loadout"], 0) + int(r["count"])
					return d
				good = good and sum.call(f.all_rows(t)) == sum.call(s.armies[t])
			good = good and f.armies[1].any(func(r): return LordDefs.is_lord(r["loadout"]))
	chk("拆開前後每種兵人數一樣、領主先上場、存成設定檔再讀也一樣", good)
	var sizes := [50, 120, 300, 301, 600, 601, 1000].map(func(n):
		var s := BattleSetup.new()
		s.apply_preset(0, n)
		return s.resolved_map_size())
	chk("地圖大小看場上人數", sizes == [160, 240, 320, 480, 480, 640, 640], str(sizes))


func _layout(type: int, d: Dictionary) -> void:
	var worst := 0.0
	var near := 0.0
	var steep := 0.0
	var fails: Array[String] = []
	var ms := {}
	var trees := {}
	for size in [160, 240, 320, 480, 640]:
		for g in (["even"] if d["ground"] == "even" else (["blue", "red"] if d["ground"] == "favour" else ["even", "blue", "red"])):
			for sd in [1, 2, 3] if size <= 320 else [4]:
				var t0 := Time.get_ticks_msec()
				var t := _make(type, d["id"], g, sd, size)
				ms[size] = maxi(ms.get(size, 0), Time.get_ticks_msec() - t0)
				trees[size] = t.trees_node.multimesh.instance_count
				var at := "%d m %s 種子 %d" % [size, g, sd]
				var f := t.field
				for ob in t.obstacles:
					if f.keep_clear(ob.x, ob.y):
						fails.append(at + " 空地有障礙")
				var lim := int(size * 0.4)
				var n := 0
				var hard := 0
				for x in range(-lim, lim, 4):
					for z in range(-lim, lim, 4):
						var nr := t.get_normal(x, z)
						var gr := Vector2(nr.x, nr.z).length() / nr.y
						worst = maxf(worst, gr)
						if f.keep_clear(x, z):
							near = maxf(near, gr)
							n += 1
							hard += int(gr > 0.25)
				steep = maxf(steep, float(hard) / n)
				if not _reach(t):
					fails.append(at + " 走不到對面")
				if f.ground != FieldLayout.EVEN:
					var side := 1.0 if f.ground == FieldLayout.RED else -1.0
					if d["ground"] == "favour":                 # 山脊、緩坡：自己陣地到中線這一段比對面高
						var h := 0.0
						for z in range(-int(f.open), int(f.open), 4):
							for x in range(0, int(f.front * 1.3), 4):
								h += t.get_height(x * side, z) - t.get_height(-x * side, z)
						if h <= 0.0:
							fails.append(at + " 有利的一方沒有比較高")
					for p in f.hill_tops():                     # 山丘：靠自己這邊，而且比對稱的那一點高
						if p.x * side <= 0.0 or t.get_height(p.x, p.y) < t.get_height(-p.x, p.y) + 0.8:
							fails.append(at + " 山丘沒有偏向有利的一方")
					for w in f.woods:
						if w.x * side <= 0.0:
							fails.append(at + " 樹林沒有在有利的一方")
				t.free()
	chk("%s・%s" % [BattleTerrain.TYPE_NAMES[type], d["name"]], fails.is_empty() and worst < 0.8 and near < 0.62 and steep < 0.25,
		"最陡 %.2f、交戰區最陡 %.2f、交戰區坡度超過 0.25 的最多 %d%%、生成毫秒 %s、樹 %s %s" % [worst, near, roundi(steep * 100), ms, trees, fails.slice(0, 4)])


## 2 公尺一格，從藍軍陣地走到紅軍陣地
func _reach(t: BattleTerrain) -> bool:
	var n := t.size_m / 2
	var shut := PackedByteArray()
	shut.resize(n * n)
	for ob in t.obstacles:
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				var c := Vector2i(int((ob.x + t.size_m * 0.5) / 2) + dx, int((ob.y + t.size_m * 0.5) / 2) + dz)
				var p := Vector2(c) * 2.0 + Vector2.ONE - Vector2.ONE * t.size_m * 0.5
				if c.x >= 0 and c.y >= 0 and c.x < n and c.y < n and p.distance_to(Vector2(ob.x, ob.y)) < ob.z + 0.5:
					shut[c.y * n + c.x] = 1
	var from := Vector2i(n / 2 - int(t.field.front / 2), n / 2)
	var to := Vector2i(n / 2 + int(t.field.front / 2), n / 2)
	var todo := [from]
	shut[from.y * n + from.x] = 1
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if c == to:
			return true
		for s in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0)]:
			var q: Vector2i = c + s
			if q.x > 0 and q.y > 0 and q.x < n and q.y < n and shut[q.y * n + q.x] == 0:
				shut[q.y * n + q.x] = 1
				todo.append(q)
	return false


## 玩家踩的碰撞地面要跟士兵用的高度一樣（大地圖 2 公尺取樣）
func _physics() -> void:
	var t := _make(BattleTerrain.Type.HILLS, "valley", "red", 7, 640)
	add_child(t)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var worst := 0.0
	var n := 0
	for i in 200:
		var p := Vector2(randf_range(-200, 200), randf_range(-200, 200))
		var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 200, p.y), Vector3(p.x, -50, p.y))
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty() and hit["collider"].name == "TerrainBody":
			n += 1
			worst = maxf(worst, absf(hit["position"].y - t.get_height(p.x, p.y)))
	chk("玩家踩的地面跟士兵的一樣高", n > 150 and worst < 0.15, "%d 點，最多差 %.3f 公尺" % [n, worst])
	t.free()


func _maps(dir: String) -> void:
	for type in FieldLayout.ALL:
		for d in FieldLayout.options(type):
			for g in (["even"] if d["ground"] == "even" else (["red"] if d["ground"] == "favour" else ["even", "red"])):
				var t := _make(type, d["id"], g, 5, 320)
				var img := Image.create(320, 320, false, Image.FORMAT_RGB8)
				for z in 320:
					for x in 320:
						var w := Vector2(x - 160, z - 160)
						var nr := t.get_normal(w.x, w.y)
						var h := t.get_height(w.x, w.y)
						var c := Color(0.36, 0.48, 0.26).lerp(Color(0.86, 0.78, 0.55), clampf((h + 2.0) / 14.0, 0, 1)) * (0.45 + 0.75 * clampf(nr.dot(Vector3(-0.6, 0.6, -0.5).normalized()) * 1.2, 0, 1))
						if fposmod(h, 2.0) < 0.12:
							c = c.darkened(0.25)
						if absf(w.y) < 40 and absf(absf(w.x) - 48) < 8:
							c = Color(0.25, 0.45, 0.95) if w.x < 0 else Color(0.9, 0.25, 0.2)
						img.set_pixel(x, z, c)
				for ob in t.obstacles:
					img.fill_rect(Rect2i(int(ob.x) + 159, int(ob.y) + 159, 3, 3), Color(0.1, 0.25, 0.1) if ob.z == 0.6 else Color(0.3, 0.3, 0.3))
				img.save_png("%s/%s_%s_%s.png" % [dir, BattleTerrain.TYPE_KEYS[type], d["id"], g])
				t.free()
