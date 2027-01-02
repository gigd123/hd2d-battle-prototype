#!/usr/bin/env python3
"""產生蠻族兵種的烘圖設定（configs/look_*.json、hd_horse_*.json），並印出要烘的工作：一行一個「設定檔 圖層」。

用法：python3 tools/sprite_baker/look_configs.py n > jobs.txt（wear 玩家與夥伴換裝，n、o、f、m 蠻族四群，hy 鴻翼背嵬，b4 B 國第 4 階步兵與弩兵，sm D 國盾女，ly D 國貓爪團，ig A 國疾風與鐵岩，l 國王與領主，p 平民、pt 只有蠻族平民）
      xargs -a jobs.txt -P4 -L1 sh -c 'xvfb-run -a godot --path . res://tools/sprite_baker/hd_baker.tscn -- --config=res://tools/sprite_baker/configs/$0.json --layers=$1'
      全部烘完再 godot --headless --import --path .
烘圖途中不要改 tools/sprite_baker 的程式：每個工作各開一次 Godot，改到一半會讀到錯的。
"""
import json
import os
import sys

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'configs', '')
def dump(o,p):
    L=o.pop('layers',None); h=o.pop('holdouts',None)
    s='{\n'+',\n'.join('  %s: %s'%(json.dumps(k),json.dumps(v)) for k,v in o.items())
    if h is not None: s+=',\n  "holdouts": '+json.dumps(h)
    if L: s+=',\n  "layers": [\n'+',\n'.join('    '+json.dumps(l) for l in L)+'\n  ]'
    open(p,'w').write(s+'\n}\n')
ALWAYS=['attack_b','walk_attack_b','heavy_b','walk_heavy_b','*ready*','hurt','parry','walk_parry','bow_draw','bow_release','walk_bow']
RIDEX=['ride_attack_b','ride_heavy_b','ride_parry']
G={'swing':['attack_a','walk_attack_a','ride_attack_a'],'thrust':['thrust','walk_thrust','ride_thrust','ride_couch'],'heavy':['heavy_a','walk_heavy_a','ride_heavy_a'],
   'bow':['bow_shoot','ride_bow'],'xbow':['xbow_shoot'],'throw':['throw'],'block':['block','walk_block','ride_block'],'pavise':['pavise_block','walk_pavise_block']}
W={'spear_b':('thrust','Weapon__*'),'sword':('swing','Weapon__*'),'dagger':('swing','Weapon__*'),'spear':('thrust','Spear__*'),'pike':('thrust','Spear__*'),'lance':('thrust','Lance__*'),'bow':('bow','Bow_*'),'crossbow':('xbow','Xbow_*'),
   'mace_hl':('swing','MaceHL_*'),'mace_hs':('swing','MaceHS_*'),'axe_hl':('swing','AxeHL_*'),'axe_hs':('swing','AxeHS_*'),'glaive':('heavy','Weapon__*'),'ji':('heavy','Ji__*'),'shenbi':('xbow','Xbow__*'),'javelin':('throw','Jav_*'),
   'greatsword':('heavy','GSword_*'),'axe_ts':('heavy','AxeTS_*'),'modao':('heavy','Modao_*'),'mace_cav':('swing','MaceHS_*'),'mace_ts':('heavy','MaceTS_*'),
   'guhong_zhan':('heavy','Weapon__*'),'zhentian':('bow','ZhenTian__*')}
