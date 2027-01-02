extends Node
## 換裝外觀的檢查：godot --headless --path . res://scenes/wear_check.tscn
## 每國商店賣的、士兵身上掉的盔甲都有圖；11 位夥伴與玩家每一種裝備階段換上盔甲都合成得出來、會用到的動作都有圖。
## 後面加 -- --o=/tmp/wear.png 另外存一張總表（每列一個人，由左到右換不同國家的裝備）。結尾 PASS／FAIL。

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[wear] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var art := BakedSpriteSet.get_set(WearSet.ART, true)
	var bad := []
	var n := 0
	for l in UnitDefs.count():
		for id: String in WorldLoot.kit(UnitDefs.get_def(l)):
			if not id.begins_with("armor:") or not WorldGear.slot(id) in ["head", "body"]:
				continue
			n += 1
			var want := "%s_%s_%s" % ["helm" if WorldGear.slot(id) == "head" else "body", WearSet.style(id), id.get_slice(":", 1)]
			if ArmorStyles.has(WearSet.style(id), id.get_slice(":", 3)):
				want = ArmorStyles.layer(want.get_slice("_", 0), WearSet.style(id), id.get_slice(":", 3))
			elif want in ["body_a_cloth", "body_b_cloth", "body_d_cloth", "helm_a_thin_cap", "helm_b_thin_cap", "body_e_light_rider", "body_a_squire_coat", "body_b_shanwen", "body_b_elite_shanwen", "body_e_steel_heavy_plate", "body_a_light_mail", "helm_a_light_helm", "helm_b_light_helm", "helm_c_light_helm", "helm_d_light_helm", "body_d_guard_mail", "helm_d_great_helm", "body_e_light_steel_mail", "body_e_royal_guard", "helm_e_light_helm", "body_c_hide_chest", "helm_c_thick_hood", "helm_d_thick_hood"]:      # 圖是改名前烘的
				want = {"body_a_cloth": "body_a_none", "body_b_cloth": "body_b_none", "body_d_cloth": "body_d_none", "helm_a_thin_cap": "helm_a_leather_cap", "helm_b_thin_cap": "helm_b_leather_cap", "body_e_light_rider": "body_e_mail", "body_a_squire_coat": "body_a_mail", "body_b_shanwen": "body_b_mail", "body_b_elite_shanwen": "body_b_brigandine", "body_e_steel_heavy_plate": "body_e_heavy_plate", "body_a_light_mail": "body_a_mail", "helm_a_light_helm": "helm_a_helmet", "helm_b_light_helm": "helm_b_helmet", "helm_c_light_helm": "helm_c_helmet", "helm_d_light_helm": "helm_d_helmet", "body_d_guard_mail": "body_d_plate", "helm_d_great_helm": "helm_d_helmet", "body_e_light_steel_mail": "body_e_steel_mail", "body_e_royal_guard": "body_e_plate", "helm_e_light_helm": "helm_e_helmet", "body_c_hide_chest": "body_c_gambeson", "helm_c_thick_hood": "helm_c_leather_cap", "helm_d_thick_hood": "helm_d_leather_cap"}[want]
			var got := WearSet.layer_of(want.get_slice("_", 0), id)
			if not art.has_layer(got) or (got != want and id.get_slice(":", 2) != ""):
				bad.append([id, got, UnitDefs.get_def(l)["id"]])
	chk("士兵身上的盔甲、頭盔每一件都有自己那一國的圖", bad.is_empty() and n > 100, "%d 件 %s" % [n, str(bad)])
	# Leo 2026-12-31：外觀或減傷不同的，名字就要不同
	bad = []
	var names := {}
	for l in UnitDefs.count():
		var d := UnitDefs.get_def(l)
		for id: String in WorldLoot.kit(d):
			if id.begins_with("armor:"):
				var a: Array = [WorldLoot.info(id)["reduce"], id]
				if names.get_or_add(WorldLoot.title(id), a) != a:
					bad.append([WorldLoot.title(id), id, names[WorldLoot.title(id)]])
	chk("盔甲同名的減傷與外觀都一樣", bad.is_empty() and names.has("瓦爾德馬克板甲") and names.has("艾森哈特王室衛士甲") and names.has("瓦爾德馬克重裝板甲") and names.has("艾森哈特重裝板甲"), "%d 種 %s" % [names.size(), str(bad)])
	print("  ", "、".join(names.keys()))
	bad = []
	for nation: String in WearSet.NATIONS:
		if not art.has_layer("body_%s_none" % nation):
			bad.append(nation)
	chk("沒穿盔甲時各國都有便服", bad.is_empty(), str(bad))
	# 夥伴
	GameConfig.hd_scene = true
	var w := WorldState.new_game()
	var t0 := Time.get_ticks_usec()
	n = 0
	for d in WorldCompanions.ROSTER:
		for s in d["stages"]:
			for wear: Dictionary in [{"body": "armor:plate:a"}, {"head": "armor:helmet:b"}, {"body": "armor:brigandine:c", "head": "armor:great_helm:c"}]:
				var cs := CharacterStats.from_profile("")
				cs.level = s[0]
				w.mates["on"] = {d["id"]: {"st": cs, "hurt": 0.0, "wear": wear}}
				WorldCompanions.sync(w)
				WorldCompanions.arm()
				for l in range(UnitDefs.base_count(), UnitDefs.count()):
					n += 1
					var look := "look_" + str(UnitDefs.get_def(l)["look"])
					var bs := BakedSpriteSet.get_set(look, true)
					if bs == null or not bs.set_name.begins_with(BakedSpriteSet.WEAR):
						bad.append(look)
						continue
					var a := SoldierArt.for_loadout(l)
					var acts := a.actions.keys()
					if a.hd == null or not acts.has("attack") or _holes(bs):
						bad.append([look, acts, a.hd != null, _holes(bs)])
	chk("夥伴每個階段換上盔甲都合成得出來", bad.is_empty() and n > 60, "%d 種配置，排圖平均 %.0f 毫秒 %s" % [n, (Time.get_ticks_usec() - t0) / 1000.0 / n, str(bad.slice(0, 5))])
	# 玩家
	var name := WearSet.name_of("player", "armor:plate:a", "armor:helmet:a", "a", "player")
	t0 = Time.get_ticks_usec()
	var bs := BakedSpriteSet.get_set(name, true)
	var img := bs.decode_hd("body", false)
	chk("玩家的一身", img != null and bs.decode_hd("body", true) != null and bs.actions.keys().all(func(act): return bs.hd_has("body", act) or "pavise" in act),
		"%d×%d，解圖加合成 %.0f 毫秒（顏色＋法線，單核）" % [img.get_width(), img.get_height(), (Time.get_ticks_usec() - t0) / 1000.0])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--o="):
			_sheet(a.substr(4))
	print("[wear] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)


## 士兵會用到的動作有沒有哪一格是空的
func _holes(bs: BakedSpriteSet) -> bool:
	for act in ["idle", "walk", "run", "death", "attack_a", "thrust", "bow_shoot", "xbow_shoot", "ride_idle", "ride_attack_a", "ride_bow", "warcry", "fall_getup"]:
		var row := int(bs.actions[act]["row"])
		for i in range(row * 8, (row + int(bs.actions[act]["frames"])) * 8):
			if (bs.hd_cells("body")[i] as Array).is_empty():
				return true
	return false


const SHEET := [["", ""], ["gambeson:a", "leather_cap:a"], ["plate:a", "helmet:a"], ["plate:a", "great_helm:a"], ["shanwen:b", "helmet:b"], ["elite_shanwen:b", "great_helm:b"],
	["gambeson:c", "leather_cap:c"], ["mail:c", "helmet:c"], ["brigandine:c", "great_helm:c"], ["mail:d", "helmet:d"], ["plate:d", ""], ["steel_mail:e", "helmet:e"], ["plate:e", "great_helm:e"], ["steel_plate:e", "steel_great_helm:e"]]


func _sheet(path: String) -> void:
	var who := ["player"] + WorldCompanions.ROSTER.map(func(d): return d["id"])
	var cell := Vector2i(74, 92)
	var out := Image.create_empty(cell.x * SHEET.size(), cell.y * who.size(), false, Image.FORMAT_RGBA8)
	out.fill(Color(0.42, 0.47, 0.36))
	for y in who.size():
		for x in SHEET.size():
			var ids: Array = SHEET[x].map(func(k): return "armor:" + k if k != "" else "")
			var home: String = "a" if who[y] == "player" else str(WorldCompanions.def(who[y])["nation"])
			var bs := BakedSpriteSet.get_set(WearSet.name_of(who[y], ids[0], ids[1], home, "player"), true)
			var img := bs.hd_image("body")
			var c: Array = bs.hd_cells("body")[1 if x % 2 == 0 else 7]
			var part := img.get_region(Rect2i(int(c[0]), int(c[1]), int(c[2]), int(c[3])))
			for py in part.get_height():              # 透明度 191 = 陣營色
				for px in part.get_width():
					var q := part.get_pixel(px, py)
					if q.a > 0.5 and q.a < 0.9:
						part.set_pixel(px, py, Color(q.r * 0.35, q.g * 0.55, q.b, 1.0))
			out.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(x * cell.x + cell.x / 2 + int(c[4]), (y + 1) * cell.y - 8 + int(c[5])))
			bs.drop_hd_image("body")
	out.save_png(path)
