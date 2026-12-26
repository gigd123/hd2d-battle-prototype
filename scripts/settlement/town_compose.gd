class_name TownCompose
extends RefCounted
## 拼裝器：把一份短配方（recipes/*.gd 的 const RECIPE）展開成跟手寫格局一樣的 LAYOUT 字典（欄位見 town_layouts.gd）。
## 走動（TownScene）、攻城（SiegeLayout）、檢查都只看展開後的格局，所以兩邊一定是同一座城。
##
## 配方座標：公尺，x 往東、y 往南；正面（城門、被攻打的那面牆）朝南。
##   id／name／kind（城鎮、城堡、村莊）／nation；style 換用別國的零件外觀（不寫 = nation）；note 選單上的一句話
##   ring      城牆轉角，順時針：第一點 = 正面牆的西端，最後一點 = 正面牆的東端（兩點的 y 要一樣）。村莊不寫
##   gate      正面城門的 x
##   towers    {轉角編號: 選項}：選項蓋掉預設角塔；null = 這個角不放塔
##   mid_towers  [[第幾段牆, 0～1]]：牆段中間加塔；side_gates 同格式，加一座關著的門；第三欄 true = 走動時開著、第四欄 = 名稱
##   crags     第幾段牆改用岩壁（城背靠山）；crag_h 岩壁高度 Vector2(最矮, 最高)
##   stairs    [第幾段牆, 0～1]：上城牆的樓梯（不寫 = 不能上牆）
##   streets   [種類, 寬, 點]；種類 "main" = 該國主街鋪面，其他同 paint（dirt、pave…）
##   ground    城內泥地的濃度（0 = 整片草地）
##   bailey    高台：{"poly", "h", "stairs": [第幾條邊, 0～1, 寬]}，多邊形順時針；邊緣自動放擋土牆或岩壁
##             好幾層就寫 baileys：[{…}, {…, "y": 底下那層的高度}]，由低到高（山坡上的城）；stairs 可以不寫
##   wards     城裡、城外的另一圈牆（雙重城牆、甕城、內城）：{"pts": 順時針的點, "loop": 是否圍成一圈, "gates": [[第幾段, 0～1, 是否關著, 名稱]],
##             "towers": {編號: 選項或 null}, "h": 牆高, "climb": 沿著山坡往上爬}。只有正面那道牆能攻打，這些在攻城戰是背景
##   waters    海、湖：{"poly", "depth", "soft": 岸邊緩坡幾公尺, "ice": 結冰（走得上去）}；water_y 水面高度（海崖上的城寫負很多）
##   moat      護城河：{"w": 寬, "gap": 離城牆幾公尺, "river": true = 一條橫過城前的河，不寫 = 繞城一圈，"arch": 石拱橋、"chains": false = 不要吊橋鐵鍊}；城門前自動有橋。攻城戰直接用 SiegeLayout.moat 的玩法（橋與填平）
##   berms     土堤：[[點…], 高, 半寬]，沿線隆起（別橫過城門前的路）
##   skin      城牆、塔、城門換一種牆面（B 國 "earth" 夯土）
##   look      蓋掉戰場的草木、光、天空（HdField.over，荒漠用）；hills 後面的小山 [x, y, 半徑, 高]
##   open      這幾段不築牆（靠湖、靠海的那一面）；wood 這幾段改成木柵（C 國森林堡）
##   palisade  true = 每一面都是木柵（正面攻城外觀另外寫 siege 的 wall_style，C 國用 "c_wood"）
##   woods     密林：[多邊形…]，裡面每 6～7 公尺一棵樹，自動避開房子與路
##   hill      true = 只有城牆裡是高地（mound），城外的莊園、田在坡下
##   slopes    城外的山：[{"dir": 往哪邊變高, "from", "to": 沿那個方向幾公尺開始、到頂, "h": 多高, "fade": Vector2（城南 y 從哪到哪變平）, "back": Vector2（城後 y 從哪到哪變平，谷口用）}]，不會蓋進城牆裡
##   scarps    懸崖邊：[[點…], 崖高, 崖頂的高度（不寫 = 0）, 往外移幾公尺蓋住陡坡]，順時針走（崖外在左手邊），擋住不讓人掉下去
##   wall_rows [第幾段牆, 門口離牆多遠, row 的選項]：沿著城牆內側排一排房子，門朝城內
##   mods      模組：[名稱, x, y, 轉幾度, 選項]，見 town_modules.gd
##   siege     攻城面要改的欄位（見 siege_layout.gd）；不寫的由 _siege() 依牆長、牆高算。設 false = 不能攻打
##   ladders   雲梯幾道（1～4）；yard 城門內空地的深度（公尺，預設 34，裡面不擺房子）
##   raid      村莊戰的路線與守軍位置（沒有城牆的據點；有城牆的寫了就是兩段式攻城，見 battle_town_ai.gd），座標跟配方一樣
##   其他（map、sun、mound、bumps、stream、forest、trees、terraces、people…）原樣放進格局

const PASS := ["map", "sun", "mound", "bumps", "stream", "forest", "terraces", "dirt_tint", "grass_tint", "note", "waters", "water_y", "slopes", "look", "hills", "berms"]

