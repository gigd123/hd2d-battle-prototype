class_name MenuPages
extends RefCounted
## 初始選單與戰鬥中 Esc 選單共用的兩個頁面：「按鍵操作說明」與「測試功能」。
## 按鍵說明直接讀 InputMap（InputBindings.help_rows），之後改鍵也會跟著變。
## 測試功能都是開發用，不佔快捷鍵，只在這裡點選。


## 按鍵操作說明：四組分兩欄排
static func build_controls(parent: Control) -> void:
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 36)
	parent.add_child(cols)
	var left := VBoxContainer.new()
	var right := VBoxContainer.new()
	for c in [left, right]:
		c.add_theme_constant_override("separation", 4)
		c.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		cols.add_child(c)
	for gi in InputBindings.GROUPS.size():
		var g: String = InputBindings.GROUPS[gi]
		var col := left if gi == 0 else right
		var h := Label.new()
		h.text = g
		h.add_theme_font_size_override("font_size", 20)
		h.add_theme_color_override("font_color", Color(1.0, 0.88, 0.6))
		col.add_child(h)
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 16)
		grid.add_theme_constant_override("v_separation", 2)
		col.add_child(grid)
		for r in InputBindings.help_rows(g):
			var k := Label.new()
			k.text = r[0]
			k.custom_minimum_size = Vector2(92, 0)
			k.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
			grid.add_child(k)
			var d := Label.new()
			d.text = r[1]
			grid.add_child(d)
		if gi > 0:
			col.add_child(Control.new())   # 組與組之間空一點
	var note := Label.new()
	note.text = "盾牆只適用於有盾的步兵。按鍵之後會開放自訂，這裡顯示的是目前的配置。"
	note.modulate = Color(1, 1, 1, 0.6)
	note.add_theme_font_size_override("font_size", 14)
	parent.add_child(note)


## 音量設定：拉動時馬上生效，放開時存檔並放一聲試聽
static func build_sound(parent: Control) -> void:
	for bus in SoundSettings.BUSES:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		parent.add_child(row)
		var l := Label.new()
		l.text = SoundSettings.BUS_LABELS[bus]
		l.custom_minimum_size = Vector2(100, 0)
		row.add_child(l)
		var s := HSlider.new()
		s.max_value = 100.0
		s.step = 5.0
		s.value = SoundSettings.volume(bus) * 100.0
		s.custom_minimum_size = Vector2(260, 32)
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(s)
		var pct := Label.new()
		pct.text = "%d%%" % int(s.value)
		pct.custom_minimum_size = Vector2(56, 0)
		pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(pct)
		s.value_changed.connect(func(v: float) -> void:
			SoundSettings.set_volume(bus, v / 100.0)
			pct.text = "%d%%" % int(v))
		s.drag_ended.connect(func(_changed: bool) -> void:
			SoundSettings.save()
			SoundSettings.preview(bus))
		s.tree_exiting.connect(SoundSettings.save)     # 用鍵盤或點軌道調的也要記住


## 戰場人數：野戰一次最多幾人在場上（雙方合計），下一場開始生效
static func build_field_men(parent: Control) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	parent.add_child(row)
	var l := Label.new()
	l.text = "野戰上場人數（雙方合計）"
	row.add_child(l)
	var o := OptionButton.new()
	for n: int in BattleSetup.FIELD_OPTIONS:
		o.add_item(Lang.t("{0} 人", [n]))
	o.select(maxi(BattleSetup.FIELD_OPTIONS.find(GameConfig.field_men), 0))
	o.custom_minimum_size = Vector2(150, 0)
	o.item_selected.connect(func(i: int): GameConfig.set_field_men(BattleSetup.FIELD_OPTIONS[i]))
	row.add_child(o)
	var note := Label.new()
	note.text = "人數依兩軍兵力分配，多的人分批進場。電腦跑不順就調低，1500 人以上建議用好的電腦。\n下一場野戰開始生效；攻城和守城不受影響。"
	note.modulate = Color(1, 1, 1, 0.6)
	note.add_theme_font_size_override("font_size", 14)
	parent.add_child(note)


## 千人對千人測試場：看本機 FPS 用。trees = 樹放幾成
static func thousand(trees: float) -> BattleSetup:
	var s := BattleSetup.make_default()
	s.apply_nation(0, "a", 1000)
	s.apply_nation(1, "b", 1000)
	s.terrain_type = BattleTerrain.Type.HILLS
	s.layout = "valley"
	s.ground = "even"
	s.player_mounted = true
	s.player_respawn = true
	s.tree_share = trees
	return s


