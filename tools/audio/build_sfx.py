#!/usr/bin/env python3
"""把 CC0 原始音檔疊合、剪輯成遊戲用的音效（audio/sfx/*.wav），並產生 audio/CREDITS.md。

用法：python3 tools/audio/build_sfx.py --src <放 kenney_*.zip 的資料夾>
需要 numpy 與 ffmpeg。遊戲執行時不需要這支程式；換素材或調配方時才重跑。

每個音效的配方是 RECIPES 的一列：名稱 → 幾個變化、由哪些素材疊成。
一層 = (素材包, 檔名樣板, 音量, 延遲秒, 音高倍率)，樣板裡的 {i} 會換成第幾個變化。
"""
import argparse
import os
import subprocess
import tempfile
import zipfile

import numpy as np

RATE = 44100
PACKS = {
    "rpg": ("kenney_rpg-audio.zip", "RPG Audio", "https://www.kenney.nl/assets/rpg-audio"),
    "ui": ("kenney_ui-audio.zip", "UI Audio", "https://kenney.nl/assets/ui-audio"),
    "imp": ("kenney_impact-sounds.zip", "Impact Sounds", "https://www.kenney.nl/assets/impact-sounds"),
}


def pick(*names):
    """這一層每個變化用不同的檔名（不夠就輪流）"""
    return list(names)


KNIFE = pick("knifeSlice", "knifeSlice2")
POTS = pick("metalPot1", "metalPot2", "metalPot3")
CLOTH = pick("cloth1", "cloth2", "cloth3", "clothBelt")