const WARD := ["塔", "內牆", "內門"]           # 第二圈牆自己的零件本來就接在一起

var id := ""
var kind := ""
var nation := "a"
var style := "a"
var snow := false
var rng := RandomNumberGenerator.new()
var lay := {}
var feet: Array = []                      # 佔地：[名稱, 中心, 半寬向量, 半深向量]，檢查重疊用
var _org := Vector2.ZERO                  # 目前模組的原點與轉角
var _deg := 0.0


static func expand(r: Dictionary) -> Dictionary:
	var c := TownCompose.new()
	c._run(r)
	return c.lay


func _run(r: Dictionary) -> void:
	id = r["id"]
	kind = r["kind"]
	nation = r["nation"]
	style = r.get("style", nation)
	snow = TownStyle.S[style].get("snow", false)
	rng.seed = hash(id)
	lay = {"id": id, "name": r["name"], "kind": kind, "nation": nation, "parts": style, "scale": 1.0, "center": Vector2.ZERO, "map": 240, "sun": -40.0,
		"wall_h": r.get("wall_h", st("wall_h")), "recipe": true, "walls": [], "parts_list": [], "fences": [], "trees": [], "paint": [], "places": [], "people": [], "horses": [],
		"forest": {"count": 200, "keep_out": 18.0}, "feet": feet}
	if snow:
		lay["snow"] = true
	for k in ["dirt_tint", "grass_tint"]:
		if TownStyle.S[style].has(k):
			lay[k] = TownStyle.S[style][k]
	for k: String in PASS:          # 色調也可以由配方蓋掉
		if r.has(k):
			lay[k] = r[k].duplicate() if r[k] is Array else r[k]
	if r.get("hill", false):
		lay["hill"] = r["ring"]
	if r.has("ring"):
		lay["ring"] = r["ring"]
		_ground(r)
	for s: Array in r.get("streets", []):
		lay["paint"].append([st("street") if s[0] == "main" else s[0], "line", s[1], s[2]])
	if r.has("ring"):
		_ring(r)
	for b: Dictionary in ([r["bailey"]] if r.has("bailey") else []) + r.get("baileys", []):
		_bailey(b)
	for w: Dictionary in r.get("wards", []):
		_ward(w)
	for s: Array in r.get("scarps", []):
		_scarp(s[0], s[1], s[2] if s.size() > 2 else 0.0, s[3] if s.size() > 3 else 0.0)
	if r.has("moat"):
		_moat(r)
	for w: Dictionary in r.get("waters", []):
		if w.get("ice", false):
			# 冰面底下塗成泥地，草才不會從冰裡長出來（往內縮，岸邊照樣是雪）
			for q in Geometry2D.offset_polygon(PackedVector2Array(w["poly"]), -2.0):
				lay["paint"].append(["dirt", "poly", Array(q)])
			lay["parts_list"].append(["ice", 0.0, 0.0, 0.0, {"poly": w["poly"], "y": -float(w["depth"]) + 0.04}])
	for w: Array in r.get("wall_rows", []):
		var a: Vector2 = r["ring"][w[0]]
		var b: Vector2 = r["ring"][int(w[0]) + 1]
		var n := _inward(a, b)
		var o: Dictionary = (w[2] as Dictionary).duplicate()
		o["ln"] = o.get("ln", a.distance_to(b) - 16.0)
		_org = a.lerp(b, float(o.get("t", 0.5))) + n * float(w[1])
		_deg = _deg_of(n)
		TownModules.add(self, "row", o)
	for m: Array in r["mods"]:
		_org = Vector2(m[1], m[2])
		_deg = float(m[3])
		if not TownModules.has(m[0]):
			push_error("%s：沒有「%s」這個模組" % [id, m[0]])
			continue
		TownModules.add(self, m[0], m[4] if m.size() > 4 else {})
	_org = Vector2.ZERO
	_deg = 0.0
	for t: Array in r.get("trees", []):
		lay["trees"].append(t)
	if r.has("raid"):          # 密林要避開村莊戰的路線，所以先放
		lay["raid"] = (r["raid"] as Dictionary).duplicate(true)
	for w: Array in r.get("woods", []):
		_wood(w)
	if r.has("skin"):                    # 整座城的城牆、塔、城門換一種牆面（B 國荒漠的夯土）
		for q: Array in lay["walls"]:
			q[2]["skin"] = r["skin"]
		for q: Array in lay["parts_list"]:
			if q[0] in ["tower", "gate"]:
				q[4]["skin"] = r["skin"]
	lay["people"].append_array(r.get("people", []))
	lay["places"].append_array(r.get("places", []))
	if r.has("ring"):
		if not (r.get("siege", {}) is bool):
			lay["siege"] = {"faces": [_siege(r)]}
	else:
		lay["spawn"] = r["spawn"]
		lay["face"] = r.get("face", Vector2(0, -1))
		lay["horse"] = (r["spawn"] as Vector2) + Vector2(4, 1)


# ---------------------------------------------------------------------------
# 給模組用的
# ---------------------------------------------------------------------------
func st(key: String) -> Variant:
	return TownStyle.of(style, key, kind)


