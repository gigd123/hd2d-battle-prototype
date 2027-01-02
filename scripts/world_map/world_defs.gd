class_name WorldDefs
extends RefCounted
## 最小大地圖的固定資料與數值（2026-12-23，原型）：地形區域、據點、開局的領主。全部是佔位名稱與暫定數值，改這裡就好。
## 單位：地圖 1 單位只是抽象距離（一個據點到下一個約 60～90），時間用「小時」。

## 現在用哪張地圖："ab" = A、B 兩國的原型（有領主、遭遇、戰鬥）；"five_nations" = 五國世界地圖（只有地形與主要據點，試走距離用）
const AB := "ab"
const FIVE := "five_nations"
static var map := AB
static var grid: WorldGrid = null          # 烘焙的地圖（過不去的地方、繞路）；A、B 原型沒有，直線走
static var size := AB_SIZE                 # 地圖範圍，中心在原點（x 往東、y 對應 3D 的 z 往南）
static var settlements: Array = AB_SETTLEMENTS
static var villages: Array = []            # 村莊（五國地圖）：town = 屬於哪座據點，其他欄位同據點。只能路過，不能進去補兵
static var parties: Array = AB_PARTIES     # 開局的軍隊，第一筆是玩家

const AB_SIZE := Vector2(240, 160)
## 五國地圖 2026-12-25 放大 1.5 倍（Leo）：看的距離、追的距離跟著放大；速度只加 1.2 倍，因為以後還有行軍技能會再加快
static var stretch := 1.0                  # 距離類的數值乘幾倍（SIGHT、LORD_SIGHT、FAR_*、BEAT_RINGS…）
static var pace := 1.0                     # 移動速度乘幾倍
const FIVE_STRETCH := 1.5
const FIVE_PACE := 1.2
const EDGE := 4.0                          # 離地圖邊緣至少這麼遠
const PLAYER := "player"

# --- 移動 ---
const BASE_SPEED := 4.0                    # 每小時幾單位（小部隊、純步兵、平原）
const SIZE_SLOW := 0.0015                  # 每多一人慢 0.15%，最多慢三成
const SIZE_SLOW_MAX := 0.30
const CAV_FAST := 0.30                     # 全騎兵時快三成，照比例算
## 各地形的移動倍率，順序同 BattleTerrain.Type（平原、丘陵、森林、河谷、雪地）
## 雪地 0.7 → 0.85（Leo 2026-12-24：雪地減速調低，B 國走西南山口才不會比繞道 A 國慢）
const TERRAIN_SPEED := [1.0, 0.75, 0.7, 0.6, 0.85]
const CONTACT := 3.0                       # 兩支軍隊多近算碰上
const TOWN_REACH := 9.5                    # 離據點中心多近算抵達（模型的城牆外）
const VILLAGE_REACH := 6.5

# --- 補兵與傷兵 ---
const REFILL_PER_HOUR := 2.0               # 在己方據點每小時補幾人（補到原本編成）
const HEAL_FIELD := 1.0 / 72.0             # 傷兵每小時恢復的比例：野外平均 3 天
const HEAL_TOWN := 1.0 / 24.0              # 據點裡平均 1 天

