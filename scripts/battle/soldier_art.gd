class_name SoldierArt
extends RefCounted
## 一個兵種的士兵圖集：可以是程式佔位圖，也可以是預渲染圖（BakedSpriteSet 合成）。
## SoldierRenderer 只透過這裡拿「圖集、幀大小、原點、這個狀態該畫哪一列」，
## 所以換美術來源時，Sprite3D 與 MultiMesh 兩種畫面後端都不用改。
##
## 預渲染士兵是在載入時把分層圖合成單張圖集（士兵數量多，一人一張 Sprite 比較省）：
##   步兵 = 身體＋長槍、弓兵 = 身體＋劍（原型還沒有弓的模型）、
##   騎兵 = 馬＋騎士（依每格錨點把騎士的 seat 貼到馬的 saddle 上）。

enum Kind { IDLE, WALK, RUN, ATTACK, DEAD, WALK_ATTACK, GUARD, GUARD_WALK, GUARD_RUN }

const CAV_TOP_PAD := 40           # 騎兵合成圖在馬的幀上方多留的高度（騎士上半身與舉劍）
const SKILL_ACTIONS := ["warcry", "walk_warcry", "slam", "walk_slam"]

var baked := false
var unit := 0
var atk_len := 0.0                # 出手動作秒數（攻擊進度 = 1 − atk_anim ÷ 這個）；0 = 照兵種（弓兵 0.6、其他 0.45）
## 騎兵邊跑邊出手時的馬腳：[奔馳幀數, 奔馳 fps, 小跑幀數, 小跑 fps]；奔馳幀數 0 = 沒有（步兵、舊美術），walk_attack 照出手進度一列一幀
var legs: Array = [0.0, 0.0, 0.0, 0.0]
var _shield_layer := "shield"     # 盾用哪個圖層（UnitDefs 的 shield_layer：一般圓盾 "shield"、方盾 "pavise"）
var frame := Vector2i(20, 30)
var rows := 4
var pixel_size := PlaceholderArt.PIXEL_SIZE
var origin := Vector2(-1, -1)
## 動作名 → [起始列, 幀數, fps, 是否循環]
var actions: Dictionary = {}
var _rgba: Image                  # 合成後的圖集（RGBA）
var _mask: Image                  # 陣營色遮罩（L8）
var _tex_cache: Dictionary = {}
var hd: HdAtlas = null            # 新美術的圖集（有的話 _rgba、_mask 不用）
var _look: BakedSpriteSet = null  # 專屬外型（兵種的 look 欄位）：有烘的圖層用它的，沒有的用通用圖
var _art_layer := ""              # 國家的兵器外觀（UnitDefs 的 art_layer）：通用武器圖層改畫這個；專屬外型自己有武器，不受影響
var _body := "body"               # 新美術的身體圖層：body 全罩盔、body_foot 鐵帽、body_spear 圓盔、body_archer 兜帽

static var _cache: Dictionary = {}


static func for_unit(ut: int) -> SoldierArt:
	return for_loadout(UnitDefs.default_for(ut))