## 模組座標 → 配方座標
func pt(p: Vector2) -> Vector2:
	return _org + dir(p)


## 只轉方向
func dir(p: Vector2) -> Vector2:
	var a := deg_to_rad(_deg)
	return Vector2(cos(a) * p.x + sin(a) * p.y, -sin(a) * p.x + cos(a) * p.y)


func part(pid: String, x: float, y: float, deg: float, o: Dictionary) -> void:
	var p := pt(Vector2(x, y))
	lay["parts_list"].append([pid, p.x, p.y, _deg + deg, o])


func foot(nm: String, x: float, y: float, w: float, d: float) -> void:
	feet.append([nm, pt(Vector2(x, y)), dir(Vector2(w * 0.5, 0)), dir(Vector2(0, d * 0.5))])


func ground(k: String, pts: Array, v := 1.0) -> void:
	lay["paint"].append([k, "poly", pts.map(func(p: Vector2) -> Vector2: return pt(p)), v])


func fence(k: String, pts: Array) -> void:
	lay["fences"].append([k, pts.map(func(p: Vector2) -> Vector2: return pt(p))])


func tree(x: float, y: float, s: float) -> void:
	var p := pt(Vector2(x, y))
	lay["trees"].append([p.x, p.y, s])


func horse(x: float, y: float, deg: float, set := "") -> void:
	var p := pt(Vector2(x, y))
	lay["horses"].append([p.x, p.y, _deg + deg] if set == "" else [p.x, p.y, _deg + deg, set])


## 地點名稱；同名的兩個改叫「西〇〇」「東〇〇」，免得分不出來
## door：進得去的門（hall／keep／office 大廳、inn 旅店，見 RoomLayouts.doors）
func place(nm: String, x: float, y: float, note: String, door := "") -> void:
	var p := pt(Vector2(x, y))
	for e: Array in lay["places"]:
		if e[0] == nm:
			e[0] = ("西" if float(e[1]) < p.x else "東") + nm
			nm = ("東" if float(e[1]) < p.x else "西") + nm
	lay["places"].append([nm, p.x, p.y, note] + ([door] if door != "" else []))


func person(k: String, pts: Array, face := Vector2.ZERO) -> void:
	var e := [k, pts.map(func(p: Vector2) -> Vector2: return pt(p))]
	if face != Vector2.ZERO:
		e.append(dir(face))
	lay["people"].append(e)


## 該國的旗：B、D、E 用布旗，A、C 用旗桿
func flag() -> String:
	return "banner" if style in ["b", "d", "e"] else "flagpole"


# ---------------------------------------------------------------------------
# 城牆一圈
# ---------------------------------------------------------------------------
func _ground(r: Dictionary) -> void:
	var v: float = r.get("ground", 0.72)
	if v > 0.0:
		lay["paint"].append(["dirt", "poly", (r["ring"] as Array).duplicate(), v])


## 往城內的方向（順時針走，城內在右手邊；y 往下，所以右手邊 = 順時針轉 90 度）
static func _inward(a: Vector2, b: Vector2) -> Vector2:
	var d := (b - a).normalized()
	return Vector2(-d.y, d.x)


## 零件的 +Z 對著方向 n 時要轉幾度
static func _deg_of(n: Vector2) -> float:
	return rad_to_deg(atan2(n.x, n.y))


func _wall_opt() -> Dictionary:
	var o: Dictionary = (st("wall_town") if kind == "城鎮" and st("wall_town") != null else st("wall")).duplicate()
	if style != "d" and style != "e":
		o["t"] = st("t")
	return o


