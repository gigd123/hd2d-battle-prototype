extends Node
## 全域原型設定（Autoload 名稱：GameConfig）。
##
## 這裡只放「尚未定案、之後可能改」的選項，讓戰鬥邏輯與畫面都從同一處讀取。
## 例如方向數：架構上限是 8 方向，可在執行期切換成 4 方向或「5 方向＋鏡像」比較。

signal direction_mode_changed
signal art_mode_changed
## 光影畫質換了（人物的影子已經處理好；戰場收到後換燈光、霧、景深）
signal light_quality_changed

## 方向模式：
## - DIR_8：8 張方向圖（S, SE, E, NE, N, NW, W, SW）
## - DIR_8_MIRROR：只畫 5 張（S, N, 與西側 3 張），東側 3 張用西側水平翻轉
## - DIR_4：4 張方向圖（S, E, N, W）
enum DirectionMode { DIR_8, DIR_8_MIRROR, DIR_4 }

## 士兵畫面後端（視覺代理的兩種實作）
enum SoldierBackend { SPRITE3D, MULTIMESH }

## 美術來源：
## - BAKED：舊畫面，預渲染圖（tools/sprite_baker 烘焙出的 art/baked/*）
## - PLACEHOLDER：程式佔位圖
## - HD：新美術（Leo 2026-12-22 選定：細像素＋濃郁油畫配色＋電影感光影；人物在 art/hd/*、場景見 HdField）。
##   五種野戰場地與攻城戰都有
enum ArtMode { BAKED, PLACEHOLDER, HD }

## 新美術的光影畫質：簡潔（人物不吃光、沒有影子與泛光）、標準（光影、影子、淡淡的泛光）、電影感（再加環境遮蔽、體積霧、光點）
enum LightQuality { SIMPLE, STANDARD, CINEMA }
const LIGHT_NAMES := ["簡潔", "標準", "電影感"]
const LIGHT_KEYS := ["simple", "standard", "cinema"]
## 美術與光影的選擇記在這裡，下次開遊戲沿用
const DISPLAY_PATH := "user://display.cfg"

const MAX_DIRECTIONS := 8

var direction_mode: int = DirectionMode.DIR_8
## 預設 MultiMesh（2026-12-01 本機 500v500：MultiMesh 235 FPS、Sprite3D 151 FPS）；測試功能選單或 --backend=sprite 切回 Sprite3D。
var soldier_backend: int = SoldierBackend.MULTIMESH
## 預設用新美術；找不到圖檔時各角色會自動退回舊的預渲染圖、再退回佔位圖。測試功能選單或 --art=hd|baked|placeholder 切換。
var art_mode: int = ArtMode.HD
var light_quality: int = LightQuality.CINEMA
## 新美術的士兵怎麼畫：true = 零件疊圖（身體、盾、武器、馬各存一份，畫的時候疊起來，省顯示卡記憶體）；
## false = 每種兵、每種狀態先合成一張（舊做法）。測試功能選單或 --units=layers|compose 切換，不影響戰鬥
var unit_layers := true
## 野戰一次最多幾人在場上（雙方合計，BattleSetup.FIELD_OPTIONS），依兩軍兵力分，多的分批進場。攻守城沒有分批，不受影響。
## 設定頁可以調、會記住；--field-men=N 只影響這一次
var field_men := 1000
## 敵我標記一直開著（Tab 點一下切換，見 BattleFlags）
var markers_on := false
## 目前這個戰場是不是新美術的場景（由戰場在建立場地時設定，見 battlefield.gd 的 _update_hd_scene）
var hd_scene := false
## Billboard 方式：false = Y 軸（直立紙片，報告建議的起點）；true = 完全面向相機。
## 相機俯角大時，Y 軸 Billboard 在畫面邊緣會有透視傾斜；兩種都保留，測試功能選單切換比較。
var full_billboard := false
## 相機接近正上方俯視時（OrbitFollowCamera 設定），Y 軸紙片會變成一條線，暫時自動改成完全面向相機。
## 只有舊圖需要；新美術的紙片會自己往鏡頭傾斜（shaders/upright.gdshaderinc）
var auto_full_billboard := false
## 後製效果（景深、泛光、SSAO、霧）。壓力測試可關閉以比較。
var postfx_enabled := true
## 固定亂數種子：同一種子重跑，戰場生成與 AI 隨機值一致（便於比較）。
var battle_seed := 12345
## 戰鬥畫面左下角顯示效能與除錯文字（Esc →「戰場資訊」切換；預設關，左上角改放部隊總覽）
var hud_debug := false
## 除錯繪製（武器掃掠軌跡、小隊目標等）
var debug_draw := false
## 場地類型（BattleTerrain.Type）：啟動參數 --terrain=plains|hills|forest|river|snow|random
var terrain_type := 1
## 俯角補償（0 = 關，1 = 完全補償）：Y 軸 Billboard 是直立紙片，相機越往下看，畫面上就越扁。
## 依相機俯角把角色往上拉長，讓俯視時比例接近正常。完全面向相機模式本來就不會扁，不套用。
var pitch_compensation := 0.85
## 攻城戰（測試功能選單切換）；siege_side：0 = 玩家當攻方（400 人）、1 = 守方（200 人）、-1 = 還沒選（開局先跳選邊畫面）
## 啟動參數 --siege=attack|defend 直接進入
var siege_mode := false
var siege_side := -1
## 打哪一座城（SiegeLayout.of 的編號）；--siege-layout=編號 指定，預設是現有的攻城測試場
var siege_id := SiegeLayout.PROTO
## 這一場額外放哪些攻城器械（"" = 照那座城的格局檔）：用逗號分開，belfry:0 = 攻城塔換掉第 0 道雲梯、moat = 護城河、
## catapult:6 = 投石機 6 發。戰鬥設定、測試功能選單選 ENGINE_KITS 其中一種，--engines= 可以自己寫
var siege_engines := ""
const ENGINE_KITS := [["", "沒有（照這座城）"], ["belfry:0", "攻城塔"], ["moat", "護城河"], ["catapult", "投石機"], ["belfry:0,belfry:1", "兩座攻城塔"], ["belfry:0,fast_catapult", "攻城塔與投石機"], ["belfry:0,belfry:1,fast_catapult", "兩座攻城塔與投石機"], ["belfry:0,moat,catapult", "三種都有"]]
## 兵種閱兵場（TroopParade，測試功能選單；啟動參數 --parade）：平原上排好各國所有兵種，不打仗
var parade := false:
	set(v):
		parade = v
		weapon_test = ""             # 離開閱兵場、開別的戰鬥都會設這個，測試武器的場景一起結束