OUT={'spear_b':'spear','pike':'spear','lance':'spear','dagger':'sword','ji':'axe_tl','shenbi':'crossbow','mace_cav':'mace_hl','guhong_zhan':'greatsword','zhentian':'bow'}
# 兵器特別長、格子要放大的外型（跟 hd_hero.json 一樣）
FRAME={'h_guhong':{'frame_size':[272,264],'bottom_margin':84}}
# 騎兵但下馬站著也射箭的外型（多烘 bow_shoot）
FOOT_BOW={'h_guhong'}
def look(n,ws,shield=None,horse=None,extra=(),scale=1.0,mount=True):
    """ws 武器；shield None/'block'/'pavise'；extra 身體與盾另外要的動作（G 的鍵，例如近戰兵帶投矛＝'throw'：出手時手上不拿劍）
    scale 整個人放大（領主）；mount False = 坐騎沿用別人已經有的設定檔，不重寫"""
    used={W[w][0] for w in ws}|({shield} if shield else set())|set(extra)
    base=ALWAYS+(RIDEX if horse else ['ride_*'])
    f=lambda gs:[a for g in G if g not in gs for a in G[g] if horse or not a.startswith('ride_')]
    if horse and 'bow' in used and n not in FOOT_BOW: base=base+['bow_shoot']          # 落馬後不拿弓
    L=[{'name':'body','include':['Body__*'],'team':['*Team*'],'skip_actions':base+f(used)}]
    if shield:
        no={'heavy','bow','xbow'}
        L.append({'name':'shield','include':['Shield__*'],'team':['*Team*'],'skip_actions':base+f(used-no),'occluded_by':['body']})
    for w in ws:
        g,inc=W[w]
        keep={g}|({shield} if shield and g not in('bow','xbow','heavy') else set())
        L.append({'name':OUT.get(w,w),'include':[inc],'team':['*Team*'],'skip_actions':base+f(keep),'occluded_by':['body']+(['shield'] if shield and g not in('bow','xbow','heavy') else [])})
    if 'mace_cav' in ws:       # 馬上、落馬用同一支短柄錘：零件歸前一層，落馬那層另外烘一份，不然是空的
        for l in L:
            if l['name']=='mace_hs': l['copy']=l['include']
    for l in L: l['skip_actions']=list(dict.fromkeys(l['skip_actions']))
    dump({'extends':'hd_knight.json','name':'look_'+n,'source':'hd:'+n,**({'scale':scale} if scale!=1.0 else {}),**FRAME.get(n,{}),'holdouts':[{'source':'hd:'+horse,'anim':'idle','time':0.0,'align':['Seat','Saddle'],'actions':['ride_*']}] if horse else [],'layers':L},D+f'look_{n}.json')
    if horse and mount: dump({'extends':'hd_horse.json','name':horse,'source':'hd:'+horse,**MOUNT.get(horse,{})},D+f'hd_{horse}.json')
    return [f"look_{n} {l['name']}" for l in L]
def civil(n):
    """平民：只有身體一層、站與走兩個動作（動作表與格子大小在 civil.json）"""
    dump({'extends':'civil.json','name':'look_'+n,'source':'hd:'+n},D+f'look_{n}.json')
    return [f'look_{n} body']
# 體型不同的坐騎：幀大小與「正面時擋在騎士前面」的零件（象連駕象人一起）
MOUNT={'elephant_o':{'frame_size':[256,256],'bottom_margin':64,'layers':[{'name':'horse','include':['*'],'team':['*Team*']},
    {'name':'front','copy':['HeadMesh*','Trunk*','Tusk*','Eye*','Ear*','MetalChanfron*','TeamHeadPlume*','Mahout*'],'team':['*Team*'],'occluded_by':['horse'],'columns':[0,1,7],'skip_actions':['death','graze']}]}}
