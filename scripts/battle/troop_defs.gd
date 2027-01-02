class_name TroopDefs
extends RefCounted
## 兵種表（資料驅動）：兵種決定「身體」，手上拿什麼由 UnitDefs 的武器配置決定。
##
## 編號 = BattleManager.UnitType（0 步兵、1 弓兵、2 騎兵、3 劍盾兵［攻城戰守方專用］）。
## BattleManager 開頭的 U_HP、U_WALK 等陣列都是從這張表取出來的，改數值只要改這裡。
##
## 欄位：
##   name      顯示名稱
##   hp        生命（步行兵種都是 BASE_HP；騎兵這格只在人馬共用一條血時用）
##   walk/run  走路、跑步速度（m/s；騎兵是馬的速度）
##   radius    碰撞半徑（公尺）；height = 身高（判斷箭有沒有射中）；spacing = 隊形間距
##   mounted   騎在馬上（目前只是標示，騎兵的行為仍看兵種編號）
##   horse     騎的馬（HORSES 的 id；"" = 步行）。馬有自己的血量（Phase 4，2026-12-04）：
##             打到騎兵的攻擊有一定機率打在馬身上（BattleManager 的 HORSE_HIT_*），馬死了騎士摔下來變步兵、短暫倒地，
##             拿原本的武器繼續打（UnitDefs 配置的 dismount）。
##   rider_hp  有馬時騎士自己的生命（馬另算）；沒馬血量時（--no-horse-hp、攻城戰）用 hp = 人馬一條血
##
## 熟練度（2026-12-08 改：Leo 決定熟練度只加快出手，不加傷害、不加格擋；分單手／雙手／長桿／弓／弩五類，跟玩家同一套）：
##   prof          每類熟練度 0～100。士兵用哪一類看手上武器的 WeaponDefs "prof"（弓兵的短刀算單手）。
##                 近戰出手間隔、放箭／投擲間隔都 × CharacterStats.prof_time_mult(熟練度)（BattleManager 建表時乘，C++ 吃同一張表）
## 目前所有兵種都是 0（= 跟以前完全一樣）。兵種升級樹（TroopTree，2026-12-10）的兵種另外依階級給熟練度與體魄，
## 不看這裡；這裡的值只給手寫的武器配置（= 升級樹第 1 階）。一般士兵不用人物技能點數。
##
## 以下欄位「尚未生效」：
##   level         等級
##   riding_skill  騎術熟練度
const NO_PROF := {"one_hand": 0, "two_hand": 0, "polearm": 0, "bow": 0, "crossbow": 0}

