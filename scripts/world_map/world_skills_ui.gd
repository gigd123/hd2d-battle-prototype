class_name WorldSkillsUi
extends RefCounted
## 人物技能與隊伍技能的視窗（大地圖按 K、右下「技能」），兩種共用技能點。隊伍技能的規則在 WorldSkills，人物技能在 CharacterStats。


static func show(ui: WorldMapUi) -> void:
	var st: CharacterStats = GameConfig.char_stats["knight"]
	var box := ui._open_window("人物技能與隊伍技能")
	box.add_theme_constant_override("separation", 8)
	ui._label(box, 18).text = Lang.t("等級 {0}（經驗 {1}/{2}）　｜　還有 {3} 點可以加", [st.level, floori(st.xp), roundi(CharacterStats.xp_need(st.level)), st.points])
	ui._label(box, 16).text = "每升一級得 1 點，兩種技能共用；加了不能退。人物技能影響你自己的戰鬥，隊伍技能只影響大地圖。"
	var g := WorldEcoUi._grid(ui, box, ["技能", "點數", "", "效果"])
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 2)
	# 加 1 點之後的樣子：拿一份副本來算
	var after := CharacterStats.new()
	after.load_dict(st.to_dict())
	var spend := func(id: String):
		WorldSkills.spend(ui.view.world, id)
		show(ui)
	rows(ui, g, "人物技能", CharacterStats.SKILLS, func(id: String, v: int):
		after.set_skill(id, v)
		return after.skill_effect(id), st, spend)
	rows(ui, g, "隊伍技能", CharacterStats.PARTY_SKILLS, WorldSkills.effect, st, spend)
	ui._button(box, "離開（Esc）", ui.close_menu, 420)


## 一組技能；st = 誰的，spend(技能 id) = 按了＋1。夥伴的視窗也用
static func rows(ui: WorldMapUi, g: GridContainer, title: String, list: Array, effect: Callable, st: CharacterStats, spend: Callable) -> void:
	for text in [title, "", "", ""]:
		var l := ui._label(g, 16)
		l.text = text
		l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	for d in list:
		var id: String = d["id"]
		var v := st.skill(id)
		ui._label(g, 16).text = d["name"]
		ui._label(g, 16).text = "%d / %d" % [v, CharacterStats.SKILL_MAX]
		WorldEcoUi._small(ui, g, "＋1", st.points <= 0 or v >= CharacterStats.SKILL_MAX, spend.bind(id), 64.0)
		var now := ui._label(g, 16)            # 還沒加的寫加 1 點會怎樣，灰色
		now.text = effect.call(id, maxi(v, 1))
		now.modulate = Color.WHITE if v > 0 else Color(1, 1, 1, 0.5)
