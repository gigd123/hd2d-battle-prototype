class_name Interaction
extends RefCounted
## 互動鍵（預設 F，動作名 "interact"）的通用提示系統：每一幀找出玩家現在「能互動的東西」，
## 畫面下方顯示「按 F 上馬」這類提示，按下互動鍵就執行同一個選項（提示和按鍵永遠一致）。
##
## 目前的選項：
##   上馬：靠近自己的馬（活著、沒人騎）。
##   上馬（空馬）：靠近戰場上的空馬，不分陣營（敵方的馬也能騎，見 LooseHorses）。
##   下馬：騎在馬上、鏡頭往下看（俯角 ≥ DISMOUNT_PITCH）才出現，避免打仗時誤按下馬。
##   其他互動物件：場景裡加入群組 GROUP 的節點，實作下面三個方法就會自動列入（之後 NPC 對話、撿東西都走這裡）：
##     interact_text(player) -> String      提示文字（不含「按 F」），回傳空字串＝現在不能互動
##     interact_range() -> float            距離（公尺）
##     interact(player) -> void             按下互動鍵時呼叫
## 多個選項同時成立時取最近的；下馬永遠優先；騎在馬上時只能用 mounted_ok 的（例如城門）。

const GROUP := &"interactable"
const DISMOUNT_PITCH := 50.0      # 騎馬時鏡頭俯角（度）超過這個才顯示「下馬」；平常是 35 度


## 回傳 {"text": 提示文字, "act": Callable}；沒有可互動的東西回傳空字典
static func best(pl) -> Dictionary:
	if pl == null or pl.dead or pl.down_t > 0.0 or pl._mount_t >= 0.0 or pl.is_slamming():
		return {}
	if pl.mounted:
		if pl.cam_rig != null and pl.cam_rig.pitch_deg >= DISMOUNT_PITCH:
			return {"text": "下馬", "act": Callable(pl, "_dismount")}
		return _near(pl, func(n): return n.get("mounted_ok") == true)
	var out := {}
	var bd := INF
	var p: Vector3 = pl.global_position
	var h = pl.horse
	if h != null and not h.dead and h.rider == null:
		var d := p.distance_to(h.global_position)
		if d <= pl.mount_range and d < bd:
			bd = d
			out = {"text": "上馬", "act": Callable(pl, "_start_mount")}
	var lh = pl.battle.get("loose") if pl.battle != null else null
	if lh != null:
		var k: int = lh.nearest(p, -1, pl.mount_range)
		if k >= 0:
			var d := Vector2(lh.pos[k].x - p.x, lh.pos[k].z - p.z).length()
			if d < bd:
				bd = d
				var foe := int(lh.team[k]) != int(pl.team)
				out = {"text": "上馬（敵方的馬）" if foe else "上馬", "act": Callable(pl, "_take_loose_horse").bind(k)}
	return _near(pl, func(_n): return true, out, bd)


## 群組裡最近的一個；沒有比 bd 更近的就回傳 out
static func _near(pl, ok: Callable, out := {}, bd := INF) -> Dictionary:
	var p: Vector3 = pl.global_position
	for n in pl.get_tree().get_nodes_in_group(GROUP):
		if not (n is Node3D) or not n.has_method("interact_text") or not ok.call(n):
			continue
		var t: String = n.interact_text(pl)
		if t == "":
			continue
		var d := p.distance_to((n as Node3D).global_position)
		if d <= float(n.interact_range()) and d < bd:
			bd = d
			out = {"text": t, "act": Callable(n, "interact").bind(pl)}
	return out


## 畫面提示（「按 F 上馬」）；沒有可互動的東西回傳空字串
static func prompt(pl) -> String:
	var b := best(pl)
	if b.is_empty():
		return ""
	return Lang.t("按 {0} {1}", [InputBindings.key_text("interact"), b["text"]])