# --- 戰後（WorldBattle）---
const WOUNDED_SHARE := 0.30                # 倒下的士兵 3 成變傷兵、7 成陣亡（Leo 2026-12-23）
const LOSER_BACK := 0.70                   # 敗方逃走、被打散的人有多少歸隊
const RETREAT_BACK := 0.90                 # 撤退時還在場上的人有多少帶得走
const CAPTURED_BACK := 0.25                # 被俘時剩下的人有多少逃回己方據點
const REST_HOURS := 72.0                   # 戰敗後休養幾小時（這段時間不補兵，傷兵照常恢復）
const RETREAT_DIST := 12.0
const CAPTURE_DAYS := Vector2i(3, 5)
# --- 領主行動（WorldLords）---
const LORD_THINK := 0.5                    # 每幾小時判斷一次
const LORD_SIGHT := 26.0                   # 多遠會去追
const LORD_FEAR_RANGE := 15.0              # 多近會怕
const LORD_FEAR := 1.5                     # 對方兵力是自己幾倍以上就逃
const LORD_DARE := 0.95                    # 自己兵力是對方幾倍以上才追
const LORD_REFILL_AT := 0.5                # 剩不到編成的幾成就回去補兵
const LORD_CHASE_HOURS := 18.0             # 追多久還追不上就放棄，並且同樣久不再追人（× stretch ÷ pace）
# --- 省算：離玩家遠的軍隊算得粗一點，照樣巡邏、交戰、補兵（WorldState.tick）---
const FAR_FROM_PLAYER := 100.0             # 離玩家多遠算遠處；可見範圍更大時自動往外推（FAR_MARGIN）
const FAR_MARGIN := 40.0
const FAR_THINK := 2.0                     # 遠處的領主每幾小時判斷一次（附近的是 LORD_THINK）
const FAR_STEP := 5                        # 遠處幾步併成一步走（5 步 = 15 分鐘）
# --- 玩家看得到多遠（只影響畫面，看不到的軍隊照樣活動）---
const SIGHT := 45.0                        # 離玩家幾單位以內的軍隊才看得到，約半天的路程。暫定，改這裡就好；要大於 LORD_SIGHT，才來得及看到追過來的敵軍
const SIGHT_KEEP := 1.1                    # 看到之後要再遠幾倍才消失，在邊緣才不會閃
# --- 交戰消耗（WorldClash，領主對領主、領主攻城）：每一步照兵力比扣兵 ---
const FIGHT_HOURS := 8.0                   # 野戰勢均力敵時打幾小時；兵力差越多結束越快（× 弱÷強）
const STORM_HOURS := 10.0                  # 攻打城牆勢均力敵時打幾小時
const CLASH_MIN := 1.5                     # 再懸殊也要打幾小時
const CLASH_STEP := 0.5                    # 每幾小時扣一次兵、看有沒有人加入
const CLASH_QUIT_GAP := 0.8                # 弱的一方不到強的幾成，才會提早撤退；更接近就打到底
const CLASH_QUIT := 0.6                    # 弱的一方倒下幾成就撤退（再乘性格；打到底是 AUTO_LOSE_DEAD）
const REINFORCE := 1.0                     # 附近的領主看到友軍交戰：加上自己之後，兵力要是敵方幾倍才趕去（乘性格）
const JOIN_RANGE := 10.0                   # 開打時友軍多近會一起上（五國地圖再乘 stretch；同一支大軍用 CALL_NEAR）
const JOIN_MEN := 500                      # 一邊最多幾人上場，再多的在旁邊等
const JOIN_ALL := 2000                     # 玩家的野戰：一邊最多幾人參戰；場上的人數看設定（GameConfig.field_men），多的分批進場（BattleWaves）
const SAFE_HOURS := 8.0                    # 玩家打完、撤離後多久不會被追
const WITHDRAW_LOSS := 0.10                # 被比自己快的敵軍追上還要撤離時，走散多少人
# --- 攻城（WorldSiege，五國地圖）---
const GUARD := {"capital": 300, "city": 120, "castle": 70}      # 守軍編制，不含城裡的領主
const GUARD_GROW := 0.5                    # 守軍每小時補幾人（被圍時不補）
## 城牆讓守方兵力乘幾倍，看據點原本是哪一國蓋的。照 2026-12-29 電腦對打 125 場算的（五國互攻，300～420 人打 200 人，攻城槌 3 秒一下、騎兵下馬）；B 守得最穩，再來是 E。兩國相剋不算進來（WorldSiege._edge）
const WALL := {"a": 1.65, "b": 2.0, "c": 1.65, "d": 1.65, "e": 1.85}
const SIEGE_PREP := {"capital": 72.0, "city": 48.0, "castle": 24.0}      # 圍城準備（做雲梯、衝車）幾小時才攻打；越大座越久，援軍才來得及
const PLAYER_PREP := {"castle": 24.0, "city": 36.0}      # 玩家圍城（雲梯與攻城槌、工程 0 點）；城鎮、首都一樣久（Leo 2026-12-30）
const SIEGE_ASK := 24.0                    # 玩家圍城準備好之後說「再圍一陣子」，幾小時後再問
const SIEGE_PATIENCE := 72.0               # 一直不夠強，圍多久就撤
const SIEGE_DARE := 1.15                   # 兵力比（已算城牆）多少才去圍城
const SIEGE_LOST := 1.15                   # 收復失土時願意冒多一點險
const SIEGE_STORM := 1.0                   # 準備好之後多少才攻打
const SIEGE_STAY := 0.7                    # 低於這個就撤圍；中間的等援軍
const SIEGE_ENOUGH := 1.5                  # 友軍圍城已經這麼有把握，就不用再去幫
const SIEGE_FAR := 220.0                   # 從駐地走過去（換算成平原）多遠以內的據點才會去打
const SIEGE_HELP := 150.0                  # 多遠以內會去幫忙圍城、解圍
const LEAVE_SHARE := 0.25                  # 攻下後帶頭的領主留多少人當守軍
const HOLD_HOURS := 48.0                   # 攻下後在城裡待多久
const CAMP_GAP := 5.0                      # 一起圍城的軍隊隔多遠紮營
# --- 召集（WorldCampaign，五國地圖）---
## 國王隔幾天可以再召集一次出兵（從上一次結束算起）。A、D 好戰；B、C 比較少；E 只在有失土時才召集。救援不受這個限制
const CALL_EVERY := {"a": 25.0, "b": 45.0, "c": 45.0, "d": 25.0, "e": 15.0}
const CALL_LORDS := {"a": 8, "b": 7, "c": 6, "d": 7, "e": 4}      # 出兵最多叫幾位，其餘留在國內防守
const CALL_FIRST := 8.0                    # 開局幾天後才有第一次召集
const CALL_STAGGER := 4.0                  # 各國第一次錯開幾天
const CALL_RETRY := 3.0                    # 沒有打得下的目標，隔幾天再看
const CALL_WORTH := {"capital": 4.0, "city": 3.0, "castle": 1.0}
const CALL_LOST := 2.0                     # 失土的價值乘幾倍
const CALL_DARE := 1.3                     # 兵力比多少才召集（攻城已算城牆）
const CALL_GO := 1.05                      # 集結完，來的人至少要這麼強才出發
const CALL_READY := 0.8                    # 兵力剩編成幾成以上的領主才叫
const CALL_QUIT := 0.35                    # 跟著大軍時剩不到幾成就回家
const CALL_REACH := 240.0                  # 目標離集結據點最遠多少（換算成平原）
const CALL_FROM := 520.0                   # 從多遠叫人，約四、五天路程
const CALL_FROM_RELIEF := 260.0
const CALL_GATHER := 120.0                 # 集結最多等幾小時
const CALL_GATHER_RELIEF := 60.0
const CALL_LIMIT := 25.0                   # 整趟最多幾天
const CALL_NEAR := 30.0                    # 多近算在一起行動
const CALL_FILE := 1.0                     # 前後兩支隔幾小時出發
## 巡邏點：己方據點外圍、國境河岸，最後兩個深入對方境內
const PATROL := {
	"a": [Vector2(-80, 26), Vector2(-60, 4), Vector2(-42, -30), Vector2(-22, -8), Vector2(-18, 22), Vector2(-16, -52), Vector2(-4, 6), Vector2(20, 14), Vector2(30, -30)],
	"b": [Vector2(80, 0), Vector2(62, -14), Vector2(44, 48), Vector2(26, -14), Vector2(22, 34), Vector2(26, -60), Vector2(12, 4), Vector2(-14, 14), Vector2(-24, -20)],
}

