class_name BattlePreload
extends RefCounted
## 大地圖上的背景預讀（2026-12-25）：靠近敵軍時先把那場戰鬥要用的士兵、領主與玩家的圖讀好，按下開戰就不用等。
## 大地圖上軍隊的小人也走這裡，圖好了才放上去，走過去時不會頓一下。
##
## 分兩段，都不在主執行緒做：排圖（SoldierArt.for_loadout，一次一種）→ 解壓縮並傳到顯示卡（HdAtlas.load_one）。
## 圖的快取不能兩個執行緒同時動，所以排圖進行中，主執行緒要用 SoldierArt、BakedSpriteSet 之前先呼叫 finish()。
## 讀好的圖記在 _held（static，換場景也還在）；離遠了的敵軍會放掉。還沒讀完就開戰也沒關係，剩下的由戰場照舊讀。

const LOAD_RANGE := 60.0                   # 敵軍多近開始讀（四倍速對走時約 2～3 秒會碰上）
const KEEP_RANGE := 90.0                   # 多遠才放掉：比讀的距離遠，在邊緣來回走才不會一直重讀
const MAX_FOES := 3                        # 最多先讀最近的幾支敵軍
const URGENT_RANGE := 30.0                 # 這麼近的敵軍比大地圖上的小人先讀
const RELEASE_EVERY := 1.0                 # 每幾秒清一次用不到的圖
const PLAYER_ART := -1                     # 不是配置編號：玩家本人與他的馬
const NOTHING := -2

static var _held := {}                     # 配置編號 → SoldierArt；PLAYER_ART → 圖集陣列
static var _held_for: Array = []           # 讀這些圖時的美術設定，設定改了就全部重讀

static var _now: WeakRef = null            # 大地圖正在用的那一個（夥伴換裝時要找到它）

var _plan := -1                            # 排圖的工作編號（-1 = 沒有）
var _plan_id := 0                          # 正在排哪一個
var _plan_out: Array = [null]
var _load := -1                            # 解壓縮的工作編號
var _load_ids: Array = []                  # 這批解完就算讀好的配置
var _batch: Array = []
var _out: Array = []
var _planned: Array = []                   # 排好、等著解壓縮的 [配置, 圖]
var _pictures := {}                         # 這一幀大地圖上等著用的小人（配置編號）
var _lists := {}                           # 軍隊 id → 開戰時會用到的配置
var _since_release := 0.0
var _hero := false                         # 玩家開戰時是不是英雄、帶哪些武器（沿用「戰鬥設定」上次的選擇）
var _weapons: Array = []
var _outfit := "player"                   # 玩家身上這一套的圖（WorldGear.outfit）
var _mount := ""                          # 玩家的馬的圖


func _init() -> void:
	_now = weakref(self)
	var now := [GameConfig.art_mode, GameConfig.unit_layers, GameConfig.soldier_backend]
	if now != _held_for:
		_held.clear()
		_held_for = now
	var s := WorldBattle.base_setup()
	_hero = s.player_hero
	set_gear(s.player_weapons, "warhorse")


## 玩家開戰會帶的武器（WeaponDefs 的 id）與馬；五國地圖換裝備時重設（WorldMapView.gear_changed）
func set_gear(ids: Array, horse: String, outfit := "player") -> void:
	if outfit != _outfit:
		_held.erase(PLAYER_ART)
	_outfit = outfit
	_mount = TroopDefs.mount_art(horse)
	_weapons = ids.map(func(id): return WeaponDefs.get_def(WeaponDefs.index_of(str(id)))["layer"])


## 舊美術、佔位圖不預讀，照原本的方式用到才做
static func enabled() -> bool:
	return GameConfig.hd_units()


## 換了一個世界（讀檔、重新開局）：軍隊的編成可能不同
func reset() -> void:
	_lists.clear()
	_pictures.clear()


## 大地圖上要用的小人：都讀好了回傳 true，沒有就排進去、下一幀再問
func picture_ready(loadouts: Array) -> bool:
	if not enabled():
		return true
	var good := true
	for l: int in loadouts:
		if not _held.has(l):
			good = false
		_pictures[l] = true
	return good


## 這支軍隊開戰時會用到的圖都讀好了沒有
func party_ready(p: Dictionary) -> bool:
	return _needs(p).all(func(l): return _held.has(l))


