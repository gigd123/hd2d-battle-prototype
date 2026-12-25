class_name RoomsB
extends RefCounted
## B 東方王朝：室內格局。欄位說明在 room_layouts.gd 檔頭；B 國多的欄位：
##   style 是 RoomPartsB.WALLS 的一種；blank 牆 → 不開窗的間（從 0 數，[-1] = 整面不開）
##   sym   中軸左右對稱的東西，格式同 parts_list，會自動鏡射一份到另一邊；sym_wall 同理，對 on_wall
## 城鎮大廳在這個檔，城堡大廳的模板在 rooms_b_castles.gd、旅店在 rooms_b_inns.gd；那兩檔的 VARY 是「模板＋擺設」：
##   base 模板、theme 屏風的畫、drop 拿掉哪幾種零件、add_parts_list／add_on_wall／add_people／add_places 再加的；sym、sym_wall 也可以寫；其他欄位直接蓋過
## 展開後才是 RoomLayouts 要的格局（_open）。

const L := TownKit.L
const N := Vector2(0, -1)
const S := Vector2(0, 1)
const E := Vector2(1, 0)
const W := Vector2(-1, 0)

const CARPET := Color(0.34, 0.08, 0.07)
const SLATE_FLOOR := [L.ASHLAR, Color(0.44, 0.47, 0.48)]

## 哪座據點用哪一間：據點編號 → [大廳, 旅店]；沒列的用 b_hall、b_inn。城堡只寫大廳
const USE := {
	"b_town": ["b_hall", "b_inn"], "b_wall_town": ["b_hall_wall", "b_inn_wall"], "b_town_craft": ["b_hall_forge", "b_inn_forge"], "b_town_terrace": ["b_hall_terrace", "b_inn_terrace"], "b_town_canal": ["b_hall_canal", "b_inn_canal"], "b_town_oasis": ["b_hall_oasis", "b_inn_oasis"],
	"b_wall_castle": ["b_fort_north"], "b_wall_south": ["b_fort_south"], "b_castle_ridge": ["b_fort_ridge"], "b_castle_lock": ["b_rock_lock"], "b_castle_karst": ["b_rock_karst"], "b_castle_isle": ["b_water_isle"], "b_castle_sea": ["b_water_sea"],
	"b_castle_palace": ["b_garden_palace"], "b_castle_lake": ["b_garden_lake"], "b_castle": ["b_square_first"], "b_castle_eight": ["b_square_eight"], "b_castle_desert": ["b_square_desert"],
}

