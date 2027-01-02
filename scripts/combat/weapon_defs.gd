class_name WeaponDefs
extends RefCounted
## 武器表（資料驅動）：玩家與士兵共用這一張（2026-12-03 起）。新增武器 = 在 ALL 加一筆，再在烘焙設定加一個同名圖層。
##
## 同一把武器有兩組數值，因為操作深度不同（玩家手動、士兵簡化自動），但盾、盔甲、受傷的規則共用：
##   上層欄位  玩家用：真的算武器軌跡掃過誰、準備／揮出／收招時間
##   troop     士兵用（UnitDefs 的武器配置會讀它）：攻擊距離、傷害範圍、出手間隔、扇形角度、命中人數等，
##             欄位說明見 UnitDefs。沒有 troop 的武器士兵不能用。
##             troop 的 foot：騎兵武器下馬後還是同一把（2027-01-01 Leo），只有這裡寫的欄位換掉（出手間隔、最多打幾人），
##             攻擊距離、傷害、破甲、破盾都不變。UnitDefs._flatten 給不在馬上的配置用
##   player    false = 只有士兵用（不出現在玩家的武器選單、不能切換到）；大多放在表的最後面。
##             玩家武器不一定連號（陌刀在士兵區中間，2026-12-19 開放給玩家；不搬位置以免動到士兵配置編號），一律用 player_indices()
##
## 欄位說明（沒寫的用 DEFAULT 的值）：
##   name        顯示名稱
##   layer       預渲染圖層名（art/baked/knight/<layer>.png）
##   kind        "swing" 揮砍｜"thrust" 前刺｜"bow" 弓
##   anim        動作組："swing"（單手）｜"heavy"（雙手）｜"thrust"｜"bow"
##   hands       1 或 2；雙手武器不能拿盾
##   shield      是否帶盾（右鍵舉盾，擋得住箭）
##   block       "shield" 舉盾｜"weapon" 用武器格擋（只擋近戰）｜"none"
##   block_reduce / block_angle_deg   擋下時減傷比例、正前方左右幾度內擋得下
##   reach       攻擊距離（公尺，從肩膀算）。馬上、步戰一樣，玩家與士兵也一樣（2027-01-01 Leo；士兵的在 troop 裡，
##               troop_tree_check 會檢查兩邊相同）。打不打得到也同一個算法：兩人中心距離 ≤ reach + BattleManager.STRIKE_SLACK
##   damage      基礎傷害；speed_damage = 每 m/s 迎面相對速度加成
##   windup / swing / recover         蓄力、揮出、收招秒數（越短攻速越快）
##   arc_deg     揮砍掃過的角度（越大越容易一次砍到多人）
##   max_targets 一次揮擊最多命中幾人
##   knockback   擊退距離倍率（錘子高：把人打退、打出硬直）
##   min_dist    目標比這更近就是「貼身」：close_mult 傷害倍率；stuck = 刺不出去、動作直接中斷
##   attack_move 出手時的移動速度倍率
##   intercept_slow  玩家步行用這把武器刺中／砍中正在衝鋒的騎兵 → 馬被截停，馬速剩這麼多（0 = 不會截停；長槍 0.25、大劍 0.5）
## 破盾（2026-12-08，玩家與士兵共用；數值是第一版，等試玩調）：
##   shield_dmg      破盾係數：打在盾上時，盾牌耐久損耗 = 這一擊的傷害 × shield_dmg（盾擋下的那一下人不受傷）
##   break_dmg       破盾額外傷害係數：這一擊剛好把盾打破時，持盾者受到「這一擊的傷害 × break_dmg」（再算盔甲減傷）
##   break_react     破盾時持盾者的反應："light" 手臂被震開（劍、刀、槍）｜"heavy" 身體後仰短暫失衡（斧、大劍等揮砍）｜
##                   "blunt" 鈍擊、失衡較重還會被推開（錘）｜"none" 只破盾、人沒事（箭）
##   charge_shield / charge_break   騎兵衝撞撞在舉起的盾上：耐久損耗 = 衝撞傷害 × charge_shield；撞破時額外傷害 = 衝撞傷害 × charge_break
##                   （2026-12-08 起破盾交給平舉騎槍衝刺，馬身衝撞一律 1.0）
## 平舉騎槍衝刺（2026-12-08，玩家與士兵共用；BattleManager 的 COUCH_* 是共用的速度、距離、角度、冷卻）：
##   couch_dmg       0 = 這把武器不能平舉衝刺。> 0：馬速超過 COUCH_SPEED 時槍放平，槍尖碰到正前方的敵人就刺中一下，
##                   傷害 = couch_dmg + 馬速 × couch_per_speed（之後要收槍 COUCH_RECOVER 秒才能再平舉）
##   couch_shield    刺在舉起的盾上：盾的耐久損耗 = 刺擊傷害 × 這個（比任何武器的破盾都高，一下就刺穿一般的盾）
##   couch_break     刺穿盾時持盾者另外受「刺擊傷害 × 這個」；盾沒破的話人照樣受「刺擊傷害 × 舉盾的衝撞倍率」（盾只減傷）
## 雙手武器重新定位（2026-12-14，Leo 與 ChatGPT 討論：不同武器有明確專長，雙手武器共通是單次傷害高、有一定範圍；
## 出手慢、會被打斷、怕被包圍，單體每秒傷害不比單手快）：
##   大劍    戰線破壞者：揮砍角度最大、一次命中最多人，對密集步兵最有效
##   雙手斧  重裝防線破壞者：破盾最強、重擊破甲（armor_pierce），有一定範圍
##   陌刀    陣線防禦與反衝鋒：距離長的大橫掃；砍中「正朝自己衝鋒」的騎兵額外傷害並砍斷衝鋒（vs_charge、charge_stop），
##           對一般移動、追著跑走的騎兵沒有加成；被側面、背後打照樣吃虧（截停與加成都要正面）
##   長戟    專業反騎兵：距離最長、刺擊（扇形窄、一次一人），打所有騎兵都有加成、截停最強；對步兵的橫掃弱
##   armor_pierce  近戰破甲（上層欄位，玩家與士兵共用）：打到有盔甲的人時，盔甲減傷只剩 (1 − 這個)。0 = 沒有
##   crit    穿隙爆擊率（上層欄位，近戰；投射物寫在 troop 的 pcrit）：鑽進盔甲縫隙，無視盔甲、傷害 × BattleManager.CRIT_MULT。被盾擋下就沒有
## 分工（2026-12-24 Leo）：劍穩定、刀有少量穿隙、斧破盾、錘破甲（單手 0.18、雙手 0.33）、暗殺短刃靠高頻率穿隙；
##   刀、弓、弩只有很低的爆擊率（刀 1%：試過 5%，B 國 100 人對 E 國 75 人從 4／12 變 11／12，太強）；厚重長刀、斧、錘、投擲斧沒有爆擊。破盾：斧 1.6／2.4 > 雙手錘 1.5 > 長柄刀、陌刀 1.4 > 單手錘 1.2
##   troop 的 vs_charge / charge_stop：見 UnitDefs（士兵與玩家騎馬被砍時同一套）
## 熟練度（2026-12-08）：
##   prof        這把武器吃哪一類熟練度："one_hand" 單手｜"two_hand" 雙手｜"polearm" 長桿｜"bow" 弓｜"crossbow" 弩
##               熟練度只加快出手（CharacterStats、TroopDefs），不加傷害、不加格擋
const DEFAULT := {
	"name": "?", "layer": "sword", "kind": "swing", "anim": "swing", "hands": 1,
	"shield": true, "block": "shield", "block_reduce": 0.85, "block_angle_deg": 75.0,
	"reach": 1.45, "damage": 20.0, "speed_damage": 3.0,
	"windup": 0.16, "swing": 0.14, "recover": 0.20, "arc_deg": 110.0, "max_targets": 3,
	"knockback": 1.0, "min_dist": 0.0, "close_mult": 1.0, "stuck": false, "attack_move": 0.55, "intercept_slow": 0.0,
	"shield_dmg": 1.0, "break_dmg": 0.2, "break_react": "light", "charge_shield": 1.0, "charge_break": 0.3,
	"couch_dmg": 0.0, "couch_per_speed": 0.0, "couch_shield": 1.0, "couch_break": 0.3,
	"prof": "one_hand",
	"armor_pierce": 0.0, "crit": 0.0,
}

