class_name WorldQuestsUi
extends RefCounted
## 任務的視窗：領主、鎮長、管家、村長託你的事，旅店（傭兵與工作），任務清單（大地圖按 J）。規則在 WorldQuests、WorldInn；視窗借 WorldMapUi 的（開著時時間停住）。

const WIDE := 820.0


# ---------------------------------------------------------------------------
# 入口
# ---------------------------------------------------------------------------
## 據點面板多一排按鈕：旅店、鎮長或管家，還有走進大廳、旅店、城裡的街道（WorldVisit）。換據點時用 town_changed 更新
static func town_row(ui: WorldMapUi, box: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	box.add_child(row)
	ui._button(row, "", func(): giver(ui, "office:" + ui._town_id), 160)
	ui._button(row, "旅店：傭兵與工作", func(): inn(ui, ui._town_id), 200)
	ui._button(row, "走進大廳", func(): WorldVisit.enter(ui.view, ui._town_id, "hall"), 100)
	ui._button(row, "走進旅店", func(): WorldVisit.enter(ui.view, ui._town_id, "inn"), 100)
	ui._button(row, "走進城裡", func(): WorldVisit.enter(ui.view, ui._town_id, "street"), 100)
	return row


static func town_changed(row: HBoxContainer, town: String) -> void:
	if town != "":
		(row.get_child(0) as Button).text = Lang.t("找{0}", [WorldQuests.office_name(town)])
		for i in [1, 3]:
			(row.get_child(i) as Button).visible = WorldInn.has(WorldDefs.settlement(town))


## 跟領主交談的視窗裡：有沒有事要託你
static func lord_button(ui: WorldMapUi, box: Control, id: String, back: Callable) -> void:
	var w: WorldState = ui.view.world
	if WorldQuests.on() and w.party(id)["nation"] == w.player()["nation"]:
		ui._button(box, "「有什麼事要我去辦嗎？」", func(): giver(ui, "lord:" + id, back), 420)


# ---------------------------------------------------------------------------
# 視窗
# ---------------------------------------------------------------------------
## 一位託你辦事的人。back = 離開時回到哪個視窗（不寫就關掉）
static func giver(ui: WorldMapUi, key: String, back := Callable(), said := "") -> void:
	var w: WorldState = ui.view.world
	var box := ui._open_window(WorldQuests.who(w, key))
	if said != "":
		_text(ui, box, said, 18, Color(0.6, 1.0, 0.6))
	_jobs(ui, box, key, func(t := ""): giver(ui, key, back, t))
	ui._button(box, "離開", back if back.is_valid() else ui.close_menu, 420)


## 旅店。part = "men" 只談傭兵、"work" 只談工作（在室內分別找傭兵、老闆），不寫就都有
static func inn(ui: WorldMapUi, town: String, said := "", part := "") -> void:
	var w: WorldState = ui.view.world
	var s := WorldDefs.settlement(town)
	var me := w.player()
	var box := ui._open_window(Lang.t("{0}　旅店", [s["name"]]))
	ui._label(box, 18).text = Lang.t("金幣 {0}　｜　部隊 {1}／{2} 人　｜　每天軍餉 {3} 金", [w.eco["gold"], WorldEco.heads(me), WorldEco.limit(w), WorldEco.wages(me)])
	if said != "":
		_text(ui, box, said, 18, Color(0.6, 1.0, 0.6))
	var again := func(t := ""): inn(ui, town, t, part)
	if part != "work":
		_mercs(ui, box, town, again)
	if part != "men":
		_head(ui, box, "工作")
		_jobs(ui, box, "inn:" + town, again)
		if WorldCompanions.on():
			WorldCompanionsUi.inn(ui, box, town, again)
			ui._button(box, "「有沒有人想找隊伍？」", func(): WorldCompanionsUi.rumors(ui, again), 420)
		ui._button(box, "「最近有什麼消息？」", func(): WorldRumorsUi.news(ui, town, again), 420)
	ui._button(box, "離開（Esc）", ui.close_menu, 420)


## 找工作的傭兵
static func _mercs(ui: WorldMapUi, box: Control, town: String, again: Callable) -> void:
	var w: WorldState = ui.view.world
	var s := WorldDefs.settlement(town)
	var me := w.player()
	_head(ui, box, Lang.t("傭兵（{0} 天後換一批）", [ceili(WorldEco.restock_hours(w, s) / 24.0)]))
	var bands := WorldInn.bands(w, s)
	if bands.is_empty():
		ui._label(box, 16).text = "這幾天沒有找工作的傭兵"
	else:
		var g := WorldEcoUi._grid(ui, box, ["", "兵種", "剩下", "一人", "日餉", ""])
		for b in bands:
			var ld: String = b["loadout"]
			var cells: Array = [b["name"], Lang.t("{0}（{1}）", [TroopTree.plain_name(UnitDefs.get_def(UnitDefs.index_of(ld))), ui._nation(ld.get_slice(":", 1))]),
				str(b["left"]), str(b["price"]), str(WorldEco.wage(ld))]
			for v in cells:
				ui._label(g, 16).text = v
			var row := HBoxContainer.new()
			g.add_child(row)
			var room: int = mini(b["left"], mini(WorldEco.limit(w) - WorldEco.heads(me), int(w.eco["gold"]) / int(b["price"])))
			for n in [1, 5]:
				WorldEcoUi._small(ui, row, "＋%d" % n, room < 1, func():
					WorldEcoUi._change(ui, func(): WorldInn.hire(w, s, b["i"], n))
					again.call())
			WorldEcoUi._small(ui, row, "全部", room < int(b["left"]) or room < 1, func():
				WorldEcoUi._change(ui, func(): WorldInn.hire(w, s, b["i"], b["left"]))
				again.call(), 64.0)


## 這位託你的事：手上的、還可以接的。again(要顯示的話) = 做完動作後重開視窗
static func _jobs(ui: WorldMapUi, box: Control, key: String, again: Callable) -> void:
	var w: WorldState = ui.view.world
	for q in WorldQuests.from(w, key):
		_text(ui, box, Lang.t("進行中「{0}」：{1}　（剩 {2} 天）", [WorldQuests.title(w, q), WorldQuests.goal(w, q), WorldQuests.days_left(w, q)]), 16, Color(1.0, 0.9, 0.6))
		if q["kind"] == "recruits":
			ui._button(box, Lang.t("交出 {0} 個{1}", [q["n"], WorldQuests.troop_text(q)]), func():
				var before := WorldMapParty.men(w.player())
				var said := WorldQuests.hand_over(w, q)
				ui.view.roster_changed(before)
				again.call(said), 420).disabled = WorldQuests.fit(w, q) < int(q["n"])
	var why := WorldQuests.closed(w, key)
	if why != "":
		_text(ui, box, why, 16)
		return
	var list := WorldQuests.board(w, key)
	if list.is_empty():
		_text(ui, box, "現在沒有別的事要託你，過幾天再來" if not WorldQuests.from(w, key).is_empty() else "現在沒有事要託你，過幾天再來", 16)
	var full: bool = w.quests["on"].size() >= WorldQuests.MAX
	for q in list:
		_text(ui, box, WorldQuests.pitch(w, q), 18)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		box.add_child(row)
		WorldEcoUi._small(ui, row, "接下", full, func():
			WorldQuests.accept(w, q)
			again.call(Lang.t("接下「{0}」，按 J 看任務", [WorldQuests.title(w, q)])), 90.0)
		ui._label(row, 16).text = Lang.t("{0}　｜　{1}　｜　期限 {2} 天", [WorldQuests.KINDS[q["kind"]]["name"], WorldQuests.pay_text(q), q["days"]])
	if full and not list.is_empty():
		_text(ui, box, Lang.t("手上已經有 {0} 件事，先辦完或放棄幾件", [WorldQuests.MAX]), 16)


## 任務清單
static func journal(ui: WorldMapUi, asked := -1) -> void:
	var w: WorldState = ui.view.world
	var on: Array = w.quests["on"]
	var box := ui._open_window(Lang.t("任務（{0}／{1}）", [on.size(), WorldQuests.MAX]))
	if on.is_empty():
		_text(ui, box, "手上沒有任務。去自己國家的城鎮、城堡、村莊、旅店，或找領主談話，都可能有人託你辦事。", 16)
	for q in on:
		_head(ui, box, Lang.t("{0}　（剩 {1} 天）", [WorldQuests.title(w, q), WorldQuests.days_left(w, q)]))
		_text(ui, box, WorldQuests.goal(w, q), 16)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var at := WorldQuests.spots(w, q)
		if not at.is_empty():
			WorldEcoUi._small(ui, row, "看在哪裡", false, func():
				ui.close_menu()
				ui.look(at[0]), 100.0)
		WorldEcoUi._small(ui, row, "確定放棄？" if asked == q["id"] else "放棄", false, func():
			if asked != q["id"]:
				journal(ui, q["id"])
				return
			var said := WorldQuests.drop(w, q)
			journal(ui)
			ui.toast(said, 4.0), 110.0)
		ui._label(row, 16).text = Lang.t("{0}託的　｜　{1}", [WorldQuests.who(w, q["from"]), WorldQuests.pay_text(q)])
	ui._button(box, "關閉（Esc）", ui.close_menu, 420)


static func _head(ui: WorldMapUi, box: Control, text: String) -> void:
	var l := ui._label(box, 18)
	l.text = text
	l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))


static func _text(ui: WorldMapUi, box: Control, text: String, size: int, c := Color.WHITE) -> void:
	var l := ui._label(box, size)
	l.text = text
	l.custom_minimum_size.x = WIDE
	l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	l.add_theme_color_override("font_color", c)
