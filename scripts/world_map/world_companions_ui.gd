class_name WorldCompanionsUi
extends RefCounted
## 夥伴的視窗：隊伍裡的夥伴與職位（大地圖按 P）、一位夥伴的能力與加點、在旅店跟對方談、向老闆打聽下落。規則在 WorldCompanions；視窗借 WorldMapUi 的（開著時時間停住）。

const GOLD := Color(1.0, 0.9, 0.6)


# ---------------------------------------------------------------------------
# 自己的夥伴
# ---------------------------------------------------------------------------
static func show(ui: WorldMapUi) -> void:
	var w: WorldState = ui.view.world
	var box := ui._open_window(Lang.t("夥伴（{0} 位）", [w.mates["on"].size()]))
	var again := func(): show(ui)
	if w.mates["on"].is_empty():
		WorldQuestsUi._text(ui, box, "還沒有夥伴。城鎮的旅店裡有願意同行的人，隔幾天會換一座城；問老闆就知道他們去了哪裡。", 16)
	else:
		ui._label(box, 16).text = Lang.t("夥伴的薪水一共每天 {0} 金，跟軍餉一起發；連續 {1} 天發不齊就會有人離隊。不佔部隊上限。", [w.player().get("mates_pay", 0), WorldCompanions.UNPAID_DAYS])
		var g := WorldEcoUi._grid(ui, box, ["", "等級", "可加的點", "日薪", "狀況", "職位", ""])
		var jobs := WorldCompanions.assigned(w)
		for id in WorldCompanions.ids(w):
			var st := WorldCompanions.stats(w, id)
			var job: Array = WorldCompanions.ROLES.keys().filter(func(r): return jobs[r] == id)
			for v in [WorldCompanions.def(id)["name"], str(st.level), str(st.points), str(WorldCompanions.wage(st)),
					Lang.t("養傷，約 {0} 天", [WorldCompanions.hurt_days(w, id)]) if WorldCompanions.hurt(w, id) else "健康",
					WorldCompanions.ROLES[job[0]] if not job.is_empty() else "—"]:
				var l := ui._label(g, 16)
				l.text = v
				if v == str(st.points) and st.points > 0:
					l.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
			WorldEcoUi._small(ui, g, "看能力、加點", false, func(): one(ui, id, again), 120.0)
		WorldQuestsUi._head(ui, box, "職位（一人只能擔任一個；統率、行軍固定看你自己）")
		g = WorldEcoUi._grid(ui, box, ["職位", "現在是誰", "效果", ""])
		for r in WorldCompanions.ROLES:
			ui._label(g, 16).text = WorldCompanions.ROLES[r]
			var auto: bool = w.mates["roles"][r] == ""
			ui._label(g, 16).text = _who(w, jobs[r]) + ("（自動）" if auto else "")
			var lv := WorldSkills.level(r)
			ui._label(g, 16).text = Lang.t("{0} 點：{1}", [lv, WorldSkills.effect(r, lv)]) if lv > 0 else "0 點"
			WorldEcoUi._small(ui, g, "換人", false, func(): pick(ui, r), 80.0)
	ui._button(box, "關閉（Esc）", ui.close_menu, 420)


static func _who(w: WorldState, id: String) -> String:
	return "你自己" if id == "" else str(WorldCompanions.def(id)["name"])


## 誰來擔任這個職位
static func pick(ui: WorldMapUi, role: String) -> void:
	var w: WorldState = ui.view.world
	var box := ui._open_window(Lang.t("誰來當{0}", [WorldCompanions.ROLES[role]]))
	var go := func(who: String):
		WorldCompanions.assign(w, role, who)
		show(ui)
	ui._button(box, "自動：讓最適合的人擔任", go.bind(""), 420)
	ui._button(box, Lang.t("你自己（{0} 點）", [GameConfig.char_stats["knight"].skill(role)]), go.bind("me"), 420)
	for id in WorldCompanions.ids(w):
		var note := Lang.t("{0}（{1} 點）", [WorldCompanions.def(id)["name"], WorldCompanions.stats(w, id).skill(role)])
		if WorldCompanions.hurt(w, id):
			note += "　養傷中，好了才算"
		ui._button(box, note, go.bind(id), 420)
	ui._button(box, "返回", func(): show(ui), 420)


