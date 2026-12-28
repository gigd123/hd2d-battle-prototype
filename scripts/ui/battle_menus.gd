class_name BattleMenus
extends CanvasLayer
## 戰場上的兩個覆蓋畫面：暫停選單（Esc）與戰後結算。
## 結算內容同時可以複製成文字（朋友試玩後直接貼回來），並附加一行到 user://battle_results.csv。

const MENU_SCENE := "res://scenes/main_menu.tscn"
const RESULTS_CSV := "user://battle_results.csv"

var battle: BattleManager
var player: PlayerController            # 觀戰時為 null
var setup: BattleSetup                  # 攻城戰或展示腳本時為 null
var _panel: Control = null
var _kind := ""                         # "pause" | "results"
var _results_text := ""
var _was_captured := false


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS


func is_open() -> bool:
	return _panel != null


func close() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null
	if _kind in PAUSE_KINDS and is_inside_tree():
		get_tree().paused = false
		if _was_captured:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_kind = ""


## 選單開著時遊戲暫停，戰場收不到輸入；Esc 在這裡處理（這個節點暫停中照常運作）
func _unhandled_input(event: InputEvent) -> void:
	if is_open() and event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		back()


## Esc：子頁面（按鍵說明、測試功能）回到暫停選單，其他直接關掉
func back() -> void:
	if _kind == "stats":
		_leave_stats_page()
	elif _kind == "wall_lost":
		pass                               # 第一段已經結束，只能進街道戰或離開
	elif _kind == "troops":
		_show_results_page()
	elif _kind == "help" or _kind == "sound" or _kind == "tests" or _kind == "info":
		_show_pause_page()
	else:
		close()


# ---------------------------------------------------------------------------
# 暫停選單（Esc）：繼續戰鬥／按鍵操作說明／測試功能／重新開始戰鬥／返回初始選單
# 選單開著時滑鼠放開、遊戲暫停
# ---------------------------------------------------------------------------
const PAUSE_KINDS := ["pause", "help", "sound", "tests", "info", "stats", "downed", "leave"]


func toggle_pause() -> void:
	if _kind in PAUSE_KINDS:
		close()
		return
	if _panel:
		return
	_pause()
	_show_pause_page()


func _pause() -> void:
	_was_captured = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true


func _clear_panel() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null


func _show_pause_page() -> void:
	_clear_panel()
	_kind = "pause"
	var box := _make_panel("暫停", 420)
	_add_button(box, "繼續戰鬥", close)
	_add_button(box, "按鍵操作說明", _show_help_page)
	_add_button(box, "音量設定", _show_sound_page)
	_add_button(box, "戰場資訊（效能、除錯）", _show_info_page)
	if battle.siege != null and battle.siege.lay.streets and battle.siege_attacker != 0 and battle.siege_started and battle.winner == -1 and not battle.walls_gone:
		_add_button(box, "放棄城牆，撤進街道（保留兵力）", func():
			close()
			battle.abandon_walls())
	if GameConfig.world_battle != null:
		# 從大地圖打的：不能重打、不能切換戰場，只能撤離
		_add_button(box, "人物技能點數與武器熟練度", _show_stats_page)
		if battle.winner == -1:
			_add_button(box, "退出戰場", _show_leave_page)
		else:
			_add_button(box, "回到大地圖", _to_world)
		_add_button(box, "回初始選單（這場不算，回到開戰前）" if battle.winner == -1 else "回初始選單", _to_menu)
	else:
		_add_button(box, "測試功能", _show_tests_page)
		_add_button(box, "重新開始戰鬥", _restart)
		_add_button(box, "返回初始選單", _to_menu)
	var hint := Label.new()
	hint.text = "按 Esc 或「繼續戰鬥」回到戰場"
	hint.add_theme_font_size_override("font_size", 14)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)


func _show_help_page() -> void:
	_clear_panel()
	_kind = "help"
	var box := _make_panel("按鍵操作說明", 900)
	MenuPages.build_controls(box)
	_add_button(box, "返回（Esc）", _show_pause_page)


func _show_sound_page() -> void:
	_clear_panel()
	_kind = "sound"
	var box := _make_panel("音量設定", 460)
	MenuPages.build_sound(box)
	_add_button(box, "返回（Esc）", _show_pause_page)