func _ring(r: Dictionary) -> void:
	var ring: Array = r["ring"]
	var n := ring.size()
	var gx: float = r.get("gate", 0.0)
	var fy: float = (ring[0] as Vector2).y
	var gh: float = st("gate_half")
	var towers: Dictionary = r.get("towers", {})
	var bast: Variant = st("bastion")
	# 轉角的塔（E 國的主要轉角是八角角台）
	var trim: Array[float] = []
	for i in n:
		var p: Vector2 = ring[i]
		if towers.has(i) and towers[i] == null:
			trim.append(0.0)
			continue
		if towers.has(i) and (towers[i] as Dictionary).get("part", "") == "watch":
			lay["parts_list"].append(["watch", p.x, p.y, 0, {"n": 3, "r": 2.6, "w": 5.2, "d": 5.2}])
			trim.append(2.2)
			continue
		if bast != null and not (towers.has(i) and (towers[i] as Dictionary).has("r")):
			var a := (ring[posmod(i - 1, n)] as Vector2 - p).normalized()
			var b := (ring[(i + 1) % n] as Vector2 - p).normalized()
			var half := rad_to_deg(absf(a.angle_to(b))) * 0.5
			var br: float = bast
			lay["parts_list"].append(["bastion", p.x, p.y, 0, {"r": br, "h": lay["wall_h"], "open": [_deg_of((a + b).normalized()), half + 12.0], "w": br * 2.0, "d": br * 2.0}])
			trim.append(br * 0.92)
			continue
		var o: Dictionary = (st("tower") as Dictionary).duplicate()
		o.merge(towers.get(i, {}), true)
		var deg := 0.0
		if o.get("shape", "square") == "square" or style in ["b", "d"]:
			var q: Vector2 = ring[(i + 1) % n] if i < n - 1 else ring[i - 1]
			deg = wrapf(_deg_of(_inward(p, q)), -45.0, 45.0)
		lay["parts_list"].append(["tower", p.x, p.y, deg, o])
		trim.append(float(o["r"]) * (0.55 if style in ["b", "d"] else 0.75))
	# 其他三面
	for i in n - 1:
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[i + 1]
		if i in r.get("crags", []):
			_crag_line(a, b, trim[i], trim[i + 1], r.get("crag_h", Vector2(8.5, 11.5)))
			continue
		if i in r.get("open", []):
			continue
		var stops: Array = [[trim[i] / a.distance_to(b), 0.0]]       # [位置, 半寬]：塔與門把牆切開
		for g: Array in r.get("side_gates", []):
			if int(g[0]) == i:
				var p := a.lerp(b, g[1])
				var o: Dictionary = (st("gate") as Dictionary).duplicate()
				var shut: bool = g.size() < 3 or not g[2]
				if shut:
					o["closed"] = true
				o["wall_h"] = lay["wall_h"]
				lay["parts_list"].append(["gate", p.x, p.y, _deg_of(_inward(a, b)), o])
				lay["places"].append([g[3] if g.size() > 3 else "側門", p.x + _inward(a, b).x * 6.0, p.y + _inward(a, b).y * 6.0, "目前關著" if shut else ""])
				stops.append([float(g[1]), gh - 0.6])
		for t: Array in r.get("mid_towers", []):
			if int(t[0]) == i:
				var p := a.lerp(b, t[1])
				var o: Dictionary = (st("tower2") as Dictionary).duplicate()
				lay["parts_list"].append(["tower", p.x, p.y, wrapf(_deg_of(_inward(a, b)), -45.0, 45.0), o])
				stops.append([float(t[1]), float(o["r"]) * 0.7])
		stops.append([1.0 - trim[i + 1] / a.distance_to(b), 0.0])
		stops.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		var ln := a.distance_to(b)
		var up: Array = r.get("stairs", [])
		for j in stops.size() - 1:
			var t0: float = stops[j][0] + stops[j][1] / ln
			var t1: float = stops[j + 1][0] - stops[j + 1][1] / ln
			if (t1 - t0) * ln < 0.8:
				continue
			var o := _wall_opt()
			if not up.is_empty() and int(up[0]) == i and up[1] > t0 and up[1] < t1:
				_stairs(a.lerp(b, t0), a.lerp(b, t1), a.lerp(b, up[1]), o)
			elif style == "e":
				o["rail"] = true
			if i in r.get("wood", []) or r.get("palisade", false):
				o["palisade"] = true
			lay["walls"].append([a.lerp(b, t0), a.lerp(b, t1), o])
	# 正面：由東往西走（城內在右手邊），中間留給城門
	var e := Vector2(ring[n - 1].x - trim[n - 1], fy)
	var w := Vector2(ring[0].x + trim[0], fy)
	for ab: Array in [[e, Vector2(gx + gh - 0.6, fy)], [Vector2(gx - gh + 0.6, fy), w]]:
		var o := _wall_opt()
		if r.get("palisade", false):
			o["palisade"] = true
		lay["walls"].append([ab[0], ab[1], o])
	var g: Dictionary = (st("gate") as Dictionary).duplicate()
	g["wall_h"] = lay["wall_h"]
	lay["parts_list"].append(["gate", gx, fy, 180, g])
	var off := 13.0
	if r.has("moat"):                    # 有護城河：人和馬從橋的外側開始，不要站在河裡
		off = maxf(off, float(r["moat"]["gap"]) + float(r["moat"]["w"]) + 5.0)
	lay["spawn"] = Vector2(gx, fy + off)
	lay["face"] = Vector2(0, -1)
	lay["horse"] = Vector2(gx + 4.0, fy + off + 2.0)
	lay["places"].append(["城門", gx, fy + 7.5, "出口：之後接大地圖"])
	for s: float in [-1.0, 1.0]:
		lay["people"].append(["guard", [Vector2(gx + s * 4.4, fy + 7.6)], Vector2(0, 1)])
	# 城門到地圖邊的路
	var edge := float(lay["map"]) * 0.5
	lay["paint"].append(["dirt", "line", 8.0, [Vector2(gx, fy - 6.0), Vector2(gx, fy + 22.0), Vector2(gx - 8.0, fy + 48.0), Vector2(gx - 14.0, edge + 4.0)]])
	lay["paint"].append(["pave" if st("street") == "pave" else "dirt", "line", 7.0, [Vector2(gx, fy + 5.0), Vector2(gx, fy - 8.0)]])