# --- 兵力比（我方 ÷ 敵方）與自動結算 ---
const TIER_WORTH := [1.0, 1.2, 1.6, 2.1, 2.6]   # 第 1～5 階一個人抵幾個第 1 階
const ODDS_EVEN := 0.8                     # 這個以上是均勢或優勢
const ODDS_HOPELESS := 0.4                 # 低於這個不能坐鎮，直接戰敗
const AUTO_PENALTY := 0.9                  # 坐鎮、自動結算時我方兵力打幾折
## 每國一個人的實戰表現（階級以外的裝備差別）。照 A、B 預設軍團電腦對打校正。
## 2026-12-24 B 國精簡兵種後 100 對 100 打 20 場 A 贏 9 場，A 從 1.13 改 1.0（人數不等的組合還沒重量）
const NATION_WORTH := {"a": 1.0, "b": 1.0}
## 兩國相剋（WorldBattle.edge）："ab" = a 對 b，五種地形各一個倍率，順序同 BattleTerrain.Type
## 2026-12-29 用預設軍團電腦對打 580 場校正（90～200 人、五種地形、兩邊換邊、關士氣，含 PR 210 兵種與 PR 212 電腦騎兵打法）。
## 五種地形平均的均勢人數大約：100 名 A = 107 名 B = 105 名 C = 135 名 D = 78 名 E；100 名 B = 103 名 C = 112 名 D = 76 名 E；100 名 C = 118 名 D = 77 名 E；100 名 D = 58 名 E。
## 相剋不能連乘（A 特別剋 D）。只用在野戰；五國攻城不用，見 WorldSiege._edge
## 換兵種數值或電腦打法後要重量，做法與資料在專案資料夾 bench/2026-12-29_自動結算重校
const MATCHUP := {
	"ab": [1.18, 1.16, 1.17, 1.2, 1.15],
	"ac": [1.16, 1.13, 1.14, 1.11, 0.99],
	"ad": [1.44, 1.48, 1.44, 1.38, 1.34],
	"ae": [0.95, 0.98, 0.97, 0.94, 0.98],
	"bc": [1.02, 0.99, 0.99, 1.01, 0.93],
	"bd": [1.05, 1.05, 1.05, 1.06, 1.05],
	"be": [0.86, 0.85, 0.85, 0.84, 0.85],
	"cd": [1.16, 1.15, 1.12, 1.19, 1.18],
	"ce": [0.88, 0.89, 0.87, 0.88, 0.98],
	"de": [0.68, 0.66, 0.7, 0.67, 0.7],
}
const AUTO_LUCK := 0.13                    # 運氣：雙方兵力各上下浮動
const AUTO_WIN_LOSS := 0.72                # 勢均力敵時勝方倒下的比例
const AUTO_WIN_POW := 4.0                  # 兵力差越大勝方倒下越少：上面的數字 × (敗方÷勝方兵力) 的幾次方
const AUTO_LOSE_DEAD := 0.85               # 敗方倒下的比例，其餘逃走
# --- 被俘機率（打輸而且玩家倒下，或兵力懸殊時退出）---
const CAPTURE_BASE := 0.55
const CAPTURE_MOUNTED := 0.15              # 騎馬出戰時減多少
const CAPTURE_CAV := 0.30                  # 剩下的人全是騎兵時減多少，照比例算