## 一種武器配置（UnitDefs 編號）的圖集：兵種決定身體（步行或騎馬），配置決定武器圖層、盾、攻擊動作
static func for_loadout(l: int) -> SoldierArt:
	# 快取依「畫面長相」：盔甲、熟練度不同但武器盾牌一樣的配置共用同一張圖集（兵種樹的配置很多）
	var d := UnitDefs.get_def(l)
	# 騎射手（騎兵拿弓，2026-12-17）的出手動作秒數也照弓
	var ranged: bool = int(d["unit"]) == 1 or (int(d["unit"]) == 2 and d["anim"] == "bow")
	# 坐騎的造型（馬／馴鹿／雪鹿，2026-12-19）也算在畫面長相裡
	var mount := TroopDefs.mount_art(str(d.get("horse", ""))) if int(d["unit"]) == PlaceholderArt.Unit.CAVALRY else ""
	var body := _body_layer(l, d) if GameConfig.hd_units() else ""
	var look := str(d["look"]) if GameConfig.hd_units() else ""
	var art_layer := str(d["art_layer"]) if GameConfig.hd_units() else ""
	var key := "%d_%s_%s_%s_%s_%s_%s_%s_%s_%s" % [int(d["unit"]), d["layer"], str(d["shield"]), d.get("shield_layer", "shield"), d["anim"],
		str(d["shot_anim"]) if ranged else "", mount, ("%d%s" % [GameConfig.art_mode, "L" if GameConfig.unit_layers else ""]), body, look + "|" + art_layer]
	if _cache.has(key):
		return _cache[key]
	var ut: int = d["unit"]
	var a := SoldierArt.new()
	# 劍盾兵（BattleManager.UnitType.SWORDSMAN = 3）的佔位圖沿用步兵
	var pu := PlaceholderArt.Unit.INFANTRY if ut >= 3 else ut
	a.unit = pu
	a._shield_layer = d.get("shield_layer", "shield")
	a.atk_len = float(d["shot_anim"]) if ranged else 0.45
	a._body = body
	a._art_layer = art_layer
	if look != "":
		a._look = BakedSpriteSet.get_set("look_" + look, true)
	if not a._try_baked(ut, d["layer"], d["shield"], d["anim"], str(d.get("horse", ""))):
		a.baked = false
		a.frame = PlaceholderArt.unit_frame(pu)
		a.rows = PlaceholderArt.unit_rows(pu)
	_cache[key] = a
	return a


## 新美術的通用外型（兵種沒有 look 時）：這個配置穿哪一種（騎士、落馬的騎士 → 全罩盔；弓弩投矛 → 兜帽；長槍 → 圓盔；其他步兵 → 鐵帽）
static func _body_layer(l: int, d: Dictionary) -> String:
	match int(d["unit"]):
		1:
			return "body_archer"
		PlaceholderArt.Unit.CAVALRY:
			return "body_archer" if d["anim"] == "bow" else "body"
	if _fallen.is_empty():
		# 騎兵落馬後換成的步兵配置，以及它盾破掉後的配置
		for k in UnitDefs.count():
			var dis: int = UnitDefs.get_def(k)["dismount"]
			if dis >= 0:
				_fallen[dis] = true
				_fallen[UnitDefs.get_def(dis)["broken"]] = true
	if _fallen.has(l):
		return "body"
	return "body_spear" if d["anim"] == "thrust" else "body_foot"


static var _fallen: Dictionary = {}


# ---------------------------------------------------------------------------
# 給畫面後端
# ---------------------------------------------------------------------------
## Sprite3D 用：已換好陣營色的貼圖
func tinted_texture(tint: Color) -> Texture2D:
	if not baked:
		return PlaceholderArt.unit_atlas_tinted(unit, tint)
	var key := tint.to_html()
	if not _tex_cache.has(key):
		var data := _rgba.get_data()
		var md := _mask.get_data()
		for i in md.size():
			if md[i] > 127:
				data[i * 4] = int(data[i * 4] * tint.r)
				data[i * 4 + 1] = int(data[i * 4 + 1] * tint.g)
				data[i * 4 + 2] = int(data[i * 4 + 2] * tint.b)
		_tex_cache[key] = ImageTexture.create_from_image(Image.create_from_data(_rgba.get_width(), _rgba.get_height(), false, Image.FORMAT_RGBA8, data))
	return _tex_cache[key]


## MultiMesh 用：未換色的圖集。預渲染圖把陣營色遮罩編在透明度裡（0.75 = 要乘陣營色）。
func shader_atlas() -> Texture2D:
	if not baked:
		return PlaceholderArt.unit_atlas(unit)
	if not _tex_cache.has("_mm"):
		var data := _rgba.get_data()
		var md := _mask.get_data()
		for i in md.size():
			if md[i] > 127 and data[i * 4 + 3] > 0:
				data[i * 4 + 3] = 191
		_tex_cache["_mm"] = ImageTexture.create_from_image(Image.create_from_data(_rgba.get_width(), _rgba.get_height(), false, Image.FORMAT_RGBA8, data))
	return _tex_cache["_mm"]


