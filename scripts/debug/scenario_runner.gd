extends Node
## 開發用自動腳本：模擬按鍵操作並在指定時間截圖，用於沒有人操作時檢查功能。
## 用法：godot --path . -- --scenario=ride --shots=/某資料夾
## 每一步是 [開始秒數, 動作, 參數]。

var _kb := {}
var shots_dir := "user://scenario_shots"
var steps: Array = []
var _t := 0.0
var _i := 0
var _held: Array[StringName] = []
var _follow_cam := false
var _qs := [0.0, 0.0, 0.0, 0.0]


func setup(scenario: String) -> void:
	match scenario:
		"ride":
			steps = [
				[0.5, "shot", "00_start"],
				[0.6, "hold", "move_right"],      # 往馬走（馬在玩家右側 +X）
				[1.0, "release", "move_right"],
				[1.1, "tap", "mount"],
				[1.7, "shot", "01_mounted"],
				[1.8, "hold", "move_forward"],
				[1.8, "hold", "sprint"],
				[4.0, "shot", "02_gallop"],
				[4.1, "tap", "attack"],
				[4.42, "shot", "03_swing"],
				[4.6, "hold", "move_left"],
				[6.0, "shot", "04_turning"],
				[6.1, "release", "move_left"],
				[7.5, "shot", "05_battle"],
				[7.6, "tap", "attack"],
				[8.0, "release", "move_forward"],
				[8.0, "release", "sprint"],
				[9.5, "tap", "mount"],
				[10.0, "shot", "06_dismounted"],
				[10.2, "quit", ""],
			]
		"siege":
			# 攻城戰：玩家不操作，每 10 秒印一次戰況，分出勝負或時間到就結束
			for k in range(1, 62):
				steps.append([k * 10.0, "report", ""])
			steps.append([620.0, "quit", ""])
		"siege_shots":
			# 攻城戰截圖：俯瞰城牆與雲梯、攻城槌、牆頂近景
			steps = [
				[0.2, "overview_at", "6,-6,44,-2.2"],
				[3.0, "shot", "s01_overview"],
				[20.0, "shot", "s02_assault"],
				[21.0, "overview_at", "4,-20,22,-2.0"],
				[40.0, "shot", "s03_ladders"],
				[41.0, "overview_at", "2,0,20,-2.5"],
				[70.0, "shot", "s04_ram"],
				[71.0, "report", ""],
				[71.5, "quit", ""],
			]
		"belfry_shots":
			# 攻城塔（配 --engines=belfry:0）：推進中、靠牆後從城外斜後方、從城內往外
			steps = [
				[0.2, "camview", "-10,-30,26,-0.9,38"], [0.3, "render", "0"],
				[21.5, "render", "1"], [22.0, "shot", "b1_push"],
				[22.1, "camview", "4,-30,24,-0.8,38"], [22.2, "render", "0"],
				[45.5, "render", "1"], [46.0, "shot", "b2_dock"],
				[46.1, "camview", "9,-30,20,1.1,48"],
				[48.0, "shot", "b3_wall"],
				[48.2, "quit", ""],
			]
		"moat_shots":
			# 護城河（配 --engines=moat）：正在填、橋與城門、填好以後
			steps = [
				[0.2, "camview", "-4,-22,30,-0.9,40"], [0.3, "render", "0"],
				[13.5, "render", "1"], [14.0, "shot", "m1_fill"],
				[14.1, "camview", "-3,2,26,-0.7,36"], [14.2, "render", "0"],
				[39.5, "render", "1"], [40.0, "shot", "m2_bridge"],
				[40.1, "camview", "-3,-14,34,-1.2,42"],
				[42.0, "shot", "m3_filled"],
				[42.2, "quit", ""],
			]
		"catapult_shots":
			# 投石機（配 --engines=catapult）：投石機與人手、落點的影子
			steps = [
				[0.2, "camview", "-41,-22,14,-0.6,34"], [0.3, "render", "0"],
				[0.4, "stoneshots", "16,-1.1,46"],
			]
		"rocks_shots":
			# 城門上方的落石（配 --siege=defend）：石堆與提示、落下的影子、砸到；玩家自己推一顆
			steps = [[0.2, "render", "0"], [0.4, "rockshots", "15,-1.0,40"]]
		"town_wall_shots":
			# 兩段式攻城第一段（配 --siege=attack --siege-layout=a_town）：全景、雲梯、城內
			steps = [
				[0.2, "camview", "10,-8,62,-0.9,30"], [1.0, "shot", "w1_wide"], [1.1, "render", "0"],
				[44.5, "render", "1"], [45.0, "shot", "w2_climb"],
				[45.1, "camview", "10,-26,26,-1.2,38"], [45.6, "shot", "w3_ladders"],
				[45.7, "camview", "20,0,40,1.2,42"], [46.2, "shot", "w4_inside"],
				[46.3, "abandon_walls", ""], [50.0, "shot", "w5_lost"],
				[50.2, "quit", ""],
			]
		"street_shots":
			# 街道戰（配 --streets --siege-layout=a_town）：開場、街口、廣場
			steps = [
				[0.2, "camview", "34,4,62,-1.35,52"], [1.0, "shot", "s1_start"], [1.1, "render", "0"],
				[9.5, "render", "1"], [10.0, "camview", "22,0,24,-1.57,34"], [10.4, "shot", "s2_street"], [10.5, "render", "0"],
				[17.0, "render", "1"], [17.2, "camview", "42,8,30,-1.2,40"], [17.7, "shot", "s3_plaza"],
				[17.8, "camview", "42,8,34,1.3,40"], [18.3, "shot", "s4_defend"],
				[24.0, "camview", "44,10,46,-0.6,48"], [24.5, "shot", "s5_melee"],
				[24.7, "quit", ""],
			]
		"ladder_angles":
			# 雲梯各角度截圖（2026-12-19 檢查梯上士兵時有時無、斜角變扁）：三道雲梯，城內往外（Leo 影片的角度）與城外往內
			steps = [[0.2, "camview", "4,-14,26,1.5708,50"]]
			var t0 := 30.0
			var k := 0
			for lz in [-30.0, -14.0, 18.0]:
				for pv in [[1.35, 50.0], [1.75, 58.0], [1.5708, 68.0], [-1.2, 55.0]]:
					steps.append([t0 + k * 0.5, "camview", "6,%f,24,%f,%f" % [lz, pv[0], pv[1]]])
					steps.append([t0 + k * 0.5 + 0.4, "shot", "a%02d_z%d_yaw%.1f_p%d" % [k, int(lz), pv[0], int(pv[1])]])
					k += 1
			steps.append([t0 + k * 0.5 + 0.5, "quit", ""])
		"ladder_inside":
			# 清掉守軍（用 --siege=attack），攻方自由爬梯，從城內往外看梯子上的人（2026-12-19）
			steps = [[0.2, "camview", "6,-14,24,1.5708,50"]]
			for ck in 20:
				steps.append([12.0 + ck * 1.0, "clear_ladder_tops", ""])
			var ik := 0
			for pv in [[26.0, 1.4, 56.0], [27.0, 1.75, 60.0], [28.0, 1.4, 56.0], [29.0, 1.75, 60.0], [30.0, 1.4, 56.0], [31.0, 1.75, 60.0], [32.0, 1.4, 56.0]]:
				steps.append([pv[0], "camview", "5,-14,30,%f,%f" % [pv[1], pv[2]]])
				steps.append([pv[0] + 0.4, "shot", "i%02d_t%d_p%d" % [ik, int(pv[0]), int(pv[2])]])
				ik += 1
			steps.append([33.0, "quit", ""])
		"edge_view":
			# 斜角俯視時畫面邊緣的人（2026-12-19 Leo 截圖：左下角的人斜斜扁扁一條）
			steps = []
			var ek := 0
			for pv in [[45.0, 18.0], [60.0, 18.0], [70.0, 14.0]]:
				steps.append([1.0 + ek * 0.6, "camview", "%f,0,%f,-1.5708,%f" % [-37.0, pv[1], pv[0]]])
				steps.append([1.0 + ek * 0.6 + 0.4, "shot", "e%02d_p%d" % [ek, int(pv[0])]])
				ek += 1
			steps.append([1.0 + ek * 0.6 + 0.5, "quit", ""])
		"ladder_queue":
			# 梯腳排隊的人有沒有在繞圈（2026-12-19）：每 2 秒印梯腳 6 m 內攻方步兵的平均速度與繞著排隊點轉的切向速度
			for k in range(10, 41):
				steps.append([k * 2.0, "queuestat", ""])
			steps.append([82.5, "queuestat", "sum"])
			steps.append([83.0, "quit", ""])
		"ladder_test":
			steps = [
				[0.2, "teleport", "1,-14"], [0.3, "yaw", "-1.5708"], [0.5, "hold", "move_forward"],
				[1.5, "pos", ""], [2.5, "pos", ""], [3.5, "pos", ""], [4.5, "pos", ""], [4.6, "release", "move_forward"], [5.5, "pos", ""], [5.6, "quit", ""],
			]
		"ramp_ride":
			# 騎馬走坡道上城牆、在牆頂下馬（用 --siege=attack --siege-mopup 啟動）：印出馬與玩家的位置、高度、生命
			steps = [[0.1, "clear_enemies", ""], [0.2, "mount_at", "24,9,-1.5708"], [0.3, "yaw", "1.5708"], [0.5, "hold", "move_forward"]]
			for k in 16:
				steps.append([1.0 + k * 0.5, "rpos", ""])
			steps.append_array([[8.6, "release", "move_forward"], [9.0, "rpos", ""], [9.2, "tap", "mount"],
				[9.5, "rpos", ""], [10.0, "rpos", ""], [11.0, "rpos", ""], [11.5, "quit", ""]])
		"deer_ride":
			# 玩家騎鹿（2026-12-18）：清掉敵人 → 旁邊放一匹 --deer-kind 的空馬（預設 reindeer；warhorse = 戰馬比較）→ 騎走 → 往前奔馳 6 秒印速度
			# → 下馬往前跑 3 秒印速度。用 --terrain=snow 看雪地加成
			var dk := "reindeer"
			for a in OS.get_cmdline_user_args():
				if a.begins_with("--deer-kind="):
					dk = a.get_slice("=", 1)
			steps = [[0.5, "clear_enemies", ""], [0.7, "looseride", dk], [1.2, "yaw", "0"], [1.3, "hold", "move_forward"],
				[7.3, "spdlog", "騎乘"], [7.4, "release", "move_forward"], [9.5, "tap", "mount"], [11.0, "hold", "move_forward"],
				[14.0, "spdlog", "步行"], [14.1, "release", "move_forward"], [14.2, "quit", ""]]
		"deer_look":
			# 鹿的專屬造型（2026-12-19）：配 --setup=res://tools/deer_look.json --terrain=snow。
			# 玩家騎馴鹿、騎雪鹿各拍一張 → 旁邊停一排空的戰馬／馴鹿／雪鹿 → 全軍衝鋒，接敵後的鹿屍與空鹿
			steps = [[0.3, "looseride", "reindeer"], [0.4, "yaw", "1.5708"], [1.4, "shot", "deer_01_player_reindeer"],
				[1.5, "looseride", "snow_deer"], [2.6, "shot", "deer_02_player_snow_deer"],
				[2.7, "loosepark", ""], [3.8, "shot", "deer_03_loose_row"], [4.0, "tap", "order_charge"]]
			for k in 6:
				steps.append([8.0 + k * 4.0, "shot", "deer_%02d_battle" % (4 + k)])
			steps.append([32.5, "quit", ""])
		"markers":
			# 按住 Tab 的敵我標記（2026-12-23）：平常、按住、放開各一張
			steps = [[1.0, "shot", "mk_1_off"], [1.1, "hold", "show_markers"], [1.5, "shot", "mk_2_hold"],
				[1.6, "release", "show_markers"], [2.0, "shot", "mk_3_release"], [2.2, "quit", ""]]
		"mount_look":
			# 坐騎比例與步伐對照（2026-12-23）：配 --setup=res://tools/mount_look.json。
			# 三種坐騎 × 四種俯角 × 四個方向，馬站著（0）或停在奔馳的一格（--mount-frame=1～8）各拍一張
			steps = []
			var mt := 0.3
			var mkinds := PackedStringArray(["warhorse", "reindeer", "snow_deer"])
			for a in OS.get_cmdline_user_args():
				if a.begins_with("--mount-kind="):          # 只拍其中一種
					mkinds = [a.get_slice("=", 1)]
			for mk in mkinds:
				steps.append([mt, "horse_kind", mk])
				for mp in ["8", "20", "35", "55"]:
					for mh in ["2.36", "0.79", "1.57", "3.14"]:
						steps.append([mt + 0.05, "horse_pose", "%s,%s" % [mh, mp]])
						steps.append([mt + 0.45, "shot", "%s_p%s_h%s" % [mk, mp, mh]])
						mt += 0.5
			steps.append([mt + 0.2, "quit", ""])
		"cav_low":
			# 騎兵衝鋒時從斜後、斜前低角度拍（看前腳有沒有踩在地上）：配 --setup=res://tools/cav_vs_sword.json
			steps = []
			for k in 6:
				steps.append([2.0 + k, "cav_cam", ["0.785", "2.356", "3.14"][k % 3]])
				steps.append([2.6 + k, "shot", "cavlow_%d" % k])
			steps.append([9.0, "quit", ""])
		"ram_block":
			# 騎馬從側面、步行從正前方各朝攻城槌衝一次（用 --siege=attack 啟動）：應該被車身擋住，不能穿過去
			steps = [[0.1, "mount_at", "-37,9,0"], [0.2, "yaw", "0"], [0.3, "hold", "move_forward"]]
			for k in 8:
				steps.append([0.8 + k * 0.5, "rpos", ""])
			steps.append_array([[4.8, "release", "move_forward"], [5.0, "tap", "mount"], [6.0, "teleport", "-29,0"],
				[6.2, "hold", "move_forward"]])
			for k in 6:
				steps.append([6.6 + k * 0.5, "rpos", ""])
			steps.append([9.8, "quit", ""])
		"ramp_drop":
			# 在坡道中段下馬（兩側懸空）：人應該從坡道邊掉下去並受摔傷
			steps = [[0.1, "clear_enemies", ""], [0.2, "mount_at", "15.5,9,-1.5708,4.6"], [0.3, "yaw", "1.5708"],
				[1.5, "rpos", ""], [1.6, "tap", "mount"], [2.0, "hold", "move_left"], [2.8, "release", "move_left"]]
			for k in 8:
				steps.append([1.7 + k * 0.25, "rpos", ""])
			steps.append([4.0, "quit", ""])
		"siege_video":
			# 攻城戰展示影片：前半玩家當守城方（牆頂守雲梯），後半當攻城方（跟著大軍爬梯上牆）
			# 用 --siege=defend 啟動
			steps = [
				[0.0, "overview_at", "6,-8,40,-2.0"], [0.05, "caption", "攻城戰・守城方（200 人）：城牆、城門、三道雲梯"],
				[0.1, "teleport_wall", "-12.2"],
				[7.0, "playercam", "1.5708,7,24"], [7.1, "caption", "玩家守在第二道雲梯的梯頂"],
			]
			for k in 32:
				steps.append([13.0 + k * 0.6, "tap", "attack"])
			steps.append_array([
				[33.0, "siege_side", "attack"],
				[33.2, "overview_at", "-14,-4,38,-0.9"], [33.25, "caption", "攻城戰・攻城方（400 人）：攻城槌推向城門，步兵分三路爬梯"],
				[33.3, "teleport", "-21,-14.6"],
				[39.0, "playercam", "-1.5708,6.5,20"], [39.1, "caption", "玩家跟著步兵衝向雲梯"],
				[39.2, "hold", "move_forward"], [39.2, "hold", "sprint"],
				[42.6, "release", "sprint"],
				[43.5, "caption", "雲梯很陡，爬上去約 6 秒；梯頂有敵人就得先打下來"],
				[50.0, "release", "move_forward"],
			])
			for k in 15:
				steps.append([50.3 + k * 0.6, "tap", "attack"])
			steps.append_array([[59.5, "report", ""], [60.0, "quit", ""]])
		"field_video":
			# 野戰展示影片：五種場地輪流，每段換一類武器（騎槍、單手劍盾、弓、雙手斧、雙手錘、大劍）
			_field_seg(0.0, "plains", 1, "騎馬持長槍衝鋒", "mounted")
			_field_seg(13.0, "forest", 0, "單手劍＋盾：出手快、一次最多砍 3 人，右鍵舉盾", "sword")
			_field_seg(26.0, "hills", 11, "弓：按住拉弓、放開射出；先第三人稱肩後瞄準，再切第一人稱", "bow")
			_field_seg(42.0, "river", 6, "雙手長柄斧：攻擊距離長、傷害高", "melee")
			_field_seg(55.0, "snow", 9, "雙手短柄錘：重擊、擊退強", "melee")
			_field_seg(68.0, "plains", 2, "大劍：範圍大、傷害高、沒有盾，只能用劍格擋", "great")
			steps.append([81.0, "quit", ""])
		"hero":
			# 英雄「孤鴻」：J 切成英雄 → 傳送到敵陣前 → 往前走進敵陣連續出手（掃、掃、刺）；印出每招命中人數
			steps = [[1.0, "cam", "12"], [1.2, "hero", "on"], [1.3, "herolog", ""], [1.4, "warp", "14"],
				[1.6, "shot", "h00_hero"], [1.8, "hold", "move_forward"]]
			for k in 22:
				steps.append([3.0 + k * 0.85, "tap", "attack"])
			steps += [[3.62, "shot", "h01_sweep"], [5.33, "shot", "h02_sweep"], [7.0, "release", "move_forward"],
				[9.0, "shot", "h03_melee"], [12.0, "shot", "h04_melee"], [22.0, "herolog", "report"], [22.1, "report", ""], [22.2, "quit", ""]]
		"skill_fx":
			# 戰士型指揮官特效（用 --cmd=1,1 啟動）：傳送到敵陣前、往前走，放戰吼（E）再連放猛擊（F），沿途截圖
			steps = [[1.0, "cam", "16"], [1.4, "warp", "9"], [1.6, "shot", "k00_before"], [1.8, "hold", "move_forward"],
				[3.0, "release", "move_forward"], [3.2, "tap", "skill_1"],
				[3.35, "shot", "k01_shout"], [3.6, "shot", "k02_shout"], [4.0, "shot", "k03_shout"],
				[4.6, "warp", "1.6"], [5.1, "tap", "skill_2"],
				[5.16, "shot", "k04_strike"], [5.35, "shot", "k05_strike"], [6.2, "shot", "k06_strike"],
				[9.0, "warp", "1.6"], [9.3, "tap", "skill_2"], [9.36, "shot", "k07_strike"], [9.6, "shot", "k08_strike"],
				[14.0, "report", ""], [14.1, "quit", ""]]
		"slam":
			# 猛擊改版（2026-12-07，用 --cmd=1,1 啟動）：前方沒人也能放 → 拿弓不能放 → 衝進敵陣前砸地（舉起、砸地、擊退截圖、量擊退距離）
			steps = [[1.0, "cam", "10"], [1.4, "warp", "14"], [1.6, "tap", "skill_2"], [1.75, "shot", "m00_raise_empty"],
				[2.2, "shot", "m01_slam_empty"], [2.4, "toast", ""], [2.6, "bowcheck", ""],
				[6.0, "warp", "1.5"], [6.05, "kbprobe", ""], [6.1, "tap", "skill_2"], [6.3, "shot", "m02_raise"],
				[6.5, "shot", "m02b_sweep"], [6.62, "shot", "m03_impact"], [6.7, "shot", "m03b_follow"], [6.75, "toast", ""], [6.95, "kbreport", ""], [7.2, "shot", "m04_knockback"], [7.3, "kbreport", ""],
				# 互動提示：靠近自己的馬 → 靠近敵方空馬（騎走）→ 騎馬往下看出現下馬
				[8.0, "warp", "16"], [8.1, "horsebeside", ""], [8.5, "shot", "m05_prompt_mount"], [8.6, "prompt", ""],
				[8.8, "foeloose", ""], [9.2, "shot", "m06_prompt_foe"], [9.3, "prompt", ""], [9.4, "tap", "interact"],
				[10.2, "prompt", ""], [10.3, "pitch", "62"], [10.6, "shot", "m07_prompt_dismount"], [10.7, "prompt", ""],
				[11.0, "report", ""], [11.1, "quit", ""]]
		"skill_anim":
			# 技能動作與馬倒地（用 --cmd=1,1 啟動）：步行戰吼、猛擊 → 騎馬戰吼、猛擊 → 馬被打死倒地 → 電腦主將戰吼／猛擊 → 士兵的馬倒地
			steps = [[1.0, "cam", "8"], [1.2, "nofollowcam", ""], [1.4, "warp", "7"], [1.6, "shot", "s00_before"],
				[1.8, "skill", "shout"], [2.1, "shot", "s01_warcry"], [2.5, "shot", "s02_warcry"],
				[3.4, "warp", "3"], [3.6, "skill", "strike"], [3.62, "shot", "s03_slam"], [3.75, "shot", "s04_slam"],
				[5.0, "warp", "9"], [5.1, "horsehere", ""], [5.2, "mount", ""], [5.6, "skill", "shout"], [5.9, "shot", "s05_ride_warcry"],
				[6.3, "shot", "s06_ride_warcry"], [7.4, "warp", "3.5"], [7.5, "horsehere", ""], [7.6, "mount", ""], [7.8, "skill", "strike"],
				[7.82, "shot", "s07_ride_slam"], [7.95, "shot", "s08_ride_slam"],
				[9.0, "warp", "9"], [9.1, "horsehere", ""], [9.2, "mount", ""], [9.5, "horsekill", ""],
				[9.7, "shot", "s09_horse_fall"], [10.2, "shot", "s10_horse_fall"], [11.0, "shot", "s11_horse_dead"],
				[11.8, "cam", "11"], [12.0, "lordcam", ""], [12.2, "skill", "lord_shout"], [12.5, "shot", "s12_lord_warcry"], [12.6, "lordcheck", ""],
				[13.4, "skill", "lord_strike"], [13.45, "shot", "s13_lord_slam"], [13.5, "lordcheck", ""],
				[14.3, "cam", "14"], [14.5, "cavhorses", "6"], [14.8, "shot", "s14_cav_fall"], [15.6, "shot", "s15_cav_dead"],
				[16.0, "report", ""], [16.1, "quit", ""]]
		"loose_horse":
			# 空馬與落馬動作：打死己方前 8 名騎兵的騎士（馬留下來狂奔、閒晃、吃草）→ 打死另外 4 匹馬（騎士摔倒再爬起）
			# → 空馬走向落馬騎兵、重新上馬 → 玩家的馬被打死、騎走旁邊的空馬
			steps = [[1.0, "cam", "16"], [1.2, "nofollowcam", ""], [1.4, "cavriders", "8"], [1.6, "shot", "l00_riders_dead"],
				[2.6, "shot", "l01_loose_flee"], [9.0, "shot", "l02_loose_calm"], [9.2, "cavhorses_own", "4"],
				[9.35, "shot", "l03_fall"], [9.75, "shot", "l04_fall"], [10.15, "shot", "l05_getup"], [10.5, "shot", "l06_getup"],
				[11.0, "shot", "l07_up"], [16.0, "shot", "l08_seek"], [22.0, "shot", "l09_remount"], [22.1, "looselog", ""],
				[22.5, "playertake", ""], [23.2, "shot", "l10_player_take"], [23.3, "looselog", ""], [23.4, "quit", ""]]
		"battle":
			# 玩家完全不操作，觀察戰鬥能否自行分出勝負（每 10 秒印一次戰況）
			for k in range(1, 25):
				steps.append([k * 10.0, "report", ""])
			steps.append([240.0, "quit", ""])
		"command":
			# 騎馬中下命令：衝鋒 → 跟隨 → 集結，並截圖
			steps = [
				[0.1, "cam", "26"],
				[0.6, "hold", "move_right"], [1.0, "release", "move_right"], [1.1, "tap", "mount"],
				[1.8, "tap", "order_charge"], [2.0, "hold", "move_forward"], [3.5, "hold", "sprint"],
				[6.0, "shot", "10_charge"], [6.5, "tap", "attack"], [7.0, "tap", "attack"],
				[8.0, "shot", "11_melee"], [8.5, "tap", "order_follow"], [9.0, "hold", "move_left"],
				[11.0, "shot", "12_follow"], [11.5, "release", "move_left"], [12.0, "tap", "order_hold"],
				[14.0, "shot", "13_hold"], [14.0, "report", ""], [14.2, "quit", ""],
			]
		"demo":
			# 展示影片：上馬 → 下令衝鋒 → 奔馳衝入敵陣連續揮擊 → 回轉再衝 → 下令跟隨 → 下馬
			steps = [
				[0.0, "cam", "20"], [0.0, "followcam", ""], [0.8, "tap", "mount"],
				[1.8, "tap", "order_charge"], [2.0, "hold", "move_forward"], [2.8, "hold", "sprint"],
				[5.40, "tap", "attack"],
				[6.06, "tap", "attack"],
				[6.72, "tap", "attack"],
				[7.38, "tap", "attack"],
				[8.04, "tap", "attack"],
				[8.70, "tap", "attack"],
				[9.0, "release", "move_forward"],
				[9.0, "hold", "move_back"],
				[10.6, "release", "move_back"],
				[10.6, "hold", "move_forward"],
				[11.60, "tap", "attack"],
				[12.26, "tap", "attack"],
				[12.92, "tap", "attack"],
				[13.58, "tap", "attack"],
				[14.24, "tap", "attack"],
				[14.90, "tap", "attack"],
				[15.2, "tap", "order_follow"],
				[15.4, "release", "sprint"],
				[17.5, "release", "move_forward"],
				[19.0, "tap", "mount"],
				[20.5, "tap", "attack"],
				[22.0, "report", ""], [22.1, "quit", ""],
			]
		"feedback":
			# 試玩回饋修正展示：邊打邊退、受擊反應、遮擋淡化、俯視比例與行軍、雪地騎馬貼地
			steps = [
				[0.0, "camp", "10,28"], [0.3, "hold", "move_back"],
				[0.5, "tap", "attack"], [1.0, "shot", "f01_back_attack"], [1.2, "tap", "attack"], [1.9, "tap", "attack"],
				[2.7, "release", "move_back"],
				[3.0, "hurt", "16"], [3.08, "shot", "f02_hurt"], [3.7, "hurt", "12"], [4.5, "hurt", "20"],
				[5.4, "occlude", ""], [6.2, "shot", "f03_occlusion"], [6.4, "hold", "move_left"], [7.6, "release", "move_left"],
				[8.0, "shot", "f03b_out_of_tree"],
				[8.5, "tap", "order_follow"], [8.6, "camp", "24,62"], [9.0, "hold", "move_forward"],
				[12.5, "shot", "f04_topdown_march"], [14.0, "release", "move_forward"],
				[14.5, "terrain", "snow"], [14.8, "camp", "8,14"], [15.0, "tap", "mount"], [15.6, "followcam", ""],
				[15.8, "hold", "move_left"], [16.4, "hold", "sprint"],
				[19.0, "release", "sprint"], [19.5, "shot", "f05_horse_snow"], [20.5, "release", "move_left"],
				[21.8, "shot", "f06_horse_snow_stop"], [22.3, "quit", ""],
			]
		"cavalry":
			# 騎兵特寫：我軍右翼騎兵迎面衝向鏡頭，看馬的朝向與轉彎
			steps = [
				[0.0, "overview_at", "0,-22,30,1.2"], [0.3, "charge", ""],
				[4.0, "shot", "cav_01"], [7.0, "shot", "cav_02"], [10.0, "shot", "cav_03"], [12.0, "quit", ""],
			]
		"orders":
			# 部隊指揮：選兵種、換陣型、移動到準心處、前進、攻擊指定敵隊、保持陣型；每步印出指揮狀態
			steps = [
				[0.2, "camp", "30,40"], [0.5, "cmd", ""],
				[1.0, "tap", "select_inf"], [1.1, "tap", "form_wedge"], [1.5, "cmd", ""],
				[2.0, "tap", "select_arc"], [2.1, "tap", "toggle_keep"], [2.2, "tap", "order_advance"], [3.0, "cmd", ""],
				[3.5, "tap", "select_cav"], [3.6, "tap", "order_move"], [4.0, "cmd", ""], [9.0, "cmd", ""],
				[9.5, "shot", "o01_moves"],
				[10.0, "tap", "select_all"], [10.1, "tap", "order_follow"], [10.2, "hold", "move_left"], [13.0, "release", "move_left"],
				[13.5, "cmd", ""], [13.6, "shot", "o02_follow"],
				[14.0, "tap", "select_inf"], [14.1, "tap", "order_attack"], [14.5, "cmd", ""],
				[15.0, "tap", "select_cav"], [15.1, "tap", "order_charge"], [20.0, "cmd", ""], [20.1, "shot", "o03_attack"],
				[20.5, "report", ""], [20.6, "quit", ""],
			]
		"shieldwall":
			# 盾牆：選步兵 → 0 盾牆 → 每 6 秒前進 15 公尺迎著敵方弓兵走；中途截圖、每 10 秒印戰況
			steps = [[0.3, "tap", "select_inf"], [0.5, "tap", "form_shieldwall"], [1.0, "cmd", ""]]
			for k in range(8):
				steps.append([2.0 + k * 6.0, "tap", "order_advance"])
			steps.append_array([[3.0, "cmd", ""], [12.0, "overview_at", "0,0,34,-2.0"], [18.0, "shot", "sw_01"], [26.0, "shot", "sw_02"], [34.0, "shot", "sw_03"]])
			for k in range(1, 13):
				steps.append([k * 10.0, "report", ""])
			steps.append([121.0, "quit", ""])
		"shieldwall_view":
			# 盾牆近看：選步兵 → 0 盾牆，原地守著，鏡頭從敵方那側近看隊伍正面的盾（可配 --setup= 指定編成）
			steps = [[0.3, "tap", "select_inf"], [0.5, "tap", "form_shieldwall"], [1.0, "cmd", ""],
				[1.2, "overview_at", "-15,0,11,1.15"], [5.0, "shot", "swv_01"], [5.2, "overview_at", "-15,6,9,0.6"],
				[9.0, "shot", "swv_02"], [9.2, "overview_at", "-15,-6,9,1.7"], [13.0, "shot", "swv_03"], [13.5, "cmd", ""], [14.0, "quit", ""]]
		"jitter":
			# 抖動量測：記錄士兵「畫面上的位置」（含內插）逐幀的二階差分（加速度），數字越大越抖。
			# 用 --setup= 或 --per-side= 開野戰，玩家觀戰；量 3～12 秒（電腦列隊推進、接敵）
			steps = [[3.0, "jitter_on", ""], [12.0, "jitter_off", ""], [12.1, "quit", ""]]
		"pass_test":
			# 騎馬擦身命中測試（直接擺位置，不靠自動駕駛）：每一輪把一個敵兵放在前方 30 公尺、
			# 馬全速朝 +X 衝，側向距離與放開距離隨機；記錄每一輪有沒有砍中。--ride-weapon=編號
			steps = [[0.05, "isolate", ""], [0.2, "mount", ""], [0.5, "passtest", ""], [400.0, "quit", ""]]
		"ride_solo":
			# 跟 ride_hits 一樣，但先把戰場清成稀疏的單兵（藍軍全部移除、紅軍只留每隊 1 人、原地不動），
			# 每次擦身的側向距離與放開時機隨機（模擬真人手感），看有幾成能砍中
			steps = [
				[0.05, "isolate", ""], [0.2, "hitlog", ""], [0.3, "tap", "mount"], [1.6, "aimbot", "ridepass"],
				[1.6, "hold", "move_forward"], [90.0, "ridereport", ""], [90.1, "quit", ""],
			]
		"foot_stop":
			# 玩家步行拿長槍（或 --ride-weapon=編號）迎擊衝鋒的騎兵：每輪把一個紅軍騎兵擺在正前方 30 公尺、全速朝玩家衝，
			# 玩家在馬進到約 3.6 公尺時出手；印出「出手幾次、刺中幾次、把馬截停幾次、被撞幾次」
			steps = [[0.05, "isolate", ""], [0.3, "footstop", ""], [400.0, "quit", ""]]
		"shield_test":
			# 玩家的盾牌耐久（2026-12-08）：直接呼叫 take_damage 檢查完全格擋、耐久、破盾傷害與反應、盾破後改武器格擋、背後不擋、
			# 長槍截停照舊減傷但扣耐久、箭只扣耐久；印出每一項的預期值與實際值，最後一行 PASS／FAIL
			steps = [[0.05, "isolate", ""], [0.3, "shieldtest", ""], [1.0, "quit", ""]]
		"growth_bench":
			# 人物成長量測（2026-12-17）：玩家自動駕駛打一整場野戰（要搭配 --print-results，分出勝負時印結算＋成長行）。
			# --bot=casual|active|expert（一般／積極／高手：出手間隔、找敵距離、會不會先挑落單或正在跟別人打的敵人、低血退後）
			# --gb-weapon=sword|greatsword|spear|axe_ts|bow（--hero 用孤鴻斬）。玩家陣亡會重生
			steps = [[0.3, "gbstart", ""], [900.0, "quit", ""]]
		"near_archers":
			# 玩家衝進敵方遠程兵裡（2026-12-24）：--na-mode=foot（步行砍）|stand（步行站著挨打）|ride（騎馬停在旁邊）|pass（騎馬來回穿過）。
			# 印出離玩家 3 公尺內的遠程兵：以玩家為目標、拿出副武器、還在射別人 各佔幾成，和玩家每秒受到的傷害
			steps = [[0.4, "nearstart", ""], [40.0, "nearreport", ""], [40.1, "quit", ""]]
		"aim_view_shots":
			# 弓的準心（2026-12-22）：拉弓不放，剛開始／收縮中／收緊／手痠散開各截一張，再切第一人稱截一張。弓術用 --skills=archery:N
			steps = [[0.2, "isolate", ""], [0.25, "weapon", str(WeaponDefs.index_of("bow"))], [0.3, "playercam", "-1.5708,6.5,8"],
				[0.5, "hold", "attack"], [0.75, "shot", "a0_start"], [1.1, "shot", "a1_shrink"], [2.0, "shot", "a2_steady"], [6.5, "shot", "a3_tired"],
				[6.6, "release", "attack"], [7.8, "hold", "aim_view"], [7.95, "release", "aim_view"], [8.1, "hold", "attack"], [9.6, "shot", "a4_first_person"], [9.8, "quit", ""]]
		"hero_wear":
			# 凌鎮嶽換穿盔甲、頭盔（試做，2026-12-31）：原本、騎士整套、不戴盔、混搭，各拍站著、背面、揮刀、騎馬；印出圖層與顯示卡用量
			steps = [[0.3, "hero", "on"]]
			var wt := 0.6
			var combos := ["guhong,guhong", "a_knight,a_knight", "a_knight,none", "guhong,a_knight"]
			steps += [[0.5, "teleport", "-34,30"], [0.55, "playercam", "0,8,14"]]
			for combo: String in combos:
				var tag := combo.replace(",", "+")
				steps += [[wt, "wear", combo], [wt + 0.1, "wear_face", "0.5"], [wt + 0.3, "shot", tag + "_1front"],
					[wt + 0.4, "wear_face", "2.6"], [wt + 0.6, "shot", tag + "_2back"],
					[wt + 0.7, "wear_face", ""], [wt + 0.8, "tap", "attack"], [wt + 1.1, "shot", tag + "_3swing"]]
				wt += 2.2
			steps += [[wt, "mount_at", "-34,30,0"], [wt + 0.1, "playercam", "0,9,8"], [wt + 0.2, "wear_face", "1.0"]]
			wt += 0.4
			for combo: String in combos:
				steps += [[wt, "wear", combo], [wt + 0.2, "shot", combo.replace(",", "+") + "_4ride"]]
				wt += 0.3
			steps.append([wt, "quit", ""])
		"hero_bow":
			# 孤鴻的震天弓（2026-12-24）：換弓、對敵陣連射（命中數看 report）
			steps = [[0.5, "hero", "on"], [0.7, "hold", "switch_weapon"], [0.9, "release", "switch_weapon"], [1.0, "teleport", "-10,2"], [1.1, "charge_team", "1"],
				[1.2, "playercam", "-1.5708,6.5,8"], [1.3, "shot", "hb0_hold"], [1.4, "aimbot", "on"]]
			for k in 8:
				steps += [[2.0 + k * 1.6, "hold", "attack"], [3.1 + k * 1.6, "release", "attack"]]
			steps += [[2.9, "shot", "hb1_draw"], [3.2, "shot", "hb2_release"], [15.0, "report", ""], [15.1, "quit", ""]]
		"hero_bow_ride":
			# 騎馬拉震天弓
			steps = [[0.5, "hero", "on"], [0.7, "hold", "switch_weapon"], [0.9, "release", "switch_weapon"], [1.0, "tap", "mount"],
				[2.6, "playercam", "-0.6,6.5,8"], [2.8, "hold", "attack"], [4.0, "shot", "hb3_ride"], [4.1, "release", "attack"], [4.4, "quit", ""]]
		"skills_test":
			# 人物技能點數與武器熟練度（2026-12-08）：直接改 GameConfig.char_stats 檢查每項效果、上限、切換英雄、0 點跟原本一樣
			steps = [[0.05, "isolate", ""], [0.3, "skillstest", ""], [1.0, "quit", ""]]
		"strike_test":
			# 玩家步行近戰打士兵：每 0.7 秒把一個紅兵（輪流換小隊）擺到玩家正前方 1.2 公尺、面向玩家，玩家出手一次；
			# 結束時印出每種武器配置「命中幾次、被盾擋下幾次」。--strike-wall：讓紅兵排盾牆（舉盾朝玩家）
			steps = [[0.05, "isolate", ""], [0.3, "striketest", ""], [400.0, "quit", ""]]
		"ride_hits":
			# 騎馬揮砍命中率：上馬全速衝向敵人、從目標右側（或左側）擦身而過，按住攻擊、接近時放開
			# 結束時印出「揮出幾次、命中幾次」。武器用 --ride-weapon=編號（預設 0 單手劍）
			steps = [
				[0.1, "charge_team", "1"], [0.2, "hitlog", ""], [0.3, "tap", "mount"], [1.6, "aimbot", "ridepass"],
				[1.6, "hold", "move_forward"], [60.0, "ridereport", ""], [60.1, "quit", ""],
			]
		"couch_shots":
			# 平舉騎槍與方盾舉盾的動作圖（2026-12-10）：配 --setup=res://tools/lance_vs_pavise_mix.json，雙方衝鋒，
			# 鏡頭跟著正在平舉的騎兵（沒有就跟全部騎兵）的中心，每 0.6 秒截一張
			steps = [[1.0, "charge", ""], [1.1, "follow_couch", "13"]]
			for k in 22:
				var t0 := 2.0 + k * 0.6
				steps.append([t0, "follow_couch", "13"])
				steps.append([t0 + 0.1, "shot", "couch_%02d" % k])
			steps.append([16.0, "quit", ""])
		"weapon_shots":
			# 弩、重弩、投矛、長柄的動作圖（2026-12-13）：配 --setup=res://tools/new_weapons_shots.json，
			# 鏡頭跟著藍軍中心，每 0.5 秒截一張
			steps = [[1.0, "charge_team", "1"]]
			for k in 30:
				var t1 := 2.0 + k * 0.5
				steps.append([t1, "follow_side", "12,0"])
				steps.append([t1 + 0.1, "shot", "wpn_%02d" % k])
			steps.append([18.0, "quit", ""])
		"away_test":
			# 階段 6 驗收「玩家遠離交戰點 60 秒後回來，傷亡持續變化、沒有單位凍住」：
			# 下令衝鋒後把玩家移到地圖角落（離交戰點 80 公尺以上）待 90 秒，每 5 秒印出傷亡與不動的士兵數，最後走回來
			# 用一般開戰設定：--side=blue --per-side=200 --map-size=320
			steps = [[0.5, "tap", "order_charge"], [1.0, "teleport", "-70,-70"], [1.1, "away_probe", ""]]
			for k in range(1, 20):
				steps.append([1.0 + k * 5.0, "away_probe", ""])
			steps.append_array([[91.0, "teleport", "-30,0"], [96.0, "away_probe", ""], [101.0, "away_probe", ""], [101.1, "quit", ""]])
		"idle_test":
			# 戰鬥尾聲發呆檢查：玩家那一方全軍衝鋒後玩家躲到角落，每 5 秒記錄我方「沒潰散、整隊沒有目標也沒在走、離最近的作戰中敵人 30 m 以上」的小隊
			# （守位、等命令的小隊站著不動）。搭配 --print-results --metrics-cap=600 跑到分出勝負
			steps = [[0.5, "tap", "order_charge"], [1.0, "teleport", "-70,-70"]]
			for k in range(1, 121):
				steps.append([1.0 + k * 5.0, "idle_probe", ""])
		"gallop_order":
			# 階段 6 驗收「奔馳中下令，小隊 1 秒內開始執行，交戰中的士兵不會瞬間失去目標」：
			# 先全軍衝鋒，玩家騎馬全速奔馳 4 秒後按 T（跟隨我，預設第 26 秒、已接敵），逐步記錄各小隊命令切換與士兵反應
			# --probe-at=秒數 改變下令時間（例如 6 = 還沒接敵時）；--probe-hold 改按 H（在此集結）
			var at := 26.0
			for a in OS.get_cmdline_user_args():
				if a.begins_with("--probe-at="):
					at = float(a.get_slice("=", 1))
			var act := "order_hold" if OS.get_cmdline_user_args().has("--probe-hold") else "order_follow"
			steps = [[0.3, "mount", ""], [0.5, "tap", "order_charge"], [at - 4.0, "hold", "move_forward"], [at - 4.0, "hold", "sprint"],
				[at, "order_probe", act], [at + 2.5, "release", "move_forward"], [at + 2.5, "release", "sprint"], [at + 3.0, "quit", ""]]
		"spectate":
			# 觀戰鏡頭：切換、截圖、切回
			steps = [
				[0.3, "tap", "order_charge"], [0.5, "tap", "spectate"], [6.0, "shot", "spectate_on"],
				[6.2, "tap", "spectate"], [8.0, "shot", "spectate_off"], [8.2, "quit", ""],
			]
		"terrains":
			# 場地展示：五種場地輪流，每種俯瞰繞場約 7 秒，雙方開場即衝鋒
			var keys := BattleTerrain.TYPE_KEYS
			for k in keys.size():
				var t0 := k * 7.0
				if k > 0:
					steps.append([t0, "terrain", keys[k]])
				steps.append([t0 + 0.2, "overview", "46"])
				steps.append([t0 + 0.3, "charge", ""])
				steps.append([t0 + 6.0, "shot", "terrain_%d_%s" % [k, keys[k]]])
			steps.append([keys.size() * 7.0, "quit", ""])
		_:
			steps = [[0.5, "quit", ""]]
	# 沒有衝刺鍵了（按住 W 自然加速）：舊腳本裡按住／放開 sprint 的步驟略過
	steps = steps.filter(func(st): return not (st[1] in ["hold", "release", "tap"] and st[2] == "sprint"))
	# 依時間排序（同一時間的步驟保持原本順序）
	for k in steps.size():
		steps[k].append(k)
	steps.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[3] < b[3]))


