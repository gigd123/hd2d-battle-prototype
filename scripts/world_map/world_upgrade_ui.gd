class_name WorldUpgradeUi
extends RefCounted
## 部隊與士兵升級的視窗（大地圖按 U、右下「部隊」、徵兵視窗裡的按鈕）。規則在 WorldUpgrade；到處都能升，不用回城。

const LINES := ["步兵", "弓兵", "騎兵"]


## back = 按「回去」要做的事（從徵兵視窗打開時）；沒有就只有離開
static func show(ui: WorldMapUi, back := Callable(), scrolled := 0) -> void:
	var w: WorldState = ui.view.world
	var me := w.player()
	var box := ui._open_window("部隊與升級")
	ui._label(box, 18).text = Lang.t("金幣 {0}　｜　部隊 {1}／{2} 人　｜　每天軍餉 {3} 金　｜　{4} 人可以升級",
		[w.eco["gold"], WorldEco.heads(me), WorldEco.limit(w), WorldEco.wages(me), WorldUpgrade.ready_all(me)])
	ui._label(box, 16).text = "打仗會累積經驗，敵人越強、我方人越少，每個人分到的越多。經驗夠了再花錢升級，傷兵要先養好。"
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	var again := func(): show(ui, back, scroll.scroll_vertical)
	if me["troops"].is_empty():
		ui._label(list, 16).text = "部隊裡沒有人"
	for r in me["troops"]:
		_row(ui, w, list, r, again)
	scroll.custom_minimum_size = Vector2(900, minf(list.get_combined_minimum_size().y, 560.0))
	if back.is_valid():
		ui._button(box, "回到徵兵與糧食", back, 420)
	ui._button(box, "離開（Esc）", ui.close_menu, 420)
	if scrolled > 0:                           # 升完一批停在原來捲到的地方
		await ui.get_tree().process_frame
		if is_instance_valid(scroll):
			scroll.scroll_vertical = scrolled


static func _row(ui: WorldMapUi, w: WorldState, list: Control, r: Dictionary, again: Callable) -> void:
	var from: String = r["loadout"]
	var ready := WorldUpgrade.ready(r)
	var ups := WorldUpgrade.options(from)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 18)
	list.add_child(head)
	var title := ui._label(head, 18)
	title.text = Lang.t("{0}（{1}）", [_name(from), LINES[int(r["unit"])]])
	title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	title.custom_minimum_size.x = 380
	var men := ui._label(head, 16)
	men.text = Lang.t("{0} 人", [r["n"]]) + (Lang.t("＋傷兵 {0}", [r["w"]]) if int(r["w"]) > 0 else "")
	men.custom_minimum_size.x = 130
	var state := ui._label(head, 16)
	if ups.is_empty():
		state.text = "已經是最高階"
	else:
		var heads := maxi(int(r["n"]) + int(r["w"]), 1)
		state.text = Lang.t("經驗平均 {0}／{1}　", [int(r.get("xp", 0)) / heads, WorldUpgrade.need(from)]) + (Lang.t("{0} 人可以升級", [ready]) if ready > 0 else "還沒有人可以升級")
		if ready > 0:
			state.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
	for to in ups:
		var cost := WorldUpgrade.price(from, to)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		list.add_child(line)
		var text := VBoxContainer.new()
		text.add_theme_constant_override("separation", 0)
		line.add_child(text)
		var what := ui._label(text, 16)
		what.text = Lang.t("　→ {0}　每人 {1} 金　日餉 {2} → {3}　盔甲減傷 {4}% → {5}%", [_name(to), cost, WorldEco.wage(from), WorldEco.wage(to), _armor(from), _armor(to)])
		var indent := MarginContainer.new()
		indent.add_theme_constant_override("margin_left", 42)
		text.add_child(indent)
		var gear := ui._label(indent, 14)
		gear.text = _gear(to)
		gear.modulate = Color(1, 1, 1, 0.75)
		gear.custom_minimum_size.x = 640
		gear.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		var bits: PackedStringArray = to.split(":")
		for l in [what, gear]:                 # 滑鼠停在上面看完整能力：體魄、技能、熟練度、再往上升什麼
			l.mouse_filter = Control.MOUSE_FILTER_PASS
			l.tooltip_text = TroopTree.describe(bits[1], bits[2])
		var can := mini(ready, int(w.eco["gold"]) / maxi(cost, 1))
		for c in [["升 1", 1], ["升 5", 5], [Lang.t("全升 {0}", [can]), 1 << 30]]:
			WorldEcoUi._small(ui, line, c[0], can <= 0 or (c[1] == 5 and can < 5), func():
				WorldEcoUi._change(ui, func(): WorldUpgrade.upgrade(w, from, to, c[1]))
				again.call(), 72.0)
	list.add_child(HSeparator.new())


static func _name(loadout: String) -> String:
	return TroopTree.plain_name(UnitDefs.get_def(UnitDefs.index_of(loadout)))


static func _gear(loadout: String) -> String:
	return TroopTree.equip_text(TroopTree.faction(loadout.get_slice(":", 1))["troops"][loadout.get_slice(":", 2)])


## 盔甲減傷幾 %
static func _armor(loadout: String) -> int:
	return roundi(float(UnitDefs.get_def(UnitDefs.index_of(loadout))["armor_reduce"]) * 100.0)
