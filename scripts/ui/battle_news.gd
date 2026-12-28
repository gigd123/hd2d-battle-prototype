class_name BattleNews
extends RefCounted
## 戰場事件通知：把士氣系統的逐隊事件（某隊潰散、某隊重新集結）整理成玩家看得懂的戰況。
## 只讀戰場資料、不改任何狀態，士氣公式完全不動。
##
## - 合併：同一方、同一種事件，在 WINDOW 秒內發生的合併成一則（「我方左翼：步兵 3 隊潰散」）。
## - 位置：左翼／中央／右翼，以「我方面對敵軍」的方向為準（觀戰時以藍軍為準），敵方也用同一個左右，
##   所以「敵方左翼」就是畫面上在我方左手邊的那群敵人。
## - 分級：
##   重要（畫面中央橫幅＋事件欄紅／金色）：一次 3 隊以上潰散，或這一方潰散中的小隊第一次達到 4 成（全線動搖，
##   之後要等集結回到 25% 以下才會再報）
##   注意（只進事件欄，黃色）：一次 2 隊潰散、一次 3 隊以上重新集結
##   一般（只進事件欄，灰白色）：單一小隊潰散、少量重新集結
##   指揮官倒下、技能等原本的士氣提示（morale_event）一律算重要。

enum Tier { MINOR, NOTICE, MAJOR }

const WINDOW := 3.0              # 合併視窗（秒，跟著遊戲時間）
const MAJOR_COUNT := 3           # 一次幾隊潰散算重要
const NOTICE_COUNT := 2
const LINE_BREAK := 0.4          # 潰散中的小隊佔這一方存活小隊的比例 ≥ 這個 → 全線動搖
const BROKEN_RESET := 0.25
const FLANK_MIN_HALF := 20.0     # 部隊左右展開不到這個半寬（公尺）就不分左右翼
const TYPE_NAMES := ["步兵", "弓兵", "騎兵"]
const FLANK_NAMES := ["左翼", "中央", "右翼"]

var bm: BattleManager
var view_team := 0               # 「我方」是哪一方（觀戰時 0 = 藍軍）
var spectator := false
## 新整理好的事件：[文字, 細節, Tier, 是否我方(或藍軍)]，HUD 每幀取走
var out: Array = []

var _clock := 0.0
var _log := OS.get_cmdline_user_args().has("--news-log")   # 命令列加 --news-log：印出每則整理後的通知
var _broken := [false, false]  # 這一方已經報過「全線動搖」（潰散比例掉回 BROKEN_RESET 以下才會再報）
var _pending := {}               # "陣營|種類" → {start, items: [[兵種, 翼]]}


func _init(p_bm: BattleManager, p_view_team: int, p_spectator: bool) -> void:
	bm = p_bm
	view_team = p_view_team
	spectator = p_spectator


func side_name(t: int) -> String:
	if spectator:
		return BattleSetup.SIDE_NAMES[t]
	return "我方" if t == view_team else "敵方"


static func type_group(ut: int) -> int:
	return 0 if (ut == BattleManager.UnitType.INFANTRY or ut == BattleManager.UnitType.SWORDSMAN) else ut


## BattleManager.squad_morale_event 接到這裡
func on_squad_event(kind: StringName, s: int) -> void:
	if s < 0 or s >= bm.squad_count:
		return
	var t := bm.squad_team[s]
	var key := "%d|%s" % [t, kind]
	if not _pending.has(key):
		_pending[key] = {"start": _clock, "team": t, "kind": kind, "items": []}
	_pending[key]["items"].append([type_group(bm.command_type(s)), flank_of(s)])


## 原本的士氣提示（指揮官倒下、回到戰場、技能）：直接當重要事件
func on_text_event(text: String) -> void:
	_out([text, "", Tier.MAJOR, true])


func _out(ev: Array) -> void:
	out.append(ev)
	if _log:
		print("[news] t=%.1f %s %s %s" % [bm.battle_time, ["一般", "注意", "重要"][ev[2]], ev[0], ev[1]])


func update(delta: float) -> void:
	_clock += delta
	for key in _pending.keys():
		var p: Dictionary = _pending[key]
		if _clock - float(p["start"]) >= WINDOW:
			_pending.erase(key)
			_publish(p)