## 一位夥伴的能力與加點
static func one(ui: WorldMapUi, id: String, back: Callable, sure := false) -> void:
	var w: WorldState = ui.view.world
	var st := WorldCompanions.stats(w, id)
	var box := ui._open_window(WorldCompanions.def(id)["name"])
	box.add_theme_constant_override("separation", 6)
	ui._label(box, 18).text = Lang.t("等級 {0}（經驗 {1}/{2}）　｜　還有 {3} 點可以加　｜　{4}", [st.level, floori(st.xp), roundi(CharacterStats.xp_need(st.level)), st.points, _prof(st)])
	ui._label(box, 16).text = _gear(id, st, WorldCompanions.worn(w, id))
	ui._button(box, "換盔甲", func(): armor(ui, id, back), 200)
	var g := WorldEcoUi._grid(ui, box, ["技能", "點數", "", "效果"])
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 2)
	var again := func(skill: String):
		WorldCompanions.spend(w, id, skill)
		one(ui, id, back)
	var after := CharacterStats.new()
	after.load_dict(st.to_dict())
	WorldSkillsUi.rows(ui, g, "人物技能", CharacterStats.SKILLS, func(k: String, v: int):
		after.set_skill(k, v)
		return after.skill_effect(k), st, again)
	WorldSkillsUi.rows(ui, g, "隊伍技能（擔任職位時才有用）", CharacterStats.PARTY_SKILLS.filter(func(d): return WorldCompanions.ROLES.has(d["id"])), WorldSkills.effect, st, again)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	ui._button(row, "確定請對方離開？" if sure else "請對方離隊", func():
		if not sure:
			one(ui, id, back, true)
			return
		WorldCompanions.leave(w, id)
		back.call(), 200)
	ui._button(row, "返回", back, 200)


static func _prof(st: CharacterStats) -> String:
	var out: Array[String] = []
	for d in CharacterStats.PROFS:
		if int(st.prof.get(d["id"], 0)) > 0:
			out.append(Lang.t("{0} {1}", [d["name"], st.prof[d["id"]]]))
	return Lang.t("熟練度：{0}", [Lang.list(out)]) if not out.is_empty() else "熟練度：都還沒練"


## 穿的裝備、幾級會換更好的
static func _gear(id: String, st: CharacterStats, wear := {}) -> String:
	var t := WorldCompanions.troop(id, st)
	var out := Lang.t("裝備：{0}，生命 {1}，盔甲減傷 {2}%", [_kit(t), roundi(TroopDefs.BASE_HP * WorldCompanions.TOUGH * st.hp_mult()), roundi(WorldCompanions.reduce(t, wear) * 100.0)])
	for s in WorldCompanions.def(id)["stages"]:
		if int(s[0]) > st.level:
			return out + Lang.t("；{0} 級換更好的裝備", [s[0]])
	return out


