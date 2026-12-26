class_name SoundBank
extends RefCounted
## 音效名稱 → 音檔。音檔在 audio/sfx/（<名稱>.wav 或 <名稱>_0.wav、_1.wav…），
## 由 tools/audio/build_sfx.py 產生，來源與授權見 audio/CREDITS.md。
##
## 要換音效：把同名的檔案換掉或多放幾個編號即可，不用改程式。
## 沒有音檔的名稱就不出聲。

const DIR := "res://audio/sfx/"
const MAX_VARIANTS := 12

## 每種音效的音量修正（dB）：放在這裡，各處呼叫只管「這一下該多大聲」
const TRIM := {
	&"clang": -2.0,
	&"arrow_ground": -2.0,
	&"step_grass": -3.0,
	&"step_snow": -3.0,
	&"step_stone": -3.0,
}

static var _cache: Dictionary = {}      # 名稱 → Array[AudioStream]
static var _last: Dictionary = {}       # 名稱 → 上次放第幾個（不連續放同一個）


## 沒有畫面的執行（--headless：批次測試、檢查）不真的播放。本來就沒有人聽，而且會碰到 Godot 4.7.2 的錯誤：
## 播放中的聲音改音量時，混音執行緒可能讀到剛釋放的記憶體而當掉（godotengine/godot#124217，批次測試約 1/100）
static var silent := DisplayServer.get_name() == "headless"


## 所有音效都從這裡開始播
static func start(player: Node, from := 0.0) -> void:
	if not silent:
		player.call(&"play", from)


static func variants(name: StringName) -> Array:
	if not _cache.has(name):
		var list: Array = []
		for ext in [".wav", ".ogg"]:
			var single: String = DIR + name + ext
			if ResourceLoader.exists(single):
				list.append(load(single))
		for i in MAX_VARIANTS:
			var p := DIR + "%s_%d.wav" % [name, i]
			if not ResourceLoader.exists(p):
				break
			list.append(load(p))
		_cache[name] = list
	return _cache[name]


static func has(name: StringName) -> bool:
	return not variants(name).is_empty()


## 隨機挑一個變化，不會連續兩次同一個。沒有這種音效時回傳 null
static func pick(name: StringName) -> AudioStream:
	var list := variants(name)
	if list.is_empty():
		return null
	var i := randi() % list.size()
	if list.size() > 1 and i == int(_last.get(name, -1)):
		i = (i + 1) % list.size()
	_last[name] = i
	return list[i]


static func trim(name: StringName) -> float:
	return TRIM.get(name, 0.0)
