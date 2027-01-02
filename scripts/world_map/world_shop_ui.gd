class_name WorldShopUi
extends RefCounted
## 商店與裝備的視窗。規則在 WorldShop（買賣）、WorldGear（穿戴）。
##   show       據點的商店：左邊店裡的貨、右邊自己的行李；村莊只有右邊
##   show_gear  身上穿的與行李（大地圖按 I、右下「裝備」），到處都能換

const TABS := {"weapon": "武器", "shield": "盾牌", "armor": "盔甲", "horse": "馬匹", "food": "糧食"}
const GOOD := Color(0.6, 1.0, 0.6)
const POOR := Color(1, 1, 1, 0.55)


static func show(ui: WorldMapUi, id: String, tab := "weapon") -> void:
	var w: WorldState = ui.view.world
	var s := WorldDefs.settlement(id)
	var box := ui._open_window(Lang.t("{0}　商店", [s["name"]]))
	var again := func(): show(ui, id, tab)
	ui._label(box, 18).text = Lang.t("金幣 {0}　｜　{1} 天後換一批貨", [w.eco["gold"], ceili(WorldEco.restock_hours(w, s) / 24.0)]) if WorldShop.has_shop(s) \
		else Lang.t("金幣 {0}　｜　村莊只收東西、賣糧食，收購價比城裡低", [w.eco["gold"]])
	_worn_line(ui, box, w)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	box.add_child(bar)
	for k in TABS:
		var b := ui._button(bar, Lang.t("{0}（{1}）", [TABS[k], _bag(w, k).size()]) if k != "food" else str(TABS[k]), func(): show(ui, id, k), 130)
		b.toggle_mode = true
		b.set_pressed_no_signal(k == tab)
	if tab == "weapon":
		_carried(ui, box, w, again)
	if tab == "food":
		_food(ui, box, w, s, again)
	else:
		var cols := HBoxContainer.new()
		cols.add_theme_constant_override("separation", 48)
		box.add_child(cols)
		if WorldShop.has_shop(s):
			_stock(ui, cols, w, s, tab, again)
		_goods(ui, cols, w, s, tab, again)
	var n := 0
	for k in w.eco["goods"]:
		n += int(w.eco["goods"][k])
	ui._button(box, Lang.t("行李全部賣掉（{0} 件、{1} 金）", [n, WorldLoot.worth(w.eco["goods"], s)]), func():
		WorldLoot.sell_all(w, s)
		again.call(), 420).disabled = n == 0
	ui._button(box, "去徵兵與糧食", func(): WorldEcoUi.show(ui, id), 420)
	ui._button(box, "離開（Esc）", ui.close_menu, 420)


