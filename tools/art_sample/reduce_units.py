#!/usr/bin/env python3
"""把 bake_units.gd 的高解析原稿縮成三種像素大小的圖集。

每個輸出像素取「原稿那一小格裡最多的顏色」（不是平均），所以顏色乾淨、不會糊；
再加外框，以及同一個人身上前後零件交界的內框線（例如手臂壓在身體前面）。

輸出 art/sample/units_<每公尺像素>/<兵種>.png ：顏色；透明度 191 = 陣營色區域
                                      <兵種>_n.png：RG = 法線、B = 金屬
      art/sample/units.json：各兵種格子大小與動作列
用法：python3 tools/art_sample/reduce_units.py [原稿資料夾，預設 /tmp/art_raw]
"""
import json, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
RAW = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/art_raw")
OUT = Path(__file__).resolve().parents[2] / "art" / "sample"
SRC = 96
SIZES = [16, 24, 32]


def blocks(a, k):
    h, w = a.shape[:2]
    return a.reshape(h // k, k, w // k, k, -1).swapaxes(1, 2).reshape(h // k, w // k, k * k, -1)


def shift(a, dy, dx, fill):
    o = np.full_like(a, fill)
    h, w = a.shape[:2]
    o[max(dy, 0):h + min(dy, 0), max(dx, 0):w + min(dx, 0)] = a[max(-dy, 0):h + min(-dy, 0), max(-dx, 0):w + min(-dx, 0)]
    return o


def one(job):
    look, px = job
    k = SRC // px
    raw = [np.asarray(Image.open(RAW / f"{look}_{i}.png").convert("RGBA")) for i in range(3)]
    col, nrm, msk = (blocks(a, k) for a in raw)
    cov = (col[..., 3] > 127)
    # 細的東西（劍、槍桿、弓弦）覆蓋率低也要留下來
    solid = cov.mean(2) >= (0.30 if px <= 16 else 0.36)
    # 每格最多的顏色：排序後找最長的一段相同值
    code = (col[..., 0].astype(np.int32) << 16) | (col[..., 1].astype(np.int32) << 8) | col[..., 2]
    code = np.where(cov, code, -1)
    code.sort(axis=2)
    run = np.zeros(code.shape[:2], np.int32); best = run.copy(); pick = np.full(code.shape[:2], -1, np.int32)
    prev = np.full(code.shape[:2], -2, np.int32)
    for i in range(code.shape[2]):
        c = code[..., i]
        run = np.where(c == prev, run + 1, 1)
        better = (run > best) & (c >= 0)
        best = np.where(better, run, best); pick = np.where(better, c, pick); prev = c
    n = cov.sum(2).clip(1)
    mean = lambda a: (a * cov[..., None]).sum(2) / n[..., None]
    nm, mk = mean(nrm.astype(np.float32)), mean(msk.astype(np.float32))
    rgb = np.stack([pick >> 16 & 255, pick >> 8 & 255, pick & 255], -1).astype(np.float32)
    rgb[~solid] = 0
    team = (mk[..., 0] > 127) & solid
    depth = np.where(solid, nm[..., 2] / 255 * 8.0, 99.0)
    # 內框線：這個像素比旁邊的像素遠 0.16 公尺以上 = 被前面的零件壓住，畫暗
    inner = np.zeros(solid.shape, bool)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        nb = shift(depth, dy, dx, 99.0)
        inner |= solid & (depth - nb > 0.16)
    rgb[inner] *= 0.62
    # 外框：同色系的深色，比純黑柔和
    a = np.where(solid, 255, 0).astype(np.uint8)
    edge = np.zeros(solid.shape, bool)
    lum_best = np.full(solid.shape, 1e9, np.float32)
    ec = np.zeros_like(rgb); en = np.zeros_like(nm); et = np.zeros(solid.shape, bool)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        s2 = shift(solid, dy, dx, False); c2 = shift(rgb, dy, dx, 0)
        lum = c2.sum(-1)
        use = ~solid & s2 & (lum < lum_best)
        lum_best[use] = lum[use]; ec[use] = c2[use]; en[use] = shift(nm, dy, dx, 0)[use]; et[use] = shift(team, dy, dx, False)[use]
        edge |= use
    rgb[edge] = ec[edge] * np.array([0.34, 0.32, 0.42]); nm[edge] = en[edge]; a[edge] = 255
    team |= edge & et
    a[team] = 191
    out = OUT / f"units_{px}"; out.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.dstack([rgb.clip(0, 255).astype(np.uint8), a])).save(out / f"{look}.png")
    nn = np.dstack([nm[..., 0], nm[..., 1], np.where(mk[..., 1] > 127, 255, 0)]).clip(0, 255).astype(np.uint8)
    nn[a == 0] = (128, 128, 0)
    Image.fromarray(nn).save(out / f"{look}_n.png")


if __name__ == "__main__":
    looks = sorted(p.stem for p in RAW.glob("*.json"))
    with ProcessPoolExecutor(4) as ex:
        list(ex.map(one, [(l, p) for l in looks for p in SIZES]))
    (OUT / "units.json").write_text(json.dumps({l: json.loads((RAW / f"{l}.json").read_text()) for l in looks}, indent=1) + "\n")