## 測試武器的場景（WeaponTest；啟動參數 --weapon-test=yard／fight）："yard" 打木人、"fight" 跟士兵實戰、"" 沒有
var weapon_test := ""
## 雲梯由攻方扛去架設（--no-ladder-carry：開局就架好，比較用）
var ladder_carry := true
## 攻城守方遠程優先射梯上、梯腳、扛梯的人（--no-arc-ladder：照舊射最近的，比較用）
var siege_arc_ladder := true
## 攻城雙方弓弩的優先目標：守方城門上方先射推槌兵、攻方先壓制牆頂弓弩手（--no-arc-focus：照舊射最近的，比較用）
var siege_arc_focus := true
## 攻方電腦開始攻城時，下馬的騎兵幾成去爬梯，其他的在城外等著補推槌人手、等城門破（--siege-climb=0～1，比較用）
var siege_cav_climb := 0.5
## 攻方電腦留幾成爬梯步兵等城門破，-1 = 照各國的 siege_hold（--siege-hold=0～1：全部國家用同一個比例，比較用）
var siege_inf_hold := -1.0
## 城門耐久倍率，乘在每座城的 gate_hp 上（2026-12-27 起 2 倍；--gate-hp=1：照舊，比較用）
var gate_hp_mult := 2.0
## 有盾的守軍在牆頂朝城外舉盾擋箭（2026-12-28 Leo；--no-def-shield：照舊，只有 D 國重步兵會舉）
var siege_def_shield := true
## 攻方有盾的步兵爬梯時舉盾、不會被打到硬直（2026-12-28 Leo；--no-ladder-shield：照舊，梯上不舉盾）
var siege_ladder_shield := true
## 攻城槌推進速度（公尺／秒，人手足夠時；--ram-speed=1：照舊）
var siege_ram_speed := 0.4
## 攻城槌兩下之間隔幾秒（2026-12-28 Leo 5 秒，12-29 先試 3 秒；--ram-every=2.4：最早的）
var siege_ram_every := 3.0
## 城門上方落石數量：-1 = 照這座城的配置（城堡 3、城鎮 6）；--gate-rocks=N（0 = 沒有，照舊）
var siege_gate_rocks := -1
## 攻城槌頂棚屋簷半寬（離車身中線幾公尺；推槌兵站在 1.6 公尺）。--ram-roof=W；0 = 頂棚不擋箭（舊版，比較用）
var ram_roof := 1.45
## 城垛擋近戰＋梯口矮牆（2026-12-22）。--no-crenel-block：舊版（梯口整段沒有牆、近戰不看城垛）
var crenel_block := true
## 攻城戰的編成（2026-12-13，從戰鬥設定選單來）：[攻方列, 守方列]，每列 {unit, loadout, count}；空 = 原本固定的 400／200 人
var siege_armies: Array = []
## 野戰的戰鬥設定（初始選單填寫；直接開戰場時用預設值）。見 BattleSetup
var setup: BattleSetup
## 展示影片腳本（--scenario）沿用改版前的固定佈陣，鏡頭腳本才對得上
## 開發用：關掉「人多時士兵分兩組輪流更新」（--no-sim-split），比較效能與結果
var no_sim_split := false
## 戰場運算用哪一版：C++ 引擎（bin/battle_sim.gdextension，預設）或 GDScript 參考版。
## 啟動參數 --sim=gd 強制用 GDScript 版；--sim=check 兩版都跑、逐值比對（測試用）。
## C++ 檔案載入不到（例如沒有編譯該平台）時自動退回 GDScript 版。
enum SimBackend { GD, CPP, CHECK }
var sim_backend := SimBackend.CPP
## 開發統計 --death-stats：每個陣亡者的位置、階段、死因、兇手兵種，投擲武器命中與接敵時間，戰鬥結束印一行 JSON。
## 只在 GDScript 參考版記錄（C++ 事件不帶兇手），所以會自動改用 GDScript 版（結果與 C++ 相同，只是比較慢）
var death_stats := false
## 開發測試 --siege-def-ammo=N：攻城戰守方遠程兵的彈藥 ×N（只用來做對照，預設 1）
var siege_def_ammo := 1