## 帶著的武器：滿了要先放下一把才能換上別的
static func _carried(ui: WorldMapUi, box: Control, w: WorldState, again: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var ws: Array = w.eco["gear"]["weapons"]
	ui._label(row, 16).text = Lang.t("帶著 {0}／{1} 把", [ws.size(), WorldGear.MAX_WEAPONS]) + ("，要先放下一把才能換別的" if ws.size() >= WorldGear.MAX_WEAPONS else "")
	for id in ws:
		WorldEcoUi._small(ui, row, Lang.t("放下{0}", [WorldLoot.title(id)]), not WorldGear.can_remove(w, id), func():
			WorldGear.remove(w, id)
			ui.view.gear_changed()
			again.call(), 110.0)


## 店裡的貨
static func _stock(ui: WorldMapUi, cols: Control, w: WorldState, s: Dictionary, tab: String, again: Callable) -> void:
	var left := VBoxContainer.new()
	cols.add_child(left)
	ui._label(left, 18).text = "店裡的貨"
	var of := WorldShop.offers(w, s).filter(func(o): return WorldShop.kind(o["id"]) == tab)
	if of.is_empty():
		ui._label(left, 16).text = "這一批沒有貨"
		return
	var g := WorldEcoUi._grid(ui, _scroll(left, of.size()), ["名稱", "說明", "剩下", "價錢", ""])
	for o in of:
		var k: String = o["id"]
		_item(ui, g, w, k)
		ui._label(g, 16).text = str(o["left"])
		ui._label(g, 16).text = str(o["price"])
		var row := HBoxContainer.new()
		g.add_child(row)
		var off: bool = o["left"] <= 0 or int(w.eco["gold"]) < int(o["price"])
		WorldEcoUi._small(ui, row, "買", off, func():
			WorldShop.buy(w, s, k)
			again.call(), 52.0)
		WorldEcoUi._small(ui, row, "買來換上", off or not WorldGear.can_wear(w, k), func():
			if WorldShop.buy(w, s, k):
				WorldGear.wear(w, k)
				ui.view.gear_changed()
			again.call(), 92.0)


## 行李。s 是空的 = 不在據點裡，只能換不能賣；tab 是空的 = 全部種類
static func _goods(ui: WorldMapUi, cols: Control, w: WorldState, s: Dictionary, tab: String, again: Callable) -> void:
	var right := VBoxContainer.new()
	cols.add_child(right)
	ui._label(right, 18).text = "行李"
	var ids := _bag(w, tab)
	if ids.is_empty():
		ui._label(right, 16).text = "沒有東西"
		return
	var g := WorldEcoUi._grid(ui, _scroll(right, ids.size()), ["名稱", "說明", "件數", "一件賣" if not s.is_empty() else "", ""])
	for k in ids:
		_item(ui, g, w, k)
		ui._label(g, 16).text = str(w.eco["goods"][k])
		ui._label(g, 16).text = str(WorldLoot.sell_price(k, s)) if not s.is_empty() else ""
		var row := HBoxContainer.new()
		g.add_child(row)
		WorldEcoUi._small(ui, row, "換上", not WorldGear.can_wear(w, k), func():
			WorldGear.wear(w, k)
			ui.view.gear_changed()
			again.call(), 60.0)
		if not s.is_empty():
			for c in [["賣 1", 1], ["全賣", 1 << 30]]:
				WorldEcoUi._small(ui, row, c[0], false, func():
					WorldLoot.sell(w, s, k, c[1])
					again.call(), 60.0)


static func _food(ui: WorldMapUi, box: Control, w: WorldState, s: Dictionary, again: Callable) -> void:
	var me := w.player()
	ui._label(box, 18).text = Lang.t("糧食 {0} 份，夠吃 {1} 天（最多帶 {2} 天）　每 10 份 {3} 金", [int(w.eco["food"]), "%.1f" % WorldEco.food_days(w), int(WorldEco.CARRY_DAYS), "%.1f" % (WorldEco.food_price(s) * 10.0)])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	WorldEcoUi.food_buttons(ui, row, w, s, again)
	ui._label(box, 18).text = Lang.t("賣糧：每 10 份 {0} 金", ["%.1f" % (WorldShop.food_price(s) * 10.0)])
	row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	for d in [1, 5]:
		var n: int = mini(ceili(WorldEco.need(w) * d), int(w.eco["food"]))
		WorldEcoUi._small(ui, row, Lang.t("賣 {0} 天份", [d]), n <= 0, func():
			WorldShop.sell_food(w, s, n)
			again.call(), 100.0)


# ---------------------------------------------------------------------------
# 裝備
# ---------------------------------------------------------------------------
static func show_gear(ui: WorldMapUi) -> void:
	var w: WorldState = ui.view.world
	var gear: Dictionary = w.eco["gear"]
	var box := ui._open_window("你的裝備")
	var again := func(): show_gear(ui)
	ui._label(box, 18).text = Lang.t("盔甲總減傷 {0}%（最多 {1}%）　｜　武器最多帶 {2} 把，戰場上按 Q 換", [WorldGear.reduce(w), roundi(UnitDefs.ARMOR_CAP_HERO * 100.0), WorldGear.MAX_WEAPONS])
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 48)
	box.add_child(cols)
	var left := VBoxContainer.new()
	cols.add_child(left)
	ui._label(left, 18).text = "身上"
	var g := WorldEcoUi._grid(ui, left, ["", "名稱", "說明", ""])
	for k in gear["weapons"]:
		_worn(ui, g, w, "weapon", k, again)
	for p in WorldGear.SLOTS:
		_worn(ui, g, w, p, gear[p], again)
	_goods(ui, cols, w, {}, "", again)
	ui._label(box, 16).text = "行李裡的東西被俘時會丟掉，身上穿的不會。戰場上馬戰死、盾破了，下一場又是好的。"
	ui._button(box, "離開（Esc）", ui.close_menu, 420)


static func _worn(ui: WorldMapUi, g: GridContainer, w: WorldState, slot: String, id: String, again: Callable) -> void:
	ui._label(g, 16).text = WorldGear.SLOT_NAMES[slot]
	ui._label(g, 16).text = WorldLoot.title(id) if id != "" else "（沒穿）"
	ui._label(g, 16).text = WorldGear.text(id) if id != "" else ""
	var row := HBoxContainer.new()
	g.add_child(row)
	if id == "" or slot in ["shield", "horse"]:
		return
	WorldEcoUi._small(ui, row, "脫下" if slot != "weapon" else "放下", not WorldGear.can_remove(w, id), func():
		WorldGear.remove(w, id)
		ui.view.gear_changed()
		again.call(), 60.0)
	if slot == "weapon":
		WorldEcoUi._small(ui, row, "先拿這把", w.eco["gear"]["weapons"][0] == id, func():
			WorldGear.first(w, id)
			ui.view.gear_changed()
			again.call(), 92.0)


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
static func _worn_line(ui: WorldMapUi, box: Control, w: WorldState) -> void:
	var gear: Dictionary = w.eco["gear"]
	var ids: Array = gear["weapons"] + WorldGear.SLOTS.map(func(k): return gear[k])
	ui._label(box, 16).text = Lang.t("身上：{0}　盔甲總減傷 {1}%", [Lang.list(ids.filter(func(id): return id != "").map(WorldLoot.title)), WorldGear.reduce(w)])


## 行李裡這一種的物品 id，貴的在前。kind 空的 = 全部
static func _bag(w: WorldState, kind: String) -> Array:
	return WorldLoot.sorted(w.eco["goods"]).filter(func(id): return kind in ["", WorldShop.kind(id)])


## 名稱與說明兩格；比身上好的盾、盔甲標綠色，不能用的變淡
static func _item(ui: WorldMapUi, g: GridContainer, w: WorldState, id: String) -> void:
	for t in [WorldLoot.title(id), WorldGear.text(id)]:
		var l := ui._label(g, 16)
		l.text = t
		if not WorldGear.usable(id):
			l.modulate = POOR
		elif WorldGear.better(w, id) > 0:
			l.add_theme_color_override("font_color", GOOD)


static func _scroll(parent: Control, rows: int) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(620, minf((rows + 1) * 38.0, 400.0))
	parent.add_child(sc)
	return sc
