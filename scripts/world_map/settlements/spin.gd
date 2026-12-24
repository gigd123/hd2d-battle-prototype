extends Node3D
## 風車葉片、水車：一格一格地轉，跟像素動畫的感覺一致

const STEP := TAU / 48.0
var speed := 0.6
var _a := 0.0


func _process(delta: float) -> void:
	_a = fposmod(_a + delta * speed, TAU)
	rotation.z = snappedf(_a, STEP)
