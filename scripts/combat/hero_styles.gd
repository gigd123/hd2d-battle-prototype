class_name HeroStyles
extends RefCounted
## 英雄戰鬥風格（2026-12-10 第一版，數值等試玩調）。
##
## 一般士兵照小隊命令簡單自動打；英雄（目前是電腦那一方的主將，之後的英雄 NPC、領主也用這張表）
## 另外用「戰鬥風格」決定自己怎麼打：找誰打、離本隊多遠、被圍幾個人要退、血剩多少要回本隊、要不要打了就跑。
## 實際動作（出手、傷害、格擋、移動推擠）仍走士兵共用的同一套規則（C++ BattleSim），風格只決定「目標」和「往哪走」。
## 執行在 scripts/battle/battle_hero_ai.gd；風格 "" ＝ 不用（跟改版前完全一樣）。
##
## 分工（跟人物技能、熟練度接起來）：
##   風格       管「想做什麼」：目標偏好、行動範圍、退場時機
##   人物技能   管「敢做多少」：體魄越高越不怕被圍、越晚撤；跑速／騎術越高行動範圍越大
##   熟練度     管「節奏多快」：游擊打完跑開的時間 × 該武器類的動作時間倍率（熟練度 100 = 快 15%）
##   build      這個風格的建議配點（測試功能 → 配點頁可以一鍵套用），不會自動套到任何人身上
##
## 欄位：
##   lord_at      主將放哪一隊：front 最前排中間的步兵隊｜rear 最靠近自己弓兵的步兵隊｜cavalry 騎兵隊（沒有就 front）
##   seek_r       多遠內的敵人會主動去找（公尺，從英雄自己算）
##   leash        目標離「守護點」超過這麼遠就不追（守護點：護衛＝自己弓兵隊中心，其他＝自己小隊中心）
##   protect_r    護衛：敵人離守護點越近越優先（0 = 不看）
##   w_inf / w_arc / w_cav   對步兵、弓兵、騎兵的偏好倍率（0 = 不主動找）
##   w_lord       敵方指揮官（玩家或主將）的額外加分
##   w_big        敵隊人數多加分（衝陣：往人多的地方撞）
##   w_lone       敵隊人數少加分（游擊：挑落單、殘兵）
##   w_rear       目標背對英雄加分（游擊：繞側後打）
##   odds_max     目標那裡（ODDS_R 內）敵人比友軍多出超過這麼多人就不去（衝陣敢衝進混戰、游擊只挑落單的；還沒接戰的整條敵陣誰都不會單騎衝）
##   crowd_max    身邊 CROWD_R 內敵人比友軍多出超過這麼多人就先跑開（體魄每 CROWD_PER_PHYS 點 +1）
##   retreat_hp   生命低於這個比例就回守護點、只打身邊的人（體魄每點 −RETREAT_PER_PHYS）
##   hit_run      出手 hits 次後跑開 run_t 秒再回來打（0 = 不會）
##   hits / run_t

