class_name SiegeLayout
extends RefCounted
## 一座城的攻城配置：城牆、城門、雲梯、坡道、塔樓、守軍與攻方站位。SiegeMap（碰撞、士兵查詢）、BattleManager（佈陣、AI）、
## C++ BattleSim（siege_setup）、HdSiege（外觀）、士兵著色器全部讀這一份，不再各自寫死。
## 規則（爬梯速度、扛梯、攻城槌、城垛擋近戰……）不分城，仍是 SiegeMap 的常數。
##
## 資料放在哪裡
##   proto（現有的攻城測試場）：scripts/siege/layouts/proto.gd 的 const LAYOUT。
##   可走動的據點：寫在同一個格局檔裡（scripts/settlement/layouts/*.gd 的 LAYOUT），多一個 "siege" 欄位，走動和攻城共用一份。
##
## "siege" 欄位
##   faces     可以被攻打的城牆面，一面一份字典。目前只打第一面，其他面先留著，不讀
##   moat      護城河（簡化版）：{"x": Vector2(靠攻方那一岸的 x, 靠城牆那一岸的 x)}；空的 = 沒有。城門前自動有橋，每道雲梯前面要先填平
##   engines   攻城器械，一件一份字典。目前有攻城塔：{"type": "belfry", "ladder": 第幾道雲梯（從 0 起算）換成攻城塔}、
##             投石機 {"type": "catapult", "at": Vector2(x, z), "shots": 發數, "every": 幾秒一發}（後三個可省略）
##
## 每一面的座標是「攻城座標」（公尺）：攻方在西（−X）、城內在東，城牆沿 Z。欄位說明見下面各變數，沒寫的用預設值。
## 據點的城門可以朝任何方向：plan_gate（城門在平面圖上的像素）＋ plan_out（從城門往城外的方向）決定這一面在據點世界裡的位置，
## to_town()／from_town() 在兩種座標之間換算。

const PROTO := "proto"
const MAX_LADDERS := 4      # 士兵著色器一次最多吃 4 道（ladder_pull.gdshaderinc）；C++ 上限 8

# --- 城牆 ---
var wall_x0 := 8.0          # 城牆外側面
var wall_x1 := 12.0         # 城牆內側面
var walk_x0 := 8.7          # 女兒牆內側（牆頂可站的最外側）
var wall_h := 6.5           # 牆頂高度（相對地面基準）
var wall_ends := Vector2(-82.0, 82.0)   # 城牆南北兩端的 z（只管畫面與玩家碰撞；士兵的規則當成無限長，兩端要靠 flanks 或塔樓擋住）
var end_towers: Array[float] = [-46.0, 46.0]   # 牆面上的角樓（純佈景）的 z
# --- 城門與兩側塔樓（z 都是離城門中線的距離）---
var gate_z := 0.0           # 城門中線
var gate_half := 2.5        # 城門半寬
var gate_tunnel_h := 4.9    # 城門洞高度
var gate_hp := 3200.0      # 實際耐久再乘 GameConfig.gate_hp_mult
var gate_rocks := 3         # 城門上方的落石數量：城堡 3、城鎮 6（from_layout 依據點種類給），配置可以自己寫
var bastion_x := Vector2(5.4, 8.0)     # 城門兩側外凸塔樓（地面障礙）的 x 範圍
var bastion_z := Vector2(3.0, 6.6)     # 塔樓離城門中線的範圍
var tower_h := 2.6          # 塔頂比牆頂高多少
var tower_x0 := 5.9         # 塔頂可站的 x 範圍
var tower_x1 := 10.2
var stair_run := 4.2        # 牆頂到塔頂的樓梯水平長度
var stair_z1 := 10.8        # 樓梯口（最低那一端）離城門中線 = bastion_z.y + stair_run
# --- 雲梯與城內坡道 ---
var ladder_z: Array[float] = [-30.0, -14.0, 18.0]
var ladder_run := 3.4       # 雲梯水平長度（梯腳 x = wall_x0 − ladder_run）
var ramp_z: Array[float] = [-24.0, 9.0]        # 城內登城坡道（從牆頂往東下到地面）
var ramp_run := 9.0
var ramp_half := 1.5
# --- 城內 ---
var keep := true            # 主堡（佈景＋障礙，位置固定在 x 48～60）
var inner_x := 30.0         # 攻方進城後往哪裡打：x，z 限制在城門中線 ± inner_half
var inner_half := 20.0
var nav_fix := true         # 士兵僵住的修正（2026-12-24）：梯腳空著時旁邊等的人就上去爬；梯上的人被城垛擋住打不到就再往上爬一步；
	# 牆頂上繞過城門塔樓。關掉 = 舊版走法，只給前後對照用