## 這一隊在哪一翼：0 左、1 中、2 右；部隊太窄（不分左右）回傳 -1
func flank_of(s: int) -> int:
	var t := bm.squad_team[s]
	var fwd := bm._army_center(1 - view_team) - bm._army_center(view_team)
	fwd.y = 0.0
	if fwd.length_squared() < 1.0:
		fwd = Vector3(1, 0, 0) if view_team == 0 else Vector3(-1, 0, 0)
	var right := fwd.normalized().cross(Vector3.UP)
	# 這一方的中心與左右展開：只看沒在潰散的小隊（潰散的已經跑開，會把範圍拉歪）
	var c := Vector3.ZERO
	var n := 0
	for q in bm.squad_count:
		if bm.squad_team[q] == t and bm.squad_alive[q] > 0 and bm.squad_order[q] != BattleManager.Order.ROUT:
			c += bm.squad_center[q]
			n += 1
	if n == 0:
		return -1
	c /= n
	var half := 0.0
	for q in bm.squad_count:
		if bm.squad_team[q] == t and bm.squad_alive[q] > 0 and bm.squad_order[q] != BattleManager.Order.ROUT:
			half = maxf(half, absf((bm.squad_center[q] - c).dot(right)))
	if half < FLANK_MIN_HALF:
		return -1
	var x := (bm.squad_center[s] - c).dot(right)
	if absf(x) < half / 3.0:
		return 1
	return 2 if x > 0.0 else 0


## 這一方存活小隊中正在潰散的比例
func rout_ratio(t: int) -> Vector2i:
	var alive := 0
	var rout := 0
	for q in bm.squad_count:
		if bm.squad_team[q] == t and bm.squad_alive[q] > 0:
			alive += 1
			if bm.squad_order[q] == BattleManager.Order.ROUT:
				rout += 1
	return Vector2i(rout, alive)


func _publish(p: Dictionary) -> void:
	var t: int = p["team"]
	var items: Array = p["items"]
	var n := items.size()
	var side := side_name(t)
	var mine := t == view_team
	var by_type := [0, 0, 0]
	var by_flank := [0, 0, 0]
	for it in items:
		by_type[it[0]] += 1
		if it[1] >= 0:
			by_flank[it[1]] += 1
	var types: Array[String] = []
	for k in 3:
		if by_type[k] > 0:
			types.append(Lang.t("{0} {1} 隊", [TYPE_NAMES[k], by_type[k]]))
	var type_txt := Lang.list(types)
	# 位置：大多數（2/3 以上）在同一翼就寫那一翼，否則列出分布
	var main_flank := -1
	var flank_parts: Array[String] = []
	for k in 3:
		if by_flank[k] > 0:
			flank_parts.append(Lang.t("{0} {1}", [FLANK_NAMES[k], by_flank[k]]))
		if by_flank[k] * 3 >= n * 2:
			main_flank = k
	var where: String = FLANK_NAMES[main_flank] if main_flank >= 0 else ""
	var spread: String = Lang.t("（{0}）", [Lang.list(flank_parts)]) if main_flank < 0 and flank_parts.size() > 1 else ""
	var head: String = Lang.t("{side}{where}", {"side": side, "where": where}) if where != "" else side
	if p["kind"] == &"rout":
		var rr := rout_ratio(t)
		var ratio := float(rr.x) / rr.y if rr.y > 0 else 0.0
		var broken: bool = ratio >= LINE_BREAK and not _broken[t]
		if broken:
			_broken[t] = true
		if n >= MAJOR_COUNT or broken:
			var title := ""
			if broken:
				title = Lang.t("{0}全線動搖", [side])
			elif where != "":
				title = Lang.t("{0}{1}開始崩潰", [side, where])
			else:
				title = Lang.t("{0}多處陣線崩潰", [side])
			var detail := Lang.t("{0}潰散{1}，存活小隊 {2}／{3} 隊潰散中", [type_txt, spread, rr.x, rr.y])
			_out([title, detail, Tier.MAJOR, mine])
		else:
			var tier := Tier.NOTICE if n >= NOTICE_COUNT else Tier.MINOR
			_out([Lang.t("{0}：{1}潰散{2}", [head, type_txt, spread]), "", tier, mine])
	else:
		var rr2 := rout_ratio(t)
		if rr2.y > 0 and float(rr2.x) / rr2.y < BROKEN_RESET:
			_broken[t] = false
		var tier := Tier.NOTICE if n >= MAJOR_COUNT else Tier.MINOR
		_out([Lang.t("{0}：{1}重新集結", [head, type_txt]), "", tier, mine])
