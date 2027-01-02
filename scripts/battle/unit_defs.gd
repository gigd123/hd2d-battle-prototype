class_name UnitDefs
extends RefCounted
## 士兵的「裝備」資料表（資料驅動）。
##
## 兵種（TroopDefs，scripts/battle/troop_defs.gd）決定身體：生命、速度、半徑、AI 類型（近戰／弓兵／騎兵）。
## 裝備由這幾張表組成「武器配置」（ALL）：
##   武器     WeaponDefs（scripts/combat/weapon_defs.gd），跟玩家共用同一張表；士兵讀每把武器的 troop 數值
##   SHIELDS  盾：擋近戰、擋箭、舉盾效果（"none" = 沒有盾）；同一面盾配什麼武器都擋一樣
##   ARMORS   盔甲：頭、身體、手、腳四個部位，各部位的減傷比例加起來（最多 ARMOR_CAP）
##   ALL      武器配置 = 主武器 + 盾 + 四部位盔甲 + 副武器，屬於哪個兵種
## 每個配置只屬於一個兵種，所以「配置編號」同時也是士兵圖集的編號（畫面依它組圖）。
## 戰鬥程式只看 get_def() 攤平後的結果。
##
## 攤平後的欄位（沒寫的用 DEFAULT）：
##   unit          屬於哪個兵種（0 步兵、1 弓兵、2 騎兵、3 劍盾兵［攻城戰守方專用］）
##   layer / anim  預渲染圖層與動作組（"swing" 揮砍、"thrust" 前刺、"heavy" 雙手重擊、"bow"）
##   shield        有沒有盾（畫面）；block = 正面近戰擋下機率；arrow_mult = 正面中箭的傷害倍率
##   reach         近戰攻擊距離（公尺）
##   dmg_min/max   每一擊的傷害範圍；cd_min/max = 出手間隔（秒）
##   arc_deg       揮砍角度：出手那一刻，正前方這個角度內、距離內的敵人都可能被砍到
##   max_targets   一擊最多命中幾人
##   accuracy      每個目標的命中率（代表閃避、擦過，沒有實際格擋動作前先用機率）
##   min_dist      目標比這更近：傷害 × close_mult；backoff = 會往後退拉開距離（長槍）
##   knock         擊退倍率
##   vs_cavalry    打騎兵的傷害倍率（長槍類較高；不管騎兵在幹嘛都算）
##   vs_charge / charge_stop   砍中「正朝自己衝鋒」的騎兵：傷害 × vs_charge、馬速剩 charge_stop（陌刀；追著跑走的騎兵不算）
##   cav_pierce    只對騎兵的近戰破甲（長戟的槍尖對騎士的盔甲；和 armor_pierce 取大的）
##   crit / pcrit  穿隙爆擊率：近戰（WeaponDefs 上層欄位）／投射物（troop 欄位）。爆擊無視盔甲，倍率見 BattleManager.CRIT_MULT
##   armor_pierce  近戰破甲：打到有盔甲的人時，盔甲減傷只剩 (1 − armor_pierce)（雙手斧的重擊；WeaponDefs 上層欄位，玩家也用）
##   charge_mult   騎兵衝撞的傷害倍率（騎槍較高）
##   guard_arrow   舉盾時，從舉盾方向（左右各 60° 內）射來的箭的傷害倍率（有盾的配置才有）
##   guard_block   舉盾時，從舉盾方向來的近戰被擋下的機率
##   guard_charge  舉盾時，從舉盾方向撞來的騎兵衝撞（傷害、擊退）倍率
##   set_spear     長槍截停：衝鋒的騎兵從正面（面向左右各 60° 內）衝進攻擊距離時，被刺中的傷害倍率（0 = 不會截停；攻擊距離還要至少 1.9）
##   set_slow      長槍截停：截停後馬速剩多少（長槍 0.25、大劍 0.5）
##   armor_reduce  盔甲總減傷（0～ARMOR_CAP，領主與夥伴 ARMOR_CAP_HERO）：這個人受到的所有傷害（近戰、箭、衝撞、玩家）× (1 − armor_reduce)
##   foot_bow      騎射手自己下馬後拿弓步戰的配置（-1 = 沒有）；落馬照 dismount
##   dismount      落馬後換成哪個配置的編號（-1 = 沒有；騎兵配置才有，見 ALL 的 "dismount"）
##   broken        盾被打破後換成哪個配置的編號（-1 = 沒有盾或不會破；同一把武器、沒有盾，見 ALL 的 "broken"）
##   shield_hp     盾牌最大耐久（0 = 沒有盾或不會破；攻城戰也算耐久，2026-12-16 起）
##   shield_dmg / break_dmg / break_react   這個配置的近戰武器破盾能力（WeaponDefs 的同名欄位；弓兵用副武器短刀的）
##   charge_shield / charge_break           騎兵衝撞撞在盾上的破盾能力（WeaponDefs 的同名欄位）
##   couch_dmg / couch_per_speed / couch_shield / couch_break   平舉騎槍衝刺（WeaponDefs 的同名欄位；couch_dmg 0 = 不會）
##   shield_layer  畫面用哪個盾的圖層（"shield" 一般圓盾、"pavise" 方盾）
##   art_layer     新美術畫哪個武器圖層（國家檔的 weapon_art，例如 B 國的刀畫橫刀）；"" = 照 layer
##   weapon_id / shield_id / sidearm_id / armor   組成這個配置的裝備（沒有副武器是 ""；armor 是四部位的字典）
##   prof          熟練度（五類，0～100；只加快出手）。手寫配置 = 兵種表 TroopDefs 的 prof（目前全 0）；升級樹的兵種看階級
##   hp_mult       生命倍率（升級樹的體魄；手寫配置 1.0）
##   horse         騎的馬（TroopDefs.HORSES 的 id；"" = 步行）。手寫配置 = 兵種原本的馬
##   tree / faction / troop / tier   升級樹的兵種才有（TroopTree 生成，id = "tt:國家:兵種"）
const DEFAULT := {
	"id": "?", "name": "?", "unit": 0, "layer": "sword", "anim": "swing", "shield": false,
	"block": 0.0, "arrow_mult": 1.0, "reach": 1.5, "dmg_min": 10.0, "dmg_max": 15.0,
	"cd_min": 1.2, "cd_max": 1.8, "arc_deg": 100.0, "max_targets": 2, "accuracy": 0.75,
	"min_dist": 0.0, "close_mult": 1.0, "backoff": false, "knock": 1.0, "vs_cavalry": 1.0,
	"charge_mult": 1.0, "hidden": false, "guard_arrow": 1.0, "guard_block": 0.0, "guard_charge": 1.0,
	"set_spear": 0.0, "set_slow": 0.25, "shield_hp": 0.0, "shield_mat": "", "break_fx": "",
	"couch_dmg": 0.0, "couch_per_speed": 0.0, "couch_shield": 1.0, "couch_break": 0.3, "shield_layer": "shield",
	# 遠程（2026-12-13，弩、投矛；欄位說明見 WeaponDefs 的「遠程武器的士兵欄位」）。預設 = 原本的弓
	"range": 42.0, "shot_cd_min": 2.4, "shot_cd_max": 3.2, "shot_anim": 0.6, "proj_dmg": 1.0, "pierce": 0.0,
	"spread": 0.035, "ammo": 0, "proj_shield": -1.0, "proj": "arrow", "axe_art": 0, "reload": false,
	# 雙手武器重新定位（2026-12-14；欄位說明見 WeaponDefs）。預設 = 沒有效果
	"armor_pierce": 0.0, "crit": 0.0, "pcrit": 0.0, "vs_charge": 1.0, "charge_stop": 1.0, "cav_pierce": 0.0,
}