## 測試功能按鈕。bf = 戰場（初始選單時是 null，只列全域設定與攻城戰入口）。
## after(reloaded) 在每次點選後呼叫：reloaded = true 表示場景要切換了，選單應該關掉；否則重建頁面更新文字。
static func build_tests(parent: Control, bf: Battlefield, after: Callable) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	# 放不下就捲動（能打的城會越來越多）
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(grid)
	parent.add_child(sc)
	grid.minimum_size_changed.connect(func():
		sc.custom_minimum_size.y = minf(grid.get_combined_minimum_size().y, sc.get_viewport_rect().size.y - 250.0))
	var add := func(text: String, cb: Callable, enabled := true) -> void:
		var b := Button.new()
		b.text = text
		b.custom_minimum_size = Vector2(300, 38)
		b.disabled = not enabled
		b.pressed.connect(cb)
		grid.add_child(b)
	var run := func(id: String) -> void:
		var reloaded := false
		if bf:
			reloaded = bf.run_test(id)
		else:
			_apply_global(id)
		after.call(reloaded)

	add.call(Lang.t("方向數：{0}", [GameConfig.direction_mode_name()]), run.bind("directions"))
	add.call(Lang.t("除錯資訊（武器軌跡、小隊目標）：{0}", [_on_off(GameConfig.debug_draw)]), run.bind("debug_draw"))
	var has_cpp := ClassDB.class_exists("BattleSim")
	add.call(Lang.t("戰場運算：{0}", [("C++" if GameConfig.native_sim_enabled() else ("GDScript" if has_cpp else "GDScript（C++ 未載入）"))]),
		run.bind("sim_backend"), has_cpp)
	add.call(Lang.t("士兵畫面：{0}", [GameConfig.backend_name()]), run.bind("soldier_backend"))
	add.call(Lang.t("後製特效：{0}", [_on_off(GameConfig.postfx_enabled)]), run.bind("postfx"))
	add.call(Lang.t("看板模式：{0}", ["完全面向相機" if GameConfig.full_billboard else "Y 軸直立"]), run.bind("billboard"))
	add.call(Lang.t("畫面風格：{0}", [GameConfig.art_mode_name()]), run.bind("art"))
	add.call(Lang.t("光影畫質（新風格）：{0}", [GameConfig.LIGHT_NAMES[GameConfig.light_quality]]), run.bind("light"), GameConfig.art_mode == GameConfig.ArtMode.HD)
	add.call(Lang.t("士兵圖（新風格）：{0}", ["零件疊圖（省記憶體）" if GameConfig.unit_layers else "先合成（舊）"]), run.bind("unit_layers"), GameConfig.art_mode == GameConfig.ArtMode.HD)
	add.call(Lang.t("士兵自主反應（見箭舉盾、弓兵拔短刀）：{0}", [_on_off(GameConfig.reactions_enabled)]), run.bind("reactions"))
	add.call(Lang.t("馬匹獨立血量與落馬：{0}", [_on_off(GameConfig.horse_hp_enabled)]), run.bind("horse_hp"))
	add.call(Lang.t("盾牌耐久與破盾：{0}", [_on_off(GameConfig.shield_hp_enabled)]), run.bind("shield_hp"))
	add.call(Lang.t("平舉騎槍衝刺：{0}", [_on_off(GameConfig.couch_enabled)]), run.bind("couch"))
	add.call(Lang.t("弓術也加箭的飛行速度：{0}", [_on_off(CharacterStats.archery_arrow_speed)]), run.bind("archery_speed"))
	# 可以走進去的據點實景（TownLayouts.FILES，加一座城就多一個按鈕）
	TownScene.pick_rows(grid, 16, func(id: String):
		TownScene.enter(parent.get_tree(), id)
		after.call(true))
	if bf == null:
		for e: Array in [["千人對千人測試場（樹木正常）", 1.0], ["千人對千人測試場（樹木一半）", 0.5]]:
			add.call(e[0], func():
				GameConfig.setup = thousand(e[1])
				GameConfig.siege_mode = false
				GameConfig.parade = false
				GameConfig.from_menu = true
				GameConfig.hud_debug = true        # 左下角直接看 FPS
				after.call(true)
				parent.get_tree().change_scene_to_file("res://scenes/battlefield.tscn"))
		for k: Array in [["yard", "測試武器：打木人（不還手）"], ["fight", "測試武器：跟士兵實戰"]]:
			add.call(k[1], func():
				GameConfig.siege_mode = false
				GameConfig.parade = false
				GameConfig.weapon_test = k[0]
				after.call(true)
				parent.get_tree().change_scene_to_file("res://scenes/battlefield.tscn"))
		add.call("兵種閱兵場（各國所有兵種）", func():
			TroopParade.enter(parent.get_tree())
			after.call(true))
		add.call(Lang.t("攻城器械：{0}", [GameConfig.engine_kit_name(GameConfig.siege_engines)]), run.bind("siege_engines"))
		# 初始選單：直接進攻城戰（場地、英雄等在「戰鬥設定」裡選）
		for c: Array in SiegeLayout.choices():
			var row := HBoxContainer.new()
			grid.add_child(row)
			var t := Label.new()
			t.text = c[1]
			t.clip_text = true
			t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(t)
			for side in 2:
				var men: int = GameConfig.RAID_MEN[side] if BattleTownAI.has_raid(c[0]) else [400, 200][side]
				var b := Button.new()
				b.text = Lang.t("{0} {1} 人", [["攻方", "守方"][side], men])
				b.pressed.connect(func():
					GameConfig.siege_mode = true
					GameConfig.siege_id = c[0]
					GameConfig.siege_side = side
					after.call(true)
					parent.get_tree().change_scene_to_file("res://scenes/battlefield.tscn"))
				row.add_child(b)
			if BattleTownAI.has_streets(c[0]):
				for side in 2:
					add.call(Lang.t("{0}（只打街道戰）：{1} {2} 人", [c[1], ["攻方", "守方"][side], GameConfig.RAID_MEN[side]]), func():
						GameConfig.siege_mode = true
						GameConfig.siege_id = c[0]
						GameConfig.siege_side = side
						GameConfig.street_next = GameConfig.fresh_street()
						after.call(true)
						parent.get_tree().change_scene_to_file("res://scenes/battlefield.tscn"))
		return
	if bf.player and not bf.spectator:
		add.call(Lang.t("英雄{0}（{1}）：{2}", [HeroDefs.full_name(), HeroDefs.weapon()["name"], _on_off(bf.player.hero)]), run.bind("hero"))
	add.call("測試武器：打木人（不還手）", run.bind("weapon_yard"))
	add.call("測試武器：跟士兵實戰", run.bind("weapon_fight"))
	if bf.wtest:
		add.call("離開測試武器", run.bind("weapon_off"))
	add.call("離開閱兵場" if bf.parade and bf.wtest == null else "兵種閱兵場（各國所有兵種）", run.bind("parade"))
	add.call(Lang.t("下一個場地（目前：{0}）", [bf.terrain.type_name()]), run.bind("next_terrain"))
	add.call("隨機場地", run.bind("random_terrain"))
	add.call("重抽地形（場地不變）", run.bind("new_ground"))
	if GameConfig.siege_mode:
		add.call("切換到野戰", run.bind("siege"))
	for c: Array in SiegeLayout.choices():
		if not GameConfig.siege_mode or GameConfig.siege_id != c[0]:
			add.call(Lang.t("{0}：{1}", [c[2], c[1]]), run.bind("siege:" + str(c[0])))
		if BattleTownAI.has_streets(c[0]) and not GameConfig.street_mode():
			add.call(Lang.t("只打街道戰：{0}", [c[1]]), run.bind("streets:" + str(c[0])))
	if GameConfig.siege_mode and bf.siege_map:
		add.call(Lang.t("攻城器械：{0}（換一種會重開）", [GameConfig.engine_kit_name(GameConfig.siege_engines)]), run.bind("siege_engines"))
	if GameConfig.siege_mode:
		add.call(Lang.t("攻守換邊（目前：{0}）", [["攻方", "守方", "觀戰"][GameConfig.siege_side]]), run.bind("siege_side"))
	add.call("重開戰鬥", run.bind("restart"))