const NATION_COLOR := {"a": Color(0.25, 0.45, 0.85), "b": Color(0.80, 0.24, 0.20), "c": Color(0.80, 0.88, 0.93), "d": Color(0.79, 0.60, 0.26), "e": Color(0.42, 0.41, 0.48),
	"n": Color(0.56, 0.62, 0.22), "o": Color(0.92, 0.46, 0.12), "f": Color(0.18, 0.36, 0.22), "m": Color(0.20, 0.52, 0.56), "bandit": Color(0.36, 0.27, 0.20)}      # n～m 是境外部落（WorldTribes）

## 地形區域：先比對河，再依序比對圓形區域，都不在就是平原。r = 半徑
const RIVER := [Vector2(14, -80), Vector2(6, -52), Vector2(16, -26), Vector2(4, 0), Vector2(-8, 24), Vector2(4, 50), Vector2(-4, 80)]
const RIVER_VALLEY := 9.0                  # 離河中線多近算河谷
const RIVER_WATER := 2.6                   # 畫面上的水面半寬
const REGIONS := [
	{"type": BattleTerrain.Type.FOREST, "at": Vector2(-44, 34), "r": 21.0},
	{"type": BattleTerrain.Type.FOREST, "at": Vector2(-28, 48), "r": 15.0},
	{"type": BattleTerrain.Type.FOREST, "at": Vector2(44, -46), "r": 20.0},
	{"type": BattleTerrain.Type.FOREST, "at": Vector2(66, -58), "r": 14.0},
	{"type": BattleTerrain.Type.HILLS, "at": Vector2(-62, -48), "r": 24.0},
	{"type": BattleTerrain.Type.HILLS, "at": Vector2(-36, -30), "r": 16.0},
	{"type": BattleTerrain.Type.HILLS, "at": Vector2(58, 42), "r": 25.0},
	{"type": BattleTerrain.Type.HILLS, "at": Vector2(34, 22), "r": 14.0},
]

const AB_SETTLEMENTS := [
	{"id": "a_city", "name": "白橡城", "kind": "city", "nation": "a", "at": Vector2(-88, 14)},
	{"id": "a_castle", "name": "鷹崖堡", "kind": "castle", "nation": "a", "at": Vector2(-50, -42)},
	{"id": "b_city", "name": "臨川城", "kind": "city", "nation": "b", "at": Vector2(90, -12)},
	{"id": "b_castle", "name": "赤嶺關", "kind": "castle", "nation": "b", "at": Vector2(52, 38)},
]

## 開局的軍隊。第一筆是玩家。size = 編成人數，兵種比例用各國預設混合軍團
const AB_PARTIES := [
	{"id": PLAYER, "name": "你", "nation": "a", "size": 80, "at": Vector2(-76, 20)},
	{"id": "a_lord1", "name": "艾德蒙伯爵", "nation": "a", "size": 75, "at": Vector2(-96, 26)},
	{"id": "a_lord2", "name": "海瑟男爵", "nation": "a", "size": 60, "at": Vector2(-42, -34)},
	{"id": "b_lord1", "name": "衛長風", "nation": "b", "size": 100, "at": Vector2(76, -1)},
	{"id": "b_lord2", "name": "韓書", "nation": "b", "size": 85, "at": Vector2(98, -24)},
	{"id": "b_lord3", "name": "賀朔", "nation": "b", "size": 70, "at": Vector2(44, 46)},
]

# --- 五國地圖的領主（WorldLords）---
const BEAT_RINGS := [22.0, 38.0]           # 駐守的領主在駐地外圍多遠巡邏
## 各國國王的作風（Leo 2026-12-25：A、D 積極擴張，B、C 偏穩固國內，E 不輕易開戰）
##   field／guard  機動、駐守的領主各會去騷擾幾座最近的敵國據點（0 = 不去）
##   out           會不會追到國境外；false = 只打踏進自己國境的敵軍
const STANCE := {
	"a": {"field": 4, "guard": 2, "out": true}, "d": {"field": 4, "guard": 2, "out": true},
	"b": {"field": 2, "guard": 0, "out": true}, "c": {"field": 2, "guard": 0, "out": true},
	"e": {"field": 0, "guard": 0, "out": false},
	# 境外部落佔到據點之後
	"n": {"field": 2, "guard": 2, "out": true}, "o": {"field": 2, "guard": 2, "out": true}, "f": {"field": 2, "guard": 2, "out": true}, "m": {"field": 2, "guard": 2, "out": true},
}
const GUARD_MIN := 4                       # 直直走得到的巡邏點少於幾個，就加上要繞路的
const RAID_FAR := 240.0                    # 只去多遠以內（換算成平原）的敵國據點騷擾；附近的鄰國都停戰時就留在國內
const BORDER_SPOTS := 6                    # 機動的領主輪流去最靠近敵國的幾座己方據點
const HOME_SHARE := 4                      # 每幾段巡邏回駐地一次，中間那段去騷擾敵國
const HOME_HOURS := 12.0                   # 回駐地待幾小時