## 戰場資訊：原本畫面左上角的效能與除錯文字（暫停當下的數值），可切換是否常駐在左下角
func _show_info_page() -> void:
	_clear_panel()
	_kind = "info"
	var box := _make_panel("戰場資訊", 860)
	var bf := get_parent() as Battlefield
	var txt := Label.new()
	txt.text = bf.hud.debug_text() if bf != null and bf.hud != null else ""
	txt.add_theme_font_size_override("font_size", 15)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(txt)
	if battle != null and battle.morale != null and battle.morale.on:
		var mo := Label.new()
		mo.text = battle.morale.summary_line()
		mo.add_theme_font_size_override("font_size", 14)
		mo.modulate = Color(1, 1, 1, 0.75)
		mo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(mo)
	_add_button(box, Lang.t("在畫面左下角常駐顯示：{0}", ["開" if GameConfig.hud_debug else "關"]), func():
		GameConfig.hud_debug = not GameConfig.hud_debug
		_show_info_page())
	_add_button(box, "返回（Esc）", _show_pause_page)


func _show_tests_page() -> void:
	_clear_panel()
	_kind = "tests"
	var box := _make_panel("測試功能", 620)
	var bf := get_parent() as Battlefield
	MenuPages.build_tests(box, bf, func(reloaded: bool):
		if reloaded:
			# 場景已重新載入時這個節點已離開場景樹，get_tree() 會是 null
			if is_inside_tree():
				get_tree().paused = false
			_panel = null
			_kind = ""
		elif is_instance_valid(self) and _kind == "tests":
			_show_tests_page())
	_add_button(box, "人物技能點數與武器熟練度", _show_stats_page)
	_add_button(box, "返回（Esc）", _show_pause_page)


