class_name TribeFlags
extends RefCounted
## 北方蠻族 18 部落的旗（Leo 2026-12-23 規格）。同一文化群的部落共用據點模型，只換旗：
##   SettlementModels.make("steppe", "castle", "cangying")
## 旗面 base、圖騰 ink、旗邊 edge；圖騰圖 art/hd/tribe_totems.png 由 tools/sprite_baker/tribe_totems.py 產生，totem = 第幾格。

const TOTEMS := "res://art/hd/tribe_totems.png"
const BONE := Color(0.93, 0.88, 0.74)
const INK := Color(0.13, 0.10, 0.09)

const CULTURES := {"steppe": "蒼原遊牧", "oasis": "赤日綠洲", "darkwood": "黑林鐵騎", "ridge": "裂海山嶺"}
## 檢查圖的地面顏色，看得出模型放在自己的地形上是什麼樣子
const GROUND := {"steppe": Color(0.36, 0.38, 0.19), "oasis": Color(0.56, 0.45, 0.28), "darkwood": Color(0.24, 0.28, 0.16), "ridge": Color(0.31, 0.32, 0.22)}

const TRIBES := {
	"cangying": {"name": "蒼鷹部", "culture": "steppe", "totem": 0, "base": Color(0.17, 0.42, 0.62), "ink": BONE, "edge": Color(0.14, 0.27, 0.36)},
	"zhuri": {"name": "逐日部", "culture": "steppe", "totem": 1, "base": Color(0.80, 0.65, 0.36), "ink": Color(0.42, 0.17, 0.09), "edge": Color(0.42, 0.28, 0.12)},
	"xuanzong": {"name": "玄鬃部", "culture": "steppe", "totem": 2, "base": Color(0.16, 0.34, 0.25), "ink": BONE, "edge": Color(0.07, 0.15, 0.11)},
	"fengya": {"name": "風牙部", "culture": "steppe", "totem": 3, "base": Color(0.90, 0.83, 0.52), "ink": Color(0.30, 0.22, 0.12), "edge": Color(0.52, 0.42, 0.20)},
	"chixian": {"name": "赤弦部", "culture": "steppe", "totem": 4, "base": Color(0.50, 0.12, 0.12), "ink": BONE, "edge": Color(0.25, 0.05, 0.06)},
	"jinyue": {"name": "金月部", "culture": "oasis", "totem": 5, "base": Color(0.82, 0.55, 0.07), "ink": INK, "edge": Color(0.46, 0.29, 0.06)},
	"chishi": {"name": "赤獅部", "culture": "oasis", "totem": 6, "base": Color(0.66, 0.11, 0.06), "ink": Color(0.96, 0.80, 0.42), "edge": Color(0.38, 0.07, 0.05)},
	"baiyao": {"name": "白曜部", "culture": "oasis", "totem": 7, "base": Color(0.90, 0.87, 0.77), "ink": Color(0.20, 0.32, 0.46), "edge": Color(0.52, 0.47, 0.36)},
	"heisha": {"name": "黑砂部", "culture": "oasis", "totem": 8, "base": Color(0.21, 0.15, 0.12), "ink": Color(0.82, 0.68, 0.45), "edge": Color(0.52, 0.41, 0.26)},
	"tongri": {"name": "銅日部", "culture": "oasis", "totem": 9, "base": Color(0.42, 0.27, 0.09), "ink": Color(0.97, 0.87, 0.60), "edge": Color(0.15, 0.30, 0.27)},
	"tiejiao": {"name": "鐵角部", "culture": "darkwood", "totem": 10, "base": Color(0.23, 0.25, 0.28), "ink": BONE, "edge": Color(0.16, 0.17, 0.19)},
	"wumu": {"name": "烏木部", "culture": "darkwood", "totem": 11, "base": Color(0.27, 0.17, 0.11), "ink": Color(0.88, 0.80, 0.64), "edge": Color(0.12, 0.07, 0.05)},
	"shuangren": {"name": "霜刃部", "culture": "darkwood", "totem": 12, "base": Color(0.58, 0.68, 0.78), "ink": Color(0.14, 0.18, 0.24), "edge": Color(0.36, 0.42, 0.48)},
	"chiti": {"name": "赤蹄部", "culture": "darkwood", "totem": 13, "base": Color(0.46, 0.13, 0.11), "ink": Color(0.86, 0.84, 0.80), "edge": Color(0.13, 0.10, 0.10)},
	"duanya": {"name": "斷崖部", "culture": "ridge", "totem": 14, "base": Color(0.31, 0.31, 0.29), "ink": Color(0.93, 0.88, 0.74), "edge": Color(0.27, 0.25, 0.22)},
	"chaoren": {"name": "潮刃部", "culture": "ridge", "totem": 15, "base": Color(0.13, 0.23, 0.42), "ink": Color(0.88, 0.91, 0.90), "edge": Color(0.06, 0.10, 0.20)},
	"huisun": {"name": "灰隼部", "culture": "ridge", "totem": 16, "base": Color(0.55, 0.56, 0.56), "ink": Color(0.22, 0.20, 0.20), "edge": Color(0.44, 0.42, 0.39)},
	"sheying": {"name": "蛇影部", "culture": "ridge", "totem": 17, "base": Color(0.32, 0.19, 0.29), "ink": Color(0.78, 0.82, 0.56), "edge": Color(0.14, 0.07, 0.12)},
}


## 文化群的第一個部落（檢查圖預設用）；不是蠻族就原樣傳回
static func first_of(culture: String) -> String:
	for id in TRIBES:
		if TRIBES[id]["culture"] == culture:
			return id
	return culture