## 五國世界地圖的領主（2026-12-24，名字、駐地、人數全部暫定）。army = 用國家檔 lord_armies 的哪一份編成，不寫就是國家預設軍團
## look = LordDefs 的 id：大地圖上騎馬帶旗的人、戰場上的敵方主將都用他的外型
## seat = 駐守哪座據點；also = 兼管哪座（只是城主，不會特地去守）；field = 平時不守自己的據點、去各國邊境的機動部隊；village = 只有村莊的小領主，seat 是村莊，待在村裡等國王召集（召集還沒做，所以現在不出門）；
## 2026-12-25 加到 77 位，一座據點一位（D 國三位各管兩座）。第二批照 LordDefs 的 home；其餘駐地是 Claude 排的，暫定。
## keep = 只在自己國境內巡邏（B、C、E 的國王，守長城的）
## homeland = 平時只守自己的領地與國土，國王召集時照樣出國境（泰特，Leo 2026-12-31）
## E 國刻意只有五位（以少打多）
## size = 開局的帶兵數，也是補兵補到的人數。各級範圍（2026-12-25 Leo）：
##   A、B：國王 200～250、城鎮 150～200、城堡 100～150、村莊 70～100
##   C、D：國王 190～230、城鎮 140～190、城堡 90～130、村莊 60～90
##   E：國王 180～220、城鎮 130～180、城堡 90～120、村莊 70～90
## 級別看 seat
const FIVE_LORDS := [
	{"name": "國王 奧德里克", "look": "a_king", "nation": "a", "size": 230, "seat": "a_capital"},
	{"name": "大元帥 雷恩哈特", "look": "a_marshal", "nation": "a", "size": 190, "seat": "a_town"},
	{"name": "艾德溫子爵", "look": "a_edwin", "nation": "a", "size": 160, "seat": "a_town_river"},
	{"name": "謝弗子爵", "look": "a_cheff", "nation": "a", "size": 165, "seat": "a_town_port", "army": "a:cheff"},            # 白帆港在鹿林堡（愛德華）與丘塔堡（克里斯）之間
	{"name": "葛爾文男爵", "look": "a_gerwin", "nation": "a", "size": 160, "seat": "a_town_silver", "army": "a:gerwin"},
	{"name": "克萊門子爵", "look": "a_clement", "nation": "a", "size": 165, "seat": "a_town_abbey"},
	{"name": "葛蘭特伯爵", "look": "a_grant", "nation": "a", "size": 145, "seat": "a_castle", "field": true, "army": "a:grant"},
	{"name": "海瑟男爵", "look": "a_hesser", "nation": "a", "size": 115, "seat": "a_castle_bridge"},
	{"name": "雷納德男爵", "look": "a_reynard", "nation": "a", "size": 120, "seat": "a_castle_north"},
	{"name": "柯文男爵", "look": "a_corwin", "nation": "a", "size": 120, "seat": "a_castle_east"},
	{"name": "魯珀特男爵", "look": "a_rupert", "nation": "a", "size": 110, "seat": "a_castle_moat"},
	{"name": "博蒙子爵", "look": "a_beaumont", "nation": "a", "size": 130, "seat": "a_castle_vine"},
	{"name": "狄恩男爵", "look": "a_deane", "nation": "a", "size": 125, "seat": "a_castle_cross"},
	{"name": "艾許林男爵", "look": "a_ashlin", "nation": "a", "size": 110, "seat": "a_castle_falls"},
	{"name": "奧斯溫男爵", "look": "a_oswin", "nation": "a", "size": 110, "seat": "a_castle_coast"},
	{"name": "「鐵岩」克里斯男爵", "look": "a_chris", "nation": "a", "size": 130, "seat": "a_castle_motte", "army": "a:chris"},
	{"name": "杜蘭男爵", "look": "a_durand", "nation": "a", "size": 115, "seat": "a_castle_bend"},
	{"name": "「疾風」愛德華男爵", "look": "a_edward", "nation": "a", "size": 125, "seat": "a_castle_hunt", "army": "a:edward"},
	{"name": "奧爾本騎士", "look": "a_alban", "nation": "a", "size": 85, "seat": "a_village_mill", "village": true},
	{"name": "托賓騎士", "look": "a_tobin", "nation": "a", "size": 80, "seat": "a_village_river", "village": true},
	{"name": "傑洛姆騎士", "look": "a_jerome", "nation": "a", "size": 85, "seat": "a_village_cross", "village": true},
	{"name": "威伯莊園主", "look": "a_wilbur", "nation": "a", "size": 75, "seat": "a_village_manor_lake", "village": true},
	{"name": "葛倫莊園主", "look": "a_glenn", "nation": "a", "size": 75, "seat": "a_village_manor_hill", "village": true},
	{"name": "皇帝 陸承衍", "look": "b_emperor", "nation": "b", "size": 230, "seat": "b_capital", "keep": true},
	{"name": "「孤鴻」凌鎮嶽", "look": "guhong", "nation": "b", "size": 150, "seat": "b_wall_town", "army": "b:guhong", "keep": true},            # 長城北段主將
	{"name": "石崇山", "look": "b_shi", "nation": "b", "size": 160, "seat": "b_town_forge"},
	{"name": "蘇衡", "look": "b_suheng", "nation": "b", "size": 155, "seat": "b_town_terrace"},
	{"name": "方仲和", "look": "b_fang", "nation": "b", "size": 165, "seat": "b_town_canal"},
	{"name": "顧行遠", "look": "b_gu", "nation": "b", "size": 155, "seat": "b_town_oasis"},
	{"name": "許忠", "look": "b_xuzhong", "nation": "b", "size": 130, "seat": "b_wall_castle", "army": "b:xuzhong", "keep": true},            # 孤鴻的親信，擅長防守（Leo 2026-12-25）
	{"name": "曹令則", "look": "b_cao", "nation": "b", "size": 120, "seat": "b_wall_south", "keep": true},            # 皇帝親信
	{"name": "謝冬", "look": "b_xiedong", "nation": "b", "size": 125, "seat": "b_castle_ridge", "army": "b:xiedong", "keep": true},            # 孤鴻的親信，被派系丟來丟去、流落到長城（Leo 2026-12-25）
	{"name": "衛長風", "look": "b_wei", "nation": "b", "size": 140, "seat": "b_castle_lake"},
	{"name": "賀朔", "look": "b_heshuo", "nation": "b", "size": 145, "seat": "b_castle", "field": true},
	{"name": "周巨川", "look": "b_zhou", "nation": "b", "size": 120, "seat": "b_castle_isle"},
	{"name": "霍遠", "look": "b_huoyuan", "nation": "b", "size": 110, "seat": "b_castle_desert"},
	{"name": "裴玄度", "look": "b_pei", "nation": "b", "size": 130, "seat": "b_castle_palace"},
	{"name": "薛鎮", "look": "b_xue", "nation": "b", "size": 120, "seat": "b_castle_lock"},
	{"name": "秦牧野", "look": "b_qin", "nation": "b", "size": 130, "seat": "b_castle_eight"},
	{"name": "韓書", "look": "b_shenyue", "nation": "b", "size": 125, "seat": "b_castle_sea", "army": "b:hanshu"},
	{"name": "韓烈", "look": "b_hanlie", "nation": "b", "size": 120, "seat": "b_castle_karst"},
	{"name": "田大成", "look": "b_tian", "nation": "b", "size": 75, "seat": "b_village_terrace", "village": true},
	{"name": "杜九", "look": "b_du", "nation": "b", "size": 80, "seat": "b_village_road", "village": true},
	{"name": "國王 伊瓦爾", "look": "c_king", "nation": "c", "size": 210, "seat": "c_capital", "keep": true},
	{"name": "艾琳", "look": "c_elin", "nation": "c", "size": 155, "seat": "c_town_deer"},
	{"name": "哈康", "look": "c_haakon", "nation": "c", "size": 160, "seat": "c_town_lake", "field": true},
	{"name": "烏莎", "look": "c_usha", "nation": "c", "size": 145, "seat": "c_town_spring"},
	{"name": "部落領袖 赫洛德", "look": "c_herold", "nation": "c", "size": 120, "seat": "c_castle_west"},
	{"name": "西格妮", "look": "c_signe", "nation": "c", "size": 115, "seat": "c_castle_east"},
	{"name": "羅德馬伯爵", "look": "c_rodmar", "nation": "c", "size": 130, "seat": "c_castle", "field": true},            # 貴族騎士派系
	{"name": "烏爾法", "look": "c_ulfar", "nation": "c", "size": 130, "seat": "c_castle_steps", "field": true},            # 雪熊部落
	{"name": "阿達爾貝伯爵", "look": "c_adalbert", "nation": "c", "size": 115, "seat": "c_castle_isle"},
	{"name": "泰特男爵", "look": "c_ttt1619", "nation": "c", "size": 120, "seat": "c_castle_cliff", "army": "c:ttt1619", "homeland": true},            # 寒崖堡離鹿原鎮、霜門堡兩位部落領主最近
	{"name": "奈瑪", "look": "c_naima", "nation": "c", "size": 105, "seat": "c_castle_bay"},
	{"name": "尤爾格男爵", "look": "c_jorg", "nation": "c", "size": 110, "seat": "c_castle_ring"},
	{"name": "安塞姆騎士", "look": "c_anselm", "nation": "c", "size": 70, "seat": "c_village_river", "village": true},
	{"name": "提伯騎士", "look": "c_tibor", "nation": "c", "size": 75, "seat": "c_village_hill", "village": true},
	{"name": "赫伯騎士", "look": "c_herbert", "nation": "c", "size": 75, "seat": "c_village_pond_hill", "village": true},
	{"name": "國王 烏洛克", "look": "d_chief", "nation": "d", "size": 210, "seat": "d_capital", "also": "d_castle_bog"},
	{"name": "哈爾瓦雅爾", "look": "d_harvar", "nation": "d", "size": 155, "seat": "d_town_bay"},
	{"name": "「山貓」本特雅爾", "look": "d_bengt", "nation": "d", "size": 130, "seat": "d_castle_cape", "also": "d_castle_ship", "army": "d:lynx35"},
	{"name": "希格麗德雅爾", "look": "d_sigrid", "nation": "d", "size": 130, "seat": "d_castle_south", "also": "d_castle_iron", "army": "d:sigrid"},
	{"name": "布蘭卡雅爾", "look": "d_branka", "nation": "d", "size": 110, "seat": "d_castle_north"},
	{"name": "戈爾姆雅爾", "look": "d_gorm", "nation": "d", "size": 115, "seat": "d_castle_west"},
	{"name": "「小馬」馬格努斯雅爾", "look": "d_magnus", "nation": "d", "size": 130, "seat": "d_castle_barrow", "field": true, "army": "d:lynx35"},
	{"name": "「睡熊」尤恩雅爾", "look": "d_jorn", "nation": "d", "size": 130, "seat": "d_castle_wood", "field": true, "army": "d:lynx25"},
	{"name": "哈爾斯坦雅爾", "look": "d_halstein", "nation": "d", "size": 120, "seat": "d_castle_ring"},
	{"name": "茵格薇雅爾", "look": "d_ingvi", "nation": "d", "size": 100, "seat": "d_castle_isle"},
	{"name": "「蠻牛」福爾克雅爾", "look": "d_folke", "nation": "d", "size": 115, "seat": "d_castle_pass", "army": "d:lynx20"},
	{"name": "茹娜雅爾", "look": "d_runa", "nation": "d", "size": 105, "seat": "d_castle_falls"},
	{"name": "「金雞」托爾瓦雅爾", "look": "d_torvald", "nation": "d", "size": 75, "seat": "d_village_farm", "village": true, "army": "d:lynx25"},
	{"name": "歐妮頭人", "look": "d_oddny", "nation": "d", "size": 70, "seat": "d_village_shore_wood", "village": true},
	{"name": "國王 奧托卡", "look": "e_king", "nation": "e", "size": 200, "seat": "e_capital", "keep": true},
	{"name": "瑪蒂爾德女伯爵", "look": "e_matilda", "nation": "e", "size": 150, "seat": "e_town", "keep": true},
	{"name": "康拉德伯爵", "look": "e_konrad", "nation": "e", "size": 115, "seat": "e_castle", "keep": true},            # 國王的堂弟
	{"name": "魯道夫男爵", "look": "e_rudolf", "nation": "e", "size": 100, "seat": "e_castle_kin", "keep": true},
	{"name": "葛蕾塔騎士", "look": "e_greta", "nation": "e", "size": 80, "seat": "e_village_mine", "village": true},
]


