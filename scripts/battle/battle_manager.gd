class_name BattleManager
extends Node3D
## 集中式戰場管理器：擁有所有士兵資料與 AI（研究報告的核心建議）。
##
## - 士兵「不是」節點、不進物理引擎：所有資料是平行的 Packed 陣列（SoA），
##   位置直接取地形高度圖，彼此用空間網格做分離與找敵。
## - AI 分三層：軍隊（雙方指揮，約每 1.5 秒）、小隊（命令與隊形槽位，每 0.5 秒）、
##   個人（交戰中/靠近玩家每 0.15 秒決策，遠處每 0.6 秒；每幀都移動）。
##   個人決策以各自的倒數計時錯開，避免所有人同一幀思考造成尖峰。
## - 玩家命令只是「寫入命令佇列」，由小隊層下一次決策時取用，不直接改士兵狀態。
## - 戰鬥結算在 _physics_process（固定 60Hz 步長），幀率高低不影響結果。
## - 畫面由 SoldierRenderer 讀取這些陣列繪製；邏輯完全不知道畫面怎麼畫。

signal battle_finished(winner_team: int)
signal wave_arrived(t: int, n: int, left: int)      # 援軍進場（BattleWaves）：哪一方、幾人、場外還有幾人
signal wall_lost(retreated: bool)           # 兩段式的城鎮：城牆失守（或守方自己撤），第一段結束
## 以下訊號只給畫面／音效回饋用
signal soldier_struck(point: Vector3, landed: bool)          # 士兵之間出手（命中或被擋）
signal trampled(point: Vector3, speed: float, killed: bool)   # 玩家騎馬撞上敵兵
signal arrow_fired(point: Vector3)
signal arrow_hit(point: Vector3, on_unit: bool)
signal cavalry_impact(point: Vector3, speed: float)            # 騎兵衝撞敵兵
signal soldier_died(point: Vector3)                            # 士兵陣亡（只給音效）
signal horse_died(point: Vector3)                              # 騎兵的馬被打死（只給音效）
signal gate_struck(point: Vector3, broken: bool)               # 攻城槌撞到城門（broken = 這一下撞破了）
signal shield_broken(point: Vector3, react: int)               # 士兵的盾被打破（react：BreakReact，只給畫面／音效）
signal stone_landed(point: Vector3)                            # 投石機的石頭落地
signal siege_event(text: String)                               # 攻城戰的戰況提示（城門被攻破等）
signal squad_morale_event(kind: StringName, squad: int)          # 某隊潰散（&"rout"）或重新集結（&"rally"）：只給畫面通知用
signal morale_event(text: String)                              # 士氣的戰況提示（潰散、重新集結、指揮官倒下）

enum State { IDLE, MOVE, ENGAGE, DEAD }
enum Order { HOLD, FOLLOW, CHARGE, MOVE, ATTACK, ROUT }   # ROUT：潰散（士氣，BattleMorale 下的，玩家命令不到）
## 小隊陣型：橫隊（預設）、緊密、鬆散（減少箭傷集中）、楔形（騎兵衝鋒）、盾牆（只限步兵：盾一直朝前舉著、慢速、守住隊形）
enum Form { LINE, TIGHT, LOOSE, WEDGE, SHIELDWALL }
const FORM_NAMES := ["橫隊", "緊密", "鬆散", "楔形", "盾牆"]
## 指令要給哪些兵種（位元遮罩）：劍盾兵算步兵
const MASK_INF := 1 | 8
const MASK_ARC := 2
const MASK_CAV := 4
const MASK_ALL := 15
const ADVANCE_STOP := 52.0           # 舊版電腦指揮（--ai-legacy）：推進到雙方相距約這麼遠（剛好在弓兵射程外一點）
## 電腦指揮官（一般打法）：兵種協同。
## 流程：全軍一起推進到「自己弓兵射得到敵步兵」→ 站定對射一陣子 → 步兵衝鋒。
## 騎兵（2026-12-29 Leo）：只有開場那一次衝鋒會繞側翼，之後就一直自由衝鋒，不再撤出來重繞、不等、不換任務：
##   敵騎不到自己一半 → 兩軍步兵快接戰時（AI_CAV_GO_GAP）先出發，全速繞到敵陣線最外側步兵隊的側面衝進去
##   敵騎有自己一半以上 → 不繞，跟步兵同時從兩翼直接衝（提早繞會離開步兵、被敵騎吃掉）
##   開場前敵騎先衝過來 → 迎上去，這就算那一隊的開場衝鋒
const AI_STAND_ARC := 0.8       # 推進到自己弓兵離最近的敵步兵／弓兵約這麼多倍射程
const AI_STAND_MAX := 12.0      # 站定對射最多幾秒，之後步兵衝鋒（約 4 輪；加上推進最後一段與衝鋒途中，接敵前共約 6～7 輪）
const AI_STAND_LOSING := 7.0    # 自己弓兵少於敵方 AI_LOSING_RATIO 倍（對射吃虧）：只射這麼久就衝
const AI_LOSING_RATIO := 0.7
const AI_FOE_CLOSE := 12.0      # 敵步兵／弓兵進到自己步兵這麼近 → 步兵迎上去（不管敵騎；站定時雙方步兵約相距 20 m）
const AI_GUARD_SEP := 12.0      # 敵騎離開它自己的步兵／弓兵這麼遠，才算「脫離本隊衝過來」（還在本隊旁邊的不算威脅）
const AI_GUARD_ARC := 30.0      # 脫離本隊的敵騎進到自己弓兵這麼近 → 騎兵去攔
const AI_GUARD_FOOT := 18.0     # 脫離本隊的敵騎衝到自己步兵這麼近 → 騎兵去攔
const AI_GUARD_HIT := 6.0       # 敵騎已經貼上自己步兵／弓兵（不管有沒有脫離本隊）→ 騎兵去攔
const AI_GUARD_REACH := 70.0    # 騎兵離敵騎超過這麼遠就不去攔（來不及）
const AI_CAV_GO_GAP := 30.0     # 雙方步兵（或弓兵）隊邊緣進到這麼近 → 騎兵出發繞側翼
const AI_FLANK_OUT := 8.0       # 繞側翼：集合點在敵軍陣線邊緣外這麼遠
const AI_FLANK_REACH := 8.0     # 騎兵中心離集合點這麼近就轉身衝進去
const AI_FLANK_TIMEOUT := 14.0  # 繞太久（被擋住）就直接衝
const AI_FLANK_SPEED := 2.2
## AI 行為標籤（2026-12-13，兵種樹的兵種才有；只在電腦指揮官下令時作用）
const AI_HEAVY_ARMOR := 0.45    # 盔甲減傷到這麼多（受傷倍率 ≤ 0.55）算重甲（重騎兵）
## 突擊步兵（assault，2026-12-27 Leo）：全軍推進時就排到持盾或持長槍的友軍隊後面，前排接敵後才衝。整隊一起判斷，每 AS_TICK 秒一次
const AS_GAP := 6.0             # 跟在前排中心後面這麼遠
const AS_DELAY := 1.5           # 前排接敵這麼久之後衝出去
const AS_NEAR := 1.0            # 任何敵隊（含騎兵）貼到這麼近 → 不等了，直接衝
const AS_WAIT_MAX := 20.0       # 全軍衝鋒後最多再跟這麼久，避免站著發呆
const AS_LEAD_R := 30.0         # 只跟這麼近的友軍
const AS_LEAD_SHARE := 12.0     # 已經有別的突擊隊跟著的前排，挑的時候當作遠這麼多（分散開）
const AS_TICK := 0.25
## 預備隊（BattleDeploy 的一成精銳）：步兵衝鋒時留在後面
const RSV_DELAY := -1.0         # 步兵接敵這麼久之後投入；負數 = 不留預備隊
const RSV_NEAR := 8.0           # 敵隊（含騎兵）逼近到這裡就投入
const RSV_WAIT_MAX := 20.0      # 衝鋒後最多等這麼久
const AI_AGGRO_RANGE := 45.0    # aggressive：敵步兵／弓兵進到這麼近就自己衝上去（不等對射）     # 繞側翼時集結點移動速度倍率（一般列隊行進是騎兵 ×1.6，繞側翼要用跑的）
## 電腦指揮官的陣型（盾牆、楔形；--ai-forms-off=0|1|both 關掉那一方，與改版前逐值相同，做對照用）
## 盾牆只限持盾步兵（can_shieldwall）。效果仍依實際排列縮放（battle_formation.gd），排不整齊就沒加成
## - 擋箭：守位中的持盾步兵隊被箭射中 → 原地排盾牆（面向不變）；AI_WALL_ARROW_QUIET 秒沒再中箭就放下；步兵衝鋒時一律放下
## - 擋騎兵：步兵還沒衝鋒時，沒在近戰的持盾步兵隊有敵騎隊邊緣進到 AI_WALL_CAV_R 內、正以 AI_WALL_CAV_CLOSING 以上朝它衝
##   → 轉向那隊騎兵排盾牆；敵騎離開 AI_WALL_CAV_KEEP 以外（或不再衝過來）AI_WALL_CAV_CLEAR 秒後收起，回去衝鋒／守位
##   （衝鋒途中不停下排盾牆：試過，停下來的隊伍被丟在後面，對 PR 33 版 9:11 反而輸）
## - 楔形：騎兵出任務（繞側翼、衝鋒、攔敵騎）時排楔形，當預備隊時維持原陣型
const AI_WALL_ARROW_QUIET := 6.0
const AI_WALL_CAV_R := 30.0
const AI_WALL_CAV_CLOSING := 3.0
const AI_WALL_CAV_KEEP := 18.0
const AI_WALL_CAV_CLEAR := 3.0
enum AiWall { NONE, ARROW, CAV, HOLD }   # HOLD：守位的長槍盾兵等敵人逼近時排盾牆迎戰（2026-12-06）
enum CavTask { NONE, FLANK, STRIKE }
enum CavPlan { NONE, FLANK, CHARGE }     # 騎兵開場怎麼打：還沒決定、繞側翼、跟步兵一起衝
const MARCH_SPEED := 2.6        # 列隊行進時集結點的移動速度（m/s，比步兵走路慢一點，隊伍跟得上）
const LEASH := 3.5              # 保持陣型時，離開自己槽位超過這個距離就回位
## 兵種（與 PlaceholderArt.Unit 相同順序）
enum UnitType { INFANTRY, ARCHER, CAVALRY, SWORDSMAN }

# --- 兵種數值表（索引 = UnitType）：資料在 TroopDefs（scripts/battle/troop_defs.gd），這裡只是取出來排成陣列方便查 ---
static var U_WALK: Array = TroopDefs.column("walk")
static var U_RUN: Array = TroopDefs.column("run")
static var U_HP: Array = TroopDefs.column("hp")
# 攻擊距離、傷害、出手間隔、盾等「手上拿什麼」的數值在 UnitDefs（scripts/battle/unit_defs.gd）的裝備表
static var U_RADIUS: Array = TroopDefs.column("radius")
static var U_HEIGHT: Array = TroopDefs.column("height")
static var U_SPACING: Array = TroopDefs.column("spacing")      # 隊形間距
static var U_NAMES: Array = TroopDefs.column("name")
## 劍盾兵（目前只有攻城戰守方用）：出手比長槍快，正面的盾有機率擋下近戰、減少箭傷
## 雲梯上腳步不穩：爬梯的人出手傷害 ×0.8（被打不加傷害）
const LADDER_DEAL_MULT := 0.8

# 弓兵
## 射程與箭傷在 UnitDefs 的「弓」；箭傷再乘上弓兵的弓箭熟練度（TroopDefs）
static var ARCHER_RANGE: float = WeaponDefs.by_id("bow")["troop"]["range"]
## 高地優勢：每高出 1 公尺，射程 +1.5 公尺（上限 +12）、箭傷 +4%（上限 +35%）；低處射高處則相反
const HIGH_GROUND_RANGE_PER_M := 1.5
const HIGH_GROUND_RANGE_MAX := 12.0
const HIGH_GROUND_DMG_PER_M := 0.04
const ARCHER_MIN_RANGE := 6.0
## 近戰兵帶投擲武器（狂戰士的投擲斧，2026-12-13）：接近敵人途中，距離在 THROW_MIN_RANGE～射程之間、出手冷卻好了就邊跑邊丟，
## 丟完彈藥（engage_t 記數，步兵不用那個欄位）就只衝。只在野戰；攻城戰看 battle_siege_throw.gd
const THROW_MIN_RANGE := 6.0
## 騎兵也能帶投擲武器（2026-12-27 山貓騎士）：衝向敵人途中丟，近戰、脫離、再衝照原本的騎兵。
## 騎兵的 engage_t 本來就在記纏鬥秒數（最多 CAV_MELEE_TIME），所以丟出的把數記在百位以上：engage_t = 把數 × 這個 + 纏鬥秒數（C++ 的 K_CAV_THROW 同）
const CAV_THROW_UNIT := 100.0
## 投矛兵等敵人進到這個距離內才投（2026-12-15 Leo：要到合理射程再丟）。投矛射程 24 m 是極限距離，
## 以前在牆上還加高地射程（最多 +12 m），量測守城時 85% 的投矛在 20 m 外丟出、重裝投矛兵命中只有 19%。
## 不吃高地射程加成，往下丟也一樣最遠 18 m
const JAVELIN_THROW_RANGE := 18.0
# 弓兵近身（ARCHER_POINT_BLANK～ARCHER_MIN_RANGE 公尺）：被騎兵衝到先往己方步兵退；退不了或已在步兵旁就近距離射
# 近射比正常射擊弱：拉弓較慢、散布較大、傷害打折（約正常每秒傷害的三到四成）。再近就拔刀。只在野戰（攻城戰照舊）
const ARCHER_POINT_BLANK := 2.2
const CLOSE_SHOT_CD := Vector2(3.6, 4.8)    # 正常 2.4～3.2 秒
const CLOSE_SHOT_SPREAD := 0.45             # 額外散布（公尺），正常是距離 × 0.035
const CLOSE_SHOT_DMG := 0.6
const ARCHER_REFUGE_RANGE := 35.0           # 多遠內的己方步兵隊可以退過去
## 士兵自主反應：弓兵換副武器（只在野戰、只有配置裡有副武器的弓兵；UnitDefs 的 sidearm）
## 步行的敵人逼近到 SIDEARM_DRAW 內 → 收弓拔短刀（騎兵或騎馬的玩家要到 ARCHER_POINT_BLANK 才拔，先照舊退往步兵或近射）；
## 拿著短刀時就像近戰兵（追近身的敵人、出手），敵人退到 SIDEARM_SHEATHE 外（騎兵是 SIDEARM_SHEATHE_CAV）或沒有目標 → 收刀換回弓，回到小隊命令。
## 換武器要 SIDEARM_SWITCH 秒，這段時間不能出手。
const SIDEARM_DRAW := 3.0
const SIDEARM_SHEATHE := 7.0
const SIDEARM_SHEATHE_CAV := 3.5
const SIDEARM_SWITCH := 0.6
## 近身威脅優先（2026-12-24）：遠程兵（弓、弩、投矛、騎射）身邊 NEAR_THREAT 公尺內有敵人（含玩家）就一律以最近的那個為目標，
## 不管「圍攻人數已滿」、指定攻擊的敵隊、守城優先射梯子等偏好。以前遠處 4 個弓兵瞄準玩家就佔滿名額，
## 被玩家貼身的弓兵選不到玩家，繼續射遠處、白白挨打。--no-near-threat 關掉（比較用）。
const NEAR_THREAT := 4.5
const NEAR_CAV_SLOW := 3.0          # 騎兵／騎馬的玩家慢到這個速度（m/s）以下 = 停在旁邊砍人：跟步行的敵人一樣 SIDEARM_DRAW 內就拔副武器
const SIDEARM_SIEGE_DY := 1.7       # 攻城戰：高度差超過這個不拔副武器（砍不到，C++ 寫死同值）
## 弓兵近身自保（2026-12-06）：
## - 拉開距離：步行的敵人逼近到 ARCHER_MIN_RANGE 內、但沒有人正衝著自己來（沒人把自己當目標）→ 先往後退開，回到射程再放箭；
##   小隊命令優先：保持陣型、盾牆、行進、潰散不退；守位／跟隨時離自己的隊形位置不超過 ARCHER_STEPBACK_LEASH。
## - 短刀出手快：拿短刀時蓄力 SIDEARM_WINDUP 秒（一般近戰 0.25 秒）。
## - 不被打斷鎖死：拿短刀時蓄力中被打中，冷卻最多剩 SIDEARM_RECOVER 秒（一般近戰整段冷卻白費）。
## - 鑽進長槍內側：拿短刀打會往後退的長武器（長槍）時，出手時還繼續往前貼，貼到對方的近身距離（min_dist）內。
const ARCHER_STEPBACK_LEASH := 8.0
const SIDEARM_WINDUP := 0.15
const SIDEARM_RECOVER := 0.35
const ARROW_GRAVITY := 12.0
const ARROW_SPEED := 24.0              # 用來估算飛行時間（距離 / 速度）
static var ARROW_DAMAGE_MIN: float = WeaponDefs.by_id("bow")["troop"]["arrow_dmg_min"]
static var ARROW_DAMAGE_MAX: float = WeaponDefs.by_id("bow")["troop"]["arrow_dmg_max"]
const ARROW_DAMAGE_PLAYER := 8.0
const MAX_ARROWS := 384
const ARROW_STUCK_TIME := 4.0
# 騎兵
const CAV_CHARGE_SPEED := 6.0          # 超過此速度撞到敵兵算衝撞
const CAV_MELEE_TIME := 4.0            # 纏鬥這麼久就脫離、跑遠再衝
const CAV_DISENGAGE_TIME := 2.2
## 騎射（2026-12-17 C 國馴鹿偵查兵、雪鹿游騎兵；Leo：先做簡化版「停下放箭、敵人靠近就拉開」）：
## 騎兵配置的主武器是弓（Tag.HORSE_ARCHER，看配置自動加上，不寫死在國家）。只在野戰：
##   射程內停下放箭（跟步行弓兵同一套 _fire_arrow，箭從馬背高度 HA_SHOT_H 射出）；射程外往前騎
##   步行的敵人進到 HA_KITE_FOOT 內（騎兵／騎馬的玩家 HA_KITE_CAV 內）→ 轉身背對敵人全速騎開 HA_FLEE_TIME 秒（沿用騎兵脫離 disengage_t），
##   靠近地圖邊緣 HA_EDGE 內就不往邊外跑，改沿邊跑；被貼到拔副武器（騎兵劍）才近戰
##   箭用完換成拿副武器的一般騎兵（配置的 spent）；馬死了拿副武器步戰
const HA_KITE_FOOT := 18.0
const HA_KITE_CAV := 28.0
const HA_FLEE_TIME := 2.2
const HA_FLEE_ANGLE := 0.6     # 跑開的方向偏離正後方的角度（弧度，約 34°）
const HA_EDGE := 24.0
const HA_SHOT_H := 2.3
const HA_ORBIT_DIST := 0.75     # 繞圈騎射想保持的距離（射程的比例）
const HA_ORBIT_SPEED := 0.8     # 繞圈的速度（跑步速度的比例）
const HA_ORBIT_PULL := 10.0     # 離想要的距離每差這麼多公尺，往內／往外偏 45°（最多 HA_ORBIT_TURN）
const HA_ORBIT_TURN := 0.7
const HA_SHIELDED_PEN := 4.0    # 挑放箭目標：盾對著自己的人距離平方 × 這個（＝當成遠一倍）
const HA_FULL_HP := 100.0       # 挑放箭目標：血量 / 這個 = 距離平方倍率（受傷的人看起來比較近）
const HA_WOUNDED_MIN := 0.3
## 騎兵轉向速度（弧度／秒）：低速 → 全速。馬不能平移，只能邊前進邊轉
const CAV_TURN_SLOW := 3.2
const CAV_TURN_FAST := 1.6
## 騎兵被分離力推動的比例（馬比步兵重，比較不會被人群推著橫移）
const CAV_PUSH_SCALE := 0.35
## 騎兵橫移修正（只在野戰，2026-12-30）：分離力往馬身側面的那一半再打折（往前後推照舊），轉彎時速度方向跟著馬頭一起轉、不往外滑
const CAV_SIDE_PUSH := 0.3
##   被同隊擠住時（同日再改）：慢下來的馬把身體轉向比較空的那邊走開（友軍推力 × CAV_PUSH_TURN 加進想走的方向），不靠側推滑開；
##   側推的速度最多是前後走動速度的 CAV_SIDE_MAX 倍，站著的馬不會橫著滑（貼著樹時不限，才推得出來）
const CAV_PUSH_TURN := 1.0
const CAV_SIDE_MAX := 0.2
## 近戰分散（只在野戰、近戰兵，2026-12-30 Leo；弓弩、騎射照舊）：
##   選目標：已經有 CROWD_CAP 人盯著的敵人，之後每多一人距離看起來再遠 CROWD_STEP 倍（以前滿了只加一次、2 m 內不算，會二十幾人擠一個）；
##     騎兵佔的地方大，只留 CROWD_CAP_CAV 個名額；目標是騎兵多一個名額。正在打的目標距離平方打 CROWD_KEEP 折，不會一直換人
##   站位：目標在 STEER_R 內（騎兵再加 STEER_R_CAV）還打不到時，前方有友軍就往比較空的一側繞；五個方向都擠時步兵原地等，騎兵不等、照樣往前
##   推擠：站定的人被走動的友軍推的力道 × CROWD_HOLD，走動的人自己多讓開同樣多
const CROWD_CAP := 3.0
const CROWD_CAP_CAV := 2.0
const CROWD_STEP := 0.5
const CROWD_KEEP := 0.8
const CROWD_HOLD := 0.3
const CROWD_HOLD_SPEED := 0.4          # 慢到這個速度（m/s）以下算站定
## 馬身比步兵長：同隊騎兵慢下來（低於 CAV_CHARGE_SPEED）時互相多留這麼多公尺；衝鋒中與對敵人的距離不變
const CROWD_CAV_GAP := 0.5
const STEER_R := 6.0
const STEER_R_CAV := 3.0
const STEER_LOOK := 1.1                # 往前看多遠（公尺）：步兵、騎兵
const STEER_LOOK_CAV := 2.4
const STEER_WAIT := 0.6                # 最空的方向還是擠到這個程度 → 步兵停下來等
## 試走的方向：正前方、左右約 40°、左右約 77° 的 [cos, sin, 偏離的代價]；單雙號士兵先試的那一側相反
const STEER_DIRS := [[1.0, 0.0, 0.0], [0.764842187284489, 0.644217687237691, 0.175], [0.764842187284489, -0.644217687237691, 0.175],
	[0.219006687093041, 0.975723357826659, 0.3375], [0.219006687093041, -0.975723357826659, 0.3375]]
## 命令列 --crowd=old：兩項都關掉，和改版前逐值相同（比較用）
var crowd_on := not OS.get_cmdline_user_args().has("--crowd=old")
## 舉盾（全自動；攻守城見 _siege_guard）：小隊被箭射中 → 持盾的人朝箭射來的方向舉盾；敵騎高速接近 → 步兵朝騎兵舉盾。
## 舉盾中只擋舉盾方向左右各 60° 內的攻擊（倍率見 UnitDefs 的 guard_*），出手的那一下會放下盾。
const GUARD_COS := 0.5                 # 舉盾擋得到的角度：cos(60°)
const GUARD_ARROW_TIME := 3.0          # 最後一支箭射中後，持續舉盾幾秒
## 士兵自主反應：看到箭朝自己小隊飛來（敵方弓兵瞄準隊裡的人放箭）就先舉盾，箭落地後再舉這麼多秒；只有擋得住箭的盾（guard_arrow < 1）
const GUARD_WARN_LINGER := 1.0
const GUARD_SPEED := 0.6               # 步兵舉盾擋箭時的速度上限（× 走路速度）；騎兵不減速
const BRACE_RANGE := 16.0              # 敵騎（小隊中心）進到這個距離內、而且正朝這裡衝 → 步兵舉盾
const BRACE_CLOSING := 4.0             # 敵騎朝這裡接近的速度超過這個（m/s）才算衝鋒
const BRACE_TIME := 1.2                # 偵測不到衝鋒後再舉盾幾秒
const BRACE_CAV_SLOW := 0.4            # 騎兵撞上舉盾的步兵：馬速剩這麼多（一般是 0.6）
const SW_SPEED := 0.5                  # 盾牆移動速度上限（× 走路速度）
const SW_MARCH := 1.4                  # 盾牆列隊行進時集結點的速度（m/s）
const SW_SPACING := 0.62               # 盾牆的間距倍率（緊密是 0.72）
const SW_ARROW := 0.5                  # 盾牆：擋箭倍率再乘上這個
const SW_BLOCK_ADD := 0.15             # 盾牆：近戰擋下機率再加這麼多
const SW_CHARGE := 0.6                 # 盾牆：衝撞倍率再乘上這個
## 長槍截停（只在野戰）：騎兵高速衝鋒、衝進前方長槍／大劍兵的攻擊距離（槍尖碰到馬）→ 騎兵被刺中、馬被截停。
## 截停發生在撞上之前，所以截停成功的步兵不吃衝撞；沒截停到（沒面向馬、正在出手、刺完還沒收回）就照常被撞、吃全額衝撞。
## 誰能截停看 UnitDefs 的 set_spear（刺中傷害倍率，0 = 不會）、攻擊距離（至少 SET_MIN_REACH）與 set_slow（截停後馬速剩多少）。
const SET_MIN_REACH := 1.9             # 攻擊距離至少這麼長才來得及在馬撞上前刺到（劍、斧、錘都不夠長）
const SET_SPEAR_PER_SPEED := 3.0       # 刺中傷害 = (武器平均傷害 + 馬速 × 這個) × set_spear × 盾牆加成
const SET_SPEAR_WALL := 0.3            # 排成盾牆且盾朝著馬：刺中傷害再 ×(1 + 這個 × 盾牆強度)
const SET_APPROACH_COS := 0.77         # 馬頭要大致對著這個人（左右約 40° 內）才會衝進槍尖
const SET_ANIM := 0.6                  # 刺出去的動作秒數
const CHARGE_FACING_COS := 0.5        # 「正朝自己衝鋒」：馬前進方向和「馬→出手的人」夾角在 60° 內（陌刀的 vs_charge、charge_stop）
const SET_RECOVER := 3.0               # 刺完要收槍、重新架好：這麼多秒內不能再截停下一匹（但可以照常近戰）
## 馬匹獨立血量與落馬（Phase 4，只在野戰；--no-horse-hp 關掉 = 和改版前逐值相同）：
## 騎兵的騎士和馬各有一條血（TroopDefs 的 rider_hp 與 HORSES）。打到騎馬的人時先擲一次「打在馬身上」的機率（依攻擊種類），
## 打到馬就扣馬的血（馬鎧減傷），否則扣騎士的血（騎士的盔甲減傷）。馬死了騎士摔下來：變成步兵（UnitDefs 的 dismount 配置，
## 同一把武器、同一面盾）、倒地 HORSE_KNOCKDOWN 秒不能動也不能出手，之後照小隊命令用走的繼續打。
## 玩家的攻擊（近戰用玩家自己的亂數擲、箭與技能一律打騎士）不動士兵之間的亂數。
const HORSE_HIT_MELEE := 0.4           # 步兵、騎兵近戰砍到騎兵：打在馬身上的機率
const HORSE_HIT_ARROW := 0.5           # 箭（馬的身體比人大）
const HORSE_HIT_CHARGE := 0.5          # 騎兵互撞
const HORSE_HIT_SET := 0.8             # 長槍截停：槍尖是對著衝來的馬
## 玩家的馬挨一下截停（長槍、長戟）或平舉騎槍，最多扣生命上限的這個比例（2026-12-24 Leo：玩家的馬全速 16.8，是士兵騎兵的將近兩倍，
## 傷害跟著速度算，普通馬撞上長戟會一擊死，太突兀）。滿血的馬一定撐得過第一下；截停（馬速歸零）照舊。士兵騎兵不受影響
const PLAYER_HORSE_HIT_MAX := 0.6
## 玩家剛被截停後這麼多秒內不會再被第二個人截停（一般攻擊照打）；不然整排長戟在下一刻接著刺，馬還是等於一撞就死
const PLAYER_SPEARED_GAP := 1.0
var _pl_speared_until := -1.0
const HORSE_HIT_PLAYER := 0.4          # 玩家近戰砍到騎兵（用玩家自己的亂數擲）
const HORSE_KNOCKDOWN := 1.5           # 落馬後倒地幾秒
const HORSE_FALL_DMG := 15.0           # 摔下馬騎士受的傷：HORSE_FALL_DMG + 當下速度 × HORSE_FALL_PER_SPEED（騎士的盔甲照樣減傷）
const HORSE_FALL_PER_SPEED := 2.0
## 騎在馬上的騎士比較難砍（坐得高、盾在身側、馬在動）：沒打在馬身上的傷害 × 這個。摔下馬後就沒有了
## （2026-12-05 Leo：平原騎兵打劍盾要大勝；直接加騎士血量會讓落馬後的騎兵也變硬，撞盾牆長槍反而會贏）
const MOUNTED_RIDER_MULT := 0.6
## 騎兵地形：上坡非線性、雪地、涉水另一組倍率（BattleTerrain.move_factor 的 cav）。攻城戰騎兵照步兵算
## （2026-12-05 Leo：低地往高地衝也要有一定強度 → 緩坡幾乎不慢；以前是線性 × 0.5）
## 衝鋒動能（2026-12-15 Leo）：每個騎兵一個 0～1 的「衝鋒蓄勢」，跟移動速度分開。只在野戰。
## 以衝撞門檻以上的速度在平地／下坡奔馳 → 每秒 +MOM_GAIN（約 2 秒蓄滿）；上坡（坡度 > MOM_UP_FREE）不蓄、每秒流失 坡度² × MOM_UPHILL；
## 速度低於衝撞門檻 → 每秒流失 MOM_LOW_DECAY；轉向角速度超過 MOM_TURN_FREE（弧度／秒）→ 每秒流失 (超過的部分)² × MOM_TURN（小轉向不扣）；
## 撞樹掉多少速度就掉多少比例的動能；撞到人（衝撞）後剩 × MOM_HIT。
## 衝撞傷害 × (MOM_DMG_BASE + (MOM_DMG_MAX − MOM_DMG_BASE) × 動能)；平舉騎槍要動能 ≥ MOM_COUCH。玩家的馬同一套。
## 開發用：--mom=gain:0.5,uphill:6,... 可以不改程式試別的數值（key 是下面名稱去掉 MOM_ 的小寫）
static var MOM_GAIN := 0.5
static var MOM_UP_FREE := 0.12
static var MOM_UPHILL := 6.0
static var MOM_LOW_DECAY := 1.5
static var MOM_TURN_FREE := 0.5
static var MOM_TURN := 0.6
static var MOM_HIT := 0.4
static var MOM_DMG_BASE := 0.8
static var MOM_DMG_MAX := 1.25
static var MOM_COUCH := 0.8


static func _mom_args() -> void:
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--mom="):
			continue
		for kv in a.get_slice("=", 1).split(","):
			var k := kv.get_slice(":", 0).strip_edges()
			var val := float(kv.get_slice(":", 1))
			match k:
				"gain": MOM_GAIN = val
				"up_free": MOM_UP_FREE = val
				"uphill": MOM_UPHILL = val
				"low_decay": MOM_LOW_DECAY = val
				"turn_free": MOM_TURN_FREE = val
				"turn": MOM_TURN = val
				"hit": MOM_HIT = val
				"dmg_base": MOM_DMG_BASE = val
				"dmg_max": MOM_DMG_MAX = val
				"couch": MOM_COUCH = val


## 移動事件每筆幾個數字（見 _apply_move_events）
const MV_EV := 9
## 量測用：記錄每一下騎兵衝撞（--metrics 打開）
var dbg_hit_log_on := false
var dbg_hit_log: Array = []


## 衝鋒動能換成衝撞傷害倍率
static func mom_dmg_mult(m: float) -> float:
	return MOM_DMG_BASE + (MOM_DMG_MAX - MOM_DMG_BASE) * m


## 一步的衝鋒動能變化（士兵和玩家的馬共用；C++ 的 BattleSim::_mom_step 同一套算式）
## spd 水平速度、grade 沿前進方向的坡度、turn_w 轉向角速度（弧度／秒）
static func mom_step(m: float, spd: float, grade: float, turn_w: float, delta: float) -> float:
	if spd <= CAV_CHARGE_SPEED:
		m -= MOM_LOW_DECAY * delta
	elif grade > MOM_UP_FREE:
		m -= grade * grade * MOM_UPHILL * delta
	else:
		m += MOM_GAIN * delta
	if turn_w > MOM_TURN_FREE:
		var e := turn_w - MOM_TURN_FREE
		m -= e * e * MOM_TURN * delta
	return clampf(m, 0.0, 1.0)
## 盾牌耐久與破盾（2026-12-08，只在野戰；--no-shield-hp 關掉 = 士兵之間和改版前逐值相同）：
## 盾擋下攻擊（近戰擋下機率照舊；箭改成「擋下機率 = 1 − 原本的箭傷倍率」，平均傷害不變）→ 這一下人完全不受傷，
## 盾扣「這一擊的傷害 × 攻擊武器的破盾係數」（UnitDefs／WeaponDefs 的 shield_hp、shield_dmg）。
## 耐久歸零 = 破盾：換成同武器、沒有盾的配置（UnitDefs 的 broken），這場戰鬥剩下的時間不能舉盾、擋箭、排盾牆；
## 破的那一下持盾者另外受「這一擊的傷害 × break_dmg」（照樣算盔甲），並依 break_react 硬直／被推開。
## 騎兵衝撞撞在舉起的盾上照舊只是減傷（盾不會讓人完全不受傷），但也會扣盾的耐久（騎槍特別多，見 WeaponDefs 的 charge_shield）。
enum BreakReact { NONE, LIGHT, HEAVY, BLUNT }
const BREAK_STUN := [0.0, 0.45, 0.7, 0.9]       # 破盾時士兵的硬直秒數（依 BreakReact）
const BREAK_KNOCK := [0.0, 0.1, 0.25, 0.55]     # 破盾時被推開的距離（公尺）
static var ARROW_SHIELD_DMG: float = WeaponDefs.by_id("bow")["shield_dmg"]
## 平舉騎槍衝刺（2026-12-08，只在野戰；--no-couch 關掉）：騎著活馬、武器能平舉（WeaponDefs 的 couch_dmg > 0）、
## 馬速超過 COUCH_SPEED 就把槍放平。槍尖（馬的中心往前 COUCH_REACH + 目標半徑）碰到正前方 COUCH_COS 內最近的敵人 → 刺中一下：
##   傷害 = couch_dmg + 馬速 × couch_per_speed（全速 9.5 m/s 約 53，馬身衝撞約 32），之後收槍 COUCH_RECOVER 秒才能再平舉。
##   刺在朝著馬舉起的盾上：盾扣「傷害 × couch_shield」（騎槍 2.6，約 140，一般步兵盾 120 一下就刺穿），
##     人照樣受「傷害 × 舉盾的衝撞倍率」（盾只減傷）；刺穿了再加「傷害 × couch_break」並失衡。
##     盾撐住了（方盾 360）：馬被擋下（馬速剩 COUCH_HELD_SLOW），沒撐住或沒舉盾：馬照樣往前（剩 COUCH_PASS_SLOW）。
## 跟長槍的關係：槍尖對著的是正面對著馬的長槍兵（會截停的武器）就不刺，照舊只有長槍截停和馬身衝撞（正面長槍林照舊剋騎兵）；
## 長槍兵側面、背後被衝才會被騎槍刺中。所以方盾要擋騎槍，看的是「劍＋方盾」這種沒有長槍的配置；長槍＋方盾是最硬的反騎兵。
## 這段在 GDScript 跑（C++ 移動之後、只看騎兵），--sim=check 兩版看到的是同一份結果。
const COUCH_SPEED := 7.0
const COUCH_REACH := 2.6
const COUCH_COS := 0.94                 # 左右約 20°
const COUCH_RECOVER := 3.0
const COUCH_LOWER := 1.2                # 要連續奔馳這麼多秒才放得平、對得準（在混戰裡繞一下就刺不到；要真的衝鋒）
const COUCH_ANIM := 0.5                 # 刺中時播的刺擊動作秒數
const COUCH_HELD_SLOW := 0.3
const COUCH_PASS_SLOW := 0.6
## 騎槍＋近戰武器的騎士（2026-12-13 第二輪，A 國騎士線）：衝鋒時拿騎槍；平舉刺中一下、或跑不快又被敵人纏住 ALT_DRAW_T 秒
## （ALT_DRAW_R 內有目標）→ 收起騎槍、拔近戰武器；之後再奔馳起來、身邊 ALT_CLEAR_R 內沒有敵人 ALT_LANCE_T 秒 → 換回騎槍。
## 換武器時 ALT_SWITCH 秒不能出手。換的是配置（UnitDefs 的 alt），C++ 只看 lo，不用改
const ALT_DRAW_T := 0.8
const ALT_DRAW_R := 4.0
const ALT_CLEAR_R := 10.0
const ALT_LANCE_T := 1.0
const ALT_SWITCH := 0.6
enum Guard { NONE, ARROW, STEADY, WALL }   # guard[i].y：0 沒舉、1 擋箭（步兵減速）、2 舉盾不減速（騎兵擋箭、步兵擋衝鋒）、3 盾牆

## 攻城戰的小隊任務
enum Role { NORMAL, RAM, RESERVE, WALLGUARD, GATE, YARD }

const TARGET_PLAYER := -2
const NO_TARGET := -1

# --- 可調參數（待實測調整）---
@export var squad_size := 10
@export var soldier_radius := 0.38
@export var walk_speed := 3.0
@export var run_speed := 4.2
@export var attack_range := 1.5
@export var engage_radius := 16.0       # 守位/跟隨時，敵人進入此半徑就脫離隊形交戰
@export var search_radius := 30.0       # 衝鋒時找敵半徑（超過則全場找最近）
@export var max_attackers := 3          # 攻擊槽位：一個目標最多同時被幾人圍攻
@export var max_attackers_player := 4
@export var think_near := 0.15          # 交戰中/靠近玩家的決策間隔
@export var think_far := 0.6            # 遠處未交戰的決策間隔
@export var squad_think := 0.5
@export var army_think := 1.5
@export var corpse_time := 25.0
@export var cell_size := 1.6
@export var trample_speed := 5.0        # 騎馬超過此速度（m/s）撞到敵兵會造成衝撞傷害與擊飛
@export var trample_cooldown := 0.8

# --- 士兵資料（平行陣列）---
var count := 0
var pos := PackedVector3Array()
var prev_pos := PackedVector3Array()
## 士兵模擬分攤（見 _physics_process）：總人數達到 SIM_DIV_FROM 就讓每個士兵每 2 個物理步更新一次（30Hz），兩半輪流
const SIM_DIV_FROM := 300
## 推擠：一個士兵最多同時被幾個重疊的鄰居推（擠成一團時不必每個都算，效果差不多）
const MAX_CONTACTS := 8
var sim_div := 1
var _sim_phase := 0
var vel := PackedVector3Array()
var facing := PackedVector3Array()
var team := PackedByteArray()
var squad := PackedInt32Array()
var slot := PackedInt32Array()          # 在小隊中的編號（決定隊形槽位）
var hp := PackedFloat32Array()
var state := PackedByteArray()
var target := PackedInt32Array()
var think_timer := PackedFloat32Array()
var atk_cooldown := PackedFloat32Array()
var atk_anim := PackedFloat32Array()    # >0：攻擊動作播放中
var atk_hit_at := PackedFloat32Array()  # >0：倒數到 0 時結算這一擊
var stun := PackedFloat32Array()
var hit_flash := PackedFloat32Array()
var dead_time := PackedFloat32Array()
var attackers := PackedInt32Array()     # 每個目標目前被幾人鎖定（每步重算）
var trample_cd := PackedFloat32Array()  # 被馬撞後的冷卻（避免同一人每步都被撞）
var set_ready := PackedFloat32Array()   # 長槍截停：這個人下一次能截停的戰鬥時間（刺完要收槍、重新架好）
var utype := PackedByteArray()          # 兵種
var rad := PackedFloat32Array()         # 碰撞半徑（依兵種）
var engage_t := PackedFloat32Array()    # 騎兵：已纏鬥秒數
var disengage_t := PackedFloat32Array() # 騎兵：>0 時正在脫離（往前跑開）
var arc_blocked := PackedByteArray()    # 攻城：弓兵連續幾支箭插在城牆或塔樓上（射中人就歸零）
var push_s := PackedVector3Array()      # 平滑後的推擠速度（避免人群裡每步來回抖動）
var _mv_desired := PackedVector3Array() # 野戰：決策算出的想走速度（移動那一段用）
var _mv_face := PackedVector3Array()    # 野戰：決策算出的想面對方向
var _mv_events := PackedFloat64Array()  # 移動中發生的衝撞（見 _apply_move_events）
var lvl := PackedByteArray()            # 攻城戰：所在層（0 地面、1 牆頂／坡道、2 雲梯上）；野戰永遠 0
var lo := PackedInt32Array()            # 武器配置（UnitDefs 的編號），也是士兵圖集的編號
var guard := PackedVector3Array()       # 舉盾：x、z = 舉盾方向（水平單位向量），y = Guard 種類；(0,0,0) = 沒舉。由 _guard_tick 依小隊狀態寫入
var guard_list := PackedInt32Array()    # 目前 guard 不是 0 的士兵（畫面只畫這些人的盾）
var _near_r := NEAR_THREAT              # 近身威脅優先的半徑（0 = 關掉，--no-near-threat／--no-reactions）；建配置表時設定
var side_out := PackedByteArray()       # 弓兵：1 = 收起弓、拿著副武器（短刀）；見 SIDEARM_*
var horse_hp := PackedFloat32Array()    # 馬的血量（> 0 = 騎在活馬上；0 = 沒有馬或馬死了）。騎士先死時馬的血留著（之後 Phase 5 空馬用）
var ut0 := PackedByteArray()            # 開場時的兵種（落馬的騎兵陣亡、逃跑時仍算騎兵）

# --- 箭矢（固定容量環狀緩衝）---
var arrow_pos := PackedVector3Array()
var arrow_vel := PackedVector3Array()
var arrow_team := PackedByteArray()
var arrow_src := PackedInt32Array()     # 射手的士兵編號（玩家射的是 -1）
var arrow_state := PackedByteArray()    # 0 無、1 飛行中、2 插在地上
var arrow_life := PackedFloat32Array()
var arrow_mult := PackedFloat32Array()   # 高地優勢的傷害倍率
var arrow_dmg := PackedFloat32Array()    # >0：玩家射的箭（固定傷害，命中回報給玩家）
var _arrow_next := 0
var arrows_in_flight := 0

## 編成比例（每方）：其餘為步兵
@export var archer_ratio := 0.25
@export var cavalry_ratio := 0.15

# --- 小隊資料 ---
var squad_count := 0
var squad_team := PackedByteArray()
var squad_order := PackedByteArray()
var squad_anchor := PackedVector3Array()
var squad_facing := PackedVector3Array()
var squad_timer := PackedFloat32Array()
var squad_alive := PackedInt32Array()
var squad_type := PackedByteArray()
var squad_zone := PackedByteArray()     # 攻城戰：小隊集結點所在區域（SiegeMap.Zone）
var squad_role := PackedByteArray()     # 攻城戰：小隊任務（Role）
var squad_ladder := PackedInt32Array()  # 攻城戰：攻方小隊指定的雲梯（-1 = 自己挑）
var squad_lo := PackedInt32Array()      # 小隊的武器配置
var squad_form := PackedByteArray()     # 陣型（Form）
## squad_keep 的位元（C++ 只看「不是 0」＝保持陣型的牽繩，兩個位元行為一樣；分開是為了命令與 HUD）
const KEEP_FORM := 1     # 玩家 F6 保持陣型、電腦騎兵繞側翼途中
const KEEP_STAND := 2    # 堅守：守位＋只理會身邊的敵人，不衝出去、不追擊；換別的命令才解除（2026-12-15）
var squad_keep := PackedByteArray()     # 位元：KEEP_FORM 保持陣型（F6）、KEEP_STAND 堅守；任一個就只打槽位附近的敵人，打完回位
var squad_off := PackedVector2Array()   # 群組排列中的位置（x = 往右、y = 往後，公尺），跟隨與移動時沿用
var squad_goal := PackedVector3Array()  # MOVE：集結點最後要到的位置
var squad_tsq := PackedInt32Array()     # ATTACK：目標敵方小隊
var squad_guard_t := PackedFloat32Array()   # 舉盾擋箭剩幾秒（被箭射中就重設；看到箭飛來也會舉）
var squad_hit_t := PackedFloat32Array()     # 被箭射中後還要減速舉盾幾秒（只看到箭飛來、還沒中箭的先舉盾不減速）
var squad_guard_dir := PackedVector3Array() # 擋箭方向（朝射手）
var squad_brace_t := PackedFloat32Array()   # 舉盾擋騎兵剩幾秒
var squad_brace_dir := PackedVector3Array() # 擋騎兵的方向
var _sq_guard_set := PackedVector3Array()   # 上次寫進隊員 guard 的值（沒變就不重寫）
var squad_center := PackedVector3Array() # 每步重算：活著隊員的平均位置
var squad_spread := PackedFloat32Array() # 每步重算：隊員離中心最遠的距離
var _sq_head := PackedInt32Array()      # 每步重算：小隊成員串列（活著的）
var _sq_next := PackedInt32Array()
var _player_att_n := 0                  # 每步重算：正在打玩家的士兵數
var _ai_charge_t := [0.0, 0.0]          # 電腦指揮官下令衝鋒的時間
var _ai_phase := [0, 0]                 # 電腦指揮官：0 待命、1 列隊推進中、2 步騎已衝鋒、3 全軍衝鋒

# 武器配置表展開成陣列（每步迴圈裡查表比查 Dictionary 快）
var _l_reach := PackedFloat32Array()
var _l_dmg_min := PackedFloat32Array()
var _l_dmg_max := PackedFloat32Array()
var _l_cd_min := PackedFloat32Array()
var _l_cd_max := PackedFloat32Array()
var _l_cos_half := PackedFloat32Array()
var _l_max_t := PackedInt32Array()
var _l_acc := PackedFloat32Array()
var _l_block := PackedFloat32Array()
var _l_arrow := PackedFloat32Array()
var _l_min_d := PackedFloat32Array()
var _l_close := PackedFloat32Array()
var _l_backoff := PackedByteArray()
var _l_knock := PackedFloat32Array()
var _l_vs_cav := PackedFloat32Array()
var _l_charge := PackedFloat32Array()
var _l_shield := PackedByteArray()
var _l_g_arrow := PackedFloat32Array()
var _l_g_block := PackedFloat32Array()
var _l_g_charge := PackedFloat32Array()
var _l_side := PackedByteArray()            # 1 = 弓類主武器＋有副武器（近身會換副武器）
var _l_armor := PackedFloat32Array()        # 盔甲：受到的傷害倍率 = 1 − UnitDefs 的 armor_reduce（沒穿 = 1）
var _l_set := PackedFloat32Array()          # 長槍截停：刺中傷害倍率（UnitDefs 的 set_spear；攻擊距離不夠或 --no-spear-set 時 0）
var _l_set_reach := PackedFloat32Array()    # 長槍截停：槍尖距離（= 攻擊距離；不會截停的是 0）
var _l_set_base := PackedFloat32Array()     # 長槍截停：武器平均傷害
var _l_set_slow := PackedFloat32Array()     # 長槍截停：截停後馬速剩多少
var _l_horse_armor := PackedFloat32Array()  # 馬受到的傷害倍率（1 − 馬鎧減傷）
var _l_dismount := PackedInt32Array()       # 落馬後換成的配置（-1 = 沒有）
var _l_broken := PackedInt32Array()         # 盾被打破後換成的配置（-1 = 沒有盾或不會破）
var _l_shield_hp := PackedFloat32Array()    # 盾牌最大耐久（0 = 沒有）
var _l_shield_dmg := PackedFloat32Array()   # 這個配置的近戰打在盾上：耐久損耗 = 傷害 × 這個
var _l_break_dmg := PackedFloat32Array()    # 這個配置的近戰把盾打破：額外傷害 = 傷害 × 這個
var _l_break_react := PackedInt32Array()    # 這個配置的近戰把盾打破時，持盾者的反應（BreakReact）
var _l_charge_shield := PackedFloat32Array()  # 衝撞撞在盾上：耐久損耗 = 衝撞傷害（減傷前）× 這個
var _l_charge_break := PackedFloat32Array()   # 衝撞撞破盾：額外傷害 = 衝撞傷害（減傷前）× 這個
var _l_couch_dmg := PackedFloat32Array()      # 平舉騎槍：基礎傷害（0 = 不會平舉）
var _l_couch_spd := PackedFloat32Array()      # 平舉騎槍：每 m/s 馬速加的傷害
var _l_couch_shield := PackedFloat32Array()   # 平舉騎槍刺在盾上：耐久損耗 = 刺擊傷害 × 這個
var _l_couch_break := PackedFloat32Array()    # 平舉騎槍刺穿盾：額外傷害 = 刺擊傷害 × 這個
## 遠程與速度（2026-12-13，三國兵種樹：弩、重弩、強弓、投矛、輕重馬）。原本的弓 = DEFAULT，數值跟以前的常數完全相同。
## 用 Float64 是為了跟原本的常數（2.4、3.2、0.035…）逐位元相同，預設戰鬥的亂數結果不變；C++ 也用 double
var _l_range := PackedFloat64Array()        # 射程（弓 42）
var _l_shot_min := PackedFloat64Array()     # 放箭間隔（弓 2.4～3.2，已乘遠程熟練度）
var _l_shot_max := PackedFloat64Array()
var _l_shot_anim := PackedFloat64Array()    # 出手動作秒數（弓 0.6；弩含上弦）
var _l_pdmg := PackedFloat64Array()         # 投射物傷害倍率（乘進 arrow_mult）
var _l_pierce := PackedFloat64Array()       # 穿甲：打到有盔甲的人時盔甲減傷 × (1 − pierce)
## 雙手武器重新定位（2026-12-14）：近戰破甲、對「正在衝鋒」騎兵的加成（見 WeaponDefs 的 armor_pierce、vs_charge、charge_stop）
## 穿隙爆擊（2026-12-24 Leo）：細小、細長的武器鑽進盔甲縫隙。沒被盾擋下的一擊有這個機率爆擊：
## 傷害 = 基礎傷害 × CRIT_MULT，不算盔甲、也不再算破甲；打在馬身上不算爆擊。被打的是玩家或主將時倍率用 CRIT_MULT_LORD。
## 不看部位、方向、是否正在交戰。機率寫在 WeaponDefs（近戰 crit、投射物 pcrit），C++ 同一套
const CRIT_MULT := 2.5
const CRIT_MULT_LORD := 1.5
var _l_crit := PackedFloat64Array()         # 近戰爆擊率（0 = 沒有，也不擲亂數）
var _l_pcrit := PackedFloat64Array()        # 投射物爆擊率
var _l_mpierce := PackedFloat64Array()      # 近戰破甲：這把近戰武器打到有盔甲的人時，盔甲減傷 × (1 − 這個)（雙手斧的重擊）
var _l_vs_charge := PackedFloat64Array()    # 近戰砍中正朝自己衝鋒的騎兵：傷害 × 這個（陌刀；1 = 沒有）
var _l_charge_stop := PackedFloat64Array()  # 近戰砍中正朝自己衝鋒的騎兵：馬速剩這麼多（陌刀；1 = 不影響）
var _l_move_spread := PackedFloat64Array()  # 騎射：全速時多出來的散布比例（騎兵＋弓才有；2026-12-23，CharacterStats.move_spread_extra）
var _l_cav_pierce := PackedFloat64Array()   # 近戰打騎兵的破甲（長戟的槍尖；和 armor_pierce 取大的）
var _l_spread := PackedFloat64Array()       # 散布（每公尺距離）
var _l_ammo := PackedInt32Array()           # 彈藥數（0 = 不限）；丟了幾支記在 engage_t（遠程兵不用那個欄位）
var _l_foot_bow := PackedInt32Array()       # 騎射手自己下馬後拿弓步戰的配置（-1 = 沒有）
var _l_spent := PackedInt32Array()          # 彈藥用完換成的配置（-1 = 沒有）
var _l_pshield := PackedFloat64Array()      # 投射物打在盾上的破盾係數
var _l_alt := PackedInt32Array()            # 騎槍 ⇄ 近戰武器（同一個人；-1 = 沒有）：見 _lance_swap
var _l_proj := PackedByteArray()            # 畫面：0 箭、1 弩矢、2 投矛、3 投擲斧
var _l_spd := PackedFloat64Array()          # 速度倍率（騎的馬；步行 1.0）
var _l_tags := PackedInt32Array()           # AI 行為標籤（Tag 位元）
## AI 行為標籤（兵種樹的兵種寫在 tags；見 TroopTree.TAGS）
enum Tag { ANTI_ARMOR = 1, AVOID_SPEARS = 2, SKIRMISH = 4, AGGRESSIVE = 8, THROW = 16, SHIELD_ADVANCE = 32, JAVELIN = 64, HORSE_ARCHER = 128, ASSAULT = 256 }   # HORSE_ARCHER：騎兵拿弓（看配置自動加上）   # JAVELIN：投矛兵（不是寫在 tags，看投射物）   # THROW：配置帶投擲武器（不是寫在 tags，看 throw_id）
const TAG_IDS := {"anti_armor": Tag.ANTI_ARMOR, "avoid_spears": Tag.AVOID_SPEARS, "skirmish": Tag.SKIRMISH, "aggressive": Tag.AGGRESSIVE, "shield_advance": Tag.SHIELD_ADVANCE, "assault": Tag.ASSAULT}
## 弩兵挑目標偏好重甲：距離平方 × (ARMOR_PREF_BASE + (1 − ARMOR_PREF_BASE) × 受傷倍率)，盔甲越重看起來越近
const ARMOR_PREF_BASE := 0.35
var _range_max := 42.0                      # 所有遠程配置裡最遠的射程（找目標半徑）
var _l_axe := PackedByteArray()             # 畫面：投擲斧的外型（ThrowingAxeRenderer；0 = 不是投擲斧）
var _axe_any := false                       # 這場有沒有人帶投擲斧
var _proj_any := false                      # 這場有沒有弩矢、投矛（畫面要不要算投射物大小）
var n_ammo_out := PackedInt32Array([0, 0])  # 統計：[陣營] 彈藥用完換近戰的人數
var _couch_on := false                        # 這場有沒有平舉騎槍衝刺（野戰、沒加 --no-couch）
var _couch_any := false                       # 有沒有任何配置能平舉（沒有就整段跳過）
var couch_ready := PackedFloat32Array()       # 每個士兵下一次能平舉的戰鬥時間（只有 GDScript 用，不進 C++）
var alt_t := PackedFloat32Array()             # 騎槍 ⇄ 近戰武器：換武器的條件連續成立了幾秒（見 _lance_swap）
var n_lance_swap := [0, 0]                      # 統計：每方騎士換了幾次武器（騎槍 → 近戰）
var n_lance_back := [0, 0]                      # 統計：近戰 → 換回騎槍
var _alt_any := false                           # 有沒有人帶著騎槍＋近戰武器（沒有就整段跳過）
var couch_t := PackedFloat32Array()           # 每個士兵連續奔馳（超過 COUCH_SPEED）了幾秒
var cmom := PackedFloat32Array()              # 衝鋒動能 0～1（見 MOM_*；只有野戰騎兵會變）
## 現在槍放平、隨時能刺的騎兵（士兵編號 → true）。只給畫面用（畫平舉騎槍的姿勢），每次 _couch_pass 重建
var couch_vis: Dictionary = {}
var _couch_rng := RandomNumberGenerator.new() # 刺中騎兵時打在馬或騎士身上（不動 rng，士兵之間的其他結果不變）
## 平舉騎槍統計：[陣營]（攻擊方）刺中次數、刺死人數；[陣營]（被刺方）被刺穿的盾、撐住的次數
var n_couch_hits := PackedInt32Array([0, 0])
var n_couch_kills := PackedInt32Array([0, 0])
var n_couch_broken := PackedInt32Array([0, 0])
var n_couch_held := PackedInt32Array([0, 0])
var n_couch_dmg := PackedFloat32Array([0.0, 0.0])
var _shields_on := false                    # 這場有沒有盾牌耐久（野戰、沒加 --no-shield-hp）
var shield_hp := PackedFloat32Array()       # 每個士兵的盾牌耐久：> 0 還在、0 沒有盾或已經破了、-1 不算耐久（攻城戰、--no-shield-hp）
var n_shield_broken := PackedInt32Array([0, 0])   # 統計：[陣營] 被打破的盾
var n_charge_broken := PackedInt32Array([0, 0])   # 統計：[陣營] 被騎兵衝撞撞破的盾（n_shield_broken 也算在內）
var n_shield_blocks := PackedInt32Array([0, 0])   # 統計：[陣營] 用盾擋下的攻擊（近戰＋箭＋玩家；只在段末事件裡算不到的 C++ 段落不算）
var _horses_on := false                     # 這場有沒有馬匹獨立血量（野戰、沒加 --no-horse-hp）
## 落馬統計：[陣營] 馬被打死的次數；落馬後又陣亡的騎士
var n_horse_dead := PackedInt32Array([0, 0])
var n_dismount_dead := PackedInt32Array([0, 0])
## 空馬（Phase 5 前半）：騎士先陣亡時馬留在戰場上遊蕩，落馬的騎兵可以重新騎上去（見 LooseHorses）
var loose: LooseHorses = null
var _lo_mount := {}                         # 落馬的士兵 → 原本騎馬時的配置（重新上馬時換回來）
var _mix_n := {}                            # 每人隨機配武器：每方每種兵種已經發到第幾個（UnitDefs 的 mix 表）
var lo_troop := PackedInt32Array()      # 編成列的配置＝兵種（每人隨機配武器之前；戰果 BattleResult 用）
var fled := PackedByteArray()           # 1 = 潰散逃離戰場（state 也是 DEAD，但不是陣亡；戰果用）
var lo_spawn := PackedInt32Array()      # 開戰時的配置（換成落馬、破盾、丟完的配置後還是記原本的兵種；統計用）
var _hit_from := -1                     # 最近一次傷害是誰打的（士兵編號，-1 = 玩家或其他）；只有 GDScript 版記，--death-stats 用
var ds_rec := []                        # --death-stats：每個陣亡者 [陣營, 兵種, 位置, 階段, 死因, 兇手兵種, 時間]
var ds_proj := {}                       # --death-stats：投射物 [陣營:類別] → [發射, 命中, 被盾擋, 傷害]
var _ds_last_shot := {}                 # --death-stats：士兵 → 最後一次射出／投出的時間
var _ds_first_strike := {}              # --death-stats：士兵 → 第一次近戰出手的時間
var _ds_wall_t := -1.0                  # --death-stats：攻方第一個人登上牆頂的時間
## --death-stats 攻城槌：[頂棚擋下, 推槌兵被投射物命中, 其中被盾擋, 撞門次數, 抵達城門時間, 推槌兵全滅時間, 城門破時間]
var ds_ram := [0, 0, 0, 0, -1.0, -1.0, -1.0]
var ds_t_arrows := 0                    # 整場箭矢運算累計微秒（效能對照用）
var _led_horse := {}                        # 自己下馬（玩家下令或電腦 AI）的騎兵 → [馬的血量, 生命換算係數]；馬由後方牽著，下令上馬時換回
var n_vol_dismount := PackedInt32Array([0, 0])   # 自己下馬的人次（統計）
var _sq_cav_lo := {}                        # 整隊落馬改成步兵隊的小隊 → 原本的騎兵配置（有人重新上馬時換回騎兵隊）
const REMOUNT_TIME := LooseHorses.REMOUNT_TIME
var _dismounted_dirty := false              # 有人落馬換了配置：畫面要重新分配士兵圖集（_process 裡做一次）
## 只給畫面用：正在播技能動作的士兵（電腦主將）→ [動作名 &"warcry"／&"slam", 開始的 battle_time]。不影響戰鬥
var skill_anim := {}
var _set_max_reach := 0.0                   # 所有配置裡最長的槍尖距離（找截停者的搜尋半徑）
var _pl_set_done := false                   # 這一輪移動已經有人刺中玩家的馬（一輪最多一次）

# ---- 戰鬥統計（結算畫面） ----
## 擊殺來源
enum Src { MELEE, ARROW, CHARGE, PLAYER }
const SRC_NAMES := ["近戰", "弓箭", "騎兵衝撞", "玩家"]
## [陣營 * 4 + 兵種]：開場人數、陣亡人數
var stat_start := PackedInt32Array()
var stat_dead := PackedInt32Array()
## [陣營 * 4 + 來源]：這一方用哪種方式擊殺了多少敵人
var stat_kill_src := PackedInt32Array()
## 每一方的 AI 指揮官設定（BattleSetup.AiMode）；ai_team[t] = false 表示由玩家指揮
var ai_team := [false, true]
## 在沒有城牆的據點裡打（村莊戰）才有：佈陣與電腦指揮（BattleTownAI）、繞房子（TownNav）；其他戰鬥是 null
var town: BattleTownAI = null
## 士氣與潰散（scripts/battle/battle_morale.gd）：只在用戰鬥設定開的野戰、而且設定有開時才有，否則是 null
var morale: BattleMorale = null
## 陣型完整性（scripts/battle/battle_formation.gd）：只在用戰鬥設定開的野戰、而且設定有開時才有，否則是 null
var formation: BattleFormation = null
## 指揮官的角色技能與靈氣（scripts/battle/battle_skills.gd）：只在野戰、BattleSetup.commanders 有開才有，否則是 null
var skills: BattleSkills = null
## 英雄戰鬥風格（scripts/battle/battle_hero_ai.gd）：有任一方主將設了風格才建立；null = 跟改版前完全一樣
var hero_ai: BattleHeroAI = null
## 戰象玩法（battle_elephants.gd）：場上有戰象的野戰才建立，沒有就是 null、戰鬥結果跟以前逐值相同
var elephants: BattleElephants = null
## 帶好幾種武器、依戰況自己換的兵種（battle_weapon_sets.gd）：場上有才建立
var weapon_sets: BattleWeaponSets = null
## 攻城戰的投擲斧（battle_siege_throw.gd）：有帶投擲武器的步兵才建立
var siege_throw: BattleSiegeThrow = null
var ai_mode := [BattleSetup.AiMode.HOLD, BattleSetup.AiMode.NORMAL]
var _ai_charged := [false, false]
var _ai_stood := [false, false]       # 堅守模式：已經下過堅守命令
var _st_adv := [false, false]         # 堅守模式：正在保持隊形推進
var _st_retreats := [0, 0]            # 堅守模式：已經撤退幾次
var _st_retreat_t := [-99.0, -99.0]   # 堅守模式：上次撤退的時間
const STAND_ADV_RATIO := 1.3          # 我方步兵戰力 ≥ 敵方步兵＋騎兵 × 這個 → 主動推進
const STAND_RETREAT_RATIO := 0.5      # 全軍戰力 < 敵方 × 這個 → 保持隊形後退
const STAND_RETREAT_STEP := 20.0
const STAND_RETREAT_MAX := 2
const STAND_CAV_NEAR := 35.0          # 敵騎兵隊進到步兵隊這麼近 → 推進中的停下守住
const STAND_CONTACT := 4.0            # 小隊離最近敵隊（扣掉散開半徑）這麼近 → 整隊攻擊那一隊（見 _st_engage）
const STAND_CONTACT_NEXT := 10.0      # 推進中打完一隊：下一隊在這麼近就直接接著打（不先停下列隊）
const STAND_ARC_STOP := 30.0          # 推進時弓兵停在離最近的敵隊這麼遠放箭
const STAND_REENGAGE := 8.0           # 接戰後敵人退到這麼遠 → 繼續推進
## 電腦指揮官（一般打法）每隊騎兵的任務（CavTask）、目標敵隊、繞側翼集合點、開始時間；只在 GDScript 小隊層用，C++ 只看到命令
var _cav_task := PackedByteArray()
var _cav_tgt := PackedInt32Array()
var _cav_wp := PackedVector3Array()
var _cav_t0 := PackedFloat32Array()
var _ai_stand_t := [-1.0, -1.0]         # 推進完、開始站定對射的時間
var _ai_inf_t := [-1.0, -1.0]           # 步兵衝鋒的時間
var _ai_contact_t := [-1.0, -1.0]       # 步兵第一次貼上敵步兵／弓兵的時間
var _ai_timer := [0.0, 0.75]
## 命令列 --ai-legacy=0|1|both：那一方改用舊版電腦指揮（推進到 52 m、步騎一起衝），做新舊對照用
var _ai_legacy := [false, false]
## 命令列 --ai-forms-off=0|1|both：那一方的電腦指揮官不用盾牆／楔形（同 PR 33 以前），做新舊對照用
var _ai_noform := [false, false]
## 突擊步兵：跟著哪一隊前排（-1 = 沒在跟）、開始跟的時間、前排接敵的時間（-1 = 還沒）
var _as_lead := PackedInt32Array()
var _as_t0 := PackedFloat32Array()
var _as_hit := PackedFloat32Array()
var _as_timer := 0.0
var _as_go := [false, false]    # 剛下了推進或步兵衝鋒令，等命令生效後挑前排
## 電腦指揮官排的盾牆（AiWall）、最後一次看到威脅的時間、擋騎兵時面向的敵騎隊；只在 GDScript 小隊層用
var _ai_wall := PackedByteArray()
var _ai_wall_t := PackedFloat32Array()
var _ai_wall_cav := PackedInt32Array()
## 開戰站位（BattleDeploy，2026-12-27）：[陣營]，null = 舊站位；每隊的角色與預備隊狀態（0 不是、1 等著、2 已投入）
var deploy: Array = [null, null]
var squad_dep := PackedByteArray()
var _rsv := PackedByteArray()
var _rsv_delay := [RSV_DELAY, RSV_DELAY]
var _ai_log := OS.get_cmdline_user_args().has("--ai-log")    # 命令列加 --ai-log：印出電腦指揮官的每個決定
## 野戰時間上限（秒，0 = 不限）；時間到以剩餘人數判勝負，相同算平手（winner = 2）
var time_limit := 0.0
## 雙方開戰時的陣線距離（spawn_from_setup 依弓兵射程與地圖大小決定）與各方後方位置
var deploy_gap := 36.0
var rear_x := [-30.0, 30.0]

# --- 軍隊 ---
var alive_count := PackedInt32Array([0, 0])
var kills := PackedInt32Array([0, 0])
## 人物成長：兩方全軍這一場的擊殺經驗（看被殺士兵階級，CharacterStats.kill_xp），戰後 XP_POOL_SHARE 平分給參戰角色
var kill_xp_side := PackedFloat64Array([0.0, 0.0])
var command_queue: Array[Dictionary] = []
var auto_charge_both := false           # 壓力測試：雙方都直接衝鋒
var immortal := false                   # 壓力測試選項：不死亡，維持固定負載
var battle_time := 0.0
var winner := -1
var _army_timer := 0.0
var _enemy_charged := false

# --- 外部參照 ---
var terrain: BattleTerrain
var player: PlayerController            # 可為 null（壓力測試）
var renderer: SoldierRenderer
var rng := RandomNumberGenerator.new()
var _player_rng := RandomNumberGenerator.new()   # 玩家出手被盾擋下的機率用（不動 rng，士兵之間的結果不變）

# --- 攻城戰（siege == null 時是一般野戰，以下都不作用）---
var siege: SiegeMap = null
var siege_attacker := 1                 # 攻方陣營；守方 = 1 - siege_attacker
var siege_start_delay := 6.0            # 開局幾秒後攻方開始進攻
var siege_time_limit := 600.0           # 時間到攻方還沒打下來 → 守方勝
var siege_started := false
var _spent_go := {}                     # 守方箭用完、正在過去打城內敵人的小隊（_siege_spent_defenders）
var sortie := false                     # 守方出城追擊（攻方快死光時）
# 僵持（_siege_stall_check）：開打以後 SIEGE_STALL_T 秒沒有人陣亡 → 開到打完。平常的攻城戰碰不到，結果不變
const SIEGE_STALL_T := 30.0
const STALL_REACH := 0.35               # 隔著梯頂女兒牆打：貼不近，改成探身就砍（揮砍本來就搆得到武器距離 ＋0.4）
const STALL_LADDER_DY := 2.6            # 同一道梯子上迎面碰到：間距 LADDER_GAP 時高低差超過平常的 1.7／1.8 公尺，誰都打不到誰
var siege_stall := false
var _stall_alive := -1
var _stall_t := 0.0
var _player_led := false                # 玩家下過命令
var _gate_event_done := false
var _siege_start_counts := PackedInt32Array([0, 0])

# --- 空間網格（每步重建的串列頭/next 表）---
var _grid_w := 0
var _grid_origin := 0.0
var _cell_head := PackedInt32Array()
var _cell_next := PackedInt32Array()

# --- 效能量測（微秒）---
var t_grid := 0
var t_think := 0
var t_move := 0
var t_arrows := 0
var t_total := 0
var t_render := 0
## C++ 戰場運算引擎（BattleSim，見 gdextension/）。目前負責士兵畫面資料；null = 用 GDScript 參考版
var native: Object = null
var think_calls := 0


func setup(p_terrain: BattleTerrain, p_player: PlayerController) -> void:
	_mom_args()
	terrain = p_terrain
	player = p_player
	rng.seed = GameConfig.battle_seed
	_player_rng.seed = GameConfig.battle_seed + 7919
	_grid_origin = -terrain.half_extent()
	_grid_w = int(ceil(terrain.size_m / cell_size)) + 1
	_cell_head.resize(_grid_w * _grid_w)
	_build_loadout_tables()


func _build_loadout_tables() -> void:
	_near_r = NEAR_THREAT if (GameConfig.reactions_enabled and GameConfig.near_threat_enabled) else 0.0
	var n := UnitDefs.count()
	# Packed 陣列是值型別，要逐一 resize（放進陣列迴圈 resize 的是複本）
	_l_reach.resize(n); _l_dmg_min.resize(n); _l_dmg_max.resize(n); _l_cd_min.resize(n); _l_cd_max.resize(n)
	_l_cos_half.resize(n); _l_acc.resize(n); _l_block.resize(n); _l_arrow.resize(n); _l_min_d.resize(n)
	_l_close.resize(n); _l_knock.resize(n); _l_vs_cav.resize(n); _l_charge.resize(n)
	_l_shield.resize(n); _l_g_arrow.resize(n); _l_g_block.resize(n); _l_g_charge.resize(n)
	_l_max_t.resize(n)
	_l_backoff.resize(n)
	_l_set.resize(n)
	_l_set_reach.resize(n); _l_set_base.resize(n); _l_set_slow.resize(n)
	_set_max_reach = 0.0
	_l_armor.resize(n)
	_l_side.resize(n)
	_l_horse_armor.resize(n)
	_l_dismount.resize(n)
	_l_foot_bow.resize(n)
	_l_broken.resize(n); _l_shield_hp.resize(n); _l_shield_dmg.resize(n); _l_break_dmg.resize(n); _l_break_react.resize(n)
	_l_charge_shield.resize(n); _l_charge_break.resize(n)
	_l_couch_dmg.resize(n); _l_couch_spd.resize(n); _l_couch_shield.resize(n); _l_couch_break.resize(n)
	_l_range.resize(n); _l_shot_min.resize(n); _l_shot_max.resize(n); _l_shot_anim.resize(n); _l_pdmg.resize(n)
	_l_mpierce.resize(n); _l_vs_charge.resize(n); _l_charge_stop.resize(n); _l_cav_pierce.resize(n); _l_move_spread.resize(n)
	_l_crit.resize(n); _l_pcrit.resize(n)
	_l_pierce.resize(n); _l_spread.resize(n); _l_ammo.resize(n); _l_spent.resize(n); _l_pshield.resize(n); _l_proj.resize(n); _l_axe.resize(n)
	_l_spd.resize(n); _l_tags.resize(n); _l_alt.resize(n)
	_range_max = ARCHER_RANGE
	_couch_any = false
	for k in n:
		var d := UnitDefs.get_def(k)
		# 武器熟練度（兵種表，依武器分單手／雙手／長桿）：只加快出手；熟練度 0 時倍率剛好 1.0
		# 近戰用哪把武器：弓兵是副武器（短刀算單手）
		var mw := WeaponDefs.by_id(d["weapon_id"])
		if mw["kind"] == "bow" and d["sidearm_id"] != "":
			mw = WeaponDefs.by_id(d["sidearm_id"])
		# 熟練度跟著配置走：手寫配置 = 兵種表（全 0），升級樹的兵種依階級（TroopTree）
		var pm := CharacterStats.prof_time_mult(float(d["prof"].get(CharacterStats.weapon_class(mw), 0)))
		_l_reach[k] = d["reach"]
		_l_dmg_min[k] = d["dmg_min"]
		_l_dmg_max[k] = d["dmg_max"]
		_l_cd_min[k] = d["cd_min"] * pm
		_l_cd_max[k] = d["cd_max"] * pm
		_l_cos_half[k] = cos(deg_to_rad(float(d["arc_deg"]) * 0.5))
		_l_max_t[k] = d["max_targets"]
		_l_acc[k] = d["accuracy"]
		_l_block[k] = d["block"]
		_l_arrow[k] = d["arrow_mult"]
		_l_min_d[k] = d["min_dist"]
		_l_close[k] = d["close_mult"]
		_l_backoff[k] = 1 if d["backoff"] else 0
		_l_knock[k] = d["knock"]
		_l_vs_cav[k] = d["vs_cavalry"]
		_l_charge[k] = d["charge_mult"]
		_l_shield[k] = 1 if d["shield"] else 0
		_l_g_arrow[k] = d["guard_arrow"]
		_l_g_block[k] = d["guard_block"]
		_l_g_charge[k] = d["guard_charge"]
		_l_armor[k] = 1.0 - float(d["armor_reduce"])
		# 騎射手（騎兵拿弓）不拔副武器：敵人靠近一律騎開（被困住才挨打），箭用完才換成拿劍的騎兵
		_l_side[k] = 1 if (GameConfig.reactions_enabled and d["sidearm_id"] != "" and WeaponDefs.by_id(d["weapon_id"])["kind"] == "bow" \
				and int(d["unit"]) != UnitType.CAVALRY) else 0
		var can_set: bool = GameConfig.spear_set_enabled and float(d["set_spear"]) > 0.0 and float(d["reach"]) >= SET_MIN_REACH
		_l_set[k] = d["set_spear"] if can_set else 0.0
		_l_set_reach[k] = d["reach"] if can_set else 0.0
		_l_set_base[k] = (float(d["dmg_min"]) + float(d["dmg_max"])) * 0.5
		_l_set_slow[k] = d["set_slow"]
		var hd: Dictionary = TroopDefs.HORSES.get(d["horse"], {})
		_l_horse_armor[k] = 1.0 - float(hd.get("armor_reduce", 0.0))
		_l_dismount[k] = d["dismount"]
		_l_foot_bow[k] = d["foot_bow"]
		_l_broken[k] = d["broken"]
		_l_shield_hp[k] = d["shield_hp"]
		_l_shield_dmg[k] = d["shield_dmg"]
		_l_break_dmg[k] = d["break_dmg"]
		_l_break_react[k] = break_react_id(d["break_react"])
		_l_charge_shield[k] = d["charge_shield"]
		_l_charge_break[k] = d["charge_break"]
		_l_couch_dmg[k] = d["couch_dmg"]
		_l_couch_spd[k] = d["couch_per_speed"]
		_l_couch_shield[k] = d["couch_shield"]
		_l_couch_break[k] = d["couch_break"]
		if float(d["couch_dmg"]) > 0.0:
			_couch_any = true
		# 遠程：放箭／投擲間隔吃那把遠程武器的熟練度（弓、弩、投矛看主武器；近戰兵帶的投擲斧看投擲武器，2026-12-18）。
		# 熟練度 0 時倍率剛好 1.0，原本的弓不變；跟近戰一樣只縮短間隔，出手動作不變（弩的裝填動作另外在 UnitDefs 乘）
		var rw := WeaponDefs.by_id(d["throw_id"]) if str(d["throw_id"]) != "" else WeaponDefs.by_id(d["weapon_id"])
		var rpm := CharacterStats.prof_time_mult(float(d["prof"].get(CharacterStats.weapon_class(rw), 0))) if rw["kind"] == "bow" else 1.0
		_l_range[k] = float(d["range"])
		_l_shot_min[k] = float(d["shot_cd_min"]) * rpm
		_l_shot_max[k] = float(d["shot_cd_max"]) * rpm
		_l_shot_anim[k] = float(d["shot_anim"])
		_l_pdmg[k] = float(d["proj_dmg"])
		_l_pierce[k] = float(d["pierce"])
		_l_mpierce[k] = float(d["armor_pierce"])
		_l_crit[k] = float(d["crit"])
		_l_pcrit[k] = float(d["pcrit"])
		_l_vs_charge[k] = float(d["vs_charge"])
		_l_charge_stop[k] = float(d["charge_stop"])
		_l_cav_pierce[k] = float(d["cav_pierce"])
		_l_move_spread[k] = float(d["move_spread"])
		_l_spread[k] = float(d["spread"])
		_l_ammo[k] = int(d["ammo"])
		_l_spent[k] = int(d["spent"])
		_l_pshield[k] = float(d["proj_shield"]) if float(d["proj_shield"]) >= 0.0 else ARROW_SHIELD_DMG
		_l_proj[k] = {"arrow": 0, "bolt": 1, "javelin": 2, "axe": 3}.get(str(d["proj"]), 0)
		_l_axe[k] = int(d["axe_art"])
		_l_spd[k] = float(TroopDefs.HORSES.get(d["horse"], {}).get("speed", 1.0)) if int(d["unit"]) == UnitType.CAVALRY else 1.0
		# 步法（步行）、騎術（騎馬）技能：手寫配置 1.0（值不變）
		if float(d["spd_mult"]) != 1.0:
			_l_spd[k] *= float(d["spd_mult"])
		# 雪地適應（2026-12-16 C 國，兵種資料的 snow 欄位）：雪地戰場才生效。先抵消雪地的全軍減速（步 0.88／騎 0.80），
		# 再乘上移動、近戰出手間隔、放箭間隔倍率。寫在配置（資料），AI 不知道誰是 C 國
		var sn: Dictionary = d["snow"]
		if terrain != null:
			# 移動（開戰時算一次，戰鬥中不多算）。優先順序：雪地時坐騎的雪地加成（鹿，2026-12-18 Leo：看坐騎不看騎手）
			# → 雪地時兵種的雪地加成（雪熊、雪境射手：snow 有 move）→ 國家 × 地形表（terrain_speed，依兵種原屬國家）→ 地形預設
			var snow := terrain.terrain_type == BattleTerrain.Type.SNOW
			var cav := int(d["unit"]) == UnitType.CAVALRY
			var gs: float = terrain.cav_ground_speed if cav else terrain.ground_speed
			var mount_snow := float(TroopDefs.HORSES.get(d["horse"], {}).get("snow_move", 0.0)) if cav and snow else 0.0
			var ts: Dictionary = (d["terrain_speed"] as Dictionary).get(terrain.type_key(), {})
			if gs > 0.0:
				if mount_snow > 0.0:
					_l_spd[k] *= mount_snow / gs
				elif snow and sn.has("move"):
					_l_spd[k] *= float(sn["move"]) / gs
				elif not ts.is_empty():
					_l_spd[k] *= float(ts.get("cav" if cav else "foot", gs)) / gs
		if terrain != null and terrain.terrain_type == BattleTerrain.Type.SNOW:
			_l_cd_min[k] *= float(sn.get("atk", 1.0))
			_l_cd_max[k] *= float(sn.get("atk", 1.0))
			_l_shot_min[k] *= float(sn.get("shot", 1.0))
			_l_shot_max[k] *= float(sn.get("shot", 1.0))
		_l_alt[k] = int(d["alt"])
		var tg_bits := 0
		for tname in d["tags"]:
			tg_bits |= int(TAG_IDS.get(str(tname), 0))
		if str(d["throw_id"]) != "":
			tg_bits |= Tag.THROW
		if int(d["unit"]) == UnitType.ARCHER and str(d["proj"]) == "javelin":
			tg_bits |= Tag.JAVELIN
		if int(d["unit"]) == UnitType.CAVALRY and WeaponDefs.by_id(d["weapon_id"])["kind"] == "bow":
			tg_bits |= Tag.HORSE_ARCHER
		_l_tags[k] = tg_bits
		if int(d["unit"]) == UnitType.ARCHER or (tg_bits & Tag.HORSE_ARCHER) != 0:
			_range_max = maxf(_range_max, float(d["range"]))
		if can_set:
			_set_max_reach = maxf(_set_max_reach, float(d["reach"]))


## WeaponDefs 的 break_react 字串 → BreakReact
static func break_react_id(r: String) -> int:
	match r:
		"none":
			return BreakReact.NONE
		"heavy":
			return BreakReact.HEAVY
		"blunt":
			return BreakReact.BLUNT
	return BreakReact.LIGHT


## 小隊旗、主將旗、敵我標記（只有畫面，第一次畫的時候建立）
var waves: BattleWaves = null             # 分批進場（人數超過場上上限時才有）
var flags: BattleFlags = null


var parade: TroopParade = null          # 兵種閱兵場才有


func set_renderer(r: SoldierRenderer) -> void:
	if renderer:
		renderer.queue_free()
	renderer = r
	add_child(renderer)
	renderer.setup(self)


# ---------------------------------------------------------------------------
# 生成
# ---------------------------------------------------------------------------
## 雙方各 per_team 人，以 squad_size 人為一隊。
## 編成：步兵小隊在前排、弓兵小隊在步兵後方、騎兵小隊在兩翼。
func spawn_armies(per_team: int, center := Vector3.ZERO, gap := 36.0) -> void:
	_clear()
	_reset_arrows()
	for t in 2:
		var sign_x := -1.0 if t == 0 else 1.0
		var fwd := Vector3(-sign_x, 0, 0)
		var n_squads := int(ceil(float(per_team) / squad_size))
		var n_cav := roundi(n_squads * cavalry_ratio)
		var n_arc := roundi(n_squads * archer_ratio)
		if n_squads >= 4:
			n_cav = maxi(n_cav, 1)
		if n_squads >= 3:
			n_arc = maxi(n_arc, 1)
		var n_inf := maxi(n_squads - n_cav - n_arc, 1)
		n_arc = mini(n_arc, n_squads - n_inf)
		n_cav = n_squads - n_inf - n_arc
		var types: Array[int] = []
		for k in n_inf:
			types.append(UnitType.INFANTRY)
		for k in n_arc:
			types.append(UnitType.ARCHER)
		for k in n_cav:
			types.append(UnitType.CAVALRY)
		var remaining := per_team
		var inf_cols := mini(n_inf, 6)
		var line_w := inf_cols * 9.5
		var idx := {UnitType.INFANTRY: 0, UnitType.ARCHER: 0, UnitType.CAVALRY: 0}
		for s_i in types.size():
			var ut: int = types[s_i]
			var k: int = idx[ut]
			idx[ut] = k + 1
			var depth := 0.0
			var lateral := 0.0
			match ut:
				UnitType.INFANTRY:
					lateral = (k % inf_cols - (inf_cols - 1) * 0.5) * 9.5
					depth = (k / inf_cols) * 5.0
				UnitType.ARCHER:
					var ac := mini(n_arc, 6)
					lateral = (k % ac - (ac - 1) * 0.5) * 9.5
					depth = ceil(float(n_inf) / inf_cols) * 5.0 + 3.0 + (k / ac) * 5.0
				UnitType.CAVALRY:
					var side := -1.0 if k % 2 == 0 else 1.0
					lateral = side * (line_w * 0.5 + 8.0 + (k / 2) * 13.0)
					depth = 2.0
			var anchor := center + Vector3(sign_x * (gap * 0.5 + depth), 0, lateral)
			var sq := _add_squad(t, anchor, fwd, ut)
			var members := mini(squad_size, remaining)
			remaining -= members
			for m in members:
				_add_soldier(t, sq, m)
	_init_offsets()
	if renderer:
		renderer.setup(self)


## 開局先算好群組排列位移（「跟隨我」要用）
func _init_offsets() -> void:
	for t in 2:
		_arrange(_select(t, MASK_ALL))


## 依戰鬥設定生成雙方部隊（初始選單用）。每一列編成依 squad_size 切成小隊：
## 步兵小隊排成前排（最多 6 隊一排）、弓兵在步兵後方、騎兵在兩翼。
## 雙方陣線距離 = 弓兵射程＋接近緩衝（地圖越大緩衝越長），開局不會直接落在射程內。
func spawn_from_setup(st: BattleSetup) -> void:
	_clear()
	_reset_arrows()
	var size := terrain.size_m
	# 雙方陣線距離 = 弓兵射程 + 緩衝；特大地圖（640 m）拉到約 180 m，開戰前有推進與調動的時間
	var buffer := 20.0 if size <= 160 else (28.0 if size <= 240 else (38.0 if size <= 320 else 138.0))
	deploy_gap = ARCHER_RANGE + buffer
	ai_team = [st.player_side != 0, st.player_side != 1]
	ai_mode = st.ai_mode.duplicate()
	time_limit = st.time_limit
	var skip_row := st.player_slot_row()
	var lim := terrain.half_extent() - 10.0
	if town == null:
		_deploy_setup(st)
	for t in 2:
		var sign_x := -1.0 if t == 0 else 1.0
		var fwd := Vector3(-sign_x, 0, 0)
		var groups := [[], [], []]           # 步兵、弓兵、騎兵：每項 [配置, 人數]
		var rows: Array = BattleElephants.cap_rows(st.armies[t])      # 戰象每 100 人最多 1 頭
		for k in rows.size():
			var n := int(rows[k]["count"])
			if t == st.player_side and k == skip_row:
				n -= 1
			var u := clampi(int(rows[k]["unit"]), 0, 2)
			# 街道戰帶進來的人直接指定配置（落馬的騎兵、守城的劍盾兵不在編成選單裡）
			var l: int = rows[k]["lo"] if rows[k].has("lo") else UnitDefs.resolve(str(rows[k]["loadout"]), u)
			while n > 0:
				var m := mini(n, squad_size)
				groups[u].append([l, m])
				n -= m
		if deploy[t] != null:
			_spawn_deployed(t, groups, fwd, lim)
			continue
		var n_inf: int = groups[0].size()
		var n_arc: int = groups[1].size()
		var inf_cols := clampi(n_inf, 1, 6)
		var arc_cols := clampi(n_arc, 1, 6)
		var line_w: float = maxf(inf_cols if n_inf > 0 else arc_cols, 1) * 9.5
		var inf_depth: float = ceil(float(n_inf) / inf_cols) * 5.0 if n_inf > 0 else 0.0
		var max_depth := 0.0
		var walk_n := [n_inf, n_arc, 0]      # 街道戰下馬的騎兵：接在步兵、弓兵後面排第幾隊
		for u in 3:
			var list: Array = groups[u]
			for k in list.size():
				var depth := 0.0
				var lateral := 0.0
				match u:
					0:
						lateral = (k % inf_cols - (inf_cols - 1) * 0.5) * 9.5
						depth = (k / inf_cols) * 5.0
					1:
						var row_n := mini(arc_cols, n_arc - (k / arc_cols) * arc_cols)
						lateral = (k % arc_cols - (row_n - 1) * 0.5) * 9.5
						depth = inf_depth + (3.0 if n_inf > 0 else 0.0) + (k / arc_cols) * 5.0
					2:
						# 兩翼各最多 4 隊並排，再多就往後排
						var side := -1.0 if k % 2 == 0 else 1.0
						var w := k / 2
						lateral = side * (line_w * 0.5 + 8.0 + (w % 4) * 13.0)
						depth = 2.0 + (w / 4) * 8.0
				max_depth = maxf(max_depth, depth)
				var anchor := Vector3(sign_x * (deploy_gap * 0.5 + depth), 0, clampf(lateral, -lim, lim))
				anchor.x = clampf(anchor.x, -lim, lim)
				if town != null:
					# 街道戰的騎兵都下馬：騎射手排在弓兵後面；其他的攻方走步兵的路線、排在步兵後面，守方照舊在廣場旁邊待命
					var pu: int = u
					var pk := k
					if u == UnitType.CAVALRY and on_foot_battle():
						pu = UnitType.ARCHER if _l_foot_bow[int(list[k][0])] >= 0 else UnitType.INFANTRY if t == town.att else u
						pk = walk_n[pu]
						walk_n[pu] += 1
					var at := town.place(t, pu, pk)
					anchor = at[0]
					fwd = at[1]
				var sq := _add_squad(t, anchor, fwd, u, int(list[k][0]))
				for m in int(list[k][1]):
					_add_soldier(t, sq, m)
		rear_x[t] = clampf(sign_x * (deploy_gap * 0.5 + max_depth + 9.0), -lim, lim)
	if town != null and town.att == 1:
		rear_x = [rear_x[1], rear_x[0]]        # 街道戰玩家當守方：陣營 0 的後方在城裡那一頭
	if siege == null and town == null and BattleWaves.any(st):
		waves = BattleWaves.new()
		waves.spawn(self, st)
	_init_offsets()
	if town != null and town.carry != null:
		town.carry.apply(self)
		_cav_on_foot()
	if (st.morale or st.commanders) and siege == null:
		morale = BattleMorale.new(self, st.seed_value, st.morale)
		skills = BattleSkills.new(self, morale, st.commander, st.seed_value)
		if BattleHeroAI.any(st.hero_style):
			hero_ai = BattleHeroAI.new(self, st.hero_style)
		morale.start()
		if town != null and town.carry != null:
			town.carry.apply_morale(morale)
		skills.start()
		if hero_ai != null:
			hero_ai.start()
		if GameConfig.growth_enabled:
			# 電腦主將的人物成長：追蹤兩方主將打中誰（C++ 事件 13），戰鬥結束時結算（BattleLordGrowth）
			lord_growth = BattleLordGrowth.new(self)
			_track = lord_growth.start()
			lord_growth.apply_stats()
			if not lord_growth.active():
				lord_growth = null
	if st.formation and siege == null:
		formation = BattleFormation.new(self)
		formation.start()
	if siege == null and BattleElephants.any(self):
		elephants = BattleElephants.new(self)
		elephants.start()
	if town != null:
		town.start()
	_start_weapon_sets()
	if waves != null:
		waves.hide_all()
	if renderer:
		renderer.setup(self)


## 這場兩方用哪種站位（GameConfig.deploy_mode；命令列 --deploy、--deploy0、--deploy1 可以各自指定，做對照用）
func _deploy_setup(st: BattleSetup) -> void:
	var foes := [[], []]
	for t in 2:
		for r in BattleElephants.cap_rows(st.armies[t]):
			foes[t].append([r["lo"] if r.has("lo") else UnitDefs.resolve(str(r["loadout"]), clampi(int(r["unit"]), 0, 2)), int(r["count"])])
	for t in 2:
		var m := GameConfig.deploy_mode
		var one := GameConfig.deploy_one_wing
		for a in OS.get_cmdline_user_args():
			var v := a.get_slice("=", 1)
			if a.begins_with("--deploy=") or a.begins_with("--deploy%d=" % t):
				m = maxi(BattleDeploy.Mode.keys().find(v.to_upper()), 0)
			elif a.begins_with("--deploy-wing=") or a.begins_with("--deploy-wing%d=" % t):
				one = v == "one"
		if m == BattleDeploy.Mode.OLD:
			continue
		deploy[t] = BattleDeploy.new()
		deploy[t].setup(m, one, st.seed_value * 2 + t, foes[1 - t])
		_ai_note(t, deploy[t].note())


## 用 BattleDeploy 排好位置生成一方；groups = [步兵, 弓兵, 騎兵]，每項 [配置, 人數]
func _spawn_deployed(t: int, groups: Array, fwd: Vector3, lim: float) -> void:
	var items: Array = []
	for u in 3:
		for g in groups[u]:
			items.append({"i": items.size(), "u": u, "lo": int(g[0]), "n": int(g[1]), "role": BattleDeploy.role_of(int(g[0]))})
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--deploy-reserve%d=" % t):
			_rsv_delay[t] = float(a.get_slice("=", 1))
	if _rsv_delay[t] >= 0.0:
		BattleDeploy.pick_reserve(items)
	var off: Dictionary = deploy[t].layout(items, 9.5, 5.0, 13.0)
	var max_depth := 0.0
	for it in items:
		var o: Vector2 = off[it["i"]]
		max_depth = maxf(max_depth, o.y)
		var anchor := Vector3(-fwd.x * (deploy_gap * 0.5 + o.y), 0, clampf(fwd.x * o.x, -lim, lim))
		anchor.x = clampf(anchor.x, -lim, lim)
		var sq := _add_squad(t, anchor, fwd, it["u"], it["lo"])
		squad_dep[sq] = it["role"]
		_rsv[sq] = 1 if it["role"] == BattleDeploy.Role.RESERVE else 0
		for m in it["n"]:
			_add_soldier(t, sq, m)
		_ai_note(t, "隊%d %s %d 人 %s　右 %.0f 後 %.0f" % [sq, UnitDefs.get_def(it["lo"])["name"], it["n"], BattleDeploy.Role.keys()[it["role"]], o.x, o.y])   # i18n:off 開發者紀錄
	rear_x[t] = clampf(-fwd.x * (deploy_gap * 0.5 + max_depth + 9.0), -lim, lim)


## 兵種閱兵場（TroopParade）：全部是玩家那一方，站在原地不打、不下令
func spawn_parade(p: TroopParade) -> void:
	_clear()
	_reset_arrows()
	parade = p
	ai_team = [false, false]
	for g in p.groups:
		var tm := int(g.get("team", 0))
		var sq := _add_squad(tm, g["anchor"], TroopParade.FACE, g["unit"], g["loadout"])
		for m in g["count"]:
			_add_soldier(tm, sq, m)
		if g["count"] == 1:             # 只有一頭（一人）：站到名牌正下方（隊形的第一格在最邊邊）
			pos[count - 1].x = g["anchor"].x
			prev_pos[count - 1].x = g["anchor"].x
	_rebuild_grid()
	if renderer:
		renderer.setup(self)


func _reset_arrows() -> void:
	arrow_pos = PackedVector3Array()
	arrow_vel = PackedVector3Array()
	arrow_team = PackedByteArray()
	arrow_src = PackedInt32Array()
	arrow_state = PackedByteArray()
	arrow_life = PackedFloat32Array()
	arrow_mult = PackedFloat32Array()
	arrow_mult.resize(MAX_ARROWS)
	arrow_dmg = PackedFloat32Array()
	arrow_dmg.resize(MAX_ARROWS)
	arrow_pos.resize(MAX_ARROWS)
	arrow_vel.resize(MAX_ARROWS)
	arrow_team.resize(MAX_ARROWS)
	arrow_src.resize(MAX_ARROWS)
	arrow_state.resize(MAX_ARROWS)
	arrow_life.resize(MAX_ARROWS)
	_arrow_next = 0
	arrows_in_flight = 0


func _clear() -> void:
	parade = null
	lo_spawn = PackedInt32Array()
	lo_troop = PackedInt32Array()
	fled = PackedByteArray()
	_hit_from = -1
	ds_rec = []
	ds_proj = {}
	_ds_last_shot = {}
	_ds_first_strike = {}
	_ds_wall_t = -1.0
	ds_t_arrows = 0
	# 一場戰鬥一個 C++ 引擎實例（沒有 C++ 檔案或 --sim=gd 時是 null，全部走 GDScript）
	native = GameConfig.new_native_sim()
	dbg_set_hits = PackedInt32Array([0, 0])
	n_charge_cuts = PackedInt32Array([0, 0])
	n_charge_cut_kills = PackedInt32Array([0, 0])
	n_crits = PackedInt32Array([0, 0])
	dbg_set_kills = PackedInt32Array([0, 0])
	dbg_set_dmg = PackedFloat32Array([0, 0])
	dbg_charge_hits = PackedInt32Array([0, 0])
	dbg_charge_dmg = PackedFloat32Array([0, 0])
	dbg_set_pl_hits = 0
	_pl_speared_until = -1.0
	dbg_set_pl_dmg = 0.0
	if flags != null:
		flags.queue_free()
		flags = null
	morale = null
	skills = null
	hero_ai = null
	elephants = null
	weapon_sets = null
	siege_throw = null
	lord_growth = null
	companions = null
	waves = null
	_track = PackedInt32Array([-1, -1])
	_tr_cd = PackedFloat64Array([1.0, 1.0])
	_tr_scd = PackedFloat64Array([1.0, 1.0])
	_tr_dmg = PackedFloat64Array([1.0, 1.0])
	_tr_adm = PackedFloat64Array([1.0, 1.0])
	if formation != null and native != null and native.has_method("set_formation"):
		native.set_formation(PackedFloat32Array(), PackedFloat64Array())
		if native.has_method("set_density"):
			native.set_density(PackedFloat32Array(), PackedFloat64Array())
	formation = null
	_mv_ready = 0
	_dc_ready = 0
	_sg_ready = 0
	# Packed 陣列是值型別，必須直接重新指派，不能放進陣列迴圈裡 resize
	count = 0
	squad_count = 0
	pos = PackedVector3Array()
	prev_pos = PackedVector3Array()
	vel = PackedVector3Array()
	facing = PackedVector3Array()
	team = PackedByteArray()
	squad = PackedInt32Array()
	slot = PackedInt32Array()
	hp = PackedFloat32Array()
	state = PackedByteArray()
	target = PackedInt32Array()
	think_timer = PackedFloat32Array()
	atk_cooldown = PackedFloat32Array()
	atk_anim = PackedFloat32Array()
	atk_hit_at = PackedFloat32Array()
	stun = PackedFloat32Array()
	hit_flash = PackedFloat32Array()
	dead_time = PackedFloat32Array()
	attackers = PackedInt32Array()
	trample_cd = PackedFloat32Array()
	set_ready = PackedFloat32Array()
	couch_ready = PackedFloat32Array()
	couch_t = PackedFloat32Array()
	cmom = PackedFloat32Array()
	alt_t = PackedFloat32Array()
	n_lance_swap = [0, 0]
	n_lance_back = [0, 0]
	_alt_any = false
	utype = PackedByteArray()
	rad = PackedFloat32Array()
	engage_t = PackedFloat32Array()
	arc_blocked = PackedByteArray()
	disengage_t = PackedFloat32Array()
	push_s = PackedVector3Array()
	guard = PackedVector3Array()
	guard_list = PackedInt32Array()
	side_out = PackedByteArray()
	horse_hp = PackedFloat32Array()
	shield_hp = PackedFloat32Array()
	ut0 = PackedByteArray()
	_horses_on = GameConfig.horse_hp_enabled and siege == null
	_shields_on = GameConfig.shield_hp_enabled     # 2026-12-16 Leo：攻守城戰的盾也算耐久（以前攻城戰 -1 不算）
	n_shield_broken = PackedInt32Array([0, 0])
	n_shield_blocks = PackedInt32Array([0, 0])
	n_charge_broken = PackedInt32Array([0, 0])
	_couch_on = GameConfig.couch_enabled and siege == null
	_couch_rng.seed = GameConfig.battle_seed + 7741
	n_couch_hits = PackedInt32Array([0, 0])
	n_couch_kills = PackedInt32Array([0, 0])
	n_couch_broken = PackedInt32Array([0, 0])
	n_couch_held = PackedInt32Array([0, 0])
	n_couch_dmg = PackedFloat32Array([0.0, 0.0])
	loose = LooseHorses.new() if _horses_on else null
	_lo_mount = {}
	_led_horse = {}
	_climb_n = Vector2i.ZERO
	n_vol_dismount = PackedInt32Array([0, 0])
	_sq_cav_lo = {}
	_mix_n = {}
	n_horse_dead = PackedInt32Array([0, 0])
	n_dismount_dead = PackedInt32Array([0, 0])
	_dismounted_dirty = false
	skill_anim = {}
	lvl = PackedByteArray()
	lo = PackedInt32Array()
	squad_lo = PackedInt32Array()
	squad_form = PackedByteArray()
	squad_keep = PackedByteArray()
	squad_guard_t = PackedFloat32Array()
	squad_hit_t = PackedFloat32Array()
	squad_guard_dir = PackedVector3Array()
	squad_brace_t = PackedFloat32Array()
	squad_brace_dir = PackedVector3Array()
	_sq_guard_set = PackedVector3Array()
	squad_off = PackedVector2Array()
	squad_goal = PackedVector3Array()
	squad_tsq = PackedInt32Array()
	squad_center = PackedVector3Array()
	squad_spread = PackedFloat32Array()
	_ai_phase = [0, 0]
	_ai_charge_t = [0.0, 0.0]
	stat_start = PackedInt32Array(); stat_start.resize(8)
	stat_dead = PackedInt32Array(); stat_dead.resize(8)
	stat_kill_src = PackedInt32Array(); stat_kill_src.resize(8)
	_ai_charged = [false, false]
	_ai_stood = [false, false]
	_st_adv = [false, false]
	_st_retreats = [0, 0]
	_st_retreat_t = [-99.0, -99.0]
	_cav_task = PackedByteArray()
	_ai_wall = PackedByteArray()
	_ai_wall_t = PackedFloat32Array()
	deploy = [null, null]
	squad_dep = PackedByteArray()
	_rsv = PackedByteArray()
	_rsv_delay = [RSV_DELAY, RSV_DELAY]
	_as_go = [false, false]
	_as_lead = PackedInt32Array()
	_as_t0 = PackedFloat32Array()
	_as_hit = PackedFloat32Array()
	_ai_wall_cav = PackedInt32Array()
	_cav_tgt = PackedInt32Array()
	_cav_wp = PackedVector3Array()
	_cav_t0 = PackedFloat32Array()
	_cav_opened = {}
	_cav_plan = [CavPlan.NONE, CavPlan.NONE]
	_proj_any = false
	_axe_any = false
	n_ammo_out = PackedInt32Array([0, 0])
	_ai_stand_t = [-1.0, -1.0]
	_ai_inf_t = [-1.0, -1.0]
	_ai_contact_t = [-1.0, -1.0]
	_ai_timer = [army_think, army_think * 1.5]   # 第一次在開戰 1.5 秒／2.25 秒（同舊版：2 秒後才推進）
	_ai_legacy = [false, false]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ai-legacy="):
			var v := a.get_slice("=", 1)
			_ai_legacy = [v == "0" or v == "both", v == "1" or v == "both"]
		elif a.begins_with("--ai-forms-off="):
			var v := a.get_slice("=", 1)
			_ai_noform = [v == "0" or v == "both", v == "1" or v == "both"]
	squad_zone = PackedByteArray()
	squad_role = PackedByteArray()
	squad_ladder = PackedInt32Array()
	squad_type = PackedByteArray()
	squad_team = PackedByteArray()
	squad_order = PackedByteArray()
	squad_anchor = PackedVector3Array()
	squad_facing = PackedVector3Array()
	squad_timer = PackedFloat32Array()
	squad_alive = PackedInt32Array()
	alive_count = PackedInt32Array([0, 0])
	kills = PackedInt32Array([0, 0])
	kill_xp_side = PackedFloat64Array([0.0, 0.0])
	command_queue.clear()
	battle_time = 0.0
	winner = -1
	_enemy_charged = false
	_army_timer = 0.0
	siege_started = false
	sortie = false
	_spent_go.clear()
	siege_stall = false
	_player_led = false
	_gate_event_done = false
	_yard_done = false
	walls_gone = false
	_breach_t = 0.0


func _add_squad(t: int, anchor: Vector3, fwd: Vector3, ut: int = UnitType.INFANTRY, loadout := -1) -> int:
	squad_team.append(t)
	squad_type.append(ut)
	if loadout < 0:
		loadout = UnitDefs.siege_default_for(ut) if siege != null else UnitDefs.default_for(ut)
	squad_lo.append(loadout)
	squad_form.append(Form.LINE)
	squad_keep.append(0)
	squad_guard_t.append(0.0)
	squad_hit_t.append(0.0)
	squad_guard_dir.append(fwd)
	squad_brace_t.append(0.0)
	squad_brace_dir.append(fwd)
	_sq_guard_set.append(Vector3.ZERO)
	squad_off.append(Vector2.ZERO)
	squad_goal.append(anchor)
	squad_tsq.append(-1)
	squad_center.append(anchor)
	squad_spread.append(0.0)
	squad_order.append(Order.CHARGE if auto_charge_both else Order.HOLD)
	squad_anchor.append(anchor)
	squad_facing.append(fwd)
	squad_timer.append(rng.randf() * squad_think)
	squad_alive.append(0)
	squad_zone.append(0)
	squad_role.append(Role.NORMAL)
	squad_ladder.append(-1)
	_cav_task.append(CavTask.NONE)
	_ai_wall.append(AiWall.NONE)
	_ai_wall_t.append(0.0)
	squad_dep.append(0)
	_rsv.append(0)
	_as_lead.append(-1)
	_as_t0.append(0.0)
	_as_hit.append(-1.0)
	_ai_wall_cav.append(-1)
	_cav_tgt.append(-1)
	_cav_wp.append(anchor)
	_cav_t0.append(0.0)
	squad_count += 1
	return squad_count - 1


func _add_soldier(t: int, sq: int, k: int) -> void:
	var p := slot_position(sq, k)
	var lv := 1 if (siege != null and squad_zone[sq] == SiegeMap.Zone.WALL) else 0
	lvl.append(lv)
	p.y = _floor_y(lv, p)
	pos.append(p)
	prev_pos.append(p)
	vel.append(Vector3.ZERO)
	facing.append(squad_facing[sq])
	var ut := squad_type[sq]
	utype.append(ut)
	# 同一個兵種每人隨機配武器（UnitDefs 的 mix）：依比重交錯的表輪流拿（不用亂數，不影響戰鬥的亂數序列）
	var l0 := squad_lo[sq]
	lo_troop.append(l0)
	fled.append(0)
	var mx: PackedInt32Array = UnitDefs.get_def(l0)["mix"]
	if not mx.is_empty():
		var key := t * 100000 + l0
		var mn: int = _mix_n.get(key, 0)
		_mix_n[key] = mn + 1
		l0 = mx[mn % mx.size()]
	lo.append(l0)
	lo_spawn.append(l0)
	if _l_proj.size() > l0 and _l_proj[l0] != 0:
		_proj_any = true
		_axe_any = _axe_any or _l_axe[l0] != 0
	stat_start[t * 4 + ut] += 1
	ut0.append(ut)
	rad.append(_body_radius(ut, l0))
	engage_t.append(0.0)
	arc_blocked.append(0)
	disengage_t.append(0.0)
	push_s.append(Vector3.ZERO)
	guard.append(Vector3.ZERO)
	side_out.append(0)
	team.append(t)
	squad.append(sq)
	slot.append(k)
	# 馬與生命倍率跟著配置走（升級樹：披甲戰馬、體魄；手寫配置 = 兵種原本的馬、×1.0）
	var ld := UnitDefs.get_def(l0)
	var hd: Dictionary = TroopDefs.HORSES.get(ld["horse"], {})
	var hm: float = ld["hp_mult"]
	if _horses_on and not hd.is_empty() and _l_dismount[l0] >= 0:
		hp.append(TroopDefs.get_def(ut)["rider_hp"] * hm)
		horse_hp.append(hd["hp"])
	else:
		hp.append(U_HP[ut] * hm)
		horse_hp.append(0.0)
	shield_hp.append(_l_shield_hp[l0] if _shields_on else -1.0)
	state.append(State.IDLE)
	target.append(NO_TARGET)
	think_timer.append(rng.randf() * think_far)
	atk_cooldown.append(rng.randf() * 1.0)
	atk_anim.append(0.0)
	atk_hit_at.append(0.0)
	stun.append(0.0)
	hit_flash.append(0.0)
	dead_time.append(0.0)
	attackers.append(0)
	trample_cd.append(0.0)
	set_ready.append(0.0)
	couch_ready.append(0.0)
	couch_t.append(0.0)
	cmom.append(0.0)
	alt_t.append(0.0)
	if _l_alt[l0] >= 0:
		_alt_any = true
	squad_alive[sq] += 1
	alive_count[t] += 1
	count += 1


## 小隊隊形槽位（依陣型）：橫隊 5 人一列；緊密縮小間距；鬆散加大間距；楔形 1-2-3-4 人的三角形，尖端朝前。
func slot_position(sq: int, k: int) -> Vector3:
	if siege != null and squad_role[sq] == Role.RAM and not siege.gate_broken:
		return siege.ram_slot(k + maxi(squad_ladder[sq], 0))
	var f := squad_facing[sq]
	var right := Vector3(-f.z, 0, f.x)
	var sp: float = U_SPACING[squad_type[sq]]
	var lat := 0.0
	var back := 0.0
	match squad_form[sq]:
		Form.WEDGE:
			var row := int(floor((sqrt(8.0 * k + 1.0) - 1.0) * 0.5))
			var idx := k - row * (row + 1) / 2
			lat = (idx - row * 0.5) * sp * 1.15
			back = row * sp
		_:
			var m := 0.72 if squad_form[sq] == Form.TIGHT else (1.9 if squad_form[sq] == Form.LOOSE else (SW_SPACING if squad_form[sq] == Form.SHIELDWALL else 1.0))
			lat = ((k % 5) - 2) * sp * m
			back = (k / 5) * sp * m
	return squad_anchor[sq] + right * lat - f * back


## 小隊在群組排列中佔的寬度、深度（公尺）
func _squad_size(s: int) -> Vector2:
	var sp: float = U_SPACING[squad_type[s]]
	match squad_form[s]:
		Form.TIGHT:
			return Vector2(4.0 * sp * 0.72, 1.0 * sp * 0.72)
		Form.SHIELDWALL:
			return Vector2(4.0 * sp * SW_SPACING, 1.0 * sp * SW_SPACING)
		Form.LOOSE:
			return Vector2(4.0 * sp * 1.9, 1.0 * sp * 1.9)
		Form.WEDGE:
			return Vector2(3.0 * sp * 1.15, 3.0 * sp)
	return Vector2(4.0 * sp, sp)


## 玩家選取與部隊總覽把這一隊當哪一種兵：攻守城的騎兵都下馬走路打（squad_type 是步兵），但照樣算騎兵，才能分開指揮
func command_type(s: int) -> int:
	return UnitType.CAVALRY if on_foot_cav(s) else squad_type[s]


## 這場騎兵是不是一律下馬（2026-12-28 Leo）：攻守城的城牆戰和街道戰。村莊戰、野戰照舊騎馬
func on_foot_battle() -> bool:
	return siege != null or (town != null and town.carry != null)


## 這一隊是一律下馬的騎兵
func on_foot_cav(s: int) -> bool:
	return on_foot_battle() and _sq_cav_lo.has(s)


static func _type_bit(ut: int) -> int:
	return 1 << ut


# ---------------------------------------------------------------------------
# 命令（玩家輸入只寫入佇列，下一個物理步由小隊層取用）
# ---------------------------------------------------------------------------
## order：Order；mask：哪些兵種（MASK_*）；at／fwd：集結點與面向（HOLD、MOVE）
func issue_order(t: int, order: int, at: Vector3, fwd: Vector3, mask := MASK_ALL, target_sq := -1) -> void:
	command_queue.append({"team": t, "kind": "order", "order": order, "pos": at, "fwd": fwd, "mask": mask, "tsq": target_sq})


## 前進（dist > 0）或後退（dist < 0）：每個小隊從目前位置沿面向移動，列隊行進
func issue_advance(t: int, dist: float, fwd: Vector3, mask := MASK_ALL) -> void:
	command_queue.append({"team": t, "kind": "advance", "dist": dist, "fwd": fwd, "mask": mask})


## 行進中的小隊就地停下（改成守位）
func issue_halt(t: int, mask := MASK_ALL) -> void:
	command_queue.append({"team": t, "kind": "halt", "mask": mask})


func issue_formation(t: int, form: int, mask := MASK_ALL) -> void:
	command_queue.append({"team": t, "kind": "form", "form": form, "mask": mask})


## 堅守（stand = true）：選取的小隊就地守住（守位中的留在原集結點，行進中的就地停下，衝鋒／跟隨／攻擊中的
## 在目前位置重新排好、面向 fwd），只打進到身邊（武器距離＋LEASH）的敵人，不追擊、不離開陣地。
## stand = false：解除堅守，變回一般守位（敵人進到 engage_radius 內就脫隊迎戰）。
func issue_stand(t: int, stand: bool, fwd: Vector3, mask := MASK_ALL) -> void:
	command_queue.append({"team": t, "kind": "stand", "stand": stand, "fwd": fwd, "mask": mask})


## 選取的小隊是不是全部都在堅守（玩家按鍵用來切換開關）
func stand_on(t: int, mask: int) -> bool:
	var sel := _select(t, mask)
	if sel.is_empty():
		return false
	for s in sel:
		if not is_standing(s):
			return false
	return true


func is_standing(s: int) -> bool:
	return (squad_keep[s] & KEEP_STAND) != 0


func _set_keep(s: int, on: bool) -> void:
	squad_keep[s] = (squad_keep[s] | KEEP_FORM) if on else (squad_keep[s] & ~KEEP_FORM)


func _set_stand(s: int, on: bool) -> void:
	squad_keep[s] = (squad_keep[s] | KEEP_STAND) if on else (squad_keep[s] & ~KEEP_STAND)


func issue_keep(t: int, keep: bool, mask := MASK_ALL) -> void:
	command_queue.append({"team": t, "kind": "keep", "keep": keep, "mask": mask})


func order_name(o: int) -> String:
	match o:
		Order.HOLD:
			return "守位"
		Order.FOLLOW:
			return "跟隨"
		Order.MOVE:
			return "行進"
		Order.ATTACK:
			return "攻擊目標"
		Order.ROUT:
			return "潰散"
		_:
			return "衝鋒"


## 離 p 最近的敵方小隊（以隊員中心算，扣掉散開範圍），超過 max_d 公尺回傳 -1。「攻擊指定敵隊」用
func nearest_enemy_squad(t: int, p: Vector3, max_d := 25.0) -> int:
	var best := -1
	var best_d := max_d
	for s in squad_count:
		if squad_team[s] == t or squad_alive[s] <= 0:
			continue
		var d := maxf(Vector2(squad_center[s].x - p.x, squad_center[s].z - p.z).length() - squad_spread[s], 0.0)
		if d < best_d:
			best_d = d
			best = s
	return best


## 能不能排盾牆：只有帶盾的步兵（長槍＋盾、劍＋盾）可以；沒有盾的步兵只能用武器防禦
func can_shieldwall(s: int) -> bool:
	return (squad_type[s] == UnitType.INFANTRY or squad_type[s] == UnitType.SWORDSMAN) and _l_shield[squad_lo[s]] == 1


## 選取的步兵小隊裡，有幾隊沒有盾（不能排盾牆）
func no_shield_count(t: int, mask: int) -> int:
	var n := 0
	for s in _select(t, mask & MASK_INF):
		if not can_shieldwall(s):
			n += 1
	return n


## 選取的小隊裡有沒有正在「保持陣型」的
func keep_on(t: int, mask: int) -> bool:
	for s in _select(t, mask):
		if (squad_keep[s] & KEEP_FORM) != 0:
			return true
	return false


## HUD 用：每個兵種一行「兵種（幾隊・幾人）命令・陣型」，被選取的前面加 ▶
func command_status(t: int, mask: int) -> String:
	var names := ["步兵", "弓兵", "騎兵"]
	var bits := [MASK_INF, MASK_ARC, MASK_CAV]
	var lines: Array[String] = []
	for k in 3:
		var sel := _select(t, bits[k], true)
		if sel.is_empty():
			continue
		var men := 0
		var orders := {}
		var forms := {}
		var keep := false
		for s in sel:
			men += squad_alive[s]
			orders["堅守" if is_standing(s) and squad_order[s] == Order.HOLD else order_name(squad_order[s])] = true
			forms[FORM_NAMES[squad_form[s]]] = true
			keep = keep or (squad_keep[s] & KEEP_FORM) != 0
		var mor := ""
		if morale != null and morale.on:
			var ms := morale.team_summary(t, bits[k])
			mor = Lang.t("　士氣 {0}", [roundi(ms.x)]) if ms.y == 0 else Lang.t("　士氣 {0}・潰散 {1} 隊", [roundi(ms.x), int(ms.y)])
		if formation != null:
			var fc := formation.team_summary(sel)
			if fc >= 0.0:
				mor += Lang.t("　陣型 {0}%", [roundi(fc * 100.0)])
		lines.append(Lang.t("{0}{1} {2} 隊 {3} 人　{4}・{5}{6}{7}", ["▶ " if (mask & bits[k]) != 0 else "　 ", names[k], sel.size(), men, Lang.list(orders.keys(), "／"), Lang.list(forms.keys(), "／"), "・保持陣型" if keep else "", mor]))
	if skills != null and skills.status_line(t) != "":
		lines.append(skills.status_line(t))
	return "\n".join(lines)


## 陣營 t 中符合兵種遮罩、還活著的小隊
## 潰散中的小隊不算（命令不到，HUD 另外列）；include_rout = true 時也算
func _select(t: int, mask: int, include_rout := false) -> Array[int]:
	var out: Array[int] = []
	for s in squad_count:
		if squad_team[s] == t and squad_alive[s] > 0 and (mask & _type_bit(command_type(s))) != 0 \
				and (include_rout or squad_order[s] != Order.ROUT):
			out.append(s)
	return out


## 群組排列：步兵在前（最多 6 隊一排）、弓兵在步兵後、騎兵在兩翼；只有一種兵種時就排成一橫列。
## 結果寫進 squad_off（往右、往後的位移），中心是 (0, 0)。
func _arrange(sel: Array[int]) -> void:
	if not sel.is_empty() and deploy[squad_team[sel[0]]] != null:
		var items: Array = []
		var cw := 0.0
		var rd := 0.0
		var hw := 0.0
		for s in sel:
			var sz := _squad_size(s)
			if squad_type[s] == UnitType.CAVALRY:
				hw = maxf(hw, sz.x + 5.0)
			else:
				cw = maxf(cw, sz.x + 4.0)
				rd = maxf(rd, sz.y + 3.5)
			items.append({"i": s, "lo": squad_lo[s], "n": squad_alive[s], "role": squad_dep[s]})
		var off: Dictionary = deploy[squad_team[sel[0]]].layout(items, cw, rd, hw)
		for s in sel:
			squad_off[s] = off[s]
		return
	var groups := [[], [], []]
	for s in sel:
		var ut := squad_type[s]
		groups[0 if (ut == UnitType.INFANTRY or ut == UnitType.SWORDSMAN) else ut].append(s)
	var front: Array = groups[0] if not groups[0].is_empty() else groups[1]
	var back: Array = groups[1] if not groups[0].is_empty() else []
	var wings: Array = groups[2]
	if front.is_empty() and back.is_empty():
		front = wings
		wings = []
	var cols := clampi(front.size(), 1, 6)
	var col_w := 0.0
	var row_d := 0.0
	for s in front:
		var sz := _squad_size(s)
		col_w = maxf(col_w, sz.x + 4.0)
		row_d = maxf(row_d, sz.y + 3.5)
	var rows := int(ceil(float(front.size()) / cols))
	for k in front.size():
		var in_row := mini(cols, front.size() - (k / cols) * cols)
		squad_off[front[k]] = Vector2((k % cols - (in_row - 1) * 0.5) * col_w, (k / cols) * row_d)
	var line_w := cols * col_w
	if not back.is_empty():
		var bc := clampi(back.size(), 1, 6)
		var bw := 0.0
		for s in back:
			bw = maxf(bw, _squad_size(s).x + 4.0)
		for k in back.size():
			var in_row := mini(bc, back.size() - (k / bc) * bc)
			squad_off[back[k]] = Vector2((k % bc - (in_row - 1) * 0.5) * bw, rows * row_d + 3.0 + (k / bc) * 5.0)
	for k in wings.size():
		var side := -1.0 if k % 2 == 0 else 1.0
		var w := k / 2
		var cw := _squad_size(wings[k]).x + 5.0
		squad_off[wings[k]] = Vector2(side * (line_w * 0.5 + 6.0 + cw * 0.5 + (w % 4) * cw), (w / 4) * 8.0)


## 群組中心 + 排列位移 → 世界座標
func _place(center: Vector3, fwd: Vector3, off: Vector2) -> Vector3:
	var right := Vector3(-fwd.z, 0, fwd.x)
	var p := center + right * off.x - fwd * off.y
	return terrain.clamp_to_map(p, 6.0)


## 一群小隊的中心：用它們目前的集結點（衝鋒中的用隊員平均位置）
func _group_center(sel: Array[int]) -> Vector3:
	var c := Vector3.ZERO
	for s in sel:
		c += squad_anchor[s] if squad_order[s] != Order.CHARGE and squad_order[s] != Order.ATTACK else squad_center[s]
	return c / maxf(sel.size(), 1)


func _apply_command(cmd: Dictionary) -> void:
	var t := int(cmd["team"])
	# 潰散中的小隊命令不到，但記下來：重新集結後照這個命令回去（BattleMorale._rally）
	if str(cmd.get("kind", "order")) == "order" and morale != null and morale.pre_order.size() == squad_count:
		for rs in _select(t, int(cmd.get("mask", MASK_ALL)), true):
			if squad_order[rs] == Order.ROUT:
				morale.pre_order[rs] = int(cmd["order"])
				_set_stand(rs, false)
	if str(cmd.get("kind", "order")) == "mount":
		if on_foot_battle():
			return                    # 攻守城騎兵一律下馬（_cav_on_foot），不能再上馬
		for s in _select_mount(t, int(cmd.get("mask", MASK_ALL))):
			squad_dismount(s, bool(cmd["mount"]))
		return
	var sel := _select(t, int(cmd.get("mask", MASK_ALL)))
	if sel.is_empty():
		return
	match str(cmd.get("kind", "order")):
		"form":
			var f := int(cmd["form"])
			var changed: Array[int] = []
			for s in sel:
				if f == Form.SHIELDWALL and not can_shieldwall(s):
					continue          # 盾牆只限持盾步兵：弓兵、騎兵、沒有盾的步兵（雙手長槍等）維持原本陣型
				squad_form[s] = f
				changed.append(s)
			if not changed.is_empty():
				_rearrange(changed)
		"halt":
			for s in sel:
				if squad_order[s] == Order.MOVE:
					squad_order[s] = Order.HOLD
		"stand":
			_apply_stand(sel, bool(cmd["stand"]), cmd["fwd"])
		"keep":
			for s in sel:
				_set_keep(s, bool(cmd["keep"]))
		"advance":
			var fwd: Vector3 = cmd["fwd"]
			for s in sel:
				_set_stand(s, false)     # 換別的命令就解除堅守
				var f := fwd if fwd.length() > 0.1 else squad_facing[s]
				var base := squad_anchor[s] if squad_order[s] == Order.HOLD or squad_order[s] == Order.MOVE else squad_center[s]
				if squad_order[s] == Order.MOVE:
					base = squad_goal[s]
				squad_facing[s] = f
				_start_move(s, base, terrain.clamp_to_map(base + f * float(cmd["dist"]), 6.0))
		_:
			var order := int(cmd["order"])
			var at: Vector3 = cmd["pos"]
			var fwd: Vector3 = cmd["fwd"]
			if siege != null and not sortie and order == Order.CHARGE and int(cmd["mask"]) == MASK_ALL \
					and int(cmd["team"]) != siege_attacker and not ai_team[int(cmd["team"])]:
				# 玩家是守方：對全軍下衝鋒 = 玩家決定出城追擊（2026-12-22 Leo：守方出城由玩家決定）
				sortie = true
				siege_event.emit("守軍出城追擊！")
			if order == Order.HOLD or order == Order.MOVE or order == Order.FOLLOW:
				_arrange(sel)
			for s in sel:
				_set_stand(s, false)     # 換別的命令就解除堅守
				if siege != null and squad_role[s] == Role.RAM and order != Order.CHARGE:
					_ram_release(s)
				var f := fwd if fwd.length() > 0.1 else squad_facing[s]
				match order:
					Order.HOLD:
						squad_order[s] = order
						squad_facing[s] = f
						squad_anchor[s] = _place(at, f, squad_off[s])
						if siege != null:
							squad_zone[s] = _point_zone(at)
							if squad_zone[s] == SiegeMap.Zone.WALL:
								squad_anchor[s] = _wall_rally(s, at)
					Order.MOVE:
						squad_facing[s] = f
						var from := squad_center[s] if squad_order[s] == Order.CHARGE or squad_order[s] == Order.ATTACK else squad_anchor[s]
						_start_move(s, from, _place(at, f, squad_off[s]))
					Order.ATTACK:
						squad_order[s] = order
						squad_tsq[s] = int(cmd.get("tsq", -1))
					_:
						squad_order[s] = order
			if order == Order.FOLLOW:
				for s in sel:
					squad_timer[s] = 0.0      # 下一步就更新跟隨位置


func _apply_stand(sel: Array[int], on: bool, fwd: Vector3) -> void:
	if not on:
		for s in sel:
			_set_stand(s, false)
		return
	# 不在守位的（衝鋒、跟隨、攻擊）：在它們目前的位置重新排好；行進中的就地停下；守位的留在原集結點
	var loose: Array[int] = []
	for s in sel:
		_set_stand(s, true)
		if siege != null and squad_role[s] == Role.RAM:
			_ram_release(s)
		if squad_order[s] == Order.MOVE:
			squad_order[s] = Order.HOLD
		elif squad_order[s] != Order.HOLD:
			loose.append(s)
	if loose.is_empty():
		return
	var c := Vector3.ZERO
	var n := 0
	for s in loose:
		c += squad_center[s] * squad_alive[s]
		n += squad_alive[s]
	c /= maxf(n, 1)
	c.y = 0.0
	var f := fwd if fwd.length() > 0.1 else squad_facing[loose[0]]
	_arrange(loose)
	for s in loose:
		squad_order[s] = Order.HOLD
		squad_facing[s] = f
		squad_anchor[s] = _place(c, f, squad_off[s])
		if siege != null:
			squad_zone[s] = _point_zone(c)
			if squad_zone[s] == SiegeMap.Zone.WALL:
				squad_anchor[s] = _wall_rally(s, c)


func _start_move(s: int, from: Vector3, goal: Vector3) -> void:
	squad_order[s] = Order.MOVE
	squad_anchor[s] = Vector3(from.x, 0, from.z)
	squad_goal[s] = goal


## 換陣型後就地重排（守位、行進中的小隊）
func _rearrange(sel: Array[int]) -> void:
	var still: Array[int] = []
	for s in sel:
		if squad_order[s] == Order.HOLD or squad_order[s] == Order.MOVE:
			still.append(s)
	if still.is_empty() or siege != null:
		return
	var moving := squad_order[still[0]] == Order.MOVE
	var c := Vector3.ZERO
	for s in still:
		c += squad_goal[s] if moving else squad_anchor[s]
	c /= still.size()
	var f := squad_facing[still[0]]
	_arrange(still)
	for s in still:
		if moving:
			squad_goal[s] = _place(c, f, squad_off[s])
		else:
			squad_anchor[s] = _place(c, f, squad_off[s])


## 列隊行進：集結點以固定速度往目標走；隊伍落後太多（集結點離隊員中心超過 6 公尺）就等一下
func _march(delta: float) -> void:
	for s in squad_count:
		if squad_order[s] != Order.MOVE or squad_alive[s] <= 0:
			continue
		var a := squad_anchor[s]
		var g := squad_goal[s]
		var lead := Vector2(a.x - squad_center[s].x, a.z - squad_center[s].z).length()
		var cav_mult := 1.6
		var lag := 6.0
		if squad_type[s] == UnitType.CAVALRY and _cav_task[s] == CavTask.FLANK:
			cav_mult = 1.6 * AI_FLANK_SPEED      # 電腦指揮官的騎兵繞側翼：用跑的，隊伍拉長一點也不等
			lag = 12.0
		var spd := (SW_MARCH if squad_form[s] == Form.SHIELDWALL else MARCH_SPEED) * (cav_mult if squad_type[s] == UnitType.CAVALRY else 1.0) * (0.25 if lead > lag else 1.0)
		var to := Vector2(g.x - a.x, g.z - a.z)
		var d := to.length()
		if d < 0.3:
			squad_anchor[s] = g
			squad_order[s] = Order.HOLD
			continue
		if town != null:
			# 據點裡：集結點沿著路繞過房子
			to = town.nav.march(s, Vector2(a.x, a.z), Vector2(g.x, g.z)) - Vector2(a.x, a.z)
			d = maxf(to.length(), 0.01)
		var step := minf(d, spd * delta)
		squad_anchor[s] = Vector3(a.x + to.x / d * step, 0, a.z + to.y / d * step)


# ---------------------------------------------------------------------------
# 主迴圈（固定物理步）
# ---------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	if count == 0:
		return
	var t0 := Time.get_ticks_usec()
	battle_time += delta
	if parade != null:
		_field_arrows(delta)             # 只剩玩家自己射的箭；士兵站著，不用算
		return
	# 士兵模擬分攤：人多時（≥ SIM_DIV_FROM）士兵分成兩半輪流更新，每個士兵每 2 個物理步更新一次（時間步長 ×2），
	# 每一幀的工作量只有一半而且平均，不會一幀重一幀輕。畫面用 interp_fraction() 內插，看起來一樣平滑。
	# 軍隊、小隊、箭矢、玩家與馬仍是每步更新。
	# 攻城戰先不分組：雲梯排隊、梯頂卡位這些逐步判定對更新頻率很敏感，分組後攻守平衡會跑掉（雲端實測）
	sim_div = 1 if (count < SIM_DIV_FROM or siege != null or GameConfig.no_sim_split) else 2
	_sim_phase = (_sim_phase + 1) % sim_div
	var sd := delta * sim_div

	if town != null:
		town.nav.begin_step()
	if waves != null:
		waves.tick(delta)
	_rebuild_grid()
	var t1 := Time.get_ticks_usec()

	if siege != null:
		_siege_army_tick(delta)
		_siege_step(delta)
	else:
		var ta := Time.get_ticks_usec()
		_army_tick(delta)
		ta = Time.get_ticks_usec() - ta
		_ai_acc += ta
		_ai_max = maxi(_ai_max, ta)
	_squad_tick(delta)
	if morale != null:
		var tm := Time.get_ticks_usec()
		morale.tick(delta)
		t_morale = Time.get_ticks_usec() - tm
		_morale_acc += t_morale
		_morale_max = maxi(_morale_max, t_morale)
	if skills != null:
		var tk := Time.get_ticks_usec()
		skills.tick(delta)
		tk = Time.get_ticks_usec() - tk
		_skill_acc += tk
		_skill_max = maxi(_skill_max, tk)
	if formation != null:
		var tf := Time.get_ticks_usec()
		formation.tick()
		if formation.take_dirty() and native != null and native.has_method("set_formation"):
			native.set_formation(formation.strength, PackedFloat64Array([BattleFormation.WEDGE_DMG, BattleFormation.WEDGE_KEEP]))
			if native.has_method("set_density"):
				native.set_density(formation.dense, BattleFormation.density_consts())
		tf = Time.get_ticks_usec() - tf
		_form_acc += tf
		_form_max = maxi(_form_max, tf)
	_guard_tick(delta)
	var t2 := 0
	if siege == null:
		# 野戰：攻擊名額、個人決策（找敵）、行動、出手、放箭 → 移動推擠 → 箭矢（第 2、3 步，有 C++ 引擎就用 C++ 版）
		# 英雄風格（hero_ai）：決策前幫主將挑目標，決策後覆寫主將要跑開／回本隊的方向；C++ 不用改
		var th := Time.get_ticks_usec()
		if hero_ai != null:
			hero_ai.pre_decide(delta)
		if elephants != null:
			elephants.pre_decide(delta)
		th = Time.get_ticks_usec() - th
		_field_decide(sd)
		_cav_flank_run()
		if hero_ai != null:
			var th2 := Time.get_ticks_usec()
			hero_ai.post_decide()
			th += Time.get_ticks_usec() - th2
			_hero_acc += th
			_hero_max = maxi(_hero_max, th)
		if elephants != null:
			elephants.post_decide()
		if town != null:
			town.nav.steer(self)
		t2 = Time.get_ticks_usec()
		_field_move_pass(sd)
		if elephants != null:
			elephants.after_move(delta)
		t_mvpass = Time.get_ticks_usec() - t2
		if _couch_on and _couch_any:
			_couch_pass(delta)
		if _alt_any:
			_lance_swap(delta)
	else:
		# 攻城戰（第 4 步，有 C++ 引擎就用 C++ 版）：攻擊名額、個人決策、行動、出手、放箭，每個士兵決策完立刻移動
		t2 = Time.get_ticks_usec()
		_siege_soldiers(sd)
	if weapon_sets != null:
		weapon_sets.tick()
	if siege_throw != null:
		siege_throw.tick(delta)
	var t3 := Time.get_ticks_usec()
	_field_arrows(delta)
	if loose != null:
		loose.tick(self, delta)          # 空馬（只有野戰）：遊蕩、走向落馬騎兵、重新上馬
	var t4 := Time.get_ticks_usec()
	t_arrows = t4 - t3
	ds_t_arrows += t_arrows

	t_grid = t1 - t0
	t_think = t2 - t1
	t_move = t3 - t2
	t_total = t4 - t0
	if _perf_on:
		_perf_acc[0] += t_grid; _perf_acc[1] += t_think; _perf_acc[2] += t_move; _perf_acc[3] += t_arrows; _perf_acc[4] += t_render; _perf_acc[5] += t_mvpass
		_perf_n += 1
		if _perf_n >= 120:
			print("[perf] t=%.0f alive %d/%d 每物理步(ms) 網格 %.2f 決策出手 %.2f 移動 %.2f 箭 %.2f 畫面更新 %.2f（移動推擠 %.2f）" % [battle_time, alive_count[0], alive_count[1], _perf_acc[0] / 120000.0, _perf_acc[1] / 120000.0, _perf_acc[2] / 120000.0, _perf_acc[3] / 120000.0, _perf_acc[4] / 120000.0, _perf_acc[5] / 120000.0])
			if morale != null:
				print("[perf] 士氣 每物理步平均 %.3f ms　最重的一步 %.2f ms" % [_morale_acc / 120000.0, _morale_max / 1000.0])
				_morale_acc = 0
				_morale_max = 0
			if skills != null:
				print("[perf] 指揮官技能 每物理步平均 %.3f ms　最重的一步 %.2f ms" % [_skill_acc / 120000.0, _skill_max / 1000.0])
				_skill_acc = 0
				_skill_max = 0
			if formation != null:
				print("[perf] 陣型完整性 每物理步平均 %.3f ms　最重的一步 %.2f ms" % [_form_acc / 120000.0, _form_max / 1000.0])
				_form_acc = 0
				_form_max = 0
			if hero_ai != null:
				print("[perf] 英雄風格 AI 每物理步平均 %.3f ms　最重的一步 %.2f ms" % [_hero_acc / 120000.0, _hero_max / 1000.0])
				_hero_acc = 0
				_hero_max = 0
			if town != null:
				print("[perf] 找路 每物理步平均 %.3f ms　最重的一步 %.2f ms　查路 %d 次" % [town.nav.stat_us / 120000.0, town.nav.stat_max / 1000.0, town.nav.stat_paths])
				town.nav.stat_us = 0
				town.nav.stat_max = 0
				town.nav.stat_paths = 0
			if siege == null:
				print("[perf] 電腦指揮官 每物理步平均 %.3f ms　最重的一步 %.2f ms" % [_ai_acc / 120000.0, _ai_max / 1000.0])
				_ai_acc = 0
				_ai_max = 0
			_perf_acc.fill(0.0)
			_perf_n = 0
	_check_victory()


var _perf_on := OS.get_cmdline_user_args().has("--perf")      # 命令列加 --perf：每 2 秒印出模擬各段平均耗時
var _perf_acc := PackedFloat64Array([0, 0, 0, 0, 0, 0])
var t_mvpass := 0   # 野戰：移動與推擠那一段（第 2 步搬進 C++ 的部分）的耗時（微秒）
var t_morale := 0   # 士氣（GDScript，每 0.5 秒才真的算一次）的耗時（微秒）
var _morale_acc := 0
var _morale_max := 0
var _skill_acc := 0
var _skill_max := 0
var _ai_acc := 0
var _ai_max := 0
var _form_acc := 0
var _form_max := 0
var _hero_acc := 0
var _hero_max := 0
var _perf_n := 0


## 空間網格與小隊中心：有 C++ 引擎就用 C++ 版；--sim=check 兩版都跑並比對
func _rebuild_grid() -> void:
	if native == null or _mv_ready <= 0:
		_rebuild_grid_gd()
		return
	var g: Array = native.grid_rebuild(pos, state, squad, squad_center, squad_count, _grid_origin, cell_size, _grid_w)
	if GameConfig.sim_backend == GameConfig.SimBackend.CHECK:
		_rebuild_grid_gd()
		var bad := 0
		if g[0] != _cell_head: bad += 1
		if g[2] != _sq_head: bad += 1
		var gcn: PackedInt32Array = g[1]
		var gsn: PackedInt32Array = g[3]
		for i in count:
			if state[i] != State.DEAD and (gcn[i] != _cell_next[i] or gsn[i] != _sq_next[i]):
				bad += 1
		if g[4] != squad_center: bad += 1
		if g[5] != squad_spread: bad += 1
		_mv_check_bad += bad * 1000
		if bad > 0:
			_dc_note("網格 %d 處" % bad)
		return
	_cell_head = g[0]; _cell_next = g[1]; _sq_head = g[2]; _sq_next = g[3]; squad_center = g[4]; squad_spread = g[5]


func _rebuild_grid_gd() -> void:
	_cell_head.fill(-1)
	_cell_next.resize(count)
	_sq_head.resize(squad_count)
	_sq_head.fill(-1)
	_sq_next.resize(count)
	var sums := PackedVector3Array()
	sums.resize(squad_count)
	var ns := PackedInt32Array()
	ns.resize(squad_count)
	for i in count:
		if state[i] == State.DEAD:
			continue
		var c := _cell_of(pos[i].x, pos[i].z)
		_cell_next[i] = _cell_head[c]
		_cell_head[c] = i
		var sq := squad[i]
		_sq_next[i] = _sq_head[sq]
		_sq_head[sq] = i
		sums[sq] += pos[i]
		ns[sq] += 1
	for s in squad_count:
		if ns[s] > 0:
			squad_center[s] = sums[s] / ns[s]
		var far := 0.0
		var j := _sq_head[s]
		var c2 := squad_center[s]
		while j != -1:
			far = maxf(far, Vector2(pos[j].x - c2.x, pos[j].z - c2.z).length_squared())
			j = _sq_next[j]
		squad_spread[s] = sqrt(far)


func _cell_of(x: float, z: float) -> int:
	var cx := clampi(int((x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var cz := clampi(int((z - _grid_origin) / cell_size), 0, _grid_w - 1)
	return cz * _grid_w + cx


func _army_tick(delta: float) -> void:
	if town != null:
		town.tick(delta)
		return
	# 新版電腦指揮官：兩方錯開半個週期各算各的（500 對 500 時一次約 1 ms，不要擠在同一個物理步）
	for t in 2:
		if _ai_new(t):
			_ai_timer[t] -= delta
			if _ai_timer[t] <= 0.0:
				_ai_timer[t] += army_think
				_ai_commander(t)
	_ai_assault(delta)
	_army_timer -= delta
	if _army_timer > 0.0:
		return
	_army_timer = army_think
	# 電腦指揮官：用跟玩家一樣的指令
	#   一般：開戰 2 秒後全軍列隊推進到離敵軍約 34 公尺，敵人逼近、推進完成或 60 秒後，步兵與騎兵衝鋒（弓兵原地放箭）
	#   立即衝鋒：開戰就全軍衝；守位：原地等，敵人逼近才衝
	for t in 2:
		if _ai_new(t):
			continue
		if ai_team[t] and _ai_phase[t] == 2:
			# 已衝鋒：步兵騎兵打光了，或衝鋒 45 秒後，弓兵也壓上去（避免最後剩弓兵遠遠對射拖很久）
			if _select(t, MASK_INF | MASK_CAV).is_empty() or battle_time > _ai_charge_t[t] + 45.0:
				_ai_phase[t] = 3
				issue_order(t, Order.CHARGE, Vector3.ZERO, Vector3.ZERO, MASK_ARC)
			else:
				_ai_archers_close_in(t)
			continue
		if ai_team[t] and _ai_phase[t] >= 2 and not _ai_legacy[t]:
			_ai_idle_charge(t)
		if not ai_team[t] or _ai_phase[t] >= 2:
			continue
		var mode: int = ai_mode[t]
		if auto_charge_both or mode == BattleSetup.AiMode.CHARGE:
			_ai_charge(t, MASK_ALL)
			continue
		if mode == BattleSetup.AiMode.HOLD:
			if _enemy_near_squads(t, 24.0):
				_ai_hold_walls(t)
				_ai_charge(t, MASK_ALL)
			continue
		if mode == BattleSetup.AiMode.STAND:
			_ai_stand(t)
			continue
		if _ai_phase[t] == 0:
			if battle_time < 2.0:
				continue
			var mine := _army_center(t)
			var theirs := _army_center(1 - t)
			var dir := theirs - mine
			dir.y = 0.0
			var dist := dir.length()
			if dist > 0.1:
				dir /= dist
			_ai_phase[t] = 1
			# 對方也是一般模式的電腦時兩邊都會前進，各走一半
			var both: bool = ai_team[1 - t] and ai_mode[1 - t] == BattleSetup.AiMode.NORMAL
			var adv: float = (dist - ADVANCE_STOP) * (0.5 if both else 1.0)
			if adv > 4.0:
				issue_advance(t, adv, dir, MASK_ALL)
			continue
		var marching := false
		for s in squad_count:
			if squad_team[s] == t and squad_alive[s] > 0 and squad_order[s] == Order.MOVE:
				marching = true
		# 推進最多等 60 秒就衝鋒；特大地圖推進距離長，放寬到 100 秒
		if _enemy_near_squads(t, 30.0) or not marching or battle_time > (60.0 if terrain.size_m <= 320 else 100.0):
			_ai_charge(t, MASK_INF | MASK_CAV)


func _ai_new(t: int) -> bool:
	return ai_team[t] and not _ai_legacy[t] and not auto_charge_both and ai_mode[t] == BattleSetup.AiMode.NORMAL


## 電腦指揮官（一般打法，兵種協同），每 army_think 秒一次
func _ai_commander(t: int) -> void:
	if _ai_phase[t] >= 1:
		_ai_aggressive(t)
	if _ai_phase[t] >= 2:
		# 步兵已衝鋒：步兵打光了或衝鋒 45 秒後弓兵也壓上去（同舊版），否則弓兵往前找射程
		if _ai_phase[t] == 2:
			if _select(t, MASK_INF | MASK_CAV).is_empty() or battle_time > _ai_charge_t[t] + 45.0:
				_ai_phase[t] = 3
				issue_order(t, Order.CHARGE, Vector3.ZERO, Vector3.ZERO, MASK_ARC)
				_ai_note(t, "弓兵也壓上去")
			else:
				_ai_archers_close_in(t)
		_ai_idle_charge(t)
		_ai_walls(t)
		_ai_cavalry(t)
		return
	if _ai_phase[t] == 0:
		if battle_time < 2.0:
			return
		_ai_phase[t] = 1
		# 推進到自己弓兵射得到敵軍：量弓兵（沒有弓兵就用步兵／全軍）到最近敵步兵／弓兵隊的距離
		var from := _type_center(t, MASK_ARC)
		var to := _type_center(1 - t, MASK_INF | MASK_ARC)
		var dir := _army_center(1 - t) - _army_center(t)
		dir.y = 0.0
		dir = dir.normalized() if dir.length_squared() > 0.01 else Vector3(1, 0, 0)
		var stop := ARCHER_RANGE * AI_STAND_ARC
		if from == Vector3.INF:
			from = _army_center(t)
			stop = ADVANCE_STOP
		if to == Vector3.INF:
			to = _army_center(1 - t)
		var dist := (to - from).dot(dir)
		var both: bool = ai_team[1 - t] and ai_mode[1 - t] == BattleSetup.AiMode.NORMAL
		var adv: float = (dist - stop) * (0.5 if both else 1.0)
		if adv > 4.0:
			issue_advance(t, adv, dir, MASK_ALL)
		_as_go[t] = true
		_ai_note(t, "全軍推進 %.0f m（弓兵到敵軍約 %.0f m 停）" % [adv, stop])
		return
	# 推進／站定對射
	var marching := false
	for s in squad_count:
		if squad_team[s] == t and squad_alive[s] > 0 and squad_order[s] == Order.MOVE and squad_type[s] != UnitType.CAVALRY:
			marching = true
	if not marching and _ai_stand_t[t] < 0.0:
		_ai_stand_t[t] = battle_time
		_ai_note(t, "站定對射")
	var arcs := [_type_alive(t, MASK_ARC), _type_alive(1 - t, MASK_ARC)]
	var stand_for: float = AI_STAND_MAX if arcs[0] >= arcs[1] * AI_LOSING_RATIO else AI_STAND_LOSING
	if arcs[0] == 0:
		stand_for = 0.0
	var why := ""
	if _foe_foot_near(t, AI_FOE_CLOSE):
		why = "敵步兵逼近"   # i18n:off 開發者紀錄
	elif _ai_stand_t[t] >= 0.0 and battle_time - _ai_stand_t[t] >= stand_for:
		why = "對射 %.0f 秒" % (battle_time - _ai_stand_t[t])   # i18n:off 開發者紀錄
	elif battle_time > (60.0 if terrain.size_m <= 320 else 100.0):
		why = "推進逾時"   # i18n:off 開發者紀錄
	if why != "":
		_ai_phase[t] = 2
		_ai_charge_t[t] = battle_time
		_ai_inf_t[t] = battle_time
		_ai_charged[t] = true
		_enemy_charged = true
		_ai_unwall_arrow(t)
		issue_order(t, Order.CHARGE, Vector3.ZERO, Vector3.ZERO, MASK_INF)
		_as_go[t] = true
		issue_halt(t, MASK_ARC)     # 弓兵停在原地放箭；騎兵交給 _ai_cavalry
		_ai_note(t, "步兵衝鋒（%s）" % why)
	_ai_walls(t)
	_ai_cavalry(t)


## 陣營 t 指定兵種（沒潰散的）小隊的人數加權中心；沒有就回傳 Vector3.INF
func _type_center(t: int, mask: int) -> Vector3:
	var c := Vector3.ZERO
	var n := 0
	for s in _select(t, mask):
		c += squad_center[s] * squad_alive[s]
		n += squad_alive[s]
	return c / n if n > 0 else Vector3.INF


func _type_alive(t: int, mask: int) -> int:
	var n := 0
	for s in _select(t, mask):
		n += squad_alive[s]
	return n


func _is_foot(s: int) -> bool:
	return squad_type[s] == UnitType.INFANTRY or squad_type[s] == UnitType.SWORDSMAN


## 兩個小隊邊緣的距離（中心距扣掉雙方散開範圍）
func _sq_gap(a: int, b: int) -> float:
	return maxf(Vector2(squad_center[a].x - squad_center[b].x, squad_center[a].z - squad_center[b].z).length() - squad_spread[a] - squad_spread[b], 0.0)


## 有沒有敵方步兵／弓兵隊（不算騎兵）進到陣營 t 任一步兵隊 r 公尺內
func _foe_foot_near(t: int, r: float) -> bool:
	return _any_gap_below(_select(t, MASK_INF), _select(1 - t, MASK_INF | MASK_ARC), r)


## a 裡有沒有任一隊和 b 裡任一隊的邊緣距離小於 r（_sq_gap 的批次版，用區域變數，500 對 500 時快很多）
func _any_gap_below(a: Array[int], b: Array[int], r: float) -> bool:
	var cen := squad_center
	var spr := squad_spread
	var bx := PackedFloat32Array(); bx.resize(b.size())
	var bz := PackedFloat32Array(); bz.resize(b.size())
	var br := PackedFloat32Array(); br.resize(b.size())
	for k in b.size():
		bx[k] = cen[b[k]].x; bz[k] = cen[b[k]].z; br[k] = spr[b[k]] + r
	for i in a:
		var ax := cen[i].x
		var az := cen[i].z
		var ar := spr[i]
		for k in b.size():
			var dx := ax - bx[k]
			var dz := az - bz[k]
			var lim := ar + br[k]
			if dx * dx + dz * dz < lim * lim:
				return true
	return false


## 電腦指揮官的騎兵：開場衝一次（繞側翼或跟步兵一起衝），之後自由衝鋒（規則見檔頭「電腦指揮官」）
func _ai_cavalry(t: int) -> void:
	var mine := _select(t, MASK_CAV)
	if elephants != null:
		# 戰象不繞側翼、不攔騎兵：跟步兵一起推進，步兵衝鋒就從正面踩進去
		for s in mine.duplicate():
			if elephants.is_elephant_squad(s):
				mine.erase(s)
				if _ai_phase[t] >= 2 and squad_order[s] != Order.CHARGE:
					squad_order[s] = Order.CHARGE
	if mine.is_empty():
		return
	var e_foot := _select(1 - t, MASK_INF)
	var e_arc := _select(1 - t, MASK_ARC)
	var e_cav := _select(1 - t, MASK_CAV)
	var my_arc := _select(t, MASK_ARC)
	var my_foot := _select(t, MASK_INF)
	if elephants != null:
		# 騎兵不去攔戰象（騎兵撞象很吃虧）；敵軍只剩戰象時才打
		var others := e_cav.filter(func(s: int) -> bool: return not elephants.is_elephant_squad(s))
		if not (e_foot.is_empty() and e_arc.is_empty() and others.is_empty()):
			e_cav.assign(others)
	if e_foot.is_empty() and e_arc.is_empty() and e_cav.is_empty():
		return
	var e_fa := e_foot + e_arc
	# 步兵接敵的時間（預備隊用）
	if _ai_contact_t[t] < 0.0 and _any_gap_below(my_foot, e_fa, 3.0):
		_ai_contact_t[t] = battle_time
	# 開場怎麼打：只決定一次
	if _cav_plan[t] == CavPlan.NONE:
		var e_cav_n := 0
		for k in e_cav:
			e_cav_n += squad_alive[k]
		var strong := e_cav_n * 2 >= _type_alive(t, MASK_CAV)
		if _ai_phase[t] >= 2 or (not strong and _any_gap_below(my_foot, e_fa, AI_CAV_GO_GAP)):
			_cav_plan[t] = CavPlan.CHARGE if strong or e_fa.is_empty() else CavPlan.FLANK
			_ai_note(t, "騎兵%s" % ("繞側翼" if _cav_plan[t] == CavPlan.FLANK else "跟步兵一起衝"))   # i18n:off 開發者紀錄
	var threats: Array[int] = []
	if _cav_plan[t] != CavPlan.CHARGE:
		threats = _cav_threats(e_cav, e_fa, my_foot, my_arc)
	for s in mine:
		if (_l_tags[squad_lo[s]] & Tag.HORSE_ARCHER) != 0:
			# 騎射手：步兵衝鋒時一起放出去，繞圈騎射由士兵自己做
			if _ai_phase[t] >= 2:
				_cav_free(s)
			continue
		if _cav_opened.has(s):
			# 開場衝鋒打完（目標沒了），或命令被別人改掉（重新集結、玩家…）→ 自由衝鋒
			if squad_order[s] != Order.ATTACK or not _cav_tgt_ok(s):
				_cav_free(s)
			continue
		if _cav_plan[t] == CavPlan.CHARGE:
			_cav_opened[s] = true
			_cav_free(s)
			continue
		var foe := _cav_threat_for(s, threats)
		if foe >= 0:
			_cav_strike(s, foe)
			_ai_note(t, "騎兵隊%d 迎上敵騎隊%d" % [s, foe])
			continue
		if _cav_plan[t] != CavPlan.FLANK:
			continue
		if _cav_task[s] == CavTask.FLANK and _cav_tgt_ok(s) and (squad_order[s] == Order.MOVE or squad_order[s] == Order.HOLD):
			# 到了（隊員中心靠近集合點，或集結點已走到、隊伍停下）或繞太久 → 衝進去
			if _flat_dist(squad_center[s], _cav_wp[s]) < AI_FLANK_REACH or squad_order[s] == Order.HOLD \
					or battle_time - _cav_t0[s] > AI_FLANK_TIMEOUT:
				_cav_strike(s, _cav_tgt[s])
				_ai_note(t, "騎兵隊%d 從側翼衝進敵隊%d" % [s, _cav_tgt[s]])
			continue
		_cav_start_flank(s, t, e_foot, e_arc)


## 開場前要去迎的敵騎隊：已經貼上自己步兵／弓兵，或離開它自己的本隊、衝到自己弓兵或步兵附近
func _cav_threats(e_cav: Array[int], e_fa: Array[int], my_foot: Array[int], my_arc: Array[int]) -> Array[int]:
	var out: Array[int] = []
	for k in e_cav:
		var one: Array[int] = [k]
		if _any_gap_below(one, my_foot, AI_GUARD_HIT) or _any_gap_below(one, my_arc, AI_GUARD_HIT):
			out.append(k)
		elif not _any_gap_below(one, e_fa, AI_GUARD_SEP) \
				and (_any_gap_below(one, my_arc, AI_GUARD_ARC) or _any_gap_below(one, my_foot, AI_GUARD_FOOT)):
			out.append(k)
	return out


## 騎兵隊 s 該迎哪一隊敵騎（最近的；太遠不去，輕騎兵不迎重騎兵）；沒有回傳 -1
func _cav_threat_for(s: int, threats: Array[int]) -> int:
	var best := -1
	var bd := AI_GUARD_REACH
	for k in threats:
		if (_l_tags[squad_lo[s]] & Tag.SKIRMISH) != 0 and _is_heavy_cav_sq(k):
			continue
		var d := _sq_gap(s, k)
		if d < bd:
			bd = d
			best = k
	return best


## 騎兵隊 s 出發繞側翼：打自己這一側最外面那隊步兵的側面（標籤 avoid_spears、或開戰時知道對方長槍多：不挑長槍隊），沒有步兵就打弓兵
func _cav_start_flank(s: int, t: int, e_foot: Array[int], e_arc: Array[int]) -> void:
	var ce := _type_center(1 - t, MASK_INF | MASK_ARC)
	if ce == Vector3.INF:
		_cav_opened[s] = true      # 只剩騎兵：直接衝
		_cav_free(s)
		return
	# 敵軍的正面方向，side = 自己在敵軍的哪一側
	var fe := _army_center(t) - ce
	fe.y = 0.0
	fe = fe.normalized() if fe.length_squared() > 0.01 else Vector3(1, 0, 0)
	var re := Vector3(-fe.z, 0, fe.x)
	var side := signf((squad_center[s] - ce).dot(re))
	if side == 0.0:
		side = 1.0 if s % 2 == 0 else -1.0
	var cands: Array[int] = e_foot
	if (_l_tags[squad_lo[s]] & Tag.AVOID_SPEARS) != 0 or (deploy[t] != null and deploy[t].foe_spear):
		cands = e_foot.filter(func(f: int) -> bool: return not _is_spear_sq(f))
		if cands.is_empty():
			cands = e_arc
	if cands.is_empty():
		cands = e_foot if not e_foot.is_empty() else e_arc
	var pick := -1
	var bl := -1e9
	for f in cands:
		var l := (squad_center[f] - ce).dot(re) * side
		if l > bl:
			bl = l
			pick = f
	# 集合點：那隊旁邊、稍後方
	var lat := maxf(bl + squad_spread[pick] + AI_FLANK_OUT, AI_FLANK_OUT)
	var depth := (squad_center[pick] - ce).dot(fe) - 4.0
	var wp := terrain.clamp_to_map(ce + re * side * lat + fe * depth, 8.0)
	var c := squad_center[s]
	if _flat_dist(c, wp) < AI_FLANK_REACH * 1.5:
		_cav_strike(s, pick)
		_ai_note(t, "騎兵隊%d 直接衝敵隊%d" % [s, pick])
		return
	_cav_set(s, CavTask.FLANK, pick)
	_cav_wp[s] = wp
	var to := wp - c
	to.y = 0.0
	squad_facing[s] = to.normalized()
	_start_move(s, c, wp)
	_ai_note(t, "騎兵隊%d 繞%s翼去打敵%s隊%d" % [s, "右" if side > 0 else "左", U_NAMES[squad_type[pick]], pick])   # i18n:off


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _cav_tgt_ok(s: int) -> bool:
	var tg := _cav_tgt[s]
	return tg >= 0 and squad_alive[tg] > 0 and squad_order[tg] != Order.ROUT


## 衝進敵隊 tg：這一隊的開場衝鋒，之後不再繞
func _cav_strike(s: int, tg: int) -> void:
	_cav_opened[s] = true
	_cav_set(s, CavTask.STRIKE, tg)
	squad_order[s] = Order.ATTACK
	squad_tsq[s] = tg


## 自由衝鋒：跟「全軍衝鋒」同一個命令
func _cav_free(s: int) -> void:
	_cav_task[s] = CavTask.NONE
	if squad_order[s] != Order.CHARGE:
		_set_keep(s, false)
		squad_order[s] = Order.CHARGE


## 繞側翼的騎兵用馬的跑步速度趕路（跟著隊形走時，決策給的速度上限是步兵的 run_speed，馬會慢一半）。C++ 不用改
func _cav_flank_run() -> void:
	for s in squad_count:
		if _cav_task[s] != CavTask.FLANK or squad_order[s] != Order.MOVE:
			continue
		var i := _sq_head[s]
		while i != -1:
			var v := _mv_desired[i].length()
			if v > run_speed * 0.8:
				_mv_desired[i] *= U_RUN[UnitType.CAVALRY] * _l_spd[lo[i]] / v
			i = _sq_next[i]


## 這一隊是不是長槍隊（長桿武器：會截停騎兵、敵人貼近會退開保持距離；長槍、雙手長槍、長戟、長柄刀）
func _is_spear_sq(s: int) -> bool:
	return _is_foot(s) and _l_set[squad_lo[s]] > 0.0 and _l_backoff[squad_lo[s]] == 1


## 這一隊是不是重騎兵（盔甲受傷倍率 ≤ 1 − AI_HEAVY_ARMOR）
func _is_heavy_cav_sq(s: int) -> bool:
	return squad_type[s] == UnitType.CAVALRY and _l_armor[squad_lo[s]] <= 1.0 - AI_HEAVY_ARMOR + 0.001


## 做過開場衝鋒的騎兵隊（s → true），與每一方的開場打法 CavPlan
var _cav_opened := {}
var _cav_plan := [0, 0]


## 狂戰士（aggressive）：電腦指揮時不等對射，敵步兵／弓兵進到 AI_AGGRO_RANGE 內就自己衝
func _ai_aggressive(t: int) -> void:
	var foes := _select(1 - t, MASK_INF | MASK_ARC)
	if foes.is_empty():
		return
	for s in _select(t, MASK_INF):
		if (_l_tags[squad_lo[s]] & Tag.AGGRESSIVE) == 0 or squad_order[s] == Order.CHARGE or squad_order[s] == Order.ROUT:
			continue
		var one: Array[int] = [s]
		if _any_gap_below(one, foes, AI_AGGRO_RANGE):
			squad_order[s] = Order.CHARGE
			_set_keep(s, false)
			_ai_note(t, "狂戰士隊%d 看到敵人就衝" % s)


## 突擊步兵：推進、衝鋒的命令生效後，附近有持盾或持長槍的友軍隊就跟在後面（沒有就照常跟大家一起）
func _ai_assault_start(t: int) -> void:
	for s in _select(t, MASK_INF):
		if _rsv[s] == 1 and _ai_phase[t] >= 2:
			squad_order[s] = Order.HOLD      # 預備隊：步兵衝鋒時留在後面，由 _ai_reserve 決定何時投入
			_set_keep(s, true)
			continue
		if (_l_tags[squad_lo[s]] & Tag.ASSAULT) == 0 and not (deploy[t] != null and squad_dep[s] == BattleDeploy.Role.BREAKER):
			continue
		if _as_lead[s] < 0:
			_as_lead[s] = _as_pick_lead(s)
			if _as_lead[s] < 0:
				continue
			_ai_note(t, "突擊隊%d 跟在步兵隊%d 後面" % [s, _as_lead[s]])
		_as_t0[s] = battle_time
		_as_hit[s] = -1.0
		squad_order[s] = Order.HOLD
		_set_keep(s, true)      # 跟的時候只打身邊的敵人，不會一個一個被引出去
		_as_follow(s)


## 每 AS_TICK 秒：更新跟隨位置，或放出去衝
func _ai_assault(delta: float) -> void:
	_as_timer -= delta
	if _as_timer > 0.0:
		return
	_as_timer = AS_TICK
	for t in 2:
		if _as_go[t] and command_queue.is_empty():
			_as_go[t] = false
			_ai_assault_start(t)
		if deploy[t] != null and _ai_phase[t] >= 2:
			_ai_reserve(t)
	for s in squad_count:
		if _as_lead[s] < 0:
			continue
		var t := squad_team[s]
		if squad_alive[s] <= 0 or squad_order[s] != Order.HOLD or not _ai_new(t):
			_as_lead[s] = -1        # 潰散、有別的命令、改由玩家指揮：不再管這一隊
			_set_keep(s, false)
			continue
		if squad_alive[_as_lead[s]] <= 0 or squad_order[_as_lead[s]] == Order.ROUT:
			_as_lead[s] = _as_pick_lead(s)
			_as_hit[s] = -1.0
		var why := ""
		if _as_lead[s] < 0:
			why = "前面沒有友軍"   # i18n:off 開發者紀錄
		elif _any_gap_below([s] as Array[int], _select(1 - t, MASK_ALL), AS_NEAR):
			why = "敵人貼身"   # i18n:off 開發者紀錄
		elif _ai_phase[t] >= 2 and battle_time - _as_t0[s] >= AS_WAIT_MAX:
			why = "等太久"   # i18n:off 開發者紀錄
		elif _as_hit[s] < 0.0:
			if _any_gap_below([_as_lead[s]] as Array[int], _select(1 - t, MASK_ALL), 1.0):
				_as_hit[s] = battle_time
		elif battle_time - _as_hit[s] >= AS_DELAY:
			why = "前排接敵"   # i18n:off 開發者紀錄
		if why == "":
			_as_follow(s)
			continue
		_as_lead[s] = -1
		_set_keep(s, false)
		squad_order[s] = Order.CHARGE
		_ai_note(t, "突擊隊%d 衝鋒（%s，等了 %.1f 秒）" % [s, why, battle_time - _as_t0[s]])


## 預備隊投入：前排接敵 RSV_DELAY 秒後、有步兵隊潰散、敵人逼近、或等太久
func _ai_reserve(t: int) -> void:
	for s in squad_count:
		if squad_team[s] != t or _rsv[s] != 1 or not _ai_new(t):
			continue
		if squad_alive[s] <= 0 or squad_order[s] == Order.ROUT:
			_rsv[s] = 2
			continue
		if squad_order[s] != Order.HOLD:
			continue
		var why := ""
		if _ai_contact_t[t] >= 0.0 and battle_time - _ai_contact_t[t] >= _rsv_delay[t]:
			why = "前排接敵"   # i18n:off 開發者紀錄
		elif battle_time - _ai_inf_t[t] >= RSV_WAIT_MAX:
			why = "等太久"   # i18n:off 開發者紀錄
		elif _any_gap_below([s] as Array[int], _select(1 - t, MASK_ALL), RSV_NEAR):
			why = "敵人逼近"   # i18n:off 開發者紀錄
		else:
			for k in squad_count:
				if squad_team[k] == t and _is_foot(k) and squad_order[k] == Order.ROUT:
					why = "有隊潰散"   # i18n:off 開發者紀錄
		if why == "":
			continue
		_rsv[s] = 2
		_set_keep(s, false)
		squad_order[s] = Order.CHARGE
		_ai_note(t, "預備隊%d 投入（%s）" % [s, why])


## 挑前排：最近的持盾或持長槍步兵隊（自己不是突擊步兵、沒潰散）；沒有就 -1
func _as_pick_lead(s: int) -> int:
	var best := -1
	var bs := 1e9
	for k in _select(squad_team[s], MASK_INF):
		var l := squad_lo[k]
		if k == s or _rsv[k] == 1 or (_l_tags[l] & Tag.ASSAULT) != 0 or (_l_shield[l] == 0 and _l_set[l] <= 0.0):
			continue
		var d := Vector2(squad_center[k].x - squad_center[s].x, squad_center[k].z - squad_center[s].z).length()
		if d > AS_LEAD_R:
			continue
		for o in squad_count:
			if o != s and _as_lead[o] == k:
				d += AS_LEAD_SHARE
		if d < bs:
			bs = d
			best = k
	return best


## 集結點放在前排中心的後方（背對最近的敵隊）
func _as_follow(s: int) -> void:
	var c := squad_center[_as_lead[s]]
	var to := Vector3.ZERO
	var bd := 1e9
	for k in _select(1 - squad_team[s], MASK_INF | MASK_ARC):
		var v := Vector3(squad_center[k].x - c.x, 0, squad_center[k].z - c.z)
		if v.length_squared() < bd:
			bd = v.length_squared()
			to = v
	var fwd := to.normalized() if to.length_squared() > 0.01 else squad_facing[s]
	squad_facing[s] = fwd
	squad_anchor[s] = terrain.clamp_to_map(Vector3(c.x, 0, c.z) - fwd * AS_GAP, 6.0)


func _cav_set(s: int, task: int, tg: int) -> void:
	# 電腦指揮官的騎兵出任務就排楔形（衝撞加成依實際排列縮放；繞側翼途中保持陣型，衝進去時正好排好）
	if task != CavTask.NONE and not _ai_noform[squad_team[s]] and squad_form[s] != Form.WEDGE:
		squad_form[s] = Form.WEDGE
		_rearrange([s] as Array[int])
	# 繞側翼途中保持陣型（只理會貼身的敵人），不然經過敵陣線邊緣就被拉進正面混戰；衝進去時放開
	_set_keep(s, task == CavTask.FLANK)
	_cav_task[s] = task
	_cav_tgt[s] = tg
	_cav_t0[s] = battle_time


## 步兵要衝鋒了：擋箭的盾牆放下改回橫隊（盾牆移動只有半速）；擋騎兵的留著，由 _ai_walls 決定何時收
func _ai_unwall_arrow(t: int) -> void:
	for s in squad_count:
		if squad_team[s] == t and _ai_wall[s] == AiWall.ARROW:
			_ai_set_wall(s, AiWall.NONE)


func _ai_set_wall(s: int, w: int) -> void:
	_ai_wall[s] = w
	_ai_wall_t[s] = battle_time
	var f := Form.SHIELDWALL if w != AiWall.NONE else Form.LINE
	if squad_form[s] != f:
		squad_form[s] = f
		_rearrange([s] as Array[int])


## 堅守的電腦軍隊（2026-12-15）：堅守＝保持陣型與紀律，不是永遠站著。全部在小隊層、每 army_think 秒判斷一次：
## - 開戰全軍堅守（只打身邊的敵人、打完回位，不追擊）。
## - 騎兵威脅（敵方以騎兵為主，或敵騎兵隊進到步兵 STAND_CAV_NEAR 內）：守住，持盾長槍兵排盾牆；推進中的就地停下。
## - 遠程威脅（敵方弓兵戰力比步兵＋騎兵大，或只剩弓兵）：步兵排緊密陣型、保持陣型往最近的敵弓兵推進。
## - 敵方以步兵為主：我方步兵戰力 ≥ 敵方步兵＋騎兵 × STAND_ADV_RATIO 才推進，否則守住。
## - 推進＝整隊列隊移動（士兵仍只打身邊的敵人），碰到敵隊就整隊攻擊那一隊（_st_engage），打完或對方潰散就列隊繼續推進，不追潰兵。
## - 守住時被敵步兵／弓兵貼上來也整隊反擊那一隊，打完回原陣地；敵騎兵不反擊出去。
## - 推進時弓兵也跟著往前，停在離最近的敵隊 STAND_ARC_STOP 處放箭。
## - 撤退：敵方不是以騎兵為主、全軍戰力 < 敵方 × STAND_RETREAT_RATIO、敵人還沒貼近時，全軍保持隊形面向敵人後退 STAND_RETREAT_STEP，最多 STAND_RETREAT_MAX 次。
##   潰散仍由士氣系統負責，跟這個無關。
## 戰力是粗估（小隊層，不看個別士兵）：活著人數 × 兵種生命 × 生命倍率 ÷ 盔甲受傷倍率 × 近戰每秒傷害，弓兵 ×0.7、騎兵 ×1.5。
func _ai_stand(t: int) -> void:
	if not _ai_stood[t]:
		_ai_stood[t] = true
		issue_stand(t, true, Vector3.ZERO, MASK_ALL)
	if battle_time < 2.0:
		return
	var foe := 1 - t
	var e_inf := _team_power(foe, MASK_INF)
	var e_arc := _team_power(foe, MASK_ARC)
	var e_cav := _team_power(foe, MASK_CAV)
	var m_inf := _team_power(t, MASK_INF)
	var m_all := m_inf + _team_power(t, MASK_ARC) + _team_power(t, MASK_CAV)
	var e_all := e_inf + e_arc + e_cav
	if e_all <= 0.0:
		return
	var ranged := e_arc > e_inf + e_cav
	var cav_main := e_cav >= e_inf and e_cav >= e_arc
	# 撤退：明顯打不過、敵人還沒貼上來；敵方以騎兵為主時不退（跑不贏騎兵，退了只會丟掉陣地）
	if not cav_main and _st_retreats[t] < STAND_RETREAT_MAX and battle_time - _st_retreat_t[t] > 12.0 \
			and m_all < e_all * STAND_RETREAT_RATIO and not _enemy_near_squads(t, 20.0):
		_st_retreats[t] += 1
		_st_retreat_t[t] = battle_time
		var back := _army_center(t) - _army_center(foe)
		back.y = 0.0
		back = back.normalized() if back.length_squared() > 0.01 else Vector3(signf(rear_x[t]), 0, 0)
		for s in _select(t, MASK_ALL):
			_set_stand(s, true)
			var from := squad_anchor[s] if squad_order[s] != Order.MOVE else squad_goal[s]
			_start_move(s, from, terrain.clamp_to_map(from + back * STAND_RETREAT_STEP, 6.0))
		_ai_note(t, "戰力 %.0f 對 %.0f，保持隊形後退 %d m（第 %d 次）" % [m_all, e_all, int(STAND_RETREAT_STEP), _st_retreats[t]])
		return
	var adv := not cav_main and (ranged or m_inf >= (e_inf + e_cav) * STAND_ADV_RATIO)
	var cav_near := _st_cav_near(t)
	if not adv or cav_near:
		# 守住：推進中的就地停下；敵人逼近時持盾長槍兵排盾牆
		for s in _select(t, MASK_ALL):
			if squad_order[s] == Order.MOVE and battle_time - _st_retreat_t[t] > 12.0:
				squad_order[s] = Order.HOLD
			_st_engage(s, foe, false, cav_near)
		if _enemy_near_squads(t, 24.0) or cav_near:
			_ai_hold_walls(t)
		if adv != _st_adv[t] or cav_near:
			_st_adv[t] = false
		return
	if not _st_adv[t]:
		_st_adv[t] = true
		_ai_note(t, "%s：保持隊形推進" % ("敵方以弓兵為主" if ranged else "我方步兵佔優"))
	# 弓兵跟著往前，停在離最近的敵隊 STAND_ARC_STOP 處放箭（不然留在原地射不到）
	for s in _select(t, MASK_ARC):
		var at := [-1, -1]
		var ag := _st_gap(s, foe, false, at)
		if at[0] < 0:
			continue
		if ag < STAND_ARC_STOP:
			if squad_order[s] == Order.MOVE:
				squad_order[s] = Order.HOLD
			continue
		if squad_order[s] == Order.HOLD and ag < STAND_ARC_STOP + 8.0:
			continue
		var ad := squad_center[at[0]] - squad_center[s]
		ad.y = 0.0
		if ad.length_squared() < 0.01:
			continue
		ad = ad.normalized()
		squad_facing[s] = ad
		var ag_goal := terrain.clamp_to_map(squad_center[s] + ad * (ag - STAND_ARC_STOP + 4.0), 6.0)
		ag_goal.y = 0.0
		if squad_order[s] == Order.MOVE:
			squad_goal[s] = ag_goal
		else:
			_start_move(s, squad_anchor[s], ag_goal)
	var mask := MASK_INF | (MASK_CAV if ranged else 0)
	for s in _select(t, mask):
		if _st_engage(s, foe, true, false):
			continue
		var tgt := [-1, -1]
		var gap := _st_gap(s, foe, ranged, tgt)
		if tgt[1] < 0:
			continue
		if squad_order[s] == Order.HOLD and gap < STAND_REENGAGE:
			continue
		var g := squad_center[tgt[1]]
		var dir := g - squad_center[s]
		dir.y = 0.0
		if dir.length_squared() < 0.01:
			continue
		dir = dir.normalized()
		squad_facing[s] = dir
		if _ai_wall[s] != AiWall.NONE:
			_ai_set_wall(s, AiWall.NONE)
		if squad_type[s] != UnitType.CAVALRY and not _ai_noform[t] and squad_form[s] != Form.TIGHT:
			squad_form[s] = Form.TIGHT        # 緊密陣型推進（隊形位置跟著集結點走，不用重排）
		var goal := terrain.clamp_to_map(Vector3(g.x, 0, g.z), 6.0)
		if squad_order[s] == Order.MOVE:
			squad_goal[s] = goal
		else:
			_start_move(s, squad_anchor[s], goal)


## 堅守的小隊接戰：碰到敵隊（STAND_CONTACT 內）就整隊攻擊那一隊（攻擊指定敵隊：士兵打那一隊，不各自滿場追），
## 那一隊被打光或潰散就停手重新列隊（不追潰兵）：推進中的在原地列隊，守位的回原本的陣地。
## 敵騎兵不反擊出去（騎兵撞完會跑開，追出去陣型就散了），照堅守只打身邊的；騎兵逼近時攻擊中的也停手回陣地。
## 回傳 true = 這個小隊正在接戰（推進邏輯這次不要動它）。
func _st_engage(s: int, foe: int, advancing: bool, cav_near: bool) -> bool:
	if squad_order[s] == Order.ATTACK:
		var ts := squad_tsq[s]
		if not cav_near and ts >= 0 and squad_alive[ts] > 0 and squad_order[ts] != Order.ROUT:
			return true
		squad_order[s] = Order.HOLD
		if advancing:
			squad_anchor[s] = Vector3(squad_center[s].x, 0, squad_center[s].z)
			squad_off[s] = Vector2.ZERO
	if cav_near:
		return false
	var tgt := [-1, -1]
	var gap := _st_gap(s, foe, false, tgt)
	if tgt[0] < 0 or gap >= (STAND_CONTACT_NEXT if advancing else STAND_CONTACT) or squad_type[tgt[0]] == UnitType.CAVALRY:
		return false
	if squad_order[s] == Order.MOVE:
		squad_order[s] = Order.HOLD
		squad_anchor[s] = Vector3(squad_center[s].x, 0, squad_center[s].z)
	if squad_order[s] != Order.HOLD:
		return false
	squad_order[s] = Order.ATTACK
	squad_tsq[s] = tgt[0]
	return true


## 陣營 t 的戰力粗估（見 _ai_stand 上面的說明）
func _team_power(t: int, mask: int) -> float:
	var sum := 0.0
	for s in _select(t, mask):
		var ut := squad_type[s]
		var w := 0.7 if ut == UnitType.ARCHER else (1.5 if ut == UnitType.CAVALRY else 1.0)
		var l := squad_lo[s]
		var dps := (_l_dmg_min[l] + _l_dmg_max[l]) / maxf(0.2, _l_cd_min[l] + _l_cd_max[l])
		sum += squad_alive[s] * U_HP[ut] * _l_hpm(l) / maxf(0.05, _l_armor[l]) * dps * w
	return sum


func _l_hpm(l: int) -> float:
	return float(UnitDefs.get_def(l).get("hp_mult", 1.0))


## 小隊 s 離最近的敵隊多遠（中心距離扣掉雙方散開半徑）；out[1] = 推進目標（ranged 時優先敵弓兵隊）
func _st_gap(s: int, foe: int, ranged: bool, out: Array) -> float:
	var best := 1e9
	var best_arc := 1e9
	for e in _select(foe, MASK_ALL):
		var d := Vector2(squad_center[e].x - squad_center[s].x, squad_center[e].z - squad_center[s].z).length() \
			- squad_spread[e] - squad_spread[s]
		if d < best:
			best = d
			out[0] = e
		if squad_type[e] == UnitType.ARCHER and d < best_arc:
			best_arc = d
			out[1] = e
	if not ranged or out[1] < 0:
		out[1] = out[0]
	return best


## 有沒有敵騎兵隊進到我方步兵隊 STAND_CAV_NEAR 內
func _st_cav_near(t: int) -> bool:
	for e in _select(1 - t, MASK_CAV):
		for s in _select(t, MASK_INF):
			if squad_center[e].distance_to(squad_center[s]) - squad_spread[e] < STAND_CAV_NEAR:
				return true
	return false


## 守位的電腦軍隊等到敵人逼近要迎戰時：持盾的長槍兵（會邊退邊刺的武器）排盾牆迎上去，不再散開衝出去。
## 以前守位的槍盾被衝過來的劍盾撞進貼身距離，劍盾只死約 5 人、槍盾全滅（約 1.4:10）；排盾牆後長槍的距離才發揮得出來。
## 守位模式不跑 _ai_walls，所以這面盾牆一直留到潰散（潰散時 _ai_walls 不會收，但潰散中本來就不舉盾）。
func _ai_hold_walls(t: int) -> void:
	if _ai_noform[t]:
		return
	for s in squad_count:
		if squad_team[s] == t and squad_alive[s] > 0 and squad_type[s] == UnitType.INFANTRY \
				and _l_backoff[squad_lo[s]] == 1 and can_shieldwall(s) and _ai_wall[s] == AiWall.NONE:
			_ai_set_wall(s, AiWall.HOLD)


## 電腦指揮官的盾牆：擋箭、擋騎兵衝鋒（每 army_think 秒一次）
func _ai_walls(t: int) -> void:
	if _ai_noform[t]:
		return
	# 敵騎隊的平均速度（隊員速度平均），沒潰散、還活著的
	var cav: Array[int] = []
	var cav_v: Array[Vector3] = []
	for e in _select(1 - t, MASK_CAV):
		var sum := Vector3.ZERO
		var n := 0
		var j := _sq_head[e]
		while j != -1:
			sum += vel[j]
			n += 1
			j = _sq_next[j]
		if n > 0:
			cav.append(e)
			cav_v.append(sum / n)
	var e_foot := _select(1 - t, MASK_INF | MASK_ARC)
	for s in _select(t, MASK_INF, true):
		if squad_order[s] == Order.ROUT and _ai_wall[s] != AiWall.NONE:
			_ai_set_wall(s, AiWall.NONE)      # 潰散了：集結回來時是橫隊
	for s in _select(t, MASK_INF):
		if not can_shieldwall(s):
			continue
		var w := _ai_wall[s]
		var c := squad_center[s]
		# 正朝這隊衝過來、或已經貼上的敵騎（取最近的）
		var threat := -1
		var td := 1e9
		var near_cav := false
		for k in cav.size():
			var e := cav[k]
			var gap := _sq_gap(s, e)
			if gap < AI_WALL_CAV_KEEP:
				near_cav = true
			var to := Vector3(c.x - squad_center[e].x, 0, c.z - squad_center[e].z)
			var d := to.length()
			if gap < AI_WALL_CAV_R and d > 0.01 and cav_v[k].dot(to / d) > AI_WALL_CAV_CLOSING and gap < td:
				td = gap
				threat = cav[k]
		var one: Array[int] = [s]
		var in_melee := _any_gap_below(one, e_foot, 2.0)
		if w == AiWall.CAV:
			if threat >= 0 or near_cav:
				_ai_wall_t[s] = battle_time
			if battle_time - _ai_wall_t[s] >= AI_WALL_CAV_CLEAR:
				_ai_set_wall(s, AiWall.NONE)
				if _ai_phase[t] >= 2:
					squad_order[s] = Order.CHARGE
				_ai_note(t, "步兵隊%d 收起盾牆（敵騎走了）" % s)
			elif squad_order[s] != Order.HOLD and squad_order[s] != Order.ROUT:
				# 被全軍命令改成衝鋒等：敵騎還在，繼續守住
				squad_order[s] = Order.HOLD
				squad_anchor[s] = Vector3(c.x, 0, c.z)
			continue
		if threat >= 0 and not in_melee and squad_order[s] != Order.ROUT and _ai_phase[t] < 2:
			# 停下、轉向敵騎排盾牆
			var to := squad_center[threat] - c
			to.y = 0.0
			if to.length_squared() > 0.01:
				squad_facing[s] = to.normalized()
			squad_order[s] = Order.HOLD
			squad_anchor[s] = Vector3(c.x, 0, c.z)
			_ai_wall_cav[s] = threat
			_ai_set_wall(s, AiWall.CAV)
			_ai_note(t, "步兵隊%d 轉向敵騎隊%d 排盾牆（%.0f m）" % [s, threat, td])
			continue
		if squad_order[s] != Order.HOLD or _ai_phase[t] >= 2:
			if w == AiWall.ARROW:
				_ai_set_wall(s, AiWall.NONE)
			continue
		if squad_hit_t[s] > 0.0:          # 真的中箭才排盾牆（看到箭飛來先舉盾不算）
			if w == AiWall.NONE:
				_ai_set_wall(s, AiWall.ARROW)
				_ai_note(t, "步兵隊%d 中箭，原地排盾牆" % s)
			else:
				_ai_wall_t[s] = battle_time
		elif w == AiWall.ARROW and battle_time - _ai_wall_t[s] >= AI_WALL_ARROW_QUIET:
			_ai_set_wall(s, AiWall.NONE)
			_ai_note(t, "步兵隊%d 放下盾牆（沒再中箭）" % s)


func _ai_note(t: int, msg: String) -> void:
	if _ai_log:
		print("[ai] t=%.1f %s軍 %s" % [battle_time, "藍" if t == 0 else "紅", msg])


## 步兵騎兵衝出去之後，射程內沒有敵人的弓兵隊往前移，直到最近的敵方步兵／弓兵隊在約 0.7 倍射程內再站定放箭
## （以前停在原地：衝鋒後交戰線常常在射程外，大部分弓兵站著發呆，要等 45 秒後才壓上去）。
## 不追騎兵（跑得快、會繞），也不走到自己步兵前面：最遠走到己方最前面那隊步兵後方 6 公尺
func _ai_archers_close_in(t: int) -> void:
	for s in squad_count:
		if squad_team[s] != t or squad_alive[s] <= 0 or squad_type[s] != UnitType.ARCHER or squad_order[s] != Order.HOLD:
			continue
		var c := squad_center[s]
		var e := -1
		var ed := 1e9
		for k in squad_count:
			if squad_team[k] == t or squad_alive[k] <= 0 or squad_type[k] == UnitType.CAVALRY:
				continue
			var dk := maxf(Vector2(squad_center[k].x - c.x, squad_center[k].z - c.z).length() - squad_spread[k], 0.0)
			if dk < ed:
				ed = dk
				e = k
		if e < 0 or ed <= ARCHER_RANGE * 0.85:
			continue
		var to := squad_center[e] - c
		to.y = 0.0
		var dir := to.normalized()
		var adv := ed - ARCHER_RANGE * 0.7
		# 己方步兵最前緣（沿前進方向）：弓兵不超過它後方 6 公尺
		var front := -1e9
		for k in squad_count:
			if squad_team[k] == t and squad_alive[k] > 0 and (squad_type[k] == UnitType.INFANTRY or squad_type[k] == UnitType.SWORDSMAN):
				front = maxf(front, (squad_center[k] - c).dot(dir))
		if front > -1e8:
			adv = minf(adv, front - 6.0)
		if adv < 3.0:
			continue
		squad_facing[s] = dir
		_start_move(s, squad_anchor[s], terrain.clamp_to_map(squad_anchor[s] + dir * adv, 6.0))


## 衝鋒令只下一次，之後才變成守位的小隊會漏掉、整場站著不動；兩邊都剩這種小隊時就永遠打不完。這裡把它們補進衝鋒：
## - 箭或投矛用完、整隊變步兵的弓兵隊：變成步兵時，步兵的衝鋒令早就下過了
## - 全軍衝鋒之後，潰散又集結回來的弓兵隊（BattleMorale._rally 讓弓兵原地守位）
## 正在排盾牆擋騎兵的不動，由 _ai_walls 收盾牆時再衝
func _ai_idle_charge(t: int) -> void:
	for s in squad_count:
		if squad_team[s] == t and squad_alive[s] > 0 and squad_order[s] == Order.HOLD and _as_lead[s] < 0 and not (_rsv[s] == 1 and _ai_new(t)) \
				and (_is_foot(s) and _ai_wall[s] != AiWall.CAV or squad_type[s] == UnitType.ARCHER and _ai_phase[t] == 3):
			squad_order[s] = Order.CHARGE


func _ai_charge(t: int, mask: int) -> void:
	_ai_phase[t] = 2 if mask != MASK_ALL else 3
	_ai_charge_t[t] = battle_time
	_ai_charged[t] = true
	_enemy_charged = true
	issue_order(t, Order.CHARGE, Vector3.ZERO, Vector3.ZERO, mask)
	if mask != MASK_ALL:
		issue_halt(t, MASK_ALL & ~mask)     # 沒衝鋒的（弓兵）停在原地放箭


## 陣營 t 所有活著士兵的平均位置
func _army_center(t: int) -> Vector3:
	var c := Vector3.ZERO
	var n := 0
	for s in squad_count:
		if squad_team[s] == t and squad_alive[s] > 0:
			c += squad_center[s] * squad_alive[s]
			n += squad_alive[s]
	return c / maxf(n, 1)


## 有沒有敵方士兵（或敵方玩家）進入陣營 t 任一小隊集結點的 r 公尺內
func _enemy_near_squads(t: int, r: float) -> bool:
	var r2 := r * r
	for s in squad_count:
		if squad_team[s] != t or squad_alive[s] <= 0:
			continue
		var a := squad_anchor[s]
		if player != null and player.team != t and not player.dead and a.distance_squared_to(player.global_position) < r2:
			return true
		# 先用敵方小隊中心＋散開半徑粗篩，再看隊員
		for e in squad_count:
			if squad_team[e] == t or squad_alive[e] <= 0:
				continue
			var re := r + squad_spread[e]
			if Vector2(squad_center[e].x - a.x, squad_center[e].z - a.z).length_squared() > re * re:
				continue
			var j := _sq_head[e]
			while j != -1:
				if a.distance_squared_to(pos[j]) < r2:
					return true
				j = _sq_next[j]
	return false


## 玩家所屬陣營（沒有玩家時當作 0，只影響「誰會把玩家當目標」這類判斷）
## 玩家的地形移動倍率（2026-12-18 Leo，國家 × 地形表）：照玩家所屬國家（戰鬥設定那一方的國家；沒設國家就看那一方軍隊裡人數最多的國家）。
## 回傳「國家倍率 ÷ 地形倍率」，乘在地形的 move_factor 後面；國家沒寫這種地形、找不到國家 = 1（照地形預設）。
## 騎鹿在雪地另看坐騎（Horse.mount_snow_mult）
var _pl_ground := Vector2.ONE
var _pl_ground_team := -9
func player_ground_mult(cav: bool) -> float:
	if terrain == null or player == null:
		return 1.0
	if _pl_ground_team != player.team:
		_pl_ground_team = player.team
		_pl_ground = Vector2.ONE
		var ts: Dictionary = (TroopTree.faction(_side_nation(player.team)).get("terrain_speed", {}) as Dictionary).get(terrain.type_key(), {})
		if not ts.is_empty() and terrain.ground_speed > 0.0 and terrain.cav_ground_speed > 0.0:
			_pl_ground = Vector2(float(ts.get("foot", terrain.ground_speed)) / terrain.ground_speed,
					float(ts.get("cav", terrain.cav_ground_speed)) / terrain.cav_ground_speed)
	return _pl_ground.y if cav else _pl_ground.x


## 一方的國家 id：戰鬥設定選的國家；沒有就數那一方軍隊每列兵種（tt:國家:兵種）的人數，取最多的
func _side_nation(t: int) -> String:
	var st = GameConfig.setup
	if st == null or t < 0 or t > 1:
		return ""
	if str(st.nation[t]) != "":
		return str(st.nation[t])
	var n := {}
	for r in st.armies[t]:
		var lid := str(r.get("loadout", ""))
		if lid.begins_with("tt:"):
			var nid := lid.get_slice(":", 1)
			n[nid] = int(n.get(nid, 0)) + int(r.get("count", 0))
	var best := ""
	for nid in n:
		if best == "" or int(n[nid]) > int(n[best]):
			best = nid
	return best


func player_team() -> int:
	return player.team if player != null else 0


func _squad_tick(delta: float) -> void:
	var pending := command_queue.duplicate()
	command_queue.clear()
	for cmd in pending:
		_apply_command(cmd)
		_player_led = _player_led or (player != null and cmd["team"] == player.team)
	_march(delta)
	for s in squad_count:
		squad_timer[s] -= delta
		if squad_timer[s] > 0.0:
			continue
		squad_timer[s] = squad_think
		if squad_order[s] == Order.FOLLOW and player != null:
			var pf := player.facing
			squad_facing[s] = pf
			squad_anchor[s] = _place(player.global_position - pf * 8.0, pf, squad_off[s])
			if siege != null:
				squad_zone[s] = _point_zone(player.global_position)
				if squad_zone[s] == SiegeMap.Zone.WALL:
					squad_anchor[s] = _wall_rally(s, player.global_position)
		elif squad_order[s] == Order.ATTACK:
			var ts := squad_tsq[s]
			if ts < 0 or ts >= squad_count or squad_alive[ts] <= 0:
				squad_order[s] = Order.CHARGE     # 目標小隊被消滅：改成自由衝鋒
		if siege == null and is_standing(s) and GameConfig.stand_refill_enabled:
			_stand_refill(s)


## 堅守後排補位（Leo 2026-12-17）：堅守的小隊前排有人倒下，就讓後面的人往前補上空位，前排一直有人頂著。
## 小隊活著 n 人時槽位 0..n-1 要有人：最前面的空位先找同一縱列正後方的人往前一格（橫隊、緊密、鬆散、盾牆
## 每列 5 人，k+5 就是正後方），整條縱列依序往前推；那一列後面沒人了，就由最後面的人補。楔形沒有縱列，直接由最後面的人補。
## 只改槽位編號（slot），士兵自己走過去；C++ 與 GDScript 參考版都照 slot 讀，所以兩版照樣一致，C++ 不用改。
func _stand_refill(s: int) -> void:
	var occ := {}
	var n := 0
	var top := -1
	var j := _sq_head[s]
	while j != -1:
		occ[slot[j]] = j
		top = maxi(top, slot[j])
		n += 1
		j = _sq_next[j]
	if top < n:
		return       # 槽位 0..n-1 都有人
	var cols := squad_form[s] != Form.WEDGE
	var h := 0
	while h < n:
		if occ.has(h):
			h += 1
			continue
		var c := -1
		if cols:
			var k := h + 5
			while k <= top:
				if occ.has(k):
					c = k
					break
				k += 5
		if c < 0:
			while not occ.has(top):
				top -= 1
			c = top
		var who: int = occ[c]
		occ.erase(c)       # 他原本那一格變成新的空位：同一縱列後面的人接著往前（c > h，往下掃到時再補）
		occ[h] = who
		slot[who] = h
		h += 1


## 舉盾（全自動，只在野戰）：更新每個小隊的舉盾狀態，有變才寫進隊員的 guard（C++ 與 GDScript 兩版都只讀 guard）。
## 盾牆：一直朝小隊面向舉盾。敵騎（或騎馬的玩家）正朝步兵衝來：朝騎兵舉盾。被箭射中（_on_arrow_guard）：朝射手舉盾。
func _guard_tick(delta: float) -> void:
	if siege != null:
		for s in squad_count:
			squad_guard_t[s] = maxf(squad_guard_t[s] - delta, 0.0)
			squad_hit_t[s] = maxf(squad_hit_t[s] - delta, 0.0)
		_siege_guard()
		return
	for s in squad_count:
		squad_guard_t[s] = maxf(squad_guard_t[s] - delta, 0.0)
		squad_hit_t[s] = maxf(squad_hit_t[s] - delta, 0.0)
		squad_brace_t[s] = maxf(squad_brace_t[s] - delta, 0.0)
	# 敵騎衝鋒偵測：騎兵小隊的平均速度（隊員速度平均）朝步兵小隊接近得夠快
	var cav := PackedInt32Array()
	var cav_v := PackedVector3Array()
	for e in squad_count:
		if squad_type[e] != UnitType.CAVALRY or squad_alive[e] <= 0:
			continue
		var sum := Vector3.ZERO
		var n := 0
		var j := _sq_head[e]
		while j != -1:
			sum += vel[j]
			n += 1
			j = _sq_next[j]
		if n > 0:
			cav.append(e)
			cav_v.append(sum / n)
	var pl_cav := player != null and not player.dead and player.mounted
	var pl_v := player.move_velocity() if pl_cav else Vector3.ZERO
	for s in squad_count:
		var st := squad_type[s]
		if squad_alive[s] <= 0 or (st != UnitType.INFANTRY and st != UnitType.SWORDSMAN) or _l_shield[squad_lo[s]] == 0:
			continue
		var c := squad_center[s]
		var reach := BRACE_RANGE + squad_spread[s]
		for k in cav.size():
			var e := cav[k]
			if squad_team[e] == squad_team[s]:
				continue
			var to := Vector3(c.x - squad_center[e].x, 0, c.z - squad_center[e].z)
			var d := to.length()
			if d < reach and d > 0.01 and cav_v[k].dot(to / d) > BRACE_CLOSING:
				squad_brace_t[s] = BRACE_TIME
				squad_brace_dir[s] = -to / d
		if pl_cav and player.team != squad_team[s]:
			var pp := player.global_position
			var to2 := Vector3(c.x - pp.x, 0, c.z - pp.z)
			var d2 := to2.length()
			if d2 < reach and d2 > 0.01 and pl_v.dot(to2 / d2) > BRACE_CLOSING:
				squad_brace_t[s] = BRACE_TIME
				squad_brace_dir[s] = -to2 / d2
	# 寫進隊員（只有狀態或方向變了的小隊才重寫）
	var dirty := false
	for s in squad_count:
		var want := Vector3.ZERO
		if squad_alive[s] > 0 and squad_order[s] != Order.ROUT:      # 潰散中不舉盾
			if squad_form[s] == Form.SHIELDWALL and _l_shield[squad_lo[s]] == 1:
				var f := squad_facing[s]
				want = Vector3(f.x, Guard.WALL, f.z)
			elif squad_brace_t[s] > 0.0 and _l_shield[squad_lo[s]] == 1:
				var b := squad_brace_dir[s]
				want = Vector3(b.x, Guard.STEADY, b.z)
			elif squad_guard_t[s] > 0.0:
				# 擋箭不看小隊的代表配置：混編隊（弓箭手、狂戰士）裡有盾的人都舉（2026-12-28 Leo），沒盾的人下面寫 0
				var g := squad_guard_dir[s]
				# 步兵中箭後舉盾要減速（照舊）；只是看到箭飛來先舉盾的不減速（照小隊命令照常前進、衝鋒）
				var slow := squad_type[s] != UnitType.CAVALRY and squad_hit_t[s] > 0.0
				want = Vector3(g.x, Guard.ARROW if slow else Guard.STEADY, g.z)
		if want == _sq_guard_set[s]:
			continue
		_sq_guard_set[s] = want
		dirty = true
		var j := _sq_head[s]
		while j != -1:
			# 盾已經破了的人不舉；弓弩、投矛兵還有彈藥時不舉盾、繼續對射，用完才換成步兵配置舉盾近戰（2026-12-28 Leo）
			guard[j] = want if _l_shield[lo[j]] == 1 and (utype[j] != UnitType.ARCHER or want.y == Guard.WALL) else Vector3.ZERO
			j = _sq_next[j]
	if _guard_dbg and Engine.get_physics_frames() % 120 == 0:
		var kc := [0, 0, 0, 0, 0, 0, 0, 0]
		for j in guard_list:
			if state[j] != State.DEAD:
				kc[int(guard[j].y) + 4 * team[j]] += 1
		print("[guard] t=%.0f 藍 擋箭%d 不減速%d 盾牆%d　紅 擋箭%d 不減速%d 盾牆%d" % [battle_time, kc[1], kc[2], kc[3], kc[5], kc[6], kc[7]])
	if dirty:
		guard_list = PackedInt32Array()
		for s in squad_count:
			if _sq_guard_set[s] == Vector3.ZERO:
				continue
			var j := _sq_head[s]
			while j != -1:
				guard_list.append(j)
				j = _sq_next[j]


## 攻城舉盾推進（2026-12-14 Leo：D 國重步兵）：帶 shield_advance 標籤、盾還在的攻方士兵，在城外地面上
## （往雲梯走、梯腳排隊）一律朝城牆舉盾（Guard.STEADY 不減速）擋牆上射下來的箭；上了牆頂或出手時不舉，梯子上見 _ladder_shield
## 守牆舉盾（同一個標籤，Leo 同意）：當守方站在牆頂時朝城外舉盾擋攻方的箭，目標近到 SIEGE_GUARD_NEAR 內就放下盾近戰；出城追擊後不舉
## 2026-12-28 Leo：其他有盾的守軍（弓弩兵除外）在牆頂也舉，但爬梯的人快到梯頂（SIEGE_GUARD_NEAR 內）就放下盾近戰
func _siege_guard() -> void:
	var att := siege_attacker
	var changed := false
	var want := Vector3(1, Guard.STEADY, 0)
	var want_d := Vector3(-1, Guard.STEADY, 0)
	for i in count:
		var g := Vector3.ZERO
		if team[i] == att and lvl[i] == 2 and _ladder_shield(i):
			g = want
			stun[i] = 0.0
		elif state[i] != State.DEAD and (_l_tags[lo[i]] & Tag.SHIELD_ADVANCE) != 0 and _l_shield[lo[i]] == 1 and shield_hp[i] != 0.0:
			if team[i] == att:
				if lvl[i] == 0 and pos[i].x < siege.lay.wall_x0 - 0.5:
					g = want
			elif lvl[i] == 1 and pos[i].x < siege.lay.wall_x1 and not sortie and not _siege_foe_near(i):
				g = want_d
		elif GameConfig.siege_def_shield and team[i] != att and state[i] != State.DEAD and lvl[i] == 1 and utype[i] != UnitType.ARCHER \
				and pos[i].x < siege.lay.wall_x1 and not sortie and _l_shield[lo[i]] == 1 and shield_hp[i] != 0.0 \
				and squad_order[squad[i]] != Order.ROUT and not _siege_foe_near(i, true):
			g = want_d
		elif state[i] != State.DEAD and _l_shield[lo[i]] == 1 and shield_hp[i] != 0.0 and utype[i] != UnitType.ARCHER:
			# 其他有盾的人（2026-12-28 Leo：不分步兵、騎兵，也不分攻守）：跟野戰一樣，看到箭飛來／中箭就朝射手舉盾。
			# 弓弩、投矛兵還有彈藥時不舉、繼續對射，用完就變成步兵配置，照這裡舉盾
			# 攻方在城外中箭要減速（照舊），其他地方不減速；敵人到 SIEGE_GUARD_NEAR 內就放下盾近戰（城外照舊不放）
			var s := squad[i]
			var out := team[i] == att and lvl[i] == 0 and pos[i].x < siege.lay.wall_x0 - 0.5
			if squad_guard_t[s] > 0.0 and squad_order[s] != Order.ROUT and (out or not _foe_within(i, SIEGE_GUARD_NEAR)):
				var gd := squad_guard_dir[s]
				g = Vector3(gd.x, Guard.ARROW if out and squad_hit_t[s] > 0.0 else Guard.STEADY, gd.z)
		if guard[i] != g:
			guard[i] = g
			changed = true
	if changed:
		guard_list = PackedInt32Array()
		for i in count:
			if guard[i] != Vector3.ZERO:
				guard_list.append(i)



## 目標在 r 公尺內（含高度差）
func _foe_within(i: int, r: float) -> bool:
	var tg := target[i]
	if tg == NO_TARGET or (tg >= 0 and state[tg] == State.DEAD):
		return false
	return pos[i].distance_squared_to(_target_pos(tg)) < r * r


## 爬梯舉盾（2026-12-28 Leo，各國都會）：攻方有盾的步兵在雲梯上朝牆頂舉盾，擋射下來的箭和往下刺的近戰（一般舉盾的機率），
## 而且不會被打到硬直（只舉盾沒用：梯上挨打時多半正在硬直，盾只擋下約 8%）。出手的那一下照樣放下盾，傷害照吃。下馬的騎兵、弓弩兵不舉
func _ladder_shield(i: int) -> bool:
	return GameConfig.siege_ladder_shield and state[i] != State.DEAD and utype[i] != UnitType.ARCHER and not _lo_mount.has(i) \
			and _l_shield[lo[i]] == 1 and shield_hp[i] != 0.0


## 守牆舉盾用：目標（攻方士兵或玩家）已經爬上牆頂、在 SIEGE_GUARD_NEAR 公尺內 → 放下盾近戰。
## 目標還在梯子上（梯頂往下打）時照樣舉盾：盾也擋得到梯子上打上來的攻擊（量測：只在沒人靠近時舉，守城結果幾乎沒變，
## 因為牆上的守軍大部分時間都在梯頂跟爬梯的人打）
const SIEGE_GUARD_NEAR := 4.0
## on_ladder = true：爬梯的人到了 SIEGE_GUARD_NEAR 內也算（一般盾兵放下盾近戰）
func _siege_foe_near(i: int, on_ladder := false) -> bool:
	var tg := target[i]
	var tp: Vector3
	if tg >= 0 and tg < count:
		if state[tg] == State.DEAD or (lvl[tg] != 1 and not (on_ladder and lvl[tg] == 2)):
			return false
		tp = pos[tg]
	elif tg == TARGET_PLAYER and player != null:
		var zp := siege.zone_of_point(player.global_position)
		if zp != SiegeMap.Zone.WALL and not (on_ladder and zp == SiegeMap.Zone.LADDER):
			return false
		tp = player.global_position
	else:
		return false
	return pos[i].distance_squared_to(tp) < SIEGE_GUARD_NEAR * SIEGE_GUARD_NEAR

var n_guard_warn := PackedInt32Array([0, 0])  # 統計：看到箭飛來、還沒舉盾就先舉起來的次數（每方）
var n_side_draw := PackedInt32Array([0, 0])   # 統計：弓兵拔短刀的次數（每方）
var _guard_dbg := OS.get_cmdline_user_args().has("--guard-dbg")   # 命令列加 --guard-dbg：每 2 秒印出雙方舉盾人數


## 陣型完整性：盾牆士兵的盾牆強度（沒開陣型完整性 = 1，盾牆照舊全額）
func _wall_str(i: int) -> float:
	if formation == null or i >= formation.strength.size():
		return 1.0
	return formation.strength[i]


## 陣型完整性：楔形騎兵的楔形強度（沒開 = 0，沒有加成）
func _wedge_str(i: int) -> float:
	if formation == null or i >= formation.strength.size():
		return 0.0
	return formation.strength[i]


## 緊密／鬆散：被撞的人的密集度（+緊密／−鬆散／0；沒開陣型完整性 = 0）
func _dense(i: int) -> float:
	if formation == null or i >= formation.dense.size():
		return 0.0
	return formation.dense[i]


## 盾牆加成依強度縮放：1 + (倍率 − 1) × 強度；強度 1 時直接用原倍率（和 C++ BattleSim::wall_mult 相同）
static func _wall_mult(k: float, s: float) -> float:
	return k if s >= 1.0 else 1.0 + (k - 1.0) * s


## 小隊有人被箭射中（段末事件）：朝射手方向舉盾，持續 GUARD_ARROW_TIME 秒；連續中箭時方向慢慢轉向新的來向
func _on_arrow_guard(j: int, flat: Vector3) -> void:
	if j < 0 or j >= count:
		return
	var s := squad[j]
	var d := Vector3(-flat.x, 0, -flat.z)
	if d.length_squared() < 0.0001:
		return
	d = d.normalized()
	if squad_guard_t[s] > 0.0:
		d = squad_guard_dir[s].lerp(d, 0.35).normalized()
	squad_guard_dir[s] = d
	squad_guard_t[s] = GUARD_ARROW_TIME
	squad_hit_t[s] = GUARD_ARROW_TIME


## 士兵自主反應（段末事件）：敵方弓兵朝第 j 個士兵放箭 → 他的小隊如果拿著擋得住箭的盾，朝射手先舉盾，
## 舉到箭落地後再 GUARD_WARN_LINGER 秒（箭一直來就一直舉，停了就放下）。盾牆、潰散、衝鋒時怎麼舉照 _guard_tick 的規則。
func _on_arrow_incoming(j: int, flight: float, from: Vector3) -> void:
	if not GameConfig.reactions_enabled or j < 0 or j >= count:
		return
	var s := squad[j]
	var l := lo[j]                # 看被瞄準的人自己的盾（同一隊可能有人有盾、有人沒有，例如斯卡德海姆弓箭手）
	if _l_shield[l] == 0 or _l_g_arrow[l] >= 1.0:
		return
	var d := Vector3(from.x - pos[j].x, 0, from.z - pos[j].z)
	if d.length_squared() < 0.0001:
		return
	d = d.normalized()
	if squad_guard_t[s] > 0.0:
		d = squad_guard_dir[s].lerp(d, 0.35).normalized()
	if squad_guard_t[s] <= 0.0:
		n_guard_warn[squad_team[s]] += 1
	squad_guard_dir[s] = d
	squad_guard_t[s] = maxf(squad_guard_t[s], flight + GUARD_WARN_LINGER)


## 士兵自主反應：弓兵換副武器（只在野戰、配置有副武器的弓兵、沒被打暈時每步呼叫）。回傳這一步是否拿著副武器。
## 拔刀：目標是步行的敵人且在 SIDEARM_DRAW 內，或騎兵／騎馬的玩家且在 ARCHER_POINT_BLANK 內。
## 騎兵幾乎停下來（NEAR_CAV_SLOW）時跟步行的敵人一樣早拔。
## 收刀：沒有目標，或目標退到 SIDEARM_SHEATHE（騎兵 SIDEARM_SHEATHE_CAV）外。換武器的 SIDEARM_SWITCH 秒內不能出手。
func _sidearm_switch(i: int, p: Vector3, tg: int) -> bool:
	if tg == NO_TARGET:
		if side_out[i] == 1:
			side_out[i] = 0
			atk_cooldown[i] = maxf(atk_cooldown[i], SIDEARM_SWITCH)
		return false
	var tp := _target_pos(tg)
	var d := Vector2(tp.x - p.x, tp.z - p.z).length()
	if siege != null and absf(tp.y - p.y) > SIDEARM_SIEGE_DY:
		d = INF                          # 攻城戰：目標在別層（梯子下段、城下）砍不到，照舊用弓
	var mounted := (tg >= 0 and utype[tg] == UnitType.CAVALRY) or (tg == TARGET_PLAYER and player.mounted)
	if side_out[i] == 0:
		var near_draw := not mounted
		if mounted and _near_r > 0.0:
			var tv := vel[tg] if tg >= 0 else player.move_velocity()
			near_draw = Vector2(tv.x, tv.z).length() < NEAR_CAV_SLOW
		if d < (SIDEARM_DRAW if near_draw else ARCHER_POINT_BLANK):
			side_out[i] = 1
			atk_cooldown[i] = maxf(atk_cooldown[i], SIDEARM_SWITCH)
			atk_anim[i] = 0.0
			n_side_draw[team[i]] += 1
	elif d > (SIDEARM_SHEATHE_CAV if mounted else SIDEARM_SHEATHE):
		side_out[i] = 0
		atk_cooldown[i] = maxf(atk_cooldown[i], SIDEARM_SWITCH)
	return side_out[i] == 1


## 弓兵近身自保：步行的敵人在近射距離內時，要不要先往後退開（見 ARCHER_STEPBACK_LEASH 上面的說明）
func _archer_stepback(i: int, p: Vector3, tg: int) -> bool:
	if attackers[i] > 0:
		return false                     # 有人正衝著自己來：退不掉（步兵跑得比弓兵快），照舊近射、再近就拔刀
	if tg == TARGET_PLAYER or (tg >= 0 and utype[tg] == UnitType.CAVALRY):
		return false
	var sq := squad[i]
	var order := squad_order[sq]
	if squad_keep[sq] != 0 or squad_form[sq] == Form.SHIELDWALL or order == Order.MOVE or order == Order.ROUT:
		return false
	if order == Order.CHARGE or order == Order.ATTACK:
		return true
	return p.distance_to(slot_position(sq, slot[i])) < ARCHER_STEPBACK_LEASH


## 拿著短刀的弓兵遵守保持陣型（同 _think 的 leash）：目標離自己的隊形位置太遠就不追
func _drawn_leashed(i: int, tp: Vector3) -> bool:
	var sq := squad[i]
	var order := squad_order[sq]
	if order == Order.CHARGE or order == Order.ATTACK:
		return false
	if squad_keep[sq] == 0 and squad_form[sq] != Form.SHIELDWALL and order != Order.MOVE:
		return false
	return tp.distance_to(slot_position(sq, slot[i])) > _l_reach[lo[i]] + LEASH + 1.5


## 第 s 個小隊在集結點附近的位置（舊介面，攻城戰牆頂集結仍用到）
func _rally_point(s: int, at: Vector3, fwd: Vector3) -> Vector3:
	return _place(at, fwd, squad_off[s])


func _recount_attackers() -> void:
	attackers.fill(0)
	_player_att_n = 0
	for i in count:
		var tg := target[i]
		if state[i] == State.DEAD:
			continue
		if tg >= 0:
			attackers[tg] += 1
		elif tg == TARGET_PLAYER:
			_player_att_n += 1


# ---------------------------------------------------------------------------
# 個人決策：選目標
# ---------------------------------------------------------------------------
func _think(i: int) -> void:
	think_calls += 1
	var my_team := team[i]
	var sq := squad[i]
	var order := squad_order[sq]
	var p := pos[i]
	# 目前目標仍有效且不太遠就保留（避免換目標抖動）
	var tg := target[i]
	if tg >= 0 and (state[tg] == State.DEAD or p.distance_squared_to(pos[tg]) > 900.0):
		tg = NO_TARGET
	if tg == TARGET_PLAYER and (player == null or not player.is_targetable()):
		tg = NO_TARGET
	if siege != null and tg >= 0 and not _siege_can_target(i, tg):
		tg = NO_TARGET

	var radius := search_radius if (order == Order.CHARGE or order == Order.ATTACK) else engage_radius
	# 盾牆一定保持陣型（只打隊形附近的敵人、打完回位）
	var leash := (squad_keep[sq] != 0 or squad_form[sq] == Form.SHIELDWALL) and order != Order.CHARGE and order != Order.ATTACK
	if leash:
		radius = _l_reach[lo[i]] + LEASH + 1.0       # 保持陣型：只理會身邊的敵人
	if utype[i] == UnitType.ARCHER or (_l_tags[lo[i]] & Tag.HORSE_ARCHER) != 0:
		radius = maxf(radius, _l_range[lo[i]] + HIGH_GROUND_RANGE_MAX)
	var best := NO_TARGET
	# 騎射手：一律盯最近的敵人（拉開距離要看最近的威脅；攻擊指定敵隊時靠小隊目標點帶過去）
	var ha := (_l_tags[lo[i]] & Tag.HORSE_ARCHER) != 0 and siege == null
	if order == Order.ATTACK and squad_tsq[sq] >= 0 and squad_alive[squad_tsq[sq]] > 0 and not ha:
		# 攻擊指定敵隊：身邊 3 公尺內有別的敵人先應付，否則找目標小隊最近的人
		best = _find_enemy(i, p, my_team, 3.0)
		if best == NO_TARGET:
			best = _nearest_in_squad(p, squad_tsq[sq], i)
	else:
		best = _find_enemy(i, p, my_team, radius)
	if best != NO_TARGET:
		tg = best
	elif tg == NO_TARGET and order == Order.CHARGE:
		tg = _find_enemy_global(p, my_team, i)
	if leash and tg >= 0 and utype[i] != UnitType.ARCHER and (_l_tags[lo[i]] & Tag.HORSE_ARCHER) == 0 and pos[tg].distance_to(slot_position(sq, slot[i])) > _l_reach[lo[i]] + LEASH + 1.5:
		tg = NO_TARGET
	# 敵方士兵也會把玩家當目標
	if my_team != player_team() and player != null and player.is_targetable():
		var pd := p.distance_to(player.global_position)
		var cur_d := 1e9
		if tg >= 0:
			cur_d = p.distance_to(pos[tg])
		if pd < radius and _player_closer(i, pd, tg, cur_d) and (siege == null or _siege_can_target_player(i)):
			tg = TARGET_PLAYER
	if _near_r > 0.0 and (utype[i] == UnitType.ARCHER or (_l_tags[lo[i]] & Tag.HORSE_ARCHER) != 0):
		var nt := _near_threat(i, p, my_team)
		if nt != NO_TARGET:
			tg = nt                      # 遠程兵：貼身的敵人優先（見 NEAR_THREAT）
	if order == Order.ROUT:
		tg = NO_TARGET                 # 潰散：不找目標、不出手，只顧著跑
	if tg != target[i]:
		if target[i] >= 0:
			attackers[target[i]] -= 1
		elif target[i] == TARGET_PLAYER:
			_player_att_n -= 1
		if tg >= 0:
			attackers[tg] += 1
		elif tg == TARGET_PLAYER:
			_player_att_n += 1
	target[i] = tg

	# 交戰中或靠近玩家 → 高頻決策；否則低頻
	var near_player := player != null and p.distance_squared_to(player.global_position) < 400.0
	var engaged := tg != NO_TARGET and _target_pos(tg).distance_squared_to(p) < 64.0
	think_timer[i] = (think_near if (engaged or near_player) else think_far) * rng.randf_range(0.8, 1.2)


## 遠程兵身邊 _near_r 公尺內最近的敵人（士兵或玩家，不看圍攻人數）；沒有就回傳 NO_TARGET（C++ near_threat 同一套）
func _near_threat(i: int, p: Vector3, my_team: int) -> int:
	var best := NO_TARGET
	var best_d := _near_r * _near_r
	var r_cells := int(ceil(_near_r / cell_size))
	var c0x := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var c0z := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	for cz in range(maxi(c0z - r_cells, 0), mini(c0z + r_cells + 1, _grid_w)):
		for cx in range(maxi(c0x - r_cells, 0), mini(c0x + r_cells + 1, _grid_w)):
			var j := _cell_head[cz * _grid_w + cx]
			while j != -1:
				if team[j] != my_team and state[j] != State.DEAD:
					var d := p.distance_squared_to(pos[j])
					if d < best_d and (siege == null or (absf(pos[j].y - p.y) <= SIDEARM_SIEGE_DY and _siege_can_target(i, j))):
						best_d = d
						best = j
				j = _cell_next[j]
	if my_team != player_team() and player != null and player.is_targetable():
		var pp := player.global_position
		if p.distance_squared_to(pp) < best_d and (siege == null or (absf(pp.y - p.y) <= SIDEARM_SIEGE_DY and _siege_can_target_player(i))):
			best = TARGET_PLAYER
	return best


## 近戰分散只管野戰的近戰兵（C++ crowd_spread 同一套）
func _crowd_spread(i: int) -> bool:
	return crowd_on and siege == null and i >= 0 and utype[i] != UnitType.ARCHER and (_l_tags[lo[i]] & Tag.HORSE_ARCHER) == 0


## 士兵 i 選目標 j 時的距離平方倍率：越多人盯著他就看起來越遠（C++ crowd_mult 同一套）
func _crowd_mult(i: int, j: int) -> float:
	var mine := target[i] == j
	var cap := (CROWD_CAP_CAV if utype[i] == UnitType.CAVALRY else CROWD_CAP) + (1.0 if utype[j] == UnitType.CAVALRY else 0.0)
	var over := float(attackers[j]) - (1.0 if mine else 0.0) - cap + 1.0
	var m := 1.0 + CROWD_STEP * over if over > 0.0 else 1.0
	return m * m * (CROWD_KEEP if mine else 1.0)


## 玩家（距離 pd）是不是比目前選中的士兵 tg（距離 cur_d，沒有就很遠）更該打（C++ player_closer 同一套）。算人數時不算自己。
## 野戰近戰兵：跟選士兵同一套，超過 max_attackers_player 人後每多一人看起來更遠，附近沒有別的對手就繼續圍上來；
## 其他人（弓弩、騎射、攻城戰）：滿 max_attackers_player 人就不再加人
func _player_closer(i: int, pd: float, tg: int, cur_d: float) -> bool:
	var mine := target[i] == TARGET_PLAYER
	var over := float(_player_att_n) - (1.0 if mine else 0.0) - float(max_attackers_player) + 1.0
	if not _crowd_spread(i):
		return pd < cur_d and over <= 0.0
	var m := 1.0 + CROWD_STEP * over if over > 0.0 else 1.0
	var a := pd * pd * m * m * (CROWD_KEEP if mine else 1.0)
	return a < cur_d * cur_d * (_crowd_mult(i, tg) if tg >= 0 else 1.0)


## 往目標走時繞開擋路的友軍，回傳這一步要走的方向與速度（C++ crowd_steer 同一套）
func _crowd_steer(i: int, p: Vector3, dir: Vector3, spd: float) -> Vector3:
	var cav := utype[i] == UnitType.CAVALRY
	var look := STEER_LOOK_CAV if cav else STEER_LOOK
	var sgn := 1.0 if (i & 1) == 1 else -1.0
	var cd := PackedVector3Array()
	var cost := PackedFloat64Array()
	for k in 5:
		var c: float = STEER_DIRS[k][0]
		var n: float = STEER_DIRS[k][1] * sgn
		cd.append(Vector3(dir.x * c + dir.z * n, 0.0, dir.z * c - dir.x * n))
		cost.append(STEER_DIRS[k][2])
	var cx := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var cz := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	var rc := int(ceil((look + rad[i] + 0.9) / cell_size))
	for gz in range(maxi(cz - rc, 0), mini(cz + rc + 1, _grid_w)):
		for gx in range(maxi(cx - rc, 0), mini(cx + rc + 1, _grid_w)):
			var j := _cell_head[gz * _grid_w + gx]
			while j != -1:
				if j != i and team[j] == team[i] and state[j] != State.DEAD:
					var r := rad[i] + rad[j] + 0.15
					for k in 5:
						var dx := p.x + cd[k].x * look - pos[j].x
						var dz := p.z + cd[k].z * look - pos[j].z
						var d2 := dx * dx + dz * dz
						if d2 < r * r:
							cost[k] += 1.0 - sqrt(d2) / r
				j = _cell_next[j]
	var b := 0
	for k in range(1, 5):
		if cost[k] < cost[b] - 0.05:
			b = k
	if not cav and cost[b] > STEER_WAIT:
		return Vector3.ZERO
	return cd[b] * spd


func _find_enemy(i: int, p: Vector3, my_team: int, radius: float) -> int:
	var best := NO_TARGET
	var best_d := radius * radius
	# 半徑稍大（守位接敵 16 m、弓兵射程、衝鋒）時，網格要掃的格子太多：改用小隊層級由近到遠找
	if radius > 8.0:
		return _nearest_by_squads(i, p, my_team, radius)
	var spread := _crowd_spread(i)
	var r_cells := int(ceil(radius / cell_size))
	var c0x := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var c0z := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	# 由近到遠一圈一圈找，找到就提早結束（超過已找到距離的圈不再找）
	for ring in r_cells + 1:
		if best != NO_TARGET and float(ring - 1) * cell_size > sqrt(best_d):
			break
		for cz in range(c0z - ring, c0z + ring + 1):
			if cz < 0 or cz >= _grid_w:
				continue
			for cx in range(c0x - ring, c0x + ring + 1):
				if cx < 0 or cx >= _grid_w:
					continue
				if maxi(absi(cx - c0x), absi(cz - c0z)) != ring:
					continue
				var j := _cell_head[cz * _grid_w + cx]
				while j != -1:
					if team[j] != my_team and (siege == null or _siege_can_target(i, j)):
						var d := p.distance_squared_to(pos[j])
						# 攻擊槽位已滿的目標降低優先度（除非就在身邊）
						if spread:
							d *= _crowd_mult(i, j)
						elif attackers[j] >= max_attackers and target[i] != j and d > 4.0:
							d *= 4.0
						if d < best_d:
							best_d = d
							best = j
					j = _cell_next[j]
	return best


## 附近沒有敵人時：找最近的敵方小隊（以中心距離扣掉隊伍散開範圍估計），再取該隊最近的人
func _find_enemy_global(p: Vector3, my_team: int, i := -1) -> int:
	if siege != null:
		# 攻城戰：有些敵人打不到（隔著城牆、不同層），不能只看最近的小隊
		return _nearest_by_squads(i, p, my_team, INF)
	var best_s := -1
	var best_sd := INF
	for s in squad_count:
		if squad_team[s] == my_team or squad_alive[s] <= 0:
			continue
		var d := Vector2(squad_center[s].x - p.x, squad_center[s].z - p.z).length() - squad_spread[s]
		if d < best_sd:
			best_sd = d
			best_s = s
	if best_s < 0:
		return NO_TARGET
	return _nearest_in_squad(p, best_s)


## 依「敵方小隊中心距離－散開半徑」由近到遠檢查各隊隊員，下一隊的最近可能距離已經比目前找到的遠就停止。
## 攻擊槽位已滿的目標距離 ×4（降低優先度，除非就在身邊）；攻城戰另外過濾打不到的目標。
## 一般只要看 1～3 隊就結束，不必掃全部士兵。
func _nearest_by_squads(i: int, p: Vector3, my_team: int, max_d: float) -> int:
	var lb := PackedFloat32Array()
	lb.resize(squad_count)
	for s in squad_count:
		if squad_team[s] == my_team or squad_alive[s] <= 0:
			lb[s] = INF
		else:
			lb[s] = maxf(Vector2(squad_center[s].x - p.x, squad_center[s].z - p.z).length() - squad_spread[s], 0.0)
	var best := NO_TARGET
	var best_d := max_d * max_d if max_d < INF else INF
	var cur := target[i] if i >= 0 else NO_TARGET
	# 偏好重甲（弩兵，AI 標籤 anti_armor）：盔甲越重，距離平方打越多折（ARMOR_PREF_BASE～1）（C++ 同一套）
	var pref := i >= 0 and siege == null and (_l_tags[lo[i]] & Tag.ANTI_ARMOR) != 0
	var prune := ARMOR_PREF_BASE if pref else 1.0
	var spread := _crowd_spread(i)
	if spread:
		prune *= CROWD_KEEP
	# 攻城守方遠程（離攻城槌遠的）：優先射梯子上、梯腳、正在扛梯的人（距離平方打 SIEGE_ARC_LADDER_PREF 折）（C++ 同一套）
	var lpref := i >= 0 and siege != null and GameConfig.siege_arc_ladder and utype[i] == UnitType.ARCHER and team[i] != siege_attacker \
			and absf(pos[i].z - siege.ram_pos.z) > SIEGE_ARC_RAM_Z
	if lpref:
		prune = SIEGE_ARC_LADDER_PREF
	# 雙方弓弩的任務（2026-12-27，C++ 同一套）：守方城門上方、塔頂那幾隊先射推槌兵；攻方弓弩先壓制牆頂的弓弩手
	var focus := i >= 0 and siege != null and GameConfig.siege_arc_focus and not lpref and utype[i] == UnitType.ARCHER
	if focus:
		prune = SIEGE_ARC_FOCUS
	while true:
		var ns := -1
		var nd := INF
		for s in squad_count:
			if lb[s] < nd:
				nd = lb[s]
				ns = s
		if ns < 0 or nd * nd * prune > best_d:
			break
		lb[ns] = INF
		var j := _sq_head[ns]
		while j != -1:
			var d := p.distance_squared_to(pos[j])
			if spread:
				d *= _crowd_mult(i, j)
			elif attackers[j] >= max_attackers and cur != j and d > 4.0:
				d *= 4.0
			if pref:
				d *= ARMOR_PREF_BASE + (1.0 - ARMOR_PREF_BASE) * _l_armor[lo[j]]
			if lpref and _siege_ladder_target(j):
				d *= SIEGE_ARC_LADDER_PREF
			if focus:
				d *= _siege_focus_mult(j, my_team)
			if d < best_d and (siege == null or i < 0 or _siege_can_target(i, j)):
				best_d = d
				best = j
			j = _sq_next[j]
	return best


func _nearest_in_squad(p: Vector3, s: int, i := -1) -> int:
	var best := NO_TARGET
	var best_d := INF
	var spread := _crowd_spread(i)
	var j := _sq_head[s]
	while j != -1:
		var d := p.distance_squared_to(pos[j])
		if spread:
			d *= _crowd_mult(i, j)
		if d < best_d:
			best_d = d
			best = j
		j = _sq_next[j]
	return best


func _player_attackers() -> int:
	return _player_att_n


func _target_pos(tg: int) -> Vector3:
	if tg == TARGET_PLAYER:
		return player.global_position if player else Vector3.ZERO
	return pos[tg]


## 這一組士兵（編號 % sim_div == _sim_phase）決策計時到了就重新選目標
func _think_all(sd: float) -> void:
	think_calls = 0
	for i in range(_sim_phase, count, sim_div):
		if state[i] == State.DEAD:
			continue
		think_timer[i] -= sd
		if think_timer[i] <= 0.0:
			_think(i)


# ---------------------------------------------------------------------------
# 每步行動與戰鬥（這一組活著的士兵）：攻城戰在這裡直接移動；野戰只決定想走的方向，
# 移動推擠在之後的 _field_move_pass 一次算完
# ---------------------------------------------------------------------------
func _move_and_fight(delta: float) -> void:
	var ctx := _player_ctx()
	if siege != null:
		_build_ladder_queue()
	if _mv_desired.size() != count:
		_mv_desired.resize(count)
		_mv_face.resize(count)
	_mv_desired.fill(Vector3.ZERO)

	for i in range(_sim_phase, count, sim_div):
		prev_pos[i] = pos[i]
		if state[i] == State.DEAD:
			if hit_flash[i] > 0.0:
				hit_flash[i] -= delta
			var dv := vel[i]
			if dv.y != 0.0:
				# 從雲梯上摔下來（只有攻城戰）：拋物線往城外落到地面，落地後照一般屍體滑動
				var fp := pos[i] + dv * delta
				fp.x = minf(fp.x, siege.lay.wall_x0 - 0.3)
				fp = terrain.clamp_to_map(fp, 4.0)
				var g := _floor_y(lvl[i], fp)
				if fp.y <= g:
					fp.y = g
					dv.y = 0.0
				else:
					dv.y -= LADDER_FALL_G * delta
				pos[i] = fp
				vel[i] = dv
			# 致命一擊的擊退：屍體滑出去後停下
			elif dv.length_squared() > 0.01:
				var dp := pos[i] + dv * delta
				dp = terrain.clamp_to_map(dp, 4.0)
				dp.y = _floor_y(lvl[i], dp)
				pos[i] = dp
				vel[i] = dv * maxf(0.0, 1.0 - 6.0 * delta)
			continue
		var p := pos[i]
		var v := vel[i]
		var tg := target[i]
		var desired := Vector3.ZERO
		var face := facing[i]
		hit_flash[i] = maxf(hit_flash[i] - delta, 0.0)
		atk_cooldown[i] -= delta
		atk_anim[i] = maxf(atk_anim[i] - delta, 0.0)

		var ut := utype[i]
		var walk: float = U_WALK[ut] * _l_spd[lo[i]]
		var run: float = U_RUN[ut] * _l_spd[lo[i]]
		if siege != null and _ladder_carrier(i):
			walk *= SiegeMap.LADDER_CARRY_SPEED
			run *= SiegeMap.LADDER_CARRY_SPEED
		trample_cd[i] = maxf(trample_cd[i] - delta, 0.0)
		var climb := 0                  # 攻城戰：這一步想往上爬（+1）或往下（-1）
		var use_slot := tg == NO_TARGET
		var drawn := false              # 弓兵拿著副武器（短刀）：照近戰兵行動
		if _l_side[lo[i]] == 1 and stun[i] <= 0.0:
			drawn = _sidearm_switch(i, p, tg)    # 攻城戰也換（2026-12-14 Leo：守城弓兵被近身換副武器，拉開再換回弓）
		if stun[i] > 0.0:
			stun[i] -= delta
			use_slot = false
		elif ut == UnitType.CAVALRY and disengage_t[i] > 0.0:
			# 騎兵脫離：沿目前朝向全速跑開，之後重新找目標衝鋒
			disengage_t[i] -= delta
			if tg != NO_TARGET and siege == null and (_l_tags[lo[i]] & Tag.HORSE_ARCHER) != 0:
				# 騎射手拉開距離：每一步都重新朝「背對目標」的方向轉（馬要邊跑邊轉，不能原地掉頭）
				var tf := _target_pos(tg) - p
				tf.y = 0.0
				if tf.length_squared() > 0.000001:
					face = _ha_flee_dir(p, tf.normalized())
				# 回身射（2026-12-18）：跑開途中目標還在射程內就照樣放箭
				var fd := tf.length()
				if not drawn and atk_cooldown[i] <= 0.0 and fd <= archer_range_l(lo[i], p.y - _target_pos(tg).y):
					atk_anim[i] = _l_shot_anim[lo[i]]
					atk_cooldown[i] = rng.randf_range(_l_shot_min[lo[i]], _l_shot_max[lo[i]])
					_ha_shoot(i, p, tg, fd)
			desired = face * run
			use_slot = false
		elif tg != NO_TARGET:
			var tp := _target_pos(tg)
			var nav := false
			var nav_queue := false
			if siege != null:
				# 攻城戰：目標在別層（牆上／城外）就先走導航點（梯子、坡道、城門）
				var mode := _siege_mode(i, tg, tp)
				if mode == 2:
					use_slot = true
				elif mode == 1:
					nav = true
					tp = siege.waypoint(lvl[i], p, tp, _target_zone(tg), _ladder_pref(i), ut == UnitType.CAVALRY)
					climb = siege.last_climb
					nav_queue = siege.last_queue and not _ladder_open(p)
				elif lvl[i] == 0 and tg >= 0 and lvl[tg] == 1:
					# 敵人站在坡道下段、就在攻擊距離內：邊打邊往坡道上擠（以前只能站在坡道口打，
					# 牆上的守軍一個接一個下來補位，一兩個人就能擋住上百人）
					siege.waypoint(0, p, tp, SiegeMap.Zone.WALL, _ladder_pref(i), ut == UnitType.CAVALRY)
					climb = siege.last_climb
				elif lvl[i] == 0 and siege.zone_of(0, p.x) == SiegeMap.Zone.IN:
					# 同一層但中間隔著坡道：先繞到坡道外端（以前會直直撞上坡道側面卡住）
					var dt := siege.ramp_detour(p, tp, rad[i])
					if dt != tp:
						nav = true
						tp = dt
			if not use_slot:
				var to := tp - p
				to.y = 0.0
				var d := to.length()
				var reach: float = _l_reach[lo[i]] + (0.9 if tg == TARGET_PLAYER and player.mounted else 0.0)
				var near := reach * 0.85
				if siege_stall and tg >= 0 and lvl[i] + lvl[tg] >= 3:
					near = reach + STALL_REACH      # 一個在梯上、一個在牆頂（或都在梯上）
				if d > 0.001:
					face = to / d
				if nav:
					desired = face * run
					if nav_queue:
						# 梯腳排隊：接近排隊點就放慢、到了站著等（見 QUEUE_STOP）（C++ 同一套）
						desired *= clampf((d - QUEUE_STOP) / QUEUE_SLOW, 0.0, 1.0)
				elif drawn and d > reach * 0.85 and _drawn_leashed(i, tp):
					use_slot = true           # 拿著短刀、保持陣型：不追出隊形
				elif ut == UnitType.ARCHER and not drawn and (d > ARCHER_MIN_RANGE or (siege != null and absf(tp.y - p.y) > 1.7)):
					# 弓兵：射程內站定放箭，射程外前進；行進命令中先走到隊形位置再射
					if squad_order[squad[i]] == Order.MOVE and p.distance_squared_to(slot_position(squad[i], slot[i])) > 9.0:
						use_slot = true
					elif d > archer_range_l(lo[i], p.y - tp.y) or _arc_walled(i):
						if squad_keep[squad[i]] != 0 and squad_order[squad[i]] != Order.CHARGE:
							use_slot = true       # 保持陣型：射程外不追，留在隊形裡
						else:
							desired = face * run
					elif atk_cooldown[i] <= 0.0:
						atk_anim[i] = _l_shot_anim[lo[i]]
						atk_cooldown[i] = rng.randf_range(_l_shot_min[lo[i]], _l_shot_max[lo[i]])
						if _tslot(i) >= 0:
							atk_cooldown[i] = atk_cooldown[i] * _tr_scd[_tslot(i)]     # 主將熟練度（C++ 同）
						_fire_arrow(i, p, tg, d)
				elif ut == UnitType.ARCHER and not drawn and d > ARCHER_POINT_BLANK and siege == null:
					# 弓兵被近身（只在野戰）：被騎兵衝就往己方步兵退，否則近距離射（較弱）
					# 攻城戰不套用：牆上弓兵對梯頂近射會讓守方變強（雲端實測攻守勝負翻轉）
					var refuge := _archer_refuge(i, p, tg)
					if _l_side[lo[i]] == 1 and refuge == Vector3.INF and _archer_stepback(i, p, tg):
						desired = -face * walk          # 沒人衝著自己來：面向敵人往後退，拉開到射程再射
					elif refuge != Vector3.INF:
						var away := refuge - p
						away.y = 0.0
						desired = away.normalized() * run
						face = desired / run
					elif atk_cooldown[i] <= 0.0:
						atk_anim[i] = _l_shot_anim[lo[i]]
						# 近射間隔照比例放慢（弓 2.4～3.2 → 3.6～4.8；弩依上弦時間等比例）
						atk_cooldown[i] = rng.randf_range(CLOSE_SHOT_CD.x * (_l_shot_min[lo[i]] / 2.4), CLOSE_SHOT_CD.y * (_l_shot_max[lo[i]] / 3.2))
						if _tslot(i) >= 0:
							atk_cooldown[i] = atk_cooldown[i] * _tr_scd[_tslot(i)]
						_fire_arrow(i, p, tg, d, true)
				elif ut == UnitType.CAVALRY and not drawn and siege == null and (_l_tags[lo[i]] & Tag.HORSE_ARCHER) != 0 \
						and not (d < reach and ((tg == TARGET_PLAYER and player.mounted) or (tg >= 0 and utype[tg] == UnitType.CAVALRY))):
					# （被騎兵追上、貼到攻擊距離內：跑不掉，照一般騎兵拿副武器砍）
					# 騎射（簡化版）：敵人靠近就騎開，射程內停下放箭
					var kite := HA_KITE_CAV if (tg == TARGET_PLAYER and player.mounted) or (tg >= 0 and utype[tg] == UnitType.CAVALRY) else HA_KITE_FOOT
					if d < kite:
						face = _ha_flee_dir(p, face)
						disengage_t[i] = HA_FLEE_TIME
						desired = face * run
					elif d > archer_range_l(lo[i], p.y - tp.y) or _arc_walled(i):
						# 射程外：行進、保持陣型照小隊命令走；衝鋒、攻擊、自由行動往敵人騎
						if squad_order[squad[i]] == Order.MOVE or (squad_keep[squad[i]] != 0 and squad_order[squad[i]] != Order.CHARGE):
							use_slot = true
						else:
							desired = face * run
					else:
						# 射程內：繞著目標騎、邊騎邊射（2026-12-18 騎射加強）。隊裡一半順時針、一半逆時針繞，
						# 箭從兩側來，敵隊的盾只能朝一邊舉。行進命令、保持陣型時照舊停下放箭（不跑出隊形）
						if squad_order[squad[i]] != Order.MOVE and (squad_keep[squad[i]] == 0 or squad_order[squad[i]] == Order.CHARGE):
							face = _ha_orbit_dir(i, p, face, d, archer_range_l(lo[i], p.y - tp.y))
							desired = face * (run * HA_ORBIT_SPEED)
						if atk_cooldown[i] <= 0.0:
							atk_anim[i] = _l_shot_anim[lo[i]]
							atk_cooldown[i] = rng.randf_range(_l_shot_min[lo[i]], _l_shot_max[lo[i]])
							_ha_shoot(i, p, tg, d)
				elif d > near:
					desired = face * (run if (d > 6.0 or ut == UnitType.CAVALRY) else walk)
					if d < STEER_R + (STEER_R_CAV if ut == UnitType.CAVALRY else 0.0) and _crowd_spread(i) \
							and not (ut == UnitType.CAVALRY and vel[i].length() > CAV_CHARGE_SPEED):
						desired = _crowd_steer(i, p, face, run if (d > 6.0 or ut == UnitType.CAVALRY) else walk)
					var tl := lo[i]
					if (_l_tags[tl] & Tag.THROW) != 0 and siege == null and not drawn and d >= THROW_MIN_RANGE and d <= _l_range[tl] \
							and (floorf(engage_t[i] / CAV_THROW_UNIT) if ut == UnitType.CAVALRY else engage_t[i]) < float(_l_ammo[tl]) and atk_cooldown[i] <= 0.0 and atk_hit_at[i] <= 0.0:
						atk_anim[i] = _l_shot_anim[tl]
						atk_cooldown[i] = rng.randf_range(_l_shot_min[tl], _l_shot_max[tl])
						_fire_arrow(i, p, tg, d)
				else:
					if _l_backoff[lo[i]] and d < _l_min_d[lo[i]]:
						desired = -face * walk * 0.6
					elif drawn and tg >= 0 and _l_backoff[lo[tg]] and d > _l_min_d[lo[tg]] * 0.8:
						desired = face * walk * 0.7     # 短刀對長槍：繼續往內側貼
					if ut == UnitType.CAVALRY and (_l_tags[lo[i]] & Tag.HORSE_ARCHER) == 0:    # 騎射手的 engage_t 記射了幾支箭
						engage_t[i] += delta
						if fmod(engage_t[i], CAV_THROW_UNIT) > CAV_MELEE_TIME:
							engage_t[i] = floorf(engage_t[i] / CAV_THROW_UNIT) * CAV_THROW_UNIT
							disengage_t[i] = CAV_DISENGAGE_TIME
							face = (-face).rotated(Vector3.UP, rng.randf_range(-0.7, 0.7))
					elif ut == UnitType.CAVALRY and not drawn:
						# 騎射手被貼身：收弓拔劍，不用等放箭的冷卻（以前最多要等 3 秒才砍得出第一刀）
						atk_cooldown[i] = minf(atk_cooldown[i], _l_cd_max[lo[i]])
					if atk_cooldown[i] <= 0.0 and atk_hit_at[i] <= 0.0:
						# 出手：蓄力 0.25 秒後結算
						atk_anim[i] = 0.45
						atk_hit_at[i] = SIDEARM_WINDUP if drawn else 0.25
						atk_cooldown[i] = rng.randf_range(_l_cd_min[lo[i]], _l_cd_max[lo[i]])
						if _tslot(i) >= 0:
							atk_cooldown[i] = atk_cooldown[i] * _tr_cd[_tslot(i)]     # 主將熟練度（C++ 同）
		if use_slot:
			var sq_i := squad[i]
			var order := squad_order[sq_i]
			var goal := Vector3.INF
			var goal_zone := 0
			if order != Order.CHARGE or (siege != null and squad_role[sq_i] == Role.RAM and not siege.gate_broken):
				goal = slot_position(sq_i, slot[i])
				if siege != null:
					goal_zone = squad_zone[sq_i]
			if order == Order.ATTACK and squad_tsq[sq_i] >= 0 and squad_alive[squad_tsq[sq_i]] > 0:
				goal = squad_center[squad_tsq[sq_i]]
			elif order == Order.CHARGE and siege != null and goal == Vector3.INF:
				goal = _siege_objective(i)
				goal_zone = _obj_zone
			if goal != Vector3.INF:
				var far := false
				var queue := false
				if siege != null and (lvl[i] == 2 or siege.zone_of(lvl[i], p.x) != goal_zone \
						or (lvl[i] == 1 and (siege.tower_split(p, goal) or siege.tower_detour(p, goal) != goal))):
					goal = siege.waypoint(lvl[i], p, goal, goal_zone, _ladder_pref(i), ut == UnitType.CAVALRY)
					climb = siege.last_climb
					queue = siege.last_queue and not _ladder_open(p)
					far = true
				elif siege != null and lvl[i] == 0 and goal_zone == SiegeMap.Zone.IN:
					var dt2 := siege.ramp_detour(p, goal, rad[i])
					if dt2 != goal:
						goal = dt2
						far = true
				var to := goal - p
				to.y = 0.0
				var d := to.length()
				if order == Order.ROUT:
					# 潰散：用自己兵種的跑步速度（× ROUT_SPEED）跑向集結點（地圖邊緣），追兵追得上
					if d > 0.4:
						desired = to / maxf(d, 0.001) * (run * BattleMorale.ROUT_SPEED)
						face = to / maxf(d, 0.001)
				elif d > 0.4 or far:
					desired = to / maxf(d, 0.001) * (run_speed if (d > 8.0 or far) else walk_speed) * (1.0 if far else minf(1.0, d / 1.5))
					if queue:
						# 梯腳排隊：接近排隊點就放慢、到了站著等（以前全速衝向同一點，一群人擠在梯腳繞圈）（C++ 同一套）
						desired *= clampf((d - QUEUE_STOP) / QUEUE_SLOW, 0.0, 1.0)
					face = to / maxf(d, 0.001)
				else:
					face = squad_facing[squad[i]]

		# 攻擊結算：出手那一刻，依武器配置的距離與揮砍角度找命中對象（可一次砍到多人）
		if atk_hit_at[i] > 0.0:
			atk_hit_at[i] -= delta
			if atk_hit_at[i] <= 0.0 and tg != NO_TARGET:
				_resolve_strike(i, p, face, tg)

		# 騎兵在坡道、牆頂上（窄、陡）只用步行速度
		if ut == UnitType.CAVALRY and lvl[i] != 0:
			desired = desired.limit_length(walk)

		if siege != null:
			_move_one(i, desired, face, climb, delta, false, ctx)
		else:
			# 舉盾擋箭的步兵、盾牆：走慢一點（出手的那一下也一樣慢，隊伍才不會散）
			var gk := guard[i].y
			if gk == Guard.ARROW:
				desired = desired.limit_length(walk * GUARD_SPEED)
			elif gk == Guard.WALL:
				desired = desired.limit_length(walk * SW_SPEED)
			_mv_desired[i] = desired
			_mv_face[i] = face


## 野戰的移動與推擠（第 2 步搬進 C++ 的部分）：決策跑完之後，同一組士兵一次算完。
## 有 C++ 引擎就用 C++ 版（GameConfig.native_sim_enabled），否則用下面的 GDScript 參考版；--sim=check 兩版都跑並逐值比對。
func _field_move_pass(delta: float) -> void:
	_mv_events.clear()
	var ctx := _player_ctx()
	if native != null and _native_move_ready():
		var chk := GameConfig.sim_backend == GameConfig.SimBackend.CHECK
		var snap := []
		if chk:
			snap = [pos.duplicate(), vel.duplicate(), facing.duplicate(), push_s.duplicate(), state.duplicate(), trample_cd.duplicate(), cmom.duplicate()]
		var out: Array = native.move_pass(_sim_phase, sim_div, delta, pos, vel, facing, push_s, state, trample_cd,
				utype, team, rad, lo, atk_anim, set_ready, guard, _mv_desired, _mv_face, _cell_head, _cell_next, _move_params(delta, ctx), cmom)
		if chk:
			var c_out := out
			pos = snap[0]; vel = snap[1]; facing = snap[2]; push_s = snap[3]; state = snap[4]; trample_cd = snap[5]; cmom = snap[6]
			_gd_move_pass(delta, ctx)
			_move_check(c_out)
		else:
			pos = out[0]; vel = out[1]; facing = out[2]; push_s = out[3]; state = out[4]; trample_cd = out[5]
			_mv_events = out[6]
			cmom = out[7]
	else:
		_gd_move_pass(delta, ctx)
	_apply_move_events()


# ---------------------------------------------------------------------------
# 第 3 步：野戰的決策、出手、放箭、箭矢（有 C++ 引擎就用 C++ 版；--sim=check 兩版都跑並逐值比對）
# ---------------------------------------------------------------------------
var _dc_ready := 0          # 0 = 還沒設定，1 = C++ 決策可用，-1 = 不可用
var _dc_check_n := 0
var _dc_check_bad := 0
var _dc_check_ev := PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
var _dc_check_print := 0
const _DC_NAMES := ["pos", "prev_pos", "vel", "hp", "state", "target", "think_timer", "atk_cooldown", "atk_anim",
	"atk_hit_at", "stun", "hit_flash", "dead_time", "attackers", "trample_cd", "engage_t", "disengage_t", "arc_blocked",
	"facing", "push_s", "lvl", "side_out", "horse_hp", "shield_hp"]
const _AR_NAMES := ["arrow_pos", "arrow_vel", "arrow_team", "arrow_src", "arrow_state", "arrow_life", "arrow_mult", "arrow_dmg"]


## 攻擊名額重算、個人決策、行動決定、出手、放箭（這一組士兵）
func _field_decide(sd: float) -> void:
	if native == null or not _native_move_ready() or not _native_decide_ready():
		_gd_decide(sd)
		_flush_events()
		return
	# C++ 只改自己的複本：--sim=check 時 GDScript 陣列原封不動，接著跑 GDScript 版再比對
	var chk := GameConfig.sim_backend == GameConfig.SimBackend.CHECK
	var out: Array = native.decide_pass(_decide_soa(), _decide_sqa(), _arrow_arrays(), _mv_desired, _mv_face,
			_decide_params(sd) + _track_params(), rng.state)     # 野戰才接追蹤的主將（攻城的參數後面還有別的）
	if chk:
		var dbg0 := [dbg_melee_kills.duplicate(), dbg_fired.duplicate(), n_side_draw.duplicate(), n_shield_blocks.duplicate(),
			n_charge_cuts.duplicate(), n_charge_cut_kills.duplicate(), n_crits.duplicate()]
		_gd_decide(sd)
		var c: PackedInt32Array = out[6]
		var bad := _dc_compare(out[0], out[1], out[2], out[5], out[7], "決策")   # i18n:off
		if out[3] != _mv_desired: bad += 1; _dc_note("決策 desired")
		if out[4] != _mv_face: bad += 1; _dc_note("決策 face")
		if int(out[8]) != _arrow_next: bad += 1; _dc_note("決策 arrow_next")
		var d4 := PackedInt32Array([dbg_melee_kills[0] - dbg0[0][0], dbg_melee_kills[1] - dbg0[0][1], dbg_fired[0] - dbg0[1][0],
			dbg_fired[1] - dbg0[1][1], 0, 0, 0, 0, think_calls, _player_att_n, 0, 0,
			n_side_draw[0] - dbg0[2][0], n_side_draw[1] - dbg0[2][1], n_shield_blocks[0] - dbg0[3][0], n_shield_blocks[1] - dbg0[3][1],
			n_charge_cuts[0] - dbg0[4][0], n_charge_cuts[1] - dbg0[4][1], n_charge_cut_kills[0] - dbg0[5][0], n_charge_cut_kills[1] - dbg0[5][1],
			n_crits[0] - dbg0[6][0], n_crits[1] - dbg0[6][1]])
		if c != d4: bad += 1; _dc_note("決策 計數 %s vs %s" % [str(c), str(d4)])
		_dc_check_done(bad)
	else:
		_decide_take(out[0])
		squad_alive = out[1]
		_arrows_take(out[2])
		_mv_desired = out[3]
		_mv_face = out[4]
		_dc_events = out[5]
		var c: PackedInt32Array = out[6]
		dbg_melee_kills[0] += c[0]; dbg_melee_kills[1] += c[1]
		dbg_fired[0] += c[2]; dbg_fired[1] += c[3]
		think_calls = c[8]
		_player_att_n = c[9]
		if c.size() > 13:
			n_side_draw[0] += c[12]; n_side_draw[1] += c[13]
		if c.size() > 15:
			n_shield_blocks[0] += c[14]; n_shield_blocks[1] += c[15]
		if c.size() > 19:
			n_charge_cuts[0] += c[16]; n_charge_cuts[1] += c[17]
			n_charge_cut_kills[0] += c[18]; n_charge_cut_kills[1] += c[19]
		_take_crits(c)
		rng.state = out[7]
		_arrow_next = out[8]
	_flush_events()


## GDScript 參考版（和 C++ 版同樣的順序）
func _gd_decide(sd: float) -> void:
	_deferring = true
	_recount_attackers()
	_think_all(sd)
	_move_and_fight(sd)
	_deferring = false


# ---------------------------------------------------------------------------
# 第 4 步：攻城戰的士兵運算（有 C++ 引擎就用 C++ 版；--sim=check 兩版都跑並逐值比對）
# ---------------------------------------------------------------------------
var _sg_ready := 0          # 0 = 還沒設定，1 = C++ 攻城可用，-1 = 不可用


## 攻擊名額重算、個人決策、行動決定、出手、放箭、移動推擠、跨層（全部士兵，每個士兵決策完立刻移動）
func _siege_soldiers(sd: float) -> void:
	if native == null or not _native_move_ready() or not _native_decide_ready() or not _native_siege_ready():
		_gd_decide(sd)
		_flush_events()
		return
	# C++ 只改自己的複本：--sim=check 時 GDScript 陣列原封不動，接著跑 GDScript 版再比對
	var chk := GameConfig.sim_backend == GameConfig.SimBackend.CHECK
	var out: Array = native.siege_pass(_decide_soa(), _siege_sqa(), _arrow_arrays(), _siege_params(sd), rng.state)
	if chk:
		var dbg0 := [dbg_melee_kills.duplicate(), dbg_fired.duplicate(), n_side_draw.duplicate(), n_shield_blocks.duplicate(),
			n_charge_cuts.duplicate(), n_charge_cut_kills.duplicate(), n_crits.duplicate()]
		_gd_decide(sd)
		var c: PackedInt32Array = out[4]
		var bad := _dc_compare(out[0], out[1], out[2], out[3], out[5], "攻城")   # i18n:off
		if int(out[6]) != _arrow_next: bad += 1; _dc_note("攻城 arrow_next")
		var d4 := PackedInt32Array([dbg_melee_kills[0] - dbg0[0][0], dbg_melee_kills[1] - dbg0[0][1], dbg_fired[0] - dbg0[1][0],
			dbg_fired[1] - dbg0[1][1], 0, 0, 0, 0, think_calls, _player_att_n, 0, 0,
			n_side_draw[0] - dbg0[2][0], n_side_draw[1] - dbg0[2][1], n_shield_blocks[0] - dbg0[3][0], n_shield_blocks[1] - dbg0[3][1],
			n_charge_cuts[0] - dbg0[4][0], n_charge_cuts[1] - dbg0[4][1], n_charge_cut_kills[0] - dbg0[5][0], n_charge_cut_kills[1] - dbg0[5][1],
			n_crits[0] - dbg0[6][0], n_crits[1] - dbg0[6][1]])
		if c != d4: bad += 1; _dc_note("攻城 計數 %s vs %s" % [str(c), str(d4)])   # i18n:off
		_dc_check_done(bad)
	else:
		_decide_take(out[0])
		squad_alive = out[1]
		_arrows_take(out[2])
		_dc_events = out[3]
		var c: PackedInt32Array = out[4]
		dbg_melee_kills[0] += c[0]; dbg_melee_kills[1] += c[1]
		dbg_fired[0] += c[2]; dbg_fired[1] += c[3]
		n_side_draw[0] += c[12]; n_side_draw[1] += c[13]
		n_shield_blocks[0] += c[14]; n_shield_blocks[1] += c[15]      # 2026-12-16 攻城戰的盾也算耐久
		n_charge_cuts[0] += c[16]; n_charge_cuts[1] += c[17]
		n_charge_cut_kills[0] += c[18]; n_charge_cut_kills[1] += c[19]
		_take_crits(c)
		think_calls = c[8]
		_player_att_n = c[9]
		rng.state = out[5]
		_arrow_next = out[6]
	_flush_events()


## 第一次用到時把攻城地圖的常數交給 C++
func _native_siege_ready() -> bool:
	if _sg_ready != 0:
		return _sg_ready > 0
	_sg_ready = -1
	if not native.has_method("siege_pass"):
		return false
	native.siege_setup(
		PackedFloat64Array([siege.lay.wall_x0, siege.lay.wall_x1, siege.lay.walk_x0, siege.lay.wall_h, SiegeMap.PARAPET_H,
			siege.lay.gate_half, siege.lay.gate_tunnel_h, siege.lay.ladder_run, SiegeMap.LADDER_HALF, SiegeMap.LADDER_SPEED,
			siege.lay.ramp_run, siege.lay.ramp_half, siege.lay.bastion_x.x, siege.lay.bastion_x.y, siege.lay.bastion_z.x,
			siege.lay.bastion_z.y, SiegeMap.RAM_LEN, SiegeMap.RAM_HALF_W, LADDER_DEAL_MULT, SIEGE_WALL_ARROW_MULT, LADDER_GAP,
			Role.NORMAL, Role.RAM, Src.CHARGE, SiegeMap.Zone.OUT, SiegeMap.Zone.IN, SiegeMap.Zone.WALL, SiegeMap.Zone.LADDER,
			LADDER_FALL_VX, LADDER_FALL_VY, LADDER_FALL_G,
			siege.lay.tower_h, siege.lay.tower_x0, siege.lay.tower_x1, siege.lay.stair_run, siege.lay.stair_z1,
			GameConfig.ram_roof, SiegeMap.RAM_ROOF_RIDGE, SiegeMap.RAM_ROOF_EAVE_Y,
			1.0 if GameConfig.crenel_block else 0.0, SiegeMap.LADDER_SILL_H, SiegeMap.STRIKE_H,
			siege.lay.gate_z, siege.lay.inner_x, siege.lay.inner_half, 1.0 if siege.lay.nav_fix else 0.0, Role.YARD,
			siege.belfry_half_len(), SiegeMap.BELFRY_HALF_W, SiegeMap.BELFRY_TOP, SiegeMap.BELFRY_CLIMB, SiegeMap.BELFRY_MEN_GAP,
			siege.moat_x.x, siege.moat_x.y, siege.lay.gate_half + SiegeMap.MOAT_BRIDGE_MARGIN, SiegeMap.MOAT_FILL_HALF, SiegeMap.MOAT_WAIT, SiegeMap.MOAT_LOOK] + siege.belfry.map(func(on: bool) -> float: return 1.0 if on else 0.0)),
		PackedFloat64Array(siege.lay.ladder_z), PackedFloat64Array(siege.lay.ramp_z))
	_sg_ready = 1
	return true


func _siege_sqa() -> Array:
	return _decide_sqa() + [squad_role, squad_zone, squad_ladder]


## params：_decide_params 的 20 個，加上移動用的玩家資訊（同 _player_ctx）、衝撞門檻與冷卻、攻城狀態
func _siege_params(sd: float) -> PackedFloat64Array:
	var a := _decide_params(sd)
	var ctx := _player_ctx()
	var pf: Vector3 = ctx[2]
	var rp := siege.ram_pos
	a.append_array([1.0 if ctx[0] else 0.0, pf.x, pf.y, pf.z, ctx[3], ctx[4], ctx[6], trample_speed, trample_cooldown,
		siege_attacker, 1.0 if sortie else 0.0, 1.0 if siege.gate_broken else 0.0, rp.x, rp.y, rp.z, siege.base_y])
	# 2026-12-18：雲梯狀態（每道：架好、有人扛、架設進度、位置 x、z）、守方遠程優先射梯
	for lk in siege.lay.ladder_z.size():
		var lp: Vector3 = siege.ladder_pos[lk]
		a.append_array([1.0 if siege.ladder_up[lk] else 0.0, 1.0 if siege.ladder_carried[lk] else 0.0, siege.ladder_raise[lk], lp.x, lp.z])
	a.append_array([1.0 if GameConfig.siege_arc_ladder else 0.0, SIEGE_ARC_LADDER_PREF, SIEGE_ARC_RAM_Z,
		SiegeMap.LADDER_CARRY_R, SiegeMap.LADDER_CARRY_SPEED, QUEUE_STOP, QUEUE_SLOW])
	for f in siege.moat_fill:
		a.append(1.0 if f >= 1.0 else 0.0)
	a.append_array([1.0 if siege_stall else 0.0, STALL_REACH, STALL_LADDER_DY, SIEGE_ARC_FOCUS if GameConfig.siege_arc_focus else 0.0,
		SIEGE_ARC_COUNTER, LADDER_MOUTH])
	return a


## 箭矢飛行與命中（每個物理步、全部的箭；野戰與攻城戰共用）
func _field_arrows(delta: float) -> void:
	if native == null or not _native_move_ready() or not _native_decide_ready():
		_deferring = true
		_update_arrows(delta)
		_deferring = false
		_flush_events()
		return
	# C++ 只改自己的複本：--sim=check 時 GDScript 陣列原封不動，接著跑 GDScript 版再比對
	var chk := GameConfig.sim_backend == GameConfig.SimBackend.CHECK
	var pl_ok := player != null and not player.dead
	var pc := player.body_center() if pl_ok else Vector3.ZERO
	var params := PackedFloat64Array([delta, 1.0 if pl_ok else 0.0, pc.x, pc.y, pc.z,
		((1.2 if player.mounted else 0.7) if pl_ok else 0.0), player.team if pl_ok else -1, battle_time,
		1.0 if immortal else 0.0, _grid_origin, cell_size, _grid_w, 1.0 if player != null else 0.0,
		1.0 if siege != null else 0.0, siege.base_y if siege != null else 0.0, 1.0 if (siege != null and siege.gate_broken) else 0.0,
		_track[0], _track[1], _tr_adm[0], _tr_adm[1]])
	if siege != null:
		params.append_array([siege.ram_pos.x, siege.ram_pos.y, siege.ram_pos.z])
		for lp in siege.ladder_pos:
			params.append(lp.x)             # 攻城塔擋箭要知道塔在哪裡
	var out: Array = native.arrow_pass(_decide_soa(), squad_alive, _arrow_arrays(), params, rng.state)
	if chk:
		var dbg0 := [dbg_arrow_hits.duplicate(), dbg_arrow_kills.duplicate(), dbg_wall_block.duplicate(), n_shield_blocks.duplicate(), n_crits.duplicate()]
		_deferring = true
		_update_arrows(delta)
		_deferring = false
		var c: PackedInt32Array = out[4]
		var bad := _dc_compare(out[0], out[1], out[2], out[3], out[5], "箭矢")   # i18n:off
		var d4 := PackedInt32Array([0, 0, 0, 0, dbg_arrow_hits[0] - dbg0[0][0], dbg_arrow_hits[1] - dbg0[0][1],
			dbg_arrow_kills[0] - dbg0[1][0], dbg_arrow_kills[1] - dbg0[1][1], arrows_in_flight, 0,
			dbg_wall_block[0] - dbg0[2][0], dbg_wall_block[1] - dbg0[2][1], 0, 0, n_shield_blocks[0] - dbg0[3][0], n_shield_blocks[1] - dbg0[3][1],
			0, 0, 0, 0, n_crits[0] - dbg0[4][0], n_crits[1] - dbg0[4][1]])
		if c != d4: bad += 1; _dc_note("箭矢 計數 %s vs %s" % [str(c), str(d4)])   # i18n:off
		_dc_check_done(bad)
	else:
		_decide_take(out[0])
		squad_alive = out[1]
		_arrows_take(out[2])
		_dc_events = out[3]
		var c: PackedInt32Array = out[4]
		dbg_arrow_hits[0] += c[4]; dbg_arrow_hits[1] += c[5]
		dbg_arrow_kills[0] += c[6]; dbg_arrow_kills[1] += c[7]
		dbg_wall_block[0] += c[10]; dbg_wall_block[1] += c[11]
		if c.size() > 15:
			n_shield_blocks[0] += c[14]; n_shield_blocks[1] += c[15]
		_take_crits(c)
		arrows_in_flight = c[8]
		rng.state = out[5]
	_flush_events()


func _take_crits(c: PackedInt32Array) -> void:
	if c.size() > 21:
		n_crits[0] += c[20]; n_crits[1] += c[21]


## 第一次用到時把常數與武器配置表交給 C++
func _native_decide_ready() -> bool:
	if _dc_ready != 0:
		return _dc_ready > 0
	_dc_ready = -1
	if not native.has_method("decide_pass"):
		return false
	native.decide_setup(
		PackedFloat64Array([search_radius, engage_radius, LEASH, ARCHER_RANGE, HIGH_GROUND_RANGE_MAX, HIGH_GROUND_RANGE_PER_M,
			ARCHER_MIN_RANGE, ARCHER_POINT_BLANK, CLOSE_SHOT_CD.x, CLOSE_SHOT_CD.y, CLOSE_SHOT_SPREAD, CLOSE_SHOT_DMG,
			ARCHER_REFUGE_RANGE, CAV_MELEE_TIME, CAV_DISENGAGE_TIME, max_attackers, max_attackers_player, think_near, think_far,
			walk_speed, run_speed, ARROW_SPEED, ARROW_GRAVITY, HIGH_GROUND_DMG_PER_M, MAX_ARROWS, ARROW_DAMAGE_MIN,
			ARROW_DAMAGE_MAX, ARROW_DAMAGE_PLAYER, ARROW_STUCK_TIME, UnitType.INFANTRY, UnitType.ARCHER, UnitType.CAVALRY,
			UnitType.SWORDSMAN, Order.MOVE, Order.CHARGE, Order.ATTACK, Form.TIGHT, Form.LOOSE, Form.WEDGE, State.DEAD,
			Src.MELEE, Src.ARROW, Src.PLAYER, Form.SHIELDWALL, GUARD_COS, GUARD_SPEED, SW_SPEED, SW_ARROW, SW_BLOCK_ADD,
			Guard.ARROW, Guard.WALL, SW_SPACING, Order.ROUT, BattleMorale.ROUT_SPEED,
			SIDEARM_DRAW, SIDEARM_SHEATHE, SIDEARM_SHEATHE_CAV, SIDEARM_SWITCH,
			HORSE_HIT_MELEE, HORSE_HIT_ARROW, HORSE_HIT_CHARGE, HORSE_KNOCKDOWN, Src.CHARGE, HORSE_FALL_DMG, HORSE_FALL_PER_SPEED, MOUNTED_RIDER_MULT,
			ARCHER_STEPBACK_LEASH, SIDEARM_WINDUP, SIDEARM_RECOVER,
			ARROW_SHIELD_DMG, BreakReact.NONE] + BREAK_STUN + BREAK_KNOCK + [ARMOR_PREF_BASE, Tag.ANTI_ARMOR, THROW_MIN_RANGE, Tag.THROW, Tag.JAVELIN, JAVELIN_THROW_RANGE,
			Tag.HORSE_ARCHER, HA_KITE_FOOT, HA_KITE_CAV, HA_FLEE_TIME, HA_EDGE, HA_SHOT_H, HA_FLEE_ANGLE,
			HA_ORBIT_DIST, HA_ORBIT_SPEED, HA_ORBIT_PULL, HA_ORBIT_TURN, 0.0, HA_SHIELDED_PEN, HA_FULL_HP, HA_WOUNDED_MIN, CharacterStats.HA_MOVE_REF,
			_near_r, NEAR_CAV_SLOW, CRIT_MULT, CRIT_MULT_LORD,
			1.0 if crowd_on else 0.0, CROWD_CAP, CROWD_CAP_CAV, CROWD_STEP, CROWD_KEEP, STEER_R, STEER_R_CAV, STEER_LOOK, STEER_LOOK_CAV, STEER_WAIT] + _steer_flat()),
		[PackedFloat64Array(U_WALK), PackedFloat64Array(U_RUN), PackedFloat64Array(U_SPACING), PackedFloat64Array(U_HEIGHT)],
		[_l_reach, _l_dmg_min, _l_dmg_max, _l_cd_min, _l_cd_max, _l_cos_half, _l_max_t, _l_acc, _l_block, _l_arrow, _l_min_d,
			_l_close, _l_backoff, _l_knock, _l_vs_cav, _l_g_arrow, _l_g_block, _l_g_charge, _l_armor, _l_side, _l_horse_armor,
			_l_shield_dmg, _l_break_dmg, _l_break_react,
			_l_range, _l_shot_min, _l_shot_max, _l_shot_anim, _l_pdmg, _l_pierce, _l_spread, _l_ammo, _l_spent, _l_pshield, _l_spd, _l_tags,
			_l_mpierce, _l_vs_charge, _l_charge_stop, _l_cav_pierce, _l_move_spread, _l_crit, _l_pcrit])
	_dc_ready = 1
	return true


func _steer_flat() -> Array:
	var a := []
	for d in STEER_DIRS:
		a.append_array(d)
	return a


func _decide_soa() -> Array:
	return [pos, prev_pos, vel, facing, team, squad, slot, hp, state, target, think_timer, atk_cooldown, atk_anim,
		atk_hit_at, stun, hit_flash, dead_time, attackers, trample_cd, utype, engage_t, disengage_t, lo,
		_cell_head, _cell_next, _sq_head, _sq_next, rad, arc_blocked, lvl, push_s, guard, side_out, horse_hp, shield_hp]


func _decide_sqa() -> Array:
	return [squad_team, squad_order, squad_anchor, squad_facing, squad_alive, squad_type, squad_form, squad_keep,
		squad_tsq, squad_center, squad_spread]


func _arrow_arrays() -> Array:
	return [arrow_pos, arrow_vel, arrow_team, arrow_src, arrow_state, arrow_life, arrow_mult, arrow_dmg]


## params：[組別, 組數, 時間步長, 戰鬥時間, 有玩家, 玩家可被鎖定, 玩家位置 xyz, 玩家騎馬, 玩家陣營, 玩家速度 xyz,
##   不死模式, 網格原點, 網格大小, 網格邊長, 下一支箭位置, 士兵數]
func _decide_params(sd: float) -> PackedFloat64Array:
	var has := player != null
	var pp := player.global_position if has else Vector3.ZERO
	var pv := player.move_velocity() if has else Vector3.ZERO
	return PackedFloat64Array([_sim_phase, sim_div, sd, battle_time, 1.0 if has else 0.0,
		1.0 if (has and player.is_targetable()) else 0.0, pp.x, pp.y, pp.z, 1.0 if (has and player.mounted) else 0.0,
		player_team(), pv.x, pv.y, pv.z, 1.0 if immortal else 0.0, _grid_origin, cell_size, _grid_w, _arrow_next, count])


## C++ 傳回的 22 個士兵陣列（順序同 _DC_NAMES；朝向、推擠、所在層只有攻城戰會改）
func _decide_take(o: Array) -> void:
	pos = o[0]; prev_pos = o[1]; vel = o[2]; hp = o[3]; state = o[4]; target = o[5]; think_timer = o[6]
	atk_cooldown = o[7]; atk_anim = o[8]; atk_hit_at = o[9]; stun = o[10]; hit_flash = o[11]; dead_time = o[12]
	attackers = o[13]; trample_cd = o[14]; engage_t = o[15]; disengage_t = o[16]; arc_blocked = o[17]
	facing = o[18]; push_s = o[19]; lvl = o[20]
	if o.size() > 21:
		side_out = o[21]
	if o.size() > 22:
		horse_hp = o[22]
	if o.size() > 23:
		shield_hp = o[23]


func _arrows_take(a: Array) -> void:
	arrow_pos = a[0]; arrow_vel = a[1]; arrow_team = a[2]; arrow_src = a[3]; arrow_state = a[4]
	arrow_life = a[5]; arrow_mult = a[6]; arrow_dmg = a[7]


func _dc_current() -> Array:
	return [pos, prev_pos, vel, hp, state, target, think_timer, atk_cooldown, atk_anim, atk_hit_at, stun, hit_flash,
		dead_time, attackers, trample_cd, engage_t, disengage_t, arc_blocked, facing, push_s, lvl, side_out, horse_hp, shield_hp]


## C++ 結果和剛跑完的 GDScript 結果逐值比對（遊戲照 GDScript 版的結果繼續）
func _dc_compare(soa: Array, alive: PackedInt32Array, ar: Array, ev: PackedFloat64Array, rs: int, what: String) -> int:
	var bad := 0
	var cur := _dc_current()
	for k in cur.size():
		if soa[k] != cur[k]:
			bad += 1
			var x = soa[k]
			var y = cur[k]
			for i in mini(x.size(), y.size()):
				if x[i] != y[i]:
					_dc_note("%s %s[%d]：C++ %s　GDScript %s" % [what, _DC_NAMES[k], i, str(x[i]), str(y[i])])
					break
	if alive != squad_alive: bad += 1; _dc_note(what + " squad_alive")
	var cur_ar := _arrow_arrays()
	for k in cur_ar.size():
		if ar[k] != cur_ar[k]:
			bad += 1
			_dc_note("%s %s" % [what, _AR_NAMES[k]])
	if ev != _dc_events:
		bad += 1
		_dc_note("%s 事件 C++ %d 筆　GDScript %d 筆" % [what, ev.size() / 6, _dc_events.size() / 6])
	if rs != rng.state: bad += 1; _dc_note(what + " 亂數狀態")
	for k in range(0, _dc_events.size(), 6):
		_dc_check_ev[int(_dc_events[k])] += 1
	return bad


func _dc_note(msg: String) -> void:
	if _dc_check_print < 20:
		_dc_check_print += 1
		print("[decide-check] 不一致：", msg)


func _dc_check_done(bad: int) -> void:
	_dc_check_n += 1
	_dc_check_bad += bad
	if _dc_check_n % 120 == 0:
		var e := _dc_check_ev
		print("[decide-check] 已比對 %d 段　不一致 %d 處　（含出手 %d、放箭 %d、箭落地或命中 %d、砍中玩家 %d、箭射中玩家 %d、玩家箭命中 %d、陣亡 %d、騎兵衝撞 %d、玩家騎馬衝撞 %d、中箭舉盾 %d、馬被打死 %d、盾被打破 %d、彈藥用完 %d、主將打中 %d）" % [_dc_check_n, _dc_check_bad, e[0], e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8], e[9], e[10], e[11], e[12], e[13]])


var _mv_ready := 0          # 0 = 還沒設定，1 = C++ 移動可用，-1 = 不可用
var _mv_check_n := 0
var _mv_check_bad := 0
var _mv_check_max := 0.0
var _mv_check_ev := PackedInt32Array([0, 0, 0, 0, 0])


## 第一次用到時把常數、地形、岩石交給 C++（之後地形不變；換場地會重建 BattleManager 的士兵，_clear 會重設）
func _native_move_ready() -> bool:
	if _mv_ready != 0:
		return _mv_ready > 0
	_mv_ready = -1
	if not native.has_method("move_pass"):
		return false
	var u_run := PackedFloat64Array()
	for v in U_RUN:
		u_run.append(v)
	var l_charge := PackedFloat64Array()
	for v in _l_charge:
		l_charge.append(v)
	# 舉盾的衝撞倍率（每種武器配置一個）接在常數後面
	var l_g_charge := PackedFloat64Array()
	for v in _l_g_charge:
		l_g_charge.append(v)
	# 長槍截停：常數 4 個，再接每種武器配置的倍率、槍尖距離、平均傷害、截停後馬速
	var l_set := PackedFloat64Array()
	for arr in [_l_set, _l_set_reach, _l_set_base, _l_set_slow]:
		for v in arr:
			l_set.append(v)
	var obs := PackedVector3Array()
	for ob in terrain.obstacles:
		obs.append(ob)
	var has_water := terrain.water_level != -INF
	native.move_setup(
		PackedFloat64Array([CAV_CHARGE_SPEED, CAV_TURN_SLOW, CAV_TURN_FAST, CAV_PUSH_SCALE, MAX_CONTACTS, UnitType.CAVALRY,
			State.IDLE, State.MOVE, State.ENGAGE, State.DEAD, 4.0, GUARD_COS, BRACE_CAV_SLOW, SW_CHARGE, Guard.WALL]) + l_g_charge
			+ PackedFloat64Array([SET_SPEAR_PER_SPEED, SET_SPEAR_WALL, SET_APPROACH_COS, _set_max_reach]) + l_set
			+ PackedFloat64Array([1.0 if crowd_on else 0.0, CROWD_HOLD, CROWD_HOLD_SPEED, CAV_SIDE_PUSH, CROWD_CAV_GAP, CAV_PUSH_TURN, CAV_SIDE_MAX]),
		u_run, l_charge, terrain.heights,
		PackedFloat64Array([terrain.samples, terrain.cell, terrain.half_extent(), terrain.uphill_penalty, terrain.downhill_bonus,
			terrain.ground_speed, 1.0 if has_water else 0.0, terrain.water_level if has_water else 0.0, BattleTerrain.OB_CELL,
			1.0 if siege == null else 0.0, terrain.cav_uphill_quad, terrain.cav_ground_speed, MOM_GAIN, MOM_UP_FREE, MOM_UPHILL, MOM_LOW_DECAY,
			MOM_TURN_FREE, MOM_TURN, MOM_HIT, MOM_DMG_BASE, MOM_DMG_MAX]),
		obs)
	_mv_ready = 1
	return true


func _move_params(delta: float, ctx: Array) -> PackedFloat64Array:
	var pp: Vector3 = ctx[1]
	var pf: Vector3 = ctx[2]
	return PackedFloat64Array([delta, 1.0 if ctx[0] else 0.0, pp.x, pp.y, pp.z, pf.x, pf.y, pf.z, ctx[3], ctx[4],
		1.0 if ctx[5] else 0.0, ctx[6], trample_speed, trample_cooldown, _grid_origin, cell_size, _grid_w, battle_time, ctx[7]])


## --sim=check：C++ 版和 GDScript 版從同一份輸入各算一次，逐值比對（遊戲照 GDScript 版的結果繼續）
func _move_check(c_out: Array) -> void:
	var bad := 0
	var mx := 0.0
	var gd := [pos, vel, facing, push_s]
	for a in 4:
		var x: PackedVector3Array = gd[a]
		var y: PackedVector3Array = c_out[a]
		for i in count:
			var dv := (x[i] - y[i]).abs()
			var m := maxf(dv.x, maxf(dv.y, dv.z))
			if m > 0.0:
				bad += 1
				mx = maxf(mx, m)
	var cs: PackedByteArray = c_out[4]
	var ct: PackedFloat32Array = c_out[5]
	var ce: PackedFloat64Array = c_out[6]
	var cm: PackedFloat32Array = c_out[7]
	for i in count:
		if cs[i] != state[i]:
			bad += 1
		if ct[i] != trample_cd[i]:
			bad += 1
		if cm[i] != cmom[i]:
			bad += 1
			mx = maxf(mx, absf(cm[i] - cmom[i]))
	if ce.size() != _mv_events.size():
		bad += 1
	else:
		for k in ce.size():
			if ce[k] != _mv_events[k]:
				bad += 1
				mx = maxf(mx, absf(ce[k] - _mv_events[k]))
	for k in range(0, _mv_events.size(), MV_EV):
		_mv_check_ev[int(_mv_events[k])] += 1
	_mv_check_n += 1
	_mv_check_bad += bad
	_mv_check_max = maxf(_mv_check_max, mx)
	if _mv_check_n % 60 == 0:
		print("[move-check] 已比對 %d 步　不一致的數值 %d 個　最大差異 %s　（含騎兵衝撞 %d 次、玩家騎馬衝撞 %d 次、長槍迎擊 %d 次、玩家被迎擊 %d 次、撞在盾上 %d 次）" % [_mv_check_n, _mv_check_bad, str(_mv_check_max), _mv_check_ev[0], _mv_check_ev[1], _mv_check_ev[2], _mv_check_ev[3], _mv_check_ev[4]])


func _gd_move_pass(delta: float, ctx: Array) -> void:
	_pl_set_done = false
	for i in range(_sim_phase, count, sim_div):
		if state[i] != State.DEAD:
			_move_one(i, _mv_desired[i], _mv_face[i], 0, delta, true, ctx)


## 玩家資訊（推擠、衝撞、讓路用）：[有玩家, 位置, 前進方向, 速度, 半徑, 騎馬, 陣營]
func _player_ctx() -> Array:
	var has_player := player != null and not player.dead
	var pl_pos := Vector3.ZERO
	var pl_fwd := Vector3.ZERO
	var pl_speed := 0.0
	var pl_radius := 0.5
	if has_player:
		pl_pos = player.global_position
		var mv := player.move_velocity()
		pl_speed = mv.length()
		pl_fwd = mv / pl_speed if pl_speed > 0.1 else player.facing
		pl_radius = 1.3 if player.mounted else 0.5
	# 玩家的衝鋒動能（騎馬才有；步行、攻城戰 = 1，不影響）
	var pl_mom := 1.0
	if has_player and player.mounted and siege == null and player.horse != null:
		pl_mom = player.horse.mom
	return [has_player, pl_pos, pl_fwd, pl_speed, pl_radius, has_player and player.mounted, player.team if has_player else -1, pl_mom]


## 衝撞事件（移動那一步只記下來，結束後依序結算傷害；擊退速度已在移動裡加上）
## 每筆 MV_EV（9）個數字：種類（0 騎兵撞敵、1 玩家騎馬撞士兵、2 騎兵被長槍截停、3 玩家被長槍截停、4 撞在盾上）、被撞的士兵、傷害、擊退 x、擊退 z、速度，
## 再加 出手的騎兵（玩家 = -1）、撞之前的衝鋒動能、撞之前的速度
## 種類 2 的「擊退 x」放的是刺中它的步兵編號
func _apply_move_events() -> void:
	var k := 0
	while k + MV_EV - 1 < _mv_events.size():
		var base := k
		var kind := int(_mv_events[k])
		var j := int(_mv_events[k + 1])
		var dmg := _mv_events[k + 2]
		var knock := Vector3(_mv_events[k + 3], 0, _mv_events[k + 4])
		var spd := _mv_events[k + 5]
		k += MV_EV
		if kind == 0 or kind == 4:
			dbg_charge_hits[team[j]] += 1
			dbg_charge_dmg[team[j]] += dmg
			if dbg_hit_log_on:
				# 量測用：[時間, 衝撞的騎兵, 撞之前的動能, 撞之前的速度, 傷害]
				dbg_hit_log.append([battle_time, int(_mv_events[base + 6]), _mv_events[base + 7], _mv_events[base + 8], dmg])
		elif kind == 1 and player != null and player.horse != null and siege == null:
			player.horse.mom *= MOM_HIT        # 玩家騎馬撞到人：動能跟士兵一樣剩 × MOM_HIT
			if _dense_log:
				print("[dense] t=%.1f d=%.2f dmg=%.1f" % [battle_time, _dense(j), dmg])
		if kind == 0:
			var ck := _damage_preknocked(j, dmg, knock, Src.CHARGE)
			if _is_tracked(int(_mv_events[base + 6])):
				_credit(int(_mv_events[base + 6]), j, dmg, ck, BattleLordGrowth.Kind.CHARGE)
			cavalry_impact.emit(pos[j] + Vector3(0, 1.0, 0), spd)
		elif kind == 4:
			# 騎兵撞在舉起的盾上：盾照舊只減傷（dmg 已經乘過了），另外扣盾的耐久；撞破了再加破盾傷害
			var ci := int(spd)
			var had := shield_hp[j] > 0.0
			dmg += _charge_shield(j, ci, dmg)
			var ck4 := _damage_preknocked(j, dmg, knock, Src.CHARGE)
			if _is_tracked(ci):
				_credit(ci, j, dmg, ck4, BattleLordGrowth.Kind.CHARGE)
			if had and shield_hp[j] == 0.0 and state[j] != State.DEAD:
				stun[j] = maxf(stun[j], BREAK_STUN[BreakReact.HEAVY])     # 盾被撞破：失衡久一點
			cavalry_impact.emit(pos[j] + Vector3(0, 1.0, 0), vel[ci].length() / BRACE_CAV_SLOW if ci >= 0 and ci < count else 8.0)
		elif kind == 3:
			_player_speared(j, dmg)
		elif kind == 2:
			# 長槍截停：衝鋒的騎兵被刺中（算近戰擊殺）；刺的人播刺擊動作、進入出手冷卻
			var st := 1 - team[j]
			dbg_set_hits[st] += 1
			dbg_set_dmg[st] += minf(dmg, hp[j])
			_set_busy(int(_mv_events[base + 3]))
			var sk := _damage_preknocked(j, dmg, Vector3.ZERO, Src.MELEE, HORSE_HIT_SET)
			if sk:
				dbg_set_kills[st] += 1
			if _is_tracked(int(_mv_events[base + 3])):
				_credit(int(_mv_events[base + 3]), j, dmg, sk, BattleLordGrowth.Kind.SPEAR_SET)
		else:
			var killed := _damage_preknocked(j, dmg, knock, Src.PLAYER)
			player.credit(dmg, killed, "")     # 馬踏：只給經驗
			trampled.emit(pos[j] + Vector3(0, 1.0, 0), spd, killed)


## 衝撞撞在舉起的盾上：用減傷前的衝撞傷害（dmg ÷ 舉盾倍率）× 騎兵武器的 charge_shield 扣盾的耐久。
## 撞破了回傳要加上的破盾傷害（減傷前衝撞傷害 × charge_break），並換成沒盾的配置、硬直；沒破回傳 0
func _charge_shield(j: int, ci: int, dmg: float) -> float:
	if shield_hp[j] <= 0.0 or ci < 0 or ci >= count or state[j] == State.DEAD:
		return 0.0
	var gj := guard[j]
	var gm: float = _l_g_charge[lo[j]] * (_wall_mult(SW_CHARGE, _wall_str(j)) if gj.y == Guard.WALL else 1.0)
	var raw := dmg / maxf(gm, 0.05)
	n_shield_blocks[team[j]] += 1
	shield_hp[j] -= raw * _l_charge_shield[lo[ci]]
	if shield_hp[j] > 0.0:
		return 0.0
	shield_hp[j] = 0.0
	n_charge_broken[team[j]] += 1
	_break_shield(j, BreakReact.HEAVY)
	return raw * _l_charge_break[lo[ci]]


## 平舉騎槍衝刺（見檔頭 COUCH_*）：每個物理步，所有騎著活馬、能平舉、在奔馳的騎兵找槍尖前方最近的敵人（含玩家）刺一下
func _couch_pass(delta: float) -> void:
	couch_vis.clear()
	var has_pl := player != null and not player.dead and player.is_targetable()
	var pl_c := Vector3.ZERO
	var pl_r := 0.5
	if has_pl:
		pl_c = player.global_position
		pl_r = 1.3 if player.mounted else 0.5
	var rc := int(ceil((COUCH_REACH + 1.0) / cell_size))
	for i in count:
		var l := lo[i]
		if _l_couch_dmg[l] <= 0.0 or utype[i] != UnitType.CAVALRY or state[i] == State.DEAD or horse_hp[i] <= 0.0:
			continue
		var v := vel[i]
		var spd := Vector2(v.x, v.z).length()
		if spd < COUCH_SPEED or stun[i] > 0.0:
			couch_t[i] = 0.0
			continue
		couch_t[i] += delta
		# 要真的在衝鋒：連續奔馳 COUCH_LOWER 秒，而且衝鋒動能夠（攻城戰沒有動能，只看秒數）
		if couch_ready[i] > battle_time or atk_anim[i] > 0.0 or couch_t[i] < COUCH_LOWER or (siege == null and cmom[i] < MOM_COUCH):
			continue
		couch_vis[i] = true
		var vdx := v.x / spd
		var vdz := v.z / spd
		var p := pos[i]
		var best := INF
		var bj := -1
		var cx := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
		var cz := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
		for gz in range(maxi(cz - rc, 0), mini(cz + rc + 1, _grid_w)):
			for gx in range(maxi(cx - rc, 0), mini(cx + rc + 1, _grid_w)):
				var j := _cell_head[gz * _grid_w + gx]
				while j != -1:
					if team[j] != team[i] and state[j] != State.DEAD:
						var dx := pos[j].x - p.x
						var dz := pos[j].z - p.z
						var d := sqrt(dx * dx + dz * dz)
						if d > 0.001 and d <= COUCH_REACH + rad[j] and d < best and (dx * vdx + dz * vdz) > COUCH_COS * d:
							best = d
							bj = j
					j = _cell_next[j]
		var hit_pl := false
		if has_pl and player.team != team[i]:
			var dx := pl_c.x - p.x
			var dz := pl_c.z - p.z
			var d := sqrt(dx * dx + dz * dz)
			if d > 0.001 and d <= COUCH_REACH + pl_r and d < best and (dx * vdx + dz * vdz) > COUCH_COS * d:
				hit_pl = true
		if bj < 0 and not hit_pl:
			continue
		if not hit_pl and _spear_faces(bj, p, vdx, vdz):
			continue      # 槍尖對著的是面向著馬的長槍兵：騎槍刺不進長槍林（架好的會在移動裡先截停馬；在出手、收槍的照舊只有馬身衝撞）
		var raw := _l_couch_dmg[l] + spd * _l_couch_spd[l]
		var dir := Vector3(vdx, 0, vdz)
		var held := false
		if hit_pl:
			held = _couch_player(i, raw, dir, spd)
		else:
			var r: Array = couch_hit(bj, raw, dir, spd, _l_couch_shield[l], _l_couch_break[l], team[i], Src.CHARGE)
			held = r[1]
		couch_vis.erase(i)
		# 刺完：播刺擊動作、收槍；撞在撐住的盾上馬被擋下，否則照樣往前衝
		atk_anim[i] = COUCH_ANIM
		atk_cooldown[i] = maxf(atk_cooldown[i], COUCH_ANIM)
		atk_hit_at[i] = 0.0
		couch_ready[i] = battle_time + COUCH_RECOVER
		vel[i] = v * (COUCH_HELD_SLOW if held else COUCH_PASS_SLOW)
		if _l_alt[l] >= 0:
			_swap_weapon(i)              # 騎槍刺中了（騎槍卡在人身上／折斷）：拔近戰武器接著砍


## 騎槍 ⇄ 近戰武器（見檔頭 ALT_*）：只看帶著兩種武器、騎著活馬的騎士
func _lance_swap(delta: float) -> void:
	for i in count:
		var l := lo[i]
		var al := _l_alt[l]
		if al < 0 or utype[i] != UnitType.CAVALRY or state[i] == State.DEAD:
			continue
		var v := vel[i]
		var spd := Vector2(v.x, v.z).length()
		if _l_couch_dmg[l] > 0.0:
			# 拿著騎槍：跑不快、目標就在身邊 → 換近戰武器
			var tg := target[i]
			var near := false
			if spd < COUCH_SPEED:
				if tg >= 0:
					near = pos[tg].distance_to(pos[i]) <= ALT_DRAW_R + rad[tg]
				elif tg == TARGET_PLAYER and player != null:
					near = player.global_position.distance_to(pos[i]) <= ALT_DRAW_R + 1.0
			alt_t[i] = alt_t[i] + delta if near else 0.0
			if alt_t[i] >= ALT_DRAW_T:
				_swap_weapon(i)
		else:
			# 拿著近戰武器：奔馳起來、身邊沒有敵人 → 換回騎槍準備下一次衝鋒
			if spd < COUCH_SPEED or atk_anim[i] > 0.0 or _enemy_within(i, ALT_CLEAR_R):
				alt_t[i] = 0.0
				continue
			alt_t[i] += delta
			if alt_t[i] >= ALT_LANCE_T:
				_swap_weapon(i)


func _swap_weapon(i: int) -> void:
	var nl := _l_alt[lo[i]]
	if nl < 0:
		return
	if _l_couch_dmg[lo[i]] > 0.0:
		n_lance_swap[team[i]] += 1
	else:
		n_lance_back[team[i]] += 1
	lo[i] = nl
	alt_t[i] = 0.0
	atk_cooldown[i] = maxf(atk_cooldown[i], ALT_SWITCH)
	_dismounted_dirty = true             # 畫面重新分配士兵圖集


## r 公尺內有沒有活著的敵人（含玩家）；用移動用的格子
func _enemy_within(i: int, r: float) -> bool:
	var p := pos[i]
	if player != null and not player.dead and player.team != team[i] and player.global_position.distance_squared_to(p) <= r * r:
		return true
	var rc := int(ceil(r / cell_size))
	var cx := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var cz := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	for gz in range(maxi(cz - rc, 0), mini(cz + rc + 1, _grid_w)):
		for gx in range(maxi(cx - rc, 0), mini(cx + rc + 1, _grid_w)):
			var j := _cell_head[gz * _grid_w + gx]
			while j != -1:
				if team[j] != team[i] and state[j] != State.DEAD:
					var dx := pos[j].x - p.x
					var dz := pos[j].z - p.z
					if dx * dx + dz * dz <= r * r:
						return true
				j = _cell_next[j]
	return false


## 士兵 j 是不是拿長槍類（會截停）、正面對著從 p 往 (vdx, vdz) 衝來的馬（跟長槍截停的角度條件一樣，不看距離、出手、收槍）
func _spear_faces(j: int, p: Vector3, vdx: float, vdz: float) -> bool:
	if _l_set[lo[j]] <= 0.0:
		return false
	var dx := pos[j].x - p.x
	var dz := pos[j].z - p.z
	var d := sqrt(dx * dx + dz * dz)
	if d < 0.001:
		return false
	var ux := dx / d
	var uz := dz / d
	return ux * vdx + uz * vdz > SET_APPROACH_COS and -(facing[j].x * ux + facing[j].z * uz) > GUARD_COS


## 平舉騎槍刺中士兵 j（士兵的騎兵與玩家共用）：raw = 刺擊傷害、dir = 馬前進方向、cs／cb = couch_shield／couch_break、
## t = 攻擊方陣營、src = 擊殺算誰的（士兵 Src.CHARGE、玩家 Src.PLAYER）。
## 回傳 [刺死了沒, 被盾撐住了沒, 實際造成的傷害（減傷前）, 刺穿了盾沒]
func couch_hit(j: int, raw: float, dir: Vector3, spd: float, cs: float, cb: float, t: int, src: int) -> Array:
	if j < 0 or j >= count or state[j] == State.DEAD:
		return [false, false, 0.0, false]
	var dmg := raw
	var held := false
	var broke := false
	var gj := guard[j]
	if gj.y > 0.0 and atk_anim[j] <= 0.0 and _l_g_charge[lo[j]] < 1.0 and shield_hp[j] != 0.0 and Vector3(gj.x, 0, gj.z).dot(-dir) > GUARD_COS:
		var gm: float = _l_g_charge[lo[j]] * (_wall_mult(SW_CHARGE, _wall_str(j)) if gj.y == Guard.WALL else 1.0)
		dmg = raw * gm
		if shield_hp[j] > 0.0:
			n_shield_blocks[team[j]] += 1
			shield_hp[j] -= raw * cs
			if shield_hp[j] <= 0.0:
				shield_hp[j] = 0.0
				broke = true
				dmg += raw * cb
				n_couch_broken[team[j]] += 1
				_break_shield(j, BreakReact.HEAVY)
			else:
				held = true
				n_couch_held[team[j]] += 1
	var knock := dir * (0.25 if held else 0.8 + spd * 0.06)
	var hch := 0.0
	if horse_hp[j] > 0.0:
		hch = 1.0 if _couch_rng.randf() < HORSE_HIT_CHARGE else 0.0
	n_couch_hits[t] += 1
	n_couch_dmg[t] += dmg
	trample_cd[j] = maxf(trample_cd[j], trample_cooldown)     # 剛被槍刺中的人，同一匹馬緊接著撞上不再算一次衝撞
	var killed := apply_damage(j, dmg, knock, src, hch)
	if killed:
		n_couch_kills[t] += 1
	elif broke:
		stun[j] = maxf(stun[j], BREAK_STUN[BreakReact.HEAVY])
	cavalry_impact.emit(pos[j] + Vector3(0, 1.1, 0), spd * (0.6 if held else 1.2))
	return [killed, held, dmg, broke]


## 士兵的平舉騎槍刺中玩家：玩家舉盾照常判斷（衝擊型：盾只減傷、照樣扣耐久，跟長槍截停刺中玩家一樣）。回傳玩家的盾有沒有撐住
func _couch_player(i: int, raw: float, dir: Vector3, spd: float) -> bool:
	var l := lo[i]
	var had_shield: bool = player.shield_counts() and player.guard_kind() == "shield" and player.shield_hp > 0.0
	var guarding: bool = player.call("_blocks", pos[i], false)
	n_couch_hits[team[i]] += 1
	n_couch_dmg[team[i]] += raw
	player.take_damage(raw, pos[i], false, HORSE_HIT_CHARGE, [_l_couch_shield[l], _l_couch_break[l], BreakReact.HEAVY], true)
	cavalry_impact.emit(player.global_position + Vector3(0, 1.4, 0), spd)
	var held := guarding and had_shield and player.shield_hp > 0.0
	if guarding and had_shield:
		if held:
			n_couch_held[player.team] += 1
		else:
			n_couch_broken[player.team] += 1
	if player.dead:
		n_couch_kills[team[i]] += 1
	return held


## 玩家的平舉騎槍（player.gd 每個物理步呼叫）：from = 玩家位置、fwd = 馬前進方向、spd = 馬速、reach = 槍尖距離。
## 找正前方最近的敵兵刺一下（跟士兵同一套 couch_hit）。回傳 [士兵編號（-1 = 沒刺到）, 刺死了沒, 被盾撐住了沒, 傷害, 刺穿了盾沒]
func player_couch(from: Vector3, fwd: Vector3, spd: float, reach: float, raw: float, cs: float, cb: float, t: int) -> Array:
	if not _couch_on or count == 0:
		return [-1, false, false, 0.0, false]
	var best := INF
	var bj := -1
	var rc := int(ceil((reach + 1.0) / cell_size))
	var cx := clampi(int((from.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var cz := clampi(int((from.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	for gz in range(maxi(cz - rc, 0), mini(cz + rc + 1, _grid_w)):
		for gx in range(maxi(cx - rc, 0), mini(cx + rc + 1, _grid_w)):
			var j := _cell_head[gz * _grid_w + gx]
			while j != -1:
				if team[j] != t and state[j] != State.DEAD:
					var dx := pos[j].x - from.x
					var dz := pos[j].z - from.z
					var d := sqrt(dx * dx + dz * dz)
					if d > 0.001 and d <= reach + rad[j] and d < best and (dx * fwd.x + dz * fwd.z) > COUCH_COS * d:
						best = d
						bj = j
				j = _cell_next[j]
	if bj < 0:
		return [-1, false, false, 0.0, false]
	var r: Array = couch_hit(bj, raw, fwd, spd, cs, cb, t, Src.PLAYER)
	return [bj, r[0], r[1], r[2], r[3]]


## 刺出截停的那個人：播刺擊動作、進入出手冷卻（這段時間不能再截停下一匹）
func _set_busy(j: int) -> void:
	if j < 0 or j >= count or state[j] == State.DEAD:
		return
	atk_anim[j] = SET_ANIM
	atk_cooldown[j] = maxf(atk_cooldown[j], SET_ANIM)
	set_ready[j] = battle_time + SET_RECOVER


## 長槍截停刺中玩家的馬：j = 刺中的士兵。玩家照常可以舉盾擋（take_damage 會判斷），馬速剩 set_slow
func _player_speared(j: int, dmg: float) -> void:
	if player == null or player.dead or battle_time < _pl_speared_until:
		return
	_pl_speared_until = battle_time + PLAYER_SPEARED_GAP
	dbg_set_pl_hits += 1
	dbg_set_pl_dmg += dmg
	_set_busy(j)
	player.take_damage(dmg, pos[j], false, HORSE_HIT_SET, shield_info(lo[j]), true)      # 槍尖對著馬：多半刺在馬身上
	if player.mounted and player.horse:
		player.horse.speed *= _l_set_slow[lo[j]]
		player.horse.side *= _l_set_slow[lo[j]]


## 和 apply_damage 一樣，但擊退速度已經在移動裡加過了
func _damage_preknocked(i: int, dmg: float, knock: Vector3, src: int, horse_ch := -1.0) -> bool:
	if state[i] == State.DEAD:
		return false
	var v := vel[i]
	var riding := horse_hp[i] > 0.0
	var killed := apply_damage(i, dmg, knock, src, horse_ch)
	vel[i] = v * 0.3 if (riding and horse_hp[i] <= 0.0) else v     # 這一下把馬打死了：落馬，速度照落馬算
	return killed



## 一個士兵的推擠、衝撞、轉向、速度、位置（決策算好的 desired、face 進來）。
## deferred = true：衝撞的傷害先記成事件（_mv_events），擊退速度當場加上；false（攻城戰）：當場結算（原本的做法）
func _move_one(i: int, desired: Vector3, face: Vector3, climb: int, delta: float, deferred: bool, ctx: Array = []) -> void:
	if ctx.is_empty():
		ctx = _player_ctx()
	var has_player: bool = ctx[0]
	var pl_pos: Vector3 = ctx[1]
	var pl_fwd: Vector3 = ctx[2]
	var pl_speed: float = ctx[3]
	var pl_radius: float = ctx[4]
	var pl_mounted: bool = ctx[5]
	var pl_team: int = ctx[6]
	var p := pos[i]
	var v := vel[i]
	var ut := utype[i]
	var run: float = U_RUN[ut] * _l_spd[lo[i]]
	if siege != null and _ladder_carrier(i):
		run *= SiegeMap.LADDER_CARRY_SPEED
	if siege != null and lvl[i] == 0:
		desired = siege.moat_steer(p, desired)
	# 分離力（網格鄰居）
	var push := Vector3.ZERO
	var fpx := 0.0      # 其中友軍推的部分
	var fpz := 0.0
	var my_r := rad[i]
	var my_team := team[i]
	var cav_speed := v.length() if ut == UnitType.CAVALRY else 0.0
	# 衝鋒動能（只有野戰的騎兵；其他人固定 0，攻城戰衝撞不乘）
	var use_mom := ut == UnitType.CAVALRY and siege == null
	var mom := cmom[i] if use_mom else 0.0
	var pl_mom: float = ctx[7] if ctx.size() > 7 else 1.0
	# 排隊：前進方向正前方有同隊友軍時放慢，而不是硬擠過去（擠在一起卡卡的主因）
	var block := 0.0
	var ddl := Vector2(desired.x, desired.z).length()
	var ddx := desired.x / ddl if ddl > 0.1 else 0.0
	var ddz := desired.z / ddl if ddl > 0.1 else 0.0
	var cx := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var cz := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	# 長槍截停：衝鋒中衝進前方長槍／大劍兵的槍尖 → 被刺中、馬被截停（撞上之前就停下，所以後面不算衝撞）（和 C++ 同一套算式）
	if deferred and siege == null and cav_speed > CAV_CHARGE_SPEED and _set_max_reach > 0.0:
		var vdx := v.x / cav_speed
		var vdz := v.z / cav_speed
		var sj := -1
		var best := INF
		var rc := int(ceil((_set_max_reach + my_r) / cell_size))
		for gz in range(maxi(cz - rc, 0), mini(cz + rc + 1, _grid_w)):
			for gx in range(maxi(cx - rc, 0), mini(cx + rc + 1, _grid_w)):
				var j := _cell_head[gz * _grid_w + gx]
				while j != -1:
					var lj := lo[j]
					if team[j] != my_team and _l_set[lj] > 0.0 and state[j] != State.DEAD and atk_anim[j] <= 0.0 and set_ready[j] <= battle_time:
						var dx := pos[j].x - p.x
						var dz := pos[j].z - p.z
						var d := sqrt(dx * dx + dz * dz)
						if d > 0.001 and d <= _l_set_reach[lj] + my_r and d < best:
							var ux := dx / d
							var uz := dz / d
							if ux * vdx + uz * vdz > SET_APPROACH_COS and -(facing[j].x * ux + facing[j].z * uz) > GUARD_COS:
								sj = j
								best = d
					j = _cell_next[j]
		if sj >= 0:
			var sd := (_l_set_base[lo[sj]] + cav_speed * SET_SPEAR_PER_SPEED) * _l_set[lo[sj]]
			var gs := guard[sj]
			if gs.y == Guard.WALL and -(gs.x * vdx + gs.z * vdz) > GUARD_COS:
				sd *= 1.0 + SET_SPEAR_WALL * _wall_str(sj)
			_mv_events.append_array([2.0, i, sd, sj, 0.0, cav_speed, i, mom, cav_speed])
			v *= _l_set_slow[lo[sj]]
			cav_speed = v.length()
	var contacts := 0
	for gz in range(maxi(cz - 1, 0), mini(cz + 2, _grid_w)):
		if contacts >= MAX_CONTACTS:
			break
		for gx in range(maxi(cx - 1, 0), mini(cx + 2, _grid_w)):
			if contacts >= MAX_CONTACTS:
				break
			var j := _cell_head[gz * _grid_w + gx]
			while j != -1 and contacts < MAX_CONTACTS:
				if j != i and (siege == null or absf(pos[j].y - p.y) < 1.3):
					var dx := p.x - pos[j].x
					var dz := p.z - pos[j].z
					var d2 := dx * dx + dz * dz
					if ddl > 0.1 and team[j] == my_team and d2 < 2.6 and state[j] != State.DEAD:
						var ahead_j := -(dx * ddx + dz * ddz)
						if ahead_j > 0.0 and ahead_j * ahead_j > d2 * 0.6:
							block = maxf(block, 1.0 - sqrt(d2) / 1.6)
					var sd := my_r + rad[j] + 0.1
					if crowd_on and siege == null and ut == UnitType.CAVALRY and utype[j] == UnitType.CAVALRY and team[j] == my_team and cav_speed < CAV_CHARGE_SPEED:
						sd += CROWD_CAV_GAP
					if d2 < sd * sd and d2 > 0.000001:
						contacts += 1
						var dd := sqrt(d2)
						var k := (sd - dd) / dd
						if crowd_on and siege == null and team[j] == my_team:
							# 站定的人少被推，走動的人多讓開
							var hold_i := v.length_squared() < CROWD_HOLD_SPEED * CROWD_HOLD_SPEED
							if hold_i != (vel[j].length_squared() < CROWD_HOLD_SPEED * CROWD_HOLD_SPEED):
								k *= CROWD_HOLD if hold_i else 2.0 - CROWD_HOLD
						push.x += dx * k
						push.z += dz * k
						if team[j] == my_team:
							fpx += dx * k
							fpz += dz * k
						# 騎兵衝撞：高速撞上前方的敵兵 → 傷害＋擊飛，自己也減速
						if cav_speed > CAV_CHARGE_SPEED and team[j] != my_team and trample_cd[j] <= 0.0 \
								and (-dx * v.x - dz * v.z) > 0.0:
							trample_cd[j] = trample_cooldown
							var vdir := v / cav_speed
							var c_dmg := (10.0 + cav_speed * 1.5) * _l_charge[lo[i]]
							var mom0 := mom
							if use_mom:
								c_dmg *= mom_dmg_mult(mom)
								mom *= MOM_HIT
							# 楔形（排得整齊時）：衝撞更痛、撞人後馬速保留較多（和 C++ 同一套算式）
							var wedge := _wedge_str(i)
							if wedge > 0.0:
								c_dmg *= 1.0 + BattleFormation.WEDGE_DMG * wedge
							var c_knock := vdir * (0.5 + cav_speed * 0.08)
							var braced := false
							var gj := guard[j]
							if gj.y > 0.0 and atk_anim[j] <= 0.0 and _l_g_charge[lo[j]] < 1.0 and Vector3(gj.x, 0, gj.z).dot(-vdir) > GUARD_COS:
								# 撞上舉盾的人（盾朝著馬）：傷害、擊退都減輕，馬也被擋得比較慢
								var gm: float = _l_g_charge[lo[j]] * (_wall_mult(SW_CHARGE, _wall_str(j)) if gj.y == Guard.WALL else 1.0)
								c_dmg *= gm
								c_knock *= gm
								braced = true
							# 緊密／鬆散（被撞的那一隊）：傷害、擊退、撞人後馬速（和 C++ 同一套）
							var dm: PackedFloat64Array = BattleFormation.density_mults(_dense(j))
							c_dmg *= dm[0]
							c_knock *= dm[1]
							if not deferred:
								_hit_from = i
								apply_damage(j, c_dmg, c_knock, Src.CHARGE)
								if _deferring:
									_ev(7, cav_speed, 0.0, pos[j] + Vector3(0, 1.0, 0))
								else:
									cavalry_impact.emit(pos[j] + Vector3(0, 1.0, 0), cav_speed)
							elif state[j] != State.DEAD:
								vel[j] = vel[j] + Vector3(c_knock.x, 0, c_knock.z) * 8.0
								# 撞在舉起的盾上：事件 4，最後一格改放衝撞的騎兵（段末算盾的耐久要用他的騎槍）；其餘照舊是事件 0（最後一格 = 速度）
								_mv_events.append_array([4.0 if braced else 0.0, j, c_dmg, c_knock.x, c_knock.z, float(i) if braced else cav_speed, i, mom0, cav_speed])
							v *= (BRACE_CAV_SLOW if braced else (0.6 + (BattleFormation.WEDGE_KEEP - 0.6) * wedge if wedge > 0.0 else 0.6)) * dm[2]
							cav_speed = v.length()
				j = _cell_next[j]
	# 地形障礙（岩石）
	var ob_push := Vector3.ZERO
	var tree_n := Vector3.ZERO
	for ob in terrain.obstacles_near(p.x, p.z):
		var ox := p.x - ob.x
		var oz := p.z - ob.y
		var rr := ob.z + my_r
		var od2 := ox * ox + oz * oz
		if od2 < rr * rr and od2 > 0.000001:
			var od := sqrt(od2)
			if siege == null:
				ob_push.x += ox / od * (rr - od) * 2.0
				ob_push.z += oz / od * (rr - od) * 2.0
				tree_n = Vector3(ox / od, 0, oz / od)
			else:
				push.x += ox / od * (rr - od) * 2.0
				push.z += oz / od * (rr - od) * 2.0
	if tree_n != Vector3.ZERO:
		# 實心樹（步騎都一樣）：想往樹裡走的分量改成沿著樹幹繞（往側邊），不會穿過樹幹，但可以貼著樹移動
		var din := desired.x * tree_n.x + desired.z * tree_n.z
		if din < 0.0:
			var dmag := Vector2(desired.x, desired.z).length()
			desired -= tree_n * din
			var tl := Vector2(desired.x, desired.z).length()
			if tl < dmag * 0.3:
				var side := Vector3(-tree_n.z, 0, tree_n.x)
				if side.x * desired.x + side.z * desired.z < 0.0:
					side = -side
				desired = side * dmag * 0.5
	# 玩家與馬：重疊就推開；高速奔馳時前方的士兵會往側邊閃避
	if has_player and (siege == null or absf(pl_pos.y - p.y) < 1.5):
		var rx := p.x - pl_pos.x
		var rz := p.z - pl_pos.z
		var rd2 := rx * rx + rz * rz
		var min_d := pl_radius + my_r
		# 長槍截停玩家的馬（和電腦騎兵同一套規則）：玩家騎馬衝進這個人的槍尖 → 刺中玩家、馬被截停（GDScript 段末處理）。一輪最多一次
		var stabbed_pl := false
		if deferred and siege == null and pl_mounted and pl_speed > trample_speed and team[i] != pl_team and not _pl_set_done \
				and _l_set[lo[i]] > 0.0 and atk_anim[i] <= 0.0 and set_ready[i] <= battle_time:
			var sd2 := sqrt(rd2)
			if sd2 > 0.001 and sd2 <= _l_set_reach[lo[i]] + pl_radius:
				var ux := rx / sd2
				var uz := rz / sd2
				if ux * pl_fwd.x + uz * pl_fwd.z > SET_APPROACH_COS and -(facing[i].x * ux + facing[i].z * uz) > GUARD_COS:
					var pl_set := (_l_set_base[lo[i]] + pl_speed * SET_SPEAR_PER_SPEED) * _l_set[lo[i]]
					var gs := guard[i]
					if gs.y == Guard.WALL and -(gs.x * pl_fwd.x + gs.z * pl_fwd.z) > GUARD_COS:
						pl_set *= 1.0 + SET_SPEAR_WALL * _wall_str(i)
					_mv_events.append_array([3.0, i, pl_set, 0.0, 0.0, pl_speed, -1, pl_mom, pl_speed])
					_pl_set_done = true
					stabbed_pl = true
		if rd2 < min_d * min_d and rd2 > 0.000001:
			var rd := sqrt(rd2)
			push.x += rx / rd * (min_d - rd) * 3.0
			push.z += rz / rd * (min_d - rd) * 3.0
			# 衝撞：高速騎馬正面撞上敵兵 → 傷害＋往前擊飛（速度越快越痛、飛越遠）
			var ahead_d := rx * pl_fwd.x + rz * pl_fwd.z
			if pl_mounted and pl_speed > trample_speed and team[i] != pl_team \
					and trample_cd[i] <= 0.0 and ahead_d > -0.3 and not stabbed_pl:
				trample_cd[i] = trample_cooldown
				# 被馬撞的人主要往兩側飛（以前多半往前飛，飛到馬頭前方反而砍不到）
				var lat_d := rx * -pl_fwd.z + rz * pl_fwd.x
				var side_dir := Vector3(-pl_fwd.z, 0, pl_fwd.x) * (1.0 if lat_d >= 0.0 else -1.0)
				var knock := (pl_fwd * 0.3 + side_dir).normalized() * (0.6 + pl_speed * 0.1)
				var t_dmg := (6.0 + pl_speed * 1.2) * mom_dmg_mult(pl_mom)
				var gi := guard[i]
				var pl_braced := false
				if gi.y > 0.0 and atk_anim[i] <= 0.0 and _l_g_charge[lo[i]] < 1.0 and Vector3(gi.x, 0, gi.z).dot(-pl_fwd) > GUARD_COS:
					# 舉盾擋住玩家的馬：傷害、擊退都減輕
					var gm: float = _l_g_charge[lo[i]] * (_wall_mult(SW_CHARGE, _wall_str(i)) if gi.y == Guard.WALL else 1.0)
					t_dmg *= gm
					knock *= gm
					pl_braced = true
				# 緊密／鬆散：玩家騎馬撞進去也一樣（玩家的馬不會因撞人減速，所以只乘傷害、擊退）
				var pdm: PackedFloat64Array = BattleFormation.density_mults(_dense(i))
				t_dmg *= pdm[0]
				knock *= pdm[1]
				if deferred:
					vel[i] = vel[i] + Vector3(knock.x, 0, knock.z) * 8.0
					_mv_events.append_array([1.0, i, t_dmg, knock.x, knock.z, pl_speed, -1, pl_mom, pl_speed])
					v = vel[i]
				else:
					var killed := apply_damage(i, t_dmg, knock, Src.PLAYER)
					v = vel[i]
					if _deferring:
						_ev(8, pl_speed, 1.0 if killed else 0.0, p + Vector3(0, 1.0, 0))
					else:
						player.credit(t_dmg, killed, "")
						trampled.emit(p + Vector3(0, 1.0, 0), pl_speed, killed)
		# 只有友軍會讓路；敵軍不閃避（否則衝鋒永遠撞不到人）
		if team[i] == pl_team and pl_speed > 3.0 and rd2 < 25.0:
			var ahead := rx * pl_fwd.x + rz * pl_fwd.z
			var lateral := rx * -pl_fwd.z + rz * pl_fwd.x
			if ahead > 0.0 and ahead < 5.0 and absf(lateral) < 1.6:
				var side := 1.0 if lateral >= 0.0 else -1.0
				desired += Vector3(-pl_fwd.z, 0, pl_fwd.x) * side * 3.5

	# 地形：上坡變慢、下坡稍快，涉水與積雪減速
	var turn_w := 0.0
	var dl := Vector2(desired.x, desired.z).length()
	if dl > 0.1 and lvl[i] == 0 and not (siege != null and siege.in_moat(p)):
		desired *= terrain.move_factor(p.x, p.z, desired.x / dl, desired.z / dl, ut == UnitType.CAVALRY and siege == null)
	if ut == UnitType.CAVALRY:
		# 馬不能橫著走：身體朝向以有限速度轉向目標方向，速度只沿身體朝向
		var want := face
		var dlen := Vector2(desired.x, desired.z).length()
		if dlen > 0.1:
			want = desired / dlen
			if crowd_on and siege == null and cav_speed < CAV_CHARGE_SPEED:
				want += Vector3(fpx * CAV_PUSH_TURN, 0.0, fpz * CAV_PUSH_TURN)      # 被友軍擠：轉向空的那邊走開
		var cur := atan2(facing[i].x, facing[i].z)
		var diff := wrapf(atan2(want.x, want.z) - cur, -PI, PI)
		var tr := lerpf(CAV_TURN_SLOW, CAV_TURN_FAST, clampf(Vector2(v.x, v.z).length() / run, 0.0, 1.0))
		var turn_d := clampf(diff, -tr * delta, tr * delta)
		cur += turn_d
		turn_w = absf(turn_d) / maxf(delta, 0.0001)
		face = Vector3(sin(cur), 0.0, cos(cur))
		if crowd_on and siege == null:
			var tc := cos(turn_d)
			var ts := sin(turn_d)
			v = Vector3(v.x * tc + v.z * ts, v.y, v.z * tc - v.x * ts)      # 速度跟著馬頭轉
		if dlen > 0.1:
			# 急轉彎時減速（轉彎半徑），不會原地甩頭
			desired = face * dlen * clampf(cos(diff), 0.25, 1.0)
		push *= CAV_PUSH_SCALE
		if crowd_on and siege == null:
			var pf := push.x * face.x + push.z * face.z
			push = Vector3(face.x * pf + (push.x - face.x * pf) * CAV_SIDE_PUSH, 0.0, face.z * pf + (push.z - face.z * pf) * CAV_SIDE_PUSH)
		push += ob_push
	elif ddl > 0.1:
		desired *= 1.0 - block * 0.75
		# 步兵／弓兵的朝向也限制轉速，人群裡不會每幀換方向圖
		var cur_a := atan2(facing[i].x, facing[i].z)
		var dif_a := wrapf(atan2(face.x, face.z) - cur_a, -PI, PI)
		cur_a += clampf(dif_a, -9.0 * delta, 9.0 * delta)
		face = Vector3(sin(cur_a), 0.0, cos(cur_a))
	else:
		var cur_b := atan2(facing[i].x, facing[i].z)
		var dif_b := wrapf(atan2(face.x, face.z) - cur_b, -PI, PI)
		cur_b += clampf(dif_b, -9.0 * delta, 9.0 * delta)
		face = Vector3(sin(cur_b), 0.0, cos(cur_b))
	if ut != UnitType.CAVALRY:
		push += ob_push
	v = v.lerp(desired, minf(1.0, 8.0 * delta))
	if tree_n != Vector3.ZERO:
		# 實心樹：撞上去的那部分速度沒了（正面撞樹幾乎停下，擦過去只掉一點）；騎兵掉多少速度就掉多少比例的動能
		var vin := v.x * tree_n.x + v.z * tree_n.z
		if vin < 0.0:
			var sp0 := Vector2(v.x, v.z).length()
			v -= tree_n * vin
			if use_mom and sp0 > 0.001:
				mom *= Vector2(v.x, v.z).length() / sp0
	if use_mom:
		var hs := Vector2(v.x, v.z).length()
		var g := 0.0
		if hs > 0.1:
			g = (terrain.get_height(p.x + v.x / hs * 1.5, p.z + v.z / hs * 1.5) - terrain.get_height(p.x, p.z)) / 1.5
		mom = mom_step(mom, hs, g, turn_w, delta)
	if siege == null:
		cmom[i] = mom
	# 推擠速度平滑＋上限：重疊時逐漸分開，不會一步彈開、下一步又擠回來
	var pv := push * 4.0
	var pl := pv.length()
	if pl > 4.0:
		pv *= 4.0 / pl
	var ps := push_s[i].lerp(pv, minf(1.0, 14.0 * delta))
	if crowd_on and siege == null and ut == UnitType.CAVALRY and tree_n == Vector3.ZERO:
		# 側推不超過前後走動速度的一定比例，馬不會橫著滑
		var pf := ps.x * face.x + ps.z * face.z
		var lx := ps.x - face.x * pf
		var lz := ps.z - face.z * pf
		var ll := sqrt(lx * lx + lz * lz)
		var lm := absf(pf + v.x * face.x + v.z * face.z) * CAV_SIDE_MAX
		if ll > lm:
			ps = Vector3(face.x * pf + lx * lm / ll, 0.0, face.z * pf + lz * lm / ll)
	push_s[i] = ps
	if siege != null and lvl[i] == 2:
		# 雲梯上：只能沿梯子上下，速度有上限
		v.z = 0.0
		var cs := SiegeMap.BELFRY_CLIMB if siege.belfry[siege.nearest_ladder(p.z)] else SiegeMap.LADDER_SPEED
		v.x = clampf(v.x, -cs, cs)
		ps = Vector3(clampf(ps.x, -1.5, 1.5), 0, 0)
	p.x += (v.x + ps.x) * delta
	p.z += (v.z + ps.z) * delta
	if siege != null:
		if lvl[i] == 0 and climb > 0 and _ladder_foot_busy(p.z):
			climb = 0              # 梯腳有人正在爬：排隊等
		elif lvl[i] == 2:
			p.x = minf(p.x, _ladder_ahead_limit(i))
		p = siege.resolve(lvl[i], pos[i], p, my_r, climb)
		if lvl[i] == 2 and siege.last_level == 1 and not siege.belfry[siege.nearest_ladder(p.z)] and _ladder_top_blocked(i, p):
			# 梯頂有敵人擋著：上不去，只能在梯頂跟他打
			p = pos[i]
			p.x = minf(p.x, siege.lay.walk_x0 - 0.15)
		else:
			lvl[i] = siege.last_level
		p = terrain.clamp_to_map(p, 4.0)
		p.y = _floor_y(lvl[i], p)
	else:
		p = terrain.clamp_to_map(p, 4.0)
		p.y = terrain.get_height(p.x, p.z)
	pos[i] = p
	vel[i] = v
	facing[i] = face
	if atk_anim[i] > 0.0:
		state[i] = State.ENGAGE
	elif v.length_squared() > (0.09 if state[i] == State.MOVE else 0.36):
		state[i] = State.MOVE
	else:
		state[i] = State.IDLE


## 出手後目標可以退開多遠還算打中（C++ 的 resolve_strike 同一個數字；玩家的揮砍也用這個，PlayerController._sweep）
const STRIKE_SLACK := 0.4


## 士兵出手結算（命中幀）：目標是玩家 → 只打玩家；否則在武器距離內、正前方揮砍角度內找敵人，
## 由近到遠最多 max_targets 人（主要目標優先）。每個目標各自擲命中率，正面有盾的有機率擋下。
## 這等於在命中那一刻對整段揮砍弧做一次扇形檢查，不會因為士兵移動快而漏判。
func _resolve_strike(i: int, p: Vector3, face: Vector3, tg: int) -> void:
	_hit_from = i
	if GameConfig.death_stats and not _ds_first_strike.has(i):
		_ds_first_strike[i] = battle_time
	var l := lo[i]
	var fx_point := p + face * 0.6 + Vector3(0, 1.2, 0)
	var acc := _l_acc[l]
	if tg == TARGET_PLAYER:
		var tp := _target_pos(tg)
		var reach_p := _l_reach[l] + STRIKE_SLACK + (0.9 if player.mounted else 0.0)
		if Vector2(tp.x - p.x, tp.z - p.z).length() <= reach_p and rng.randf() < acc and (siege == null or (absf(tp.y - p.y) < 1.8 and not siege.strike_blocked(p, tp))):
			var pd := rng.randf_range(_l_dmg_min[l], _l_dmg_max[l])
			if _tslot(i) >= 0:
				pd *= _tr_dmg[_tslot(i)]       # 主將近戰技能（C++ 同）
			if siege != null and lvl[i] == 2 and not siege.belfry[siege.nearest_ladder(p.z)]:
				pd *= LADDER_DEAL_MULT
			if _l_crit[l] > 0.0 and rng.randf() < _l_crit[l]:
				pd *= CRIT_MULT_LORD           # 玩家目前沒有盔甲；之後有盔甲時這裡也要略過盔甲（C++ 同）
				n_crits[team[i]] += 1
			_hurt_player(3, pd, p, l)
			_fx_struck(fx_point, true)
		else:
			_fx_struck(fx_point, false)
		return
	var reach2 := _l_reach[l] + STRIKE_SLACK
	var cos_half := _l_cos_half[l]
	var my_team := team[i]
	var cand: Array[Vector2] = []
	var rc := int(ceil(reach2 / cell_size))
	var cx := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var cz := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	for gz in range(maxi(cz - rc, 0), mini(cz + rc + 1, _grid_w)):
		for gx in range(maxi(cx - rc, 0), mini(cx + rc + 1, _grid_w)):
			var j := _cell_head[gz * _grid_w + gx]
			while j != -1:
				if team[j] != my_team and state[j] != State.DEAD and (siege == null or absf(pos[j].y - p.y) < (STALL_LADDER_DY if siege_stall and lvl[i] == 2 and lvl[j] == 2 else 1.8)):
					var dx := pos[j].x - p.x
					var dz := pos[j].z - p.z
					var d := sqrt(dx * dx + dz * dz)
					if d <= reach2 and (j == tg or d < 0.3 or (dx * face.x + dz * face.z) / d >= cos_half) \
							and not (siege != null and (lvl[i] == 2 or lvl[j] == 2) and siege.strike_blocked(p, pos[j])):
						# 主要目標排最前面
						cand.append(Vector2(-1.0 if j == tg else d, j))
				j = _cell_next[j]
	if cand.is_empty():
		_fx_struck(fx_point, false)
		return
	cand.sort()
	var landed := false
	var n := mini(cand.size(), _l_max_t[l])
	for k in n:
		var j := int(cand[k].y)
		if rng.randf() >= acc:
			continue
		var to := pos[j] - p
		to.y = 0.0
		var d := to.length()
		var dir := to / d if d > 0.001 else face
		var gj := guard[j]
		var blocked := false
		if gj.y > 0.0 and atk_anim[j] <= 0.0 and stun[j] <= 0.0 and _l_g_block[lo[j]] > 0.0 and shield_hp[j] != 0.0 and Vector3(gj.x, 0, gj.z).dot(-dir) > GUARD_COS:
			# 舉盾中、攻擊從舉盾方向來：擋下機率較高（盾牆再加一點）
			blocked = rng.randf() < _l_g_block[lo[j]] + (SW_BLOCK_ADD * _wall_str(j) if gj.y == Guard.WALL else 0.0)
		elif _l_block[lo[j]] > 0.0 and stun[j] <= 0.0 and shield_hp[j] != 0.0 and facing[j].dot(-dir) > 0.3 and rng.randf() < _l_block[lo[j]]:
			blocked = true             # 正面被盾擋下
		if blocked and shield_hp[j] < 0.0:
			continue                   # 盾不算耐久（攻城戰、--no-shield-hp）：照舊擋下就沒事
		var dmg := rng.randf_range(_l_dmg_min[l], _l_dmg_max[l])
		if _tslot(i) >= 0:
			dmg *= _tr_dmg[_tslot(i)]          # 主將近戰技能（C++ 同）
		if d < _l_min_d[l]:
			dmg *= _l_close[l]
		var charging := false
		if utype[j] == UnitType.CAVALRY:
			dmg *= _l_vs_cav[l]
			# 陌刀：砍中正朝自己衝鋒的騎兵（馬速超過衝撞門檻、馬頭對著出手的人）→ 額外傷害、衝鋒被砍斷（C++ 同一套）
			charging = siege == null and _l_vs_charge[l] != 1.0 and _cav_charging_at(j, p)
			if charging:
				dmg *= _l_vs_charge[l]
		if siege != null and lvl[i] == 2 and not siege.belfry[siege.nearest_ladder(p.z)]:
			dmg *= LADDER_DEAL_MULT
		if blocked:
			# 盾完全擋下這一擊，只扣盾的耐久；剛好打破時持盾者另外受破盾傷害（C++ 同一套）
			n_shield_blocks[team[j]] += 1
			if _shield_hit(j, dmg, _l_shield_dmg[l], _l_break_dmg[l], _l_break_react[l], dir, Src.MELEE):
				dbg_melee_kills[my_team] += 1
			landed = true
			continue
		var pr := _l_mpierce[l]
		if utype[j] == UnitType.CAVALRY:
			pr = maxf(pr, _l_cav_pierce[l])
		var pm := _armor_pierce_mult(pr, j) if pr > 0.0 else 1.0
		if _l_crit[l] > 0.0 and rng.randf() < _l_crit[l]:
			pm = _crit_mult(j)         # 穿隙爆擊：不算盔甲與破甲（C++ 同一套）
			n_crits[my_team] += 1
		dmg *= pm
		var killed := apply_damage(j, dmg, dir * 0.15 * _l_knock[l], Src.MELEE, -1.0, pm)
		if killed:
			dbg_melee_kills[my_team] += 1
		if _is_tracked(i):
			_track_ev(i, j, dmg, killed, 0)
		if charging:
			n_charge_cuts[my_team] += 1
			if killed:
				n_charge_cut_kills[my_team] += 1
			elif utype[j] == UnitType.CAVALRY:
				vel[j] = vel[j] * _l_charge_stop[l]
		landed = true
	_fx_struck(fx_point, landed)


## 騎兵 j 是不是正朝 p 衝鋒：馬速超過衝撞門檻 CAV_CHARGE_SPEED，而且馬頭對著 p（左右約 60° 內）。
## 追著跑走的騎兵砍、從側面掠過的都不算（陌刀的 vs_charge、charge_stop 只對這種有效；C++ 同一套）
func _cav_charging_at(j: int, p: Vector3) -> bool:
	var v := vel[j]
	var sp := sqrt(v.x * v.x + v.z * v.z)
	if sp <= CAV_CHARGE_SPEED:
		return false
	var dx := p.x - pos[j].x
	var dz := p.z - pos[j].z
	var d := sqrt(dx * dx + dz * dz)
	return d > 0.001 and (v.x * dx + v.z * dz) > CHARGE_FACING_COS * sp * d


## 近戰破甲：盔甲減傷只剩 (1 − pierce)。apply_damage 會再乘盔甲倍率 a，所以先乘 (1 − (1 − a)(1 − pierce)) / a（跟投射物的穿甲同一條算式）
## 穿隙爆擊的倍率：先除掉盔甲（apply_damage 會再乘回來），所以實際傷害 = 基礎傷害 × 爆擊倍率
func _crit_mult(hit: int) -> float:
	return (CRIT_MULT_LORD if _tslot(hit) >= 0 else CRIT_MULT) / maxf(float(_l_armor[lo[hit]]), 0.01)


func _armor_pierce_mult(pierce: float, hit: int) -> float:
	var a := float(_l_armor[lo[hit]])
	if pierce <= 0.0 or a >= 1.0 or a <= 0.0:
		return 1.0
	return (1.0 - (1.0 - a) * (1.0 - pierce)) / a


# ---------------------------------------------------------------------------
# 箭矢：拋物線飛行，預判目標移動；只在接近地面高度時才做命中檢查
# ---------------------------------------------------------------------------
## 攻城、已衝鋒的弓兵：連續 3 支箭都插在城牆或塔樓上，代表隔著建築射不到，改成走近（必要時走導航點）
## 以前最後剩幾個弓兵隔著塔樓對射，一直射不中，拖到時間結束
func _arc_walled(i: int) -> bool:
	if siege == null:
		return arc_blocked[i] == 255          # 據點裡中間隔著房子（TownNav 設定；野戰永遠是 0）
	return arc_blocked[i] >= 3 and squad_order[squad[i]] == Order.CHARGE


## 弓兵被騎兵近身時要退去的位置（最近的己方步兵隊中心）；不用退（不是騎兵、附近沒步兵、已在步兵隊裡、
## 步兵隊在騎兵那一側）回傳 Vector3.INF
func _archer_refuge(i: int, p: Vector3, tg: int) -> Vector3:
	var mounted_threat := (tg >= 0 and utype[tg] == UnitType.CAVALRY) or (tg == TARGET_PLAYER and player.mounted)
	if not mounted_threat:
		return Vector3.INF
	var tp := _target_pos(tg)
	var from_threat := Vector2(p.x - tp.x, p.z - tp.z).normalized()
	var best := Vector3.INF
	var best_d := ARCHER_REFUGE_RANGE
	for s in squad_count:
		if squad_team[s] != team[i] or squad_alive[s] == 0:
			continue
		if squad_type[s] != UnitType.INFANTRY and squad_type[s] != UnitType.SWORDSMAN:
			continue
		var c := squad_center[s]
		var to := Vector2(c.x - p.x, c.z - p.z)
		var dc := to.length()
		if dc < squad_spread[s] * 0.6 + 2.0:
			return Vector3.INF          # 已經在步兵隊裡：站定近射
		if dc < best_d and to.dot(from_threat) > -0.3 * dc:
			best_d = dc
			best = c
	return best


## 騎射手放箭：射程內挑「盾沒對著自己」的敵人射（舉盾方向或正面盾擋得到的人，距離平方 × HA_SHIELDED_PEN），
## 沒有更好的就射原本的目標 tg（移動、拉開距離照舊看 tg）。只挑士兵，玩家照舊（C++ ha_shoot 同一套）
func _ha_shoot(i: int, p: Vector3, tg: int, d: float) -> void:
	var rmax := _l_range[lo[i]]
	var best := tg
	var best_d := d * d * (_ha_pref(tg, p) if tg >= 0 else 1.0)
	var my_team := team[i]
	for s in squad_count:
		if squad_team[s] == my_team or squad_alive[s] <= 0:
			continue
		var lb := maxf(Vector2(squad_center[s].x - p.x, squad_center[s].z - p.z).length() - squad_spread[s], 0.0)
		if lb > rmax or lb * lb * HA_WOUNDED_MIN >= best_d:
			continue
		var j := _sq_head[s]
		while j != -1:
			if state[j] != State.DEAD:
				var dj := p.distance_squared_to(pos[j])
				if dj <= rmax * rmax and dj * HA_WOUNDED_MIN < best_d:
					dj *= _ha_pref(j, p)
					if dj < best_d:
						best_d = dj
						best = j
			j = _sq_next[j]
	if best != tg:
		_fire_arrow(i, p, best, sqrt(p.distance_squared_to(pos[best])))
	else:
		_fire_arrow(i, p, tg, d)


## 挑放箭目標的距離平方倍率：盾對著自己 × HA_SHIELDED_PEN；受傷的優先（集中射同一個人）：血量比例，最低 HA_WOUNDED_MIN
func _ha_pref(j: int, from: Vector3) -> float:
	var m := clampf(hp[j] / HA_FULL_HP, HA_WOUNDED_MIN, 1.0)
	if _ha_covered(j, from):
		m *= HA_SHIELDED_PEN
	return m


## 從 from 射過去，j 的盾擋不擋得到（舉盾方向、正面盾；跟 _step_arrow 的判定同一套，不擲骰）
func _ha_covered(j: int, from: Vector3) -> bool:
	if shield_hp[j] == 0.0:
		return false
	var dir := Vector3(from.x - pos[j].x, 0.0, from.z - pos[j].z)
	if dir.length_squared() < 0.0001:
		return false
	dir = dir.normalized()
	var gh := guard[j]
	if gh.y > 0.0 and _l_g_arrow[lo[j]] < 1.0 and Vector3(gh.x, 0, gh.z).dot(dir) > GUARD_COS:
		return true
	return _l_arrow[lo[j]] < 1.0 and facing[j].dot(dir) > 0.3


## 騎射手繞圈的方向（face 是朝目標的方向，d 是距離，rng_m 是射程）：槽位編號單數逆時針、雙數順時針，
## 太遠往內偏、太近往外偏；靠近地圖邊緣時往邊外的那個方向就反過來繞（C++ ha_orbit_dir 同一套）
func _ha_orbit_dir(i: int, p: Vector3, face: Vector3, d: float, rng_m: float) -> Vector3:
	var sgn := 1.0 if (slot[i] & 1) == 0 else -1.0
	var tan := Vector3(-face.z * sgn, 0.0, face.x * sgn)
	var lim := terrain.half_extent() - HA_EDGE
	if (absf(p.x) > lim and tan.x * p.x > 0.0) or (absf(p.z) > lim and tan.z * p.z > 0.0):
		tan = -tan
	var pull := clampf((d - rng_m * HA_ORBIT_DIST) / HA_ORBIT_PULL, -HA_ORBIT_TURN, HA_ORBIT_TURN)
	var v := tan + face * pull
	v.y = 0.0
	return v.normalized()


## 騎射手拉開距離的方向：背對敵人（face 是朝敵人的方向）；靠近地圖邊緣時不往邊外跑（C++ ha_flee_dir 同一套）
func _ha_flee_dir(p: Vector3, face: Vector3) -> Vector3:
	# 斜著跑開、偏向地圖中間那一側（繞圈騎射，不會一直往後退到地圖邊被逼死）
	var a1 := (-face).rotated(Vector3.UP, HA_FLEE_ANGLE)
	var a2 := (-face).rotated(Vector3.UP, -HA_FLEE_ANGLE)
	var away := a1 if (a1.x * p.x + a1.z * p.z) <= (a2.x * p.x + a2.z * p.z) else a2
	var lim := terrain.half_extent() - HA_EDGE
	if absf(p.x) > lim and away.x * p.x > 0.0:
		away.x = 0.0
	if absf(p.z) > lim and away.z * p.z > 0.0:
		away.z = 0.0
	if away.x * away.x + away.z * away.z < 0.04:
		# 被逼到角落：沿著邊往地圖中間那一側跑
		away = Vector3(-face.z, 0.0, face.x)
		if away.x * p.x + away.z * p.z > 0.0:
			away = -away
	away.y = 0.0
	return away.normalized()


func _fire_arrow(i: int, p: Vector3, tg: int, d: float, close := false) -> void:
	var start := p + Vector3(0, HA_SHOT_H if utype[i] == UnitType.CAVALRY else 1.5, 0)
	var tp := _target_pos(tg)
	if siege != null and lvl[i] == 1 and siege.in_tower_top(p) and tp.y < p.y:
		# 塔頂往下射（2026-12-16）：箭從塔樓朝目標那一面的外側出發（城外 → 塔樓外側面，城門口 → 靠城門那一面）
		if tp.x < siege.lay.bastion_x.x:
			start.x = siege.lay.bastion_x.x - 0.2
		elif absf(tp.z - siege.lay.gate_z) < siege.lay.bastion_z.x:
			start.z = siege.lay.gate_z + signf(p.z - siege.lay.gate_z) * (siege.lay.bastion_z.x - 0.2)
	elif siege != null and lvl[i] == 1 and p.x < siege.lay.wall_x1 and tp.x < siege.lay.wall_x0:
		# 牆頂弓兵探出城垛往下射：箭從女兒牆外側出發，射得到牆腳
		start.x = siege.lay.wall_x0 - 0.2
	var tvel := vel[tg] if tg >= 0 else player.move_velocity()
	var flight := clampf(d / ARROW_SPEED, 0.45, 2.0)
	var aim_h := 1.0
	if tg == TARGET_PLAYER and player.mounted:
		aim_h = 1.8
	var l := lo[i]
	var spread := d * _l_spread[l] + (CLOSE_SHOT_SPREAD if close else 0.0)
	if _l_move_spread[l] > 0.0:
		# 騎射：邊跑邊射越快越散（目前速度 ÷ 騎兵基本跑速），騎射技能減少（2026-12-23）
		spread *= 1.0 + _l_move_spread[l] * clampf(Vector2(vel[i].x, vel[i].z).length() / CharacterStats.HA_MOVE_REF, 0.0, 1.0)
	var aim := tp + tvel * flight + Vector3(rng.randfn(0.0, spread), aim_h, rng.randfn(0.0, spread))
	var v0 := (aim - start) / flight + Vector3(0, 0.5 * ARROW_GRAVITY * flight, 0)
	var k := _arrow_next
	_arrow_next = (k + 1) % MAX_ARROWS
	arrow_pos[k] = start
	arrow_vel[k] = v0
	arrow_team[k] = team[i]
	arrow_src[k] = i
	arrow_state[k] = 1
	arrow_life[k] = 4.0
	arrow_mult[k] = (1.0 + clampf((p.y - tp.y) * HIGH_GROUND_DMG_PER_M, -0.15, 0.35)) * _l_pdmg[l]
	if close:
		arrow_mult[k] *= CLOSE_SHOT_DMG
	arrow_dmg[k] = 0.0
	dbg_fired[team[i]] += 1
	if GameConfig.death_stats:
		_ds_last_shot[i] = battle_time
		_ds_proj_add(k, 0, 0, 0.0, true, d)
	# 有彈藥數的（箭、弩矢、投矛）：射了幾支記在 engage_t（遠程兵不用那個欄位）；丟完 → 段末換成拿副武器的步兵配置（C++ 同一套）
	if _l_ammo[l] > 0 and utype[i] == UnitType.CAVALRY and (_l_tags[l] & Tag.THROW) != 0:
		engage_t[i] += CAV_THROW_UNIT          # 騎兵的投擲斧
	elif _l_ammo[l] > 0:
		engage_t[i] += 1.0
		if engage_t[i] >= float(_l_ammo[l]) and _l_spent[l] >= 0:
			_ev(12, i, 0.0, p)
	if _deferring:
		_ev(1, float(tg), flight, start)      # 目標與飛行時間：段末給 _on_arrow_incoming（看到箭飛來先舉盾）
	else:
		arrow_fired.emit(start)


## 玩家射箭：初速由拉弓程度決定，傷害固定；命中時呼叫 player.on_arrow_hit
func fire_player_arrow(start: Vector3, v0: Vector3, dmg: float, shooter_team: int, crit := 0.0) -> void:
	var k := _arrow_next
	_arrow_next = (k + 1) % MAX_ARROWS
	arrow_pos[k] = start
	arrow_vel[k] = v0
	arrow_team[k] = shooter_team
	arrow_src[k] = -1
	arrow_state[k] = 1
	arrow_life[k] = 5.0
	arrow_mult[k] = CRIT_MULT if crit > 0.0 and _player_rng.randf() < crit else 1.0     # 玩家的箭：大於 1 = 這支是爆擊
	arrow_dmg[k] = dmg
	arrow_fired.emit(start)


func _update_arrows(delta: float) -> void:
	var g := Vector3(0, -ARROW_GRAVITY, 0)
	var pl_ok := player != null and not player.dead
	var pl_center := player.body_center() if pl_ok else Vector3.ZERO
	var pl_r := (1.2 if player.mounted else 0.7) if pl_ok else 0.0
	arrows_in_flight = 0
	for k in MAX_ARROWS:
		var st := arrow_state[k]
		if st == 0:
			continue
		if st == 2:
			arrow_life[k] -= delta
			if arrow_life[k] <= 0.0:
				arrow_state[k] = 0
			continue
		arrows_in_flight += 1
		# 玩家的箭很快（最高 60 m/s），一步會飛將近 1 公尺，切成小步檢查才不會穿過人
		var steps := 1 if arrow_dmg[k] <= 0.0 else clampi(int(ceil(arrow_vel[k].length() * delta / 0.35)), 1, 6)
		for sub in steps:
			if arrow_state[k] != 1:
				break
			_step_arrow(k, delta / steps, g, pl_ok, pl_center, pl_r)


func _step_arrow(k: int, delta: float, g: Vector3, pl_ok: bool, pl_center: Vector3, pl_r: float) -> void:
	var v := arrow_vel[k] + g * delta
	var p0 := arrow_pos[k]
	var p := p0 + v * delta
	arrow_vel[k] = v
	arrow_pos[k] = p
	arrow_life[k] -= delta
	var ground := terrain.get_height(p.x, p.z)
	if p.y <= ground + 0.05 or arrow_life[k] <= 0.0:
		arrow_state[k] = 2
		arrow_life[k] = ARROW_STUCK_TIME
		arrow_pos[k] = Vector3(p.x, ground + 0.2, p.z)
		_fx_arrow_hit(arrow_pos[k], false)
		return
	if siege != null and siege.blocks_arrow(p, v.x):
		# 插在城牆、女兒牆或城門上
		dbg_wall_block[arrow_team[k]] += 1
		var src := arrow_src[k]
		if src >= 0 and src < count and (p.x > siege.lay.walk_x0 or p.y - siege.base_y < siege.lay.wall_h):
			arc_blocked[src] = mini(arc_blocked[src] + 1, 255)   # 女兒牆擋掉的不算（那是對牆頂的正常壓制）
		arrow_state[k] = 2
		arrow_life[k] = ARROW_STUCK_TIME
		_fx_arrow_hit(p, false)
		return
	if siege != null and siege.belfry_blocks(p):
		dbg_wall_block[arrow_team[k]] += 1
		arrow_state[k] = 2
		arrow_life[k] = ARROW_STUCK_TIME
		_fx_arrow_hit(p, false)
		return
	if siege != null and siege.ram_roof_blocks(p0, p):
		# 插在攻城槌頂棚或車身上（2026-12-22）
		dbg_wall_block[arrow_team[k]] += 1
		if GameConfig.death_stats:
			ds_ram[0] += 1
		arrow_state[k] = 2
		arrow_life[k] = ARROW_STUCK_TIME
		_fx_arrow_hit(p, false)
		return
	if p.y - ground > (3.0 if siege == null else siege.lay.wall_h + 3.0):
		return
	var tm := arrow_team[k]
	var hit := -1
	var cx := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var cz := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	for gz in range(maxi(cz - 1, 0), mini(cz + 2, _grid_w)):
		if hit != -1:
			break
		for gx in range(maxi(cx - 1, 0), mini(cx + 2, _grid_w)):
			var j := _cell_head[gz * _grid_w + gx]
			while j != -1:
				if team[j] != tm and state[j] != State.DEAD:
					var dx := p.x - pos[j].x
					var dz := p.z - pos[j].z
					var r := rad[j] + 0.15
					if dx * dx + dz * dz < r * r and p.y >= pos[j].y and p.y <= pos[j].y + U_HEIGHT[utype[j]]:
						hit = j
						break
				j = _cell_next[j]
			if hit != -1:
				break
	if hit != -1:
		_hit_from = arrow_src[k] if arrow_dmg[k] <= 0.0 else -1
		var ds_h0 := hp[hit]
		var flat := Vector3(v.x, 0, v.z).normalized()
		# 盾擋箭（士兵和玩家射的箭同一套）：攻城牆頭掩護、舉盾方向射來的箭大多擋掉、正面中箭盾擋掉一部分
		var cover := 1.0
		if siege != null and lvl[hit] == 1 and pos[hit].x < siege.lay.wall_x1:
			cover = SIEGE_WALL_ARROW_MULT
		var gh := guard[hit]
		var sm := 1.0           # 盾的箭傷倍率（1 = 沒擋到）
		if gh.y > 0.0 and atk_anim[hit] <= 0.0 and _l_g_arrow[lo[hit]] < 1.0 and shield_hp[hit] != 0.0 and Vector3(gh.x, 0, gh.z).dot(-flat) > GUARD_COS:
			sm = _l_g_arrow[lo[hit]] * (_wall_mult(SW_ARROW, _wall_str(hit)) if gh.y == Guard.WALL else 1.0)
		elif _l_arrow[lo[hit]] < 1.0 and shield_hp[hit] != 0.0 and facing[hit].dot(-flat) > 0.3:
			sm = _l_arrow[lo[hit]]
		# 盾不算耐久：照舊直接乘箭傷倍率。算耐久：擋下機率 = 1 − 倍率（平均傷害相同），擋下的箭只扣盾的耐久（C++ 同一套）
		var shield_block := false
		if shield_hp[hit] < 0.0:
			cover *= sm
		elif sm < 1.0:
			shield_block = rng.randf() >= sm
		if shield_block:
			n_shield_blocks[team[hit]] += 1
			var bd := arrow_dmg[k] if arrow_dmg[k] > 0.0 else rng.randf_range(ARROW_DAMAGE_MIN, ARROW_DAMAGE_MAX) * arrow_mult[k]
			_shield_hit(hit, bd * cover, _proj_shield(k), 0.0, BreakReact.NONE, flat, Src.PLAYER if arrow_dmg[k] > 0.0 else Src.ARROW)
			if arrow_dmg[k] <= 0.0:
				dbg_arrow_hits[tm] += 1
				if arrow_src[k] >= 0 and arrow_src[k] < count:
					arc_blocked[arrow_src[k]] = 0
				if siege == null:
					_ev(9, hit, 0.0, flat)
		elif arrow_dmg[k] > 0.0:
			var pdmg := arrow_dmg[k] * cover
			var ppm := 1.0
			if arrow_mult[k] > 1.0:
				ppm = _crit_mult(hit)            # 玩家的箭射出時就擲好爆擊（arrow_mult 記著）
				pdmg *= ppm
				n_crits[tm] += 1
			var killed := apply_damage(hit, pdmg, flat * 0.35, Src.PLAYER, -1.0, ppm)
			if ppm != 1.0:
				pdmg *= _l_armor[lo[hit]]        # 回報給玩家的是爆擊的實際傷害（基礎傷害 × 倍率），不是除過盔甲的中間值
			if player:
				if _deferring:
					_ev(5, pdmg, (1.0 if killed else 0.0) + (2.0 if ppm != 1.0 else 0.0), p)
				else:
					player.on_arrow_hit(p, pdmg, killed, ppm != 1.0)
		else:
			dbg_arrow_hits[tm] += 1
			if arrow_src[k] >= 0 and arrow_src[k] < count:
				arc_blocked[arrow_src[k]] = 0
			var apm := _pierce_mult(k, hit)
			var pc := _proj_crit(k)
			if pc > 0.0 and rng.randf() < pc:
				apm = _crit_mult(hit)            # 穿隙爆擊（C++ 同一套、同樣的擲骰順序）
				n_crits[tm] += 1
			var adm := rng.randf_range(ARROW_DAMAGE_MIN, ARROW_DAMAGE_MAX) * arrow_mult[k] * cover * apm
			if _tslot(arrow_src[k]) >= 0:
				adm *= _tr_adm[_tslot(arrow_src[k])]     # 主將弓術（C++ 同）
			var akill := apply_damage(hit, adm, flat * 0.25, Src.ARROW, -1.0, apm)
			if akill:
				dbg_arrow_kills[tm] += 1
			if _is_tracked(arrow_src[k]):
				_track_ev(arrow_src[k], hit, adm, akill, 1)
			if siege == null:
				_ev(9, hit, 0.0, flat)           # 小隊被箭射中 → 段末讓持盾的人舉盾（_flush_events）
		if GameConfig.death_stats and arrow_dmg[k] <= 0.0:
			_ds_proj_add(k, 1, 1 if shield_block else 0, ds_h0 - maxf(hp[hit], 0.0))
			if lvl[hit] == 0 and squad_role[squad[hit]] == Role.RAM and not siege.gate_broken:
				ds_ram[1] += 1
				ds_ram[2] += 1 if shield_block else 0
		arrow_state[k] = 0
		_fx_arrow_hit(p, true)
		return
	if pl_ok and tm != player.team and p.distance_to(pl_center) < pl_r:
		var ad := ARROW_DAMAGE_PLAYER * arrow_mult[k]
		var pc := _proj_crit(k)
		if pc > 0.0 and rng.randf() < pc:
			ad *= CRIT_MULT_LORD
			n_crits[tm] += 1
		_hurt_player(4, ad, p - v.normalized(), -1)
		arrow_state[k] = 0
		_fx_arrow_hit(p, true)


# ---------------------------------------------------------------------------
# 給玩家武器與馬使用的查詢

## 玩家的近戰砍中士兵：跟士兵之間的近戰同一套擋法（舉盾方向擋下機率、盾牆加成、正面盾擋下機率），擋下就沒傷害；
## 沒擋下才扣血（apply_damage 裡再算盔甲）。回傳 -1 被盾擋下、0 命中、1 命中而且死亡。
## 用自己的亂數，不動戰場的 rng（士兵之間的戰鬥結果不受玩家出手影響）。
## stop_slow > 0：玩家的武器能截停騎兵（長槍、大劍）；砍中正在衝鋒的騎兵 → 馬速剩這麼多（跟士兵截停同一個結果）
## sh：玩家這一擊的破盾能力 [破盾係數（已含蓄力加成）, 破盾額外傷害係數, BreakReact]；回傳 -2 = 被盾擋下但把盾打破了
## vs_charge：玩家步行用陌刀砍中「正朝自己衝鋒」的騎兵時傷害倍率（WeaponDefs 的 player_vs_charge；1 = 沒有，跟士兵同一個判定）
func player_strike(j: int, dmg: float, knock: Vector3, from: Vector3, stop_slow := 0.0, sh := [1.0, 0.2, BreakReact.LIGHT], vs_charge := 1.0) -> int:
	if j < 0 or j >= count or state[j] == State.DEAD:
		return 0
	var cav_fast := siege == null and stop_slow > 0.0 and utype[j] == UnitType.CAVALRY and vel[j].length() > CAV_CHARGE_SPEED
	if vs_charge != 1.0 and siege == null and utype[j] == UnitType.CAVALRY and horse_hp[j] > 0.0 and _cav_charging_at(j, from):
		dmg *= vs_charge
		dbg_pl_charge_cuts += 1
	if siege != null and siege.strike_blocked(from, pos[j]):
		return -1                 # 隔著城垛砍到牆上：跟被盾擋下一樣彈開（2026-12-22，跟士兵同一個判定）
	var l0 := int(lo[j])          # 盾被打破時 lo 會換掉，統計記在原本的配置
	var res := _player_strike(j, dmg, knock, from, sh)
	if res >= 0 and cav_fast and state[j] != State.DEAD:
		vel[j] = vel[j] * stop_slow
		dbg_pl_stops += 1
	var c: Array = dbg_player_strikes.get(l0, [0, 0])
	c[0 if res >= 0 else 1] += 1
	dbg_player_strikes[l0] = c
	return res


## 開發統計：玩家砍中每種武器配置的士兵 [命中次數, 被盾擋下次數]（--scenario=strike_test 印出）
var dbg_player_strikes := {}
var dbg_pl_stops := 0       # 玩家步行截停衝鋒騎兵的次數
var dbg_pl_charge_cuts := 0 # 玩家步行用陌刀砍中正朝自己衝鋒的騎兵（傷害加成）的次數


func _player_strike(j: int, dmg: float, knock: Vector3, from: Vector3, sh: Array) -> int:
	var to := pos[j] - from
	to.y = 0.0
	var d := to.length()
	var dir := to / d if d > 0.001 else -facing[j]
	var gj := guard[j]
	var blocked := false
	if gj.y > 0.0 and atk_anim[j] <= 0.0 and stun[j] <= 0.0 and _l_g_block[lo[j]] > 0.0 and shield_hp[j] != 0.0 and Vector3(gj.x, 0, gj.z).dot(-dir) > GUARD_COS:
		blocked = _player_rng.randf() < _l_g_block[lo[j]] + (SW_BLOCK_ADD * _wall_str(j) if gj.y == Guard.WALL else 0.0)
	elif _l_block[lo[j]] > 0.0 and stun[j] <= 0.0 and shield_hp[j] != 0.0 and facing[j].dot(-dir) > 0.3 and _player_rng.randf() < _l_block[lo[j]]:
		blocked = true
	if blocked:
		_fx_struck(pos[j] + Vector3(0, 1.2, 0) - dir * 0.3, false)
		if shield_hp[j] > 0.0:
			n_shield_blocks[team[j]] += 1
			_shield_hit(j, dmg, float(sh[0]), float(sh[1]), int(sh[2]), dir, Src.PLAYER)
			if shield_hp[j] <= 0.0:
				return 1 if state[j] == State.DEAD else -2
		return -1
	# 打到騎馬的士兵：用玩家自己的亂數擲打在馬身上還是騎士身上（不動士兵之間的亂數）
	var hch := 0.0
	if horse_hp[j] > 0.0:
		hch = 1.0 if _player_rng.randf() < HORSE_HIT_PLAYER else 0.0
	var pm := 1.0
	if sh.size() > 3 and float(sh[3]) > 0.0:
		pm = _armor_pierce_mult(float(sh[3]), j)     # 玩家的雙手斧重擊也破甲（跟士兵同一套）
	if sh.size() > 4 and float(sh[4]) > 0.0 and _player_rng.randf() < float(sh[4]):
		pm = _crit_mult(j)
		n_crits[1 - team[j]] += 1
	dmg *= pm
	return 1 if apply_damage(j, dmg, knock, Src.PLAYER, hch, pm) else 0

# ---------------------------------------------------------------------------
## 弓兵有效射程：dh = 射手高度 − 目標高度
static func archer_range(dh: float) -> float:
	return ARCHER_RANGE + clampf(dh * HIGH_GROUND_RANGE_PER_M, -6.0, HIGH_GROUND_RANGE_MAX)


## 配置 l 的有效射程（弩、投矛射程不同；弓 = archer_range）
func archer_range_l(l: int, dh: float) -> float:
	if (_l_tags[l] & Tag.JAVELIN) != 0:
		return minf(_l_range[l], JAVELIN_THROW_RANGE)
	return _l_range[l] + clampf(dh * HIGH_GROUND_RANGE_PER_M, -6.0, HIGH_GROUND_RANGE_MAX)


## 投射物的畫面大小 [長度倍率, 粗細倍率]（依 _l_proj：箭、弩矢、投矛）
const PROJ_SCALE := [[1.0, 1.0], [0.7, 1.4], [2.4, 1.7], [0.0, 0.0]]   # 投擲斧不畫木棍，由 ThrowingAxeRenderer 畫斧頭


## 給畫面：每支箭 [長度倍率, 粗細倍率]；這場沒有弩、投矛時回傳空陣列（全部畫成箭，跟以前一樣）
func arrow_scale() -> PackedFloat32Array:
	if not _proj_any:
		return PackedFloat32Array()
	var out := PackedFloat32Array()
	out.resize(MAX_ARROWS * 2)
	for k in MAX_ARROWS:
		var l := _proj_lo(k) if (arrow_state[k] != 0 and arrow_dmg[k] <= 0.0) else -1
		var s: Array = PROJ_SCALE[_l_proj[l]] if l >= 0 else PROJ_SCALE[0]
		out[k * 2] = s[0]
		out[k * 2 + 1] = s[1]
	return out


## 這場有沒有投擲斧要畫
func has_axes() -> bool:
	return _axe_any


## 箭 k 是哪一種投擲斧（1～3；0 = 不是斧頭）
func arrow_axe(k: int) -> int:
	var l := _proj_lo(k) if arrow_dmg[k] <= 0.0 else -1
	return _l_axe[l] if l >= 0 else 0


## 士兵射出的投射物（箭 k）是哪個配置射的：看射手現在的配置（遠程兵不會換成別的遠程配置；破盾、丟完投矛換的配置投射物欄位相同或已經射出）
func _proj_lo(k: int) -> int:
	var src := arrow_src[k]
	return lo[src] if src >= 0 and src < count else -1


## 箭 k 打在盾上的破盾係數（弓箭 ARROW_SHIELD_DMG；投矛很傷盾）
func _proj_shield(k: int) -> float:
	var l := _proj_lo(k) if arrow_dmg[k] <= 0.0 else -1
	return _l_pshield[l] if l >= 0 else ARROW_SHIELD_DMG


## 穿甲：盔甲減傷只剩 (1 − pierce)。apply_damage 會再乘盔甲倍率 a，所以這裡先乘 (1 − (1 − a)(1 − pierce)) / a（沒穿甲 = 1）
## 箭 k 的爆擊率（士兵射的；看射手的配置，跟 _pierce_mult 一樣）
func _proj_crit(k: int) -> float:
	var l := _proj_lo(k)
	return _l_pcrit[l] if l >= 0 else 0.0


func _pierce_mult(k: int, hit: int) -> float:
	var l := _proj_lo(k)
	if l < 0 or _l_pierce[l] <= 0.0:
		return 1.0
	var a := float(_l_armor[lo[hit]])
	if a >= 1.0 or a <= 0.0:
		return 1.0
	return (1.0 - (1.0 - a) * (1.0 - _l_pierce[l])) / a


func soldier_position(i: int) -> Vector3:
	return pos[i]


func soldier_velocity(i: int) -> Vector3:
	return vel[i]


## 回傳 true 表示這一擊造成死亡。knock：水平擊退位移（公尺）。
## horse_ch：打在馬身上的機率（< 0 = 依攻擊種類 HORSE_HIT_*）；0 或 1 時不擲亂數（玩家的攻擊先用玩家自己的亂數擲好再傳 0／1）
## pierce_mult：dmg 裡已經乘上的破甲倍率（_armor_pierce_mult、_pierce_mult，是照騎士的盔甲算的）。
## 破甲只對打中的騎士生效：這一擊打在馬身上時先把它除掉，馬只吃馬鎧（2026-12-19 Leo：以前騎士甲越重，長戟砍馬反而越痛）
func apply_damage(i: int, dmg: float, knock: Vector3, src: int = Src.MELEE, horse_ch := -1.0, pierce_mult := 1.0) -> bool:
	if state[i] == State.DEAD:
		return false
	_last_src = src
	hit_flash[i] = 0.15
	stun[i] = 0.25 + knock.length() * 0.15
	if atk_hit_at[i] > 0.0 and side_out.size() > i and side_out[i] == 1:
		atk_cooldown[i] = minf(atk_cooldown[i], SIDEARM_RECOVER)   # 拿短刀的弓兵：被打斷很快能再出手
	atk_hit_at[i] = 0.0          # 被打中會中斷出手
	# 擊退改成速度衝量：硬直期間速度以每秒 8 倍衰減，總位移約等於 knock 長度，畫面上是滑出去而不是瞬移
	vel[i] = vel[i] + Vector3(knock.x, 0, knock.z) * 8.0
	if immortal:
		return false
	if horse_hp[i] > 0.0:
		# 騎在活馬上：這一擊可能打在馬身上（C++ 的 apply_damage 同一套、同樣的擲骰順序）
		var ch := horse_ch if horse_ch >= 0.0 else _horse_hit(src)
		if ch >= 1.0 or (ch > 0.0 and rng.randf() < ch):
			horse_hp[i] -= (dmg / pierce_mult if pierce_mult != 1.0 else dmg) * _l_horse_armor[lo[i]]
			if horse_hp[i] <= 0.0:
				horse_hp[i] = 0.0
				stun[i] = HORSE_KNOCKDOWN
				if _deferring:
					_ev(10, i, src, pos[i])      # 換配置、統計在段末（C++ 也是這樣傳回來）
				else:
					_dismount(i)
				# 摔下馬：騎士受摔傷（越快摔得越重），可能就這樣摔死
				var v := vel[i]
				hp[i] -= (HORSE_FALL_DMG + Vector2(v.x, v.z).length() * HORSE_FALL_PER_SPEED) * _l_armor[lo[i]]
				if hp[i] <= 0.0:
					_kill(i)
					return true
			return false
		dmg *= MOUNTED_RIDER_MULT
	hp[i] -= dmg * _l_armor[lo[i]]      # 盔甲減傷（近戰、箭、衝撞、玩家都一樣；C++ 同一套）
	if hp[i] <= 0.0:
		_kill(i)
		return true
	return false


var _last_src := 0


## 依攻擊種類打在馬身上的機率（玩家的攻擊另外擲，這裡是 0 = 打騎士）
static func _horse_hit(src: int) -> float:
	match src:
		Src.MELEE:
			return HORSE_HIT_MELEE
		Src.ARROW:
			return HORSE_HIT_ARROW
		Src.CHARGE:
			return HORSE_HIT_CHARGE
	return 0.0


## 馬被打死：騎士摔下來變步兵（同一把武器、同一面盾），倒地 HORSE_KNOCKDOWN 秒。
## 馬的血量歸零、倒地硬直在 apply_damage 裡已經設好（C++ 也一樣），這裡換兵種、配置與統計
func _dismount(i: int) -> void:
	var nl := _l_dismount[lo[i]]
	if nl < 0 or utype[i] != UnitType.CAVALRY:
		return
	n_horse_dead[team[i]] += 1
	horse_died.emit(pos[i] + Vector3(0, 1.5, 0))
	if renderer != null:
		renderer.add_horse_corpse(pos[i], facing[i], team[i], battle_time, str(UnitDefs.get_def(lo[i]).get("horse", "")))    # 只有畫面：死掉的馬留在原地播倒地動作
	_lo_mount[i] = lo[i]
	utype[i] = UnitType.INFANTRY
	lo[i] = nl
	rad[i] = U_RADIUS[UnitType.INFANTRY]
	stun[i] = HORSE_KNOCKDOWN
	play_skill_anim(i, &"fall")      # 只有畫面：摔倒在地、再爬起來（長度同 HORSE_KNOCKDOWN）
	atk_anim[i] = 0.0
	atk_hit_at[i] = 0.0
	engage_t[i] = _throws_on_foot(i)
	disengage_t[i] = 0.0
	vel[i] = vel[i] * 0.3            # 摔下來：衝鋒的速度大半沒了（剩下的在倒地硬直裡滑停）
	_dismounted_dirty = true
	if state[i] != State.DEAD:
		cavalry_impact.emit(pos[i] + Vector3(0, 0.6, 0), 4.0)
	if elephants != null:
		elephants.on_down(i)
	_squad_check_dismounted(squad[i], nl)


## 剛下馬、落馬的人：身上的投擲武器已經丟了幾把（騎兵記在 engage_t 的百位以上，步兵直接記把數）；沒帶的是 0
func _throws_on_foot(i: int) -> float:
	return floorf(engage_t[i] / CAV_THROW_UNIT) if (_l_tags[lo[i]] & Tag.THROW) != 0 else 0.0


## 整隊都沒有騎著馬的人了：小隊改當步兵隊（指令、陣型、電腦指揮官都照步兵處理）
func _squad_check_dismounted(s: int, nl: int) -> void:
	if squad_type[s] != UnitType.CAVALRY:
		return
	for k in count:
		if squad[k] == s and state[k] != State.DEAD and utype[k] == UnitType.CAVALRY:
			return
	_sq_cav_lo[s] = squad_lo[s]
	_cav_task[s] = CavTask.NONE
	if _l_foot_bow[squad_lo[s]] >= 0:
		for k in count:
			if squad[k] == s and state[k] != State.DEAD and utype[k] == UnitType.ARCHER:
				squad_type[s] = UnitType.ARCHER      # 騎射手自己下馬：拿著弓，當弓兵隊
				squad_lo[s] = _l_foot_bow[squad_lo[s]]
				return
	squad_type[s] = UnitType.INFANTRY
	# 小隊的配置用小隊原本的落馬配置（這個人可能盾已經破了，不能讓整隊被當成沒盾）
	squad_lo[s] = _l_dismount[squad_lo[s]] if _l_dismount[squad_lo[s]] >= 0 else nl


## 盾擋下一擊：扣盾的耐久（傷害 × 破盾係數）。打破了 → 換成沒盾的配置（段末事件 11，C++ 也一樣）、
## 持盾者受「傷害 × 破盾額外傷害係數」（apply_damage，照樣算盔甲）並依反應硬直、被推開。回傳 true = 破盾那一下把人打死了
func _shield_hit(j: int, dmg: float, sd: float, bk: float, react: int, dir: Vector3, src: int) -> bool:
	if shield_hp[j] <= 0.0:
		return false
	shield_hp[j] -= dmg * sd
	if shield_hp[j] > 0.0:
		return false
	shield_hp[j] = 0.0
	if _deferring:
		_ev(11, j, react, pos[j])
	else:
		_break_shield(j, react)
	if react == BreakReact.NONE:
		return false
	var killed := false
	if bk > 0.0:
		killed = apply_damage(j, dmg * bk, dir * BREAK_KNOCK[react], src)
	if not killed:
		stun[j] = maxf(stun[j], BREAK_STUN[react])
	return killed


## 盾破了：換成同武器、沒有盾的配置（畫面不畫盾、不能再舉盾擋箭排盾牆），放下舉著的盾、破盾特效與統計
func _break_shield(i: int, react: int) -> void:
	n_shield_broken[team[i]] += 1
	var nl := _l_broken[lo[i]]
	if nl >= 0:
		lo[i] = nl
		guard[i] = Vector3.ZERO
		_dismounted_dirty = true         # 畫面重新分配士兵圖集（沒有盾的那張）
	if state[i] != State.DEAD:
		shield_broken.emit(pos[i] + Vector3(0, 1.1 if utype[i] != UnitType.CAVALRY else 1.9, 0), react)


## 彈藥用完（投矛 2026-12-13；箭、弩矢 2026-12-14）：換成拿副武器（＋原本的盾）的步兵配置，之後照步兵打。
## 整隊都丟完了：小隊改當步兵隊（指令、陣型、電腦指揮官都照步兵處理），跟整隊落馬一樣
func _spend_ammo(i: int) -> void:
	var nl := _l_spent[lo[i]]
	if nl < 0:
		return
	if utype[i] == UnitType.CAVALRY and (_l_tags[lo[i]] & Tag.HORSE_ARCHER) != 0:
		_spend_ammo_mounted(i, nl)
		return
	if utype[i] != UnitType.ARCHER:
		return
	n_ammo_out[team[i]] += 1
	utype[i] = UnitType.INFANTRY
	lo[i] = nl
	rad[i] = U_RADIUS[UnitType.INFANTRY]
	engage_t[i] = 0.0
	if side_out.size() > i:
		side_out[i] = 0
	atk_cooldown[i] = maxf(atk_cooldown[i], SIDEARM_SWITCH)
	_dismounted_dirty = true             # 畫面重新分配士兵圖集
	var s := squad[i]
	_sq_guard_set[s] = Vector3.INF       # 改當步兵了：下一輪重寫這隊的舉盾
	if squad_type[s] == UnitType.ARCHER:
		for k in count:
			if squad[k] == s and state[k] != State.DEAD and utype[k] == UnitType.ARCHER:
				return
		squad_type[s] = UnitType.INFANTRY
		if _l_spent[squad_lo[s]] >= 0:
			squad_lo[s] = _l_spent[squad_lo[s]]


## 碰撞半徑：騎兵看坐騎（TroopDefs.HORSES 的 radius；2026-12-17 馴鹿小一點、雪鹿大一點），沒寫照兵種
func _body_radius(ut: int, l: int) -> float:
	if ut == UnitType.CAVALRY:
		return float(TroopDefs.HORSES.get(UnitDefs.get_def(l)["horse"], {}).get("radius", U_RADIUS[ut]))
	return U_RADIUS[ut]


## 騎射手箭用完（2026-12-17）：還騎著馬，換成拿副武器的一般騎兵配置（照騎兵打）。整隊都用完了小隊的配置也換掉
func _spend_ammo_mounted(i: int, nl: int) -> void:
	n_ammo_out[team[i]] += 1
	lo[i] = nl
	engage_t[i] = 0.0
	disengage_t[i] = 0.0
	if side_out.size() > i:
		side_out[i] = 0
	atk_cooldown[i] = maxf(atk_cooldown[i], SIDEARM_SWITCH)
	_dismounted_dirty = true             # 畫面重新分配士兵圖集
	var s := squad[i]
	if squad_type[s] == UnitType.CAVALRY and (_l_tags[squad_lo[s]] & Tag.HORSE_ARCHER) != 0:
		for k in count:
			if squad[k] == s and state[k] != State.DEAD and utype[k] == UnitType.CAVALRY and (_l_tags[lo[k]] & Tag.HORSE_ARCHER) != 0:
				return
		if _l_spent[squad_lo[s]] >= 0:
			squad_lo[s] = _l_spent[squad_lo[s]]


## 這個士兵是不是落馬的騎兵、可以重新上馬（空馬用來挑要走向誰）
func can_remount(i: int) -> bool:
	return state[i] != State.DEAD and utype[i] == UnitType.INFANTRY and _lo_mount.has(i) and not _led_horse.has(i) \
			and GameConfig.remount_enabled


## 空馬走到落馬騎兵身邊：騎兵沒在倒地或出手就上馬（換回騎兵配置、馬血用這匹空馬剩下的），花 REMOUNT_TIME 秒。
## 整隊落馬改成步兵隊的小隊，有人重新上馬就換回騎兵隊（跟 _dismount 反過來）
func try_remount(i: int, h: float) -> bool:
	if not can_remount(i) or stun[i] > 0.0 or atk_anim[i] > 0.0:
		return false
	_do_remount(i, h)
	return true


## 換回騎兵配置（空馬上馬、自己牽馬上馬共用）
func _do_remount(i: int, h: float) -> void:
	utype[i] = UnitType.CAVALRY
	lo[i] = _lo_mount[i]
	if shield_hp[i] == 0.0 and _l_broken[lo[i]] >= 0:
		lo[i] = _l_broken[lo[i]]       # 落馬前後盾已經破了：上馬後還是沒有盾
	_lo_mount.erase(i)
	rad[i] = _body_radius(UnitType.CAVALRY, lo[i])
	horse_hp[i] = h
	stun[i] = REMOUNT_TIME
	atk_anim[i] = 0.0
	atk_hit_at[i] = 0.0
	engage_t[i] = engage_t[i] * CAV_THROW_UNIT if (_l_tags[lo[i]] & Tag.THROW) != 0 else 0.0     # 步行時丟掉的也算
	disengage_t[i] = 0.0
	vel[i] = Vector3.ZERO
	skill_anim.erase(i)
	_dismounted_dirty = true
	var s := squad[i]
	if squad_type[s] != UnitType.CAVALRY and _sq_cav_lo.has(s):
		squad_type[s] = UnitType.CAVALRY
		squad_lo[s] = _sq_cav_lo[s]
		_sq_cav_lo.erase(s)
		_cav_task[s] = CavTask.NONE


## 自己下馬（攻守城一律開場就下馬，見 _cav_on_foot；野戰玩家能下令）：
## 換成落馬配置（同武器同盾，騎槍換副武器），馬由後方牽著（不留在戰場、不算馬死），之後可以下令上馬換回。
## 沒有馬匹獨立血量時（攻城戰、--no-horse-hp）騎兵是人馬一條血：生命照騎士自己那份的比例換算，上馬時換回
## 騎射手改拿步弓當弓兵，射掉的箭照算（2026-12-28 Leo）；bow = false：不拿弓，拿近戰武器（純騎兵攻城要有人推槌爬梯）
const VOL_DISMOUNT_TIME := 1.0     # 下馬花的時間（期間不能動也不能出手）
func voluntary_dismount(i: int, bow := true) -> bool:
	if state[i] == State.DEAD or utype[i] != UnitType.CAVALRY or _l_dismount[lo[i]] < 0:
		return false
	var arc := bow and _l_foot_bow[lo[i]] >= 0
	var nl := _l_foot_bow[lo[i]] if arc else _l_dismount[lo[i]]
	var f := 1.0
	if horse_hp[i] <= 0.0:
		f = float(TroopDefs.get_def(UnitType.CAVALRY)["rider_hp"]) / U_HP[UnitType.CAVALRY]
		hp[i] *= f
	_led_horse[i] = [horse_hp[i], f]
	_lo_mount[i] = lo[i]
	n_vol_dismount[team[i]] += 1
	horse_hp[i] = 0.0
	utype[i] = UnitType.ARCHER if arc else UnitType.INFANTRY
	lo[i] = nl
	rad[i] = U_RADIUS[utype[i]]
	stun[i] = maxf(stun[i], VOL_DISMOUNT_TIME)
	atk_anim[i] = 0.0
	atk_hit_at[i] = 0.0
	if not arc:
		engage_t[i] = _throws_on_foot(i)
	disengage_t[i] = 0.0
	vel[i] = Vector3.ZERO
	skill_anim.erase(i)
	_dismounted_dirty = true
	_squad_check_dismounted(squad[i], nl)
	return true


## 自己下馬的人牽馬回來上馬（城牆、雲梯上不能上馬）
func voluntary_remount(i: int) -> bool:
	if weapon_sets != null and _led_horse.has(i):
		weapon_sets.stow(i)
	var arc := utype[i] == UnitType.ARCHER
	if state[i] == State.DEAD or not _led_horse.has(i) or not (arc or utype[i] == UnitType.INFANTRY) or lvl[i] != 0:
		return false
	var shots := engage_t[i]
	var led: Array = _led_horse[i]
	_led_horse.erase(i)
	hp[i] /= float(led[1])
	var st := stun[i]
	_do_remount(i, float(led[0]))
	if arc:
		engage_t[i] = shots                   # 騎射手：步行時射掉的箭照算
		side_out[i] = 0
	elif _l_foot_bow[lo[i]] >= 0:
		lo[i] = _l_spent[lo[i]]               # 步行時箭已經射完
	stun[i] = maxf(st, REMOUNT_TIME)
	return true


## 小隊整隊下馬／上馬，回傳換了幾人
func squad_dismount(s: int, mount: bool, bow := true) -> int:
	var n := 0
	for k in count:
		if squad[k] == s and state[k] != State.DEAD:
			if (voluntary_remount(k) if mount else voluntary_dismount(k, bow)):
				n += 1
	return n


## 下馬／上馬命令選得到的小隊：一般選取，加上選騎兵時也選到整隊下馬改成步兵隊的小隊
func _select_mount(t: int, mask: int) -> Array[int]:
	var out: Array[int] = []
	for s in squad_count:
		if squad_team[s] == t and squad_alive[s] > 0 and squad_order[s] != Order.ROUT \
				and ((mask & _type_bit(squad_type[s])) != 0 or ((mask & MASK_CAV) != 0 and _sq_cav_lo.has(s))):
			out.append(s)
	return out


## 選取的小隊裡：還騎著馬的人數、牽著馬（可以上馬）的人數
func mount_counts(t: int, mask: int) -> Vector2i:
	var r := Vector2i.ZERO
	var sel := _select_mount(t, mask)
	for k in count:
		if state[k] == State.DEAD or not sel.has(squad[k]):
			continue
		if utype[k] == UnitType.CAVALRY and _l_dismount[lo[k]] >= 0:
			r.x += 1
		elif _led_horse.has(k):
			r.y += 1
	return r


func issue_mount(t: int, mount: bool, mask := MASK_ALL) -> void:
	command_queue.append({"team": t, "kind": "mount", "mount": mount, "mask": mask})


## 技能動作（只有畫面；BattleSkills 在電腦主將放戰吼／猛擊時呼叫）
func play_skill_anim(i: int, kind: StringName) -> void:
	if i >= 0 and i < count and state[i] != State.DEAD:
		skill_anim[i] = [kind, battle_time]


## 開發統計（METRICS）：馬被打死幾匹、落馬後又陣亡幾人、目前還騎著馬的人
func horse_metrics() -> Dictionary:
	var riding := [0, 0]
	for i in count:
		if state[i] != State.DEAD and horse_hp[i] > 0.0:
			riding[team[i]] += 1
	var lh := {"loose": [0, 0], "remount": [0, 0], "now": 0}
	if loose != null:
		lh = {"loose": [loose.n_spawned[0], loose.n_spawned[1]], "remount": [loose.n_remount[0], loose.n_remount[1]], "now": loose.active,
			"remount_foe": [loose.n_remount_foe[0], loose.n_remount_foe[1]]}
	return {"on": _horses_on, "dead": [n_horse_dead[0], n_horse_dead[1]], "dismount_dead": [n_dismount_dead[0], n_dismount_dead[1]], "riding": riding,
		"loose": lh["loose"], "remount": lh["remount"], "loose_now": lh["now"], "remount_foe": lh.get("remount_foe", [0, 0])}


## 開發統計（METRICS）：盾擋下幾次、被打破幾面（其中被騎兵撞破的）、戰鬥結束時還有盾的人
func shield_metrics() -> Dictionary:
	var left := [0, 0]
	for i in count:
		if state[i] != State.DEAD and shield_hp[i] > 0.0:
			left[team[i]] += 1
	return {"on": _shields_on, "blocks": [n_shield_blocks[0], n_shield_blocks[1]], "broken": [n_shield_broken[0], n_shield_broken[1]],
		"charge_broken": [n_charge_broken[0], n_charge_broken[1]], "left": left}


## 開發統計（METRICS）：平舉騎槍刺中幾次、刺死幾人、平均每下傷害；被刺穿的盾、撐住的次數（以被刺的一方算）
func couch_metrics() -> Dictionary:
	return {"on": _couch_on, "hits": [n_couch_hits[0], n_couch_hits[1]], "kills": [n_couch_kills[0], n_couch_kills[1]],
		"avg_dmg": [snappedf(n_couch_dmg[0] / maxf(n_couch_hits[0], 1), 0.1), snappedf(n_couch_dmg[1] / maxf(n_couch_hits[1], 1), 0.1)],
		"broken": [n_couch_broken[0], n_couch_broken[1]], "held": [n_couch_held[0], n_couch_held[1]]}


func couch_line() -> String:
	if not _couch_on or n_couch_hits[0] + n_couch_hits[1] == 0:
		return ""
	return Lang.t("平舉騎槍　藍軍刺中 {0} 下（刺死 {1}、刺穿盾 {2}、被方盾撐住 {3}）　紅軍刺中 {4} 下（刺死 {5}、刺穿盾 {6}、被撐住 {7}）", [n_couch_hits[0], n_couch_kills[0], n_couch_broken[1], n_couch_held[1], n_couch_hits[1], n_couch_kills[1], n_couch_broken[0], n_couch_held[0]])


func shield_line() -> String:
	if not _shields_on or n_shield_broken[0] + n_shield_broken[1] == 0:
		return ""
	return Lang.t("破盾　藍軍被打破 {0} 面（騎兵撞破 {1}）　紅軍 {2} 面（騎兵撞破 {3}）", [n_shield_broken[0], n_charge_broken[0], n_shield_broken[1], n_charge_broken[1]])


## 彈藥用完（2026-12-14 彈藥上限：箭、弩矢、投矛用完拿副武器變步兵）
func ammo_line() -> String:
	if n_ammo_out[0] + n_ammo_out[1] == 0:
		return ""
	return Lang.t("彈藥用完　藍軍 {0} 人、紅軍 {1} 人射完或丟完，拔副武器變步兵", [n_ammo_out[0], n_ammo_out[1]])


func mount_line() -> String:
	if n_vol_dismount[0] + n_vol_dismount[1] == 0:
		return ""
	return Lang.t("騎兵下馬　藍軍 {0} 人、紅軍 {1} 人自己下馬步戰（馬牽到後方）", [n_vol_dismount[0], n_vol_dismount[1]])


func horse_line() -> String:
	if not _horses_on or (n_horse_dead[0] + n_horse_dead[1] == 0 and (loose == null or loose.n_spawned[0] + loose.n_spawned[1] == 0)):
		return ""
	var line := Lang.t("落馬　藍軍騎兵被打死馬 {0} 匹（落馬後陣亡 {1}）　紅軍 {2} 匹（落馬後陣亡 {3}）", [n_horse_dead[0], n_dismount_dead[0], n_horse_dead[1], n_dismount_dead[1]])
	if loose != null:
		line += Lang.t("\n空馬　藍軍 {0} 匹　紅軍 {1} 匹　重新上馬　藍軍 {2}（騎敵方的馬 {3}）　紅軍 {4}（騎敵方的馬 {5}）", [loose.n_spawned[0], loose.n_spawned[1], loose.n_remount[0], loose.n_remount_foe[0], loose.n_remount[1], loose.n_remount_foe[1]])
	return line


func _kill(i: int) -> void:
	if GameConfig.death_stats:
		_ds_record(i)
	state[i] = State.DEAD
	hp[i] = 0.0
	dead_time[i] = battle_time
	target[i] = NO_TARGET
	atk_anim[i] = 0.0
	squad_alive[squad[i]] -= 1
	if _deferring:
		_ev(6, i, _last_src, Vector3.ZERO)
	else:
		_kill_stats(i, _last_src)
	if siege != null and lvl[i] == 2:
		# 從雲梯上被打下來：往城外摔下去，落到梯腳（摔落在 _move_and_fight 的屍體段落；以前是瞬間移到地面）
		lvl[i] = 0
		var v := vel[i]
		v.x = minf(v.x, -LADDER_FALL_VX)
		v.y = LADDER_FALL_VY
		vel[i] = v


## 陣亡統計（陣營存活數、擊殺數、死因）
func _kill_stats(i: int, src: int) -> void:
	soldier_died.emit(pos[i] + Vector3(0, 1.4, 0))
	if horse_hp[i] > 0.0 and loose != null:
		# 騎士先死、馬還活著：留下一匹空馬（只有野戰有馬血）。陣亡者的馬血不歸零（_damage_preknocked 用它判斷是不是摔下馬，
		# 改了會讓屍體滑行速度跟以前不同）；每人只會陣亡一次，不會重複留下空馬
		loose.spawn(pos[i], vel[i], facing[i], team[i], horse_hp[i], false, str(UnitDefs.get_def(lo[i]).get("horse", "")))
	stat_dead[team[i] * 4 + ut0[i]] += 1
	if ut0[i] != utype[i] and ut0[i] == UnitType.CAVALRY and not _led_horse.has(i):
		n_dismount_dead[team[i]] += 1
	stat_kill_src[(1 - team[i]) * 4 + src] += 1
	alive_count[team[i]] -= 1
	kills[1 - team[i]] += 1
	if morale != null:
		morale.on_death(i)
	if skills != null and src == Src.PLAYER and player != null:
		skills.on_hero_kill(player.team, pos[i])
	var tier := int(UnitDefs.get_def(lo[i]).get("tier", 1))
	kill_xp_side[1 - team[i]] += CharacterStats.kill_xp(tier)
	if src == Src.PLAYER and player != null:
		player.on_kill_tier(tier)     # 人物成長：擊殺經驗看對方兵種階級


# ---------------------------------------------------------------------------
# 野戰的決策、出手、箭矢那幾段（C++ 版和 GDScript 參考版都一樣）：影響戰鬥以外物件的事
# （玩家受傷、音效特效、陣亡統計）先記成事件，整段跑完再依序處理（_flush_events）。
# 每筆 6 個數字 [種類, a, b, x, y, z]：
#   0 士兵出手（a = 命中）　1 放箭　2 箭落地／命中（a = 射中人）　3 士兵砍中玩家（a = 傷害，xyz = 出手位置）
#   4 箭射中玩家（a = 傷害，xyz = 來向）　5 玩家的箭射中士兵（a = 傷害，b = 擊殺）　6 士兵陣亡（a = 編號，b = 死因）
#   攻城戰另有：7 騎兵衝撞特效（a = 速度）　8 玩家騎馬撞到士兵（a = 速度，b = 擊殺）
#   9 小隊被箭射中（舉盾）　10 落馬（a = 編號）　11 盾被打破（a = 編號，b = BreakReact）　12 彈藥用完（投矛、箭、弩矢；a = 編號）
#   13 追蹤的主將打中人（a = 主將，b = 被打的人，x = 傷害，y = 打死，z = 0 近戰／1 箭；人物成長用）
#   3 的 b = 出手士兵的配置（玩家的盾用它算破盾）
# ---------------------------------------------------------------------------
var _deferring := false
var _dc_events := PackedFloat64Array()


## 人物成長：追蹤的士兵（兩方電腦主將，-1 = 沒有）。C++ 和 GDScript 版都在它們打中、射中別人時記事件 13
var _track := PackedInt32Array([-1, -1])
## 主將這一場的成長紀錄 [t] = {"kills": [T1..T5 次數], ...}（BattleLordGrowth）
var lord_growth: BattleLordGrowth = null
## 玩家的夥伴（從大地圖來、有夥伴上場才有）：也記事件 13，另外知道誰倒下
var companions: BattleCompanions = null
## 單挑（WorldDuel）：我方只有玩家一個人，玩家倒下就輸、對手倒下就贏
var duel := false


## 主將的人物能力倍率 [藍, 紅]（BattleLordGrowth.start 算）：近戰出手間隔、放箭間隔、近戰傷害、箭傷
var _tr_cd := PackedFloat64Array([1.0, 1.0])
var _tr_scd := PackedFloat64Array([1.0, 1.0])
var _tr_dmg := PackedFloat64Array([1.0, 1.0])
var _tr_adm := PackedFloat64Array([1.0, 1.0])


func _track_params() -> PackedFloat64Array:
	return PackedFloat64Array([_track[0], _track[1], _tr_cd[0], _tr_cd[1], _tr_scd[0], _tr_scd[1], _tr_dmg[0], _tr_dmg[1], _tr_adm[0], _tr_adm[1]])


## 主將編號 i 是哪一格（0 藍、1 紅；不是主將 -1）
func _tslot(i: int) -> int:
	if i < 0:
		return -1
	return 0 if i == _track[0] else (1 if i == _track[1] else -1)


func _is_tracked(i: int) -> bool:
	return i >= 0 and (i == _track[0] or i == _track[1] or (companions != null and companions.at.has(i)))


## 追蹤的士兵打中人：夥伴記在夥伴身上，其他是主將
func _credit(i: int, j: int, dmg: float, killed: bool, kind: int) -> void:
	if companions != null and companions.at.has(i):
		companions.on_hit(i, j, dmg, killed, kind)
	elif lord_growth != null:
		lord_growth.on_hit(i, j, dmg, killed, kind)


## 事件 13：追蹤的士兵 i 打中 j（dmg 傷害、killed 打死、kind 0 近戰／1 箭／2 衝撞／3 長槍截停）
func _track_ev(i: int, j: int, dmg: float, killed: bool, kind: int) -> void:
	if _deferring:
		_ev(13, i, j, Vector3(dmg, 1.0 if killed else 0.0, kind))
	else:
		_credit(i, j, dmg, killed, kind)


func _ev(kind: int, a: float, b: float, p: Vector3) -> void:
	_dc_events.append(kind)
	_dc_events.append(a)
	_dc_events.append(b)
	_dc_events.append(p.x)
	_dc_events.append(p.y)
	_dc_events.append(p.z)


func _fx_struck(p: Vector3, landed: bool) -> void:
	if _deferring:
		_ev(0, 1.0 if landed else 0.0, 0.0, p)
	else:
		soldier_struck.emit(p, landed)


func _fx_arrow_hit(p: Vector3, on_unit: bool) -> void:
	if _deferring:
		_ev(2, 1.0 if on_unit else 0.0, 0.0, p)
	else:
		arrow_hit.emit(p, on_unit)


## kind 3：近戰（from = 出手的士兵位置，l = 出手士兵的配置）；4：箭（from = 來向）
func _hurt_player(kind: int, dmg: float, from: Vector3, l: int) -> void:
	if _deferring:
		_ev(kind, dmg, l if kind == 3 else 0, from)
	elif kind == 3:
		# 陌刀砍中正朝自己衝鋒的玩家騎兵：跟士兵同一套（額外傷害、馬被砍停）
		var cut := siege == null and l >= 0 and l < _l_vs_charge.size() and _l_vs_charge[l] != 1.0 and player.mounted and player.horse \
				and _player_charging_at(from)
		if cut:
			dmg *= _l_vs_charge[l]
		player.take_damage(dmg, from, false, HORSE_HIT_MELEE, shield_info(l))
		if cut and player.mounted and player.horse:
			player.horse.speed *= _l_charge_stop[l]
			player.horse.side *= _l_charge_stop[l]
	else:
		player.take_damage(dmg, from, true, HORSE_HIT_ARROW, shield_info(-1))


## 給玩家的盾用：配置 l 的近戰破盾能力 [破盾係數, 破盾額外傷害係數, BreakReact]；l < 0 = 士兵的箭
## 第 4 個是近戰破甲（armor_pierce，玩家的盔甲也照這個打折）
func shield_info(l: int) -> Array:
	if l < 0 or l >= _l_shield_dmg.size():
		return [ARROW_SHIELD_DMG, 0.0, BreakReact.NONE, 0.0]
	return [_l_shield_dmg[l], _l_break_dmg[l], _l_break_react[l], _l_mpierce[l]]


## 玩家騎馬正朝 p 衝鋒（跟士兵的 _cav_charging_at 同一個條件）
func _player_charging_at(p: Vector3) -> bool:
	var v: Vector3 = player.move_velocity()
	var sp := sqrt(v.x * v.x + v.z * v.z)
	if sp <= CAV_CHARGE_SPEED:
		return false
	var pp: Vector3 = player.global_position
	var dx := p.x - pp.x
	var dz := p.z - pp.z
	var d := sqrt(dx * dx + dz * dz)
	return d > 0.001 and (v.x * dx + v.z * dz) > CHARGE_FACING_COS * sp * d


func _flush_events() -> void:
	var ev := _dc_events
	_dc_events = PackedFloat64Array()
	var k := 0
	while k + 5 < ev.size():
		var kind := int(ev[k])
		var a := ev[k + 1]
		var b := ev[k + 2]
		var p := Vector3(ev[k + 3], ev[k + 4], ev[k + 5])
		k += 6
		match kind:
			0:
				soldier_struck.emit(p, a != 0.0)
			1:
				arrow_fired.emit(p)
				_on_arrow_incoming(int(a), b, p)
			2:
				arrow_hit.emit(p, a != 0.0)
			3:
				if player:
					player.take_damage(a, p, false, HORSE_HIT_MELEE, shield_info(int(b)))
			4:
				if player:
					player.take_damage(a, p, true, HORSE_HIT_ARROW, shield_info(-1))
			5:
				if player:
					player.on_arrow_hit(p, a, (int(b) & 1) != 0, (int(b) & 2) != 0)
			6:
				_kill_stats(int(a), int(b))
			7:
				cavalry_impact.emit(p, a)
			8:
				if player:
					player.credit(6.0 + a * 1.2, b != 0.0, "")
				trampled.emit(p, a, b != 0.0)
			9:
				_on_arrow_guard(int(a), p)
			10:
				_dismount(int(a))
			11:
				_break_shield(int(a), int(b))
			12:
				_spend_ammo(int(a))
			13:
				_credit(int(a), int(b), p.x, p.y != 0.0, int(p.z))


## 線段掃掠命中：前一步刀身 (a0→b0) 到這一步刀身 (a1→b1) 掃過的四邊形，
## 對每個敵方士兵的身體（腳、胸、頭三個球）求距離。exclude 是本次揮擊已命中的目標。
func sweep_query(a0: Vector3, b0: Vector3, a1: Vector3, b1: Vector3, radius: float, attacker_team: int, exclude: Dictionary) -> PackedInt32Array:
	var out := PackedInt32Array()
	if siege != null:
		for c in siege.catapults:
			c.swept(b0, a1, b1, attacker_team, self)
	var lo := Vector3(minf(minf(a0.x, b0.x), minf(a1.x, b1.x)), 0, minf(minf(a0.z, b0.z), minf(a1.z, b1.z)))
	var hi := Vector3(maxf(maxf(a0.x, b0.x), maxf(a1.x, b1.x)), 0, maxf(maxf(a0.z, b0.z), maxf(a1.z, b1.z)))
	var margin := 1.0
	var c_lo_x := clampi(int((lo.x - margin - _grid_origin) / cell_size), 0, _grid_w - 1)
	var c_lo_z := clampi(int((lo.z - margin - _grid_origin) / cell_size), 0, _grid_w - 1)
	var c_hi_x := clampi(int((hi.x + margin - _grid_origin) / cell_size), 0, _grid_w - 1)
	var c_hi_z := clampi(int((hi.z + margin - _grid_origin) / cell_size), 0, _grid_w - 1)
	var heights := [0.3, 0.7, 1.1, 1.5, 1.9, 2.3]
	for cz in range(c_lo_z, c_hi_z + 1):
		for cx in range(c_lo_x, c_hi_x + 1):
			var j := _cell_head[cz * _grid_w + cx]
			while j != -1:
				if team[j] != attacker_team and state[j] != State.DEAD and not exclude.has(j):
					var hit_r := radius + rad[j]
					for h in heights:
						if h > U_HEIGHT[utype[j]]:
							break
						var c: Vector3 = pos[j] + Vector3(0, h, 0)
						if _dist_point_tri(c, a0, b0, b1) <= hit_r or _dist_point_tri(c, a0, b1, a1) <= hit_r:
							out.append(j)
							break
				j = _cell_next[j]
	return out


## 玩家馬上出手輔助：p 前方（與 fwd 夾角的 cos ≥ min_cos）半徑 r 內最近的敵兵，沒有回傳 -1
func nearest_enemy_in_cone(p: Vector3, fwd: Vector3, r: float, min_cos: float, my_team: int) -> int:
	var best := -1
	var best_d := r * r
	var rc := int(ceil(r / cell_size))
	var c0x := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var c0z := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	for cz in range(maxi(c0z - rc, 0), mini(c0z + rc + 1, _grid_w)):
		for cx in range(maxi(c0x - rc, 0), mini(c0x + rc + 1, _grid_w)):
			var j := _cell_head[cz * _grid_w + cx]
			while j != -1:
				if team[j] != my_team and state[j] != State.DEAD:
					var dx := pos[j].x - p.x
					var dz := pos[j].z - p.z
					var d2 := dx * dx + dz * dz
					if d2 < best_d and d2 > 0.0001 and (dx * fwd.x + dz * fwd.z) >= min_cos * sqrt(d2):
						best_d = d2
						best = j
				j = _cell_next[j]
	return best


## 給馬用：p 周圍半徑 r 內有幾個活著的士兵（雙方都算，人牆會擋馬）。
func count_blockers(p: Vector3, r: float) -> int:
	var n := 0
	var r2 := r * r
	var cx := clampi(int((p.x - _grid_origin) / cell_size), 0, _grid_w - 1)
	var cz := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	for gz in range(maxi(cz - 1, 0), mini(cz + 2, _grid_w)):
		for gx in range(maxi(cx - 1, 0), mini(cx + 2, _grid_w)):
			var j := _cell_head[gz * _grid_w + gx]
			while j != -1:
				var dx := p.x - pos[j].x
				var dz := p.z - pos[j].z
				if dx * dx + dz * dz < r2 and absf(pos[j].y - p.y) < 2.0:
					n += 1
				j = _cell_next[j]
	return n


static func _dist_point_tri(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	return p.distance_to(_closest_on_tri(p, a, b, c))


## Ericson《Real-Time Collision Detection》的點到三角形最近點。
static func _closest_on_tri(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return a + ab * (d1 / (d1 - d3))
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return a + ac * (d2 / (d2 - d6))
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	var denom := va + vb + vc
	if absf(denom) < 1e-9:
		return a
	var v := vb / denom
	var w := vc / denom
	return a + ab * v + ac * w


# ---------------------------------------------------------------------------
func _check_victory() -> void:
	if winner != -1 or walls_gone:
		return
	if OS.get_cmdline_user_args().has("--trace") and int(battle_time * 60.0) % 120 == 0:
		var od := []
		for s in squad_count:
			od.append("%d%s" % [squad_order[s], "ABC"[squad_type[s] % 3]])
		print("t=%.0f alive %d/%d fired %d/%d ai %s %s gap %.1f" % [battle_time, alive_count[0], alive_count[1], dbg_fired[0], dbg_fired[1], str(_ai_phase), " ".join(od), _army_center(1).x - _army_center(0).x])
	if duel:
		if alive_count[1] <= 0 or player.dead:
			winner = 0 if alive_count[1] <= 0 else 1
			battle_finished.emit(winner)
		return
	if siege != null and battle_time >= siege_time_limit and alive_count[0] > 0 and alive_count[1] > 0:
		winner = 1 - siege_attacker
		battle_finished.emit(winner)
		return
	if waves != null:
		for t in 2:
			if alive_count[t] <= 0 and waves.waiting(t) > 0:
				waves.rush(t)                  # 場上的人打光了，場外還有人：馬上進場，還沒分出勝負
	if alive_count[0] <= 0 or alive_count[1] <= 0:
		winner = 1 if alive_count[0] <= 0 else 0
		battle_finished.emit(winner)
		return
	if morale != null:
		var lost := morale.broken_loser()
		if lost >= 0:
			# 一方全軍潰散（玩家不在那一方或已倒下）：另一方獲勝
			winner = 1 - lost
			battle_finished.emit(winner)
			return
	if town != null and town.hold and battle_time >= time_limit:
		winner = 1 - town.att                  # 街道戰：守方撐到時間到就守住了
		battle_finished.emit(winner)
		return
	if siege == null and time_limit > 0.0 and battle_time >= time_limit:
		# 時間到：剩餘人數多的一方勝，相同算平手
		winner = 0 if alive_count[0] > alive_count[1] else (1 if alive_count[1] > alive_count[0] else 2)
		battle_finished.emit(winner)


# i18n:off 效能與除錯資訊，給開發者看
func stats_text() -> String:
	if siege != null:
		return _siege_stats_text()
	var pt := player_team() if player != null else -1
	var s := "藍軍%s %d　紅軍%s %d　擊殺 %d：%d　戰鬥 %.0f 秒" % [
		"（你）" if pt == 0 else "", alive_count[0], "（你）" if pt == 1 else "", alive_count[1], kills[0], kills[1], battle_time]
	if time_limit > 0.0:
		s += "／%.0f" % time_limit
	s += "\n戰場邏輯 %.2f ms（網格 %.2f／決策 %.2f［%d 次］／移動戰鬥 %.2f／箭矢 %.2f［%d 支］）　士兵畫面 %.2f ms" % [
		t_total / 1000.0, t_grid / 1000.0, t_think / 1000.0, think_calls, t_move / 1000.0, t_arrows / 1000.0, arrows_in_flight, t_render / 1000.0]
	if winner != -1:
		s += "\n%s！（Esc 選單可重新開始）" % winner_text(winner)
	return s
# i18n:on


func winner_text(w: int) -> String:
	if w == 2:
		return Lang.t("平手")
	var side := {"side": BattleSetup.SIDE_NAMES[w]}
	if player == null:
		return Lang.t("{side}勝利", side)
	return Lang.t("{side}勝利（你方）", side) if w == player.team else Lang.t("{side}勝利（敵方）", side)


## 陣營 t、兵種 ut 的開場／陣亡人數
func stat_unit(t: int, ut: int) -> Vector2i:
	return Vector2i(stat_start[t * 4 + ut], stat_dead[t * 4 + ut])


## 陣營 t、兵種 ut 潰散逃離戰場的人數（沒開士氣是 0）
func stat_fled(t: int, ut: int) -> int:
	return morale.stat_fled[t * 4 + ut] if morale != null else 0


func append_debug_lines(pts: PackedVector3Array, cols: PackedColorArray) -> void:
	# 小隊集結點（十字）與每個士兵指向目標的線（只畫前 200 條）
	for s in squad_count:
		if squad_alive[s] <= 0 or squad_order[s] == Order.CHARGE or squad_order[s] == Order.ATTACK:
			continue
		var a := squad_anchor[s]
		a.y = terrain.get_height(a.x, a.z) + 0.2
		var c := Color(0.3, 0.6, 1.0) if squad_team[s] == 0 else Color(1.0, 0.4, 0.3)
		pts.append(a - Vector3(1, 0, 0)); pts.append(a + Vector3(1, 0, 0)); cols.append(c); cols.append(c)
		pts.append(a - Vector3(0, 0, 1)); pts.append(a + Vector3(0, 0, 1)); cols.append(c); cols.append(c)
	var drawn := 0
	for i in count:
		if drawn >= 200:
			break
		if state[i] == State.DEAD or target[i] == NO_TARGET:
			continue
		var c2 := Color(0.3, 0.6, 1.0, 0.5) if team[i] == 0 else Color(1.0, 0.4, 0.3, 0.5)
		pts.append(pos[i] + Vector3(0, 1.0, 0))
		pts.append(_target_pos(target[i]) + Vector3(0, 1.0, 0))
		cols.append(c2); cols.append(c2)
		drawn += 1


## 畫面內插比例：第 q 組士兵（編號 % sim_div == q）上一次更新（prev_pos）到這一次（pos）之間走到哪裡（0..1）
func interp_fraction(q := 0) -> float:
	if sim_div <= 1:
		return Engine.get_physics_interpolation_fraction()
	var since := posmod(_sim_phase - q, sim_div)
	return clampf((float(since) + Engine.get_physics_interpolation_fraction()) / sim_div, 0.0, 1.0)


func _process(_delta: float) -> void:
	if renderer == null:
		return
	var t0 := Time.get_ticks_usec()
	if _dismounted_dirty:
		_dismounted_dirty = false
		renderer.relayout(self)          # 有騎兵落馬換了配置：重新分配士兵圖集
	renderer.render(self, get_viewport().get_camera_3d(), interp_fraction())
	if flags == null and count > 0 and DisplayServer.get_name() != "headless":
		flags = BattleFlags.new()
		add_child(flags)
		flags.setup(self)
	if flags != null:
		flags.render(get_viewport().get_camera_3d())
	t_render = Time.get_ticks_usec() - t0


# ---------------------------------------------------------------------------
# 攻城戰
# ---------------------------------------------------------------------------
## 牆頂守軍有城垛掩護：受到的箭傷乘上這個倍率
const SIEGE_WALL_ARROW_MULT := 0.5
var _obj_zone := 0                      # _siege_objective() 的附帶結果：目標點所在區域


func defender_team() -> int:
	return 1 - siege_attacker


func _floor_y(level: int, p: Vector3) -> float:
	if siege != null:
		return siege.floor_y(level, p)
	return terrain.get_height(p.x, p.z)


func _point_zone(p: Vector3) -> int:
	return siege.zone_of_point(p) if siege != null else 0


func _target_zone(tg: int) -> int:
	if tg == TARGET_PLAYER:
		return siege.zone_of_point(player.global_position)
	return siege.zone_of(lvl[tg], pos[tg].x)


## 守方遠程優先射的攻方：雲梯上、梯腳前、正在扛梯（還沒架好的梯子旁）的人
const SIEGE_ARC_LADDER_PREF := 0.25    # 距離平方的折數（＝距離打五折）
const SIEGE_ARC_FOCUS := 0.25          # 雙方弓弩優先目標的距離平方折數（_siege_focus_mult）
const SIEGE_ARC_COUNTER := 0.4         # 攻方弓弩壓制牆頂弓弩手的折數
const LADDER_MOUTH := 2.5              # 離雲梯（z）這麼近的牆頂守軍算站在梯口
const SIEGE_ARC_RAM_Z := 9.0           # 離攻城槌（z）這麼近的守方遠程照舊射最近的（城門上方、塔頂那幾隊專射推槌兵）


## 正在扛梯的攻方步兵（走得慢，見 SiegeMap.LADDER_CARRY_SPEED）（C++ 同一套）
func _ladder_carrier(i: int) -> bool:
	if team[i] != siege_attacker or siege.belfry[siege.nearest_ladder(pos[i].z)] or lvl[i] != 0 or (utype[i] != UnitType.INFANTRY and utype[i] != UnitType.SWORDSMAN) \
			or squad_role[squad[i]] == Role.RAM:
		return false
	var lk := siege.nearest_ladder(pos[i].z)
	if siege.ladder_up[lk] or not siege.ladder_carried[lk] or siege.ladder_raise[lk] > 0.0:
		return false
	var lp: Vector3 = siege.ladder_pos[lk]
	var dx := pos[i].x - lp.x
	var dz := pos[i].z - lp.z
	return dx * dx + dz * dz < SiegeMap.LADDER_CARRY_R * SiegeMap.LADDER_CARRY_R


func _siege_ladder_target(j: int) -> bool:
	if siege.belfry[siege.nearest_ladder(pos[j].z)]:
		return false            # 攻城塔擋箭，不值得優先射
	if lvl[j] == 2:
		return true
	if lvl[j] != 0:
		return false
	var lk := siege.nearest_ladder(pos[j].z)
	var lz: float = siege.lay.ladder_z[lk]
	if pos[j].x > siege.lay.ladder_foot_x() - 4.0 and pos[j].x < siege.lay.wall_x0 and absf(pos[j].z - lz) < 3.0:
		return true
	if not siege.ladder_up[lk]:
		var lp: Vector3 = siege.ladder_pos[lk]
		var dx := pos[j].x - lp.x
		var dz := pos[j].z - lp.z
		return dx * dx + dz * dz < SiegeMap.LADDER_CARRY_R * SiegeMap.LADDER_CARRY_R
	return false


## 弓弩優先射誰（距離平方的折數，1 = 照舊）（C++ 同一套）：守方射推槌兵；攻方先射梯口的守軍（掩護爬梯），再射牆頂的弓弩手
func _siege_focus_mult(j: int, my_team: int) -> float:
	if my_team == siege_attacker:
		if _at_ladder_mouth(j):
			return SIEGE_ARC_FOCUS
		return SIEGE_ARC_COUNTER if utype[j] == UnitType.ARCHER and lvl[j] == 1 else 1.0
	return SIEGE_ARC_FOCUS if squad_role[squad[j]] == Role.RAM and not siege.gate_broken else 1.0


## 守軍站在架好的雲梯梯口：攻方弓弩優先射他們，掩護爬梯的人（C++ 同一套）
func _at_ladder_mouth(j: int) -> bool:
	if lvl[j] != 1 or team[j] == siege_attacker or pos[j].x >= siege.lay.wall_x1 or not GameConfig.siege_arc_focus:
		return false
	var lk := siege.nearest_ladder(pos[j].z)
	return siege.ladder_up[lk] and absf(pos[j].z - siege.lay.ladder_z[lk]) < LADDER_MOUTH


func _ladder_pref(i: int) -> int:
	var sq := squad[i]
	if squad_role[sq] == Role.RAM:
		return -1
	var lk := squad_ladder[sq]
	return lk if lk >= 0 and lk < siege.lay.ladder_z.size() else -1


## 攻城戰的目標過濾：守方近戰不追出城外（城門破了才守門口）、不追梯子下半段的人；騎兵不上牆
func _siege_can_target(i: int, j: int) -> bool:
	var zj := siege.zone_of(lvl[j], pos[j].x)
	if utype[i] == UnitType.CAVALRY and (zj == SiegeMap.Zone.LADDER or (zj == SiegeMap.Zone.WALL and not siege.gate_broken)):
		return false            # 騎兵不爬梯子；城門破了之後可以進城、從坡道騎上牆
	if utype[i] == UnitType.ARCHER and team[i] != siege_attacker and lvl[i] == 1 and lvl[j] == 0 and zj == SiegeMap.Zone.OUT \
			and pos[i].x < siege.lay.wall_x1 and not siege.in_tower_top(pos[i]) and siege.bastion_shadow(pos[i].z, pos[j]):
		return false            # 牆頂弓兵被城門塔樓擋住，射不到（不要一直把箭插在塔樓上）
	if team[i] == siege_attacker or utype[i] == UnitType.ARCHER or sortie:
		return true
	if squad_role[squad[i]] == Role.YARD and zj != SiegeMap.Zone.IN:
		# 退守內院：不回頭追牆上的人，只還手貼身的
		var dx := pos[j].x - pos[i].x
		var dz := pos[j].z - pos[i].z
		return lvl[i] == lvl[j] and dx * dx + dz * dz < YARD_FIGHT * YARD_FIGHT
	if zj == SiegeMap.Zone.OUT:
		return false            # 守方近戰不出城（城門破了也是在門內列陣堵門）
	if zj == SiegeMap.Zone.LADDER:
		return pos[j].y > siege.wall_top() - 2.6
	return true


func _siege_can_target_player(i: int) -> bool:
	var zp := siege.zone_of_point(player.global_position)
	if utype[i] == UnitType.CAVALRY and (zp == SiegeMap.Zone.LADDER or (zp == SiegeMap.Zone.WALL and not siege.gate_broken)):
		return false
	if team[i] == siege_attacker or utype[i] == UnitType.ARCHER or sortie:
		return true
	if zp == SiegeMap.Zone.OUT:
		return false
	if zp == SiegeMap.Zone.LADDER:
		return player.global_position.y > siege.wall_top() - 2.6
	return true


## 0 = 直接對目標行動（走過去打／射箭）、1 = 目標在別層，走導航點、2 = 不理目標，回到隊形位置
func _siege_mode(i: int, tg: int, tp: Vector3) -> int:
	var p := pos[i]
	var dy := absf(tp.y - p.y)
	var hd := Vector2(tp.x - p.x, tp.z - p.z).length()
	var sq := squad[i]
	if squad_role[sq] == Role.RAM and not siege.gate_broken:
		# 推槌兵：只還手貼身的敵人，其餘時間顧著推槌
		return 0 if (dy < 1.7 and hd < 2.6) else 2
	var mz := siege.zone_of(lvl[i], p.x)
	var tz := _target_zone(tg)
	if lvl[i] == 2 and team[i] == siege_attacker and tz == SiegeMap.Zone.WALL and siege.belfry[siege.nearest_ladder(p.z)]:
		return 1                # 攻城塔裡：先衝過吊橋，上了牆頂再打
	var order := squad_order[sq]
	if team[i] != siege_attacker and not sortie:
		# 守方：目標已經退到城外或梯子下半段（上次選目標之後才移動過去，要等下次重新選目標才會換掉），
		# 不追，回自己的位置。以前會沿雲梯追下去，背對著梯下的攻方挨打
		if (tg >= 0 and not _siege_can_target(i, tg)) or (tg == TARGET_PLAYER and not _siege_can_target_player(i)):
			return 2
	if team[i] != siege_attacker and not sortie and tz == SiegeMap.Zone.LADDER and lvl[i] == 1:
		# 守方對付正在爬梯的攻方：站在梯頂往下打，不自己爬下梯子
		# （以前會走導航點爬下去，背對著梯下的攻方挨打）
		return 0
	if utype[i] == UnitType.ARCHER and (hd > ARCHER_MIN_RANGE or dy > 1.7):
		if hd <= archer_range(p.y - tp.y) and not _arc_walled(i):
			return 0
		if order == Order.CHARGE:
			return 0 if mz == tz else 1
		return 2
	if dy < (STALL_LADDER_DY if siege_stall and lvl[i] == 2 and tg >= 0 and lvl[tg] == 2 else 1.7):
		# 地面上隔著城牆（城門破了走城門；沒破就爬梯上牆再走坡道下去）。2026-12-14：以前城門沒破時直接走過去，
		# 撞在牆面上站到時間到（攻方騎兵下馬後目標是城內的守方騎兵時看得到）
		if lvl[i] == 0 and siege.crosses_wall(p, tp):
			return 1
		# 高度差不大但在不同層（例如敵人站在坡道下半段、梯子下半段）：不在攻擊距離內就要走導航點
		# （以前直接走過去，會撞上坡道側面卡住，看起來像在樓梯下發呆）
		var tl := 0
		if tg >= 0:
			tl = lvl[tg]
		else:
			var zp := siege.zone_of_point(player.global_position)
			tl = 1 if zp == SiegeMap.Zone.WALL else (2 if zp == SiegeMap.Zone.LADDER else 0)
		if (tl != lvl[i] or (tl == 1 and siege.tower_split(p, tp))) and hd > _l_reach[lo[i]] + 0.6:
			return 1
		if siege.lay.nav_fix and tl == 1 and (lvl[i] == 2 and siege.strike_blocked(p, tp) \
				or lvl[i] == 1 and hd > _l_reach[lo[i]] and siege.tower_detour(p, tp) != tp):
			return 1            # 梯上被城垛擋住打不到 → 再往上爬；牆頂上隔著塔樓 → 走走道繞過去
		return 0
	if order != Order.CHARGE and squad_role[sq] != Role.NORMAL and hd > engage_radius:
		return 2
	return 1


## 衝鋒但附近沒有可打的敵人時要去哪裡：攻方 → 指定雲梯的梯頂（城門破了就進城）；守方 → 原位
func _siege_objective(i: int) -> Vector3:
	var sq := squad[i]
	if squad_team[sq] == siege_attacker:
		if siege.gate_broken or siege.zone_of(lvl[i], pos[i].x) == SiegeMap.Zone.WALL:
			_obj_zone = SiegeMap.Zone.IN
			return Vector3(siege.lay.inner_x, 0, clampf(pos[i].z, siege.lay.gate_z - siege.lay.inner_half, siege.lay.gate_z + siege.lay.inner_half))
		var lk := _ladder_pref(i)
		if lk < 0:
			lk = siege.nearest_ladder(pos[i].z)
		_obj_zone = SiegeMap.Zone.WALL
		return Vector3(siege.lay.walk_x0 + 1.4, 0, siege.lay.ladder_z[lk])
	_obj_zone = squad_zone[sq]
	return slot_position(sq, slot[i])


## 在牆頂集結：同陣營小隊沿走道南北排開
func _wall_rally(s: int, at: Vector3) -> Vector3:
	var idx := 0
	var total := 0
	for o in squad_count:
		if squad_team[o] == squad_team[s]:
			if o < s:
				idx += 1
			total += 1
	return Vector3(siege.lay.walk_x0 + 0.8, 0, at.z + (idx - (total - 1) * 0.5) * 7.5)


## 攻城戰開局：攻方 n_att 人在城外西側，守方 n_def 人在牆上與城內
## armies：[攻方列, 守方列]（戰鬥設定選單的攻城戰，每列 {unit, loadout, count}）；空 = 原本固定的 n_att／n_def 人與預設兵種
func spawn_siege(attacker: int, n_att := 400, n_def := 200, armies: Array = []) -> void:
	if armies.size() == 2:
		_spawn_siege_armies(attacker, armies)
		return
	_clear()
	_reset_arrows()
	siege_attacker = attacker
	siege.reset()
	var defender := 1 - attacker
	var fwd_a := Vector3(1, 0, 0)
	var fwd_d := Vector3(-1, 0, 0)
	var ladders: Array = siege.lay.ladder_z
	# ---- 攻方 ----
	var n_sq := int(ceil(float(n_att) / squad_size))
	var n_arc := roundi(n_sq * 0.20)
	var n_cav := roundi(n_sq * 0.10)
	var n_ram := 2
	var n_lad := n_sq - n_arc - n_cav - n_ram
	var remaining := n_att
	var plan: Array = []          # [type, anchor, role, ladder/offset, order, zone]
	for k in n_ram:
		plan.append([UnitType.INFANTRY, siege.ram_pos, Role.RAM, k * 10, Order.CHARGE, SiegeMap.Zone.OUT])
	for k in n_lad:
		var lk := k % ladders.size()
		var j := k / ladders.size()
		var col := j % 2
		var row := j / 2
		var lz: float = ladders[lk]
		plan.append([UnitType.INFANTRY, Vector3(siege.lay.att_ladder_x - row * 5.5, 0, lz + (col - 0.5) * 7.5), Role.NORMAL, lk, Order.HOLD, SiegeMap.Zone.OUT])
	var arc_z := siege.lay.att_archer_z
	for k in n_arc:
		var az: float = arc_z[k % arc_z.size()] + (k / arc_z.size()) * 3.0
		plan.append([UnitType.ARCHER, Vector3(siege.lay.att_archer_x - (k / arc_z.size()) * 4.0, 0, az), Role.NORMAL, -1, Order.HOLD, SiegeMap.Zone.OUT])
	var cav_z := siege.lay.att_cavalry_z
	for k in n_cav:
		plan.append([UnitType.CAVALRY, Vector3(siege.lay.att_cavalry_x, 0, cav_z[k % cav_z.size()]), Role.RESERVE, -1, Order.HOLD, SiegeMap.Zone.OUT])
	for e in plan:
		var sq := _add_squad(attacker, e[1], fwd_a, e[0])
		squad_role[sq] = e[2]
		squad_ladder[sq] = e[3]
		squad_order[sq] = e[4]
		squad_zone[sq] = e[5]
		var members := mini(squad_size, remaining)
		remaining -= members
		for m in members:
			_add_soldier(attacker, sq, m)
	# ---- 守方 ----
	n_sq = int(ceil(float(n_def) / squad_size))
	n_arc = roundi(n_sq * 0.35)
	var n_inf := n_sq - n_arc
	remaining = n_def
	plan.clear()
	var wall_x := siege.lay.walk_x0 + 0.7
	for k in n_arc:
		plan.append([UnitType.ARCHER, siege.lay.archer_spot(k), Role.WALLGUARD, -1, SiegeMap.Zone.WALL])
	var placed := 0
	for lz in ladders:
		for s in [-1.0, 1.0]:
			if placed < n_inf:
				plan.append([UnitType.SWORDSMAN, Vector3(wall_x + 0.4, 0, lz + s * 3.6), Role.WALLGUARD, -1, SiegeMap.Zone.WALL])
				placed += 1
	for s in [-1.0, 1.0]:
		if placed < n_inf:
			plan.append([UnitType.SWORDSMAN, Vector3(siege.lay.gate_guard.x, 0, siege.lay.gate_z + s * siege.lay.gate_guard.y), Role.GATE, -1, SiegeMap.Zone.IN])
			placed += 1
	var r_i := 0
	while placed < n_inf:
		plan.append([UnitType.SWORDSMAN, siege.lay.reserve_spot(r_i), Role.RESERVE, -1, SiegeMap.Zone.IN])
		placed += 1
		r_i += 1
	for e in plan:
		var sq := _add_squad(defender, e[1], _siege_spot_fwd(e[1], fwd_d), e[0])
		_siege_tower_form(sq)
		squad_role[sq] = e[2]
		squad_ladder[sq] = e[3]
		squad_order[sq] = Order.HOLD
		squad_zone[sq] = e[4]
		var members := mini(squad_size, remaining)
		remaining -= members
		for m in members:
			_add_soldier(defender, sq, m)
	_cav_on_foot()
	_siege_start_counts = PackedInt32Array([alive_count[0], alive_count[1]])
	_siege_ladders_init()
	_siege_def_ammo()
	if OS.get_cmdline_user_args().has("--siege-mopup"):
		_siege_mopup_setup()
	if renderer:
		renderer.setup(self)


## 攻城戰用選單的編成（2026-12-13）：位置、任務、命令跟 spawn_siege 的固定佈陣同一套，只是小隊的兵種與人數照編成。
## 攻方：步兵小隊前 2 隊推攻城槌、其餘依序分到三道雲梯；弓兵在後排；騎兵當預備隊。
## 守方：弓兵上牆；步兵先守雲梯口（每道 2 隊），再守城門 2 隊，其餘是城內預備隊；騎兵也是城內預備隊。
## 步兵小隊在守方照舊用劍盾兵類型（SWORDSMAN），攻方用步兵類型；武器配置照編成。
func _spawn_siege_armies(attacker: int, armies: Array) -> void:
	_clear()
	_reset_arrows()
	siege_attacker = attacker
	siege.reset()
	var defender := 1 - attacker
	var fwd_a := Vector3(1, 0, 0)
	var fwd_d := Vector3(-1, 0, 0)
	var ladders: Array = siege.lay.ladder_z
	var ga := _siege_groups(armies[0])
	var gd := _siege_groups(armies[1])
	# ---- 攻方 ----
	var plan: Array = []          # [type, anchor, role, ladder/offset, order, zone, loadout, 人數]
	var inf: Array = ga[0]
	# 攻方沒有步兵（蒼原遊牧這種純騎兵部落，2026-12-24 Leo）：下馬的騎兵照步兵的位置推攻城槌、扛雲梯，拿近戰武器打
	var ha := _siege_horse_archers(ga)      # 騎射手下馬拿弓，跟弓兵站一起
	var on_foot: bool = inf.is_empty() and not (ga[2].is_empty() and ha.is_empty())
	var foot_ut: int = UnitType.CAVALRY if on_foot else UnitType.INFANTRY
	if on_foot:
		inf = ga[2]
		ga[2] = []
		while inf.size() < ceili((inf.size() + ha.size()) * 0.5):
			inf.append(ha.pop_front())      # 近戰的不到一半：前面（低階）的騎射手也拿近戰武器補上
	for k in inf.size():
		if k < 2:
			plan.append([foot_ut, siege.ram_pos, Role.RAM, k * 10, Order.CHARGE, SiegeMap.Zone.OUT, inf[k][0], inf[k][1]])
			continue
		var kk := k - 2
		var lk := kk % ladders.size()
		var j := kk / ladders.size()
		var col := j % 2
		var row := j / 2
		var lz: float = ladders[lk]
		plan.append([foot_ut, Vector3(siege.lay.att_ladder_x - row * 5.5, 0, lz + (col - 0.5) * 7.5), Role.NORMAL, lk, Order.HOLD, SiegeMap.Zone.OUT, inf[k][0], inf[k][1]])
	var arc_z := siege.lay.att_archer_z
	var arc: Array = ga[1] + ha
	for k in arc.size():
		var az: float = arc_z[k % arc_z.size()] + (k / arc_z.size()) * 3.0
		plan.append([UnitType.CAVALRY if arc[k].size() > 2 else UnitType.ARCHER, Vector3(siege.lay.att_archer_x - (k / arc_z.size()) * 4.0, 0, az), Role.NORMAL, -1, Order.HOLD, SiegeMap.Zone.OUT, arc[k][0], arc[k][1]])
	var cav_z := siege.lay.att_cavalry_z
	var cav := _siege_archers_first(ga[2])
	for k in cav.size():
		if cav[k].size() > 2:                # 配弓弩的：排在弓兵後面，射完再加入（_siege_shooting）
			var n: int = arc.size() + k
			plan.append([UnitType.CAVALRY, Vector3(siege.lay.att_archer_x - (n / arc_z.size()) * 4.0, 0, arc_z[n % arc_z.size()] + (n / arc_z.size()) * 3.0),
				Role.RESERVE, -1, Order.HOLD, SiegeMap.Zone.OUT, cav[k][0], cav[k][1]])
			continue
		plan.append([UnitType.CAVALRY, Vector3(siege.lay.att_cavalry_x - (k / cav_z.size()) * 6.0, 0, cav_z[k % cav_z.size()]), Role.RESERVE, -1, Order.HOLD, SiegeMap.Zone.OUT, cav[k][0], cav[k][1]])
	if not _player_leads(attacker):          # 玩家帶的攻方由玩家自己下令
		_siege_inf_hold(plan)
	_siege_place(attacker, fwd_a, plan)
	# ---- 守方 ----
	plan.clear()
	var wall_x := siege.lay.walk_x0 + 0.7
	arc = _siege_gate_first(gd[1] + _siege_horse_archers(gd))
	for k in arc.size():
		plan.append([UnitType.CAVALRY if arc[k].size() > 2 else UnitType.ARCHER, siege.lay.archer_spot(k), Role.WALLGUARD, -1, Order.HOLD, SiegeMap.Zone.WALL, arc[k][0], arc[k][1]])
	inf = gd[0]
	var spots: Array = []         # [anchor, role, zone]
	for lz in ladders:
		for sgn in [-1.0, 1.0]:
			spots.append([Vector3(wall_x + 0.4, 0, lz + sgn * 3.6), Role.WALLGUARD, SiegeMap.Zone.WALL])
	for sgn in [-1.0, 1.0]:
		spots.append([Vector3(siege.lay.gate_guard.x, 0, siege.lay.gate_z + sgn * siege.lay.gate_guard.y), Role.GATE, SiegeMap.Zone.IN])
	var r_i := 0
	for k in inf.size():
		var sp: Array
		if k < spots.size():
			sp = spots[k]
		else:
			sp = [siege.lay.reserve_spot(r_i), Role.RESERVE, SiegeMap.Zone.IN]
			r_i += 1
		plan.append([UnitType.SWORDSMAN, sp[0], sp[1], -1, Order.HOLD, sp[2], inf[k][0], inf[k][1]])
	cav = _siege_archers_first(gd[2])
	for k in cav.size():
		var n: int = arc.size() + k
		if cav[k].size() > 2 and n < siege.lay.def_archers.size():      # 配弓弩的：牆上還有空的弓兵位置就上牆射
			plan.append([UnitType.CAVALRY, siege.lay.archer_spot(n), Role.WALLGUARD, -1, Order.HOLD, SiegeMap.Zone.WALL, cav[k][0], cav[k][1]])
			continue
		plan.append([UnitType.CAVALRY, siege.lay.reserve_spot(r_i), Role.RESERVE, -1, Order.HOLD, SiegeMap.Zone.IN, cav[k][0], cav[k][1]])
		r_i += 1
	_siege_place(defender, fwd_d, plan)
	_cav_on_foot()
	_siege_start_counts = PackedInt32Array([alive_count[0], alive_count[1]])
	_siege_ladders_init()
	_siege_def_ammo()
	_start_weapon_sets()
	if renderer:
		renderer.setup(self)


## 攻守城騎兵一律下馬（2026-12-28 Leo）：雙方所有騎兵（含騎射手）開場就下馬步戰，到這場打完都不上馬，城門破了、出城追擊、街道戰也一樣。
## 只管士兵，玩家自己照樣可以騎馬。
## 小隊從此是步兵隊；原本是騎兵的看 _sq_cav_lo。騎射手拿步弓，小隊是弓兵隊、指揮時也算弓兵；排在推槌、爬梯位置的不拿弓
func _cav_on_foot() -> void:
	for sq in squad_count:
		if squad_type[sq] != UnitType.CAVALRY:
			continue
		squad_dismount(sq, false, siege == null or (squad_role[sq] != Role.RAM and squad_ladder[sq] < 0))
		if squad_type[sq] == UnitType.ARCHER:
			_sq_cav_lo.erase(sq)
		for i in count:
			if squad[i] != sq:
				continue
			var p := slot_position(sq, slot[i])      # 下馬後隊形間距變小，直接站到步兵的位置
			p.y = _floor_y(lvl[i], p)
			pos[i] = p
			prev_pos[i] = p
			stun[i] = 0.0


## 塔頂小隊面向城門（隊形橫向沿 x 排在塔頂上），其他照原本的朝向
func _siege_spot_fwd(anchor: Vector3, fwd: Vector3) -> Vector3:
	return Vector3(0, 0, -signf(anchor.z - siege.lay.gate_z)) if siege.in_tower_top(anchor) else fwd


func _siege_tower_form(sq: int) -> void:
	if siege.in_tower_top(squad_anchor[sq]):
		squad_form[sq] = Form.TIGHT


## 守方遠程小隊排序：弓弩兵先（第一隊站城門正上方），投矛兵排後面（守梯子）。
## 攻城槌要撞 2 分鐘左右，城門上方要能一直射：投矛一人只有 5 支、幾輪就丟完，弓弩 25～60 支。
## 量測（2026-12-16）：投矛兵站城門上方，D 國守城城門 8/8 被破、推槌兵每場只死約 7 人；改成弓兵站城門上方見 PR 說明
func _siege_gate_first(arc: Array) -> Array:
	var jav: Array = []
	var rest: Array = []
	for g in arc:
		if str(UnitDefs.get_def(int(g[0])).get("proj", "")) == "javelin":
			jav.append(g)
		else:
			rest.append(g)
	return rest + jav


## 把騎射手的小隊從騎兵清單拿出來：[配置, 人數, true]（true = 生成時是騎兵，_cav_on_foot 再下馬拿弓步戰）
func _siege_horse_archers(groups: Array) -> Array:
	var out: Array = []
	var rest: Array = []
	for g in groups[2]:
		if _l_foot_bow[int(g[0])] >= 0:
			out.append([g[0], g[1], true])
		else:
			rest.append(g)
	groups[2] = rest
	return out


## 騎兵清單裡另外配弓弩的（鴻翼驍騎、鐵岩騎士）排前面，標成 [配置, 人數, true]
func _siege_archers_first(cav: Array) -> Array:
	var bows: Array = []
	var rest: Array = []
	for g in cav:
		if int(UnitDefs.get_def(_l_dismount[int(g[0])])["ws_bow"]) >= 0:
			bows.append([g[0], g[1], true])
		else:
			rest.append(g)
	return bows + rest


## 攻方配弓弩的下馬騎兵隊還在射（2026-12-28 Leo：先射完箭再加入戰局）：還有一成以上的人有箭，而且開始攻城不到 SHOOT_MAX 秒
const SHOOT_MAX := 180.0
func _siege_shooting(s: int) -> bool:
	if weapon_sets == null or battle_time > siege_start_delay + SHOOT_MAX:
		return false
	var n := 0
	for i in count:
		if squad[i] == s and state[i] != State.DEAD and weapon_sets.has_arrows(i):
			n += 1
	return n > squad_alive[s] * 0.1


## 攻方電腦：步兵多的國家留幾成爬梯步兵在城外當預備隊（國家檔的 siege_hold，2026-12-28 斯卡德海姆），護甲重的先留。
## 城門破了衝進去，之前只補推槌的人手（_siege_ram_fill），不爬梯。別國靠下馬的騎兵當預備隊，沒寫 = 全部爬梯
const HOLD_BACK := 14.0            # 站在爬梯步兵後面幾公尺
func _siege_inf_hold(plan: Array) -> void:
	var by := {}                       # 比例 → 這個比例的小隊（照兵種原屬國家）
	for e in plan:
		if e[0] == UnitType.INFANTRY and e[2] == Role.NORMAL:
			var share := GameConfig.siege_inf_hold
			if share < 0.0:
				share = float(TroopTree.faction(str(UnitDefs.get_def(int(e[6]))["faction"])).get("siege_hold", 0.0))
			if share > 0.0:
				if not by.has(share):
					by[share] = []
				by[share].append(e)
	for share in by:
		var sq: Array = by[share]
		var total := 0
		for e in sq:
			total += int(e[7])
		sq.sort_custom(func(a: Array, b: Array) -> bool: return _l_armor[a[6]] < _l_armor[b[6]])
		var held := 0
		for e in sq:
			if held + int(e[7]) * 0.5 > total * float(share):
				break
			held += int(e[7])
			e[1] -= Vector3(HOLD_BACK, 0, 0)
			e[2] = Role.RESERVE
			e[3] = -1


## 編成 → [步兵, 弓兵, 騎兵] 的小隊清單，每項 [配置, 人數]（每隊最多 squad_size 人）
func _siege_groups(rows: Array) -> Array:
	var groups := [[], [], []]
	for r in rows:
		var n := int(r["count"])
		var u := clampi(int(r["unit"]), 0, 2)
		var l := UnitDefs.resolve(str(r["loadout"]), u)
		if BattleElephants.is_elephant_lo(l):
			continue          # 戰象不參加攻城戰（城門、坡道、雲梯都過不去）
		while n > 0:
			var m := mini(n, squad_size)
			groups[u].append([l, m])
			n -= m
	return groups


func _siege_place(t: int, fwd: Vector3, plan: Array) -> void:
	for e in plan:
		var sq := _add_squad(t, e[1], _siege_spot_fwd(e[1], fwd), e[0], e[6])
		_siege_tower_form(sq)
		squad_role[sq] = e[2]
		squad_ladder[sq] = e[3]
		squad_order[sq] = e[4]
		squad_zone[sq] = e[5]
		for m in int(e[7]):
			_add_soldier(t, sq, m)


## 開發測試（--siege-mopup）：直接跳到「城門已破、城內守軍已清光、只剩牆上守軍」的收尾階段，
## 攻方步兵與下馬的騎兵放在城內，檢查他們會不會走坡道上牆把牆上的守軍清掉。
func _siege_mopup_setup() -> void:
	siege.break_gate()
	for lk in siege.lay.ladder_z.size():
		siege.set_ladder(lk, true, siege.lay.ladder_z[lk], Vector3.ZERO)
	siege_started = true
	var k := 0
	for i in count:
		var z := siege.zone_of(lvl[i], pos[i].x)
		if team[i] != siege_attacker and z == SiegeMap.Zone.IN:
			_kill(i)
		elif team[i] == siege_attacker and (utype[i] == UnitType.INFANTRY or utype[i] == UnitType.CAVALRY) and squad_role[squad[i]] != Role.RAM and k < 120:
			var p := Vector3(26.0 + (k % 10) * 1.6, 0, -30.0 + (k / 10) * 5.0)
			p.y = _floor_y(0, p)
			pos[i] = p
			prev_pos[i] = p
			k += 1
	_on_gate_broken()
	for s in squad_count:
		if squad_team[s] == siege_attacker:
			squad_order[s] = Order.CHARGE
			squad_role[s] = Role.NORMAL


## 攻城槌：數槌旁的推槌兵、推進、撞門
func _siege_step(delta: float) -> void:
	_siege_ladders_step(delta)
	for c in siege.catapults:
		c.step(delta, self)
	siege.rocks.step(delta, self)
	var crew := 0
	var rp := siege.ram_pos
	for i in count:
		if state[i] != State.DEAD and lvl[i] == 0 and squad_role[squad[i]] == Role.RAM:
			var dx := pos[i].x - rp.x
			var dz := pos[i].z - rp.z
			if dx * dx + dz * dz < 10.0:
				crew += 1
	if GameConfig.death_stats:
		if siege.ram_at_gate and ds_ram[4] < 0.0:
			ds_ram[4] = snappedf(battle_time, 0.1)
		if siege_started and crew == 0 and ds_ram[5] < 0.0 and not siege.gate_broken:
			var any := false
			for i in count:
				if state[i] != State.DEAD and squad_role[squad[i]] == Role.RAM:
					any = true
					break
			if not any:
				ds_ram[5] = snappedf(battle_time, 0.1)
	if siege.step_ram(delta, crew, siege_started):
		if GameConfig.death_stats:
			ds_ram[3] += 1
			if siege.gate_broken:
				ds_ram[6] = snappedf(battle_time, 0.1)
		gate_struck.emit(siege.gate_point() + Vector3(0, 2.0, 0), siege.gate_broken)
		if siege.gate_broken:
			_on_gate_broken()


## 攻城塔開局停在推塔小隊第一排前面幾公尺
const BELFRY_AHEAD := 4.5


## 這個點 r 公尺內的攻方步兵（推塔、填護城河的人手；推槌兵不算）
func _siege_crew(at: Vector3, r: float) -> int:
	var n := 0
	for i in count:
		if state[i] == State.DEAD or team[i] != siege_attacker or lvl[i] != 0 or stun[i] > 0.0 or squad_role[squad[i]] == Role.RAM \
				or (utype[i] != UnitType.INFANTRY and utype[i] != UnitType.SWORDSMAN):
			continue
		var dx := pos[i].x - at.x
		var dz := pos[i].z - at.z
		if dx * dx + dz * dz < r * r:
			n += 1
	return n


func _belfry_step(lk: int, delta: float) -> void:
	if siege.step_belfry(lk, delta, _siege_crew(siege.belfry_back(lk), SiegeMap.BELFRY_CREW_R) if siege_started else 0):
		siege_event.emit("攻城塔靠上城牆，放下吊橋")


## 雲梯開局：平放在被派到這道梯子的第一排攻方步兵中間（--no-ladder-carry 或沒有人派到這道梯：開局就架好）
func _siege_ladders_init() -> void:
	for lk in siege.lay.ladder_z.size():
		var lz: float = siege.lay.ladder_z[lk]
		var best := Vector3.ZERO
		var found := false
		for s in squad_count:
			if squad_team[s] == siege_attacker and squad_ladder[s] == lk and squad_role[s] == Role.NORMAL \
					and (squad_type[s] == UnitType.INFANTRY or squad_type[s] == UnitType.SWORDSMAN):
				if not found or squad_anchor[s].x > best.x:
					best = squad_anchor[s]
					found = true
		if found and GameConfig.ladder_carry and siege.belfry[lk]:
			siege.set_ladder(lk, false, lz, Vector3(best.x + BELFRY_AHEAD, 0, lz))
		elif found and GameConfig.ladder_carry:
			siege.set_ladder(lk, false, lz, Vector3(best.x, 0, lz))
		else:
			siege.set_ladder(lk, true, lz, Vector3.ZERO)


## 雲梯每步更新（GDScript 才有；C++ 只讀結果）：梯子附近的攻方步兵算扛梯的人，梯子跟著他們的中心走；
## 到梯腳後旁邊一直有人就逐漸架起來，架好才能爬
func _siege_ladders_step(delta: float) -> void:
	var foot_x := siege.lay.ladder_foot_x()
	var r2 := SiegeMap.LADDER_CARRY_R * SiegeMap.LADDER_CARRY_R
	if player != null:
		siege.belfry_look_inside(player.global_position)
	for lk in siege.lay.ladder_z.size():
		if siege.moat_closed(lk) and siege_started and siege.step_moat(lk, delta, _siege_crew(Vector3(siege.moat_x.x - SiegeMap.MOAT_WAIT, 0, siege.lay.ladder_z[lk]), SiegeMap.MOAT_CREW_R)):
			siege_event.emit(Lang.t("護城河填出第 {n} 條路", {"n": lk + 1}))
		if siege.ladder_up[lk]:
			continue
		if siege.belfry[lk]:
			_belfry_step(lk, delta)
			continue
		var lz: float = siege.lay.ladder_z[lk]
		var lp: Vector3 = siege.ladder_pos[lk]
		var n := 0
		var sx := 0.0
		var sz := 0.0
		for i in count:
			if state[i] == State.DEAD or team[i] != siege_attacker or lvl[i] != 0 or stun[i] > 0.0:
				continue
			if utype[i] != UnitType.INFANTRY and utype[i] != UnitType.SWORDSMAN:
				continue
			if squad_role[squad[i]] == Role.RAM:
				continue
			var dx := pos[i].x - lp.x
			var dz := pos[i].z - lp.z
			if dx * dx + dz * dz < r2:
				n += 1
				sx += pos[i].x
				sz += pos[i].z
		var carried := n >= SiegeMap.LADDER_CARRY_MIN
		if carried and siege.ladder_raise[lk] <= 0.0:
			# 跟著扛梯的人走（z 收向梯子那一線，不被旁邊經過的人拉歪）；不會扛過梯腳
			lp = Vector3(minf(sx / n, foot_x), 0, lz + clampf(sz / n - lz, -2.0, 2.0))
			siege.ladder_pos[lk] = lp
		var at_foot := lp.x >= foot_x - SiegeMap.LADDER_AT_FOOT and absf(lp.z - lz) < 3.0
		if carried and (at_foot or siege.ladder_raise[lk] > 0.0):
			siege.ladder_raise[lk] = minf(siege.ladder_raise[lk] + delta / SiegeMap.LADDER_RAISE_T, 1.0)
			if siege.ladder_raise[lk] >= 1.0:
				siege.ladder_up[lk] = true
				siege_event.emit(Lang.t("第 {n} 道雲梯架起來了", {"n": lk + 1}))
		siege.ladder_carried[lk] = carried
		siege.update_ladder_visual(lk)


func _on_gate_broken() -> void:
	if _gate_event_done:
		return
	_gate_event_done = true
	siege_event.emit("城門被攻破！")
	for s in squad_count:
		if squad_team[s] == siege_attacker:
			if squad_role[s] == Role.RAM or squad_role[s] == Role.RESERVE:
				if squad_role[s] == Role.RAM:
					_ram_release(s)
				squad_role[s] = Role.NORMAL
				squad_order[s] = Order.CHARGE
				squad_ladder[s] = -1
	# 守方：城門守衛和還沒派上牆的預備隊在門洞後面列陣堵門（不出城）
	var gate_slots := siege.lay.gate_block
	var g := 0
	for s in squad_count:
		if squad_team[s] != siege_attacker and squad_alive[s] > 0 and squad_order[s] == Order.HOLD \
				and (squad_role[s] == Role.GATE or squad_role[s] == Role.RESERVE):
			var gs: Vector2 = gate_slots[mini(g, gate_slots.size() - 1)]
			squad_role[s] = Role.GATE
			squad_zone[s] = SiegeMap.Zone.IN
			squad_anchor[s] = Vector3(gs.x, 0, siege.lay.gate_z + gs.y)
			squad_facing[s] = Vector3(-1, 0, 0)
			g += 1


## 推槌的人手（2026-12-24 Leo：騎兵要下馬推槌）：
## 1. 前排有人倒下，後排的推槌兵往前補（攻城槌旁只有前 RAM_SLOTS 個位置算在推，以前後排一直站在槌後面，剩 4 個人卻推不動）
## 2. 推槌的剩不到 RAM_CREW_FULL 人（槌會變慢）：叫一隊預備隊（下馬的騎兵）去推，其他的在城外等城門破了衝進城
## 3. 沒有預備隊可以補、剩的人又推不動（不到 2 人）：改去爬梯
const RAM_SLOTS := 12


## 推槌隊改回一般隊：squad_ladder 不再是推槌位置的偏移，槽位重新從 0 排（推槌時跨隊排位置，會留空號）
func _ram_release(s: int) -> void:
	squad_role[s] = Role.NORMAL
	squad_ladder[s] = -1
	var k := 0
	for i in count:
		if squad[i] == s and state[i] != State.DEAD:
			slot[i] = k
			k += 1


func _siege_ram_fill(att: int) -> void:
	if siege.gate_broken:
		return
	# 推槌的位置跨隊一起排：把每隊的偏移（0／10）併進槽位編號
	var men: Array[int] = []
	for i in count:
		if state[i] != State.DEAD and squad_role[squad[i]] == Role.RAM:
			slot[i] += maxi(squad_ladder[squad[i]], 0)
			men.append(i)
	for s in squad_count:
		if squad_role[s] == Role.RAM:
			squad_ladder[s] = 0
	if siege_started and men.size() < SiegeMap.RAM_CREW_FULL:
		var fill := -1
		for s in squad_count:
			if squad_team[s] != att or squad_role[s] != Role.RESERVE or squad_order[s] != Order.HOLD or squad_alive[s] == 0:
				continue
			if not _siege_shooting(s):
				fill = s
				break
			if fill < 0:
				fill = s                 # 都還在射箭：只好叫第一隊去推
		if fill >= 0:
			var s := fill
			squad_role[s] = Role.RAM
			squad_order[s] = Order.CHARGE
			squad_ladder[s] = 0
			for i in count:
				if squad[i] == s and state[i] != State.DEAD:
					slot[i] = count      # 還沒有位置，下面排
					men.append(i)
			siege_event.emit("攻方預備隊上前推攻城槌")
	if siege_started and men.size() < 2:
		for i in men:
			_ram_release(squad[i])
		return
	# 站在後面的往前補到最前面的空位
	var used := {}
	for i in men:
		used[slot[i]] = true
	var free := 0
	for i in men:
		if slot[i] < RAM_SLOTS:
			continue
		while used.has(free):
			free += 1
		if free < RAM_SLOTS or slot[i] >= count:
			used[free] = true
			slot[i] = free


## 這一方是不是由玩家帶（在場、沒倒下）。攻城測試場選觀戰時場上仍有一個站著不動的玩家角色，不算
func _player_leads(t: int) -> bool:
	return player != null and not player.dead and player.team == t and (GameConfig.setup == null or GameConfig.setup.player_side >= 0)


## 下馬的騎兵（預備隊）派幾成去爬梯，其他的在城外等，補推槌的人手、城門破了衝進城。護甲重的先去。
## 還在射箭的等射完才輪到，所以攻城開始後每次思考都叫一次；_climb_n 是 [預備隊總人數, 已經派去的人數]
var _climb_n := Vector2i.ZERO
func _siege_cav_climb(att: int) -> void:
	var cav: Array[int] = []
	var total := 0
	for s in squad_count:
		if squad_team[s] == att and squad_role[s] == Role.RESERVE and squad_order[s] == Order.HOLD and squad_alive[s] > 0 and _sq_cav_lo.has(s):
			if _climb_n.x == 0:
				total += squad_alive[s]
			if not _siege_shooting(s):
				cav.append(s)
	if _climb_n.x == 0:
		_climb_n = Vector2i(maxi(total, 1), 0)
	cav.sort_custom(func(a: int, b: int) -> bool:
		var aa := _l_armor[squad_lo[a]]
		var ab := _l_armor[squad_lo[b]]
		return a < b if aa == ab else aa < ab)
	var men := PackedInt32Array()          # 每道雲梯已經派了幾人
	men.resize(siege.lay.ladder_z.size())
	for s in squad_count:
		if squad_team[s] == att and squad_role[s] == Role.NORMAL and squad_ladder[s] >= 0:
			men[squad_ladder[s]] += squad_alive[s]
	var done := 0
	for s in cav:
		if _climb_n.y + done + squad_alive[s] * 0.5 > _climb_n.x * GameConfig.siege_cav_climb:
			break
		done += squad_alive[s]
		var lk := men.find(Array(men).min())
		men[lk] += squad_alive[s]
		squad_role[s] = Role.NORMAL
		squad_order[s] = Order.CHARGE
		squad_ladder[s] = lk
	_climb_n.y += done
	if done > 0:
		siege_event.emit("攻方預備隊也上去爬梯")


## 退守內院（SiegeLayout.yard，2026-12-24 A 國城堡守城戰）：攻方在牆頂與城內的人數 ≥ YARD_MIN，而且不少於還在牆上的守軍 × YARD_RATIO
## → 守方小隊離開城牆，到內院列陣。玩家下過命令的小隊（Role.NORMAL）照玩家的，不退
const YARD_MIN := 10
const YARD_RATIO := 0.35
const YARD_FIGHT := 2.5       # 往內院退的路上，只還手這麼近的敵人
var _yard_done := false


func _siege_yard_check(att: int) -> void:
	if _yard_done or siege.lay.yard.is_empty() or sortie:
		return
	var foes := 0
	var mine := 0
	for i in count:
		if state[i] == State.DEAD or lvl[i] == 2:
			continue
		if team[i] == att:
			foes += int(siege.zone_of(lvl[i], pos[i].x) != SiegeMap.Zone.OUT)
		elif lvl[i] == 1:
			mine += 1
	if foes < YARD_MIN or foes < mine * YARD_RATIO:
		return
	_yard_done = true
	siege_event.emit("城牆失守，守軍退守內院！")
	var k := 0
	for s in squad_count:
		if squad_team[s] == att or squad_alive[s] == 0 or squad_order[s] != Order.HOLD or squad_role[s] == Role.NORMAL:
			continue
		var y: Vector2 = siege.lay.yard[k % siege.lay.yard.size()]
		squad_role[s] = Role.YARD
		squad_zone[s] = SiegeMap.Zone.IN
		squad_anchor[s] = Vector3(y.x + (k / siege.lay.yard.size()) * 3.0, 0, siege.lay.gate_z + y.y)
		squad_facing[s] = Vector3(-1, 0, 0)
		k += 1


## 兩段式的城鎮（SiegeLayout.streets）：攻方在牆頂與城內的人夠多，而且穩住 BREACH_TIME 秒 → 城牆失守，守軍退進街道，第一段結束
const BREACH_MIN := 15
const BREACH_RATIO := 0.6         # 至少是守方剩餘人數的幾倍
const BREACH_TIME := 5.0
var walls_gone := false
var _breach_t := 0.0


func _siege_breach_check(att: int, dt: float) -> void:
	if walls_gone or winner != -1 or not siege.lay.streets or sortie:
		return
	var foes := 0
	for i in count:
		if state[i] != State.DEAD and team[i] == att and lvl[i] != 2 and siege.zone_of(lvl[i], pos[i].x) != SiegeMap.Zone.OUT:
			foes += 1
	if foes >= BREACH_MIN and foes >= alive_count[1 - att] * BREACH_RATIO:
		_breach_t += dt
		if _breach_t >= BREACH_TIME:
			abandon_walls(false)
	else:
		_breach_t = 0.0


## 第一段結束：城牆丟了，或守方玩家自己決定撤進街道（保留兵力）
func abandon_walls(retreated := true) -> void:
	if walls_gone or winner != -1 or siege == null or not siege.lay.streets or alive_count[1 - siege_attacker] == 0:
		return
	walls_gone = true
	siege_event.emit("守軍放棄城牆，退進街道！" if retreated else "城牆失守，守軍退進街道！")
	wall_lost.emit(retreated)


## 梯口優先站步兵（2026-12-28 Leo）：離雲梯 MOUTH_R 內的守方步兵還有 MOUTH_INF 人，就不叫下馬的騎兵上去擠
const MOUTH_R := 8.0
const MOUTH_INF := 10


## 雙方指揮官（攻城戰版）
func _siege_army_tick(delta: float) -> void:
	_army_timer -= delta
	if _army_timer > 0.0:
		return
	_army_timer = army_think
	var att := siege_attacker
	var dfd := 1 - att
	if not siege_started and battle_time >= siege_start_delay:
		siege_started = true
		for s in squad_count:
			if squad_team[s] == att and squad_type[s] == UnitType.INFANTRY and squad_role[s] != Role.RESERVE:
				squad_order[s] = Order.CHARGE
		siege_event.emit("攻城開始！")
	if siege_started and not siege.gate_broken and not _player_leads(att):
		_siege_cav_climb(att)          # 玩家帶的攻方由玩家自己下令
	if siege.gate_broken:
		_on_gate_broken()
	_siege_yard_check(att)
	_siege_breach_check(att, army_think)
	# 守方：哪道梯子有攻方爬上牆，就從城內預備隊派一隊上去
	var on_wall := PackedInt32Array()
	on_wall.resize(siege.lay.ladder_z.size())
	var holders := PackedInt32Array()          # 每道梯口還有幾個守方步兵
	holders.resize(siege.lay.ladder_z.size())
	var att_melee := 0
	for i in count:
		if state[i] == State.DEAD:
			continue
		if team[i] != att:
			if lvl[i] == 1 and (utype[i] == UnitType.INFANTRY or utype[i] == UnitType.SWORDSMAN):
				var hk := siege.nearest_ladder(pos[i].z)
				if absf(pos[i].z - siege.lay.ladder_z[hk]) < MOUTH_R:
					holders[hk] += 1
			continue
		if (utype[i] == UnitType.INFANTRY or utype[i] == UnitType.SWORDSMAN) and squad_type[squad[i]] != UnitType.ARCHER \
				and squad_role[squad[i]] != Role.RESERVE:
			att_melee += 1             # 弓兵隊裡箭先用完、換成近戰的人，和還在城外等的預備隊不算：整隊還在守位，算進去就沒有人會衝
		if lvl[i] != 0:
			var lk := siege.nearest_ladder(pos[i].z)
			if absf(pos[i].z - siege.lay.ladder_z[lk]) < 14.0:
				on_wall[lk] += 1
	for lk in on_wall.size():
		if on_wall[lk] < 3:
			continue
		# 先派步行的預備隊；只剩下馬的騎兵時就叫一隊上牆，其他的留著堵門、出城追擊
		var pick := -1
		for s in squad_count:
			if squad_team[s] == dfd and squad_role[s] == Role.RESERVE and squad_alive[s] > 0 and squad_order[s] == Order.HOLD:
				if not _sq_cav_lo.has(s):
					pick = s
					break
				elif pick < 0 and holders[lk] < MOUTH_INF:
					pick = s
		if pick >= 0:
			squad_role[pick] = Role.WALLGUARD
			squad_zone[pick] = SiegeMap.Zone.WALL
			squad_anchor[pick] = Vector3(siege.lay.walk_x0 + 1.0, 0, siege.lay.ladder_z[lk] + rng.randf_range(-5.0, 5.0))
			siege_event.emit(Lang.t("守軍增援第 {n} 道雲梯", {"n": lk + 1}))
	_siege_ram_fill(att)
	if _ds_wall_t < 0.0:
		for i in count:
			if team[i] == att and state[i] != State.DEAD and lvl[i] == 1:
				_ds_wall_t = battle_time
				break
	# 攻方弓兵箭射完變成的步兵隊（2026-12-14 彈藥上限）：跟其他步兵一樣衝鋒爬梯（以前留在原地守位發呆）
	if siege_started:
		for s in squad_count:
			if squad_team[s] == att and squad_type[s] == UnitType.INFANTRY and squad_role[s] == Role.NORMAL \
					and squad_order[s] == Order.HOLD and squad_alive[s] > 0:
				squad_order[s] = Order.CHARGE
	# 攻方近戰兵死光了：弓兵也拔刀爬梯
	if siege_started and att_melee == 0:
		for s in squad_count:
			if squad_team[s] == att and squad_order[s] != Order.CHARGE:
				squad_order[s] = Order.CHARGE
	_siege_spent_defenders(dfd)
	_siege_stall_check(att)
	# 守方出城追擊（2026-12-22 Leo）：守方戰力（人數 × 品質，_team_power）明顯勝過攻方才出城。
	# 玩家是守方而且還在場上 → 由玩家下令（AI 不自動出城）；玩家倒下 → 交給 AI。
	# 以前是「攻方活人數不多於守方」：150 對 100 時攻方死 50 人就全軍出城，被城外完整的騎兵屠殺
	if not sortie and siege_started and _sortie_ready(att, dfd):
		sortie = true
		siege_event.emit("守軍出城追擊！")
		for s in squad_count:
			if squad_team[s] == dfd:
				squad_order[s] = Order.CHARGE


## 守方箭、投矛用完的弓兵隊（已經拿副武器，2026-12-25 Leo）：不出城；攻方上了牆或進了城、隊裡一半以上的人沒有對手時，過去打，
## 裡面沒有敵人了就回原位。以前守位只看 16 公尺內，同一段牆另一頭在打也站著看。
## 用衝鋒令：會找全場的敵人，但 _siege_can_target 不讓守方近戰去打城外的人，所以不會衝出去。下過堅守、退守內院的不動
func _siege_spent_defenders(dfd: int) -> void:
	var foes := false
	for i in count:
		if team[i] != dfd and state[i] != State.DEAD:
			var z := siege.zone_of(lvl[i], pos[i].x)
			if z == SiegeMap.Zone.WALL or z == SiegeMap.Zone.IN:
				foes = true
				break
	for s in squad_count:
		if squad_team[s] != dfd or squad_alive[s] <= 0:
			_spent_go.erase(s)
			continue
		if _spent_go.has(s):
			if squad_order[s] != Order.CHARGE:
				_spent_go.erase(s)              # 潰散，或玩家改下別的命令
			elif not foes and not sortie:
				_spent_go.erase(s)
				squad_order[s] = Order.HOLD
			continue
		if not foes or sortie or squad_order[s] != Order.HOLD or squad_role[s] != Role.WALLGUARD \
				or squad_type[s] != UnitType.INFANTRY or is_standing(s):
			continue
		var spent := false
		var busy := 0
		var j := _sq_head[s]
		while j != -1:
			spent = spent or _l_ammo[lo_spawn[j]] > 0
			busy += int(target[j] != NO_TARGET)
			j = _sq_next[j]
		if spent and busy * 2 < squad_alive[s]:
			squad_order[s] = Order.CHARGE
			_spent_go[s] = true


## 僵持：很久沒人陣亡，兩邊各自站著等時間到。打法見 siege_stall；攻方還在城外守位的小隊（剩下的弓兵沒有目標可射）也衝鋒。
## 玩家帶的攻方下過命令之後照玩家的，不替他衝
func _siege_stall_check(att: int) -> void:
	var alive := alive_count[0] + alive_count[1]
	if not siege_started or alive != _stall_alive or alive == count:
		_stall_alive = alive
		_stall_t = battle_time
		return
	if battle_time - _stall_t < SIEGE_STALL_T:
		return
	siege_stall = true
	if _player_led and player != null and player.team == att and not player.dead:
		return
	for s in squad_count:
		if squad_team[s] == att and squad_order[s] == Order.HOLD and squad_role[s] == Role.NORMAL:
			squad_order[s] = Order.CHARGE


const SORTIE_POWER := 1.5     # 守方戰力是攻方的幾倍才出城
const SORTIE_MEN := 0.5       # 而且攻方人數剩不到守方的幾倍（2026-12-24 Leo）：騎兵多的守方光看戰力，一開戰就會丟下城牆衝出去


func _sortie_ready(att: int, dfd: int) -> bool:
	if not ai_team[dfd] and player != null and not player.dead:
		return false
	if alive_count[att] == 0:
		return true
	return alive_count[att] <= alive_count[dfd] * SORTIE_MEN \
		and _team_power(dfd, MASK_ALL) >= SORTIE_POWER * _team_power(att, MASK_ALL)


# i18n:off 效能與除錯資訊，給開發者看
func _siege_stats_text() -> String:
	var att := siege_attacker
	var dfd := 1 - att
	var you := "攻方" if att == 0 else "守方"
	var left := maxf(siege_time_limit - battle_time, 0.0)
	var ram := ""
	if siege.gate_broken:
		ram = "城門已破"
	elif siege.ram_at_gate:
		ram = "攻城槌撞門中（推槌 %d 人）" % siege.ram_crew
	else:
		ram = "攻城槌距城門 %.0f m（推槌 %d 人）" % [siege.ram_stop_x() - siege.ram_pos.x, siege.ram_crew]
	var s := "攻城戰（你是%s）　攻方 %d/%d　守方 %d/%d　城門 %d/%d　%s　剩餘 %d:%02d" % [
		you, alive_count[att], _siege_start_counts[att], alive_count[dfd], _siege_start_counts[dfd],
		int(siege.gate_hp), int(siege.lay.gate_hp * GameConfig.gate_hp_mult), ram, int(left) / 60, int(left) % 60]
	s += "\n戰場邏輯 %.2f ms（網格 %.2f／決策 %.2f［%d 次］／移動戰鬥 %.2f／箭矢 %.2f［%d 支］）　士兵畫面 %.2f ms" % [
		t_total / 1000.0, t_grid / 1000.0, t_think / 1000.0, think_calls, t_move / 1000.0, t_arrows / 1000.0, arrows_in_flight, t_render / 1000.0]
	if winner != -1:
		var w := "攻方" if winner == att else "守方"
		s += "\n%s勝利！%s（Esc 選單可重新開始）" % [w, "（時間到）" if alive_count[0] > 0 and alive_count[1] > 0 else ""]
	return s
# i18n:on


var dbg_arrow_kills := PackedInt32Array([0, 0])
var dbg_melee_kills := PackedInt32Array([0, 0])
var dbg_arrow_hits := PackedInt32Array([0, 0])
var dbg_wall_block := PackedInt32Array([0, 0])
var n_charge_cuts := PackedInt32Array([0, 0])       # 陌刀：每方砍中正朝自己衝鋒的騎兵幾次
var n_crits := PackedInt32Array([0, 0])             # 穿隙爆擊：每方打出幾次
var n_charge_cut_kills := PackedInt32Array([0, 0])  # 其中砍死幾騎
var dbg_set_hits := PackedInt32Array([0, 0])     # 長槍迎擊：每方步兵刺中衝來的騎兵幾次
var dbg_set_kills := PackedInt32Array([0, 0])    # 其中刺死幾騎
var dbg_set_pl_hits := 0                          # 長槍迎擊：玩家騎馬衝撞時被刺中幾次
var dbg_set_pl_dmg := 0.0                         # 玩家因此受到的傷害（舉盾減傷前）
var dbg_set_dmg := PackedFloat32Array([0, 0])
## 測試統計：每方士兵被騎兵衝撞幾次、受到多少衝撞傷害（減傷後、盔甲前；含撞在盾上）
var dbg_charge_hits := PackedInt32Array([0, 0])
var dbg_charge_dmg := PackedFloat32Array([0, 0])
var _dense_log := OS.get_cmdline_user_args().has("--dense-log")   # 命令列加 --dense-log：每次衝撞印出被撞者的密集度與傷害


## 結算用一行文字：長槍迎擊（沒有迎擊發生時是空字串）
## 結算畫面：士兵自主反應（沒發生就是空字串）
func reaction_line() -> String:
	if n_guard_warn[0] + n_guard_warn[1] + n_side_draw[0] + n_side_draw[1] == 0:
		return ""
	return Lang.t("士兵反應　看到箭飛來先舉盾：藍軍 {0} 次　紅軍 {1} 次　｜　弓兵近身拔短刀：藍軍 {2} 次　紅軍 {3} 次", [n_guard_warn[0], n_guard_warn[1], n_side_draw[0], n_side_draw[1]])


## 英雄戰鬥風格的戰後統計（沒有設風格時是空字串）
func hero_line() -> String:
	if hero_ai == null:
		return ""
	var parts: Array[String] = []
	for t in 2:
		var s := hero_ai.summary_line(t)
		if s != "":
			parts.append(s)
	return "　".join(parts)


## 戰後結算：戰象（沒有戰象是空字串）
func elephant_line() -> String:
	if elephants == null:
		return ""
	var parts: Array[String] = []
	for t in 2:
		if elephants.st_n[t] > 0:
			parts.append(Lang.t("{0}戰象 {1}", [BattleSetup.SIDE_NAMES[t], elephants.summary_line(t)]))
	return "　".join(parts)


## 戰後結算：換武器的兵種（沒有是空字串）
func _start_weapon_sets() -> void:
	if BattleSiegeThrow.any(self):
		siege_throw = BattleSiegeThrow.new(self)
	if BattleWeaponSets.any(self):
		weapon_sets = BattleWeaponSets.new(self)


func weapon_sets_line() -> String:
	if weapon_sets == null:
		return ""
	var parts: Array[String] = []
	for t in 2:
		if weapon_sets.n_bow[t] + weapon_sets.n_close[t] > 0:
			parts.append(Lang.t("{0}另帶弓弩的兵 {1}", [BattleSetup.SIDE_NAMES[t], weapon_sets.summary_line(t)]))
	return "　".join(parts)


func spear_set_line() -> String:
	var cuts := n_charge_cuts[0] + n_charge_cuts[1]
	if dbg_set_hits[0] + dbg_set_hits[1] + dbg_set_pl_hits + cuts == 0:
		return ""
	var line := Lang.t("長槍迎擊　藍軍刺中衝來的騎兵 {0} 次（刺死 {1} 騎）　紅軍 {2} 次（刺死 {3} 騎）", [dbg_set_hits[0], dbg_set_kills[0], dbg_set_hits[1], dbg_set_kills[1]])
	if dbg_set_pl_hits > 0:
		line += Lang.t("　玩家騎馬被刺 {0} 次（{1} 傷害）", [dbg_set_pl_hits, roundi(dbg_set_pl_dmg)])
	if cuts > 0:
		line += Lang.t("　陌刀斬中衝鋒騎兵 藍 {0} 次（斬死 {1}）紅 {2} 次（斬死 {3}）", [n_charge_cuts[0], n_charge_cut_kills[0], n_charge_cuts[1], n_charge_cut_kills[1]])
	return line
var dbg_fired := PackedInt32Array([0, 0])


func siege_debug() -> String:
	var z := [[0, 0, 0, 0], [0, 0, 0, 0]]
	for i in count:
		if state[i] != State.DEAD:
			z[team[i]][siege.zone_of(lvl[i], pos[i].x)] += 1
	return "zones t0 %s t1 %s  arrowK %s meleeK %s fired %s hits %s wallblock %s" % [str(z[0]), str(z[1]), str(dbg_arrow_kills), str(dbg_melee_kills), str(dbg_fired), str(dbg_arrow_hits), str(dbg_wall_block)]


# --- 雲梯排隊：每道梯子同時只能一個接一個爬（間距 LADDER_GAP），梯頂有敵人擋就上不去 ---
const LADDER_GAP := 0.9
## 梯腳排隊點：距離 QUEUE_STOP 內站著等，再往外 QUEUE_SLOW 公尺內逐漸放慢（C++ 參數同值）
const QUEUE_STOP := 1.0
const QUEUE_SLOW := 3.0
## 雲梯上戰死：往城外的水平速度、起跳速度、下墜加速度（約 1 秒從梯頂摔到地面）
const LADDER_FALL_VX := 1.5
const LADDER_FALL_VY := 0.9
const LADDER_FALL_G := 14.0
var _lad_ids: Array = []       # 每道雲梯一格


func _build_ladder_queue() -> void:
	_lad_ids.resize(siege.lay.ladder_z.size())
	for k in _lad_ids.size():
		_lad_ids[k] = PackedInt32Array()
	for i in count:
		if lvl[i] == 2 and state[i] != State.DEAD:
			var k := siege.nearest_ladder(pos[i].z)
			var a: PackedInt32Array = _lad_ids[k]
			a.append(i)
			_lad_ids[k] = a


func _ladder_gap(k: int) -> float:
	return SiegeMap.BELFRY_MEN_GAP if siege.belfry[k] else LADDER_GAP


func _ladder_foot_busy(z: float) -> bool:
	var k := siege.nearest_ladder(z)
	if absf(z - siege.lay.ladder_z[k]) > SiegeMap.LADDER_HALF + 0.5:
		return false
	var foot := siege.lay.ladder_foot_x()
	for j in _lad_ids[k]:
		if state[j] != State.DEAD and pos[j].x < foot + _ladder_gap(k) * 1.5:
			return true
	return false


## 人就在梯腳排隊點旁邊、梯子架好了、梯腳又空著：不用再等，直接走到梯腳上去爬（以前圍成一圈的人都在「排隊距離」內，沒有人上前）
func _ladder_open(p: Vector3) -> bool:
	if not siege.lay.nav_fix:
		return false
	var k := siege.nearest_ladder(p.z)
	var dx := p.x - (siege.lay.ladder_foot_x() - 1.0)
	var dz: float = p.z - siege.lay.ladder_z[k]
	return siege.ladder_up[k] and dx * dx + dz * dz < 2.9 and not _ladder_foot_busy(siege.lay.ladder_z[k])


func _ladder_ahead_limit(i: int) -> float:
	var k := siege.nearest_ladder(pos[i].z)
	var lim := INF
	var xi := pos[i].x
	for j in _lad_ids[k]:
		if j != i and state[j] != State.DEAD and (pos[j].x > xi or (pos[j].x == xi and j > i)):
			lim = minf(lim, pos[j].x - _ladder_gap(k))
	return maxf(lim, xi) if lim != INF else INF


func _ladder_top_blocked(i: int, p: Vector3) -> bool:
	var top := siege.wall_top()
	var ex := siege.lay.walk_x0 + 0.4
	# 只看梯頂附近的網格（以前是掃全部士兵）
	var rc := int(ceil(1.3 / cell_size))
	var c0x := clampi(int((ex - _grid_origin) / cell_size), 0, _grid_w - 1)
	var c0z := clampi(int((p.z - _grid_origin) / cell_size), 0, _grid_w - 1)
	for cz in range(maxi(c0z - rc, 0), mini(c0z + rc + 1, _grid_w)):
		for cx in range(maxi(c0x - rc, 0), mini(c0x + rc + 1, _grid_w)):
			var j := _cell_head[cz * _grid_w + cx]
			while j != -1:
				if team[j] != team[i] and state[j] != State.DEAD and lvl[j] == 1:
					var dx := pos[j].x - ex
					var dz := pos[j].z - p.z
					if dx * dx + dz * dz < 1.3 * 1.3 and absf(pos[j].y - top) < 0.5:
						return true
				j = _cell_next[j]
	return false




# ---- 開發統計 --death-stats（只讀狀態，不影響戰鬥；GDScript 版才記錄）----
const DS_PROJ := ["箭", "弩矢", "投矛", "投擲斧"]
const DS_SRC := ["近戰", "遠程", "衝撞", "玩家"]   # i18n:off


# i18n:off 陣亡紀錄檔的欄位，給開發者看
## 陣亡位置：攻城戰分 雲梯上／梯頂（牆頂、離梯子 6 m 內）／城牆通道（牆頂其他地方）／坡道／城門（門洞與門後 12 m）／城內／城外；野戰都是「野戰」
func _ds_loc(i: int) -> String:
	if siege == null:
		return "野戰"
	var p := pos[i]
	if lvl[i] == 0 and squad_role[squad[i]] == Role.RAM and not siege.gate_broken:
		return "攻城槌"
	if lvl[i] == 2:
		return "雲梯上"
	if lvl[i] == 1:
		if p.x >= siege.lay.wall_x1:
			return "坡道"
		var lz: float = siege.lay.ladder_z[siege.nearest_ladder(p.z)]
		return "梯頂" if absf(p.z - lz) < 6.0 else "城牆通道"
	if p.x < siege.lay.wall_x0:
		return "城外"
	if absf(p.z - siege.lay.gate_z) < 8.0 and p.x < siege.lay.wall_x1 + 12.0:
		return "城門"
	return "城內"


func _ds_phase() -> String:
	if siege == null:
		return "野戰"
	if siege.gate_broken:
		return "城門破後"
	return "城牆戰" if _ds_wall_t >= 0.0 else "登牆前"
# i18n:on


func _ds_name(i: int) -> String:
	return str(UnitDefs.get_def(lo_spawn[i])["name"]) if i >= 0 and i < lo_spawn.size() else ""


func _ds_record(i: int) -> void:
	var from := _hit_from if _last_src != Src.PLAYER else -1
	var cause: String = DS_SRC[clampi(_last_src, 0, 3)]
	if _last_src == Src.ARROW and from >= 0:
		cause = DS_PROJ[clampi(_l_proj[lo[from]], 0, 3)]
	var side := team[i]
	if siege != null:
		side = 0 if team[i] == siege_attacker else 1
	ds_rec.append([side, _ds_name(i), _ds_loc(i), _ds_phase(), cause, _ds_name(from) if from >= 0 else "", snappedf(battle_time, 0.1)])


## 投射物統計：kind 0 = 發射、1 = 命中（blocked 被盾擋、dmg 實際扣血）
func _ds_proj_add(k: int, kind: int, blocked: int, dmg: float, fired := false, dist := 0.0) -> void:
	var src := arrow_src[k]
	if src < 0 or src >= count:
		return
	var pl := _proj_lo(k)
	var key := "%d:%s:%s" % [team[src] if siege == null else (0 if team[src] == siege_attacker else 1), _ds_name(src), DS_PROJ[clampi(_l_proj[pl] if pl >= 0 else 0, 0, 3)]]
	# [發射, 命中, 被盾擋, 傷害, 射距 0-10 m, 10-20, 20-30, 30 m 以上]
	var a: Array = ds_proj.get(key, [0, 0, 0, 0.0, 0, 0, 0, 0])
	if fired:
		a[0] += 1
		a[4 + clampi(int(dist / 10.0), 0, 3)] += 1
	else:
		a[1] += 1
		a[2] += blocked
		a[3] += dmg
	ds_proj[key] = a


## 戰鬥結束時的統計 JSON（battlefield.gd 在 --death-stats 時印出）
func death_stats_json() -> String:
	var gaps := []
	for i in _ds_last_shot.keys():
		if _ds_first_strike.has(i) and float(_ds_first_strike[i]) >= float(_ds_last_shot[i]):
			gaps.append([_ds_name(i), snappedf(float(_ds_first_strike[i]) - float(_ds_last_shot[i]), 0.1)])
	var units := {}
	for i in count:
		var side := team[i] if siege == null else (0 if team[i] == siege_attacker else 1)
		var key := "%d:%s" % [side, _ds_name(i)]
		var a: Array = units.get(key, [0, 0])
		a[0] += 1
		if state[i] != State.DEAD:
			a[1] += 1
		units[key] = a
	return JSON.stringify({"dead": ds_rec, "proj": ds_proj, "gap": gaps, "units": units, "wall_t": _ds_wall_t,
		"t_arrows_ms": ds_t_arrows / 1000.0, "time": battle_time,
		"ram": ds_ram + ([siege.gate_hp, siege.ram_pos.x] if siege != null else [])})



## 開發測試 --siege-def-ammo=N：守方遠程兵彈藥 ×N。已射支數記在 engage_t，從 −(N−1)×彈藥 開始數就等於多帶 N−1 袋（C++ 同樣讀 engage_t）
func _siege_def_ammo() -> void:
	var m := GameConfig.siege_def_ammo
	if m <= 1:
		return
	for i in count:
		if team[i] != siege_attacker and utype[i] == UnitType.ARCHER and _l_ammo[lo[i]] > 0:
			engage_t[i] = -float((m - 1) * _l_ammo[lo[i]])