## 配置的 "throw"（近戰兵帶的投擲武器）從那把武器拿的欄位
const THROW_KEYS := ["range", "shot_cd_min", "shot_cd_max", "shot_anim", "proj_dmg", "pierce", "pcrit", "spread", "ammo", "proj_shield", "proj", "axe_art"]

## 盾。同一面盾配什麼武器都擋得一樣（2026-12-03 Leo 決定）；數值沿用原本預設配置（長槍＋盾、騎槍＋盾）的盾
## 盾牌耐久（2026-12-08，第一版數值待試玩）：
##   shield_hp        最大耐久。擋下攻擊（近戰、箭、衝撞）會扣「傷害 × 攻擊武器的破盾係數」，歸零就破掉，這場戰鬥剩下的時間當作沒盾
##   shield_mat       材質（之後不同材質用不同破壞效果）；break_fx 破掉時的效果類型
##   block_angle_deg  玩家舉盾擋得到的角度（正前方左右各幾度）；士兵舉盾固定左右 60°（BattleManager.GUARD_COS）
## 方盾（pavise，2026-12-08）：很厚重的大方盾，耐久 360，全速平舉騎槍刺一下約扣 140，撐得住兩下；
## 舉著時衝撞與騎槍只傳過來 0.3（一般步兵盾 0.5）、擋箭更好。代價是重：配方盾的配置出手比較慢（見 ALL 的 over）
const SHIELDS := {
	"none": {"name": "無", "shield": false},
	"inf_shield": {"name": "步兵盾", "shield": true,
		"block": 0.15, "arrow_mult": 0.75, "guard_arrow": 0.3, "guard_block": 0.45, "guard_charge": 0.5,
		"shield_hp": 120.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 75.0},
	"cav_shield": {"name": "騎兵盾", "shield": true,
		"block": 0.15, "arrow_mult": 0.75, "guard_arrow": 0.35, "guard_block": 0.4, "guard_charge": 0.7,
		"shield_hp": 100.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 75.0},
	"pavise": {"name": "方盾", "shield": true, "shield_layer": "pavise",
		"block": 0.25, "arrow_mult": 0.5, "guard_arrow": 0.15, "guard_block": 0.6, "guard_charge": 0.3,
		"shield_hp": 360.0, "shield_mat": "wood_heavy", "break_fx": "splinter", "block_angle_deg": 85.0},
	# 2026-12-13 三國兵種樹新增（示意數值，待試玩）：
	#   小盾：輕、擋得少、容易破（民兵、投矛兵、輕騎兵）
	#   大盾：介於步兵盾和方盾之間的鳶盾／大圓盾（B 國步兵、A／D 國重裝步兵），不拖慢出手
	"small_shield": {"name": "小盾", "shield": true,
		"block": 0.1, "arrow_mult": 0.8, "guard_arrow": 0.4, "guard_block": 0.35, "guard_charge": 0.7,
		"shield_hp": 80.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 70.0},
	"large_shield": {"name": "大盾", "shield": true,
		"block": 0.2, "arrow_mult": 0.65, "guard_arrow": 0.22, "guard_block": 0.52, "guard_charge": 0.42,
		"shield_hp": 170.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 80.0},
	# 盾女圓盾（2026-12-25）：比大盾多擋一點，角度也寬一點；D 國盾女專用
	"maiden_shield": {"name": "盾女圓盾", "shield": true,
		"block": 0.25, "arrow_mult": 0.6, "guard_arrow": 0.2, "guard_block": 0.6, "guard_charge": 0.38,
		"shield_hp": 180.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 85.0},
	"cav_small": {"name": "小型騎兵盾", "shield": true,
		"block": 0.1, "arrow_mult": 0.8, "guard_arrow": 0.4, "guard_block": 0.35, "guard_charge": 0.75,
		"shield_hp": 80.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 70.0},
	"cav_large": {"name": "大型騎兵盾", "shield": true,
		"block": 0.18, "arrow_mult": 0.7, "guard_arrow": 0.3, "guard_block": 0.45, "guard_charge": 0.6,
		"shield_hp": 140.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 75.0},
	"cav_fine": {"name": "精製騎兵盾", "shield": true,
		"block": 0.2, "arrow_mult": 0.65, "guard_arrow": 0.28, "guard_block": 0.48, "guard_charge": 0.55,
		"shield_hp": 170.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 75.0},
	# 2026-12-16 E 艾森哈特王國專屬（鋼鐵包邊、鍛造好：耐久高、擋得多；示意數值，待量測）
	"steel_shield": {"name": "鋼鐵盾", "shield": true,
		"block": 0.18, "arrow_mult": 0.7, "guard_arrow": 0.27, "guard_block": 0.5, "guard_charge": 0.46,
		"shield_hp": 170.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 75.0},
	"steel_large": {"name": "鋼鐵大盾", "shield": true,
		"block": 0.22, "arrow_mult": 0.6, "guard_arrow": 0.2, "guard_block": 0.55, "guard_charge": 0.4,
		"shield_hp": 220.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 80.0},
	"cav_steel": {"name": "頂級鋼鐵騎兵盾", "shield": true,
		"block": 0.22, "arrow_mult": 0.6, "guard_arrow": 0.24, "guard_block": 0.52, "guard_charge": 0.5,
		"shield_hp": 200.0, "shield_mat": "wood", "break_fx": "splinter", "block_angle_deg": 75.0},
	# 攻城戰專用（沿用攻城平衡版本）
	"siege_plain": {"name": "盾（攻城，不擋）", "shield": true},
	"siege_guard": {"name": "劍盾兵的盾（攻城）", "shield": true, "block": 0.4, "arrow_mult": 0.5},
}

