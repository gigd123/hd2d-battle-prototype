class_name TownBuilder
extends RefCounted
## 把格局資料（TownLayouts）蓋成場景：每筆建築做成一個節點，圍籬每條一個。只在進場時跑一次。

static var PARTS := {"a": TownPartsA, "b": TownPartsB, "c": TownPartsC, "d": TownPartsD, "e": TownPartsE,
	"n": TownPartsN, "o": TownPartsO, "f": TownPartsF, "m": TownPartsM}           # 國家零件；新國家加一筆

static var tribe := ""                   # 蠻族據點掛哪個部落的旗（TribeFlags 的 id）；空的或不是這個文化群 = 第一個部落


static func tribe_of(lay: Dictionary) -> String:
	if not lay.has("culture"):
		return ""
	return tribe if TribeFlags.TRIBES.has(tribe) and TribeFlags.TRIBES[tribe]["culture"] == lay["culture"] else TribeFlags.first_of(lay["culture"])


static func _kit(lay: Dictionary, n: int) -> TownKit:
	var k := TownKit.new()
	k.rng.seed = hash([lay["id"], n])
	if lay.has("culture"):
		# 旗色是給不受光的介面用的；陽光下的布要暗一截才是同一個顏色
		k.tribe = TribeFlags.TRIBES[tribe_of(lay)].duplicate()
		for c in ["base", "edge", "ink"]:
			k.tribe[c] = (k.tribe[c] as Color).lerp((k.tribe[c] as Color).srgb_to_linear(), 0.8 if c != "ink" else 0.4)
	return k


static func build(lay: Dictionary, terrain: TownTerrain) -> Node3D:
	var root := Node3D.new()
	root.name = "Buildings"
	var n := 0
	for w: Array in lay["walls"]:
		var a := TownLayouts.at(lay, w[0])
		var b := TownLayouts.at(lay, w[1])
		var o: Dictionary = (w[2] as Dictionary).duplicate() if w.size() > 2 else {}
		o.merge(lay.get("wall_opt", {}))
		o["ln"] = a.distance_to(b) + 0.4
		o["h"] = o.get("h", lay["wall_h"])
		if o.has("gap_plan"):
			var mid: float = ((w[0] as Vector2).x + (w[1] as Vector2).x) * 0.5
			o["rail_gap"] = Vector2(o["gap_plan"][0] - mid, o["gap_plan"][1] - mid) * float(lay["scale"])
		if o.has("climb"):
			var ha := terrain.get_height(a.x, a.z)
			var hb := terrain.get_height(b.x, b.z)
			o["y"] = minf(ha, hb) - 0.8
			o["h"] = float(o["h"]) + absf(ha - hb) * 0.5 + 0.8
		n += 1
		root.add_child(_part(lay, terrain, "wall", (a + b) * 0.5, rad_to_deg(atan2(a.z - b.z, b.x - a.x)), o, n))
	for p: Array in lay["parts_list"]:
		var o: Dictionary = (p[4] as Dictionary).duplicate()
		var at := TownLayouts.plan(lay, Vector2(p[1], p[2]))
		if o.has("along_wall"):
			# 貼著城牆內側：離城牆中線 = 牆半厚＋樓梯半寬
			at.z = TownLayouts.plan(lay, Vector2(0, o["along_wall"])).z + 1.4 + float(o["w"]) * 0.5
		if p[0] == "wall_stairs":
			o["h"] = lay["wall_h"]
		n += 1
		root.add_child(_part(lay, terrain, p[0], TownLayouts.place(lay, at), TownLayouts.turn(lay, float(p[3])), o, n))
	for f: Array in lay["fences"]:
		n += 1
		root.add_child(_fence(lay, terrain, f, n))
	return root


static func _part(lay: Dictionary, terrain: TownTerrain, id: String, at: Vector3, deg: float, o: Dictionary, n: int) -> Node3D:
	var k := _kit(lay, n)
	# y：指定底面高度（平台邊緣、跨水的橋，那裡的地面高度不準）
	at.y = o["y"] if o.has("y") else terrain.get_height(at.x, at.z)
	var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(deg)), at)
	if id == "field":
		o["ground"] = func(x: float, z: float) -> float:
			var w := xf * Vector3(x, 0, z)
			return terrain.get_height(w.x, w.z) - at.y
	(PARTS[lay["parts"]] as GDScript).call("build", id, k, o)
	var node := k.commit(id)
	node.transform = xf
	return node


static func _fence(lay: Dictionary, terrain: TownTerrain, f: Array, n: int) -> Node3D:
	var k := _kit(lay, n)
	var pts: Array = f[1]
	var org := TownLayouts.at(lay, pts[0])
	for i in pts.size() - 1:
		var a := TownLayouts.at(lay, pts[i]) - org
		var b := TownLayouts.at(lay, pts[i + 1]) - org
		# 長的切成幾段，跟著地面起伏
		var m := maxi(ceili(a.distance_to(b) / 4.0), 1)
		for j in m:
			var p := a.lerp(b, float(j) / m)
			var q := a.lerp(b, float(j + 1) / m)
			k.push_at((p + q) * 0.5, rad_to_deg(atan2(p.z - q.z, q.x - p.x)))
			(PARTS[lay["parts"]] as GDScript).call("build", "fence", k, {"kind": f[0], "ln": p.distance_to(q),
				"ya": terrain.get_height(p.x + org.x, p.z + org.z), "yb": terrain.get_height(q.x + org.x, q.z + org.z)})
			k.pop()
	var node := k.commit("fence")
	node.position = org
	return node