## 上城牆的樓梯：靠著 a→b 這段牆的城內側，中心在 p
func _stairs(a: Vector2, b: Vector2, p: Vector2, o: Dictionary) -> void:
	const LN := 8.6
	const W := 1.9
	var n := _inward(a, b)
	var d := (b - a).normalized()
	var off := (1.6 if style == "e" else (1.35 if style == "d" else float(o["t"]) * 0.5)) + W * 0.5
	var c := p + n * off
	lay["parts_list"].append(["wall_stairs", c.x, c.y, _deg_of(n), {"ln": LN, "w": W}])
	# 走道內側加欄杆，樓梯頂那裡留缺口
	var top := (p - (a + b) * 0.5).dot(d) + LN * 0.5
	o["rail"] = true
	o["inner"] = 0.0
	o["rail_gap"] = Vector2(top - 1.6, top + 2.3)
	var foot_p := c - d * (LN * 0.5 + 1.0)
	lay["wall_walk"] = [foot_p + n * 2.2, foot_p, c + d * (LN * 0.5 + 0.25), p + d * (LN * 0.5 + 0.25), p - d * 1.5]
	lay["places"].append(["城牆走道", p.x, p.y, ""])


## 這一段不砌牆，靠岩壁擋（稜角岩柱，D 國是圓岩；高低錯開兩排）
func _crag_line(a: Vector2, b: Vector2, ta: float, tb: float, hs: Vector2) -> void:
	var d := (b - a).normalized()
	var p := a + d * ta
	var ln := a.distance_to(b) - ta - tb
	var n := maxi(ceili(ln / 14.0), 1)
	var inw := _inward(a, b)
	for i in n:
		var c := p + d * (i + 0.5) * ln / n
		var o := {"ln": ln / n + 0.8, "h": rng.randf_range(hs.x, hs.y), "stakes": false, "w": ln / n + 0.8, "d": 3.0}
		lay["parts_list"].append(["cliff" if style == "d" else "crag", c.x, c.y, _deg_of(inw), o])
		c -= inw * 3.4
		var o2: Dictionary = o.duplicate()
		o2["h"] = float(o["h"]) + rng.randf_range(2.5, 5.0)
		lay["parts_list"].append(["cliff" if style == "d" else "crag", c.x, c.y, _deg_of(inw), o2])


## 護城河：沿著城牆外側一段一段的水面（轉角互相重疊），加城門前的橋。正面那一段標 "front"，攻城戰換成 SiegeMap 自己的
func _moat(r: Dictionary) -> void:
	var ring: Array = r["ring"]
	var m: Dictionary = r["moat"]
	var w: float = m["w"]
	var gap: float = m["gap"]
	var n := ring.size()
	var fy: float = ring[0].y
	var gx: float = r.get("gate", 0.0)
	var depth: float = m.get("depth", 1.7)
	if not lay.has("waters"):
		lay["waters"] = []
	var far := float(r.get("map", 240)) * 0.5 + 6.0
	var fx := Vector2(ring[0].x - gap - w, ring[n - 1].x + gap + w)
	if m.get("river", false):
		fx = Vector2(-far, far)
	else:
		for i in n - 1:
			var a: Vector2 = ring[i]
			var b: Vector2 = ring[i + 1]
			var out := -_inward(a, b)
			var d := (b - a).normalized() * (gap + w * 0.6)
			lay["waters"].append({"poly": [a - d + out * gap, a - d + out * (gap + w), b + d + out * (gap + w), b + d + out * gap], "depth": depth, "soft": 1.4})
	lay["waters"].append({"poly": [Vector2(fx.x, fy + gap), Vector2(fx.y, fy + gap), Vector2(fx.y, fy + gap + w), Vector2(fx.x, fy + gap + w)], "depth": depth, "soft": 1.4, "front": true})
	lay["parts_list"].append(["bridge", gx, fy + gap + w * 0.5, 90, {"ln": w + 2.4, "w": 5.6, "y": 0.0, "front": true, "arch": m.get("arch", false)}])
	if not m.get("arch", false) and m.get("chains", true):
		lay["parts_list"].append(["chains", gx, fy, 0, {"ln": gap + w * 0.35, "h": 6.0, "front": true}])


## 高台：地形抬高，每條邊放擋土牆（B 國石欄杆）或岩壁（D 國），一條邊開大石階
func _bailey(b: Dictionary) -> void:
	var poly: Array = b["poly"]
	var h: float = b["h"]
	if not lay.has("terraces"):
		lay["terraces"] = []
	lay["terraces"].append([poly, float(b.get("y", 0.0)) + h])
	var retain: String = st("retain")
	var y0: float = b.get("y", 0.0)
	var skip: Array = b.get("open", [])          # 這幾條邊不放擋土牆（緊貼上一層或城牆）
	var sd: Array = b.get("stairs", [-1, 0.0, 0.0])
	for i in poly.size():
		var p: Vector2 = poly[i]
		var q: Vector2 = poly[(i + 1) % poly.size()]
		if i in skip:
			continue
		var out := -_inward(p, q)
		var d := (q - p).normalized()
		var spans := [[0.0, p.distance_to(q)]]
		if int(sd[0]) == i:
			var c: float = float(sd[1]) * p.distance_to(q)
			var hw: float = float(sd[2]) * 0.5 + 0.35
			spans = [[0.0, c - hw], [c + hw, p.distance_to(q)]]
			var at := p + d * c + out * 0.9
			var run := h * 2.6
			lay["parts_list"].append(["stairs", at.x, at.y, _deg_of(out), {"w": sd[2], "h": h, "run": run, "y": y0, "stone": true}])
			feet.append(["大石階", at + out * run * 0.5, d * float(sd[2]) * 0.5, out * run * 0.5])
			lay["paint"].append([st("street"), "line", sd[2], [p + d * c - out * 5.0, at]])
		for s: Array in spans:
			var ln: float = s[1] - s[0]
			if ln > 0.4:
				var m: Vector2 = p + d * (s[0] + ln * 0.5) + out * 0.9
				lay["parts_list"].append([retain, m.x, m.y, _deg_of(out), {"ln": ln, "h": h, "y": y0, "w": ln, "d": 1.6}])