## 領主的統率（0～10，2026-12-27 Leo：國王全滿、領主大多 6～10、他設定的重要領主 8～10、凌鎮嶽 10）。鍵是 look。
## 沒列的：城主 7、只有村莊的小領主 6。帶兵數照上面的 size，不超過 lord_limit()
const COMMAND := {
	"a_king": 10, "b_emperor": 10, "c_king": 10, "d_chief": 10, "e_king": 10,
	# Leo 設定過的重要領主
	"guhong": 10, "a_marshal": 10, "a_edward": 8, "a_chris": 9, "a_cheff": 10, "b_wei": 8, "b_xiedong": 8, "b_xuzhong": 9, "c_herold": 9, "c_ttt1619": 8, "d_sigrid": 9,
	"d_bengt": 9, "d_jorn": 8, "d_magnus": 8, "d_folke": 8, "d_torvald": 8,
	# 其他有特色的
	"a_grant": 8, "b_cao": 8, "b_heshuo": 8, "c_haakon": 8, "c_rodmar": 8, "c_ulfar": 8, "e_matilda": 8, "e_konrad": 8, "f_moragh": 10,
	"a_hesser": 6, "a_rupert": 6, "a_ashlin": 6, "a_oswin": 6, "a_durand": 6, "b_suheng": 6, "b_fang": 6, "b_gu": 6,
	"c_naima": 6, "c_jorg": 6, "d_ingvi": 6, "d_runa": 6,
}


