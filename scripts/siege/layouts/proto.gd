extends RefCounted
## 現有的攻城測試場。欄位說明在 siege_layout.gd；這裡把每個數字都寫出來，當成新城的範本。

const LAYOUT := {
	"id": "proto", "name": "攻城測試場",
	"siege": {
		"faces": [{
			"wall_x0": 8.0, "wall_x1": 12.0, "walk_x0": 8.7, "wall_h": 6.5, "nav_fix": false, "wall_ends": Vector2(-82, 82), "end_towers": [-46.0, 46.0],
			"gate_z": 0.0, "gate_half": 2.5, "gate_tunnel_h": 4.9, "gate_hp": 3200.0,
			"bastion_x": Vector2(5.4, 8.0), "bastion_z": Vector2(3.0, 6.6), "tower_h": 2.6, "tower_x0": 5.9, "tower_x1": 10.2,
			"stair_run": 4.2, "stair_z1": 10.8,
			"ladder_z": [-30.0, -14.0, 18.0], "ladder_run": 3.4,
			"ramp_z": [-24.0, 9.0], "ramp_run": 9.0, "ramp_half": 1.5,
			"keep": true, "inner_x": 30.0, "inner_half": 20.0,
			# 守方。第一隊遠程站城門正上方（2026-12-16）：城門兩側的塔樓會擋住旁邊牆段的弓兵，只有城門正上方和塔頂射得到推攻城槌的人
			"def_archers": ["gate", "tower-", "tower+", -38.0, -22.0, 26.0, 34.0, -48.0, 46.0], "tower_spot": Vector2(7.9, 3.5),
			"gate_guard": Vector2(16.5, 3.4), "reserve_x": 27.0, "reserve_dx": 6.0, "reserve_z": [-14.0, 0.0, 14.0],
			"gate_block": [Vector2(15.5, -3.6), Vector2(15.5, 3.6), Vector2(19.0, -6.5), Vector2(19.0, 0.0), Vector2(19.0, 6.5),
				Vector2(22.5, -3.6), Vector2(22.5, 3.6)],
			"def_player": Vector2(10.0, -9.0), "def_horse": Vector2(22.0, -9.0),
			# 攻方
			"ram_x": -36.0, "att_ladder_x": -24.0,
			"att_archer_x": -19.0, "att_archer_z": [-47.0, -40.0, -22.0, -6.0, 6.0, 29.0, 37.0, 45.0, -56.0, 53.0],
			"att_cavalry_x": -52.0, "att_cavalry_z": [-12.0, 12.0, -40.0, 40.0, -26.0, 26.0], "att_player": Vector2(-50.0, 6.0),
		}],
		"moat": {},          # 保留：護城河
		"engines": [],       # 保留：投石機、攻城塔
	},
}
