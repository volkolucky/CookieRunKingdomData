#!/usr/bin/env python3
"""Restore the large dump files with Python's standard library."""

import hashlib
import json
import lzma
import os
from pathlib import Path
import tempfile


ROOT = Path(__file__).resolve().parent


def checked_path(name):
    path = (ROOT / name).resolve()
    if not path.is_relative_to(ROOT) or path == ROOT:
        raise ValueError(f"Unsafe path in manifest: {name}")
    return path


def sha256(path):
    result = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(4 * 1024**2), b""):
            result.update(chunk)
    return result.hexdigest()


def main():
    manifest = json.loads((ROOT / "compressed-files.json").read_text())
    for entry in manifest["files"]:
        source = checked_path(entry["archive"])
        destination = checked_path(entry["path"])
        if destination.exists():
            if sha256(destination) != entry["sha256"]:
                raise ValueError(f"Existing file differs; kept it: {entry['path']}")
            print(f"Already restored: {entry['path']}", flush=True)
            continue
        destination.parent.mkdir(parents=True, exist_ok=True)
        temporary = None
        try:
            result = hashlib.sha256()
            size = 0
            with lzma.open(source, "rb") as archive:
                with tempfile.NamedTemporaryFile(
                    dir=destination.parent, prefix=destination.name + ".", delete=False
                ) as output:
                    temporary = Path(output.name)
                    for chunk in iter(lambda: archive.read(4 * 1024**2), b""):
                        output.write(chunk)
                        result.update(chunk)
                        size += len(chunk)
            if size != entry["original_bytes"] or result.hexdigest() != entry["sha256"]:
                raise ValueError(f"Integrity check failed: {entry['path']}")
            if destination.exists():
                raise FileExistsError(f"File appeared during restoration: {entry['path']}")
            os.chmod(temporary, 0o644)
            temporary.rename(destination)
            print(f"Restored: {entry['path']}", flush=True)
        finally:
            if temporary is not None:
                temporary.unlink(missing_ok=True)
    print("All large files restored and verified.", flush=True)


if __name__ == "__main__":
    main()
