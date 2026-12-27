class_name CharacterStats
extends RefCounted
## 人物技能點數與武器熟練度（2026-12-08 第一版，數值等試玩調）。
##
## 適用：玩家（騎士）、英雄、領主 NPC；一般士兵（兵種升級樹）也用同一套公式，點數依階級固定給（TroopTree.TIER_RULES）。
## 全部是 0 時，所有倍率剛好 1.0（＝跟改版前完全一樣）。
##
## 分工（避免加成疊來疊去）：
##   人物技能   管「數值量」：速度、血量、盾耐久、傷害
##   熟練度     只管「時間」：出手（蓄力、揮出、收招）快多少；弓是拉弓與放箭後的收招。不加傷害、不加格擋（Leo 2026-12-08）
##
## 人物技能（每項 0～SKILL_MAX 點）：
##   run      跑速   步行與奔跑速度 +RUN_PER／點
##   riding   騎術   騎馬時馬的速度 +RIDE_PER／點（快步、全速都算；衝撞傷害本來就看速度，所以也會變痛一點）
##   archery  弓術   弓箭傷害 +BOW_DMG_PER／點、準心收到中間的時間 −AIM_TIME_PER／點、收緊後穩住 +AIM_HOLD_PER 秒／點（準心見下面「弓的準心」）。
##                   箭的飛行速度 +BOW_SPEED_PER／點（箭飛得快＝拋物線比較平）：archery_arrow_speed 可以關掉（比較用；Leo 2026-12-22 決定保留）。弩不吃弓術
##   horse_archery 騎射（2026-12-23 Leo）：馬上版的弓術。騎在馬上射弓時，傷害、箭速、準心收緊、準心維持都改吃騎射（每點加得比弓術少），
##                   下馬就吃弓術。另外馬上邊跑邊射散布會變大（越快越散，見 move_spread_mult），騎射每點把多出來的散布減一些。玩家與士兵同一套
##   throwing 投擲   投擲武器（投矛）傷害 +THROW_DMG_PER／點、飛行速度 +THROW_SPEED_PER／點（2026-12-13 Leo 加；投矛不吃弓術）
##   physique 體魄   最大生命 +HP_PER／點
##   shield   盾防   盾牌耐久 +SHIELD_HP_PER／點、舉盾可擋的角度每點 +SHIELD_ANGLE_PER 度（武器格擋不算）
##   power    強擊   所有近戰武器傷害 +POWER_PER／點（猛擊技能不算）。跟指揮官戰士型的傷害倍率共用上限 MELEE_BONUS_CAP
##
## 隊伍技能（PARTY_SKILLS，2026-12-28）：統率（部隊上限每點 +COMMAND_PER 人，Leo 2026-12-27）、行軍、斥侯、醫術、後勤、工程。
##   只管大地圖，戰場上沒有作用；效果與數值在 WorldSkills。點數跟人物技能分開：每升一級另外得 PARTY_PER_LEVEL 點
##
## 武器熟練度（每類 0～PROF_MAX）：動作時間 × (1 − PROF_SPEED_PER × 熟練度)
##   one_hand 單手｜two_hand 雙手｜polearm 長桿｜bow 弓｜crossbow 弩（目前還沒有弩，先留欄位）
##   武器屬於哪一類看 WeaponDefs 的 "prof" 欄位
##
## 成長（2026-12-16 Leo 決定，數值是初始建議、都可以調）：玩家騎士、英雄孤鴻在戰鬥中累積；一般士兵照階級固定（不走這裡）
##   熟練度   依「當下用的那把武器」的類別成長：揮空不給、每有效打中一人 PROF_RAW_HIT、打死再 PROF_RAW_KILL（練習量）
##            每升 1 點熟練度要的練習量 = PROF_COST × (1 + 目前熟練度 / PROF_SOFT)，100 以上再 × PROF_HIGH_MULT：越高漲越慢
##            自然成長上限 PROF_GROW_MAX；測試選單手動加減不受限
##   經驗     每殺一人看對方兵種階級 XP_KILL_TIER（傷害 × XP_PER_DMG，目前 0）；戰鬥結束時有出過手的再加 XP_WIN（勝）／XP_LOSE（敗、平手）
##   等級     從 1 級開始；L 級升到 L+1 級要 XP_BASE × L^XP_EXP 經驗；每升一級得 POINTS_PER_LEVEL 點技能點數
##   技能點數 升級拿到的點數先放在「未分配」，在 Esc → 測試功能 → 配點頁自己加（成長模式）；也可以切成自由加點（測試用）
##   存檔     user://character_progress.json（騎士、英雄各一份），戰後結算時存、開遊戲時讀；headless 批次測試不讀不寫