## 該畫哪一列。t = 動畫時間（秒；走路／跑步時是依速度累積的步伐相位，由畫面層計算）；progress = 攻擊進度 0..1
func row_for(kind: int, t: float, progress: float, speed: float) -> int:
	if not baked:
		match kind:
			Kind.DEAD:
				return PlaceholderArt.ROW_DEAD
			Kind.ATTACK, Kind.WALK_ATTACK:
				return PlaceholderArt.ROW_ATTACK if progress > 0.44 else PlaceholderArt.ROW_IDLE
			Kind.WALK, Kind.RUN:
				var rate := 9.0 if unit == PlaceholderArt.Unit.CAVALRY else 5.0
				return PlaceholderArt.ROW_WALK if int(t * rate) % 2 == 0 else PlaceholderArt.ROW_IDLE
		return PlaceholderArt.ROW_IDLE
	match kind:
		Kind.DEAD:
			return _row("death", t, -1.0)
		Kind.ATTACK:
			return _row("attack", 0.0, progress)
		Kind.WALK_ATTACK:
			return _row("walk_attack" if actions.has("walk_attack") else "attack", 0.0, progress)
		Kind.RUN:
			return _row("run", t, -1.0)
		Kind.WALK:
			return _row("walk", t, -1.0)
		Kind.GUARD:
			return _row("guard" if has_guard() else "idle", t, -1.0)
		Kind.GUARD_WALK:
			return _row("guard_walk" if has_guard() else "walk", t, -1.0)
		Kind.GUARD_RUN:
			return _row("guard_run" if has_guard() else "run", t, -1.0)
	return _row("idle", t, -1.0)


## 指揮官技能動作（電腦主將放戰吼／猛擊時，只有那一個士兵播）：skill = "warcry"／"slam"；progress 0..1。
## 沒有這組圖（佔位圖、舊的烘焙圖）回傳 -1，呼叫端照原本的動作畫
func skill_row(skill: String, moving: bool, progress: float) -> int:
	if not baked:
		return -1
	var act := ("walk_" + skill) if moving and actions.has("walk_" + skill) else skill
	if not actions.has(act):
		return -1
	return _row(act, 0.0, progress)


## 平舉騎槍衝刺的列（騎兵正在平舉：BattleManager.couch_vis）；t = 奔馳步伐相位。沒有這組圖回傳 -1，照原本的奔馳畫
func couch_row(t: float) -> int:
	if not baked or not actions.has("couch"):
		return -1
	return _row("couch", t, -1.0)


## 有沒有舉盾的圖（預渲染、帶盾的配置才有）：舉盾時畫士兵原本的盾舉在身前，不另外畫東西
func has_guard() -> bool:
	return baked and actions.has("guard")


## 給 C++ 戰場運算引擎的動作表（格式見 gdextension/src/battle_sim.h 的 ANIM_STRIDE）：
## [是否預渲染, 佔位圖是否騎兵, 有沒有舉盾圖, 然後 idle、walk、run、attack、walk_attack、death、guard、guard_walk、guard_run
##  各 [起始列, 幀數, fps, 循環]，出手秒數，然後 legs 4 個數字]
## 動作找不到時的退回規則和 row_for()／_row() 一樣（walk_attack → attack，guard 系列 → idle／walk／run，其他 → idle）。
func anim_table() -> PackedFloat64Array:
	var out := PackedFloat64Array([1.0 if baked else 0.0, 1.0 if unit == PlaceholderArt.Unit.CAVALRY else 0.0,
		1.0 if has_guard() else 0.0])
	var idle: Array = actions.get("idle", [0, 1, 1.0, true])
	var guard_fallback := {"guard": "idle", "guard_walk": "walk", "guard_run": "run"}
	for name in ["idle", "walk", "run", "attack", "walk_attack", "death", "guard", "guard_walk", "guard_run"]:
		var key: String = name
		if key == "walk_attack" and not actions.has("walk_attack"):
			key = "attack"
		if guard_fallback.has(key) and not has_guard():
			key = guard_fallback[key]
		var a: Array = actions.get(key, idle)
		out.append_array(PackedFloat64Array([float(a[0]), float(a[1]), float(a[2]), 1.0 if a[3] else 0.0]))
	out.append(atk_len)
	out.append_array(PackedFloat64Array(legs))
	return out


