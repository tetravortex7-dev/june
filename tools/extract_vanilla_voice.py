import argparse
import csv
import hashlib
import re
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TYPES = {"PlayerVoiceMale01", "PlayerVoiceFemale01", "FemaleRough", "MaleRough"}


def digest(data):
    return hashlib.sha256(data).hexdigest().upper()


def read_exact(stream, count):
    data = stream.read(count)
    if len(data) != count:
        raise ValueError("Truncated archive")
    return data


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--game-root", type=Path, required=True)
    parser.add_argument("--extract", action="store_true")
    args = parser.parse_args()
    with (ROOT / "resources/vanilla-voice-map.csv").open(newline="", encoding="utf-8") as stream:
        rows = list(csv.DictReader(stream))
    targets = {}
    for row in rows:
        voice, target, source, expected = (row[k] for k in ("voice_type", "target_info", "source_info", "source_sha256"))
        if voice not in TYPES or not all(re.fullmatch("[0-9A-F]{8}", v) for v in (source, target)):
            raise ValueError("Invalid voice-map row")
        if not re.fullmatch("[0-9A-F]{64}", expected):
            raise ValueError("Invalid source fingerprint")
        src = f"Sound/Voice/Fallout4.esm/{voice}/{source}_1.fuz".lower()
        dst = Path("Sound/Voice/Talking10mm.esp") / voice / f"{target}_1.fuz"
        if dst in targets:
            raise ValueError("Duplicate destination")
        targets[dst] = (src, expected)
    needed = {src for src, _ in targets.values()}
    archive = args.game_root / "Data/Fallout4 - Voices.ba2"
    assets = {}
    with archive.open("rb") as stream:
        magic, version, kind, count, name_offset = struct.unpack("<4sI4sIQ", read_exact(stream, 24))
        if (magic, version, kind) != (b"BTDX", 1, b"GNRL"):
            raise ValueError("Unsupported voice archive format")
        if not 24 + 36 * count <= name_offset <= archive.stat().st_size:
            raise ValueError("Invalid archive header")
        stream.seek(name_offset)
        indices = {}
        for index in range(count):
            size = struct.unpack("<H", read_exact(stream, 2))[0]
            name = read_exact(stream, size).decode("latin1").replace("\\", "/").lower()
            if name in needed:
                indices[name] = index
        if set(indices) != needed:
            raise ValueError("Some mapped vanilla voice members are missing")
        for name, index in indices.items():
            stream.seek(24 + 36 * index)
            _, _, _, _, offset, packed, unpacked, _ = struct.unpack("<I4sIIQIII", read_exact(stream, 36))
            stream.seek(offset)
            payload = read_exact(stream, packed or unpacked)
            payload = zlib.decompress(payload) if packed else payload
            if len(payload) != unpacked or payload[:4] != b"FUZE":
                raise ValueError(f"Invalid FUZ: {name}")
            assets[name] = payload
    for dst, (src, expected) in targets.items():
        if digest(assets[src]) != expected:
            raise ValueError(f"Fingerprint mismatch for {src}; check runtime/language")
    if args.extract:
        out = ROOT / "build/vanilla-voice"
        if ROOT not in out.resolve().parents:
            raise ValueError("Output must remain inside the checkout")
        for dst, (src, _) in targets.items():
            path = out / dst
            if out.resolve() not in path.resolve().parents:
                raise ValueError("Output leaves local staging")
            if path.exists() and path.read_bytes() != assets[src]:
                raise ValueError(f"Different existing file: {dst}")
        for dst, (src, _) in targets.items():
            path = out / dst
            path.parent.mkdir(parents=True, exist_ok=True)
            if not path.exists():
                path.write_bytes(assets[src])
    print(f"{len(targets)} mappings verified from {len(assets)} local archive members.")


if __name__ == "__main__":
    main()
