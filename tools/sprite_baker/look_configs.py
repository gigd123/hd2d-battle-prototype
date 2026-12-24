#!/usr/bin/env python3
"""產生蠻族兵種的烘圖設定（configs/look_*.json、hd_horse_*.json），並印出要烘的工作：一行一個「設定檔 圖層」。

用法：python3 tools/sprite_baker/look_configs.py n > jobs.txt（n、o、f、m 蠻族四群，hy 鴻翼背嵬，sm D 國盾女，p 平民、pt 只有蠻族平民）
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
W={'sword':('swing','Weapon__*'),'dagger':('swing','Weapon__*'),'spear':('thrust','Spear__*'),'pike':('thrust','Spear__*'),'lance':('thrust','Lance__*'),'bow':('bow','Bow_*'),'crossbow':('xbow','Xbow_*'),
   'mace_hl':('swing','MaceHL_*'),'mace_hs':('swing','MaceHS_*'),'axe_hl':('swing','AxeHL_*'),'axe_hs':('swing','AxeHS_*'),'glaive':('heavy','Weapon__*'),'ji':('heavy','Ji__*'),'shenbi':('xbow','Xbow__*'),'javelin':('throw','Jav_*')}
OUT={'pike':'spear','lance':'spear','dagger':'sword','ji':'axe_tl','shenbi':'crossbow'}
def look(n,ws,shield=None,horse=None,extra=()):
    """ws 武器；shield None/'block'/'pavise'；extra 身體與盾另外要的動作（G 的鍵，例如近戰兵帶投矛＝'throw'：出手時手上不拿劍）"""
    used={W[w][0] for w in ws}|({shield} if shield else set())|set(extra)
    base=ALWAYS+(RIDEX if horse else ['ride_*'])
    f=lambda gs:[a for g in G if g not in gs for a in G[g] if horse or not a.startswith('ride_')]
    if horse and 'bow' in used: base=base+['bow_shoot']          # 落馬後不拿弓
    L=[{'name':'body','include':['Body__*'],'team':['*Team*'],'skip_actions':base+f(used)}]
    if shield:
        no={'heavy','bow','xbow'}
        L.append({'name':'shield','include':['Shield__*'],'team':['*Team*'],'skip_actions':base+f(used-no),'occluded_by':['body']})
    for w in ws:
        g,inc=W[w]
        keep={g}|({shield} if shield and g not in('bow','xbow','heavy') else set())
        L.append({'name':OUT.get(w,w),'include':[inc],'team':['*Team*'],'skip_actions':base+f(keep),'occluded_by':['body']+(['shield'] if shield and g not in('bow','xbow','heavy') else [])})
    for l in L: l['skip_actions']=list(dict.fromkeys(l['skip_actions']))
    dump({'extends':'hd_knight.json','name':'look_'+n,'source':'hd:'+n,'holdouts':[{'source':'hd:'+horse,'anim':'idle','time':0.0,'align':['Seat','Saddle'],'actions':['ride_*']}] if horse else [],'layers':L},D+f'look_{n}.json')
    if horse: dump({'extends':'hd_horse.json','name':horse,'source':'hd:'+horse,**MOUNT.get(horse,{})},D+f'hd_{horse}.json')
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
    'hy': [  # 鴻翼背嵬（B 國長城派系領主的精兵）：一人帶三種武器，刀盾只在貼身時拿
        ('b_hongyi_guard', ['shenbi', 'ji', 'sword'], 'block'),
        ('b_hongyi_rider', ['bow', 'sword', 'lance'], 'block', 'horse_b_hongyi'),
    ],
    'sm': [  # D 國盾女：三種外觀，一人一種
        ('s_maiden_axe', ['axe_hl'], 'block'),
        ('s_maiden_sword', ['sword'], 'block'),
        ('s_maiden_mask', ['axe_hl'], 'block'),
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


if __name__ == '__main__':
    if sys.argv[1] in ('p', 'pt'):       # 平民，外型在 civil_parts.gd
        print('\n'.join(j for c in ('nofm' if sys.argv[1] == 'pt' else 'abcdenofm') for g in ('man', 'woman') + (('man2', 'man3', 'woman2', 'woman3') if c == 'e' else ()) for j in civil(f'p_{c}_{g}')))
        sys.exit()
    jobs = []
    for t in T[sys.argv[1]]:
        jobs += look(*t)
        if len(t) > 3 and t[3]:
            jobs.append('hd_%s horse,front' % t[3])
    jobs.sort(key=lambda s: (not s.startswith('hd_'), ' body' not in s))
    print('\n'.join(jobs))
