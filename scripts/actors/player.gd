class_name PlayerController
extends CharacterBody3D
## 玩家：步行時是 CharacterBody3D；騎馬時關閉自己的碰撞，由馬帶著走，
## 輸入改為驅動馬。武器命中用「掃掠幾何」（前一物理步與這一物理步的刀身連成的面），
## 高速衝鋒也不會穿透目標；同一次揮擊對同一目標只算一次。

signal hit_landed(hits: int, total_damage: float)
signal died
## 以下訊號只給畫面／音效回饋用（CombatFX），判定邏輯不依賴它們
signal swing_started(mounted: bool)
signal hit_detail(point: Vector3, damage: float, killed: bool, closing_speed: float)
signal damaged(amount: float)
signal blocked(point: Vector3)             # 舉盾擋下攻擊
signal shield_broken(point: Vector3, react: int)   # 自己的盾被打破（react：BattleManager.BreakReact）
signal shield_break_dealt(point: Vector3)  # 自己把士兵的盾打破
signal weapon_stuck(point: Vector3)        # 長槍貼身刺不出去
signal weapon_changed(weapon_name: String)
signal hero_changed(on: bool)
signal slam_result(text: String)          # 猛擊砸到地面的結果（給畫面提示）

enum AttackPhase { NONE, WINDUP, SWING, RECOVER }
## 武器數值全部在 WeaponDefs（scripts/combat/weapon_defs.gd），這裡只放跟武器無關的手感數值

@export var walk_speed := 5.0
@export var run_speed := 8.5
## 沒有衝刺鍵：按住 W 往前時，速度從 walk_speed 逐漸加到 run_speed（秒數）；舉盾、拉弓、後退、平移時維持步行速度
@export var run_ramp_time := 1.2
@export var run_ramp_down_time := 0.3
@export var gravity := 25.0
## 跳躍初速（重力 25 → 約 0.85 公尺高，低於摔落傷害門檻）
@export var jump_speed := 6.5
var _run_ramp := 0.0          # 0 = 步行速度、1 = 跑步極速
## 摔落傷害：從高處掉下來，超過 FALL_SAFE 公尺的部分每公尺扣 FALL_DMG_PER_M（城牆 6.5 公尺約扣 60）
const FALL_SAFE := 2.5
const FALL_DMG_PER_M := 15.0
var _fall_top := INF          # 離開地面後到過的最高點（站在地上時是 INF）
@export var max_hp := 250.0
## 四部位盔甲（UnitDefs.ARMORS 的 id）：受到的傷害 × (1 − 總減傷)，跟士兵同一套。大地圖照身上穿的（WorldGear），測試平台都沒穿
var armor: Dictionary = UnitDefs.NO_ARMOR
@export var mount_range := 3.0
@export var mount_duration := 0.35
@export var blade_radius := 0.15
@export var blade_radius_mounted := 0.3   # 馬上揮砍的判定粗一點（高速下容錯）
## 馬上攻擊的調整：揮砍時間拉長一點，讓全速擦身而過時有足夠的出手時機
## 攻擊距離到這個長度的長兵器（陌刀、長柄、孤鴻斬），馬上迎面速度的加成多四成
const LONG_REACH := 2.15
## 揮砍掃過的判定比刀尖多伸這麼多，再用士兵的距離規則（BattleManager.STRIKE_SLACK）收回來：打不打得到只看攻擊距離，不看體型、馬上刀比較粗
const SWEEP_EXTRA := 0.35
## 玩家騎馬時把旁邊的人推到 1.3 m 外（BattleManager 的 pl_radius），士兵的馬是 0.75：攻擊距離補上這個差，
## 從馬身邊緣算起就跟士兵騎兵一樣。不補的話單手劍砍不到並排的騎兵（兩人中心隔 2.05 m，劍只到 1.85）。
const RIDE_EXTRA := 0.55
const MOUNTED_SWING_MULT := 1.3
## 馬上攻擊時自動選邊與瞄準：在正前方這個角度內找最近的敵人
const MOUNTED_ASSIST_DEG := 100.0
const MOUNTED_THRUST_ASSIST_DEG := 35.0
const MOUNTED_RELEASE_WAIT := 0.35
const MOUNTED_MIN_SWING := 0.2        # 馬上放開太早時，最多等幾秒讓敵人進入攻擊距離
var _release_wait := 0.0
var _st_scale := 1.0          # 馬上放開時敵人已經很近：這一刀揮快一點，免得刀還沒到敵人就已經擦身而過
var _thrust_dir := Vector3.ZERO           # 馬上刺擊：鎖定的水平方向（沒有目標時為零 → 用正前方）
@export var block_speed_scale := 0.5
## 盾牌耐久（2026-12-08，跟士兵同一套）：拿單手武器時的盾是 UnitDefs.PLAYER_SHIELD。舉盾擋下 = 這一下完全不受傷，
## 盾扣「傷害 × 攻擊武器的破盾係數」；歸零就破掉，這場戰鬥剩下的時間沒有盾（陣亡重生才換新盾）。
## 盾破了以後單手武器改用武器格擋（BROKEN_PARRY_*，跟雙手武器一樣擋不了箭）。--no-shield-hp 或攻城戰：回到舊的減傷 85%
const BROKEN_PARRY_REDUCE := 0.5
const BROKEN_PARRY_ANGLE := 55.0
## 破盾時自己的反應（依攻擊的 BreakReact：沒有、輕、重、鈍擊）：硬直秒數（期間不能舉盾、出手會被打斷）、被推開的初速
const BREAK_HURT := [0.0, 0.35, 0.6, 0.8]
const BREAK_PUSH := [0.0, 2.5, 4.5, 7.0]
## 蓄力越久破盾越多（傷害不變）：預備姿勢停滿 HOLD_SHIELD_FULL 秒，破盾係數 × (1 + HOLD_SHIELD_BONUS)
const HOLD_SHIELD_FULL := 1.0
const HOLD_SHIELD_BONUS := 0.5
var shield_max: float = UnitDefs.SHIELDS[UnitDefs.PLAYER_SHIELD]["shield_hp"]
var shield_hp := shield_max
var _hold_t := 0.0               # 這一刀在預備姿勢停了幾秒（放開才揮出）
# 步伐（每跑一個動畫循環前進的距離，越大步伐越大）
@export var walk_stride := 1.9
@export var run_stride := 3.2
# 受擊反應
@export var hurt_time := 0.32           # 硬直秒數：移動變慢、蓄力會被打斷
@export var hurt_knockback := 6.0       # 步行時被擊退的初速（m/s）
@export var back_speed_scale := 0.6     # 往後退的速度比例（邊打邊退）
@export var strafe_speed_scale := 0.8   # 左右平移的速度比例

var team := 0
var horse: Horse
var cam_rig: OrbitFollowCamera
var terrain: BattleTerrain
var battle: Node = null               # BattleManager（階段 2 起）
var visual: LayeredActorVisual
const PLAYER_TINT := Color(0.25, 0.45, 0.85)
const PLAYER_TINT_RED := Color(0.85, 0.30, 0.25)
## 衣服的陣營色（藍軍 PLAYER_TINT、紅軍 PLAYER_TINT_RED）；馬上騎士與馬衣也跟著用
var tint := PLAYER_TINT
## 這場攜帶的武器（WeaponDefs 編號）；空的 = 全部 12 把都能換
var weapon_set: Array[int] = []
## 陣亡後 4 秒在出生點重生；關掉的話陣亡就一直倒著（戰場改成觀戰）
var respawn_enabled := true
## 在城鎮、城堡、村莊裡走動（TownScene）：不能出手、舉盾、換武器
var outfit := ""                      # 身上穿的盔甲、頭盔畫成哪一套圖（WearSet）；"" = 預設的騎士
var peaceful := false
## 戰後統計
var dmg_dealt := 0.0
var dmg_taken := 0.0
var arrows_fired := 0
var arrows_hit := 0
var deaths := 0
var _baked: BakedSpriteSet = null     # 預渲染圖集（null = 用佔位圖）
var spawn_point := Vector3.ZERO

var mounted := false
var hp := 250.0
## 指揮官技能（battle_skills.gd 戰士型）：自己的攻擊傷害倍率
var skill_dmg_mult := 1.0
## 平舉騎槍衝刺（2026-12-08，跟士兵同一套 BattleManager.COUCH_*）：騎馬拿能平舉的武器（長槍）、連續奔馳 COUCH_LOWER 秒以上、
## 沒在出手、舉盾、放技能時自動放平（2026-12-13 Leo：不用按左鍵；按住左鍵停在預備姿勢也算）；槍尖碰到正前方的敵人就刺中（couch_hit），之後收槍 COUCH_RECOVER 秒
var couched := false
var _couch_t := 0.0          # 連續奔馳了幾秒
var _couch_cd := 0.0         # 收槍剩幾秒
## 指揮官技能（戰士型）：血量倍率。騎士和英雄都乘這個，切換英雄也不會掉（用 apply_skill_hp_mult 設定）
var skill_hp_mult := 1.0
## 目前 max_hp 裡已經乘進去的總血量倍率（指揮官 × 體魄）；換算原始血量用
var _hp_applied := 1.0
## 盾的原始耐久（持盾技能另外乘）
var _shield_base: float = UnitDefs.SHIELDS[UnitDefs.PLAYER_SHIELD]["shield_hp"]
var _shield_angle: float = UnitDefs.SHIELDS[UnitDefs.PLAYER_SHIELD]["block_angle_deg"]
## 指揮官技能的動作（只有畫面）：&"warcry" 戰吼／重整號令（高舉武器揮動）、&"slam" 猛擊（從頭頂往下砸；騎馬時往馬側前方劈）
## 猛擊（玩家按 R）：先把武器往右後方拉滿停 SLAM_RAISE 秒，再播 0.6 秒的橫掃動作（2026-12-13 從砸地改）；動作的 32% 時掃過正前方＝結算傷害的時刻
const SLAM_RAISE := 0.3
const SLAM_ANIM := 0.6
const SLAM_IMPACT := SLAM_RAISE + SLAM_ANIM * 0.32
const SLAM_MOVE := 0.35               # 出招中步行速度倍率
const SKILL_ANIM_LEN := {&"warcry": 1.2, &"slam": SLAM_RAISE + SLAM_ANIM}
var _slam_t := -1.0                   # 猛擊出招經過秒數（-1 = 沒有在放）
var _slam_done := false
var _slam_queued := false             # 出招中按了猛擊：這一刀收招完立刻接（優先於預約的下一刀）
var _skill_anim := &""
var _skill_anim_left := 0.0
var dead := false
var facing := Vector3(0, 0, -1)
var attack_phase := AttackPhase.NONE
var attack_timer := 0.0
var total_kills := 0
## 成長：射出去的箭算哪一類熟練度（箭飛行中換武器也算原本那把）
var _shot_class := "bow"
signal grew(text: String)                   # 熟練度或等級升了（給畫面提示）
## 最近幾次揮擊的掃掠線段（除錯繪製用）：每筆 [prev_tip, tip, base, 剩餘秒數]
var debug_sweeps: Array = []

