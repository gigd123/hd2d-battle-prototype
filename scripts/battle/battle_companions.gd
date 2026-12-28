class_name BattleCompanions
extends Node3D
## 玩家的夥伴在戰場上（2026-12-28）：頭上的名字、自己殺敵的熟練度與經驗、倒下時的提示。規則在 WorldCompanions。
## 夥伴就是一個士兵，跟同兵種一起聽命令；打中誰由事件 13 回報（BattleManager._credit），跟電腦主將同一條路。

const NAME_FAR := 45.0                     # 多遠以內看得到名字

var bm: BattleManager
var at := {}                               # 士兵編號 → 夥伴 id
var hud: CanvasLayer = null
var _stats := {}                           # 士兵編號 → CharacterStats
var _tags := {}
var _foe := -1                             # 單挑的對手


## 士兵都生成完之後呼叫。這場沒有夥伴 = null
static func start(p_bm: BattleManager, b: WorldBattle) -> BattleCompanions:
	var c := BattleCompanions.new()
	c.bm = p_bm
	for i in p_bm.count:
		var id := WorldCompanions.id_of(str(UnitDefs.get_def(p_bm.lo_troop[i])["id"])) if p_bm.team[i] == 0 else ""
		if id == "" or not b.world.mates["on"].has(id):
			continue
		c.at[i] = id
		c._stats[i] = b.world.mates["on"][id]["st"]
		if GameConfig.street == null or GameConfig.street.start_n[0] == 0:      # 街道戰接著城牆那一段記
			c._stats[i].begin_battle()
		c._tag(i, WorldCompanions.def(id)["name"])
	if p_bm.duel:                              # 單挑的對手：名字跟生命
		c._foe = 0
		c._tag(0, b.them[0]["name"])
	if c._tags.is_empty():
		c.free()
		return null
	p_bm.companions = c
	if p_bm.native != null and p_bm.native.has_method("watch_setup"):
		p_bm.native.watch_setup(PackedInt32Array(c.at.keys()))
	return c


func _tag(i: int, text: String) -> void:
	var tag := Label3D.new()
	tag.text = text
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 40
	tag.outline_size = 12
	tag.pixel_size = 0.008
	tag.modulate = Color(1.0, 0.88, 0.5)
	tag.visibility_range_end = NAME_FAR
	add_child(tag)
	_tags[i] = tag


func on_hit(i: int, j: int, dmg: float, killed: bool, kind: int) -> void:
	if not GameConfig.growth_enabled or j < 0 or j >= bm.count or bm.winner != -1:
		return
	var st: CharacterStats = _stats[i]
	st.on_hit(BattleLordGrowth.class_used(bm, i, kind), dmg, killed)
	if killed:
		st.on_kill(int(UnitDefs.get_def(bm.lo[j]).get("tier", 1)))


func _process(_delta: float) -> void:
	for i in _tags.keys():
		var tag: Label3D = _tags[i]
		if bm.state[i] == BattleManager.State.DEAD:
			_tags.erase(i)
			tag.queue_free()
			if hud and at.has(i) and bm.fled[i] == 0 and bm.winner == -1:
				hud.toast(Lang.t("{0}重傷倒下了", [WorldCompanions.def(at[i])["name"]]), 3.0)
			continue
		if i == _foe:
			tag.text = Lang.t("{0}　生命 {1}", [GameConfig.world_battle.them[0]["name"], ceili(bm.hp[i])]) if GameConfig.world_battle else ""
		tag.global_position = bm.soldier_position(i) + Vector3(0, 3.3 if bm.utype[i] == BattleManager.UnitType.CAVALRY else 2.4, 0)


## 結算畫面：全部夥伴排成一段（人多時一人一行會超出畫面）
func summary_lines() -> Array[String]:
	var parts: Array[String] = []
	for i in at:
		var st: CharacterStats = _stats[i]
		var kills: int = (st.battle.get("kill_tiers", []) as Array).reduce(func(n, v): return n + int(v), 0)
		parts.append(Lang.t("{0} 打倒 {1} 人、經驗 +{2}{3}{4}", [WorldCompanions.def(at[i])["name"], kills, roundi(float(st.battle["xp"])),
			Lang.t("、升到 {0} 級", [st.level]) if st.level > int(st.battle["level"]) else "",
			"、重傷" if bm.state[i] == BattleManager.State.DEAD and bm.fled[i] == 0 else ""]))
	var out: Array[String] = []
	if not parts.is_empty():
		out.append(Lang.t("夥伴：{0}", [Lang.list(parts, "；")]))
	return out
