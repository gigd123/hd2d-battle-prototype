class_name RoomBuilder
extends RefCounted
## 把室內格局（RoomLayouts）蓋成場景。牆和掛在牆上的東西各自一個節點（名稱 wall_n／e／s／w），屋頂一個（roof），
## 讓 RoomScene 可以整面收起來；地上的家具合成一個網格。

static func _kit(r: Dictionary, n: int) -> TownKit:
	var k := TownKit.new()
	k.rng.seed = hash([r["id"], n])
	k.indoor = true
	return k


## 牆上某一點 → 房間座標：t = 沿牆位置（北、南牆是 x，東、西牆是 z）
static func on_wall(r: Dictionary, side: String, t: float) -> Transform3D:
	var w: float = r["w"] * 0.5
	var d: float = r["d"] * 0.5
	match side:
		"n":
			return Transform3D(Basis.IDENTITY, Vector3(t, 0, -d))
		"s":
			return Transform3D(Basis(Vector3.UP, PI), Vector3(t, 0, d))
		"w":
			return Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-w, 0, t))
	return Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(w, 0, t))


static func build(r: Dictionary, terrain: TownTerrain) -> Node3D:
	var root := Node3D.new()
	root.name = "Buildings"
	var own: GDScript = RoomParts.NATION[r["nation"]]
	var k := _kit(r, 0)
	RoomShell.floor_of(k, r)
	_add(root, k, "floor", false)
	for side: String in ["n", "e", "s", "w"]:
		k = _kit(r, side.unicode_at(0))
		k.push(on_wall(r, side, 0.0))
		Callable(own if "wall" in own.SHELL else RoomShell, "wall").call(k, r, side)
		k.pop()
		for e: Array in r.get("on_wall", []):
			if e[1] != side:
				continue
			var xf := on_wall(r, side, e[2])
			xf.origin.y = terrain.get_height(xf.origin.x + xf.basis.z.x * 0.3, xf.origin.z + xf.basis.z.z * 0.3) if not (e[3] as Dictionary).has("y") else 0.0
			k.push(xf)
			_part(r, e[0], k, e[3])
			k.pop()
		_add(root, k, "wall_" + side, true)
	k = _kit(r, 5)
	Callable(own if "roof" in own.SHELL else RoomShell, "roof").call(k, r)
	_add(root, k, "roof", false)
	k = _kit(r, 6)
	for z: float in (r["col_z"] if r.has("cols") else []):
		for x: float in [-float(r["col_x"]), float(r["col_x"])]:
			k.push_at(Vector3(x, terrain.get_height(x, z), z))
			RoomShell.column(k, r["cols"][0], r["cols"][1], RoomShell.PAL[r["nation"]])
			k.pop()
	for e: Array in r["parts_list"]:
		k.push_at(Vector3(e[1], terrain.get_height(e[1], e[2]), e[2]), e[3])
		_part(r, e[0], k, e[4] if e.size() > 4 else {})
		k.pop()
	_add(root, k, "furniture", true)
	return root


static func _part(r: Dictionary, id: String, k: TownKit, opt: Dictionary) -> void:
	var o := opt.duplicate()
	o["nat"] = r["nation"]
	RoomParts.build(id, k, o)


static func _add(root: Node3D, k: TownKit, nm: String, shadow: bool) -> void:
	var n := k.commit(nm)
	if not shadow:
		for m in n.find_children("*", "MeshInstance3D", false, false):
			(m as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(n)