const SKILL_MAX := 10
const PROF_MAX := 150          # 2026-12-13：100 → 120；2026-12-24 Leo：→ 150
const PROF_STEP := 10

const RUN_PER := 0.015          # 10 點：步行 5.0 → 5.75、奔跑 8.5 → 9.8 m/s
const RIDE_PER := 0.015         # 10 點：全速 16.8 → 19.3 m/s
const BOW_DMG_PER := 0.03       # 10 點：+30%
const BOW_SPEED_PER := 0.025    # 10 點：箭速 +25%
## 弓的準心（2026-12-22，只有玩家的弓；士兵沒有準心，照舊用自己的散布）。角度是箭可能偏離準心中央的最大角度：
##   開始拉弓 AIM_SPREAD_MAX → 花 aim_time() 秒收到 AIM_SPREAD_MIN → 穩住 aim_hold() 秒 → 手痠，花 AIM_TIRE_TIME 秒散到 AIM_SPREAD_TIRED
## 收縮、維持只看弓術；熟練度只管拉弓（力道）與收招的時間，不影響準心
const AIM_SPREAD_MAX := 4.0      # 度：20 m 外最多偏約 1.4 m
const AIM_SPREAD_MIN := 0.3      # 度：20 m 外最多偏約 0.1 m
const AIM_SPREAD_TIRED := 2.0
const AIM_TIME := 1.2            # 秒：弓術 0 時收到最緊的時間（拉滿力道是 0.8 秒）
const AIM_TIME_PER := 0.04       # 10 點：1.2 → 0.72 秒
const AIM_HOLD := 1.5            # 秒：弓術 0 時收緊後穩住多久
const AIM_HOLD_PER := 0.25       # 10 點：1.5 → 4.0 秒
const AIM_TIRE_TIME := 1.5
## 騎射（2026-12-23 Leo；初版數值）：每點加成比弓術少
const HA_DMG_PER := 0.02         # 10 點：+20%（弓術 +30%）
const HA_SPEED_PER := 0.015      # 10 點：箭速 +15%（弓術 +25%）
const HA_AIM_TIME_PER := 0.03    # 10 點：準心收緊 1.2 → 0.84 秒（弓術 0.72）
const HA_AIM_HOLD_PER := 0.15    # 10 點：穩住 1.5 → 3.0 秒（弓術 4.0）
## 馬上邊跑邊射的散布：× (1 + HA_MOVE_SPREAD × (1 − HA_MOVE_CUT × 騎射) × 速度比例)；停著射 = ×1，全速 ×1.8，騎射 10 點全速 ×1.32
const HA_MOVE_SPREAD := 0.8
const HA_MOVE_CUT := 0.06
const HA_MOVE_REF := 9.5         # 士兵的速度比例 = 目前速度 ÷ 這個（騎兵基本跑速）；玩家用馬速 ÷ 全速
const THROW_DMG_PER := 0.03     # 10 點：+30%（比照弓術）
const THROW_SPEED_PER := 0.025  # 10 點：+25%
const COMMAND_PER := 10          # 10 點：部隊上限 +100
const HP_PER := 0.04            # 10 點：騎士 250 → 350、孤鴻 400 → 560
const SHIELD_HP_PER := 0.06     # 10 點：盾 120 → 192
const SHIELD_ANGLE_PER := 1.5   # 10 點：75° → 90°
const POWER_PER := 0.03         # 10 點：近戰 +30%（騎砍式每點 +3%）
## 強擊＋指揮官戰士型（×1.2）合計最多 +40%：滿點強擊再加戰士型是 1.4，不是 1.3 × 1.2 = 1.56
const MELEE_BONUS_CAP := 0.4
const PROF_SPEED_PER := 0.0015  # 一般士兵（兵種階級）：100：動作時間 ×0.85（快 15%）；120：×0.82；150：×0.775
## 玩家、英雄的熟練度每點加速（2026-12-17 Leo 要提高）。士兵不變，平衡不動
const HERO_PROF_SPEED_PER := 0.002     # 第四版建議 0.2%（100 快 20%、120 快 24%、150 快 30%）；第三版 0.25%