## 盔甲：頭、身體、手、腳四個部位（2026-12-03 Leo 決定）。不判斷打中哪個部位，四件的 reduce 直接加起來就是總減傷，最多 ARMOR_CAP。
## 除了 "none"，下面幾件是示意（還沒有配置用到，數值待定）
const ARMOR_PARTS := ["head", "body", "hands", "legs"]
const ARMOR_CAP := 0.8
## 玩家、領主、夥伴的上限（Leo 2027-01-02）：只有他們能超過士兵的 80%
const ARMOR_CAP_HERO := 0.9
const ARMORS := {
	"none": {"name": "無", "part": "", "reduce": 0.0},
	"leather_cap": {"name": "皮帽", "part": "head", "reduce": 0.05},
	"helmet": {"name": "鐵盔", "part": "head", "reduce": 0.12},
	"gambeson": {"name": "棉甲", "part": "body", "reduce": 0.1},
	"mail": {"name": "鎖子甲", "part": "body", "reduce": 0.25},
	"plate": {"name": "板甲", "part": "body", "reduce": 0.42},
	"gloves": {"name": "皮手套", "part": "hands", "reduce": 0.03},
	"gauntlets": {"name": "鐵手甲", "part": "hands", "reduce": 0.07},
	"boots": {"name": "皮靴", "part": "legs", "reduce": 0.04},
	"greaves": {"name": "鐵護脛", "part": "legs", "reduce": 0.1},
	# 2026-12-13 三國兵種樹：頂級重甲用
	"great_helm": {"name": "大盔", "part": "head", "reduce": 0.15},
	"brigandine": {"name": "鱗甲", "part": "body", "reduce": 0.32},
	# 2026-12-16 E 艾森哈特王國專屬（鍛造品質較好，同部位比別國多一些；Leo：E 的盔甲減傷比其他國家多一些）
	"steel_mail": {"name": "鋼鐵鎖子甲", "part": "body", "reduce": 0.30},
	"steel_plate": {"name": "禁衛騎士板甲", "part": "body", "reduce": 0.44},
	"steel_great_helm": {"name": "鋼鐵大盔", "part": "head", "reduce": 0.17},
	"steel_gauntlets": {"name": "鋼鐵手甲", "part": "hands", "reduce": 0.08},
	"steel_greaves": {"name": "鋼鐵護脛", "part": "legs", "reduce": 0.11},
	# 2027-01-02 Leo：每升一階，頭、身體、手、腳都要比前一階好。第 2 階 輕盔＋皮手套＋皮靴 → 第 3 階 鐵盔＋鑲鐵手套＋鑲鐵護脛 → 第 4 階 大盔＋鐵手甲＋鐵護脛
	"light_helm": {"name": "輕盔", "part": "head", "reduce": 0.1},
	"leg_wraps": {"name": "綁腿皮鞋", "part": "legs", "reduce": 0.02},
	# 第 1 階的衣帽（Leo 2027-01-03：身上有穿就不能是 0%）；布帽類 1%，皮的 2%，都比第 2 階最輕的皮帽 5%、棉甲 9% 低
	"cloth_cap": {"name": "布帽", "part": "head", "reduce": 0.01},
	"thin_cap": {"name": "薄皮帽", "part": "head", "reduce": 0.02},
	"cloth": {"name": "布衣", "part": "body", "reduce": 0.02},
	# 蠻族第 1 階的衣帽：樣子不同就是不同的裝備（Leo 2027-01-03）。蒼原、赤日、黑林、裂海
	"felt_cap": {"name": "氈尖帽", "part": "head", "reduce": 0.01, "own": true},
	"felt_robe": {"name": "牧民氈袍", "part": "body", "reduce": 0.02, "own": true},
	"turban": {"name": "綠洲纏頭", "part": "head", "reduce": 0.01, "own": true},
	"sand_cloth": {"name": "綠洲頭巾", "part": "head", "reduce": 0.01, "own": true},
	"sand_robe": {"name": "綠洲沙袍", "part": "body", "reduce": 0.02, "own": true},
	"sand_tunic": {"name": "綠洲寬衣", "part": "body", "reduce": 0.02, "own": true},
	"sand_rider": {"name": "綠洲騎手袍", "part": "body", "reduce": 0.02, "own": true},
	"forest_hood": {"name": "林地兜帽", "part": "head", "reduce": 0.01, "own": true},
	"hide_cap": {"name": "林地獸皮帽", "part": "head", "reduce": 0.02, "own": true},
	"forest_coat": {"name": "林地羊毛衣", "part": "body", "reduce": 0.02, "own": true},
	"hunter_vest": {"name": "林地獵戶背心", "part": "body", "reduce": 0.02, "own": true},
	"forest_rider": {"name": "林地騎手衣", "part": "body", "reduce": 0.02, "own": true},
	"knit_cap": {"name": "山地毛線帽", "part": "head", "reduce": 0.01, "own": true},
	"flap_cap": {"name": "山地護耳皮帽", "part": "head", "reduce": 0.02, "own": true},
	"felt_hat": {"name": "山地氈帽", "part": "head", "reduce": 0.01, "own": true},
	"hill_tunic": {"name": "山地短衣", "part": "body", "reduce": 0.02, "own": true},
	"hill_hunter": {"name": "山地獵裝", "part": "body", "reduce": 0.02, "own": true},
	"hill_scout": {"name": "山地斥候裝", "part": "body", "reduce": 0.02, "own": true},
	# 第 1 階的鞋子（Leo 2027-01-02：所有兵種至少都有鞋子）
	"straw_sandals": {"name": "草鞋", "part": "legs", "reduce": 0.01},      # 承胤
	"leather_shoes": {"name": "皮便鞋", "part": "legs", "reduce": 0.01},
	"fur_boots": {"name": "毛皮鞋", "part": "legs", "reduce": 0.01},      # 北方（伊斯卡爾、黑林、蒼原）
	"light_mail": {"name": "輕鎖子甲", "part": "body", "reduce": 0.23},      # 瓦爾德馬克步兵（Leo：同階要略低於承胤）
	"plate_tabard": {"name": "胸甲罩袍", "part": "body", "reduce": 0.27},
	"squire_coat": {"name": "侍從罩袍", "part": "body", "reduce": 0.14},      # 瓦爾德馬克貴族侍從、貴族騎兵（1、2 階）
	"breast_mail": {"name": "胸甲鎖子甲", "part": "body", "reduce": 0.34},
	"fur_scale": {"name": "毛邊鱗片甲", "part": "body", "reduce": 0.29},      # 伊斯卡爾重步兵
	# 斯卡德海姆步兵：減傷略高於或等於伊斯卡爾、略低於承胤（Leo 2027-01-02；強在技能與斧頭）
	"heavy_pelt": {"name": "毛皮重鎖甲", "part": "body", "reduce": 0.29},
	"guard_mail": {"name": "侍衛甲", "part": "body", "reduce": 0.32},
	"thick_hood": {"name": "厚兜帽", "part": "head", "reduce": 0.07},      # 伊斯卡爾弓兵（1～4 階）
	"wool_gloves": {"name": "毛線手套", "part": "hands", "reduce": 0.02},
	"sheepskin": {"name": "羊皮背心", "part": "body", "reduce": 0.07},
	"quilted_coat": {"name": "絎縫長衣", "part": "body", "reduce": 0.09},
	"ranger": {"name": "雪境獵裝", "part": "body", "reduce": 0.09, "own": true},
	"hide_chest": {"name": "硬皮胸甲", "part": "body", "reduce": 0.11},
	"royal_archer": {"name": "王室弓手甲", "part": "body", "reduce": 0.13},
	"red_tunic": {"name": "紅布短衣", "part": "body", "reduce": 0.09},      # 斯卡德海姆弓箭手
	"long_mail": {"name": "長鎖子甲", "part": "body", "reduce": 0.22},      # 斯卡德海姆重裝投矛兵、精銳弓箭手（Leo 2027-01-02）
	"cav_mail": {"name": "騎兵鎖子甲", "part": "body", "reduce": 0.30},      # 斯卡德海姆貴族騎兵
	"light_scale": {"name": "輕札甲", "part": "body", "reduce": 0.15},      # 承胤弩兵三件（2～4 階）
	"heavy_xbow": {"name": "重札甲", "part": "body", "reduce": 0.22},
	"elite_xbow": {"name": "精製重札甲", "part": "body", "reduce": 0.24},
	"light_rider": {"name": "輕騎甲衣", "part": "body", "reduce": 0.14},      # 艾森哈特騎兵三件（1～3 階，總減傷跟瓦爾德馬克同階一樣）
	"rider_breast": {"name": "騎兵鋼胸甲", "part": "body", "reduce": 0.34},
	"knight": {"name": "騎士鋼甲", "part": "body", "reduce": 0.41},
	"knight_helm": {"name": "騎士鋼盔", "part": "head", "reduce": 0.13},
	"light_steel_mail": {"name": "輕鋼鎖子甲", "part": "body", "reduce": 0.27},      # 艾森哈特步兵三件（2～4 階）
	"breast_jack": {"name": "鋼鐵胸甲衣", "part": "body", "reduce": 0.21},      # 艾森哈特弩兵三件（2～4 階）
	"xbow_plate": {"name": "弩手板片甲", "part": "body", "reduce": 0.23},
	"royal_xbow": {"name": "王室弩手甲", "part": "body", "reduce": 0.25},
	"half_plate": {"name": "鋼鐵半身甲", "part": "body", "reduce": 0.31},
	"royal_guard": {"name": "王室衛士甲", "part": "body", "reduce": 0.35},
	"wolf": {"name": "狼皮戰甲", "part": "body", "reduce": 0.21, "own": true},
	"maiden_armor": {"name": "盾女戰甲", "part": "body", "reduce": 0.29, "own": true},      # 三種外觀各有名字（ArmorStyles）
	"studded_gloves": {"name": "鑲鐵手套", "part": "hands", "reduce": 0.05},
	"studded_greaves": {"name": "鑲鐵護脛", "part": "legs", "reduce": 0.07},
	# 2026-12-31 減傷跟同名的不一樣的，各自成一件（Leo）。own = 名字本身就看得出是誰的，前面不加國名（WorldLoot.title）
	"heavy_plate": {"name": "重裝板甲", "part": "body", "reduce": 0.43},
	"steel_heavy_plate": {"name": "重裝板甲", "part": "body", "reduce": 0.42},      # 艾森哈特重裝騎士的（Leo 2027-01-02：比禁衛騎士板甲低）；heavy_plate 是瓦爾德馬克的
	"gale_plate": {"name": "疾風板甲", "part": "body", "reduce": 0.36, "own": true},
	"ironrock_plate": {"name": "鐵岩板甲", "part": "body", "reduce": 0.45, "own": true},
	"hongyi_foot": {"name": "鴻翼戟衛甲", "part": "body", "reduce": 0.36, "own": true},
	"hongyi_cav": {"name": "鴻翼驍騎甲", "part": "body", "reduce": 0.43, "own": true},
	"noble_scale": {"name": "貴族鱗甲", "part": "body", "reduce": 0.35},
	"bear_mail": {"name": "雪熊鎖子甲", "part": "body", "reduce": 0.28, "own": true},
	"snow_coat": {"name": "雪鹿騎裝", "part": "body", "reduce": 0.20, "own": true},
	"scout": {"name": "馴鹿騎裝", "part": "body", "reduce": 0.18, "own": true},
	"rider_mail": {"name": "騎兵鎖子甲", "part": "body", "reduce": 0.30},      # 伊斯卡爾騎兵、騎士（2、3 階）
	"rider_scale": {"name": "騎士鱗片甲", "part": "body", "reduce": 0.33},
	"berserker_mail": {"name": "狂戰士鎖子甲", "part": "body", "reduce": 0.23, "own": true},
	"lynx_plate": {"name": "山貓騎士甲", "part": "body", "reduce": 0.33, "own": true},
	# 2027-01-01 Leo：承胤第 3 階步兵的身體盔甲要比第 2 階（皮札甲、短札甲 25%）好，第 4 階跟著調
	"shanwen": {"name": "山文甲", "part": "body", "reduce": 0.30},
	"elite_shanwen": {"name": "精製山文甲", "part": "body", "reduce": 0.35},
	"buren": {"name": "步人甲", "part": "body", "reduce": 0.30},
	"elite_buren": {"name": "精製步人甲", "part": "body", "reduce": 0.33},
	"modao": {"name": "陌刀衛士甲", "part": "body", "reduce": 0.28},
	"elite_modao": {"name": "重型陌刀衛士甲", "part": "body", "reduce": 0.33},
	"mirror": {"name": "精製明光甲", "part": "body", "reduce": 0.32},
}
## 四個部位都沒穿
const NO_ARMOR := {"head": "none", "body": "none", "hands": "none", "legs": "none"}