var _mount_t := -1.0
var _mount_from := Vector3.ZERO
var _respawn_timer := 0.0
var _swing_hit: Dictionary = {}
var _swing_prev_base := Vector3.ZERO
var _swing_prev_tip := Vector3.ZERO
var _walk_phase := 0.0
var _prev_pos := Vector3.ZERO
var _cur_pos := Vector3.ZERO
var _shape: CollisionShape3D
var _swing_dir := 1.0            # +1：右→左橫掃；-1：左→右（連段交替）
var _attack_buffered := false    # 收招中按下攻擊 → 收招結束立刻接下一刀
var _swing_t := -1.0             # 目前揮擊進度 0..1；-1 = 沒有在揮
var weapon := 0                  # WeaponDefs 的索引
var wdef: Dictionary = WeaponDefs.get_def(0)
var blocking := false
## 弓：拉弓秒數（-1 = 沒在拉）、瞄準視角（1 = 第三人稱肩後、2 = 第一人稱）
var draw_t := -1.0
var aim_view := 1
var _aim_spread := 0.0           # 目前（或剛射出那一箭）的準心散布角度（度）
var _aim_rng := RandomNumberGenerator.new()  # 箭在準心圈內偏到哪裡（玩家自己的亂數，不動士兵之間的亂數）
var _release_t := -1.0           # 放箭動作剩餘秒數
var _aim_linger := 0.0           # 放箭後瞄準視角多停留的秒數（看得到箭飛出去、有沒有射中）
## 按住攻擊鍵時停在揮擊前的預備姿勢，放開才揮出
@export var hold_to_swing := true
@export var aim_linger_time := 0.7
var _force_swing := false        # 測試或程式觸發的揮擊：不等放開
signal arrow_hit_confirmed(point: Vector3, damage: float, killed: bool)
var hurt_t := 0.0                # >0：受擊硬直中
var _knock := Vector3.ZERO       # 擊退速度（逐漸衰減）
## 落馬（馬被打死）：倒地這麼多秒，不能移動、出手、舉盾
const KNOCKDOWN_TIME := 1.5
var down_t := 0.0
var _hrng := RandomNumberGenerator.new()     # 打在馬身上還是人身上（玩家自己的亂數，不動士兵之間的亂數）
var horse_kills_taken := 0                   # 開發統計：騎的馬被打死幾次
var _flash_t := 0.0              # 受擊閃紅剩餘秒數
var _recoil := Vector3.ZERO      # 畫面上的後仰位移（不影響判定）
## 英雄（HeroDefs）：測試功能選單切換。英雄時 wdef 是孤鴻斬（每次出手依連段換成橫掃或突刺招式）或震天弓（hero_bow）
var hero := false
var hero_bow := false            # 英雄目前拿的是弓（切換武器鍵和刀互換）
var _combo_i := 0
var _combo_idle := 99.0
var _knight_stats := {}          # 切成英雄前的騎士數值（切回來時還原）


func _ready() -> void:
	refresh_stats()            # 人物技能（體魄、持盾）；全 0 時什麼都不變
	hp = max_hp
	floor_max_angle = deg_to_rad(46.0)
	floor_snap_length = 0.4
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	_shape = CollisionShape3D.new()
	_shape.name = "Shape"
	_shape.shape = cap
	_shape.position = Vector3(0, 0.9, 0)     # 原點在腳底
	add_child(_shape)
	_build_visual()
	GameConfig.art_mode_changed.connect(_build_visual)
	_prev_pos = global_position
	_cur_pos = global_position


## 建立（或重建）畫面：有預渲染圖就用它（身體＋劍兩層），否則用佔位圖
func _build_visual() -> void:
	if visual:
		visual.queue_free()
	visual = LayeredActorVisual.new()
	visual.name = "PlayerVisual"
	_baked = GameConfig.baked_set(art_set_name())
	if _baked:
		visual.setup_main_baked(_baked, visual_layers(_baked), tint)
	else:
		visual.setup_main(PlaceholderArt.unit_atlas_tinted(PlaceholderArt.Unit.INFANTRY, tint), PlaceholderArt.HUMAN_FRAME, PlaceholderArt.HUMAN_ROWS)
	add_child(visual)


## 預渲染圖集名稱：英雄用自己的圖集，其餘是騎士（馬上的騎士圖也跟著換）
func art_set_name() -> String:
	if not hero:
		if outfit != "" and GameConfig.hd_units() and GameConfig.baked_set(outfit):
			return outfit
		return "player" if GameConfig.hd_units() else "knight"       # 舊美術沒有玩家專屬的圖
	if peaceful and GameConfig.baked_set(HeroDefs.HERO["art_bare"]):
		return HeroDefs.HERO["art_bare"]          # 城鎮裡不戴盔
	return HeroDefs.HERO["art"]


## 換上一套穿著（WearSet 的名字，WorldGear.outfit 給的；"" = 預設的騎士），自己與馬上的自己都重畫
func set_outfit(set_name: String) -> void:
	if outfit == set_name:
		return
	outfit = set_name
	_build_visual()
	if horse:
		horse.call("_build_visual")


## 設定指揮官血量倍率：目前形態（騎士或英雄）的原始血量 × m，之後切換形態也一直乘著。重複呼叫不會疊乘
func apply_skill_hp_mult(m: float) -> void:
	skill_hp_mult = maxf(m, 0.01)
	_reapply_hp(false)


## 人物技能與熟練度（CharacterStats）：騎士用 GameConfig.char_stats["knight"]、英雄用 ["hero"]
func stats() -> CharacterStats:
	return GameConfig.char_stats["hero" if hero else "knight"]


## 人物技能改了（測試選單、開局、切換英雄）：重算血量上限與盾耐久，目前血量、盾依比例換算
func refresh_stats() -> void:
	_reapply_hp(true)
	_refresh_shield()


## 換一面盾（WorldGear，開戰前）：耐久與擋得到的角度照 UnitDefs.SHIELDS，耐久補滿
func set_shield(id: String) -> void:
	var d: Dictionary = UnitDefs.SHIELDS[id]
	_shield_base = d["shield_hp"]
	_shield_angle = d["block_angle_deg"]
	_refresh_shield()
	shield_hp = shield_max


## 持盾：盾耐久上限 = 原始耐久 × 倍率；目前耐久照比例換算（已經破了的盾還是破的）
func _refresh_shield() -> void:
	var new_max := _shield_base * stats().shield_hp_mult()
	if shield_hp > 0.0:
		shield_hp = shield_hp / maxf(shield_max, 1.0) * new_max
	shield_max = new_max


## 把 max_hp 換成「原始血量 × 指揮官倍率 × 體魄」。keep_ratio：目前血量照比例換算（否則不動）
func _reapply_hp(keep_ratio: bool) -> void:
	var base := max_hp / _hp_applied
	var ratio := hp / maxf(max_hp, 1.0)
	_hp_applied = skill_hp_mult * stats().hp_mult()
	max_hp = base * _hp_applied
	if keep_ratio and not dead:
		hp = max_hp * ratio


## 步行／奔跑速度（含步法技能）
func walk_spd() -> float:
	return walk_speed * stats().run_mult()


func run_spd() -> float:
	return run_speed * stats().run_mult()


## 騎術：騎著的馬的速度倍率（Horse 每一步問這個）
## 地形移動倍率照玩家所屬國家（國家 × 地形表，BattleManager.player_ground_mult；國家沒寫這種地形 = 1）
func ground_speed_mult(cav: bool) -> float:
	if battle != null and battle.has_method("player_ground_mult"):
		return float(battle.call("player_ground_mult", cav))
	return 1.0


func ride_speed_mult() -> float:
	var fear := 1.0       # 馬怕象：靠近敵方戰象跑不快（跟士兵騎兵同一套）
	if battle is BattleManager and battle.elephants != null:
		fear = battle.elephants.fear_mult(global_position, team)
	return stats().ride_mult() * fear


## 近戰傷害倍率：近戰技能＋指揮官戰士型，共用上限（CharacterStats.MELEE_BONUS_CAP）
func melee_dmg_mult() -> float:
	return stats().melee_mult(skill_dmg_mult)


## 造成傷害／擊殺的統一入口：記戰績＋成長（cls = 用哪類武器打的；"" = 不是武器，例如馬踏、猛擊，只給經驗）
func credit(dmg: float, killed: bool, cls: String) -> void:
	dmg_dealt += dmg
	if killed:
		total_kills += 1
	if not GameConfig.growth_enabled:
		return
	var r := stats().on_hit(cls, dmg, killed)
	_announce_growth(cls, int(r[0]), int(r[1]))


## BattleManager：玩家打死一個士兵（tier = 對方兵種階級）→ 擊殺經驗
func on_kill_tier(tier: int) -> void:
	if not GameConfig.growth_enabled:
		return
	_announce_growth("", 0, stats().on_kill(tier))


## 出手一次：當下那把武器的熟練度練習量
func _grow_swing(cls: String) -> void:
	if not GameConfig.growth_enabled:
		return
	_announce_growth(cls, int(stats().on_swing(cls)[0]), 0)