# 名稱: (變化數, 目標響度（最響 30 毫秒的 RMS）, 最長秒數, [層...])
RECIPES = {
    # 近戰
    "whoosh": (6, 0.22, 0.45, [("rpg", KNIFE, 1.0, 0.0, 0.8), ("rpg", CLOTH, 0.5, 0.0, 1.3)]),
    "hit": (5, 0.30, 0.6, [("imp", "impactPunch_medium_00{i}", 0.7, 0.0, 1.0), ("rpg", KNIFE, 0.9, 0.0, 1.0), ("rpg", "chop", 0.8, 0.0, 0.85), ("rpg", CLOTH, 0.3, 0.05, 1.0)]),
    # 擊殺：重砍之後 0.3 秒左右甲冑落地的聲音，跟一般砍中明顯不同
    "kill": (5, 0.32, 1.25, [("imp", "impactPunch_heavy_00{i}", 0.8, 0.0, 0.9), ("rpg", KNIFE, 1.0, 0.0, 0.8), ("rpg", "chop", 1.0, 0.0, 0.7), ("rpg", "dropLeather", 0.8, 0.30, 0.8), ("imp", "impactPlate_medium_00{i}", 0.45, 0.33, 0.9), ("imp", "impactMetal_light_00{i}", 0.25, 0.42, 1.0)]),
    # 刀劍相擊：短促的撞擊＋拖長的金屬餘音
    "clang": (6, 0.22, 1.1, [("imp", "impactMetal_light_00{i}", 1.0, 0.0, 1.0), ("rpg", POTS, 0.6, 0.0, 1.9), ("rpg", KNIFE, 0.45, 0.01, 1.25), ("imp", "impactPlate_light_00{i}", 0.4, 0.0, 1.2)]),
    # 打在盾上：木頭聲為主
    "block": (5, 0.27, 0.6, [("imp", "impactWood_medium_00{i}", 1.0, 0.0, 1.1), ("imp", "impactPlank_medium_00{i}", 0.7, 0.0, 1.2), ("rpg", "chop", 0.7, 0.0, 0.8), ("imp", "impactMetal_light_00{i}", 0.25, 0.004, 0.9)]),
    "shield_crack": (4, 0.30, 0.8, [("imp", "impactWood_heavy_00{i}", 0.9, 0.0, 0.9), ("imp", "impactPlank_medium_00{i}", 0.9, 0.012, 1.3), ("imp", "impactWood_light_00{i}", 1.0, 0.045, 1.4), ("imp", "impactWood_medium_00{i}", 0.6, 0.085, 1.5), ("rpg", "chop", 0.8, 0.0, 0.8), ("rpg", "chop", 0.5, 0.08, 1.2)]),
    "stuck": (3, 0.18, 0.35, [("imp", "impactWood_medium_00{i}", 1.0, 0.0, 0.85), ("imp", "impactSoft_medium_00{i}", 0.6, 0.0, 1.0)]),
    # 玩家受傷：打在甲上的悶響（人聲等有錄音素材再疊）
    "hurt": (4, 0.28, 0.5, [("imp", "impactPunch_heavy_00{i}", 1.0, 0.0, 1.0), ("imp", "impactPlate_medium_00{i}", 0.35, 0.0, 0.8), ("rpg", "chop", 0.3, 0.0, 0.7)]),
    # 騎兵衝撞與猛擊
    "impact": (5, 0.32, 0.75, [("imp", "impactPunch_heavy_00{i}", 1.0, 0.0, 0.65), ("imp", "impactSoft_heavy_00{i}", 0.8, 0.0, 0.8), ("imp", "impactPlate_heavy_00{i}", 0.6, 0.015, 1.0), ("imp", "impactPunch_medium_00{i}", 0.9, 0.0, 1.1), ("rpg", "chop", 0.45, 0.005, 0.6)]),
    "ground_slam": (3, 0.33, 0.95, [("imp", "impactSoft_heavy_00{i}", 1.0, 0.0, 0.6), ("imp", "impactMining_00{i}", 0.8, 0.015, 0.7), ("imp", "impactPunch_medium_00{i}", 0.9, 0.0, 0.9), ("rpg", "chop", 0.5, 0.01, 0.5), ("imp", "impactMining_00{i}", 0.5, 0.05, 1.3)]),
    # 弓箭（放箭：弓臂與皮革的彈響＋箭離弦的風聲；等有真的弓弦錄音再換）
    "bow": (4, 0.22, 0.4, [("imp", "impactWood_light_00{i}", 0.9, 0.0, 1.3), ("rpg", "chop", 0.5, 0.0, 1.3), ("rpg", KNIFE, 0.45, 0.02, 1.5)]),
    "arrow_body": (4, 0.22, 0.25, [("imp", "impactPunch_medium_00{i}", 0.8, 0.0, 1.5), ("imp", "impactWood_light_00{i}", 0.6, 0.004, 1.2)]),
    "arrow_ground": (4, 0.20, 0.25, [("imp", "impactWood_light_00{i}", 0.7, 0.0, 0.95), ("imp", "footstep_grass_00{i}", 0.6, 0.003, 1.2)]),
    "confirm": (1, 0.16, 0.35, [("imp", "impactGlass_light_000", 0.8, 0.0, 1.0), ("imp", "impactBell_heavy_003", 0.3, 0.0, 2.4)]),
    "confirm_kill": (1, 0.18, 0.6, [("imp", "impactGlass_light_000", 0.8, 0.0, 1.0), ("imp", "impactBell_heavy_003", 0.3, 0.0, 2.4), ("imp", "impactGlass_light_001", 0.8, 0.075, 1.35), ("imp", "impactBell_heavy_000", 0.35, 0.075, 3.0)]),
    # 攻城
    "gate_ram": (4, 0.26, 1.1, [("imp", "impactWood_heavy_00{i}", 1.0, 0.0, 0.55), ("imp", "impactPlank_medium_00{i}", 0.7, 0.01, 0.65), ("imp", "impactSoft_heavy_00{i}", 0.7, 0.0, 0.7), ("rpg", pick("doorClose_1", "doorClose_2", "doorClose_3", "doorClose_4"), 0.55, 0.0, 0.7), ("imp", "impactWood_medium_00{i}", 0.7, 0.0, 0.8)]),
    "gate_break": (1, 0.34, 2.2, [("imp", "impactWood_heavy_000", 1.0, 0.0, 0.45), ("imp", "impactPlank_medium_000", 0.9, 0.04, 0.6), ("imp", "impactPlank_medium_001", 0.8, 0.17, 0.75), ("imp", "impactWood_medium_002", 0.8, 0.29, 0.6), ("rpg", "doorClose_3", 0.7, 0.05, 0.6), ("rpg", "chop", 0.6, 0.17, 0.6), ("rpg", "chop", 0.5, 0.45, 0.8), ("rpg", "creak2", 0.35, 0.1, 0.6), ("imp", "impactPlank_medium_003", 0.7, 0.45, 0.55), ("imp", "impactSoft_heavy_001", 0.9, 0.62, 0.5), ("imp", "impactWood_light_004", 0.5, 0.75, 0.8), ("imp", "impactPlank_medium_004", 0.4, 0.95, 0.9)]),
    # 腳步（依地面）
    "step_grass": (5, 0.16, 0.3, [("imp", "footstep_grass_00{i}", 0.8, 0.0, 0.95), ("rpg", "footstep0{i}", 0.35, 0.0, 0.9)]),
    "step_snow": (5, 0.18, 0.37, [("imp", "footstep_snow_00{i}", 1.0, 0.0, 0.95)]),
    "step_stone": (5, 0.17, 0.3, [("imp", "footstep_concrete_00{i}", 0.7, 0.0, 0.95), ("rpg", "footstep0{i}", 0.6, 0.0, 1.05)]),
    # 介面
    "ui_click": (1, 0.16, 0.12, [("ui", "click1", 1.0, 0.0, 1.0)]),
    "ui_hover": (1, 0.10, 0.10, [("ui", "rollover2", 1.0, 0.0, 1.0)]),
    "ui_toggle": (1, 0.16, 0.2, [("ui", "switch2", 1.0, 0.0, 1.0)]),
}