## 武器配置：weapon 主武器（WeaponDefs 的 id）、shield 盾、armor 四部位盔甲、sidearm 副武器（"" = 沒有）、over = 只給這個配置的數值覆寫
const ALL := [
	# --- 步兵 ---
	{"id": "spear_shield", "name": "長槍＋盾", "unit": 0, "weapon": "spear", "shield": "inf_shield", "armor": NO_ARMOR, "sidearm": "", "broken": "br_spear"},
	{"id": "sword_shield", "name": "劍＋盾", "unit": 0, "weapon": "sword", "shield": "inf_shield", "armor": NO_ARMOR, "sidearm": "", "broken": "br_sword"},
	{"id": "pike", "name": "雙手長槍", "unit": 0, "weapon": "pike", "shield": "none", "armor": NO_ARMOR, "sidearm": ""},
	{"id": "greatsword", "name": "大劍", "unit": 0, "weapon": "greatsword", "shield": "none", "armor": NO_ARMOR, "sidearm": ""},
	{"id": "axe_2h", "name": "雙手斧", "unit": 0, "weapon": "axe_ts", "shield": "none", "armor": NO_ARMOR, "sidearm": ""},
	{"id": "mace_2h", "name": "雙手錘", "unit": 0, "weapon": "mace_ts", "shield": "none", "armor": NO_ARMOR, "sidearm": ""},
	# --- 弓兵（6 公尺外放箭；2.2 公尺內用副武器短刀） ---
	{"id": "bow", "name": "弓", "unit": 1, "weapon": "bow", "shield": "none", "armor": NO_ARMOR, "sidearm": "dagger", "spent": "arc_spent"},
	# --- 騎兵 ---
	# dismount：馬被打死、騎士摔下來後換成的步兵配置（同一把武器、同一面盾，只是用走的）
	{"id": "lance", "name": "騎槍＋盾", "unit": 2, "weapon": "lance", "shield": "cav_shield", "armor": NO_ARMOR, "sidearm": "", "dismount": "dis_lance", "broken": "br_lance"},
	{"id": "cav_sword", "name": "劍＋盾", "unit": 2, "weapon": "cav_sword", "shield": "cav_shield", "armor": NO_ARMOR, "sidearm": "", "dismount": "dis_sword", "broken": "br_cav_sword"},
	# --- 攻城戰專用（hidden：不出現在選單）：沿用攻城平衡版本的數值，長槍兵與騎兵的盾不擋 ---
	{"id": "siege_spear", "name": "長槍＋盾（攻城）", "unit": 0, "weapon": "spear", "shield": "siege_plain", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "over": {"set_spear": 0.0,
			# 2026-12-06 野戰長槍調強時，攻城保留舊數值（攻城平衡另外調過）
			"dmg_min": 9.0, "dmg_max": 14.0, "cd_min": 1.2, "cd_max": 1.8, "min_dist": 1.0, "close_mult": 0.5}},
	{"id": "siege_lance", "name": "騎槍＋盾（攻城）", "unit": 2, "weapon": "lance", "shield": "siege_plain", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "over": {"charge_mult": 1.0}, "dismount": "dis_lance"},
	# --- 落馬的騎兵（hidden）：步兵身體，拿原本的騎槍或劍、原本的騎兵盾 ---
	{"id": "dis_lance", "name": "落馬騎兵（騎槍＋盾）", "unit": 0, "weapon": "lance", "shield": "cav_shield", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "broken": "br_dis_lance"},
	{"id": "dis_sword", "name": "落馬騎兵（劍＋盾）", "unit": 0, "weapon": "sword", "shield": "cav_shield", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "broken": "br_dis_sword"},
	# --- 攻城戰守方的劍盾兵（數值沿用攻城平衡版本） ---
	{"id": "siege_sword_shield", "name": "劍盾兵", "unit": 3, "weapon": "sword", "shield": "siege_guard", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "over": {"max_targets": 1}},
	# --- 盾被打破的士兵（hidden，2026-12-08）：同一把武器、同一套盔甲，沒有盾（畫面也不畫盾）。編號接在最後，前面的配置編號不變 ---
	{"id": "br_spear", "name": "長槍（盾已破）", "unit": 0, "weapon": "spear", "shield": "none", "armor": NO_ARMOR, "sidearm": "", "hidden": true},
	{"id": "br_sword", "name": "劍（盾已破）", "unit": 0, "weapon": "sword", "shield": "none", "armor": NO_ARMOR, "sidearm": "", "hidden": true},
	{"id": "br_lance", "name": "騎槍（盾已破）", "unit": 2, "weapon": "lance", "shield": "none", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "dismount": "br_dis_lance"},
	{"id": "br_cav_sword", "name": "騎兵劍（盾已破）", "unit": 2, "weapon": "cav_sword", "shield": "none", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "dismount": "br_dis_sword"},
	{"id": "br_dis_lance", "name": "落馬騎兵（騎槍，盾已破）", "unit": 0, "weapon": "lance", "shield": "none", "armor": NO_ARMOR, "sidearm": "", "hidden": true},
	{"id": "br_dis_sword", "name": "落馬騎兵（劍，盾已破）", "unit": 0, "weapon": "sword", "shield": "none", "armor": NO_ARMOR, "sidearm": "", "hidden": true},
	# --- 2026-12-08 新增（接在最後，前面的配置編號不變）---
	# 長槍＋方盾：擋得住平舉騎槍的重步兵。方盾很重，出手間隔 ×1.2（長槍 1.0～1.4 → 1.2～1.7）；盾破了跟長槍盾兵一樣換成 br_spear
	{"id": "spear_pavise", "name": "長槍＋方盾", "unit": 0, "weapon": "spear", "shield": "pavise", "armor": NO_ARMOR, "sidearm": "", "broken": "br_spear",
		"over": {"cd_min": 1.2, "cd_max": 1.7}},
	# 劍＋方盾：沒有長槍、正面靠方盾硬吃平舉騎槍（劍出手間隔 0.85～1.25 ×1.2）
	{"id": "sword_pavise", "name": "劍＋方盾", "unit": 0, "weapon": "sword", "shield": "pavise", "armor": NO_ARMOR, "sidearm": "", "broken": "br_sword",
		"over": {"cd_min": 1.0, "cd_max": 1.5}},
	# --- 2026-12-13 三國兵種樹新增（接在最後，前面的配置編號不變；兵種樹拿這些當底，再套盔甲與熟練度）---
	# 步兵
	{"id": "spear_small", "name": "長槍＋小盾", "unit": 0, "weapon": "spear", "shield": "small_shield", "armor": NO_ARMOR, "sidearm": "", "broken": "br_spear"},
	{"id": "spear_large", "name": "長槍＋大盾", "unit": 0, "weapon": "spear", "shield": "large_shield", "armor": NO_ARMOR, "sidearm": "", "broken": "br_spear"},
	{"id": "sword_small", "name": "劍＋小盾", "unit": 0, "weapon": "sword", "shield": "small_shield", "armor": NO_ARMOR, "sidearm": "", "broken": "br_sword"},
	{"id": "sword_large", "name": "劍＋大盾", "unit": 0, "weapon": "sword", "shield": "large_shield", "armor": NO_ARMOR, "sidearm": "", "broken": "br_sword"},
	{"id": "axe1h_large", "name": "戰斧＋大盾", "unit": 0, "weapon": "axe_hl", "shield": "large_shield", "armor": NO_ARMOR, "sidearm": "", "broken": "br_axe1h"},
	{"id": "br_axe1h", "name": "戰斧（盾已破）", "unit": 0, "weapon": "axe_hl", "shield": "none", "armor": NO_ARMOR, "sidearm": "", "hidden": true},
	{"id": "glaive", "name": "長柄刀", "unit": 0, "weapon": "glaive", "shield": "none", "armor": NO_ARMOR, "sidearm": ""},
	{"id": "halberd", "name": "長戟", "unit": 0, "weapon": "axe_tl", "shield": "none", "armor": NO_ARMOR, "sidearm": ""},
	{"id": "axe_2h_fine", "name": "精製雙手斧", "unit": 0, "weapon": "axe_ts_fine", "shield": "none", "armor": NO_ARMOR, "sidearm": ""},
	# 投矛丟完的投矛兵（hidden）：拔短劍、拿原本的小盾，變步兵
	{"id": "jav_spent", "name": "投矛兵（投矛用完）", "unit": 0, "weapon": "short_sword", "shield": "small_shield", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "broken": "br_short"},
	{"id": "br_short", "name": "短劍（盾已破）", "unit": 0, "weapon": "short_sword", "shield": "none", "armor": NO_ARMOR, "sidearm": "", "hidden": true},
	# 遠程（近身時用副武器；投矛兵拿小盾，丟完 4 支換成 jav_spent）
	{"id": "bow_strong", "name": "強弓", "unit": 1, "weapon": "bow_strong", "shield": "none", "armor": NO_ARMOR, "sidearm": "dagger", "spent": "arc_spent"},
	{"id": "crossbow", "name": "弩", "unit": 1, "weapon": "crossbow", "shield": "none", "armor": NO_ARMOR, "sidearm": "dagger", "spent": "arc_spent"},
	{"id": "heavy_crossbow", "name": "重弩", "unit": 1, "weapon": "heavy_crossbow", "shield": "none", "armor": NO_ARMOR, "sidearm": "dagger", "spent": "arc_spent"},
	# 箭、弩矢用完的弓弩兵（hidden，2026-12-14 彈藥上限）：拔短刀變步兵
	{"id": "arc_spent", "name": "弓兵（箭用完）", "unit": 0, "weapon": "dagger", "shield": "none", "armor": NO_ARMOR, "sidearm": "", "hidden": true},
	{"id": "javelin", "name": "投矛＋小盾", "unit": 1, "weapon": "javelin", "shield": "small_shield", "armor": NO_ARMOR, "sidearm": "short_sword",
		"broken": "br_javelin", "spent": "jav_spent"},
	{"id": "br_javelin", "name": "投矛（盾已破）", "unit": 1, "weapon": "javelin", "shield": "none", "armor": NO_ARMOR, "sidearm": "short_sword",
		"hidden": true, "spent": "br_short"},
	# 騎兵（各自的落馬、破盾配置）
	{"id": "cav_sword_small", "name": "騎兵劍＋小盾", "unit": 2, "weapon": "cav_sword", "shield": "cav_small", "armor": NO_ARMOR, "sidearm": "",
		"dismount": "dis_sword_small", "broken": "br_cav_sword"},
	{"id": "dis_sword_small", "name": "落馬騎兵（劍＋小盾）", "unit": 0, "weapon": "sword", "shield": "cav_small", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "broken": "br_dis_sword"},
	{"id": "lance_large", "name": "騎槍＋大型騎兵盾", "unit": 2, "weapon": "lance", "shield": "cav_large", "armor": NO_ARMOR, "sidearm": "",
		"dismount": "dis_lance_large", "broken": "br_lance"},
	{"id": "dis_lance_large", "name": "落馬騎兵（騎槍＋大盾）", "unit": 0, "weapon": "lance", "shield": "cav_large", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "broken": "br_dis_lance"},
	{"id": "lance_heavy", "name": "重型騎槍＋大型騎兵盾", "unit": 2, "weapon": "lance_heavy", "shield": "cav_large", "armor": NO_ARMOR, "sidearm": "",
		"dismount": "dis_lance_heavy", "broken": "br_lance_heavy"},
	{"id": "dis_lance_heavy", "name": "落馬騎兵（重型騎槍＋大盾）", "unit": 0, "weapon": "lance_heavy", "shield": "cav_large", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "broken": "br_dis_lance_heavy"},
	{"id": "br_lance_heavy", "name": "重型騎槍（盾已破）", "unit": 2, "weapon": "lance_heavy", "shield": "none", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "dismount": "br_dis_lance_heavy"},
	{"id": "br_dis_lance_heavy", "name": "落馬騎兵（重型騎槍，盾已破）", "unit": 0, "weapon": "lance_heavy", "shield": "none", "armor": NO_ARMOR, "sidearm": "", "hidden": true},
	{"id": "lance_fine", "name": "精製騎槍＋精製騎兵盾", "unit": 2, "weapon": "lance_fine", "shield": "cav_fine", "armor": NO_ARMOR, "sidearm": "",
		"dismount": "dis_lance_fine", "broken": "br_lance_fine"},
	{"id": "dis_lance_fine", "name": "落馬騎兵（精製騎槍＋盾）", "unit": 0, "weapon": "lance_fine", "shield": "cav_fine", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "broken": "br_dis_lance_fine"},
	{"id": "br_lance_fine", "name": "精製騎槍（盾已破）", "unit": 2, "weapon": "lance_fine", "shield": "none", "armor": NO_ARMOR, "sidearm": "",
		"hidden": true, "dismount": "br_dis_lance_fine"},
	{"id": "br_dis_lance_fine", "name": "落馬騎兵（精製騎槍，盾已破）", "unit": 0, "weapon": "lance_fine", "shield": "none", "armor": NO_ARMOR, "sidearm": "", "hidden": true},
	# --- 2026-12-14 雙手武器重新定位（接在最後）：陌刀單獨的配置（以前只在 B 國兵種樹裡），方便跟其他雙手武器並排比較 ---
	{"id": "modao", "name": "陌刀", "unit": 0, "weapon": "modao", "shield": "none", "armor": NO_ARMOR, "sidearm": ""},
]