## 領主的基本上限，看駐地（Leo 2026-12-27：給領主比玩家高的基本上限，才放得下各級的帶兵數）
const LORD_LIMIT := {"village": 50, "castle": 70, "city": 110, "capital": 150}


## 領主最多帶幾人：基本＋統率每點 10，跟玩家（WorldEco.limit）同一條公式
static func lord_limit(l: Dictionary) -> int:
	var s := settlement(l["seat"])
	return int(LORD_LIMIT["capital" if s.get("capital", false) else s["kind"]]) + _command(l) * CharacterStats.COMMAND_PER


static func _command(d: Dictionary) -> int:
	return COMMAND.get(d.get("look", ""), 6 if d.get("village", false) else 7)


## 這位領主的統率。不是領主（強盜、守軍、A、B 原型）是 0
static func command(id: String) -> int:
	var d := party_def(id)
	if map != FIVE or d.is_empty() or id == PLAYER:
		return 0
	return _command(d)


## 這座據點的領主（建議），A、B 原型沒有。第一位是城主
static func lords_at(id: String) -> Array:
	if map != FIVE:
		return []
	var out := FIVE_LORDS.filter(func(l): return id in [l["seat"], l.get("also", "")])
	var town: String = settlement(id).get("town", "")
	return out if town == "" or not out.is_empty() else lords_at(town)      # 沒有自己的小領主的村莊，歸那座據點的領主


