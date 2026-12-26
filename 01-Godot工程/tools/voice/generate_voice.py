#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""《逆熵-候鸟》序章语音资产生成器。

只新增语音 mp3 与清单文件，不修改任何现有游戏代码 / 数据文件：
  - assets/prologue/voice/lines/<dialogue_id>_<node_index>.mp3
  - assets/prologue/voice/comic/<voice 文件名>.mp3
  - assets/prologue/voice/battle/b01..b04、battle_end_safe.mp3
  - assets/prologue/voice/banks/<portrait_id>_<0..2>.mp3
  - data/prologue/voice_manifest.json（dialogues / comics / battle / banks 四部分）
  - tools/voice/voice_cache.json（生成参数哈希，用于判断“已存在且内容是否一致”）
  - tools/voice/voice_report.json（本次运行报告）

覆盖纪律：已存在且大小正常的文件，只有在缓存证明“文本 + 音色 + 参数”完全一致时
才跳过；参数不同则视为冲突，不覆盖（退出码 2），必须显式 --force 才重建。
大小 <= 1KB 的已有文件视为空/损坏，直接重建。

用法：
    python tools/voice/generate_voice.py                     # 全量生成/补齐
    python tools/voice/generate_voice.py --only-dialogues    # 只处理 lines/
    python tools/voice/generate_voice.py --only comics battle
    python tools/voice/generate_voice.py --force             # 强制覆盖重建
    python tools/voice/generate_voice.py --dry-run           # 只做校验与统计
    python tools/voice/generate_voice.py --verify-only       # 只自检，不合成
