#!/usr/bin/env python3
# 人物成長量測（2026-12-17）：玩家自動駕駛（--scenario=growth_bench）打整場野戰，3 種打法 × 6 種武器 × 4 種子。
# 用法（專案根目錄）：python3 tools/growth_bench.py "" 輸出.json　（第一個參數是額外的啟動參數，例如 "--nations=a,d"）
import subprocess, re, itertools, json, sys
from concurrent.futures import ThreadPoolExecutor
BOTS=['casual','active','expert']
WEAPONS=['sword','greatsword','spear','axe_ts','bow','hero']
SEEDS=[1,2,3,4]
EXTRA=sys.argv[1].split() if len(sys.argv)>1 else []
def run(bot,w,seed):
    a=['godot','--headless','--path','.','--fixed-fps','60','--','--scenario=growth_bench',f'--bot={bot}',f'--seed={seed}','--per-side=100','--print-results']+EXTRA
    a+=['--hero'] if w=='hero' else [f'--gb-weapon={w}']
    out=subprocess.run(a,capture_output=True,text=True,timeout=900).stdout
    r={'bot':bot,'w':w,'seed':seed}
    m=re.search(r'玩家（.*?）：擊殺 (\d+)　造成傷害 (\d+)　承受傷害 (\d+)　陣亡 (\d+)',out)
    if m: r.update(kills=int(m[1]),dmg=int(m[2]),deaths=int(m[4]))
    m=re.search(r'熟練 (\d+)→(\d+)（出手 (\d+)、命中 (\d+)、擊殺 (\d+)）',out)
    if m: r.update(swings=int(m[3]),hits=int(m[4]),wkills=int(m[5]))
    m=re.search(r'時間 (\d+):(\d+)',out)
    if m: r['secs']=int(m[1])*60+int(m[2])
    r['won']='（你方）' in out
    m=re.findall(r'T(\d)×(\d+)',out); r['tiers']={int(k):int(v) for k,v in m}
    return r
jobs=list(itertools.product(BOTS,WEAPONS,SEEDS))
with ThreadPoolExecutor(4) as ex:
    res=list(ex.map(lambda j: run(*j), jobs))
json.dump(res,open(sys.argv[2] if len(sys.argv)>2 else '/tmp/gb/res.json','w'),ensure_ascii=False)
print(len(res))
