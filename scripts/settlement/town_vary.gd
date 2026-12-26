class_name TownVary
extends RefCounted
## 同一個村莊模板變出好幾座村莊：翻面、換擺設、換周圍環境，房屋與道路的骨架不變，所以村莊戰的路線也跟著沿用。
## 變化寫在 town_variants.gd（const V），展開後跟手寫格局、配方是同一種 LAYOUT 字典。
##
##   base   用哪個模板（配方或手寫格局的編號）；name、note 自己的名稱與說明
##   flip   "x" 東西對調、"y" 南北對調、"xy" 兩個都換（不寫 = 照模板）
##   swap   {模板 mods 的第幾項: 新的模組，或 null = 拿掉}（只有配方模板能用；座標照模板，還沒翻面）
##   without 模板裡這幾種東西整個不要（例如 ["waters"]）
##   drop   [[x, y, 半徑]…]：模板裡這幾塊的零件、圍籬、田、樹整個拿掉（公尺，照模板；手寫格局用這個換擺設）
##   unpaint 模板 paint 的第幾項不要（例如河拿掉以後的河岸）
##   env    周圍環境套組，見 town_env.gd
##   其他欄位跟配方一樣（mods、streets、waters、woods、slopes、forest、stream、look、people…），座標是翻面之後的公尺：
##   清單類加在模板後面，單一的設定（TownCompose.PASS、spawn、face、raid）蓋掉模板的

const LISTS := ["parts_list", "fences", "trees", "paint", "places", "people", "horses", "feet"]


static func expand(id: String, v: Dictionary) -> Dictionary:
	var b: String = v["base"]
	var lay: Dictionary
	if b in TownLayouts.RECIPES:
		var r := TownLayouts.recipe(b).duplicate(true)
		r["id"] = id                          # 換亂數種子：同樣的位置，房子的外型不同
		var gone: Array = []
		for i: int in v.get("swap", {}):
			if v["swap"][i] == null:
				gone.append(r["mods"][i])
			else:
				r["mods"][i] = v["swap"][i]
		for m: Array in gone:
			r["mods"].erase(m)
		lay = TownCompose.expand(r)
	else:
		lay = TownLayouts.layout(b).duplicate(true)
	for k: String in v.get("without", []):
		lay.erase(k)
	var gone_paint: Array = v.get("unpaint", []).map(func(i: int) -> Array: return lay["paint"][i])
	lay["paint"] = (lay["paint"] as Array).filter(func(e: Array) -> bool: return not gone_paint.has(e))
	_move(lay, String(v.get("flip", "")))
	for q: Array in v.get("drop", []):
		var m := Vector2(-1.0 if "x" in v.get("flip", "") else 1.0, -1.0 if "y" in v.get("flip", "") else 1.0)
		_drop(lay, Vector2(q[0], q[1]) * m, q[2])
	lay["id"] = id
	lay["name"] = v["name"]
	# 周圍環境當成一份小配方展開，再併進來
	var e := v.duplicate(true)
	e.merge({"id": id + "_env", "kind": lay["kind"], "nation": lay["nation"], "style": lay["parts"], "spawn": lay["spawn"], "mods": []})
	e.erase("woods")
	var add := TownCompose.expand(e)
	for k: String in LISTS:
		lay[k] = (lay.get(k, []) as Array) + (add[k] as Array)
	for k: String in TownCompose.PASS + ["raid", "face"]:
		if v.has(k):
			lay[k] = (lay.get(k, []) as Array) + (add[k] as Array) if k == "waters" else add[k]
	if v.has("spawn"):
		lay["spawn"] = add["spawn"]
		lay["horse"] = add["horse"]
	if v.has("woods"):
		var c := TownCompose.new()
		c.lay = lay
		c.feet = lay["feet"]
		c.rng.seed = hash(id)
		for w: Array in v["woods"]:
			c._wood(w)
	if v.has("env"):
		TownEnv.apply(lay, v["env"], v.get("flip", ""))
	return lay


## 拿掉中心落在圓裡的東西
static func _drop(l: Dictionary, p: Vector2, r: float) -> void:
	var mid := func(a: Array) -> bool:
		var s := Vector2.ZERO
		for q: Vector2 in a:
			s += q
		return p.distance_to(s / a.size()) >= r
	l["parts_list"] = l["parts_list"].filter(func(q: Array) -> bool: return q[0] == "ice" or p.distance_to(Vector2(q[1], q[2])) >= r)
	l["feet"] = l["feet"].filter(func(q: Array) -> bool: return p.distance_to(q[1]) >= r)
	l["trees"] = l["trees"].filter(func(q: Array) -> bool: return p.distance_to(Vector2(q[0], q[1])) >= r)
	l["horses"] = l["horses"].filter(func(q: Array) -> bool: return p.distance_to(Vector2(q[0], q[1])) >= r)
	l["places"] = l["places"].filter(func(q: Array) -> bool: return q[0] == "村口" or p.distance_to(Vector2(q[1], q[2])) >= r)
	l["fences"] = l["fences"].filter(func(q: Array) -> bool: return mid.call(q[1]))
	l["paint"] = l["paint"].filter(func(q: Array) -> bool: return q[1] == "line" or mid.call(q[2]))


