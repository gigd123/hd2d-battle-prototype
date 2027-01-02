class_name WearSet
extends BakedSpriteSet
## 換裝的外觀（2026-12-31）：玩家、夥伴身上穿什麼就看到什麼。圖在 art/hd/wear，一件一個圖層（零件見 tools/sprite_baker/wear_rigs.gd）。
## 一套穿著 = 一個名字，寫法 "look_wear~武器從哪一套拿~圖層+圖層…"，例如 look_wear~player~face_player+body_a_plate+helm_a_helmet。
## 用這個名字向 BakedSpriteSet.get_set 要圖，就會把臉、身體、頭盔合成一個 body 圖層，盾與武器用指定那一套的；
## 其他程式（SoldierArt、Horse、TownFolk、BattlePreload）把它當成一般的一套圖，不用知道有換裝。

const ART := "wear"
const NATIONS := ["a", "b", "c", "d", "e"]
## 那一國沒有這件時，畫哪一件（由像到不像）
const LIKE := {
	"leather_cap": ["helmet"], "light_helm": ["helmet"], "helmet": ["great_helm"], "great_helm": ["steel_great_helm", "helmet"], "steel_great_helm": ["great_helm", "helmet"],
	"gambeson": ["mail"], "mail": ["steel_mail", "gambeson"], "brigandine": ["plate", "mail"], "plate": ["brigandine", "steel_plate"],
	"heavy_plate": ["plate"], "steel_heavy_plate": ["heavy_plate"], "gale_plate": ["plate"], "ironrock_plate": ["plate"], "lynx_plate": ["plate"], "noble_scale": ["brigandine"],
	"hongyi_foot": ["brigandine"], "hongyi_cav": ["brigandine"], "bear_mail": ["mail"], "berserker_mail": ["mail"], "snow_coat": ["gambeson"],
	"steel_mail": ["mail"], "light_mail": ["mail"], "light_rider": ["mail"], "cloth": ["none"], "cloth_cap": ["hood", "leather_cap"], "thin_cap": ["leather_cap"],
	"felt_cap": ["leather_cap"], "felt_robe": ["none"], "turban": ["leather_cap"], "sand_cloth": ["leather_cap"], "sand_robe": ["none"], "sand_tunic": ["none"], "sand_rider": ["none"], "forest_hood": ["leather_cap"], "hide_cap": ["leather_cap"], "forest_coat": ["none"], "hunter_vest": ["none"], "forest_rider": ["none"], "knit_cap": ["leather_cap"], "flap_cap": ["leather_cap"], "felt_hat": ["leather_cap"], "hill_tunic": ["none"], "hill_hunter": ["none"], "hill_scout": ["none"],      # 蠻族的還沒有玩家穿的圖，先畫便服
	"squire_coat": ["mail"], "breast_mail": ["mail"], "plate_tabard": ["mail"], "fur_scale": ["mail"], "heavy_pelt": ["mail"], "guard_mail": ["plate"], "royal_guard": ["plate"], "light_scale": ["mail"], "breast_jack": ["steel_mail"], "xbow_plate": ["mail"], "royal_xbow": ["steel_mail"], "red_tunic": ["gambeson"], "long_mail": ["mail"], "cav_mail": ["mail"], "rider_mail": ["mail"], "rider_scale": ["mail"], "scout": ["snow_coat"], "ranger": ["gambeson"], "thick_hood": ["leather_cap"], "sheepskin": ["gambeson"], "quilted_coat": ["gambeson"], "hide_chest": ["gambeson"], "royal_archer": ["gambeson"], "heavy_xbow": ["mail"], "elite_xbow": ["mail"], "light_steel_mail": ["steel_mail"], "half_plate": ["steel_mail"], "wolf": ["gambeson"], "maiden_armor": ["mail"], "steel_plate": ["plate", "brigandine"],
	"shanwen": ["mail"], "elite_shanwen": ["brigandine"], "buren": ["mail"], "elite_buren": ["brigandine"], "modao": ["mail"], "elite_modao": ["mail"], "mirror": ["brigandine"],
}
## 這些外型的武器照自己的披風、體型烘的，換了身體盔甲就對不上，改拿同國沒有披風的那一套（沒有的武器用通用的）
const WEAPONS_FROM := {"b_elite_dao": "b_heavy_dao", "b_hongyi_rider": "b_armored_cav", "f_iron_horn": "f_heavy_cav",
	"v_d_eskil": "d_berserker", "z_b_pengjichu": "z_b_pengjichu_wear", "s_maiden_axe": "d_heavy_sword"}