## 玩家拿單手武器時用的盾（玩家跟士兵同一套耐久規則）
const PLAYER_SHIELD := "inf_shield"


## 領主（"ld:…"）、夥伴（"cp:…"）的配置，包含他們落馬、盾破後的
static func is_hero(id: String) -> bool:
	return id.begins_with("ld:") or id.begins_with("cp:")


## 四部位盔甲的總減傷：各部位 reduce 加起來，最多 cap（士兵 ARMOR_CAP；玩家、領主、夥伴 ARMOR_CAP_HERO）
## 盔甲可以多一欄 total：這個兵種的總減傷不等於四件相加時直接寫
static func armor_reduce(armor: Dictionary, cap := ARMOR_CAP) -> float:
	if armor.has("total"):
		return minf(float(armor["total"]), cap)
	var total := 0.0
	for part in ARMOR_PARTS:
		var a: Dictionary = ARMORS.get(armor.get(part, "none"), ARMORS["none"])
		if a["part"] != "" and a["part"] != part:
			push_warning("盔甲 %s 不是 %s 部位" % [a["name"], part])
			continue
		total += float(a["reduce"])
	return minf(total, cap)


## 武器的士兵數值；不在馬上的配置再套 foot（騎兵武器下馬後同一把，只換距離、間隔等，見 WeaponDefs）
static func _merge_troop(r: Dictionary, w: Dictionary, c: Dictionary) -> void:
	r.merge(w["troop"], true)
	r.erase("foot")
	if int(c["unit"]) != 2:
		r.merge(w["troop"].get("foot", {}), true)


