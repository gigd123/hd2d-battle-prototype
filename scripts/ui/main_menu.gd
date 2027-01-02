extends Control
## 初始選單：開始戰鬥／戰鬥設定／大地圖（試作）／按鍵操作說明／測試功能／離開遊戲。
## 「戰鬥設定」頁：設定地圖、雙方編成（兵種 × 武器配置 × 人數）、AI、玩家角色，然後開打。
## 全部只是在填 BattleSetup；按「開始戰鬥」時存成 user://last_setup.json，下次打開選單會記得。
## 以啟動參數直接指定戰場（--scenario、--setup、--siege、--per-side、--side、--screenshot）時跳過選單。

const BATTLE_SCENE := "res://scenes/battlefield.tscn"
const SKIP_ARGS := ["--scenario=", "--setup=", "--siege=", "--per-side=", "--side=", "--screenshot=", "--parade", "--weapon-test=", "--battle"]

var setup: BattleSetup
var _army_boxes: Array[VBoxContainer] = [null, null]
var _side_totals: Array[Label] = [null, null]
var _ai_opts: Array[OptionButton] = [null, null]
var _total_label: Label
var _weapon_checks: Array[CheckBox] = []
var _terrain_opt: OptionButton
var _size_opt: OptionButton
var _layout_opt: OptionButton
var _ground_opt: OptionButton
var _layouts: Array = []               # 地形版型選單每一項的 id
var _seed_spin: SpinBox
var _seed_random: CheckBox
var _time_opt: OptionButton
var _side_opt: OptionButton
var _mounted_chk: CheckBox
var _counts_chk: CheckBox
var _respawn_chk: CheckBox
var _hero_chk: CheckBox
var _morale_chk: CheckBox
var _formation_chk: CheckBox
var _cmd_opts: Array = [null, null]
var _style_opts: Array = [null, null]
var _nation_opts: Array = [null, null]   # 每方 [OptionButton, 國家 id 陣列]
var _army_pick := ["", ""]               # 每方選的是哪個編成：國家 id，或領主的編成（"b:guhong"）
var _mode_opt: OptionButton
var _engine_opt: OptionButton
var _sieges: Array = []             # 能打的城 [編號, 名稱]
var _col_titles: Array[Label] = [null, null]   # 兩方編成欄的標題（攻城戰改成攻方／守方）
var _home: Control                     # 首頁（五個按鈕）
var _settings_page: Control            # 戰鬥設定頁
var _sub_page: Control = null          # 按鍵操作說明／測試功能（點了才建立）
const TIME_LIMITS := [0.0, 180.0, 300.0, 600.0]
const TIME_NAMES := ["不限", "3 分鐘", "5 分鐘", "10 分鐘"]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for a in args:
		if "--menu" in args:
			break
		for k in SKIP_ARGS:
			if a.begins_with(k):
				_go_battle.call_deferred(false)
				return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	var last := BattleSetup.load_json(GameConfig.LAST_SETUP_PATH)
	setup = last if last else GameConfig.setup.duplicate_setup()
	if last == null or not FileAccess.get_file_as_string(GameConfig.LAST_SETUP_PATH).contains("\"layout\""):
		_random_ground(setup)            # 有版型之前存的設定：改成隨機地形
	_build()
	_build_home()
	_refresh_all()
	_show_home()