"""

from __future__ import annotations

import argparse
import asyncio
import hashlib
import json
import os
import re
import sys
import time
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Any

try:
    import edge_tts
except ImportError:  # pragma: no cover - 缺依赖时的友好提示
    print("缺少 edge_tts，请先安装：python -m pip install edge-tts", file=sys.stderr)
    sys.exit(1)


# ---------------------------------------------------------------------------
# 路径与常量
# ---------------------------------------------------------------------------

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]  # tools/voice -> 工程根
DATA_DIR = ROOT / "data" / "prologue"
COMICS_DIR = DATA_DIR / "comics"
VOICE_DIR = ROOT / "assets" / "prologue" / "voice"
CACHE_PATH = HERE / "voice_cache.json"
REPORT_PATH = HERE / "voice_report.json"
MANIFEST_PATH = DATA_DIR / "voice_manifest.json"

MIN_MP3_BYTES = 1024
ALL_CATEGORIES = ("dialogues", "comics", "battle", "banks")

DIALOGUES_PATH = DATA_DIR / "dialogues.json"
COMIC_FILES = ("opening.json", "departure.json", "mars_prelude.json")  # 任务给定顺序

# 动态漫旁白：全篇统一音色
COMIC_NARRATOR = ("zh-CN-YunyangNeural", "-8%", "-5Hz")

# 417 的战斗语音：比日常稍慢、压低；battle_end_safe 任务指定 -8% / -3Hz
BATTLE_DEFAULT_VOICE = ("zh-CN-YunxiNeural", "-4%", "-3Hz")
BATTLE_END_VOICE = ("zh-CN-YunxiNeural", "-8%", "-3Hz")

# 角色 -> (voice, rate, pitch)，与需求逐项对应
SPEAKER_VOICES: dict[str, tuple[str, str, str]] = {
    "417": ("zh-CN-YunxiNeural", "+3%", "+2Hz"),
    "418": ("zh-CN-XiaoxiaoNeural", "+5%", "+3Hz"),
    "418（通讯器）": ("zh-CN-XiaoxiaoNeural", "+5%", "+3Hz"),
    "凡恩": ("zh-CN-YunjianNeural", "-4%", "-8Hz"),
    "凡恩（通讯器）": ("zh-CN-YunjianNeural", "-4%", "-8Hz"),
    "7": ("zh-CN-XiaoxiaoNeural", "-5%", "-18Hz"),
    "系统": ("zh-CN-YunyangNeural", "+6%", "-10Hz"),
    "逆熵核心": ("zh-CN-XiaoyiNeural", "+2%", "-16Hz"),
    "旧终端": ("zh-CN-YunyangNeural", "-6%", "-14Hz"),
    "废弃终端": ("zh-CN-YunyangNeural", "-6%", "-14Hz"),
    "空船日志": ("zh-CN-YunyangNeural", "-6%", "-14Hz"),
    "喇叭": ("zh-CN-YunyangNeural", "+0%", "-4Hz"),
    "孩子": ("zh-CN-XiaoxiaoNeural", "+2%", "+2Hz"),
    "门房老李": ("zh-CN-YunyangNeural", "-10%", "-8Hz"),
    "老陈": ("zh-CN-YunyangNeural", "-8%", "-4Hz"),
    "托马": ("zh-CN-YunjianNeural", "+2%", "-2Hz"),
    "伊内斯": ("zh-CN-XiaoyiNeural", "-2%", "-4Hz"),
    "苗岚": ("zh-CN-XiaoyiNeural", "+4%", "+2Hz"),
    "老板": ("zh-CN-YunxiNeural", "-6%", "-6Hz"),
    "情报商": ("zh-CN-YunxiNeural", "-2%", "-2Hz"),
    "维修工": ("zh-CN-YunyangNeural", "-2%", "-6Hz"),
    "船工": ("zh-CN-YunyangNeural", "-6%", "-10Hz"),
    "地头蛇": ("zh-CN-YunjianNeural", "-2%", "-10Hz"),
}

# 编号逐位朗读（写入 spoken_text，manifest 的 text 仍保留原文）
NUMBER_READINGS = {
    "417": "四一七",
    "418": "四一八",
    "312": "三一二",
    "397": "三九七",
    "398": "三九八",
}

BATTLE_LINES: tuple[tuple[str, str, tuple[str, str, str]], ...] = (
    ("b01", "核对组已经封死了东侧通道。再退，418 就过不来。", BATTLE_DEFAULT_VOICE),
    ("b02", "地头蛇堵住了配电箱。先把门口清干净。", BATTLE_DEFAULT_VOICE),
    ("b03", "守卫机的扫描灯扫过来了。K-7 就在它身后。", BATTLE_DEFAULT_VOICE),
    ("b04", "闸门已经打开，但清道机群不会让路。撑住——八回合后，K-7 就能点火。", BATTLE_DEFAULT_VOICE),
    ("battle_end_safe", "唉……暂时安全了。", BATTLE_END_VOICE),
)

# 每个主要 NPC 的 3 句固定闲聊（自拟，不与现有对白重复）。
# portrait_id 共享时合并一套：
#   merchant -> 老板 + 情报商（合并，音色参数采用“老板”一行）
#   worker   -> 维修工 + 船工（合并，音色参数采用“维修工”一行）
BANK_DEFS: tuple[dict[str, Any], ...] = (
    {
        "portrait_id": "417",
        "speaker": "417",
        "characters": ["417"],
        "lines": (
            "编号 417，修了这么些年的管子。这双手除了拧螺丝，好像什么也干不好。",
            "别慌。先听水声，再找漏点。管子不会骗人。",
            "真要到了那一步，我先挡着。你只管往外跑。",
        ),
    },
    {
        "portrait_id": "418",
        "speaker": "418",
        "characters": ["418"],
        "lines": (
            "你今天吃得比昨天少。别以为我看不出来。",
            "上层换岗在整点。要动，就趁那几分钟。",
            "慢一点也没关系。只要还在走，就不算后退。",
        ),
    },
    {
        "portrait_id": "fann",
        "speaker": "凡恩",
        "characters": ["凡恩"],
        "lines": (
            "你的编号我记得。它很快会出现在一张注销单上。",
            "别高估自己的位置。你只是盖子下面的一件东西。",
            "夜城的灯是我在管。你连一盏都点不亮。",
        ),
    },
    {
        "portrait_id": "seven",
        "speaker": "7",
        "characters": ["7"],
        "lines": (
            "记录已写入本地节点。检索者：7。访问级别：受限。",
            "你的呼吸频率比平时高百分之十七。需要提醒时，我会提醒。",
            "删除不会让记录消失。它只是换了一个我看得到的地方。",
        ),
    },
    {
        "portrait_id": "chen",
        "speaker": "老陈",
        "characters": ["老陈"],
        "lines": (
            "K 系的船，骨头还硬。别嫌它旧。",
            "修船和修人一个道理。先别让它漏，再谈飞。",
            "我见过太多人急着起飞，最后都没离地。",
        ),
    },
    {
        "portrait_id": "toma",
        "speaker": "托马",
        "characters": ["托马"],
        "lines": (
            "治安队的巡逻图不是秘密，只是没人敢看。",
            "凡恩那个番号，你听见就该绕路。",
            "船坞的门要开，得先让终端认你。",
        ),
    },
    {
        "portrait_id": "ines",
        "speaker": "伊内斯",
        "characters": ["伊内斯"],
        "lines": (
            "饭要趁热吃。凉了，配额也不会多给你一勺。",
            "别管上面写什么。今天你站在我这儿，就有你一口。",
            "挑食的人活不长。这里没有什么可挑的。",
        ),
    },
    {
        "portrait_id": "miao",
        "speaker": "苗岚",
        "characters": ["苗岚"],
        "lines": (
            "伤口结痂的时候最痒。忍住，别挠。",
            "你的心跳比昨天稳。好事。",
            "药不多。省着用，也省着伤。",
        ),
    },
    {
        "portrait_id": "old_li",
        "speaker": "门房老李",
        "characters": ["门房老李"],
        "lines": (
            "东口今天不开。别问是谁定的，问了也不开。",
            "我守了二十年门，看着他们把人一个个记在本子上。",
            "夜里听见脚步别开门。听清楚了再开。",
        ),
    },
    {
        "portrait_id": "merchant",
        "speaker": "老板",
        "characters": ["老板", "情报商"],
        "lines": (
            "消息和货一样明码标价。你带够了吗？",
            "有的东西今天有、明天没有。想要的，别等。",
            "我只做买卖，不站队。上面下面的人，都来过我这儿。",
        ),
    },
    {
        "portrait_id": "child",
        "speaker": "孩子",
        "characters": ["孩子"],
        "lines": (
            "你今天带糖了吗？没带的话，光也行。",
            "我数到一百的时候，第一百零一盏没有亮。",
            "他们说上面有糖。可上去了的人，都没有下来过。",
        ),
    },
    {
        "portrait_id": "worker",
        "speaker": "维修工",
        "characters": ["维修工", "船工"],
        "lines": (
            "管子修得再好，也得有人肯开灯。",
            "上面让修什么就修什么。别问这管子通到哪儿。",
            "船也好，管子也好，修好了总归是要给人用的。",
        ),
    },
)


class VoiceError(RuntimeError):
    """数据/映射层面的错误，生成前就应失败。"""


# ---------------------------------------------------------------------------
# 文本规范化
# ---------------------------------------------------------------------------


def normalize_spoken(text: str, *, hero: str, guide: str) -> str:
    """把台词变成适合 TTS 朗读的 spoken_text。

    - {hero} / {guide} -> 配置里的默认名字（江渡 / 苏未晞）
    - 三位编号逐位朗读（417 -> 四一七），K-7 -> K七
    - 换行按语法接逗号（原句已有句末标点时直接连写）
    - “ / ” 换逗号（避免 TTS 读出“斜杠”）
    原文一律保留在 manifest 的 text 字段。
    """
    t = (text or "").replace("\r\n", "\n").replace("\r", "\n")
    t = t.replace("{hero}", hero).replace("{guide}", guide)
    t = t.replace("[载具绑定] ", "载具绑定：").replace("[载具绑定]", "载具绑定：")
    t = t.replace(" → ", "到").replace("→", "到")
    t = t.replace("K-7", "K七")
    for digits, reading in NUMBER_READINGS.items():
        t = re.sub(rf"(?<!\d){digits}(?!\d)", reading, t)

    lines = [line.strip() for line in t.split("\n")]
    lines = [line for line in lines if line]
    parts: list[str] = []
    for line in lines:
        if parts and parts[-1][-1] not in "。！？!?…；;：:，,、":
            parts.append("，")
        parts.append(line)
    t = "".join(parts)
    t = t.replace(" / ", "，")
    t = re.sub(r"[ \t]{2,}", " ", t)
    return t.strip()


def fingerprint(text: str) -> str:
    """去掉空白与标点，用于“是否重复”的保守比较。"""
    return re.sub(r"[\W_]+", "", text, flags=re.UNICODE)


# ---------------------------------------------------------------------------
# 数据模型
# ---------------------------------------------------------------------------


@dataclass
class Item:
    category: str
    rel_path: str
    speaker: str
    text: str
    spoken_text: str
    voice: str
    rate: str
    pitch: str
    meta: dict[str, Any] = field(default_factory=dict)


@dataclass
class BuildResult:
    items: list[Item]
    sources: dict[str, str]
    duplicates: list[str]


def file_sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


def spec_hash(text: str, voice: str, rate: str, pitch: str) -> str:
    payload = json.dumps([text, voice, rate, pitch], ensure_ascii=False, separators=(",", ":"))
    return hashlib.sha256(payload.encode("utf-8")).hexdigest()


def _load_json(path: Path) -> dict[str, Any]:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError as exc:
        raise VoiceError(f"缺少数据文件：{path}") from exc
    except json.JSONDecodeError as exc:
        raise VoiceError(f"JSON 解析失败：{path}（{exc}）") from exc


def build_items() -> BuildResult:
    config = _load_json(DATA_DIR / "config.json")
    hero = config.get("default_hero_name") or "江渡"
    guide = config.get("default_guide_name") or "苏未晞"

    sources: dict[str, str] = {}
    items: list[Item] = []

    def spoken(text: str) -> str:
        return normalize_spoken(text, hero=hero, guide=guide)

    # ---- 1. 对话正文 ----
    dialogue_path = DIALOGUES_PATH
    dialogue_data = _load_json(dialogue_path)
    sources["data/prologue/dialogues.json"] = file_sha256(dialogue_path)

    dialogues = dialogue_data.get("dialogues")
    if not isinstance(dialogues, list):
        raise VoiceError("dialogues.json 缺少 dialogues 数组")
    seen_dialogue_ids: set[str] = set()
    for dialogue in dialogues:
        did = str(dialogue.get("id", "")).strip()
        if not did:
            raise VoiceError("存在没有 id 的对话")
        if did in seen_dialogue_ids:
            raise VoiceError(f"对话 id 重复：{did}")
        seen_dialogue_ids.add(did)
        if "/" in did or "\\" in did or ".." in did:
            raise VoiceError(f"对话 id 含有路径字符：{did}")
        nodes = dialogue.get("nodes")
        if not isinstance(nodes, list) or not nodes:
            raise VoiceError(f"对话 {did} 没有 nodes")
        for index, node in enumerate(nodes):
            speaker = str(node.get("speaker", "")).strip()
            if speaker not in SPEAKER_VOICES:
                raise VoiceError(f"对话 {did} 节点 {index} 的 speaker 未配置音色：{speaker!r}")
            voice, rate, pitch = SPEAKER_VOICES[speaker]
            text = str(node.get("text", ""))
            if not text.strip():
                raise VoiceError(f"对话 {did} 节点 {index} 文本为空")
            items.append(
                Item(
                    category="dialogues",
                    rel_path=f"assets/prologue/voice/lines/{did}_{index}.mp3",
                    speaker=speaker,
                    text=text,
                    spoken_text=spoken(text),
                    voice=voice,
                    rate=rate,
                    pitch=pitch,
                    meta={
                        "dialogue_id": did,
                        "node_index": index,
                        "portrait_id": str(node.get("portrait_id", "") or ""),
                    },
                )
            )

    # ---- 2. 动态漫旁白 ----
    for filename in COMIC_FILES:
        path = COMICS_DIR / filename
        data = _load_json(path)
        sources[f"data/prologue/comics/{filename}"] = file_sha256(path)
        comic_id = str(data.get("id") or path.stem)
        scenes = data.get("scenes")
        if not isinstance(scenes, list):
            raise VoiceError(f"{filename} 缺少 scenes 数组")
        for scene_index, scene in enumerate(scenes):
            lines = scene.get("lines") or []
            for line_index, line in enumerate(lines):
                text = str(line.get("text", ""))
                voice_path = str(line.get("voice", ""))
                if not text.strip():
                    raise VoiceError(f"{filename} scene {scene_index} line {line_index} 文本为空")
                if not voice_path.startswith("res://"):
                    raise VoiceError(f"{filename} scene {scene_index} line {line_index} voice 不是 res:// 路径")
                rel_path = voice_path[len("res://") :]
                if not rel_path.startswith("assets/prologue/voice/comic/") or not rel_path.endswith(".mp3"):
                    raise VoiceError(f"{filename} 的 voice 路径不符合约定：{voice_path}")
                voice, rate, pitch = COMIC_NARRATOR
                items.append(
                    Item(
                        category="comics",
                        rel_path=rel_path,
                        speaker="旁白",
                        text=text,
                        spoken_text=spoken(text),
                        voice=voice,
                        rate=rate,
                        pitch=pitch,
                        meta={
                            "comic_id": comic_id,
                            "scene_index": scene_index,
                            "line_index": line_index,
                        },
                    )
                )

    # ---- 3. 战斗语音 ----
    for battle_id, text, (voice, rate, pitch) in BATTLE_LINES:
        items.append(
            Item(
                category="battle",
                rel_path=f"assets/prologue/voice/battle/{battle_id}.mp3",
                speaker="417",
                text=text,
                spoken_text=spoken(text),
                voice=voice,
                rate=rate,
                pitch=pitch,
                meta={"battle_id": battle_id},
            )
        )

    # ---- 4. 固定闲聊 banks ----
    for definition in BANK_DEFS:
        portrait_id = str(definition["portrait_id"])
        speaker = str(definition["speaker"])
        if speaker not in SPEAKER_VOICES:
            raise VoiceError(f"bank {portrait_id} 的 speaker 未配置音色：{speaker!r}")
        voice, rate, pitch = SPEAKER_VOICES[speaker]
        for line_index, text in enumerate(definition["lines"]):
            items.append(
                Item(
                    category="banks",
                    rel_path=f"assets/prologue/voice/banks/{portrait_id}_{line_index}.mp3",
                    speaker=speaker,
                    text=text,
                    spoken_text=spoken(text),
                    voice=voice,
                    rate=rate,
                    pitch=pitch,
                    meta={
                        "portrait_id": portrait_id,
                        "index": line_index,
                        "characters": list(definition["characters"]),
                    },
                )
            )

    # 同一 portrait 只能有一套 bank，路径不可重复
    paths = [item.rel_path for item in items]
    duplicates = sorted({p for p in paths if paths.count(p) > 1})
    if duplicates:
        raise VoiceError(f"生成路径重复：{duplicates}")

    # 自拟 bank 不得与现有对白/旁白重复
    duplicates = check_bank_duplicates(items)
    return BuildResult(items=items, sources=sources, duplicates=duplicates)


def check_bank_duplicates(items: list[Item]) -> list[str]:
    """检查 banks 文本是否与 dialogues/comics 文本重复（去标点后精确或互为子串）。"""
    problems: list[str] = []
    existing = [(item.rel_path, fingerprint(item.text)) for item in items if item.category in ("dialogues", "comics")]
    existing_fps = {fp for _, fp in existing if fp}
    bank_items = [item for item in items if item.category == "banks"]
    seen: dict[str, str] = {}
    for item in bank_items:
        fp = fingerprint(item.text)
        if not fp:
            problems.append(f"bank 文本为空：{item.rel_path}")
            continue
        if fp in existing_fps:
            problems.append(f"bank 与现有对白重复：{item.rel_path}")
        for other_path, other_fp in existing:
            if len(other_fp) >= 6 and (fp in other_fp or other_fp in fp):
                problems.append(f"bank 与现有对白高度相似：{item.rel_path} <-> {other_path}")
                break
        if fp in seen:
            problems.append(f"bank 之间重复：{item.rel_path} <-> {seen[fp]}")
        seen[fp] = item.rel_path
    return problems


def manifest_entry(item: Item) -> dict[str, Any]:
    entry: dict[str, Any] = {
        "id": Path(item.rel_path).stem,
        "path": f"res://{item.rel_path}",
        "text": item.text,
        "spoken_text": item.spoken_text,
        "speaker": item.speaker,
        "voice": item.voice,
        "rate": item.rate,
        "pitch": item.pitch,
    }
    entry.update(item.meta)
    return entry


def now_iso() -> str:
    return datetime.now().astimezone().isoformat(timespec="seconds")


# ---------------------------------------------------------------------------
# 缓存
# ---------------------------------------------------------------------------


def load_cache() -> dict[str, Any]:
    if not CACHE_PATH.exists():
        return {"version": 1, "engine": "edge-tts", "items": {}}
    try:
        data = json.loads(CACHE_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return {"version": 1, "engine": "edge-tts", "items": {}}
    if not isinstance(data.get("items"), dict):
        data["items"] = {}
    return data


def write_json_atomic(path: Path, payload: Any) -> None:
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, path)


# ---------------------------------------------------------------------------
# 合成
# ---------------------------------------------------------------------------


async def synthesize_one(
    item: Item,
    *,
    retries: int,
    cache: dict[str, Any],
    cache_lock: asyncio.Lock,
) -> dict[str, Any]:
    out_path = ROOT / item.rel_path
    out_path.parent.mkdir(parents=True, exist_ok=True)
    tmp_path = out_path.with_name(out_path.name + ".part")
    digest = spec_hash(item.spoken_text, item.voice, item.rate, item.pitch)

    last_error = ""
    attempts = 0
    for attempt in range(1, max(1, retries) + 1):
        attempts = attempt
        try:
            if tmp_path.exists():
                tmp_path.unlink()
            communicate = edge_tts.Communicate(
                item.spoken_text,
                item.voice,
                rate=item.rate,
                pitch=item.pitch,
            )
            await communicate.save(str(tmp_path))
            size = tmp_path.stat().st_size if tmp_path.exists() else 0
            if size <= MIN_MP3_BYTES:
                raise RuntimeError(f"音频过小（{size} 字节，<= {MIN_MP3_BYTES}）")
            os.replace(tmp_path, out_path)
            async with cache_lock:
                cache["items"][item.rel_path] = {
                    "spec_hash": digest,
                    "voice": item.voice,
                    "rate": item.rate,
                    "pitch": item.pitch,
                    "text": item.text,
                    "size": size,
                    "generated_at": now_iso(),
                }
                write_json_atomic(CACHE_PATH, cache)
            return {"status": "generated", "attempts": attempt, "size": size}
        except Exception as exc:  # noqa: BLE001 - 汇总网络/服务异常后重试
            last_error = f"{type(exc).__name__}: {exc}"
            if tmp_path.exists():
                try:
                    tmp_path.unlink()
                except OSError:
                    pass
            if attempt < retries:
                await asyncio.sleep(min(2.0 * attempt, 8.0))
    return {"status": "failed", "attempts": attempts, "error": last_error}


async def generate_batch(
    batch: list[Item],
    *,
    retries: int,
    workers: int,
    cache: dict[str, Any],
    cache_lock: asyncio.Lock,
    round_label: str,
) -> list[tuple[Item, dict[str, Any]]]:
    semaphore = asyncio.Semaphore(max(1, workers))
    total = len(batch)
    done = 0

    async def run_one(item: Item) -> tuple[Item, dict[str, Any]]:
        nonlocal done
        async with semaphore:
            result = await synthesize_one(item, retries=retries, cache=cache, cache_lock=cache_lock)
        done += 1
        if result["status"] != "generated" or done == total or done % 20 == 0:
            print(
                f"  [{round_label} {done}/{total}] {result['status']} {item.rel_path}"
                + (f" ({result['error']})" if result["status"] != "generated" else ""),
                flush=True,
            )
        return item, result

    return await asyncio.gather(*(run_one(item) for item in batch))


# ---------------------------------------------------------------------------
# 自检
# ---------------------------------------------------------------------------


def scan_files(items: list[Item], categories: set[str]) -> tuple[list[str], list[str]]:
    missing: list[str] = []
    too_small: list[str] = []
    for item in items:
        if item.category not in categories:
            continue
        path = ROOT / item.rel_path
        if not path.exists():
            missing.append(item.rel_path)
        elif path.stat().st_size <= MIN_MP3_BYTES:
            too_small.append(item.rel_path)
    return missing, too_small


def verify_manifest(items: list[Item], manifest_path: Path) -> list[str]:
    issues: list[str] = []
    if not manifest_path.exists():
        return ["manifest 不存在"]
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        return [f"manifest 无法解析：{exc}"]
    for category in ALL_CATEGORIES:
        expected = [manifest_entry(item) for item in items if item.category == category]
        actual = manifest.get(category)
        if not isinstance(actual, list):
            issues.append(f"manifest 缺少 {category} 数组")
            continue
        if len(actual) != len(expected):
            issues.append(f"manifest {category} 条目数不符：{len(actual)} != {len(expected)}")
        for exp, act in zip(expected, actual):
            for key in ("path", "id", "text", "voice", "rate", "pitch"):
                if act.get(key) != exp.get(key):
                    issues.append(f"manifest {category} 条目 {exp.get('path')} 的 {key} 不一致")
                    break
    return issues


# ---------------------------------------------------------------------------
# 主流程
# ---------------------------------------------------------------------------


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="生成《逆熵-候鸟》序章语音与清单")
    parser.add_argument(
        "--only",
        nargs="+",
        choices=list(ALL_CATEGORIES),
        default=[],
        help="只处理指定类别：dialogues / comics / battle / banks",
    )
    parser.add_argument("--only-dialogues", action="store_true", help="只处理 lines/（等同 --only dialogues）")
    parser.add_argument("--force", action="store_true", help="强制重建已存在文件（即使内容不同）")
    parser.add_argument("--workers", type=int, default=3, help="并发合成数（默认 3）")
    parser.add_argument("--retries", type=int, default=3, help="每个条目的网络重试次数（默认 3）")
    parser.add_argument("--dry-run", action="store_true", help="只校验数据、打印统计，不合成不写盘")
    parser.add_argument("--verify-only", action="store_true", help="只自检已生成文件，不合成不写盘")
    return parser.parse_args(argv)


async def main_async(args: argparse.Namespace) -> int:
    started_at = time.time()
    print("=== 逆熵-候鸟 序章语音生成 ===", flush=True)

    try:
        build = build_items()
    except VoiceError as exc:
        print(f"BUILD ERROR: {exc}", file=sys.stderr)
        return 1
    items = build.items

    if build.duplicates:
        print("BUILD ERROR: 自拟 bank 文本与现有对白重复/高度相似：", file=sys.stderr)
        for problem in build.duplicates:
            print(f"  - {problem}", file=sys.stderr)
        return 1

    counts = {category: sum(1 for i in items if i.category == category) for category in ALL_CATEGORIES}
    selected = set(args.only) if args.only else set(ALL_CATEGORIES)
    if args.only_dialogues:
        selected.add("dialogues")
    if not selected:
        selected = set(ALL_CATEGORIES)

    print("条目统计：" + "，".join(f"{k}={v}" for k, v in counts.items()), flush=True)
    print(f"本次处理类别：{sorted(selected)}", flush=True)

    if args.dry_run:
        missing, too_small = scan_files(items, selected)
        print(f"[dry-run] 缺失 {len(missing)}，过小 {len(too_small)}", flush=True)
        for sample in items:
            if "{hero}" in sample.text or sample.category == "battle":
                print(f"  {sample.rel_path}: {sample.spoken_text}", flush=True)
        print(f"[dry-run] manifest 校验：{verify_manifest(items, MANIFEST_PATH)}", flush=True)
        return 0

    if args.verify_only:
        missing, too_small = scan_files(items, selected)
        manifest_issues = verify_manifest(items, MANIFEST_PATH)
        print(f"缺失 {len(missing)}，过小 {len(too_small)}，manifest 问题 {len(manifest_issues)}", flush=True)
        for path in missing:
            print(f"  MISSING {path}")
        for path in too_small:
            print(f"  TOO_SMALL {path}")
        for issue in manifest_issues:
            print(f"  MANIFEST {issue}")
        return 0 if not (missing or too_small or manifest_issues) else 1

    cache = load_cache()
    cache_lock = asyncio.Lock()

    todo: list[Item] = []
    skipped: list[str] = []
    conflicts: list[dict[str, str]] = []
    not_selected: list[str] = []

    for item in items:
        if item.category not in selected:
            not_selected.append(item.rel_path)
            continue
        out_path = ROOT / item.rel_path
        digest = spec_hash(item.spoken_text, item.voice, item.rate, item.pitch)
        exists = out_path.exists()
        size = out_path.stat().st_size if exists else 0
        prev = cache["items"].get(item.rel_path)
        if exists and size > MIN_MP3_BYTES:
            if not args.force and prev and prev.get("spec_hash") == digest:
                skipped.append(item.rel_path)
                continue
            if not args.force:
                conflicts.append(
                    {
                        "path": item.rel_path,
                        "reason": "文件已存在，但缓存缺失或生成参数不同；未覆盖（需 --force）",
                    }
                )
                continue
        # 文件不存在 / 过小（空或损坏）/ --force：重建
        todo.append(item)

    print(
        f"待生成 {len(todo)}，跳过（参数一致）{len(skipped)}，冲突未覆盖 {len(conflicts)}，"
        f"未选类别 {len(not_selected)}",
        flush=True,
    )

    generated: list[str] = []
    extra_attempts = 0
    pending = todo
    final_failures: list[tuple[Item, dict[str, Any]]] = []

    for round_index in range(3):  # 首轮 + 两轮补漏重试
        if not pending:
            final_failures = []
            break
        label = f"轮{round_index + 1}"
        print(f"-- 第 {round_index + 1} 轮：{len(pending)} 条 --", flush=True)
        results = await generate_batch(
            pending,
            retries=max(1, args.retries),
            workers=args.workers,
            cache=cache,
            cache_lock=cache_lock,
            round_label=label,
        )
        round_failures: list[tuple[Item, dict[str, Any]]] = []
        for item, result in results:
            if result["status"] == "generated":
                generated.append(item.rel_path)
                extra_attempts += max(0, int(result["attempts"]) - 1)
            else:
                round_failures.append((item, result))
        final_failures = round_failures
        pending = [item for item, _ in round_failures]
        if pending and round_index < 2:
            await asyncio.sleep(2.0)

    # ---- 自检（本次选中的类别）----
    missing, too_small = scan_files(items, selected)

    # 源数据在生成期间是否被其他进程改动
    sources_changed: list[str] = []
    for rel, digest in build.sources.items():
        path = ROOT / rel
        try:
            if file_sha256(path) != digest:
                sources_changed.append(rel)
        except OSError:
            sources_changed.append(rel)

    manifest_payload: dict[str, Any] = {
        "version": 1,
        "project": "逆熵-候鸟",
        "scope": "prologue",
        "engine": "edge-tts",
        "generated_at": now_iso(),
        "generator": "tools/voice/generate_voice.py",
        "counts": {**counts, "total": len(items)},
        "sources": build.sources,
        "normalization": {
            "hero": "config.json default_hero_name",
            "guide": "config.json default_guide_name",
            "number_reading": NUMBER_READINGS,
            "extra": [
                "K-7 -> K七",
                "→ -> 到",
                "[载具绑定] -> 载具绑定：",
                "换行按句读停顿",
                "“ / ” -> “，”",
                "spoken_text 为实际朗读文本；text 为原文",
            ],
        },
        "voices": {
            "comic_narrator": dict(zip(("voice", "rate", "pitch"), COMIC_NARRATOR)),
            "battle_default": dict(zip(("voice", "rate", "pitch"), BATTLE_DEFAULT_VOICE)),
            "battle_end_safe": dict(zip(("voice", "rate", "pitch"), BATTLE_END_VOICE)),
            "banks_merged": {
                "merchant": {"characters": ["老板", "情报商"], "voice_params_from": "老板"},
                "worker": {"characters": ["维修工", "船工"], "voice_params_from": "维修工"},
            },
        },
        "dialogues": [manifest_entry(i) for i in items if i.category == "dialogues"],
        "comics": [manifest_entry(i) for i in items if i.category == "comics"],
        "battle": [manifest_entry(i) for i in items if i.category == "battle"],
        "banks": [manifest_entry(i) for i in items if i.category == "banks"],
    }
    write_json_atomic(MANIFEST_PATH, manifest_payload)
    manifest_issues = verify_manifest(items, MANIFEST_PATH)

    failures = [
        {
            "path": item.rel_path,
            "error": result.get("error", ""),
            "attempts": result.get("attempts", 0),
        }
        for item, result in final_failures
    ]

    report: dict[str, Any] = {
        "generated_at": now_iso(),
        "scope": sorted(selected),
        "counts": counts,
        "results": {
            "generated": len(generated),
            "skipped_same_spec": len(skipped),
            "conflicts_not_overwritten": len(conflicts),
            "not_selected": len(not_selected),
            "failed": len(failures),
            "extra_retry_attempts": extra_attempts,
        },
        "failures": failures,
        "conflicts": conflicts,
        "missing": missing,
        "too_small": too_small,
        "manifest_issues": manifest_issues,
        "sources_changed_during_run": sources_changed,
        "elapsed_seconds": round(time.time() - started_at, 1),
        "generated_files": generated,
    }
    write_json_atomic(REPORT_PATH, report)

    print("", flush=True)
    print(f"写入 manifest：{MANIFEST_PATH.relative_to(ROOT)}", flush=True)
    print(f"写入报告：{REPORT_PATH.relative_to(ROOT)}", flush=True)
    print(
        f"结果：生成 {len(generated)}，跳过 {len(skipped)}，冲突 {len(conflicts)}，失败 {len(failures)}，"
        f"缺失 {len(missing)}，过小 {len(too_small)}，manifest 问题 {len(manifest_issues)}，"
        f"重试额外尝试 {extra_attempts}",
        flush=True,
    )
    if failures:
        for entry in failures:
            print(f"  FAILED {entry['path']}: {entry['error']}", flush=True)
    if sources_changed:
        print(f"注意：生成期间源数据发生变化，建议重跑：{sources_changed}", flush=True)

    if failures or missing or too_small or manifest_issues:
        return 1
    if conflicts:
        return 2
    return 0


def main(argv: list[str] | None = None) -> int:
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")  # type: ignore[union-attr]
        except (AttributeError, ValueError):
            pass
    args = parse_args(argv)
    return asyncio.run(main_async(args))


if __name__ == "__main__":
    sys.exit(main())