# 循環的底噪：把上面做好的音效隨機灑進一段首尾相接的時間裡，做出「很多人在遠處」的聲音
# 名稱: (秒數, 目標響度, 低通 Hz（遠處的聲音高頻會先衰減）, 殘響, [(音效名稱, 每秒幾下, 音量)])
LOOPS = {
    "din": (16.0, 0.12, 4500.0, 0.5, [("clang", 16.0, 0.7), ("block", 12.0, 0.8), ("hit", 7.0, 0.6), ("kill", 2.0, 0.6), ("impact", 1.0, 0.5)]),
    "march": (12.0, 0.10, 3500.0, 0.2, [("step_grass", 45.0, 0.8), ("@imp/impactPlate_light_00{i}", 6.0, 0.10), ("@rpg/clothBelt", 3.0, 0.2)]),
}


def load(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(RATE), "-f", "f32le", "-"],
                         capture_output=True, check=True).stdout
    d = np.frombuffer(raw, dtype=np.float32).copy()
    start = int(np.argmax(np.abs(d) > np.abs(d).max() * 0.08))
    d = d[max(start - 44, 0):]             # 去掉開頭空白，幾層才會對齊、按下去也不會慢半拍
    return d / np.abs(d).max()


def pitched(d, k):
    n = int(len(d) / k)
    return np.interp(np.arange(n) * k, np.arange(len(d)), d).astype(np.float32)


def highpass(d, hz):
    """一階高通（用頻譜做，不改相位）"""
    f = np.fft.rfftfreq(len(d), 1.0 / RATE)
    return np.fft.irfft(np.fft.rfft(d) * (f / np.sqrt(f * f + hz * hz)), len(d)).astype(np.float32)


def loud(d):
    """聽起來多大聲：低音人耳不敏感、筆電喇叭也放不出來，所以先扣掉低頻再量"""
    d = highpass(d, 180.0)
    w = int(RATE * 0.03)
    p = np.pad(d ** 2, (0, w))
    c = np.cumsum(p)
    return float(np.sqrt((c[w:] - c[:-w]).max() / w))


def finish(d, target, max_s):
    d = highpass(d[:int(RATE * max_s)], 40.0)
    d = d * (target / loud(d))
    hot = np.abs(d) > 0.7                  # 超過 0.7 的部分柔性壓下來，不會破音
    d[hot] = np.sign(d[hot]) * (0.7 + 0.25 * np.tanh((np.abs(d[hot]) - 0.7) / 0.25))
    keep = np.nonzero(np.abs(d) > 0.002)[0]
    d = d[:keep[-1] + 1]
    f = min(int(RATE * 0.03), len(d) // 3)
    d[-f:] *= np.linspace(1.0, 0.0, f)
    return d


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True)
    root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    ap.add_argument("--out", default=os.path.join(root, "audio"))
    a = ap.parse_args()
    sfx = os.path.join(a.out, "sfx")
    os.makedirs(sfx, exist_ok=True)
    cache, rows = {}, []
    with tempfile.TemporaryDirectory() as tmp:
        zips = {k: zipfile.ZipFile(os.path.join(a.src, v[0])) for k, v in PACKS.items()}

        def get(pack, name):
            if (pack, name) not in cache:
                p = os.path.join(tmp, pack + "_" + name + ".ogg")
                with open(p, "wb") as f:
                    f.write(zips[pack].read("Audio/%s.ogg" % name))
                cache[(pack, name)] = load(p)
            return cache[(pack, name)]

        made = {}
        for name, (n, target, max_s, layers) in RECIPES.items():
            for v in range(n):
                used, parts = [], []
                for pack, pat, gain, delay, pitch in layers:
                    src = pat[v % len(pat)] if isinstance(pat, list) else pat.format(i=v % 5)
                    k = pitch * (1.0 + 0.06 * (v // 5))
                    parts.append((int(delay * RATE), pitched(get(pack, src), k) * gain))
                    used.append((pack, src))
                mix = np.zeros(max(at + len(d) for at, d in parts), dtype=np.float32)
                for at, d in parts:
                    mix[at:at + len(d)] += d
                out = finish(mix, target, max_s)
                made.setdefault(name, []).append((out, used))
                fn = "%s_%d.wav" % (name, v) if n > 1 else name + ".wav"
                pcm = (np.clip(out, -1, 1) * 32767).astype("<i2").tobytes()
                subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(RATE), "-ac", "1", "-i", "-",
                                "-bitexact", os.path.join(sfx, fn)], input=pcm, check=True)
                rows.append((fn, used))
        make_loops(sfx, made, get, rows)
    write_credits(a.out, rows)
    print("%d files" % len(rows))


