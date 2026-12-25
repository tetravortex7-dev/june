import csv
import hashlib
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main():
    with (ROOT / "source-manifest.csv").open(newline="", encoding="utf-8") as stream:
        rows = list(csv.DictReader(stream))
    expected = {row["source_path"] for row in rows}
    actual = {path.relative_to(ROOT).as_posix() for path in (ROOT / "source").rglob("*.psc")}
    if len(rows) != len(expected) or expected != actual:
        raise ValueError("Unexpected or missing source files")
    for row in rows:
        path = ROOT / row["source_path"]
        if ROOT not in path.resolve().parents or path.suffix != ".psc":
            raise ValueError("Unsafe source path")
        data = path.read_bytes()
        if hashlib.sha256(data).hexdigest().upper() != row["source_sha256"]:
            raise ValueError(f"Fingerprint changed: {row['source_path']}")
        match = re.search(r"(?im)^\s*Scriptname\s+(\S+)", data.decode("utf-8-sig"))
        if not match or match.group(1).lower() != row["script_class"].lower():
            raise ValueError(f"Script class mismatch: {row['source_path']}")
    print(f"{len(rows)} original source files verified. This does not compile or test the game.")


if __name__ == "__main__":
    main()