## 把整份格局換成公尺（原點 = 據點中心），順便翻面
static func _move(l: Dictionary, flip: String) -> void:
	var s: float = l["scale"]
	var c: Vector2 = l["center"]
	var m := Vector2(-1.0 if "x" in flip else 1.0, -1.0 if "y" in flip else 1.0)
	var mirror := m.x * m.y < 0.0
	var at := func(p: Vector2) -> Vector2: return (p - c) * s * m
	var all := func(a: Array) -> Array: return a.map(at)
	# 正面朝向：0 度 = 南（sin, cos）；翻面後重新算
	var turn := func(deg: float) -> float:
		var a := deg_to_rad(deg)
		return rad_to_deg(atan2(sin(a) * m.x, cos(a) * m.y))
	l["scale"] = 1.0
	l["center"] = Vector2.ZERO
	for k: String in ["spawn", "horse"]:
		l[k] = at.call(l[k])
	l["face"] = (l["face"] as Vector2) * m
	for p: Array in l["parts_list"]:
		var q: Vector2 = at.call(Vector2(p[1], p[2]))
		p[1] = q.x
		p[2] = q.y
		p[3] = turn.call(float(p[3]))
		for k: String in ["pts", "poly"]:          # 木板道是零件自己的座標，冰面是格局座標
			if (p[4] as Dictionary).has(k):
				p[4] = (p[4] as Dictionary).duplicate()
				p[4][k] = all.call(p[4][k]) if k == "poly" else (p[4][k] as Array).map(func(t: Vector2) -> Vector2: return Vector2(-t.x if mirror else t.x, t.y))
	for h: Array in l["horses"]:
		var q: Vector2 = at.call(Vector2(h[0], h[1]))
		h[0] = q.x
		h[1] = q.y
		h[2] = turn.call(float(h[2]))
	for t: Array in l["trees"]:
		var q: Vector2 = at.call(Vector2(t[0], t[1]))
		t[0] = q.x
		t[1] = q.y
	for p: Array in l["places"]:
		var q: Vector2 = at.call(Vector2(p[1], p[2]))
		p[1] = q.x
		p[2] = q.y
	for f: Array in l["fences"]:
		f[1] = all.call(f[1])
	for p: Array in l["paint"]:
		var i := 3 if p[1] == "line" else 2
		p[i] = all.call(p[i])
	for p: Array in l["people"]:
		p[1] = all.call(p[1])
		if p.size() > 2:
			p[2] = (p[2] as Vector2) * m
	for w: Dictionary in l.get("waters", []):
		w["poly"] = all.call(w["poly"])
	if l.has("stream"):
		l["stream"]["pts"] = all.call(l["stream"]["pts"])
	for t: Array in l.get("terraces", []):
		t[0] = all.call(t[0])
	for t: Dictionary in l.get("slopes", []):
		t["dir"] = (t["dir"] as Vector2) * m
	for t: Array in l.get("berms", []):
		t[0] = all.call(t[0])
	for t: Array in l.get("hills", []):          # 世界座標，本來就是公尺
		t[0] = float(t[0]) * m.x
		t[1] = float(t[1]) * m.y
	if l.has("feet"):
		for f: Array in l["feet"]:
			f[1] = at.call(f[1])
			f[2] = (f[2] as Vector2) * m
			f[3] = (f[3] as Vector2) * m
	else:
		l["feet"] = []                       # 手寫格局沒有記佔地，用零件的寬深補上
		for p: Array in l["parts_list"]:
			var o: Dictionary = p[4]
			if o.has("w") and o.has("d"):
				var a := deg_to_rad(p[3])
				l["feet"].append([p[0], Vector2(p[1], p[2]), Vector2(cos(a), -sin(a)) * float(o["w"]) * 0.5, Vector2(sin(a), cos(a)) * float(o["d"]) * 0.5])
	if l.has("raid"):
		_move_raid(l["raid"], at, m)


static func _move_raid(r: Dictionary, at: Callable, m: Vector2) -> void:
	var c: Rect2 = r["clear"]                   # 世界座標
	r["clear"] = Rect2(c.position * m, c.size * m).abs()
	for ln: Dictionary in r["lanes"] + [r["cav_lane"]]:
		ln["from"] = at.call(ln["from"])
		ln["to"] = (ln["to"] as Array).map(at)
	for k: String in ["foot", "arc", "cav"]:
		for s: Array in r[k]:
			s[0] = at.call(s[0])
			s[1] = at.call(s[1])
	for k: String in ["sortie", "player"]:
		r[k] = (r[k] as Array).map(at)