# --- 成長（第四版 2026-12-17，照成長模擬報告的方案；都還可以調）---
# 量測（--scenario=growth_bench，100v100 第 1 階）：每場擊殺 一般 7.5／積極 11.5／高手 20.2
const PROF_RAW_SWING := 0.0     # 揮空、單純出手不給（第四版：1 → 0，快武器不會因為出手多而練得快）
const PROF_RAW_HIT := 1.0       # 每有效打中一人（一刀掃到兩人算兩次）
const PROF_RAW_KILL := 10.0     # 每打死一人再加（主要來源）
const PROF_COST := 20.9         # 熟練度 0 時，升 1 點要的練習量
const PROF_SOFT := 3.6          # 需求 ≈ 跟熟練度成正比：0→50 共 8160、0→100 共 30840
const PROF_HIGH_FROM := 100     # 100 以上（大師段）每點需求再 × PROF_HIGH_MULT：0→120 共 57110、0→150 約 105000
const PROF_HIGH_MULT := 2.0
const PROF_GROW_MAX := PROF_MAX # 戰鬥中自然成長的上限
const XP_PER_DMG := 0.0         # 第四版：傷害不給經驗（舊 0.2）
const XP_KILL := 10.0           # 舊版（擊殺不分兵種）；現在看 XP_KILL_TIER
## 擊殺經驗依被殺士兵的兵種階級：沒有階級的手寫配置算第 1 階
const XP_KILL_TIER := [0.0, 10.0, 15.0, 22.0, 32.0, 45.0]
const XP_WIN := 20.0            # 第四版：勝利、參戰只給少量（舊 100／40）
const XP_LOSE := 10.0
## 戰後全軍經驗池：一方全軍（含玩家、主將、一般士兵）這一場的擊殺經驗 × 這個比例，戰後由那一方參戰的玩家、英雄、主將平分（殺敵的人照拿全部，池子是另外加的）
const XP_POOL_SHARE := 0.1
const XP_BASE := 60.0           # L 級升 L+1 要 XP_BASE × L^XP_EXP：1→2 要 60、4→5 要 480、9→10 要 1620
const XP_EXP := 1.5             # 累積：5 級 1021、10 級 6663、20 級 40281
const XP_STEP := 0.0            # 舊版線性用，第四版不用
const POINTS_PER_LEVEL := 1
const PARTY_PER_LEVEL := 1      # 隊伍技能點

const SKILLS := [
	{"id": "run", "name": "跑速"},
	{"id": "riding", "name": "騎術"},
	{"id": "archery", "name": "弓術"},
	{"id": "horse_archery", "name": "騎射"},
	{"id": "throwing", "name": "投擲"},
	{"id": "physique", "name": "體魄"},
	{"id": "shield", "name": "盾防"},
	{"id": "power", "name": "強擊"},
]
const PARTY_SKILLS := [
	{"id": "command", "name": "統率"},
	{"id": "march", "name": "行軍"},
	{"id": "scouting", "name": "斥侯"},
	{"id": "medicine", "name": "醫術"},
	{"id": "supply", "name": "後勤"},
	{"id": "engineering", "name": "工程"},
]
const PROFS := [
	{"id": "one_hand", "name": "單手"},
	{"id": "two_hand", "name": "雙手"},
	{"id": "polearm", "name": "長桿"},
	{"id": "bow", "name": "弓"},
	{"id": "crossbow", "name": "弩"},
]

