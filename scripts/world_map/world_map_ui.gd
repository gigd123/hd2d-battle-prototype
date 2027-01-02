class_name WorldMapUi
extends CanvasLayer
## 大地圖的介面：上方狀態列、右下時間按鈕、滑鼠提示、據點面板、Esc 選單。只讀 view.world，操作都呼叫 view。

const UNITS := ["步兵", "弓兵", "騎兵"]

var view: Node3D                           # world_map_view.gd
var _top: Label
var _tip: PanelContainer
var _tip_text: Label
var _wait_btn: Button
var _speed_btns: Array[Button] = []
var _toast: Label
var _toast_t := 0.0
var _town: PanelContainer
var _town_title: Label
var _town_grid: GridContainer
var _town_note: Label
var _town_wait: Button
var _town_id := ""
var _town_key := ""                        # 名冊有變才重畫
var _menu: Control = null
var _confirm_new := false
var _troops_btn: Button = null             # 部隊與升級；只有有經濟的地圖有
var _skills_btn: Button = null            # 隊伍技能，同上
var _quest_btn: Button = null
var _town_quest: HBoxContainer = null       # 據點面板：旅店、鎮長或管家
var _locked := false                       # 開著的視窗一定要選一個，不能按 Esc 關掉
var foe := ""                              # 遭遇視窗正開著的對手（"" = 沒有），背景先讀這一場的圖
var others: Array = []                     # 那一場一起上的其他軍隊（兩邊的友軍）
var _news: Label
var _news_lines: Array[String] = []
var _walk_key := []                        # 提示裡的路程只在換目標、換位置時重算
var _walk_text := ""
var show_lords := false                    # 全圖寫據點名字還是領主名字


func _ready() -> void:
	var top := _panel(Control.PRESET_TOP_LEFT, Vector2(16, 12))
	_top = _label(top, 18)
	var bar := _panel(Control.PRESET_BOTTOM_RIGHT, Vector2(-16, -16))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	bar.add_child(row)
	_wait_btn = _button(row, "等待", func(): view.toggle_wait(), 136)
	for k in view.SPEEDS.size():
		_speed_btns.append(_button(row, "×%d" % view.SPEEDS[k], func(): view.speed_i = k, 52))
	if WorldEco.on():
		_troops_btn = _button(row, "部隊（U）", show_troops, 120)
		_skills_btn = _button(row, "技能（K）", show_skills, 100)
		_button(row, "裝備（I）", show_gear, 100)
		_button(row, "夥伴（P）", show_mates, 100)
	if WorldQuests.on():
		_quest_btn = _button(row, "任務（J）", show_quests, 100)
	if WorldDiplomacy.on():
		_button(row, "外交（N）", show_diplomacy, 100)
	_button(row, "選單", toggle_menu, 80)
	var hint := _label(self, 14)
	hint.text = "左鍵：移動　空白鍵：等待　123：速度　WASD：看別處\nF：回自己　滾輪：遠近" + ("　M：全圖" if WorldDefs.grid else "")
	hint.modulate = Color(1, 1, 1, 0.7)
	hint.add_theme_constant_override("outline_size", 5)
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	_news = _label(self, 15)
	_news.add_theme_constant_override("outline_size", 6)
	_news.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	_news.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	_news.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_news.offset_bottom = -64
	_toast = _label(self, 22)
	_toast.add_theme_constant_override("outline_size", 8)
	_toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.offset_top = 96
	_build_town()
	_tip = _panel(Control.PRESET_TOP_LEFT, Vector2.ZERO)
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_text = _label(_tip, 16)


func _panel(preset: int, off: Vector2) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.10, 0.13, 0.90)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(12)
	pc.add_theme_stylebox_override("panel", sb)
	add_child(pc)
	pc.set_anchors_and_offsets_preset(preset)
	pc.position += off
	if preset == Control.PRESET_BOTTOM_RIGHT:
		pc.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		pc.grow_vertical = Control.GROW_DIRECTION_BEGIN
	return pc