## 騎兵邊跑邊出手的列：騎士照出手進度，馬腳照步伐相位 phase（見 _compose_cavalry 的 legs）
func ride_attack_row(progress: float, phase: float, run: bool) -> int:
	var a: Array = actions["walk_attack"]
	var gf := int(legs[0])
	var f := clampi(int(floor(progress * int(a[1]))), 0, int(a[1]) - 1)
	if run:
		return int(a[0]) + f * gf + posmod(int(floor(phase * legs[1])), gf)
	var tf := int(legs[2])
	return int(a[0]) + int(a[1]) * gf + f * tf + posmod(int(floor(phase * legs[3])), tf)


func _row(action: String, t: float, progress: float) -> int:
	var a: Array = actions.get(action, actions.get("idle", [0, 1, 1.0, true]))
	var frames: int = a[1]
	var f: int
	if progress >= 0.0:
		f = clampi(int(floor(progress * frames)), 0, frames - 1)
	elif a[3]:
		f = posmod(int(floor(t * a[2])), frames)
	else:
		f = clampi(int(floor(t * a[2])), 0, frames - 1)
	return int(a[0]) + f


# ---------------------------------------------------------------------------
# 合成預渲染圖集
# ---------------------------------------------------------------------------
func _try_baked(ut: int, layer: String, shield: bool, anim: String, horse_id := "") -> bool:
	var knight := GameConfig.baked_set("knight")
	if knight == null:
		return false
	if not knight.has_layer(_shield_layer):
		_shield_layer = "shield"      # 舊的烘焙圖沒有方盾圖層：畫一般的盾
	# 舊的烘焙圖沒有該武器圖層或動作時退回劍與一般揮砍
	if not knight.has_layer(layer):
		layer = "sword"
		anim = "swing"
	if anim == "bow" and not knight.has_action("bow_shoot"):
		layer = "sword"
		anim = "swing"
	if ut == PlaceholderArt.Unit.CAVALRY:
		var horse := TroopDefs.mount_set(horse_id)
		if horse == null:
			return false
		_compose_cavalry(horse, knight, layer, shield, anim)
	else:
		_compose_foot(knight, layer, shield, anim)
	baked = true
	return true


## 動作組 → [原地攻擊, 邊走邊攻擊, 騎乘攻擊] 的動作名
static func _attack_actions(bs: BakedSpriteSet, anim: String) -> Array:
	var out := ["attack_a", "walk_attack_a", "ride_attack_a"]
	match anim:
		"thrust":
			out = ["thrust", "walk_thrust", "ride_thrust"]
		"heavy":
			out = ["heavy_a", "walk_heavy_a", "ride_heavy_a"]
		"bow":
			out = ["bow_shoot", "", "ride_bow"]
		"xbow":
			out = ["xbow_shoot", "", "ride_attack_a"]
		"throw":
			out = ["throw", "", "ride_attack_a"]
	for k in 3:
		if out[k] != "" and not bs.has_action(out[k]):
			out[k] = ["attack_a", "walk_attack_a", "ride_attack_a"][k]
	return out


static func _layer_image(bs: BakedSpriteSet, layer: String) -> Image:
	return bs._image(bs.layers[layer]["image"])


static func _mask_image(bs: BakedSpriteSet, layer: String) -> Image:
	if not bs.layers[layer].has("team_mask"):
		return null
	return bs._image(bs.layers[layer]["team_mask"])


