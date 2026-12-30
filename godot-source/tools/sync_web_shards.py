#!/usr/bin/env python3
"""将《咸鱼飞升》Godot 源码工程同步为 GitHub Pages 可用的 Web 分片发行版。

仓库 index.html 采用 base64 分片并行加载（wasm-*.txt / pck-*.txt），本脚本负责：
1. 用 Godot 4.8 从当前源码导出最新的 index.pck；
2. 按仓库既定的分片粒度生成 pck-*.txt（并清理过期分片）；
3. 同步 index.html 中的 PCK_SHARDS、TOTAL_B64、PCK_SIZE、WASM_SIZE 与
   GODOT_CONFIG.fileSizes，避免缓存与加载进度/校验不一致；
4. 解码回读所有分片做字节级一致性校验。

用法：
    python3 tools/sync_web_shards.py --godot /path/to/Godot_v4.8-stable_linux.x86_64 \
        --web /path/to/web-repo --version 20261229
"""

import argparse
import base64
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

# 与仓库既有的 5 片 PCK 结构保持一致（均分 base64，避免多出小碎片请求）
PCK_SHARD_COUNT = 5


def find_godot(explicit: str | None) -> str:
    candidates = [explicit, os.environ.get("GODOT_BIN"), shutil.which("godot"), shutil.which("godot4")]
    for c in candidates:
        if c and Path(c).is_file():
            return c
    raise SystemExit("未找到 Godot 4.8 可执行文件，请通过 --godot 或 GODOT_BIN 指定。")


def decode_shards(web: Path, prefix: str) -> bytes:
    files = sorted(
        web.glob(f"{prefix}-*.txt"),
        key=lambda p: int(re.search(r"-(\d+)\.txt$", p.name).group(1)),
    )
    if not files:
        raise SystemExit(f"Web 目录缺少 {prefix}-*.txt 运行时分片：{web}")
    return b"".join(base64.b64decode(p.read_text(encoding="utf-8").strip()) for p in files)


def export_pck(godot: str, project: Path, out_file: Path) -> None:
    # 前置 --import:干净克隆/新素材时确保导入缓存齐全,否则导出缺资源
    imp = subprocess.run([godot, "--headless", "--path", str(project), "--import"],
                         capture_output=True, text=True)
    if imp.returncode != 0:
        raise SystemExit("Godot --import 失败：\n" + (imp.stdout + imp.stderr)[-2000:])
    cmd = [godot, "--headless", "--path", str(project), "--export-pack", "Web", str(out_file)]
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0 or not out_file.is_file():
        raise SystemExit("Godot 导出 PCK 失败：\n" + (proc.stdout + proc.stderr)[-2000:])
    print(f"[1/4] 导出 PCK: {out_file.stat().st_size} bytes ({len(proc.stdout.splitlines())} 行日志)")