var _aimbot := false
var _aim_target := -1
var _aim_mode := ""
var _auto_atk := true
var _herolog: Array = []
var _hits := 0
var _swings := 0
var _pass_side := 1.0
var _pass_off := 1.3
var _random_pass := false
var _rammed := 0
var _rng := RandomNumberGenerator.new()
var _release_lead := 0.2              # 放開時機：距離 < 攻擊距離＋馬速 × 這個秒數（--ride-lead=）
var _pass_n := 0
var _hitlog: Array = []


var _swing_landed := false
var _swing_hits := 0


func _on_swing(_m) -> void:
	_swings += 1
	_swing_landed = false


func _on_hit(_n, _dmg) -> void:
	_hits += 1
	if not _swing_landed:
		_swing_landed = true
		_swing_hits += 1


func _field_seg(t0: float, terrain: String, weapon_idx: int, caption: String, style: String) -> void:
	var ter_i := BattleTerrain.type_from_key(terrain)
	var add := func(dt: float, a: String, arg: String = ""): steps.append([t0 + dt, a, arg])
	add.call(-0.05, "report", "")
	add.call(0.0, "terrain", terrain)
	add.call(0.15, "overview", "38")
	add.call(0.2, "weapon", str(weapon_idx))
	if style == "bow":
		add.call(0.25, "charge_team", "1")
	else:
		add.call(0.25, "charge", "")
	if style == "mounted":
		add.call(0.4, "tap", "mount")
	add.call(2.8, "playercam", "-1.5708,6.5,14")
	add.call(2.8, "hud_show", "")
	add.call(2.85, "caption", "%s・%s" % [BattleTerrain.TYPE_NAMES[ter_i], caption])
	match style:
		"mounted":
			add.call(3.0, "aimbot", "ride")
			add.call(3.0, "hold", "move_forward")
			add.call(3.6, "hold", "sprint")
			var k := 0
			while 5.0 + k * 0.66 < 12.4:
				add.call(5.0 + k * 0.66, "tap", "attack")
				k += 1
			add.call(12.8, "release", "move_forward")
			add.call(12.8, "release", "sprint")
			add.call(12.85, "aimbot", "off")
		"bow":
			add.call(2.8, "teleport", "-10,2")
			add.call(3.0, "aimbot", "on")
			var tt := 3.4
			var n := 0
			while tt < 15.0:
				if n == 4:
					add.call(tt - 0.2, "tap", "aim_view")
					add.call(tt - 0.15, "caption", "切換第一人稱瞄準（滑鼠中鍵）")
				add.call(tt, "hold", "attack")
				add.call(tt + 0.95, "release", "attack")
				tt += 1.45
				n += 1
			add.call(15.9, "aimbot", "off")
		_:
			# 近戰輔助：自動走向最近的敵人，進入攻擊距離才出手
			add.call(2.8, "teleport", "-12,0")
			add.call(3.6, "aimbot", "melee")
			add.call(12.9, "aimbot", "off")
			if style == "great":
				add.call(8.0, "autoatk", "off")
				add.call(8.1, "caption", "按住攻擊鍵會停在預備姿勢，放開才揮出（傷害不會變高）")
				add.call(8.3, "hold", "attack")
				add.call(9.6, "release", "attack")
				add.call(10.2, "autoatk", "on")
			elif style == "sword":
				add.call(9.0, "autoatk", "off")
				add.call(9.1, "hold", "block")
				add.call(10.3, "release", "block")
				add.call(10.4, "autoatk", "on")