## 每幀先呼叫：收下做好的工作
func poll() -> void:
	_pictures.clear()
	if _load >= 0 and WorkerThreadPool.is_group_task_completed(_load):
		_end_load()
	if _plan >= 0 and WorkerThreadPool.is_task_completed(_plan):
		_end_plan()


## 玩家徵了新兵種：下次重新算要讀哪些圖
func roster_changed(id: String) -> void:
	_lists.erase(id)


## 夥伴加入、離隊、升級：玩家開戰要用的圖重新算
static func player_changed() -> void:
	if _now and _now.get_ref():
		_now.get_ref().roster_changed(WorldDefs.PLAYER)


## UnitDefs 後面的夥伴配置要換了：先做完手上的工作，再忘掉用舊編號記的圖
static func settle() -> void:
	if _now and _now.get_ref():
		_now.get_ref().finish()
	for l in _held.keys():
		if l >= UnitDefs.base_count():
			_held.erase(l)


## 正在排圖：這時主執行緒不能碰圖的快取
func planning() -> bool:
	return _plan >= 0


## 每幀最後呼叫：排下一個工作。foe = 遭遇視窗正開著的對手（"" = 沒有）
## others = 遭遇視窗裡一起上場的其他軍隊
func update(w: WorldState, delta: float, foe := "", others: Array = []) -> void:
	if not enabled():
		return
	_since_release += delta
	if _load < 0 and _plan < 0 and not _planned.is_empty():
		_start_load()
	if _plan >= 0:
		return
	var next := _next(w, foe, others)
	if next != NOTHING:
		_start_plan(next)
	elif _load < 0 and _planned.is_empty() and _since_release >= RELEASE_EVERY:
		_since_release = 0.0
		_release(_keep(w, foe) + _all_needs(others))


## 等手上的工作做完（主執行緒要自己用圖、要離開大地圖之前）。最多等一種兵的時間
func finish() -> void:
	if _load >= 0:
		_end_load()
	if _plan >= 0:
		_end_plan()
	if not _planned.is_empty():
		HdAtlas.load_pending()
		for e: Array in _planned:
			_held[e[0]] = e[1]
		_planned.clear()


## 要開戰了：只留這一場用的圖
func fight(teams: Array) -> void:
	if enabled():
		finish()
		_release(_all_needs(teams))


func _all_needs(teams: Array) -> Array:
	var out: Array = []
	for p in teams:
		out.append_array(_needs(p))
	return out


## 回初始選單：不再替大地圖留著圖
func clear() -> void:
	finish()
	_held.clear()


# ---------------------------------------------------------------------------
# 要讀哪些、留哪些
# ---------------------------------------------------------------------------
## 這支軍隊開戰時戰場會用到的配置，包括領主本人與落馬、盾破之後的樣子
func _needs(p: Dictionary) -> Array:
	var id: String = p["id"]
	if not _lists.has(id):
		var mine := id == WorldDefs.PLAYER
		var los := WorldBattle.battle_loadouts(p)
		_lists[id] = SoldierRenderer.with_swaps(los, GameConfig.shield_hp_enabled) + ([PLAYER_ART] if mine else [])
	return _lists[id]


## 下一個要讀的（NOTHING = 都好了）。順序：正要打的對手與自己 → 很近的敵軍 → 大地圖上的小人 → 自己 → 其他敵軍
func _next(w: WorldState, foe: String, others: Array) -> int:
	var me := w.player()
	var foes := _foes(w, foe)
	var near: bool = not foes.is_empty() and (foes[0]["id"] == _target(w, foe) or _dist(me, foes[0]) < URGENT_RANGE * WorldDefs.stretch)
	if near or not others.is_empty():
		for l in _needs(me) + (_needs(foes[0]) if near else []) + _all_needs(others):
			if not _busy(l):
				return l
	for l: int in _pictures:
		if not _busy(l):
			return l
	for p: Dictionary in [me] + foes:
		for l in _needs(p):
			if not _busy(l):
				return l
	return NOTHING


## 讀好了或正在讀
func _busy(l: int) -> bool:
	return _held.has(l) or _load_ids.any(func(e): return e[0] == l) or _planned.any(func(e): return e[0] == l)


