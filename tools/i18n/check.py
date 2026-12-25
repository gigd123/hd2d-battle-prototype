#!/usr/bin/env python3
"""多國語系檢查：找漏翻、寫錯的對照，並統計各區還剩多少中文沒有英文。

  python3 tools/i18n/check.py            檢查＋統計，結尾 PASS／FAIL（FAIL 時結束碼 1）
  python3 tools/i18n/check.py --todo 路徑   列出某個檔案或資料夾還沒有英文的句子（可直接貼進 en.po）

會擋下來（FAIL）：
  - Lang.t("…") 或 tr("…") 的句子在 en.po 沒有英文（還沒轉的檔案也算：新文字從一開始就要有英文）
  - i18n/converted.txt 列的檔案有中文沒有英文，或用 % 或 + 拼中文句子
  - en.po 重複、英文空白、中英的 {名稱} 對不起來
故意不翻的地方：行尾寫 # i18n:off，或用 # i18n:off、# i18n:on 各佔一行夾起來。
只需要 Python 3，不用裝套件。除錯與測試（scripts/debug）、給開發者看的 print／push_warning 不算。
"""
import collections
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
ZH = re.compile(r"[\u3400-\u9fff]")
PUNCT = re.compile(r"[\u3001-\u301f\u30fb\uff01-\uff5e]")     # 全形標點：Lang.t 的句子只有標點也要有英文寫法
TOKEN = re.compile(r'"""[\s\S]*?"""|[&^]?"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|#[^\n]*')
CALL = re.compile(r"(?:\bLang\.t|\btr|\batr)\(\s*$")
DEV = re.compile(r"\b(?:print\w*|push_error|push_warning|assert|_ai_note|_dc_note)\(")
FIELD = re.compile(r"\{(\w+)\}")
MAP_JSON = "art/world/five_nations.json"


def unquote(s):
    s = s.lstrip("&^")
    s = s[3:-3] if s.startswith('"""') else s[1:-1]
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m[1], m[1]), s)


def read_po(path):
    """回傳 ({(context, 中文): 英文}, 錯誤)"""
    out, errors, cur, key = {}, [], {}, None

    def flush():
        if "msgid" in cur and cur["msgid"]:
            k = (cur.get("msgctxt", ""), cur["msgid"])
            if k in out:
                errors.append(f"en.po 重複：{k[1]}")
            if not cur.get("msgstr"):
                errors.append(f"en.po 沒填英文：{k[1]}")
            elif set(FIELD.findall(k[1])) != set(FIELD.findall(cur["msgstr"])):
                errors.append(f"en.po 的 {{名稱}} 對不起來：{k[1]} → {cur['msgstr']}")
            out[k] = cur.get("msgstr", "")
        cur.clear()

    for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        m = re.fullmatch(r'(?:(msgctxt|msgid|msgstr)\s+)?("(?:\\.|[^"\\])*")', line)
        if not m or (m[1] is None and key is None):
            errors.append(f"en.po 第 {n} 行看不懂：{line}")
            continue
        if m[1]:
            if m[1] == "msgctxt" or (m[1] == "msgid" and "msgid" in cur):
                flush()
            key = m[1]
            cur[key] = ""
        cur[key] += unquote(m[2])
    flush()
    return out, errors


def strings(path):
    """檔案裡玩家看得到的中文：(行號, 文字, 是不是 Lang.t／tr, context, 是不是用 % 或 + 拼的)"""
    if path.suffix == ".json":
        for m in re.finditer(r'"name":\s*("(?:\\.|[^"\\])*")', path.read_text(encoding="utf-8")):
            yield 0, json.loads(m[1]), False, "", False
        return
    text = path.read_text(encoding="utf-8")
    off = [i for i, l in enumerate(text.split("\n")) if re.match(r"\s*# i18n:off", l)]
    on = [i for i, l in enumerate(text.split("\n")) if re.match(r"\s*# i18n:on", l)]
    lines = text.split("\n")
    for m in TOKEN.finditer(text):
        if m[0][0] == "#" or not (ZH.search(m[0]) or (
                PUNCT.search(m[0]) and CALL.search(text[max(0, m.start() - 40):m.start()]))):
            continue
        before = text[text.rfind("\n", 0, m.start()) + 1:m.start()]
        if DEV.search(before):
            continue
        n = text.count("\n", 0, m.start())
        if "# i18n:off" in lines[n] or any(a < n and not any(a < b < n for b in on) for a in off):
            continue
        after = text[m.end():m.end() + 300]
        call = bool(CALL.search(text[max(0, m.start() - 40):m.start()]))
        ctx = ""
        if call:                              # Lang.t(文字, 參數, "context")／tr(文字, "context")
            c = re.match(r'\s*,\s*(?:\{[^{}]*\}\s*,\s*)?"([^"]*)"\s*\)', after)
            ctx = c[1] if c else ""
        glued = bool(re.match(r"\s*(?:%|\+)", after) or re.search(r"\+=?\s*$", before))
        yield text.count("\n", 0, m.start()) + 1, unquote(m[0]), call, ctx, glued


def sources():
    for p in sorted([*ROOT.glob("scripts/**/*.gd"), *ROOT.glob("scenes/**/*.tscn")]):
        r = p.relative_to(ROOT).as_posix()
        if not r.startswith("scripts/debug/"):
            yield r, p
    yield MAP_JSON, ROOT / MAP_JSON


def main():
    po, errors = read_po(ROOT / "i18n/en.po")
    known = {k[1] for k in po if k[0] == ""}
    done = {s.strip() for s in (ROOT / "i18n/converted.txt").read_text(encoding="utf-8").splitlines()
            if s.strip() and not s.startswith("#")}
    files = dict(sources())
    errors += [f"converted.txt 裡的檔案不存在：{r}" for r in sorted(done - files.keys())]
    todo = sys.argv[sys.argv.index("--todo") + 1].rstrip("/") if "--todo" in sys.argv[:-1] else None
    listed = set()
    area = collections.defaultdict(lambda: [set(), set()])
    for r, p in files.items():
        parts = r.split("/")
        for line, s, call, ctx, glued in strings(p):
            ok = (ctx, s) in po
            a = area["/".join(parts[:2]) if len(parts) > 2 else parts[0]]
            a[0].add(s)
            if ok:
                a[1].add(s)
            if call and not ok:
                errors.append(f"{r}:{line} 沒有英文：{s}")
            elif r in done and glued and not call:
                errors.append(f"{r}:{line} 用 % 或 + 拼句子，改用 Lang.t：{s}")
            elif r in done and not ok:
                errors.append(f"{r}:{line} 沒有英文：{s}")
            if todo and not ok and s not in listed and (r == todo or r.startswith(todo + "/")):
                listed.add(s)
                print(f"# {r}:{line}\nmsgid {json.dumps(s, ensure_ascii=False)}\nmsgstr \"\"\n")
    if todo:
        return 0
    print(f"{'有英文／全部（不重複）':<14}  區域")
    for k, (every, ok) in sorted(area.items(), key=lambda x: -len(x[1][0])):
        print(f"{len(ok):>8} / {len(every):<8}  {k}")
    print(f"對照表 {len(po)} 句，已轉完的檔案 {len(done)} 個")
    for e in errors:
        print("NG", e)
    print("PASS" if not errors else f"FAIL（{len(errors)} 個問題）")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
