extends Node
## 敵方步兵會不會圍攻落單玩家的檢查（不開畫面）：
##   godot --headless --path . --fixed-fps 60 res://scenes/surround_check.tscn（加 -- 人數 只看那一種；--sim=check 連 C++ 一起比對）
## 玩家步行站著不動、打不死，友軍定在 14 公尺外，N 個敵方重裝步兵從 4 公尺外開始。印出最後 15 秒：
##   盯著玩家的平均人數、每人每 10 秒換目標幾次、站得到攻擊距離內的平均人數、每秒出手幾次、玩家周圍被占的方向（8 等分）。結尾 PASS／FAIL。

const WARM := 5.0
const TIME := 20.0
const SIZES := [3, 5, 8, 12]

var ok := true
var sizes: Array = []
var bf: Node
var t := 0.0
var n := 0
var home := {}
var last := {}
var s := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			sizes.append(int(a))
	if sizes.is_empty():
		sizes = SIZES.duplicate()
	_next.call_deferred()


func _next() -> void:
	if bf != null:
		bf.queue_free()
		bf = null
		await get_tree().process_frame
	if sizes.is_empty():
		print("[surround] %s" % ("PASS" if ok else "FAIL"))
		get_tree().quit(0 if ok else 1)
		return
	n = sizes.pop_front()
	var st := BattleSetup.make_default()
	st.terrain_type = BattleTerrain.Type.PLAINS
	st.player_side = 0
	st.player_mounted = false
	st.player_weapons = ["sword"]
	st.player_counts = false
	st.morale = false
	st.seed_value = 7
	st.armies = [[{"unit": 0, "loadout": "tt:a:a_heavy_inf", "count": 12}], [{"unit": 0, "loadout": "tt:a:a_heavy_inf", "count": n}]]
	st.nation = ["a", "a"]
	GameConfig.setup = st
	t = 0.0
	home.clear()
	last.clear()
	s = {"on": 0.0, "sw": 0, "near": 0.0, "hit": 0, "dir": 0.0, "k": 0}
	bf = load("res://scenes/battlefield.tscn").instantiate()
	add_child(bf)


func _physics_process(delta: float) -> void:
	if bf == null or bf.get("battle") == null or bf.player == null:
		return
	var b: BattleManager = bf.battle
	var pp: Vector3 = bf.player.global_position
	bf.player.hp = 250.0
	if home.is_empty():
		if b.count == 0:
			return
		var q := 0
		for i in b.count:
			var a := q * 0.5 - n * 0.25
			home[i] = (Vector3(-14.0, 0, i * 1.2 - 7.0) if b.team[i] == 0 else Vector3(4.0 * cos(a), 0, 4.0 * sin(a)))
			if b.team[i] != 0:
				q += 1
				b.pos[i] = pp + home[i]
		for sq in b.squad_count:
			if b.squad_team[sq] == 1:
				b.squad_order[sq] = BattleManager.Order.CHARGE
	t += delta
	var dirs := {}
	for i in b.count:
		b.hp[i] = 100.0
		if b.team[i] == 0:
			b.pos[i] = pp + home[i]      # 玩家被打退也跟著退，一直在 14 公尺外
			b.vel[i] = Vector3.ZERO
			b.atk_cooldown[i] = 5.0
			continue
		if t < WARM:
			last[i] = b.target[i]
			continue
		var on := b.target[i] == BattleManager.TARGET_PLAYER
		s["on"] += 1.0 if on else 0.0
		if b.target[i] != last[i]:
			s["sw"] += 1
			last[i] = b.target[i]
		var d := b.pos[i] - pp
		d.y = 0.0
		if d.length() < b._l_reach[b.lo[i]] + 0.1:
			s["near"] += 1.0
			dirs[int(floor((atan2(d.x, d.z) + PI) / (PI / 4.0))) % 8] = true
		if on and b.atk_anim[i] > 0.45 - delta * 0.5 * b.sim_div and not home.has(-1 - i):
			s["hit"] += 1
			home[-1 - i] = true
		elif b.atk_anim[i] < 0.3:
			home.erase(-1 - i)
	if t >= WARM:
		s["k"] += 1
		s["dir"] += dirs.size()
	if t >= TIME:
		var k := float(s["k"])
		var on_n: float = s["on"] / k
		var sw: float = float(s["sw"]) / n / (TIME - WARM) * 10.0
		var near: float = s["near"] / k
		print("[surround] %2d 人：盯著玩家 %.1f、換目標 %.1f 次/人/10秒、攻擊距離內 %.1f、出手 %.2f 次/秒、占 %.1f 個方向" % [n, on_n, sw, near, s["hit"] / (TIME - WARM), s["dir"] / k])
		# 人夠多時至少 4 人一直盯著玩家、不會來回換目標、至少 2 人同時打得到
		ok = ok and on_n >= minf(n, 4) - 0.2 and sw < 3.0 and near >= 1.8
		t = -INF
		_next()