# ---------------------------------------------------------------------------
# 首頁與子頁面
# ---------------------------------------------------------------------------
func _build_home() -> void:
	_home = CenterContainer.new()
	_home.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_home)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(380, 0)
	box.add_theme_constant_override("separation", 14)
	_home.add_child(box)
	var title := Label.new()
	title.text = "戰鬥測試平台"
	title.add_theme_font_size_override("font_size", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var sub := Label.new()
	sub.text = "「開始戰鬥」沿用上次的戰鬥設定"
	sub.modulate = Color(1, 1, 1, 0.6)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	box.add_child(Control.new())
	for item in [["開始戰鬥", func(): _go_battle(true)], ["戰鬥設定", _show_settings],
			["大地圖（試作）", func(): _go_map(WorldDefs.AB)], ["五國世界地圖（試走）", func(): _go_map(WorldDefs.FIVE)],
			["按鍵操作說明", func(): _show_sub("help")], ["遊戲設定", func(): _show_sub("sound")], ["測試功能", func(): _show_sub("tests")],
			["離開遊戲", func(): get_tree().quit()]]:
		var b := Button.new()
		b.text = item[0]
		b.custom_minimum_size = Vector2(380, 54)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(item[1])
		box.add_child(b)
	var langs := Lang.LANGUAGES.keys()
	var lb := Button.new()                       # 按一下換下一種語言；整個選單重建，組好的句子也會換
	lb.text = "語言 Language：%s" % Lang.LANGUAGES[Lang.current()]      # i18n:off
	lb.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	lb.custom_minimum_size = Vector2(380, 44)
	lb.pressed.connect(func() -> void:
		Lang.use(langs[(langs.find(Lang.current()) + 1) % langs.size()])
		get_tree().reload_current_scene())
	box.add_child(lb)


## 選單的戰鬥預設每場換地形
func _random_ground(s: BattleSetup) -> void:
	s.layout = FieldLayout.AUTO
	s.random_seed = true


func _go_map(id: String) -> void:
	WorldDefs.use(id)
	get_tree().change_scene_to_file("res://scenes/world_map.tscn")


func _show_home() -> void:
	_close_sub()
	_home.visible = true
	_settings_page.visible = false


func _show_settings() -> void:
	_close_sub()
	_home.visible = false
	_settings_page.visible = true


func _close_sub() -> void:
	if _sub_page:
		_sub_page.queue_free()
		_sub_page = null


## kind = "help"（按鍵操作說明）、"sound"（遊戲設定：音量、戰場人數）或 "tests"（測試功能）
func _show_sub(kind: String) -> void:
	_close_sub()
	_home.visible = false
	_settings_page.visible = false
	_sub_page = CenterContainer.new()
	_sub_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_sub_page)
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.13, 0.17)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(24)
	pc.add_theme_stylebox_override("panel", sb)
	_sub_page.add_child(pc)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	pc.add_child(box)
	var t := Label.new()
	t.text = {"help": "按鍵操作說明", "sound": "遊戲設定"}.get(kind, "測試功能")
	t.add_theme_font_size_override("font_size", 30)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	if kind == "help":
		MenuPages.build_controls(box)
	elif kind == "sound":
		MenuPages.build_sound(box)
		MenuPages.build_field_men(box)
	else:
		var note := Label.new()
		note.text = "開發用的切換，進入戰場後生效（戰鬥中也可以按 Esc →「測試功能」）"
		note.modulate = Color(1, 1, 1, 0.6)
		box.add_child(note)
		MenuPages.build_tests(box, null, func(left: bool):
			if not left and _sub_page != null:
				_show_sub("tests"))
	var back := Button.new()
	back.text = "返回（Esc）"
	back.custom_minimum_size = Vector2(0, 44)
	back.pressed.connect(_show_home)
	box.add_child(back)


func _unhandled_input(event: InputEvent) -> void:
	if _home and event.is_action_pressed("menu") and not _home.visible:
		_show_home()


