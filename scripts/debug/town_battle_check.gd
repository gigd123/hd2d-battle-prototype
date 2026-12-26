extends Node
## 據點裡找路與村莊戰佈陣的檢查（不開畫面）：
##   godot --headless --path . res://scenes/town_battle_check.tscn（加 -- 編號 只看那幾座）
## 每一座寫了 "raid" 的據點：集結點、路線、守軍位置都站得住人；任兩點之間查得到路，而且一路不穿過房子與圍籬；
## 屋頂擋得住箭、貼著牆外走的士兵不會被屋頂抬起來。結尾 PASS／FAIL。

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[town-battle] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	var n := 0
	var only := Array(OS.get_cmdline_user_args())
	for id: String in TownLayouts.FILES:
		if not only.is_empty() and not only.has(id):
			continue
		if BattleTownAI.has_raid(id) or BattleTownAI.has_streets(id):
			n += 1
			_check(id)
	chk("至少有一座能打村莊戰", n > 0)
	print("[town-battle] %s" % ("PASS" if ok else "FAIL"))
	get_tree().quit(0 if ok else 1)


func _check(id: String) -> void:
	var l := TownLayouts.layout(id)
	var lay := TownBattleTerrain.street_layout(l) if BattleTownAI.has_streets(id) else TownBattleTerrain.battle_layout(l)
	var t := TownBattleTerrain.new()
	t.setup_layout(lay)
	add_child(t)
	t.build()
	var h0 := t.heights.duplicate()
	var t0 := Time.get_ticks_msec()
	t.build_nav()
	t.raise_roofs()
	print("[town-battle] %s 找路地圖 %d ms" % [id, Time.get_ticks_msec() - t0])
	var nav := t.nav
	var raid: Dictionary = lay["raid"]
	var pts: Array = []                    # [名稱, 位置]
	for k in (raid["lanes"] as Array).size() + 1:
		var ln: Dictionary = raid["cav_lane"] if k == (raid["lanes"] as Array).size() else raid["lanes"][k]
		pts.append(["路線 %d 集結點" % k, ln["from"]])
		for q in (ln["to"] as Array).size():
			pts.append(["路線 %d 第 %d 點" % [k, q], ln["to"][q]])
	for key: String in ["foot", "arc", "cav"]:
		for q in (raid[key] as Array).size():
			pts.append(["%s %d" % [key, q], raid[key][q][0]])
	for k in 2:
		pts.append(["玩家 %d" % k, raid["player"][k]])
	var bad: Array[String] = []
	var w: Array[Vector2] = []
	for p: Array in pts:
		var c := TownLayouts.at(lay, p[1])
		var v := Vector2(c.x, c.z)
		if nav.snap(v).distance_to(v) > 0.01:
			bad.append(p[0])
		w.append(nav.snap(v))
	chk(id + " 每個位置都站得住人", bad.is_empty(), "、".join(bad))
	bad.clear()
	var us := 0
	var most := 0
	for a in w.size():
		for b in w.size():
			if a == b or nav.clear(nav.solid, w[a], w[b]):
				continue
			var t1 := Time.get_ticks_usec()
			var ln := _walk(nav, w[a], w[b])
			t1 = Time.get_ticks_usec() - t1
			us += t1
			most = maxi(most, t1)
			if ln < 0.0:
				bad.append("%s → %s" % [pts[a][0], pts[b][0]])
	chk(id + " 任兩點走得到，不穿過房子與圍籬", bad.is_empty(), "、".join(bad.slice(0, 5)))
	print("[town-battle] %s 查了 %d 條路，每條平均 %.2f ms（引擎查路）" % [id, nav.stat_paths, us / 1000.0 / maxi(nav.stat_paths, 1)])
	# 屋頂
	var up := 0
	var lifted := 0
	for k in t.heights.size():
		if t.heights[k] > h0[k] + 0.5:
			up += 1
	for z in nav.n:
		for x in nav.n:
			if nav.solid[z * nav.n + x] == 0:
				var i := z * t.samples + x
				if t.heights[i] > h0[i] + 0.01 or t.heights[i + 1] > h0[i + 1] + 0.01 or t.heights[i + t.samples] > h0[i + t.samples] + 0.01 or t.heights[i + t.samples + 1] > h0[i + t.samples + 1] + 0.01:
					lifted += 1
	chk(id + " 房子擋得住箭", up > 0, "%d 格" % up)
	chk(id + " 走得到的地方沒有被屋頂抬高", lifted == 0, "%d 格" % lifted)
	t.free()          # 一百多座一次檢查，馬上放掉，免得物理物件數超過上限


## 照士兵的走法一步一步走過去，回傳走了多遠；走不到或踩進障礙回傳 -1
func _walk(nav: TownNav, a: Vector2, b: Vector2) -> float:
	var route := nav._find(a, b)
	var p := a
	var ln := 0.0
	while ln < 600.0:
		var to := b if nav.clear(nav.solid, p, b) else nav._ahead(route, p)
		if to == Vector2.INF:
			return -1.0
		if not nav.clear(nav.solid, p, to):
			return -1.0
		ln += p.distance_to(to)
		p = to
		if p.distance_to(b) < 0.5:
			return ln
	return -1.0
