shader_type spatial;
// 新美術的士兵 MultiMesh：INSTANCE_CUSTOM = (幀編號 列*8+欄, 水平翻轉, 閃白, 變暗)；COLOR = 陣營色（只用來分藍紅，顏色用下面兩個）
uniform vec3 team_blue : source_color = vec3(0.18, 0.40, 0.84);
uniform vec3 team_red : source_color = vec3(0.84, 0.20, 0.18);
#define UNIT_FRAME INSTANCE_CUSTOM.x
#define UNIT_FLIP INSTANCE_CUSTOM.y
#define UNIT_FX INSTANCE_CUSTOM.zw
#define UNIT_TEAM (COLOR.b > COLOR.r ? team_blue : team_red)
#include "res://shaders/hd_unit.gdshaderinc"