## 角色配置（之後各英雄、領主各一筆）。目前全部 0 ＝ 跟改版前一樣
const PROFILES := {
	"knight": {"skills": {}, "prof": {}},     # 玩家
	"guhong": {"skills": {}, "prof": {}},     # 英雄孤鴻
	"lord": {"skills": {}, "prof": {}},       # 電腦主將（目前只吃體魄）
}

## 弓術要不要也加箭的飛行速度（Leo 2026-12-22 決定保留）：測試功能選單或 --no-archery-speed 關掉。只有玩家用到
static var archery_arrow_speed := true

var skills := {}
var prof := {}
## 成長：等級、目前等級內的經驗、未分配技能點數、各熟練度累積到一半的練習量（0～1 點之間的進度）
var level := 1
var xp := 0.0
var points := 0
var prof_prog := {}
## 這一場戰鬥的紀錄（不存檔）：begin_battle() 清空，結算畫面用
var battle := {}


static func from_profile(id: String) -> CharacterStats:
	var s := CharacterStats.new()
	var p: Dictionary = PROFILES.get(id, {})
	for d in SKILLS:
		s.skills[d["id"]] = int(p.get("skills", {}).get(d["id"], 0))
	for d in PROFS:
		s.prof[d["id"]] = int(p.get("prof", {}).get(d["id"], 0))
	return s


func skill(id: String) -> int:
	return int(skills.get(id, 0))


func set_skill(id: String, v: int) -> void:
	skills[id] = clampi(v, 0, SKILL_MAX)


func set_prof(id: String, v: int) -> void:
	prof[id] = clampi(v, 0, PROF_MAX)


func total_points() -> int:
	var n := 0
	for d in SKILLS:
		n += skill(d["id"])
	return n


func run_mult() -> float:
	return 1.0 + RUN_PER * skill("run")


func ride_mult() -> float:
	return 1.0 + RIDE_PER * skill("riding")


## mounted = 騎在馬上射（吃騎射，不吃弓術）
func bow_dmg_mult(mounted := false) -> float:
	if mounted:
		return 1.0 + HA_DMG_PER * skill("horse_archery")
	return 1.0 + BOW_DMG_PER * skill("archery")


func arrow_speed_mult(mounted := false) -> float:
	if not archery_arrow_speed:
		return 1.0
	if mounted:
		return 1.0 + HA_SPEED_PER * skill("horse_archery")
	return 1.0 + BOW_SPEED_PER * skill("archery")


## 準心收到最緊要幾秒
func aim_time(mounted := false) -> float:
	if mounted:
		return AIM_TIME * (1.0 - HA_AIM_TIME_PER * skill("horse_archery"))
	return AIM_TIME * (1.0 - AIM_TIME_PER * skill("archery"))


## 準心收緊後能穩住幾秒
func aim_hold(mounted := false) -> float:
	if mounted:
		return AIM_HOLD + HA_AIM_HOLD_PER * skill("horse_archery")
	return AIM_HOLD + AIM_HOLD_PER * skill("archery")


## 馬上邊跑邊射的散布倍率（speed_frac = 0 停著 ～ 1 全速）
func move_spread_mult(speed_frac: float) -> float:
	return 1.0 + move_spread_extra() * clampf(speed_frac, 0.0, 1.0)


## 全速時多出來的散布比例（騎射減少）
func move_spread_extra() -> float:
	return HA_MOVE_SPREAD * maxf(1.0 - HA_MOVE_CUT * skill("horse_archery"), 0.0)