## 馬（Phase 4）：hp 生命、armor_reduce 馬鎧減傷（0～UnitDefs.ARMOR_CAP）。
## 2026-12-27 Leo 整套調高（騎兵要強一點；3 階長槍、陌刀 60 對 40 時約 1 換 1 同階騎兵、4.5 換 1 四階騎兵，之後靠軍費平衡）
## 之後 Phase 5（空馬、重新上馬）也從這張表取：騎士死了但馬還活著時，馬的剩餘血量留在 BattleManager.horse_hp（還沒做空馬）
## speed = 速度倍率（走路、跑步、衝鋒的最高速度都乘這個；沒寫 = 1.0）。2026-12-13 起分輕／中／重馬：
##   輕甲馬（Leo 2027-01-02 從輕馬改名）快但血少、馬鎧最薄（偵察、追擊、騎射）；戰馬是中型；重馬慢一點但血多、有馬鎧（重騎兵）
const HORSES := {
	"warhorse": {"name": "戰馬", "hp": 150.0, "armor_reduce": 0.15},
	# 披甲戰馬（2026-12-10，兵種升級樹第 3 階重騎兵用；示意數值、待試玩）。手寫的騎兵配置都還是騎戰馬
	"barded_horse": {"name": "披甲戰馬", "hp": 160.0, "armor_reduce": 0.25},
	# 2026-12-13 三國兵種樹（示意數值、待試玩）
	"light_horse": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12},
	"heavy_horse": {"name": "重型戰馬", "hp": 160.0, "armor_reduce": 0.3, "speed": 0.95},
	# B 承胤重騎兵的重型戰馬（2026-12-23）：數值跟 heavy_horse 一模一樣（要改兩匹一起改），只換紅黑馬甲的圖；馬屍、空馬、玩家騎走也是這套
	"heavy_horse_b": {"name": "重型戰馬", "hp": 160.0, "armor_reduce": 0.3, "speed": 0.95, "art": "horse_b_elite"},
	# B 其他騎兵的馬（2026-12-23）：數值跟 light_horse、light_horse、warhorse 一模一樣（要改一起改），只換毛色與馬具的圖
	"light_horse_b_levy": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_b_levy"},
	"light_horse_b": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_b_light"},
	"warhorse_b": {"name": "戰馬", "hp": 150.0, "armor_reduce": 0.15, "art": "horse_b_armored"},
	# B 鴻翼驍騎的馬（2026-12-24）：數值跟 royal_horse 一模一樣（要改一起改），只換暗鐵札甲馬鎧的圖
	"royal_horse_b_hongyi": {"name": "鴻翼戰馬", "hp": 185.0, "armor_reduce": 0.37, "speed": 1.0, "art": "horse_b_hongyi"},
	"royal_horse": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0},
	# A 輕騎線的馬（2026-12-23）：數值跟 light_horse 一模一樣（要改一起改），只換毛色與馬具的圖
	"light_horse_a_militia": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_a_militia"},
	"light_horse_a": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_a_light"},
	# A 騎士線的馬（2026-12-23）：數值跟 warhorse、warhorse、heavy_horse 一模一樣（要改一起改），只換馬具的圖
	"warhorse_a_squire": {"name": "戰馬", "hp": 150.0, "armor_reduce": 0.15, "art": "horse_a_squire"},
	"warhorse_a_noble": {"name": "戰馬", "hp": 150.0, "armor_reduce": 0.15, "art": "horse_a_noble"},
	"heavy_horse_a": {"name": "重型戰馬", "hp": 160.0, "armor_reduce": 0.3, "speed": 0.95, "art": "horse_a_knight"},
	# A 重裝騎士的馬（2026-12-23）：數值跟 royal_horse 一模一樣（要改兩匹一起改），只換藍白馬衣與鐵甲的圖
	"royal_horse_a": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_a_royal"},
	# A 疾風騎士、鐵岩騎士的馬（Leo 2026-12-27 給的數字）：疾風略低於優質重型戰馬但快一成，鐵岩略低於鋼鐵披甲戰馬、慢一點
	"gale_horse": {"name": "疾風戰馬", "hp": 180.0, "armor_reduce": 0.32, "speed": 1.1, "art": "horse_a_gale"},
	"gale_horse_edward": {"name": "疾風戰馬", "hp": 180.0, "armor_reduce": 0.32, "speed": 1.1, "art": "horse_l_a_edward"},
	"ironrock_horse": {"name": "鐵岩戰馬", "hp": 190.0, "armor_reduce": 0.38, "speed": 0.95, "art": "horse_a_ironrock"},
	# C 騎兵線的馬（2026-12-23）：數值跟 light_horse、warhorse、barded_horse、heavy_horse 一模一樣（要改一起改），只換毛色與馬具的圖
	"light_horse_c": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_c_light"},
	"warhorse_c": {"name": "戰馬", "hp": 150.0, "armor_reduce": 0.15, "art": "horse_c_cav"},
	"barded_horse_c": {"name": "披甲戰馬", "hp": 160.0, "armor_reduce": 0.25, "art": "horse_c_knight"},
	"heavy_horse_c": {"name": "重型戰馬", "hp": 160.0, "armor_reduce": 0.3, "speed": 0.95, "art": "horse_c_noble"},
	# D 斯卡德海姆貴族騎兵的馬（Leo 2027-01-02）：血跟戰馬一樣、馬甲較薄；他們弱在馬，不是弱在防具
	"hunter_d": {"name": "獵馬", "hp": 150.0, "armor_reduce": 0.10, "art": "horse_d_light"},
	# D 山貓騎士的馬（2026-12-27，Leo：D 國山地馬少，騎披甲戰馬不騎重型）：數值跟 barded_horse 一模一樣（要改一起改），只換圖
	"barded_horse_d": {"name": "披甲戰馬", "hp": 160.0, "armor_reduce": 0.25, "art": "horse_d_lynx"},
	# E 騎兵線前四階的馬（2026-12-23）：數值跟 light_horse、warhorse、heavy_horse、royal_horse 一模一樣（要改一起改），只換毛色與馬具的圖
	"light_horse_e": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_e_light"},
	"warhorse_e": {"name": "戰馬", "hp": 150.0, "armor_reduce": 0.15, "art": "horse_e_cav"},
	"heavy_horse_e": {"name": "重型戰馬", "hp": 160.0, "armor_reduce": 0.3, "speed": 0.95, "art": "horse_e_knight"},
	"royal_horse_e": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_e_royal"},
	# 2026-12-16 E 艾森哈特禁衛騎士：超重型披甲戰馬。Leo：速度、機動跟 A 國重裝騎士（優質重型戰馬）一樣，靠鍛造品質而不是用速度換防禦
	"steel_horse": {"name": "鋼鐵披甲戰馬", "hp": 190.0, "armor_reduce": 0.4, "speed": 1.0, "art": "horse_e_grand"},
	# 蠻族的馬（2026-12-24）：數值跟同名的馬一模一樣（要改一起改），只換毛色與馬具的圖。蒼原遊牧：
	"light_horse_n_herder": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_n_herder"},
	"light_horse_n": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_n_steppe"},
	"light_horse_n_lancer": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_n_lancer"},
	"light_horse_n_swift": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_n_swift"},
	"light_horse_n_hawk": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_n_hawk"},
	"barded_horse_n": {"name": "披甲戰馬", "hp": 160.0, "armor_reduce": 0.25, "art": "horse_n_armored"},
	"barded_horse_n_lance": {"name": "披甲戰馬", "hp": 160.0, "armor_reduce": 0.25, "art": "horse_n_lance"},
	"barded_horse_n_dark": {"name": "披甲戰馬", "hp": 160.0, "armor_reduce": 0.25, "art": "horse_n_darkmane"},
	# 赤日綠洲：
	"light_horse_o_rider": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_o_rider"},
	"light_horse_o": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_o_scimitar"},
	"barded_horse_o": {"name": "披甲戰馬", "hp": 160.0, "armor_reduce": 0.25, "art": "horse_o_scale"},
	"royal_horse_o": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_o_iron"},
	# sit = 頭頂標記與小隊旗要再高幾倍（騎馬 = 1）；no_mount = 沒人騎時不能被別人騎走（象頸上還有駕象人）
	# 戰象（2026-12-24）：elephant = 用戰象玩法（battle_elephants.gd：踩踏、受驚、長槍擋下、間距），只在野戰。
	# radius 不能照畫面的體型放大：士兵的攻擊距離是量到對方中心，超過 1.3 左右拿劍的步兵就砍不到象了
	"war_elephant": {"name": "戰象", "hp": 1200.0, "armor_reduce": 0.3, "speed": 0.6, "radius": 1.2, "elephant": true, "sit": 2.8, "no_mount": true, "art": "elephant_o"},
	# 黑林鐵騎：
	"light_horse_f": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_f_rider"},
	"warhorse_f": {"name": "戰馬", "hp": 150.0, "armor_reduce": 0.15, "art": "horse_f_armored"},
	"heavy_horse_f": {"name": "重型戰馬", "hp": 160.0, "armor_reduce": 0.3, "speed": 0.95, "art": "horse_f_heavy"},
	"royal_horse_f": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_f_iron_horn"},
	# 裂海山嶺：
	"light_horse_m_scout": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_m_scout"},
	"light_horse_m": {"name": "輕甲馬", "hp": 140.0, "armor_reduce": 0.05, "speed": 1.12, "art": "horse_m_trade"},
	# 2026-12-17 C 伊斯卡爾王國的鹿（Leo：雪鹿體積與碰撞略大於馴鹿和一般馬、血量高一點、基礎速度快於馴鹿但慢於馬）。
	# radius = 碰撞半徑（沒寫 = 騎兵 0.75）
	# art = 畫面用哪套預渲染圖（art/baked/<art>；沒寫 = "horse"）。2026-12-19 Leo：雪鹿、馴鹿要跟馬不一樣的造型
	# snow_move（2026-12-18 Leo）：坐騎的雪地加成——雪地不受減速（不看騎手國家），再乘這個；誰騎都一樣（玩家也是）。1.4 → 1.3（2026-12-24 Leo：太快）
	"reindeer": {"name": "馴鹿", "hp": 140.0, "armor_reduce": 0.1, "speed": 0.9, "radius": 0.68, "snow_move": 1.3, "art": "reindeer"},
	"snow_deer": {"name": "雪鹿", "hp": 195.0, "armor_reduce": 0.15, "speed": 0.96, "radius": 0.82, "snow_move": 1.3, "art": "snow_deer"},
	# 國王與領主的專屬坐騎（2026-12-24，LordDefs）：數值跟 royal_horse_a、heavy_horse_b、steel_horse、heavy_horse_c 一模一樣（要改一起改），只換圖
	"royal_horse_a_king": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_king"},
	"royal_horse_a_grant": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_grant"},
	"royal_horse_a_edwin": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_edwin"},
	"royal_horse_a_gerwin": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_gerwin"},
	"royal_horse_a_beaumont": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_beaumont"},
	"royal_horse_a_deane": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_deane"},
	"royal_horse_a_hobart": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_hobart"},
	"royal_horse_a_durand": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_durand"},
	"royal_horse_a_cheff": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_cheff"},
	"royal_horse_b_xiedong": {"name": "鴻翼戰馬", "hp": 185.0, "armor_reduce": 0.37, "speed": 1.0, "art": "horse_l_b_xiedong"},
	"royal_horse_f_moragh": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_f_moragh"},
	"royal_horse_a_marshal": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_marshal"},
	"royal_horse_a_hesser": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_hesser"},
	"royal_horse_a_reynard": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_reynard"},
	"royal_horse_a_corwin": {"name": "優質重型戰馬", "hp": 180.0, "armor_reduce": 0.35, "speed": 1.0, "art": "horse_l_a_corwin"},
	"heavy_horse_b_emperor": {"name": "重型戰馬", "hp": 160.0, "armor_reduce": 0.3, "speed": 0.95, "art": "horse_l_b_emperor"},
	"steel_horse_king": {"name": "鋼鐵披甲戰馬", "hp": 190.0, "armor_reduce": 0.4, "speed": 1.0, "art": "horse_l_e_king"},
	"heavy_horse_c_king": {"name": "重型戰馬", "hp": 160.0, "armor_reduce": 0.3, "speed": 0.95, "art": "horse_l_c_king"},
	# 福爾克（Leo 2026-12-27）：「小馬」馬格努斯的馬，又高又壯、很耐打，跑得不特別快。全遊戲只有這一匹
	"folke_horse": {"name": "福爾克", "hp": 200.0, "armor_reduce": 0.35, "speed": 0.95, "art": "horse_l_d_magnus"},
}