func _label(parent: Node, size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


## 按鈕不搶鍵盤焦點：不然點過之後按空白鍵會變成再按一次按鈕
func _button(parent: Node, text: String, cb: Callable, w := 0.0) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(w, 40)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func toast(text: String, sec := 2.5) -> void:
	_toast.text = text
	_toast_t = sec


## 左下角的消息（領主之間的戰況），留最近 5 則
func add_news(text: String) -> void:
	_news_lines.append(text)
	_news_lines = _news_lines.slice(-5)
	_news.text = "\n".join(_news_lines)


# ---------------------------------------------------------------------------
# 每幀更新
# ---------------------------------------------------------------------------
func refresh() -> void:
	var w: WorldState = view.world
	var me := w.player()
	var wounded := WorldState.count(me, "w")
	_top.text = "%s　%s　｜　兵力 %d／%d%s　｜　%s　速度 %.1f" % [w.date_text(),
		"" if view.running() else "（暫停）", WorldState.count(me, "n"), WorldEco.limit(w) if WorldEco.on() else WorldState.count(me, "cap"),
		"（傷兵 %d）" % wounded if wounded > 0 else "",
		BattleTerrain.TYPE_NAMES[WorldDefs.terrain_at(me["pos"])], WorldState.speed(me)]
	if WorldEco.on():
		_top.text += "\n" + WorldEcoUi.status(w)
	if WorldDefs.grid and view.moving():
		_top.text += "　｜　還要走 " + _days(WorldState.hours_left(me))
	_wait_btn.text = "停下（空白鍵）" if view.moving() else ("停止等待" if view.waiting else "等待（空白鍵）")
	for k in _speed_btns.size():
		_speed_btns[k].modulate = Color(1.0, 0.85, 0.4) if k == view.speed_i else Color.WHITE
	if _troops_btn:
		var ready := WorldUpgrade.ready_all(me)
		_troops_btn.text = Lang.t("部隊（U）　{0} 人可升級", [ready]) if ready > 0 else "部隊（U）"
		_troops_btn.modulate = Color(0.6, 1.0, 0.6) if ready > 0 else Color.WHITE
	if _skills_btn:
		var left: int = GameConfig.char_stats["knight"].points
		_skills_btn.text = Lang.t("技能（K）　{0} 點", [left]) if left > 0 else "技能（K）"
		_skills_btn.modulate = Color(0.6, 1.0, 0.6) if left > 0 else Color.WHITE
	if _quest_btn:
		var on: int = w.quests["on"].size()
		_quest_btn.text = Lang.t("任務（J）　{0}", [on]) if on > 0 else "任務（J）"
	_toast_t -= get_process_delta_time()
	_toast.visible = _toast_t > 0.0
	_refresh_tip()
	if _town_id != "":
		_refresh_town()


func _refresh_tip() -> void:
	var at := get_viewport().get_mouse_position()
	var hit: Dictionary = {}
	if _menu == null and get_viewport().gui_get_hovered_control() == null:
		hit = view.pick(at)
	_tip.visible = not hit.is_empty()
	if hit.is_empty():
		return
	if hit["kind"] == "town":
		var s := WorldDefs.settlement(hit["id"])
		var inside: Array[String] = []
		for p in view.world.parties:
			if p["inside"] == s["id"] and view.sees(p):      # 遠處的城裡有誰，玩家不會知道
				inside.append(p["name"])
		_tip_text.text = "%s（%s・%s）%s" % [s["name"], _nation_now(WorldSiege.nation(view.world, s)), {"city": "城", "castle": "堡", "village": "村莊，屬於" + WorldDefs.settlement(s.get("town", s["id"]))["name"]}[s["kind"]],
			"\n駐留：" + "、".join(inside) if not inside.is_empty() else ""]
		_tip_text.text += _held_by(s)
		for l in WorldDefs.lords_at(s["id"]).filter(func(q): return WorldBonds.serves(view.world, q)) if WorldSiege.nation(view.world, s) == s["nation"] else []:
			_tip_text.text += "\n%s：%s（編成 %d 人）" % ["機動" if l.get("field", false) else ("領主" if s["kind"] == "village" else "鎮守"), l["name"], l["size"]]
		if WorldDefs.grid and not view.running():
			_tip_text.text += _walk_to(s)
	else:
		_tip_text.text = party_tip(view.world.party(hit["id"]))
	_tip.reset_size()
	var lim := get_viewport().get_visible_rect().size - _tip.size
	_tip.position = (at + Vector2(18, 18)).clamp(Vector2.ZERO, lim)


## 滑鼠指著一支軍隊時的說明；別國的看得出多少照斥侯技能
func party_tip(p: Dictionary) -> String:
	var by := WorldState.by_unit(p)
	var exact := WorldSkills.knows(view.world, p, WorldSkills.SCOUT_COUNT)
	var parts: Array[String] = []
	for u in 3 if exact else 0:
		parts.append("%s %d" % [UNITS[u], by[u]])
	if not exact and WorldSkills.knows(view.world, p, WorldSkills.SCOUT_MIX):
		parts.append(WorldSkills.mix_text(p))
	var wd := WorldState.count(p, "w") if exact else 0
	var goal := WorldSkills.knows(view.world, p, WorldSkills.SCOUT_GOAL)      # 別國在打什麼主意，斥侯夠好才知道
	var out := "%s（%s）\n%s 人%s%s\n速度 %.1f%s" % [p["name"], _nation_now(p["nation"]), WorldSkills.men_text(view.world, p),
		"＋傷兵 %d" % wd if wd > 0 else "", "：" + "、".join(parts) if not parts.is_empty() else "", WorldState.speed(p),
		"　交戰中，%s，走過去可以參戰" % WorldFight.mood(view.world, p) if p["fight"] != "" else ("　" + WorldLords.PLAN_NAMES[p["plan"]] if p["plan"] != "" and goal else "")]
	var way := WorldSkills.heading_text(view.world, p) if goal and WorldEco.on() and p["nation"] != view.world.player()["nation"] else ""
	if way != "":
		out += "\n" + Lang.t(way)
	if WorldBonds.is_lord(p["id"]):
		out += "\n" + Lang.t("好感 {0}　{1}", [WorldBonds.of(view.world, p["id"]), WorldBonds.nature_text(p["id"])])
	return out


## 易主、守軍、圍城
func _held_by(s: Dictionary) -> String:
	if not WorldSiege.on():
		return ""
	var w: WorldState = view.world
	var out := ""
	var who := WorldSiege.keeper(w, s)
	if not who.is_empty():
		out += ("\n原屬%s，被 %s 佔據" if WorldTribes.has(who["nation"]) else "\n原屬%s，由 %s 暫管") % [_nation(s["nation"]), who["name"]]
	if s["kind"] == "village":
		return out
	if view.sees({"id": s["id"], "pos": s["at"]}):      # 遠處的守軍有多少，玩家不會知道
		out += "\n守軍：%d／%d" % [WorldSiege.guard(w, s), WorldSiege.guard_cap(s)]
	var g := WorldSiege.at(w, s["id"])
	if not g.is_empty():
		out += "\n%s：%s" % ["正在攻城" if g["storm"] else "圍城", "、".join(WorldSiege.besiegers(w, s["id"]).map(func(p): return p["name"]))]
	var c := WorldCampaign.by_nation(w, w.player()["nation"])      # 只知道自己國家的計畫
	if not c.is_empty() and s["id"] in [c["rally"], c["target"]]:
		out += "\n我國大軍%s：%d 位領主" % ["在這裡集結" if s["id"] == c["rally"] and int(c["march"]) < 0 else "的目標" if s["id"] == c["target"] else "從這裡出發", c["who"].size()]
	return out


## 從現在的位置走到據點要多久（找路要幾毫秒，所以記下來）
func _walk_to(s: Dictionary) -> String:
	var me: Dictionary = view.world.player()
	if me["pos"].distance_to(WorldState.gate(s)) < 1.0:
		return ""
	var key := [s["id"], me["pos"]]
	if key != _walk_key:
		_walk_key = key
		var path := WorldDefs.grid.find_path(me["pos"], WorldState.gate(s))
		_walk_text = "\n走過去要 " + _days(WorldState.path_hours(me, path)) if not path.is_empty() else "\n走不到"
	return _walk_text


static func _days(h: float) -> String:
	return "%.1f 天" % (h / 24.0) if h >= 24.0 else "%d 小時" % ceili(h)


func _nation(id: String) -> String:
	return "強盜" if id == WorldBandits.NATION else TroopTree.faction(id)["name"]


## 國名後面加上跟我國的關係：「承胤帝國・交戰」
func _nation_now(id: String) -> String:
	var t := WorldDiplomacy.tag(view.world, id)
	return _nation(id) + ("・" + Lang.t(t) if t != "" else "")


# ---------------------------------------------------------------------------
# 據點面板
# ---------------------------------------------------------------------------
func _build_town() -> void:
	_town = _panel(Control.PRESET_TOP_LEFT, Vector2(16, 98 if WorldEco.on() else 72))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_town.add_child(box)
	_town_title = _label(box, 24)
	_town_grid = GridContainer.new()
	_town_grid.columns = 4
	_town_grid.add_theme_constant_override("h_separation", 24)
	box.add_child(_town_grid)
	_town_note = _label(box, 16)
	var row := HBoxContainer.new()
	box.add_child(row)
	if WorldEco.on():
		_button(row, "徵兵與糧食", func(): WorldEcoUi.show(self, _town_id), 130)
		_button(row, "商店", func(): WorldShopUi.show(self, _town_id), 80)
	if WorldBonds.on():
		_button(row, "與領主交談", func(): WorldBondsUi.in_town(self, _town_id), 130)
	_town_wait = _button(row, "", func(): view.toggle_wait(), 200)
	_button(row, "出城", func(): view.leave_town(), 100)
	if WorldQuests.on():
		_town_quest = WorldQuestsUi.town_row(self, box)
	_town.visible = false


## id = "" 關掉
func show_town(id: String) -> void:
	_town_id = id
	_town_key = ""
	_town.visible = id != ""
	if _town_quest:
		WorldQuestsUi.town_changed(_town_quest, id)


func _refresh_town() -> void:
	var me: Dictionary = view.world.player()
	var miss := WorldState.missing(me)
	_town_wait.text = "停止休整" if view.waiting else "休整補兵"
	_town_note.text = "還缺 %d 人，每小時補 %d 人；傷兵在這裡恢復較快" % [miss, int(WorldDefs.REFILL_PER_HOUR)] if miss > 0 \
		else ("兵額已滿，傷兵恢復中" if WorldState.count(me, "w") > 0 else "兵額已滿")
	if WorldEco.on():
		_town_wait.text = "停止休整" if view.waiting else "休整"
		_town_note.text = "在城裡照市價吃飯，傷兵恢復較快；補人要自己徵兵"
	var key := str(me["troops"])
	if key == _town_key:
		return
	_town_key = key
	var s := WorldDefs.settlement(_town_id)
	_town_title.text = "%s（%s）" % [s["name"], _nation(WorldSiege.nation(view.world, s))]
	for c in _town_grid.get_children():
		_town_grid.remove_child(c)
		c.queue_free()
	for h in ["兵種", "健康", "傷兵", "日餉" if WorldEco.on() else "編成"]:
		_label(_town_grid, 16).text = h
		_town_grid.get_child(-1).add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	for r in me["troops"]:
		for v in [TroopTree.plain_name(UnitDefs.get_def(UnitDefs.index_of(r["loadout"]))), str(r["n"]), str(r["w"]), str(WorldEco.wage(r["loadout"]) if WorldEco.on() else r["cap"])]:
			_label(_town_grid, 16).text = v
	_town.reset_size()


# ---------------------------------------------------------------------------
# Esc 選單
# ---------------------------------------------------------------------------
func menu_open() -> bool:
	return _menu != null


func close_menu() -> void:
	if _menu:
		_menu.queue_free()
		_menu = null
	_locked = false
	foe = ""
	others = []


## 部隊與升級的視窗。別的視窗開著時不理會
func show_troops() -> void:
	if WorldEco.on() and _menu == null:
		WorldUpgradeUi.show(self)


## 人物技能與隊伍技能的視窗
func show_skills() -> void:
	if WorldEco.on() and _menu == null:
		WorldSkillsUi.show(self)


## 夥伴與職位
func show_mates() -> void:
	if WorldCompanions.on() and _menu == null:
		WorldCompanionsUi.show(self)


## 任務清單
func show_quests() -> void:
	if WorldQuests.on() and _menu == null:
		WorldQuestsUi.journal(self)


## 五國現在誰跟誰打仗
func show_diplomacy() -> void:
	if WorldDiplomacy.on() and _menu == null:
		WorldDiplomacyUi.show(self)


## 自己的裝備
func show_gear() -> void:
	if WorldEco.on() and _menu == null:
		WorldShopUi.show_gear(self)


## 把鏡頭移到地圖上的一個地方
func look(at: Vector2) -> void:
	view.look(at)


## 蓋住畫面的視窗（選單、遭遇、戰報共用，開著時時間停住）。Esc 關掉
func _open_window(title: String) -> VBoxContainer:
	close_menu()
	_menu = ColorRect.new()
	(_menu as ColorRect).color = Color(0, 0, 0, 0.5)
	add_child(_menu)
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	_menu.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.10, 0.13, 0.96)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(24)
	pc.add_theme_stylebox_override("panel", sb)
	center.add_child(pc)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	pc.add_child(box)
	var t := _label(box, 30)
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return box


