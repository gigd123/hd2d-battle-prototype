class_name Horse
extends CharacterBody3D
## 馬：CharacterBody3D＋自訂加速、轉向率與慣性（研究報告建議，不用 RigidBody3D）。
##
## 操作手感的關鍵數值都 export 出來，方便在編輯器裡邊玩邊調：
## - 馬不能平移，只能「轉向＋前進」；速度越快轉向越慢（轉向半徑變大）
## - 急轉彎（目標方向與目前朝向差太多）會自動減速
## - 撞牆會掉速；穿過人群會依人數減速（由戰場管理器提供「周圍士兵」查詢）

@export var trot_speed := 8.4
@export var gallop_speed := 16.8
@export var accel := 5.0              # 低速時的加速度（m/s²）；越接近極速加速越慢
@export var accel_top := 1.6           # 接近極速時的加速度
@export var sprint_accel_mult := 1.5   # 按住 W 前進時的加速度倍率（踢馬加速；沒有衝刺鍵，等於改版前一直按著 Shift）
@export var coast_decel := 2.2         # 放開前進後自然減速（m/s²），慢慢停下
@export var brake := 9.0               # 按後退時的煞車
@export var turn_rate_slow := 2.8      # 低速時每秒可轉的弧度
@export var turn_rate_fast := 1.1      # 全速時每秒可轉的弧度
@export var sharp_turn_angle := 1.6    # 超過這個角度差就減速（弧度）
@export var crowd_slowdown := 0.12     # 每個擋路士兵造成的減速比例
@export var gravity := 25.0
# 「跟步行一樣」的操作（騎手用 set_drive_look）：馬頭轉向滑鼠方向，W 前進、S 後退
@export var back_speed := 2.9          # 倒退（勒馬後退）的最高速度
@export var side_speed := 2.0          # 低速時 A/D 的側步速度（馬只能慢慢橫移）
@export var side_max_speed := 3.0      # 前進速度超過這個值就不能側步，A/D 改成讓馬頭偏一點
@export var steer_bias_deg := 35.0     # 前進中按 A/D，馬頭相對滑鼠方向偏幾度

## 馬的血量（Phase 4，2026-12-04）：玩家騎馬時被士兵打中，有機率打在馬身上（BattleManager.HORSE_HIT_*）；
## 馬死了玩家摔下來（不能再上這匹馬，重生時馬跟著復活）。數值取 TroopDefs.HORSES 的戰馬；--no-horse-hp 或攻城戰時馬不會受傷
var max_hp: float = TroopDefs.HORSES["warhorse"]["hp"]
var hp := max_hp
var dead := false
var armor_mult: float = 1.0 - float(TroopDefs.HORSES["warhorse"]["armor_reduce"])      # 1 − 馬鎧減傷
## 坐騎種類（TroopDefs.HORSES 的 id；"" = 玩家原本的戰馬）。玩家騎走空馬時換成那匹空馬的種類（2026-12-18 Leo：騎馴鹿／雪鹿
## 不論騎手國家都有鹿的移速：鹿的基礎速度、雪地不減速再乘 snow_move）。重生時變回自己的馬（own_kind）
var own_kind := ""                     # 玩家自己的馬；大地圖上買了別的馬才會換（set_own）
var kind := "":
	set(v):
		var redraw := v != kind and is_node_ready() and TroopDefs.mount_art(v) != TroopDefs.mount_art(kind)
		kind = v
		if redraw:
			_build_visual()       # 換騎馴鹿／雪鹿（或換回馬）：畫面換成那種坐騎的圖
var _flash_t := 0.0                    # 受擊閃紅
var heading := 0.0                     # 朝向（yaw），forward = (sin, 0, cos)
var speed := 0.0
## 衝鋒動能 0～1（見 BattleManager.MOM_*）：玩家騎馬衝撞、平舉騎槍用
var mom := 0.0
var rider: Node3D = null
var _owner_player: Node3D = null      # 這匹馬的主人（決定馬上騎士畫哪些圖層）
var terrain: BattleTerrain
var battle: Node = null                # BattleManager（階段 2 起）
var visual: LayeredActorVisual
const CLOTH_TINT := Color(0.25, 0.45, 0.85)
const PLAYER_CLOTH := 0.58           # 玩家騎士的馬衣壓暗，跟他的罩袍（hero_parts.gd 的 PLAYER_CLOTH）同一塊布
var _baked: BakedSpriteSet = null