## 把一個配置攤平成戰鬥程式用的欄位：DEFAULT ← 副武器（遠程武器的近戰）← 主武器 ← 盾 ← 盔甲 ← 覆寫
static func _flatten(c: Dictionary) -> Dictionary:
	var r: Dictionary = DEFAULT.duplicate()
	var w: Dictionary = WeaponDefs.by_id(c["weapon"])
	var side: String = c.get("sidearm", "")
	if side != "" and w["kind"] == "bow":
		_merge_troop(r, WeaponDefs.by_id(side), c)
	r["layer"] = w["layer"]
	r["anim"] = w["anim"]
	# 破盾能力：近戰用的那把武器（弓兵用副武器）
	var mw: Dictionary = WeaponDefs.by_id(side) if (side != "" and w["kind"] == "bow") else w
	for k in ["shield_dmg", "break_dmg", "break_react", "armor_pierce", "crit"]:
		r[k] = mw[k]
	for k in ["charge_shield", "charge_break", "couch_dmg", "couch_per_speed", "couch_shield", "couch_break"]:
		r[k] = w[k]
	_merge_troop(r, w, c)
	# 近戰兵帶投擲武器（2026-12-13 第三輪，狂戰士的投擲斧）：只取那把的遠程欄位，近戰照主武器
	var thr := str(c.get("throw", ""))
	if thr != "":
		var tt: Dictionary = WeaponDefs.by_id(thr)["troop"]
		for k in THROW_KEYS:
			if tt.has(k):
				r[k] = tt[k]
	r["throw_id"] = thr
	# 高階遠程兵帶兩袋（2026-12-14）：只乘箭、弩矢，投擲武器最多一袋
	var bag := int(r["ammo"])
	if int(c.get("ammo_bags", 1)) > 1 and str(r["proj"]) in ["arrow", "bolt"]:
		r["ammo"] = int(r["ammo"]) * int(c["ammo_bags"])
	# 兵種裝備多帶的袋數（2026-12-16 D 國遠程兵拿雙手副武器的多一袋；投擲武器也加）
	if int(c.get("ammo_add_bags", 0)) > 0 and bag > 0:
		r["ammo"] = int(r["ammo"]) + bag * int(c["ammo_add_bags"])
	for k in SHIELDS[c["shield"]]:
		if k != "name":
			r[k] = SHIELDS[c["shield"]][k]
	r["armor_reduce"] = armor_reduce(c["armor"], ARMOR_CAP_HERO if is_hero(c["id"]) else ARMOR_CAP)
	r.merge(c.get("over", {}), true)
	r["id"] = c["id"]
	r["name"] = c["name"]
	r["unit"] = c["unit"]
	r["hidden"] = c.get("hidden", false)
	r["dismount"] = index_of(c.get("dismount", "")) if c.get("dismount", "") != "" else -1
	r["foot_bow"] = index_of(c["foot_bow"]) if c.has("foot_bow") else -1
	r["broken"] = index_of(c.get("broken", "")) if c.get("broken", "") != "" else -1
	r["spent"] = index_of(c.get("spent", "")) if c.get("spent", "") != "" else -1
	# 騎槍騎士（2026-12-13 第二輪）：騎槍配置 ⇄ 同一人拿近戰武器的配置（衝鋒用騎槍，撞上後換武器，拉開距離再換回騎槍）
	r["alt"] = index_of(c.get("alt", "")) if c.get("alt", "") != "" else -1
	# 帶好幾種武器、依戰況自己換（BattleWeaponSets）：這個配置的角色，和同一個人其他拿法的配置
	var ws: Dictionary = c.get("ws", {})
	r["ws_role"] = str(ws.get("role", ""))
	for k in ["main", "bow", "close"]:
		r["ws_" + k] = index_of(ws[k]) if ws.has(k) else -1
	r["ws_volley"] = int(ws.get("volley", 0))
	r["ws_led"] = bool(ws.get("led", false))        # 弓弩只有自己下馬的騎兵拿得到，被打落馬的沒有
	r["ws_cover"] = bool(ws.get("cover", false))
	r["ws_duo"] = bool(ws.get("duo", false))
	# 同一個兵種每人隨機配不同武器（2026-12-13 第二輪）：[[配置 id, 比重], ...]，攤平成依比重交錯排好的配置編號表
	r["mix"] = _mix_pattern(c.get("mix", []))
	# 一般兵種的技能點數（2026-12-13 第二輪，TroopTree 依階級算好的倍率；手寫配置全 1 ＝ 不變）
	var dm := float(c.get("dmg_mult", 1.0))
	if dm != 1.0:
		for k in ["dmg_min", "dmg_max", "couch_dmg", "couch_per_speed"]:
			r[k] = float(r[k]) * dm
	# 騎射（2026-12-23）：騎兵＋弓 = 騎在馬上射，傷害吃騎射（pdmg_mult_mounted），邊跑邊射散布變大（move_spread）；其他配置照弓術
	var ha := int(c["unit"]) == 2 and str(w["kind"]) == "bow"
	r["move_spread"] = float(c.get("move_spread", CharacterStats.HA_MOVE_SPREAD)) if ha else 0.0
	var pm := float(c.get("pdmg_mult_mounted", 1.0)) if ha else float(c.get("pdmg_mult", 1.0))
	if pm != 1.0:
		r["proj_dmg"] = float(r["proj_dmg"]) * pm
	if float(c.get("shield_hp_mult", 1.0)) != 1.0:
		r["shield_hp"] = float(r["shield_hp"]) * float(c["shield_hp_mult"])
	r["spd_mult"] = float(c.get("spd_mult", 1.0))
	r["skills"] = c.get("skills", {})
	# AI 行為標籤（2026-12-13，兵種樹的兵種寫；手寫配置沒有）：見 TroopTree 的 TAGS
	r["tags"] = c.get("tags", [])
	# 雪地適應（2026-12-16 C 國，TroopTree 的 snow 欄位；手寫配置沒有）：只有雪地戰場生效，見 BattleManager._build_loadout_tables
	r["snow"] = c.get("snow", {})
	r["terrain_speed"] = c.get("terrain_speed", {})  # 國家 × 地形移動倍率 {地形: {"foot", "cav"}}；沒有 = 照地形預設
	if r["broken"] < 0:
		r["shield_hp"] = 0.0         # 沒有「破盾後」配置的盾不算耐久（攻城戰的盾）
	r["weapon_id"] = c["weapon"]
	r["shield_id"] = c["shield"]
	r["sidearm_id"] = side
	r["armor"] = c["armor"]
	# 兵種升級樹（TroopTree）：熟練度、生命倍率、馬、屬於哪個兵種。手寫的配置沿用兵種表（TroopDefs）
	var td := TroopDefs.get_def(int(c["unit"]))
	r["prof"] = c.get("prof", td.get("prof", TroopDefs.NO_PROF))
	r["hp_mult"] = float(c.get("hp_mult", 1.0))
	# 弩的裝填動作（2026-12-13 第五輪）：shot_anim 是射出＋上弦整段，跟放箭間隔一樣吃熟練度（熟練度高裝得快）
	if bool(r["reload"]):
		r["shot_anim"] = float(r["shot_anim"]) * CharacterStats.prof_time_mult(float(r["prof"].get(CharacterStats.weapon_class(w), 0)))
	r["horse"] = str(c.get("horse", td.get("horse", "")))
	r["look"] = str(c.get("look", ""))       # 專屬外型（只管畫面）：art/hd/look_<名稱>/，沒有 = 照武器選通用外型
	r["art_layer"] = str(c.get("weapon_art", {}).get(c["weapon"], ""))   # 國家的兵器外觀（只管畫面）：新美術改畫這個圖層，"" = 照 layer
	r["tree"] = c.get("tree", false)
	r["faction"] = str(c.get("faction", ""))
	r["troop"] = str(c.get("troop", ""))
	r["tier"] = int(c.get("tier", 1))
	return r