## 遇上敵軍：開戰、自動結算、離開。caught = 對方追上你，要離開可能有代價
func show_encounter(enemy: String, caught := false, friend := "") -> void:
	var w: WorldState = view.world
	var me := w.player()
	var peace := not WorldDiplomacy.hostile(w, me["nation"], w.party(enemy)["nation"])
	var us := WorldBattle.our_side(w, friend, peace)
	var them := WorldFight.team(w, enemy, me["pos"], 0, WorldDefs.JOIN_ALL)
	var foe: Dictionary = them[0]
	var box := _open_window("加入 %s，對戰 %s" % [w.party(friend)["name"], WorldFight.title(them)] if friend != "" \
		else ("%s 追上你了" if caught else "遭遇 %s") % WorldFight.title(them))
	_locked = caught
	self.foe = enemy
	others = us.slice(1) + them.slice(1)
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 26)
	box.add_child(g)
	for h in ["", "合計", "步兵", "弓兵", "騎兵"]:
		_label(g, 18).text = h
	for t in [us, them]:
		if t.size() > 1:
			_army_row(g, "我方 %d 支軍隊" % t.size() if t == us else "敵方 %d 支軍隊" % t.size(), t, 18)
		for p in t:
			_army_row(g, ("　" if t.size() > 1 else "") + p["name"], [p], 16 if t.size() > 1 else 18)
	var terrain := WorldDefs.terrain_at(me["pos"])
	var land := WorldBattle.field_of(w, me["pos"], foe["id"])
	_label(box, 16).text = Lang.t("地形：{0}　兵力評估：{1}", [BattleTerrain.TYPE_NAMES[terrain] if land.is_empty() else Lang.t("{0}・{1}", [BattleTerrain.TYPE_NAMES[terrain], FieldLayout.find(terrain, land["id"])["name"]]),
		WorldBattle.odds_text(WorldFight.odds(us, them, terrain))])
	if not land.is_empty():
		var l := _label(box, 16)
		l.text = FieldLayout.hint(terrain, land["id"], land["ground"], 0)
		if land["ground"] != FieldLayout.EVEN:
			l.add_theme_color_override("font_color", Color(0.62, 0.90, 0.60) if land["ground"] == 0 else Color(1.0, 0.62, 0.45))
	var caps := WorldFight.field_caps(us, them)
	for t in 2:
		if [us, them][t].reduce(func(n, p): return n + WorldState.count(p, "n"), 0) > caps[t]:
			_label(box, 16).text = Lang.t("{0}人太多，一開始只有 {1} 人在場上，其他的分批進場", ["我方" if t == 0 else "敵方", caps[t]])
	if peace and not caught:
		WorldDiplomacyUi.warn(self, box, w.party(enemy)["nation"])
	if us.size() > 1:
		_label(box, 16).text = "友軍的士兵也聽你指揮；打輸或撤退時友軍一起退"
	if WorldState.count(me, "n") > 0:
		_button(box, "開戰", func(): view.fight(enemy, friend, caught), 420)
		_button(box, "自動結算（不進戰場，結果會比親自打稍差）", func():
			close_menu()
			view.auto_fight(enemy, friend, caught), 420)
	else:
		_label(box, 16).text = "沒有能上場的士兵"
	if not caught and friend == "" and WorldBonds.is_lord(enemy):
		_button(box, "交談", func(): WorldBondsUi.talk(self, enemy, func(): show_encounter(enemy)), 420)
	var leave := func():
		close_menu()
		view.withdraw(enemy, caught)
	if caught:
		var fast: bool = WorldState.speed(me) > WorldState.speed(foe)
		_button(box, "撤離（你比較快，不會有損失）" if fast else "撤離（對方比較快，會走散約一成的人）", leave, 420)
	else:
		_button(box, "離開", leave, 420)


