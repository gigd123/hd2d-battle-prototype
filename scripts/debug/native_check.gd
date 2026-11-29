extends SceneTree
## C++ 戰場運算引擎的接口檢查（第 0.5 步）：
##   godot --headless --path . -s res://scripts/debug/native_check.gd
## 檢查：類別能否載入、批次傳陣列的成本、亂數可重現、同一場戰鬥的畫面資料兩版一致（另見 --sim=check）。


func _init() -> void:
	if not ClassDB.class_exists("BattleSim"):
		print("[native] 找不到 BattleSim：這個平台沒有編譯 C++ 檔案，遊戲會自動用 GDScript 版")
		quit(1)
		return
	var sim: Object = ClassDB.instantiate("BattleSim")
	print("[native] 載入成功：", sim.call("version"))
	# 1) 批次傳遞：一次把 N 個位置交給 C++、拿回 N 個結果；和逐筆呼叫比較
	for n in [1000, 5000]:
		var pos := PackedVector3Array()
		pos.resize(n)
		for i in n:
			pos[i] = Vector3(i, 0, i * 0.5)
		var t0 := Time.get_ticks_usec()
		var reps := 200
		var out: PackedFloat32Array
		for r in reps:
			out = sim.call("bench_roundtrip", pos)
		var batch_us := float(Time.get_ticks_usec() - t0) / reps
		var ok: bool = out.size() == n and is_equal_approx(out[n - 1], (n - 1) * 1.5)
		# 對照：每個士兵各呼叫一次（規格禁止的寫法）
		var one := PackedVector3Array([Vector3.ZERO])
		t0 = Time.get_ticks_usec()
		for i in n:
			sim.call("bench_roundtrip", one)
		var single_us := float(Time.get_ticks_usec() - t0)
		print("[native] %d 個士兵：批次一次呼叫 %.1f 微秒（結果%s）；逐筆呼叫 %d 次共 %.0f 微秒" % [n, batch_us, "正確" if ok else "錯誤", n, single_us])
	# 2) 亂數：同一種子兩次結果相同、不同種子結果不同
	var a := _rolls(sim, 12345)
	var b := _rolls(sim, 12345)
	var c := _rolls(sim, 54321)
	print("[native] 亂數可重現：%s　不同種子不同：%s　前 3 個：%s" % [str(a == b), str(a != c), str(a.slice(0, 3))])
	quit(0)


func _rolls(sim: Object, s: int) -> PackedFloat64Array:
	sim.call("seed_rng", s)
	var r := PackedFloat64Array()
	for i in 1000:
		r.append(sim.call("randf"))
	return r
