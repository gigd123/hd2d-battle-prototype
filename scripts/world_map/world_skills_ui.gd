class_name WorldSkillsUi
extends RefCounted
## 隊伍技能的視窗（大地圖按 K、右下「隊伍技能」）。規則在 WorldSkills。


static func show(ui: WorldMapUi) -> void:
	var w: WorldState = ui.view.world
	var st: CharacterStats = GameConfig.char_stats["knight"]
	var left := st.party_points()
	var box := ui._open_window("隊伍技能")
	ui._label(box, 18).text = Lang.t("等級 {0}（經驗 {1}/{2}）　｜　還有 {3} 點可以加", [st.level, floori(st.xp), roundi(CharacterStats.xp_need(st.level)), left])
	ui._label(box, 16).text = "每升一級得 1 點，跟人物技能的點數分開。只影響大地圖，不影響戰場上的戰鬥；加了不能退。"
	var g := WorldEcoUi._grid(ui, box, ["技能", "點數", "現在", "加 1 點之後", ""])
	g.add_theme_constant_override("h_separation", 28)
	g.add_theme_constant_override("v_separation", 8)
	for d in CharacterStats.PARTY_SKILLS:
		var id: String = d["id"]
		var v := st.skill(id)
		var full := v >= CharacterStats.SKILL_MAX
		ui._label(g, 18).text = d["name"]
		ui._label(g, 16).text = "%d / %d" % [v, CharacterStats.SKILL_MAX]
		ui._label(g, 16).text = WorldSkills.effect(id, v) if v > 0 else "—"
		var next := ui._label(g, 16)
		next.text = "已滿" if full else WorldSkills.effect(id, v + 1)
		next.modulate = Color(1, 1, 1, 0.75)
		WorldEcoUi._small(ui, g, "＋1", full or left <= 0, func():
			WorldSkills.spend(w, id)
			show(ui), 64.0)
	ui._button(box, "離開（Esc）", ui.close_menu, 420)