## 攻擊距離 2027-01-01 整個重訂過（馬上、步戰一樣，數字在 README「攻擊距離」）；下面各武器註解裡更早的距離是當時的數字
const ALL := [
	{"id": "sword", "name": "單手劍", "layer": "sword",
		"troop": {"reach": 1.45, "dmg_min": 10.0, "dmg_max": 15.0, "cd_min": 0.85, "cd_max": 1.25,
			"arc_deg": 110.0, "max_targets": 2}},
	# 長槍（士兵）2026-12-06 調強：劍盾對槍盾以前約 1 換 10，Leo 要劍盾仍勝但傷亡約 2～3:10。
	# 傷害 9～14 → 10～15、出手間隔 1.2～1.8 → 1.0～1.4、貼身距離 1.0 → 1.5（敵人進到 1.5 m 內就邊退邊刺，保持長槍的距離優勢）、
	# 貼身傷害 ×0.5 → ×0.75。劍盾輸的主因是劍出手快又一刀 2 人，長槍兵一直被打斷出手，所以只加傷害沒用，要靠保持距離。
	{"id": "spear", "prof": "polearm", "name": "長槍", "layer": "spear", "kind": "thrust", "anim": "thrust",
		"reach": 2.1, "damage": 22.0, "speed_damage": 4.2,
		"windup": 0.20, "swing": 0.14, "recover": 0.30, "max_targets": 2,
		"min_dist": 1.1, "close_mult": 0.35, "stuck": true, "intercept_slow": 0.25,
		# 玩家騎馬時長槍就當騎槍用：奔馳一陣子自動平舉騎槍衝刺（不用按鍵）（跟士兵的騎槍同一組數值）
		"couch_dmg": 14.0, "couch_per_speed": 3.0, "couch_shield": 3.0, "couch_break": 0.3,
		"troop": {"reach": 2.1, "dmg_min": 10.0, "dmg_max": 15.0, "cd_min": 1.0, "cd_max": 1.4, "arc_deg": 30.0, "max_targets": 1,
			"min_dist": 1.5, "close_mult": 0.75, "backoff": true, "set_spear": 1.0, "set_slow": 0.25}},
	{"id": "greatsword", "prof": "two_hand", "name": "大劍", "shield_dmg": 1.3, "break_dmg": 0.5, "break_react": "heavy", "layer": "greatsword", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.7, "block_angle_deg": 60.0,
		"reach": 1.9, "damage": 32.0,
		"windup": 0.28, "swing": 0.20, "recover": 0.32, "arc_deg": 170.0, "max_targets": 5,
		"knockback": 1.3, "attack_move": 0.4, "intercept_slow": 0.5,
		# 士兵的大劍：大範圍重擊；也能截停騎兵，但揮得慢，只把馬速打掉一半（長槍剩四分之一）
		# 2026-12-14 重新定位（戰線破壞者）：一刀最多 3 → 4 人，傷害與出手不變（單體每秒約 9.5，比劍 11.9 低）
		"troop": {"reach": 1.9, "dmg_min": 15.0, "dmg_max": 21.0, "cd_min": 1.6, "cd_max": 2.2,
			"arc_deg": 160.0, "max_targets": 4, "knock": 1.3, "set_spear": 1.0, "set_slow": 0.5}},
	{"id": "axe_hs", "name": "單手短柄斧", "shield_dmg": 1.6, "break_dmg": 0.5, "break_react": "heavy", "layer": "axe_hs",
		"reach": 1.25, "damage": 25.0,
		"windup": 0.18, "swing": 0.14, "recover": 0.26, "arc_deg": 90.0, "max_targets": 2, "knockback": 1.1,
		# 士兵的短柄斧（2026-12-13）：D 國遠程兵的副武器（配小盾）
		"troop": {"reach": 1.25, "dmg_min": 11.0, "dmg_max": 16.0, "cd_min": 0.95, "cd_max": 1.3, "arc_deg": 90.0, "max_targets": 2, "knock": 1.1}},
	{"id": "axe_hl", "name": "單手長柄斧", "shield_dmg": 1.6, "break_dmg": 0.5, "break_react": "heavy", "layer": "axe_hl",
		"reach": 1.5, "damage": 27.0,
		"windup": 0.22, "swing": 0.16, "recover": 0.28, "arc_deg": 100.0, "max_targets": 2, "knockback": 1.1,
		# 士兵的單手戰斧（2026-12-13）：比劍慢一點、傷害高一點、破盾好（D 國重裝步兵）
		"troop": {"reach": 1.5, "dmg_min": 12.0, "dmg_max": 17.0, "cd_min": 1.0, "cd_max": 1.4, "arc_deg": 100.0, "max_targets": 2, "knock": 1.1}},
	# 雙手斧 2026-12-14 重新定位（重裝防線破壞者）：破盾 2.0 → 2.4、破盾額外傷害 0.5 → 0.6、重擊破甲 0.25（盔甲減傷只剩 75%）；
	# 士兵傷害 17～24 → 18～25（單體每秒約 10.8，仍低於劍 11.9）、一刀最多 2 → 3 人但扇形 140° → 120°
	{"id": "axe_ts", "prof": "two_hand", "name": "雙手短柄斧", "shield_dmg": 2.4, "break_dmg": 0.6, "break_react": "heavy", "armor_pierce": 0.25, "layer": "axe_ts", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.55, "block_angle_deg": 55.0,
		"reach": 1.7, "damage": 36.0,
		"windup": 0.30, "swing": 0.20, "recover": 0.36, "arc_deg": 140.0, "max_targets": 3,
		"knockback": 1.4, "attack_move": 0.4,
		"troop": {"reach": 1.7, "dmg_min": 18.0, "dmg_max": 25.0, "cd_min": 1.7, "cd_max": 2.3,
			"arc_deg": 120.0, "max_targets": 3, "knock": 1.4}},
	# 長戟（雙手長柄斧）2026-12-14 重新定位（專業反騎兵、騎兵攔截者）：距離最長（士兵 2.3 → 2.6，比雙手長槍 2.5 長）、
	# 以刺為主（扇形 90° → 70°，對步兵的橫掃弱）；打騎兵 ×1.2 → ×1.6（不管騎兵在不在衝鋒）、截停刺中 ×1.1 → ×1.6、
	# 槍尖對騎兵破甲 0.35（cav_pierce，只對騎兵：重騎士的盔甲減傷只剩 65%；試過只加倍率到 ×2.0，打重騎士幾乎沒差）；
	# 傷害不變；破盾 2.0 → 1.5（中等）。玩家版同方向：距離 2.4 → 2.6、扇形 130° → 80°、最多 2 人、步行能截停騎兵（馬速剩 0.3）
	{"id": "axe_tl", "prof": "polearm", "name": "雙手長柄斧", "shield_dmg": 1.5, "break_dmg": 0.5, "break_react": "heavy", "layer": "axe_tl", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.55, "block_angle_deg": 55.0,
		"reach": 2.4, "damage": 42.0, "speed_damage": 4.2,
		"windup": 0.38, "swing": 0.22, "recover": 0.42, "arc_deg": 80.0, "max_targets": 2,
		"knockback": 1.5, "min_dist": 1.0, "close_mult": 0.5, "attack_move": 0.35, "intercept_slow": 0.3,
		"troop": {"reach": 2.4, "dmg_min": 14.0, "dmg_max": 20.0, "cd_min": 1.6, "cd_max": 2.1, "arc_deg": 70.0, "max_targets": 2,
			"knock": 1.4, "min_dist": 1.0, "close_mult": 0.5, "backoff": true, "vs_cavalry": 1.6, "set_spear": 1.6, "set_slow": 0.3, "cav_pierce": 0.35}},
	{"id": "mace_hs", "name": "單手短柄錘", "shield_dmg": 1.2, "armor_pierce": 0.18, "break_dmg": 0.5, "break_react": "blunt", "layer": "mace_hs",
		"reach": 1.2, "damage": 18.0,
		"windup": 0.16, "swing": 0.14, "recover": 0.22, "arc_deg": 90.0, "max_targets": 2, "knockback": 2.0,
		# 士兵的單手錘（2026-12-13）：落馬騎士、D 國狂戰士（單手＋盾）
		"troop": {"reach": 1.2, "dmg_min": 10.0, "dmg_max": 14.0, "cd_min": 0.85, "cd_max": 1.2, "arc_deg": 90.0, "max_targets": 2, "knock": 2.0}},
	{"id": "mace_hl", "name": "單手長柄錘", "shield_dmg": 1.2, "armor_pierce": 0.18, "break_dmg": 0.5, "break_react": "blunt", "layer": "mace_hl",
		"reach": 1.5, "damage": 20.0,
		"windup": 0.20, "swing": 0.16, "recover": 0.26, "arc_deg": 100.0, "max_targets": 2, "knockback": 2.2,
		# 士兵的單手長柄錘（2026-12-24）：黑林鐵騎的錘盾兵。距離同單手戰斧，傷害低一點、擊退多（起始值，待量測）
		"troop": {"reach": 1.5, "dmg_min": 11.0, "dmg_max": 15.0, "cd_min": 0.95, "cd_max": 1.35, "arc_deg": 100.0, "max_targets": 2, "knock": 2.2}},
	{"id": "mace_ts", "prof": "two_hand", "name": "雙手短柄錘", "shield_dmg": 1.5, "armor_pierce": 0.33, "break_dmg": 0.5, "break_react": "blunt", "layer": "mace_ts", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.5, "block_angle_deg": 55.0,
		"reach": 1.6, "damage": 30.0,
		"windup": 0.32, "swing": 0.22, "recover": 0.40, "arc_deg": 130.0, "max_targets": 3,
		"knockback": 3.2, "attack_move": 0.4,
		"troop": {"reach": 1.6, "dmg_min": 13.0, "dmg_max": 19.0, "cd_min": 1.6, "cd_max": 2.2,
			"arc_deg": 130.0, "max_targets": 2, "knock": 3.0}},
	{"id": "mace_tl", "prof": "polearm", "name": "雙手長柄錘", "shield_dmg": 1.5, "armor_pierce": 0.33, "break_dmg": 0.5, "break_react": "blunt", "layer": "mace_tl", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.5, "block_angle_deg": 55.0,
		"reach": 2.15, "damage": 34.0, "speed_damage": 3.6,
		"windup": 0.40, "swing": 0.22, "recover": 0.44, "arc_deg": 120.0, "max_targets": 3,
		"knockback": 3.4, "min_dist": 1.0, "close_mult": 0.5, "attack_move": 0.35,
		# 士兵的長柄槌（2026-12-13，D 國狂戰士）：距離長、擊退大，揮得慢
		"troop": {"reach": 2.15, "dmg_min": 14.0, "dmg_max": 20.0, "cd_min": 1.8, "cd_max": 2.4, "arc_deg": 120.0, "max_targets": 2,
			"knock": 3.0, "min_dist": 1.0, "close_mult": 0.5}},
	{"id": "bow", "prof": "bow", "name": "弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5,
		"draw_time": 0.8, "min_draw": 0.25, "arrow_dmg_min": 18.0, "arrow_dmg_max": 45.0,
		"arrow_speed_min": 32.0, "arrow_speed_max": 62.0, "recover": 0.35,
		# 士兵的弓：range 射程（公尺）、arrow_dmg_min/max 每支箭的傷害（BattleManager 的 ARCHER_RANGE、ARROW_DAMAGE_* 從這裡取）；
		# 放箭間隔（2.4～3.2 秒）目前還寫在 GDScript 和 C++ 裡；近身時用副武器
		"troop": {"range": 42.0, "arrow_dmg_min": 10.0, "arrow_dmg_max": 15.0, "ammo": 25, "pcrit": 0.02}},
	# --- 以下只有士兵用（player = false）---
	{"id": "pike", "prof": "polearm", "name": "雙手長槍", "layer": "spear", "kind": "thrust", "anim": "thrust", "hands": 2, "player": false,
		"troop": {"reach": 2.5, "dmg_min": 11.0, "dmg_max": 16.0, "arc_deg": 30.0, "max_targets": 1,
			"min_dist": 1.1, "close_mult": 0.5, "backoff": true, "set_spear": 1.4, "set_slow": 0.25}},
	# 短刀：弓兵的副武器（以前寫成「弓身與短刀」）。2026-12-04 調高：5～8 → 8～12、出手間隔 1.2～1.8 → 1.0～1.4（短刀出手快）。
	# 每秒傷害約和長槍兵相當，但弓兵沒有盾、距離短，正面對打還是輸步兵，只是不會一碰就全滅
	{"id": "dagger", "name": "短刀", "layer": "sword", "player": false,
		"troop": {"reach": 1.25, "dmg_min": 8.0, "dmg_max": 12.0, "cd_min": 1.0, "cd_max": 1.4, "arc_deg": 90.0, "max_targets": 1}},
	# 騎槍：平舉衝刺（2026-12-08）。以前用馬身衝撞的 charge_shield 3.0 代替，現在破盾改由平舉刺擊負責
	{"id": "lance", "prof": "polearm", "name": "騎槍", "layer": "spear",
		"couch_dmg": 14.0, "couch_per_speed": 3.0, "couch_shield": 3.0, "couch_break": 0.3, "kind": "thrust", "anim": "thrust", "player": false,
		"troop": {"reach": 2.0, "dmg_min": 11.0, "dmg_max": 16.0, "arc_deg": 40.0, "max_targets": 1, "charge_mult": 1.3}},
	# 騎兵的劍：比步兵的劍長 10 公分、重一點。2027-01-01 Leo：玩家撿到就是這一把，不換成步兵的劍；
	# 玩家的數值照步兵那把，差多少跟士兵的兩把差多少一樣（騎兵戰斧、騎兵錘、騎兵大劍同）
	{"id": "cav_sword", "name": "騎兵劍", "layer": "sword", "reach": 1.55, "damage": 21.5,
		"troop": {"reach": 1.55, "dmg_min": 11.0, "dmg_max": 16.0, "cd_min": 0.9, "cd_max": 1.3,
			"arc_deg": 110.0, "max_targets": 2,
			"foot": {"cd_min": 0.85, "cd_max": 1.25}}},
	# ===== 2026-12-13 三國兵種樹（A 瓦爾德馬克王國、B 承胤帝國、D 斯卡德海姆王國）新增，只有士兵用 =====
	# 遠程武器的士兵欄位（troop；沒寫的用 UnitDefs.DEFAULT，等於原本的弓）：
	#   range           射程（公尺）
	#   shot_cd_min/max 放箭間隔（秒）：弓 2.4～3.2；弩要轉絞盤上弦，間隔長很多
	#   shot_anim       出手動作秒數：弓 0.6；弩含瞄準、發射、上弦，比較長（士兵這段時間站著）
	#   reload          弩：shot_anim 是「射出＋整段上弦」的裝填動作（約等於最短間隔），熟練度高動作跟間隔一起變短
	#   proj_dmg        投射物傷害倍率（× 弓箭的 10～15）
	#   pierce          穿甲：0～1，打到有盔甲的人時，盔甲減傷只剩 (1 − pierce)（弩、重弩靠這個打重甲）
	#   spread          散布（每公尺距離幾公尺）：弓 0.035，弩比較準
	#   ammo            彈藥數（一袋；0 = 不限）。用完就換成 spent 配置（拿副武器的步兵）。
	#                   彈藥上限（Leo 2026-12-14）：一袋箭 25 支、弩矢 30 支、投擲武器 5 件；
	#                   高階（第 3 階以上）遠程兵帶兩袋箭或弩矢（UnitDefs 配置欄位 ammo_bags），投擲武器最多一袋
	#   proj_shield     打在盾上的破盾係數（-1 = 跟弓箭一樣）
	#   proj            畫面上的投射物："arrow" 箭｜"bolt" 弩矢｜"javelin" 投矛｜"axe" 投擲斧（axe_art = 1～3 哪一種外型）
	# 強弓：射程遠一點、箭重一點，射速一樣（C 國強弓射手、D 國精銳弓箭手）
	{"id": "bow_strong", "prof": "bow", "name": "強弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 46.0, "proj_dmg": 1.25, "pcrit": 0.02, "pierce": 0.1, "ammo": 25}},
	# 弩：射得遠、準、一發重而且穿甲，但上弦很慢。吃「弩」熟練度（Leo：弩不吃技能只吃熟練度）
	# 2026-12-23 Leo：第 2 階弩兵打重甲要比強弓痛、比強弓準，不必射贏強弓手 → 傷害 1.6→1.7、穿甲 0.35→0.5、散布 0.025→0.02
	# （優質弩的穿甲、散布跟著調，不讓它比普通弩差）
	{"id": "crossbow", "prof": "crossbow", "name": "弩", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "crossbow", "kind": "bow", "anim": "xbow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 46.0, "shot_cd_min": 4.6, "shot_cd_max": 5.6, "shot_anim": 3.8, "reload": true, "proj_dmg": 1.7, "pcrit": 0.02, "pierce": 0.5,
			"spread": 0.02, "ammo": 30, "proj_shield": 1.0, "proj": "bolt"}},
	# 重弩：更重、更穿甲、上弦更久（E 國重裝弩兵；B 國用自己的 heavy_crossbow_b）
	{"id": "heavy_crossbow", "prof": "crossbow", "name": "重弩", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "crossbow", "kind": "bow", "anim": "xbow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 52.0, "shot_cd_min": 7.0, "shot_cd_max": 8.4, "shot_anim": 5.8, "reload": true, "proj_dmg": 2.6, "pcrit": 0.01, "pierce": 0.5,
			"spread": 0.022, "ammo": 30, "proj_shield": 1.4, "proj": "bolt"}},
	# 投矛：射程短、很重、很傷盾，每人 5 支（一袋），丟完拔短劍變步兵（D 國投矛兵）。吃「弓」熟練度（投擲）
	{"id": "javelin", "prof": "bow", "name": "投矛", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "javelin", "kind": "bow", "anim": "throw", "hands": 1,
		"shield": true, "block": "shield", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 24.0, "shot_cd_min": 2.2, "shot_cd_max": 2.8, "shot_anim": 0.6, "proj_dmg": 2.2, "pcrit": 0.01, "pierce": 0.2,
			"spread": 0.05, "ammo": 5, "proj_shield": 2.5, "proj": "javelin"}},
	# 投矛照兵種階級分級（Leo 2026-12-28）：一階粗製、二階投矛、三階精製，只差傷害。目前沒有四階投矛兵
	{"id": "javelin_crude", "prof": "bow", "name": "粗製投矛", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "javelin", "kind": "bow", "anim": "throw", "hands": 1,
		"shield": true, "block": "shield", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 24.0, "shot_cd_min": 2.2, "shot_cd_max": 2.8, "shot_anim": 0.6, "proj_dmg": 1.8, "pcrit": 0.01, "pierce": 0.2,
			"spread": 0.05, "ammo": 5, "proj_shield": 2.5, "proj": "javelin"}},
	{"id": "javelin_fine", "prof": "bow", "name": "精製投矛", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "javelin", "kind": "bow", "anim": "throw", "hands": 1,
		"shield": true, "block": "shield", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 24.0, "shot_cd_min": 2.2, "shot_cd_max": 2.8, "shot_anim": 0.6, "proj_dmg": 2.5, "pcrit": 0.01, "pierce": 0.2,
			"spread": 0.05, "ammo": 5, "proj_shield": 2.5, "proj": "javelin"}},
	# 投擲斧（2026-12-13 第三輪，D 國狂戰士）：近戰兵身上多帶 5 把（一袋，2026-12-14 原 3 把），衝鋒途中在中距離（6～18 m）邊跑邊丟，丟完照樣拿原本的武器砍。
	# 不是主武器：配置寫 "throw": "throwing_axe"，只取下面的遠程欄位（射程、間隔、傷害、彈藥、投射物）。吃「投擲」技能
	{"id": "throwing_axe", "prof": "one_hand", "name": "投擲斧", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "axe_hs", "kind": "bow", "anim": "throw", "hands": 1,
		"shield": true, "block": "shield", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 18.0, "shot_cd_min": 1.4, "shot_cd_max": 1.8, "shot_anim": 0.5, "proj_dmg": 1.4, "pierce": 0.25,
			"spread": 0.045, "ammo": 5, "proj_shield": 2.2, "proj": "axe", "axe_art": 1}},
	# 投擲斧有三種，照步兵的階級帶（Leo 2026-12-28）：1～2 階投擲斧、3 階精製、4 階頂級。以前不分階都是 2.0，同階步兵幾乎不會輸。
	# 傷害一種比一種高，丟出去的外型也不同（axe_art，見 ThrowingAxeRenderer）
	{"id": "throwing_axe_fine", "prof": "one_hand", "name": "精製投擲斧", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "axe_hs", "kind": "bow", "anim": "throw", "hands": 1,
		"shield": true, "block": "shield", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 18.0, "shot_cd_min": 1.4, "shot_cd_max": 1.8, "shot_anim": 0.5, "proj_dmg": 1.6, "pierce": 0.25,
			"spread": 0.045, "ammo": 5, "proj_shield": 2.2, "proj": "axe", "axe_art": 2}},
	{"id": "throwing_axe_master", "prof": "one_hand", "name": "頂級投擲斧", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "axe_hs", "kind": "bow", "anim": "throw", "hands": 1,
		"shield": true, "block": "shield", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 18.0, "shot_cd_min": 1.4, "shot_cd_max": 1.8, "shot_anim": 0.5, "proj_dmg": 1.8, "pierce": 0.25,
			"spread": 0.045, "ammo": 5, "proj_shield": 2.2, "proj": "axe", "axe_art": 3}},
	# 短劍：投矛兵的副武器（丟完投矛後用）
	{"id": "short_sword", "name": "短劍", "layer": "sword", "player": false,
		"troop": {"reach": 1.35, "dmg_min": 9.0, "dmg_max": 13.0, "cd_min": 0.85, "cd_max": 1.2, "arc_deg": 100.0, "max_targets": 1}},
	# 長柄刀（B 國長柄兵）：雙手長柄揮砍，距離長、範圍大，能截停騎兵（比長槍弱）
	{"id": "glaive", "prof": "polearm", "name": "長柄刀", "shield_dmg": 1.4, "break_dmg": 0.5, "break_react": "heavy", "layer": "glaive", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.6, "block_angle_deg": 55.0, "player": false,
		"reach": 2.2, "damage": 34.0, "windup": 0.32, "swing": 0.2, "recover": 0.38, "arc_deg": 140.0, "max_targets": 3,
		"knockback": 1.2, "min_dist": 1.0, "close_mult": 0.5, "attack_move": 0.4,
		"troop": {"reach": 2.2, "dmg_min": 13.0, "dmg_max": 19.0, "cd_min": 1.5, "cd_max": 2.0, "arc_deg": 130.0, "max_targets": 2,
			"knock": 1.2, "min_dist": 1.0, "close_mult": 0.6, "backoff": true, "vs_cavalry": 1.2, "set_spear": 0.8, "set_slow": 0.4}},
	# 高品質雙手斧（D 國精銳狂戰士）：同一把雙手斧，鍛造好一點、傷害高一點
	# 2026-12-14 跟雙手斧一起改：破盾 2.4、破甲 0.25、傷害 19～26 → 19～27、最多 3 人、扇形 120°
	{"id": "axe_ts_fine", "prof": "two_hand", "name": "精製雙手斧", "shield_dmg": 2.4, "break_dmg": 0.6, "break_react": "heavy", "armor_pierce": 0.25, "layer": "axe_ts", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.55, "block_angle_deg": 55.0, "player": false,
		"troop": {"reach": 1.7, "dmg_min": 19.0, "dmg_max": 27.0, "cd_min": 1.7, "cd_max": 2.3, "arc_deg": 120.0, "max_targets": 3, "knock": 1.4}},
	# 重型騎槍（A 國重裝騎士）：平舉刺得更重
	{"id": "lance_heavy", "prof": "polearm", "name": "重型騎槍", "layer": "spear", "player": false,
		"couch_dmg": 18.0, "couch_per_speed": 3.4, "couch_shield": 3.0, "couch_break": 0.35, "kind": "thrust", "anim": "thrust",
		"troop": {"reach": 2.1, "dmg_min": 12.0, "dmg_max": 17.0, "arc_deg": 40.0, "max_targets": 1, "charge_mult": 1.4}},
	# 高品質騎槍（A 國皇家騎士）
	{"id": "lance_fine", "prof": "polearm", "name": "精製騎槍", "layer": "spear", "player": false,
		"couch_dmg": 20.0, "couch_per_speed": 3.6, "couch_shield": 3.2, "couch_break": 0.35, "kind": "thrust", "anim": "thrust",
		"troop": {"reach": 2.1, "dmg_min": 13.0, "dmg_max": 18.0, "arc_deg": 40.0, "max_targets": 1, "charge_mult": 1.45}},
	# ===== 2026-12-13 第二輪（Leo：A 騎士線隨機配武器、B 刀與陌刀、遠程兵近戰武器）=====
	# 刀（B 國）：比劍慢、傷害高
	{"id": "dao", "name": "刀", "layer": "sword", "player": false, "shield_dmg": 1.1, "break_dmg": 0.3, "crit": 0.01,
		"troop": {"reach": 1.5, "dmg_min": 12.0, "dmg_max": 18.0, "cd_min": 1.0, "cd_max": 1.45, "arc_deg": 110.0, "max_targets": 2}},
	# 陌刀（B 國陌刀兵）：雙手長刀。2026-12-14 重新定位（陣線防禦與反衝鋒）：距離長的大橫掃（2.15 → 2.35、扇形 165° → 140°、最多 3 人，
	# 傷害不變，單體每秒約 9.8）；截停刺中 ×1.0 → ×1.4；砍中「正朝自己衝鋒」的騎兵傷害 ×1.8、馬速剩 0.6（衝鋒被砍斷）。
	# 打一般移動、被追著跑的騎兵沒有加成（vs_cavalry 1.0），被側面背後打照樣吃虧（截停與加成都要正面）
	# 2026-12-19 Leo：玩家也能用陌刀（選單勾選、Q 切換），外型照參考圖改成獨立圖層 modao（長直刀＋黑柄金箍＋圓鐔）。
	# 玩家版同定位： 140° 大橫掃、一刀最多 3 人；步行砍中衝鋒中的騎兵馬速剩 0.6，
	# 而且騎兵正朝自己衝來時傷害 ×1.4（player_vs_charge；士兵是 ×1.8，玩家另外有迎面速度加成所以低一點）
	{"id": "modao", "prof": "two_hand", "name": "陌刀", "shield_dmg": 1.4, "break_dmg": 0.5, "break_react": "heavy", "layer": "modao", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.65, "block_angle_deg": 60.0,
		"reach": 2.2, "damage": 34.0, "speed_damage": 3.5,
		"windup": 0.30, "swing": 0.20, "recover": 0.36, "arc_deg": 140.0, "max_targets": 3,
		"knockback": 1.3, "min_dist": 0.9, "close_mult": 0.55, "attack_move": 0.4, "intercept_slow": 0.6, "player_vs_charge": 1.4,
		"troop": {"reach": 2.2, "dmg_min": 17.0, "dmg_max": 24.0, "cd_min": 1.8, "cd_max": 2.4, "arc_deg": 140.0, "max_targets": 3,
			"knock": 1.3, "set_spear": 1.4, "set_slow": 0.45, "vs_charge": 1.8, "charge_stop": 0.6}},
	# 騎兵在馬上用的單手、雙手武器（A 國騎士線；落馬後換成步兵版：劍、大劍、單手長柄斧、單手錘）
	{"id": "cav_greatsword", "prof": "two_hand", "name": "騎兵大劍", "shield_dmg": 1.3, "break_dmg": 0.5, "break_react": "heavy", "layer": "greatsword", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.7, "block_angle_deg": 60.0, "reach": 2.0, "damage": 32.0,
		"windup": 0.28, "swing": 0.20, "recover": 0.32, "arc_deg": 170.0, "max_targets": 5, "knockback": 1.3, "attack_move": 0.4, "intercept_slow": 0.5,
		"troop": {"reach": 2.0, "dmg_min": 15.0, "dmg_max": 21.0, "cd_min": 1.6, "cd_max": 2.2, "arc_deg": 160.0, "max_targets": 2, "knock": 1.3,
			"foot": {"max_targets": 4, "set_spear": 1.0, "set_slow": 0.5}}},
	{"id": "cav_axe", "name": "騎兵戰斧", "shield_dmg": 1.6, "break_dmg": 0.5, "break_react": "heavy", "layer": "axe_hl",
		"reach": 1.5, "damage": 27.0, "windup": 0.22, "swing": 0.16, "recover": 0.28, "arc_deg": 100.0, "max_targets": 2, "knockback": 1.2,
		"troop": {"reach": 1.5, "dmg_min": 12.0, "dmg_max": 17.0, "cd_min": 1.0, "cd_max": 1.4, "arc_deg": 100.0, "max_targets": 2, "knock": 1.2}},
	# 2026-12-27 D 斯卡德海姆山貓騎士：騎兵戰斧的長柄版，只長 15 公分
	{"id": "lynx_axe", "name": "山貓爪斧", "shield_dmg": 1.6, "break_dmg": 0.5, "break_react": "heavy", "layer": "axe_hl", "player": false,
		"troop": {"reach": 1.65, "dmg_min": 12.0, "dmg_max": 17.0, "cd_min": 1.0, "cd_max": 1.4, "arc_deg": 100.0, "max_targets": 2, "knock": 1.2}},
	# 2026-12-27 A 鐵岩騎士專屬：錘頭更重的單手錘，專門對付重甲（破甲 0.33 同雙手錘，騎兵錘是 0.18）；出手慢一點。落馬後拿同一把
	{"id": "ironrock_mace", "name": "鐵岩錘", "shield_dmg": 1.3, "armor_pierce": 0.33, "break_dmg": 0.5, "break_react": "blunt", "layer": "mace_hl", "player": false,
		"troop": {"reach": 1.5, "dmg_min": 14.0, "dmg_max": 18.0, "cd_min": 1.0, "cd_max": 1.4, "arc_deg": 100.0, "max_targets": 2, "knock": 2.2,
			"foot": {"cd_min": 1.05, "cd_max": 1.45}}},
	{"id": "cav_mace", "name": "騎兵錘", "shield_dmg": 1.2, "armor_pierce": 0.18, "break_dmg": 0.5, "break_react": "blunt", "layer": "mace_hl",
		"reach": 1.5, "damage": 20.0, "windup": 0.18, "swing": 0.15, "recover": 0.25, "arc_deg": 100.0, "max_targets": 2, "knockback": 2.0,
		"troop": {"reach": 1.5, "dmg_min": 11.0, "dmg_max": 15.0, "cd_min": 0.9, "cd_max": 1.3, "arc_deg": 100.0, "max_targets": 2, "knock": 2.0,
			"foot": {"cd_min": 0.95, "cd_max": 1.35}}},
	# ===== 2026-12-16 C 伊斯卡爾王國、E 艾森哈特王國（品質用新的裝備條目表現，不用倍率；畫面沿用同類武器的圖層；示意數值，待量測）=====
	# 優質弓（C 伊斯卡爾弓箭手）：比普通弓遠一點、重一點
	{"id": "bow_fine", "prof": "bow", "name": "優質弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 44.0, "proj_dmg": 1.1, "pcrit": 0.02, "pierce": 0.05, "ammo": 25}},
	# 頂級強弓（C 伊斯卡爾王室弓手）：射程最遠、箭最重的弓（射速跟一般弓一樣，射得快靠熟練度）
	{"id": "bow_strong_fine", "prof": "bow", "name": "頂級強弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 50.0, "proj_dmg": 1.4, "pcrit": 0.02, "pierce": 0.15, "ammo": 25}},
	# ===== 2026-12-17 騎弓（C 伊斯卡爾王國馴鹿偵查兵、雪鹿游騎兵；騎兵拿弓 = 騎射，見 BattleManager 的 HA_*）=====
	# 騎弓：短一點、輕一點的弓，在馬背上射。射程比步弓短、散布大一點（馬背不穩）；射速跟一般弓一樣
	{"id": "horse_bow", "prof": "bow", "name": "騎弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 36.0, "proj_dmg": 1.15, "pcrit": 0.02, "pierce": 0.1, "spread": 0.045, "ammo": 25}},
	# 優質騎弓（雪鹿游騎兵）
	{"id": "horse_bow_fine", "prof": "bow", "name": "優質騎弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 40.0, "proj_dmg": 1.3, "pcrit": 0.02, "pierce": 0.15, "spread": 0.04, "ammo": 25}},
	# 優質單手劍（E 艾森哈特步兵；C 伊斯卡爾精銳衛士的優質單手武器）
	{"id": "sword_fine", "name": "優質單手劍", "layer": "sword", "player": false,
		"troop": {"reach": 1.45, "dmg_min": 11.0, "dmg_max": 16.0, "cd_min": 0.85, "cd_max": 1.25, "arc_deg": 110.0, "max_targets": 2}},
	# 鋼鐵劍（E 高品質／頂級單手劍）：傷害高一點、略能破甲
	{"id": "steel_sword", "name": "鋼鐵劍", "layer": "sword", "player": false, "shield_dmg": 1.1, "armor_pierce": 0.1,
		"troop": {"reach": 1.5, "dmg_min": 12.0, "dmg_max": 18.0, "cd_min": 0.85, "cd_max": 1.25, "arc_deg": 110.0, "max_targets": 2}},
	# 鋼鐵戰斧（E 艾森哈特重步兵）：單手戰斧的鋼鐵版，破盾、破甲好一點
	{"id": "steel_axe", "name": "鋼鐵戰斧", "shield_dmg": 1.7, "break_dmg": 0.5, "break_react": "heavy", "armor_pierce": 0.15, "layer": "axe_hl", "player": false,
		"troop": {"reach": 1.5, "dmg_min": 13.0, "dmg_max": 18.0, "cd_min": 1.0, "cd_max": 1.4, "arc_deg": 100.0, "max_targets": 2, "knock": 1.1}},
	# 鋼鐵騎兵長劍（E 艾森哈特重裝騎士）／頂級鋼鐵長劍（E 艾森哈特禁衛騎士）
	{"id": "cav_steel_sword", "name": "鋼鐵騎兵長劍", "layer": "sword", "player": false, "shield_dmg": 1.1, "armor_pierce": 0.1,
		"troop": {"reach": 1.6, "dmg_min": 13.0, "dmg_max": 18.0, "cd_min": 0.9, "cd_max": 1.3, "arc_deg": 110.0, "max_targets": 2,
			"foot": {"cd_min": 0.85, "cd_max": 1.25}}},
	{"id": "cav_steel_master", "name": "頂級鋼鐵長劍", "layer": "sword", "player": false, "shield_dmg": 1.2, "armor_pierce": 0.15,
		"troop": {"reach": 1.6, "dmg_min": 14.0, "dmg_max": 20.0, "cd_min": 0.9, "cd_max": 1.3, "arc_deg": 110.0, "max_targets": 2,
			"foot": {"cd_min": 0.85, "cd_max": 1.25}}},
	# 頂級鋼鐵重騎槍（E 艾森哈特禁衛騎士）：平舉刺得最重
	{"id": "steel_lance", "prof": "polearm", "name": "頂級鋼鐵重騎槍", "layer": "spear", "player": false,
		"couch_dmg": 22.0, "couch_per_speed": 3.8, "couch_shield": 3.4, "couch_break": 0.4, "kind": "thrust", "anim": "thrust",
		"troop": {"reach": 2.15, "dmg_min": 14.0, "dmg_max": 19.0, "arc_deg": 40.0, "max_targets": 1, "charge_mult": 1.5}},
	# 優質弩（E 精銳弩兵）、頂級鋼鐵重弩（E 艾森哈特王室重弩兵）：單發更重、更穿甲；上弦時間跟同類一樣（Leo：裝填不必頂尖）
	{"id": "crossbow_fine", "prof": "crossbow", "name": "優質弩", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "crossbow", "kind": "bow", "anim": "xbow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 48.0, "shot_cd_min": 4.6, "shot_cd_max": 5.6, "shot_anim": 3.8, "reload": true, "proj_dmg": 1.95, "pcrit": 0.02, "pierce": 0.5,
			"spread": 0.02, "ammo": 30, "proj_shield": 1.1, "proj": "bolt"}},
	{"id": "steel_heavy_crossbow", "prof": "crossbow", "name": "頂級鋼鐵重弩", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "crossbow", "kind": "bow", "anim": "xbow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 54.0, "shot_cd_min": 7.0, "shot_cd_max": 8.4, "shot_anim": 5.8, "reload": true, "proj_dmg": 2.9, "pcrit": 0.01, "pierce": 0.6,
			"spread": 0.02, "ammo": 30, "proj_shield": 1.5, "proj": "bolt"}},
	# ===== 2026-12-23 B 國的弩（Leo：B 的弩跟 A 不同，射速較快；E 高階兵的弩傷害更高、射速略慢於 B；名字 2027-01-02 Leo 從「東方」改成「承胤」）=====
	# 單發比同級的弩輕一點，上弦快約一成
	{"id": "crossbow_b", "prof": "crossbow", "name": "承胤弩", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "crossbow", "kind": "bow", "anim": "xbow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 46.0, "shot_cd_min": 4.0, "shot_cd_max": 5.0, "shot_anim": 3.3, "reload": true, "proj_dmg": 1.6, "pcrit": 0.02, "pierce": 0.5,
			"spread": 0.02, "ammo": 30, "proj_shield": 1.0, "proj": "bolt"}},
	{"id": "heavy_crossbow_b", "prof": "crossbow", "name": "承胤重弩", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "crossbow", "kind": "bow", "anim": "xbow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 52.0, "shot_cd_min": 6.1, "shot_cd_max": 7.3, "shot_anim": 5.0, "reload": true, "proj_dmg": 2.3, "pcrit": 0.01, "pierce": 0.5,
			"spread": 0.022, "ammo": 30, "proj_shield": 1.4, "proj": "bolt"}},
	# ===== 2026-12-24 鴻翼背嵬（B 國長城派系領主的兵；背在身上的第二把武器；箭數 Leo 2026-12-27：弩 20、弓 15）=====
	# 神臂弓：腳踏上弦的強弩，射程、上弦跟承胤重弩一樣，每一箭更痛、更穿甲、更準（Leo 2027-01-02 調強：傷害 2.0 → 2.5、上弦快 5%）。鴻翼戟衛與承胤精銳重弩兵用
	{"id": "shenbi_xbow", "prof": "crossbow", "name": "神臂弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "crossbow", "kind": "bow", "anim": "xbow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 52.0, "shot_cd_min": 6.1, "shot_cd_max": 7.3, "shot_anim": 5.0, "reload": true, "proj_dmg": 2.5, "pcrit": 0.01, "pierce": 0.6,
			"spread": 0.02, "ammo": 20, "proj_shield": 1.4, "proj": "bolt"}},
	# 騎兵硬弓：馬背上拉的硬弓，箭重；射速跟一般弓一樣
	{"id": "cav_hard_bow", "prof": "bow", "name": "硬弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 40.0, "proj_dmg": 1.35, "pcrit": 0.02, "pierce": 0.2, "spread": 0.04, "ammo": 15}},
	# ===== 2026-12-25 謝冬、許忠的武器（Leo 指定「梨花開山斧」與「藏在背後的弩，精準無比」；數值是起始值，待量測）=====
	# 開山斧：馬上掄的雙手大斧。跟騎兵大劍同一級，揮得慢一點、範圍小一點，換來雙手斧的破盾與破甲
	{"id": "cav_great_axe", "prof": "two_hand", "name": "開山斧", "shield_dmg": 2.2, "armor_pierce": 0.2, "break_dmg": 0.6, "break_react": "heavy", "layer": "axe_ts", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "player": false,
		"troop": {"reach": 1.8, "dmg_min": 17.0, "dmg_max": 24.0, "cd_min": 1.8, "cd_max": 2.4, "arc_deg": 130.0, "max_targets": 2, "knock": 1.5,
			"foot": {"cd_min": 1.7, "cd_max": 2.3, "max_targets": 3}}},
	# ===== 2026-12-31 凌鎮嶽由電腦操控時的武器（Leo：沿用玩家操控的模型）。玩家那把在 HeroDefs；這裡照「孤鴻斬比玩家大劍、震天弓比玩家的弓」的差距，套到士兵的大劍與弓上；
	# 孤鴻斬再加重、揮快、破甲 25%，讓他單挑是最強的領主之一（Leo：全遊戲最強領主之一），量測見 README。=====
	{"id": "cav_guhong_zhan", "prof": "two_hand", "name": "孤鴻斬", "shield_dmg": 1.3, "armor_pierce": 0.25, "break_dmg": 0.5, "break_react": "heavy", "layer": "greatsword", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "player": false,
		"troop": {"reach": 2.25, "dmg_min": 22.0, "dmg_max": 30.0, "cd_min": 1.2, "cd_max": 1.6, "arc_deg": 210.0, "max_targets": 3, "knock": 1.7,
			"foot": {"max_targets": 5}}},
	{"id": "zhentian_bow_troop", "prof": "bow", "name": "震天弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 46.0, "proj_dmg": 1.6, "pcrit": 0.02, "pierce": 0.15, "spread": 0.03, "ammo": 20}},
	# 騎戟（夥伴彭季楚，Leo 2026-12-31）：馬上掄的戟，跟騎兵大劍同一級，長一點、慢一點、一次掃的範圍窄（起始值，待量測）。他另外帶一把騎兵大劍，馬上步戰都會換（TroopTree 的 second）
	{"id": "cav_ji", "prof": "polearm", "name": "騎戟", "shield_dmg": 1.6, "armor_pierce": 0.05, "break_dmg": 0.5, "break_react": "heavy", "layer": "axe_tl", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "player": false,
		"troop": {"reach": 2.2, "dmg_min": 15.0, "dmg_max": 21.0, "cd_min": 1.7, "cd_max": 2.3, "arc_deg": 100.0, "max_targets": 2, "knock": 1.4}},
	# 雙手巨錘（韓書，Leo 2026-12-27）：馬上掄的長柄大錘。跟開山斧同一級，慢一點，不破盾改破甲、擊退多（起始值，待量測）
	{"id": "cav_great_hammer", "prof": "two_hand", "name": "巨錘", "shield_dmg": 1.5, "armor_pierce": 0.33, "break_dmg": 0.5, "break_react": "blunt", "layer": "mace_ts", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "player": false,
		"troop": {"reach": 1.7, "dmg_min": 17.0, "dmg_max": 24.0, "cd_min": 1.9, "cd_max": 2.5, "arc_deg": 130.0, "max_targets": 2, "knock": 3.2,
			"foot": {"cd_min": 1.7, "cd_max": 2.3}}},
	# 騎弩：馬上用的輕弩，射得準、能穿甲，上弦比弓慢很多，箭帶得少。動作與圖層借用騎射的弓（馬背上沒有踩鐙上弦的動作）
	{"id": "cav_xbow", "prof": "crossbow", "name": "騎弩", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 42.0, "shot_cd_min": 4.4, "shot_cd_max": 5.4, "proj_dmg": 1.7, "pcrit": 0.03, "pierce": 0.5, "spread": 0.012, "ammo": 12, "proj_shield": 1.0, "proj": "bolt",
			"foot": {"layer": "crossbow", "anim": "xbow", "reload": true, "shot_anim": 3.6}}},
	# 精製戟：長戟的好鋼版。截得住騎兵但沒有反騎兵加成（專剋騎兵的是長槍兵），打步兵、騎兵都行
	{"id": "ji_fine", "prof": "polearm", "name": "精製長戟", "shield_dmg": 1.6, "break_dmg": 0.5, "break_react": "heavy", "armor_pierce": 0.05, "layer": "axe_tl", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "player": false,
		"troop": {"reach": 2.4, "dmg_min": 14.0, "dmg_max": 19.0, "cd_min": 1.6, "cd_max": 2.1, "arc_deg": 70.0, "max_targets": 2,
			"knock": 1.4, "min_dist": 1.0, "close_mult": 0.6, "backoff": true, "vs_cavalry": 1.0, "set_spear": 0.8, "set_slow": 0.55, "cav_pierce": 0.1}},
	# 鴻翼橫刀（鴻翼戟衛；2027-01-03 改名，原本叫精製橫刀）：比刀利一點、略能破甲
	{"id": "dao_fine", "name": "鴻翼橫刀", "layer": "sword", "player": false, "shield_dmg": 1.1, "break_dmg": 0.3, "crit": 0.01, "armor_pierce": 0.1,
		"troop": {"reach": 1.5, "dmg_min": 13.0, "dmg_max": 19.0, "cd_min": 0.95, "cd_max": 1.35, "arc_deg": 110.0, "max_targets": 2}},
	# ===== 2026-12-24 蠻族（兵種線草案的起始值，待量測）=====
	# 長距騎弓（蒼原遊牧的鷹眼騎射）：優質騎弓的射程再遠一點、準一點
	{"id": "horse_bow_long", "prof": "bow", "name": "長距騎弓", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 44.0, "proj_dmg": 1.3, "pcrit": 0.02, "pierce": 0.15, "spread": 0.035, "ammo": 25}},
	# 輕弩、精製輕弩（裂海山嶺）：射程短一點、上弦快；2026-12-24 Leo 定案：單發比普通弩輕約一成、破甲 45%
	{"id": "light_crossbow", "prof": "crossbow", "name": "輕弩", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "crossbow", "kind": "bow", "anim": "xbow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 40.0, "shot_cd_min": 3.4, "shot_cd_max": 4.2, "shot_anim": 2.8, "reload": true, "proj_dmg": 1.55, "pcrit": 0.02, "pierce": 0.45,
			"spread": 0.022, "ammo": 30, "proj_shield": 0.8, "proj": "bolt"}},
	{"id": "light_crossbow_fine", "prof": "crossbow", "name": "精製輕弩", "shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none", "layer": "crossbow", "kind": "bow", "anim": "xbow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5, "player": false,
		"troop": {"range": 46.0, "shot_cd_min": 3.4, "shot_cd_max": 4.2, "shot_anim": 2.8, "reload": true, "proj_dmg": 1.78, "pcrit": 0.02, "pierce": 0.45,
			"spread": 0.02, "ammo": 30, "proj_shield": 0.8, "proj": "bolt"}},
	# 暗殺短刃（裂海山嶺的蛇影刺客）：距離短、出手快、單發輕，靠穿隙爆擊（35%，無視盔甲、×2.5）對付重甲；沒有破甲
	# 2026-12-24 Leo：原本是破甲 65%、傷害 19～26
	{"id": "piercing_blade", "name": "暗殺短刃", "layer": "sword", "player": false, "crit": 0.35,
		"troop": {"reach": 1.3, "dmg_min": 14.0, "dmg_max": 15.0, "cd_min": 0.75, "cd_max": 1.05, "arc_deg": 90.0, "max_targets": 1}},
	# ===== 測試武器（2027-01-01 Leo）：玩家還沒有的近戰武器，只有「測試武器」場景（WeaponTest）拿得到，攻擊距離由那裡決定 =====
	# 其他數值同玩家的單手劍、大劍，才比得出距離的差別
	{"id": "test_dagger", "name": "短刀", "layer": "dagger", "player": false, "test": true, "reach": 1.25, "damage": 14.0, "max_targets": 1, "arc_deg": 90.0},
	# ===== 2027-01-03 承胤步兵線（Leo：升階要換武器；精製 = 同一個模型的升級版，只加數值與金飾）=====
	# 出手、距離、人數都跟原本的長槍、刀、陌刀一樣，只加傷害，第 4 階再加 5% 破甲。反騎兵加成在兵種（nation_b.gd 的 HEAVY_SPEAR_OVER），不在武器
	# 長槍與陌刀玩家撿到可以用（原本那把就能用），畫面沿用玩家的長槍、陌刀；刀跟原本一樣只能賣
	{"id": "spear_b", "prof": "polearm", "name": "承胤長槍", "layer": "spear", "kind": "thrust", "anim": "thrust",
		"reach": 2.1, "damage": 24.0, "speed_damage": 4.2,
		"windup": 0.20, "swing": 0.14, "recover": 0.30, "max_targets": 2,
		"min_dist": 1.1, "close_mult": 0.35, "stuck": true, "intercept_slow": 0.25,
		"couch_dmg": 14.0, "couch_per_speed": 3.0, "couch_shield": 3.0, "couch_break": 0.3,
		"troop": {"reach": 2.1, "dmg_min": 11.0, "dmg_max": 16.0, "cd_min": 1.0, "cd_max": 1.4, "arc_deg": 30.0, "max_targets": 1,
			"min_dist": 1.5, "close_mult": 0.75, "backoff": true, "set_spear": 1.0, "set_slow": 0.25}},
	{"id": "spear_b_fine", "prof": "polearm", "name": "承胤精製長槍", "layer": "spear", "kind": "thrust", "anim": "thrust",
		"reach": 2.1, "damage": 25.5, "speed_damage": 4.2,
		"windup": 0.20, "swing": 0.14, "recover": 0.30, "max_targets": 2,
		"min_dist": 1.1, "close_mult": 0.35, "stuck": true, "intercept_slow": 0.25,
		"couch_dmg": 14.0, "couch_per_speed": 3.0, "couch_shield": 3.0, "couch_break": 0.3,
		"troop": {"reach": 2.1, "dmg_min": 12.0, "dmg_max": 17.0, "cd_min": 1.0, "cd_max": 1.4, "arc_deg": 30.0, "max_targets": 1,
			"min_dist": 1.5, "close_mult": 0.75, "backoff": true, "set_spear": 1.0, "set_slow": 0.25}},
	{"id": "dao_b", "name": "承胤橫刀", "layer": "sword", "player": false, "shield_dmg": 1.1, "break_dmg": 0.3, "crit": 0.01,
		"troop": {"reach": 1.5, "dmg_min": 13.0, "dmg_max": 19.0, "cd_min": 1.0, "cd_max": 1.45, "arc_deg": 110.0, "max_targets": 2}},
	{"id": "dao_b_fine", "name": "承胤精製橫刀", "layer": "sword", "player": false, "shield_dmg": 1.1, "break_dmg": 0.3, "crit": 0.01, "armor_pierce": 0.05,
		"troop": {"reach": 1.5, "dmg_min": 13.0, "dmg_max": 19.0, "cd_min": 1.0, "cd_max": 1.45, "arc_deg": 110.0, "max_targets": 2}},
	{"id": "modao_fine", "prof": "two_hand", "name": "精製陌刀", "shield_dmg": 1.4, "break_dmg": 0.5, "break_react": "heavy", "armor_pierce": 0.05, "layer": "modao", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.65, "block_angle_deg": 60.0,
		"reach": 2.2, "damage": 36.5, "speed_damage": 3.5,
		"windup": 0.30, "swing": 0.20, "recover": 0.36, "arc_deg": 140.0, "max_targets": 3,
		"knockback": 1.3, "min_dist": 0.9, "close_mult": 0.55, "attack_move": 0.4, "intercept_slow": 0.6, "player_vs_charge": 1.4,
		"troop": {"reach": 2.2, "dmg_min": 18.0, "dmg_max": 26.0, "cd_min": 1.8, "cd_max": 2.4, "arc_deg": 140.0, "max_targets": 3,
			"knock": 1.3, "set_spear": 1.4, "set_slow": 0.45, "vs_charge": 1.8, "charge_stop": 0.6}},
]
static var _resolved: Array = []


