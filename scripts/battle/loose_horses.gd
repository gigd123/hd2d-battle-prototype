class_name LooseHorses
extends RefCounted
## 空馬（Phase 5 前半）：騎兵的騎士先陣亡、馬還活著時，馬不再跟著消失，而是留在戰場上：
## 先受驚往外狂奔幾秒，安靜下來後慢慢走動、低頭吃草；附近有落馬的騎兵時會走過去讓他重新上馬（不分陣營：
## 2026-12-07 Leo「落馬的騎士只要看到其他馬都可以騎，敵方的也是」；--remount-own 改回只配同陣營，比較用）。
## 玩家走到空馬旁邊按互動鍵（F）也能騎走，同樣不分陣營。
##
## 只在野戰、而且有馬匹血量時才有（GameConfig.horse_hp_enabled）。空馬不會被攻擊、不擋路、不影響士兵之間的戰鬥；
## 唯一影響戰局的是「重新上馬」（--no-remount 關掉 = 戰鬥結果和沒有空馬時逐值相同，比較用）。
## 用自己的亂數，不動士兵模擬的亂數；C++ 引擎不用改（上馬只改 GDScript 傳給 C++ 的兵種、配置、馬血陣列）。

const MAX := 256                 # 同時最多幾匹空馬（滿了就蓋掉最舊的）
const FLEE_SPEED := 8.5          # 受驚狂奔速度（m/s）
const TROT_SPEED := 5.0          # 走向落馬騎兵（小跑，追得上走路的步兵）
const WALK_SPEED := 1.4          # 閒晃
const ACCEL := 6.0               # 加減速（m/s²）：騎士剛死時馬順著衝鋒的速度慢慢停下來
const SPOOK_R := 2.4             # 敵兵靠這麼近：再受驚跑開一小段
const SEEK_R := 40.0             # 安靜下來的空馬會走向這個距離內的落馬騎兵（看得到的距離）
const REMOUNT_R := 1.7           # 走到這麼近、騎兵沒在倒地或出手：上馬
const REMOUNT_TIME := 0.6        # 上馬花的時間（期間不能動也不能出手）
const SOLDIER_GAP := 1.3         # 空馬和士兵保持的距離（只是畫面上不要疊在一起）

enum Mode { NONE, FLEE, IDLE, WANDER, GRAZE, SEEK }

var pos := PackedVector3Array()
var prev_pos := PackedVector3Array()
var vel := PackedVector3Array()
var face := PackedVector3Array()
var hp := PackedFloat32Array()
var kind := PackedStringArray()      # 坐騎種類（TroopDefs.HORSES 的 id；"" = 戰馬）：玩家騎走時照這個換速度（鹿）
var team := PackedByteArray()
var mode := PackedByteArray()
var timer := PackedFloat32Array()
var want := PackedVector3Array()     # 想走的方向（水平、單位長）
var seek := PackedInt32Array()       # 走向哪個士兵（-1 = 沒有）
var phase := PackedFloat32Array()    # 步伐相位（畫面用）
var active := 0                      # 目前有幾匹
var _next := 0
var _seek_t := 0.0
var rng := RandomNumberGenerator.new()
var n_spawned := PackedInt32Array([0, 0])
var n_remount := PackedInt32Array([0, 0])
var n_player_take := 0
var n_player_take_foe := 0
var n_remount_foe := PackedInt32Array([0, 0])   # 騎上敵方的馬（依騎兵陣營）
var own_only := OS.get_cmdline_user_args().has("--remount-own")


func _init() -> void:
	rng.seed = 73310
	pos.resize(MAX); prev_pos.resize(MAX); vel.resize(MAX); face.resize(MAX); hp.resize(MAX); kind.resize(MAX)
	team.resize(MAX); mode.resize(MAX); timer.resize(MAX); want.resize(MAX); seek.resize(MAX); phase.resize(MAX)
	mode.fill(Mode.NONE)
	seek.fill(-1)