## 另一圈牆：轉角放塔、開幾座門（開著的走得過去）
func _ward(w: Dictionary) -> void:
	var pts: Array = w["pts"]
	var n := pts.size()
	var loop: bool = w.get("loop", false)
	var h: float = w.get("h", lay["wall_h"])
	var towers: Dictionary = w.get("towers", {})
	var trim: Array[float] = []
	for i in n:
		if towers.get(i, 0) == null:
			trim.append(0.0)
			continue
		var o: Dictionary = (st("tower2") as Dictionary).duplicate()
		o["h"] = maxf(float(o["h"]) + h - float(lay["wall_h"]), h + 1.6)
		o.merge(towers.get(i, {}), true)
		var j := i if i < n - 1 or loop else i - 1
		var p: Vector2 = pts[i]
		lay["parts_list"].append(["tower", p.x, p.y, wrapf(_deg_of(_inward(pts[j], pts[(j + 1) % n])), -45.0, 45.0), o])
		feet.append(["塔", p, Vector2(float(o["r"]), 0), Vector2(0, float(o["r"]))])
		trim.append(float(o["r"]) * 0.7)
	for i in (n if loop else n - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		var ln := a.distance_to(b)
		var inw := _inward(a, b)
		var stops: Array = [[trim[i] / ln, 0.0]]
		for g: Array in w.get("gates", []):
			if int(g[0]) != i:
				continue
			var p := a.lerp(b, g[1])
			var o: Dictionary = (st("gate") as Dictionary).duplicate()
			o["wall_h"] = h
			o["h"] = maxf(float(o["h"]) + h - float(lay["wall_h"]), h + 1.4)
			if g.size() > 2 and g[2]:
				o["closed"] = true
			lay["parts_list"].append(["gate", p.x, p.y, _deg_of(-inw), o])
			feet.append(["內門", p, (b - a).normalized() * float(st("gate_half")), inw * 2.0])
			lay["places"].append([g[3] if g.size() > 3 else "內城門", p.x - inw.x * 5.5, p.y - inw.y * 5.5, "目前關著" if o.has("closed") else ""])
			lay["paint"].append([st("street"), "line", 5.0, [p - inw * 6.0, p + inw * 6.0]])
			stops.append([float(g[1]), float(st("gate_half")) - 0.6])
		stops.append([1.0 - trim[(i + 1) % n] / ln, 0.0])
		stops.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		for j in stops.size() - 1:
			var t0: float = stops[j][0] + stops[j][1] / ln
			var t1: float = stops[j + 1][0] - stops[j + 1][1] / ln
			if (t1 - t0) * ln < 0.8:
				continue
			var o := _wall_opt()
			o["h"] = h
			if w.get("wood", false):
				o["palisade"] = true
			if w.get("climb", false):
				# 沿山往上：切成短段，一階一階往上（高度由 TownBuilder 看地形決定）
				o["climb"] = true
				var m := maxi(roundi((t1 - t0) * ln / 5.0), 1)
				for q in m:
					lay["walls"].append([a.lerp(b, lerpf(t0, t1, float(q) / m)), a.lerp(b, lerpf(t0, t1, float(q + 1) / m)), o])
				continue
			lay["walls"].append([a.lerp(b, t0), a.lerp(b, t1), o])
			feet.append(["內牆", a.lerp(b, (t0 + t1) * 0.5), (b - a) * (t1 - t0) * 0.5, inw * 1.5])


## 密林：格子上隨機錯開種樹，避開建築佔地與路
func _wood(poly: Array) -> void:
	const STEP := 6.6
	var box := Rect2(poly[0], Vector2.ZERO)
	for p: Vector2 in poly:
		box = box.expand(p)
	# 村莊戰：攻方集結的空地、進村的路線、守軍的位置不種樹
	var keep: Array = []                 # [點, 離這條線幾公尺內]
	for ln: Dictionary in (lay["raid"]["lanes"] + [lay["raid"]["cav_lane"]] if lay.has("raid") else []):
		keep.append([[ln["from"], ln["from"]], 17.0])
		keep.append([[ln["from"]] + ln["to"], 6.0])
	for k: String in (["foot", "arc", "cav"] if lay.has("raid") else []):
		for q: Array in lay["raid"][k]:
			keep.append([[q[0], q[0]], 7.0])
	var y := box.position.y
	while y < box.end.y:
		var x := box.position.x
		while x < box.end.x:
			var p := Vector2(x + rng.randf_range(-2.4, 2.4), y + rng.randf_range(-2.4, 2.4))
			x += STEP
			if not Geometry2D.is_point_in_polygon(p, PackedVector2Array(poly)):
				continue
			var spot := ["樹", p, Vector2(2.0, 0), Vector2(0, 2.0)]
			if feet.any(func(f: Array) -> bool: return _overlap(f, spot, 0.0)):
				continue
			if (lay["paint"] as Array).any(func(e: Array) -> bool: return e[1] == "line" and _near_line(p, e[3], float(e[2]) * 0.5 + 1.6)):
				continue
			if keep.any(func(e: Array) -> bool: return _near_line(p, e[0], e[1])):
				continue
			lay["trees"].append([p.x, p.y, rng.randf_range(0.95, 1.4)])
		y += STEP


static func _near_line(p: Vector2, pts: Array, r: float) -> bool:
	for i in pts.size() - 1:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])) < r:
			return true
	return false