## 城鎮大廳：一座一個格局
const PLANS := {
	# 都城大殿：最大的一座。兩排柱、兩層高台、七扇山水屏風、編鐘，文東武西
	"b_hall": {
		"name": "東方王朝・大殿", "nation": "b", "kind": "hall", "style": "court", "w": 25.0, "d": 30.0, "h": 7.8, "door": "red_door", "door_scale": 1.6, "bright": 1.3,
		"floor": SLATE_FLOOR, "dais_floor": [L.ASHLAR, Color(0.60, 0.60, 0.58)], "dais": [[-7.2, 7.2, -15.0, -6.4, 1.0, -2.6, 2.6, 2.4], [-4.2, 4.2, -15.0, -10.0, 1.5, -2.0, 2.0, 2.4]],
		"blank": {"n": [-1]},
		"on_wall": [["swag", "n", 0.0, {"w": 9.0, "y": 5.9, "n": 5, "ln": 4.0}]],
		"sym_wall": [["banner", "n", 6.4, {"y": 5.7, "w": 1.5, "ln": 3.4}], ["banner", "n", 10.4, {"y": 5.7, "w": 1.5, "ln": 3.4}], ["shelf", "e", 11.6, {"id": "books", "s": 1.8}]],
		"parts_list": [["frame", 0, 0, 0, {"x": [6.0], "z": [-7.4, -2.8, 1.8, 6.4, 11.0], "w": 12.5, "d": 15.0, "h": 7.8}], ["screen", 0, -14.0, 0, {"n": 7, "pw": 1.0, "ph": 2.7, "theme": "mountain", "bend": 7.0}], ["throne", 0, -12.2, 0],
			["rug", 0, 5.0, 0, {"w": 2.6, "d": 18.0, "c": CARPET}]],
		"sym": [["floorlamp", 2.6, -12.0, 0, {"light": true, "h": 1.9}], ["vase", 3.6, -13.6, 0], ["rail", 4.95, -6.55, 0, {"ln": 4.5}], ["rail", 7.05, -8.6, 90, {"ln": 4.0}], ["weapons", 5.4, -8.0, 0, {"ln": 2.0}],
			["basin", 4.3, -5.0, 0, {"light": true}], ["seat", 4.4, -2.0, -90], ["seat", 4.4, 0.2, -90, {"set": "books"}], ["seat", 4.4, 2.4, -90], ["seat", 4.4, 4.6, -90, {"set": "books"}],
			["weapons", 7.4, 0.6, 90, {"ln": 3.0, "n": 8}], ["floorlamp", 6.0, 3.4, 0], ["floorlamp", 6.0, 7.6, 0, {"light": true}], ["floorlamp", 7.2, -4.4, 0, {"light": true}], ["basin", 10.0, 8.6, 0, {"light": true}], ["floorlamp", 11.4, 0.6, 0, {"light": true, "range": 8.0}], ["vase", 11.6, 5.2, 0], ["armor", 11.2, -8.6, -90], ["armor", 11.2, -6.2, -90],
			["flags", 3.2, 12.6, 0], ["banner", 6.0, 0.4, 90, {"free": true, "y": 6.1, "w": 1.0, "ln": 2.6}], ["banner", 6.0, 4.8, 90, {"free": true, "y": 6.1, "w": 1.0, "ln": 2.6}], ["banner", 6.0, 9.0, 90, {"free": true, "y": 6.1, "w": 1.0, "ln": 2.6}]],
		"solo": [["chimes", -10.2, -12.6, 30, {"ln": 3.2}], ["drum", 10.2, -12.6, -30, {"s": 1.1}]],
		"places": [["御座", 0, -8.2, "任務、外交之後開放"], ["文官席", -3.0, 1.0, "局勢情報之後開放"], ["武官席", 3.0, 1.0, ""], ["編鐘", -9.6, -10.6, ""]],
		"lord_at": Vector2(0, -11.2), "steward_at": Vector2(-3.0, -8.8),
		"people": [["guard", [Vector2(-3.4, -5.4)], S], ["guard", [Vector2(3.4, -5.4)], S], ["guard", [Vector2(-2.4, 13.4)], N], ["guard", [Vector2(2.4, 13.4)], N], ["swordsman", [Vector2(5.0, -0.9)], W], ["swordsman", [Vector2(5.0, 3.5)], W], ["folk", [Vector2(-5.0, -0.9)], E], ["folk", [Vector2(-5.0, 1.3)], E], ["folk", [Vector2(-9.4, 9.0), Vector2(-9.2, -4.0)]], ["archer", [Vector2(9.2, -9.4)], S]],
	},
	# 北關城（長城主將孤鴻）：灰磚軍府。中央大沙盤，兩側兵器、鎧甲、戰鼓，沒有鋪張的擺設
	"b_hall_wall": {
		"name": "北關城・帥府大廳", "nation": "b", "kind": "hall", "style": "fort", "w": 21.0, "d": 23.0, "h": 7.0, "door": "red_door", "door_scale": 1.5, "bright": 1.45,
		"floor": [L.ASHLAR, Color(0.42, 0.44, 0.46)], "dais_floor": [L.ASHLAR, Color(0.52, 0.53, 0.54)], "dais": [[-7.0, 7.0, -11.5, -5.6, 0.7, -3.0, 3.0, 1.6]],
		"blank": {"n": [-1]},
		"sym_wall": [["wallmap", "n", 5.6, {"s": 3.2, "y": 3.1}], ["banner", "e", 5.6, {"y": 5.5, "w": 1.3, "ln": 3.0}], ["banner", "s", 6.0, {"y": 5.5, "w": 1.3, "ln": 3.0}]],
		"parts_list": [["frame", 0, 0, 0, {"tone": "fort", "x": [5.4], "z": [-6.6, -1.8, 3.0, 7.8], "w": 10.5, "d": 11.5, "h": 7.0}], ["screen", 0, -10.7, 0, {"n": 6, "pw": 0.95, "ph": 2.3, "theme": "pass"}], ["throne", 0, -9.2, 0, {"big": false}], ["table", 0, -7.4, 0, {"ln": 2.6, "w": 0.9, "h": 0.66, "bench": false, "set": "map"}],
			["sandtable", 0, 0.4, 0], ["rug", 0, 7.4, 0, {"w": 2.4, "d": 7.0, "c": CARPET}]],
		"sym": [["drum", 5.4, -9.6, -25, {"s": 1.15}], ["basin", 4.0, -4.4, 0, {"light": true}], ["bench", 2.5, 0.4, 90, {"ln": 2.0}], ["weapons", 7.6, -3.4, 90, {"ln": 3.0, "n": 8}], ["weapons", 7.6, 1.0, 90, {"ln": 3.0, "n": 8}], ["armor", 9.7, -4.6, -90], ["armor", 9.7, -2.6, -90], ["armor", 9.7, -0.6, -90],
			["floorlamp", 5.4, 5.4, 0, {"light": true, "range": 8.0, "e": 2.0}], ["floorlamp", 3.4, -9.8, 0, {"light": true}], ["floorlamp", 9.4, 2.4, 0, {"light": true, "range": 7.0}], ["flags", 3.4, 9.4, 0], ["crate", 9.6, 8.4, 0], ["barrel", 9.7, 9.8, 0], ["seat", 8.4, 5.2, -90, {"set": "books"}]],
		"places": [["帥案", 0, -4.8, "任務、外交之後開放"], ["沙盤", 0, 2.2, "局勢情報之後開放"], ["兵器架", 6.6, 1.0, ""], ["長城輿圖", -5.6, -8.4, ""]],
		"lord_at": Vector2(0, -8.35), "steward_at": Vector2(-2.6, -7.0),
		"people": [["guard", [Vector2(-3.4, -3.4)], S], ["guard", [Vector2(3.4, -3.4)], S], ["swordsman", [Vector2(-1.9, 2.0)], Vector2(1, -1)], ["swordsman", [Vector2(1.9, 2.0)], Vector2(-1, -1)], ["archer", [Vector2(9.0, 3.9)], W], ["guard", [Vector2(-2.3, 10.4)], N], ["guard", [Vector2(2.3, 10.4)], N], ["guard", [Vector2(-8.6, 6.4), Vector2(-8.6, -6.8)]]],
	},
	# 鍛山城（石崇山）：廳堂貼著山壁鑿出來，兩座鑄爐、銅錠、礦石、刀架
	"b_hall_forge": {
		"name": "鍛山城・百鍊堂", "nation": "b", "kind": "hall", "style": "rock", "w": 20.0, "d": 22.0, "h": 7.2, "door": "red_door", "door_scale": 1.45, "bright": 1.35,
		"floor": [L.SLAB, Color(0.92, 0.84, 0.78)], "dais_floor": [L.SLAB, Color(0.80, 0.72, 0.66)], "dais": [[-6.4, 6.4, -11.0, -5.4, 1.2, -2.4, 2.4, 2.2]],
		"blank": {"n": [-1]},
		"sym_wall": [["crag", "n", 7.9, {"w": 4.4, "h": 6.2}], ["crag", "e", -8.6, {"w": 4.0, "h": 5.4}], ["hang", "e", 6.2, {"id": "tools", "y": 2.0, "s": 1.7}], ["banner", "n", 4.3, {"y": 6.0, "w": 1.3, "ln": 3.0}]],
		"parts_list": [["frame", 0, 0, 0, {"tone": "rock", "x": [5.0], "z": [-6.4, -0.8, 4.8, 9.4], "w": 10.0, "d": 11.0, "h": 7.2}], ["screen", 0, -10.2, 0, {"n": 6, "pw": 0.92, "ph": 2.4, "theme": "forge"}], ["throne", 0, -8.6, 0], ["rug", 0, 4.4, 0, {"w": 2.4, "d": 12.6, "c": CARPET}]],
		"sym": [["furnace", 7.8, -2.6, -90, {"top": 6.4}], ["rail", 4.4, -5.55, 0, {"ln": 3.9, "tone": "rock"}], ["floorlamp", 2.4, -9.6, 0, {"light": true}], ["ingots", 3.5, -2.4, -90, {"kind": "blades"}], ["seat", 3.6, 0.4, -90], ["seat", 3.6, 2.8, -90, {"set": "books"}],
			["anvil", 7.0, 1.2, 25], ["ingots", 8.8, 2.8, -90, {"kind": "ore"}], ["weapons", 8.9, 6.2, 90, {"ln": 2.6, "n": 7}], ["floorlamp", 5.0, 6.9, 0, {"light": true, "range": 8.0}], ["armor", 4.9, -8.4, -30]],
		"solo": [["ingots", -3.4, 7.0, 90, {"kind": "bars"}], ["ingots", 3.4, 7.0, -90, {"kind": "bars"}], ["minecart", -8.6, 9.2, 0], ["crate", 8.8, 9.2, 10], ["sacks", 8.6, 10.2, 180, {"n": 4}]],
		"places": [["主座", 0, -4.0, "任務、外交之後開放"], ["鑄爐", 6.0, -2.6, ""], ["貢品", -2.4, 7.0, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -7.6), "steward_at": Vector2(-2.6, -7.0),
		"people": [["guard", [Vector2(-3.4, -4.2)], S], ["guard", [Vector2(3.4, -4.2)], S], ["folk", [Vector2(6.0, 1.6)], E], ["folk", [Vector2(-6.0, 0.4)], W], ["folk", [Vector2(-6.4, 7.6), Vector2(-6.4, 2.6)]], ["swordsman", [Vector2(4.4, 1.6)], W], ["guard", [Vector2(-2.2, 9.8)], N], ["guard", [Vector2(2.2, 9.8)], N]],
	},
	# 雲階城（蘇衡）：跟城一樣一層一層往上，三級整片高台，每一級邊上種茶
	"b_hall_terrace": {
		"name": "雲階城・三階堂", "nation": "b", "kind": "hall", "style": "court", "w": 18.0, "d": 28.0, "h": 8.0, "door": "red_door", "door_scale": 1.5, "bright": 1.35,
		"floor": SLATE_FLOOR, "dais_floor": [L.ASHLAR, Color(0.60, 0.61, 0.58)], "dais": [[-9.0, 9.0, -14.0, 3.4, 0.6, -3.0, 3.0, 1.4], [-9.0, 9.0, -14.0, -2.8, 1.2, -2.6, 2.6, 2.4], [-9.0, 9.0, -14.0, -8.6, 1.8, -2.2, 2.2, 3.2]],
		"blank": {"n": [-1]},
		"sym_wall": [["hang", "n", 5.6, {"id": "scroll1", "y": 4.6, "s": 2.0}], ["hang", "n", 7.2, {"id": "scroll2", "y": 4.6, "s": 2.0}], ["banner", "s", 5.6, {"y": 6.0, "w": 1.3, "ln": 3.2}]],
		"parts_list": [["frame", 0, 0, 0, {"x": [5.2], "z": [-7.4, -1.6, 4.6, 10.0], "w": 9.0, "d": 14.0, "h": 8.0}], ["screen", 0, -13.2, 0, {"n": 7, "pw": 0.95, "ph": 2.4, "theme": "terrace"}], ["throne", 0, -11.6, 0], ["rug", 0, 9.2, 0, {"w": 2.4, "d": 8.0, "c": Color(0.20, 0.28, 0.17)}]],
		"sym": [["planter", 5.9, 2.8, 0, {"ln": 5.4}], ["planter", 5.7, -3.4, 0, {"ln": 5.4}], ["planter", 5.5, -9.2, 0, {"ln": 5.6}], ["seat", 4.0, 0.0, -90], ["seat", 4.0, -5.8, -90, {"set": "books"}], ["floorlamp", 2.6, -12.0, 0, {"light": true}], ["floorlamp", 7.6, -0.4, 0, {"light": true, "range": 7.5}], ["floorlamp", 7.6, -6.2, 0, {"light": true, "range": 7.0}],
			["floorlamp", 3.6, 5.6, 0, {"light": true}], ["planter", 7.6, 8.0, 90, {"ln": 4.4, "kind": "rice"}], ["basin", 3.6, 9.4, 0], ["vase", 7.8, 12.6, 0], ["pine", 7.6, -12.6, 0], ["rtable", 7.4, -5.0, 0, {"square": true, "r": 0.45, "n": 2, "set": "tea"}]],
		"places": [["主座", 0, -8.0, "任務、外交之後開放"], ["茶席", 6.2, -5.0, "局勢情報之後開放"], ["茶圃", 5.6, 4.6, ""]],
		"lord_at": Vector2(0, -10.6), "steward_at": Vector2(-2.4, -9.6),
		"people": [["guard", [Vector2(-3.6, 4.6)], S], ["guard", [Vector2(3.6, 4.6)], S], ["archer", [Vector2(-3.4, -7.6)], S], ["archer", [Vector2(3.4, -7.6)], S], ["folk", [Vector2(-7.0, -0.8)], E], ["folk", [Vector2(5.8, 6.0), Vector2(5.8, 11.6)]], ["folk", [Vector2(-4.8, -6.0)], E], ["guard", [Vector2(-2.2, 12.6)], N], ["guard", [Vector2(2.2, 12.6)], N]],
	},
	# 百橋城（漕運使方仲和）：兩道活水穿過大廳，中軸走橋；船模、帳冊、貨樣
	"b_hall_canal": {
		"name": "百橋城・漕運堂", "nation": "b", "kind": "hall", "style": "court", "w": 22.0, "d": 26.0, "h": 7.4, "door": "red_door", "door_scale": 1.5, "bright": 1.35,
		"floor": [L.ASHLAR, Color(0.46, 0.51, 0.52)], "dais_floor": [L.ASHLAR, Color(0.62, 0.64, 0.62)], "dais": [[-6.8, 6.8, -13.0, -7.4, 1.0, -2.4, 2.4, 2.0]],
		"blank": {"n": [-1]},
		"on_wall": [["swag", "n", 0.0, {"w": 8.0, "y": 5.6, "n": 4, "ln": 3.8, "c": Color(0.12, 0.24, 0.28)}]],
		"sym_wall": [["wallmap", "n", 7.4, {"s": 2.8, "y": 3.0}], ["shelf", "e", -10.6, {"id": "books", "s": 1.8}], ["shelf", "e", -8.0, {"id": "books", "s": 1.8}]],
		"parts_list": [["frame", 0, 0, 0, {"x": [5.6], "z": [-8.4, -2.2, 4.4, 10.4], "w": 11.0, "d": 13.0, "h": 7.4}], ["screen", 0, -12.2, 0, {"n": 7, "pw": 0.95, "ph": 2.4, "theme": "river"}], ["throne", 0, -10.6, 0], ["rug", 0, 9.6, 0, {"w": 2.4, "d": 5.0, "c": Color(0.11, 0.23, 0.27)}], ["rug", 0, 1.0, 0, {"w": 2.4, "d": 4.6, "c": Color(0.11, 0.23, 0.27)}]],
		"sym": [["channel", 6.45, 5.8 , 0, {"ln": 9.0, "w": 1.9, "ends": true}], ["channel", 6.45, -3.9, 0, {"ln": 9.0, "w": 1.9}], ["rail", 1.75, 5.8, 90, {"ln": 2.4}], ["rail", 1.75, -3.9, 90, {"ln": 2.4}], ["floorlamp", 2.6, -11.2, 0, {"light": true}], ["ship", 5.0, -10.4, -20, {"s": 1.1}],
			["seat", 4.2, 0.0, -90, {"set": "books"}], ["seat", 4.2, 2.2, -90, {"set": "tea"}], ["desk", 8.6, 0.6, -90, {"ln": 2.0}], ["floorlamp", 5.6, 1.2, 0, {"light": true, "range": 8.0}], ["floorlamp", 3.4, 8.6, 0, {"light": true}], ["floorlamp", 9.8, -6.6, 0, {"light": true, "range": 7.0}], ["vase", 10.0, 2.8, 0]],
		"solo": [["crate", -9.4, 9.2, 5], ["crate", -8.2, 9.6, -12], ["sacks", -9.0, 11.2, 0, {"n": 5}], ["jars", 9.4, 11.2, 0, {"n": 8}], ["barrel", 8.0, 9.4, 0], ["barrel", 9.0, 9.0, 0]],
		"places": [["主座", 0, -6.4, "任務、外交之後開放"], ["南橋", 0, 5.8, ""], ["漕運帳房", 7.0, 0.6, "局勢情報之後開放"], ["貨樣", -7.4, 10.4, ""]],
		"lord_at": Vector2(0, -9.6), "steward_at": Vector2(-2.6, -8.6),
		"people": [["guard", [Vector2(-3.2, -6.2)], S], ["guard", [Vector2(3.2, -6.2)], S], ["folk", [Vector2(-5.0, 1.1)], E], ["swordsman", [Vector2(5.0, 1.1)], W], ["folk", [Vector2(-0.6, 8.0), Vector2(-0.6, -5.0)]], ["folk", [Vector2(-7.0, 8.6)], W], ["guard", [Vector2(-2.2, 11.6)], N], ["guard", [Vector2(2.2, 11.6)], N]],
	},
	# 沙月城（顧行遠）：夯土厚牆、木格花窗、中央月牙池，靠牆是鋪毯子的矮榻
	"b_hall_oasis": {
		"name": "沙月城・月泉堂", "nation": "b", "kind": "hall", "style": "earth", "w": 21.0, "d": 23.0, "h": 6.6, "door": "red_door", "door_scale": 1.4, "bright": 1.35,
		"floor": [L.SANDSTONE, Color(0.62, 0.54, 0.44)], "dais_floor": [L.SANDSTONE, Color(0.76, 0.66, 0.53)], "dais": [[-6.6, 6.6, -11.5, -5.8, 0.8, -2.6, 2.6, 1.7]],
		"blank": {"n": [-1]},
		"sym_wall": [["hang", "n", 5.4, {"id": "screen", "y": 3.0, "s": 2.4, "c": Color(0.9, 0.62, 0.5)}], ["divan", "e", 0.0, {"w": 3.6, "d": 1.6}], ["divan", "e", 4.4, {"w": 3.6, "d": 1.6}], ["divan", "e", -4.4, {"w": 3.6, "d": 1.6}], ["hang", "e", 8.6, {"id": "niche", "y": 1.9, "s": 1.7}], ["hang", "e", -8.6, {"id": "niche", "y": 1.9, "s": 1.7}], ["banner", "s", 5.6, {"y": 5.0, "w": 1.2, "ln": 2.6}]],
		"parts_list": [["frame", 0, 0, 0, {"tone": "earth", "x": [5.6], "z": [-6.8, -2.2, 2.4, 7.0], "w": 10.5, "d": 11.5, "h": 6.6}], ["screen", 0, -10.7, 0, {"n": 6, "pw": 0.95, "ph": 2.2, "theme": "desert"}], ["throne", 0, -9.2, 0], ["furrug", 0, -7.4, 0, {"id": "rug", "s": 2.4}],
			["crescent", 0, 0.6, 0, {"r": 2.7}], ["furrug", 0, 7.6, 90, {"id": "rug", "s": 3.0}], ["censer", 0, 0.9, 0]],
		"sym": [["floorlamp", 2.4, -10.0, 0, {"light": true}], ["furrug", 7.4, 0.0, 90, {"id": "rug", "s": 1.9}], ["furrug", 7.4, 4.4, 90, {"id": "rug", "s": 1.9}], ["furrug", 7.4, -4.4, 90, {"id": "rug", "s": 1.9}], ["planter", 3.9, -4.0, 0, {"ln": 1.8, "kind": "rice"}], ["vase", 4.2, 5.0, 0, {"c": Color(0.24, 0.48, 0.50)}], ["vase", 5.4, -9.8, 0, {"c": Color(0.24, 0.48, 0.50)}],
			["basin", 4.0, 7.4, 0, {"light": true}], ["floorlamp", 5.6, 4.7, 0, {"light": true, "range": 8.0}], ["floorlamp", 5.6, -4.6, 0, {"light": true, "range": 8.0}], ["jars", 8.8, 10.0, 180, {"n": 6}], ["weapons", 5.2, -8.2, 0, {"ln": 1.8, "n": 5}]],
		"places": [["主座", 0, -4.6, "任務、外交之後開放"], ["月牙池", 0, 3.4, ""], ["商隊席", 7.6, 2.2, "局勢情報之後開放"]],
		"lord_at": Vector2(0, -8.2), "steward_at": Vector2(-2.4, -7.0),
		"people": [["guard", [Vector2(-3.4, -4.6)], S], ["guard", [Vector2(3.4, -4.6)], S], ["folk", [Vector2(7.6, 1.4)], W], ["folk", [Vector2(-7.6, 3.0)], E], ["folk", [Vector2(4.4, 3.4), Vector2(4.4, -1.4)]], ["swordsman", [Vector2(-7.6, -2.6)], E], ["guard", [Vector2(-2.2, 10.4)], N], ["guard", [Vector2(2.2, 10.4)], N]],
	},
}

static var ROOMS := _open()


static func _open() -> Dictionary:
	var out := {}
	for book: Dictionary in [PLANS, preload("rooms_b_castles.gd").PLANS, preload("rooms_b_inns.gd").PLANS]:
		for id: String in book:
			out[id] = _plan(book[id])
	for vary: Dictionary in [preload("rooms_b_castles.gd").VARY, preload("rooms_b_inns.gd").VARY]:
		for id: String in vary:
			var v: Dictionary = vary[id]
			var base: Dictionary = out[v["base"]]
			var p := base.duplicate()
			p["parts_list"] = (base["parts_list"] as Array).filter(func(e: Array) -> bool: return not e[0] in v.get("drop", []))
			if v.has("theme"):                     # 換屏風上的畫
				p["parts_list"] = (p["parts_list"] as Array).map(func(e: Array) -> Array: return [e[0], e[1], e[2], e[3], (e[4] as Dictionary).merged({"theme": v["theme"]}, true)] if e[0] == "screen" else e)
			for q: String in ["parts_list", "on_wall", "people", "places"]:
				p[q] = (p[q] as Array) + v.get("add_" + q, [])
			for q: String in v:
				if not q in ["base", "drop", "theme"] and not q.begins_with("add_"):
					p[q] = v[q]
			out[id] = _plan(p)
	return out


## 把 sym、sym_wall 鏡射一份，併進 parts_list 與 on_wall
static func _plan(p: Dictionary) -> Dictionary:
	var r := p.duplicate()
	var parts: Array = (p["parts_list"] as Array) + p.get("solo", [])
	for e: Array in p.get("sym", []):
		var opt: Dictionary = e[4] if e.size() > 4 else {}
		parts.append([e[0], e[1], e[2], e[3], opt])
		parts.append([e[0], -float(e[1]), e[2], -float(e[3]), opt])
	var walls: Array = (p.get("on_wall", []) as Array).duplicate()
	for e: Array in p.get("sym_wall", []):
		walls.append(e)
		walls.append([e[0], {"e": "w", "w": "e"}.get(e[1], e[1]), e[2] if e[1] in ["e", "w"] else -float(e[2]), e[3]])
	r["parts_list"] = parts
	r["on_wall"] = walls
	for q: String in ["sym", "sym_wall", "solo"]:
		r.erase(q)
	return r