## 人物技能點數與武器熟練度（測試用：每項自由加減，不限總點數；重開戰鬥也保留）
func _show_stats_page() -> void:
	_clear_panel()
	_kind = "stats"
	var box := _make_panel("人物技能點數與武器熟練度", 820)
	var bf := get_parent() as Battlefield
	var pl: PlayerController = bf.player if bf != null else null
	var is_hero := pl != null and pl.hero
	var st: CharacterStats = GameConfig.char_stats["hero" if is_hero else "knight"]
	var free := GameConfig.free_points
	var who := Label.new()
	who.text = Lang.t("目前角色：{0}　等級 {1}（經驗 {2}/{3}）　未分配技能點 {4}　已用 {5}　（騎士與英雄各自一份；一般士兵不用這套）", [Lang.t("英雄{0}", [HeroDefs.HERO["name"]]) if is_hero else "騎士（玩家）", st.level, floori(st.xp), roundi(CharacterStats.xp_need(st.level)), st.points, st.total_points()])
	who.add_theme_font_size_override("font_size", 16)
	who.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(who)
	var mode_lbl := Label.new()
	mode_lbl.text = (Lang.t("自由加點（測試用）：＋－不用點數、不限總數") if free
		else Lang.t("成長模式：＋ 用掉一點未分配點數、－ 退回；升一級得 {0} 點", [CharacterStats.POINTS_PER_LEVEL])) \
		+ Lang.t("。熟練度戰鬥中自己漲（出手、命中、擊殺；越高越慢），這裡的熟練度＋－是測試用")
	mode_lbl.modulate = Color(1, 1, 1, 0.75)
	mode_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(mode_lbl)
	if is_hero and HeroStyles.has(String(HeroDefs.HERO.get("style", ""))):
		var sty := Label.new()
		sty.text = Lang.t("戰鬥風格　{0}", [HeroStyles.summary(String(HeroDefs.HERO["style"]))])
		sty.modulate = Color(1, 1, 1, 0.8)
		box.add_child(sty)
	var changed := func() -> void:
		if pl != null:
			pl.refresh_stats()
		GameConfig.save_progress()
		_show_stats_page()
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 4)
	box.add_child(grid)
	var row := func(name: String, val: String, minus: Callable, plus: Callable, eff: String) -> void:
		var n := Label.new()
		n.text = name
		n.custom_minimum_size = Vector2(70, 0)
		n.add_theme_color_override("font_color", Color(1.0, 0.88, 0.6))
		grid.add_child(n)
		var v := Label.new()
		v.text = val
		v.custom_minimum_size = Vector2(70, 0)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(v)
		for pair in [["－", minus], ["＋", plus]]:
			var b := Button.new()
			b.text = pair[0]
			b.custom_minimum_size = Vector2(44, 32)
			b.pressed.connect(pair[1])
			grid.add_child(b)
		var e := Label.new()
		e.text = eff
		e.modulate = Color(1, 1, 1, 0.8)
		grid.add_child(e)
	for d in CharacterStats.SKILLS:
		var id: String = d["id"]
		row.call(d["name"], "%d / %d" % [st.skill(id), CharacterStats.SKILL_MAX],
			func():
				if GameConfig.free_points:
					st.set_skill(id, st.skill(id) - 1)
				else:
					st.refund_point(id)
				changed.call(),
			func():
				if GameConfig.free_points:
					st.set_skill(id, st.skill(id) + 1)
				else:
					st.spend_point(id)
				changed.call(),
			st.skill_effect(id))
	for d in CharacterStats.PROFS:
		var id: String = d["id"]
		row.call(Lang.t("{0}熟練", [d["name"]]), "%d / %d" % [int(st.prof[id]), CharacterStats.PROF_MAX],
			func(): st.set_prof(id, int(st.prof[id]) - CharacterStats.PROF_STEP); changed.call(),
			func(): st.set_prof(id, int(st.prof[id]) + CharacterStats.PROF_STEP); changed.call(),
			st.prof_effect(id) + Lang.t("　（下一點 {0}%）", [floori(float(st.prof_prog.get(id, 0.0)) * 100)]))
	if pl != null:
		var cur := Label.new()
		cur.text = Lang.t("手上：{0}（{1}熟練）　生命 {2}/{3}　盾 {4}/{5}　步行 {6}／奔跑 {7} m/s　近戰傷害 ×{8}", [pl.weapon_name(), CharacterStats.class_name_of(CharacterStats.weapon_class(pl.wdef)), int(ceil(pl.hp)), int(pl.max_hp), int(ceil(pl.shield_hp)), int(pl.shield_max), "%.1f" % pl.walk_spd(), "%.1f" % pl.run_spd(), "%.2f" % pl.melee_dmg_mult()])
		cur.add_theme_font_size_override("font_size", 15)
		cur.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(cur)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	box.add_child(hb)
	_add_button(hb, "技能點全部退回" if not free else "技能全部歸零", func():
		for d in CharacterStats.SKILLS:
			while st.skill(d["id"]) > 0:
				if GameConfig.free_points:
					st.set_skill(d["id"], 0)
				else:
					st.refund_point(d["id"])
		changed.call(), 200)
	_add_button(hb, "切成成長模式" if free else "切成自由加點", func():
		GameConfig.free_points = not GameConfig.free_points
		changed.call(), 180)
	_add_button(hb, "成長歸零（回 1 級）", func():
		st.reset_growth()
		GameConfig.save_progress()
		changed.call(), 200)
	if is_hero:
		# 英雄的戰鬥風格（HeroDefs.HERO["style"]）附一份建議配點；玩家操控時風格只是建議，電腦主將才會照風格行動
		var sid := String(HeroDefs.HERO.get("style", ""))
		if HeroStyles.has(sid) and free:     # 建議配點不看未分配點數：只在自由加點模式給
			_add_button(hb, Lang.t("套用風格「{0}」建議配點", [HeroStyles.display_name(sid)]), func():
				var sug := HeroStyles.build_stats(sid)
				st.skills = sug.skills.duplicate()
				st.prof = sug.prof.duplicate()
				changed.call(), 260)
	_add_button(hb, "返回（Esc）", _leave_stats_page, 260)


func _leave_stats_page() -> void:
	if GameConfig.world_battle != null:
		_show_pause_page()
	else:
		_show_tests_page()


# ---------------------------------------------------------------------------
# 大地圖的戰鬥：玩家倒下時的選擇、退出戰場（規則在 WorldBattle）
# ---------------------------------------------------------------------------
func show_downed() -> void:
	_pause()
	_clear_panel()
	_kind = "downed"
	var box := _make_panel("你倒下了", 520)
	_situation(box)
	_add_button(box, "讓部隊繼續作戰（電腦指揮，Esc 可以再選退出）", func():
		battle.ai_team[player.team] = true     # 玩家不能下令了：交給電腦指揮官，不然部隊只會守著最後的命令
		close())
	_add_button(box, "退出戰場", _show_leave_page)


