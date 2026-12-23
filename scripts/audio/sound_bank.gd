class_name SoundBank
extends RefCounted
## 音效名稱 → 音檔。音檔在 audio/sfx/（<名稱>.wav 或 <名稱>_0.wav、_1.wav…），
## 由 tools/audio/build_sfx.py 產生，來源與授權見 audio/CREDITS.md。
##
## 要換音效：把同名的檔案換掉或多放幾個編號即可，不用改程式。
## 還沒有音檔的名稱會退回 PlaceholderAudio 的程式合成音；兩邊都沒有就不出聲（例如馬蹄，等錄音素材）。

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


static func variants(name: StringName) -> Array:
	if not _cache.has(name):
		var list: Array = []
		var single := DIR + name + ".wav"
		if ResourceLoader.exists(single):
			list.append(load(single))
		for i in MAX_VARIANTS:
			var p := DIR + "%s_%d.wav" % [name, i]
			if not ResourceLoader.exists(p):
				break
			list.append(load(p))
		if list.is_empty():
			var synth := _placeholder(name)
			if synth:
				list.append(synth)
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


static func _placeholder(name: StringName) -> AudioStream:
	match name:
		&"whoosh":
			return PlaceholderAudio.whoosh()
		&"bow":
			return PlaceholderAudio.bow()
		&"war_cry":
			return PlaceholderAudio.war_cry()
		&"horn":
			return PlaceholderAudio.horn()
	return null