## 目前實際使用 C++ 引擎嗎（設定要求、且類別真的載入了）
func native_sim_enabled() -> bool:
	return sim_backend != SimBackend.GD and not death_stats and ClassDB.class_exists("BattleSim")


## 建立一個 C++ 戰場運算引擎實例（一場戰鬥一個）；用不了時回傳 null。
## 不直接寫 BattleSim.new()：沒有載入 C++ 檔案時，GDScript 會因為找不到類別而整個腳本無法執行。
func new_native_sim() -> Object:
	if not native_sim_enabled():
		return null
	return ClassDB.instantiate("BattleSim")
var legacy_layout := false
## 長槍迎擊（--no-spear-set 關掉，比較用：關掉時和改版前逐值相同）
var spear_set_enabled := true
## 野戰開戰站位（BattleDeploy.Mode）：0 舊站位（照清單由左排到右）、1 基本陣型、2 基本陣型＋依對手微調；騎兵全放一側
var deploy_mode := 2
var deploy_one_wing := false
## 堅守後排補位（2026-12-17；--no-stand-refill 關掉，比較用：關掉時和改版前逐值相同）
var stand_refill_enabled := true
## 士兵自主反應：看到箭飛來先舉盾、弓兵近身換短刀（--no-reactions 關掉，比較用：關掉時行為和改版前相同）
var reactions_enabled := true
## 遠程兵近身威脅優先：貼身的敵人（含玩家）一定當目標、馬停在旁邊也早點拔副武器（--no-near-threat 關掉，比較用）
var near_threat_enabled := true
## 馬匹獨立血量與落馬（--no-horse-hp 關掉，比較用：關掉時和改版前逐值相同；攻城戰一律沒有）
var horse_hp_enabled := true
## 落馬的騎兵重新騎上己方空馬（--no-remount 關掉，比較用：關掉時戰鬥結果和沒有空馬時逐值相同）
var remount_enabled := true
## 盾牌耐久與破盾（2026-12-08；--no-shield-hp 關掉，比較用：關掉時士兵之間和改版前逐值相同、玩家舉盾回到減傷 85%；攻城戰一律沒有）
var shield_hp_enabled := true
## 平舉騎槍衝刺（2026-12-08；--no-couch 關掉，比較用：關掉時士兵之間的騎兵只剩馬身衝撞；攻城戰一律沒有）
var couch_enabled := true
## 人物技能點數與武器熟練度（2026-12-08，CharacterStats）：knight 玩家騎士、hero 英雄孤鴻、lord 電腦主將。
## 測試功能選單「人物技能與熟練度」或 --skills=run:5,power:10、--prof=one_hand:50 設定；重開戰鬥也保留。預設全 0 ＝ 跟改版前一樣
var char_stats := {
	"knight": CharacterStats.from_profile("knight"),
	"hero": CharacterStats.from_profile("guhong"),
	"lord": CharacterStats.from_profile("lord"),            # 舊的共用一份（已不用，保留相容）
	"lord_blue": CharacterStats.from_profile("lord"),       # 藍軍電腦主將（2026-12-17 起各自成長）
	"lord_red": CharacterStats.from_profile("lord"),        # 紅軍電腦主將
}


## 電腦主將的人物技能與成長（t = 陣營）
func lord_stats(t: int) -> CharacterStats:
	if world_battle != null:
		return world_battle.lord_stats[t]
	return char_stats["lord_red" if t == 1 else "lord_blue"]
## 人物成長（2026-12-16）：玩家騎士、英雄在戰鬥中累積熟練度與經驗（--no-growth 關掉，比較用）
var growth_enabled := true
## 配點頁：true = 自由加點（測試用，不用未分配點數）；false = 成長模式（只能用升級拿到的點數）
var free_points := false
## 弓的準心散布（2026-12-22）：關掉＝箭一律射向準心正中央（改版前，--no-aim-spread，比較用）
var aim_spread_enabled := true
## 成長存檔 user://character_progress.json：有畫面時讀寫；headless 批次測試預設不讀不寫（--progress 強制打開、--no-progress 關掉）
var progress_save := true
const PROGRESS_PATH := "user://character_progress.json"
## 從初始選單進入戰場（結算畫面才有「回選單」可用）
var from_menu := false
## 大地圖：正在打的這一場（null = 不是從大地圖打的）。回到大地圖時世界資料也從這裡接
var world_battle: WorldBattle = null
var _setup_before_world: BattleSetup = null


## 從大地圖開戰：換上這一場的設定（測試平台原本的設定先收著）
func begin_world_battle(b: WorldBattle) -> void:
	if world_battle == null:
		_setup_before_world = setup
	world_battle = b
	setup = b.setup
	siege_mode = b.town != ""
	if siege_mode:                         # 玩家攻城或守城：進那座據點的實景
		siege_id = b.siege_scene()
		siege_side = 1 if b.defend else 0
		siege_engines = b.setup.siege_engines
		siege_armies = [b.setup.armies[1], b.setup.armies[0]] if b.defend else b.setup.armies      # [攻方, 守方]
		battle_seed = b.setup.seed_value
	legacy_layout = false


func end_world_battle() -> void:
	if world_battle != null:
		if world_battle.town != "":
			siege_mode = false
			siege_side = -1
			siege_armies = []
		world_battle = null
		setup = _setup_before_world
const LAST_SETUP_PATH := "user://last_setup.json"