# (外型, [武器圖層], 盾 None／'block'／'pavise'（方盾）, 馬)；武器圖層對到哪些零件見 W
T = {
    'b4': [  # B 國第 4 階步兵與弩兵（2026-12-27）
        ('b_elite_spear', ['spear_b'], 'block'),
        ('b_elite_dao', ['sword'], 'block'),
        ('b_elite_modao', ['modao']),
        ('b_elite_xbow', ['crossbow', 'sword'], 'block'),
    ],
    'hy': [  # 鴻翼背嵬（B 國長城派系領主的精兵）：一人帶三種武器，刀盾只在貼身時拿
        ('b_hongyi_guard', ['shenbi', 'ji', 'sword'], 'block'),
        ('b_hongyi_rider', ['bow', 'sword', 'lance'], 'block', 'horse_b_hongyi'),
    ],
    'sm': [  # D 國盾女：三種外觀，一人一種
        ('s_maiden_axe', ['axe_hl'], 'block'),
        ('s_maiden_sword', ['sword'], 'block'),
        ('s_maiden_mask', ['axe_hl'], 'block'),
    ],
    'ly': [  # D 國貓爪團：山貓騎士與五位領主（外型在 lynx_parts.gd）
        ('y_d_lynx', ['axe_hl'], 'block', 'horse_d_lynx'),
        ('y_d_bengt', ['bow', 'sword'], 'block', 'horse_d_lynx', (), 1.04),
        ('y_d_jorn', ['javelin', 'axe_hl'], 'block', None, (), 1.06),
        ('y_d_magnus', ['bow', 'greatsword'], None, 'horse_l_d_magnus', (), 1.06),
        ('y_d_folke', ['axe_ts'], None, None, ['throw'], 1.07),
        ('y_d_torvald', ['axe_hl'], 'block', 'horse_d_lynx', (), 1.05),
    ],
    'ig': [  # A 國疾風騎士、鐵岩騎士與克里斯（外型在 ironrock_gale_parts.gd）；弩分兩層：bow = 馬上，crossbow = 下馬
        ('k_a_gale', ['sword', 'greatsword', 'lance'], 'block', 'horse_a_gale'),
        ('k_a_ironrock', ['bow', 'crossbow', 'mace_hl'], 'block', 'horse_a_ironrock'),
        ('k_a_chris', ['bow', 'crossbow', 'mace_hl'], 'block', 'horse_a_ironrock', (), 1.04),
    ],
    'n': [  # 蒼原遊牧
        ('n_herder', ['bow', 'sword'], None, 'horse_n_herder'),
        ('n_horse_archer', ['bow', 'sword'], None, 'horse_n_steppe'),
        ('n_swift', ['bow', 'sword'], None, 'horse_n_swift'),
        ('n_heavy_archer', ['bow', 'mace_hl', 'mace_hs'], None, 'horse_n_armored'),
        ('n_darkmane', ['bow', 'mace_hl', 'mace_hs'], None, 'horse_n_darkmane'),
        ('n_hawkeye', ['bow', 'sword'], None, 'horse_n_hawk'),
        ('n_lancer', ['sword', 'lance'], 'block', 'horse_n_lancer'),
        ('n_heavy_lancer', ['sword', 'lance'], 'block', 'horse_n_lance'),
    ],
    'o': [  # 赤日綠洲
        ('o_militia', ['spear'], 'block'),
        ('o_spearman', ['spear'], 'block'),
        ('o_pavise', ['spear'], 'pavise'),
        ('o_scimitar', ['sword'], 'block'),
        ('o_glaive', ['glaive']),
        ('o_archer', ['bow', 'sword']),
        ('o_dune_archer', ['bow', 'sword']),
        ('o_xbow', ['crossbow', 'sword'], 'block'),
        ('o_pavise_xbow', ['crossbow', 'sword'], 'pavise'),
        ('o_rider', ['sword'], 'block', 'horse_o_rider'),
        ('o_scimitar_cav', ['sword'], 'block', 'horse_o_scimitar'),
        ('o_scale_cav', ['mace_hl', 'mace_hs', 'lance'], 'block', 'horse_o_scale'),
        ('o_iron_cav', ['mace_hl', 'mace_hs', 'lance'], 'block', 'horse_o_iron'),
        ('o_elephant', ['bow', 'sword'], None, 'elephant_o'),
    ],
    'f': [  # 黑林鐵騎
        ('f_militia', ['spear'], 'block'),
        ('f_spearman', ['spear'], 'block'),
        ('f_pikeman', ['pike']),
        ('f_mace', ['mace_hl'], 'block'),
        ('f_heavy_mace', ['mace_hl'], 'block'),
        ('f_frost_guard', ['pike']),
        ('f_hunter', ['bow', 'dagger']),
        ('f_archer', ['bow', 'axe_hs']),
        ('f_rider', ['sword'], 'block', 'horse_f_rider'),
        ('f_armored_cav', ['axe_hl', 'lance'], 'block', 'horse_f_armored'),
        ('f_heavy_cav', ['axe_hl', 'lance'], 'block', 'horse_f_heavy'),
        ('f_iron_horn', ['mace_hl', 'mace_hs', 'lance'], 'block', 'horse_f_iron_horn'),
    ],
    'm': [  # 裂海山嶺
        ('m_militia', ['sword'], 'block'),
        ('m_light_inf', ['axe_hs'], 'block'),
        ('m_assault', ['sword'], 'block', None, ['throw']),
        ('m_serpent', ['sword']),
        ('m_spearman', ['spear'], 'block'),
        ('m_pass_guard', ['spear'], 'block'),
        ('m_xbow', ['crossbow', 'sword']),
        ('m_light_xbow', ['crossbow', 'sword'], 'block'),
        ('m_patrol_xbow', ['crossbow', 'sword'], 'block'),
        ('m_falcon', ['crossbow', 'sword'], 'block'),
        ('m_scout', ['sword'], 'block', 'horse_m_scout'),
        ('m_trade_cav', ['sword'], 'block', 'horse_m_trade'),
    ],
}