## 第 i 把武器（已補上預設值）
static func get_def(i: int) -> Dictionary:
	if _resolved.is_empty():
		for d in ALL:
			var r: Dictionary = DEFAULT.duplicate()
			r.merge(d, true)
			_resolved.append(r)
	return _resolved[posmod(i, ALL.size())]


static func count() -> int:
	return ALL.size()


## 玩家可以用的武器數量（編號不一定連號，要逐一列出請用 player_indices()）
static func player_count() -> int:
	var n := 0
	for d in ALL:
		if d.get("player", true):
			n += 1
	return n


## 玩家可以用的武器編號（照表的順序；選單與 Q 循環切換用）
static func player_indices() -> Array:
	var out := []
	for i in ALL.size():
		if ALL[i].get("player", true):
			out.append(i)
	return out


static func is_player(i: int) -> bool:
	return i >= 0 and i < ALL.size() and ALL[i].get("player", true)


## 用 id 找武器（已補上預設值）；找不到回傳空字典
static func by_id(id: String) -> Dictionary:
	for i in ALL.size():
		if ALL[i]["id"] == id:
			return get_def(i)
	return {}


static func index_of(id: String) -> int:
	for i in ALL.size():
		if ALL[i]["id"] == id:
			return i
	return 0


## 一行說明（換武器時的提示）
static func summary(d: Dictionary) -> String:
	if d["kind"] == "bow":
		return Lang.t("{0}：按住左鍵拉弓、放開射出（拉滿 {1} 秒，傷害 {2}～{3}）；F 切換肩後／第一人稱瞄準", [
			d["name"], "%.1f" % d["draw_time"], int(d["arrow_dmg_min"]), int(d["arrow_dmg_max"])])
	var guard := "右鍵舉盾"
	if d["block"] == "weapon":
		guard = "沒有盾，右鍵用武器格擋（擋不了箭）"
	var extra := ""                     # 逐段查表再接起來，每一段都是完整的附註
	if d["stuck"]:
		extra = Lang.t("，貼太近會卡住")
	elif float(d["min_dist"]) > 0.0:
		extra = Lang.t("，貼太近傷害減半")
	if float(d["couch_dmg"]) > 0.0:
		extra += Lang.t("；騎馬奔馳約 1 秒自動平舉騎槍衝刺")
	return Lang.t("{0}（{1}）：距離 {2} m、傷害 {3}、最多 {4} 人{5}；{6}", [
		d["name"], "單手" if int(d["hands"]) == 1 else "雙手", "%.1f" % float(d["reach"]), int(d["damage"]),
		int(d["max_targets"]), extra, guard])