## 幾支軍隊合計的一列：名稱、合計、步、弓、騎
func _army_row(g: GridContainer, title: String, armies: Array, font: int) -> void:
	var n := [0, 0, 0, 0]
	for p in armies:
		var by := WorldState.by_unit(p)
		n[0] += WorldState.count(p, "n")
		for u in 3:
			n[u + 1] += int(by[u])
	for v in [title] + n:
		_label(g, font).text = str(v)


## 走到別國領主的交戰旁邊：選要幫哪一邊
func show_join(sides: Array) -> void:
	var w: WorldState = view.world
	var box := _open_window("%s 與 %s 正在交戰" % [w.party(sides[0]["friend"])["name"], w.party(sides[1]["friend"])["name"]])
	_label(box, 16).text = "你不屬於任何一邊，可以選一邊參戰"
	for c in sides:
		var p := w.party(c["friend"])
		_button(box, "幫 %s（%s）" % [p["name"], _nation(p["nation"])], func():
			close_menu()
			show_encounter(c["enemy"], false, c["friend"]), 420)
	_button(box, "離開", close_menu, 420)


## 敵國據點門口：圍城、加入友軍的圍城；準備好了就能進攻
func show_siege(id: String) -> void:
	var w: WorldState = view.world
	var me := w.player()
	var s := WorldDefs.settlement(id)
	var ours: bool = WorldSiege.at(w, id).get("nation", "") == me["nation"]
	var in_it: bool = me["siege"] == id
	var us := WorldBattle.besieging(w, id)
	var them := WorldBattle.holding(w, id)
	var left := WorldSiege.prep_left(w, s)
	var box := _open_window(Lang.t("{0}（{1}）", [s["name"], _nation(WorldSiege.nation(w, s))]))
	others = us.slice(1) + them
	_siege_grid(box, us, them)
	_label(box, 16).text = Lang.t("兵力評估（算進城牆）：{0}", [WorldBattle.odds_text(WorldSiege.odds(w, us, s))])
	if in_it:
		_label(box, 16).text = Lang.t("攻城武器：{0}", [WorldSiege.built(w, id)["name"]])
	var why := WorldSiege.why_not(w, s)
	if why != "":
		_label(box, 16).text = why
	elif not in_it and WorldSiege.at(w, id).get("storm", false):
		_label(box, 16).text = "友軍正在攻打城牆，上面是雙方剩下的人"
		_button(box, "加入攻城，由你指揮", func():
			close_menu()
			WorldSiege.player_camp(w, s)
			view.waiting = true, 420)
	elif not in_it:
		_label(box, 16).text = "加入圍城：選要造的攻城武器（雲梯與攻城槌一定有）" if ours else "開始圍城：選要造的攻城武器（雲梯與攻城槌一定有）"
		for e in WorldSiege.ENGINES if WorldEco.on() else [WorldSiege.ENGINES[0]]:
			var tool: String = e["id"]
			var locked: bool = WorldSkills.level("engineering") < e["need"]
			var b := _button(box, Lang.t("{0}（工程 {1} 點解鎖）", [e["name"], e["need"]]) if locked else Lang.t("{0}：準備 {1} 小時", [e["name"], ceili(WorldSiege.prep_left(w, s, tool))]), func():
				close_menu()
				WorldSiege.player_camp(w, s, tool)
				view.waiting = true
				toast(Lang.t("在{0}外紮營。準備好會通知你，點這座據點可以撤圍", [s["name"]]), 5.0), 420)
			b.disabled = locked
	elif left > 0.0:
		_label(box, 16).text = Lang.t("還要準備 {0} 小時才能進攻", [ceili(left)])
	else:
		var coming := WorldSiege._with(w, us, s).size() - us.size()
		if coming > 0:
			_label(box, 16).text = Lang.t("還有 {0} 位領主在路上", [coming])
		_button(box, "進攻（進戰場）", func(): view.storm(id), 420)
		_button(box, "自動結算（不進戰場，結果會比親自打稍差）", func():
			close_menu()
			view.auto_storm(id), 420)
	if in_it:
		_button(box, "繼續圍城", func():
			close_menu()
			view.waiting = true, 420)
		_button(box, "撤圍", func():
			close_menu()
			WorldSiege.player_leave(w), 420)
	else:
		_button(box, "離開", close_menu, 420)