var _src: BakedSpriteSet                   # 盾與武器
var _wear: BakedSpriteSet
var _parts: PackedStringArray = []         # 由後往前


static func make(name: String) -> BakedSpriteSet:
	var w := BakedSpriteSet.get_set(ART, true)
	var src := BakedSpriteSet.get_set(name.get_slice("~", 1), true)
	if w == null or src == null or src.rows != w.rows:
		return null
	var s := WearSet.new()
	s.hd = true
	s._wear = w
	s._src = src
	s._parts = name.get_slice("~", 2).split("+")
	s.set_name = name
	s.dir = name
	s.frame_size = w.frame_size
	s.pixel_size = w.pixel_size
	s.origin = w.origin
	s.rows = w.rows
	s.page_rows = w.rows
	s.vframes = w.rows
	s.actions = w.actions
	s.anchors = w.anchors
	for l in ["body"] + src.layer_order.filter(func(l): return l != "body"):
		s.layers[l] = {"name": l}
		s.layer_order.append(l)
	for l in s._parts:
		if not w.has_layer(l):
			push_warning("換裝：沒有這個圖層 " + l)
			return null
	return s


# ---------------------------------------------------------------------------
# 穿著 → 名字
# ---------------------------------------------------------------------------
## 盔甲物品（WorldLoot 的 id，"armor:mail:b"）是哪一國的樣子。沒有寫的（舊存檔、部落的）畫瓦爾德馬克的
static func style(item: String) -> String:
	var n := item.get_slice(":", 2)
	return n if n in NATIONS else "a"


## 一件盔甲用哪個圖層；kind = "body"、"helm"
static func layer_of(kind: String, item: String) -> String:
	var nation := style(item)
	var armor := item.get_slice(":", 1)
	var w := BakedSpriteSet.get_set(ART, true)
	var own := item.get_slice(":", 3)
	if ArmorStyles.has(nation, own):
		var l := ArmorStyles.layer(kind, nation, own)
		if w == null or w.has_layer(l):
			return l
	for id in [armor] + LIKE.get(armor, []):
		var l := "%s_%s_%s" % [kind, nation, id]
		if w == null or w.has_layer(l):
			return l
	return "%s_a_%s" % [kind, armor]


## who 誰的臉；body、head 物品 id（"" = 沒穿）；home 沒穿盔甲時穿哪一國的便服；weapons 盾與武器從哪一套拿
## bare 不畫頭盔（城裡）；quiver 掛箭袋。own_body、own_head 名將沒換掉的那一件
static func name_of(who: String, body: String, head: String, home: String, weapons: String, bare := false, quiver := false, own_body := false, own_head := false) -> String:
	var w := BakedSpriteSet.get_set(ART, true)
	var out: Array[String] = ["face_" + who]
	if own_body:
		out.append("body_own_" + who)
	else:
		out.append(layer_of("body", body) if body != "" else "body_%s_none" % (home if home in NATIONS else "a"))
	if bare or (head == "" and not own_head):
		out.append("hair_" + who)
	else:
		var h := "helm_own_" + who if own_head else layer_of("helm", head)
		if h == "helm_d_headband":      # 頭帶綁在頭髮外面，頭髮照畫
			out.append("hair_" + who)
		out.append(h)
	if w != null and w.has_layer("tail_" + who):
		out.append("tail_" + who)
	if quiver:
		out.append("quiver")
	return WEAR + weapons + "~" + "+".join(out)