func _announce_growth(cls: String, prof_up: int, lv_up: int) -> void:
	var st := stats()
	if lv_up > 0:
		grew.emit(Lang.t("升級！等級 {0}　技能點 +{1}（未分配 {2}，Esc → 測試功能 → 配點）", [st.level, lv_up * CharacterStats.POINTS_PER_LEVEL, st.points]))
	elif prof_up > 0 and int(st.prof.get(cls, 0)) % 5 == 0:
		grew.emit(Lang.t("{0}熟練 {1}", [CharacterStats.class_name_of(cls), int(st.prof[cls])]))


## 熟練度：這把武器的動作時間倍率（1 = 沒加快）
func _prof_t() -> float:
	return stats().time_mult(wdef)


## 切換成英雄／切回騎士。出手或拉弓中不能切；血量依比例換算
func set_hero(on: bool) -> void:
	if on == hero or attack_phase != AttackPhase.NONE or draw_t >= 0.0 or _release_t >= 0.0:
		return
	var ratio := hp / maxf(max_hp, 1.0)
	var old_layer: String = wdef["layer"]
	var old_baked := _baked
	hero = on
	hero_bow = false
	if on:
		# 存的是沒乘指揮官倍率的騎士原始血量
		_knight_stats = {"max_hp": max_hp / _hp_applied, "walk_speed": walk_speed, "run_speed": run_speed}
		_hp_applied = skill_hp_mult * stats().hp_mult()      # stats() 已經是英雄的
		max_hp = HeroDefs.HERO["max_hp"] * _hp_applied
		walk_speed = HeroDefs.HERO["walk_speed"]
		run_speed = HeroDefs.HERO["run_speed"]
		wdef = HeroDefs.weapon()
	else:
		var kb: float = _knight_stats.get("max_hp", max_hp / _hp_applied)
		_hp_applied = skill_hp_mult * stats().hp_mult()
		max_hp = kb * _hp_applied
		walk_speed = _knight_stats.get("walk_speed", walk_speed)
		run_speed = _knight_stats.get("run_speed", run_speed)
		wdef = WeaponDefs.get_def(weapon)
	if not dead:
		hp = max_hp * ratio
	_refresh_shield()
	_combo_i = 0
	blocking = false
	_build_visual()
	if horse:
		horse.call("_build_visual")
	if old_baked and old_baked != _baked:
		old_baked.release_layer(old_layer)
	hero_changed.emit(on)
	weapon_changed.emit(wdef["name"])


## 英雄沒在出手時的武器：孤鴻斬（橫掃招式）或震天弓
func _hero_weapon() -> Dictionary:
	return HeroDefs.bow() if hero_bow else HeroDefs.weapon()


## 英雄出手：奔跑中一律突刺，否則照連段（橫掃、橫掃、突刺）；停手太久連段從頭開始
func _pick_hero_move() -> void:
	if _combo_idle > HeroDefs.COMBO_RESET:
		_combo_i = 0
	var combo: Array = HeroDefs.HERO["weapon"]["combo"]
	var move: String = combo[_combo_i % combo.size()]
	if _is_running():
		move = "thrust"
	_combo_i += 1
	wdef = HeroDefs.weapon_thrust() if move == "thrust" else HeroDefs.weapon()


## 正在奔跑或奔馳（英雄出手改突刺用）：步行超過步行速度、騎馬超過小跑
func _is_running() -> bool:
	if mounted:
		return horse != null and horse.speed > horse.trot_speed
	return Vector2(velocity.x, velocity.z).length() > walk_spd() + 0.5


## 步行到現在踩了幾步（腳步聲用；一個步伐週期左右各一步，跟走路、跑步的動作圖對齊）
func step_count() -> int:
	return int(_walk_phase / ((run_stride if _is_running() else walk_stride) * 0.5))


## 目前武器要疊哪些圖層：身體＋（盾）＋武器。舊的烘焙圖沒有盾／該武器圖層時自動略過。
func visual_layers(bs: BakedSpriteSet) -> Array:
	var out := ["body"]
	if wdef["shield"] and not (shield_counts() and shield_hp <= 0.0) and bs.has_layer("shield"):
		out.append("shield")
	out.append(wdef["layer"] if bs.has_layer(wdef["layer"]) else "sword")
	return out


## 依戰鬥設定配置玩家：陣營、攜帶武器（WeaponDefs id 陣列）
func configure(p_team: int, weapon_ids: Array) -> void:
	team = p_team
	tint = PLAYER_TINT_RED if p_team == 1 else PLAYER_TINT
	weapon_set.clear()
	for w in weapon_ids:
		var k := WeaponDefs.index_of(str(w))
		if (WeaponDefs.is_player(k) or (GameConfig.weapon_test != "" and WeaponDefs.ALL[k].get("test", false))) and WeaponDefs.ALL[k]["id"] == str(w) and not weapon_set.has(k):
			weapon_set.append(k)
	if not weapon_set.is_empty():
		weapon = weapon_set[0]
		if not hero:
			wdef = WeaponDefs.get_def(weapon)
	_build_visual()
	if horse:
		horse.call("_build_visual")


## 開局直接在馬上（不播上馬動作）
func mount_instant() -> void:
	if horse == null or mounted or horse.dead:
		return
	_start_mount()
	_mount_t = -1.0
	global_position = horse.global_position
	facing = horse.forward()


## 換武器：dir = +1 下一把、-1 上一把（有攜帶清單時只在清單內切換）
func _switch_weapon(dir := 1) -> void:
	if hero and _release_t >= 0.0:
		return                         # 剛放箭的收招還沒完，不能靠換武器跳過
	var old_layer: String = wdef["layer"]
	if hero:
		hero_bow = not hero_bow        # 英雄固定帶孤鴻斬和震天弓
	elif weapon_set.size() > 0:
		var k := weapon_set.find(weapon)
		weapon = weapon_set[posmod(k + dir, weapon_set.size())]
	else:
		var ps := WeaponDefs.player_indices()
		weapon = ps[posmod(ps.find(weapon) + dir, ps.size())]
	wdef = _hero_weapon() if hero else WeaponDefs.get_def(weapon)
	draw_t = -1.0
	_build_visual()
	if horse:
		horse.call("_build_visual")
	# 換下來的武器圖層釋放記憶體（每張圖層圖集都不小）
	if _baked and old_layer != wdef["layer"]:
		_baked.release_layer(old_layer)
	weapon_changed.emit(wdef["name"])


func weapon_name() -> String:
	return Lang.t("{0}・{1}", [HeroDefs.HERO["name"], wdef["name"]]) if hero else String(wdef["name"])


func is_bow() -> bool:
	return wdef["kind"] == "bow"


## 正在用弓瞄準（相機與準心用）
func is_aiming() -> bool:
	return is_bow() and draw_t >= 0.0 and not dead


## 相機與準心用：拉弓中，或剛放箭的短暫時間（讓玩家看到箭有沒有射中）
func aim_view_active() -> bool:
	return is_bow() and not dead and (draw_t >= 0.0 or _aim_linger > 0.0)


## 準心散布角度（度）：拉弓中隨時間收縮、穩住、手痠散開；放箭後停在射出那一刻的大小。
## 騎馬時吃騎射（2026-12-23），而且馬跑越快越散（馬速 ÷ 全速）
func aim_spread() -> float:
	if not GameConfig.aim_spread_enabled:
		return 0.0
	if draw_t < 0.0:
		return _aim_spread
	return stats().aim_spread_deg(draw_t, mounted, _horse_speed_frac())


## 騎著的馬目前速度佔全速的比例（沒騎馬 = 0）
func _horse_speed_frac() -> float:
	if not mounted or horse == null or horse.gallop_speed <= 0.0:
		return 0.0
	return clampf(absf(horse.speed) / horse.gallop_speed, 0.0, 1.0)


func draw_power() -> float:
	if draw_t < 0.0:
		return 0.0
	return clampf(draw_t / (float(wdef["draw_time"]) * _prof_t()), 0.0, 1.0)


## 測試武器場景（WeaponTest）指定的攻擊距離：x 步戰、y 馬上；0 = 照武器表
var test_reach := Vector2.ZERO


func reach() -> float:
	if test_reach != Vector2.ZERO:
		return test_reach.y if mounted else test_reach.x
	return float(wdef["reach"])            # 馬上、步戰一樣（Leo 2027-01-01）


## 揮擊進度 0..1（含蓄力與收招），給預渲染動畫選幀：蓄力 = 前 1/3，揮出 = 中段，收招 = 最後 1/6
func attack_anim_progress() -> float:
	if wdef["kind"] == "thrust":
		# 刺擊動畫：0~0.3 收槍、0.5 刺出、之後收回
		if couched:
			return 0.55              # 平舉：停在槍往前伸出的那一格
		match attack_phase:
			AttackPhase.WINDUP:
				return (1.0 - attack_timer / _wt()) * 0.4
			AttackPhase.SWING:
				return 0.4 + (1.0 - attack_timer / _st()) * 0.3
			AttackPhase.RECOVER:
				return 0.7 + (1.0 - attack_timer / _rt()) * 0.3
		return 0.0
	match attack_phase:
		AttackPhase.WINDUP:
			return (1.0 - attack_timer / _wt()) / 3.0
		AttackPhase.SWING:
			return 1.0 / 3.0 + (1.0 - attack_timer / _st()) * 0.5
		AttackPhase.RECOVER:
			return 5.0 / 6.0 + (1.0 - attack_timer / _rt()) / 6.0
	return 0.0


func _attack_action(on_horse: bool) -> String:
	if wdef["anim"] == "thrust":
		if on_horse:
			return "ride_thrust"
		return "walk_thrust" if _moving() else "thrust"
	var side := "_a" if _swing_dir > 0.0 else "_b"
	var base := "heavy" if wdef["anim"] == "heavy" else "attack"
	if on_horse:
		return "ride_" + base + side
	if _moving():
		return "walk_" + base + side
	return base + side


