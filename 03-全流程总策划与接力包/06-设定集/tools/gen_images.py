# -*- coding: utf-8 -*-
"""按 ART_JOBS.json 生成设定图（公开/可移植版本）。

用法（PowerShell）：
  $env:ARK_API_KEY = "你的火山方舟 key"
  $env:ARK_IMAGE_MODEL = "doubao-seedream-5-5-261028"   # 可改
  python gen_images.py [job_id ...]

说明：
- 端点与请求格式为火山方舟 Ark 图像生成 API；模型名/端点可能随作者账户变化，不可用时换兼容服务。
- 不在仓库保存 key；key 只从环境变量读取。
- 已存在 >200KB 的图默认跳过；重出可先删图。
- 参考图 ref 相对 01-Godot工程/；角色重出必须带 ref。
"""
import base64
import concurrent.futures
import json
import os
import sys
import time
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
JOBS = HERE / "ART_JOBS.json"
# 01 工程目录（相对 06-设定集/tools）
PROJECT = HERE.parents[2] / "01-Godot工程"
OUT = HERE.parent / "raw_generated"  # 私有原图输出目录（不在仓库中提交；用 .gitignore 或手工移走）


def gen(job, key, model, endpoint):
    out = OUT / (Path(job["filename"]).stem + ".png")
    OUT.mkdir(parents=True, exist_ok=True)
    if out.exists() and out.stat().st_size > 200_000:
        return job["id"], True, "exists"
    body = {
        "model": model,
        "prompt": job["prompt"],
        "size": "2K",
        "response_format": "b64_json",
        "watermark": False,
    }
    ref = job.get("ref", "")
    if ref:
        rp = PROJECT / ref
        if rp.exists():
            body["image"] = "data:image/png;base64," + base64.b64encode(rp.read_bytes()).decode("ascii")
        else:
            print("WARN missing ref", job["id"], rp, flush=True)
    req = urllib.request.Request(
        endpoint,
        data=json.dumps(body, ensure_ascii=False).encode("utf-8"),
        headers={"content-type": "application/json", "authorization": "Bearer " + key},
    )
    for attempt in range(3):
        try:
            with urllib.request.urlopen(req, timeout=300) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            item = (data.get("data") or [{}])[0]
            if item.get("b64_json"):
                out.write_bytes(base64.b64decode(item["b64_json"]))
                return job["id"], True, "ok"
            if item.get("url"):
                out.write_bytes(urllib.request.urlopen(item["url"], timeout=180).read())
                return job["id"], True, "ok-url"
            print("FAIL", job["id"], str(data)[:300], flush=True)
        except Exception as exc:  # noqa: BLE001
            print("ERR", job["id"], attempt, type(exc).__name__, str(exc)[:160], flush=True)
        time.sleep(5 + attempt * 10)
    return job["id"], False, "failed"


def main() -> int:
    key = os.environ.get("ARK_API_KEY", "").strip()
    if not key:
        print("缺少 ARK_API_KEY。请先设置环境变量，再运行。", file=sys.stderr)
        return 2
    model = os.environ.get("ARK_IMAGE_MODEL", "doubao-seedream-5-5-261028")
    endpoint = os.environ.get("ARK_IMAGE_ENDPOINT", "https://ark.cn-beijing.volces.com/api/v3/images/generations")
    data = json.loads(JOBS.read_text(encoding="utf-8"))
    jobs = data["jobs"]
    only = set(sys.argv[1:])
    if only:
        jobs = [j for j in jobs if j["id"] in only]
    print("jobs", len(jobs), "out", OUT, flush=True)
    ok = fail = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as ex:
        futs = [ex.submit(gen, j, key, model, endpoint) for j in jobs]
        for fut in concurrent.futures.as_completed(futs):
            jid, success, msg = fut.result()
            print(("OK  " if success else "FAIL"), jid, msg, flush=True)
            ok += int(success)
            fail += int(not success)
    print("DONE ok=%d fail=%d" % (ok, fail), flush=True)
    return 0 if fail == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