func _update_aimbot() -> void:
	var bf := get_tree().current_scene
	var bm: BattleManager = bf.get("battle")
	var rig: OrbitFollowCamera = bf.get("cam_rig")
	var pl: PlayerController = bf.get("player")
	if bm == null or rig == null or pl == null:
		return
	var pp := pl.global_position
	var bow := _aim_mode == "on"
	var dmin := 9.0 if bow else (7.0 if _aim_mode == "ride" else (10.0 if _aim_mode == "ridepass" else 0.0))
	var lost := _aim_target < 0 or _aim_target >= bm.count or bm.state[_aim_target] == BattleManager.State.DEAD
	if not lost and bm.pos[_aim_target].distance_to(pp) < dmin and _aim_mode != "melee" and _aim_mode != "ridepass":
		lost = true
	if lost or (_aim_mode == "melee" and Engine.get_physics_frames() % 20 == 0):
		_aim_target = -1
		var best := 1e9
		for j in bm.count:
			if bm.team[j] != 1 or bm.state[j] == BattleManager.State.DEAD:
				continue
			var d := bm.pos[j].distance_to(pp)
			if _aim_mode == "melee" and bm.state[j] != BattleManager.State.ENGAGE:
				d += 6.0
			if d > dmin and d < 40.0 and d < best:
				best = d
				_aim_target = j
	if _aim_target < 0:
		if _aim_mode == "melee":
			Input.action_release("move_forward")
		return
	if _aim_mode == "ridepass":
		# 瞄準目標側邊 1.3 公尺處擦身而過；按住攻擊，距離小於「攻擊距離＋0.25 秒馬跑的距離」就放開
		var tq := bm.pos[_aim_target] - pp
		tq.y = 0.0
		var dq := tq.length()
		var side_v := Vector3(-tq.z, 0, tq.x).normalized() * _pass_off * _pass_side
		var aimp := tq + side_v
		rig.yaw = lerp_angle(rig.yaw, atan2(-aimp.x, -aimp.z), 0.2)
		var hspd: float = pl.horse.speed if pl.horse else 0.0
		if pl.attack_phase == 0 and not Input.is_action_pressed("attack"):
			Input.action_press("attack")
			var ev := InputEventAction.new()
			ev.action = "attack"
			ev.pressed = true
			Input.parse_input_event(ev)
		elif Input.is_action_pressed("attack") and pl.attack_phase == 1 and dq < pl.reach() + hspd * _release_lead:
			Input.action_release("attack")
			if bm.trample_cd[_aim_target] > 0.0 or bm.state[_aim_target] == BattleManager.State.DEAD:
				_rammed += 1
			if _random_pass:
				_release_lead = _rng.randf_range(-0.05, 0.45)
				_pass_off = _rng.randf_range(0.0, 2.2)
			_pass_n += 1
			_pass_side = -_pass_side if _pass_n % 2 == 0 else _pass_side
			_aim_target = -1
		return
	if not bow:
		var tf := bm.pos[_aim_target] - pp
		var fy := atan2(-tf.x, -tf.z)
		rig.yaw = lerp_angle(rig.yaw, fy, 0.08 if _aim_mode == "ride" else 0.15)
		if _aim_mode == "melee":
			var fd := Vector2(tf.x, tf.z).length()
			if fd > pl.reach() * 0.9:
				Input.action_press("move_forward")
			else:
				Input.action_release("move_forward")
			if _auto_atk and fd < pl.reach() + 0.5 and pl.attack_phase == 0 and Engine.get_physics_frames() % 6 == 0:
				_run([0.0, "tap", "attack"])
		return
	var cam: Camera3D = rig.camera
	var tgt := bm.pos[_aim_target] + Vector3(0, 1.25, 0)
	var to := tgt - cam.global_position
	var want_yaw := atan2(-to.x, -to.z)
	var want_pitch := clampf(-rad_to_deg(atan2(to.y, Vector2(to.x, to.z).length())), -60.0, 88.0)
	rig.yaw = lerp_angle(rig.yaw, want_yaw, 0.25)
	rig.pitch_deg = lerpf(rig.pitch_deg, want_pitch, 0.25)


var _jit_on := false
var _jit_prev := PackedVector3Array()
var _jit_prev2 := PackedVector3Array()
var _jit_sum := 0.0
var _jit_n := 0
var _jit_big := 0


func _process(_delta: float) -> void:
	if not _jit_on:
		return
	var bm: BattleManager = get_tree().current_scene.get("battle")
	if bm == null:
		return
	var f0 := bm.interp_fraction(0)
	var f1 := bm.interp_fraction(1)
	var two := bm.sim_div > 1
	var cur := PackedVector3Array()
	cur.resize(bm.count)
	for i in bm.count:
		cur[i] = bm.prev_pos[i].lerp(bm.pos[i], f1 if (two and (i & 1) == 1) else f0)
	if _jit_prev2.size() == bm.count:
		for i in range(0, bm.count, 3):
			if bm.state[i] == BattleManager.State.DEAD:
				continue
			var a := cur[i] - 2.0 * _jit_prev[i] + _jit_prev2[i]
			a.y = 0.0
			var m := a.length()
			_jit_sum += m
			_jit_n += 1
			if m > 0.05:
				_jit_big += 1
	_jit_prev2 = _jit_prev
	_jit_prev = cur


var _pt_active := false
var _st_active := false
var _fs_active := false
var _fs_round := 0
var _fs_phase := 0
var _fs_e := -1
var _fs_t := 0.0
var _fs_swings := 0
var _fs_trampled := 0
var _fs_hp0 := 0.0
const FS_ROUNDS := 20


