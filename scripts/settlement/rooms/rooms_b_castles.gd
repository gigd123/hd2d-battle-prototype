class_name RoomsBCastles
extends RefCounted
## B 國城堡大廳：五個模板（邊關、山堡、水寨、行宮、方堂），十二座城堡用 VARY 換屏風、擺設，表現城主的性格與當地。
## 欄位說明在 rooms_b.gd、room_layouts.gd 檔頭。模板兩側刻意留空位：VARY 的東西擺那裡。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)
const CARPET := Color(0.34, 0.08, 0.07)

const PLANS := {
	# 邊關：灰磚，柱列、兵器架；空位在兩側牆邊 (±7.4, −1～5)、門內兩角 (±7, 8)
	"b_fort": {
		"name": "東方王朝・邊關軍府", "nation": "b", "kind": "hall", "style": "fort", "w": 17.0, "d": 19.0, "h": 6.4, "door": "red_door", "door_scale": 1.35, "bright": 1.45,
		"floor": [L.ASHLAR, Color(0.42, 0.44, 0.46)], "dais_floor": [L.ASHLAR, Color(0.52, 0.53, 0.54)], "dais": [[-5.6, 5.6, -9.5, -4.8, 0.6, -2.4, 2.4, 1.4]],
		"blank": {"n": [-1]}, "sym_wall": [["banner", "n", 4.6, {"y": 5.0, "w": 1.2, "ln": 2.6}], ["banner", "s", 5.0, {"y": 5.0, "w": 1.2, "ln": 2.6}]],
		"parts_list": [["frame", 0, 0, 0, {"tone": "fort", "x": [4.8], "z": [-5.6, -0.6, 4.4], "w": 8.5, "d": 9.5, "h": 6.4}], ["screen", 0, -8.8, 0, {"n": 5, "pw": 0.95, "ph": 2.1, "theme": "pass"}], ["throne", 0, -7.5, 0, {"big": false}], ["table", 0, -5.8, 0, {"ln": 2.0, "w": 0.8, "h": 0.62, "bench": false, "set": "map"}], ["rug", 0, 3.0, 0, {"w": 2.2, "d": 9.6, "c": CARPET}]],
		"sym": [["basin", 3.4, -3.6, 0, {"light": true}], ["weapons", 4.4, -8.0, 0, {"ln": 1.9}], ["floorlamp", 2.6, -8.2, 0, {"light": true}], ["seat", 3.3, 0.2, -90], ["seat", 3.3, 2.4, -90, {"set": "books"}], ["floorlamp", 4.8, 2.0, 0, {"light": true, "range": 8.0}]],
		"places": [["主座", 0, -4.0, "任務、外交之後開放"], ["軍議席", 2.4, 1.2, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -6.7), "steward_at": Vector2(-2.2, -5.8),
		"people": [["guard", [Vector2(-2.9, -2.9)], S], ["guard", [Vector2(2.9, -2.9)], S], ["swordsman", [Vector2(3.9, 1.3)], W], ["guard", [Vector2(-2.0, 8.4)], N], ["guard", [Vector2(2.0, 8.4)], N]],
	},
	# 山堡：窄而深，石壁擠進廳裡，沒有柱列；空位 (±4.6, −1～6)
	"b_rock": {
		"name": "東方王朝・山堡石廳", "nation": "b", "kind": "hall", "style": "rock", "w": 13.0, "d": 19.0, "h": 6.0, "door": "red_door", "door_scale": 1.3, "bright": 1.45,
		"floor": [L.SLAB, Color(0.92, 0.89, 0.86)], "dais_floor": [L.SLAB, Color(0.78, 0.74, 0.70)], "dais": [[-4.6, 4.6, -9.5, -5.0, 1.0, -2.0, 2.0, 1.9]],
		"blank": {"n": [-1], "e": [0, 4], "w": [0, 4]}, "sym_wall": [["crag", "n", 5.0, {"w": 2.8, "h": 5.4}], ["crag", "e", -7.0, {"w": 3.4, "h": 5.0}], ["crag", "e", 8.0, {"w": 2.0, "h": 3.4}]],
		"parts_list": [["screen", 0, -8.8, 0, {"n": 5, "pw": 0.9, "ph": 2.0, "theme": "mountain"}], ["throne", 0, -7.4, 0, {"big": false}], ["rug", 0, 3.0, 0, {"w": 2.0, "d": 10.0, "c": CARPET}]],
		"sym": [["floorlamp", 2.4, -8.2, 0, {"light": true}], ["rail", 3.3, -5.15, 0, {"ln": 2.4, "tone": "rock"}], ["basin", 3.3, -3.4, 0, {"light": true}], ["seat", 2.8, 0.0, -90], ["seat", 2.8, 2.4, -90], ["floorlamp", 5.4, 3.6, 0, {"light": true, "range": 8.0}]],
		"places": [["主座", 0, -4.2, "任務、外交之後開放"], ["客席", 2.0, 1.2, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -6.5), "steward_at": Vector2(-1.9, -6.2),
		"people": [["guard", [Vector2(-2.5, -4.0)], S], ["guard", [Vector2(2.5, -4.0)], S], ["guard", [Vector2(-1.9, 8.2)], N], ["guard", [Vector2(1.9, 8.2)], N]],
	},
	# 水寨：木地板，兩側貼牆是水渠（廳蓋在水上）；空位 (±5.4, −1～6) 柱與水之間
	"b_water": {
		"name": "東方王朝・水寨議事廳", "nation": "b", "kind": "hall", "style": "court", "w": 19.0, "d": 18.0, "h": 6.6, "door": "red_door", "door_scale": 1.35, "bright": 1.4,
		"floor": [L.PLANK, Color(0.60, 0.48, 0.41)], "dais_floor": [L.PLANK, Color(0.72, 0.56, 0.47)], "dais": [[-5.0, 5.0, -9.0, -4.6, 0.6, -2.2, 2.2, 1.4]],
		"blank": {"n": [-1]}, "sym_wall": [["oars", "n", 6.8, {"y": 3.0}]],
		"parts_list": [["frame", 0, 0, 0, {"x": [4.6], "z": [-5.4, -0.6, 4.2], "w": 9.5, "d": 9.0, "h": 6.6}], ["screen", 0, -8.3, 0, {"n": 6, "pw": 0.9, "ph": 2.1, "theme": "sea"}], ["throne", 0, -7.0, 0, {"big": false}], ["rug", 0, 3.0, 0, {"w": 2.2, "d": 9.0, "c": Color(0.11, 0.21, 0.27)}]],
		"sym": [["channel", 8.2, 0.6, 90, {"ln": 16.0, "w": 1.9, "ends": false, "lotus": false}], ["rail", 7.0, 0.6, 90, {"ln": 15.0}], ["floorlamp", 2.8, -7.8, 0, {"light": true}], ["basin", 3.4, -3.4, 0, {"light": true}], ["seat", 3.2, 0.2, -90], ["seat", 3.2, 2.4, -90, {"set": "books"}], ["floorlamp", 5.6, 1.8, 0, {"light": true, "range": 8.0}]],
		"places": [["主座", 0, -3.8, "任務、外交之後開放"], ["水軍席", 2.2, 1.2, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -6.1), "steward_at": Vector2(-2.1, -5.4),
		"people": [["guard", [Vector2(-2.8, -2.6)], S], ["guard", [Vector2(2.8, -2.6)], S], ["archer", [Vector2(-3.8, 1.3)], E], ["guard", [Vector2(-2.0, 7.8)], N], ["guard", [Vector2(2.0, 7.8)], N]],
	},
	# 行宮：明亮、有花木和水池，沒有兵器；空位 (±7.6, −4)、門內兩角
	"b_garden": {
		"name": "東方王朝・行宮別殿", "nation": "b", "kind": "hall", "style": "court", "w": 20.0, "d": 20.0, "h": 6.8, "door": "red_door", "door_scale": 1.4, "bright": 1.5,
		"floor": [L.ASHLAR, Color(0.52, 0.54, 0.52)], "dais_floor": [L.ASHLAR, Color(0.66, 0.66, 0.62)], "dais": [[-5.4, 5.4, -10.0, -5.0, 0.8, -2.4, 2.4, 1.7]],
		"blank": {"n": [2, 3, 1]}, "on_wall": [["swag", "n", 0.0, {"w": 7.0, "y": 5.1, "n": 4, "ln": 3.4, "c": Color(0.40, 0.30, 0.14)}]], "sym_wall": [["hang", "n", 5.2, {"id": "scroll1", "y": 3.0, "s": 1.9}]],
		"parts_list": [["frame", 0, 0, 0, {"x": [4.8], "z": [-5.6, -0.6, 4.4], "w": 10.0, "d": 10.0, "h": 6.8}], ["screen", 0, -9.2, 0, {"n": 7, "pw": 0.88, "ph": 2.2, "theme": "pine"}], ["throne", 0, -7.8, 0], ["rug", 0, 3.4, 0, {"w": 2.4, "d": 10.4, "c": Color(0.30, 0.20, 0.09)}]],
		"sym": [["channel", 7.6, 2.0, 90, {"ln": 6.4, "w": 2.2}], ["floorlamp", 2.6, -8.6, 0, {"light": true}], ["vase", 3.8, -9.0, 0], ["rail", 3.9, -5.15, 0, {"ln": 2.8}], ["seat", 3.2, -0.4, -90], ["seat", 3.2, 1.8, -90], ["censer", 3.4, -3.6, 0], ["floorlamp", 5.8, -1.8, 0, {"light": true, "range": 8.0}], ["floorlamp", 5.8, 6.4, 0, {"light": true, "range": 8.0}], ["pine", 9.2, 7.6, 0], ["pine", 9.2, -2.6, 0]],
		"places": [["主座", 0, -4.0, "任務、外交之後開放"], ["荷池", 5.8, 2.6, ""], ["客席", 2.2, 0.8, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -6.8), "steward_at": Vector2(-2.2, -6.0),
		"people": [["guard", [Vector2(-2.6, -2.9)], S], ["guard", [Vector2(2.6, -2.9)], S], ["folk", [Vector2(-5.8, 7.4), Vector2(-5.8, -2.6)]], ["folk", [Vector2(3.9, 0.7)], W], ["guard", [Vector2(-2.0, 8.8)], N], ["guard", [Vector2(2.0, 8.8)], N]],
	},
	# 方堂：正方的廳，四根柱，正中一塊大方毯與銅爐；空位在四面柱外 (±7, −2～5)
	"b_square": {
		"name": "東方王朝・方堂", "nation": "b", "kind": "hall", "style": "court", "w": 18.0, "d": 18.0, "h": 6.8, "door": "red_door", "door_scale": 1.4, "bright": 1.4,
		"floor": [L.ASHLAR, Color(0.44, 0.47, 0.48)], "dais_floor": [L.ASHLAR, Color(0.60, 0.60, 0.58)], "dais": [[-4.8, 4.8, -9.0, -5.2, 0.6, -2.2, 2.2, 1.4]],
		"blank": {"n": [-1]}, "sym_wall": [["banner", "n", 6.4, {"y": 5.2, "w": 1.3, "ln": 2.8}], ["banner", "s", 5.4, {"y": 5.2, "w": 1.3, "ln": 2.8}]],
		"parts_list": [["frame", 0, 0, 0, {"x": [4.9], "z": [-4.2, 4.6], "w": 9.0, "d": 9.0, "h": 6.8}], ["screen", 0, -8.3, 0, {"n": 6, "pw": 0.9, "ph": 2.2, "theme": "mountain"}], ["throne", 0, -7.0, 0], ["rug", 0, 0.4, 0, {"w": 5.6, "d": 5.6, "c": CARPET}], ["censer", 0, 0.4, 0]],
		"sym": [["floorlamp", 2.6, -7.8, 0, {"light": true}], ["basin", 3.6, -3.6, 0, {"light": true}], ["seat", 3.9, -0.8, -90], ["seat", 3.9, 1.6, -90, {"set": "books"}], ["floorlamp", 5.6, 0.4, 0, {"light": true, "range": 8.0}], ["floorlamp", 3.4, 6.6, 0, {"light": true}]],
		"places": [["主座", 0, -4.0, "任務、外交之後開放"], ["客席", 2.6, 1.6, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -6.0), "steward_at": Vector2(-2.0, -5.7),
		"people": [["guard", [Vector2(-2.7, -4.2)], S], ["guard", [Vector2(2.7, -4.2)], S], ["swordsman", [Vector2(4.6, 0.4)], W], ["guard", [Vector2(-2.0, 7.8)], N], ["guard", [Vector2(2.0, 7.8)], N]],
	},
}

const VARY := {
	# 許忠：擅長防守。糧袋、木箱、弩手，中間擺沙盤
	"b_fort_north": {"base": "b_fort", "name": "北關堡・軍府", "drop": ["rug"], "add_parts_list": [["sandtable", 0, 5.6, 0], ["crate", -7.4, 0.0, 4], ["crate", -7.4, 1.4, -8], ["sacks", -7.6, 3.6, 90, {"n": 5}], ["barrel", -7.5, 5.4, 0], ["weapons", 7.4, 0.4, 90, {"ln": 2.6, "n": 7}], ["armor", 7.4, 3.4, -90], ["armor", 7.4, 5.2, -90], ["drum", 6.6, -7.8, -30]],
		"add_people": [["archer", [Vector2(-6.4, -1.6)], E], ["archer", [Vector2(6.4, 6.6)], W]], "add_places": [["沙盤", 0, 7.2, ""]]},
	# 曹令則：皇帝親信。書架、帳冊、朝廷旗號，盯著兩邊的人
	"b_fort_south": {"base": "b_fort", "name": "南關堡・節度使府", "add_on_wall": [["shelf", "w", 0.4, {"id": "books", "s": 1.7}], ["shelf", "w", 3.0, {"id": "books", "s": 1.7}], ["shelf", "e", 0.4, {"id": "books", "s": 1.7}], ["swag", "n", 0.0, {"w": 6.0, "y": 4.8, "n": 3, "ln": 3.0}]],
		"add_parts_list": [["desk", 6.9, 4.6, -90, {"ln": 1.8}], ["flags", -6.6, 7.6, 0, {"c": Color(0.62, 0.44, 0.16)}], ["flags", 6.6, 7.6, 0, {"c": Color(0.62, 0.44, 0.16)}], ["vase", -7.4, -3.4, 0], ["vase", 7.4, -3.4, 0]], "add_people": [["folk", [Vector2(5.8, 3.2)], E], ["folk", [Vector2(-6.2, 6.0), Vector2(-6.2, -2.0)]]]},
	# 謝冬：流落長城的猛將。一牆大斧、酒罈，不講排場
	"b_fort_ridge": {"base": "b_fort", "name": "盤龍堡・關樓大廳", "add_on_wall": [["hang", "w", 0.8, {"id": "axes", "y": 1.7, "s": 1.9}], ["hang", "e", 0.8, {"id": "axes", "y": 1.7, "s": 1.9}], ["jarrack", "e", 4.6, {"n": 5}], ["wallmap", "w", 5.2, {"s": 2.4, "y": 2.0}]],
		"add_parts_list": [["btable", -6.7, 2.6, 0, {"set": "feast", "r": 0.6}], ["weapons", -7.4, -1.4, 90, {"ln": 2.0, "n": 5}], ["weapons", 7.4, -1.4, 90, {"ln": 2.0, "n": 5}], ["jars", 7.0, 8.8, 180, {"n": 8}], ["drum", -6.6, -7.8, 30]], "add_people": [["swordsman", [Vector2(-5.6, 3.6)], Vector2(-1, -0.6)], ["guard", [Vector2(6.4, 6.4)], W]]},
	# 薛鎮：陌刀將，守一道縫
	"b_rock_lock": {"base": "b_rock", "name": "鎖雲關・守將府", "theme": "pass", "add_parts_list": [["weapons", 5.2, 1.0, 90, {"ln": 2.6, "n": 8}], ["weapons", -5.2, 1.0, 90, {"ln": 2.6, "n": 8}], ["ingots", 5.0, 5.6, -90, {"kind": "blades"}], ["ingots", -5.0, 5.6, 90, {"kind": "blades"}], ["armor", 3.6, -7.4, -30], ["armor", -3.6, -7.4, 30]], "add_people": [["swordsman", [Vector2(4.0, 1.2)], W], ["swordsman", [Vector2(-4.0, 1.2)], E]]},
	# 韓烈：石林裡的堡，盆景、奇石、長槍
	"b_rock_karst": {"base": "b_rock", "name": "石林堡・石隙廳", "theme": "mountain", "drop": ["rug"], "add_on_wall": [["crag", "e", 1.6, {"w": 1.8, "h": 4.2}], ["crag", "w", 1.6, {"w": 1.8, "h": 4.2}], ["hang", "s", 4.4, {"id": "scroll2", "y": 2.6, "s": 1.6}]],
		"add_parts_list": [["furrug", 0, 3.4, 0, {"id": "hide", "s": 2.6}], ["pine", 5.2, -0.6, 0], ["pine", -5.2, -0.6, 0], ["weapons", 5.2, 5.8, 90, {"ln": 2.0, "n": 6}], ["rtable", -4.6, 5.8, 0, {"square": true, "n": 3, "set": "tea"}], ["flags", 3.6, 8.4, 0]], "add_people": [["guard", [Vector2(4.2, 4.2)], W], ["folk", [Vector2(-3.6, 5.0)], Vector2(-1, 0.6)]]},
	# 周巨川：水軍都督
	"b_water_isle": {"base": "b_water", "name": "江心寨・水軍議事廳", "theme": "river", "add_parts_list": [["ship", 5.7, -2.6, 90, {"s": 0.9}], ["ship", -5.7, -2.6, 90, {"s": 0.9}], ["drum", 5.6, 6.4, -90], ["drum", -5.6, 6.4, 90], ["weapons", 5.8, 4.0, 90, {"ln": 1.8, "n": 5}], ["crate", -5.8, 4.0, 6]], "add_people": [["swordsman", [Vector2(3.8, 1.3)], W], ["guard", [Vector2(5.8, 0.4)], W]]},
	# 沈嶽：海防，漁網、海圖、貨箱
	"b_water_sea": {"base": "b_water", "name": "鎮海堡・海防廳", "theme": "sea", "drop": ["rug"], "add_on_wall": [["net", "s", 5.6, {"y": 4.0, "w": 3.0}], ["net", "s", -5.6, {"y": 4.0, "w": 3.0}]],
		"add_parts_list": [["table", 0, 4.6, 0, {"ln": 3.0, "w": 1.4, "bench": true, "set": "map"}], ["ship", 5.6, 5.8, 90, {"s": 1.0}], ["barrel", -5.8, 5.2, 0], ["barrel", -5.8, 6.2, 0], ["crate", -5.7, 3.8, -6], ["flags", 5.8, -3.0, 90, {"c": Color(0.14, 0.28, 0.36)}], ["flags", -5.8, -3.0, 90, {"c": Color(0.14, 0.28, 0.36)}]], "add_people": [["archer", [Vector2(1.6, 6.2)], Vector2(-1, -1)], ["swordsman", [Vector2(-1.6, 6.2)], Vector2(1, -1)]], "add_places": [["海圖桌", 0, 6.4, ""]]},
	# 裴玄度：皇家行宮的禁衛統領
	"b_garden_palace": {"base": "b_garden", "name": "翠微行宮・聽松殿", "theme": "pine", "add_parts_list": [["chimes", -7.6, -7.4, 30, {"ln": 2.8}], ["armor", 7.0, -7.8, -30], ["armor", 8.6, -6.6, -50], ["basin", 7.2, -4.6, 0, {"light": true}], ["flags", 3.4, 8.6, 0, {"c": Color(0.62, 0.44, 0.16)}], ["flags", -3.4, 8.6, 0, {"c": Color(0.62, 0.44, 0.16)}]], "add_people": [["swordsman", [Vector2(5.9, -4.2)], W], ["swordsman", [Vector2(-5.9, -4.2)], E]], "add_places": [["編鐘", -6.4, -5.6, ""]]},
	# 衛長風：湖邊的長刀將，茶席、長柄刀、船模
	"b_garden_lake": {"base": "b_garden", "name": "臨湖堡・望湖廳", "theme": "river", "add_parts_list": [["weapons", 7.6, -5.4, 0, {"ln": 2.6, "n": 7}], ["ship", -7.6, -6.0, 20, {"s": 1.0}], ["rtable", 7.4, 7.6, 0, {"square": true, "n": 4, "set": "tea"}], ["divider", 5.8, 8.4, 90, {"ln": 2.0}], ["planter", -7.4, 7.4, 0, {"ln": 2.8, "kind": "rice"}]], "add_people": [["archer", [Vector2(6.2, -4.0)], W]]},
	# 賀朔：重騎將軍。馬槊、旗、鎧甲
	"b_square_first": {"base": "b_square", "name": "東方王朝城堡・鎮軍堂", "theme": "mountain", "sym": [["armor", 7.6, -2.0, -90], ["armor", 7.6, 0.0, -90], ["weapons", 7.6, 3.4, 90, {"ln": 3.0, "n": 8}], ["flags", 6.4, -6.6, -20], ["drum", 6.6, 7.4, -120, {"s": 0.9}]], "add_people": [["swordsman", [Vector2(-4.6, 0.4)], E]]},
	# 秦牧野：八方堡，八面旗、中央輿圖
	"b_square_eight": {"base": "b_square", "name": "八方堡・八方堂", "theme": "terrace", "drop": ["censer"], "add_parts_list": [["sandtable", 0, 0.4, 0]], "sym_wall": [["wallmap", "n", 6.6, {"s": 2.6, "y": 2.8}]], "sym": [["flags", 7.2, -4.6, -45], ["flags", 7.6, 0.4, -90], ["flags", 7.2, 5.2, -135], ["flags", 5.0, 8.0, 180], ["armor", 7.8, 2.6, -90]], "add_people": [["swordsman", [Vector2(-4.6, 0.4)], E]], "add_places": [["八方沙盤", 0, 2.4, ""]]},
	# 霍遠：荒漠輕騎，夯土、毯子、矮榻
	"b_square_desert": {"base": "b_square", "name": "沙泉堡・都護廳", "theme": "desert", "style": "earth", "floor": [L.SANDSTONE, Color(0.62, 0.54, 0.44)], "dais_floor": [L.SANDSTONE, Color(0.76, 0.66, 0.53)], "drop": ["rug", "censer", "frame"], "sym_wall": [["divan", "e", 0.4, {"w": 3.4, "d": 1.5}], ["hang", "e", -3.6, {"id": "niche", "y": 1.9, "s": 1.6}], ["banner", "n", 6.4, {"y": 5.0, "w": 1.3, "ln": 2.8}]],
		"add_parts_list": [["frame", 0, 0, 0, {"tone": "earth", "x": [4.9], "z": [-4.2, 4.6], "w": 9.0, "d": 9.0, "h": 6.8}], ["furrug", 0, 0.4, 0, {"id": "rug", "s": 3.2}], ["firepot", 0, 0.4, 0], ["jars", 7.6, 8.4, 180, {"n": 8}], ["sacks", -7.6, 8.6, 180, {"n": 5}], ["weapons", -7.8, 4.6, 90, {"ln": 2.0, "n": 5}]], "add_people": [["archer", [Vector2(-6.4, 3.4)], E], ["folk", [Vector2(6.4, 1.8)], E]]},
}
