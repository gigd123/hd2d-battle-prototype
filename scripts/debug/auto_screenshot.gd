extends Node
## 開發用：命令列加上 `-- --screenshot=路徑.png [--screenshot-frames=180]`
## 會在指定幀數後存一張畫面截圖並結束程式（用於自動化檢查畫面）。
## --screenshot-fast：最後 12 幀以前不畫 3D 畫面（軟體繪圖很慢，快轉到打起來再拍）
## --screenshot-at=x,y,z：鏡頭固定看著這一點（攻城戰拍城門、雲梯用）
## --screenshot-cam=距離,俯角,水平角：拍之前把鏡頭轉到指定的樣子（觀戰時鎖定戰場中央）

var path := ""
var frames := 180
var _count := 0


func _process(_delta: float) -> void:
	_count += 1
	if "--screenshot-fast" in OS.get_cmdline_user_args():
		get_viewport().disable_3d = _count <= frames - 12
	if _count > frames - 12:
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--screenshot-cam="):
				var v := a.get_slice("=", 1).split_floats(",")
				var rig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
				if rig and v.size() == 3:
					rig.distance = v[0]
					rig.pitch_deg = v[1]
					rig.yaw = deg_to_rad(v[2])
			elif a.begins_with("--screenshot-at="):
				var at := a.get_slice("=", 1).split_floats(",")
				var rig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
				if rig and at.size() == 3:
					rig.auto_orbit = true
					rig.auto_orbit_speed = 0.0
					rig.auto_orbit_center = Vector3(at[0], at[1], at[2])
					rig.set("_focus", rig.auto_orbit_center)
	if _count == frames:
		var img := get_viewport().get_texture().get_image()
		img.save_png(path)
		print("[auto_screenshot] saved ", path)
		get_tree().quit()