## --scenario=foot_stop：玩家步行持長槍迎擊衝來的騎兵
func _foot_stop_step(delta: float) -> void:
	var bf := get_tree().current_scene
	var bm: BattleManager = bf.get("battle")
	var pl: PlayerController = bf.get("player")
	var rig: OrbitFollowCamera = bf.get("cam_rig")
	var ter: BattleTerrain = bf.get("terrain")
	rig.yaw = atan2(-1.0, 0.0)
	_fs_t += delta
	if _fs_phase == 0:
		if _fs_round >= FS_ROUNDS:
			_fs_active = false
			print("[foot_stop] 武器 %s　出手 %d 次　截停 %d 次　被撞 %d 次" % [pl.weapon_name(), _fs_swings, bm.dbg_pl_stops, _fs_trampled])
			get_tree().quit()
			return
		_fs_e = -1
		for j in bm.count:
			if bm.team[j] == 1 and bm.state[j] != BattleManager.State.DEAD and bm.utype[j] == BattleManager.UnitType.CAVALRY:
				_fs_e = j
				break
		if _fs_e < 0:
			_fs_active = false
			print("[foot_stop] 沒有紅軍騎兵了")
			return
		var base := Vector3(0, 0, 0)
		base.y = ter.get_height(0, 0) + 0.1
		pl.global_position = base
		pl.facing = Vector3(1, 0, 0)
		pl.hp = 9999.0
		_fs_hp0 = pl.hp
		var ep := Vector3(30.0, 0, 0)
		ep.y = ter.get_height(ep.x, ep.z)
		bm.pos[_fs_e] = ep
		bm.prev_pos[_fs_e] = ep
		bm.facing[_fs_e] = Vector3(-1, 0, 0)
		bm.vel[_fs_e] = Vector3(-9.0, 0, 0)
		bm.hp[_fs_e] = 9999.0
		var sq := bm.squad[_fs_e]
		bm.squad_order[sq] = BattleManager.Order.CHARGE
		bm.target[_fs_e] = BattleManager.TARGET_PLAYER
		_fs_phase = 1
		_fs_t = 0.0
		return
	var d := Vector2(bm.pos[_fs_e].x - pl.global_position.x, bm.pos[_fs_e].z - pl.global_position.z).length()
	if pl.hp < _fs_hp0 - 0.5 and _fs_phase < 3:
		_fs_trampled += 1
		_fs_phase = 3
	if _fs_phase == 1 and d < 3.6 + float(pl.wdef["windup"]) * 9.0:
		pl.attack_phase = 0
		Input.action_press("attack")
		var ev := InputEventAction.new()
		ev.action = "attack"
		ev.pressed = true
		Input.parse_input_event(ev)
		get_tree().create_timer(0.05).timeout.connect(func(): Input.action_release("attack"))
		_fs_swings += 1
		_fs_phase = 2
	if _fs_t > 4.0:
		_fs_round += 1
		_fs_phase = 0
## --scenario=shield_test：玩家盾牌的規則檢查（不經過士兵 AI，直接呼叫 take_damage）
func _shield_test() -> void:
	var pl: PlayerController = get_tree().current_scene.get("player")
	var ok := [true]
	var chk := func(what: String, got: float, want: float) -> void:
		var good := absf(got - want) < 0.01
		ok[0] = ok[0] and good
		print("[shield_test] %s %s：%.2f（預期 %.2f）" % ["OK " if good else "NG ", what, got, want])
	if pl.mounted:
		pl.call("_dismount")
	pl.hp = 250.0
	pl.max_hp = 250.0
	pl.armor = UnitDefs.NO_ARMOR
	pl.shield_hp = pl.shield_max
	pl.facing = Vector3(0, 0, -1)
	var front := pl.global_position + Vector3(0, 0, -2)
	var back := pl.global_position + Vector3(0, 0, 2)
	var axe := [2.0, 0.5, BattleManager.BreakReact.HEAVY]
	pl.blocking = true
	pl.take_damage(20.0, front, false, 0.0, axe)
	chk.call("斧 20 舉盾擋下：生命不變", pl.hp, 250.0)
	chk.call("斧 20 舉盾擋下：盾扣 40", pl.shield_hp, 80.0)
	pl.take_damage(20.0, front, false, 0.0, axe)
	pl.take_damage(20.0, front, false, 0.0, axe)
	chk.call("第 3 下：盾剩 0 以上嗎（120 − 120 = 0 → 已破）", pl.shield_hp, 0.0)
	chk.call("第 3 下破盾：受 20 × 0.5 = 10", pl.hp, 240.0)
	chk.call("破盾後硬直（重擊 0.6 秒）", pl.hurt_t, 0.6)
	chk.call("破盾後放下格擋", 1.0 if pl.blocking else 0.0, 0.0)
	chk.call("盾破後改用武器格擋", 1.0 if pl.guard_kind() == "weapon" else 0.0, 1.0)
	pl.hurt_t = 0.0
	pl.blocking = true
	pl.take_damage(20.0, front, false, 0.0, axe)
	chk.call("盾破後武器格擋減傷 50%", pl.hp, 230.0)
	pl.take_damage(20.0, front, true, 0.0, [0.6, 0.0, 0])
	chk.call("盾破後擋不了箭", pl.hp, 210.0)
	pl.call("_respawn")
	pl.hp = 250.0
	pl.facing = Vector3(0, 0, -1)
	front = pl.global_position + Vector3(0, 0, -2)
	back = pl.global_position + Vector3(0, 0, 2)
	chk.call("重生換新盾", pl.shield_hp, 120.0)
	pl.blocking = true
	pl.take_damage(30.0, back, false, 0.0, axe)
	chk.call("背後的攻擊不擋", pl.hp, 220.0)
	chk.call("背後的攻擊不扣盾", pl.shield_hp, 120.0)
	pl.hurt_t = 0.0
	pl.blocking = true
	pl.take_damage(40.0, front, false, 0.0, [1.0, 0.2, 1], true)
	chk.call("長槍截停（衝擊型）：盾照舊減傷 85%", pl.hp, 214.0)
	chk.call("長槍截停：盾扣 40", pl.shield_hp, 80.0)
	for k in 8:
		pl.take_damage(15.0, front, true, 0.0, [0.6, 0.0, 0])
	chk.call("8 支箭：生命不變", pl.hp, 214.0)
	chk.call("8 支箭：盾每支扣 9", pl.shield_hp, 8.0)
	pl.take_damage(15.0, front, true, 0.0, [0.6, 0.0, 0])
	chk.call("箭把盾射破：人不受破盾傷害", pl.hp, 214.0)
	chk.call("箭把盾射破：沒有硬直", pl.hurt_t, 0.0)
	pl._hold_t = 0.0
	chk.call("沒蓄力的破盾係數（單手劍 1.0）", float(pl.strike_shield_info()[0]) if pl.wdef["block"] == "shield" else 1.0, 1.0)
	pl._hold_t = 2.0
	chk.call("蓄力滿的破盾係數 ×1.5", float(pl.strike_shield_info()[0]) / float(pl.wdef["shield_dmg"]), 1.5)
	print("[shield_test] %s" % ("PASS" if ok[0] else "FAIL"))


## --scenario=skills_test：人物技能與熟練度的效果檢查（不經過士兵 AI）
func _skills_test() -> void:
	var pl: PlayerController = get_tree().current_scene.get("player")
	var ok := [true]
	var chk := func(what: String, got: float, want: float) -> void:
		var good := absf(got - want) < 0.01
		ok[0] = ok[0] and good
		print("[skills_test] %s %s：%.3f（預期 %.3f）" % ["OK " if good else "NG ", what, got, want])
	if pl.mounted:
		pl.call("_dismount")
	pl.weapon = WeaponDefs.index_of("sword")
	pl.wdef = WeaponDefs.get_def(pl.weapon)
	var st: CharacterStats = GameConfig.char_stats["knight"]
	chk.call("0 點：生命上限 250", pl.max_hp, 250.0)
	chk.call("0 點：盾 120", pl.shield_max, 120.0)
	chk.call("0 點：奔跑 8.5", pl.run_spd(), 8.5)
	chk.call("0 點：近戰倍率 1.0", pl.melee_dmg_mult(), 1.0)
	chk.call("0 點：單手劍蓄力 0.16", pl._wt(), 0.16)
	chk.call("0 點：馬速倍率 1.0", pl.ride_speed_mult(), 1.0)
	pl.hp = 125.0
	st.set_skill("physique", 10)
	pl.refresh_stats()
	chk.call("體魄 10：生命上限 350", pl.max_hp, 350.0)
	chk.call("體魄 10：半血照比例 175", pl.hp, 175.0)
	pl.apply_skill_hp_mult(1.5)
	chk.call("體魄 10＋戰士型 ×1.5：生命上限 525", pl.max_hp, 525.0)
	pl.apply_skill_hp_mult(1.0)
	chk.call("拿掉戰士型：回到 350（不會疊乘）", pl.max_hp, 350.0)
	st.set_skill("run", 10)
	chk.call("步法 10：步行 5.75", pl.walk_spd(), 5.75)
	chk.call("步法 10：奔跑 9.775", pl.run_spd(), 9.775)
	st.set_skill("riding", 10)
	chk.call("騎術 10：馬速倍率 1.15", pl.ride_speed_mult(), 1.15)
	pl.shield_hp = 60.0
	st.set_skill("shield", 10)
	pl.refresh_stats()
	chk.call("持盾 10：盾上限 192", pl.shield_max, 192.0)
	chk.call("持盾 10：剩一半的盾照比例 96", pl.shield_hp, 96.0)
	chk.call("持盾 10：舉盾角度 90", pl._guard_angle(), 90.0)
	st.set_skill("power", 5)
	chk.call("近戰 5：近戰 ×1.15", pl.melee_dmg_mult(), 1.15)
	pl.skill_dmg_mult = 1.2
	chk.call("近戰 5＋戰士型 1.2：×1.35", pl.melee_dmg_mult(), 1.35)
	st.set_skill("power", 10)
	chk.call("近戰 10＋戰士型 1.2：上限 ×1.4", pl.melee_dmg_mult(), 1.4)
	pl.skill_dmg_mult = 1.0
	chk.call("近戰 10：×1.3", pl.melee_dmg_mult(), 1.3)
	st.set_skill("archery", 10)
	chk.call("弓術 10：傷害 ×1.3", st.bow_dmg_mult(), 1.3)
	chk.call("弓術 10：箭速 ×1.25", st.arrow_speed_mult(), 1.25)
	chk.call("弓術 10：準心 0.72 秒收緊", st.aim_time(), 0.72)
	chk.call("弓術 10：穩住 4 秒", st.aim_hold(), 4.0)
	chk.call("弓術 10：0.72 秒時散布最小", st.aim_spread_deg(0.72), CharacterStats.AIM_SPREAD_MIN)
	chk.call("弓術 10：4.6 秒時還穩住", st.aim_spread_deg(4.6), CharacterStats.AIM_SPREAD_MIN)
	st.set_skill("archery", 0)
	chk.call("弓術 0：剛拉弓散布最大", st.aim_spread_deg(0.0), CharacterStats.AIM_SPREAD_MAX)
	chk.call("弓術 0：0.6 秒收到一半", st.aim_spread_deg(0.6), 2.15)
	chk.call("弓術 0：2.7 秒前穩住", st.aim_spread_deg(2.69), CharacterStats.AIM_SPREAD_MIN)
	chk.call("弓術 0：4.2 秒後手痠散開", st.aim_spread_deg(4.3), CharacterStats.AIM_SPREAD_TIRED)
	st.set_skill("archery", 10)
	chk.call("騎射 0＋弓術 10：騎馬傷害 ×1.0", st.bow_dmg_mult(true), 1.0)
	chk.call("騎射 0：全速散布 ×1.8", st.move_spread_mult(1.0), 1.8)
	chk.call("騎射 0：停著射散布 ×1", st.aim_spread_deg(5.0, true, 0.0), CharacterStats.AIM_SPREAD_TIRED)
	st.set_skill("horse_archery", 10)
	chk.call("騎射 10：騎馬傷害 ×1.2", st.bow_dmg_mult(true), 1.2)
	chk.call("騎射 10：騎馬箭速 ×1.15", st.arrow_speed_mult(true), 1.15)
	chk.call("騎射 10：準心 0.84 秒收緊", st.aim_time(true), 0.84)
	chk.call("騎射 10：穩住 3 秒", st.aim_hold(true), 3.0)
	chk.call("騎射 10：全速散布 ×1.32", st.move_spread_mult(1.0), 1.32)
	chk.call("騎射 10：全速收緊後 0.3×1.32 度", st.aim_spread_deg(1.0, true, 1.0), CharacterStats.AIM_SPREAD_MIN * 1.32)
	chk.call("騎射 10：步行還是弓術 ×1.3", st.bow_dmg_mult(), 1.3)
	st.set_skill("horse_archery", 0)
	st.set_skill("archery", 0)
	var fwd := Vector3(0.6, -0.2, -0.7).normalized()
	var worst := 0.0
	for k in 2000:
		worst = maxf(worst, rad_to_deg(fwd.angle_to(pl._spread_dir(fwd, 3.0))))
	chk.call("2000 支箭都在準心圈內（最大偏角接近 3 度）", 1.0 if worst <= 3.001 and worst > 2.8 else 0.0, 1.0)
	st.set_skill("archery", 10)
	st.set_prof("one_hand", 100)
	chk.call("單手熟練 100：劍蓄力 0.16 × 0.8（玩家每點 0.2%）", pl._wt(), 0.128)
	chk.call("單手熟練 100：劍收招 0.20 × 0.8", pl._rt(), 0.16)
	pl.wdef = WeaponDefs.by_id("greatsword")
	chk.call("單手熟練不影響大劍（雙手）", pl._wt(), 0.28)
	st.set_prof("two_hand", 50)
	chk.call("雙手熟練 50：大劍蓄力 0.28 × 0.9", pl._wt(), 0.252)
	pl.wdef = WeaponDefs.by_id("spear")
	chk.call("長槍算長桿（0 點）", pl._st(), 0.14)
	pl.wdef = WeaponDefs.by_id("bow")
	st.set_prof("bow", 100)
	chk.call("弓熟練 100：收招 0.35 × 0.8", pl._rt(), 0.28)
	chk.call("兵種熟練度 0：出手間隔倍率 1.0", TroopDefs.prof_cd_mult(0, WeaponDefs.by_id("sword")), 1.0)
	# 切成英雄：英雄有自己一份（全 0）
	pl.weapon = WeaponDefs.index_of("sword")
	pl.wdef = WeaponDefs.get_def(pl.weapon)
	pl.hp = pl.max_hp
	pl.set_hero(true)
	chk.call("英雄（0 點）：生命上限 400", pl.max_hp, 400.0)
	chk.call("英雄（0 點）：奔跑 8.8", pl.run_spd(), 8.8)
	GameConfig.char_stats["hero"].set_skill("physique", 5)
	pl.refresh_stats()
	chk.call("英雄體魄 5：480", pl.max_hp, 480.0)
	chk.call("孤鴻斬算雙手", 1.0 if CharacterStats.weapon_class(pl.wdef) == "two_hand" else 0.0, 1.0)
	# 震天弓：切換武器鍵和孤鴻斬互換；比玩家一般弓和士兵最好的弓（頂級強弓的傷害倍率）都重
	pl.call("_switch_weapon")
	var plain := WeaponDefs.by_id("bow")
	chk.call("英雄換成震天弓", 1.0 if pl.wdef["id"] == "zhentian_bow" and pl.is_bow() and pl.hero else 0.0, 1.0)
	chk.call("震天弓拉滿傷害是一般弓的 1.6 倍", float(pl.wdef["arrow_dmg_max"]) / float(plain["arrow_dmg_max"]), 1.6)
	chk.call("震天弓的倍率高於頂級強弓", 1.0 if float(pl.wdef["arrow_dmg_max"]) / float(plain["arrow_dmg_max"]) > float(WeaponDefs.by_id("bow_strong_fine")["troop"]["proj_dmg"]) else 0.0, 1.0)
	chk.call("震天弓吃弓熟練度", 1.0 if CharacterStats.weapon_class(pl.wdef) == "bow" else 0.0, 1.0)
	pl.call("_switch_weapon")
	chk.call("再換回孤鴻斬", 1.0 if pl.wdef["id"] == "guhong_zhan" else 0.0, 1.0)
	pl.call("_switch_weapon")
	pl.set_hero(false)
	chk.call("拿著弓切回騎士：武器是騎士自己的", 1.0 if pl.wdef["id"] == WeaponDefs.ALL[pl.weapon]["id"] else 0.0, 1.0)
	chk.call("切回騎士：350", pl.max_hp, 350.0)
	# 歸零
	GameConfig.char_stats["knight"] = CharacterStats.from_profile("knight")
	GameConfig.char_stats["hero"] = CharacterStats.from_profile("guhong")
	pl.refresh_stats()
	chk.call("歸零：生命上限 250", pl.max_hp, 250.0)
	chk.call("歸零：盾 120", pl.shield_max, 120.0)
	# 人物成長：玩家打死士兵 → 擊殺經驗看對方階級（直接呼叫 apply_damage，算玩家的）
	var bm: BattleManager = get_tree().current_scene.get("battle")
	var ks: CharacterStats = GameConfig.char_stats["knight"]
	ks.begin_battle()
	for j in bm.count:
		if bm.team[j] != pl.team and bm.state[j] != BattleManager.State.DEAD:
			var x0 := ks.xp
			var tier := int(UnitDefs.get_def(bm.lo[j]).get("tier", 1))
			bm.apply_damage(j, 99999.0, Vector3.ZERO, BattleManager.Src.PLAYER)
			if bm._deferring:
				bm._flush_events()
			chk.call("玩家打死第 %d 階士兵：經驗 +%d" % [tier, CharacterStats.kill_xp(tier)], ks.xp - x0, CharacterStats.kill_xp(tier))
			break
	GameConfig.char_stats["knight"] = CharacterStats.from_profile("knight")
	print("[skills_test] %s" % ("PASS" if ok[0] else "FAIL"))


