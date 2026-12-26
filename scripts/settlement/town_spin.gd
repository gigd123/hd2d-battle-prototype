class_name TownSpin
extends Node3D
## 繞自己 X 軸慢慢轉的附件（水車輪子）

var speed := 0.5


func _process(delta: float) -> void:
	rotate_object_local(Vector3.RIGHT, speed * delta)