# --- 守方站位 ---
var def_archers: Array = ["gate", "tower-", "tower+", -38.0, -22.0, 26.0, 34.0, -48.0, 46.0]
	# 遠程隊依序上哪裡："gate" 城門正上方、"tower-"／"tower+" 兩座塔頂、數字 = 牆頂的 z；隊數多於位置就從頭再排
var tower_spot := Vector2(7.9, 3.5)            # 塔頂小隊的 x、離城門中線多遠
var gate_guard := Vector2(16.5, 3.4)           # 城門守衛兩隊的 x、離城門中線多遠
var reserve_x := 27.0       # 城內預備隊：第一排的 x，每排往東 reserve_dx
var reserve_dx := 6.0
var reserve_z: Array[float] = [-14.0, 0.0, 14.0]
var gate_block: Array[Vector2] = [Vector2(15.5, -3.6), Vector2(15.5, 3.6), Vector2(19.0, -6.5), Vector2(19.0, 0.0),
	Vector2(19.0, 6.5), Vector2(22.5, -3.6), Vector2(22.5, 3.6)]   # 城門破了以後堵門的位置：x、離城門中線多遠
var yard: Array[Vector2] = []                  # 城牆守不住時退守內院的位置：x、離城門中線多遠；空的 = 不退，全部死守城牆
var def_player := Vector2(10.0, -9.0)          # 玩家當守方的起點（牆頂）
var def_horse := Vector2(22.0, -9.0)           # 玩家當守方時的馬（城內）
# --- 攻方站位 ---
var ram_x := -36.0          # 攻城槌起點
var att_ladder_x := -24.0   # 爬梯步兵第一排
var att_archer_x := -19.0
var att_archer_z: Array[float] = [-47.0, -40.0, -22.0, -6.0, 6.0, 29.0, 37.0, 45.0, -56.0, 53.0]
var att_cavalry_x := -52.0
var att_cavalry_z: Array[float] = [-12.0, 12.0, -40.0, 40.0, -26.0, 26.0]
var att_player := Vector2(-50.0, 6.0)
# --- 在據點世界裡的位置（proto 不用）---
var plan_gate := Vector2.ZERO
var plan_out := Vector2.ZERO

var id := PROTO
# --- 據點格局怎麼變成戰場（proto 不用）---
var clear: Array = []       # Rect2（攻城座標 x、z）：守軍先清空的地方，裡面的推車、雜物、圍籬不擺；房子、塔、井照擺
var flanks: Array = []      # 每條一串 Vector2：城兩側的岩脊，擋住繞到城後的路
var wall_tex := "siege/wall"        # 正面城牆的貼圖與顏色（跟城裡其他牆一致）
var wall_tint := Color.WHITE
var wall_style := ""                # 正面城牆的國家外觀（"a"～"e"、"b_red"，SiegeFront.S）；空的 = 通用石牆。只換外觀，尺寸與碰撞不變

var moat := {}              # 護城河（見檔頭）；--engines=moat 用 default_moat()
var streets := false        # 兩段式的城鎮（格局另有 "raid" 欄位）：城牆失守後進街道戰
var engines: Array = []     # 攻城器械（見檔頭）；GameConfig.siege_engines 有指定就用那一份（護城河也是）
var _gate_world := Vector3.ZERO     # plan_gate 換成據點世界座標
var _town := {}             # 據點的格局檔（proto 是空的）

const KEEP_PARTS := ["gate", "tower", "keep", "hall", "house", "stable", "well", "wall_stairs",
	"shop", "court", "farm", "workshop", "furnace", "granary", "barn", "shed", "terrace", "stairs", "cliff", "crag",
	"bastion", "bridge", "mill", "pond"]     # clear 範圍裡也照擺的零件


## 讀一座城的攻城配置；沒有 "siege" 欄位（或沒有這座城）回傳 null
static func of(p_id: String) -> SiegeLayout:
	var d := {}
	if p_id == PROTO:
		d = (load("res://scripts/siege/layouts/proto.gd") as GDScript).get_script_constant_map()["LAYOUT"]
	elif TownLayouts.FILES.has(p_id):
		d = TownLayouts.layout(p_id)
	return from_layout(d)


## 目前能打的城：[編號, 名稱, 哪一種戰鬥]，第一個是攻城測試場（選單用，不展開格局）；variants = 連同一模板的變化版村莊一起列
static func choices(variants := false) -> Array:
	var out := [[PROTO, "攻城測試場", "攻城戰"]]
	for t: String in TownLayouts.FILES:
		if t in TownLayouts.VARIANTS and not variants:
			continue
		var d := TownLayouts.card(t)
		if d["fight"] != "":
			var nm: String = "%s（%s%s）" % [d["name"], d["group"], d["kind"]] if t in TownLayouts.RECIPES or t in TownLayouts.VARIANTS else TownLayouts.layout(t)["name"]
			out.append([t, nm, {"siege": "攻城戰", "both": "兩段式攻城", "raid": "村莊戰"}[d["fight"]]])
	return out


