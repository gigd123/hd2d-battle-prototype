class_name WorldEcoUi
extends RefCounted
## 徵兵與糧食的視窗、上方狀態列的錢與糧。規則在 WorldEco；視窗借 WorldMapUi 的（開著時時間停住）。
## 之後的商店（盔甲、武器、馬匹）也接在這裡。

const LINES := ["步兵", "弓兵", "騎兵"]


static func status(w: WorldState) -> String:
	var me := w.player()
	var days := WorldEco.food_days(w)
	var out := Lang.t("金幣 {0}（每天軍餉 {1}）　｜　糧食 {2} 份，夠吃 {3} 天", [w.eco["gold"], WorldEco.wages(me), int(w.eco["food"]), "%.1f" % days])
	var income := WorldEco.income(w)
	if income > 0:
		out += "　｜　" + Lang.t("暫管據點每天收 {0} 金", [income])
	if WorldEco.hungry(w):
		out += "　！沒東西吃"
	elif days < 2.0 and me["inside"] == "":
		out += "　！快沒糧了"
	if int(w.eco["late"]) > 0 or int(w.eco["gold"]) < WorldEco.wages(me):
		out += "　！發不出軍餉"
	return out


static func show(ui: WorldMapUi, id: String) -> void:
	var w: WorldState = ui.view.world
	var s := WorldDefs.settlement(id)
	var me := w.player()
	var box := ui._open_window(Lang.t("{0}　徵兵與糧食", [s["name"]]))
	var again := func(): show(ui, id)
	var info := ui._label(box, 18)
	info.text = Lang.t("金幣 {0}　｜　部隊 {1}／{2} 人　｜　每天軍餉 {3} 金、吃 {4} 份糧", [w.eco["gold"], WorldEco.heads(me), WorldEco.limit(w), WorldEco.wages(me), WorldEco.eaters(me)])
	var lead := HBoxContainer.new()
	lead.add_theme_constant_override("separation", 12)
	box.add_child(lead)
	var st: CharacterStats = GameConfig.char_stats["knight"]
	ui._label(lead, 16).text = Lang.t("部隊上限 {0} ＝ 基本 {1}＋統率 {2} 點 {3}＋聲望 {4} 點 {5}　｜　等級 {6}，未分配技能點 {7}",
		[WorldEco.limit(w), WorldEco.LIMIT, st.skill("command"), WorldEco.command(), w.eco["renown"], WorldEco.renown_men(w), st.level, st.points])
	_small(ui, lead, "統率 ＋1", st.points <= 0 or st.skill("command") >= CharacterStats.SKILL_MAX, func():
		st.spend_point("command")
		GameConfig.save_progress()
		again.call(), 100.0)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 48)
	box.add_child(cols)
	# 左：徵兵
	var left := VBoxContainer.new()
	cols.add_child(left)
	ui._label(left, 18).text = Lang.t("可以徵的人（{0} 天後換一批）", [ceili(WorldEco.restock_hours(w, s) / 24.0)])
	var g := _grid(ui, left, ["兵種", "", "剩下", "價錢", "日餉", ""])
	for o in WorldEco.offers(w, s):
		var ld: String = o["loadout"]
		_troop(ui, g, ld)
		for v in [str(o["left"]), str(o["price"]), str(WorldEco.wage(ld))]:
			ui._label(g, 16).text = v
		var row := HBoxContainer.new()
		g.add_child(row)
		for n in [1, 5]:
			_small(ui, row, "＋%d" % n, o["left"] <= 0 or w.eco["gold"] < o["price"] or WorldEco.heads(me) >= WorldEco.limit(w), func():
				_change(ui, func(): WorldEco.hire(w, s, ld, n))
				again.call())
	# 右：自己的部隊
	var right := VBoxContainer.new()
	cols.add_child(right)
	ui._label(right, 18).text = "你的部隊（遣散不退錢，傷兵先走）"
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, clampf((me["troops"].size() + 1) * 40.0, 80.0, 440.0))
	right.add_child(scroll)
	g = _grid(ui, scroll, ["兵種", "", "健康", "傷兵", "日餉", ""])
	for r in me["troops"]:
		var ld: String = r["loadout"]
		_troop(ui, g, ld)
		for v in [str(r["n"]), str(r["w"]), str(WorldEco.wage(ld))]:
			ui._label(g, 16).text = v
		var row := HBoxContainer.new()
		g.add_child(row)
		for n in [1, 5]:
			_small(ui, row, "－%d" % n, false, func():
				_change(ui, func(): WorldEco.dismiss(w, ld, n))
				again.call())
	if s["kind"] == "village":
		ui._button(box, "找村長：有沒有事要幫忙", func(): WorldQuestsUi.giver(ui, "office:" + id, again), 420)
	# 下：糧食
	var food := HBoxContainer.new()
	food.add_theme_constant_override("separation", 12)
	box.add_child(food)
	ui._label(food, 18).text = Lang.t("糧食 {0} 份，夠吃 {1} 天（最多帶 {2} 天）　每 10 份 {3} 金", [int(w.eco["food"]), "%.1f" % WorldEco.food_days(w), int(WorldEco.CARRY_DAYS), "%.1f" % (WorldEco.food_price(s) * 10.0)])
	for d in [1, 5, 20]:
		var n: int = mini(WorldEco.eaters(me) * d, WorldEco.food_room(w))
		_small(ui, food, Lang.t("買 {0} 天份", [d]) if d < 20 else "買滿", n <= 0 or w.eco["gold"] <= 0, func():
			WorldEco.buy_food(w, s, n)
			again.call(), 100.0)
	var n := 0
	for k in w.eco["goods"]:
		n += int(w.eco["goods"][k])
	ui._button(box, Lang.t("部隊與升級（{0} 人可以升級）", [WorldUpgrade.ready_all(me)]), func(): WorldUpgradeUi.show(ui, again), 420)
	ui._button(box, Lang.t("賣裝備（{0} 件）", [n]), func(): show_goods(ui, id), 420).disabled = n == 0
	ui._button(box, "離開（Esc）", ui.close_menu, 420)