var _st_round := 0
var _st_breaks := 0
var _st_t := 0.0
const ST_ROUNDS := 150


## --scenario=strike_test：玩家步行近戰打擺在面前的紅兵，統計命中／被盾擋下
func _strike_test_step(delta: float) -> void:
	var bf := get_tree().current_scene
	var bm: BattleManager = bf.get("battle")
	var pl: PlayerController = bf.get("player")
	var rig: OrbitFollowCamera = bf.get("cam_rig")
	var ter: BattleTerrain = bf.get("terrain")
	_st_t -= delta
	pl.hp = 9999.0
	# 紅兵不出手（出手的那一下會放下盾，這裡只量盾擋得住幾成）
	for j in bm.count:
		if bm.team[j] == 1:
			bm.atk_cooldown[j] = 99.0
			bm.atk_anim[j] = 0.0
	if _st_t > 0.0:
		return
	if _st_round >= ST_ROUNDS:
		_st_active = false
		var names := []
		for l in bm.dbg_player_strikes:
			var c: Array = bm.dbg_player_strikes[l]
			names.append("%s 命中 %d、被盾擋下 %d" % [UnitDefs.get_def(l)["name"], c[0], c[1]])
		print("[strike_test] %s　%s" % ["盾牆" if OS.get_cmdline_user_args().has("--strike-wall") else "一般", "　".join(names)])
		print("[strike_test] 盾擋下 %s、被打破 %s（玩家打破 %d 面）" % [str(bm.n_shield_blocks), str(bm.n_shield_broken), _st_breaks])
		_print_growth()
		get_tree().quit()
		return
	# 輪流挑每個紅軍小隊還活著的那個人
	var alive: Array[int] = []
	for j in bm.count:
		if bm.team[j] == 1 and bm.state[j] != BattleManager.State.DEAD:
			alive.append(j)
	if alive.is_empty():
		_st_active = false
		return
	var e: int = alive[_st_round % alive.size()]
	var base := Vector3(0, 0, 0)
	base.y = ter.get_height(0, 0) + 0.1
	pl.global_position = base
	pl.facing = Vector3(1, 0, 0)
	rig.yaw = atan2(-1.0, 0.0)
	# 其他紅兵移到遠處，免得擋路
	for j in alive:
		if j != e:
			var far := Vector3(40.0 + 3.0 * (j % 10), 0, 40.0 + 3.0 * int(j / 10))
			far.y = ter.get_height(far.x, far.z)
			bm.pos[j] = far
			bm.prev_pos[j] = far
	var ep := Vector3(1.2, 0, 0)
	ep.y = ter.get_height(ep.x, ep.z)
	bm.pos[e] = ep
	bm.prev_pos[e] = ep
	bm.vel[e] = Vector3.ZERO
	bm.facing[e] = Vector3(-1, 0, 0)
	bm.hp[e] = 9999.0
	bm.stun[e] = 0.0
	bm.atk_anim[e] = 0.0
	var sq := bm.squad[e]
	bm.squad_order[sq] = BattleManager.Order.HOLD
	bm.squad_anchor[sq] = ep
	bm.squad_facing[sq] = Vector3(-1, 0, 0)
	if OS.get_cmdline_user_args().has("--strike-wall") and bm.can_shieldwall(sq):
		bm.squad_form[sq] = BattleManager.Form.SHIELDWALL
		bm.guard[e] = Vector3(-1, BattleManager.Guard.WALL, 0)
	pl.attack_phase = 0
	Input.action_press("attack")
	var ev := InputEventAction.new()
	ev.action = "attack"
	ev.pressed = true
	Input.parse_input_event(ev)
	get_tree().create_timer(0.05).timeout.connect(func(): Input.action_release("attack"))
	_st_round += 1
	_st_t = 0.7
var _pt_trial := -1
var _pt_phase := 0            # 0 擺位、1 衝刺中（按住）、2 已放開等結果
var _pt_t := 0.0
var _pt_rel := 0.0
var _pt_lat := 0.0
var _pt_e := -1
var _pt_x0 := 0.0
var _pt_res: Array = []        # [放開距離, 側向, 是否命中, 是否被馬撞]
const PT_TRIALS := 80


func _pass_test_step(delta: float) -> void:
	var bf := get_tree().current_scene
	var bm: BattleManager = bf.get("battle")
	var pl: PlayerController = bf.get("player")
	var rig: OrbitFollowCamera = bf.get("cam_rig")
	var ter: BattleTerrain = bf.get("terrain")
	_pt_t += delta
	if _pt_phase == 0:
		_pt_trial += 1
		if _pt_trial >= PT_TRIALS:
			_pt_active = false
			Input.action_release("move_forward")
			_pass_report(pl)
			get_tree().quit()
			return
		# 找一個活著的紅兵當目標，放在 (x0, z) 處；馬在它西邊 30 m，側向偏移 lat
		_pt_e = -1
		for j in bm.count:
			if bm.team[j] == 1 and bm.state[j] != BattleManager.State.DEAD:
				_pt_e = j
				break
		if _pt_e < 0:
			_pt_active = false
			_pass_report(pl)
			return
		_pt_lat = _rng.randf_range(-2.4, 2.4)
		_pt_rel = _rng.randf_range(0.5, 8.0)
		var zc := _rng.randf_range(-30.0, 30.0)
		_pt_x0 = _rng.randf_range(-20.0, 20.0)
		var ep := Vector3(_pt_x0, 0, zc)
		ep.y = ter.get_height(ep.x, ep.z)
		bm.pos[_pt_e] = ep
		bm.prev_pos[_pt_e] = ep
		bm.vel[_pt_e] = Vector3.ZERO
		bm.hp[_pt_e] = 9999.0
		var sq := bm.squad[_pt_e]
		bm.squad_order[sq] = BattleManager.Order.HOLD
		bm.squad_anchor[sq] = ep
		bm.squad_facing[sq] = Vector3(-1, 0, 0)
		var hp := Vector3(_pt_x0 - 30.0, 0, zc + _pt_lat)
		hp.y = ter.get_height(hp.x, hp.z) + 0.1
		pl.horse.teleport(hp, PI * 0.5)       # heading +X
		pl.horse.speed = pl.horse.gallop_speed
		pl.global_position = hp
		rig.yaw = atan2(-1.0, 0.0)
		Input.action_press("move_forward")
		pl.attack_phase = 0
		_pt_phase = 1
		_pt_t = 0.0
		_swing_landed = false
		_pt_pressed = false
		return
	rig.yaw = atan2(-1.0, 0.0)
	var tq := bm.pos[_pt_e] - pl.global_position
	tq.y = 0.0
	if _pt_phase == 1:
		if not _pt_pressed and _pt_t > 0.05:
			_pt_pressed = true
			Input.action_press("attack")
			var ev := InputEventAction.new()
			ev.action = "attack"
			ev.pressed = true
			Input.parse_input_event(ev)
		# 以「前方距離」判斷放開（真人看的是敵人離馬頭多遠）
		var ahead := tq.x
		if _pt_pressed and pl.attack_phase == 1 and ahead < _pt_rel:
			Input.action_release("attack")
			_pt_phase = 2
			_pt_t = 0.0
			_pt_rammed = bm.trample_cd[_pt_e] > 0.0
			_pt_rel_spd = pl.move_velocity().length()
		elif _pt_t > 4.0:
			Input.action_release("attack")
			_pt_phase = 2
			_pt_t = 0.0
	elif _pt_phase == 2:
		if pl.attack_phase == 2:
			var g: Array = pl.call("_swing_geometry", pl.swing_progress())
			if _pt_start.is_empty():
				var fw: Vector3 = pl.facing
				_pt_start = [tq.dot(fw), tq.dot(Vector3(-fw.z, 0, fw.x)), pl.call("_st"), pl.move_velocity().length()]
			for h in [0.7, 1.1, 1.5]:
				var c: Vector3 = bm.pos[_pt_e] + Vector3(0, h, 0)
				var seg: Vector3 = Geometry3D.get_closest_point_to_segment(c, g[0], g[1])
				_pt_min = minf(_pt_min, c.distance_to(seg))
		if _pt_t > 0.8:
			_pt_res.append([_pt_rel, _pt_lat, _swing_landed, _pt_rammed])
			if not _swing_landed and _pt_miss_log < 20:
				_pt_miss_log += 1
				print("[pass_miss] rel=%.1f lat=%.2f start=%s min_d=%.2f dmg_taken=%.0f rel_spd=%.1f hurt_t=%.2f" % [_pt_rel, _pt_lat, str(_pt_start), _pt_min, pl.dmg_taken, _pt_rel_spd, pl.hurt_t])
			_pt_start = []
			_pt_min = 99.0
			_pt_phase = 0


var _pt_pressed := false
var _pt_start: Array = []
var _pt_min := 99.0
var _pt_miss_log := 0
var _pt_rel_spd := 0.0
var _pt_rammed := false


func _pass_report(pl: PlayerController) -> void:
	# 依放開距離分組的命中率，以及依側向距離分組
	var by_d := {}
	var by_l := {}
	var hits := 0
	var rammed := 0
	for r in _pt_res:
		var dk := int(floor(r[0]))
		var lk := int(floor(absf(r[1]) / 0.6))
		if not by_d.has(dk):
			by_d[dk] = [0, 0]
		if not by_l.has(lk):
			by_l[lk] = [0, 0]
		by_d[dk][1] += 1
		by_l[lk][1] += 1
		if r[2]:
			by_d[dk][0] += 1
			by_l[lk][0] += 1
			hits += 1
		if r[3]:
			rammed += 1
	var ds: Array[String] = []
	var dkeys := by_d.keys()
	dkeys.sort()
	for k in dkeys:
		ds.append("%d-%dm:%d/%d" % [k, k + 1, by_d[k][0], by_d[k][1]])
	var ls: Array[String] = []
	var lkeys := by_l.keys()
	lkeys.sort()
	for k in lkeys:
		ls.append("%.1f-%.1fm:%d/%d" % [k * 0.6, k * 0.6 + 0.6, by_l[k][0], by_l[k][1]])
	print("[pass_test] %s 共 %d 輪 命中 %d（%.0f%%）放開前被馬撞 %d" % [pl.weapon_name(), _pt_res.size(), hits, 100.0 * hits / maxf(_pt_res.size(), 1), rammed])
	print("[pass_test] 依放開時敵人在前方幾公尺：", "  ".join(ds))
	print("[pass_test] 依側向距離：", "  ".join(ls))


func _physics_process(delta: float) -> void:
	_t += delta
	if _pt_active:
		_pass_test_step(delta)
	if _st_active:
		_strike_test_step(delta)
	if _fs_active:
		_foot_stop_step(delta)
	if _aimbot:
		_update_aimbot()
	if _na_mode != "":
		_na_step(delta)
	if _gb_on:
		_gb_step(delta)
	if _op_active:
		_order_probe_step()

	if _follow_cam:
		# 相機慢慢轉到玩家（或馬）背後
		var bf := get_tree().current_scene
		var rig: OrbitFollowCamera = bf.get("cam_rig")
		var pl: PlayerController = bf.get("player")
		var h := atan2(pl.facing.x, pl.facing.z)
		rig.yaw = lerp_angle(rig.yaw, h + PI, 0.06)
	while _i < steps.size() and _t >= steps[_i][0]:
		_run(steps[_i])
		_i += 1