## 雙方剩餘人數與局勢。回傳目前的戰況
func _situation(box: Control) -> BattleResult:
	var res := BattleResult.capture(battle)
	var l := Label.new()
	l.text = Lang.t("我方剩 {0} 人　敵方剩 {1} 人　目前{2}", [res.total(0, "alive"), res.total(1, "alive"), WorldBattle.odds_text(GameConfig.world_battle.ratio(res))])
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 18)
	box.add_child(l)
	return res


func _show_leave_page() -> void:
	_clear_panel()
	_kind = "leave"
	var wb := GameConfig.world_battle
	var box := _make_panel("退出戰場", 560)
	if wb is WorldDuel:
		_add_button(box, "認輸退出", func(): _leave(wb.retreat.bind(BattleResult.capture(battle))))
		_add_button(box, "回到戰場（Esc）", close)
		return
	var res := _situation(box)
	var k := wb.ratio(res)
	var note := Label.new()
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.modulate = Color(1, 1, 1, 0.75)
	box.add_child(note)
	if k < WorldDefs.ODDS_HOPELESS:
		note.text = Lang.t("兵力差太多，退出就是戰敗：可能逃回己方據點，也可能被俘（約 {0}%）。", [roundi(wb.capture_chance(res) * 100.0)])
		_add_button(box, "認輸退出", func(): _leave(wb.give_up.bind(res)))
	else:
		note.text = Lang.t("坐鎮指揮：依雙方剩下的兵力直接算出結果，會比讓部隊打完稍差{0}\n撤退：損失一成還在場上的人，不會被俘。",
			["；打輸可能被俘。" if player != null and player.dead else "。"])
		_add_button(box, "坐鎮指揮，直接算完", func(): _leave(wb.command.bind(res)))
		_add_button(box, "撤退", func(): _leave(wb.retreat.bind(res)))
	_add_button(box, "回到戰場（Esc）", close)


func _leave(end: Callable) -> void:
	end.call()
	# 還沒分出勝負就離場：人物成長照這場的結果結算（分出勝負的由 Battlefield 結算）
	(get_parent() as Battlefield)._end_growth(0 if GameConfig.world_battle.won() else 1)
	_to_world()


func _to_world() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/world_map.tscn")


# ---------------------------------------------------------------------------
# 戰後結算
# ---------------------------------------------------------------------------
## 兩段式的城鎮：城牆失守，列出兩方剩多少人，按下去進街道戰
func show_wall_lost(c: StreetCarry, go: Callable) -> void:
	if _kind in PAUSE_KINDS:
		close()
	_pause()
	_clear_panel()
	_kind = "wall_lost"
	var box := _make_panel("守軍退進街道" if c.retreated else "城牆失守", 520)
	var l := Label.new()
	l.text = "\n".join(c.wall_lines()) + Lang.t("\n\n兩方剩下的人補滿箭，帶著傷勢進入街道戰。\n守方撐過 {0} 分鐘就守住城鎮。", [int(GameConfig.STREET_TIME / 60.0)])
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)
	_add_button(box, "進入街道戰", func():
		get_tree().paused = false
		go.call())
	_add_button(box, "返回初始選單" if GameConfig.world_battle == null else "回初始選單（這場不算，回到開戰前）", _to_menu)


func show_results() -> void:
	if _kind in PAUSE_KINDS:
		close()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_results_text = results_text()
	_append_csv()
	_show_results_page()