# ---------------------------------------------------------------------------
# 版面
# ---------------------------------------------------------------------------
func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.08, 0.10)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings_page = margin
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var title := Label.new()
	title.text = "戰鬥設定"
	title.add_theme_font_size_override("font_size", 34)
	root.add_child(title)
	var sub := Label.new()
	sub.text = "自由配置雙方軍隊後開打。所有選項都會記住，下次打開維持上次的設定。"
	sub.modulate = Color(1, 1, 1, 0.7)
	root.add_child(sub)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 18)
	root.add_child(cols)

	# --- 左：地圖與玩家 ---
	var left := _section(cols, "地圖", 400, true)
	_sieges = SiegeLayout.choices(true)
	_mode_opt = _option(left, "戰場", ["野戰"] + _sieges.map(func(c: Array) -> String: return Lang.t("{0}：{1}", [c[2], c[1]])), func(i):
		setup.siege = i > 0
		if i > 0:
			setup.siege_id = _sieges[i - 1][0]
		_refresh_mode())
	_engine_opt = _option(left, "攻城器械", GameConfig.ENGINE_KITS.map(func(k: Array) -> String: return k[1]), func(i): setup.siege_engines = GameConfig.ENGINE_KITS[i][0])
	_terrain_opt = _option(left, "場地", BattleTerrain.TYPE_NAMES, func(i):
		setup.terrain_type = i
		_refresh_layouts()
		_refresh_totals())
	_layout_opt = _option(left, "地形版型", [], func(i): setup.layout = _layouts[i])
	_ground_opt = _option(left, "地形對誰有利", FieldLayout.GROUND_NAMES, func(i): setup.ground = FieldLayout.GROUNDS[i])
	_size_opt = _option(left, "地圖尺寸", BattleSetup.MAP_SIZE_NAMES, func(i):
		setup.map_size = BattleSetup.MAP_SIZES[i]
		_refresh_totals())
	var seed_row := _row(left, "亂數種子")
	_seed_spin = SpinBox.new()
	_seed_spin.max_value = 99999
	_seed_spin.value_changed.connect(func(v): setup.seed_value = int(v))
	seed_row.add_child(_seed_spin)
	_seed_random = CheckBox.new()
	_seed_random.text = "每場隨機"
	_seed_random.toggled.connect(func(on): setup.random_seed = on)
	seed_row.add_child(_seed_random)
	_time_opt = _option(left, "時間上限", TIME_NAMES, func(i): setup.time_limit = TIME_LIMITS[i])
	_morale_chk = _check(left, "士氣與潰散（被側擊、包圍、傷亡、指揮官倒下會潰逃）", func(on): setup.morale = on)
	_morale_chk.visible = BattleSetup.morale_on
	_formation_chk = _check(left, "陣型完整性（盾牆、楔形排得越整齊效果越強）", func(on): setup.formation = on)

	_header(left, "玩家")
	_side_opt = _option(left, "陣營", ["藍軍（西側）", "紅軍（東側）", "不參戰，只觀戰"], func(i):
		setup.player_side = [0, 1, -1][i]
		_refresh_totals())
	_mounted_chk = _check(left, "開局騎馬", func(on):
		setup.player_mounted = on
		_refresh_totals())
	_counts_chk = _check(left, "玩家算在己方人數裡（從同類兵種扣 1 人）", func(on):
		setup.player_counts = on
		_refresh_totals())
	_respawn_chk = _check(left, "陣亡後在後方重生（不勾 = 改成觀戰）", func(on): setup.player_respawn = on)
	_hero_chk = _check(left, Lang.t("以英雄{0}出戰（{1}；戰鬥中可在 Esc →「測試功能」切換）", [HeroDefs.full_name(), HeroDefs.weapon()["name"]]), func(on): setup.player_hero = on)
	var wl := Label.new()
	wl.text = "攜帶武器（Q 循環切換，第一把是開場武器）"
	left.add_child(wl)
	var wg := GridContainer.new()
	wg.columns = 2
	left.add_child(wg)
	for k in WeaponDefs.player_indices():
		var d := WeaponDefs.get_def(k)
		var cb := CheckBox.new()
		cb.text = d["name"]
		var id: String = WeaponDefs.ALL[k]["id"]
		cb.toggled.connect(func(on): _toggle_weapon(id, on))
		wg.add_child(cb)
		_weapon_checks.append(cb)

	# --- 中、右：兩方編成 ---
	for side in 2:
		var col := _section(cols, ["藍軍（西側）", "紅軍（東側）"][side], 0)
		_col_titles[side] = col.get_child(0) as Label
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# 用 HFlowContainer：欄太窄時自動換行，不會把右欄撐出畫面
		var presets := HFlowContainer.new()
		var pl := Label.new()
		pl.text = "快速範本："
		presets.add_child(pl)
		for n in [10, 25, 50, 100, 200]:
			var b := Button.new()
			b.text = str(n)
			b.pressed.connect(func():
				setup.apply_preset(side, n)
				_refresh_army(side))
			presets.add_child(b)
		col.add_child(presets)
		# 國家：套用該國的預設混合軍團（之後可以自己改各列人數＝調比例）；選了國家，下面的兵種下拉只列該國兵種
		var nrow := HFlowContainer.new()
		var nl := Label.new()
		nl.text = "國家："
		nrow.add_child(nl)
		var nopt := OptionButton.new()
		nopt.clip_text = true
		nopt.fit_to_longest_item = false
		nopt.custom_minimum_size = Vector2(150, 0)
		nopt.add_item("自訂（不限國家）")
		var nids: Array = [""]
		for f in TroopTree.nations():
			nopt.add_item(f["name"])
			nopt.set_item_tooltip(nopt.item_count - 1, f["desc"])
			nids.append(f["id"])
			for a in TroopTree.lord_armies(f["id"]):
				nopt.add_item(a["name"])
				nopt.set_item_tooltip(nopt.item_count - 1, a["desc"])
				nids.append(a["id"])
		var nspin := SpinBox.new()
		nopt.item_selected.connect(func(i):
			_army_pick[side] = nids[i]
			nspin.value = TroopTree.army_size(nids[i])
			setup.nation[side] = str(nids[i]).get_slice(":", 0)
			_refresh_army(side))
		nrow.add_child(nopt)
		nspin.min_value = 1
		nspin.max_value = 1000
		nspin.value = 100
		nspin.suffix = Lang.t("人")
		nspin.get_line_edit().expand_to_text_length = true
		nrow.add_child(nspin)
		var napply := Button.new()
		napply.text = "套用混合軍團"
		napply.tooltip_text = "依該國預設比例分配人數，覆蓋目前編成"
		napply.pressed.connect(func():
			if setup.nation[side] != "":
				setup.apply_nation(side, _picked(side), int(nspin.value))
				_refresh_army(side))
		nrow.add_child(napply)
		col.add_child(nrow)
		_nation_opts[side] = [nopt, nids]
		var head := HBoxContainer.new()
		for h in [["兵種", 72], ["武器配置", 248], ["人數", 76]]:
			var l := Label.new()
			l.text = h[0]
			l.custom_minimum_size = Vector2(h[1], 0)
			l.modulate = Color(1, 1, 1, 0.6)
			head.add_child(l)
		col.add_child(head)
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.custom_minimum_size = Vector2(0, 220)
		col.add_child(scroll)
		var rows := VBoxContainer.new()
		rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(rows)
		_army_boxes[side] = rows
		var add := Button.new()
		add.text = "＋ 新增一列"
		add.pressed.connect(func():
			setup.armies[side].append({"unit": 0, "loadout": "sword_shield", "count": 10})
			_refresh_army(side))
		col.add_child(add)
		_side_totals[side] = Label.new()
		col.add_child(_side_totals[side])
		_ai_opts[side] = _option(col, "電腦指揮時", BattleSetup.AI_MODE_NAMES, func(i): setup.ai_mode[side] = i)
		_cmd_opts[side] = _option(col, "指揮官類型", BattleSkills.TYPE_NAMES if BattleSetup.morale_on else BattleSkills.TYPE_NAMES_NO_MORALE, func(i): setup.commander[side] = i)
		_style_opts[side] = _option(col, "主將戰鬥風格（電腦帶隊時）", HeroStyles.MENU_NAMES, func(i): setup.hero_style[side] = HeroStyles.ORDER[i])

	# --- 底部 ---
	_total_label = Label.new()
	_total_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_total_label)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 12)
	root.add_child(bottom)
	var start := Button.new()
	start.text = "開始戰鬥"
	start.custom_minimum_size = Vector2(220, 52)
	start.add_theme_font_size_override("font_size", 22)
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color(0.20, 0.45, 0.28)
	ss.set_corner_radius_all(6)
	start.add_theme_stylebox_override("normal", ss)
	var sh := ss.duplicate() as StyleBoxFlat
	sh.bg_color = Color(0.26, 0.56, 0.34)
	start.add_theme_stylebox_override("hover", sh)
	start.pressed.connect(func(): _go_battle(true))
	bottom.add_child(start)
	var reset := Button.new()
	reset.text = "恢復預設"
	reset.custom_minimum_size = Vector2(0, 52)
	reset.pressed.connect(func():
		setup = BattleSetup.make_default()
		_random_ground(setup)
		_refresh_all())
	bottom.add_child(reset)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(spacer)
	var quit := Button.new()
	quit.text = "返回"
	quit.custom_minimum_size = Vector2(100, 52)
	quit.pressed.connect(_show_home)
	bottom.add_child(quit)