## 拉弓 t 秒時箭可能偏離準心中央的最大角度（度）。mounted：吃騎射；speed_frac：馬速比例（越快越散）
func aim_spread_deg(t: float, mounted := false, speed_frac := 0.0) -> float:
	var shrink := aim_time(mounted)
	var a: float
	if t < shrink:
		a = lerpf(AIM_SPREAD_MAX, AIM_SPREAD_MIN, maxf(t, 0.0) / shrink)
	else:
		a = lerpf(AIM_SPREAD_MIN, AIM_SPREAD_TIRED, clampf((t - shrink - aim_hold(mounted)) / AIM_TIRE_TIME, 0.0, 1.0))
	return a * move_spread_mult(speed_frac) if mounted else a


func throw_dmg_mult() -> float:
	return 1.0 + THROW_DMG_PER * skill("throwing")


func throw_speed_mult() -> float:
	return 1.0 + THROW_SPEED_PER * skill("throwing")


func hp_mult() -> float:
	return 1.0 + HP_PER * skill("physique")


func shield_hp_mult() -> float:
	return 1.0 + SHIELD_HP_PER * skill("shield")


func shield_angle_bonus() -> float:
	return SHIELD_ANGLE_PER * skill("shield")


## 強擊的加成（不含倍率的 1）
func power_bonus() -> float:
	return POWER_PER * skill("power")


## 近戰傷害倍率：強擊＋其他加成（other_mult，例如戰士型 1.2）合計不超過 MELEE_BONUS_CAP
func melee_mult(other_mult := 1.0) -> float:
	if power_bonus() <= 0.0:
		return other_mult        # 沒點強擊：跟改版前一樣，只有戰士型自己的倍率（它有自己的上限 CAP_PLAYER_DMG）
	return 1.0 + minf(power_bonus() + (other_mult - 1.0), MELEE_BONUS_CAP)


## 這把武器的動作時間倍率（熟練度 0 = 1.0）：玩家、英雄用 HERO_PROF_SPEED_PER
func time_mult(wdef: Dictionary) -> float:
	return hero_time_mult(float(prof.get(weapon_class(wdef), 0)))


static func hero_time_mult(p: float) -> float:
	return 1.0 - HERO_PROF_SPEED_PER * clampf(p, 0.0, PROF_MAX)


static func prof_time_mult(p: float) -> float:
	return 1.0 - PROF_SPEED_PER * clampf(p, 0.0, PROF_MAX)


static func weapon_class(wdef: Dictionary) -> String:
	return String(wdef.get("prof", "one_hand"))


static func class_name_of(cls: String) -> String:
	for d in PROFS:
		if d["id"] == cls:
			return d["name"]
	return cls


# ---------------------------------------------------------------------------
# 成長
# ---------------------------------------------------------------------------
## 升到下一級要的經驗
static func xp_need(lv: int) -> float:
	return XP_BASE * pow(float(maxi(lv, 1)), XP_EXP)


## 熟練度 p 升 1 點要的練習量
static func prof_cost(p: float) -> float:
	return PROF_COST * (1.0 + p / PROF_SOFT) * (PROF_HIGH_MULT if p >= PROF_HIGH_FROM else 1.0)


## 從 0 練到熟練度 p 總共要的練習量（量測、說明用）
static func prof_total_cost(p: int) -> float:
	var n := 0.0
	for i in p:
		n += prof_cost(float(i))
	return n


## 戰鬥開始：記下起點，這一場的出手／命中／擊殺歸零
func begin_battle() -> void:
	battle = {"level": level, "points": points, "prof": prof.duplicate(), "xp": 0.0, "counts": {}, "ended": false}


func _count(cls: String, k: int, n := 1) -> void:
	if battle.is_empty():
		begin_battle()
	var c: Array = battle["counts"].get(cls, [0, 0, 0])
	c[k] += n
	battle["counts"][cls] = c