func _run(step: Array) -> void:
	var action: String = step[1]
	var arg: String = step[2]
	match action:
		"hold":
			Input.action_press(arg)
		"release":
			Input.action_release(arg)
		"tap":
			if arg == "mount":
				# 舊腳本的「上馬鍵」：2026-12-07 起上下馬都是互動鍵；騎在馬上時先把鏡頭壓低（往下看才出現下馬）
				arg = "interact"
				var tpl = get_tree().current_scene.get("player")
				if tpl != null and tpl.mounted and tpl.cam_rig != null:
					tpl.cam_rig.pitch_deg = maxf(tpl.cam_rig.pitch_deg, Interaction.DISMOUNT_PITCH + 5.0)
			# 同時送出輸入事件（_unhandled_input 用）與動作狀態（Input.is_action_* 用）
			var ev := InputEventAction.new()
			ev.action = arg
			ev.pressed = true
			Input.parse_input_event(ev)
			Input.action_press(arg)
			await get_tree().physics_frame
			await get_tree().physics_frame
			Input.action_release(arg)
		"wear_face":
			# 停住不動、轉向鏡頭旁 arg 弧度（騎馬時連馬一起）；空的 = 恢復操作
			var fpl: PlayerController = get_tree().current_scene.get("player")
			fpl.set_physics_process(arg == "")
			fpl.horse.set_physics_process(arg == "")
			if arg != "":
				fpl.facing = Vector3(sin(float(arg)), 0, cos(float(arg)))
				if fpl.mounted:
					fpl.horse.teleport(fpl.horse.global_position, float(arg) + PI)
		"wear":
			var wpl: PlayerController = get_tree().current_scene.get("player")
			HeroDefs.wear = {"armor": arg.get_slice(",", 0), "helm": arg.get_slice(",", 1)}
			wpl.refresh_wear()
			(get_tree().current_scene.get("hud") as BattleHUD).visible = false
			var wbs := GameConfig.baked_set(wpl.art_set_name())
			var bytes := 0
			for wl: String in wpl.visual_layers(wbs):
				var src := BakedSpriteSet.get_set(wl.get_slice("/", 0), true) if wl.contains("/") else wbs
				var at := src.hd_atlas(wl.get_slice("/", 1) if wl.contains("/") else wl)
				bytes += at.color.get_width() * at.color.get_height() * 6
			print("[換穿] %s：%s %s，顯示卡 %.1f MB" % [arg, wpl.art_set_name(), wpl.visual_layers(wbs), bytes / 1048576.0])
		"hero":
			# 切換英雄（原本的 J 鍵已移到測試功能選單）
			var hpl: PlayerController = get_tree().current_scene.get("player")
			hpl.set_hero(arg != "off")
		"cmd":
			var cbf := get_tree().current_scene
			var cbm: BattleManager = cbf.get("battle")
			var lines: Array[String] = []
			for sq in cbm.squad_count:
				if cbm.squad_team[sq] == 0:
					lines.append("%d:%s@(%.0f,%.0f)" % [sq, cbm.order_name(cbm.squad_order[sq]), cbm.squad_center[sq].x, cbm.squad_center[sq].z])
			print("[orders t=%.1f] %s\n  %s" % [_t, (cbf.get("hud") as BattleHUD).command_text.replace("\n", " | "), " ".join(lines)])
		"terrain":
			GameConfig.terrain_type = BattleTerrain.type_from_key(arg)
			get_tree().reload_current_scene()
		"overview":
			# 俯瞰戰場中央並慢慢繞場
			var bf := get_tree().current_scene
			var rig: OrbitFollowCamera = bf.get("cam_rig")
			var ter: BattleTerrain = bf.get("terrain")
			rig.auto_orbit = true
			rig.auto_orbit_center = Vector3(0, ter.get_height(0, 0), 0)
			rig.auto_orbit_speed = 0.16
			rig.distance = float(arg)
			rig.yaw = -PI * 0.5 - 0.6
			rig.pitch_deg = 22.0
			# 展示用：只留場地名稱提示
			var hud: BattleHUD = bf.get("hud")
			hud.showcase = true
			hud.toast("場地：%s　%s" % [ter.type_name(), BattleTerrain.TYPE_HINTS[ter.terrain_type]], 6.5)
		"camp":
			# 參數：距離, 俯角
			var cv := arg.split(",")
			var crig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
			crig.distance = float(cv[0])
			crig.pitch_deg = float(cv[1])
		"hurt":
			# 從玩家正前方 2 公尺處打玩家一下
			var hp_pl: PlayerController = get_tree().current_scene.get("player")
			hp_pl.take_damage(float(arg), hp_pl.global_position + hp_pl.facing * 2.0)
		"occlude":
			# 把玩家移到最近一棵林中樹的正後方（從鏡頭看過去被樹擋住）
			var obf := get_tree().current_scene
			var opl: PlayerController = obf.get("player")
			var oter: BattleTerrain = obf.get("terrain")
			var orig: OrbitFollowCamera = obf.get("cam_rig")
			var best := Vector3.INF
			for ob in oter.obstacles:
				if absf(ob.z - 0.6) < 0.01 and Vector2(ob.x, ob.y).distance_to(Vector2(opl.global_position.x, opl.global_position.z)) < Vector2(best.x, best.y).distance_to(Vector2(opl.global_position.x, opl.global_position.z)):
					best = ob
			if best != Vector3.INF:
				var np := Vector3(best.x, 0, best.y) + orig.flat_forward() * 1.6
				np.y = oter.get_height(np.x, np.z) + 0.05
				opl.global_position = np
				opl.velocity = Vector3.ZERO
		"overview_at":
			# 參數：中心 x, z, 距離, yaw
			var v := arg.split(",")
			var bf := get_tree().current_scene
			var rig: OrbitFollowCamera = bf.get("cam_rig")
			var ter: BattleTerrain = bf.get("terrain")
			rig.auto_orbit = true
			rig.auto_orbit_center = Vector3(float(v[0]), ter.get_height(float(v[0]), float(v[1])), float(v[1]))
			rig.auto_orbit_speed = 0.06
			rig.distance = float(v[2])
			rig.yaw = float(v[3])
			rig.pitch_deg = 26.0
			var hud: BattleHUD = bf.get("hud")
			hud.showcase = true
		"cav_cam":
			# 鏡頭放低，對準藍軍第一個騎兵；參數 = 鏡頭在他面向的哪個角度（0 = 正前方）
			var ccbm: BattleManager = get_tree().current_scene.get("battle")
			for j in ccbm.count:
				if ccbm.team[j] == 0 and ccbm.utype[j] == BattleManager.UnitType.CAVALRY and ccbm.state[j] != BattleManager.State.DEAD:
					var fc: Vector3 = ccbm.facing[j]
					var at: Vector3 = ccbm.pos[j] + ccbm.vel[j] * 0.6
					_run([0.0, "overview_at", "%f,%f,13,%f" % [at.x, at.z, atan2(fc.x, fc.z) + float(arg)]])
					(get_tree().current_scene.get("cam_rig") as OrbitFollowCamera).pitch_deg = 9.0
					break
		"queuestat":
			var qbm: BattleManager = get_tree().current_scene.get("battle")
			if arg == "sum":
				print("[queue] 合計 樣本 %d 人次　平均速度 %.2f m/s　平均切向 %.2f m/s　平均 |角速度| %.0f°/s" % [_qs[0], _qs[1] / maxf(_qs[0], 1.0), _qs[2] / maxf(_qs[0], 1.0), _qs[3] / maxf(_qs[0], 1.0)])
				return
			var qn := 0
			var qv := 0.0
			var qt := 0.0
			var qw := 0.0
			for qi in qbm.count:
				if qbm.state[qi] == BattleManager.State.DEAD or qbm.team[qi] != qbm.siege_attacker or qbm.lvl[qi] != 0:
					continue
				var qp: Vector3 = qbm.pos[qi]
				for lz in qbm.siege.lay.ladder_z:
					var rx := qp.x - (qbm.siege.lay.ladder_foot_x() - 1.0)
					var rz := qp.z - float(lz)
					var rr := sqrt(rx * rx + rz * rz)
					if rr < 6.0 and rr > 0.5:
						var qvel: Vector3 = qbm.vel[qi]
						var tang := (rx * qvel.z - rz * qvel.x) / rr
						qn += 1
						qv += Vector2(qvel.x, qvel.z).length()
						qt += absf(tang)
						qw += rad_to_deg(absf(tang) / rr)
			_qs[0] += qn
			_qs[1] += qv
			_qs[2] += qt
			_qs[3] += qw
			print("[queue] t=%.0f 梯腳 %d 人　速度 %.2f　切向 %.2f" % [_t, qn, qv / maxf(qn, 1.0), qt / maxf(qn, 1.0)])
		"rockshots":
			# 等攻城槌到城門，把玩家放到石堆旁按互動鍵推一顆（參數 "距離,方位,俯角"）
			var rbm: BattleManager = get_tree().current_scene.battle
			var rk: SiegeRocks = rbm.siege.rocks
			var rpl: Node3D = get_tree().current_scene.player
			RenderingServer.render_loop_enabled = false         # 等待時不畫，省時間（配 --fixed-fps 60）
			while not rbm.siege.ram_at_gate and rbm.battle_time < 200.0:
				await get_tree().physics_frame
			RenderingServer.render_loop_enabled = true
			print("[rocks] t=%.0f 攻城槌到門：%s" % [rbm.battle_time, rbm.siege.ram_at_gate])
			rpl.global_position = rk.global_position + Vector3(0.9, 0.1, 0)
			rk._t = 0.0
			await _run([0.0, "render", "1"])
			for k in 40:
				await get_tree().physics_frame
			print("[rocks] 提示「%s」　剩 %d" % [Interaction.prompt(rpl), rk.left])
			await _run([0.0, "shot", "r1_pile"])
			await _run([0.0, "tap", "interact"])
			await get_tree().physics_frame
			await _run([0.0, "camview", "%f,%f,%s" % [rk._to.x, rk._to.z, arg]])
			var rrig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
			rrig.auto_orbit_center = rk._to
			rrig.set("_focus", rk._to)
			while rk._fall >= 0.0 and rk._fall < SiegeRocks.FALL - 0.25:
				await get_tree().physics_frame
			await _run([0.0, "shot", "r2_fall"])
			while rk._fall >= 0.0:
				await get_tree().physics_frame
			for k in 10:
				await get_tree().physics_frame
			await _run([0.0, "shot", "r3_hit"])
			print("[rocks] 丟了、砸倒、砸到 = %s　剩 %d" % [rk.stats, rk.left])
			await _run([0.0, "quit", ""])
		"stoneshots":
			# 投石機第一發：發射、快落地、砸到各拍一張（後兩張鏡頭看落點；參數 "距離,方位,俯角"）
			var cat: SiegeCatapult = get_tree().current_scene.battle.siege.catapults[0]
			while cat._fly < 0.0 and cat._t > 0.6:
				await get_tree().physics_frame
			await _run([0.0, "render", "1"])
			while cat._fly < 0.2:
				await get_tree().physics_frame
			await _run([0.0, "shot", "c1_throw"])
			await _run([0.0, "camview", "%f,%f,%s" % [cat._to.x, cat._to.z, arg]])
			var srig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
			srig.auto_orbit_center = cat._to
			srig.set("_focus", cat._to)
			while cat._fly < SiegeCatapult.FLIGHT - 0.5:
				await get_tree().physics_frame
			await _run([0.0, "shot", "c2_shadow"])
			while cat._fly >= 0.0:
				await get_tree().physics_frame
			for k in 12:
				await get_tree().physics_frame
			await _run([0.0, "shot", "c3_hit"])
			await _run([0.0, "quit", ""])
		"camview":
			# 參數：中心 x, z, 距離, yaw, 俯角（鏡頭不轉）
			var cv := arg.split(",")
			var cbf := get_tree().current_scene
			var crig: OrbitFollowCamera = cbf.get("cam_rig")
			var cter: BattleTerrain = cbf.get("terrain")
			crig.auto_orbit = true
			crig.auto_orbit_center = Vector3(float(cv[0]), cter.get_height(float(cv[0]), float(cv[1])), float(cv[1]))
			crig.set("_focus", crig.auto_orbit_center)
			crig.auto_orbit_speed = 0.0
			crig.distance = float(cv[2])
			crig.yaw = float(cv[3])
			crig.pitch_deg = float(cv[4])
			var chud: BattleHUD = cbf.get("hud")
			chud.showcase = true
		"follow_couch":
			# 參數：鏡頭距離。中心 = 正在平舉的騎兵的中心（沒有就用所有活著的騎兵）
			var fbf := get_tree().current_scene
			var fbm: BattleManager = fbf.get("battle")
			var fc := Vector3.ZERO
			var fn := 0
			for i in fbm.couch_vis.keys():
				fc += fbm.pos[i]
				fn += 1
			if fn == 0:
				for i in fbm.count:
					if fbm.utype[i] == BattleManager.UnitType.CAVALRY and fbm.state[i] != BattleManager.State.DEAD:
						fc += fbm.pos[i]
						fn += 1
			if fn > 0:
				fc /= fn
				var frig: OrbitFollowCamera = fbf.get("cam_rig")
				var fter: BattleTerrain = fbf.get("terrain")
				frig.auto_orbit = true
				frig.auto_orbit_center = Vector3(fc.x, fter.get_height(fc.x, fc.z), fc.z)
				frig.auto_orbit_speed = 0.0
				frig.distance = float(arg)
				frig.yaw = -2.4
				frig.pitch_deg = 30.0
				(fbf.get("hud") as BattleHUD).showcase = true
		"follow_side":
			# 參數：鏡頭距離, 陣營。中心 = 該陣營活著的士兵
			var sv := arg.split(",")
			var sbf := get_tree().current_scene
			var sbm: BattleManager = sbf.get("battle")
			var sc := Vector3.ZERO
			var sn := 0
			for i in sbm.count:
				if sbm.team[i] == int(sv[1]) and sbm.state[i] != BattleManager.State.DEAD:
					sc += sbm.pos[i]
					sn += 1
			if sn > 0:
				sc /= sn
				var srig: OrbitFollowCamera = sbf.get("cam_rig")
				var ster: BattleTerrain = sbf.get("terrain")
				srig.auto_orbit = true
				srig.auto_orbit_center = Vector3(sc.x, ster.get_height(sc.x, sc.z), sc.z)
				srig.auto_orbit_speed = 0.0
				srig.distance = float(sv[0])
				srig.yaw = -2.4
				srig.pitch_deg = 30.0
				(sbf.get("hud") as BattleHUD).showcase = true
		"charge":
			var bm: BattleManager = get_tree().current_scene.get("battle")
			bm.issue_order(0, BattleManager.Order.CHARGE, Vector3.ZERO, Vector3.ZERO)
			bm.issue_order(1, BattleManager.Order.CHARGE, Vector3.ZERO, Vector3.ZERO)
		"away_probe":
			_away_probe()
		"idle_probe":
			_idle_probe()
		"order_probe":
			_order_probe_start(arg)
		"teleport", "teleport_wall":
			# 參數：x,z（teleport）或 z（teleport_wall：站到牆頂走道）
			var tbf := get_tree().current_scene
			var tpl: PlayerController = tbf.get("player")
			var tsg = tbf.get("siege_map")
			var tv := arg.split(",")
			var np := Vector3.ZERO
			if action == "teleport_wall":
				np = Vector3(tsg.lay.walk_x0 + 1.0, tsg.wall_top() + 0.1, float(tv[0]))
			else:
				var ter2: BattleTerrain = tbf.get("terrain")
				np = Vector3(float(tv[0]), 0, float(tv[1]))
				np.y = ter2.get_height(np.x, np.z) + 0.1
			tpl.global_position = np
			tpl.spawn_point = np
			tpl.velocity = Vector3.ZERO
		"mount_at":
			# 參數：x,z,馬頭方向（弧度）。玩家直接騎上馬
			var mbf := get_tree().current_scene
			var mpl: PlayerController = mbf.get("player")
			var mv := arg.split(",")
			var mter: BattleTerrain = mbf.get("terrain")
			var mp := Vector3(float(mv[0]), 0, float(mv[1]))
			mp.y = mter.get_height(mp.x, mp.z) + 0.1 if mv.size() < 4 else float(mv[3])
			if not mpl.mounted:
				mpl.mount_instant()
			mpl.horse.teleport(mp, float(mv[2]))
			mpl.global_position = mp
		"looseride":
			# 參數：坐騎種類。玩家站著，旁邊放一匹這種空馬（己方、安靜站著），馬上騎走
			var lrbm: BattleManager = get_tree().current_scene.get("battle")
			var lrpl: PlayerController = get_tree().current_scene.get("player")
			if lrpl.mounted:
				lrpl.call("_dismount")
			lrpl.horse.teleport(lrpl.global_position + Vector3(30, 0, 0), 0.0)
			lrbm.loose.spawn(lrpl.global_position + Vector3(1.2, 0, 0), Vector3.ZERO, Vector3.FORWARD, lrpl.team, 80.0, true, arg)
			var lk := lrbm.loose.nearest(lrpl.global_position, -1, 3.0)
			print("[scenario] 騎走空馬 %s：%s" % [arg, str(lrpl.call("_take_loose_horse", lk))])
		"horse_kind":
			# 玩家騎上指定種類的坐騎（空字串＝原本的戰馬）
			var kpl: PlayerController = get_tree().current_scene.get("player")
			if not kpl.mounted:
				kpl.mount_instant()
			kpl.horse.kind = "" if arg == "warhorse" else arg
		"horse_pose":
			# 參數：馬頭方向（鏡頭在 +Z 往 -Z 看）,鏡頭俯角。馬停在原地，畫面停在奔馳的一格
			var hpl: PlayerController = get_tree().current_scene.get("player")
			var ha := arg.split(",")
			hpl.horse.set_physics_process(false)
			hpl.horse.heading = float(ha[0])
			var hfr := 0
			for a in OS.get_cmdline_user_args():
				if a.begins_with("--mount-frame="):
					hfr = int(a.get_slice("=", 1))
			hpl.horse.speed = hpl.horse.gallop_speed if hfr > 0 else 0.0
			hpl.horse.set("_galloping", hfr > 0)
			hpl.horse.set("_step_phase", (hfr - 0.5) / 8.0)
			_run([0.0, "playercam", "0,12,%s" % ha[1]])
		"loosepark":
			# 玩家左前方停一排空的坐騎（己方、安靜站著）：戰馬、馴鹿、雪鹿，看造型差別
			var pbm: BattleManager = get_tree().current_scene.get("battle")
			var ppl: PlayerController = get_tree().current_scene.get("player")
			var pk := ["warhorse", "reindeer", "snow_deer"]
			for q in pk.size():
				pbm.loose.spawn(ppl.global_position + Vector3(-2.5 + q * 2.5, 0, 3.5), Vector3.ZERO, Vector3.RIGHT, ppl.team, 80.0, true, pk[q])
		"spdlog":
			var spl: PlayerController = get_tree().current_scene.get("player")
			var sv := Vector2(spl.velocity.x, spl.velocity.z).length()
			print("[scenario] %s　騎馬 %s　坐騎 %s　馬速 %.2f　玩家速度 %.2f　坐騎速度倍率 %.2f　坐騎雪地 %.3f　國家地形 騎 %.3f 步 %.3f" % [arg, str(spl.mounted),
				spl.horse.kind, spl.horse.speed, sv, spl.horse.mount_speed_mult(), spl.horse.mount_snow_mult(), spl.ground_speed_mult(true), spl.ground_speed_mult(false)])
		"abandon_walls":
			# 守方撤進街道（暫停選單的按鈕同一個動作），之後會跳出換場畫面（遊戲暫停，這裡要繼續跑才能截圖）
			process_mode = Node.PROCESS_MODE_ALWAYS
			(get_tree().current_scene.get("battle") as BattleManager).abandon_walls()
		"clear_ladder_tops":
			# 殺掉守在雲梯梯頂附近的守軍（只拍截圖用，用 --sim=gd）
			var lbm: BattleManager = get_tree().current_scene.get("battle")
			for j in lbm.count:
				if lbm.team[j] != lbm.siege_attacker and lbm.state[j] != BattleManager.State.DEAD and lbm.lvl[j] == 1:
					for lz in lbm.siege.lay.ladder_z:
						if absf(lbm.pos[j].z - float(lz)) < 9.0:
							lbm.call("_kill", j)
							break
		"clear_enemies":
			var cbm2: BattleManager = get_tree().current_scene.get("battle")
			var cpl: PlayerController = get_tree().current_scene.get("player")
			for j in cbm2.count:
				if cbm2.team[j] != cpl.team and cbm2.state[j] != BattleManager.State.DEAD:
					cbm2.call("_kill", j)
		"rpos":
			var rpl: PlayerController = get_tree().current_scene.get("player")
			var hp3: Vector3 = rpl.horse.global_position
			print("[ramp t=%.1f] 馬 (%.2f, %.2f, %.2f) 畫面高度 %.2f 速度 %.2f　玩家 (%.2f, %.2f, %.2f) 騎馬 %s 生命 %.0f" % [_t, hp3.x, hp3.y, hp3.z, rpl.horse.visual_position().y, rpl.horse.speed, rpl.global_position.x, rpl.global_position.y, rpl.global_position.z, str(rpl.mounted), rpl.hp])
		"yaw":
			var yrig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
			yrig.yaw = float(arg)
		"playercam":
			# 回到玩家相機。參數：yaw, 距離, 俯角
			var prig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
			var pv := arg.split(",")
			prig.auto_orbit = false
			prig.yaw = float(pv[0])
			prig.distance = float(pv[1])
			prig.pitch_deg = float(pv[2])
		"caption":
			var chud: BattleHUD = get_tree().current_scene.get("hud")
			chud.toast(arg, 5.5)
		"siege_side":
			GameConfig.siege_mode = true
			GameConfig.siege_side = 1 if arg == "defend" else 0
			get_tree().reload_current_scene()
		"pos":
			var ppl: PlayerController = get_tree().current_scene.get("player")
			var pbm: BattleManager = get_tree().current_scene.get("battle")
			var nd := 1e9
			for j in pbm.count:
				if pbm.team[j] == 1 and pbm.state[j] != BattleManager.State.DEAD:
					nd = minf(nd, pbm.pos[j].distance_to(ppl.global_position))
			print("[scenario] t=%.1f player pos %s nearest enemy %.1f tgt %d phase %d" % [_t, ppl.global_position, nd, _aim_target, ppl.attack_phase])
		"weapon":
			var wpl: PlayerController = get_tree().current_scene.get("player")
			wpl.call("_switch_weapon", int(arg) - wpl.weapon)
		"jitter_on":
			_jit_on = true
		"jitter_off":
			_jit_on = false
			var avg := _jit_sum / maxf(_jit_n, 1)
			print("[jitter] 平均每幀加速度 %.4f m　超過 5 cm 的比例 %.2f%%　（%d 個樣本）" % [avg, 100.0 * _jit_big / maxf(_jit_n, 1), _jit_n])
		"mount":
			var mpl: PlayerController = get_tree().current_scene.get("player")
			mpl.mount_instant()
			for a in OS.get_cmdline_user_args():
				if a.begins_with("--ride-weapon="):
					mpl.weapon_set.clear()
					mpl.weapon = int(a.get_slice("=", 1))
					mpl.wdef = WeaponDefs.get_def(mpl.weapon)
			if not mpl.swing_started.is_connected(_on_swing):
				mpl.swing_started.connect(_on_swing)
				mpl.hit_landed.connect(_on_hit)
		"footstop":
			_fs_active = true
			_fs_round = 0
			_fs_phase = 0
		"shieldtest":
			_shield_test()
		"nearstart":
			_na_start()
		"nearreport":
			_na_report()
		"gbstart":
			_gb_start()
		"skillstest":
			_skills_test()
		"striketest":
			_st_active = true
			_st_round = 0
			_st_t = 0.0
			var spl: PlayerController = get_tree().current_scene.get("player")
			spl.shield_break_dealt.connect(func(_p): _st_breaks += 1)
		"passtest":
			_pt_active = true
			_pt_trial = -1
			_rng.seed = 11
		"isolate":
			var ibm: BattleManager = get_tree().current_scene.get("battle")
			ibm.ai_team = [false, false]
			var kept := {}
			for j in ibm.count:
				var sq := ibm.squad[j]
				if ibm.team[j] == 1 and not kept.has(sq):
					kept[sq] = true
				else:
					ibm.apply_damage(j, 99999.0, Vector3.ZERO)
		"charge_team":
			var cbm: BattleManager = get_tree().current_scene.get("battle")
			cbm.issue_order(int(arg), BattleManager.Order.CHARGE, Vector3.ZERO, Vector3.ZERO)
		"hud_show":
			var shud: BattleHUD = get_tree().current_scene.get("hud")
			(shud.get("_info") as Label).visible = true
		"aimbot":
			_aimbot = arg != "off"
			_aim_mode = arg
			_aim_target = -1
			if arg == "off":
				Input.action_release("move_forward")
			var apl: PlayerController = get_tree().current_scene.get("player")
			if arg != "off" and not apl.hit_landed.is_connected(_on_hit):
				apl.hit_landed.connect(_on_hit)
				apl.swing_started.connect(_on_swing)
			if arg == "ridepass":
				for a in OS.get_cmdline_user_args():
					if a == "--ride-random":
						_random_pass = true
						_rng.seed = 7
					if a.begins_with("--ride-lead="):
						_release_lead = float(a.get_slice("=", 1))
					if a.begins_with("--ride-weapon="):
						apl.weapon_set.clear()
						apl.weapon = int(a.get_slice("=", 1))
						apl.wdef = WeaponDefs.get_def(apl.weapon)
		"hitlog":
			# 記錄玩家每一下命中的相對接近速度與傷害（ridereport 時依速度分段印出）
			var hpl: PlayerController = get_tree().current_scene.get("player")
			hpl.hit_detail.connect(func(_p, d, _k, c): _hitlog.append([c, d]))
		"ridereport":
			if not _hitlog.is_empty():
				var bands := [[0.0, 4.0], [4.0, 8.0], [8.0, 12.0], [12.0, 99.0]]
				var parts: Array[String] = []
				for b in bands:
					var n := 0
					var sum := 0.0
					for h in _hitlog:
						if h[0] >= b[0] and h[0] < b[1]:
							n += 1
							sum += h[1]
					if n > 0:
						parts.append("接近速度 %.0f～%.0f m/s：%d 下、平均傷害 %.1f" % [b[0], minf(b[1], 30.0), n, sum / n])
				print("[ride_dmg] " + "　".join(parts))
			print("[ride_hits] 武器 %s　揮出 %d 次　有砍到人 %d 次（%.0f%%）　放開前目標已被馬撞到 %d 次" % [
				get_tree().current_scene.get("player").call("weapon_name"), _swings, _swing_hits, 100.0 * _swing_hits / maxf(_swings, 1), _rammed])
		"warp":
			# 把玩家傳送到最近一群敵兵前方 arg 公尺處、面向他們
			var wbf := get_tree().current_scene
			var wbm: BattleManager = wbf.get("battle")
			var wpl: PlayerController = wbf.get("player")
			var c := Vector3.ZERO
			var n := 0
			for i in wbm.count:
				if wbm.team[i] != wpl.team and wbm.state[i] != BattleManager.State.DEAD and wbm.utype[i] == BattleManager.UnitType.INFANTRY:
					c += wbm.pos[i]
					n += 1
			c /= maxf(n, 1)
			var dirx := -1.0 if wpl.team == 0 else 1.0
			var wp := Vector3(c.x + dirx * float(arg), 0, c.z)
			var tr: BattleTerrain = wbf.get("terrain")
			wp.y = tr.get_height(wp.x, wp.z) + 0.1
			wpl.global_position = wp
			wpl.facing = Vector3(-dirx, 0, 0)
			var wrig: OrbitFollowCamera = wbf.get("cam_rig")
			wrig.yaw = -PI * 0.5 if wpl.team == 0 else PI * 0.5
		"horsebeside", "foeloose":
			var bpl2: PlayerController = get_tree().current_scene.get("player")
			var r := Vector3(-bpl2.facing.z, 0, bpl2.facing.x) * 1.8
			if action == "horsebeside":
				bpl2.horse.teleport(bpl2.global_position + r, atan2(bpl2.facing.x, bpl2.facing.z))
			else:
				# 自己的馬移走，旁邊放一匹敵方的空馬（安靜站著）
				bpl2.horse.teleport(bpl2.global_position + Vector3(25, 0, 0), 0.0)
				var lbm: BattleManager = get_tree().current_scene.get("battle")
				lbm.loose.spawn(bpl2.global_position + r, Vector3.ZERO, bpl2.facing, 1 - bpl2.team, 70.0, true)
		"prompt":
			var ppl: PlayerController = get_tree().current_scene.get("player")
			print("[scenario] 互動提示：「%s」　騎馬=%s" % [Interaction.prompt(ppl), ppl.mounted])
		"pitch":
			get_tree().current_scene.get("cam_rig").pitch_deg = float(arg)
		"toast":
			var thud = get_tree().current_scene.get("hud")
			print("[scenario] 提示：", thud._toast.text if thud != null else "")
		"bowcheck":
			var bpl: PlayerController = get_tree().current_scene.get("player")
			var bsk = get_tree().current_scene.get("battle").skills
			bsk.strike_cd.fill(0.0)
			var keep := bpl.wdef
			bpl.wdef = WeaponDefs.get_def(WeaponDefs.index_of("bow"))
			print("[scenario] 拿弓放猛擊：", bsk.player_strike(bpl), "　出招中=", bpl.is_slamming())
			bpl.wdef = keep
			bsk.strike_cd.fill(0.0)
		"kbprobe":
			var kbm: BattleManager = get_tree().current_scene.get("battle")
			var kpl: PlayerController = get_tree().current_scene.get("player")
			_kb = {}
			for i in kbm.count:
				if kbm.team[i] != kpl.team and kbm.state[i] != BattleManager.State.DEAD and kbm.pos[i].distance_to(kpl.global_position) < 5.0:
					_kb[i] = [kbm.pos[i], kbm.hp[i]]
		"kbreport":
			var rbm: BattleManager = get_tree().current_scene.get("battle")
			var rpl: PlayerController = get_tree().current_scene.get("player")
			var moved: Array[String] = []
			for i in _kb:
				if rbm.hp[i] < _kb[i][1] or rbm.state[i] == BattleManager.State.DEAD:
					var a0: Vector3 = _kb[i][0]
					var d0 := Vector2(a0.x - rpl.global_position.x, a0.z - rpl.global_position.z).length()
					var d1 := Vector2(rbm.pos[i].x - rpl.global_position.x, rbm.pos[i].z - rpl.global_position.z).length()
					moved.append("%.1f→%.1f m（扣 %.0f%s）" % [d0, d1, _kb[i][1] - maxf(rbm.hp[i], 0.0), "、死" if rbm.state[i] == BattleManager.State.DEAD else ""])
			print("[scenario] 猛擊命中 %d 人，離玩家距離：%s" % [moved.size(), "　".join(moved)])
		"skill":
			# 直接放技能（不經過按鍵、不管冷卻）：shout／strike＝玩家，lord_shout／lord_strike＝紅軍電腦主將
			var sbm: BattleManager = get_tree().current_scene.get("battle")
			var spl: PlayerController = get_tree().current_scene.get("player")
			var sk := sbm.skills
			sk.strike_cd.fill(0.0)
			sk.active_cd.fill(0.0)
			match arg:
				"shout":
					print("[scenario] 戰吼 ", sk.use_active(spl.team))
				"strike":
					print("[scenario] 猛擊 ", sk.player_strike(spl))
				"lord_shout":
					print("[scenario] 主將戰吼 ", sk.use_active(1 - spl.team))
				"lord_strike":
					var lt := 1 - spl.team
					var before := sk.stat_strikes[lt]
					sk._try_strike(lt)
					if sk.stat_strikes[lt] == before:
						sbm.play_skill_anim(sbm.morale.lord[lt], &"slam")     # 前方沒人打不出去：只播動作看畫面
					print("[scenario] 主將猛擊 ", sk.stat_strikes[lt])
		"lordcheck":
			# 讀回電腦主將那一個 MultiMesh 實例的幀，確認是技能動作的列
			var qbm: BattleManager = get_tree().current_scene.get("battle")
			var r = qbm.renderer
			var ql: int = qbm.morale.lord[1]
			if r is MultiMeshSoldierRenderer and ql >= 0:
				var mm: MultiMesh = r._mms[r._kind[ql]]
				var cd := RenderingServer.multimesh_instance_get_custom_data(mm.get_rid(), r._slot[ql])
				var art: SoldierArt = r._arts[qbm.lo[ql]]
				print("[scenario] 主將幀列 %d　技能動作列：%s　C++ %s" % [int(cd.r) / 8, str({"warcry": art.actions.get("warcry"), "walk_warcry": art.actions.get("walk_warcry"), "slam": art.actions.get("slam"), "walk_slam": art.actions.get("walk_slam")}), qbm.native != null])
		"horsehere":
			var hpl: PlayerController = get_tree().current_scene.get("player")
			if hpl.horse:
				hpl.horse.teleport(hpl.global_position, atan2(hpl.facing.x, hpl.facing.z))
		"horsekill":
			var kpl: PlayerController = get_tree().current_scene.get("player")
			if kpl.horse and kpl.mounted:
				kpl.horse.take_damage(99999.0)
				kpl.call("_horse_killed")
		"lordcam":
			# 玩家（步行）站到紅軍主將旁邊，面向主將
			var lbm: BattleManager = get_tree().current_scene.get("battle")
			var lpl: PlayerController = get_tree().current_scene.get("player")
			var l: int = lbm.morale.lord[1 - lpl.team]
			if lpl.mounted:
				lpl.call("_dismount")
			if l >= 0:
				var lp := lbm.pos[l]
				lpl.global_position = lp + Vector3(-7.0 if lpl.team == 0 else 7.0, 0.3, 4.0)
				lpl.facing = Vector3(1.0 if lpl.team == 0 else -1.0, 0, 0)
				var lrig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
				lrig.yaw = -PI * 0.5 if lpl.team == 0 else PI * 0.5
				lbm.immortal = true
		"cavhorses":
			# 把紅軍前 arg 個騎兵的馬打死（只打馬），玩家站到旁邊看
			var cbm: BattleManager = get_tree().current_scene.get("battle")
			var cpl: PlayerController = get_tree().current_scene.get("player")
			cbm.immortal = false
			var killed := 0
			var at := Vector3.ZERO
			for i in cbm.count:
				if killed >= int(arg):
					break
				if cbm.team[i] != cpl.team and cbm.state[i] != BattleManager.State.DEAD and cbm.horse_hp[i] > 0.0:
					if killed == 0:
						at = cbm.pos[i]
						cpl.global_position = at + Vector3(-7.0 if cpl.team == 0 else 7.0, 0.3, 0.0)
						cpl.facing = Vector3(1.0 if cpl.team == 0 else -1.0, 0, 0)
					cbm.apply_damage(i, 99999.0, Vector3.ZERO, BattleManager.Src.MELEE, 1.0)
					killed += 1
			print("[scenario] 打死紅軍馬 %d 匹" % killed)
		"cavriders", "cavhorses_own":
			# 玩家自己陣營前 arg 個騎兵：cavriders 只打死騎士（馬留下變空馬），cavhorses_own 只打死馬（騎士落馬）
			var obm: BattleManager = get_tree().current_scene.get("battle")
			var opl: PlayerController = get_tree().current_scene.get("player")
			var n_ok := 0
			for i in obm.count:
				if n_ok >= int(arg):
					break
				if obm.team[i] == opl.team and obm.state[i] != BattleManager.State.DEAD and obm.horse_hp[i] > 0.0:
					if n_ok == 0 and action == "cavriders":
						opl.global_position = obm.pos[i] + Vector3(0.0, 0.3, 9.0)
						opl.facing = Vector3(0, 0, -1)
						var orig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
						orig.yaw = PI
					obm.apply_damage(i, 99999.0, Vector3.ZERO, BattleManager.Src.MELEE, 0.0 if action == "cavriders" else 1.0)
					n_ok += 1
			print("[scenario] %s %d" % [action, n_ok])
		"looselog":
			var lgb: BattleManager = get_tree().current_scene.get("battle")
			print("[scenario] ", lgb.horse_line().replace("\n", "　"), "　場上空馬 %d　玩家騎走 %d" % [lgb.loose.active, lgb.loose.n_player_take])
		"playertake":
			# 玩家的馬死了：站到最近的己方空馬旁邊按上馬
			var tbm: BattleManager = get_tree().current_scene.get("battle")
			var tpl: PlayerController = get_tree().current_scene.get("player")
			if tpl.mounted:
				tpl.call("_dismount")
			tpl.horse.die()
			var k := tbm.loose.nearest(tpl.global_position, tpl.team, 9999.0)
			if k >= 0:
				tpl.global_position = tbm.loose.pos[k] + Vector3(1.2, 0.3, 0.0)
				print("[scenario] 玩家騎走空馬 ", tpl.call("_take_loose_horse"), "　馬血 %d" % tpl.horse.hp)
		"herolog":
			var hp_: PlayerController = get_tree().current_scene.get("player")
			if arg == "report":
				var parts: Array[String] = []
				for e in _herolog:
					parts.append("%s %d人" % [e[0], e[1]])
				print("[hero] %s　出手 %d 次：%s　擊殺 %d　生命 %d/%d" % [hp_.weapon_name(), _herolog.size(), "、".join(parts), hp_.total_kills, hp_.hp, hp_.max_hp])
			else:
				hp_.swing_started.connect(func(_m): _herolog.append([("刺" if hp_.wdef["kind"] == "thrust" else "掃"), 0]))
				hp_.hit_landed.connect(func(n, _d): if not _herolog.is_empty(): _herolog[-1][1] += n)
		"autoatk":
			_auto_atk = arg == "on"
		"nofollowcam":
			_follow_cam = false
		"followcam":
			_follow_cam = true
		"cam":
			var rig: Node = get_tree().current_scene.get("cam_rig")
			rig.set("distance", float(arg))
		"render":
			# 截圖劇本的等待時間不畫畫面（雲端沒有顯示卡，畫一張要很久）
			get_viewport().disable_3d = arg != "1"
		"shot":
			await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute(shots_dir)
			var img := get_viewport().get_texture().get_image()
			img.save_png(shots_dir.path_join(arg + ".png"))
			var scam := get_viewport().get_camera_3d()
			print("[scenario] shot ", arg, "  相機 ", scam.global_position if scam else Vector3.ZERO, " 往下 %.0f°" % (rad_to_deg(asin(clampf(scam.global_basis.z.y, -1.0, 1.0))) if scam else 0.0))
		"report":
			var bf := get_tree().current_scene
			var bm: Node = bf.get("battle")
			var pl: Node = bf.get("player")
			if bm.get("siege") != null:
				print("   ", bm.call("siege_debug"))
			print("[scenario] hits=%d" % _hits)
			_hits = 0
			print("[scenario] t=%.0f  玩家擊殺 %d 生命 %d  %s" % [_t, pl.get("total_kills"), pl.get("hp"), bm.call("stats_text").replace("\n", " | ")])
			if int(bm.get("winner")) != -1:
				get_tree().quit()
		"quit":
			_print_growth()
			get_tree().quit()