KN = ['sword', 'lance']
LORDS = [
    ('l_a_king', KN, 'block', 'horse_l_a_king', 1.10),
    ('l_a_grant', KN, 'block', 'horse_l_a_grant', 1.04),
    ('l_a_marshal', ['greatsword'], None, 'horse_l_a_marshal', 1.07),
    ('l_a_hesser', ['mace_cav', 'mace_hs', 'lance'], 'block', 'horse_l_a_hesser', 1.04),
    ('l_a_reynard', KN, 'block', 'horse_l_a_reynard', 1.04),
    ('l_a_corwin', ['axe_hl'], 'block', 'horse_l_a_corwin', 1.04),
    ('l_a_edwin', KN, 'block', 'horse_l_a_edwin', 1.07),
    ('l_b_emperor', KN, 'block', 'horse_l_b_emperor', 1.03),
    ('l_b_heshuo', KN, 'block', 'horse_b_elite', 1.04),
    ('l_b_shenyue', ['mace_ts', 'mace_cav', 'mace_hs'], 'block', 'horse_b_hongyi', 1.07),
    ('l_b_cao', ['sword'], 'block', None, 1.04),
    ('l_b_wei', ['modao'], None, None, 1.05),
    ('l_b_shi', ['spear'], 'block', None, 1.04),
    ('l_c_king', ['bow', 'greatsword'], None, 'horse_l_c_king', 1.05),
    ('l_c_haakon', KN, 'block', 'horse_c_noble', 1.05),
    ('l_c_herold', ['axe_hl'], 'block', None, 1.07),
    ('l_c_signe', ['sword'], 'block', None, 1.08),
    ('l_c_elin', ['bow', 'sword'], None, 'snow_deer', 1.07),
    ('l_c_rodmar', KN, 'block', 'horse_c_noble', 1.05),
    ('l_c_ulfar', ['mace_ts'], None, None, 1.08),
    ('l_d_chief', ['axe_ts'], None, None, 1.09),
    ('l_d_ragn', ['sword'], 'block', 'horse_d_light', 1.04),
    ('l_d_branka', ['axe_hl'], 'block', None, 1.08),
    ('l_d_gorm', ['axe_hl'], 'block', None, 1.05),
    ('l_d_sigrid', ['sword'], 'block', None, 1.09),
    ('l_d_harvar', ['bow', 'sword'], 'block', None, 1.05),
    ('l_d_torkel', ['javelin', 'axe_hl'], 'block', None, 1.05),
    ('l_e_king', ['sword'], 'block', 'horse_l_e_king', 1.05),
    ('l_e_matilda', KN, 'block', 'horse_e_royal', 1.08),
    ('l_e_konrad', ['sword'], 'block', None, 1.06),
    # 第二批據點的領主，外型在 lord_parts_2.gd
    ('v_a_marcel', ['crossbow', 'sword'], None, None, 1.04),
    ('v_a_gerwin', ['mace_cav', 'mace_hs', 'lance'], 'block', 'horse_l_a_gerwin', 1.04),
    ('v_a_rupert', ['sword'], 'block', None, 1.07),
    ('v_a_beaumont', KN, 'block', 'horse_l_a_beaumont', 1.04),
    ('v_a_deane', KN, 'block', 'horse_l_a_deane', 1.04),
    ('v_a_ashlin', ['bow', 'sword'], None, None, 1.04),
    ('v_a_oswin', ['spear'], 'block', None, 1.05),
    ('v_b_suheng', ['crossbow', 'sword'], 'block', None, 1.05),
    ('v_b_fang', ['crossbow', 'sword'], 'block', None, 1.04),
    ('v_b_hanlie', ['spear'], 'block', None, 1.04),
    ('v_b_zhou', ['sword'], 'block', None, 1.04),
    ('v_b_huoyuan', ['sword'], 'block', 'horse_b_light', 1.04),
    ('v_b_pei', KN, 'block', 'horse_b_elite', 1.04),
    ('v_b_xue', ['modao'], None, None, 1.05),
    ('v_c_usha', ['bow', 'axe_hs'], None, None, 1.08),
    ('v_c_adalbert', KN, 'block', 'horse_c_noble', 1.05),
    ('v_c_torben', ['sword'], 'block', None, 1.07),
    ('v_c_naima', ['spear'], 'block', None, 1.08),
    ('v_c_jorg', KN, 'block', 'horse_c_knight', 1.05),
    ('v_d_halstein', ['axe_hl'], 'block', None, 1.05),
    ('v_d_ingvi', ['sword'], 'block', None, 1.09),
    ('v_d_eskil', ['axe_ts'], None, None, 1.06),
    ('v_d_gudmund', ['sword'], 'block', None, 1.06),
    ('v_d_runa', ['bow', 'sword'], 'block', None, 1.08),
    # 補齊 77 位的領主，外型在 lord_parts_3.gd
    ('w_a_hobart', KN, 'block', 'horse_l_a_hobart', 1.04),
    ('w_a_clement', ['sword'], 'block', None, 1.04),
    ('w_a_durand', ['axe_hl'], 'block', 'horse_l_a_durand', 1.04),
    ('w_a_alban', ['sword'], 'block', None, 1.04),
    ('w_a_tobin', KN, 'block', 'horse_a_squire', 1.04),
    ('w_a_jerome', ['sword'], 'block', 'horse_a_light', 1.04),
    ('w_a_wilbur', ['spear'], 'block', None, 1.04),
    ('w_a_glenn', ['crossbow', 'sword'], None, None, 1.04),
    ('w_b_gu', ['sword'], 'block', None, 1.04),
    ('w_b_qin', KN, 'block', 'horse_b_elite', 1.04),
    ('w_b_tian', ['spear'], 'block', None, 1.04),
    ('w_b_du', ['sword'], 'block', 'horse_b_light', 1.04),
    ('w_a_edward', KN, 'block', 'horse_l_a_edward', 1.05),
    ('w_b_xiedong', ['axe_ts'], None, 'horse_l_b_xiedong', 1.10),
    ('w_b_xuzhong', ['bow', 'sword'], 'block', 'horse_b_hongyi', 1.03),
    # 凌鎮嶽：跟玩家操控的英雄同一個模型（hero_parts.gd、hd_hero.json），照士兵的動作表再烘一份
    ('h_guhong', ['guhong_zhan', 'zhentian'], None, 'horse_b_hongyi', 1.04),
    ('w_c_anselm', KN, 'block', 'horse_c_light', 1.04),
    ('w_c_tibor', KN, 'block', 'horse_c_cav', 1.04),
    ('w_c_herbert', ['spear'], 'block', None, 1.05),
    ('w_d_sven', ['axe_hl'], 'block', None, 1.05),
    ('w_d_oddny', ['javelin', 'axe_hl'], 'block', None, 1.08),
    ('w_e_rudolf', ['sword'], 'block', None, 1.05),
    ('w_e_greta', ['crossbow', 'sword'], None, None, 1.08),
    # Leo 2026-12-31 指定的兩位，外型在 lord_parts_5.gd
    ('z_a_cheff', ['sword', 'greatsword', 'lance'], 'block', 'horse_l_a_cheff', 1.05),
    ('z_c_ttt1619', ['bow', 'crossbow', 'axe_ts'], None, 'horse_c_noble', 1.08),
    # 承胤的夥伴彭季楚（2026-12-31）：戟馬上平舉、掄砍，步戰雙手劍
    ('z_b_pengjichu', ['ji', 'greatsword', 'lance'], None, 'horse_b_elite', 1.06),
    # 境外蠻族的 25 位領主，外型在 lord_parts_4.gd
    ('x_n_talhan', ['bow', 'sword'], None, 'horse_n_hawk', 1.05),
    ('x_n_sulana', ['bow', 'sword'], None, 'horse_n_swift', 1.06),
    ('x_n_durgan', KN, 'block', 'horse_n_lance', 1.05),
    ('x_n_haruk', ['bow', 'mace_hl', 'mace_hs'], None, 'horse_n_darkmane', 1.05),
    ('x_n_okule', KN, 'block', 'horse_n_lance', 1.07),
    ('x_n_sakai', ['bow', 'sword'], None, 'horse_n_swift', 1.03),
    ('x_n_shatun', ['bow', 'mace_hl', 'mace_hs'], None, 'horse_n_armored', 1.04),
    ('x_o_fazan', ['mace_hl', 'mace_hs', 'lance'], 'block', 'horse_o_iron', 1.05),
    ('x_o_kasil', ['sword'], 'block', 'horse_o_scimitar', 1.03),
    ('x_o_rasad', ['mace_hl', 'mace_hs', 'lance'], 'block', 'horse_o_scale', 1.06),
    ('x_o_zahid', ['sword'], 'block', None, 1.06),
    ('x_o_yasmin', ['crossbow', 'sword'], 'pavise', None, 1.07),
    ('x_o_nadim', ['sword'], 'block', 'horse_o_scimitar', 1.04),
    ('x_o_bahru', ['glaive'], None, None, 1.07),
    ('x_f_moragh', ['mace_hl', 'mace_hs', 'lance'], 'block', 'horse_l_f_moragh', 1.09),
    ('x_f_ulmar', ['mace_hl'], 'block', None, 1.07),
    ('x_f_borvik', ['bow', 'axe_hs'], None, None, 1.05),
    ('x_f_selka', ['pike'], None, None, 1.08),
    ('x_f_dragan', ['axe_hl', 'lance'], 'block', 'horse_f_heavy', 1.05),
    ('x_m_kiern', ['sword'], 'block', None, 1.05, ['throw']),
    ('x_m_toran', ['spear'], 'block', None, 1.06),
    ('x_m_maren', ['sword'], 'block', None, 1.07, ['throw']),
    ('x_m_brannoc', ['axe_hs'], 'block', None, 1.07),
    ('x_m_corvan', ['crossbow', 'sword'], 'block', None, 1.04),
    ('x_m_sythis', ['sword'], None, None, 1.03),
]