static func from_layout(d: Dictionary) -> SiegeLayout:
	var s: Dictionary = d.get("siege", {})
	var faces: Array = s.get("faces", [])
	if faces.is_empty():
		return null
	var l := SiegeLayout.new()
	l.id = str(d.get("id", ""))
	l.moat = s.get("moat", {})
	l.engines = s.get("engines", [])
	l.streets = d.has("raid")
	if d.get("kind") == "城鎮":
		l.gate_rocks = 6
	var face: Dictionary = faces[0]
	for k: String in face:
		var cur: Variant = l.get(k)
		if cur == null:
			push_error("攻城配置 %s：不認得的欄位 %s" % [l.id, k])
		elif cur is Array:
			(cur as Array).assign(face[k])
		else:
			l.set(k, face[k])
	if l.plan_out != Vector2.ZERO:
		l._gate_world = TownLayouts.at(d, l.plan_gate)
		l._town = d
	return l


## 檢查配置合不合理，回傳問題清單（空的 = 沒問題）
func problems() -> Array[String]:
	var out: Array[String] = []
	if not (wall_x0 < walk_x0 and walk_x0 < wall_x1):
		out.append("城牆前後順序不對（要 wall_x0 < walk_x0 < wall_x1）")
	if ladder_z.is_empty() or ladder_z.size() > MAX_LADDERS:
		out.append("雲梯要 1～%d 道" % MAX_LADDERS)
	if ramp_z.is_empty():
		out.append("至少要一條登城坡道")
	if absf(bastion_z.y + stair_run - stair_z1) > 0.001:
		out.append("stair_z1 要等於 bastion_z.y + stair_run")
	if gate_half > bastion_z.x or gate_tunnel_h >= wall_h:
		out.append("城門比塔樓間距寬，或門洞比城牆高")
	for z in ladder_z:
		if absf(z - gate_z) < stair_z1:
			out.append("雲梯 z = %.1f 撞到城門塔樓或樓梯" % z)
	for z in ramp_z:
		if absf(z - gate_z) < gate_half + ramp_half:
			out.append("坡道 z = %.1f 擋住城門" % z)
	for z: float in ladder_z + ramp_z:
		if z < wall_ends.x + 1.0 or z > wall_ends.y - 1.0:
			out.append("雲梯或坡道 z = %.1f 超出城牆兩端" % z)
	for e: Dictionary in engines:
		if e.get("type") == "catapult":
			var at: Vector2 = e.get("at", default_catapult_at())
			if at.x > wall_x0 - 20.0:
				out.append("投石機 %s 離城牆太近" % at)
		elif e.get("type") == "heavy_ram":
			pass
		elif e.get("type") != "belfry":
			out.append("不認得的器械 %s" % e.get("type"))
		elif int(e.get("ladder", 0)) < 0 or int(e.get("ladder", 0)) >= ladder_z.size():
			out.append("攻城塔要換掉的雲梯不存在")
	for k in belfry_slots():
		for j in ladder_z.size():
			if j != k and absf(ladder_z[j] - ladder_z[k]) < 5.0:
				out.append("攻城塔離旁邊的雲梯太近（z = %.1f）" % ladder_z[k])
	if not moat.is_empty():
		var m: Vector2 = moat.get("x", Vector2.ZERO)
		if m.y - m.x < 2.0 or m.y > ladder_foot_x() - 4.0 or m.x < att_archer_x + 4.0:
			out.append("護城河 x = %s 太窄、離梯腳太近，或壓到攻方弓兵" % m)
		if not can_add_moat():
			out.append("有溪的據點還不能再加護城河（水面只能有一種高度）")
		for z in ladder_z:
			if absf(z - gate_z) < gate_half + SiegeMap.MOAT_BRIDGE_MARGIN + SiegeMap.MOAT_FILL_HALF:
				out.append("雲梯 z = %.1f 前面要填平的地方跟橋重疊" % z)
	return out


## 有溪的據點還不能再加護城河（水面只有一種高度），選了也不會出現
func can_add_moat() -> bool:
	return not _town.has("stream")


## 沒有指定位置時的護城河：離城牆 10.5～15.5 公尺
func default_moat() -> Dictionary:
	return {"x": Vector2(wall_x0 - 15.5, wall_x0 - 10.5)}