func _ready() -> void:
	_setup_input_map()
	_parse_terrain_arg()
	setup = BattleSetup.make_default()
	setup.terrain_type = terrain_type
	if DisplayServer.get_name() != "headless":
		_load_display()
	_parse_dev_args()
	progress_save = DisplayServer.get_name() != "headless"
	var uargs := OS.get_cmdline_user_args()
	if "--progress" in uargs:
		progress_save = true
	if "--no-progress" in uargs:
		progress_save = false
	if "--no-growth" in uargs:
		growth_enabled = false
	load_progress()
	_parse_setup_args()


## 讀成長存檔（騎士、英雄）；沒有檔案就維持 1 級全 0
func load_progress() -> void:
	if not progress_save or not FileAccess.file_exists(PROGRESS_PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PROGRESS_PATH))
	if not (d is Dictionary):
		return
	for k in ["knight", "hero", "lord_blue", "lord_red"]:
		if d.get(k) is Dictionary:
			char_stats[k].load_dict(d[k])


## 寫成長存檔（戰後結算、配點頁關掉時）
func save_progress() -> void:
	if not progress_save:
		return
	var f := FileAccess.open(PROGRESS_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"version": 2, "knight": char_stats["knight"].to_dict(), "hero": char_stats["hero"].to_dict(),
		"lord_blue": char_stats["lord_blue"].to_dict(), "lord_red": char_stats["lord_red"].to_dict()}, "\t"))


