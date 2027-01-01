class_name ArmorStyles
extends RefCounted
## 同一國、減傷一樣但外觀不同的頭盔與盔甲（Leo 2026-12-31：每種外觀都分成一件）。兵種身上穿什麼樣子，撿到、買到的就是那一件。
## 物品 id 的第四段就是這裡的編號："armor:mail:b:buren" = 承胤步人甲，減傷、價錢照第二段（UnitDefs.ARMORS 的 mail）。
## 沒有第四段的 = 那一國那一種盔甲的基本款（"armor:plate:a" 瓦爾德馬克板甲）。
## 加一件：STYLES、LOOKS 各加一行，tools/sprite_baker/wear_rigs.gd 的 PIECES 加圖層（body_國_編號、helm_國_編號）再烘。

## 國 → 編號 → [名字, 借用哪個圖層（"" = 自己的）, true = 名字前面不加國名]。編號一國之內不重複
const STYLES := {
	"a": {
		"padded_jack": ["短棉甲"], "riveted": ["鉚釘布甲"], "jerkin": ["皮背心"], "squire": ["侍從罩袍", "body_a_mail"],
		"plate_tabard": ["胸甲罩袍"], "breast_mail": ["胸甲鎖子甲"],
		"skullcap": ["圓頂盔"], "kettle": ["寬邊盔"], "beaked": ["尖嘴盔"], "coif": ["鎖甲頭巾"], "nasal": ["護鼻盔"],
		"archer_kettle": ["弓手寬邊盔", "helm_a_kettle"], "rider_cap": ["輕騎圓頂盔", "helm_a_skullcap"],
		"gale": ["疾風盔", "", true], "ironrock": ["鐵岩盔", "", true],
	},
	"b": {
		"xbow_scale": ["弩手短札甲", "body_b_short_scale"], "rider_vest": ["騎手皮背心"],
		"short_scale": ["短札甲"], "buren": ["步人甲"], "hide_scale": ["皮札甲"], "modao": ["陌刀手甲"],
		"elite_modao": ["精銳陌刀手甲"], "heavy_xbow": ["重弩手甲"], "elite_xbow": ["精銳重弩手甲"], "plain_mirror": ["素面明光甲"],
		"elite_buren": ["精製步人甲"], "mirror": ["明光甲"],
		"iron_pot": ["鐵缽盔"], "buren_helm": ["步人盔"], "hide_dome": ["皮頂盔", "helm_b_leather_cap"], "plume": ["高纓盔"], "mask": ["覆面盔"],
		"iron_hat": ["鐵笠盔"], "elite_hat": ["精製鐵笠盔"], "phoenix": ["鳳翅盔"], "veil": ["垂簾盔"],
		"futou": ["軟腳幞頭"], "rider_pot": ["輕騎鐵缽盔", "helm_b_iron_pot"], "hongyi": ["鴻翼盔", "", true],
	},
	"c": {
		"wool_coat": ["羊毛長衣", "body_c_none"], "sheepskin": ["羊皮背心"], "quilted_coat": ["絎縫長衣"],
		"royal_archer": ["王室弓手甲"], "noble_coat": ["毛邊騎裝"], "ranger": ["雪境獵裝", "", true],
		"scout": ["馴鹿騎裝", "", true],
		"fur_scale": ["毛邊鱗片甲"], "rider_mail": ["騎兵鎖子甲"], "rider_scale": ["騎士鱗片甲"],
		"fur_brim": ["毛邊鐵盔"], "tall_fur": ["高頂毛帽"], "royal_hood": ["王室兜帽"], "masked": ["覆面尖盔"], "cone_fur": ["毛邊尖盔"],
		"wool_hood": ["羊毛兜帽"], "ice_hood": ["禦寒兜帽"],
		"bear": ["雪熊頭盔", "", true], "antler": ["雪鹿兜帽", "", true], "ranger_hood": ["雪境兜帽", "", true],
	},
	"d": {
		"red_tunic": ["紅布短衣"], "fur_archer": ["毛皮射手甲"], "wolf": ["狼皮戰衣", "", true],
		"heavy_pelt": ["毛皮重鎖甲"], "long_mail": ["長鎖子甲"], "rider_leather": ["騎手皮甲"],
		"maiden_mail": ["盾女鎖甲", "", true], "maiden_scale": ["盾女札甲", "", true], "maiden_scarf": ["盾女巾甲", "", true],
		"nasal": ["護鼻盔"], "gilded": ["鑲金盔"], "fur_hood": ["毛皮兜帽"], "horsetail": ["馬尾盔"], "moss_hood": ["苔色兜帽"],
		"wolf_head": ["狼首盔", "", true], "wolf_mask": ["狼面盔", "", true], "lynx": ["山貓盔", "", true],
		"maiden_nasal": ["盾女護鼻盔", "", true], "maiden_spectacle": ["盾女護眼盔", "", true],
	},
	"e": {
		"quilted_vest": ["絎縫背心", "body_e_none"], "light_rider": ["輕騎甲衣", "body_e_mail"], "xbow_plate": ["弩手板片甲"],
		"half_plate": ["鋼鐵半身甲"], "breast_jack": ["鋼鐵胸甲衣"], "royal_xbow": ["王室弩手甲"], "rider_breast": ["騎兵鋼胸甲"], "knight": ["騎士鋼甲"],
		"iron_cap": ["鐵帽盔"], "sallet": ["長尾盔"], "bucket": ["桶盔", "helm_e_great_helm"], "grey_coif": ["灰布頭巾盔"], "gorget_hat": ["護喉盔"],
		"beak_sallet": ["尖面盔"], "barbute": ["開縫盔"], "royal_crest": ["王室冠飾盔"], "knight_helm": ["騎士鋼盔"],
	},
}
## 基本款在這一國的樣子有自己的叫法時，用這個名字（減傷、圖都不變）
const BASE := {
	"b": {"mail": "山文甲", "brigandine": "精製山文甲"},
	"c": {"gambeson": "皮胸甲"},
}
## 兵種外型（UnitDefs 的 look）→ [身體, 頭] 的編號；"" 或沒列 = 基本款
const LOOKS := {
	"a_archer": ["padded_jack", "archer_kettle"], "a_crossbow": ["riveted", "skullcap"], "a_light_cav": ["jerkin", "rider_cap"], "a_squire": ["squire", "coif"],
	"a_spearman": ["", "skullcap"], "a_swordsman": ["", "kettle"], "a_heavy_inf": ["plate_tabard", "beaked"], "a_noble_cav": ["breast_mail", "nasal"],
	"k_a_gale": ["", "gale"], "k_a_ironrock": ["", "ironrock"],
	"b_crossbow": ["xbow_scale", "iron_hat"], "b_light_cav": ["rider_vest", "rider_pot"], "b_strongbow": ["", "futou"],
	"b_spearman": ["short_scale", "iron_pot"], "b_heavy_spear": ["buren", "buren_helm"], "b_dao_shield": ["hide_scale", "hide_dome"],
	"b_modao": ["modao", "plume"], "b_elite_modao": ["elite_modao", "mask"], "b_heavy_xbow": ["heavy_xbow", "buren_helm"], "b_elite_xbow": ["elite_xbow", "elite_hat"],
	"b_armored_cav": ["plain_mirror", ""], "b_elite_spear": ["elite_buren", "veil"], "b_elite_cav": ["mirror", "phoenix"],
	"b_hongyi_guard": ["", "hongyi"], "b_hongyi_rider": ["", "hongyi"],
	"c_militia": ["wool_coat", ""], "c_militia_archer": ["sheepskin", "wool_hood"], "c_archer": ["quilted_coat", "ice_hood"], "c_strongbow": ["", "tall_fur"],
	"c_royal_bow": ["royal_archer", "royal_hood"], "c_ranger": ["ranger", "ranger_hood"], "c_light_cav": ["noble_coat", ""],
	"c_reindeer_scout": ["scout", "wool_hood"], "c_snow_deer": ["", "antler"],
	"c_infantry": ["", "fur_brim"], "c_heavy_inf": ["fur_scale", ""], "c_cav": ["rider_mail", "fur_brim"], "c_knight": ["rider_scale", "masked"],
	"c_elite_guard": ["", "cone_fur"], "c_bear": ["", "bear"],
	"d_berserker": ["wolf", "wolf_head"], "d_archer": ["red_tunic", "moss_hood"], "d_elite_archer": ["fur_archer", "fur_hood"],
	"d_sword_warrior": ["", "nasal"], "d_heavy_sword": ["heavy_pelt", ""], "d_heavy_javelin": ["long_mail", "nasal"], "d_light_cav": ["rider_leather", "horsetail"],
	"d_elite_berserker": ["", "wolf_mask"], "d_elite_heavy": ["", "gilded"], "y_d_lynx": ["", "lynx"],
	"s_maiden_axe": ["maiden_mail", "maiden_nasal"], "s_maiden_sword": ["maiden_scale", "maiden_nasal"], "s_maiden_mask": ["maiden_scarf", "maiden_spectacle"],
	"e_levy": ["", "iron_cap"], "e_xbow": ["quilted_vest", "grey_coif"], "e_light_cav": ["light_rider", "iron_cap"], "e_heavy_xbow": ["xbow_plate", "gorget_hat"],
	"e_heavy_inf": ["half_plate", "sallet"], "e_elite_xbow": ["breast_jack", "iron_cap"], "e_royal_xbow": ["royal_xbow", "beak_sallet"],
	"e_cav": ["rider_breast", "barbute"], "e_knight": ["knight", "knight_helm"], "e_royal_guard": ["", "bucket"], "e_royal_knight": ["", "royal_crest"],
}


static func has(nation: String, style: String) -> bool:
	return STYLES.has(nation) and STYLES[nation].has(style)


static func name_of(nation: String, style: String) -> String:
	return STYLES[nation][style][0]


## 名字本身就看得出是誰的，不加國名
static func own(nation: String, style: String) -> bool:
	return STYLES[nation][style].size() > 2


## 圖層名（art/hd/wear）；kind = "body"、"helm"
static func layer(kind: String, nation: String, style: String) -> String:
	var s: Array = STYLES[nation][style]
	return s[1] if s.size() > 1 and s[1] != "" else "%s_%s_%s" % [kind, nation, style]


## 同一個外型換穿較厚的頭盔時，改用那一件的名字（柯蕾特 13 級的鐵盔和弓手的皮帽不能同名）
const HEAVIER := {"helmet": {"archer_kettle": "kettle"}}


## 這個外型的兵身上那一件是哪個編號；part = "body"、"head"
static func of_look(look: String, nation: String, part: String) -> String:
	var s: String = LOOKS.get(look, ["", ""])[0 if part == "body" else 1]
	return s if has(nation, s) else ""