## 人物成長：這一場騎士／英雄的出手、命中、擊殺、熟練度與經驗（有出手才印）
func _print_growth() -> void:
	for k in ["knight", "hero"]:
		var gs: CharacterStats = GameConfig.char_stats[k]
		if not gs.battle.is_empty() and not gs.battle["counts"].is_empty():
			print("[growth] %s %s" % [k, gs.battle_summary()])


# ---------------------------------------------------------------------------
# near_archers：玩家貼身時遠程兵的反應（量測用）
# ---------------------------------------------------------------------------
var _na_mode := ""
var _na_n := 0              # 取樣：每個物理步 × 3 公尺內的遠程兵
var _na_on_me := 0
var _na_drawn := 0
var _na_far := 0            # 目標在 6 公尺外（還在射遠處）
var _na_dmg := 0.0
var _na_hp0 := 0.0
var _na_time := 0.0         # 身邊有遠程兵的時間
var _na_kills0 := 0
var _na_dir := 1.0


func _na_start() -> void:
	_na_mode = "foot"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--na-mode="):
			_na_mode = a.get_slice("=", 1)
	var bm: BattleManager = get_tree().current_scene.get("battle")
	var pl: PlayerController = get_tree().current_scene.get("player")
	if _na_mode in ["foot", "stand"]:
		_gb_start()
		_gb_on = _na_mode == "foot"
	else:
		pl.mount_instant()
	pl.max_hp = 100000.0
	pl.hp = pl.max_hp
	_na_hp0 = pl.hp
	_na_kills0 = bm.alive_count[1]
	_na_place(bm, pl)