func _ready_action() -> String:
	if wdef["anim"] == "thrust":
		return "walk_thrust_ready"
	var side := "_a" if _swing_dir > 0.0 else "_b"
	return ("walk_heavy_ready" if wdef["anim"] == "heavy" else "walk_attack_ready") + side


func _moving() -> bool:
	return Vector2(velocity.x, velocity.z).length() > 0.5


func _wt() -> float:
	return float(wdef["windup"]) * _prof_t()


func _st() -> float:
	return float(wdef["swing"]) * (MOUNTED_SWING_MULT * _st_scale if mounted else 1.0) * _prof_t()


func _rt() -> float:
	return float(wdef["recover"]) * _prof_t()


## 舉盾或用武器格擋時的動作名（block / walk_block / ride_block，或 parry 系列）
func _guard_action(prefix: String) -> String:
	var base := "parry" if guard_kind() == "weapon" else "block"
	return prefix + base


func _row_or(action: String, fallback: String, progress: float) -> int:
	return _baked.row_at_progress(action if _baked.has_action(action) else fallback, progress)


## 預渲染圖：步行時選哪一列
func _baked_foot_row() -> int:
	if dead:
		return _baked.row_at_time("death", 4.0 - _respawn_timer)
	var spd := Vector2(velocity.x, velocity.z).length()
	if is_bow():
		if _release_t >= 0.0:
			return _row_or("bow_release", "idle", 1.0 - _release_t / _rt())
		if draw_t >= 0.0:
			if spd > 0.3 and draw_power() > 0.5:
				return _row_or("walk_bow", "walk", fmod(_walk_phase / walk_stride, 1.0))
			return _row_or("bow_draw", "idle", draw_power())
	if attack_phase == AttackPhase.WINDUP and attack_timer <= 0.0 and spd > 0.3:
		# 按住武器蓄力不放、同時在走：上半身停在舉起姿勢，腳照常走
		var ready := _ready_action()
		if _baked.has_action(ready):
			return _baked.row_at_progress(ready, fmod(_walk_phase / walk_stride, 1.0))
	if attack_phase != AttackPhase.NONE:
		var fb := ("thrust" if wdef["anim"] == "thrust" else ("attack_a" if _swing_dir > 0.0 else "attack_b"))
		return _row_or(_attack_action(false), fb, attack_anim_progress())
	if down_t > 0.0:
		# 落馬倒地再爬起（舊的烘焙圖沒有這組動作就停在受擊姿勢）
		if _baked.has_action("fall_getup"):
			return _baked.row_at_progress("fall_getup", clampf(1.0 - down_t / KNOCKDOWN_TIME, 0.0, 0.999))
		return _row_or("hurt", "idle", 1.0)
	if _skill_anim != &"" and not blocking and hurt_t <= 0.0:
		var sa := ("walk_" + _skill_anim) if spd > 0.3 else String(_skill_anim)
		return _row_or(sa, String(_skill_anim), _skill_anim_progress())
	if hurt_t > 0.0 and not blocking:
		return _row_or("hurt", "idle", 1.0 - hurt_t / hurt_time)
	if blocking:
		if spd > 0.3:
			return _row_or(_guard_action("walk_"), "walk", fmod(_walk_phase / walk_stride, 1.0))
		return _row_or(_guard_action(""), "idle", fmod(Time.get_ticks_msec() / 1000.0, 1.0))
	if spd > 0.3:
		if spd > (walk_spd() + run_spd()) * 0.5:
			return _baked.row_at_progress("run", fmod(_walk_phase / run_stride, 1.0))
		return _baked.row_at_progress("walk", fmod(_walk_phase / walk_stride, 1.0))
	return _baked.row_at_time("idle", Time.get_ticks_msec() / 1000.0)


# ---------------------------------------------------------------------------
# 給其他系統查詢的介面
# ---------------------------------------------------------------------------
func is_seated() -> bool:
	return mounted and _mount_t < 0.0


func is_targetable() -> bool:
	return not dead


## 邏輯上的身體中心（士兵攻擊距離以此計算）
func body_center() -> Vector3:
	return global_position + Vector3(0, 2.0 if mounted else 1.0, 0)


func move_velocity() -> Vector3:
	if mounted and horse:
		return horse.forward() * horse.speed + horse.right() * horse.side
	return Vector3(velocity.x, 0, velocity.z)


## from_pos：攻擊來源位置（決定擊退方向）；不給就往面向的反方向退
## ranged：是不是箭（用武器格擋擋不了箭，盾可以）
## horse_ch：騎馬時這一擊打在馬身上的機率（0 = 一定打人；舉盾擋下的照舊算擋在盾上）
## sh：攻擊的破盾能力 [破盾係數, 破盾額外傷害係數, BreakReact]（BattleManager.shield_info）；沒給 = 普通武器
## impact：衝擊型的攻擊（長槍截停刺中衝鋒的馬）：盾照舊只減傷、不會完全擋下，但一樣扣盾的耐久（2026-12-08 Leo 同意）
func take_damage(amount: float, from_pos = null, ranged := false, horse_ch := 0.0, sh: Array = [], impact := false) -> void:
	if dead:
		return
	var raw := amount
	if horse_ch > 0.0 and is_seated() and horse and not horse.dead and _horse_can_be_hurt() and not _blocks(from_pos, ranged):
		if _hrng.randf() < horse_ch:
			# 截停、平舉騎槍：馬一下最多扣 PLAYER_HORSE_HIT_MAX（馬鎧減傷後），滿血不會一擊死
			if horse.take_damage(minf(amount, horse.max_hp * BattleManager.PLAYER_HORSE_HIT_MAX / horse.armor_mult) if impact else amount):
				_horse_killed()
			return
	# 盔甲減傷（跟士兵同一套：先盾、再盔甲）；sh 第 4 個 = 攻擊的近戰破甲（雙手斧的重擊），盔甲減傷只剩 (1 − 破甲)
	var pierce: float = float(sh[3]) if sh.size() > 3 else 0.0
	amount *= 1.0 - UnitDefs.armor_reduce(armor, UnitDefs.ARMOR_CAP_HERO) * (1.0 - pierce)
	var away := -facing
	if from_pos != null:
		away = global_position - (from_pos as Vector3)
		away.y = 0.0
		away = away.normalized() if away.length_squared() > 0.0001 else -facing
	# 舉盾：正前方的攻擊不會硬直也不會被打斷。盾算耐久時完全擋下（只扣盾的耐久）；武器格擋（或盾不算耐久）照舊減傷
	if _blocks(from_pos, ranged):
		var bpoint := global_position + Vector3(0, 2.0 if mounted else 1.1, 0) - away * 0.5
		if not mounted:
			_knock = away * 1.6
		if guard_kind() == "shield" and shield_counts():
			var sd: float = float(sh[0]) if sh.size() > 2 else 1.0
			shield_hp -= raw * sd
			if impact:
				hp -= amount * (1.0 - _guard_reduce())
				dmg_taken += amount * (1.0 - _guard_reduce())
			blocked.emit(bpoint)
			if shield_hp <= 0.0:
				_break_own_shield(raw, sh, away, bpoint)
			elif hp <= 0.0:
				_die()
			return
		var red := _guard_reduce()
		hp -= amount * (1.0 - red)
		dmg_taken += amount * (1.0 - red)
		blocked.emit(bpoint)
		if hp <= 0.0:
			_die()
		return
	hp -= amount
	dmg_taken += amount
	hurt_t = hurt_time
	# 被打中會中斷目前的動作（蓄力、揮出、收招都算）。
	# 騎馬時例外：衝鋒擦身而過時步兵幾乎一定先砍到人，若每次都打斷，按住蓄力衝進去就永遠揮不出來
	# （自動測試裡沒揮出去的那幾刀全是這個原因）。馬上照樣扣血、閃紅，但這一刀照樣揮。
	if attack_phase != AttackPhase.NONE and not mounted:
		attack_phase = AttackPhase.NONE
		_swing_t = -1.0
		_attack_buffered = false
	draw_t = -1.0                    # 拉弓也會被打斷
	_flash_t = 0.18
	_recoil = away * (0.12 if mounted else 0.25)
	if not mounted:
		_knock = away * hurt_knockback * clampf(amount / 15.0, 0.5, 1.3)
	damaged.emit(amount)
	if hp <= 0.0:
		_die()


## 這一擊會不會被舉著的盾／武器擋到（take_damage 也用這個判斷）
func _blocks(from_pos, ranged: bool) -> bool:
	if not blocking or from_pos == null:
		return false
	var gk := guard_kind()
	var can_guard: bool = gk == "shield" or (gk == "weapon" and not ranged)
	var away: Vector3 = global_position - (from_pos as Vector3)
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.0001 else -facing
	return can_guard and facing.dot(-away) > cos(deg_to_rad(_guard_angle()))


## 這場的盾算不算耐久（野戰、沒加 --no-shield-hp）
func shield_counts() -> bool:
	return GameConfig.shield_hp_enabled and (battle == null or battle.get("siege") == null)


## 右鍵格擋用什麼："shield" 舉盾｜"weapon" 用武器格擋（雙手武器，或盾已經破了的單手武器）｜"none"
func guard_kind() -> String:
	var b: String = wdef["block"]
	if b == "shield" and shield_counts() and shield_hp <= 0.0:
		return "weapon"
	return b


func _guard_reduce() -> float:
	if wdef["block"] == "shield" and guard_kind() == "weapon":
		return BROKEN_PARRY_REDUCE
	return float(wdef["block_reduce"])


func _guard_angle() -> float:
	if wdef["block"] == "shield" and guard_kind() == "weapon":
		return BROKEN_PARRY_ANGLE
	if guard_kind() == "shield":
		return _shield_angle + stats().shield_angle_bonus()    # 持盾：舉盾可擋的角度
	return float(wdef["block_angle_deg"])