## 攻守兩邊各有誰
func _siege_grid(box: Control, att: Array, def: Array) -> void:
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 26)
	box.add_child(g)
	for h in ["", "合計", "步兵", "弓兵", "騎兵"]:
		_label(g, 18).text = h
	for t in [att, def]:
		if t.size() > 1:
			_army_row(g, Lang.t("攻方 {0} 支軍隊" if t == att else "守方 {0} 支軍隊", [t.size()]), t, 18)
		for p in t:
			_army_row(g, ("　" if t.size() > 1 else "") + p["name"], [p], 16 if t.size() > 1 else 18)


## 玩家待的據點要被攻打了：親自守、讓公式算、突圍。一定要選一個
func show_defend(id: String) -> void:
	var w: WorldState = view.world
	var s := WorldDefs.settlement(id)
	var us := WorldBattle.holding(w, id)
	var them := WorldBattle.besieging(w, id)
	var box := _open_window(Lang.t("敵軍開始攻打{0}", [s["name"]]))
	_locked = true
	others = us.slice(1) + them
	_siege_grid(box, them, us)
	_label(box, 16).text = Lang.t("兵力評估（算進城牆）：{0}", [WorldBattle.odds_text(1.0 / maxf(WorldSiege.odds(w, them, s), 0.001))])
	_button(box, "守城（進戰場）", func(): view.defend(id), 420)
	_button(box, "自動結算（不進戰場，結果會比親自打稍差）", func():
		close_menu()
		view.auto_defend(id), 420)
	_button(box, "突圍（走散約一成的人）", func():
		close_menu()
		view.break_out(id), 420)