## 懸崖邊緣：崖面朝外、往下 h 公尺，頂上一排矮石與木欄
func _scarp(pts: Array, h: float, top: float, shift: float) -> void:
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var out := -_inward(a, b)
		var n := maxi(ceili(a.distance_to(b) / 12.0), 1)
		for j in n:
			var c := a.lerp(b, (j + 0.5) / n) + out * shift
			var ln := a.distance_to(b) / n
			lay["parts_list"].append(["cliff", c.x, c.y, _deg_of(out), {"ln": ln + 0.8 + shift * 0.8, "h": h, "y": top - h, "stakes": false, "w": ln + 0.8, "d": 2.4, "edge": true}])
			lay["parts_list"].append(["cliff", c.x + out.x * 2.2, c.y + out.y * 2.2, _deg_of(out), {"ln": ln + 0.8, "h": h * rng.randf_range(0.45, 0.7), "y": top - h, "stakes": false, "w": ln + 0.8, "d": 2.4}])


# ---------------------------------------------------------------------------
# 攻城面：依正面牆的長度、城門位置與牆高算
# ---------------------------------------------------------------------------
func _siege(r: Dictionary) -> Dictionary:
	var ring: Array = r["ring"]
	var gx: float = r.get("gate", 0.0)
	var fy: float = ring[0].y
	var wh: float = lay["wall_h"]
	var ends := [float(ring[0].x) - gx, float(ring[ring.size() - 1].x) - gx]      # 正面牆兩端離城門多遠（角塔中心）
	var bast: Variant = st("bastion")
	var tr: float = bast if bast != null else st("tower")["r"]
	var lo: float = ends[0] + tr * 0.9
	var hi: float = ends[1] - tr * 0.9
	var f := {"plan_gate": Vector2(gx, fy + float(st("t")) * 0.5), "plan_out": Vector2(0, 1), "wall_style": "b_red" if style == "b" and r["kind"] == "城鎮" else style,
		"wall_h": wh, "wall_ends": Vector2(lo, hi), "end_towers": [], "ladder_run": wh * 0.52, "tower_h": 2.8, "keep": false,
		"gate_tunnel_h": minf(4.9, wh - 1.4)}
	# 雲梯：分給左右兩段（依長度），每段平均排開
	const NEAR := 13.0                    # 離城門中線至少這麼遠（塔樓樓梯口外）
	var n: int = r.get("ladders", 3)
	var left := maxf(-lo - NEAR - 3.0, 0.0)
	var right := maxf(hi - NEAR - 3.0, 0.0)
	var nl := clampi(roundi(n * left / maxf(left + right, 0.1)), 0 if left < 1.0 else mini(1, n - 1), n)
	var ladders: Array = []
	for i in nl:
		ladders.append(snappedf(-NEAR - left * (nl - i - 0.5) / nl, 0.1))
	for i in n - nl:
		ladders.append(snappedf(NEAR + right * (i + 0.5) / (n - nl), 0.1))
	f["ladder_z"] = ladders
	# 坡道：左右各一條，貼著城門樓梯外側；太短的那邊不放
	var ramps: Array = []
	if left > 2.0:
		ramps.append(-13.5)
	if right > 2.0:
		ramps.append(13.5)
	f["ramp_z"] = ramps
	# 弓兵：城門、兩塔，再來是雲梯旁邊的牆段
	var arch: Array = ["gate", "tower-", "tower+"]
	for z: float in ladders:
		for s: float in [-4.5, 4.5]:
			if z + s > lo + 2.0 and z + s < hi - 2.0 and absf(z + s) > 12.0:
				arch.append(z + s)
	f["def_archers"] = arch
	var yd: float = r.get("yard", 34.0)
	f["inner_x"] = 8.0 + yd * 0.75
	f["inner_half"] = 13.0
	f["reserve_x"] = 24.0
	f["reserve_z"] = [-9.0, 0.0, 9.0]
	f["yard"] = [Vector2(yd - 4.0, -5), Vector2(yd - 4.0, 5), Vector2(yd - 1.0, -11), Vector2(yd - 1.0, 11), Vector2(yd + 2.0, -5), Vector2(yd + 2.0, 5)]
	f["def_player"] = Vector2(10.0, -14.0 if left > 2.0 else 14.0)
	f["def_horse"] = Vector2(26.0, -6.0)
	f["clear"] = [Rect2(11.0, -18.0, yd - 1.0, 36.0)]
	var az: Array = []
	for z in [-37.0, -25.0, -13.0, -6.0, 6.0, 13.0, 25.0, 37.0, -45.0, 45.0]:
		az.append(clampf(z, lo - 8.0, hi + 8.0))
	f["att_archer_z"] = az
	# 城兩側的岩脊：從城最寬的地方往外、往前彎，擋住繞到城後的路
	var half := float(lay["map"]) * 0.5 + 2.0
	var far := {-1.0: Vector2(INF, 0), 1.0: Vector2(-INF, 0)}
	for p: Vector2 in ring:
		if p.x < far[-1.0].x:
			far[-1.0] = p
		if p.x > far[1.0].x:
			far[1.0] = p
	var fl: Array = []
	for s: float in [-1.0, 1.0]:
		if s in r.get("no_flank", []):
			continue
		var q: Vector2 = far[s]
		var x := 8.0 + fy - q.y                    # 配方座標 → 攻城座標：x = 8 +（正面牆 y − y）、z = x − 城門
		var z := q.x - gx + s * (tr + 2.0)
		fl.append([Vector2(x, z), Vector2(minf(x, 14.0), z + s * 18.0), Vector2(minf(x, 14.0), s * half + 0.0 if absf(z) + 20.0 < half else z + s * 24.0)])
	f["flanks"] = fl
	if r.has("moat"):
		f["moat"] = {"x": Vector2(8.0 - float(r["moat"]["gap"]) - float(r["moat"]["w"]), 8.0 - float(r["moat"]["gap"]))}
	if r.has("skin"):
		f["wall_style"] = "%s_%s" % [style, r["skin"]]
	if TownStyle.S[nation].has("gate_hp"):      # E 國的城門比較厚
		f["gate_hp"] = TownStyle.S[nation]["gate_hp"]
	f.merge(r.get("siege", {}), true)
	return f