func _show_results_page() -> void:
	_clear_panel()
	_kind = "results"
	var box := _make_panel(battle.winner_text(battle.winner), 720)
	var sub := Label.new()
	sub.text = Lang.t("戰鬥時間 {0}{1}", [_fmt_time(battle.battle_time), "（時間到，以剩餘人數判定）" if _time_up() else ""])
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	if GameConfig.street_mode() and GameConfig.street.start_n[0] > 0:
		sub.text += "\n" + "\n".join(GameConfig.street.wall_lines())
	box.add_child(_unit_table())
	var src := Label.new()
	src.text = _kill_source_line()
	if battle.morale != null and battle.morale.on:
		src.text += "\n" + battle.morale.summary_line()
	if battle.formation != null and battle.formation.summary_line() != "":
		src.text += "\n" + battle.formation.summary_line()
	if battle.skills != null and battle.skills.summary_line() != "":
		src.text += "\n" + battle.skills.summary_line()
	if battle.hero_line() != "":
		src.text += "\n" + battle.hero_line()
	if battle.elephant_line() != "":
		src.text += "\n" + battle.elephant_line()
	if battle.weapon_sets_line() != "":
		src.text += "\n" + battle.weapon_sets_line()
	if battle.spear_set_line() != "":
		src.text += "\n" + battle.spear_set_line()
	if battle.reaction_line() != "":
		src.text += "\n" + battle.reaction_line()
	if battle.horse_line() != "":
		src.text += "\n" + battle.horse_line()
	if battle.shield_line() != "":
		src.text += "\n" + battle.shield_line()
	if battle.ammo_line() != "":
		src.text += "\n" + battle.ammo_line()
	if battle.mount_line() != "":
		src.text += "\n" + battle.mount_line()
	if battle.couch_line() != "":
		src.text += "\n" + battle.couch_line()
	src.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(src)
	var gl := _growth_lines()
	if player or not gl.is_empty():
		var pl := Label.new()
		pl.text = _player_line() if player else ""
		for g in gl:
			pl.text += ("\n" if pl.text != "" else "") + g
		pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(pl)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	_add_button(row, "各兵種傷亡", _show_troops_page, 150)
	if GameConfig.world_battle != null:
		_add_button(row, "回到大地圖", _to_world, 150)
	else:
		_add_button(row, "再打一場", _restart, 150)
		_add_button(row, "回到初始選單", _to_menu, 150)
	var copy_btn := _add_button(row, "複製結果", func(): pass, 150)
	copy_btn.pressed.connect(func():
		DisplayServer.clipboard_set(_results_text)
		copy_btn.text = "已複製！")
	_add_button(row, "繼續觀看", close, 150)
	var path := Label.new()
	path.text = Lang.t("結果已記錄到 {0}", [ProjectSettings.globalize_path(RESULTS_CSV)])
	path.add_theme_font_size_override("font_size", 12)
	path.modulate = Color(1, 1, 1, 0.6)
	path.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	path.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	box.add_child(path)


## 各兵種傷亡：雙方各一張表（從結算畫面打開）
func _show_troops_page() -> void:
	_clear_panel()
	_kind = "troops"
	var res := BattleResult.capture(battle)
	var box := _make_panel("各兵種傷亡", 1000)
	# 左右並排：一國最多十多個兵種，上下疊會超出畫面
	var pair := HBoxContainer.new()
	pair.alignment = BoxContainer.ALIGNMENT_CENTER
	pair.add_theme_constant_override("separation", 48)
	box.add_child(pair)
	for t in 2:
		if (res.sides[t] as Array).is_empty():
			continue
		var g := GridContainer.new()
		g.columns = 5 if BattleSetup.morale_on else 4
		g.add_theme_constant_override("h_separation", 20)
		g.add_theme_constant_override("v_separation", 4)
		g.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		for h in [BattleSetup.SIDE_NAMES[t], "開場", "陣亡", "逃離", "存活"]:
			if h == "逃離" and not BattleSetup.morale_on:
				continue
			g.add_child(_cell(h, true))
		var ks := ["start", "dead", "fled", "alive"] if BattleSetup.morale_on else ["start", "dead", "alive"]
		for e in res.sides[t]:
			g.add_child(_cell(e["name"], false))
			for k in ks:
				g.add_child(_cell(str(e[k]), false))
		g.add_child(_cell("合計", true))
		for k in ks:
			g.add_child(_cell(str(res.total(t, k)), true))
		pair.add_child(g)
	_add_button(box, "返回結算（Esc）", _show_results_page)


func _time_up() -> bool:
	return battle.time_limit > 0.0 and battle.battle_time >= battle.time_limit and battle.alive_count[0] > 0 and battle.alive_count[1] > 0


func _unit_types() -> Array[int]:
	var out: Array[int] = []
	for ut in 4:
		if battle.stat_start[ut] + battle.stat_start[4 + ut] > 0:
			out.append(ut)
	return out


