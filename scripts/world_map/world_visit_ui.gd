class_name WorldVisitUi
extends RefCounted
## 在大廳裡跟鎮長、管家，在村裡跟村長說話的視窗。領主、任務、旅店的視窗跟大地圖共用（WorldBondsUi、WorldQuestsUi）。


static func steward(ui: WorldMapUi, v: WorldVisit) -> void:
	var box := ui._open_window(WorldQuests.who(ui.view.world, "office:" + v.town))
	ui._label(box, 18).text = where(v)
	ui._button(box, "「有什麼事要我去辦嗎？」", func(): WorldQuestsUi.giver(ui, "office:" + v.town, func(): steward(ui, v)), 420)
	if v.is_village():
		ui._button(box, "「我想徵兵、買糧、賣東西。」", func(): WorldEcoUi.show(ui, v.town), 420)
	ui._button(box, "「現在有哪些領主在這裡？」", func(): WorldBondsUi.in_town(ui, v.town, func(): steward(ui, v)), 420)
	ui._button(box, "離開（Esc）", ui.close_menu, 420)


## 主人在不在
static func where(v: WorldVisit) -> String:
	var boss := v.master()
	if boss.is_empty():
		return "「這裡現在沒有領主坐鎮，大小事都由我先看著。」"
	if boss["id"] == WorldDefs.PLAYER:
		return "「這裡歸您暫管，有事儘管吩咐。」"
	if boss["inside"] == v.town:
		if v.is_village():
			return Lang.t("「{0}就在村裡，您可以過去找。」", [boss["name"]])
		return Lang.t("「{0}就在上座，請直接過去。」", [boss["name"]])
	if boss["inside"] != "":
		return Lang.t("「這裡歸{0}管，對方現在人在{1}。」", [boss["name"], WorldDefs.settlement(boss["inside"])["name"]])
	return Lang.t("「{0}帶兵出門了，現在不在這裡。」", [boss["name"]])