## 戰鬥設定相關的啟動參數（方便雲端或批次測試，不必開選單）：
##   --setup=檔案.json   讀入整份設定
##   --per-side=N        雙方各 N 人（照預設比例）
##   --side=blue|red|spectate   玩家陣營
##   --mounted           玩家開局騎馬
##   --morale            打開士氣與潰散（遊戲裡先隱藏、不啟用，見 BattleSetup.MORALE_SHIPPED；加了選單與畫面也會出現）；--no-morale 關掉
##   --no-commanders     野戰沒有主將、指揮官技能、主將成長（純兵種量測用）
##   --no-formation／--formation   關掉／打開陣型完整性
##   --no-spear-set     關掉長槍迎擊（比較用）
##   --no-stand-refill  堅守時前排倒下後排不往前補位（比較用）
##   --no-reactions     關掉士兵自主反應（比較用）
##   --no-near-threat   關掉遠程兵近身威脅優先（比較用）
##   --no-horse-hp      關掉馬匹獨立血量與落馬（比較用）
##   --no-remount       落馬騎兵不會重新騎上空馬（比較用）
##   --no-shield-hp     關掉盾牌耐久與破盾（比較用）
##   --hero             玩家以英雄「孤鴻」（孤鴻斬）出戰
##   --skills=run:5,power:10   玩家（騎士和英雄都套）的人物技能點數：run 步法、riding 騎術、archery 弓術、physique 體魄、shield 持盾、power 近戰技能
##   --prof=one_hand:50        玩家的武器熟練度：one_hand、two_hand、polearm、bow、crossbow
##   --no-aim-spread    關掉弓的準心散布（比較用）
##   --no-archery-speed 弓術不加箭的飛行速度（比較用）
##   --no-growth        玩家不累積熟練度與經驗（比較用）
##   --progress／--no-progress   強制讀寫／不讀寫成長存檔 user://character_progress.json（headless 預設不讀寫）
##   --lord-skills=physique:10 電腦主將（兩方）的人物技能：體魄、近戰技能、弓術有作用
##   --lord-prof=polearm:100   電腦主將（兩方）的武器熟練度：加快出手、放箭間隔
##   --nations=a,d      兩方套用國家的預設混合軍團（--nation-size=N 人，預設 100；國家 id：a、b、d）
##   --cmd=藍,紅        兩方指揮官類型（0 一般、1 戰士型、2 指揮型），例：--cmd=1,2
##   --hero-style=藍,紅  兩方主將的英雄戰鬥風格（none、charger 衝陣、guardian 護衛、skirmisher 游擊），例：--hero-style=none,charger
##   --layout=classic|auto|版型 id   野戰地形的版型（FieldLayout.ALL）；沒寫是 classic ＝ 固定的舊地形，量測才能跟以前比較
##   --ground=auto|even|blue|red   地形對誰有利
##   --field-men=N      野戰一次最多幾人在場上（雙方合計），多的分批進場
##   --hero-log         印出英雄 AI 每次換模式、跑開、倒下
func _parse_setup_args() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--setup="):
			var s := BattleSetup.load_json(a.get_slice("=", 1))
			if s:
				setup = s
				terrain_type = s.terrain_type
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--per-side="):
			var n := int(a.get_slice("=", 1))
			setup.apply_preset(0, n)
			setup.apply_preset(1, n)
		elif a.begins_with("--side="):
			var v := a.get_slice("=", 1)
			setup.player_side = 1 if v == "red" else (-1 if v == "spectate" else 0)
		elif a == "--mounted":
			setup.player_mounted = true
		elif a == "--hero":
			setup.player_hero = true    # 以英雄「孤鴻」出戰
		elif a == "--no-morale":
			setup.morale = false        # 關掉士氣與潰散（比較用）
		elif a == "--morale":
			setup.morale = true
		elif a == "--no-commanders":
			setup.commanders = false
		elif a == "--no-formation":
			setup.formation = false     # 關掉陣型完整性（比較用，與改版前逐值相同）
		elif a == "--formation":
			setup.formation = true
		elif a == "--no-spear-set":
			spear_set_enabled = false   # 關掉長槍迎擊（比較用，與改版前逐值相同）
		elif a == "--no-stand-refill":
			stand_refill_enabled = false   # 堅守時後排不補位（比較用，與改版前逐值相同）
		elif a == "--no-near-threat":
			near_threat_enabled = false
		elif a == "--no-reactions":
			reactions_enabled = false   # 關掉士兵自主反應（比較用，行為與改版前相同）
		elif a == "--no-aim-spread":
			aim_spread_enabled = false
		elif a == "--no-archery-speed":
			CharacterStats.archery_arrow_speed = false
		elif a == "--no-horse-hp":
			horse_hp_enabled = false    # 關掉馬匹獨立血量與落馬（比較用，與改版前逐值相同）
		elif a == "--no-shield-hp":
			shield_hp_enabled = false   # 關掉盾牌耐久與破盾（比較用，與改版前逐值相同）
		elif a == "--no-couch":
			couch_enabled = false       # 關掉平舉騎槍衝刺（比較用）
		elif a == "--no-remount":
			remount_enabled = false     # 落馬騎兵不重新上空馬（比較用：戰鬥結果與沒有空馬時逐值相同）
		elif a.begins_with("--skills="):
			for k in ["knight", "hero"]:
				char_stats[k].apply_text(a.get_slice("=", 1), false)
		elif a.begins_with("--prof="):
			for k in ["knight", "hero"]:
				char_stats[k].apply_text(a.get_slice("=", 1), true)
		elif a.begins_with("--lord-skills="):
			for k in ["lord", "lord_blue", "lord_red"]:
				char_stats[k].apply_text(a.get_slice("=", 1), false)
		elif a.begins_with("--lord-prof="):
			for k in ["lord", "lord_blue", "lord_red"]:
				char_stats[k].apply_text(a.get_slice("=", 1), true)
		elif a.begins_with("--nations="):
			# 兩方套用國家的預設混合軍團（各 --nation-size= 人，預設 100，孤鴻 85），例：--nations=a,d；領主的編成寫 b:guhong
			var v := a.get_slice("=", 1).split(",")
			var n := 0
			for b in OS.get_cmdline_user_args():
				if b.begins_with("--nation-size="):
					n = int(b.get_slice("=", 1))
			if v.size() == 2:
				for side in 2:
					setup.apply_nation(side, v[side], n if n > 0 else TroopTree.army_size(v[side]))
		elif a.begins_with("--cmd="):
			var v := a.get_slice("=", 1).split(",")
			if v.size() == 2:
				setup.commander = [clampi(int(v[0]), 0, 2), clampi(int(v[1]), 0, 2)]
		elif a.begins_with("--hero-style="):
			var v := a.get_slice("=", 1).split(",")
			if v.size() == 2:
				setup.hero_style = [v[0] if HeroStyles.has(v[0]) else "", v[1] if HeroStyles.has(v[1]) else ""]
		elif a.begins_with("--layout="):
			setup.layout = a.get_slice("=", 1)
		elif a.begins_with("--ground="):
			setup.ground = a.get_slice("=", 1) if FieldLayout.GROUNDS.has(a.get_slice("=", 1)) else FieldLayout.AUTO
		elif a.begins_with("--map-size="):
			setup.map_size = int(a.get_slice("=", 1))
		elif a.begins_with("--seed="):
			# 批次測試：換亂數種子（野戰的地形與戰鬥、攻城戰的戰鬥）
			setup.seed_value = int(a.get_slice("=", 1))
			battle_seed = setup.seed_value
		elif a.begins_with("--terrain="):
			setup.terrain_type = terrain_type
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--field-men="):
			field_men = maxi(int(a.get_slice("=", 1)), 2)
			setup = setup.fielded(field_men)
	# 用 --setup= 指定的設定檔寫 "siege": true（選單選了攻城戰）：直接進攻城戰，用設定裡的兩方編成（左欄攻方、右欄守方）
	var from_file := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--setup="):
			from_file = true
	if from_file and setup.siege:
		siege_mode = true
		siege_side = 1 if setup.player_side == 1 else (2 if setup.player_side < 0 and BattleTownAI.has_raid(setup.siege_id) else 0)
		siege_armies = [setup.armies[0].duplicate(true), setup.armies[1].duplicate(true)]
		if siege_id == SiegeLayout.PROTO:
			siege_id = setup.siege_id       # --siege-layout 優先
		if siege_engines == "":
			siege_engines = setup.siege_engines
		battle_seed = setup.seed_value


## 城鎮兩段式攻城的第二段（街道戰）帶進來的人；null = 不是街道戰。street_next 由換場的地方填，Battlefield 開場時拿走：
## 其他任何重新載入（重打、換邊、換場地）都沒有 street_next，會回到第一段
var street: StreetCarry = null
var street_next: StreetCarry = null


## 正在打沒有城牆的據點（村莊戰），或城鎮的街道戰：地形、佈陣、電腦指揮照格局檔的 "raid" 欄位
func raid_mode() -> bool:
	return siege_mode and (BattleTownAI.has_raid(siege_id) or (street != null and BattleTownAI.has_streets(siege_id)))


func street_mode() -> bool:
	return raid_mode() and street != null


