shader_type spatial;
// 新美術的玩家與坐騎（HdSprite）：每個圖層一個節點，幀與顏色直接給
uniform float frame = 0.0;
uniform float flip = 0.0;
uniform vec3 modulate : source_color = vec3(1.0);     // 受擊閃紅、倒地變暗
uniform vec3 team : source_color = vec3(0.18, 0.40, 0.84);
#define UNIT_FRAME frame
#define UNIT_FLIP flip
#define UNIT_FX vec2(0.0)
#define UNIT_MODULATE modulate
#define UNIT_TEAM team
#include "res://shaders/hd_unit.gdshaderinc"