def write_shards(web: Path, data: bytes, count: int) -> list[str]:
    b64 = base64.b64encode(data).decode("ascii")
    # 每片宽度按 4 字符对齐，保证 base64 分片可独立解码
    chunk = (((len(b64) + count - 1) // count) + 3) // 4 * 4
    pieces = [b64[i:i + chunk] for i in range(0, len(b64), chunk)]
    for old in web.glob("pck-*.txt"):
        old.unlink()
    names = []
    for idx, piece in enumerate(pieces):
        name = f"pck-{idx}.txt"
        (web / name).write_text(piece, encoding="utf-8")
        names.append(name)
    print(f"[2/4] 写出 {len(names)} 个 PCK 分片，共 {len(b64)} base64 字符")
    return names


def patch_html(web: Path, pck_names: list[str], pck_size: int, wasm_size: int,
               total_b64: int, version: str) -> None:
    html_path = web / "index.html"
    html = html_path.read_text(encoding="utf-8")
    shards_literal = "[" + ", ".join(f'"{n}?v={version}"' for n in pck_names) + "]"

    html, n1 = re.subn(r"var PCK_SHARDS=\[[^\]]*\];", f"var PCK_SHARDS={shards_literal};", html)
    html, n2 = re.subn(r"var TOTAL_B64=\d+;", f"var TOTAL_B64={total_b64};", html)
    html, n3 = re.subn(r"var WASM_SIZE=\d+;", f"var WASM_SIZE={wasm_size};", html)
    html, n4 = re.subn(r"var PCK_SIZE=\d+;", f"var PCK_SIZE={pck_size};", html)
    html, n5 = re.subn(r'"index\.pck":\s*(?:\d+|PCK_SIZE)', '"index.pck": PCK_SIZE', html)
    if min(n1, n2, n3, n4, n5) != 1:
        raise SystemExit(f"index.html 常量替换失败：{n1,n2,n3,n4,n5}")
    html_path.write_text(html, encoding="utf-8")
    print(f"[3/4] 更新 index.html：缓存版本 {version}，PCK_SIZE={pck_size}，TOTAL_B64={total_b64}")


def verify(web: Path, exported: bytes, wasm: bytes, pck_size: int, wasm_size: int,
           total_b64: int) -> None:
    rebuilt = decode_shards(web, "pck")
    assert rebuilt == exported, "PCK 分片解码结果与导出文件不一致"
    assert decode_shards(web, "wasm") == wasm, "WASM 分片解码结果发生变化"
    html = (web / "index.html").read_text(encoding="utf-8")
    assert f"var PCK_SIZE={pck_size};" in html
    assert f"var WASM_SIZE={wasm_size};" in html
    assert f"var TOTAL_B64={total_b64};" in html
    assert '"index.pck": PCK_SIZE' in html
    shards = list(web.glob("pck-*.txt")) + list(web.glob("wasm-*.txt"))
    actual_total = sum(len(p.read_text(encoding="utf-8").strip()) for p in shards)
    assert actual_total == total_b64, f"分片字符总数 {actual_total} != {total_b64}"
    print(f"[4/4] 校验通过：PCK md5={hashlib.md5(exported).hexdigest()[:12]}，"
          f"分片 {len(shards)} 个，WASM {wasm_size} bytes")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--godot", default=None, help="Godot 4.8 可执行文件路径")
    ap.add_argument("--project", default=None, help="Godot 源码工程目录（含 project.godot）")
    ap.add_argument("--web", default=None, help="Web 发行版目录（含 index.html 与分片）")
    ap.add_argument("--version", default=None, help="PCK 分片缓存版本标记")
    args = ap.parse_args()

    script_dir = Path(__file__).resolve().parent
    project = Path(args.project).resolve() if args.project else script_dir.parent
    web = Path(args.web).resolve() if args.web else project.parent / "web"
    godot = find_godot(args.godot)
    version = args.version or "fullupdate" + re.sub(r"\D", "", __import__("datetime").date.today().isoformat())

    if not (project / "project.godot").is_file():
        raise SystemExit(f"源码工程目录无效：{project}")
    if not (web / "index.html").is_file() or not (web / "index.js").is_file():
        raise SystemExit(f"Web 目录缺少 index.html / index.js：{web}")

    wasm = decode_shards(web, "wasm")
    with tempfile.TemporaryDirectory(prefix="xianyu_web_") as td:
        pck_path = Path(td) / "index.pck"
        export_pck(godot, project, pck_path)
        exported = pck_path.read_bytes()
        names = write_shards(web, exported, PCK_SHARD_COUNT)
        total_b64 = sum(len((web / n).read_text(encoding="utf-8").strip()) for n in names)
        total_b64 += sum(len(p.read_text(encoding="utf-8").strip()) for p in web.glob("wasm-*.txt"))
        patch_html(web, names, len(exported), len(wasm), total_b64, version)
        verify(web, exported, wasm, len(exported), len(wasm), total_b64)


if __name__ == "__main__":
    main()