## 換地圖。要在建立或讀取 WorldState 之前呼叫
static func use(id: String) -> void:
	if id == map:
		return
	map = id
	_index = {}
	villages = []
	stretch = FIVE_STRETCH if id == FIVE else 1.0
	pace = FIVE_PACE if id == FIVE else 1.0
	grid = null if id == AB else WorldGrid.open(id)
	if grid == null:
		size = AB_SIZE
		settlements = AB_SETTLEMENTS
		parties = AB_PARTIES
		return
	size = grid.size
	settlements = []
	for s in grid.info["settlements"]:
		var d: Dictionary = s.duplicate()
		d["at"] = WorldGrid.vec(s["at"])
		settlements.append(d)
	for v in grid.info["villages"]:
		var d: Dictionary = v.duplicate()
		d.merge({"at": WorldGrid.vec(v["at"]), "kind": "village", "capital": false, "scene": v["id"], "nation": settlement(v["town"])["nation"]}, true)
		villages.append(d)
	_index = {}
	parties = [{"id": PLAYER, "name": "你", "nation": "a", "size": 80, "at": WorldState.gate(settlement("a_capital"))}]
	for l in FIVE_LORDS:
		var d: Dictionary = l.duplicate()
		d["id"] = lord_id(l)
		d["size"] = mini(l["size"], lord_limit(l))
		d["at"] = WorldState.gate(settlement(l["seat"]))
		d["inside"] = l["seat"]
		parties.append(d)


## 領主的 id 跟著駐地走：改名字不會讓存檔對不上
static func lord_id(l: Dictionary) -> String:
	return "lord_" + l["seat"]


static func party_def(id: String) -> Dictionary:
	for d in parties:
		if d["id"] == id:
			return d
	return WorldTribes.lord(id)


## 沒有外交時兩國是不是敵人：不同國就是，境外部落彼此不打。遊戲裡判斷敵我用 WorldDiplomacy.hostile，停戰、和平在那裡
static func hostile(a: String, b: String) -> bool:
	return a != b and not (WorldTribes.has(a) and WorldTribes.has(b))


static var _index := {}                    # 編號 → 據點或村莊


## 據點或村莊；沒有這個編號就是空的
static func settlement(id: String) -> Dictionary:
	if _index.is_empty():
		for s in settlements + villages:
			_index[s["id"]] = s
	return _index.get(id, {})


## 離中心多近算抵達，門口也在正南方這麼遠
static func reach(s: Dictionary) -> float:
	return VILLAGE_REACH if s["kind"] == "village" else TOWN_REACH


static func river_dist(p: Vector2) -> float:
	var best := INF
	for k in RIVER.size() - 1:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, RIVER[k], RIVER[k + 1])))
	return best


## 這個位置是哪種地形（BattleTerrain.Type）：決定移動速度，也決定在這裡開打時進哪種戰場
static func terrain_at(p: Vector2) -> int:
	if grid:
		return grid.type_at(p)
	if river_dist(p) <= RIVER_VALLEY:
		return BattleTerrain.Type.RIVER
	for r in REGIONS:
		if p.distance_to(r["at"]) <= float(r["r"]):
			return int(r["type"])
	return BattleTerrain.Type.PLAINS


static func clamp_to_map(p: Vector2) -> Vector2:
	var h := size * 0.5 - Vector2(EDGE, EDGE)
	return p.clamp(-h, h)