var _desired := Vector3.ZERO
var _sprint := false
var _look_mode := false
var _look := Vector3.ZERO              # 滑鼠（相機）水平前方
var _input := Vector2.ZERO             # x = 右，y = 前
var side := 0.0                        # 目前側步速度（正 = 往右）
## 一步（四隻腳各踩一次）前進幾公尺；騎兵的步伐也用這兩個值（SoldierArt）
const GALLOP_STRIDE := 4.4
const TROT_STRIDE := 2.8
var _step_phase := 0.0                 # 步伐進度，1 = 一步；換步法時接著走，不會跳格
var _galloping := false
var _prev_pos := Vector3.ZERO
var _cur_pos := Vector3.ZERO
var _floor_hit := -INF                 # 攻城戰：腳下建築（城牆、坡道）的地板高度；野戰或腳下沒有建築是 -INF


func _ready() -> void:
	floor_max_angle = deg_to_rad(42.0)
	floor_snap_length = 0.6
	var shape := CapsuleShape3D.new()
	shape.radius = 0.55
	shape.height = 2.6
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	cs.shape = shape
	cs.rotation_degrees = Vector3(90, 0, 0)   # 橫躺的膠囊，沿馬身前後方向
	cs.position = Vector3(0, 0.95, 0)          # 原點在蹄底
	add_child(cs)
	_build_visual()
	GameConfig.art_mode_changed.connect(_build_visual)
	_prev_pos = global_position
	_cur_pos = global_position


## 建立（或重建）畫面：預渲染的馬＋騎士（身體、劍兩層），騎士的 seat 錨點對齊馬的 saddle 錨點
func _build_visual() -> void:
	if visual:
		visual.queue_free()
	visual = LayeredActorVisual.new()
	visual.name = "HorseVisual"
	_baked = TroopDefs.mount_set(kind)
	var rider_name: String = _owner_player.call("art_set_name") if _owner_player and _owner_player.has_method("art_set_name") else "knight"
	var rider_set := GameConfig.baked_set(rider_name)
	# 馬衣與騎士的陣營色跟著主人（紅軍玩家是紅色）
	var cloth: Color = CLOTH_TINT
	if _owner_player and "tint" in _owner_player:
		cloth = _owner_player.get("tint")
	if _baked and rider_set:
		var mount_cloth := Color(cloth * PLAYER_CLOTH, cloth.a) if rider_name == "player" or rider_name.begins_with(BakedSpriteSet.WEAR) else cloth
		visual.setup_main_baked(_baked, ["horse", "front"] if _baked.has_layer("front") else ["horse"], mount_cloth, 2.4)
		# 騎士的圖層跟著騎手目前的武器（身體＋盾＋武器）；沒有騎手時先用預設武器
		var layers: Array = ["body", "sword"]
		if _owner_player and _owner_player.has_method("visual_layers"):
			layers = _owner_player.call("visual_layers", rider_set)
		visual.setup_attach_baked(rider_set, layers, "saddle", "seat", cloth)
	else:
		_baked = null
		visual.setup_main(PlaceholderArt.horse_atlas(), PlaceholderArt.HORSE_FRAME, PlaceholderArt.HORSE_ROWS, PlaceholderArt.horse_anchors(), 2.4)
		visual.setup_attach(PlaceholderArt.rider_atlas(), PlaceholderArt.RIDER_FRAME, PlaceholderArt.RIDER_ROWS, PlaceholderArt.rider_anchors(), "saddle", "seat")
	add_child(visual)


func set_owner_player(p: Node3D) -> void:
	_owner_player = p
	_build_visual()


func forward() -> Vector3:
	return Vector3(sin(heading), 0.0, cos(heading))


## 由騎手每個物理步呼叫：desired = 希望前進的世界方向（長度 0..1），零向量代表停下。
func set_drive(desired: Vector3, sprint: bool) -> void:
	_desired = desired
	_sprint = sprint
	_look_mode = false


## 跟步行一樣的操作：look = 滑鼠方向（相機水平前方），input = WASD（x 右、y 前）。
## 馬不能像人一樣自由平移，所以：
## - 馬頭會以有限的轉向速度轉向滑鼠方向（站著不動時原地轉）
## - 按住 W 逐漸加速：慢走 → 小跑 → 奔馳（加速曲線本身就是騎乘手感）；放開 W 慢慢減速
## - S 勒馬急停，停下後繼續按住才慢慢倒退
## - A/D：低速時慢慢側步；前進中改成讓馬頭往那邊偏，走出斜線
func set_drive_look(look: Vector3, input: Vector2) -> void:
	_look = look
	_input = input
	_sprint = input.y > 0.1
	_look_mode = true