# ---------------------------------------------------------------------------
# 檢查
# ---------------------------------------------------------------------------
## 展開後的格局有沒有房子疊在一起、伸出城牆、擋住城門內的空地；空的 = 沒問題
static func problems(l: Dictionary, r: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var fs: Array = l["feet"]
	for i in fs.size():
		for j in range(i + 1, fs.size()):
			if (fs[i][0] in WARD and fs[j][0] in WARD) or (fs[i][0] == "岩壁" and fs[j][0] == "岩壁"):
				continue
			if _overlap(fs[i], fs[j], 0.25):
				out.append("%s（%.0f, %.0f）和 %s（%.0f, %.0f）疊在一起" % [fs[i][0], fs[i][1].x, fs[i][1].y, fs[j][0], fs[j][1].x, fs[j][1].y])
	if r.has("ring"):
		var poly := PackedVector2Array(r["ring"])
		var gx: float = r.get("gate", 0.0)
		var fy: float = poly[0].y
		var yd: float = r.get("yard", 34.0)
		var yard := ["城門內空地", Vector2(gx, fy - yd * 0.5), Vector2(13.0, 0), Vector2(0, yd * 0.5)]
		for f: Array in fs:
			var inside := 0
			for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var p: Vector2 = f[1] + f[2] * s.x + f[3] * s.y
				var near := 0
				for i in poly.size():
					if _edge_dist(p, poly, i) < _edge_dist(p, poly, near):
						near = i
				if near in r.get("open", []):
					inside += 1                    # 這一面沒有牆（水邊、懸崖），伸出去沒關係
				elif Geometry2D.is_point_in_polygon(p, poly):
					inside += 1
					for i in poly.size():
						if p.distance_to(Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])) < 1.6 and not f[0] in ["岩壁", "內牆", "礦坑"]:
							out.append("%s（%.0f, %.0f）插進城牆" % [f[0], f[1].x, f[1].y])
							break
			if inside > 0 and inside < 4 and f[0] != "礦坑":
				out.append("%s（%.0f, %.0f）跨在城牆上" % [f[0], f[1].x, f[1].y])
			if l.has("siege") and _overlap(f, yard, 0.0):
				out.append("%s（%.0f, %.0f）擋在城門內的空地" % [f[0], f[1].x, f[1].y])
	return out


static func _edge_dist(p: Vector2, poly: PackedVector2Array, i: int) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()]))


## 兩個（可能轉過的）矩形有沒有重疊超過 eps 公尺
static func _overlap(a: Array, b: Array, eps: float) -> bool:
	for ax: Vector2 in [a[2], a[3], b[2], b[3]]:
		var u := ax.normalized()
		var ra := absf((a[2] as Vector2).dot(u)) + absf((a[3] as Vector2).dot(u))
		var rb := absf((b[2] as Vector2).dot(u)) + absf((b[3] as Vector2).dot(u))
		if absf((a[1] as Vector2 - b[1] as Vector2).dot(u)) > ra + rb - eps:
			return false
	return true