## 出手一次（揮、刺、放箭）：cls = 當下那把武器的熟練度類別
func on_swing(cls: String) -> Array:
	_count(cls, 0)
	return train(cls, PROF_RAW_SWING)


## 打中一人（killed：這一下打死）：熟練度練習量＋傷害經驗。回傳 [熟練度升了幾點, 升了幾級]
## 擊殺經驗另外由 on_kill(階級) 給（BattleManager 知道死的是誰）
func on_hit(cls: String, dmg: float, killed: bool) -> Array:
	_count(cls, 1)
	if killed:
		_count(cls, 2)
	var r := train(cls, PROF_RAW_HIT + (PROF_RAW_KILL if killed else 0.0)) if cls != "" else [0]
	var lv := gain_xp(dmg * XP_PER_DMG)
	return [r[0], lv]


static func kill_xp(tier: int) -> float:
	return float(XP_KILL_TIER[clampi(tier, 1, XP_KILL_TIER.size() - 1)])


## 打死一個階級 tier 的士兵：擊殺經驗。回傳升了幾級
func on_kill(tier: int) -> int:
	if not battle.is_empty():
		var kt: Array = battle.get("kill_tiers", [0, 0, 0, 0, 0, 0])
		kt[clampi(tier, 1, 5)] += 1
		battle["kill_tiers"] = kt
	return gain_xp(kill_xp(tier))


## 熟練度練習量（遞減）。回傳 [升了幾點]
func train(cls: String, raw: float) -> Array:
	if cls == "" or not prof.has(cls):
		return [0]
	var up := 0
	var p := int(prof[cls])
	var prog := float(prof_prog.get(cls, 0.0)) + raw / prof_cost(p)
	while prog >= 1.0 - 1e-6 and p < PROF_GROW_MAX:      # 1e-6：6 × (1/6) 的浮點誤差
		prog = maxf(prog - 1.0, 0.0)
		p += 1
		up += 1
		prog *= prof_cost(p - 1) / prof_cost(p)     # 剩下的練習量換算成下一點的進度
	if p >= PROF_GROW_MAX:
		prog = 0.0
	prof[cls] = maxi(p, int(prof[cls]))             # 測試選單手動調到上限以上時不往下拉
	prof_prog[cls] = prog
	return [up]


## 加經驗；回傳升了幾級（每級 POINTS_PER_LEVEL 點）
func gain_xp(v: float) -> int:
	if v <= 0.0:
		return 0
	if not battle.is_empty():
		battle["xp"] = float(battle["xp"]) + v
	xp += v
	var up := 0
	while xp >= xp_need(level):
		xp -= xp_need(level)
		level += 1
		points += POINTS_PER_LEVEL
		up += 1
	return up


## 戰後全軍經驗池分到的經驗（參戰就有，不用出手）。回傳升了幾級
func gain_pool(v: float) -> int:
	if battle.is_empty():
		begin_battle()
	if battle.get("ended", false):      # 結算只算一次
		return 0
	battle["pool"] = float(battle.get("pool", 0.0)) + v
	return gain_xp(v)


## 戰鬥結束：有出過手才算參戰，勝 XP_WIN、其他 XP_LOSE。重複呼叫只算一次。回傳升了幾級
func end_battle(won: bool) -> int:
	if battle.is_empty() or battle.get("ended", false):
		return 0
	battle["ended"] = true
	var acted := false
	for c in battle["counts"].values():
		if int(c[0]) > 0 or int(c[1]) > 0:
			acted = true
	if not acted:
		return 0
	battle["bonus"] = XP_WIN if won else XP_LOSE
	return gain_xp(XP_WIN if won else XP_LOSE)


## 成長模式加點：用掉一點未分配點數
func spend_point(id: String) -> bool:
	if points <= 0 or skill(id) >= SKILL_MAX:
		return false
	set_skill(id, skill(id) + 1)
	points -= 1
	return true


