#!/usr/bin/env python3
"""英雄戰鬥風格量測：AI 對打，一方主將設風格、另一方不設（都同一種指揮官類型），比勝負與主將表現。

用法（專案根目錄）：python3 tools/hero_style_bench.py [--per-side=100] [--seeds=5] [--cmds=0,1] [--jobs=4]
需要 godot 在 PATH，跑之前先 godot --headless --path . --import。
"""
import json, subprocess, sys, itertools
from concurrent.futures import ThreadPoolExecutor
from collections import defaultdict

args = dict(a.lstrip('-').split('=', 1) for a in sys.argv[1:] if '=' in a)
PER = int(args.get('per-side', 100))
SEEDS = range(1, int(args.get('seeds', 5)) + 1)
CMDS = [int(c) for c in args.get('cmds', '0,1').split(',')]
JOBS = int(args.get('jobs', 4))
TERRAINS = args.get('terrains', 'plains,hills').split(',')
STYLES = args.get('styles', 'charger,guardian,skirmisher').split(',')
EXTRA = args.get('extra', '').split() if args.get('extra') else []


def run(cmd, terrain, seed, hs):
    a = ['godot', '--headless', '--path', '.', '--fixed-fps', '60', '--', '--side=spectate', f'--per-side={PER}',
         f'--cmd={cmd},{cmd}', f'--seed={seed}', f'--terrain={terrain}', '--print-results', '--metrics', '--hero-stats',
         f'--hero-style={hs[0] or "none"},{hs[1] or "none"}'] + EXTRA
    out = subprocess.run(a, capture_output=True, text=True, timeout=900).stdout
    for line in out.splitlines():
        if line.startswith('METRICS '):
            return json.loads(line[8:])
    raise RuntimeError('no METRICS: ' + ' '.join(a))


jobs = []
for cmd, terrain, seed in itertools.product(CMDS, TERRAINS, SEEDS):
    jobs.append((cmd, terrain, seed, ('', ''), None))
    for st in STYLES:
        for side in (0, 1):
            hs = (st, '') if side == 0 else ('', st)
            jobs.append((cmd, terrain, seed, hs, side))

with ThreadPoolExecutor(JOBS) as ex:
    results = list(ex.map(lambda j: (j, run(*j[:4])), jobs))

agg = defaultdict(lambda: defaultdict(float))
for (cmd, terrain, seed, hs, side), m in results:
    sides = (0, 1) if side is None else (side,)
    key_style = 'none' if side is None else hs[side]
    win = m.get('winner', -1)
    for s in sides:
        k = (cmd, key_style)
        h = m['hero_ai'][str(s)]
        a = agg[k]
        a['n'] += 1
        a['win'] += 1 if win == s else 0
        a['kills'] += h['kills']
        a['swings'] += h['swings']
        a['runs'] += h['runs']
        a['alive'] += 1 if h['down_t'] < 0 else 0
        a['down_t'] += h['down_t'] if h['down_t'] >= 0 else m.get('time', 0)
        a['dist'] += h['dist_avg']
        a['own_alive'] += m['alive'][s]
        a['foe_alive'] += m['alive'][1 - s]
        a['time'] += m.get('time', 0)

print(f'每方 {PER} 人，地形 {TERRAINS}，種子 1～{max(SEEDS)}，風格那方藍紅各一次；「不用」= 兩方都不設風格（雙方各算一筆）')
print('指揮官 | 風格 | 場數 | 勝 | 主將約擊殺 | 出手 | 跑開 | 主將存活 | 主將在場(秒) | 離本隊(m) | 己方剩 | 敵方剩')
for (cmd, st), a in sorted(agg.items()):
    n = a['n']
    print(f"{['一般','戰士型','指揮型'][cmd]} | {st} | {int(n)} | {int(a['win'])} | {a['kills']/n:.1f} | {a['swings']/n:.0f} | {a['runs']/n:.1f} | {int(a['alive'])} | {a['down_t']/n:.0f} | {a['dist']/n:.1f} | {a['own_alive']/n:.1f} | {a['foe_alive']/n:.1f}")
