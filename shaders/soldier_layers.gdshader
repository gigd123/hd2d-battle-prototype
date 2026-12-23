shader_type spatial;
// 新美術的士兵 MultiMesh（零件疊圖）：身體、盾、武器、馬各用自己的圖集，畫的時候由前往後找第一個有圖的零件，
// 不用替每種兵、每種狀態各合成一張（見 HdAtlas.layered）。其他跟 soldier_hd 一樣。
uniform vec3 team_blue : source_color = vec3(0.18, 0.40, 0.84);
uniform vec3 team_red : source_color = vec3(0.84, 0.20, 0.18);
#define UNIT_LAYERS
#define UNIT_FRAME INSTANCE_CUSTOM.x
#define UNIT_FLIP INSTANCE_CUSTOM.y
#define UNIT_FX INSTANCE_CUSTOM.zw
#define UNIT_TEAM (COLOR.b > COLOR.r ? team_blue : team_red)
#include "res://shaders/hd_unit.gdshaderinc"