## 自己的盾被打破：盾不見了（畫面重組）、受破盾傷害（這一擊的傷害 × 破盾額外傷害係數，再算盔甲）、
## 依攻擊種類硬直與被推開（同一個受擊動作，只是長短、力道不同）
func _break_own_shield(raw: float, sh: Array, away: Vector3, point: Vector3) -> void:
	shield_hp = 0.0
	var react: int = int(sh[2]) if sh.size() > 2 else BattleManager.BreakReact.LIGHT
	var bonus: float = raw * (float(sh[1]) if sh.size() > 2 else 0.2) * (1.0 - UnitDefs.armor_reduce(armor, UnitDefs.ARMOR_CAP_HERO))
	blocking = false
	_build_visual()
	if horse:
		horse.call("_build_visual")
	shield_broken.emit(point, react)
	if react == BattleManager.BreakReact.NONE:
		if hp <= 0.0:
			_die()
		return
	hurt_t = BREAK_HURT[react]
	_flash_t = 0.18
	_recoil = away * (0.15 if mounted else 0.3) * (1.0 + 0.5 * float(react - 1))
	if not mounted:
		_knock = away * BREAK_PUSH[react]
	if bonus > 0.0:
		hp -= bonus
		dmg_taken += bonus
		damaged.emit(bonus)
	if hp <= 0.0:
		_die()


func _horse_can_be_hurt() -> bool:
	return GameConfig.horse_hp_enabled and battle != null and battle.get("siege") == null


## 騎的馬被打死：摔下馬、倒地 KNOCKDOWN_TIME 秒（玩家不會因此死亡）
func _horse_killed() -> void:
	horse_kills_taken += 1
	var v := horse.forward() * horse.speed
	_dismount()
	down_t = KNOCKDOWN_TIME
	blocking = false
	attack_phase = AttackPhase.NONE
	_slam_queued = false
	_swing_t = -1.0
	_attack_buffered = false
	draw_t = -1.0
	_knock = Vector3(v.x, 0, v.z) * 0.3       # 摔出去滑一小段
	# 摔傷：跟士兵落馬同一套（BattleManager.HORSE_FALL_*），越快摔得越重
	take_damage(BattleManager.HORSE_FALL_DMG + Vector2(v.x, v.z).length() * BattleManager.HORSE_FALL_PER_SPEED)


func _die() -> void:
	if dead:
		return
	hp = 0.0
	if mounted and _mount_t < 0.0:
		_dismount()          # 落馬
	dead = true
	deaths += 1
	blocking = false
	_respawn_timer = 4.0
	attack_phase = AttackPhase.NONE
	_slam_queued = false
	_swing_t = -1.0
	died.emit()


## 放技能時播對應動作（BattleSkills 呼叫）。不影響操作：期間照常能移動、出手（出手、舉盾時改播那些動作）
func play_skill_anim(kind: StringName) -> void:
	if dead or not SKILL_ANIM_LEN.has(kind):
		return
	_skill_anim = kind
	_skill_anim_left = SKILL_ANIM_LEN[kind]


func _skill_anim_progress() -> float:
	if _skill_anim == &"slam":
		# 前 SLAM_RAISE 秒停在第一格（武器拉到右後方），之後才橫掃
		var el := float(SKILL_ANIM_LEN[&"slam"]) - _skill_anim_left
		return clampf((el - SLAM_RAISE) / SLAM_ANIM, 0.0, 0.999)
	return clampf(1.0 - _skill_anim_left / float(SKILL_ANIM_LEN[_skill_anim]), 0.0, 0.999)


# ---------------------------------------------------------------------------
# 猛擊（BattleSkills.player_strike 檢查完冷卻後呼叫 start_slam；砸到地面時回呼 player_strike_impact）
# ---------------------------------------------------------------------------
func can_start_slam() -> bool:
	return not dead and down_t <= 0.0 and _mount_t < 0.0 and attack_phase == AttackPhase.NONE and draw_t < 0.0 and _slam_t < 0.0 and not is_bow()


## 正在揮擊（蓄力～收招）時按猛擊：先記住，收招完由 _physics_process 接著放。不打斷、不加快這一刀；
## 這一刀被敵人打斷時馬上接（受擊本來就不擋猛擊）；倒地、陣亡才取消
func queue_slam() -> void:
	if not dead and down_t <= 0.0 and _mount_t < 0.0 and attack_phase != AttackPhase.NONE and not is_bow():
		_slam_queued = true


func _try_queued_slam() -> void:
	if not _slam_queued or attack_phase != AttackPhase.NONE:
		return
	_slam_queued = false
	var sk = battle.get("skills") if battle != null else null
	if sk != null:
		sk.player_strike(self)


func is_slamming() -> bool:
	return _slam_t >= 0.0


func start_slam() -> void:
	_slam_queued = false
	_attack_buffered = false
	_slam_t = 0.0
	_slam_done = false
	blocking = false
	play_skill_anim(&"slam")


func _update_slam(delta: float) -> void:
	if _slam_t < 0.0:
		return
	if dead or down_t > 0.0:
		_slam_t = -1.0            # 倒地、陣亡：這一招取消（冷卻照算）
		return
	_slam_t += delta
	if not _slam_done and _slam_t >= SLAM_IMPACT:
		_slam_done = true
		var sk = battle.get("skills") if battle != null else null
		if sk != null:
			var msg: String = sk.player_strike_impact(self)
			if msg != "":
				slam_result.emit(msg)
	if _slam_t >= SLAM_RAISE + SLAM_ANIM:
		_slam_t = -1.0


func rider_anim_row() -> int:
	if _baked:
		if is_bow() and (draw_t >= 0.0 or _release_t >= 0.0):
			return _row_or("ride_bow", "ride_idle", 0.0)
		if couched and _baked.has_action("ride_couch"):
			return _baked.row_at_time("ride_couch", Time.get_ticks_msec() / 1000.0)    # 平舉：槍夾在腋下放平
		if attack_phase != AttackPhase.NONE:
			return _row_or(_attack_action(true), "ride_attack_a", attack_anim_progress())
		if _skill_anim != &"" and not blocking:
			return _row_or("ride_" + _skill_anim, "ride_idle", _skill_anim_progress())
		if blocking:
			return _row_or(_guard_action("ride_"), "ride_idle", fmod(Time.get_ticks_msec() / 1000.0, 1.0))
		return _baked.row_at_time("ride_idle", Time.get_ticks_msec() / 1000.0)
	match attack_phase:
		AttackPhase.WINDUP:
			return PlaceholderArt.RIDER_WINDUP
		AttackPhase.SWING:
			return PlaceholderArt.RIDER_SWING
		_:
			return PlaceholderArt.RIDER_IDLE


# ---------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	_update_debug_sweeps(delta)
	hurt_t = maxf(hurt_t - delta, 0.0)
	if _skill_anim != &"":
		_skill_anim_left -= delta
		if _skill_anim_left <= 0.0 or dead or down_t > 0.0:
			_skill_anim = &""
	if dead:
		if respawn_enabled:
			_respawn_timer -= delta
			if _respawn_timer <= 0.0:
				_respawn()
		_store_pos()
		return

	var input := Input.get_vector("move_left", "move_right", "move_back", "move_forward")
	var dir := Vector3.ZERO
	if cam_rig:
		dir = cam_rig.flat_right() * input.x + cam_rig.flat_forward() * input.y
	if dir.length() > 1.0:
		dir = dir.normalized()
	var jump := Input.is_action_just_pressed("jump")

	if down_t > 0.0:
		# 落馬倒地：不能動、不能出手，只有擊退的速度慢慢停下
		down_t -= delta
		blocking = false
		_move_on_foot(Vector3.ZERO, Vector2.ZERO, false, delta)
		_store_pos()
		return

	_update_slam(delta)
	if Input.is_action_just_pressed("interact"):
		# 互動鍵：上馬／下馬／之後的 NPC 對話，選項和畫面提示同一份（Interaction.best）
		var it := Interaction.best(self)
		if not it.is_empty():
			(it["act"] as Callable).call()

	if attack_phase == AttackPhase.NONE and draw_t < 0.0 and not peaceful:
		if Input.is_action_just_pressed("switch_weapon"):
			_switch_weapon(1)
	if Input.is_action_just_pressed("aim_view"):
		aim_view = 2 if aim_view == 1 else 1
	if hero and attack_phase == AttackPhase.NONE:
		wdef = _hero_weapon()          # 沒在出手時回到橫掃招式（格擋、提示都看它）
		_combo_idle += delta

	if peaceful:
		blocking = false
	elif is_bow():
		blocking = false
		_update_bow(delta)
	else:
		# 右鍵舉盾（或用雙手武器格擋）：硬直中舉不起來；蓄力中舉起會取消這一刀，揮出後要等收招完
		var want_block: bool = Input.is_action_pressed("block") and _mount_t < 0.0 and hurt_t <= 0.0 and guard_kind() != "none" and _slam_t < 0.0
		if want_block and attack_phase == AttackPhase.WINDUP:
			attack_phase = AttackPhase.NONE
			_attack_buffered = false
		blocking = want_block and attack_phase == AttackPhase.NONE

		if Input.is_action_just_pressed("attack") and _mount_t < 0.0 and not blocking and _slam_t < 0.0:
			if attack_phase == AttackPhase.NONE:
				_begin_attack()
			elif attack_phase == AttackPhase.RECOVER or attack_phase == AttackPhase.SWING:
				_attack_buffered = true

	if _mount_t >= 0.0:
		_update_mount_transition(delta)
	elif mounted:
		# 騎馬：跟步行一樣由滑鼠決定方向、按住 W 逐漸加速（慢走→小跑→奔馳）、S 勒馬急停（細節見 Horse.set_drive_look）
		if cam_rig:
			horse.set_drive_look(cam_rig.flat_forward(), input)
		else:
			horse.set_drive(dir, true)
		global_position = horse.global_position
		facing = horse.forward()
	else:
		_move_on_foot(dir, input, jump, delta)

	_update_attack(delta)
	_try_queued_slam()
	_update_couch(delta)
	_store_pos()