## 還沒用的隊伍技能點：等級給的減掉已經加的
func party_points() -> int:
	var n := (level - 1) * PARTY_PER_LEVEL
	for d in PARTY_SKILLS:
		n -= skill(d["id"])
	return maxi(n, 0)


func spend_party(id: String) -> bool:
	if party_points() <= 0 or skill(id) >= SKILL_MAX:
		return false
	set_skill(id, skill(id) + 1)
	return true


func refund_point(id: String) -> bool:
	if skill(id) <= 0:
		return false
	set_skill(id, skill(id) - 1)
	points += 1
	return true


## 等級帶來的總點數（1 級 = 0）
func earned_points() -> int:
	return (level - 1) * POINTS_PER_LEVEL


## 電腦主將自動配點順序（沒設英雄風格時）：先體魄（主將目前唯一用得到的），再強擊、盾防、騎術、跑速、弓術、投擲
const AUTO_ORDER := ["physique", "power", "shield", "riding", "run", "archery", "throwing"]


## 把未分配的點數用掉：有英雄風格就往風格建議配點的比例補，沒有就照 AUTO_ORDER 輪流（每項最多 SKILL_MAX）
func auto_spend(style := "") -> void:
	var st := self
	var want := {}
	if HeroStyles.has(style):
		var sug := HeroStyles.build_stats(style)
		for d in CharacterStats.SKILLS:
			want[d["id"]] = float(sug.skill(d["id"]))
	var guard := 0
	while st.points > 0 and guard < 200:
		guard += 1
		var pick := ""
		if not want.is_empty():
			var best := -1e9
			for d in CharacterStats.SKILLS:
				var id: String = d["id"]
				if st.skill(id) >= CharacterStats.SKILL_MAX or float(want[id]) <= 0.0:
					continue
				var gap := float(want[id]) - float(st.skill(id))
				if gap > best:
					best = gap
					pick = id
		if pick == "":
			var low := 99
			for id in AUTO_ORDER:
				if st.skill(id) < low:
					low = st.skill(id)
					pick = id
		if pick == "" or not st.spend_point(pick):
			break


## 成長歸零：回到 1 級、0 經驗、熟練度與技能全 0
func reset_growth() -> void:
	level = 1
	xp = 0.0
	points = 0
	prof_prog = {}
	for d in SKILLS + PARTY_SKILLS:
		skills[d["id"]] = 0
	for d in PROFS:
		prof[d["id"]] = 0
	begin_battle()


## 結算畫面的一行：「等級 3（+1 級、技能點 +1，未分配 2）　經驗 +540　單手 12→21（出手 48、命中 31、擊殺 9）」
func battle_summary() -> String:
	if battle.is_empty():
		return ""
	var bits: Array[String] = []
	var dl := level - int(battle["level"])
	var lv := Lang.t("等級 {0}", [level])
	if dl > 0:
		lv += Lang.t("（升 {0} 級，技能點 +{1}）", [dl, dl * POINTS_PER_LEVEL])
	bits.append(lv)
	var pool := roundi(float(battle.get("pool", 0.0)))
	bits.append(Lang.t("經驗 +{0}{1}（離下一級 {2}/{3}）", [roundi(float(battle["xp"])), Lang.t("，含全軍 {0}", [pool]) if pool > 0 else "", floori(xp), roundi(xp_need(level))]))
	if points > 0:
		bits.append(Lang.t("未分配技能點 {0}", [points]))
	for d in PROFS:
		var id: String = d["id"]
		var c: Array = battle["counts"].get(id, [])
		if c.is_empty():
			continue
		var p0 := int(battle["prof"].get(id, 0))
		bits.append(Lang.t("{0}熟練 {1}→{2}（出手 {3}、命中 {4}、擊殺 {5}）", [d["name"], p0, int(prof[id]), c[0], c[1], c[2]]))
	var kt: Array = battle.get("kill_tiers", [])
	if not kt.is_empty():
		var tb: Array[String] = []
		for t in range(1, 6):
			if int(kt[t]) > 0:
				tb.append("T%d×%d" % [t, int(kt[t])])
		bits.append(Lang.t("擊殺階級 {0}", [Lang.list(tb)]))
	return "　".join(bits)