## 步兵／弓兵：同一組圖的 idle、walk、run、attack_a、death 五個動作，身體＋武器壓成一張
func _compose_foot(bs: BakedSpriteSet, weapon: String, with_shield: bool, anim: String) -> void:
	frame = bs.frame_size
	pixel_size = bs.pixel_size
	origin = bs.origin
	# 邊走邊攻擊：下半身繼續走路、上半身出手（動作依武器：刺、揮砍、雙手重擊、拉弓）
	var acts := _attack_actions(bs, anim)
	var atk: String = acts[0]
	var watk: String = acts[1]
	var pick := ["idle", "walk", "run", atk, "death"]
	var names := ["idle", "walk", "run", "attack", "death"]
	if watk != "" and bs.has_action(watk):
		pick.append(watk)
		names.append("walk_attack")
	# 舉盾（只有帶盾的配置）：原地 block、移動 walk_block（跑步也用 walk_block）
	# 方盾用自己的舉盾動作（大盾直立擋在身前）；舊的烘焙圖沒有就照一般的 block
	var blk := ["block", "walk_block"]
	if _shield_layer == "pavise" and bs.has_action("pavise_block") and bs.has_action("walk_pavise_block"):
		blk = ["pavise_block", "walk_pavise_block"]
	var guard_ok := with_shield and bs.has_layer(_shield_layer) and bs.has_action(blk[0]) and bs.has_action(blk[1])
	if guard_ok:
		pick.append_array(blk)
		names.append_array(["guard", "guard_walk"])
	# 指揮官技能動作（戰吼、猛擊；原地與邊走）
	for sk in SKILL_ACTIONS:
		if bs.has_action(sk):
			pick.append(sk)
			names.append(sk)
	# 落馬倒地再爬起（騎兵落馬後換成的步兵配置播；走 skill_row("fall")）
	if bs.has_action("fall_getup"):
		pick.append("fall_getup")
		names.append("fall")
	var total := 0
	for n in pick:
		total += int(bs.actions[n]["frames"])
	rows = total
	if bs.hd:
		_compose_foot_hd(bs, pick, names, weapon, with_shield)
		if guard_ok:
			actions["guard_run"] = actions["guard_walk"]
		return
	_rgba = Image.create_empty(frame.x * 8, frame.y * rows, false, Image.FORMAT_RGBA8)
	_mask = Image.create_empty(frame.x * 8, frame.y * rows, false, Image.FORMAT_L8)
	var body := _layer_image(bs, "body")
	var body_mask := _mask_image(bs, "body")
	var wpn := _layer_image(bs, weapon)
	var shield: Image = _layer_image(bs, _shield_layer) if with_shield and bs.has_layer(_shield_layer) else null
	var shield_mask: Image = _mask_image(bs, _shield_layer) if shield else null
	var r := 0
	for k in pick.size():
		var a: Dictionary = bs.actions[pick[k]]
		var n := int(a["frames"])
		var src := Rect2i(0, int(a["row"]) * frame.y, frame.x * 8, n * frame.y)
		var dst := Vector2i(0, r * frame.y)
		_rgba.blit_rect(body, src, dst)
		if body_mask:
			_mask.blit_rect(body_mask, src, dst)
		if shield:
			_rgba.blend_rect(shield, src, dst)
			_clear_mask_under(shield, src, dst)
			if shield_mask:
				_mask.blit_rect_mask(shield_mask, shield, src, dst)
		_rgba.blend_rect(wpn, src, dst)
		_clear_mask_under(wpn, src, dst)
		actions[names[k]] = [r, n, float(a["fps"]), bool(a["loop"])]
		r += n
	if guard_ok:
		actions["guard_run"] = actions["guard_walk"]


## 零件疊圖（預設）或先合成一張（舊做法，測試功能選單可切換比較）
func _build_hd(parts: Array) -> HdAtlas:
	var a: HdAtlas = HdAtlas.layered(parts, pixel_size) if GameConfig.unit_layers else null
	return a if a else HdAtlas.compose(parts, pixel_size)


## 放掉這場用不到的兵種圖（keep = 這場要用的；大地圖等別處還拿著的也不會放掉）
static func release_unused(keep: Array[SoldierArt]) -> void:
	for k in _cache.keys():
		var a: SoldierArt = _cache[k]
		if a.get_reference_count() <= 2 and not keep.has(a):      # 2 = 快取＋上面的區域變數
			_cache.erase(k)
	BakedSpriteSet.release_unused()