# ---------------------------------------------------------------------------
# 圖：body 是合成的，其他圖層直接用來源那一套
# ---------------------------------------------------------------------------
func hd_cells(layer: String) -> Array:
	if layer != "body":
		return _src.hd_cells(layer)
	if not _cells.has(layer):
		_cells[layer] = _pack()
	return _cells[layer]


func hd_atlas(layer: String) -> HdAtlas:
	return super(layer) if layer == "body" else _src.hd_atlas(layer)


func hd_image(layer: String, normal := false) -> Image:
	if layer != "body":
		return _src.hd_image(layer, normal)
	var key := "body_n.png" if normal else "body.png"
	if not _img_cache.has(key):
		_img_cache[key] = _merge(normal, func(l: String, n: bool) -> Image: return _wear.hd_image(l, n))
	return _img_cache[key]


func drop_hd_image(layer: String) -> void:
	if layer == "body":
		super(layer)
	else:
		_src.drop_hd_image(layer)


## 工作執行緒會呼叫：每件的圖各自解開再疊，不碰快取
func decode_hd(layer: String, normal: bool) -> Image:
	return _merge(normal, _wear.decode_hd) if layer == "body" else _src.decode_hd(layer, normal)


func release_layer(layer: String) -> void:
	if layer != "body":
		_src.release_layer(layer)


## 每格把各件的範圍聯集起來，高的先放，一排一排排緊（同 HdAtlas.compose）
func _pack() -> Array:
	var bounds: Array[Rect2i] = []
	bounds.resize(rows * 8)
	for l in _parts:
		var cells := _wear.hd_cells(l)
		for i in cells.size():
			var c: Array = cells[i]
			if not c.is_empty():
				var r := Rect2i(int(c[4]), int(c[5]), int(c[2]), int(c[3]))
				bounds[i] = bounds[i].merge(r) if bounds[i].has_area() else r
	# 夥伴的臉沒有烘玩家才有的動作：那幾格整格不要，不然會看到沒有頭的身體
	var face := _wear.hd_cells(_parts[0])
	var order := range(bounds.size()).filter(func(i): return bounds[i].has_area() and not (face[i] as Array).is_empty())
	order.sort_custom(func(p, q): return bounds[p].size.y > bounds[q].size.y)
	var out: Array = []
	out.resize(bounds.size())
	out.fill([])
	var x := 0
	var y := 0
	var row_h := 0
	for i: int in order:
		var s := bounds[i].size
		if x + s.x > HdAtlas.WIDTH:
			x = 0
			y += row_h + 1
			row_h = 0
		row_h = maxi(row_h, s.y)
		out[i] = [x, y, s.x, s.y, bounds[i].position.x, bounds[i].position.y]
		x += s.x + 1
	return out


## read(圖層, 要不要法線) → Image。透明度 191 = 陣營色，不能混色，整個像素照搬；有一件解不開就回傳 null
func _merge(normal: bool, read: Callable) -> Image:
	var cells := hd_cells("body")
	var h := 1
	for c: Array in cells:
		if not c.is_empty():
			h = maxi(h, int(c[1]) + int(c[3]))
	var out: Image = null
	for l in _parts:
		var mask: Image = read.call(l, false)
		var img: Image = read.call(l, true) if normal else mask
		if mask == null or img == null:
			return null
		if out == null:
			out = Image.create_empty(HdAtlas.WIDTH, h, false, img.get_format())
		var from := _wear.hd_cells(l)
		for i in from.size():
			var c: Array = from[i]
			var to: Array = cells[i]
			if not c.is_empty() and not to.is_empty():
				out.blit_rect_mask(img, mask, Rect2i(int(c[0]), int(c[1]), int(c[2]), int(c[3])),
					Vector2i(int(to[0]) + int(c[4]) - int(to[4]), int(to[1]) + int(c[5]) - int(to[5])))
	return out