## 玩家指定要打的對手："" = 沒有
static func _target(w: WorldState, foe: String) -> String:
	var go: Dictionary = w.player()["go"]
	if foe != "":
		return foe
	return go["id"] if go["kind"] == "party" and _hostile(w.player(), w.party(go["id"])) else ""


static func _hostile(me: Dictionary, p: Dictionary) -> bool:
	return WorldDefs.hostile(me["nation"], p["nation"])


static func _dist(a: Dictionary, b: Dictionary) -> float:
	return (a["pos"] as Vector2).distance_to(b["pos"])


## 可能馬上要打的敵軍：指定的對手排第一（多遠都算），其他照遠近，最多 MAX_FOES 支
static func _foes(w: WorldState, foe: String, within := LOAD_RANGE * WorldDefs.stretch) -> Array:
	var me := w.player()
	var target := _target(w, foe)
	var out := w.parties.filter(func(p): return p["id"] == target or (p["inside"] == "" and _hostile(me, p) and _dist(me, p) < within))
	out.sort_custom(func(a, b): return a["id"] == target or (b["id"] != target and _dist(me, a) < _dist(me, b)))
	return out.slice(0, MAX_FOES)


func _keep(w: WorldState, foe: String) -> Array:
	var out: Array = _needs(w.player()) + _pictures.keys()
	for p in _foes(w, foe, KEEP_RANGE * WorldDefs.stretch):
		out.append_array(_needs(p))
	return out


## 放掉不在 keep 裡的圖。大地圖上還看得到的小人自己拿著圖，不會被放掉
func _release(keep: Array) -> void:
	var drop := _held.keys().filter(func(l): return not keep.has(l))
	if drop.is_empty():
		return
	for l in drop:
		_held.erase(l)
	SoldierArt.release_unused([] as Array[SoldierArt])


# ---------------------------------------------------------------------------
# 背景工作
# ---------------------------------------------------------------------------
func _start_plan(l: int) -> void:
	_plan_id = l
	_plan = WorkerThreadPool.add_task(_do_plan.bind(l), false, "預排士兵圖")


## 工作執行緒
func _do_plan(l: int) -> void:
	_plan_out[0] = _player_art() if l == PLAYER_ART else SoldierArt.for_loadout(l)


func _end_plan() -> void:
	WorkerThreadPool.wait_for_task_completion(_plan)
	_plan = -1
	_planned.append([_plan_id, _plan_out[0]])
	_plan_out[0] = null


## 排好的都拿去解壓縮；期間可以繼續排下一種（解壓縮不動快取）
func _start_load() -> void:
	_load_ids = _planned
	_planned = []
	_batch = HdAtlas.take_pending(HdAtlas.LOAD_BATCH)
	if HdAtlas.has_pending():              # 一批裝不下：先不算讀好，下一批再說
		_planned = _load_ids
		_load_ids = []
	if _batch.is_empty():                  # 圖層都跟別的兵共用
		_mark_loaded()
		return
	_out = []
	_out.resize(_batch.size() * 2)
	_load = WorkerThreadPool.add_group_task(HdAtlas.load_one.bind(_batch, _out), _out.size(), clampi(OS.get_processor_count() / 4, 1, 4), false, "預讀士兵圖")


func _end_load() -> void:
	WorkerThreadPool.wait_for_group_task_completion(_load)
	_load = -1
	HdAtlas.put_loaded(_batch, _out)
	_batch = []
	_out = []
	_mark_loaded()


func _mark_loaded() -> void:
	for e: Array in _load_ids:
		_held[e[0]] = e[1]
	_load_ids = []


## 玩家本人與他的馬：身體、盾、帶上場的武器。英雄的圖集只有自己的武器，全部都要。
## 通用騎士也要：馬剛放進戰場、還沒有主人時先用它（Horse._build_visual）
func _player_art() -> Array:
	var out: Array = []
	for name: String in [_outfit, "knight", _mount] + ([HeroDefs.HERO["art"]] if _hero else []):
		var bs := GameConfig.baked_set(name)
		if bs == null or not bs.hd:
			continue
		for layer: String in bs.layer_order:
			if not name in [_outfit, "knight"] or layer in ["body", "shield", "sword"] or _weapons.has(layer):
				out.append(bs.hd_atlas(layer))
	return out