## 所有士兵共用的基礎生命（Leo 2026-12-27：步兵、弓弩兵、騎兵都一樣，差異只來自體魄；以前弓弩兵 70、騎士 80）。
## 實際生命 = 這個 × 體魄倍率（UnitDefs 的 hp_mult）；馬的血另外算（HORSES）
const BASE_HP := 100.0
## 沒有馬匹獨立血量時（攻城戰、--no-horse-hp）人馬共用一條血，馬佔的份量
const HORSE_SHARE_HP := 50.0

const ALL := [
	{"id": "infantry", "name": "步兵", "hp": BASE_HP, "walk": 3.0, "run": 4.2,
		"radius": 0.38, "height": 1.8, "spacing": 1.4, "mounted": false,
		"level": 1, "prof": NO_PROF, "riding_skill": 0},
	{"id": "archer", "name": "弓兵", "hp": BASE_HP, "walk": 3.0, "run": 4.0,
		"radius": 0.38, "height": 1.8, "spacing": 1.4, "mounted": false,
		"level": 1, "prof": NO_PROF, "riding_skill": 0},
	{"id": "cavalry", "name": "騎兵", "hp": BASE_HP + HORSE_SHARE_HP, "walk": 5.0, "run": 9.5,
		"radius": 0.75, "height": 2.5, "spacing": 2.4, "mounted": true, "horse": "warhorse", "rider_hp": BASE_HP,
		"level": 1, "prof": NO_PROF, "riding_skill": 0},
	# 劍盾兵：目前只有攻城戰守方用
	{"id": "swordsman", "name": "劍盾兵", "hp": BASE_HP, "walk": 3.0, "run": 4.2,
		"radius": 0.38, "height": 1.8, "spacing": 1.4, "mounted": false,
		"level": 1, "prof": NO_PROF, "riding_skill": 0},
]