## 不打城牆，直接從街道戰開始（測試功能、--streets）：兩方照選的編成，都沒有損失
func fresh_street() -> StreetCarry:
	var c := StreetCarry.new()
	c.attacker = 1 if siege_side == 1 else 0
	c.spectator = siege_side == 2 or (setup.siege and setup.player_side < 0)
	return c


## 重打、換邊前呼叫：直接從街道戰開始的場次，重來還是街道戰；從城牆打過來的回到第一段
func keep_fresh_street() -> void:
	if street_mode() and street.start_n[0] == 0:
		street_next = fresh_street()


## 正在打有城牆的攻城戰
func siege_walls() -> bool:
	return siege_mode and not raid_mode()


## 村莊戰的戰鬥設定：玩家武器、士氣等照戰鬥設定；兵力用選單選的編成，沒選就是預設編成（攻 150、守 100）。
## 藍軍（西側）永遠是攻方。siege_side：0 玩家當攻方、1 守方、2 觀戰
const RAID_MEN := [150, 100]
const STREET_TIME := 600.0      # 街道戰守方撐這麼久就算守住
func raid_setup() -> BattleSetup:
	var s := setup.duplicate_setup()
	s.terrain_type = BattleTerrain.Type.PLAINS
	s.player_side = -1 if siege_side == 2 else maxi(siege_side, 0)
	if street != null:
		# 街道戰：陣營跟第一段一樣，玩家是陣營 0，不管攻守
		s.player_side = -1 if street.spectator else 0
		s.time_limit = STREET_TIME
		if street.start_n[0] > 0:
			s.armies = street.armies()
			return s
		for t in 2:
			var role := 0 if t == street.attacker else 1
			if siege_armies.is_empty():
				# 守方用這座城自己國家的兵
				s.apply_nation(t, "a" if role == 0 else String(TownLayouts.layout(siege_id).get("nation", "a")), RAID_MEN[role])
			else:
				s.armies[t] = (siege_armies[role] as Array).duplicate(true)
		return s
	for t in 2:
		if siege_armies.is_empty():
			s.apply_nation(t, "a", RAID_MEN[t])
		else:
			s.armies[t] = (siege_armies[t] as Array).duplicate(true)
	return s


static func engine_kit_name(kit: String) -> String:
	for k: Array in ENGINE_KITS:
		if k[0] == kit:
			return k[1]
	return kit


## 測試功能選單：換下一種
func next_engine_kit() -> void:
	var at := -1
	for k in ENGINE_KITS.size():
		if ENGINE_KITS[k][0] == siege_engines:
			at = k
	siege_engines = ENGINE_KITS[(at + 1) % ENGINE_KITS.size()][0]


## 「種類:數字」→ 一件器械：belfry 的數字是第幾道雲梯，catapult 的是發數
static func parse_engine(text: String) -> Dictionary:
	var n := int(text.get_slice(":", 1)) if text.contains(":") else 0
	match text.get_slice(":", 0):
		"belfry": return {"type": "belfry", "ladder": n}
		"catapult": return {"type": "catapult", "shots": n} if n > 0 else {"type": "catapult"}
		"fast_catapult": return {"type": "catapult", "shots": n if n > 0 else SiegeCatapult.FAST_SHOTS, "every": SiegeCatapult.FAST_EVERY}
	return {"type": text.get_slice(":", 0)}


## 目前這座城的攻城配置；那座城還沒有攻城配置就用測試場
func siege_layout() -> SiegeLayout:
	var l := SiegeLayout.of(siege_id)
	if l == null:
		push_error("%s 沒有攻城配置，改用攻城測試場" % siege_id)
		l = SiegeLayout.of(SiegeLayout.PROTO)
	if siege_engines != "":
		l.engines = []
		for e: String in siege_engines.split(",", false):
			if e != "moat":
				l.engines.append(parse_engine(e))
			elif l.moat.is_empty() and l.can_add_moat():
				l.moat = l.default_moat()
		for p in l.problems():
			push_warning("攻城器械：%s" % p)
	return l