func right() -> Vector3:
	var f := forward()
	return Vector3(-f.z, 0.0, f.x)


func teleport(p: Vector3, new_heading: float) -> void:
	global_position = p
	heading = new_heading
	speed = 0.0
	velocity = Vector3.ZERO
	_prev_pos = p
	_cur_pos = p


## 馬受傷：回傳 true = 這一下把馬打死了
func take_damage(amount: float) -> bool:
	if dead:
		return false
	hp -= amount * armor_mult
	_flash_t = 0.18
	if hp <= 0.0:
		hp = 0.0
		die()
		return true
	return false


var _died_ms := 0


## 馬倒下：停住、不再擋路，播倒地動作（前腳跪下、往側面翻倒），畫面變暗當屍體
func die() -> void:
	dead = true
	_died_ms = Time.get_ticks_msec()
	speed = 0.0
	side = 0.0
	_desired = Vector3.ZERO
	var cs := get_node_or_null("Shape") as CollisionShape3D
	if cs:
		cs.set_deferred("disabled", true)


## 坐騎的基礎速度倍率（TroopDefs.HORSES 的 speed；戰馬 = 1，跟士兵騎兵同一張表）
func mount_speed_mult() -> float:
	if kind == "":
		return 1.0
	return float(TroopDefs.HORSES.get(kind, {}).get("speed", 1.0))


## 坐騎自己的雪地加成（鹿的 snow_move）：雪地時回傳要乘的倍率（抵消地形雪地減速再乘加成）；不是雪地或這種坐騎沒有加成 = 0
func mount_snow_mult() -> float:
	if kind == "" or terrain == null or terrain.terrain_type != BattleTerrain.Type.SNOW or terrain.cav_ground_speed <= 0.0:
		return 0.0
	var sm := float(TroopDefs.HORSES.get(kind, {}).get("snow_move", 0.0))
	return sm / terrain.cav_ground_speed if sm > 0.0 else 0.0


## 換成這種坐騎：畫面、速度跟著 kind，血量上限與馬鎧也照 TroopDefs.HORSES；血補滿
func ride_as(horse_id: String) -> void:
	kind = horse_id
	var d: Dictionary = TroopDefs.HORSES[horse_id if horse_id != "" else "warhorse"]
	max_hp = d["hp"]
	hp = max_hp
	armor_mult = 1.0 - float(d["armor_reduce"])


## 玩家自己的馬是哪一種（WorldGear）
func set_own(horse_id: String) -> void:
	own_kind = horse_id
	ride_as(own_kind)


## 重生時馬跟著復活
func revive() -> void:
	dead = false
	ride_as(own_kind)
	var cs := get_node_or_null("Shape") as CollisionShape3D
	if cs:
		cs.set_deferred("disabled", false)