func _generic_weapon(bs: BakedSpriteSet, weapon: String) -> String:
	return _art_layer if _art_layer != "" and bs.has_layer(_art_layer) else weapon


func _compose_foot_hd(bs: BakedSpriteSet, pick: Array, names: Array, weapon: String, with_shield: bool) -> void:
	var parts: Array = []
	for k in pick.size():
		var a: Dictionary = bs.actions[pick[k]]
		var n := int(a["frames"])
		actions[names[k]] = [parts.size() >> 3, n, float(a["fps"]), bool(a["loop"])]
		var own := _look != null and _look.has_layer("body") and _look.hd_has("body", pick[k])
		var use := [[_look, "body"] if own else [bs, _body if bs.hd_has(_body, pick[k]) else "body"]]
		if with_shield:
			use.append([_look, "shield"] if own and _look.has_layer("shield") else [bs, _shield_layer])
		use.append([_look, weapon] if own and _look.has_layer(weapon) else [bs, _generic_weapon(bs, weapon)])
		for c in n * 8:
			parts.append(use.map(func(u): return [u[0], u[1], int(a["row"]) * 8 + c, Vector2i.ZERO]))
	hd = _build_hd(parts)


## plan 每列 = [馬的列 或 -1, 騎士的列, 騎士倒地（不坐馬上）]，見 _compose_cavalry
func _compose_cavalry_hd(horse: BakedSpriteSet, knight: BakedSpriteSet, plan: Array, weapon: String, with_shield: bool) -> void:
	var parts: Array = []
	var gw := _generic_weapon(knight, weapon)
	for p in plan:
		for col in 8:
			var cell: Array = []
			var at := Vector2i.ZERO
			var c: int = int(p[1]) * 8 + col
			var own := _look != null and _look.has_layer("body") and not (_look.hd_cells("body")[c] as Array).is_empty()
			if p[0] >= 0:
				cell.append([horse, "horse", int(p[0]) * 8 + col, Vector2i.ZERO])
				var saddle := horse.anchors.get_point("saddle", col, p[0]) - horse.origin
				# 領主比士兵大一點，坐的高度照自己的錨點
				var rider := _look if own else knight
				var seat := rider.anchors.get_point("seat", col, p[1]) - rider.origin
				at = Vector2i((saddle - seat).round())
			cell.append([_look, "body", c, at] if own else [knight, "body" if (knight.hd_cells(_body)[c] as Array).is_empty() else _body, c, at])
			if with_shield:
				cell.append([_look, "shield", c, at] if own and _look.has_layer("shield") else [knight, _shield_layer, c, at])
			cell.append([_look, weapon, c, at] if own and _look.has_layer(weapon) else [knight, gw, c, at])
			# 面向鏡頭時，坐騎的頭與角在騎士前面
			if p[0] >= 0 and horse.has_layer("front"):
				cell.append([horse, "front", int(p[0]) * 8 + col, Vector2i.ZERO])
			parts.append(cell)
	hd = _build_hd(parts)
	hd.mount = true
	hd.set_name = horse.set_name


## 武器蓋住的像素不換陣營色（用武器的透明度當遮罩，把一張全黑圖貼上去）
var _black: Image
func _clear_mask_under(src_img: Image, src: Rect2i, dst: Vector2i) -> void:
	if _black == null or _black.get_size() != src_img.get_size():
		_black = Image.create_empty(src_img.get_width(), src_img.get_height(), false, Image.FORMAT_L8)
	_mask.blit_rect_mask(_black, src_img, src, dst)


