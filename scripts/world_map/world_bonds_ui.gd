class_name WorldBondsUi
extends RefCounted
## 跟領主交談、城裡有誰、處置俘虜、領主一覽的視窗。規則在 WorldBonds；視窗借 WorldMapUi 的（開著時時間停住）。


## 跟一位領主交談。back = 離開時回到哪個視窗（不寫就關掉）
static func talk(ui: WorldMapUi, id: String, back := Callable(), said := "") -> void:
	var w: WorldState = ui.view.world
	var p := w.party(id)
	if WorldQuests.on():                       # 有信要給他：見面就交
		said = "\n".join(([said] if said != "" else []) + WorldQuests.met(w, id))
	var box := ui._open_window(Lang.t("{0}（{1}）", [p["name"], ui._nation(p["nation"])]))
	about(ui, box, id)
	if said != "":
		ui._label(box, 18).text = said
	if WorldEco.on():
		var no := WorldBonds.no_gift(w, id)
		if no != "":
			ui._label(box, 16).text = no
		else:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 12)
			box.add_child(row)
			ui._label(row, 16).text = Lang.t("送禮（你有 {0} 金）", [w.eco["gold"]])
			for k in WorldBonds.GIFTS.size():
				WorldEcoUi._small(ui, row, Lang.t("{0} 金", [WorldBonds.GIFTS[k][0]]), int(w.eco["gold"]) < int(WorldBonds.GIFTS[k][0]), func():
					talk(ui, id, back, Lang.t("對方收下了，好感 +{0}", [WorldBonds.gift(w, id, k)])), 90.0)
	if p["nation"] != w.player()["nation"]:
		_ask(ui, box, id, func(why): talk(ui, id, back, why))
	WorldQuestsUi.lord_button(ui, box, id, func(): talk(ui, id, back))
	if WorldDiplomacy.on() and id == WorldBonds.king_id(w.player()["nation"]) and p["nation"] == w.player()["nation"]:
		ui._button(box, "「我想談談跟別國的關係。」", func(): WorldDiplomacyUi.advise(ui, func(): talk(ui, id, back)), 420)
	if not back.is_valid() and p["inside"] == "" and p["nation"] != w.player()["nation"] and not WorldDiplomacy.foes(w, w.player(), p):
		ui._button(box, Lang.t("攻擊對方（跟{0}{1}中，會有後果）", [ui._nation(p["nation"]), WorldDiplomacy.word(WorldDiplomacy.state(w, w.player()["nation"], p["nation"]))]), func(): ui.show_encounter(id), 420)
	ui._button(box, "離開", back if back.is_valid() else ui.close_menu, 420)


## 性格、好感、他跟誰好
static func about(ui: WorldMapUi, box: Control, id: String) -> void:
	var w: WorldState = ui.view.world
	var n := WorldBonds.of(w, id)
	var l := ui._label(box, 18)
	l.text = Lang.t("對你的好感 {0}（{1}）", [n, WorldBonds.word(n)])
	if not WorldBonds.nature(id).is_empty():
		l.text += "　｜　" + Lang.t("性格：{0}", [WorldBonds.nature_text(id)])
	for t in WorldTemper.habits(w, id):
		ui._label(box, 16).text = "・" + Lang.t(t)
	var c := WorldBonds.circle(w, id)
	for e in [["good", "交情好：{0}"], ["bad", "不和：{0}"]]:
		if not c[e[0]].is_empty():
			ui._label(box, 16).text = Lang.t(e[1], [Lang.list(c[e[0]].map(func(q): return w.party(q[1])["name"]))])
	if n <= WorldBonds.COLD and w.party(id)["nation"] == w.player()["nation"]:
		ui._label(box, 16).text = "對方討厭你，野戰時不會過來幫忙"