## 戰報。lines 第一行是標題
func show_report(lines: Array[String]) -> void:
	var box := _open_window(lines[0])
	for l in lines.slice(1):
		_label(box, 18).text = l
	_button(box, "繼續（Esc）", close_menu, 420)


## 全圖（只有烘焙的地圖有）：國界、山、水、橋、據點與自己的位置。點一下把鏡頭移過去
func toggle_overview() -> void:
	if WorldDefs.grid == null:
		return
	if _menu:
		if _menu.has_meta("overview"):
			close_menu()
		return
	var box := _open_window("五國世界地圖")
	_menu.set_meta("overview", true)
	var pic := TextureRect.new()
	pic.texture = load(WorldGrid.DIR + WorldDefs.map + "_overview.png")
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_SCALE
	var view_size := get_viewport().get_visible_rect().size
	var k := minf((view_size.x - 120.0) / WorldDefs.size.x, (view_size.y - 252.0) / WorldDefs.size.y)
	pic.custom_minimum_size = WorldDefs.size * k
	box.add_child(pic)
	pic.add_child(_taken(k))
	var all: bool = view.sight() == INF        # 有可見範圍時附近只有幾支部隊，跟據點名字一起寫；全部看得到時太擠，用按鈕切換
	var pos := func(p: Vector2) -> Vector2: return (p + WorldDefs.size * 0.5) * k
	for s in WorldDefs.villages:
		_mark(pic, pos.call(s["at"]), "•", "", Color(1.0, 0.95, 0.75, 0.8), 12)
	for s in WorldDefs.settlements:
		var at: Vector2 = pos.call(s["at"])
		var text: String = "" if show_lords and all else s["name"]
		if s.get("capital", false):
			_mark(pic, at, "◉", "", _town_color(s, Color(1.0, 0.95, 0.75)))
			# 名字放圖示上面或下面、可以偏一點，挑壓到鄰近據點的圖示與名字最少的位置
			var half := Vector2(9.0 * String(s["name"]).length(), 8.0)
			var best := Vector2.ZERO
			var least := INF
			for off: Vector2 in [Vector2(0, -20), Vector2(0, 19), Vector2(20, -20), Vector2(-20, -20), Vector2(20, 19), Vector2(-20, 19)]:
				var here := Rect2(at + off - half, half * 2.0)
				var covered := 0.0
				for o in WorldDefs.settlements:
					if o != s:
						covered += here.intersection(Rect2(pos.call(o["at"]) - Vector2(18.0, 20.0), Vector2(36.0, 26.0))).get_area()
				if covered < least:
					least = covered
					best = off
			_mark(pic, at + best, "", text, Color(1.0, 0.95, 0.75))
			continue
		# 其他據點的名字寫在圖示上方
		var city: bool = s["kind"] == "city"
		_mark(pic, at, "■" if city else "▲", "", _town_color(s, Color(1.0, 0.95, 0.75)), 14)
		if not WorldSiege.at(view.world, s["id"]).is_empty():
			_mark(pic, at + Vector2(13.0, 0.0), "✕", "", Color(1.0, 0.35, 0.2), 16)
		_mark(pic, at - Vector2(0.0, 13.0), "", text, Color(1.0, 0.95, 0.75) if city else Color(0.92, 0.90, 0.84), 14 if city else 12)
	for w in WorldDefs.grid.info["walls"]:
		for e in w["gates"]:
			_mark(pic, pos.call(WorldGrid.vec(e["at"])), "◆", e["name"] if e["show"] else "", Color(1.0, 0.85, 0.65))
	var raid: Dictionary = view.world.raids["now"]      # 警報說的地方：守軍都知道，不受可見範圍限制
	if not raid.is_empty() and WorldSiege.nation(view.world, WorldDefs.settlement(raid["target"])) != raid["nation"]:
		_mark(pic, pos.call(WorldTribes.CAMPS[raid["target"]]) - Vector2(0.0, 40.0), "▼", "%s%s" % [_nation(raid["nation"]), "入侵" if raid["out"] else "集結中"], Color(1.0, 0.45, 0.25))
	for b in WorldDefs.grid.info["bridges"]:
		if b["big"]:
			_mark(pic, pos.call(WorldGrid.vec(b["at"])), "", b["name"], Color(0.85, 0.95, 1.0))
	if show_lords or not all:                  # 看得到的領主現在的位置；待在同一座據點的寫在一起
		var names := {}
		for p in view.world.parties:
			if p["id"] != WorldDefs.PLAYER and view.sees(p):
				var key: Variant = p["inside"] if p["inside"] != "" else p["id"]
				names[key] = names.get(key, []) + [p]
		for key in names:
			var p: Dictionary = names[key][0]
			_mark(pic, pos.call(p["pos"]), "●" if p["inside"] == "" else "", "" if p["id"] in raid.get("who", []) and p["inside"] == "" else "\n".join(names[key].map(func(q): return "%s %d" % [q["name"], WorldState.count(q, "n")])),
				(WorldDefs.NATION_COLOR[p["nation"]] as Color).lightened(0.55))
	for q in view.world.quests["on"]:
		for at in WorldQuests.spots(view.world, q):
			_mark(pic, pos.call(at) - Vector2(12.0, 6.0), "！", "", Color(1.0, 0.82, 0.2), 24)
	_mark(pic, pos.call(view.world.player()["pos"]), "★", "", Color(1.0, 0.8, 0.2))
	pic.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			view.look(e.position / k - WorldDefs.size * 0.5)
			close_menu())
	if all:
		_button(box, "改看據點名字" if show_lords else "改看領主現在的位置", func():
			show_lords = not show_lords
			close_menu()
			toggle_overview(), 260)
	_label(box, 16).text = ("" if all else "只標出你看得到的部隊。") + "點地圖：鏡頭移過去（F 回到自己）　★ 你　◉ 首都　■ 城鎮　▲ 城堡　• 村莊　◆ 長城關口　▼ 部落入侵　✕ 被圍攻　！ 任務　M 或 Esc 關閉"


