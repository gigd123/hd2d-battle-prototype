shader_type spatial;
// 新美術的玩家與坐騎（HdSprite）：每個圖層一個節點，幀與顏色直接給
uniform float frame = 0.0;
uniform float flip = 0.0;
uniform vec3 modulate : source_color = vec3(1.0);     // 受擊閃紅、倒地變暗
uniform vec3 team : source_color = vec3(0.18, 0.40, 0.84);
// 騎在馬上的人：節點放在鞍座的位置（隨鏡頭俯角移動），不是腳下的地面
uniform vec3 foot = vec3(0.0);           // 從節點到馬腳底：人與馬用同一個被看的角度，才會一起傾斜、不會互相穿插
uniform vec3 shadow_shift = vec3(0.0);   // 從節點到鞍座在世界裡真正的位置：影子不跟著鏡頭俯角跑
#define UNIT_FOOT foot
#define UNIT_SHADOW shadow_shift
#define UNIT_FRAME frame
#define UNIT_FLIP flip
#define UNIT_FX vec2(0.0)
#define UNIT_MODULATE modulate
#define UNIT_TEAM team
#include "res://shaders/hd_unit.gdshaderinc"