## 給這位換盔甲：左邊四個部位，右邊行李裡的盔甲
static func armor(ui: WorldMapUi, id: String, back: Callable) -> void:
	var w: WorldState = ui.view.world
	var t := WorldCompanions.troop(id, WorldCompanions.stats(w, id))
	var wear := WorldCompanions.worn(w, id)
	var again := func(): armor(ui, id, back)
	var box := ui._open_window(Lang.t("{0}的盔甲", [WorldCompanions.def(id)["name"]]))
	ui._label(box, 18).text = Lang.t("盔甲總減傷 {0}%（最多 {1}%）", [roundi(WorldCompanions.reduce(t, wear) * 100.0), roundi(UnitDefs.ARMOR_CAP * 100.0)])
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 48)
	box.add_child(cols)
	var left := VBoxContainer.new()
	cols.add_child(left)
	ui._label(left, 18).text = "身上"
	var g := WorldEcoUi._grid(ui, left, ["", "名稱", "說明", ""])
	for part in UnitDefs.ARMOR_PARTS:
		var own: String = t["armor"][part]
		var item := str(wear.get(part, WorldLoot.armor_id(own, WorldCompanions.def(id)["nation"], str(t.get("look", ""))) if own != "none" else ""))
		ui._label(g, 16).text = WorldGear.SLOT_NAMES[part]
		ui._label(g, 16).text = "（沒穿）" if item == "" else (WorldLoot.title(item) if wear.has(part) else Lang.t("{0}，自己的", [WorldLoot.title(item)]))
		ui._label(g, 16).text = WorldGear.text(item) if item != "" else ""
		if wear.has(part):
			WorldEcoUi._small(ui, g, "拿回來", false, func():
				WorldCompanions.unwear(w, id, part)
				again.call(), 80.0)
		else:
			ui._label(g, 16)
	var right := VBoxContainer.new()
	cols.add_child(right)
	ui._label(right, 18).text = "行李裡的盔甲"
	var bag := WorldShopUi._bag(w, "armor")
	if bag.is_empty():
		ui._label(right, 16).text = "沒有盔甲。商店買得到，打贏仗也撿得到。"
	else:
		g = WorldEcoUi._grid(ui, WorldShopUi._scroll(right, bag.size()), ["名稱", "說明", "件數", ""])
		var now := WorldCompanions.armor(t, wear)
		for item: String in bag:
			var part := WorldGear.slot(item)
			for v in [WorldLoot.title(item), WorldGear.text(item), str(w.eco["goods"][item])]:
				var l := ui._label(g, 16)
				l.text = v
				if v == WorldLoot.title(item) and float(WorldLoot.info(item)["reduce"]) > float(UnitDefs.ARMORS[now[part]]["reduce"]):
					l.add_theme_color_override("font_color", WorldShopUi.GOOD)
			WorldEcoUi._small(ui, g, "給對方穿", wear.get(part, "") == item, func():
				WorldCompanions.wear_item(w, id, item)
				again.call(), 90.0)
	ui._label(box, 16).text = "給了盔甲，外觀會跟著變。升級換的裝備不會蓋掉你給的，拿回來就換回自己的。武器、盾、馬照自己的。"
	ui._button(box, "返回", func(): one(ui, id, back), 420)


static func _kit(t: Dictionary) -> String:
	var k: Dictionary = TroopTree.equip_of(t)[0]
	var out: Array[String] = []
	for key in ["ranged", "lance", "weapon", "sidearm", "throw"]:
		if str(k.get(key, "")) != "":
			out.append(str(WeaponDefs.by_id(str(k[key]))["name"]))
	if str(k.get("shield", "none")) != "none":
		out.append(str(UnitDefs.SHIELDS[k["shield"]]["name"]))
	if t.has("horse") or t["line"] == "cavalry":
		out.append("騎馬" if not "deer" in str(t.get("horse", "")) else "騎鹿")
	return Lang.list(out)


# ---------------------------------------------------------------------------
# 旅店
# ---------------------------------------------------------------------------
## 旅店視窗的一段：現在在店裡的人
static func inn(ui: WorldMapUi, box: Control, town: String, again: Callable) -> void:
	var w: WorldState = ui.view.world
	for id in WorldCompanions.here(w, town):
		var d := WorldCompanions.def(id)
		ui._button(box, Lang.t("跟{0}談談（{1}，{2} 級）", [d["name"], WorldCompanions.GRADES[d["grade"]], WorldCompanions.stats(w, id).level]), func(): talk(ui, id, again), 420)