## scroll = true：內容太高時在框內捲動，不會把整個版面撐高（否則底部「開始戰鬥」會被擠出畫面）。
func _section(parent: Control, title: String, width: float, scroll := false) -> VBoxContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.13, 0.17)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(14)
	pc.add_theme_stylebox_override("panel", sb)
	if width > 0.0:
		pc.custom_minimum_size = Vector2(width, 0)
	parent.add_child(pc)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	if scroll:
		var sc := ScrollContainer.new()
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		pc.add_child(sc)
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(box)
	else:
		pc.add_child(box)
	_header(box, title)
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL if width <= 0.0 else Control.SIZE_FILL
	return box


func _header(parent: Control, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", Color(1.0, 0.88, 0.6))
	parent.add_child(l)


func _row(parent: Control, label: String) -> HBoxContainer:
	var r := HBoxContainer.new()
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(110, 0)
	r.add_child(l)
	parent.add_child(r)
	return r


func _option(parent: Control, label: String, items: Array, cb: Callable) -> OptionButton:
	var r := _row(parent, label)
	var o := OptionButton.new()
	for it in items:
		o.add_item(str(it))
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.fit_to_longest_item = false
	o.clip_text = true   # 不讓最長選項撐寬整欄（否則右欄會被擠出畫面）
	o.custom_minimum_size = Vector2(120, 0)
	o.item_selected.connect(cb)
	r.add_child(o)
	return o


func _check(parent: Control, text: String, cb: Callable) -> CheckBox:
	var c := CheckBox.new()
	c.text = text
	c.toggled.connect(cb)
	parent.add_child(c)
	return c


# ---------------------------------------------------------------------------
# 資料 → 畫面
# ---------------------------------------------------------------------------
func _refresh_all() -> void:
	_terrain_opt.select(setup.terrain_type)
	_refresh_layouts()
	_ground_opt.select(maxi(FieldLayout.GROUNDS.find(setup.ground), 0))
	_size_opt.select(maxi(BattleSetup.MAP_SIZES.find(setup.map_size), 0))
	_seed_spin.set_value_no_signal(setup.seed_value)
	_seed_random.set_pressed_no_signal(setup.random_seed)
	_time_opt.select(maxi(TIME_LIMITS.find(setup.time_limit), 0))
	var mode_i := 0
	for c in _sieges.size():
		if setup.siege and (mode_i == 0 or _sieges[c][0] == setup.siege_id):
			mode_i = c + 1
	_mode_opt.select(mode_i)
	for k in GameConfig.ENGINE_KITS.size():
		if k == 0 or GameConfig.ENGINE_KITS[k][0] == setup.siege_engines:
			_engine_opt.select(k)
	_refresh_mode()
	_side_opt.select(2 if setup.player_side < 0 else setup.player_side)
	_mounted_chk.set_pressed_no_signal(setup.player_mounted)
	_counts_chk.set_pressed_no_signal(setup.player_counts)
	_respawn_chk.set_pressed_no_signal(setup.player_respawn)
	_hero_chk.set_pressed_no_signal(setup.player_hero)
	_morale_chk.set_pressed_no_signal(setup.morale)
	_formation_chk.set_pressed_no_signal(setup.formation)
	var pidx := WeaponDefs.player_indices()
	for k in _weapon_checks.size():
		_weapon_checks[k].set_pressed_no_signal(setup.player_weapons.has(WeaponDefs.ALL[pidx[k]]["id"]))
	for side in 2:
		_ai_opts[side].select(setup.ai_mode[side])
		_cmd_opts[side].select(setup.commander[side] if setup.commander[side] < _cmd_opts[side].item_count else 0)
		_style_opts[side].select(HeroStyles.index_of(setup.hero_style[side]))
		_nation_opts[side][0].select(maxi(_nation_opts[side][1].find(_picked(side)), 0))
		_refresh_army(side)


## 換場地時版型清單跟著換；森林、河谷、雪地還沒有版型，不顯示
func _refresh_layouts() -> void:
	var opts := FieldLayout.options(setup.terrain_type)
	_layouts = [FieldLayout.AUTO] + opts.map(func(d): return d["id"]) + [FieldLayout.CLASSIC]
	_layout_opt.clear()
	for t in ["隨機"] + opts.map(func(d): return d["name"]) + ["固定（舊地形）"]:
		_layout_opt.add_item(t)
	if not _layouts.has(setup.layout):
		setup.layout = FieldLayout.AUTO
	_layout_opt.select(_layouts.find(setup.layout))
	_layout_opt.get_parent().visible = not opts.is_empty() and not setup.siege
	_ground_opt.get_parent().visible = not opts.is_empty() and not setup.siege


## 國家清單選到的那一項；設定被換成別的國家（讀檔、範本）就回到那國的預設軍團
func _picked(side: int) -> String:
	var nat: String = setup.nation[side]
	return _army_pick[side] if str(_army_pick[side]).get_slice(":", 0) == nat else nat


func _refresh_army(side: int) -> void:
	var box := _army_boxes[side]
	for c in box.get_children():
		c.queue_free()
	var rows: Array = setup.armies[side]
	for k in rows.size():
		box.add_child(_army_row(side, k))
	_refresh_totals()


func _army_row(side: int, k: int) -> HBoxContainer:
	var r: Dictionary = setup.armies[side][k]
	var h := HBoxContainer.new()
	var unit := OptionButton.new()
	unit.custom_minimum_size = Vector2(72, 0)
	for n in BattleSetup.UNIT_NAMES:
		unit.add_item(n)
	unit.select(int(r["unit"]))
	unit.item_selected.connect(func(i):
		r["unit"] = i
		r["loadout"] = UnitDefs.get_def(UnitDefs.default_for(i))["id"]
		_refresh_army(side))
	h.add_child(unit)
	var lo := OptionButton.new()
	lo.custom_minimum_size = Vector2(150, 0)
	lo.clip_text = true
	lo.fit_to_longest_item = false
	lo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# 上半：手寫的武器配置（＝升級樹第 1 階）；分隔線下：兵種升級樹的兵種（通用、各國，滑鼠停著看能力與升級路線）
	var opts: Array = Array(UnitDefs.options_for(int(r["unit"])))
	var tree := UnitDefs.tree_options_for(int(r["unit"]))
	var nat: String = setup.nation[side]
	if nat != "":
		var only := PackedInt32Array()
		for t in tree:
			if UnitDefs.get_def(t)["faction"] == nat:
				only.append(t)
		tree = only
	var cur := UnitDefs.resolve(str(r["loadout"]), int(r["unit"]))
	if nat != "" and UnitDefs.get_def(cur).get("tree", false) and not tree.has(cur):
		tree.append(cur)   # 別國的兵種（手動選過的）照樣顯示，不會被悄悄換掉
	if not tree.is_empty():
		opts.append(-1)
		opts.append_array(Array(tree))
	for i in opts.size():
		if opts[i] < 0:
			lo.add_separator("兵種升級樹" if nat == "" else "本國兵種")
			continue
		var d := UnitDefs.get_def(opts[i])
		lo.add_item(TroopTree.plain_name(d) if nat != "" and str(d.get("faction", "")) == nat else str(d["name"]))
		if d["tree"]:
			lo.set_item_tooltip(i, TroopTree.describe(d["faction"], d["troop"]))
		if opts[i] == cur:
			lo.select(i)
	lo.item_selected.connect(func(i):
		if opts[i] >= 0:
			r["loadout"] = UnitDefs.get_def(opts[i])["id"])
	h.add_child(lo)
	var cnt := SpinBox.new()
	cnt.min_value = 0
	cnt.max_value = 1000
	cnt.custom_minimum_size = Vector2(76, 0)      # 省下的寬度給兵種名稱（斯卡德海姆精銳重裝步兵）
	cnt.value = int(r["count"])
	cnt.value_changed.connect(func(v):
		r["count"] = int(v)
		_refresh_totals())
	h.add_child(cnt)
	var del := Button.new()
	del.text = "✕"
	del.tooltip_text = "刪除這一列"
	del.pressed.connect(func():
		setup.armies[side].remove_at(k)
		_refresh_army(side))
	h.add_child(del)
	return h


## 戰場類型：攻城戰時兩欄標題改成攻方／守方
func _refresh_mode() -> void:
	# 村莊戰沒有城牆，用不到器械
	_engine_opt.get_parent().visible = setup.siege and not BattleTownAI.has_raid(setup.siege_id)
	_refresh_layouts()
	for side in 2:
		if _col_titles[side] == null:
			continue
		if setup.siege:
			_col_titles[side].text = "藍軍・攻方（城外）" if side == 0 else "紅軍・守方（城內）"
		else:
			_col_titles[side].text = ["藍軍（西側）", "紅軍（東側）"][side]


func _refresh_totals() -> void:
	for side in 2:
		if _side_totals[side] == null:
			continue
		var n := setup.side_total(side)
		var extra := ""
		if setup.player_side == side:
			extra = "　＋你（已計入）" if setup.player_counts else "　＋你"
		var up := 0        # 戰象超過上限的不上場，先在這裡講
		for r in BattleElephants.cap_rows(setup.armies[side]):
			up += int(r["count"])
		if not setup.siege and up < n:
			extra += Lang.t("　戰象每 {0} 人最多 1 頭，多的 {1} 頭不上場", [BattleElephants.MEN_PER_ELEPHANT, n - up])
		_side_totals[side].text = Lang.t("合計 {0} 人{1}", [n, extra])
	if _total_label == null:
		return
	var total := setup.total()
	var up := setup.fielded(GameConfig.field_men)
	var txt := Lang.t("雙方合計 {0} 人　實際地圖 {1} m　場地 {2}", [total, up.resolved_map_size(), BattleTerrain.TYPE_NAMES[setup.terrain_type]])
	_total_label.remove_theme_color_override("font_color")
	if setup.side_total(0) == 0 or setup.side_total(1) == 0:
		txt += Lang.t("　｜　兩方都至少要有 1 人才能開打")
		_total_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.4))
	elif up != setup:
		txt += Lang.t("　｜　場上最多 {0} 人（藍 {1}、紅 {2}），其他的分批進場；首頁「遊戲設定」可以調", [GameConfig.field_men, up.field_men[0], up.field_men[1]])
	elif not setup.siege and total > BattleSetup.TESTED_TOTAL:
		txt += Lang.t("　｜　超過目前測試過的 {0} 人，可能會卡，仍可開打", [BattleSetup.TESTED_TOTAL])
		_total_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_total_label.text = txt