func to_dict() -> Dictionary:
	return {"party": true, "level": level, "xp": xp, "points": points, "skills": skills.duplicate(), "prof": prof.duplicate(), "prof_prog": prof_prog.duplicate()}


func load_dict(d: Dictionary) -> void:
	level = maxi(int(d.get("level", 1)), 1)
	xp = maxf(float(d.get("xp", 0.0)), 0.0)
	points = maxi(int(d.get("points", 0)), 0)
	for k in SKILLS + PARTY_SKILLS:
		set_skill(k["id"], int(d.get("skills", {}).get(k["id"], 0)))
	if not d.has("party"):                    # 隊伍技能分開之前的存檔：統率是用人物技能點加的，還給人物技能
		points += mini(skill("command"), earned_points())
	for k in PROFS:
		set_prof(k["id"], int(d.get("prof", {}).get(k["id"], 0)))
		prof_prog[k["id"]] = clampf(float(d.get("prof_prog", {}).get(k["id"], 0.0)), 0.0, 0.999)


## 一行效果說明（測試選單用）
func skill_effect(id: String) -> String:
	var v := skill(id)
	match id:
		"run":
			return Lang.t("步行／奔跑速度 +{0}%", [roundi(RUN_PER * v * 100)])
		"riding":
			return Lang.t("馬速 +{0}%", [roundi(RIDE_PER * v * 100)])
		"archery":
			return Lang.t("弓箭傷害 +{0}%、準心 {1} 秒收緊、穩住 {2} 秒{3}", [roundi(BOW_DMG_PER * v * 100), "%.2f" % aim_time(), "%.1f" % aim_hold(), Lang.t("、箭飛行 +{0}%", [roundi(BOW_SPEED_PER * v * 100)]) if archery_arrow_speed else ""])
		"horse_archery":
			return Lang.t("騎馬射弓：傷害 +{0}%、準心 {1} 秒收緊、穩住 {2} 秒{3}、全速散布 ×{4}", [roundi(HA_DMG_PER * v * 100), "%.2f" % aim_time(true), "%.1f" % aim_hold(true), Lang.t("、箭飛行 +{0}%", [roundi(HA_SPEED_PER * v * 100)]) if archery_arrow_speed else "", "%.2f" % move_spread_mult(1.0)])
		"physique":
			return Lang.t("最大生命 +{0}%", [roundi(HP_PER * v * 100)])
		"shield":
			return Lang.t("盾耐久 +{0}%、可擋角度 +{1}°", [roundi(SHIELD_HP_PER * v * 100), "%.1f" % (SHIELD_ANGLE_PER * v)])
		"power":
			return Lang.t("近戰傷害 +{0}%（跟戰士型合計最多 +{1}%）", [roundi(POWER_PER * v * 100), roundi(MELEE_BONUS_CAP * 100)])
	return ""


func prof_effect(id: String) -> String:
	var v := float(prof.get(id, 0))
	var pct := roundi((1.0 - hero_time_mult(v)) * 100)
	if id == "crossbow":
		return Lang.t("裝填快 {0}%（還沒有弩）", [pct])
	if id == "bow":
		return Lang.t("拉弓與收招快 {0}%", [pct])
	return Lang.t("出手快 {0}%", [pct])


## 文字格式 "run:5,power:10"（啟動參數 --skills= / --prof= 用）
func apply_text(txt: String, is_prof: bool) -> void:
	for part in txt.split(",", false):
		var kv := part.split(":")
		if kv.size() != 2:
			continue
		if is_prof:
			set_prof(kv[0].strip_edges(), int(kv[1]))
		else:
			set_skill(kv[0].strip_edges(), int(kv[1]))