## 依比重交錯排的配置編號表：比重 [3, 2] → [a, b, a, b, a]（士兵依序輪流拿，任何一段連續的人比例都接近比重）
static func _mix_pattern(mix: Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	if mix.size() < 2:
		return out
	var ids: Array = []
	var ws: Array = []
	var total := 0
	for m in mix:
		var w := int(m[1])
		if w <= 0:
			continue
		ids.append(index_of(str(m[0])))
		ws.append(w)
		total += w
	var cur: Array = []
	cur.resize(ids.size())
	cur.fill(0)
	for _n in total:
		var best := 0
		for k in ids.size():
			cur[k] += ws[k]
			if cur[k] > cur[best]:
				best = k
		cur[best] -= total
		out.append(ids[best])
	return out


static var _resolved: Array = []
## 全部配置 = ALL（手寫）＋ 兵種升級樹生成的（TroopTree，接在最後，所以 ALL 的編號不變）
static var _configs: Array = []
static var _base_n := 0


static func configs() -> Array:
	if _configs.is_empty():
		_configs = ALL.duplicate()
		_configs.append_array(TroopTree.build_configs(ALL))
		_base_n = _configs.size()
	return _configs


static func count() -> int:
	return configs().size()


## 固定配置有幾個；編號比這個大的是夥伴，每次換都會不一樣
static func base_count() -> int:
	configs()
	return _base_n


## 換掉接在最後面的夥伴配置（WorldCompanions）。戰鬥進行中不能換：士兵記的是編號
static func set_extra(list: Array) -> void:
	get_def(0)
	_configs.resize(_base_n)
	_resolved.resize(_base_n)
	_configs.append_array(list)
	for c in list:
		_resolved.append(_flatten(c))


static func get_def(i: int) -> Dictionary:
	if _resolved.is_empty():
		for c in configs():
			_resolved.append(_flatten(c))
	return _resolved[clampi(i, 0, configs().size() - 1)]


static func index_of(id: String) -> int:
	var all := configs()
	for i in all.size():
		if all[i]["id"] == id:
			return i
	return -1


## 這個兵種可以選的配置（編號）。劍盾兵是攻城戰專用，不出現在選單裡
static func options_for(unit: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var all := configs()
	for i in all.size():
		if int(all[i]["unit"]) == unit and not all[i].get("hidden", false):
			out.append(i)
	return out


## 兵種升級樹的兵種（編號，依國家、階級排）：選單第二段
static func tree_options_for(unit: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var all := configs()
	for i in all.size():
		if int(all[i]["unit"]) == unit and all[i].get("tree", false):
			out.append(i)
	return out


## 攻城戰的預設配置（保留攻城平衡時的數值）
static func siege_default_for(unit: int) -> int:
	match unit:
		0:
			return index_of("siege_spear")
		2:
			return index_of("siege_lance")
	return default_for(unit)


## 兵種的預設配置（沿用改版前的裝備：步兵長槍盾、弓兵弓、騎兵騎槍盾、劍盾兵）
static func default_for(unit: int) -> int:
	match unit:
		1:
			return index_of("bow")
		2:
			return index_of("lance")
		3:
			return index_of("siege_sword_shield")
	return index_of("spear_shield")


## 配置 id 轉編號；找不到或不屬於該兵種時退回該兵種的預設（升級樹的兵種雖然是隱藏配置，也可以選）
static func resolve(id: String, unit: int) -> int:
	var i := index_of(TroopTree.current_id(id))
	if i < 0:
		return default_for(unit)
	var c: Dictionary = configs()[i]
	if int(c["unit"]) != unit or (c.get("hidden", false) and not c.get("tree", false) and not LordDefs.is_lord(id) and not c.get("named", false)):
		return default_for(unit)
	return i