## 初始選單用：只改全域設定（進戰場後生效）
static func _apply_global(id: String) -> void:
	match id:
		"siege_engines":
			GameConfig.next_engine_kit()
		"directions":
			GameConfig.cycle_direction_mode()
		"debug_draw":
			GameConfig.debug_draw = not GameConfig.debug_draw
		"sim_backend":
			GameConfig.sim_backend = GameConfig.SimBackend.GD if GameConfig.native_sim_enabled() else GameConfig.SimBackend.CPP
		"soldier_backend":
			GameConfig.soldier_backend = 1 - GameConfig.soldier_backend
		"postfx":
			GameConfig.postfx_enabled = not GameConfig.postfx_enabled
		"billboard":
			GameConfig.full_billboard = not GameConfig.full_billboard
		"art":
			GameConfig.toggle_art_mode()
		"light":
			GameConfig.cycle_light_quality()
		"unit_layers":
			GameConfig.toggle_unit_layers()
		"archery_speed":
			CharacterStats.archery_arrow_speed = not CharacterStats.archery_arrow_speed
		"reactions":
			GameConfig.reactions_enabled = not GameConfig.reactions_enabled
		"horse_hp":
			GameConfig.horse_hp_enabled = not GameConfig.horse_hp_enabled
		"shield_hp":
			GameConfig.shield_hp_enabled = not GameConfig.shield_hp_enabled
		"couch":
			GameConfig.couch_enabled = not GameConfig.couch_enabled


static func _on_off(on: bool) -> String:
	return "開" if on else "關"