func _toggle_weapon(id: String, on: bool) -> void:
	if on and not setup.player_weapons.has(id):
		setup.player_weapons.append(id)
	elif not on:
		if setup.player_weapons.size() <= 1:
			# 至少要帶一把：把勾選還原
			_refresh_all()
			return
		setup.player_weapons.erase(id)


func _go_battle(from_menu: bool) -> void:
	if from_menu:
		if setup.side_total(0) == 0 or setup.side_total(1) == 0:
			_show_settings()
			return
		if setup.random_seed:
			setup.seed_value = randi() % 100000
		setup.save_json(GameConfig.LAST_SETUP_PATH)
		GameConfig.setup = setup.fielded(GameConfig.field_men)
		GameConfig.siege_mode = setup.siege
		GameConfig.parade = false
		GameConfig.siege_armies = []
		if setup.siege:
			# 攻城戰：玩家永遠是陣營 0；選藍軍＝攻方、紅軍＝守方（攻城戰不支援觀戰，選「不參戰」當攻方）
			GameConfig.siege_id = setup.siege_id
			GameConfig.siege_engines = setup.siege_engines
			# 村莊戰（沒有城牆）可以觀戰
			GameConfig.siege_side = 1 if setup.player_side == 1 else (2 if setup.player_side < 0 and BattleTownAI.has_raid(setup.siege_id) else 0)
			GameConfig.siege_armies = [setup.armies[0].duplicate(true), setup.armies[1].duplicate(true)]
			GameConfig.battle_seed = setup.seed_value
		GameConfig.from_menu = true
	get_tree().change_scene_to_file(BATTLE_SCENE)