def wear():
    """可以換裝的人（wear_rigs.gd 的 PEOPLE、PIECES）：每個圖層各烘一次。夥伴是士兵那套動作，玩家才有的動作不烘"""
    src=open(os.path.join(D,'..','wear_rigs.gd')).read()
    block=lambda n:src.split('const %s := {'%n)[1].split('\n}\n')[0].split('\n')
    people=[(l.split('"')[1],'"tail"' in l) for l in block('PEOPLE') if l.startswith('\t"')]
    names=[k+'_'+n for n,t in people for k in ('face','hair')+(('tail',) if t else ())]+[l.split('"')[1] for l in block('PIECES') if l.startswith('\t"')]
    L=[{'name':d,'include':[d+'__*'],'holdout_only':True} for d in ('dummy_body','dummy_head')]
    for n in names:
        mate=n.split('_')[0] in ('face','hair','tail') and not n.endswith('_player') or '_own_' in n
        l={'name':n,'include':[n+'__*'],'team':['*Team*'],'skip_actions':G['pavise']+(ALWAYS+RIDEX if mate else [])}
        if not n.startswith('face_'): l.update({'hold_gap':0.16,'occluded_by':['dummy_head'] if n.startswith('body_') else ['dummy_body','dummy_head']})
        L.append(l)
    dump({'extends':'hd_knight.json','name':'wear','source':'hd:h_wear','layers':L},D+'hd_wear.json')
    # 彭季楚的戟、雙手劍是專屬的，原本那套照長披風挖過：換了盔甲時用這一份（不算披風）
    c=json.load(open(D+'look_z_b_pengjichu.json'))
    c['name']='look_z_b_pengjichu_wear'
    c['layers'][0].update({'name':'hold','exclude':['Body__Cape*'],'holdout_only':True})
    for l in c['layers'][1:]: l['occluded_by']=['hold']
    arms=[l['name'] for l in c['layers'][1:]]
    dump(c,D+'look_z_b_pengjichu_wear.json')
    return ['hd_wear '+n for n in names]+['look_z_b_pengjichu_wear '+n for n in arms]