func _parse_dev_args() -> void:
	var shot := ""
	var frames := 180
	var scenario := ""
	var shots := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--screenshot="):
			shot = a.get_slice("=", 1)
		elif a.begins_with("--screenshot-frames="):
			frames = int(a.get_slice("=", 1))
		elif a.begins_with("--backend="):
			soldier_backend = SoldierBackend.MULTIMESH if a.get_slice("=", 1) == "multimesh" else SoldierBackend.SPRITE3D
		elif a.begins_with("--time=") and HdField.TIMES.has(a.get_slice("=", 1)):     # 開發用：時段 day、dusk、night
			HdField.time_of_day = a.get_slice("=", 1)
		elif a.begins_with("--aged="):          # 開發用：裝備做舊的強度，逗號後面是場景的復古感
			RenderingServer.global_shader_parameter_set("hd_aged", float(a.get_slice("=", 1).get_slice(",", 0)))
			HdField.mood = float(a.get_slice("=", 1).get_slice(",", 1)) if a.contains(",") else HdField.mood
		elif a == "--no-postfx":
			postfx_enabled = false
		elif a.begins_with("--scenario="):
			scenario = a.get_slice("=", 1)
		elif a.begins_with("--shots="):
			shots = a.get_slice("=", 1)
		elif a == "--full-billboard":
			full_billboard = true
		elif a == "--debug-draw":
			debug_draw = true
		elif a == "--no-sim-split":
			no_sim_split = true
		elif a == "--death-stats":
			death_stats = true
		elif a == "--parade":
			parade = true
		elif a.begins_with("--weapon-test="):
			weapon_test = a.get_slice("=", 1)
		elif a == "--no-ladder-carry":
			ladder_carry = false
		elif a == "--no-arc-ladder":
			siege_arc_ladder = false
		elif a == "--no-arc-focus":
			siege_arc_focus = false
		elif a.begins_with("--siege-climb="):
			siege_cav_climb = clampf(float(a.get_slice("=", 1)), 0.0, 1.0)
		elif a.begins_with("--siege-hold="):
			siege_inf_hold = clampf(float(a.get_slice("=", 1)), 0.0, 1.0)
		elif a == "--no-def-shield":
			siege_def_shield = false
		elif a == "--no-ladder-shield":
			siege_ladder_shield = false
		elif a.begins_with("--ram-every="):
			siege_ram_every = maxf(float(a.get_slice("=", 1)), 0.1)
		elif a.begins_with("--ram-speed="):
			siege_ram_speed = maxf(float(a.get_slice("=", 1)), 0.05)
		elif a.begins_with("--gate-rocks="):
			siege_gate_rocks = int(a.get_slice("=", 1))
		elif a.begins_with("--gate-hp="):
			gate_hp_mult = maxf(float(a.get_slice("=", 1)), 0.1)
		elif a == "--no-crenel-block":
			crenel_block = false
		elif a.begins_with("--ram-roof="):
			ram_roof = maxf(float(a.get_slice("=", 1)), 0.0)
		elif a.begins_with("--siege-def-ammo="):
			siege_def_ammo = maxi(int(a.get_slice("=", 1)), 1)
		elif a.begins_with("--sim="):
			var v := a.get_slice("=", 1)
			sim_backend = SimBackend.GD if v == "gd" else (SimBackend.CHECK if v == "check" else SimBackend.CPP)
		elif a.begins_with("--engines="):
			siege_engines = a.get_slice("=", 1)
		elif a.begins_with("--siege-layout="):
			siege_id = a.get_slice("=", 1)
		elif a.begins_with("--siege="):
			siege_mode = true
			siege_side = {"defend": 1, "spectate": 2}.get(a.get_slice("=", 1), 0)
		elif a.begins_with("--art="):
			art_mode = {"placeholder": ArtMode.PLACEHOLDER, "hd": ArtMode.HD}.get(a.get_slice("=", 1), ArtMode.BAKED)
		elif a.begins_with("--units="):
			unit_layers = a.get_slice("=", 1) != "compose"
		elif a.begins_with("--light="):
			light_quality = maxi(LIGHT_KEYS.find(a.get_slice("=", 1)), 0)
	if OS.get_cmdline_user_args().has("--metrics"):
		add_child(load("res://scripts/debug/battle_metrics.gd").new())
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--monkey="):
			add_child(load("res://scripts/debug/monkey_test.gd").new())
		if a.begins_with("--flank-test="):
			add_child(load("res://scripts/debug/flank_test.gd").new())
		if a.begins_with("--form-test="):
			add_child(load("res://scripts/debug/form_test.gd").new())
		if a.begins_with("--charge-test="):
			add_child(load("res://scripts/debug/charge_test.gd").new())
		if a.begins_with("--cav-test="):
			add_child(load("res://scripts/debug/cav_test.gd").new())
		if a == "--controls-test":
			add_child(load("res://scripts/debug/controls_test.gd").new())
		if a.begins_with("--spear-ride="):
			add_child(load("res://scripts/debug/spear_ride_test.gd").new())
	if scenario != "":
		# 展示腳本預設用舊的固定佈陣；有給 --setup= 或 --per-side= 時改用那份野戰設定
		legacy_layout = true
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--setup=") or a.begins_with("--per-side="):
				legacy_layout = false
		var r: Node = load("res://scripts/debug/scenario_runner.gd").new()
		if shots != "":
			r.set("shots_dir", shots)
		r.call("setup", scenario)
		add_child(r)
	if shot != "":
		var n: Node = load("res://scripts/debug/auto_screenshot.gd").new()
		n.set("path", shot)
		n.set("frames", frames)
		add_child(n)


func direction_count() -> int:
	return 4 if direction_mode == DirectionMode.DIR_4 else 8


func mirror_enabled() -> bool:
	return direction_mode == DirectionMode.DIR_8_MIRROR


func direction_mode_name() -> String:
	match direction_mode:
		DirectionMode.DIR_8:
			return "8 方向"
		DirectionMode.DIR_8_MIRROR:
			return "5 方向＋鏡像"
		_:
			return "4 方向"


func cycle_direction_mode() -> void:
	direction_mode = (direction_mode + 1) % 3
	direction_mode_changed.emit()


## 目前美術模式下的預渲染圖集；佔位圖模式或檔案不存在時回傳 null
func baked_set(set_name: String) -> BakedSpriteSet:
	if art_mode == ArtMode.PLACEHOLDER:
		return null
	if hd_units():
		var hd := BakedSpriteSet.get_set(set_name, true)
		if hd:
			return hd
	return BakedSpriteSet.get_set(set_name)


func toggle_art_mode() -> void:
	art_mode = {ArtMode.HD: ArtMode.BAKED, ArtMode.BAKED: ArtMode.PLACEHOLDER}.get(art_mode, ArtMode.HD)
	_save_display()
	art_mode_changed.emit()