## 勸他投向你：答應就換邊，不答應就說還差什麼（交給 refuse 顯示）
static func _ask(ui: WorldMapUi, box: Control, id: String, refuse: Callable) -> void:
	var w: WorldState = ui.view.world
	ui._button(box, Lang.t("勸對方投向{0}", [ui._nation(w.player()["nation"])]), func():
		var why: Array = WorldBonds.judge(w, id)["why"]
		if not why.is_empty():
			refuse.call(Lang.t("對方拒絕了。{0}", ["；".join(why.map(func(t): return Lang.t(t)))]))
			return
		var name: String = w.party(id)["name"]
		WorldBonds.recruit(w, id)
		ui.close_menu()
		ui.view.refresh_party(id)
		ui.toast(Lang.t("{0} 帶著部隊投向你這一邊", [name]), 5.0), 420)


## 這座據點裡的領主。back = 離開時回到哪個視窗（不寫就關掉）
static func in_town(ui: WorldMapUi, town: String, back := Callable()) -> void:
	var w: WorldState = ui.view.world
	var box := ui._open_window(Lang.t("{0}　城裡的領主", [WorldDefs.settlement(town)["name"]]))
	var here := w.parties.filter(func(p): return p["inside"] == town and WorldBonds.is_lord(p["id"]))
	if here.is_empty():
		ui._label(box, 16).text = "現在沒有領主在城裡"
	for p in here:
		ui._button(box, Lang.t("{0}（好感 {1}）", [p["name"], WorldBonds.of(w, p["id"])]), func(): talk(ui, p["id"], func(): in_town(ui, town, back)), 420)
	ui._button(box, "離開（Esc）", back if back.is_valid() else ui.close_menu, 420)


## 處置俘虜，一次一位，一定要選一個
static func held(ui: WorldMapUi, said := "") -> void:
	var w: WorldState = ui.view.world
	var id: String = w.bonds["held"][0]
	var p := w.party(id)
	if p.is_empty():                           # 他已經離開地圖
		w.bonds["held"].erase(id)
		return
	var box := ui._open_window(Lang.t("{0}（{1}）成了你的俘虜", [p["name"], ui._nation(p["nation"])]))
	ui._locked = true
	about(ui, box, id)
	if said != "":
		ui._label(box, 18).text = said
	var done := func(text: String):
		ui.close_menu()
		ui.toast(text, 4.0)
	var gone := WorldBonds.fallen_king(w, id)
	ui._button(box, "放走（對方會離開大陸，你得到好名聲）" if gone else "以禮相待，放走", func():
		var n := WorldBonds.set_free(w, id)
		done.call(Lang.t("{0} 離開了大陸", [p["name"]]) if gone else Lang.t("{0} 記得你的恩情，好感 +{1}", [p["name"], n])), 420)
	if WorldEco.on() and not gone:
		ui._button(box, Lang.t("要 {0} 金贖金才放人", [WorldBonds.ransom_price(id)]), func():
			var n := WorldBonds.ransom(w, id)
			done.call(Lang.t("收到贖金，{0} 對你的好感 {1}", [p["name"], n])), 420)
	_ask(ui, box, id, func(why): held(ui, why))


## 一國的領主、性格與好感
static func roster(ui: WorldMapUi, nation := "") -> void:
	var w: WorldState = ui.view.world
	nation = w.player()["nation"] if nation == "" else nation
	var box := ui._open_window("領主一覽")
	var tabs := HBoxContainer.new()
	box.add_child(tabs)
	for n in ["a", "b", "c", "d", "e"]:
		var b := ui._button(tabs, ui._nation(n), func(): roster(ui, n), 150)
		b.modulate = Color(1.0, 0.85, 0.4) if n == nation else Color.WHITE
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(760, 480)
	box.add_child(scroll)
	var g := WorldEcoUi._grid(ui, scroll, ["領主", "性格", "對你的好感", "交情最好"])
	var list := w.parties.filter(func(p): return p["nation"] == nation and WorldBonds.is_lord(p["id"]))
	for p in list:
		var id: String = p["id"]
		var n := WorldBonds.of(w, id)
		var best: Array = WorldBonds.circle(w, id, 2)["good"]
		for v in [p["name"], WorldBonds.nature_text(id), "%d　%s" % [n, Lang.t(WorldBonds.word(n))], Lang.list(best.map(func(e): return w.party(e[1])["name"]))]:
			ui._label(g, 16).text = v
	ui._button(box, "關閉（Esc）", ui.close_menu, 420)