func _physics_process(delta: float) -> void:
	# 攻城戰：坡道頂接牆頂的轉折處，橫躺的膠囊前端碰到牆頂邊緣時接觸面約 48 度，
	# 超過 42 度會被當成牆擋住（騎馬卡在坡道頂上不去）。攻城戰放寬到 50 度；野戰地形維持 42 度
	floor_max_angle = deg_to_rad(50.0 if (battle != null and battle.get("siege") != null) else 42.0)
	var heading0 := heading
	var target_speed := 0.0
	var target_side := 0.0
	if rider != null and _look_mode:
		var d := _look
		if _input.y > 0.1:
			d = _look.rotated(Vector3.UP, -_input.x * deg_to_rad(steer_bias_deg))
		var diff := wrapf(atan2(d.x, d.z) - heading, -PI, PI)
		var t := clampf(absf(speed) / gallop_speed, 0.0, 1.0)
		var tr := lerpf(turn_rate_slow, turn_rate_fast, t)
		heading = wrapf(heading + clampf(diff, -tr * delta, tr * delta), -PI, PI)
		if _input.y > 0.1:
			# 按住前進：一路加速到極速（沒有衝刺鍵）；放開才慢慢減速
			target_speed = gallop_speed * minf(_input.y, 1.0)
			if absf(diff) > sharp_turn_angle:
				target_speed = minf(target_speed, trot_speed * 0.4)
		elif _input.y < -0.1:
			target_speed = -back_speed * minf(-_input.y, 1.0)
		if absf(_input.x) > 0.1 and _input.y <= 0.1 and absf(speed) < side_max_speed:
			target_side = side_speed * signf(_input.x)
		if terrain and target_speed > 0.0:
			var hf0 := forward()
			target_speed *= terrain.move_factor(global_position.x, global_position.z, hf0.x, hf0.z, true)
	elif rider != null and _desired.length() > 0.1:
		var desired_heading := atan2(_desired.x, _desired.z)
		var diff := wrapf(desired_heading - heading, -PI, PI)
		var t := clampf(speed / gallop_speed, 0.0, 1.0)
		var tr := lerpf(turn_rate_slow, turn_rate_fast, t)
		heading = wrapf(heading + clampf(diff, -tr * delta, tr * delta), -PI, PI)
		target_speed = (gallop_speed if _sprint else trot_speed) * minf(_desired.length(), 1.0)
		if absf(diff) > sharp_turn_angle:
			target_speed = minf(target_speed, trot_speed * 0.4)
		# 地形：上坡變慢、下坡稍快，涉水與積雪減速（與士兵同一條規則）
		if terrain:
			var hf := forward()
			target_speed *= terrain.move_factor(global_position.x, global_position.z, hf.x, hf.z, true)
	# 騎術（騎手的人物技能）：往前的目標速度變快；0 點 = ×1.0
	if rider != null and target_speed > 0.0 and rider.has_method("ride_speed_mult"):
		target_speed *= float(rider.call("ride_speed_mult"))
	# 坐騎的基礎速度與雪地加成（鹿）；其他照騎手所屬國家的地形倍率（地形本身的倍率已經乘在 move_factor 裡，這裡換成國家的）
	if rider != null and target_speed > 0.0:
		target_speed *= mount_speed_mult()
		var ms := mount_snow_mult()
		if ms > 0.0:
			target_speed *= ms
		elif rider.has_method("ground_speed_mult"):
			target_speed *= float(rider.call("ground_speed_mult", true))
	var rate := brake
	if absf(target_speed) > absf(speed) and target_speed * speed >= 0.0:
		# 加速：低速時快、接近極速時慢（越騎越快的感覺）
		var k := clampf(absf(speed) / gallop_speed, 0.0, 1.0)
		rate = lerpf(accel, accel_top, k * k) * (sprint_accel_mult if _sprint else 1.0)
	elif target_speed == 0.0 and speed > 0.0:
		rate = coast_decel             # 放開前進：慢慢降速，不是瞬間煞住（按後退才是煞車）
	speed = move_toward(speed, target_speed, rate * delta)
	side = move_toward(side, target_side, (accel if absf(target_side) > absf(side) else brake) * delta)

	# 人群阻擋：由戰場管理器回報前方有幾個士兵
	if battle != null and speed > 0.5:
		var blockers: int = battle.call("count_blockers", global_position + forward() * 1.2, 1.3)
		if blockers > 0:
			speed *= maxf(0.0, 1.0 - crowd_slowdown * blockers * delta * 10.0)

	var f := forward()
	var r := right()
	velocity.x = f.x * speed + r.x * side
	velocity.z = f.z * speed + r.z * side
	if is_on_floor():
		velocity.y = -1.0
	else:
		velocity.y -= gravity * delta
	rotation.y = heading
	move_and_slide()
	var spd_wall := speed
	if is_on_wall():
		var real := get_real_velocity()
		var real_fwd := real.x * f.x + real.z * f.z
		if speed > 0.0:
			speed = minf(speed, maxf(0.0, real_fwd) + accel * delta)
		elif speed < 0.0:
			speed = maxf(speed, minf(0.0, real_fwd) - accel * delta)
	_update_mom(delta, heading0, spd_wall)
	if terrain:
		global_position = terrain.clamp_to_map(global_position, 3.0)
	_update_step(delta)
	_update_floor_hit()
	_prev_pos = _cur_pos
	_cur_pos = global_position


## 衝鋒動能（跟士兵同一套 BattleManager.mom_step）：撞到樹、牆掉多少速度就掉多少比例；只在野戰、有人騎
func _update_mom(delta: float, heading0: float, spd_wall: float) -> void:
	if rider == null or terrain == null or (battle != null and battle.get("siege") != null):
		mom = 0.0
		return
	if spd_wall > 0.001 and speed < spd_wall:
		mom *= maxf(speed, 0.0) / spd_wall
	var f := forward()
	var g := (terrain.get_height(global_position.x + f.x * 1.5, global_position.z + f.z * 1.5) - terrain.get_height(global_position.x, global_position.z)) / 1.5
	var turn_w := absf(wrapf(heading - heading0, -PI, PI)) / maxf(delta, 0.0001)
	mom = BattleManager.mom_step(mom, maxf(speed, 0.0), g, turn_w, delta)