## 步行：朝向由滑鼠（相機）決定，WASD 只決定相對相機的前後左右，不改朝向 → 可以邊打邊後退。
## 往後退與平移比較慢；只有往前時才會加速成奔跑（按住 W 越跑越快，沒有衝刺鍵）。
func _move_on_foot(dir: Vector3, input: Vector2, jump: bool, delta: float) -> void:
	if cam_rig and attack_phase != AttackPhase.SWING and attack_phase != AttackPhase.RECOVER:
		facing = cam_rig.flat_forward()      # 揮出後到收招前鎖定，掃掠弧線才不會被滑鼠甩歪
	var can_run := input.y > 0.3 and not blocking and draw_t < 0.0 and _slam_t < 0.0
	if can_run:
		_run_ramp = minf(_run_ramp + delta / run_ramp_time, 1.0)
	else:
		_run_ramp = maxf(_run_ramp - delta / run_ramp_down_time, 0.0)
	var spd := lerpf(walk_spd(), run_spd(), _run_ramp) if can_run else walk_spd()
	if input.length() > 0.01:
		var n := input.normalized()
		spd *= lerpf(1.0, back_speed_scale if n.y < 0.0 else strafe_speed_scale, minf(absf(n.y) if n.y < 0.0 else absf(n.x), 1.0))
	if attack_phase != AttackPhase.NONE or draw_t >= 0.0:
		spd *= float(wdef["attack_move"])
	if blocking:
		spd *= block_speed_scale
	if _slam_t >= 0.0:
		spd *= SLAM_MOVE
	if hurt_t > 0.0:
		spd *= 0.3
	var dl := Vector2(dir.x, dir.z).length()
	if terrain and dl > 0.1:
		spd *= terrain.move_factor(global_position.x, global_position.z, dir.x / dl, dir.z / dl) * ground_speed_mult(false)
	velocity.x = dir.x * spd + _knock.x
	velocity.z = dir.z * spd + _knock.z
	_knock = _knock.move_toward(Vector3.ZERO, 18.0 * delta)
	if is_on_floor():
		velocity.y = -1.0
		if jump and hurt_t <= 0.0 and not blocking:
			velocity.y = jump_speed
	else:
		velocity.y -= gravity * delta
	move_and_slide()
	if terrain:
		global_position = terrain.clamp_to_map(global_position, 3.0)
	_track_fall()
	_walk_phase += Vector2(velocity.x, velocity.z).length() * delta


## 摔落：離地時記下最高點，落地時依落差扣血
func _track_fall() -> void:
	if is_on_floor():
		if _fall_top != INF:
			var drop := _fall_top - global_position.y
			_fall_top = INF
			if drop > FALL_SAFE:
				take_damage((drop - FALL_SAFE) * FALL_DMG_PER_M)
	elif _fall_top == INF:
		_fall_top = global_position.y
	else:
		_fall_top = maxf(_fall_top, global_position.y)


func _store_pos() -> void:
	_prev_pos = _cur_pos
	_cur_pos = global_position


func visual_position() -> Vector3:
	return _prev_pos.lerp(_cur_pos, Engine.get_physics_interpolation_fraction())


# ---------------------------------------------------------------------------
# 上馬 / 下馬
# ---------------------------------------------------------------------------
func _start_mount() -> void:
	_mount_t = 0.0
	_mount_from = global_position
	mounted = true
	horse.rider = self
	_shape.disabled = true
	velocity = Vector3.ZERO


## 騎走附近的空馬（騎士陣亡留下的馬，見 LooseHorses），不分陣營，敵方的馬也可以。k = 空馬編號（-1 = 找 mount_range 內最近的一匹）。
## 做法是讓玩家的馬移到空馬的位置（馬血用空馬剩下的）：原本的馬死了就在原地留一具馬屍（只有畫面），
## 還活著（例如落馬後馬跑遠了）就把它留在原地變成一匹己方空馬
func _take_loose_horse(k := -1) -> bool:
	if battle == null or horse == null:
		return false
	var lh = battle.get("loose")
	if lh == null:
		return false
	if k < 0:
		k = lh.nearest(global_position, -1, mount_range)
	if k < 0 or k >= lh.MAX or lh.mode[k] == LooseHorses.Mode.NONE:
		return false
	var f: Vector3 = lh.face[k]
	var to: Vector3 = lh.pos[k]
	var new_hp: float = lh.hp[k]
	var new_kind: String = lh.kind[k]
	var foe: bool = int(lh.team[k]) != team
	lh.remove(k)
	if horse.dead:
		var r = battle.get("renderer")
		if r != null:
			r.add_horse_corpse(horse.global_position, horse.forward(), team, float(battle.get("battle_time")) - SoldierRenderer.HORSE_FALL_TIME, horse.kind)
	else:
		lh.spawn(horse.global_position, Vector3.ZERO, horse.forward(), team, horse.hp, true, horse.kind)
	horse.revive()
	horse.ride_as(new_kind)
	horse.hp = minf(new_hp, horse.max_hp)
	horse.teleport(to, atan2(f.x, f.z))
	lh.n_player_take += 1
	if foe:
		lh.n_player_take_foe += 1
	_start_mount()
	return true


func _update_mount_transition(delta: float) -> void:
	_mount_t += delta / mount_duration
	var t := minf(_mount_t, 1.0)
	var to := horse.global_position
	var p := _mount_from.lerp(to, t)
	p.y += sin(t * PI) * 1.2          # 一個跳上去的弧線
	global_position = p
	facing = horse.forward()
	if _mount_t >= 1.0:
		_mount_t = -1.0
		global_position = to


func _dismount() -> void:
	# 依序嘗試：馬的左側、右側、後方、前方。在馬腳下的高度找位置（城牆、坡道上下馬不會瞬間跑到牆下）：
	# 先找不會卡進牆、腳下有地面的位置；都沒有（例如坡道兩側是懸空）就選第一個不卡牆的位置，人會掉下去並受摔傷
	var f := horse.forward()
	var right := Vector3(-f.z, 0, f.x)
	var candidates := [-right * 1.5, right * 1.5, -f * 2.2, f * 2.2]
	var base := horse.global_position
	var chosen := base + Vector3(0, 0.3, 0)
	var fallback := Vector3.INF
	for off in candidates:
		var p: Vector3 = base + off
		p.y = base.y + 0.05
		if terrain and battle != null and battle.get("siege") == null:
			p.y = terrain.get_height(p.x, p.z) + 0.05
		if not _is_free(p):
			continue
		if _has_floor_below(p, 1.2):
			chosen = p
			fallback = Vector3.INF
			break
		if fallback == Vector3.INF:
			fallback = p
	if fallback != Vector3.INF:
		chosen = fallback
	mounted = false
	horse.rider = null
	horse.set_drive(Vector3.ZERO, false)
	global_position = chosen
	_shape.disabled = false
	velocity = Vector3.ZERO
	_fall_top = INF


