extends Node
## 模組據點的格局檢查（只算資料，幾秒跑完）：建築有沒有疊在一起、插進城牆、擋住城門內空地，攻城面合不合理。
## godot --headless --path . res://scenes/recipe_check.tscn（加 -- 編號 只看那幾座；加 --map=資料夾 另外輸出平面圖）


func _ready() -> void:
	var bad := 0
	for id: String in TownLayouts.RECIPES + TownLayouts.VARIANTS:
		var args := Array(OS.get_cmdline_user_args())
		if args.any(func(a: String) -> bool: return TownLayouts.FILES.has(a)) and not args.has(id):
			continue
		var r := TownLayouts.recipe(id) if id in TownLayouts.RECIPES else {}
		var l := TownLayouts.layout(id)
		var out := TownCompose.problems(l, r)
		var s := SiegeLayout.of(id)
		if s != null:
			out.append_array(s.problems())
			print("%s %s：建築道具 %d、雲梯 %s、坡道 %s、牆高 %.1f m、正面 %.0f m" % [id, l["name"], l["parts_list"].size(), s.ladder_z, s.ramp_z, s.wall_h, s.wall_ends.y - s.wall_ends.x])
		else:
			print("%s %s：建築道具 %d" % [id, l["name"], l["parts_list"].size()])
		for p in out:
			print("  不對：", p)
		bad += out.size()
		for a in args:
			if a.begins_with("--map="):
				_draw_plan(l, r, a.get_slice("=", 1).path_join(id + ".svg"))
	print("PASS" if bad == 0 else "FAIL（%d 項）" % bad)
	get_tree().quit(0 if bad == 0 else 1)


## 平面圖（SVG）：北在上，淡色 = 路面，方塊 = 佔地，粗線 = 城牆，紅框 = 城門內空地
func _draw_plan(l: Dictionary, r: Dictionary, path: String) -> void:
	var hf := float(l["map"]) * 0.5
	const COL := {"dirt": "#c9a27a", "pave": "#b9b5aa", "soil": "#8a6340", "straw": "#dcc67a", "grass": "#a9c27a"}
	var pts := func(a: Array) -> String: return " ".join(a.map(func(p: Vector2) -> String: return "%.1f,%.1f" % [p.x, p.y]))
	var s := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="%.0f %.0f %.0f %.0f" width="900" height="900"><rect x="-200" y="-200" width="400" height="400" fill="#a9c27a"/>' % [-hf, -hf, hf * 2, hf * 2]
	for e: Array in l["paint"]:
		if e[1] == "poly":
			s += '<polygon points="%s" fill="%s" opacity="%.2f"/>' % [pts.call(e[2]), COL[e[0]], e[3] if e.size() > 3 else 1.0]
		else:
			s += '<polyline points="%s" fill="none" stroke="%s" stroke-width="%.1f"/>' % [pts.call(e[3]), COL[e[0]], e[2]]
	if l.has("stream"):
		s += '<polyline points="%s" fill="none" stroke="#5d8fb5" stroke-width="%.1f"/>' % [pts.call(l["stream"]["pts"]), l["stream"]["w"]]
	for w: Dictionary in l.get("waters", []):
		s += '<polygon points="%s" fill="%s"/>' % [pts.call(w["poly"]), "#cfe3ee" if w.get("ice", false) else "#5d8fb5"]
	for t: Array in l.get("terraces", []):
		s += '<polygon points="%s" fill="#d8cfae" stroke="#7a6a4a" stroke-width="1"/>' % pts.call(t[0])
	for f: Array in l["feet"]:
		var c: Vector2 = f[1]
		s += '<polygon points="%s" fill="#8c5a44" stroke="#432" stroke-width="0.3"/>' % pts.call([c - f[2] - f[3], c + f[2] - f[3], c + f[2] + f[3], c - f[2] + f[3]])
	for w: Array in l["walls"]:
		s += '<polyline points="%s" stroke="#444" stroke-width="2.6"/>' % pts.call([w[0], w[1]])
	for p: Array in l["parts_list"]:
		if p[0] in ["tower", "bastion", "gate"]:
			s += '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#333"/>' % [p[1], p[2], (p[4] as Dictionary).get("r", 3.0)]
		elif not (p[4] as Dictionary).has("d"):
			s += '<circle cx="%.1f" cy="%.1f" r="0.7" fill="#6a4a2a"/>' % [p[1], p[2]]
	if r.has("ring"):
		var yd: float = r.get("yard", 34.0)
		s += '<rect x="%.1f" y="%.1f" width="26" height="%.1f" fill="none" stroke="#c33" stroke-width="0.4"/>' % [float(r.get("gate", 0.0)) - 13.0, r["ring"][0].y - yd, yd]
	for t: Array in l["trees"]:
		s += '<circle cx="%.1f" cy="%.1f" r="1.6" fill="#3f6b35" opacity="0.7"/>' % [t[0], t[1]]
	for p: Array in l["places"]:
		s += '<text x="%.1f" y="%.1f" font-size="2.6" text-anchor="middle" font-family="sans-serif">%s</text>' % [p[1], p[2], p[0]]
	FileAccess.open(path, FileAccess.WRITE).store_string(s + "</svg>")