## 跟一位還沒加入的人說話
static func talk(ui: WorldMapUi, id: String, back := Callable(), said := "") -> void:
	var w: WorldState = ui.view.world
	var d := WorldCompanions.def(id)
	var st := WorldCompanions.stats(w, id)
	var leave := back if back.is_valid() else ui.close_menu
	var box := ui._open_window(d["name"])
	WorldQuestsUi._text(ui, box, WorldCompanions.words(id, "story"), 18)
	var known: Array[String] = []
	for s in CharacterStats.SKILLS + CharacterStats.PARTY_SKILLS:
		if st.skill(s["id"]) > 0:
			known.append(Lang.t("{0} {1}", [s["name"], st.skill(s["id"])]))
	ui._label(box, 16).text = Lang.t("{0}　等級 {1}　技能：{2}　還沒點的 {3} 點", [WorldCompanions.GRADES[d["grade"]], st.level, Lang.list(known) if not known.is_empty() else "還沒有", st.points])
	ui._label(box, 16).text = _prof(st)
	ui._label(box, 16).text = _gear(id, st)
	if said != "":
		WorldQuestsUi._text(ui, box, said, 18, Color(0.6, 1.0, 0.6))
	var needs := WorldCompanions.needs(w, id)
	var ready := needs.all(func(e): return e["ok"])
	if not needs.is_empty():
		WorldQuestsUi._head(ui, box, "要讓對方跟你走")
		for e in needs:
			WorldQuestsUi._text(ui, box, ("✓ " if e["ok"] else "○ ") + e["text"], 16, Color(0.6, 1.0, 0.6) if e["ok"] else Color.WHITE)
	if needs.any(func(e): return e.has("duel") and not e["ok"]):
		var why := WorldCompanions.duel_wait(w, id)
		if why != "":
			WorldQuestsUi._text(ui, box, why, 16)
		ui._button(box, "「跟我單挑。」（用你身上的武器與馬，輸了不會死）", func(): duel(ui, id), 420).disabled = why != ""
	else:
		if ready:
			WorldQuestsUi._text(ui, box, WorldCompanions.words(id, "join"), 18)
		var cost := WorldCompanions.price(w, id)
		var text := Lang.t("請對方加入：{0} 金，之後每天 {1} 金", [cost, WorldCompanions.wage(st)]) if cost > 0 else Lang.t("請對方加入：每天 {0} 金", [WorldCompanions.wage(st)])
		ui._button(box, text, func():
			if WorldCompanions.hire(w, id):
				one(ui, id, leave), 420).disabled = not ready or int(w.eco["gold"]) < cost
		if ready and int(w.eco["gold"]) < cost:
			ui._label(box, 16).text = Lang.t("你只有 {0} 金", [w.eco["gold"]])
	ui._button(box, "離開", leave, 420)


## 進戰場單挑。在室內時大地圖沒有放在場景樹裡：存檔後放掉，打完重新載入大地圖
static func duel(ui: WorldMapUi, id: String) -> void:
	var view: Node3D = ui.view
	var b := WorldDuel.challenge(view.world, id)
	if not ui is WorldRoomUi:
		view.save()
		view._enter(b)
		return
	var tree := ui.get_tree()
	var scene: String = view.BATTLE_SCENE      # view 等一下就放掉了
	b.can_save = view._can_save
	view._preload.fight(b.us + b.them)
	GameConfig.begin_world_battle(b)
	ui.set_process(false)
	(ui as WorldRoomUi).visit.drop()
	tree.paused = false
	tree.change_scene_to_file(scene)


## 老闆知道誰在哪裡，不收錢
static func rumors(ui: WorldMapUi, back: Callable) -> void:
	var w: WorldState = ui.view.world
	var box := ui._open_window("「這些人都說過想找隊伍。」")
	for id in WorldCompanions.loose(w):
		var d := WorldCompanions.def(id)
		var s := WorldDefs.settlement(WorldCompanions.where(w, id))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		box.add_child(row)
		WorldRumorsUi._see(ui, row, s["at"])
		ui._label(row, 16).text = Lang.t("{0}（{1}，{2} 級）在{3}{4}", [d["name"], WorldCompanions.GRADES[d["grade"]], WorldCompanions.stats(w, id).level, s["name"],
			"" if WorldSiege.nation(w, s) == w.player()["nation"] else Lang.t("，那是{0}的城", [TroopTree.faction(WorldSiege.nation(w, s))["name"]])])
	ui._label(box, 16).text = "新人與老手隔幾天會換一座城；名將一直待在同一座。"
	ui._button(box, "返回", back, 420)
