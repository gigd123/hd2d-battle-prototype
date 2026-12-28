class_name RoomDoor
extends Node3D
## 站在旁邊按互動鍵會做一件事的點：城鎮裡「進入大廳／旅店」的門、室內「離開」的門、可以搭話的人。
## 提示與按鍵走 Interaction 的通用群組。之後的對話、任務、招募把 act 換掉就好。

var text := ""
var act := Callable()
var reach := 2.4
var mounted_ok := false              # 騎著馬也能用（城門）


static func make(t: String, at: Vector3, r: float, cb: Callable) -> RoomDoor:
	var n := RoomDoor.new()
	n.text = t
	n.position = at
	n.reach = r
	n.act = cb
	n.add_to_group(Interaction.GROUP)
	return n


func interact_text(_player) -> String:
	return text


func interact_range() -> float:
	return reach


func interact(_player) -> void:
	act.call()