## 騎士陣亡、馬還活著：留下一匹空馬（順著原本的速度衝出去，然後受驚狂奔）
## calm = true：不受驚、直接站著（玩家換騎別匹馬時，留下原本那匹）
## mount = 坐騎種類（TroopDefs.HORSES 的 id；"" = 戰馬）
func spawn(p: Vector3, v: Vector3, f: Vector3, team_id: int, horse_hp: float, calm := false, mount := "") -> void:
	var k := -1
	for j in MAX:
		var c := (_next + j) % MAX
		if mode[c] == Mode.NONE:
			k = c
			break
	if k < 0:
		k = _next              # 滿了：蓋掉最舊的
	else:
		active += 1
	_next = (k + 1) % MAX
	pos[k] = p
	prev_pos[k] = p
	var hv := Vector3(v.x, 0.0, v.z)
	if hv.length() > FLEE_SPEED + 3.0:
		hv = hv.normalized() * (FLEE_SPEED + 3.0)
	vel[k] = hv
	var base := hv.normalized() if hv.length() > 2.0 else Vector3(f.x, 0.0, f.z).normalized()
	if base.length_squared() < 0.5:
		base = Vector3.FORWARD
	face[k] = base
	want[k] = base.rotated(Vector3.UP, rng.randf_range(-0.7, 0.7))
	hp[k] = horse_hp
	kind[k] = "" if mount == "warhorse" else mount
	team[k] = team_id
	mode[k] = Mode.FLEE
	timer[k] = rng.randf_range(2.0, 3.5)
	seek[k] = -1
	phase[k] = rng.randf() * 3.0
	if calm:
		mode[k] = Mode.IDLE
		timer[k] = 2.0
		return                 # 玩家換馬留下的，不算進「騎士陣亡留下的空馬」統計
	n_spawned[clampi(team_id, 0, 1)] += 1


func remove(k: int) -> void:
	if mode[k] != Mode.NONE:
		mode[k] = Mode.NONE
		active -= 1
		seek[k] = -1


## 玩家互動：附近 r 公尺內最近的空馬（team_id = -1 不分陣營；-1 = 沒有）
func nearest(p: Vector3, team_id: int, r: float) -> int:
	var best := -1
	var bd := r * r
	for k in MAX:
		if mode[k] == Mode.NONE or (team_id >= 0 and team[k] != team_id) or TroopDefs.HORSES.get(kind[k], {}).get("no_mount", false):
			continue
		var d := Vector2(pos[k].x - p.x, pos[k].z - p.z).length_squared()
		if d <= bd:
			bd = d
			best = k
	return best