## 沒有指定位置時的投石機：攻方步兵後面、騎兵前面，第一道和第二道雲梯中間
func default_catapult_at() -> Vector2:
	return Vector2(att_ladder_x - 17.0, (ladder_z[0] + ladder_z[mini(1, ladder_z.size() - 1)]) * 0.5)


## 哪幾道雲梯換成攻城塔
func belfry_slots() -> Array[int]:
	var out: Array[int] = []
	for e: Dictionary in engines:
		if e.get("type") == "belfry":
			out.append(int(e.get("ladder", 0)))
	return out


## 城牆厚度中線：在這以西的地面是城外、以東是城內
func mid_x() -> float:
	return (wall_x0 + wall_x1) * 0.5


## 梯腳（攻方爬梯的起點，地面）的 x
func ladder_foot_x() -> float:
	return wall_x0 - ladder_run


## 守方第 k 隊遠程的位置
func archer_spot(k: int) -> Vector3:
	var s: Variant = def_archers[k % def_archers.size()]
	match str(s):
		"gate":
			return Vector3(walk_x0 + 0.7, 0, gate_z)
		"tower-":
			return Vector3(tower_spot.x, 0, gate_z - tower_spot.y)
		"tower+":
			return Vector3(tower_spot.x, 0, gate_z + tower_spot.y)
	return Vector3(walk_x0 + 0.7, 0, float(s))


## 城內第 k 隊預備隊的位置
func reserve_spot(k: int) -> Vector3:
	return Vector3(reserve_x + (k / reserve_z.size()) * reserve_dx, 0, gate_z + reserve_z[k % reserve_z.size()])


## 攻城座標 → 據點世界座標（只轉水平位置，y 不變）
func to_town(p: Vector3) -> Vector3:
	var d := -plan_out.normalized()
	var u := p.x - wall_x0
	var w := p.z - gate_z
	return Vector3(_gate_world.x + d.x * u - d.y * w, p.y, _gate_world.z + d.y * u + d.x * w)


## 據點世界座標 → 攻城座標
func from_town(p: Vector3) -> Vector3:
	var d := -plan_out.normalized()
	var u := p.x - _gate_world.x
	var w := p.z - _gate_world.z
	return Vector3(wall_x0 + d.x * u + d.y * w, p.y, gate_z - d.y * u + d.x * w)


func has_town() -> bool:
	return not _town.is_empty()


## 據點世界 → 攻城座標的變換（格局的 "xf"）
func town_xf() -> Transform3D:
	var d := -plan_out.normalized()
	return Transform3D(Basis(Vector3.UP, atan2(d.y, d.x)), from_town(Vector3.ZERO))


## 據點格局的攻城版：整座城轉到攻城座標（"xf"），拿掉由 SiegeMap 蓋的正面城牆與城門，清空 clear 範圍的雜物。
## 走動版改了格局，攻城版跟著變
func town_layout() -> Dictionary:
	var t := _town.duplicate()
	t["xf"] = town_xf()
	t["walls"] = (t["walls"] as Array).filter(func(w: Array) -> bool:
		return not (_on_front(TownLayouts.at(t, w[0])) and _on_front(TownLayouts.at(t, w[1]))))
	t["parts_list"] = (t["parts_list"] as Array).filter(func(p: Array) -> bool:
		var at := TownLayouts.at(t, Vector2(p[1], p[2]))
		return not ((p[0] == "gate" and _on_front(at)) or (p[4] as Dictionary).has("front")))      # 正面城門、護城河的橋由 SiegeMap 蓋
	if t.has("waters"):
		t["waters"] = (t["waters"] as Array).filter(func(w: Dictionary) -> bool: return not w.has("front"))
	clear_town(t)
	return t


## 守軍先清空 clear 範圍的雜物與圍籬（街道戰也用同一份，兩段看起來才一樣）；t 要先有 "xf"
func clear_town(t: Dictionary) -> void:
	t["parts_list"] = (t["parts_list"] as Array).filter(func(p: Array) -> bool:
		var at := TownLayouts.at(t, Vector2(p[1], p[2]))
		if p[0] == "field" and SiegeTownTerrain.FIELD.has_point(Vector2(at.x, at.z)):
			return false                   # 城前的田：攻城時收掉作物，免得擋路
		return KEEP_PARTS.has(p[0]) or not _cleared(at))
	t["fences"] = (t["fences"] as Array).filter(func(f: Array) -> bool:
		return not (f[1] as Array).any(func(p: Vector2) -> bool: return _cleared(TownLayouts.at(t, p))))


func _on_front(p: Vector3) -> bool:
	return p.x > wall_x0 - 1.0 and p.x < wall_x1 + 1.0


func _cleared(p: Vector3) -> bool:
	return clear.any(func(r: Rect2) -> bool: return r.has_point(Vector2(p.x, p.z)))