func _has_floor_below(p: Vector3, depth: float) -> bool:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.5, 0), p - Vector3(0, depth, 0))
	q.exclude = [get_rid(), horse.get_rid()]
	return not get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _is_free(p: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _shape.shape
	q.transform = Transform3D(Basis(), p + Vector3(0, 0.95, 0))
	q.exclude = [get_rid(), horse.get_rid()]
	var hits := get_world_3d().direct_space_state.intersect_shape(q, 1)
	return hits.is_empty()


func _respawn() -> void:
	dead = false
	hp = max_hp
	if shield_hp < shield_max:
		shield_hp = shield_max     # 重生換一面新盾
		_build_visual()
	down_t = 0.0
	if horse and horse.dead:
		horse.revive()
	if mounted:
		mounted = false
		horse.rider = null
	_mount_t = -1.0
	_shape.disabled = false
	global_position = spawn_point
	velocity = Vector3.ZERO
	_fall_top = INF
	_prev_pos = spawn_point
	_cur_pos = spawn_point
	if horse:
		horse.teleport(spawn_point + Vector3(2.5, 0, 0), horse.heading)


# ---------------------------------------------------------------------------
# 揮擊與掃掠命中
# ---------------------------------------------------------------------------
func _begin_attack() -> void:
	_skill_anim = &""             # 出手就不再播技能動作
	if hero:
		_pick_hero_move()
		_combo_idle = 0.0
	attack_phase = AttackPhase.WINDUP
	_hold_t = 0.0
	_release_wait = 0.0
	_st_scale = 1.0
	attack_timer = _wt()
	_attack_buffered = false


## 平舉騎槍（見 couched）：奔馳夠久就自動平舉（不用按鍵），槍尖碰到敵人自動刺中，刺完直接收招
func _update_couch(delta: float) -> void:
	couched = false
	_couch_cd = maxf(_couch_cd - delta, 0.0)
	if battle == null or not is_seated() or horse == null or float(wdef.get("couch_dmg", 0.0)) <= 0.0 or not battle.get("_couch_on"):
		_couch_t = 0.0
		return
	var fwd := horse.forward()
	var spd := horse.speed
	if spd < BattleManager.COUCH_SPEED or hurt_t > 0.0:
		_couch_t = 0.0
		return
	_couch_t += delta
	if _couch_cd > 0.0 or blocking or _slam_t >= 0.0 or _skill_anim != &"":
		return
	# 自己出手中（蓄力、揮出、收招）不平舉；按住左鍵停在預備姿勢（蓄力已滿）照舊算平舉
	var ready_hold := attack_phase == AttackPhase.WINDUP and attack_timer <= 0.0 and Input.is_action_pressed("attack")
	if attack_phase != AttackPhase.NONE and not ready_hold:
		return
	if _couch_t < BattleManager.COUCH_LOWER:
		return
	if battle.get("siege") == null and horse.mom < BattleManager.MOM_COUCH:
		return              # 衝鋒動能不夠（剛撞過人、剛爬上坡、一直在繞）
	couched = true
	fwd.y = 0.0
	fwd = fwd.normalized()
	var raw := (float(wdef["couch_dmg"]) + spd * float(wdef["couch_per_speed"])) * melee_dmg_mult()       # 近戰技能也加（近戰）
	var r: Array = battle.call("player_couch", global_position, fwd, spd, BattleManager.COUCH_REACH, raw,
		float(wdef["couch_shield"]), float(wdef["couch_break"]), team)
	if int(r[0]) < 0:
		return
	var spos: Vector3 = battle.call("soldier_position", int(r[0]))
	var point := spos + Vector3(0, 1.3, 0) - fwd * 0.3
	var dmg: float = r[3]
	_grow_swing(CharacterStats.weapon_class(wdef))     # 平舉刺一下也算出手
	credit(dmg, r[1], CharacterStats.weapon_class(wdef))
	if r[4]:
		shield_break_dealt.emit(point)
	hit_detail.emit(point, dmg, r[1], spd)
	hit_landed.emit(1, dmg)
	horse.speed *= BattleManager.COUCH_HELD_SLOW if r[2] else BattleManager.COUCH_PASS_SLOW
	# 刺完收槍：直接進收招（這一下不會再揮出去），COUCH_RECOVER 秒內不能再平舉（一般刺擊照樣可以）
	couched = false
	_couch_cd = BattleManager.COUCH_RECOVER
	_thrust_dir = fwd
	attack_phase = AttackPhase.RECOVER
	attack_timer = _rt() + 0.3
	_swing_t = -1.0


## 給畫面回饋用：目前揮擊進度（0..1），收招中仍回傳 1 讓刀光淡出；沒有揮擊時回傳 -1。
func swing_progress() -> float:
	return _swing_t


## 給畫面回饋用：以「畫面內插位置」計算刀柄與刀尖，讓刀光跟著角色畫面而不是物理步。
func blade_at(t: float) -> Array:
	return _swing_geometry(t, visual_position())


func _update_attack(delta: float) -> void:
	if attack_phase == AttackPhase.NONE:
		return
	attack_timer -= delta
	match attack_phase:
		AttackPhase.WINDUP:
			# 按住攻擊鍵：蓄力做完後停在預備姿勢，放開才揮出（傷害不會因為按得久而變高）
			if attack_timer <= 0.0 and hold_to_swing and Input.is_action_pressed("attack") and not _force_swing:
				attack_timer = 0.0
				_hold_t += delta               # 蓄力停在預備姿勢：破盾越多（傷害不變）
			elif attack_timer <= 0.0 and mounted and _mounted_should_wait(delta):
				attack_timer = 0.0             # 馬上放開得太早：等敵人進到好砍的距離再揮（最多 MOUNTED_RELEASE_WAIT 秒）
			elif attack_timer <= 0.0:
				_force_swing = false
				attack_phase = AttackPhase.SWING
				_swing_t = 0.0
				_swing_hit.clear()
				if mounted:
					_mounted_assist()
				else:
					_thrust_dir = Vector3.ZERO
				attack_timer = _st()
				swing_started.emit(mounted)
				_grow_swing(CharacterStats.weapon_class(wdef))
				var g := _swing_geometry(0.0)
				_swing_prev_base = g[0]
				_swing_prev_tip = g[1]
		AttackPhase.SWING:
			var t := clampf(1.0 - attack_timer / _st(), 0.0, 1.0)
			_swing_t = t
			var g := _swing_geometry(t)
			_sweep(_swing_prev_base, _swing_prev_tip, g[0], g[1])
			_swing_prev_base = g[0]
			_swing_prev_tip = g[1]
			if attack_timer <= 0.0:
				attack_phase = AttackPhase.RECOVER
				attack_timer = _rt()
		AttackPhase.RECOVER:
			if attack_timer <= _rt() - 0.12:
				_swing_t = -1.0
			if attack_timer <= 0.0:
				attack_phase = AttackPhase.NONE
				_swing_dir = -_swing_dir
				if _attack_buffered and not _slam_queued:
					_begin_attack()


## 馬上出手那一刻：找正前方最近的敵人。揮砍 → 朝那一側揮（刀最後停在敵人那邊，擦身而過時一路跟著他）；
## 刺擊 → 槍頭水平方向對準他。找不到就照原本的方式（交替方向、正前方）。
## 馬上放開攻擊鍵時，前方的敵人還太遠（再過一下才進入好砍的距離）→ 先等，最多 MOUNTED_RELEASE_WAIT 秒。
## 全速衝鋒時「剛好砍得到」的放開時機只有約 0.2 秒，真人很難抓；這樣早放一點也能砍中。
func _mounted_should_wait(delta: float) -> bool:
	if battle == null or _release_wait >= MOUNTED_RELEASE_WAIT:
		return false
	var spd := move_velocity().length()
	if spd < 3.0:
		return false
	var thrust: bool = wdef["kind"] == "thrust"
	var ideal := reach() + spd * _st() * 0.5          # 刀揮到一半時敵人剛好在攻擊距離內
	var look := ideal + spd * (MOUNTED_RELEASE_WAIT - _release_wait) + 0.5
	var cone := cos(deg_to_rad(MOUNTED_THRUST_ASSIST_DEG if thrust else 60.0))
	var j: int = battle.call("nearest_enemy_in_cone", global_position, facing, look, cone, team)
	if j < 0:
		return false
	var to: Vector3 = battle.call("soldier_position", j) - global_position
	var ahead := to.x * facing.x + to.z * facing.z
	if ahead <= ideal:
		return false
	_release_wait += delta
	return true


func _mounted_assist() -> void:
	_thrust_dir = Vector3.ZERO
	if battle == null:
		return
	var thrust: bool = wdef["kind"] == "thrust"
	var horse_spd := move_velocity().length()
	var r := reach() + horse_spd * _st() + 1.5
	var cone := cos(deg_to_rad(MOUNTED_THRUST_ASSIST_DEG if thrust else MOUNTED_ASSIST_DEG))
	var j: int = battle.call("nearest_enemy_in_cone", global_position, facing, r, cone, team)
	if j < 0:
		return
	var to: Vector3 = battle.call("soldier_position", j) - global_position
	to.y = 0.0
	var vel := move_velocity()
	vel.y = 0.0
	if thrust:
		# 槍頭對準「刺到底時」敵人相對於自己的位置（馬一直往前跑，敵人會往後滑）
		var lead := to - vel * _st() * 0.6
		if lead.dot(facing) < 0.3:
			lead = to
		_thrust_dir = lead.normalized()
	else:
		var ahead := to.dot(facing)
		var ideal := reach() + horse_spd * _st() * 0.5
		if horse_spd > 3.0 and ahead < ideal:
			var st_new := clampf(2.0 * maxf(ahead - reach() * 0.3, 0.0) / horse_spd, MOUNTED_MIN_SWING, _st())
			_st_scale = st_new / _st()
		var right := Vector3(-facing.z, 0, facing.x)
		_swing_dir = -1.0 if to.dot(right) > 0.0 else 1.0      # 敵人在右邊 → 由左往右揮


## 刀尖跟著地形起伏：刀尖下方的地面比自己腳下高（低）多少，刀尖就跟著抬高（壓低），
## 斜坡上砍高處或低處的敵人才不會從頭上揮空或砍進地裡。攻城戰有城牆層，不調整。
func _ground_comp(at: Vector3, tip: Vector3) -> float:
	if terrain == null or (battle != null and battle.get("siege") != null):
		return 0.0
	return clampf(terrain.get_height(tip.x, tip.z) - terrain.get_height(at.x, at.z), -1.2, 1.2)


## t: 0..1 揮擊進度。回傳 [刀柄位置, 刀尖位置]（世界座標）。
## 由右後上方往左前下方橫掃；騎馬時從較高處往下砍到步兵胸口高度。
func _swing_geometry(t: float, origin = null) -> Array:
	var at: Vector3 = global_position if origin == null else origin
	var f := facing
	var right := Vector3(-f.z, 0, f.x)
	var shoulder_h := 2.3 if mounted else 1.35
	if wdef["kind"] == "thrust":
		# 刺擊：槍從肩膀往正前方（略往下）直直推出去，前段收在身邊、刺到底時達最大距離
		var sb := at + Vector3(0, shoulder_h - 0.1, 0) + right * 0.2
		var hf := f
		if mounted and _thrust_dir != Vector3.ZERO:
			hf = _thrust_dir
		var sdir := (hf + Vector3(0, -0.35 if mounted else -0.12, 0)).normalized()
		var se := t * t * (3.0 - 2.0 * t)
		var stip := sb + sdir * reach() * lerpf(0.35, 1.0, se)
		stip.y += _ground_comp(at, stip)
		return [stip - sdir * 1.0, stip]
	var reach := reach()
	var base := at + Vector3(0, shoulder_h, 0) + right * 0.25 * _swing_dir
	# 前後段慢、中段快（ease），比等速轉動更有「甩出去」的感覺
	var e := t * t * (3.0 - 2.0 * t)
	var half := deg_to_rad(float(wdef["arc_deg"]) * 0.5)     # 掃過的角度由武器決定（單手劍窄、大劍寬）
	var ang := lerpf(half, -half, e) * _swing_dir
	var drop := lerpf(0.2, -0.5, e)
	if mounted:
		# 馬上：從前方偏另一側 25° 掃到敵人那一側（至少 85°），刀尖從步兵頭部高度往下砍到腰部
		ang = lerpf(deg_to_rad(25.0), -maxf(half, deg_to_rad(105.0)), e) * _swing_dir
		drop = lerpf(-0.4, -1.4, e)
	var tip := base + (f * cos(ang) + right * sin(ang)) * reach + Vector3(0, drop, 0)
	tip.y += _ground_comp(at, tip)
	var hilt := base + (tip - base) * 0.25
	return [hilt, tip]


func _sweep(prev_base: Vector3, prev_tip: Vector3, base: Vector3, tip: Vector3) -> void:
	debug_sweeps.append([prev_tip, tip, base, 0.6])
	if battle == null:
		return
	var max_t: int = wdef["max_targets"]
	if _swing_hit.size() >= max_t:
		return                         # 這一刀已經砍滿人數，後面掃到的都不算
	var ride := RIDE_EXTRA if mounted else 0.0
	var flat := Vector3(tip.x - base.x, 0, tip.z - base.z).normalized() * (SWEEP_EXTRA + ride)
	var prev_flat := Vector3(prev_tip.x - prev_base.x, 0, prev_tip.z - prev_base.z).normalized() * (SWEEP_EXTRA + ride)
	var hits: PackedInt32Array = battle.call("sweep_query", prev_base, prev_tip + prev_flat, base, tip + flat, blade_radius_mounted if mounted else blade_radius, team, _swing_hit)
	if hits.is_empty():
		return
	# 同一步掃到多人時，近的先算
	var order: Array = []
	# 攻擊距離跟士兵同一個算法（2027-01-01 Leo）：兩人中心的水平距離 ≤ 武器距離 + STRIKE_SLACK（BattleManager._resolve_strike）
	var far := reach() + BattleManager.STRIKE_SLACK + ride
	for idx in hits:
		var sp: Vector3 = battle.call("soldier_position", idx)
		var gap := Vector2(sp.x - global_position.x, sp.z - global_position.z).length()
		if gap <= far:
			order.append([gap, idx])
	order.sort_custom(func(x, y): return x[0] < y[0])
	var my_vel := move_velocity()
	var total := 0.0
	var landed := 0
	var stuck := false
	var bounced := false
	var long_bonus := 1.4 if mounted and (wdef["kind"] == "thrust" or float(wdef["reach"]) >= LONG_REACH) else 1.0
	for e in order:
		if _swing_hit.size() >= max_t:
			break
		var idx: int = e[1]
		var flat_d: float = e[0]
		_swing_hit[idx] = true
		var spos: Vector3 = battle.call("soldier_position", idx)
		var svel: Vector3 = battle.call("soldier_velocity", idx)
		var to_target := spos - global_position
		to_target.y = 0
		to_target = to_target.normalized()
		# 相對速度在「朝向目標」方向的分量：迎面衝鋒 > 靜止 > 同向追擊
		var closing := maxf(0.0, (my_vel - svel).dot(to_target))
		var dmg: float = float(wdef["damage"]) + closing * float(wdef["speed_damage"]) * long_bonus
		dmg *= melee_dmg_mult()
		if not mounted and flat_d < float(wdef["min_dist"]):
			# 貼太近：長武器用柄打到（傷害打折）；長槍則是頂住刺不出去，這一刀直接結束
			dmg *= float(wdef["close_mult"])
			stuck = wdef["stuck"]
		var knock := to_target * (0.6 + closing * 0.12) * float(wdef["knockback"])
		# 跟士兵之間同一套擋法：被盾擋下 → 沒有傷害，這一刀被彈開、直接收招
		var res: int = battle.call("player_strike", idx, dmg, knock, global_position, 0.0 if mounted else float(wdef.get("intercept_slow", 0.0)), strike_shield_info(),
			1.0 if mounted else float(wdef.get("player_vs_charge", 1.0)))
		if res == -2:
			# 盾被這一刀打破：這一下的傷害被盾擋掉了，但刀沒有被彈開（繼續掃後面的人）
			shield_break_dealt.emit(spos + Vector3(0, 1.2, 0) - to_target * 0.3)
			continue
		if res < 0:
			bounced = true
			break
		var killed := res > 0
		credit(dmg, killed, CharacterStats.weapon_class(wdef))
		total += dmg
		landed += 1
		var point := spos + Vector3(0, 1.2, 0) - to_target * 0.3
		hit_detail.emit(point, dmg, killed, closing)
		if stuck:
			weapon_stuck.emit(point)
			break
	hit_landed.emit(landed, total)
	if stuck or bounced:
		attack_phase = AttackPhase.RECOVER
		attack_timer = _rt() + 0.3
		_swing_t = -1.0


## 這一刀的破盾能力 [破盾係數 × 蓄力加成, 破盾額外傷害係數, BreakReact]
func strike_shield_info() -> Array:
	var hold := 1.0 + HOLD_SHIELD_BONUS * clampf(_hold_t / HOLD_SHIELD_FULL, 0.0, 1.0)
	return [float(wdef["shield_dmg"]) * hold, float(wdef["break_dmg"]), BattleManager.break_react_id(wdef["break_react"]), float(wdef["armor_pierce"]), float(wdef["crit"])]


# ---------------------------------------------------------------------------
# 弓：按住攻擊鍵拉弓、放開射出；拉弓中鏡頭進入瞄準視角（F 切換肩後／第一人稱）
# ---------------------------------------------------------------------------
func _update_bow(delta: float) -> void:
	if _release_t >= 0.0:
		if Input.is_action_just_pressed("attack"):
			_attack_buffered = true
		_release_t -= delta
		if _release_t < 0.0:
			_release_t = -1.0
		return
	if _mount_t >= 0.0 or hurt_t > 0.0:
		draw_t = -1.0
		return
	if draw_t < 0.0:
		if Input.is_action_just_pressed("attack") or (Input.is_action_pressed("attack") and _attack_buffered):
			draw_t = 0.0
			_attack_buffered = false
		return
	if Input.is_action_pressed("attack"):
		draw_t += delta
		return
	# 放開：拉得夠才射，太早放開等於取消
	if draw_t >= float(wdef["min_draw"]) * _prof_t():
		_aim_spread = aim_spread()
		_fire_arrow(draw_power())
		_release_t = _rt()
		_aim_linger = aim_linger_time
	draw_t = -1.0


## 箭的出發點與方向：從胸口射向「相機準心」對到的地面點（沒有碰到地面就取遠處）
func _fire_arrow(power: float) -> void:
	var origin := body_center() + Vector3(0, 0.45, 0)
	var dir := Vector3(facing.x, 0.0, facing.z).normalized()
	var cam := get_viewport().get_camera_3d()
	if cam:
		var cf := -cam.global_basis.z
		var target := cam.global_position + cf * 90.0
		if terrain:
			var p := cam.global_position
			for i in 90:
				p += cf
				if p.y <= terrain.get_height(p.x, p.z):
					target = p
					break
		dir = (target - origin).normalized()
	dir = _spread_dir(dir, _aim_spread)
	# 弓術（騎馬時改吃騎射）：傷害、箭的飛行速度（可關）；準心的收縮與維持在 aim_spread()；弩不吃弓術（之後加弩時看 wdef["prof"]）
	var arch: bool = wdef.get("prof", "") == "bow"
	var spd := lerpf(float(wdef["arrow_speed_min"]), float(wdef["arrow_speed_max"]), power) * (stats().arrow_speed_mult(mounted) if arch else 1.0)
	var dmg := lerpf(float(wdef["arrow_dmg_min"]), float(wdef["arrow_dmg_max"]), power) * skill_dmg_mult * (stats().bow_dmg_mult(mounted) if arch else 1.0)
	swing_started.emit(mounted)
	arrows_fired += 1
	_shot_class = CharacterStats.weapon_class(wdef)
	_grow_swing(_shot_class)
	if battle != null:
		battle.call("fire_player_arrow", origin, dir * spd, dmg, team, float(wdef["troop"].get("pcrit", 0.0)))


## 在 max_deg 度的圓錐內隨機偏一點（半徑均勻取 → 比較常落在中央附近，不會超出準心圈）
func _spread_dir(dir: Vector3, max_deg: float) -> Vector3:
	if max_deg <= 0.0:
		return dir
	var side := dir.cross(Vector3.UP)
	if side.length() < 0.001:
		side = Vector3.RIGHT
	return dir.rotated(side.normalized(), deg_to_rad(max_deg) * _aim_rng.randf()).rotated(dir, TAU * _aim_rng.randf()).normalized()


## 第一人稱瞄準中：自己（和馬上的騎士）不畫，免得擋住鏡頭
func first_person() -> bool:
	return aim_view_active() and aim_view == 2


var last_arrow_crit := false      # 剛射中的那支箭是不是穿隙爆擊（準心字樣用）


## BattleManager 回報玩家的箭射中士兵
func on_arrow_hit(point: Vector3, dmg: float, killed: bool, crit := false) -> void:
	last_arrow_crit = crit
	arrows_hit += 1
	credit(dmg, killed, _shot_class)
	hit_detail.emit(point, dmg, killed, 0.0)
	hit_landed.emit(1, dmg)
	arrow_hit_confirmed.emit(point, dmg, killed)


func _update_debug_sweeps(delta: float) -> void:
	for i in range(debug_sweeps.size() - 1, -1, -1):
		debug_sweeps[i][3] -= delta
		if debug_sweeps[i][3] <= 0.0:
			debug_sweeps.remove_at(i)


# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	# 命中停頓的那一幀 time_scale 會突然變小，換算回真實時間要設上限，否則閃紅會一幀就結束
	var real_dt := minf(delta / maxf(Engine.time_scale, 0.001), 0.05)
	_flash_t = maxf(_flash_t - real_dt, 0.0)
	_recoil = _recoil.lerp(Vector3.ZERO, minf(1.0, real_dt * 12.0))
	var tint := Color(1.0, 0.35, 0.3) if _flash_t > 0.0 else Color.WHITE
	var show_foot := not is_seated()
	if cam_rig:
		_aim_linger = maxf(_aim_linger - real_dt, 0.0)
		cam_rig.aim_mode = aim_view if aim_view_active() else 0
	visual.visible = show_foot and not first_person()
	if horse and horse.visual:
		horse.visual.set_attach_tint(tint)
	if not show_foot:
		return
	visual.set_tint(tint)
	var vp := visual_position() + _recoil
	if _baked:
		visual.update_visual(vp, facing, cam, _baked_foot_row())
		return
	var row := PlaceholderArt.ROW_IDLE
	if dead:
		row = PlaceholderArt.ROW_DEAD
	elif attack_phase == AttackPhase.SWING or attack_phase == AttackPhase.RECOVER:
		row = PlaceholderArt.ROW_ATTACK
	elif Vector2(velocity.x, velocity.z).length() > 0.3:
		row = PlaceholderArt.ROW_WALK if int(_walk_phase / 0.6) % 2 == 0 else PlaceholderArt.ROW_IDLE
	visual.update_visual(vp, facing, cam, row)