## 易主的據點圖示用占領國的顏色
func _town_color(s: Dictionary, plain: Color) -> Color:
	var who := WorldSiege.nation(view.world, s)
	return plain if who == s["nation"] else (WorldDefs.NATION_COLOR[who] as Color).lightened(0.35)


static var _land := {}                     # 據點 id → 離它最近的那塊本國土地 [Rect2…]，湖和山不塗，只算被占走過的


## 被占走的據點，周圍的土地在全圖上塗成占領國的顏色
func _taken(k: float) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var todo := []
	for id in view.world.owners:
		if not _land.has(id):
			_land[id] = _land_of(WorldDefs.settlement(id))
		todo.append([_land[id], WorldDefs.NATION_COLOR[view.world.owners[id]["nation"]]])
	c.draw.connect(func():
		for e in todo:
			for r: Rect2 in e[0]:
				c.draw_rect(Rect2((r.position + WorldDefs.size * 0.5) * k, r.size * k), Color(e[1], 0.62)))
	return c


static func _land_of(s: Dictionary) -> Array:
	const STEP := 4.0
	const OUT := 40                            # 往外找幾格
	var peers := WorldDefs.settlements.filter(func(o): return o["nation"] == s["nation"] and o != s and o["at"].distance_to(s["at"]) < OUT * STEP * 2.0)
	var out: Array = []
	for y in range(-OUT, OUT + 1):
		var from := INF
		for x in range(-OUT, OUT + 2):         # 橫的一排連起來畫成一條
			var p: Vector2 = s["at"] + Vector2(x, y) * STEP
			var d := p.distance_to(s["at"])
			var mine: bool = x <= OUT and WorldDefs.grid.nation_at(p) == s["nation"] and (d < 15.0 or not WorldDefs.grid.blocked(p)) and peers.all(func(o): return p.distance_to(o["at"]) >= d)
			if mine and from == INF:
				from = p.x
			elif not mine and from != INF:
				out.append(Rect2(from - STEP * 0.5, p.y - STEP * 0.5, p.x - from, STEP))
				from = INF
	return out


