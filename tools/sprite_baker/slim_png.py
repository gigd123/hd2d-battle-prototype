"""烘好、還沒提交的人物圖先壓小，再放進程式庫（少四成左右）。遊戲畫面不變：
法線只留 RGB565 的位元、透明處清成 0，跟 addons/hd_unit_import 匯入時做的一樣，再換較好的 PNG 壓縮。
需要 pip install pillow numpy pyoxipng（只在開發時用，不進遊戲）。已經提交過的圖不要重壓，改寫一次程式庫就多存一份。
用法：python3 tools/sprite_baker/slim_png.py art/hd/wear/body_x.png art/hd/wear/body_x_n.png ...
"""
import io
import os
import sys
from multiprocessing import Pool

import numpy as np
import oxipng
from PIL import Image


def slim(path):
    a = np.array(Image.open(path))
    if path.endswith("_n.png"):
        color = np.array(Image.open(path[:-6] + ".png").convert("RGBA"))
        a = a[..., :3].astype("u4")          # 引擎轉 565 是 v × 31 ÷ 255 捨去（不是右移），存成 8k＋7／4k＋3 再轉一次不會變
        a = np.stack([a[..., 0] * 31 // 255 * 8 + 7, a[..., 1] * 63 // 255 * 4 + 3, a[..., 2] * 31 // 255 * 8 + 7], -1).astype("u1")
        a[color[..., 3] == 0] = 0
    buf = io.BytesIO()
    Image.fromarray(a).save(buf, "PNG", compress_level=1)
    data = oxipng.optimize_from_memory(buf.getvalue(), level=1)
    old = os.path.getsize(path)
    if len(data) < old:
        with open(path, "wb") as f:
            f.write(data)
    return old, min(old, len(data))


if __name__ == "__main__":
    files = sys.argv[1:]
    # 先法線、後顏色：法線要讀顏色圖的透明度，兩張不能同時改寫
    with Pool(4) as pool:
        sizes = pool.map(slim, [f for f in files if f.endswith("_n.png")], 1)
        sizes += pool.map(slim, [f for f in files if not f.endswith("_n.png")], 1)
    print("%d 張 %.1f → %.1f MB" % (len(sizes), sum(s[0] for s in sizes) / 1e6, sum(s[1] for s in sizes) / 1e6))