## 物理步之間的內插位置（畫面用，避免高刷新率下抖動）
func visual_position() -> Vector3:
	var p := _prev_pos.lerp(_cur_pos, Engine.get_physics_interpolation_fraction())
	# 碰撞膠囊是橫躺的，物理原點會比地面低一點；畫面改用地形高度：前後蹄位置取平均與中心取較高者，
	# 斜坡上馬腳不會陷進地面
	if terrain:
		var f := forward()
		var hc := terrain.get_height(p.x, p.z)
		var hf := terrain.get_height(p.x + f.x * 0.9, p.z + f.z * 0.9)
		var hb := terrain.get_height(p.x - f.x * 0.9, p.z - f.z * 0.9)
		var ground := maxf(maxf(hc, (hf + hb) * 0.5) + 0.04, _floor_hit)
		if p.y < ground + 0.6:          # 在地面附近（不是跳起或掉落中）才貼地
			p.y = ground
	return p


## 前後蹄之間的地面坡度（往前 1 公尺升高幾公尺）；站在城牆、坡道上或跳起時當成平地
func _ground_slope() -> float:
	if terrain == null or _floor_hit > -INF:
		return 0.0
	var p := _cur_pos
	var f := forward()
	return (terrain.get_height(p.x + f.x * 0.9, p.z + f.z * 0.9) - terrain.get_height(p.x - f.x * 0.9, p.z - f.z * 0.9)) / 1.8


## 攻城戰：從膠囊中心往下打一條射線，找腳下城牆或坡道的地板高度。
## 碰撞膠囊的底部比原點高 0.4 m，站在建築上時原點會陷進地板 0.4 m；畫面以前只會貼地形高度，
## 上了城牆就用物理原點，馬腳看起來陷進牆頂
func _update_floor_hit() -> void:
	_floor_hit = -INF
	if battle == null or battle.get("siege") == null:
		return
	var c := global_position + Vector3(0, 0.95, 0)
	var q := PhysicsRayQueryParameters3D.create(c, c - Vector3(0, 2.2, 0))
	var ex: Array[RID] = [get_rid()]
	if rider is CollisionObject3D:
		ex.append((rider as CollisionObject3D).get_rid())
	q.exclude = ex
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		_floor_hit = (hit["position"] as Vector3).y + 0.04


## 步伐前進；小跑與奔馳的切換速度留一段緩衝，速度在門檻附近上下時不會兩種步法一直互換
func _update_step(delta: float) -> void:
	var mid := (trot_speed + gallop_speed) * 0.5
	_galloping = speed > (mid - 1.0 if _galloping else mid)
	var stride := GALLOP_STRIDE if _galloping else (TROT_STRIDE if speed >= 0.6 else 1.6)
	var d := (absf(speed) + absf(side)) * delta
	_step_phase = fposmod(_step_phase + (-d if speed < 0.0 else d) / stride, 1.0)


func anim_row() -> int:
	if _baked and dead and _baked.has_action("death"):
		return _baked.row_at_time("death", (Time.get_ticks_msec() - _died_ms) / 1000.0)
	if _baked:
		var moving := absf(speed) + absf(side)
		if moving < 0.6:
			return _baked.row_at_time("idle", Time.get_ticks_msec() / 1000.0)
		if speed < 0.6:
			# 倒退或側步：小跑動畫倒著／慢慢播
			return _baked.row_at_progress("trot", _step_phase)
		return _baked.row_at_progress("gallop" if _galloping else "trot", _step_phase)
	if absf(speed) + absf(side) < 0.6:
		return 0
	return int(_step_phase * 2.0) % 2


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var rider_row := 0
	if rider != null and rider.has_method("rider_anim_row"):
		rider_row = rider.call("rider_anim_row")
	visual.set_attach_visible(rider != null and rider.call("is_seated") and not rider.call("first_person"))
	# 馬受擊閃紅、倒下後變暗（騎士的圖層由玩家自己染）
	_flash_t = maxf(_flash_t - _delta, 0.0)
	var tint := Color(0.45, 0.42, 0.4) if dead else (Color(1.0, 0.35, 0.3) if _flash_t > 0.0 else Color.WHITE)
	visual.set_main_tint(tint)
	if visual.main_sprite is HdSprite:
		var gs := _ground_slope()
		for n: HdSprite in [visual.main_sprite] + visual.main_overlays.values():
			n.ground_slope = gs
	visual.update_visual(visual_position(), forward(), cam, anim_row(), rider_row)