const STYLES := {
	"charger": {
		"name": "衝陣", "desc": "衝在最前面、往敵陣人最多的地方撞、專找敵方指揮官，很晚才退",
		"lord_at": "front", "seek_r": 22.0, "leash": 22.0, "protect_r": 0.0,
		"w_inf": 1.0, "w_arc": 1.2, "w_cav": 0.6, "w_lord": 0.8, "w_big": 0.5, "w_lone": 0.0, "w_rear": 0.0,
		"odds_max": 6, "crowd_max": 4, "retreat_hp": 0.2, "hit_run": 0, "hits": 0, "run_t": 0.0,
		"build": {"skills": {"physique": 6, "power": 6, "run": 3}, "prof": {"polearm": 60, "two_hand": 40}},
	},
	"guardian": {
		"name": "護衛", "desc": "守在自己弓兵與後排旁邊，優先攔截衝過來的騎兵和貼近友軍的敵人，不追遠",
		"lord_at": "rear", "seek_r": 18.0, "leash": 14.0, "protect_r": 16.0,
		"w_inf": 0.7, "w_arc": 0.3, "w_cav": 1.5, "w_lord": 0.3, "w_big": 0.0, "w_lone": 0.0, "w_rear": 0.0,
		"odds_max": 4, "crowd_max": 3, "retreat_hp": 0.3, "hit_run": 0, "hits": 0, "run_t": 0.0,
		"build": {"skills": {"physique": 7, "shield": 6, "power": 2}, "prof": {"one_hand": 60}},
	},
	"skirmisher": {
		"name": "游擊", "desc": "騎馬繞側後、挑弓兵和落單的人，砍兩下就跑開再回來，被圍或受傷就撤",
		"lord_at": "cavalry", "seek_r": 35.0, "leash": 50.0, "protect_r": 0.0,
		"w_inf": 0.3, "w_arc": 1.5, "w_cav": 0.4, "w_lord": 0.3, "w_big": 0.0, "w_lone": 0.6, "w_rear": 0.5,
		"odds_max": 1, "crowd_max": 1, "retreat_hp": 0.45, "hit_run": 1, "hits": 2, "run_t": 2.5,
		"build": {"skills": {"riding": 6, "run": 4, "archery": 3, "physique": 2}, "prof": {"one_hand": 50, "bow": 50}},
	},
}
const ORDER := ["", "charger", "guardian", "skirmisher"]
const MENU_NAMES := ["不用（主將照小隊行動，現行）", "衝陣（衝最前、撞人多處、找指揮官）", "護衛（守弓兵與後排、攔騎兵）", "游擊（騎兵、繞側後、打了就跑）"]

const CROWD_R := 4.0
const ODDS_R := 10.0
const CROWD_PER_PHYS := 4          # 體魄每 4 點：被圍上限 +1
const RETREAT_PER_PHYS := 0.015    # 體魄每點：撤退血線 −1.5%（10 點 −15%）
const RETREAT_MIN := 0.1
## 上限：之後加英雄等級、裝備時也不能超過
const CAP_SEEK := 45.0
const CAP_LEASH := 60.0
const CAP_CROWD := 9


static func has(id: String) -> bool:
	return STYLES.has(id)


static func get_style(id: String) -> Dictionary:
	return STYLES.get(id, {})


static func index_of(id: String) -> int:
	return maxi(ORDER.find(id), 0)


static func display_name(id: String) -> String:
	return String(STYLES[id]["name"]) if STYLES.has(id) else "不用"


## 這個風格配上這份人物技能／熟練度之後的實際數值（風格 × 技能，夾在上限內）
## mounted：英雄是不是騎馬（騎術加行動範圍）；wclass：英雄武器的熟練度類別
static func resolve(id: String, st: CharacterStats, mounted := false, wclass := "one_hand") -> Dictionary:
	var d: Dictionary = get_style(id).duplicate()
	if d.is_empty():
		return d
	if st == null:
		st = CharacterStats.new()
	var phys := st.skill("physique")
	var range_mult := st.ride_mult() if mounted else st.run_mult()
	d["seek_r"] = minf(float(d["seek_r"]) * range_mult, CAP_SEEK)
	d["leash"] = minf(float(d["leash"]) * range_mult, CAP_LEASH)
	d["crowd_max"] = mini(int(d["crowd_max"]) + phys / CROWD_PER_PHYS, CAP_CROWD)
	d["retreat_hp"] = maxf(float(d["retreat_hp"]) - RETREAT_PER_PHYS * phys, RETREAT_MIN)
	d["run_t"] = float(d["run_t"]) * CharacterStats.prof_time_mult(float(st.prof.get(wclass, 0)))
	return d


## 建議配點 → CharacterStats（配點頁「套用風格建議」用）
static func build_stats(id: String) -> CharacterStats:
	var s := CharacterStats.from_profile("")
	var b: Dictionary = get_style(id).get("build", {})
	for k in b.get("skills", {}):
		s.set_skill(k, int(b["skills"][k]))
	for k in b.get("prof", {}):
		s.set_prof(k, int(b["prof"][k]))
	return s


static func summary(id: String) -> String:
	if not STYLES.has(id):
		return "不用"
	var d: Dictionary = STYLES[id]
	return Lang.t("{0}：{1}", [d["name"], d["desc"]])