func art_mode_name() -> String:
	return {ArtMode.HD: "新", ArtMode.BAKED: "舊", ArtMode.PLACEHOLDER: "程式佔位圖"}[art_mode]


## 人物要不要用新美術的圖：新美術的場景，而且士兵用 MultiMesh 畫（Sprite3D 後端只支援舊圖）
func hd_units() -> bool:
	return hd_scene and soldier_backend == SoldierBackend.MULTIMESH


func set_field_men(n: int) -> void:
	field_men = n
	_save_display()


func toggle_markers() -> void:
	markers_on = not markers_on
	_save_display()


func toggle_unit_layers() -> void:
	unit_layers = not unit_layers
	_save_display()


func cycle_light_quality() -> void:
	light_quality = (light_quality + 1) % LIGHT_NAMES.size()
	_save_display()
	apply_light_quality()
	light_quality_changed.emit()


## 把光影畫質套到人物：吃不吃光（全域著色器參數）、要不要投影
func apply_light_quality() -> void:
	RenderingServer.global_shader_parameter_set("hd_lit", light_quality != LightQuality.SIMPLE)
	get_tree().set_group("hd_caster", "cast_shadow", hd_shadow_setting())


func hd_shadow_setting() -> int:
	return GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if light_quality == LightQuality.SIMPLE else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED


func _save_display() -> void:
	var f := ConfigFile.new()
	f.set_value("display", "art", art_mode)
	f.set_value("display", "light", light_quality)
	f.set_value("display", "unit_layers", unit_layers)
	f.set_value("display", "markers", markers_on)
	f.set_value("display", "field_men", field_men)
	f.save(DISPLAY_PATH)


func _load_display() -> void:
	var f := ConfigFile.new()
	if f.load(DISPLAY_PATH) == OK:
		art_mode = clampi(int(f.get_value("display", "art", art_mode)), 0, ArtMode.size() - 1)
		unit_layers = bool(f.get_value("display", "unit_layers", unit_layers))
		field_men = clampi(int(f.get_value("display", "field_men", field_men)), BattleSetup.FIELD_OPTIONS[0], BattleSetup.FIELD_OPTIONS[-1])
		markers_on = bool(f.get_value("display", "markers", markers_on))
		light_quality = clampi(int(f.get_value("display", "light", light_quality)), 0, LIGHT_NAMES.size() - 1)


## 目前相機下 Y 軸 Billboard 角色要拉高的倍率（腳底不動）
func billboard_stretch(cam: Camera3D) -> float:
	if use_full_billboard() or cam == null or pitch_compensation <= 0.0:
		return 1.0
	var f := -cam.global_basis.z
	var cos_p := Vector2(f.x, f.z).length()
	return lerpf(1.0, 1.0 / maxf(cos_p, 0.5), pitch_compensation)


## 新美術人物紙片的「上」方向（長度 = 拉高倍率）；跟 shaders/upright.gdshaderinc 的 upright_axis 同一套公式，要一起改
func upright_axis(cam: Camera3D, foot: Vector3) -> Vector3:
	if use_full_billboard():
		return cam.global_basis.y
	const MIN_A := 0.5
	var rn := (foot - cam.global_position).normalized()
	var p := (cam.global_basis.y - rn * cam.global_basis.y.dot(rn)).normalized()
	var side := rn.cross(p)
	var up := (Vector3.UP - side * side.y).normalized()
	var a := up.dot(p)
	var b := up.dot(rn)
	if a < MIN_A:
		b = signf(b) * sqrt(1.0 - MIN_A * MIN_A) * maxf(a, 0.0) / MIN_A
		a = MIN_A
	return (p * a + rn * b) * lerpf(1.0, 1.0 / a, pitch_compensation)


func billboard_mode() -> BaseMaterial3D.BillboardMode:
	return BaseMaterial3D.BILLBOARD_ENABLED if use_full_billboard() else BaseMaterial3D.BILLBOARD_FIXED_Y


func use_full_billboard() -> bool:
	return full_billboard or auto_full_billboard


func backend_name() -> String:
	return "MultiMesh" if soldier_backend == SoldierBackend.MULTIMESH else "Sprite3D"


# ---------------------------------------------------------------------------
# 輸入對應：預設按鍵全部在 InputBindings（scripts/core/input_bindings.gd），這裡只負責套用。
# 測試功能（方向數、除錯繪製、後端、場地切換…）沒有快捷鍵，改在選單的「測試功能」點選。
# ---------------------------------------------------------------------------
func _setup_input_map() -> void:
	InputBindings.apply_defaults()


# ---------------------------------------------------------------------------
# 場地類型
# ---------------------------------------------------------------------------
func _parse_terrain_arg() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--terrain="):
			var key := a.get_slice("=", 1)
			if key == "random":
				terrain_type = randi() % BattleTerrain.TYPE_KEYS.size()
			elif BattleTerrain.type_from_key(key) >= 0:
				terrain_type = BattleTerrain.type_from_key(key)


func next_terrain() -> void:
	terrain_type = (terrain_type + 1) % BattleTerrain.TYPE_KEYS.size()
	setup.terrain_type = terrain_type


func random_terrain() -> void:
	var n := BattleTerrain.TYPE_KEYS.size()
	terrain_type = (terrain_type + 1 + randi() % (n - 1)) % n
	setup.terrain_type = terrain_type