func _unit_table() -> GridContainer:
	var g := GridContainer.new()
	var fled := BattleSetup.morale_on      # 士氣隱藏時沒有人會逃離，不列這一欄
	g.columns = 9 if fled else 7
	g.add_theme_constant_override("h_separation", 22)
	g.add_theme_constant_override("v_separation", 4)
	var head := ["兵種", "藍軍 開場", "陣亡", "逃離", "剩餘", "紅軍 開場", "陣亡", "逃離", "剩餘"]
	for h in head:
		if h == "逃離" and not fled:
			continue
		g.add_child(_cell(h, true))
	var tot := [0, 0, 0, 0, 0, 0]
	for ut in _unit_types():
		g.add_child(_cell(BattleManager.U_NAMES[ut], false))
		for t in 2:
			var su := battle.stat_unit(t, ut)
			var fl := battle.stat_fled(t, ut)
			tot[t * 3] += su.x
			tot[t * 3 + 1] += su.y
			tot[t * 3 + 2] += fl
			g.add_child(_cell(str(su.x), false))
			g.add_child(_cell(str(su.y), false))
			if fled:
				g.add_child(_cell(str(fl), false))
			g.add_child(_cell(str(su.x - su.y - fl), false))
	g.add_child(_cell("合計", true))
	for t in 2:
		g.add_child(_cell(str(tot[t * 3]), true))
		g.add_child(_cell(str(tot[t * 3 + 1]), true))
		if fled:
			g.add_child(_cell(str(tot[t * 3 + 2]), true))
		g.add_child(_cell(str(tot[t * 3] - tot[t * 3 + 1] - tot[t * 3 + 2]), true))
	return g


func _cell(text: String, bold: bool) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if bold:
		l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	return l


func _kill_source_line() -> String:
	var parts: Array[String] = []
	for t in 2:
		var bits: Array[String] = []
		for src in 4:
			var n := battle.stat_kill_src[t * 4 + src]
			if n > 0:
				bits.append(Lang.t("{0} {1}", [BattleManager.SRC_NAMES[src], n]))
		parts.append(Lang.t("{0}擊殺：{1}", [BattleSetup.SIDE_NAMES[t], Lang.list(bits) if not bits.is_empty() else "0"]))
	return "　".join(parts)


func _player_line() -> String:
	var acc := ""
	if player.arrows_fired > 0:
		acc = Lang.t("　弓箭命中 {0}/{1}（{2}%）", [player.arrows_hit, player.arrows_fired, roundi(100.0 * player.arrows_hit / player.arrows_fired)])
	return Lang.t("玩家（{0}）：擊殺 {1}　造成傷害 {2}　承受傷害 {3}　陣亡 {4} 次{5}", [BattleSetup.SIDE_NAMES[player.team], player.total_kills, roundi(player.dmg_dealt), roundi(player.dmg_taken), player.deaths, acc])


## 人物成長（這一場有出手的角色才列）
func _growth_lines() -> Array[String]:
	var out: Array[String] = []
	if not GameConfig.growth_enabled:
		return out
	for k in ["knight", "hero"]:
		var st: CharacterStats = GameConfig.char_stats[k]
		if player == null or st.battle.is_empty() or (st.battle["counts"].is_empty() and float(st.battle.get("xp", 0.0)) <= 0.0):
			continue
		out.append(Lang.t("{0}成長：{1}", [Lang.t("英雄{0}", [HeroDefs.HERO["name"]]) if k == "hero" else "騎士", st.battle_summary()]))
	if battle != null and battle.lord_growth != null:
		out.append_array(battle.lord_growth.summary_lines())
	if battle != null and battle.companions != null:
		out.append_array(battle.companions.summary_lines())
	return out


static func _fmt_time(sec: float) -> String:
	return "%d:%02d" % [int(sec) / 60, int(sec) % 60]