## 把玩家放到紅軍遠程兵中央
func _na_place(bm: BattleManager, pl: PlayerController) -> void:
	var c := Vector3.ZERO
	var n := 0
	for i in bm.count:
		if bm.team[i] != pl.team and bm.state[i] != BattleManager.State.DEAD:
			c += bm.pos[i]
			n += 1
	if n == 0:
		return
	var at := bm.pos[_na_nearest(bm, pl, c / n)] + Vector3(-1.8, 0.1, 0)
	if pl.mounted and pl.horse:
		pl.horse.global_position = at
	pl.global_position = at


func _na_nearest(bm: BattleManager, pl: PlayerController, at: Vector3) -> int:
	var best := 0
	var bd := INF
	for i in bm.count:
		if bm.team[i] != pl.team and bm.state[i] != BattleManager.State.DEAD and bm.pos[i].distance_squared_to(at) < bd:
			bd = bm.pos[i].distance_squared_to(at)
			best = i
	return best


func _na_step(delta: float) -> void:
	var bm: BattleManager = get_tree().current_scene.get("battle")
	var pl: PlayerController = get_tree().current_scene.get("player")
	if pl.mounted and pl.horse:
		pl.horse.hp = 100000.0
		if _na_mode == "pass":
			var rig: OrbitFollowCamera = get_tree().current_scene.get("cam_rig")
			var tf := bm.pos[_na_nearest(bm, pl, pl.global_position)] - pl.global_position
			if Vector2(tf.x, tf.z).length() > 18.0:
				rig.yaw = lerp_angle(rig.yaw, atan2(-tf.x, -tf.z), 0.2)
			Input.action_press("move_forward")
	var near := 0
	for i in bm.count:
		if bm.team[i] == pl.team or bm.state[i] == BattleManager.State.DEAD or bm._l_side[bm.lo[i]] != 1:
			continue
		var d := Vector2(bm.pos[i].x - pl.global_position.x, bm.pos[i].z - pl.global_position.z).length()
		if d > 3.0:
			continue
		near += 1
		_na_n += 1
		var tg := bm.target[i]
		if tg == BattleManager.TARGET_PLAYER:
			_na_on_me += 1
		elif tg >= 0 and bm.pos[tg].distance_to(bm.pos[i]) > 6.0:
			_na_far += 1
		if bm.side_out[i] == 1:
			_na_drawn += 1
	if near > 0:
		_na_time += delta
	elif _na_mode in ["stand", "ride"] and _t > 1.0:
		_na_place(bm, pl)         # 身邊沒人了：移到下一個
	_na_dmg += maxf(_na_hp0 - pl.hp, 0.0)
	_na_hp0 = pl.hp


func _na_report() -> void:
	var bm: BattleManager = get_tree().current_scene.get("battle")
	var n := maxf(_na_n, 1)
	print("NEAR %s" % JSON.stringify({"mode": _na_mode, "on_me": snappedf(_na_on_me / n, 0.001), "drawn": snappedf(_na_drawn / n, 0.001),
		"far": snappedf(_na_far / n, 0.001), "near_avg": snappedf(_na_n / maxf(_na_time * 60.0, 1), 0.01), "dps": snappedf(_na_dmg / 39.6, 0.01),
		"red_lost": _na_kills0 - bm.alive_count[1]}))


# ---------------------------------------------------------------------------
# growth_bench：玩家自動駕駛（量成長用，不是給人看的 AI）
# ---------------------------------------------------------------------------
var _gb_on := false
var _gb_bot := "active"
var _gb_tgt := -1
var _gb_think := 0.0
var _gb_gap := 0.0          # 下一刀之前還要等多久
var _gb_draw := -1.0        # 弓：拉弓計時
const GB_BOTS := {
	# 出手間隔（收招完後再等幾秒）、找敵半徑、低於幾成血退後、挑正在跟別人打的敵人
	"casual": {"gap": Vector2(0.9, 1.8), "seek": 14.0, "retreat": 0.5, "flank": false, "draw": 1.25},
	"active": {"gap": Vector2(0.2, 0.5), "seek": 25.0, "retreat": 0.25, "flank": false, "draw": 1.05},
	"expert": {"gap": Vector2(0.0, 0.08), "seek": 40.0, "retreat": 0.3, "flank": true, "draw": 1.0},
}


func _gb_start() -> void:
	var pl: PlayerController = get_tree().current_scene.get("player")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bot="):
			_gb_bot = a.get_slice("=", 1)
		elif a.begins_with("--gb-weapon=") and not pl.hero:
			pl.weapon = WeaponDefs.index_of(a.get_slice("=", 1))
			pl.wdef = WeaponDefs.get_def(pl.weapon)
	if not GB_BOTS.has(_gb_bot):
		_gb_bot = "active"
	if pl.mounted:
		pl.call("_dismount")
	pl.respawn_enabled = true
	GameConfig.char_stats["hero" if pl.hero else "knight"].begin_battle()
	print("[gb] bot=%s 武器=%s（%s）" % [_gb_bot, pl.weapon_name(), CharacterStats.weapon_class(pl.wdef)])
	_gb_on = true


func _gb_press(on: bool, act := "attack") -> void:
	var ev := InputEventAction.new()
	ev.action = act
	ev.pressed = on
	Input.parse_input_event(ev)
	if on:
		Input.action_press(act)
	else:
		Input.action_release(act)


func _gb_step(delta: float) -> void:
	var bf := get_tree().current_scene
	var bm: BattleManager = bf.get("battle")
	var pl: PlayerController = bf.get("player")
	var rig: OrbitFollowCamera = bf.get("cam_rig")
	if bm == null or pl == null or pl.dead:
		_gb_press(false)
		Input.action_release("move_forward")
		Input.action_release("move_back")
		_gb_draw = -1.0
		return
	var cfg: Dictionary = GB_BOTS[_gb_bot]
	var bow: bool = pl.wdef["kind"] == "bow"
	var pp := pl.global_position
	_gb_think -= delta
	if _gb_think <= 0.0 or _gb_tgt < 0 or bm.state[_gb_tgt] == BattleManager.State.DEAD:
		_gb_think = 0.33
		_gb_tgt = -1
		var best := 1e9
		for j in bm.count:
			if bm.team[j] == pl.team or bm.state[j] == BattleManager.State.DEAD:
				continue
			var d := Vector2(bm.pos[j].x - pp.x, bm.pos[j].z - pp.z).length()
			if d > float(cfg["seek"]):
				continue
			var sc := d
			if bool(cfg["flank"]) and bm.state[j] == BattleManager.State.ENGAGE and bm.target[j] >= 0:
				sc -= 4.0          # 高手：先砍正在跟別人打的
			if bool(cfg["flank"]):
				sc -= 3.0 * clampf(1.0 - bm.hp[j] / maxf(float(BattleManager.U_HP[bm.utype[j]]), 1.0), 0.0, 1.0)
			if sc < best:
				best = sc
				_gb_tgt = j
	var low := pl.hp < pl.max_hp * float(cfg["retreat"])
	if _gb_tgt < 0:
		# 沒有敵人在範圍內：跟著己方大軍往敵方走
		Input.action_release("move_back")
		var ec := Vector3.ZERO
		var n := 0
		for j in bm.count:
			if bm.team[j] != pl.team and bm.state[j] != BattleManager.State.DEAD:
				ec += bm.pos[j]
				n += 1
		if n > 0 and not low:
			var tf0 := ec / n - pp
			rig.yaw = lerp_angle(rig.yaw, atan2(-tf0.x, -tf0.z), 0.15)
			Input.action_press("move_forward")
		else:
			Input.action_release("move_forward")
		return
	var tf := bm.pos[_gb_tgt] - pp
	var fd := Vector2(tf.x, tf.z).length()
	_gb_gap -= delta
	if bow:
		var cam: Camera3D = rig.camera
		var tgt := bm.pos[_gb_tgt] + Vector3(0, 1.25, 0) + bm.vel[_gb_tgt] * (fd / 50.0)
		var to := tgt - cam.global_position
		rig.yaw = lerp_angle(rig.yaw, atan2(-to.x, -to.z), 0.3)
		rig.pitch_deg = lerpf(rig.pitch_deg, clampf(-rad_to_deg(atan2(to.y, Vector2(to.x, to.z).length())), -60.0, 88.0), 0.3)
		Input.action_press("move_back") if fd < 12.0 else Input.action_release("move_back")
		Input.action_press("move_forward") if fd > 30.0 and not low else Input.action_release("move_forward")
		if _gb_draw < 0.0 and _gb_gap <= 0.0 and pl.draw_t < 0.0 and pl.get("_release_t") < 0.0:
			_gb_press(true)
			_gb_draw = 0.0
		elif _gb_draw >= 0.0:
			_gb_draw += delta
			if _gb_draw >= float(pl.wdef["draw_time"]) * pl.call("_prof_t") * float(cfg["draw"]):
				_gb_press(false)
				_gb_draw = -1.0
				var g: Vector2 = cfg["gap"]
				_gb_gap = _rng.randf_range(g.x, g.y)
		return
	rig.yaw = lerp_angle(rig.yaw, atan2(-tf.x, -tf.z), 0.25)
	if low and fd < 6.0:
		Input.action_release("move_forward")
		Input.action_press("move_back")         # 低血：邊退邊打
	else:
		Input.action_release("move_back")
		Input.action_press("move_forward") if fd > pl.reach() * 0.85 else Input.action_release("move_forward")
	if Input.is_action_pressed("attack"):
		_gb_press(false)
		return
	if fd < pl.reach() + 0.3 and pl.attack_phase == 0 and _gb_gap <= 0.0:
		_gb_press(true)
		var g2: Vector2 = cfg["gap"]
		_gb_gap = _rng.randf_range(g2.x, g2.y) + float(pl.call("_wt")) + float(pl.call("_st")) + float(pl.call("_rt"))     # 熟練度加快的動作時間


# --- 階段 6 驗收用探針（只讀戰場資料） ---
var _aw_prev := PackedVector3Array()
var _aw_dead0 := -1


func _away_probe() -> void:
	var bf := get_tree().current_scene
	var bm: BattleManager = bf.get("battle")
	var pl: PlayerController = bf.get("player")
	var dead := bm.count - bm.alive_count[0] - bm.alive_count[1]
	var still := 0
	var still_eng := 0
	var still_arc := 0
	var alive := 0
	var c := Vector3.ZERO
	for i in bm.count:
		if bm.state[i] == BattleManager.State.DEAD:
			continue
		alive += 1
		c += bm.pos[i]
		if _aw_prev.size() == bm.count and bm.pos[i].distance_to(_aw_prev[i]) < 0.05:
			still += 1
			if bm.state[i] == BattleManager.State.ENGAGE:
				still_eng += 1
			if bm.utype[i] == BattleManager.UnitType.ARCHER:
				still_arc += 1
	c /= maxf(1, alive)
	print("[away] t=%.0f 玩家離戰場中心 %.0f m　存活 %d/%d　這段新陣亡 %d　5 秒內完全沒動 %d 人（其中交戰狀態 %d、弓兵 %d）　勝方 %d" % [
		_t, Vector2(pl.global_position.x - c.x, pl.global_position.z - c.z).length(), bm.alive_count[0], bm.alive_count[1],
		0 if _aw_dead0 < 0 else dead - _aw_dead0, still, still_eng, still_arc, bm.winner])
	_aw_dead0 = dead
	_aw_prev = bm.pos.duplicate()


var _idle_sq_s := 0.0


## 我方（玩家那一方）有幾隊站在遠處發呆：沒潰散、離最近的「沒潰散」敵人超過 30 m，而敵方還有沒潰散的小隊
func _idle_probe() -> void:
	var bm: BattleManager = get_tree().current_scene.get("battle")
	var t := bm.player_team()
	var foes := 0
	for s in bm.squad_count:
		if bm.squad_team[s] != t and bm.squad_alive[s] > 0 and bm.squad_order[s] != BattleManager.Order.ROUT:
			foes += 1
	var idle: Array[String] = []
	for s in bm.squad_count:
		if bm.squad_team[s] != t or bm.squad_alive[s] <= 0 or bm.squad_order[s] == BattleManager.Order.ROUT or foes == 0:
			continue
		var best := 1e9
		for e in bm.squad_count:
			if bm.squad_team[e] == t or bm.squad_alive[e] <= 0 or bm.squad_order[e] == BattleManager.Order.ROUT:
				continue
			best = minf(best, Vector2(bm.squad_center[e].x - bm.squad_center[s].x, bm.squad_center[e].z - bm.squad_center[s].z).length() - bm.squad_spread[e])
		var busy := 0
		var j := bm._sq_head[s]
		while j != -1:
			if bm.target[j] != BattleManager.NO_TARGET or bm.vel[j].length() > 0.5:
				busy += 1
			j = bm._sq_next[j]
		if best > 30.0 and busy == 0:
			idle.append("隊%d %s %s 士氣%.0f 集結%d次 最近敵 %.0fm" % [s, bm.order_name(bm.squad_order[s]), ["步", "弓", "騎", "劍"][bm.squad_type[s]] if bm.squad_type[s] < 4 else "?", bm.morale.morale[s], bm.morale.rallies[s], best])
	_idle_sq_s += idle.size() * 5.0
	print("[idle] t=%.0f 存活 %d/%d　敵方作戰中小隊 %d　我方遠處發呆 %d 隊（累計 %.0f 隊秒）%s" % [_t, bm.alive_count[0], bm.alive_count[1], foes, idle.size(), _idle_sq_s, ("　" + "；".join(idle)) if not idle.is_empty() else ""])


var _op_active := false
var _op_t0 := 0.0
var _op_eng := PackedInt32Array()
var _op_tgt := PackedInt32Array()
var _op_marks := [0.05, 0.1, 0.25, 0.5, 1.0, 2.0]
var _op_next := 0
var _op_order := 0
var _op_switch_t := -1.0


func _order_probe_start(action: String) -> void:
	var bf := get_tree().current_scene
	var bm: BattleManager = bf.get("battle")
	var pl: PlayerController = bf.get("player")
	_op_eng = PackedInt32Array()
	_op_tgt = PackedInt32Array()
	for i in bm.count:
		if bm.team[i] == 0 and bm.state[i] == BattleManager.State.ENGAGE and bm.target[i] >= 0:
			_op_eng.append(i)
			_op_tgt.append(bm.target[i])
	_op_order = BattleManager.Order.FOLLOW if action == "order_follow" else BattleManager.Order.HOLD
	print("[order] t=%.2f 按下 %s　馬速 %.1f m/s　交戰中士兵 %d 人" % [_t, action, pl.horse.speed if pl.horse else 0.0, _op_eng.size()])
	var fe := _free_exec(bm)
	print("[order] 按下前：非交戰士兵 %d 人，正朝自己的隊形位置移動或已到位 %d（舊命令）" % [fe[0], fe[1]])
	_run([0.0, "tap", action])
	_op_active = true
	_op_t0 = _t
	_op_next = 0
	_op_switch_t = -1.0


func _order_probe_step() -> void:
	var bm: BattleManager = get_tree().current_scene.get("battle")
	var pl: PlayerController = get_tree().current_scene.get("player")
	var dt := _t - _op_t0
	var n_sq := 0
	var n_sw := 0
	for s in bm.squad_count:
		if bm.squad_team[s] == 0 and bm.squad_alive[s] > 0:
			n_sq += 1
			if bm.squad_order[s] == _op_order:
				n_sw += 1
	if _op_switch_t < 0.0 and n_sw == n_sq:
		_op_switch_t = dt
		print("[order] +%.3f 秒：%d 隊全部切換成新命令" % [dt, n_sq])
	if _op_next < _op_marks.size() and dt >= _op_marks[_op_next]:
		_op_next += 1
		var keep := 0
		var lost := 0
		var still_alive := 0
		for k in _op_eng.size():
			var i := _op_eng[k]
			if bm.state[i] == BattleManager.State.DEAD:
				continue
			still_alive += 1
			if bm.target[i] == _op_tgt[k]:
				keep += 1
			elif bm.target[i] < 0:
				lost += 1
		var fe := _free_exec(bm)
		var free: int = fe[0]
		var exec: int = fe[1]
		print("[order] +%.2f 秒：小隊切換 %d/%d　原交戰士兵還活著 %d 人，目標不變 %d、沒目標 %d　非交戰士兵 %d 人，正朝自己的隊形位置移動或已到位 %d" % [
			dt, n_sw, n_sq, still_alive, keep, lost, free, exec])
	if _op_next >= _op_marks.size():
		_op_active = false


## 沒在交戰的己方士兵：速度朝向自己的隊形槽位（或已在槽位 2.5 m 內）的人數 → [總數, 正在執行]
func _free_exec(bm: BattleManager) -> Array:
	var free := 0
	var exec := 0
	for i in bm.count:
		if bm.team[i] != 0 or bm.state[i] == BattleManager.State.DEAD or bm.state[i] == BattleManager.State.ENGAGE:
			continue
		free += 1
		var to := bm.slot_position(bm.squad[i], bm.slot[i]) - bm.pos[i]
		to.y = 0.0
		var v := bm.vel[i]
		v.y = 0.0
		if to.length() < 2.5 or (v.length() > 0.5 and v.normalized().dot(to.normalized()) > 0.7):
			exec += 1
	return [free, exec]