if __name__ == '__main__':
    if sys.argv[1] == 'wear':
        print('\n'.join(wear()))
        sys.exit()
    if sys.argv[1] in ('p', 'pt'):       # 平民，外型在 civil_parts.gd
        print('\n'.join(j for c in ('nofm' if sys.argv[1] == 'pt' else 'abcdenofm') for g in ('man', 'woman') + (('man2', 'man3', 'woman2', 'woman3') if c == 'e' else ()) for j in civil(f'p_{c}_{g}')))
        sys.exit()
    if sys.argv[1] == 'l':       # 國王與領主：(外型, 武器圖層, 盾, 馬, 放大倍率[, 額外圖層])，外型在 lord_parts.gd；專屬坐騎（LordTacks）才要另外烘
        jobs = []
        for n, ws, sh, horse, scale, *extra in LORDS:
            own = bool(horse) and '_l_' in horse
            jobs += look(n, ws, sh, horse, *extra, scale=scale, mount=own)
            if own:
                jobs.append('hd_%s horse,front' % horse)
        jobs.sort(key=lambda s: (not s.startswith('hd_'), ' body' not in s))
        print('\n'.join(jobs))
        sys.exit()
    jobs = []
    for t in T[sys.argv[1]]:         # 同一匹馬有好幾個人騎時只烘一次（dict.fromkeys）
        jobs += look(*t)
        if len(t) > 3 and t[3]:
            jobs.append('hd_%s horse,front' % t[3])
    jobs.sort(key=lambda s: (not s.startswith('hd_'), ' body' not in s))
    print('\n'.join(dict.fromkeys(jobs)))