func tick(bm: BattleManager, delta: float) -> void:
	if active == 0:
		return
	_seek_t -= delta
	var do_seek := _seek_t <= 0.0
	if do_seek:
		_seek_t = 1.0
		_assign_seek(bm)
	var terrain := bm.terrain
	for k in MAX:
		if mode[k] == Mode.NONE:
			continue
		prev_pos[k] = pos[k]
		var p := pos[k]
		# 附近的士兵：保持距離（只是畫面），有敵兵貼過來就受驚
		var push := Vector3.ZERO
		var enemy_d := INF
		var enemy_dir := Vector3.ZERO
		var c0 := bm._cell_of(p.x, p.z)
		var cx0 := c0 % bm._grid_w
		var cz0 := c0 / bm._grid_w
		for dz in range(-1, 2):
			var cz := cz0 + dz
			if cz < 0 or cz >= bm._grid_w:
				continue
			for dx in range(-1, 2):
				var cx := cx0 + dx
				if cx < 0 or cx >= bm._grid_w:
					continue
				var j := bm._cell_head[cz * bm._grid_w + cx]
				while j >= 0:
					var ox := p.x - bm.pos[j].x
					var oz := p.z - bm.pos[j].z
					var d2 := ox * ox + oz * oz
					if d2 < SOLDIER_GAP * SOLDIER_GAP and d2 > 0.0001:
						var d := sqrt(d2)
						push += Vector3(ox / d, 0.0, oz / d) * (SOLDIER_GAP - d)
					if bm.team[j] != team[k] and j != seek[k] and d2 < enemy_d:     # 正要讓他騎的敵方騎兵不會嚇跑馬
						enemy_d = d2
						enemy_dir = Vector3(ox, 0.0, oz)
					j = bm._cell_next[j]
		var m := mode[k]
		if m != Mode.FLEE and enemy_d < SPOOK_R * SPOOK_R and enemy_dir.length_squared() > 0.0001:
			m = Mode.FLEE
			want[k] = enemy_dir.normalized().rotated(Vector3.UP, rng.randf_range(-0.5, 0.5))
			timer[k] = rng.randf_range(1.5, 2.5)
			seek[k] = -1
		timer[k] -= delta
		var dv := Vector3.ZERO
		match m:
			Mode.FLEE:
				dv = want[k] * FLEE_SPEED
				if timer[k] <= 0.0:
					m = Mode.IDLE
					timer[k] = rng.randf_range(1.0, 2.5)
			Mode.WANDER:
				dv = want[k] * WALK_SPEED
				if timer[k] <= 0.0:
					m = Mode.IDLE
					timer[k] = rng.randf_range(1.0, 3.0)
			Mode.SEEK:
				var j := seek[k]
				if j < 0 or not bm.can_remount(j):
					m = Mode.IDLE
					seek[k] = -1
					timer[k] = rng.randf_range(0.5, 1.5)
				else:
					var to := bm.pos[j] - p
					to.y = 0.0
					var d := to.length()
					if d < REMOUNT_R:
						if bm.try_remount(j, hp[k]):
							n_remount[clampi(bm.team[j], 0, 1)] += 1
							if bm.team[j] != team[k]:
								n_remount_foe[clampi(bm.team[j], 0, 1)] += 1
							remove(k)
							continue
					elif d > 0.01:
						dv = to / d * (TROT_SPEED if d > 4.0 else WALK_SPEED)
						push *= 0.2      # 走向騎兵時不要被他推開
			_:
				if timer[k] <= 0.0:
					var r := rng.randf()
					if r < 0.45:
						m = Mode.GRAZE
						timer[k] = rng.randf_range(4.0, 8.0)
					elif r < 0.75:
						m = Mode.WANDER
						want[k] = Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU)
						timer[k] = rng.randf_range(2.0, 4.0)
					else:
						m = Mode.IDLE
						timer[k] = rng.randf_range(2.0, 4.0)
		mode[k] = m
		var v := vel[k].move_toward(dv, ACCEL * delta)
		p += push * minf(1.0, 10.0 * delta)      # 和士兵分開（直接挪位置，不改速度）
		# 樹、石頭：推出去
		for ob in terrain.obstacles_near(p.x, p.z):
			var ox := p.x - ob.x
			var oz := p.z - ob.y
			var rr := ob.z + 0.7
			var od2 := ox * ox + oz * oz
			if od2 < rr * rr and od2 > 0.000001:
				var od := sqrt(od2)
				p.x += ox / od * (rr - od)
				p.z += oz / od * (rr - od)
		p += Vector3(v.x, 0.0, v.z) * delta
		var cl := terrain.clamp_to_map(p, 8.0)
		if cl.x != p.x or cl.z != p.z:
			# 跑到地圖邊：轉回來
			want[k] = -want[k]
			v = Vector3.ZERO
		p = cl
		p.y = terrain.get_height(p.x, p.z)
		pos[k] = p
		vel[k] = v
		var hs := Vector2(v.x, v.z).length()
		if hs > 0.3:
			face[k] = Vector3(v.x, 0.0, v.z) / hs
		phase[k] += delta * maxf(0.6, hs / (5.0 if hs > 5.0 else 2.5))


## 每秒一次：安靜下來的空馬找最近的落馬騎兵（不分陣營；同一個騎兵只配一匹）
func _assign_seek(bm: BattleManager) -> void:
	var taken := {}
	for k in MAX:
		if mode[k] == Mode.SEEK and seek[k] >= 0:
			taken[seek[k]] = true
	var cand := PackedInt32Array()
	for i in bm.count:
		if bm.can_remount(i) and not taken.has(i):
			cand.append(i)
	if cand.is_empty():
		return
	for k in MAX:
		var m := mode[k]
		if m != Mode.IDLE and m != Mode.WANDER and m != Mode.GRAZE or TroopDefs.HORSES.get(kind[k], {}).get("no_mount", false):
			continue
		var best := -1
		var bd := SEEK_R * SEEK_R
		for i in cand:
			if taken.has(i) or (own_only and bm.team[i] != team[k]):
				continue
			var d := Vector2(bm.pos[i].x - pos[k].x, bm.pos[i].z - pos[k].z).length_squared()
			if d < bd:
				bd = d
				best = i
		if best >= 0:
			taken[best] = true
			seek[k] = best
			mode[k] = Mode.SEEK


## 畫面用：這匹馬這一幀該播哪個動作
func anim_of(k: int) -> String:
	var hs := Vector2(vel[k].x, vel[k].z).length()
	if hs > 5.0:
		return "gallop"
	if hs > 0.5:
		return "trot"
	return "graze" if mode[k] == Mode.GRAZE else "idle"