def make_loops(sfx, made, get, rows):
    rng = np.random.default_rng(20261223)          # 固定種子：重跑結果一樣
    for name, (secs, target, lowpass, wet, events) in LOOPS.items():
        n = int(secs * RATE)
        mix, used = np.zeros(n, dtype=np.float32), []
        for src, rate, gain in events:
            if src.startswith("@"):                # 直接用原始素材
                pack, pat = src[1:].split("/")
                names = [pat.format(i=i) for i in range(5)] if "{i}" in pat else [pat]
                pool = [(get(pack, x), [(pack, x)]) for x in names]
            else:
                pool = made[src]
            for _, u in pool:
                used += u
            for _ in range(int(secs * rate)):
                d = pitched(pool[rng.integers(len(pool))][0], rng.uniform(0.8, 1.2)) * gain * rng.uniform(0.15, 1.0) ** 1.5
                at = (int(rng.integers(n)) + np.arange(len(d))) % n      # 超出尾端的接回開頭，循環時聽不出接縫
                np.add.at(mix, at, d)
        f = np.fft.rfftfreq(n, 1.0 / RATE)
        spec = np.fft.rfft(mix) / np.sqrt(1.0 + (f / lowpass) ** 4)
        t = np.arange(int(RATE * 0.9)) / RATE       # 殘響：衰減的雜訊（循環卷積）
        ir = np.zeros(n)
        ir[:len(t)] = rng.normal(size=len(t)) * np.exp(-t * 7.0) / np.sqrt(RATE * 0.07)
        ir = ir * wet
        ir[0] += 1.0
        out = np.fft.irfft(spec * np.fft.rfft(ir), n)
        out = highpass(out, 60.0)
        out = np.clip(out * target / np.sqrt(np.mean(out ** 2)), -0.95, 0.95)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-", "-c:a", "libvorbis",
                        "-q:a", "4", "-bitexact", os.path.join(sfx, name + ".ogg")], input=out.astype("<f4").tobytes(), check=True)
        rows.append((name + ".ogg", used))


def write_credits(out, rows):
    with open(os.path.join(out, "CREDITS.md"), "w", encoding="utf-8") as f:
        f.write("# 音效來源與授權\n\n")
        f.write("這份檔案由 `tools/audio/build_sfx.py` 自動產生，請不要手改。\n\n")
        f.write("`audio/sfx/` 的每個檔案都由下列素材剪輯、疊合、變調而成。素材全部是 CC0 1.0（公眾領域）："
                "可以商用、可以修改、不必署名。\n\n")
        f.write("| 素材包 | 作者 | 授權 | 網址 |\n|---|---|---|---|\n")
        for _, title, url in PACKS.values():
            f.write("| %s | Kenney（www.kenney.nl） | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | %s |\n" % (title, url))
        f.write("\n取得日期：2026-12-23（Leo 從官網下載，每包內附的 License.txt 都寫明 CC0）。\n\n")
        f.write("還沒有錄音素材的音效（戰吼、號角）暫時沿用 `scripts/fx/placeholder_audio.gd` 的程式合成音，"
                "這部分是 AI 協助寫的程式產生的；上架 Steam 前要換掉，或在內容問卷申報。\n\n")
        f.write("| 遊戲音效 | 使用的素材 |\n|---|---|\n")
        for fn, used in rows:
            f.write("| %s | %s |\n" % (fn, "、".join("%s / %s.ogg" % (PACKS[p][1], s) for p, s in dict.fromkeys(used))))


if __name__ == "__main__":
    main()