## 純文字版結果（複製用）
func results_text() -> String:
	var lines: Array[String] = []
	lines.append(Lang.t("【戰鬥結果】{0}　時間 {1}{2}", [battle.winner_text(battle.winner), _fmt_time(battle.battle_time), "（時間到）" if _time_up() else ""]))
	if GameConfig.street_mode():
		lines.append_array(GameConfig.street.wall_lines())
	if setup:
		lines.append(Lang.t("設定：{0}", [setup.summary()]))
	for ut in _unit_types():
		var b := battle.stat_unit(0, ut)
		var r := battle.stat_unit(1, ut)
		var bf := battle.stat_fled(0, ut)
		var rf := battle.stat_fled(1, ut)
		lines.append(Lang.t("{0}　藍 {1}→{2}（陣亡 {3}{4}）　紅 {5}→{6}（陣亡 {7}{8}）", [BattleManager.U_NAMES[ut], b.x, b.x - b.y - bf, b.y, Lang.t("、逃離 {0}", [bf]) if bf > 0 else "", r.x, r.x - r.y - rf, r.y, Lang.t("、逃離 {0}", [rf]) if rf > 0 else ""]))
	lines.append_array(BattleResult.capture(battle).troop_lines())
	lines.append(_kill_source_line())
	if battle.morale != null and battle.morale.on:
		lines.append(battle.morale.summary_line())
	if battle.formation != null and battle.formation.summary_line() != "":
		lines.append(battle.formation.summary_line())
	if battle.skills != null and battle.skills.summary_line() != "":
		lines.append(battle.skills.summary_line())
	if battle.hero_line() != "":
		lines.append(battle.hero_line())
	if battle.elephant_line() != "":
		lines.append(battle.elephant_line())
	if battle.weapon_sets_line() != "":
		lines.append(battle.weapon_sets_line())
	if battle.spear_set_line() != "":
		lines.append(battle.spear_set_line())
	if battle.reaction_line() != "":
		lines.append(battle.reaction_line())
	if battle.horse_line() != "":
		lines.append(battle.horse_line())
	if battle.shield_line() != "":
		lines.append(battle.shield_line())
	if battle.ammo_line() != "":
		lines.append(battle.ammo_line())
	if battle.mount_line() != "":
		lines.append(battle.mount_line())
	if battle.couch_line() != "":
		lines.append(battle.couch_line())
	if player:
		lines.append(_player_line())
	lines.append_array(_growth_lines())
	lines.append(Lang.t("遊戲版本：{0}", [ProjectSettings.get_setting("application/config/version", "dev")]))
	return "\n".join(lines)


func _append_csv() -> void:
	var exists := FileAccess.file_exists(RESULTS_CSV)
	var f := FileAccess.open(RESULTS_CSV, FileAccess.READ_WRITE if exists else FileAccess.WRITE)
	if f == null:
		return
	if exists:
		f.seek_end()
	else:
		# i18n:off  記錄檔的欄名與內容固定用中文，換語言後同一個檔案才對得起來
		f.store_csv_line(PackedStringArray(["時間", "勝方", "秒數", "藍開場", "藍陣亡", "紅開場", "紅陣亡",
			"藍步兵", "藍弓兵", "藍騎兵", "紅步兵", "紅弓兵", "紅騎兵", "玩家陣營", "玩家擊殺", "玩家傷害", "玩家承受", "設定"]))
		# i18n:on
	var row := PackedStringArray()
	row.append(Time.get_datetime_string_from_system(false, true))
	row.append(Lang.in_source(battle.winner_text.bind(battle.winner)))
	row.append("%.0f" % battle.battle_time)
	for t in 2:
		var s0 := 0
		var d0 := 0
		for ut in 4:
			s0 += battle.stat_start[t * 4 + ut]
			d0 += battle.stat_dead[t * 4 + ut]
		row.append(str(s0))
		row.append(str(d0))
	for t in 2:
		for ut in 3:
			var su := battle.stat_unit(t, ut)
			row.append("%d/%d" % [su.x - su.y - battle.stat_fled(t, ut), su.x])
	if player:
		row.append(BattleSetup.SIDE_NAMES[player.team])
		row.append(str(player.total_kills))
		row.append(str(roundi(player.dmg_dealt)))
		row.append(str(roundi(player.dmg_taken)))
	else:
		row.append_array(PackedStringArray(["觀戰", "", "", ""]))      # i18n:off
	row.append(Lang.in_source(setup.summary) if setup else "")
	f.store_csv_line(row)


# ---------------------------------------------------------------------------
func _restart() -> void:
	get_tree().paused = false
	GameConfig.save_progress()
	if setup and setup.random_seed:
		setup.seed_value = randi() % 100000
		GameConfig.battle_seed = setup.seed_value
	GameConfig.keep_fresh_street()
	get_tree().reload_current_scene()


func _to_menu() -> void:
	get_tree().paused = false
	GameConfig.end_world_battle()
	GameConfig.save_progress()
	GameConfig.siege_mode = false
	GameConfig.siege_side = -1
	GameConfig.parade = false
	get_tree().change_scene_to_file(MENU_SCENE)


func _make_panel(title: String, width: float) -> VBoxContainer:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	_panel = root
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.5)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.10, 0.13, 0.94)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(22)
	pc.add_theme_stylebox_override("panel", sb)
	center.add_child(pc)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(width, 0)
	box.add_theme_constant_override("separation", 12)
	pc.add_child(box)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 30)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	return box


func _add_button(parent: Control, text: String, cb: Callable, min_w := 0.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, 42)
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b