static func count() -> int:
	return ALL.size()


static func get_def(unit: int) -> Dictionary:
	return ALL[clampi(unit, 0, ALL.size() - 1)]


## 取出某個欄位、依兵種編號排成一列（BattleManager 的 U_* 陣列）
static func column(key: String) -> Array:
	var out := []
	for d in ALL:
		out.append(d[key])
	return out


## 兵種騎的馬（沒有馬是空字典）
## 坐騎的預渲染圖名稱（HORSES 的 art；"" 或沒寫 = 一般馬 "horse"）
static func mount_art(horse_id: String) -> String:
	return str(HORSES.get(horse_id, {}).get("art", "horse"))


## 坐騎的預渲染圖：那套圖還沒烘焙時退回一般馬（null = 不是預渲染模式）
static func mount_set(horse_id: String) -> BakedSpriteSet:
	var art := mount_art(horse_id)
	var bs := GameConfig.baked_set(art)
	if bs == null and art != "horse":
		bs = GameConfig.baked_set("horse")
	return bs


static func horse_of(unit: int) -> Dictionary:
	return HORSES.get(get_def(unit).get("horse", ""), {})


## 兵種拿這把武器（WeaponDefs 的一筆）時的出手間隔倍率（熟練度 0 = 1.0）
static func prof_cd_mult(unit: int, wdef: Dictionary) -> float:
	var p: Dictionary = get_def(unit).get("prof", NO_PROF)
	return CharacterStats.prof_time_mult(float(p.get(CharacterStats.weapon_class(wdef), 0)))
