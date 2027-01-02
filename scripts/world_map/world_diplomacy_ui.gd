class_name WorldDiplomacyUi
extends RefCounted
## 五國關係表、向國王建議開戰或談和的視窗。規則在 WorldDiplomacy；視窗借 WorldMapUi 的（開著時時間停住）。

const COLOR := {"war": Color(1.0, 0.5, 0.42), "truce": Color(1.0, 0.85, 0.45), "peace": Color(0.62, 0.9, 0.6)}


## 五國兩兩之間的關係、最近的大事
static func show(ui: WorldMapUi) -> void:
	var w: WorldState = ui.view.world
	var me: String = w.player()["nation"]
	var box := ui._open_window("五國關係")
	var g := GridContainer.new()
	g.columns = WorldDiplomacy.NATIONS.size() + 1
	g.add_theme_constant_override("h_separation", 28)
	g.add_theme_constant_override("v_separation", 10)
	box.add_child(g)
	ui._label(g, 16)
	for n in WorldDiplomacy.NATIONS:
		_name(ui, g, n, me)
	for a in WorldDiplomacy.NATIONS:
		_name(ui, g, a, me)
		for b in WorldDiplomacy.NATIONS:
			var l := ui._label(g, 16)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			if a == b:
				l.text = "－"
				continue
			var st := WorldDiplomacy.state(w, a, b)
			l.text = Lang.t("停戰 {0} 天", [WorldDiplomacy.days_left(w, a, b)]) if st == "truce" else WorldDiplomacy.word(st)
			l.add_theme_color_override("font_color", COLOR[st])
	for n in WorldDiplomacy.NATIONS:
		if n != me and WorldDiplomacy.feud(w, n) > 0:
			ui._label(box, 16).text = Lang.t("{0}的領主還記得你破壞停戰，{1} 天內見到你就會動手", [ui._nation(n), ceili(WorldDiplomacy.feud(w, n) * WorldState.TICK / 24.0)])
	var head := ui._label(box, 18)
	head.text = "最近的大事"
	head.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	var log: Array = w.diplomacy["log"].slice(-6)
	log.reverse()
	for e in log:
		ui._label(box, 16).text = Lang.t("第 {0} 天　{1}", [int((e["t"] * WorldState.TICK + 6.0) / 24.0) + 1, WorldDiplomacy.line(e)])
	if log.is_empty():                         # 還沒有變化：說明開局的戰事怎麼來的
		for k in WorldDiplomacy.OPENING:
			if WorldDiplomacy.OPENING[k][0] == "war":
				ui._label(box, 16).text = Lang.t("{0}與{1}交戰：{2}", [ui._nation(k.get_slice("|", 0)), ui._nation(k.get_slice("|", 1)), WorldDiplomacy.OPENING[k][1]])
	ui._label(box, 16).text = "聲望夠高時，可以找自己的國王談開戰或談和"
	ui._button(box, "關閉（Esc）", ui.close_menu, 420)


static func _name(ui: WorldMapUi, g: Control, n: String, me: String) -> void:
	var l := ui._label(g, 16)
	l.text = ui._nation(n)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4) if n == me else Color.WHITE)


## 跟自己的國王談國事。back = 離開時回到跟國王交談
static func advise(ui: WorldMapUi, back: Callable, said := "") -> void:
	var w: WorldState = ui.view.world
	var me: String = w.player()["nation"]
	var box := ui._open_window("跟國王談國事")
	if said != "":
		var l := ui._label(box, 18)
		l.text = said
		l.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 8)
	box.add_child(g)
	for n in WorldDiplomacy.NATIONS:
		if n == me:
			continue
		var st := WorldDiplomacy.state(w, me, n)
		var what := "peace" if st == "war" else "war"
		ui._label(g, 18).text = ui._nation(n)
		var l := ui._label(g, 18)
		l.text = Lang.t("停戰 {0} 天", [WorldDiplomacy.days_left(w, me, n)]) if st == "truce" else WorldDiplomacy.word(st)
		l.add_theme_color_override("font_color", COLOR[st])
		var why := WorldDiplomacy.why_not(w, n, what)
		var b := ui._button(g, "建議談和" if what == "peace" else "建議開戰", func(): advise(ui, back, WorldDiplomacy.suggest(w, n, what)), 160)
		b.disabled = why != ""
	var no := WorldDiplomacy.why_not(w, me, "peace")      # 跟對象無關的原因：聲望、國王討厭你、才問過
	if no != "":
		ui._label(box, 16).text = no
	else:
		ui._label(box, 16).text = Lang.t("國王聽不聽看他自己的打算、跟你的交情與你的聲望；每 {0} 天能提一次", [int(WorldDiplomacy.ASK_DAYS)])
	ui._button(box, "離開", back, 420)


## 攻擊不在交戰的國家之前：說清楚後果
static func warn(ui: WorldMapUi, box: Control, nation: String) -> void:
	var w: WorldState = ui.view.world
	var l := ui._label(box, 16)
	l.text = Lang.t("我國跟{0}{1}中。攻擊會扣聲望，國王與{0}的領主對你的好感下降，友軍不會幫你", [ui._nation(nation), WorldDiplomacy.word(WorldDiplomacy.state(w, w.player()["nation"], nation))])
	l.add_theme_color_override("font_color", Color(1.0, 0.62, 0.45))