## 騎兵：馬（gallop、idle）＋騎士（ride_idle、ride_attack_a）依錨點合成；death 用騎士倒地
func _compose_cavalry(horse: BakedSpriteSet, knight: BakedSpriteSet, weapon: String, with_shield: bool, anim: String) -> void:
	pixel_size = horse.pixel_size
	frame = Vector2i(maxi(horse.frame_size.x, knight.frame_size.x), horse.frame_size.y + CAV_TOP_PAD)
	origin = Vector2(frame.x * 0.5, horse.origin.y + CAV_TOP_PAD)
	var gallop: Dictionary = horse.actions["gallop"]
	var h_idle: Dictionary = horse.actions["idle"]
	var r_idle: Dictionary = knight.actions["ride_idle"]
	var r_atk: Dictionary = knight.actions[_attack_actions(knight, anim)[2]]
	var trot: Dictionary = horse.actions.get("trot", gallop)
	var death: Dictionary = knight.actions["death"]
	# 每列 = [馬的列, 騎士的列 或 -1, 只畫騎士倒地]
	var plan: Array = []
	var gf := int(gallop["frames"])
	# 步伐速度跟著跑的速度：士兵的步伐相位每秒前進「速度 ÷ 4（奔馳）、÷ 3（小跑）」（soldier_renderer.gd、battle_sim.cpp），
	# 換算成跟玩家的馬一樣每一步 GALLOP_STRIDE／TROT_STRIDE 公尺。以前用動作表的播放速度，奔馳時一秒跑 7～8 步，腳快到看不清
	var run_fps := gf * 4.0 / Horse.GALLOP_STRIDE
	var walk_fps := int(trot["frames"]) * 3.0 / Horse.TROT_STRIDE
	actions["run"] = [0, gf, run_fps, true]
	for f in gf:
		plan.append([int(gallop["row"]) + f, int(r_idle["row"]) + (f % int(r_idle["frames"])), false])
	var tf := int(trot["frames"])
	actions["walk"] = [plan.size(), tf, walk_fps, true]
	for f in tf:
		plan.append([int(trot["row"]) + f, int(r_idle["row"]) + (f % int(r_idle["frames"])), false])
	# 攻擊兩種：移動中（馬繼續跑）與原地（馬站著），騎士動作一樣
	var af := int(r_atk["frames"])
	actions["walk_attack"] = [plan.size(), af, float(r_atk["fps"]), false]
	if knight.hd and horse.hd:
		# 馬腳照步伐相位走、騎士照出手進度走，所以每個出手幀配每個步伐幀各一列（先奔馳、再小跑）。
		# 以前馬腳跟著出手幀走：騎射放箭只有 2 幀，馬高速前進腳卻幾乎不動，看起來像在飄（2026-12-24 Leo）
		legs = [gf, run_fps, tf, walk_fps]
		for ha in [gallop, trot]:
			for f in af:
				for g in int(ha["frames"]):
					plan.append([int(ha["row"]) + g, int(r_atk["row"]) + f, false])
	else:
		for f in af:
			plan.append([int(gallop["row"]) + (f % gf), int(r_atk["row"]) + f, false])      # 舊美術整張合成，不多佔圖
	var hf := int(h_idle["frames"])
	actions["attack"] = [plan.size(), af, float(r_atk["fps"]), false]
	for f in af:
		plan.append([int(h_idle["row"]) + (f % hf), int(r_atk["row"]) + f, false])
	actions["idle"] = [plan.size(), hf, float(h_idle["fps"]), true]
	for f in hf:
		plan.append([int(h_idle["row"]) + f, int(r_idle["row"]) + (f % int(r_idle["frames"])), false])
	var df := int(death["frames"])
	actions["death"] = [plan.size(), df, float(death["fps"]), false]
	for f in df:
		plan.append([-1, int(death["row"]) + f, true])
	# 舉盾（只有帶盾的配置）：騎士用 ride_block，馬依速度站著／小跑／奔馳
	if with_shield and knight.has_layer(_shield_layer) and knight.has_action("ride_block"):
		var r_blk: Dictionary = knight.actions["ride_block"]
		var bf := int(r_blk["frames"])
		for pair in [["guard", h_idle, float(h_idle["fps"])], ["guard_walk", trot, walk_fps], ["guard_run", gallop, run_fps]]:
			var ha: Dictionary = pair[1]
			var n := int(ha["frames"])
			actions[pair[0]] = [plan.size(), n, float(pair[2]), true]
			for f in n:
				plan.append([int(ha["row"]) + f, int(r_blk["row"]) + (f % bf), false])
	# 平舉騎槍衝刺（長槍類配置）：騎士用 ride_couch（槍夾在腋下放平），馬奔馳。走 couch_row()
	if anim == "thrust" and knight.has_action("ride_couch"):
		var rc: Dictionary = knight.actions["ride_couch"]
		var cf := int(rc["frames"])
		actions["couch"] = [plan.size(), gf, run_fps, true]
		for f in gf:
			plan.append([int(gallop["row"]) + f, int(rc["row"]) + (f % cf), false])
	# 指揮官技能動作：騎士用 ride_warcry／ride_slam，馬站著（原地）或奔馳（邊走）
	for sk in ["warcry", "slam"]:
		if not knight.has_action("ride_" + sk):
			continue
		var rs: Dictionary = knight.actions["ride_" + sk]
		var n := int(rs["frames"])
		for pair in [[sk, h_idle], ["walk_" + sk, gallop]]:
			var ha: Dictionary = pair[1]
			var hn := int(ha["frames"])
			actions[pair[0]] = [plan.size(), n, float(rs["fps"]), false]
			for f in n:
				plan.append([int(ha["row"]) + (f % hn), int(rs["row"]) + f, false])
	rows = plan.size()
	if knight.hd and horse.hd:
		_compose_cavalry_hd(horse, knight, plan, weapon, with_shield)
		return
	_rgba = Image.create_empty(frame.x * 8, frame.y * rows, false, Image.FORMAT_RGBA8)
	_mask = Image.create_empty(frame.x * 8, frame.y * rows, false, Image.FORMAT_L8)
	var h_img := _layer_image(horse, "horse")
	var h_mask := _mask_image(horse, "horse")
	var k_body := _layer_image(knight, "body")
	var k_mask := _mask_image(knight, "body")
	var k_wpn := _layer_image(knight, weapon)
	var k_sh: Image = _layer_image(knight, _shield_layer) if with_shield and knight.has_layer(_shield_layer) else null
	var k_sh_mask: Image = _mask_image(knight, _shield_layer) if k_sh else null
	var hfs := horse.frame_size
	var kfs := knight.frame_size
	for r in plan.size():
		var hr: int = plan[r][0]
		var kr: int = plan[r][1]
		for col in 8:
			var cell := Vector2i(col * frame.x, r * frame.y)
			# 馬：原點對齊合成幀的原點
			var hdst := cell + Vector2i(int(origin.x - horse.origin.x), int(origin.y - horse.origin.y))
			if hr >= 0:
				var hsrc := Rect2i(col * hfs.x, hr * hfs.y, hfs.x, hfs.y)
				_rgba.blend_rect(h_img, hsrc, hdst)
				if h_mask:
					_mask.blit_rect_mask(h_mask, h_img, hsrc, hdst)
			# 騎士：seat 錨點貼到 saddle 錨點（倒地時改成原點對原點）
			var kdst: Vector2i
			if plan[r][2]:
				kdst = cell + Vector2i(int(origin.x - knight.origin.x), int(origin.y - knight.origin.y))
			else:
				var saddle := horse.anchors.get_point("saddle", col, hr)
				var seat := knight.anchors.get_point("seat", col, kr)
				kdst = hdst + Vector2i(int(round(saddle.x - seat.x)), int(round(saddle.y - seat.y)))
			var ksrc := Rect2i(col * kfs.x, kr * kfs.y, kfs.x, kfs.y)
			_rgba.blend_rect(k_body, ksrc, kdst)
			if k_mask:
				_mask.blit_rect_mask(k_mask, k_body, ksrc, kdst)
			if k_sh:
				_rgba.blend_rect(k_sh, ksrc, kdst)
				_clear_mask_under(k_sh, ksrc, kdst)
				if k_sh_mask:
					_mask.blit_rect_mask(k_sh_mask, k_sh, ksrc, kdst)
			_rgba.blend_rect(k_wpn, ksrc, kdst)
			_clear_mask_under(k_wpn, ksrc, kdst)
