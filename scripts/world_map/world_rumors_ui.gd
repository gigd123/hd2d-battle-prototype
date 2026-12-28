class_name WorldRumorsUi
extends RefCounted
## 旅店打聽消息的視窗。規則在 WorldRumors；視窗借 WorldMapUi 的（開著時時間停住）。


## 附近的消息。back = 回到旅店
static func news(ui: WorldMapUi, town: String, back: Callable) -> void:
	var w: WorldState = ui.view.world
	var box := ui._open_window("旅店的消息")
	WorldQuestsUi._head(ui, box, "附近的強盜（地圖上會標「？」）")
	var gangs := WorldRumors.gangs(w, town)
	if gangs.is_empty():
		WorldQuestsUi._text(ui, box, "「這一帶最近很平靜，沒聽說有強盜。」", 16)
	for p in gangs:
		WorldRumors.hear(w, p)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		box.add_child(row)
		_see(ui, row, p["pos"])
		ui._label(row, 16).text = WorldRumors.gang_text(p)
	WorldQuestsUi._head(ui, box, "戰事")
	var wars := WorldRumors.wars(w, town)
	if wars.is_empty():
		WorldQuestsUi._text(ui, box, "「附近沒聽說哪裡在打仗。」", 16)
	for t in wars:
		WorldQuestsUi._text(ui, box, t, 16)
	ui._button(box, "「我想打聽一位領主的下落。」", func(): lords(ui, func(): news(ui, town, back)), 420)
	ui._button(box, "返回", back, 420)


## 花錢打聽領主：選國家、選人。said = 剛打聽到的話，at = 他在哪裡
static func lords(ui: WorldMapUi, back: Callable, nation := "", said := "", at := Vector2.INF) -> void:
	var w: WorldState = ui.view.world
	nation = w.player()["nation"] if nation == "" else nation
	var box := ui._open_window("打聽領主的下落")
	ui._label(box, 18).text = Lang.t("金幣 {0}　｜　自己國家的領主 {1} 金，其他的 {2} 金", [w.eco["gold"], WorldRumors.PRICE, WorldRumors.PRICE_FOE])
	if said != "":
		WorldQuestsUi._text(ui, box, said, 18, Color(0.6, 1.0, 0.6))
		var row := HBoxContainer.new()
		box.add_child(row)
		_see(ui, row, at)
	var tabs := HBoxContainer.new()
	box.add_child(tabs)
	var lands := ["a", "b", "c", "d", "e"]
	if not WorldRumors.lords(w, "tribe").is_empty():
		lands.append("tribe")
	for n in lands:
		var b := ui._button(tabs, "境外部落" if n == "tribe" else ui._nation(n), func(): lords(ui, back, n), 130)
		b.modulate = Color(1.0, 0.85, 0.4) if n == nation else Color.WHITE
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(WorldQuestsUi.WIDE, 300)
	box.add_child(scroll)
	var g := GridContainer.new()
	g.columns = 4
	scroll.add_child(g)
	for p in WorldRumors.lords(w, nation):
		var id: String = p["id"]
		WorldEcoUi._small(ui, g, p["name"], int(w.eco["gold"]) < WorldRumors.price(w, p), func():
			var text := WorldRumors.ask(w, id)
			lords(ui, back, nation, text, w.party(id)["pos"]), 195.0)
	ui._button(box, "返回", back, 420)


static func _see(ui: WorldMapUi, box: Control, at: Vector2) -> void:
	WorldEcoUi._small(ui, box, "看在哪裡", false, func():
		ui.close_menu()
		ui.look(at), 100.0)