func _mark(parent: Control, at: Vector2, icon: String, text: String, c: Color, size := 17) -> void:
	var l := _label(parent, size)
	l.text = icon + ("\n" if icon != "" and text != "" else "") + text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_constant_override("line_spacing", -4)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.05, 0.9))
	l.modulate = c
	l.reset_size()
	l.position = at - Vector2(l.size.x * 0.5, size * 0.7)


func toggle_menu() -> void:
	if _locked:
		return
	if _menu:
		close_menu()
		return
	_confirm_new = false
	var box := _open_window("五國世界地圖（試走）" if WorldDefs.grid else "大地圖（試作）")
	_button(box, "繼續（Esc）", toggle_menu, 340)
	if WorldBonds.on():
		_button(box, "領主一覽", func(): WorldBondsUi.roster(self), 340)
	_button(box, "存檔", func():
		toast("已存檔" if view.save() else "存檔失敗")
		toggle_menu(), 340)
	_button(box, "讀取存檔", func():
		toast("已讀取存檔" if view.load_save() else "沒有可以讀的存檔")
		toggle_menu(), 340)
	var nb := _button(box, "重新開局", func(): pass, 340)
	nb.pressed.connect(func():
		if not _confirm_new:
			_confirm_new = true
			nb.text = "確定重新開局？再按一次"
			return
		view.new_game()
		toggle_menu())
	_button(box, "測試：損失一半兵力", func():
		view.test_losses()
		toggle_menu(), 340)
	if WorldEco.on():
		_button(box, "測試：升 5 級", func():
			view.test_level()
			toggle_menu(), 340)
	if WorldDefs.grid:
		_button(box, "測試：部落現在就入侵（把我搬過去看）", func():
			toggle_menu()
			view.test_raid(), 340)
		_label(box, 16).text = "測試：看得到多遠的部隊（全部 = 跟以前一樣，遠處也不省算）"
		var sr := HBoxContainer.new()
		box.add_child(sr)
		for r: float in [45.0, -1.0, 90.0, 135.0, INF]:
			var sb := _button(sr, "全部" if r == INF else ("%d" % (WorldState.sight(view.world.player()) if r < 0.0 else r)), func():
				view.sight_test = r
				toggle_menu(), 64)
			sb.modulate = Color(1.0, 0.85, 0.4) if r == view.sight_test else Color.WHITE
		_label(box, 16).text = "測試：換到哪一國首都出發"
		var row := HBoxContainer.new()
		box.add_child(row)
		for s in WorldDefs.settlements:
			if s["capital"]:
				_button(row, (s["nation"] as String).to_upper() + " 國", func():
					view.start_from(s["id"])
					close_menu(), 64)
	_button(box, "存檔並回到初始選單", func(): view.to_menu(), 340)