## 賣掉撿到的裝備
static func show_goods(ui: WorldMapUi, id: String) -> void:
	var w: WorldState = ui.view.world
	var s := WorldDefs.settlement(id)
	var goods: Dictionary = w.eco["goods"]
	var box := ui._open_window(Lang.t("{0}　賣裝備", [s["name"]]))
	ui._label(box, 18).text = Lang.t("金幣 {0}", [w.eco["gold"]])
	if s["kind"] == "village":
		ui._label(box, 16).text = "村莊出的價錢比較低，城堡、城鎮賣得比較好"
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(520, clampf((goods.size() + 1) * 38.0, 80.0, 480.0))
	box.add_child(scroll)
	var g := _grid(ui, scroll, ["裝備", "種類", "件數", "一件賣", ""])
	var sum := 0
	for k in WorldLoot.sorted(goods):
		var one := WorldLoot.sell_price(k, s)
		sum += one * int(goods[k])
		for v in [WorldLoot.title(k), {"weapon": "武器", "shield": "盾牌", "armor": "盔甲", "horse": "馬匹"}[k.get_slice(":", 0)], str(goods[k]), str(one)]:
			ui._label(g, 16).text = v
		var row := HBoxContainer.new()
		g.add_child(row)
		for c in [["賣 1", 1], ["全賣", 1 << 30]]:
			_small(ui, row, c[0], false, func():
				WorldLoot.sell(w, s, k, c[1])
				show_goods(ui, id), 64.0)
	ui._button(box, Lang.t("全部賣掉（{0} 金）", [sum]), func():
		WorldLoot.sell_all(w, s)
		show(ui, id), 420).disabled = goods.is_empty()
	ui._button(box, "回到徵兵與糧食", func(): show(ui, id), 420)


static func _change(ui: WorldMapUi, act: Callable) -> void:
	var before := WorldMapParty.men(ui.view.world.player())
	act.call()
	ui.view.roster_changed(before)


static func _grid(ui: WorldMapUi, parent: Node, heads: Array) -> GridContainer:
	var g := GridContainer.new()
	g.columns = heads.size()
	g.add_theme_constant_override("h_separation", 18)
	parent.add_child(g)
	for h in heads:
		var l := ui._label(g, 16)
		l.text = h
		l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	return g


static func _troop(ui: WorldMapUi, g: GridContainer, loadout: String) -> void:
	var d := UnitDefs.get_def(UnitDefs.index_of(loadout))
	ui._label(g, 16).text = TroopTree.plain_name(d)
	ui._label(g, 16).text = LINES[int(d["unit"])]


static func _small(ui: WorldMapUi, row: Control, text: String, off: bool, cb: Callable, w := 44.0) -> void:
	var b := ui._button(row, text, cb, w)
	b.custom_minimum_size.y = 32
	b.disabled = off
